"""Facade: one entry point coordinates booking and confirmation subsystems."""
from sqlalchemy.orm import Session

from ..schemas.Order_schema import PurchaseRequest, OrderResponse
from .order_service import save_purchase
from .order_notification_service import notify_order


class BookingFacade:
    def book_movie(
        self,
        db: Session,
        draft_id: int,
        customer_id: int,
        data: PurchaseRequest,
    ) -> OrderResponse:
        # 1. Validate payment and save the order, tickets, and booked seats atomically.
        order, created = save_purchase(db, draft_id, customer_id, data)

        # 2. Send confirmation after the order is safely committed.
        # Email failure leaves the successful booking intact and allows a retry.
        if created:
            notify_order(db, order)

        # 3. Return the completed booking for the confirmation page.
        return OrderResponse.model_validate(order)
