import { useEffect, useState } from "react";
import { Link } from "react-router-dom";
import { messageOf } from "../api/client";
import { getOrders } from "../api/orders";
import { money } from "../format";
import { formatShowDate, isUpcoming, seatLabel } from "../showtimes";
import type { Order } from "../types";

export default function OrdersPage() {
  const [orders, setOrders] = useState<Order[] | null>(null);
  const [error, setError] = useState("");

  useEffect(() => {
    let cancelled = false;
    getOrders()
      .then((o) => { if (!cancelled) setOrders(o); })
      .catch((e) => { if (!cancelled) setError(messageOf(e)); });
    return () => { cancelled = true; };
  }, []);

  if (error) return <p className="notice notice-error" role="alert">{error}</p>;
  if (!orders) return <p className="notice">Loading your tickets…</p>;

  const byShowDate = (a: Order, b: Order) => a.date.localeCompare(b.date);
  const upcoming = orders.filter((o) => isUpcoming(o.date, o.time)).sort(byShowDate);
  const past = orders.filter((o) => !isUpcoming(o.date, o.time)).sort((a, b) => byShowDate(b, a));

  return (
    <div className="checkout">
      <h1>My tickets</h1>
      {orders.length === 0 ? (
        <div className="empty">
          <h2>No orders yet</h2>
          <p>When you book a movie, your tickets will show up here.</p>
          <Link className="btn" to="/">Browse movies</Link>
        </div>
      ) : (
        <>
          <OrderList title="Upcoming" orders={upcoming} empty="Nothing coming up. Time to pick a movie?" />
          {past.length > 0 && <OrderList title="Past" orders={past} past />}
        </>
      )}
    </div>
  );
}

function OrderList({ title, orders, empty, past }: { title: string; orders: Order[]; empty?: string; past?: boolean }) {
  return (
    <section aria-label={`${title} orders`}>
      <h2>{title}</h2>
      {orders.length === 0 ? <p className="meta">{empty}</p> : (
        <ul className={`stub-list${past ? " stub-list-past" : ""}`}>
          {orders.map((o) => <li key={o.id}><OrderStub order={o} /></li>)}
        </ul>
      )}
    </section>
  );
}

function OrderStub({ order }: { order: Order }) {
  const [y, m, d] = order.date.split("-").map(Number);
  const month = new Date(y, m - 1, d).toLocaleDateString("en-US", { month: "short" });
  return (
    <Link className="stub" to={`/orders/${order.id}`}>
      <span className="stub-date" aria-hidden="true">{month}<strong>{d}</strong></span>
      <span className="stub-body">
        <strong>{order.movieTitle}</strong>
        <span className="meta">{formatShowDate(order.date)} · {order.time} · Hall {order.hall}</span>
        <span className="meta">Seats {order.tickets.map((t) => seatLabel(t.seat)).join(", ")}</span>
      </span>
      <span className="stub-total">
        {money(order.total)}
        <span className="meta">Order {order.id}</span>
      </span>
    </Link>
  );
}
