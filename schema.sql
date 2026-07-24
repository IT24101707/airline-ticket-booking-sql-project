-- =====================================================================
-- Airline Ticket Booking System - Database Schema
-- Author: [Your Name]
-- Description: A relational database modeling an airline reservation
--              system, designed to demonstrate SQL skills for
--              Data Analyst / Business Analyst portfolio purposes.
-- =====================================================================

DROP DATABASE IF EXISTS airline_booking_system;
CREATE DATABASE airline_booking_system;
USE airline_booking_system;

-- ---------------------------------------------------------------------
-- Table: airports
-- Master data for airports used as origin/destination for flights
-- ---------------------------------------------------------------------
CREATE TABLE airports (
    airport_id      INT PRIMARY KEY AUTO_INCREMENT,
    airport_code    VARCHAR(3) NOT NULL UNIQUE,      -- e.g. CMB, DXB, LHR
    airport_name    VARCHAR(100) NOT NULL,
    city            VARCHAR(50) NOT NULL,
    country         VARCHAR(50) NOT NULL
);

-- ---------------------------------------------------------------------
-- Table: passengers
-- Customer master data
-- ---------------------------------------------------------------------
CREATE TABLE passengers (
    passenger_id    INT PRIMARY KEY AUTO_INCREMENT,
    first_name      VARCHAR(50) NOT NULL,
    last_name       VARCHAR(50) NOT NULL,
    email           VARCHAR(100) NOT NULL UNIQUE,
    phone           VARCHAR(20),
    nationality     VARCHAR(50),
    date_of_birth   DATE,
    passport_no     VARCHAR(20) UNIQUE,
    registered_date DATE NOT NULL
);

-- ---------------------------------------------------------------------
-- Table: flights
-- Flight schedule, route, and capacity information
-- ---------------------------------------------------------------------
CREATE TABLE flights (
    flight_id           INT PRIMARY KEY AUTO_INCREMENT,
    flight_number       VARCHAR(10) NOT NULL,
    origin_airport_id   INT NOT NULL,
    destination_airport_id INT NOT NULL,
    departure_datetime  DATETIME NOT NULL,
    arrival_datetime    DATETIME NOT NULL,
    aircraft_type       VARCHAR(50),
    total_seats         INT NOT NULL,
    base_fare           DECIMAL(10,2) NOT NULL,
    status              VARCHAR(20) DEFAULT 'Scheduled',   -- Scheduled, Delayed, Cancelled, Completed
    FOREIGN KEY (origin_airport_id) REFERENCES airports(airport_id),
    FOREIGN KEY (destination_airport_id) REFERENCES airports(airport_id),
    CHECK (origin_airport_id <> destination_airport_id)
);

-- ---------------------------------------------------------------------
-- Table: bookings
-- Ticket reservations linking passengers to flights
-- ---------------------------------------------------------------------
CREATE TABLE bookings (
    booking_id      INT PRIMARY KEY AUTO_INCREMENT,
    passenger_id    INT NOT NULL,
    flight_id       INT NOT NULL,
    booking_date    DATETIME NOT NULL,
    seat_class      VARCHAR(20) NOT NULL,      -- Economy, Business, First
    seat_number     VARCHAR(5),
    booking_status  VARCHAR(20) DEFAULT 'Confirmed',  -- Confirmed, Cancelled, Checked-In
    FOREIGN KEY (passenger_id) REFERENCES passengers(passenger_id),
    FOREIGN KEY (flight_id) REFERENCES flights(flight_id)
);

-- ---------------------------------------------------------------------
-- Table: payments
-- Payment transactions tied to bookings
-- ---------------------------------------------------------------------
CREATE TABLE payments (
    payment_id      INT PRIMARY KEY AUTO_INCREMENT,
    booking_id      INT NOT NULL,
    amount          DECIMAL(10,2) NOT NULL,
    payment_date    DATETIME NOT NULL,
    payment_method  VARCHAR(20) NOT NULL,   -- Credit Card, Debit Card, Bank Transfer, Cash
    payment_status  VARCHAR(20) DEFAULT 'Completed',  -- Completed, Pending, Refunded, Failed
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id)
);

-- ---------------------------------------------------------------------
-- Indexes to support common analytical queries
-- ---------------------------------------------------------------------
CREATE INDEX idx_flights_route ON flights(origin_airport_id, destination_airport_id);
CREATE INDEX idx_bookings_passenger ON bookings(passenger_id);
CREATE INDEX idx_bookings_flight ON bookings(flight_id);
CREATE INDEX idx_payments_booking ON payments(booking_id);
CREATE INDEX idx_payments_date ON payments(payment_date);
