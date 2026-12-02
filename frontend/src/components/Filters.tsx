import { GENRES } from "../types";
import { toIso } from "../showtimes";

interface Props {
  title: string;
  genre: string;
  date: string;
  onTitleChange: (v: string) => void;
  onGenreChange: (v: string) => void;
  onDateChange: (v: string) => void;
  onClear: () => void;
}

// Search box, genre dropdown, and show date picker on the home page.
// HomePage keeps the values and does the actual searching.
export default function Filters({ title, genre, date, onTitleChange, onGenreChange, onDateChange, onClear }: Props) {
  const active = title !== "" || genre !== "" || date !== "";
  return (
    <div className="filters" role="search">
      <label className="field field-grow">
        <span>Search by title</span>
        <input
          type="search"
          value={title}
          placeholder="Try “Orbit”"
          onChange={(e) => onTitleChange(e.target.value)}
        />
      </label>

      <label className="field">
        <span>Genre</span>
        <select value={genre} onChange={(e) => onGenreChange(e.target.value)}>
          <option value="">All genres</option>
          {GENRES.map((g) => (
            <option key={g} value={g}>{g}</option>
          ))}
        </select>
      </label>

      <label className="field">
        <span>Show date</span>
        <input type="date" value={date} min={toIso(new Date())} onChange={(e) => onDateChange(e.target.value)} />
      </label>

      {active && (
        <button type="button" className="btn btn-ghost" onClick={onClear}>
          Clear filters
        </button>
      )}
    </div>
  );
}
