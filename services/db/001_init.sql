-- 001_init.sql — Darjeeling & Kalimpong Homestay schema (draft).
-- Postgres 16. Run in order: 001_init.sql, then 002_seed.sql.
-- Tables mirror the app as it really is: 2 homes x 3 rooms, max 6 guests
-- per home, one group at a time. No real data yet — seed data is in
-- 002_seed.sql and is clearly marked as placeholder/demo.

CREATE TABLE IF NOT EXISTS homes (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  town TEXT NOT NULL CHECK (town IN ('Darjeeling', 'Kalimpong')),
  status TEXT NOT NULL DEFAULT 'coming_soon'
    CHECK (status IN ('coming_soon', 'open', 'closed')),
  max_guests INT NOT NULL DEFAULT 6 CHECK (max_guests <= 6),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS rooms (
  id TEXT PRIMARY KEY,
  home_id TEXT NOT NULL REFERENCES homes (id),
  name TEXT NOT NULL,
  capacity INT NOT NULL DEFAULT 2 CHECK (capacity > 0),
  status TEXT NOT NULL DEFAULT 'ready'
    CHECK (status IN ('ready', 'occupied', 'turnover', 'out_of_order', 'coming_soon')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS users (
  id TEXT PRIMARY KEY,
  email TEXT NOT NULL UNIQUE,
  display_name TEXT NOT NULL,
  -- owner_admin: full access. manager: operations + guests, no finance
  -- settings. helper: daily checklists only. guest: own enquiries only.
  role TEXT NOT NULL
    CHECK (role IN ('owner_admin', 'manager', 'helper', 'guest')),
  -- Draft only: password_hash is a placeholder column. Real auth (hashed
  -- passwords or an identity provider) must replace the demo logins
  -- before any production use. Never store a plain-text password here.
  password_hash TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS enquiries (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  contact TEXT NOT NULL DEFAULT '',
  home_id TEXT REFERENCES homes (id),
  guests INT NOT NULL CHECK (guests BETWEEN 1 AND 6),
  check_in DATE,
  check_out DATE,
  rooms_needed INT NOT NULL DEFAULT 1 CHECK (rooms_needed BETWEEN 1 AND 3),
  meals TEXT NOT NULL DEFAULT 'Breakfast + dinner',
  notes TEXT NOT NULL DEFAULT '',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bookings (
  id TEXT PRIMARY KEY,
  enquiry_id TEXT REFERENCES enquiries (id),
  guest_name TEXT NOT NULL,
  guests INT NOT NULL CHECK (guests BETWEEN 1 AND 6),
  check_in DATE NOT NULL,
  check_out DATE NOT NULL,
  status TEXT NOT NULL DEFAULT 'enquiry'
    CHECK (status IN ('enquiry', 'confirmed', 'checked_in', 'checked_out', 'cancelled')),
  advance_percent NUMERIC(5, 2) NOT NULL DEFAULT 50,
  total_amount_paise BIGINT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (check_out > check_in)
);

CREATE TABLE IF NOT EXISTS booking_rooms (
  booking_id TEXT NOT NULL REFERENCES bookings (id) ON DELETE CASCADE,
  room_id TEXT NOT NULL REFERENCES rooms (id),
  PRIMARY KEY (booking_id, room_id)
);

CREATE TABLE IF NOT EXISTS guests (
  id TEXT PRIMARY KEY,
  booking_id TEXT REFERENCES bookings (id),
  name TEXT NOT NULL,
  home_id TEXT REFERENCES homes (id),
  stay_dates TEXT NOT NULL DEFAULT '',
  id_type TEXT NOT NULL DEFAULT '',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS staff (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  role TEXT NOT NULL,
  phone TEXT NOT NULL DEFAULT '',
  status TEXT NOT NULL DEFAULT 'to_hire'
    CHECK (status IN ('to_hire', 'active', 'inactive')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_bookings_dates
  ON bookings (check_in, check_out);
CREATE INDEX IF NOT EXISTS idx_enquiries_home
  ON enquiries (home_id);
CREATE INDEX IF NOT EXISTS idx_rooms_home
  ON rooms (home_id);
