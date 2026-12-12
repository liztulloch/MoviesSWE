# 🎬 MoviesSWE
### Cinema E-Booking Platform

A full-stack cinema e-booking application developed as a
collaborative software engineering project.

MoviesSWE provides a centralized platform for browsing movies,
viewing showtimes, managing customer accounts, selecting seats,
and completing movie ticket bookings.

The application also includes administrative functionality
for managing movies, scheduling showtimes, and creating
promotional campaigns.

---
---

## 📸 Application Screenshots

### 🎬 Movie Browsing

Browse currently running and upcoming movies.

![Movie Browsing](screenshots/Home_page.png)

### 🎟️ Seat Selection

View available seats and select tickets for a showtime.

![Seat Selection](screenshots/Booking_page.png)

### 🛠️ Admin Dashboard

Manage movie showtimes and theater scheduling.

![Admin Dashboard](screenshots/Admin_booking.png)

### Movie Info 
View full info about a movie, including viewing the trailer 

![Movie Info](screenshots/Movie_info.png)

---

## ✨ Features

### 🎟️ Customer Features
- Browse currently running and upcoming movies
- Search and filter available movies
- View movie showtimes and theater availability
- Create and manage customer accounts
- Authenticate using JWT-based sessions
- View theater seating arrangements
- Select seats and create booking drafts
- Manage saved payment information
- Receive account and booking notifications

### 🛠️ Administrative Features
- Manage movie information
- Schedule movie showtimes
- View available theater time slots
- Prevent conflicting showtime scheduling
- Create promotional offers
- Send promotional emails to subscribed customers

---

## 💻 Technology Stack

| Layer | Technologies |
|-------|-------------|
| Backend | Python, FastAPI |
| Database | MySQL |
| ORM | SQLAlchemy |
| Data Validation | Pydantic |
| Authentication | JWT, Password Hashing |
| Email | SMTP, FastAPI BackgroundTasks |
| Version Control | Git, GitHub |

---

## 🏗️ System Architecture

MoviesSWE follows a modular client-server architecture.

The frontend communicates with a FastAPI backend through
RESTful API endpoints.

The backend handles application business logic, authentication,
database operations, and email notifications.

### Backend Components

**API Routes**
- Handle incoming HTTP requests
- Validate request parameters
- Return structured API responses

**Services**
- Implement application business logic
- Coordinate booking and notification workflows
- Separate complex operations from API routes

**Database Models**
- Represent relational database entities
- Map Python objects to MySQL tables using SQLAlchemy

**Schemas**
- Validate incoming request data
- Define structured API responses using Pydantic

**Database**
- Stores customers, movies, showtimes, seats,
  bookings, and promotional information

---

## 📂 Project Structure

```text
MoviesSWE/
│
├── backend/
│   ├── src/
│   │   ├── Models/
│   │   ├── Routes/
│   │   ├── Services/
│   │   └── schemas/
│   │
│   ├── tests/
│   ├── requirements.txt
│   └── README.md
│
├── frontend/
│
├── database/
│   └── Schema.sql
│
└── README.md
```

---

## 🚀 Getting Started

### Prerequisites

Before running the application, install:

- Python 3.11+
- MySQL 8.0
- MySQL Workbench (recommended)
- Git

### 1. Clone the Repository

```bash
git clone https://github.com/liztulloch/MoviesSWE.git
cd MoviesSWE
```

### 2. Configure the Database

Open the following file in MySQL Workbench:

```text
database/Schema.sql
```

Execute the SQL script to create the database tables.

> **Warning:** The schema script drops and recreates tables.
> Running it against an existing database can delete data.

### 3. Set Up the Backend

```bash
cd backend

python3 -m venv .venv
source .venv/bin/activate

pip install -r requirements.txt
```

Configure the required environment variables.

For detailed configuration instructions, see:

[Backend Documentation](backend/README.md)

### 4. Start the Backend

From the `backend` directory:

```bash
uvicorn src.main:app --reload
```

The API will be available at:

http://127.0.0.1:8000

Interactive API documentation:

http://127.0.0.1:8000/docs

---

## 🔐 Authentication

MoviesSWE uses JWT-based authentication.

The backend supports:

- User login
- Password verification
- Authenticated API requests
- Session validation
- Logout and session invalidation
- Password-change session invalidation

Protected endpoints require a valid bearer token.

---

## 🎟️ Booking Workflow

The booking system coordinates several backend operations:

1. Retrieve available movie showtimes.
2. Display theater seating information.
3. Select tickets and seats.
4. Create a booking draft.
5. Validate seat availability.
6. Update the booking selection when necessary.
7. Complete the purchase workflow.
8. Send a booking notification.

Database transactions help maintain consistency
between related booking operations.

---

## 🧩 Software Design

The backend uses modular components to separate
HTTP routing, application logic, and data access.

### Facade Design Pattern

The booking workflow uses a Facade pattern.

`BookingFacade.book_movie()` coordinates:

- Purchase validation
- Order creation
- Ticket and seat processing
- Booking notifications

This provides a simplified interface for the purchase
route while keeping the underlying responsibilities
separated across services.

---

## 👩‍💻 Development Team

MoviesSWE was developed collaboratively as a
software engineering course project.

### Elizabeth Tulloch | Backend Developer

Primary contributions include:

- RESTful API development using Python and FastAPI
- JWT authentication and session functionality
- SQLAlchemy models and MySQL integration
- Movie retrieval and search endpoints
- Administrative showtime scheduling
- Scheduling conflict validation
- Promotional email functionality
- Background task integration

For a detailed breakdown of implementation work:

[Elizabeth's Backend Contributions](docs/ELIZABETH_CONTRIBUTIONS.md)

**GitHub:** [@liztulloch](https://github.com/liztulloch)

### Additional Contributors

See the repository's Git history and pull requests
for contributions from other team members.

---

## 🧪 Testing

The backend includes isolated unit tests for
selected functionality.

Run the test suite from the `backend` directory:

```bash
python -m unittest discover -s tests -v
```

Tests use isolated dependencies where applicable,
including in-memory databases and mocked services.

See the backend documentation for additional details.

---

## 📚 Documentation

- [Backend Setup and API Reference](backend/README.md)
- [Elizabeth's Contributions](docs/ELIZABETH_CONTRIBUTIONS.md)

---

## 📌 Project Status

MoviesSWE is an academic software engineering project.

The repository contains implemented backend features
alongside development and demonstration functionality.

Some workflows may require additional testing,
configuration, or production hardening before deployment.

---

## 🔗 Repository

[MoviesSWE on GitHub](https://github.com/liztulloch/MoviesSWE)