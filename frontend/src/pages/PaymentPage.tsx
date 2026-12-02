import { useEffect, useState, type FormEvent, type KeyboardEvent } from "react";
import { Link, Navigate, useNavigate } from "react-router-dom";
import { forgetSavedDraft, type DraftRef } from "../api/booking";
import { ApiError, messageOf } from "../api/client";
import { getPaymentQuote, purchase } from "../api/orders";
import Alert from "../components/Alert";
import CardFields from "../components/CardFields";
import FormField from "../components/FormField";
import OrderSummary from "../components/OrderSummary";
import { money } from "../format";
import { emptyCard, type PaymentQuote } from "../types";
import { useCheckout } from "../useCheckout";
import { cardErrors, expiryError, hasErrors, type CardErrors } from "../validation";

const seatsLink = (draft: DraftRef) => `/booking/${draft.movieId}?showtime=${draft.showtimeId}`;

export default function PaymentPage() {
  const { draft, summary, error } = useCheckout();
  const [quote, setQuote] = useState<PaymentQuote | null>(null);
  const [quoteError, setQuoteError] = useState("");

  // Waits for the checkout call, which is what moves a guest's draft onto the account the quote checks.
  useEffect(() => {
    if (!draft || !summary) return;
    let cancelled = false;
    getPaymentQuote(draft.id)
      .then((q) => { if (!cancelled) setQuote(q); })
      .catch((e) => { if (!cancelled) setQuoteError(messageOf(e)); });
    return () => { cancelled = true; };
  }, [draft, summary]);

  if (!draft) return <Navigate to="/checkout" replace />;
  const problem = error || quoteError;
  if (problem) {
    return (
      <div className="empty">
        <h2>We couldn't get your order ready to pay</h2>
        <p>{problem}</p>
        <Link className="btn" to={seatsLink(draft)}>Choose seats again</Link>
      </div>
    );
  }
  if (summary && !summary.checkoutEmail) return <Navigate to="/checkout" replace />;
  if (!summary || !quote) return <p className="notice">Loading your order…</p>;

  return (
    <div className="checkout">
      <Link to="/checkout" className="back">← Back to order summary</Link>
      <h1>Payment</h1>
      <OrderSummary summary={summary} prices={quote} />
      <PaymentForm draft={draft} quote={quote} onQuote={setQuote} email={summary.checkoutEmail!} />
    </div>
  );
}

interface FormProps {
  draft: DraftRef;
  quote: PaymentQuote;
  onQuote: (q: PaymentQuote) => void;
  email: string;
}

function PaymentForm({ draft, quote, onQuote, email }: FormProps) {
  const navigate = useNavigate();
  const firstUsable = quote.savedCards.find((c) => !expiryError(c.expiry));
  const [choice, setChoice] = useState<number | "new">(firstUsable?.id ?? "new");
  const [card, setCard] = useState(emptyCard);
  const [cardErrs, setCardErrs] = useState<CardErrors>({});
  const [promo, setPromo] = useState("");
  const [promoError, setPromoError] = useState("");
  const [formError, setFormError] = useState("");
  const [seatsGone, setSeatsGone] = useState(false);
  const [busy, setBusy] = useState(false);

  async function applyPromo(code: string) {
    setPromoError("");
    setBusy(true);
    try {
      onQuote(await getPaymentQuote(draft.id, code || undefined));
      setPromo("");
    } catch (err) {
      setPromoError(err instanceof ApiError && err.status === 400 ? "That code isn't valid or has expired." : messageOf(err));
    } finally {
      setBusy(false);
    }
  }

  // Enter in the promo box would otherwise submit the whole form and pay.
  function promoKey(e: KeyboardEvent<HTMLInputElement>) {
    if (e.key !== "Enter") return;
    e.preventDefault();
    if (promo.trim()) applyPromo(promo.trim());
  }

  async function pay(e: FormEvent) {
    e.preventDefault();
    setFormError("");
    if (choice === "new") {
      const errs = cardErrors(card);
      setCardErrs(errs);
      if (hasErrors(errs)) return;
    }
    setBusy(true);
    try {
      const method = choice === "new" ? { newCard: card } : { savedCardId: choice };
      const order = await purchase(draft.id, method, quote.promoCode ?? undefined);
      forgetSavedDraft();
      navigate(`/orders/${order.id}`, { replace: true, state: { order, justBooked: true } });
    } catch (err) {
      setSeatsGone(err instanceof ApiError && err.status === 409);
      setFormError(messageOf(err));
      setBusy(false);
    }
  }

  return (
    <form className="form" noValidate onSubmit={pay}>
      <fieldset className="form-section">
        <legend>Pay with</legend>
        {quote.savedCards.length > 0 ? (
          <div className="pay-options">
            {quote.savedCards.map((c) => {
              const expired = Boolean(expiryError(c.expiry));
              return (
                <label key={c.id} className="pay-tile" data-off={expired || undefined}>
                  <input type="radio" name="pay-with" checked={choice === c.id} disabled={expired}
                    onChange={() => setChoice(c.id)} />
                  <span className="pay-brand">{c.brand}</span>
                  <span className="pay-digits" aria-label={`ending in ${c.last4}`}>•••• {c.last4}</span>
                  <span className="meta">{c.cardholderName} · {expired ? "Expired" : `Exp. ${c.expiry}`}</span>
                </label>
              );
            })}
            <label className="pay-tile pay-tile-new">
              <input type="radio" name="pay-with" checked={choice === "new"} onChange={() => setChoice("new")} />
              <span className="pay-brand">+ New card</span>
              <span className="meta">Use a card that isn't saved</span>
            </label>
          </div>
        ) : (
          <p className="meta">
            You don't have a saved card yet, so enter one below. Cards you add in{" "}
            <Link to="/profile#cards">your profile</Link> show up here next time.
          </p>
        )}
        {choice === "new" && <CardFields value={card} onChange={setCard} errors={cardErrs} />}
      </fieldset>

      <fieldset className="form-section">
        <legend>Have a promo code? <span className="optional">(optional)</span></legend>
        {quote.promoCode ? (
          <p className="promo-on">
            <strong>{quote.promoCode}</strong> saves you {money(quote.discount)}.{" "}
            <button type="button" className="link-btn" disabled={busy} onClick={() => applyPromo("")}>Remove</button>
          </p>
        ) : (
          <div className="search-row">
            <FormField label="Promo code" maxLength={20} autoComplete="off" value={promo} error={promoError}
              onChange={(e) => setPromo(e.target.value.toUpperCase())} onKeyDown={promoKey} />
            <button type="button" className="btn" disabled={busy || !promo.trim()} onClick={() => applyPromo(promo.trim())}>
              Apply
            </button>
          </div>
        )}
      </fieldset>

      {formError && (
        <Alert kind="error">
          {formError} {seatsGone && <Link to={seatsLink(draft)}>Choose seats again</Link>}
        </Alert>
      )}
      <p className="form-note">
        Tickets go to <strong>{email}</strong>. This is a demo checkout, so no real money is charged.
      </p>
      <button type="submit" className="btn btn-primary btn-block" disabled={busy}>
        {busy ? "Processing…" : `Pay ${money(quote.total)}`}
      </button>
    </form>
  );
}
