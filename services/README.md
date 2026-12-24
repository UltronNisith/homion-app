# Homestay services — containerised microservices draft

```
                    ┌──────────────────────────┐
                    │  Guest / staff browser   │
                    └────────────┬─────────────┘
                                 │ https
              ┌──────────────────┴──────────────────┐
              │                                     │
   ┌──────────▼──────────┐              ┌────────────▼────────────┐
   │  frontend (Flutter) │              │  api (Node + Express)   │
   │  static web build   │  REST/JSON   │  :3000  /health, /api/* │
   │  nginx :80          │─────────────▶│  in-memory stub data    │
   └─────────────────────┘              └────────────┬────────────┘
                                                     │ DATABASE_URL
                                                     │ (draft: unused)
                                          ┌──────────▼──────────┐
                                          │  db (Postgres 16)   │
                                          │  :5432  homestay     │
                                          │  001_init + 002_seed │
                                          └─────────────────────┘
```

## What's here

| Folder | What it is |
|---|---|
| `services/frontend/` | The existing Flutter app, as a static web build. `Dockerfile` (Flutter build → nginx) + `README.md`. |
| `services/api/` | Node.js + Express draft API. `server.js` (health, rooms, enquiries, bookings, guests, staff, demo users), `package.json`, `Dockerfile`, `README.md` with every endpoint's request/response shape. |
| `services/db/` | Postgres 16 draft: `001_init.sql` (homes, rooms, users/roles, enquiries, bookings, booking_rooms, guests, staff) and `002_seed.sql` (2 homes × 3 rooms, max 6 guests, demo staff + demo users + one demo enquiry). |
| `docker-compose.yml` (repo root) | Wires the three together: `frontend` :8080, `api` :3000 (healthcheck), `db` :5432 (healthcheck, `pgdata` volume, migrations mounted as init scripts). |

## Run it locally (draft)

```sh
docker compose up --build
# frontend http://localhost:8080 · api http://localhost:3000/health
# db      localhost:5432 (user homestay, db homestay)
docker compose down        # stops; add -v to wipe the database volume
```

Docker is not available in this VM, so the compose file was validated
by parsing its YAML (not by running it) — run `docker compose config`
on a machine with Docker before trusting it end to end. The API itself
was validated: `node --check server.js` passes and the server was run
locally with `npm install` — `GET /health`, `GET /api/rooms` and
`POST /api/enquiries` all answered as documented.

## Draft vs live — read this first

- **Live today:** the static Flutter web build, deployed by GitHub
  Actions (`.github/workflows/pages.yml`) to GitHub Pages at
  https://ultronnisith.github.io/homion-app/. It uses local-only
  storage (SharedPreferences) — no backend, no database.
- **Draft (this folder):** the microservices layout above. The API
  runs on in-memory stub data, `DATABASE_URL` is accepted but not
  connected, and nothing here is deployed anywhere.
- **Demo logins only:** guest login (name + phone/email, local only)
  and staff demo accounts (`owner@homestay.demo`,
  `manager@homestay.demo`, `helper@homestay.demo`, all PIN 1234).
  There is no real auth server yet.

## Next steps to make it real

1. Connect the API to Postgres (replace the in-memory arrays with
   queries against `services/db/`; keep the same endpoint shapes).
2. Real auth: hashed passwords (or an identity provider) for staff,
   and a guest token flow; delete the demo accounts and PIN 1234.
3. Secrets: move `POSTGRES_PASSWORD` and any API keys into a `.env`
   file / secret store — never commit them. The compose default
   password is a local-dev placeholder only.
4. Point the Flutter app at the API (replace local storage with
   `API_BASE_URL` calls) and deploy the three services (e.g. a small
   VPS or a managed Postgres + container host), then switch the live
   site off GitHub Pages only once the container stack is proven.
5. Fix CI: `flutter analyze` exits 1 on info-level lints — the
   workflow should run `flutter analyze --no-fatal-infos` (see the
   updated `.github/workflows/flutter.yml` in this repo; workflow
   files are added via the GitHub web UI).
