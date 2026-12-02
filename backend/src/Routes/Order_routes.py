from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session
from ..Database import get_db
from ..dependencies.auth_dependency import get_authenticated_user_id
from ..schemas.Order_schema import PurchaseRequest, PaymentQuote, OrderResponse
from ..Services.booking_service import BookingError
from ..Services.order_service import payment_quote, order_history, owned_order
from ..Services.order_notification_service import notify_order
from ..Services.booking_facade import BookingFacade

router = APIRouter(tags=["Orders"])
booking_facade = BookingFacade()


@router.get("/booking-drafts/{draft_id}/payment", response_model=PaymentQuote)
def read_payment(draft_id: int, promo_code: str | None = Query(default=None, min_length=1, max_length=20),
                 user_id: int = Depends(get_authenticated_user_id), db: Session = Depends(get_db)):
    try:
        return payment_quote(db, draft_id, user_id, promo_code)
    except BookingError as error:
        raise HTTPException(status_code=error.status_code, detail=error.message) from error


@router.post("/booking-drafts/{draft_id}/purchase", response_model=OrderResponse)
def complete_purchase(draft_id: int, data: PurchaseRequest,
                      user_id: int = Depends(get_authenticated_user_id), db: Session = Depends(get_db)):
    try:
        return booking_facade.book_movie(db, draft_id, user_id, data)
    except BookingError as error:
        raise HTTPException(status_code=error.status_code, detail=error.message) from error


@router.get("/orders", response_model=list[OrderResponse])
def list_orders(offset: int = Query(default=0, ge=0), limit: int = Query(default=20, ge=1, le=100),
                user_id: int = Depends(get_authenticated_user_id), db: Session = Depends(get_db)):
    try:
        return order_history(db, user_id, offset, limit)
    except BookingError as error:
        raise HTTPException(status_code=error.status_code, detail=error.message) from error


@router.get("/orders/{booking_id}", response_model=OrderResponse)
def read_order(booking_id: int, user_id: int = Depends(get_authenticated_user_id), db: Session = Depends(get_db)):
    try:
        return owned_order(db, booking_id, user_id)
    except BookingError as error:
        raise HTTPException(status_code=error.status_code, detail=error.message) from error


@router.post("/orders/{booking_id}/confirmation-email", response_model=OrderResponse)
def resend_confirmation(booking_id: int, user_id: int = Depends(get_authenticated_user_id), db: Session = Depends(get_db)):
    try:
        order = owned_order(db, booking_id, user_id)
        notify_order(db, order)
        return order
    except BookingError as error:
        raise HTTPException(status_code=error.status_code, detail=error.message) from error
