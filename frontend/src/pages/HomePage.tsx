import { useEffect, useState } from "react";
import { getMovies } from "../api/movies";
import type { Movie } from "../types";
import Filters from "../components/Filters";
import MovieSection from "../components/MovieSection";
import Recommendations from "../components/Recommendations";
import { useAuth } from "../context/AuthContext";

// Home page: search and filter bar, then movies split into "Currently running" and "Coming soon".
export default function HomePage() {
  const { user } = useAuth();
  const [title, setTitle] = useState("");
  const [genre, setGenre] = useState("");
  const [date, setDate] = useState("");
  const [movies, setMovies] = useState<Movie[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  // Ask the backend again whenever the search text, genre or date changes.
  useEffect(() => {
    let cancelled = false;
    setLoading(true);
    const timer = setTimeout(() => {
      getMovies({ title, genre, date })
        .then((data) => { if (!cancelled) { setMovies(data); setError(null); } })
        .catch((e: Error) => { if (!cancelled) setError(e.message); })
        .finally(() => { if (!cancelled) setLoading(false); });
    }, 250);
    return () => { cancelled = true; clearTimeout(timer); };
  }, [title, genre, date]);

  const clear = () => { setTitle(""); setGenre(""); setDate(""); };
  const filtering = title !== "" || genre !== "" || date !== "";

  // Split one list into the two home page sections using the status column from the DB.
  const running = movies.filter((m) => m.status === "CURRENTLY_RUNNING");
  const soon = movies.filter((m) => m.status === "COMING_SOON");

  return (
    <>
      <section className="hero">
        <h1>What's playing tonight?</h1>
        <p>Pick a movie, choose a showtime, and grab your seats.</p>
      </section>

      <Filters title={title} genre={genre} date={date}
        onTitleChange={setTitle} onGenreChange={setGenre} onDateChange={setDate} onClear={clear} />

      {/* Picks would get in the way of search results, so they only show on the plain home page. */}
      {user?.role === "customer" && !filtering && <Recommendations key={user.id} userId={user.id} />}

      {error && <p className="notice notice-error" role="alert">{error} Check that the backend is running.</p>}
      {loading && !error && <p className="notice">Loading movies…</p>}

      {/* Shown when the search or filter finds nothing */}
      {!loading && !error && movies.length === 0 && (
        <div className="empty">
          <h2>No movies match your search</h2>
          <p>Try a different title, genre or date.</p>
          <button type="button" className="btn" onClick={clear}>Clear filters</button>
        </div>
      )}

      {!error && (
        <>
          <MovieSection title="Currently running" movies={running} />
          <MovieSection title="Coming soon" movies={soon} />
        </>
      )}
    </>
  );
}
