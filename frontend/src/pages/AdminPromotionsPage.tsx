import { useState, type ChangeEvent, type FormEvent } from "react";
import { Link } from "react-router-dom";
import { addPromotion, sendPromotion } from "../api/admin";
import { ApiError, messageOf } from "../api/client";
import Alert, { type Notice } from "../components/Alert";
import ConfirmDialog from "../components/ConfirmDialog";
import FormField, { RequiredNote } from "../components/FormField";
import { formatShowDate, toIso } from "../showtimes";
import type { Promotion } from "../types";
import { hasErrors, required } from "../validation";

const EMPTY = { code: "", discount: "", subject: "", description: "", expires: "" };
type PromoForm = typeof EMPTY;
type Errors = Partial<Record<keyof PromoForm, string>>;
type Pending = { kind: "add"; promo: Promotion } | { kind: "send"; code: string } | null;

// Same rules as PromotionCreate on the backend.
function validate(f: PromoForm): Errors {
  const discount = Number(f.discount);
  return {
    code: /^[A-Za-z0-9_-]{3,20}$/.test(f.code.trim()) ? "" : "Use 3–20 letters, numbers, - or _.",
    discount: f.discount && discount > 0 && discount <= 100 ? "" : "Enter a percentage from 1 to 100.",
    subject: required(f.subject, "Email subject"),
    description: required(f.description, "Description"),
    expires: !f.expires ? "Choose an expiration date." : f.expires < toIso(new Date()) ? "The date can't be in the past." : "",
  };
}

export default function AdminPromotionsPage() {
  const [form, setForm] = useState<PromoForm>(EMPTY);
  const [errors, setErrors] = useState<Errors>({});
  const [created, setCreated] = useState<Promotion[]>([]);
  const [sent, setSent] = useState<string[]>([]);
  const [sendCode, setSendCode] = useState("");
  const [sendError, setSendError] = useState("");
  const [pending, setPending] = useState<Pending>(null);
  const [busy, setBusy] = useState(false);
  const [notice, setNotice] = useState<Notice | null>(null);

  const set = (key: keyof PromoForm) =>
    (e: ChangeEvent<HTMLInputElement | HTMLTextAreaElement>) => setForm({ ...form, [key]: e.target.value });

  function review(e: FormEvent) {
    e.preventDefault();
    const errs = validate(form);
    setErrors(errs);
    if (hasErrors(errs)) return;
    const promo = { ...form, code: form.code.trim().toUpperCase(), discount: Number(form.discount) };
    setPending({ kind: "add", promo });
  }

  function askToSend(code: string) {
    setSendError("");
    if (!code.trim()) return setSendError("Enter a promo code.");
    setPending({ kind: "send", code: code.trim().toUpperCase() });
  }

  // Errors close the dialog and show next to the field they belong to.
  async function confirm() {
    if (!pending) return;
    setBusy(true);
    setNotice(null);
    try {
      if (pending.kind === "add") {
        await addPromotion(pending.promo);
        setCreated((list) => [pending.promo, ...list]);
        setForm(EMPTY);
        setNotice({ kind: "success", text: `${pending.promo.code} was added. Nobody has been emailed yet; send it below when you're ready.` });
      } else {
        const count = await sendPromotion(pending.code);
        setSent((list) => [...list, pending.code]);
        setSendCode("");
        setNotice({
          kind: "success",
          text: count
            ? `${pending.code} is on its way to ${count} subscribed customer${count === 1 ? "" : "s"}.`
            : "No customers are subscribed to promotions, so no emails went out.",
        });
      }
    } catch (err) {
      const status = err instanceof ApiError ? err.status : 0;
      if (pending.kind === "add" && status === 409) setErrors({ code: "A promotion with this code already exists." });
      else if (pending.kind === "send" && status === 404) setSendError(`There's no promotion with the code ${pending.code}.`);
      else setNotice({ kind: "error", text: messageOf(err) });
    } finally {
      setBusy(false);
      setPending(null);
    }
  }

  return (
    <div className="admin-page">
      <Link to="/admin" className="back">← Admin portal</Link>
      <h1>Manage Promotions</h1>
      {notice && <Alert kind={notice.kind}>{notice.text}</Alert>}

      <form className="form" noValidate onSubmit={review}>
        <fieldset className="form-section">
          <legend>Create a promotion</legend>
          <RequiredNote />
          <div className="form-grid">
            <FormField label="Promo code" required maxLength={20} placeholder="HOLIDAY25" value={form.code}
              onChange={(e) => setForm({ ...form, code: e.target.value.toUpperCase() })} error={errors.code} />
            <FormField label="Discount (% off)" required type="number" min={1} max={100} inputMode="decimal"
              value={form.discount} onChange={set("discount")} error={errors.discount} />
            <FormField className="span-2" label="Email subject" required maxLength={255}
              value={form.subject} onChange={set("subject")} error={errors.subject} />
            <div className="field span-2">
              <label htmlFor="promo-description">Description<span className="req" aria-hidden="true"> *</span></label>
              <textarea id="promo-description" rows={3} maxLength={2000} required value={form.description}
                onChange={set("description")} aria-invalid={errors.description ? true : undefined}
                aria-describedby={errors.description ? "promo-description-msg" : undefined} />
              {errors.description && <span id="promo-description-msg" className="field-error">{errors.description}</span>}
            </div>
            <FormField label="Expires on" required type="date" min={toIso(new Date())}
              value={form.expires} onChange={set("expires")} error={errors.expires} />
          </div>
        </fieldset>
        <div className="form-actions">
          <button type="submit" className="btn btn-primary">Review promotion</button>
        </div>
      </form>

      <section className="form-section" aria-labelledby="send-h">
        <h2 id="send-h">Send a promotion</h2>
        <p className="meta">Emails go only to customers who opted in to promotions.</p>
        {created.length > 0 && (
          <ul className="saved-cards">
            {created.map((p) => (
              <li key={p.code} className="saved-card">
                <span>
                  <strong>{p.code}</strong> · {p.discount}% off · until {formatShowDate(p.expires)}
                  <span className="meta">{p.subject}</span>
                </span>
                {sent.includes(p.code) ? <span className="hint-ok">Sent ✓</span> : (
                  <button type="button" className="btn btn-sm" onClick={() => askToSend(p.code)}>Send</button>
                )}
              </li>
            ))}
          </ul>
        )}
        <div className="search-row">
          <FormField label="Send an existing code" maxLength={20} value={sendCode} error={sendError}
            onChange={(e) => setSendCode(e.target.value.toUpperCase())} />
          <button type="button" className="btn" onClick={() => askToSend(sendCode)}>Send</button>
        </div>
      </section>

      <ConfirmDialog
        open={pending !== null}
        busy={busy}
        title={pending?.kind === "send" ? `Email ${pending.code} to customers?` : "Add this promotion?"}
        confirmLabel={pending?.kind === "send" ? "Yes, send the emails" : "Yes, add it"}
        onConfirm={confirm}
        onCancel={() => setPending(null)}
      >
        {pending?.kind === "add" && (
          <>
            <dl className="confirm-facts">
              <dt>Code</dt><dd>{pending.promo.code}</dd>
              <dt>Discount</dt><dd>{pending.promo.discount}% off</dd>
              <dt>Expires</dt><dd>{formatShowDate(pending.promo.expires)}</dd>
              <dt>Subject</dt><dd>{pending.promo.subject}</dd>
            </dl>
            <p className="meta">Promotions can't be edited or deleted once they're added.</p>
          </>
        )}
        {pending?.kind === "send" && (
          <p>Every customer subscribed to promotions gets this email right away. Sent emails can't be taken back.</p>
        )}
      </ConfirmDialog>
    </div>
  );
}
