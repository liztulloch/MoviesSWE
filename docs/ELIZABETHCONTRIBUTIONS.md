# Elizabeth Tulloch | Backend Engineering Contributions

**Project:** MoviesSWE | Cinema E-Booking Platform  
**Role:** Backend Developer  
**Technologies:** Python, FastAPI, MySQL, SQLAlchemy, Pydantic, JWT  
**Development Period:** September 2026 – December 2026

---

## Overview

MoviesSWE is a collaborative cinema e-booking application designed
to support movie browsing, customer accounts, showtime scheduling,
and promotional communications.

As a backend developer, I contributed to the design and implementation
of RESTful APIs, authentication, administrative movie scheduling,
and promotional email functionality.

My primary focus was translating application requirements into
backend services, implementing business logic, and integrating
API endpoints with relational database operations.

---

## Key Contributions

### 1. Authentication and Security

Implemented backend authentication functionality using FastAPI
and JSON Web Tokens (JWT).

**Key implementations:**
- Developed user login and logout API endpoints.
- Implemented JWT token generation and validation.
- Integrated password hashing and verification.
- Added account-status validation during authentication.
- Created reusable FastAPI dependencies for authenticated requests.
- Implemented HTTP error handling for invalid credentials and tokens.

**Technologies:** Python, FastAPI, JWT, SQLAlchemy

**Engineering Concepts:**
- Authentication and authorization
- Token-based authentication
- Password security
- Dependency injection
- RESTful API design

---

### 2. Movie Management and Database Integration

Developed backend functionality for retrieving and managing
movie information.

**Key implementations:**
- Created REST API endpoints for movie retrieval.
- Implemented movie filtering and search functionality.
- Developed SQLAlchemy models representing movie-related entities.
- Created Pydantic schemas for API request and response validation.
- Integrated FastAPI routes with MySQL database operations.
- Organized backend code into routes, models, and schemas.

**Technologies:** Python, FastAPI, MySQL, SQLAlchemy, Pydantic

**Engineering Concepts:**
- Object-relational mapping (ORM)
- Relational database modeling
- Data validation
- API architecture
- Separation of concerns

---

### 3. Administrative Movie Scheduling

Implemented backend functionality for administrators to
manage movie showtimes and theater availability.

**Key implementations:**
- Developed endpoints for retrieving available theater time slots.
- Implemented administrative showtime creation.
- Added validation to prevent scheduling in the past.
- Implemented conflict detection for occupied time slots.
- Integrated database transactions with rollback handling.
- Automated the creation of seat-availability records
  when new showtimes are scheduled.

**Technologies:** Python, FastAPI, MySQL, SQLAlchemy

**Engineering Concepts:**
- Transaction management
- Scheduling algorithms
- Business-rule validation
- Relational data integrity
- Error handling

**Technical Highlight:**

The scheduling workflow validates theater availability before
creating a showtime and initializes associated seat records
as part of the database operation.

This required coordinating multiple related database entities
while enforcing scheduling constraints.

---

### 4. Promotional Email System

Developed backend functionality for creating promotions
and distributing promotional emails to subscribed customers.

**Key implementations:**
- Implemented promotion creation endpoints.
- Created promotion-related database models and schemas.
- Developed database queries to identify customers
  who opted into promotional communications.
- Integrated FastAPI background tasks for email distribution.
- Created a dedicated endpoint for sending existing promotions.
- Added validation for nonexistent promotion codes.
- Returned recipient counts for queued email operations.

**Technologies:** Python, FastAPI, MySQL, SQLAlchemy, BackgroundTasks

**Engineering Concepts:**
- Background task processing
- Database joins and filtering
- API endpoint design
- Separation of concerns
- User communication preferences

#### Design Decision: Separating Promotion Creation and Distribution

**Problem**

The original implementation coupled promotion creation
with promotional email distribution.

**Solution**

Refactored the implementation into two independent operations:

1. Create and store a promotion.
2. Send an existing promotion to subscribed customers.

**Benefits**
- Administrators can create promotions without immediately sending emails.
- Promotions can be distributed through a separate API operation.
- The responsibilities of promotion creation and email delivery
  are more clearly separated.

**Tradeoff**

FastAPI background tasks provide lightweight asynchronous
processing but do not provide the durability or retry guarantees
of a dedicated message queue.

---

## Collaborative Development

MoviesSWE was developed as a team software engineering project.

My contributions focused primarily on backend functionality,
including authentication, API development, relational database
integration, administrative scheduling, and promotional emails.

I also contributed to integrating these features into the
shared application through Git commits and pull requests.

---

## Selected Implementation Highlights

| Feature | Implementation |
|---------|----------------|
| Authentication | [JWT Authentication Commit](https://github.com/liztulloch/MoviesSWE/commit/6dfead1157ed0bedecf40bb4dd69d24208d98d8c) |
| Administrative Scheduling | [Scheduling Implementation](https://github.com/liztulloch/MoviesSWE/commit/e3c7da9c9177f7d4eb500d838c45f50ed1876958) |
| Promotional Email System | [Promotion Implementation](https://github.com/liztulloch/MoviesSWE/commit/0a42887a4bf041304633b80955b94bb8b51277a5) |
| Email Workflow Refactoring | [Separated Promotion Sending](https://github.com/liztulloch/MoviesSWE/commit/8089c6602fc79a19392ba02e9806631e6c5327b6) |

---

## Technical Skills Demonstrated

### Backend Development
- Python
- FastAPI
- RESTful API design
- Dependency injection
- Request and response validation

### Database Development
- MySQL
- SQLAlchemy ORM
- Relational data modeling
- Database transactions
- Query filtering and joins

### Authentication
- JSON Web Tokens (JWT)
- Password hashing and verification
- Authentication dependencies
- API error handling

### Software Engineering
- Modular backend architecture
- Separation of concerns
- Business logic implementation
- Collaborative Git workflows
- API integration
- Technical problem-solving

---

## Key Engineering Takeaways

Through MoviesSWE, I gained hands-on experience developing
backend functionality for a multi-feature web application.

The project strengthened my understanding of:

1. Designing REST APIs around application requirements.
2. Integrating backend services with relational databases.
3. Implementing authentication using JWT.
4. Managing database transactions and scheduling constraints.
5. Separating responsibilities across backend components.
6. Collaborating on a shared software engineering codebase.

---

## Repository

[View MoviesSWE on GitHub](https://github.com/liztulloch/MoviesSWE)

**Contributor:** [Elizabeth Tulloch](https://github.com/liztulloch)