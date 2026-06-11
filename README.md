# Event Registration System API

A REST API-only Rails application for managing events and user registrations, built with Ruby on Rails 8 and SQLite.

No frontend — JSON endpoints only (`config.api_only = true`).

## Features

- **Create events** with name, total seats, and date (with validation)
- **Register users** for events with timestamp tracking
- **View events** with available seats and registration counts
- **Cancel registrations** with seat availability restored
- **Race condition protection** via database row locking and unique constraints
- **Sorting & filtering** — sort by date, filter upcoming events only

## Requirements

- Ruby 3.x
- Bundler

## Setup

```bash
bundle install
bin/rails db:create db:migrate
```

## Run Server

```bash
bin/rails server
```

Server runs at `http://localhost:3000`

## API Endpoints

### Create Event

```bash
POST /api/events
Content-Type: application/json

{
  "event": {
    "name": "Tech Meetup",
    "total_seats": 50,
    "event_date": "2026-07-15T18:00:00Z"
  }
}
```

**Rules:** Unique name, seats > 0, date must be in the future.

### List Events

```bash
GET /api/events
GET /api/events?upcoming_only=true
GET /api/events?sort=asc
GET /api/events?sort=desc
```

Response includes `available_seats` and `total_registrations` for each event.

### Get Single Event

```bash
GET /api/events/:id
```

### Register User

```bash
POST /api/events/:event_id/registrations
Content-Type: application/json

{
  "registration": {
    "user_name": "JamiRaza"
  }
}
```

**Rules:** Event must have seats, user cannot register twice (active registration).

### Cancel Registration

```bash
DELETE /api/events/:event_id/registrations/:id?user_name=JamiRaza
```

Cancelled users are excluded from active registrations; seat becomes available again.

## Error Responses

All errors return JSON:

```json
{
  "errors": ["Event is full. No seats available."]
}
```

## Run Tests

```bash
bin/rails db:test:prepare test
```

## Architecture Notes

- **SQLite** for persistent storage between runs
- **Partial unique index** on `(event_id, user_name)` where `status = 'active'` prevents duplicate active registrations
- Users can re-register after cancelling their previous registration
