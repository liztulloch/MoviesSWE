import secrets
from datetime import datetime, timezone, date
from decimal import Decimal, ROUND_HALF_UP
from sqlalchemy import select
from sqlalchemy.orm import selectinload
from ..Models.Order_Models import Booking, Ticket, CheckoutSettings
from ..Models.Promo_Models import Promotion
from ..Models.Booking_Models import BookingDraft, TicketPrice
from ..Models.Customer_Models import CreditCard
from ..Models.Seat_Models import ShowSeat
from ..schemas.Card_schema import SavedCardSchema
from ..schemas.Order_schema import OrderResponse, PaymentQuote
from .booking_service import BookingError, require_active_customer, require_booking_draft
from .pricing_decorator import ( BasePriceCalculator, PromotionDecorator, TaxDecorator, BookingFeeDecorator,
)


def money(value):
    return Decimal(value).quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)


def owned_order(db, booking_id, customer_id):
    require_active_customer(db, customer_id)
    order = db.scalar(select(Booking).where(Booking.booking_id == booking_id, Booking.customer_id == customer_id).options(selectinload(Booking.tickets)))
    if order is None:
        raise BookingError("Order not found.", 404)
    return order


def amounts(db, draft, promo_code):
    settings = db.get(CheckoutSettings, 1)

    if settings is None:
        raise BookingError("Checkout pricing is not configured.", 503)

    rate, fee = settings.tax_rate, settings.booking_fee

    if not Decimal("0") <= rate <= Decimal("1") or fee < 0:
        raise BookingError("Checkout pricing is invalid.", 503)

    prices = dict(db.execute(
        select(TicketPrice.ticket_type, TicketPrice.price)
    ).all())

    quantities = {
        "Adult": draft.adult,
        "Child": draft.child,
        "Senior": draft.senior
    }

    subtotal = Decimal("0")

    for category, quantity in quantities.items():
        if quantity:
            if category not in prices or prices[category] < 0:
                raise BookingError("Ticket pricing is not configured.", 503)

            subtotal += prices[category] * quantity

    calculator = BasePriceCalculator(subtotal)

    if promo_code:
        promotion = db.get(Promotion, promo_code.strip().upper())

        if (promotion is None or not promotion.valid
                or promotion.expiration_date < date.today()
                or not Decimal("0") < promotion.discount <= Decimal("100")):
            raise BookingError("Promotion code is invalid.", 400)

        calculator = PromotionDecorator(
            calculator,
            promotion.promo_code,
            promotion.discount
        )

    calculator = TaxDecorator(calculator, rate)
    calculator = BookingFeeDecorator(calculator, fee)

    return prices, calculator.calculate()


def selection(db, draft):
    showing = draft.showtime
    now = datetime.now()
    if (showing.show_date, datetime.strptime(showing.show_time, "%I:%M %p").time()) <= (now.date(), now.time()):
        raise BookingError("This showtime has already started.", 409)
    seats = db.scalars(select(ShowSeat).where(ShowSeat.draft_id == draft.draft_id).order_by(ShowSeat.show_seat_id).with_for_update()).all()
    if len(seats) != draft.adult+draft.child+draft.senior or not seats:
        raise BookingError("Please select one seat per ticket.", 409)
    if any(s.status != "Available" or s.showtime_id != showing.showtime_id or s.seat.hall_id != showing.hall_id for s in seats):
        raise BookingError("Your seat selection is no longer available.", 409)
    return sorted(seats, key=lambda s:s.seat.seat_number)


def payment_quote(db, draft_id, customer_id, promo_code=None):
    require_active_customer(db, customer_id)
    draft = require_booking_draft(db, draft_id, None, customer_id=customer_id)
    selection(db, draft)
    _, totals = amounts(db, draft, promo_code)
    cards = db.scalars(select(CreditCard).where(CreditCard.customer_id == customer_id).order_by(CreditCard.card_id)).all()
    return PaymentQuote(draft_id=draft_id, saved_cards=[SavedCardSchema.from_card(c) for c in cards], **totals)


def save_purchase(db, draft_id, customer_id, data):
    """Validate demo payment and commit the order, tickets, and booked seats together."""
    try:
        require_active_customer(db, customer_id)
        # Serialize retries and completion against edits/cancellation of this draft.
        draft = db.get(BookingDraft, draft_id, with_for_update=True)
        existing = db.scalar(select(Booking).where(Booking.source_draft_id == draft_id).with_for_update())
        if existing is not None:
            if existing.customer_id != customer_id:
                raise BookingError("Order not found.", 404)
            db.commit()
            return existing, False
        if draft is None or draft.customer_id != customer_id:
            raise BookingError("Booking draft not found or access denied.", 404)
        if not draft.checkout_email:
            raise BookingError("Confirm your checkout email before paying.", 400)
        seats = selection(db, draft)
        prices, totals = amounts(db, draft, data.promo_code)
        if data.saved_card_id is not None:
            card = db.scalar(select(CreditCard).where(CreditCard.card_id == data.saved_card_id, CreditCard.customer_id == customer_id))
            if card is None:
                raise BookingError("Payment card not found.", 404)
            expiry = card.expiration_date
            masked = SavedCardSchema.from_card(card)
            last4, brand = masked.last4, masked.brand
        else:
            expiry = data.new_card.expiration_date
            number = data.new_card.card_number.get_secret_value()
            last4, brand = number[-4:], "Card"
        if (expiry.year, expiry.month) < (date.today().year, date.today().month):
            raise BookingError("This card has expired.", 400)
        # Explicit demo payment: validation succeeded, so approve without a bank call.
        showing = draft.showtime
        order = Booking(source_draft_id=draft_id, customer_id=customer_id,
            movie_title=showing.movie.title, showtime_id=showing.showtime_id,
            show_date=showing.show_date, show_time=showing.show_time,
            hall_number=showing.hall.hall_number, checkout_email=draft.checkout_email,
            payment_reference="DEMO-"+secrets.token_hex(16), payment_mode="demo",
            card_last4=last4, card_brand=brand, created_at=datetime.now(timezone.utc).replace(tzinfo=None),
            confirmation_email_sent=False, **totals)
        db.add(order)
        db.flush()
        seat_index = 0
        for category, quantity in (("Adult", draft.adult), ("Child", draft.child), ("Senior", draft.senior)):
            for _ in range(quantity):
                seat = seats[seat_index]
                seat_index += 1
                order.tickets.append(Ticket(show_seat_id=seat.show_seat_id, seat_number=seat.seat.seat_number,
                    ticket_type=category, price=prices[category]))
                seat.status = "Booked"
                seat.draft_id = None
        db.commit()
    except Exception:
        db.rollback()
        raise
    return order, True


def order_history(db, customer_id, offset=0, limit=20):
    require_active_customer(db, customer_id)
    rows = db.scalars(select(Booking).where(Booking.customer_id==customer_id)
        .options(selectinload(Booking.tickets)).order_by(Booking.created_at.desc(), Booking.booking_id.desc())
        .offset(offset).limit(limit)).all()
    return [OrderResponse.model_validate(order) for order in rows]
