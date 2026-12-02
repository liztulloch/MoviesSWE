"""Send order confirmation after the booking has been committed."""
import smtplib

from .email_service import send_generic_email


def notify_order(db, order):
    if order.confirmation_email_sent:
        return
    lines = [f"Booking #{order.booking_id}", order.movie_title,
             f"{order.show_date} {order.show_time} - Hall {order.hall_number}"]
    lines += [f"Ticket {t.ticket_id}: seat {t.seat_number}, {t.ticket_type}, ${t.price:.2f}" for t in order.tickets]
    lines += [f"Subtotal: ${order.subtotal:.2f}", f"Discount: ${order.discount_amount:.2f}",
              f"Tax: ${order.tax:.2f}", f"Booking fee: ${order.booking_fee:.2f}", f"Total: ${order.total:.2f}",
              f"Payment reference: {order.payment_reference}"]
    try:
        send_generic_email("Your Cinema order confirmation", "\n".join(lines), order.checkout_email)
    except (smtplib.SMTPException, OSError, KeyError, ValueError):
        return
    order.confirmation_email_sent = True
    try:
        db.commit()
    except Exception:
        db.rollback()  # Order was already committed before email delivery.
