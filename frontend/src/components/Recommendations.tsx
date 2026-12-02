import { useEffect, useState } from "react";
import { messageOf } from "../api/client";
import { getRecommendations } from "../api/orders";
import MovieCard from "./MovieCard";
import type { RecommendationList } from "../types";

// Every request goes to Gemini, which is slow and rate limited, so each customer's picks are reused until they ask for new ones.
const cache = new Map<number, RecommendationList>();

export default function Recommendations({ userId }: { userId: number }) {
  const [picks, setPicks] = useState<RecommendationList | null>(() => cache.get(userId) ?? null);
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(false);
  const [round, setRound] = useState(0);

  useEffect(() => {
    if (round === 0 && cache.has(userId)) return;
    let cancelled = false;
    setLoading(true);
    setError("");
    getRecommendations()
      .then((p) => {
        cache.set(userId, p);
        if (!cancelled) setPicks(p);
      })
      .catch((e) => { if (!cancelled) setError(messageOf(e)); })
      .finally(() => { if (!cancelled) setLoading(false); });
    return () => { cancelled = true; };
  }, [userId, round]);

  const refresh = () => setRound((r) => r + 1);

  return (
    <section className="picks" aria-labelledby="picks-h" aria-busy={loading}>
      <div className="picks-head">
        <div>
          <h2 id="picks-h">Picked for you</h2>
          <p className="meta">
            {picks && !picks.basedOnFavorites
              ? "Tap ♡ on movies you like and these picks get more personal."
              : "Our AI picks these from the genres you've favorited."}
          </p>
        </div>
        <button type="button" className="btn btn-ghost btn-sm" disabled={loading} onClick={refresh}>
          {loading ? "Thinking…" : "New picks"}
        </button>
      </div>

      {error && (
        <p className="notice">
          {error} <button type="button" className="link-btn" onClick={refresh}>Try again</button>
        </p>
      )}
      {!picks && loading && <p className="notice">Finding movies you'll like…</p>}
      {picks && picks.picks.length === 0 && <p className="meta">You've already favorited everything we're showing!</p>}
      {picks && picks.picks.length > 0 && (
        <ul className="picks-grid">
          {picks.picks.map((p) => (
            <li key={p.movie.id}>
              <MovieCard movie={p.movie} />
              <p className="pick-why">{p.reason}</p>
            </li>
          ))}
        </ul>
      )}
    </section>
  );
}
