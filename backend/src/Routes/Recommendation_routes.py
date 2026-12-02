from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from ..Database import get_db
from ..dependencies.auth_dependency import get_authenticated_user_id
from ..schemas.Recommendation_schema import RecommendationResponse
from ..Services.ai_recommendation_service import RecommendationError
from ..Services.recommendation_service import get_customer_recommendations

router = APIRouter(prefix="/recommendations", tags=["Recommendations"])


@router.get("/me", response_model=RecommendationResponse)
def read_recommendations(
    user_id: int = Depends(get_authenticated_user_id),
    db: Session = Depends(get_db),
):
    try:
        return get_customer_recommendations(db, user_id)
    except RecommendationError as error:
        raise HTTPException(status_code=error.status_code, detail=error.message) from error
