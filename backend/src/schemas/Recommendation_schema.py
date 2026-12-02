from pydantic import BaseModel, ConfigDict, Field

from .Movie_schema import MovieSchema


class AIRecommendation(BaseModel):
    model_config = ConfigDict(extra="forbid")

    movie_id: int = Field(strict=True, gt=0)
    favorite_reference: str | None = None
    reason: str = Field(min_length=1, max_length=400, pattern=r"\S")


class AIRecommendationResult(BaseModel):
    model_config = ConfigDict(extra="forbid")

    recommendations: list[AIRecommendation] = Field(min_length=0, max_length=3)


class RecommendedMovie(BaseModel):
    movie: MovieSchema
    reason: str


class RecommendationResponse(BaseModel):
    basis: str
    recommendations: list[RecommendedMovie]
