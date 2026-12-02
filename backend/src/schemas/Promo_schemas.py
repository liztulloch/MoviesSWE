from datetime import date
from decimal import Decimal
from pydantic import BaseModel, ConfigDict, Field, field_validator


class PromotionCreate(BaseModel):
    promo_code: str = Field(min_length=3, max_length=20)
    discount: Decimal = Field(gt=0, le=100)
    subject: str = Field(min_length=1, max_length=255)
    description: str = Field(min_length=1, max_length=2000)
    expiration_date: date
    valid: bool = True

    @field_validator("promo_code")
    @classmethod
    def validate_promo_code(cls, value: str):
        value = value.strip().upper()

        if not value.replace("_", "").replace("-", "").isalnum():
            raise ValueError(
                "Promo code can only contain letters, numbers, hyphens, and underscores"
            )

        return value

    @field_validator("subject", "description")
    @classmethod
    def prevent_blank_text(cls, value: str):
        value = value.strip()

        if not value:
            raise ValueError("Field cannot be blank")

        return value

    @field_validator("expiration_date")
    @classmethod
    def validate_expiration_date(cls, value: date):
        if value < date.today():
            raise ValueError("Expiration date cannot be in the past")

        return value


class PromotionResponse(PromotionCreate):
    model_config = ConfigDict(from_attributes=True)
