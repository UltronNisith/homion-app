/**
 * Darjeeling & Kalimpong Homestay API — DRAFT (v0.1.0).
 *
 * Minimal Node.js + Express API. Everything below is a stub: data lives
 * in memory, restarts wipe it, and DATABASE_URL is accepted but NOT used
 * yet — the Postgres schema in services/db/ is the next step. Do not
 * treat this as a production backend: there is no real auth (demo
 * accounts only), no validation beyond the basics, and no secrets.
 *
 * Run:  npm install && npm start        (listens on PORT, default 3000)
 * Health: GET /health -> { "status": "ok", "service": "homestay-api" }
 */
const express = require('express');

const app = express();
app.use(express.json());
// The Flutter web app is served from another origin (GitHub Pages), so
// the API answers cross-origin requests. Tighten this to the real
// frontend origin before any production use.
app.use((req, res, next) => {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type');
  res.setHeader('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
  if (req.method === 'OPTIONS') return res.sendStatus(204);
  next();
});

const PORT = process.env.PORT || 3000;
const DATABASE_URL = process.env.DATABASE_URL || null; // draft: unused

// ---- Stub data: matches the homestay as it really is planned ----
// 2 homes x 3 rooms, max 6 guests per home, one group at a time.
const rooms = [
  { id: 'darj-1', home: 'Darjeeling', name: 'Room 1', capacity: 2, status: 'ready' },
  { id: 'darj-2', home: 'Darjeeling', name: 'Room 2', capacity: 2, status: 'ready' },
  { id: 'darj-3', home: 'Darjeeling', name: 'Room 3', capacity: 2, status: 'ready' },
  { id: 'kal-1', home: 'Kalimpong', name: 'Room 1', capacity: 2, status: 'coming_soon' },
  { id: 'kal-2', home: 'Kalimpong', name: 'Room 2', capacity: 2, status: 'coming_soon' },
  { id: 'kal-3', home: 'Kalimpong', name: 'Room 3', capacity: 2, status: 'coming_soon' },
];
const enquiries = []; // { id, name, contact, home, guests, checkIn, checkOut, rooms, meals, notes, createdAt }
const bookings = []; // { id, enquiryId, roomIds, guestName, checkIn, checkOut, guests, status, createdAt }
const guests = []; // { id, name, home, dates, idType, createdAt }
const staff = [
  { id: 'staff-1', name: '[Resident host name]', role: 'Resident host / caretaker-cook', status: 'to_hire' },
  { id: 'staff-2', name: '[Part-time helper name]', role: 'Cleaner / laundry help', status: 'to_hire' },
];
const demoUsers = [
  { email: 'owner@homestay.demo', role: 'owner_admin' },
  { email: 'manager@homestay.demo', role: 'manager' },
  { email: 'helper@homestay.demo', role: 'helper' },
];

let nextId = 1;
const newId = (prefix) => `${prefix}-${nextId++}`;

function badRequest(res, message) {
  return res.status(400).json({ error: message });
}

// ---- Health ----
app.get('/health', (req, res) => {
  res.json({
    status: 'ok',
    service: 'homestay-api',
    version: '0.1.0',
    database: DATABASE_URL ? 'configured (draft: not connected)' : 'not configured (in-memory stub)',
  });
});

// ---- Rooms ----
app.get('/api/rooms', (req, res) => {
  const { home } = req.query;
  res.json(home ? rooms.filter((r) => r.home === home) : rooms);
});
app.get('/api/rooms/:id', (req, res) => {
  const room = rooms.find((r) => r.id === req.params.id);
  if (!room) return res.status(404).json({ error: 'Room not found.' });
  res.json(room);
});

// ---- Enquiries (register-interest form) ----
// POST /api/enquiries
//   { "name": "Asha", "contact": "9876543210", "home": "Darjeeling",
//     "guests": 2, "checkIn": "2027-02-05", "checkOut": "2027-02-07",
//     "rooms": 1, "meals": "Breakfast + dinner", "notes": "" }
// -> 201 { id, ...same fields, "createdAt" }
app.get('/api/enquiries', (req, res) => res.json(enquiries));
app.post('/api/enquiries', (req, res) => {
  const b = req.body || {};
  if (!b.name || typeof b.name !== 'string') {
    return badRequest(res, 'name is required.');
  }
  const guests = Number(b.guests);
  if (!Number.isInteger(guests) || guests < 1 || guests > 6) {
    return badRequest(res, 'guests must be 1–6 (max 6 per home).');
  }
  const roomsNeeded = Number(b.rooms || 1);
  if (!Number.isInteger(roomsNeeded) || roomsNeeded < 1 || roomsNeeded > 3) {
    return badRequest(res, 'rooms must be 1–3.');
  }
  const enquiry = {
    id: newId('enq'),
    name: b.name.trim(),
    contact: b.contact || '',
    home: b.home || 'Darjeeling',
    guests,
    checkIn: b.checkIn || '',
    checkOut: b.checkOut || '',
    rooms: roomsNeeded,
    meals: b.meals || 'Breakfast + dinner',
    notes: b.notes || '',
    createdAt: new Date().toISOString(),
  };
  enquiries.unshift(enquiry);
  res.status(201).json(enquiry);
});

// ---- Bookings ----
// POST /api/bookings
//   { "guestName": "Asha", "roomIds": ["darj-1"], "checkIn": "2027-02-05",
//     "checkOut": "2027-02-07", "guests": 2, "enquiryId": "enq-1" }
// -> 201 { id, ..., "status": "enquiry" }
app.get('/api/bookings', (req, res) => res.json(bookings));
app.post('/api/bookings', (req, res) => {
  const b = req.body || {};
  if (!b.guestName) return badRequest(res, 'guestName is required.');
  if (!Array.isArray(b.roomIds) || b.roomIds.length === 0) {
    return badRequest(res, 'roomIds must be a non-empty list.');
  }
  const unknown = b.roomIds.filter((id) => !rooms.some((r) => r.id === id));
  if (unknown.length > 0) {
    return badRequest(res, `Unknown rooms: ${unknown.join(', ')}.`);
  }
  const booking = {
    id: newId('bk'),
    enquiryId: b.enquiryId || null,
    roomIds: b.roomIds,
    guestName: b.guestName,
    checkIn: b.checkIn || '',
    checkOut: b.checkOut || '',
    guests: Number(b.guests) || 1,
    status: 'enquiry',
    createdAt: new Date().toISOString(),
  };
  bookings.unshift(booking);
  res.status(201).json(booking);
});

// ---- Guests (register) ----
app.get('/api/guests', (req, res) => res.json(guests));
app.post('/api/guests', (req, res) => {
  const b = req.body || {};
  if (!b.name) return badRequest(res, 'name is required.');
  const guest = {
    id: newId('guest'),
    name: b.name,
    home: b.home || '',
    dates: b.dates || '',
    idType: b.idType || '',
    createdAt: new Date().toISOString(),
  };
  guests.unshift(guest);
  res.status(201).json(guest);
});

// ---- Staff ----
app.get('/api/staff', (req, res) => res.json(staff));

// ---- Demo users / roles (draft only — no passwords, no tokens) ----
app.get('/api/users', (req, res) => res.json(demoUsers));

app.use((req, res) => res.status(404).json({ error: 'Not found.' }));

app.listen(PORT, () => {
  console.log(`homestay-api (draft) listening on :${PORT}`);
  if (!DATABASE_URL) {
    console.log('DATABASE_URL not set — running on in-memory stub data.');
  }
});
