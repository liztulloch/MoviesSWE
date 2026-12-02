import { useEffect, useState } from "react";
import { Link, useLocation, useParams } from "react-router-dom";
import { messageOf } from "../api/client";
import { getOrder, resendConfirmation } from "../api/orders";
import Alert from "../components/Alert";
import { PriceRows } from "../components/OrderSummary";
import { money } from "../format";
import { formatShowDate, seatLabel } from "../showtimes";
import type { Order } from "../types";

// The payment page passes the new order in, so the confirmation shows without a second request.
export default function OrderPage() {
  const id = Number(useParams().id);
  const state = useLocation().state as { order?: Order; justBooked?: boolean } | null;
  const [order, setOrder] = useState<Order | null>(state?.order?.id === id ? state.order : null);
  const [error, setError] = useState("");

  useEffect(() => {
    if (order?.id === id) return;
    let cancelled = false;
    getOrder(id)
      .then((o) => { if (!cancelled) setOrder(o); })
      .catch((e) => { if (!cancelled) setError(messageOf(e)); });
    return () => { cancelled = true; };
  }, [id, order]);

  if (error) {
    return (
      <div className="empty">
        <h2>We couldn't find that order</h2>
        <p>{error}</p>
        <Link className="btn" to="/orders">See my tickets</Link>
      </div>
    );
  }
  if (!order) return <p className="notice">Loading your order…</p>;

  return (
    <div className="checkout">
      <Link to="/orders" className="back">← My tickets</Link>
      {state?.justBooked ? (
        <header>
          <h1>You're all set!</h1>
          <p className="lead">Your seats are booked. Show this page or your email at the theater.</p>
        </header>
      ) : (
        <h1>Order {order.id}</h1>
      )}

      <Ticket order={order} />
      <EmailStatus order={order} onUpdate={setOrder} />

      <section className="order" aria-labelledby="receipt-h">
        <h2 id="receipt-h">Receipt</h2>
        <table className="table">
          <tbody>
            {order.tickets.map((t) => (
              <tr key={t.id}><td>Seat {seatLabel(t.seat)} · {t.type}</td><td>{money(t.price)}</td></tr>
            ))}
          </tbody>
          <tfoot><PriceRows prices={order} /></tfoot>
        </table>
        <p className="meta">
          Paid with {order.cardBrand === "Card" ? "a card" : order.cardBrand} ending in {order.cardLast4} on{" "}
          {new Date(order.createdAt).toLocaleString("en-US", { dateStyle: "medium", timeStyle: "short" })}
        </p>
        <p className="meta">Reference <code className="ref">{order.paymentRef}</code></p>
      </section>

      <div className="form-actions">
        <Link className="btn" to="/orders">See all my tickets</Link>
        <Link to="/">Browse more movies</Link>
      </div>
    </div>
  );
}

function Ticket({ order }: { order: Order }) {
  return (
    <article className="ticket" aria-label={`Tickets for ${order.movieTitle}`}>
      <div className="ticket-main">
        <p className="ticket-kicker">Hall {order.hall}</p>
        <h2>{order.movieTitle}</h2>
        <p className="ticket-when">{formatShowDate(order.date)} · {order.time}</p>
        <ul className="ticket-seats" aria-label="Seats">
          {order.tickets.map((t) => (
            <li key={t.id}><strong>{seatLabel(t.seat)}</strong>{t.type}</li>
          ))}
        </ul>
      </div>
      <div className="ticket-stub">
        <span>Admit</span>
        <strong>{order.tickets.length}</strong>
        <span>No. {order.id}</span>
      </div>
    </article>
  );
}

function EmailStatus({ order, onUpdate }: { order: Order; onUpdate: (o: Order) => void }) {
  const [sending, setSending] = useState(false);
  const [error, setError] = useState("");

  async function resend() {
    setSending(true);
    setError("");
    try {
      const updated = await resendConfirmation(order.id);
      if (!updated.emailSent) setError("It still didn't go through. Please try again in a few minutes.");
      onUpdate(updated);
    } catch (e) {
      setError(messageOf(e));
    } finally {
      setSending(false);
    }
  }

  if (order.emailSent) {
    return <Alert kind="success">A confirmation email was sent to <strong>{order.email}</strong>.</Alert>;
  }
  return (
    <Alert kind="info">
      Your order is confirmed, but we couldn't email it to <strong>{order.email}</strong> yet.{" "}
      <button type="button" className="link-btn" disabled={sending} onClick={resend}>
        {sending ? "Sending…" : "Send it again"}
      </button>
      {error && <span className="field-error"> {error}</span>}
    </Alert>
  );
}
