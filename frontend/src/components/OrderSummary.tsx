import { formatShowDate, seatLabel } from "../showtimes";
import { money } from "../format";
import type { CheckoutSummary, PriceBreakdown } from "../types";

// Without prices (before the payment step) the table ends at the pre-tax total.
export default function OrderSummary({ summary, prices }: { summary: CheckoutSummary; prices?: PriceBreakdown }) {
  const ticketCount = summary.tickets.reduce((sum, t) => sum + t.quantity, 0);
  return (
    <section className="order" aria-label="Order summary">
      <h2>Order summary</h2>
      <dl>
        <dt>Movie</dt><dd>{summary.movieTitle}</dd>
        <dt>Showtime</dt><dd>{formatShowDate(summary.date)} · {summary.time} · Hall {summary.hall}</dd>
        <dt>Seats</dt><dd>{summary.seats.map(seatLabel).join(", ")}</dd>
        <dt>Tickets</dt><dd>{ticketCount}</dd>
      </dl>
      <table className="table">
        <thead>
          <tr><th scope="col">Ticket</th><th scope="col">Quantity</th><th scope="col">Price each</th><th scope="col">Subtotal</th></tr>
        </thead>
        <tbody>
          {summary.tickets.map((t) => (
            <tr key={t.type}><td>{t.type}</td><td>{t.quantity}</td><td>{money(t.unitPrice)}</td><td>{money(t.lineTotal)}</td></tr>
          ))}
        </tbody>
        <tfoot>
          {prices ? <PriceRows prices={prices} span={3} /> : (
            <tr><th scope="row" colSpan={3}>Total before tax</th><td>{money(summary.subtotal)}</td></tr>
          )}
        </tfoot>
      </table>
    </section>
  );
}

export function PriceRows({ prices, span = 1 }: { prices: PriceBreakdown; span?: number }) {
  const rows: [string, string][] = [["Subtotal", money(prices.subtotal)]];
  if (prices.discount > 0) rows.push([`Promo ${prices.promoCode}`, `−${money(prices.discount)}`]);
  rows.push([`Tax (${+(prices.taxRate * 100).toFixed(2)}%)`, money(prices.tax)]);
  rows.push(["Booking fee", money(prices.bookingFee)]);
  return (
    <>
      {rows.map(([label, value]) => (
        <tr key={label} className="price-row"><th scope="row" colSpan={span}>{label}</th><td>{value}</td></tr>
      ))}
      <tr className="price-total"><th scope="row" colSpan={span}>Total</th><td>{money(prices.total)}</td></tr>
    </>
  );
}
