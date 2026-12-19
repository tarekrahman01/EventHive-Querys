# EventHive · Database Design & SQL Queries

**Batch 8 · Assignment 3 · PostgreSQL**

## Project Overview
EventHive is a PostgreSQL database for an event-booking platform. Organizers publish events, and attendees book tickets for them. The database answers practical organizer questions: who booked what, which events have never been booked, which tech events still have seats, and how much each popular event has earned.

## Design Considerations
- Three tables: `users`, `events`, `bookings`. Every table has an `id` primary key and automatic `created_at` / `updated_at` timestamps. `updated_at` is refreshed by a `BEFORE UPDATE` trigger.
- Roles and statuses use `CHECK` constraints instead of ENUM types, so allowed values are easy to change later.
- Event titles are **not** unique, because different events can share a title.
- `events.date` is `TIMESTAMPTZ`, so comparisons with a fixed Dhaka cutoff (`+06`) are correct on any server time zone.
- Money uses `NUMERIC(10,2)`, which is exact and always has two decimal places (never `FLOAT`).
- `available_seats` must stay between 0 and `total_seats`; a trigger defaults it to `total_seats` for a new event.
- `bookings.total_price` is a **snapshot** (tickets × price at booking time), so a later price change does not alter old totals.
- A user can book the same event more than once, so there is no `UNIQUE (event_id, attendee_id)`.
- Cancelling never deletes: the row stays with status `cancelled` and its seats are restored.
- An organizer cannot book their own event. This rule looks at another table, so a trigger enforces it (a `CHECK` cannot).
- Passwords are stored as hashes, never as plain text.

## Database Tables

### users
| Column | Type | Rules |
|---|---|---|
| id | INTEGER | PK, identity |
| name | VARCHAR(100) | NOT NULL |
| email | VARCHAR(255) | NOT NULL, UNIQUE |
| password | VARCHAR(255) | NOT NULL, hashed |
| role | VARCHAR(20) | NOT NULL, default `attendee`, `attendee` or `organizer` |
| created_at, updated_at | TIMESTAMPTZ | NOT NULL, default `NOW()` |

### events
| Column | Type | Rules |
|---|---|---|
| id | INTEGER | PK, identity |
| title | VARCHAR(200) | NOT NULL, not unique |
| description | TEXT | NOT NULL |
| category | VARCHAR(50) | NOT NULL |
| date | TIMESTAMPTZ | NOT NULL |
| location | VARCHAR(200) | NOT NULL |
| total_seats | INTEGER | NOT NULL, > 0 |
| available_seats | INTEGER | NOT NULL, 0 ≤ value ≤ total_seats, starts equal to total_seats |
| price | NUMERIC(10,2) | NOT NULL, ≥ 0 |
| organizer_id | INTEGER | FK → users(id), NOT NULL |
| created_at, updated_at | TIMESTAMPTZ | NOT NULL, default `NOW()` |

### bookings
| Column | Type | Rules |
|---|---|---|
| id | INTEGER | PK, identity |
| event_id | INTEGER | FK → events(id), NOT NULL |
| attendee_id | INTEGER | FK → users(id), NOT NULL |
| tickets_booked | INTEGER | NOT NULL, ≥ 1 |
| total_price | NUMERIC(10,2) | NOT NULL, ≥ 0, fixed at booking time |
| status | VARCHAR(20) | NOT NULL, default `confirmed`, `confirmed` or `cancelled` |
| created_at, updated_at | TIMESTAMPTZ | NOT NULL, default `NOW()` |

## Table Relationships

| Relationship | Forward | Reverse | Meaning |
|---|:---:|:---:|---|
| User organizes events | 1:N | N:1 | An organizer can run zero or more events. Each event has one organizer. |
| User makes bookings | 1:N | N:1 | A user can make zero or more bookings. Each booking belongs to one user. |
| Event receives bookings | 1:N | N:1 | An event can have zero or more bookings. Each booking is for one event. |
| Users ↔ Events (attendance) | M:N | M:N | A user can attend many events and an event can have many attendees. The `bookings` table sits in the middle and holds the extra data (tickets, price, status). |

## ERD
[EventHive ERD](https://drawsql.app/teams/tarek-rahman/diagrams/eventifly-api)

## queries.sql Explanation

### Query 1: INNER JOIN
Shows every booking with the attendee's name and the event's title. `bookings` is joined to `users` through `attendee_id` and to `events` through `event_id`. Foreign keys guarantee a match, so no booking is lost and cancelled ones are included. Ordered by booking ID.

### Query 2: NOT EXISTS
Finds events with no row in `bookings`. The status is deliberately not checked, because an event with only cancelled bookings still has booking history (event 106 is correctly excluded).

### Query 3: WHERE
Combines three conditions with `AND`: category is `tech`, `available_seats > 0`, and date is `>= '2027-02-01 09:00:00+06'`. `>=` includes the cutoff itself (event 103). Sorted by start time, then event ID.

### Query 4: GROUP BY and HAVING
`WHERE` removes cancelled bookings before grouping. `GROUP BY e.id` makes one group per event, which keeps events with the same title separate. `HAVING COUNT(b.id) > 2` removes groups with two or fewer confirmed bookings, since `HAVING` filters groups after the aggregates are calculated. Sorted by revenue (highest first), then event ID.

## Viva Video
