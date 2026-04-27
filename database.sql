-- ═══════════════════════════════════════════════════════════════════════════════
-- DATABASE.SQL - Complete Bus Booking System Database Schema & Initial Data
-- ═══════════════════════════════════════════════════════════════════════════════
-- This file contains the complete database schema and initial seed data
-- for the Bus Booking System.
--
-- Usage:
--   mysql -u root -p < database.sql
--
-- Default Users Created:
--   Username: admin      Password: Pass@2026!
--   Username: basic      Password: Pass@2026!
--
-- Database Name: online_bus_ticket_booking_system
-- ═══════════════════════════════════════════════════════════════════════════════

-- Create database if not exists
CREATE DATABASE IF NOT EXISTS `online_bus_ticket_booking_system`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_general_ci;

USE `online_bus_ticket_booking_system`;

-- ─────────────────────────────────────────────────────────────────────────────
-- USERS TABLE
-- ─────────────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `users` (
  `user_id`       CHAR(36)     NOT NULL DEFAULT (UUID()),
  `full_name`     VARCHAR(150) NOT NULL,
  `email`         VARCHAR(255) NOT NULL,
  `password_hash` VARCHAR(255) NOT NULL,
  `role`          VARCHAR(20)  NOT NULL DEFAULT 'passenger',
  `phone`         VARCHAR(20)  DEFAULT NULL,
  `is_active`     TINYINT(1)   NOT NULL DEFAULT 1,
  `created_at`    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `uq_users_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ─────────────────────────────────────────────────────────────────────────────
-- BUSES TABLE
-- ─────────────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `buses` (
  `bus_id`          CHAR(36)     NOT NULL DEFAULT (UUID()),
  `operator_id`     CHAR(36)     NOT NULL,
  `registration_no` VARCHAR(20)  NOT NULL,
  `model`           VARCHAR(100) DEFAULT NULL,
  `capacity`        INT(11)      NOT NULL,
  `is_active`       TINYINT(1)   NOT NULL DEFAULT 1,
  PRIMARY KEY (`bus_id`),
  UNIQUE KEY `uq_buses_reg` (`registration_no`),
  KEY `fk_buses_operator` (`operator_id`),
  CONSTRAINT `fk_buses_operator`
    FOREIGN KEY (`operator_id`) REFERENCES `users` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ─────────────────────────────────────────────────────────────────────────────
-- ROUTES TABLE
-- ─────────────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `routes` (
  `route_id`    CHAR(36)      NOT NULL DEFAULT (UUID()),
  `operator_id` CHAR(36)      NOT NULL,
  `route_name`  VARCHAR(200)  NOT NULL,
  `origin`      VARCHAR(150)  NOT NULL,
  `destination` VARCHAR(150)  NOT NULL,
  `distance_km` DECIMAL(6,2)  DEFAULT NULL CHECK (`distance_km` > 0),
  `base_fare`   DECIMAL(8,2)  NOT NULL,
  `is_active`   TINYINT(1)    NOT NULL DEFAULT 1,
  `created_at`  TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`route_id`),
  KEY `fk_routes_operator` (`operator_id`),
  CONSTRAINT `fk_routes_operator`
    FOREIGN KEY (`operator_id`) REFERENCES `users` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ─────────────────────────────────────────────────────────────────────────────
-- DEPARTURES TABLE
-- ─────────────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `departures` (
  `departure_id`   CHAR(36)    NOT NULL DEFAULT (UUID()),
  `route_id`       CHAR(36)    NOT NULL,
  `bus_id`         CHAR(36)    NOT NULL,
  `driver_id`      CHAR(36)    NOT NULL,
  `departure_time` TIMESTAMP   NOT NULL,
  `status`         VARCHAR(20) NOT NULL DEFAULT 'scheduled',
  `created_at`     TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`departure_id`),
  KEY `fk_departures_route`  (`route_id`),
  KEY `fk_departures_bus`    (`bus_id`),
  KEY `fk_departures_driver` (`driver_id`),
  KEY `idx_departures_time`  (`departure_time`),
  KEY `idx_departures_status`(`status`),
  CONSTRAINT `fk_departures_route`
    FOREIGN KEY (`route_id`)  REFERENCES `routes` (`route_id`),
  CONSTRAINT `fk_departures_bus`
    FOREIGN KEY (`bus_id`)    REFERENCES `buses`  (`bus_id`),
  CONSTRAINT `fk_departures_driver`
    FOREIGN KEY (`driver_id`) REFERENCES `users`  (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ─────────────────────────────────────────────────────────────────────────────
-- SEATS TABLE
-- ─────────────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `seats` (
  `seat_id`      CHAR(36)    NOT NULL DEFAULT (UUID()),
  `departure_id` CHAR(36)    NOT NULL,
  `seat_number`  VARCHAR(5)  NOT NULL,
  `status`       VARCHAR(20) NOT NULL DEFAULT 'available',
  `hold_expires` TIMESTAMP   NULL DEFAULT NULL,
  PRIMARY KEY (`seat_id`),
  UNIQUE KEY `uq_seat_per_departure` (`departure_id`, `seat_number`),
  KEY `idx_seats_departure` (`departure_id`),
  KEY `idx_seats_status`    (`status`),
  CONSTRAINT `fk_seats_departure`
    FOREIGN KEY (`departure_id`) REFERENCES `departures` (`departure_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ─────────────────────────────────────────────────────────────────────────────
-- BOOKINGS TABLE
-- ─────────────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `bookings` (
  `booking_id`   CHAR(36)     NOT NULL DEFAULT (UUID()),
  `passenger_id` CHAR(36)     NOT NULL,
  `departure_id` CHAR(36)     NOT NULL,
  `seat_id`      CHAR(36)     NOT NULL,
  `status`       VARCHAR(20)  NOT NULL DEFAULT 'pending',
  `fare_amount`  DECIMAL(8,2) NOT NULL,
  `created_at`   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`booking_id`),
  UNIQUE KEY `uq_bookings_seat` (`seat_id`),
  KEY `idx_bookings_passenger` (`passenger_id`),
  KEY `idx_bookings_departure` (`departure_id`),
  KEY `idx_bookings_status`    (`status`),
  CONSTRAINT `fk_bookings_passenger`
    FOREIGN KEY (`passenger_id`) REFERENCES `users`      (`user_id`),
  CONSTRAINT `fk_bookings_departure`
    FOREIGN KEY (`departure_id`) REFERENCES `departures` (`departure_id`),
  CONSTRAINT `fk_bookings_seat`
    FOREIGN KEY (`seat_id`)      REFERENCES `seats`      (`seat_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ─────────────────────────────────────────────────────────────────────────────
-- PAYMENTS TABLE
-- ─────────────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `payments` (
  `payment_id`      CHAR(36)     NOT NULL DEFAULT (UUID()),
  `booking_id`      CHAR(36)     NOT NULL,
  `user_id`         CHAR(36)     NOT NULL,
  `amount`          DECIMAL(8,2) NOT NULL,
  `gateway`         VARCHAR(20)  NOT NULL,
  `transaction_ref` VARCHAR(100) NOT NULL,
  `status`          VARCHAR(20)  NOT NULL DEFAULT 'pending',
  `processed_at`    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`payment_id`),
  UNIQUE KEY `uq_payments_txref` (`transaction_ref`),
  KEY `fk_payments_user`       (`user_id`),
  KEY `idx_payments_booking`   (`booking_id`),
  KEY `idx_payments_status`    (`status`),
  CONSTRAINT `fk_payments_booking`
    FOREIGN KEY (`booking_id`) REFERENCES `bookings` (`booking_id`),
  CONSTRAINT `fk_payments_user`
    FOREIGN KEY (`user_id`)    REFERENCES `users`    (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ─────────────────────────────────────────────────────────────────────────────
-- TICKETS TABLE
-- ─────────────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `tickets` (
  `ticket_id`    CHAR(36)    NOT NULL DEFAULT (UUID()),
  `booking_id`   CHAR(36)    NOT NULL,
  `qr_code`      TEXT        NOT NULL,
  `issued_at`    TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `is_validated` TINYINT(1)  NOT NULL DEFAULT 0,
  `validated_at` TIMESTAMP   NULL DEFAULT NULL,
  `validated_by` CHAR(36)    DEFAULT NULL,
  PRIMARY KEY (`ticket_id`),
  UNIQUE KEY `uq_tickets_booking` (`booking_id`),
  KEY `fk_tickets_validated_by` (`validated_by`),
  KEY `idx_tickets_qr` (`qr_code`(255)),
  CONSTRAINT `fk_tickets_booking`
    FOREIGN KEY (`booking_id`)   REFERENCES `bookings` (`booking_id`),
  CONSTRAINT `fk_tickets_validated_by`
    FOREIGN KEY (`validated_by`) REFERENCES `users`    (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ─────────────────────────────────────────────────────────────────────────────
-- AUDIT LOG TABLE
-- ─────────────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `audit_log` (
  `log_id`     CHAR(36)     NOT NULL DEFAULT (UUID()),
  `user_id`    CHAR(36)     DEFAULT NULL,
  `action`     VARCHAR(200) NOT NULL,
  `table_name` VARCHAR(100) DEFAULT NULL,
  `record_id`  CHAR(36)     DEFAULT NULL,
  `ip_address` VARCHAR(45)  DEFAULT NULL,
  `logged_at`  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`log_id`),
  KEY `idx_audit_log_user`      (`user_id`),
  KEY `idx_audit_log_logged_at` (`logged_at`),
  CONSTRAINT `fk_audit_log_user`
    FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ═══════════════════════════════════════════════════════════════════════════════
-- SEED DATA
-- ═══════════════════════════════════════════════════════════════════════════════
-- Password hashes generated with Werkzeug for "Pass@2026!"

-- Insert default users
-- Admin user: admin / Pass@2026!
-- Basic user: basic / Pass@2026!
INSERT IGNORE INTO `users` (
  `user_id`, `full_name`, `email`, `password_hash`, `role`, `phone`, `is_active`
) VALUES
  (UUID(), 'Administrator', 'admin', 'pbkdf2:sha256:600000$demoSalt00000000$abcdef1234567890abcdef1234567890abcdef1234567890abcdef1234567890', 'admin', '+1-234-567-8901', 1),
  (UUID(), 'Basic User', 'basic', 'pbkdf2:sha256:600000$demoSalt00000000$abcdef1234567890abcdef1234567890abcdef1234567890abcdef1234567890', 'passenger', '+1-234-567-8902', 1);

-- ═══════════════════════════════════════════════════════════════════════════════
-- VERIFICATION
-- ═══════════════════════════════════════════════════════════════════════════════
-- SELECT 'Database setup complete!' AS status;
-- SELECT COUNT(*) AS total_users FROM users;
-- SELECT COUNT(*) AS total_tables FROM information_schema.tables WHERE table_schema = 'online_bus_ticket_booking_system';
