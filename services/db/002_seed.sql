-- 002_seed.sql — seed data (draft / placeholder only).
-- Matches the homestay as planned: 2 homes, 3 rooms each, max 6 guests
-- per home, both homes coming soon. Staff and demo users are the same
-- demo accounts the Flutter app shows on its login screens.
-- Re-running this file is safe (ON CONFLICT DO NOTHING).

INSERT INTO homes (id, name, town, status, max_guests) VALUES
  ('darj', 'Darjeeling home', 'Darjeeling', 'coming_soon', 6),
  ('kal', 'Kalimpong home', 'Kalimpong', 'coming_soon', 6)
ON CONFLICT (id) DO NOTHING;

INSERT INTO rooms (id, home_id, name, capacity, status) VALUES
  ('darj-1', 'darj', 'Room 1', 2, 'ready'),
  ('darj-2', 'darj', 'Room 2', 2, 'ready'),
  ('darj-3', 'darj', 'Room 3', 2, 'ready'),
  ('kal-1', 'kal', 'Room 1', 2, 'coming_soon'),
  ('kal-2', 'kal', 'Room 2', 2, 'coming_soon'),
  ('kal-3', 'kal', 'Room 3', 2, 'coming_soon')
ON CONFLICT (id) DO NOTHING;

INSERT INTO staff (id, name, role, phone, status) VALUES
  ('staff-1', '[Resident host name]', 'Resident host / caretaker-cook', '', 'to_hire'),
  ('staff-2', '[Part-time helper name]', 'Cleaner / laundry help', '', 'to_hire')
ON CONFLICT (id) DO NOTHING;

-- Demo users only. password_hash is NULL on purpose: the Flutter app's
-- demo logins use PIN 1234 locally, and there is no server-side auth yet.
INSERT INTO users (id, email, display_name, role, password_hash) VALUES
  ('user-owner', 'owner@homestay.demo', 'Owner / Admin', 'owner_admin', NULL),
  ('user-manager', 'manager@homestay.demo', 'Manager (resident host)', 'manager', NULL),
  ('user-helper', 'helper@homestay.demo', 'Helper', 'helper', NULL)
ON CONFLICT (id) DO NOTHING;

-- One example enquiry, so the admin screens have something to show.
INSERT INTO enquiries (id, name, contact, home_id, guests, check_in, check_out, rooms_needed, meals, notes) VALUES
  ('enq-demo-1', 'Asha (demo)', '9876543210', 'darj', 2, '2027-02-05', '2027-02-07', 1, 'Breakfast + dinner', 'Demo enquiry — replace with real enquiries.')
ON CONFLICT (id) DO NOTHING;
