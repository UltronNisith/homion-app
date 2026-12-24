# Database — draft

Postgres 16. Two migration files, run in order:

- `001_init.sql` — schema: `homes`, `rooms`, `users` (roles:
  `owner_admin`, `manager`, `helper`, `guest`), `enquiries`, `bookings`,
  `booking_rooms`, `guests`, `staff`. Rules in the schema: max 6 guests
  per home and per booking, 1–3 rooms per enquiry, checkout after
  check-in.
- `002_seed.sql` — seed data matching the plan: Darjeeling home (3 rooms,
  ready) and Kalimpong home (3 rooms, coming soon), the two staff roles
  to hire, the three demo users, and one demo enquiry. Safe to re-run.

Apply locally with `docker compose up` (the compose file mounts these
into the db container's init directory) or manually:

```sh
psql "$DATABASE_URL" -f services/db/001_init.sql
psql "$DATABASE_URL" -f services/db/002_seed.sql
```

The API in `services/api/` does **not** connect to this database yet —
that is the next step. `password_hash` is a placeholder column, left
NULL in the seed: never store plain-text passwords, and replace the
demo logins with real auth before any production use.
