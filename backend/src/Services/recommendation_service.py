"""Recommendation business logic; account data stays inside this component."""
import re
from collections import Counter

from sqlalchemy import select
from sqlalchemy.orm import Session, selectinload

from ..Models.Customer_Models import Customer
from ..Models.Movie_Models import Movie, MovieRole, FavoriteMovie
from ..schemas.Movie_schema import MovieSchema
from ..schemas.Recommendation_schema import RecommendedMovie, RecommendationResponse
from .ai_recommendation_service import RecommendationError, recommend_movies


def get_customer_recommendations(db: Session, customer_id: int) -> RecommendationResponse:
    customer = db.get(Customer, customer_id)
    if customer is None or customer.status != "Active":
        raise RecommendationError("An active customer account is required.", 403)

    favorites = db.execute(
        select(Movie.movie_id, Movie.genre)
        .join(FavoriteMovie, FavoriteMovie.movie_id == Movie.movie_id)
        .where(FavoriteMovie.customer_id == customer_id)
    ).all()
    favorite_ids = {row.movie_id for row in favorites}
    genre_counts = Counter()
    for favorite in favorites:
        for genre in set(re.split(r"[,/|]", favorite.genre or "")):
            genre = genre.strip().lower()
            if genre:
                genre_counts[genre] += 1

    movies = db.scalars(
        select(Movie)
        .where(Movie.status.in_(["Currently Running", "Coming Soon"]), Movie.movie_id.not_in(favorite_ids))
        .options(selectinload(Movie.movie_roles).selectinload(MovieRole.person), selectinload(Movie.showtimes))
        .order_by(Movie.movie_id)
    ).all()
    basis = "favorites" if genre_counts else "catalog"
    if not movies:
        return RecommendationResponse(basis=basis, recommendations=[])

    # Deliberately construct a public-data payload instead of serializing customer/ORM objects.
    catalog = [{"movie_id": m.movie_id, "title": m.title, "genre": m.genre,
                "synopsis": (m.synopsis or "")[:1200], "mpaa_rating": m.mpaa_rating,
                "status": m.status} for m in movies]
    result = recommend_movies(dict(genre_counts), catalog)
    by_id = {movie.movie_id: movie for movie in movies}
    seen = set()
    recommendations = []
    for item in result.recommendations:
        if item.movie_id not in by_id or item.movie_id in seen:
            raise RecommendationError("The recommendation provider returned invalid movie choices. Please try again.", 502)
        seen.add(item.movie_id)
        recommendations.append(RecommendedMovie(movie=MovieSchema.from_movie(by_id[item.movie_id]), reason=item.reason.strip()))
    return RecommendationResponse(basis=basis, recommendations=recommendations)
