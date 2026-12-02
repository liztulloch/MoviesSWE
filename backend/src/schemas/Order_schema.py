from datetime import date, datetime
from decimal import Decimal
from pydantic import BaseModel, ConfigDict, Field, model_validator
from .Card_schema import CardRequest, SavedCardSchema


class PurchaseRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")
    saved_card_id: int | None = Field(default=None, gt=0, strict=True)
    new_card: CardRequest | None = None
    promo_code: str | None = Field(default=None, min_length=1, max_length=20)

    @model_validator(mode="after")
    def choose_one_card(self):
        if (self.saved_card_id is None) == (self.new_card is None):
            raise ValueError("Choose a saved card or supply one new card, not both.")
        return self


class OrderTicket(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    ticket_id: int
    show_seat_id: int
    seat_number: int
    ticket_type: str
    price: Decimal


class OrderResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    booking_id: int
    source_draft_id: int
    movie_title: str
    showtime_id: int
    show_date: date
    show_time: str
    hall_number: int
    tickets: list[OrderTicket]
    subtotal: Decimal
    promo_code: str | None
    discount_amount: Decimal
    tax_rate: Decimal
    tax: Decimal
    booking_fee: Decimal
    total: Decimal
    checkout_email: str
    payment_reference: str
    payment_mode: str
    card_last4: str
    card_brand: str
    created_at: datetime
    confirmation_email_sent: bool


class PaymentQuote(BaseModel):
    draft_id: int
    saved_cards: list[SavedCardSchema]
    subtotal: Decimal
    promo_code: str | None
    discount_amount: Decimal
    tax_rate: Decimal
    tax: Decimal
    booking_fee: Decimal
    total: Decimal
    payment_mode: str = "demo"
