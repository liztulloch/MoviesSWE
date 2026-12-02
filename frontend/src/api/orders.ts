// Request fields match the backend schemas (Order_schema.py, Recommendation_schema.py).
import { request } from "./client";
import { toMovie } from "./movies";
import { toCardBody, toSavedCard } from "./profile";
import type { Order, PaymentMethod, PaymentQuote, PriceBreakdown, RecommendationList } from "../types";

// Decimals arrive as strings like "12.00". created_at is UTC but sent without a "Z", which would read as local time.
const toPrices = (raw: any): PriceBreakdown => ({
  subtotal: Number(raw.subtotal),
  promoCode: raw.promo_code ?? null,
  discount: Number(raw.discount_amount),
  taxRate: Number(raw.tax_rate),
  tax: Number(raw.tax),
  bookingFee: Number(raw.booking_fee),
  total: Number(raw.total),
});

const toOrder = (raw: any): Order => ({
  ...toPrices(raw),
  id: raw.booking_id,
  movieTitle: raw.movie_title,
  date: String(raw.show_date),
  time: raw.show_time,
  hall: raw.hall_number,
  tickets: raw.tickets
    .map((t: any) => ({ id: t.ticket_id, seat: t.seat_number, type: t.ticket_type, price: Number(t.price) }))
    .sort((a: { seat: number }, b: { seat: number }) => a.seat - b.seat),
  email: raw.checkout_email,
  paymentRef: raw.payment_reference,
  cardBrand: raw.card_brand,
  cardLast4: raw.card_last4,
  createdAt: /(Z|[+-]\d\d:?\d\d)$/.test(raw.created_at) ? raw.created_at : `${raw.created_at}Z`,
  emailSent: Boolean(raw.confirmation_email_sent),
});

export async function getPaymentQuote(draftId: number, promoCode?: string): Promise<PaymentQuote> {
  const query = promoCode ? `?promo_code=${encodeURIComponent(promoCode)}` : "";
  const raw = await request<any>(`/booking-drafts/${draftId}/payment${query}`);
  return { ...toPrices(raw), savedCards: raw.saved_cards.map(toSavedCard) };
}

// Safe to retry: the backend returns the same order if this draft was already paid for.
export async function purchase(draftId: number, method: PaymentMethod, promoCode?: string): Promise<Order> {
  const card = "savedCardId" in method ? { saved_card_id: method.savedCardId } : { new_card: toCardBody(method.newCard) };
  const raw = await request(`/booking-drafts/${draftId}/purchase`, {
    method: "POST",
    body: { ...card, promo_code: promoCode || null },
  });
  return toOrder(raw);
}

export async function getOrders(): Promise<Order[]> {
  return (await request<any[]>("/orders?limit=100")).map(toOrder);
}

export async function getOrder(id: number): Promise<Order> {
  return toOrder(await request(`/orders/${id}`));
}

export async function resendConfirmation(id: number): Promise<Order> {
  return toOrder(await request(`/orders/${id}/confirmation-email`, { method: "POST" }));
}

export async function getRecommendations(): Promise<RecommendationList> {
  const raw = await request<any>("/recommendations/me");
  return {
    basedOnFavorites: raw.basis === "favorites",
    picks: raw.recommendations.map((r: any) => ({ movie: toMovie(r.movie), reason: r.reason })),
  };
}
