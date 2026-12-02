from sqlalchemy import Column, Integer, String, Numeric, Date, DateTime, ForeignKey, Boolean, Float
from sqlalchemy.orm import relationship
from ..Database import Base


class CheckoutSettings(Base):
    __tablename__ = "CheckoutSettings"
    __table_args__ = {"schema": "cinema_booking"}
    settings_id = Column(Integer, primary_key=True)
    tax_rate = Column(Numeric(5, 4), nullable=False)
    booking_fee = Column(Numeric(7, 2), nullable=False)


class Promotion(Base):
    __tablename__ = "Promotion"
    __table_args__ = {"schema": "cinema_booking"}
    promo_code = Column(String(20), primary_key=True)
    discount = Column(Float, nullable=False)
    valid = Column(Integer, nullable=False)


class Booking(Base):
    __tablename__ = "Booking"
    __table_args__ = {"schema": "cinema_booking"}
    booking_id = Column("booking_Id", Integer, primary_key=True, autoincrement=True)
    source_draft_id = Column(Integer, nullable=False, unique=True)
    customer_id = Column(Integer, ForeignKey("cinema_booking.Customer.customer_id"), nullable=False)
    promo_code = Column(String(20), ForeignKey("cinema_booking.Promotion.promo_code", ondelete="SET NULL", onupdate="CASCADE"))
    total = Column(Numeric(10, 2), nullable=False)
    subtotal = Column(Numeric(10, 2), nullable=False)
    discount_amount = Column(Numeric(10, 2), nullable=False)
    tax_rate = Column(Numeric(5, 4), nullable=False)
    tax = Column(Numeric(10, 2), nullable=False)
    booking_fee = Column(Numeric(7, 2), nullable=False)
    movie_title = Column(String(255), nullable=False)
    showtime_id = Column(Integer, ForeignKey("cinema_booking.Showtime.showtime_id"), nullable=False)
    show_date = Column(Date, nullable=False)
    show_time = Column(String(10), nullable=False)
    hall_number = Column(Integer, nullable=False)
    checkout_email = Column(String(254), nullable=False)
    payment_reference = Column(String(64), nullable=False, unique=True)
    payment_mode = Column(String(20), nullable=False)
    card_last4 = Column(String(4), nullable=False)
    card_brand = Column(String(30), nullable=False)
    created_at = Column(DateTime, nullable=False)
    confirmation_email_sent = Column(Boolean, nullable=False, default=False)
    tickets = relationship("Ticket", back_populates="booking", order_by="Ticket.seat_number")


class Ticket(Base):
    __tablename__ = "Ticket"
    __table_args__ = {"schema": "cinema_booking"}
    ticket_id = Column(Integer, primary_key=True, autoincrement=True)
    show_seat_id = Column(Integer, ForeignKey("cinema_booking.ShowSeat.show_seat_id"), nullable=False, unique=True)
    price = Column(Numeric(10, 2), nullable=False)
    booking_id = Column("booking_Id", Integer, ForeignKey("cinema_booking.Booking.booking_Id"), nullable=False)
    ticket_type = Column(String(10), nullable=False)
    seat_number = Column(Integer, nullable=False)
    booking = relationship("Booking", back_populates="tickets")
