# EventiFly — Database Design & SQL Queries

EventiFly is a PostgreSQL database project for an event-booking platform. Organizers can publish events, and attendees can book tickets. The database is designed to manage event information, ticket availability, booking records, and event revenue.

---

## Table of Contents

- [Project Overview](#project-overview)
- [Database Design](#database-design)
- [Design Considerations](#design-considerations)
- [Table Structure](#table-structure)
- [Table Relationships](#table-relationships)
- [Entity Relationship Diagram](#entity-relationship-diagram)
- [SQL Queries](#sql-queries)
- [Viva Video](#viva-video)

---

## Project Overview

The database contains three main tables:

- **users** — Stores user information and roles.
- **events** — Stores event details, organizer information, pricing, and seat availability.
- **bookings** — Stores ticket booking details, attendee information, payment snapshots, and booking status.

The database supports practical queries such as:

- Finding who booked which event.
- Identifying events that have never been booked.
- Finding upcoming tech events with available seats.
- Calculating confirmed bookings, tickets sold, and revenue for popular events.

---

## Database Design

### 1. Users Table

Stores information about attendees and organizers.

| Column | Data Type | Constraints |
|---|---|---|
| id | INTEGER | Primary Key, Identity |
| name | VARCHAR(100) | NOT NULL |
| email | VARCHAR(255) | NOT NULL, UNIQUE |
| password | VARCHAR(255) | NOT NULL, Hashed |
| role | VARCHAR(20) | NOT NULL, DEFAULT 'attendee', CHECK |
| created_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() |
| updated_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() |

### 2. Events Table

Stores event details created by organizers.

| Column | Data Type | Constraints |
|---|---|---|
| id | INTEGER | Primary Key, Identity |
| title | VARCHAR(200) | NOT NULL |
| description | TEXT | NOT NULL |
| category | VARCHAR(50) | NOT NULL |
| date | TIMESTAMPTZ | NOT NULL |
| location | VARCHAR(200) | NOT NULL |
| total_seats | INTEGER | NOT NULL, CHECK (> 0) |
| available_seats | INTEGER | NOT NULL, CHECK (0 to total_seats) |
| price | NUMERIC(10,2) | NOT NULL, CHECK (>= 0) |
| organizer_id | INTEGER | Foreign Key → users(id) |
| created_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() |
| updated_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() |

### 3. Bookings Table

Stores ticket booking information for events.

| Column | Data Type | Constraints |
|---|---|---|
| id | INTEGER | Primary Key, Identity |
| event_id | INTEGER | Foreign Key → events(id) |
| attendee_id | INTEGER | Foreign Key → users(id) |
| tickets_booked | INTEGER | NOT NULL, CHECK (>= 1) |
| total_price | NUMERIC(10,2) | NOT NULL, CHECK (>= 0) |
| status | VARCHAR(20) | NOT NULL, DEFAULT 'confirmed', CHECK |
| created_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() |
| updated_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() |

---

## Design Considerations

The database follows several important design decisions to maintain data integrity and consistency.

| Feature | Design Decision |
|---|---|
| Primary Keys | Every table has an automatically generated `id` primary key. |
| Timestamps | Every table includes `created_at` and `updated_at` columns. |
| Update Trigger | A `BEFORE UPDATE` trigger refreshes `updated_at`. |
| Roles & Statuses | `CHECK` constraints validate allowed values instead of ENUM types. |
| Event Titles | Event titles are not unique, allowing different events to share the same title. |
| Event Date | `TIMESTAMPTZ` handles time-zone-aware date comparisons. |
| Money | `NUMERIC(10,2)` stores monetary values accurately. |
| Seat Availability | A trigger initializes `available_seats` to `total_seats` for new events. |
| Booking Price | `total_price` stores a snapshot of the ticket price at booking time. |
| Multiple Bookings | A user can book the same event more than once. |
| Cancellation | Cancelled bookings remain in the database, and their seats are restored. |
| Own Event Booking | An organizer cannot book their own event. A trigger enforces this rule. |
| Password Security | Passwords are stored as hashes, never as plain text. |

---

## Table Relationships

| Relationship | Type | Description |
|---|---|---|
| Users → Events | One-to-Many (1:N) | One organizer can create multiple events. Each event belongs to one organizer. |
| Users → Bookings | One-to-Many (1:N) | One user can make multiple bookings. Each booking belongs to one attendee. |
| Events → Bookings | One-to-Many (1:N) | One event can receive multiple bookings. Each booking belongs to one event. |
| Users ↔ Events | Many-to-Many (M:N) | Users can attend multiple events, and events can have multiple attendees. The `bookings` table manages this relationship. |

---

## Entity Relationship Diagram

The ERD illustrates the database structure, including tables, columns, primary keys, foreign keys, and relationships.

**View the EventHive ERD:**

[Open EventHive Database Diagram](https://drawsql.app/teams/tarek-rahman/diagrams/eventifly-api)

---

## SQL Queries

The `queries.sql` file contains four SQL queries demonstrating different PostgreSQL concepts.

### Query 1 — INNER JOIN

**Purpose:** Retrieve every booking with the attendee's name and event title.

**How it works:**
- Joins `bookings` with `users` using `attendee_id`.
- Joins `bookings` with `events` using `event_id`.
- Returns booking information, attendee names, and event titles.
- Includes both confirmed and cancelled bookings.
- Orders the results by booking ID.

### Query 2 — NOT EXISTS

**Purpose:** Find events that have never been booked.

**How it works:**
- Uses `NOT EXISTS` to check whether a booking exists for each event.
- Returns only events with no matching row in the `bookings` table.
- Does not filter by booking status.

**Important:** An event with only cancelled bookings is still considered previously booked. Therefore, event 106 is correctly excluded.

### Query 3 — WHERE

**Purpose:** Find upcoming tech events that still have available seats.

**Conditions:**
- `category = 'tech'`
- `available_seats > 0`
- `date >= '2027-02-01 09:00:00+06'`

**How it works:**
- Uses `AND` to apply all three conditions.
- The `>=` operator includes events starting exactly at the cutoff time.
- Orders results by event date and then event ID.

**Important:** Event 103 is included because its date matches the cutoff.

### Query 4 — GROUP BY and HAVING

**Purpose:** Calculate booking statistics and revenue for events with more than two confirmed bookings.

**How it works:**
1. Uses `INNER JOIN` to connect the `events` and `bookings` tables.
2. Uses `WHERE` to exclude cancelled bookings before grouping.
3. Uses `GROUP BY e.id, e.title` to create a separate group for each event.
4. Uses aggregate functions:
   - `COUNT()` — Counts confirmed bookings.
   - `SUM(tickets_booked)` — Calculates total tickets sold.
   - `SUM(total_price)` — Calculates total revenue.
5. Uses `HAVING COUNT(b.id) > 2` to keep only events with more than two confirmed bookings.
6. Orders results by revenue in descending order, then by event ID.

**Important:** Grouping by event ID keeps events with the same title separate. `HAVING` filters groups after aggregate calculations.

---

## Viva Video

This section is reserved for the Assignment 3 viva video submission.

**Video Link:** Add your viva video link here.

---

## Technologies Used

- PostgreSQL
- SQL
- Database Triggers
- Primary and Foreign Keys
- JOINs and Subqueries
- Aggregate Functions
- Constraints and Data Integrity