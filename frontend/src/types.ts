// Shared types and fixed values used across the frontend.
export type MovieStatus = "CURRENTLY_RUNNING" | "COMING_SOON";

// What a movie looks like in the UI.
export interface Movie {
  id: number;
  title: string;
  genre: string;
  rating: string; // MPAA rating, e.g. "PG-13"
  description: string;
  posterUrl: string;
  trailerUrl: string;
  status: MovieStatus;
  cast?: string[];
  producers?: string[];
  director?: string;
  reviews?: string; // external reviews URL, e.g. Rotten Tomatoes
  trailerImage?: string;
  showtimes?: string[];
}

// Genre dropdown options on the home page.
export const GENRES = [
  "Action",
  "Adventure",
  "Animation",
  "Comedy",
  "Crime",
  "Drama",
  "Horror",
  "Romance",
  "Sci-Fi",
  "Thriller",
] as const;

export const MPAA_RATINGS = ["G", "PG", "PG-13", "R", "NC-17"] as const;

// Price of one ticket for each age group. The checkout summary uses the database prices.
export const TICKET_PRICES = { adult: 12, child: 8, senior: 9 } as const;
export type TicketType = keyof typeof TICKET_PRICES;
export type TicketCounts = Record<TicketType, number>;

// Showtimes, seats and checkout (Sprint 3)
export interface Showtime {
  id: number;
  movieId: number;
  hall: number; // the showroom number customers see
  date: string; // YYYY-MM-DD
  time: string; // "2:00 PM"
}

export interface ShowSeat {
  id: number; // show_seat_id: this seat for one showing, which is what bookings reserve
  number: number;
  status: string; // "Available", "Booked" or "Reserved"
}

export interface TicketLine {
  type: string;
  quantity: number;
  unitPrice: number;
  lineTotal: number;
}

export interface CheckoutSummary {
  movieTitle: string;
  date: string;
  time: string;
  hall: number;
  seats: number[];
  tickets: TicketLine[];
  subtotal: number;
  accountEmail: string;
  checkoutEmail: string | null;
}

// Orders and recommendations (final release)
export interface PriceBreakdown {
  subtotal: number;
  promoCode: string | null;
  discount: number;
  taxRate: number; // 0.07 = 7%
  tax: number;
  bookingFee: number;
  total: number;
}

export interface PaymentQuote extends PriceBreakdown {
  savedCards: SavedCard[];
}

export type PaymentMethod = { savedCardId: number } | { newCard: CardInput };

export interface OrderTicket {
  id: number;
  seat: number;
  type: string;
  price: number;
}

export interface Order extends PriceBreakdown {
  id: number;
  movieTitle: string;
  date: string;
  time: string;
  hall: number;
  tickets: OrderTicket[];
  email: string;
  paymentRef: string;
  cardBrand: string;
  cardLast4: string;
  createdAt: string;
  emailSent: boolean;
}

export interface Recommendation {
  movie: Movie;
  reason: string;
}

export interface RecommendationList {
  basedOnFavorites: boolean;
  picks: Recommendation[];
}

export interface Promotion {
  code: string;
  discount: number; // percent off
  subject: string;
  description: string;
  expires: string; // YYYY-MM-DD
}

// Accounts (Sprint 2)
export type Role = "customer" | "admin";

export interface SessionUser {
  id: number;
  firstName: string;
  lastName: string;
  email: string;
  role: Role;
}

export interface Address {
  street: string;
  city: string;
  state: string; // 2-letter code, e.g. "GA"
  zip: string;
}

export const EMPTY_ADDRESS: Address = { street: "", city: "", state: "", zip: "" };

// The full card number only exists while typing; once saved, only the last 4 come back.
export interface CardInput {
  cardholderName: string;
  number: string;
  expiry: string; // MM/YY
  billingAddress: Address;
}

export const emptyCard = (): CardInput => ({
  cardholderName: "",
  number: "",
  expiry: "",
  billingAddress: { ...EMPTY_ADDRESS },
});

export interface SavedCard {
  id: number;
  cardholderName: string;
  brand: string;
  last4: string;
  expiry: string;
  billingAddress: Address;
}

export const MAX_CARDS = 3;

export interface Profile {
  firstName: string;
  lastName: string;
  email: string;
  phone: string;
  receivePromotions: boolean;
  address: Address | null;
  cards: SavedCard[];
}
