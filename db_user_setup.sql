-- ─────────────────────────────────────────────────────────────
-- db_user_setup.sql
-- Run as MySQL root BEFORE creating the application database.
-- Creates a least-privilege user for the Flask app.
--
-- Usage:
--   mysql -u root -p < db_user_setup.sql
-- ─────────────────────────────────────────────────────────────

-- Create app user (adjust password before running!)
CREATE USER IF NOT EXISTS 'bus_user'@'localhost'
    IDENTIFIED BY 'CHANGE_THIS_STRONG_PASSWORD';

-- Grant only what the app needs — no DDL privileges
GRANT SELECT, INSERT, UPDATE, DELETE
    ON `online_bus_ticket_booking_system`.*
    TO 'bus_user'@'localhost';

-- Revoke any accidentally inherited privileges
REVOKE CREATE, DROP, ALTER, INDEX
    ON `online_bus_ticket_booking_system`.*
    FROM 'bus_user'@'localhost';

FLUSH PRIVILEGES;

SELECT
    User,
    Host,
    Select_priv,
    Insert_priv,
    Update_priv,
    Delete_priv,
    Create_priv,
    Drop_priv
FROM mysql.user
WHERE User = 'bus_user';
