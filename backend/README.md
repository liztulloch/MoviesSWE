# MoviesSWE Backend
### Cinema Booking REST API

The MoviesSWE backend is a Python-based REST API built
using FastAPI, SQLAlchemy, and MySQL.

It provides the application logic for movie management,
customer authentication, showtime scheduling, seat selection,
booking workflows, and promotional communications.

---

## 🛠️ Technology Stack

| Technology | Purpose |
|------------|---------|
| Python | Backend programming language |
| FastAPI | REST API framework |
| SQLAlchemy | Database ORM |
| MySQL | Relational database |
| Pydantic | Request and response validation |
| PyJWT | JWT authentication |
| pwdlib / Argon2 | Password hashing |
| cryptography | Sensitive data encryption |
| PyMySQL | MySQL database driver |
| Uvicorn | ASGI server |

---

## 📂 Backend Structure

```text
backend/
│
├── src/
│   ├── Models/
│   │   └── Database models
│   │
│   ├── Routes/
│   │   └── API endpoints
│   │
│   ├── Services/
│   │   └── Application business logic
│   │
│   ├── schemas/
│   │   └── Request and response schemas
│   │
│   └── Database.py
│
├── tests/
├── requirements.txt
└── README.md
```

### Architecture

The backend separates responsibilities across
multiple application layers.

**Routes**

Handle HTTP requests, dependencies, and responses.

**Services**

Implement business logic and coordinate workflows.

**Models**

Represent database entities using SQLAlchemy.

**Schemas**

Validate API input and structure API output.

**Database**

Manages database connections and sessions.

---

## 🚀 Local Setup

### Requirements

- Python 3.11 or newer
- MySQL 8.0
- pip
- Git

Python 3.12 has been used during development.

### 1. Create a Virtual Environment

From the `backend` directory:

```bash
python3 -m venv .venv
```

Activate it on macOS or Linux:

```bash
source .venv/bin/activate
```

### 2. Install Dependencies

```bash
pip install -r requirements.txt
```

### 3. Configure MySQL

From the repository root, open:

```text
database/Schema.sql
```

Execute the script using MySQL Workbench.

The database is named:

```text
cinema_booking
```

> **Warning:** The schema script drops and recreates
> database tables. Do not run it against data you need
> to preserve.

### 4. Configure Environment Variables

The application reads its database connection
from the `DATABASE_URL` environment variable.

Example:

```bash
export DATABASE_URL="mysql+pymysql://USER:PASSWORD@localhost:3306/cinema_booking"
```

Replace `USER` and `PASSWORD` with your
local MySQL credentials.

Additional secrets required by authentication
and email functionality must be configured
for those features to work.

Never commit real credentials, API keys,
JWT secrets, or encryption keys to Git.

### 5. Start the API

Run from the `backend` directory:

```bash
uvicorn src.main:app --reload
```

The API will start at:

http://127.0.0.1:8000

### 6. Open API Documentation

FastAPI automatically generates interactive
OpenAPI documentation.

Swagger UI:

http://127.0.0.1:8000/docs

---

## 🔌 API Overview

The following endpoints represent key
application functionality.

### Movie Management

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/movies/currently-running` | Retrieve current movies |
| GET | `/movies/coming-soon` | Retrieve upcoming movies |
| GET | `/movies/search` | Search movies by name |
| GET | `/movies/{movie_id}/showtimes` | Retrieve movie showtimes |

### Theater Seating

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/showtimes/{showtime_id}/seats` | Retrieve a showtime's seat map |

### Booking Drafts

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/booking-drafts` | Create a booking draft |
| GET | `/booking-drafts/{draft_id}` | Retrieve a booking draft |
| PUT | `/booking-drafts/{draft_id}` | Update tickets and seats |

### Saved Payment Cards

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/user/cards` | Save a payment card |
| PUT | `/user/cards/{card_id}` | Update a saved card |
| DELETE | `/user/cards/{card_id}` | Remove a saved card |

For authentication, administration, and other
routes, refer to the generated OpenAPI documentation.

---

## 🔐 Authentication and Sessions

The backend uses JWT-based authentication
with database-backed sessions.

### Login

After successful authentication:

1. User credentials are validated.
2. Password verification is performed.
3. A database session is created.
4. A signed JWT is issued.

The JWT contains a session identifier.

### Authenticated Requests

Protected endpoints require:

```http
Authorization: Bearer <access_token>
```

The backend validates the token and its
associated session.

### Session Invalidation

- Logout invalidates the current session.
- Password changes invalidate the user's sessions.
- Password resets invalidate existing sessions.
- Expired sessions are rejected.

Session expiration timestamps are stored in UTC.

### Expired Session Cleanup

Expired database sessions can be removed using:

```sql
DELETE FROM cinema_booking.UserSession
WHERE expires_at <= UTC_TIMESTAMP();
```

---

## 🎬 Showtime Scheduling

Administrative scheduling functionality supports:

- Checking available theater time slots
- Creating movie showtimes
- Validating scheduling dates
- Detecting occupied time slots
- Creating associated seat-availability records

### Scheduling Workflow

1. Receive a showtime scheduling request.
2. Validate the requested date and time.
3. Check theater availability.
4. Reject conflicting scheduling requests.
5. Create the showtime record.
6. Initialize associated seat records.
7. Commit the database transaction.

If an operation fails, the transaction
can be rolled back.

### Design Considerations

Scheduling requires coordination between
movies, theaters, showtimes, and seats.

Availability checks help prevent conflicting
bookings, while database transactions maintain
consistency across related records.

---

## 🎟️ Booking Drafts

The booking draft system allows customers
to select tickets and seats before purchase.

### Create a Booking Draft

```http
POST /booking-drafts
```

Example request:

```json
{
  "showtime_id": 12,
  "adult": 2,
  "child": 1,
  "senior": 0,
  "show_seat_ids": [101, 102, 103]
}
```

The backend validates:

- Ticket quantities
- Selected seat count
- Seat availability
- Showtime and theater consistency
- Conflicting reservations

Ticket and seat selection are created
within the same transaction.

### Update a Booking Draft

```http
PUT /booking-drafts/{draft_id}
```

Include the draft access token:

```http
X-Booking-Token: <booking_token>
```

Example:

```json
{
  "adult": 1,
  "child": 1,
  "senior": 0,
  "show_seat_ids": [104, 105]
}
```

A successful update replaces the ticket
and seat selection.

If validation fails, the transaction
rolls back and preserves the previous selection.

---

## 💳 Saved Payment Cards

The backend supports customer payment-card
management through authenticated endpoints.

### Supported Operations

- Add a saved card
- Update an existing card
- Remove a saved card
- Retrieve masked card information

### Validation

Card validation includes:

- 13–19 digit card numbers
- Luhn checksum validation
- Expiration-date validation
- Customer ownership checks
- Maximum saved-card limits

Sensitive card numbers are encrypted
before database storage.

API responses omit full card numbers
and encrypted values.

### Account Notifications

Card modifications trigger account-update
notification emails after the database
transaction commits.

Email delivery failures do not undo
successful card changes.

> This is demonstration functionality.
> It should not be treated as a production
> payment-processing integration.

---

## 📧 Promotional Email System

The promotional email system allows
administrators to create promotions and
send them to subscribed customers.

### Promotion Creation

Promotion creation stores promotion
information in the database.

### Promotion Distribution

A separate endpoint handles sending
an existing promotion.

```http
POST /admin/promotions/{promo_code}/send
```

### Distribution Workflow

1. Retrieve the promotion by code.
2. Validate that the promotion exists.
3. Query customers who opted into emails.
4. Collect eligible recipient addresses.
5. Queue email tasks using FastAPI BackgroundTasks.
6. Return the queued recipient count.

### Design Decision

Promotion creation and email distribution
are separate operations.

This allows administrators to create
promotions without automatically sending them.

FastAPI BackgroundTasks provide lightweight
background processing but do not guarantee
durable delivery or automatic retries.

---

## 🧩 Booking Facade

The backend demonstrates the Facade
software design pattern.

### Purpose

The booking workflow involves several
related responsibilities:

- Purchase validation
- Order persistence
- Ticket and seat processing
- Booking notifications

Instead of requiring the API route to
coordinate each subsystem independently,
the application uses a Booking Facade.

### Implementation

**Purchase Route**

```text
src/Routes/Order_routes.py
```

Calls the facade to complete a purchase.

**Booking Facade**

```text
src/Services/booking_facade.py
```

Coordinates the booking workflow.

**Order Service**

```text
src/Services/order_service.py
```

Handles purchase validation and persistence.

**Notification Service**

```text
src/Services/order_notification_service.py
```

Handles confirmation notifications
after the database commit.

### Benefits

- Simplifies the purchase API
- Separates business responsibilities
- Reduces direct coupling between the route
  and individual booking subsystems
- Improves code organization

---

## 🧪 Testing

The backend includes isolated tests
for selected functionality.

### Run Tests

From the `backend` directory:

```bash
python -m unittest discover -s tests -v
```

### Test Isolation

Some tests use:

- In-memory SQLite databases
- Temporary test secrets
- Mocked email delivery

These tests do not require the live
MySQL database.

### Testing Limitations

Not every application workflow has
complete automated test coverage.

Additional integration and concurrency
testing would strengthen the project.

---

## 🩺 Troubleshooting

### Database Authentication Error

```text
pymysql.err.OperationalError (1045)
```

Verify:

- MySQL is running
- Database credentials are correct
- `DATABASE_URL` is configured properly
- The database exists

### Module Import Error

```text
ModuleNotFoundError
```

Ensure the server is started from
the `backend` directory:

```bash
uvicorn src.main:app --reload
```

### No Movies Returned

Some movie queries return an empty list
when no records match the request.

The response may include:

```http
X-Message: No movies found
```

---

## 🔒 Security Considerations

This project demonstrates several
backend security concepts:

- Password hashing
- JWT authentication
- Database-backed sessions
- Request validation
- Sensitive-data encryption
- Authenticated API access

Before production deployment, the
application would require additional
security review and hardening.

In particular:

- Secrets must be managed securely.
- Administrative routes require verified authorization.
- Booking concurrency should be tested.
- Sensitive payment information requires
  appropriate security controls.
- Email delivery should have reliable
  failure handling and monitoring.

---

## 👩‍💻 Backend Contributions

### Elizabeth Tulloch

Contributed to:

- REST API development
- Authentication functionality
- Database integration
- Movie retrieval and search
- Administrative scheduling
- Promotional email workflows

For detailed implementation information:

[Elizabeth's Contributions](../docs/ELIZABETH_CONTRIBUTIONS.md)

---

## 📚 Additional Resources

- ../README.md
- https://fastapi.tiangolo.com/
- [SQLAlchemy Documentation](https://docs.sqlalchemy.org/)

---

## 📌 Project Notes

MoviesSWE was developed as a collaborative
academic software engineering project.

The backend demonstrates REST API development,
relational database integration, authentication,
transactional operations, and modular
application architecture.