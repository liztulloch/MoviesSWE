from abc import ABC, abstractmethod
from decimal import Decimal, ROUND_HALF_UP


def money(value):
    return Decimal(value).quantize(
        Decimal("0.01"), rounding=ROUND_HALF_UP
    )


class PriceCalculator(ABC):

    @abstractmethod
    def calculate(self):
        pass


class BasePriceCalculator(PriceCalculator):

    def __init__(self, subtotal):
        self.subtotal = subtotal

    def calculate(self):
        return {
            "subtotal": self.subtotal,
            "promo_code": None,
            "discount_amount": Decimal("0"),
            "tax_rate": Decimal("0"),
            "tax": Decimal("0"),
            "booking_fee": Decimal("0"),
            "total": self.subtotal
        }

class PriceDecorator(PriceCalculator):

    def __init__(self, calculator: PriceCalculator):
        self.calculator = calculator

    def calculate(self):
        return self.calculator.calculate()

class PromotionDecorator(PriceDecorator):

    def __init__(self, calculator: PriceCalculator,
                 promo_code, discount_percentage):
        super().__init__(calculator)
        self.promo_code = promo_code
        self.discount_percentage = discount_percentage

    def calculate(self):
        totals = super().calculate()

        discount = money(
            totals["subtotal"] * self.discount_percentage
            / Decimal("100")
        )

        totals["promo_code"] = self.promo_code
        totals["discount_amount"] = discount
        totals["total"] -= discount

        return totals

class TaxDecorator(PriceDecorator):

    def __init__(self, calculator: PriceCalculator, tax_rate):
        super().__init__(calculator)
        self.tax_rate = tax_rate

    def calculate(self):
        totals = super().calculate()

        tax = money(
            (totals["subtotal"] - totals["discount_amount"])
            * self.tax_rate
        )

        totals["tax_rate"] = self.tax_rate
        totals["tax"] = tax
        totals["total"] += tax

        return totals


class BookingFeeDecorator(PriceDecorator):

    def __init__(self, calculator: PriceCalculator, booking_fee):
        super().__init__(calculator)
        self.booking_fee = booking_fee

    def calculate(self):
        totals = super().calculate()

        totals["booking_fee"] = self.booking_fee
        totals["total"] = money(
            totals["total"] + self.booking_fee
        )
        totals["subtotal"] = money(totals["subtotal"])

        return totals