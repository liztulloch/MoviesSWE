from sqlalchemy import Boolean, Column, Date, Numeric, String, Text
from ..Database import Base


class Promotion(Base):
    __tablename__ = "Promotion"
    __table_args__ = {"schema": "cinema_booking"}

    promo_code = Column(String(20), primary_key=True)
    discount = Column(Numeric(5, 2), nullable=False)
    subject = Column(String(255), nullable=False)
    description = Column(Text, nullable=False)
    expiration_date = Column(Date, nullable=False)
    valid = Column(Boolean, nullable=False, default=True)