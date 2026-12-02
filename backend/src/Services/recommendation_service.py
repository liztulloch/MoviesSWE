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



# Derive broad thematic interests from public movie text; no customer data is sent.
# These keywords are deliberately small and can be extended as the catalog grows.
MOVIE_THEME_KEYWORDS = {
    "superhero": (
        "superhero", "super hero", "avengers", "spider-man", "spiderman",
        "batman", "superman", "marvel", "justice league", "x-men",
    ),
    "Marvel characters": ("marvel", "avengers", "spider-man", "spiderman", "x-men"),
    "DC characters": ("batman", "superman", "gotham", "justice league", "clayface"),
    "space exploration": ("space", "astronaut", "wormhole", "interstellar", "galaxy"),
    "crime and justice": ("crime", "criminal", "detective", "prison", "bank robber", "gotham"),
    "political intrigue": ("political", "politics", "imperium", "betrayal", "conspiracy"),
    "survival": ("survival", "survive", "existential threat", "save humanity"),
    "magic and fantasy": ("magic", "wizard", "witch", "dragon", "enchanted"),
}


def movie_themes(title: str, synopsis: str | None) -> set[str]:
    text = f"{title} {synopsis or ''}".casefold()
    return {
        theme for theme, keywords in MOVIE_THEME_KEYWORDS.items()
        if any(re.search(r"\b" + re.escape(keyword) + r"\b", text) for keyword in keywords)
    }


# Numbered titles give series context without sending the customer's favorites list.
INSTALLMENT_NUMBERS = {
    "one": 1, "two": 2, "three": 3, "four": 4, "five": 5,
    "six": 6, "seven": 7, "eight": 8, "nine": 9, "ten": 10,
    "i": 1, "ii": 2, "iii": 3, "iv": 4, "v": 5,
    "vi": 6, "vii": 7, "viii": 8, "ix": 9, "x": 10,
}


def numbered_series(title: str) -> dict | None:
    match = re.fullmatch(
        r"(.+?)(?::\s*|\s+)(?:part\s+)?([1-9]\d?|one|two|three|four|five|six|seven|eight|nine|ten|viii|vii|iii|vi|iv|ii|ix|i|v|x)",
        title.strip(), re.IGNORECASE,
    )
    if not match:
        return None
    family, part = match.groups()
    number = int(part) if part.isdigit() else INSTALLMENT_NUMBERS[part.casefold()]
    return {"name": family.strip().casefold(), "installment": number}


def movie_credits(movie: Movie) -> dict[str, list[str]]:
    credits = {}
    for credit in movie.movie_roles:
        if credit.person is not None:
            role = credit.role.strip().casefold()
            name = credit.person.full_name.strip()
            if name and role in {"actor", "director", "producer"}:
                credits.setdefault(role, set()).add(name)
    return {role: sorted(names) for role, names in credits.items()}


def recommendation_context(favorites: list, movies: list) -> tuple[dict, list[dict]]:
    """Build anonymous aggregate interests and public candidate descriptions."""
    genre_counts, theme_counts, story_keywords = Counter(), Counter(), Counter()
    series_interests, credit_interests, favorite_connections = {}, {}, {}
    known_series = {
        info["name"] for movie in [*favorites, *movies]
        if (info := numbered_series(movie.title)) is not None
    }
    stopwords = set(
        "about after again against along also among another around before being between "
        "could during each first from have having himself herself into itself more most "
        "must only other over their them then there these they this those through under "
        "until very what when where which while with without would young years story movie film".split()
    )

    def series_for(movie):
        info = numbered_series(movie.title)
        if info is not None:
            return info
        title = movie.title.strip().casefold()
        if title in known_series:
            # The unnumbered entry belongs to the series, but its sequence is unconfirmed.
            return {"name": title, "installment": None}
        return None

    for index, favorite in enumerate(favorites, start=1):
        genres = {g.strip().casefold() for g in re.split(r"[,/|]", favorite.genre or "") if g.strip()}
        genre_counts.update(genres)
        theme_counts.update(movie_themes(favorite.title, favorite.synopsis))
        story_keywords.update({word for word in re.findall(r"[a-z]{4,}", (favorite.synopsis or "").casefold()) if word not in stopwords})
        info = series_for(favorite)
        favorite_connections[f"favorite_{index}"] = {
            "genres": sorted(genres),
            "themes": sorted(movie_themes(favorite.title, favorite.synopsis)),
            "series": info,
            "credits": movie_credits(favorite),
            "story_keywords": sorted({word for word in re.findall(r"[a-z]{4,}", (favorite.synopsis or "").casefold()) if word not in stopwords}),
        }
        if info:
            interest = series_interests.setdefault(info["name"], {"count": 0, "favorite_installments": []})
            interest["count"] += 1
            if info["installment"] is not None:
                interest["favorite_installments"].append(info["installment"])
        for role, names in movie_credits(favorite).items():
            credit_interests.setdefault(role, Counter()).update(names)

    profile = {
        "genre_counts": dict(genre_counts), "theme_counts": dict(theme_counts),
        "favorite_connections": favorite_connections,
        "series_interests": series_interests,
        "credit_interests": {role: dict(counts) for role, counts in credit_interests.items()},
        "story_keywords": dict(story_keywords.most_common(20)),
    }
    catalog = [{
        "movie_id": m.movie_id, "title": m.title, "genre": m.genre,
        "synopsis": (m.synopsis or "")[:1200], "mpaa_rating": m.mpaa_rating,
        "status": m.status, "themes": sorted(movie_themes(m.title, m.synopsis)),
        "series": series_for(m), "credits": movie_credits(m),
    } for m in movies]
    return profile, catalog


def get_customer_recommendations(db: Session, customer_id: int) -> RecommendationResponse:
    customer = db.get(Customer, customer_id)
    if customer is None or customer.status != "Active":
        raise RecommendationError("An active customer account is required.", 403)

    favorites = db.scalars(
        select(Movie)
        .join(FavoriteMovie, FavoriteMovie.movie_id == Movie.movie_id)
        .where(FavoriteMovie.customer_id == customer_id)
        .order_by(Movie.movie_id)
        .options(selectinload(Movie.movie_roles).selectinload(MovieRole.person))
    ).all()
    favorite_ids = {movie.movie_id for movie in favorites}
    movies = db.scalars(
        select(Movie)
        .where(Movie.status.in_(["Currently Running", "Coming Soon"]), Movie.movie_id.not_in(favorite_ids))
        .options(selectinload(Movie.movie_roles).selectinload(MovieRole.person), selectinload(Movie.showtimes))
        .order_by(Movie.movie_id)
    ).all()
    basis = "favorites" if favorites else "catalog"
    if not movies:
        return RecommendationResponse(basis=basis, recommendations=[])

    profile, catalog = recommendation_context(favorites, movies)
    result = recommend_movies(
        profile["genre_counts"], catalog, theme_counts=profile["theme_counts"],
        series_interests=profile["series_interests"],
        credit_interests=profile["credit_interests"], story_keywords=profile["story_keywords"],
        favorite_connections=profile["favorite_connections"],
    )
    by_id = {movie.movie_id: movie for movie in movies}
    favorite_titles = {f"favorite_{index}": movie.title for index, movie in enumerate(favorites, start=1)}
    seen = set()
    recommendations = []
    for item in result.recommendations:
        if item.movie_id not in by_id or item.movie_id in seen:
            raise RecommendationError("The recommendation provider returned invalid movie choices. Please try again.", 502)
        seen.add(item.movie_id)
        reason = item.reason.strip()
        if favorites:
            if item.favorite_reference not in favorite_titles:
                raise RecommendationError("The recommendation provider returned an invalid favorite reference. Please try again.", 502)
            # Resolve the anonymous reference locally, so the cited title is a real favorite.
            reason = f'Inspired by your favorite "{favorite_titles[item.favorite_reference]}": {reason}'
        elif item.favorite_reference is not None:
            raise RecommendationError("The recommendation provider referenced a missing favorite. Please try again.", 502)
        recommendations.append(RecommendedMovie(movie=MovieSchema.from_movie(by_id[item.movie_id]), reason=reason))
    return RecommendationResponse(basis=basis, recommendations=recommendations)
