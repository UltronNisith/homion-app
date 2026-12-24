# Homestay API — draft endpoints

Base URL (local compose): `http://localhost:3000`. All responses are JSON.
Data is in-memory stub data only — restarts wipe it, and `DATABASE_URL`
is accepted but not connected yet.

| Method | Path | What it does | Body / response |
|---|---|---|---|
| GET | `/health` | Liveness check | `{ status: "ok", service: "homestay-api", version, database }` |
| GET | `/api/rooms` | List rooms (`?home=Darjeeling` filters) | `[{ id, home, name, capacity, status }]` — 6 rooms, 3 per home |
| GET | `/api/rooms/:id` | One room | Room object, or 404 `{ error }` |
| GET | `/api/enquiries` | List register-interest enquiries | `[{ id, name, contact, home, guests, checkIn, checkOut, rooms, meals, notes, createdAt }]` |
| POST | `/api/enquiries` | Save an enquiry | Body: `name` (required), `guests` 1–6 (required), `rooms` 1–3, `home`, `contact`, `checkIn`, `checkOut`, `meals`, `notes` → 201 with the created enquiry, or 400 `{ error }` |
| GET | `/api/bookings` | List bookings | `[{ id, enquiryId, roomIds, guestName, checkIn, checkOut, guests, status, createdAt }]` |
| POST | `/api/bookings` | Create a booking (status starts as `enquiry`) | Body: `guestName` (required), `roomIds` non-empty list of known room ids (required), `checkIn`, `checkOut`, `guests`, `enquiryId` → 201, or 400 |
| GET | `/api/guests` | Guest register | `[{ id, name, home, dates, idType, createdAt }]` |
| POST | `/api/guests` | Add a guest to the register | Body: `name` (required), `home`, `dates`, `idType` → 201, or 400 |
| GET | `/api/staff` | Staff list | `[{ id, name, role, status }]` — resident host + part-time helper, both `to_hire` |
| GET | `/api/users` | Demo users / roles (draft only) | `[{ email, role }]` — `owner@homestay.demo` (owner_admin), `manager@homestay.demo` (manager), `helper@homestay.demo` (helper). No passwords, no tokens. |

Rules enforced by the draft: max 6 guests per home, max 3 rooms per
booking enquiry, room ids must exist. Everything else (real auth,
payments, cancellation slabs, GST) is still a placeholder.
