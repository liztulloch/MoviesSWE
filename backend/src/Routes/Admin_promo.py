from fastapi import APIRouter, BackgroundTasks, Depends, HTTPException, status
from sqlalchemy.orm import Session

from ..Database import get_db
from ..Models.Promo_Models import Promotion
from ..Models.User_Model import User
from ..Models.Customer_Models import Customer
from ..Schemas.Promo_schemas import PromotionCreate, PromotionResponse
from ..Services.email_service import send_promotion_email


router = APIRouter(
    prefix="/admin/promotions",
    tags=["Admin Promotions"]
)


@router.post(
    "",
    response_model=PromotionResponse,
    status_code=status.HTTP_201_CREATED
)
def add_promotion(
    promotion_data: PromotionCreate,
    background_tasks: BackgroundTasks,
    db: Session = Depends(get_db)
):
    existing_promotion = (
        db.query(Promotion)
        .filter(Promotion.promo_code == promotion_data.promo_code)
        .first()
    )

    if existing_promotion:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Promotion code already exists"
        )

    promotion = Promotion(**promotion_data.model_dump())

    try:
        db.add(promotion)
        db.commit()
        db.refresh(promotion)
    except Exception:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="Failed to create promotion"
            )
    subscribed_emails = (
        db.query(User.email)
        .join(Customer, Customer.customer_id == User.user_id)
        .filter(Customer.receive_promotion.is_(True))
        .all()
    )

    recipients = [row.email for row in subscribed_emails if row.email]

    print("Promotion recipients:", recipients)

    for email in recipients:
        background_tasks.add_task(
            send_promotion_email,
            email=email,
            subject=promotion.subject,
            description=promotion.description,
            promo_code=promotion.promo_code,
            discount=promotion.discount,
            expiration_date=promotion.expiration_date
        )

    return promotion