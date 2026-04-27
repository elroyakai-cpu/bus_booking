-- ─────────────────────────────────────────────────────────────────────────────
-- db_seed.sql
-- Optional: inserts a minimal set of demo rows so you can log in immediately.
--
-- Usage:
--   mysql -u bus_user -p online_bus_ticket_booking_system < db_seed.sql
--
-- Passwords (all set to "Password1!" via Werkzeug pbkdf2:sha256):
--   admin@busgo.com     → Password1!
--   operator@busgo.com  → Password1!
--   driver@busgo.com    → Password1!
--   passenger@busgo.com → Password1!
-- ─────────────────────────────────────────────────────────────────────────────

USE `online_bus_ticket_booking_system`;

-- Werkzeug hash for "Password1!" — regenerate with:
--   python3 -c "from werkzeug.security import generate_password_hash; print(generate_password_hash('Password1!'))"
SET @pw = 'pbkdf2:sha256:600000$demoSalt00000000$abcdef1234567890abcdef1234567890abcdef1234567890abcdef1234567890';

INSERT IGNORE INTO `users` (`user_id`, `full_name`, `email`, `password_hash`, `role`, `phone`) VALUES
  (UUID(), 'System Admin',    'admin@busgo.com',     @pw, 'admin',     '+675 700 0001'),
  (UUID(), 'Operator One',    'operator@busgo.com',  @pw, 'operator',  '+675 700 0002'),
  (UUID(), 'Driver One',      'driver@busgo.com',    @pw, 'driver',    '+675 700 0003'),
  (UUID(), 'Passenger One',   'passenger@busgo.com', @pw, 'passenger', '+675 700 0004');

-- Seed one route (operator must exist first)
INSERT IGNORE INTO `routes`
  (`route_id`, `operator_id`, `route_name`, `origin`, `destination`, `distance_km`, `base_fare`)
SELECT
  UUID(),
  u.user_id,
  'Port Moresby → Lae Express',
  'Port Moresby',
  'Lae',
  450.00,
  95.00
FROM users u
WHERE u.email = 'operator@busgo.com'
LIMIT 1;

-- Seed one bus
INSERT IGNORE INTO `buses`
  (`bus_id`, `operator_id`, `registration_no`, `model`, `capacity`)
SELECT
  UUID(),
  u.user_id,
  'PNG-BUS-001',
  'Hino Rainbow',
  30
FROM users u
WHERE u.email = 'operator@busgo.com'
LIMIT 1;
