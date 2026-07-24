-- =====================================================================
-- Airline Ticket Booking System - Analysis Queries
-- 20 business-focused SQL queries demonstrating JOINs, GROUP BY,
-- Subqueries, and Window Functions.
-- =====================================================================
USE airline_booking_system;


-- =====================================================================
-- SECTION 1: JOINS
-- =====================================================================

-- 1. Full booking detail: passenger + flight + route + payment
SELECT
    b.booking_id,
    CONCAT(p.first_name, ' ', p.last_name) AS passenger_name,
    f.flight_number,
    ao.city AS origin_city,
    ad.city AS destination_city,
    f.departure_datetime,
    b.seat_class,
    pay.amount,
    pay.payment_status
FROM bookings b
JOIN passengers p  ON b.passenger_id = p.passenger_id
JOIN flights f      ON b.flight_id = f.flight_id
JOIN airports ao    ON f.origin_airport_id = ao.airport_id
JOIN airports ad    ON f.destination_airport_id = ad.airport_id
LEFT JOIN payments pay ON pay.booking_id = b.booking_id
ORDER BY b.booking_date DESC;


-- 2. Passengers who have never made a booking (LEFT JOIN + NULL check)
SELECT p.passenger_id, CONCAT(p.first_name, ' ', p.last_name) AS passenger_name, p.email
FROM passengers p
LEFT JOIN bookings b ON p.passenger_id = b.passenger_id
WHERE b.booking_id IS NULL;


-- 3. Flights with their booked seat count vs total capacity (JOIN + aggregate)
SELECT
    f.flight_id,
    f.flight_number,
    ao.airport_code AS origin,
    ad.airport_code AS destination,
    f.total_seats,
    COUNT(b.booking_id) AS seats_booked
FROM flights f
JOIN airports ao ON f.origin_airport_id = ao.airport_id
JOIN airports ad ON f.destination_airport_id = ad.airport_id
LEFT JOIN bookings b ON f.flight_id = b.flight_id AND b.booking_status <> 'Cancelled'
GROUP BY f.flight_id, f.flight_number, ao.airport_code, ad.airport_code, f.total_seats
ORDER BY seats_booked DESC;


-- 4. Payment method breakdown per seat class (multi-table JOIN)
SELECT
    b.seat_class,
    pay.payment_method,
    COUNT(*) AS num_payments,
    SUM(pay.amount) AS total_amount
FROM payments pay
JOIN bookings b ON pay.booking_id = b.booking_id
WHERE pay.payment_status = 'Completed'
GROUP BY b.seat_class, pay.payment_method
ORDER BY b.seat_class, total_amount DESC;


-- =====================================================================
-- SECTION 2: GROUP BY / AGGREGATION (Business Queries)
-- =====================================================================

-- 5. Total revenue by route (origin -> destination)
SELECT
    ao.city AS origin_city,
    ad.city AS destination_city,
    COUNT(DISTINCT b.booking_id) AS total_bookings,
    SUM(pay.amount) AS total_revenue
FROM payments pay
JOIN bookings b ON pay.booking_id = b.booking_id
JOIN flights f  ON b.flight_id = f.flight_id
JOIN airports ao ON f.origin_airport_id = ao.airport_id
JOIN airports ad ON f.destination_airport_id = ad.airport_id
WHERE pay.payment_status = 'Completed'
GROUP BY ao.city, ad.city
ORDER BY total_revenue DESC;


-- 6. Monthly revenue trend
SELECT
    DATE_FORMAT(payment_date, '%Y-%m') AS month,
    COUNT(*) AS num_payments,
    SUM(amount) AS revenue
FROM payments
WHERE payment_status = 'Completed'
GROUP BY DATE_FORMAT(payment_date, '%Y-%m')
ORDER BY month;


-- 7. Average fare and passenger count by seat class
SELECT
    seat_class,
    COUNT(*) AS total_bookings,
    ROUND(AVG(pay.amount), 2) AS avg_fare
FROM bookings b
JOIN payments pay ON pay.booking_id = b.booking_id
WHERE pay.payment_status = 'Completed'
GROUP BY seat_class
ORDER BY avg_fare DESC;


-- 8. Booking cancellation rate per route
SELECT
    ao.airport_code AS origin,
    ad.airport_code AS destination,
    COUNT(*) AS total_bookings,
    SUM(CASE WHEN b.booking_status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled_bookings,
    ROUND(100.0 * SUM(CASE WHEN b.booking_status = 'Cancelled' THEN 1 ELSE 0 END) / COUNT(*), 1) AS cancellation_rate_pct
FROM bookings b
JOIN flights f ON b.flight_id = f.flight_id
JOIN airports ao ON f.origin_airport_id = ao.airport_id
JOIN airports ad ON f.destination_airport_id = ad.airport_id
GROUP BY ao.airport_code, ad.airport_code
ORDER BY cancellation_rate_pct DESC;


-- 9. Seat occupancy rate per flight (business KPI)
SELECT
    f.flight_number,
    f.total_seats,
    COUNT(b.booking_id) AS booked_seats,
    ROUND(100.0 * COUNT(b.booking_id) / f.total_seats, 1) AS occupancy_rate_pct
FROM flights f
LEFT JOIN bookings b ON f.flight_id = b.flight_id AND b.booking_status <> 'Cancelled'
GROUP BY f.flight_id, f.flight_number, f.total_seats
ORDER BY occupancy_rate_pct DESC;


-- 10. Revenue contribution by nationality (customer segmentation)
SELECT
    p.nationality,
    COUNT(DISTINCT b.booking_id) AS total_bookings,
    SUM(pay.amount) AS total_revenue
FROM passengers p
JOIN bookings b ON p.passenger_id = b.passenger_id
JOIN payments pay ON pay.booking_id = b.booking_id
WHERE pay.payment_status = 'Completed'
GROUP BY p.nationality
ORDER BY total_revenue DESC;


-- =====================================================================
-- SECTION 3: SUBQUERIES
-- =====================================================================

-- 11. Top spending customers (subquery in WHERE using aggregate threshold)
SELECT
    p.passenger_id,
    CONCAT(p.first_name, ' ', p.last_name) AS passenger_name,
    p.email,
    (SELECT SUM(pay.amount)
     FROM bookings b
     JOIN payments pay ON pay.booking_id = b.booking_id
     WHERE b.passenger_id = p.passenger_id AND pay.payment_status = 'Completed'
    ) AS total_spent
FROM passengers p
WHERE (SELECT SUM(pay.amount)
       FROM bookings b
       JOIN payments pay ON pay.booking_id = b.booking_id
       WHERE b.passenger_id = p.passenger_id AND pay.payment_status = 'Completed'
      ) > (
       SELECT AVG(passenger_total)
       FROM (
           SELECT SUM(pay2.amount) AS passenger_total
           FROM bookings b2
           JOIN payments pay2 ON pay2.booking_id = b2.booking_id
           WHERE pay2.payment_status = 'Completed'
           GROUP BY b2.passenger_id
       ) AS passenger_totals
      )
ORDER BY total_spent DESC;


-- 12. Flights priced above the overall average base fare (subquery in WHERE)
SELECT flight_number, base_fare
FROM flights
WHERE base_fare > (SELECT AVG(base_fare) FROM flights)
ORDER BY base_fare DESC;


-- 13. Routes with more bookings than the average bookings-per-route (subquery + HAVING alternative)
SELECT origin_airport_id, destination_airport_id, booking_count
FROM (
    SELECT f.origin_airport_id, f.destination_airport_id, COUNT(b.booking_id) AS booking_count
    FROM flights f
    JOIN bookings b ON f.flight_id = b.flight_id
    GROUP BY f.origin_airport_id, f.destination_airport_id
) AS route_bookings
WHERE booking_count > (
    SELECT AVG(booking_count) FROM (
        SELECT COUNT(b2.booking_id) AS booking_count
        FROM flights f2
        JOIN bookings b2 ON f2.flight_id = b2.flight_id
        GROUP BY f2.origin_airport_id, f2.destination_airport_id
    ) AS avg_sub
);


-- 14. Passengers who booked Business or First class more than once (correlated subquery)
SELECT DISTINCT p.passenger_id, CONCAT(p.first_name, ' ', p.last_name) AS passenger_name
FROM passengers p
WHERE (
    SELECT COUNT(*)
    FROM bookings b
    WHERE b.passenger_id = p.passenger_id
      AND b.seat_class IN ('Business', 'First')
) > 1;


-- =====================================================================
-- SECTION 4: WINDOW FUNCTIONS
-- =====================================================================

-- 15. Rank routes by total revenue (RANK and DENSE_RANK)
SELECT
    origin_city, destination_city, total_revenue,
    RANK()       OVER (ORDER BY total_revenue DESC) AS revenue_rank,
    DENSE_RANK() OVER (ORDER BY total_revenue DESC) AS revenue_dense_rank
FROM (
    SELECT ao.city AS origin_city, ad.city AS destination_city, SUM(pay.amount) AS total_revenue
    FROM payments pay
    JOIN bookings b ON pay.booking_id = b.booking_id
    JOIN flights f ON b.flight_id = f.flight_id
    JOIN airports ao ON f.origin_airport_id = ao.airport_id
    JOIN airports ad ON f.destination_airport_id = ad.airport_id
    WHERE pay.payment_status = 'Completed'
    GROUP BY ao.city, ad.city
) AS route_revenue;


-- 16. Most booked routes ranking (ROW_NUMBER, per business requirement)
SELECT *
FROM (
    SELECT
        ao.airport_code AS origin, ad.airport_code AS destination,
        COUNT(b.booking_id) AS total_bookings,
        ROW_NUMBER() OVER (ORDER BY COUNT(b.booking_id) DESC) AS route_popularity_rank
    FROM bookings b
    JOIN flights f ON b.flight_id = f.flight_id
    JOIN airports ao ON f.origin_airport_id = ao.airport_id
    JOIN airports ad ON f.destination_airport_id = ad.airport_id
    GROUP BY ao.airport_code, ad.airport_code
) ranked
WHERE route_popularity_rank <= 5;


-- 17. Running (cumulative) monthly revenue total
SELECT
    month,
    revenue,
    SUM(revenue) OVER (ORDER BY month ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative_revenue
FROM (
    SELECT DATE_FORMAT(payment_date, '%Y-%m') AS month, SUM(amount) AS revenue
    FROM payments
    WHERE payment_status = 'Completed'
    GROUP BY DATE_FORMAT(payment_date, '%Y-%m')
) AS monthly;


-- 18. Month-over-month revenue change (LAG)
SELECT
    month,
    revenue,
    LAG(revenue) OVER (ORDER BY month) AS previous_month_revenue,
    ROUND(revenue - LAG(revenue) OVER (ORDER BY month), 2) AS revenue_change,
    ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month)) / LAG(revenue) OVER (ORDER BY month), 1) AS pct_change
FROM (
    SELECT DATE_FORMAT(payment_date, '%Y-%m') AS month, SUM(amount) AS revenue
    FROM payments
    WHERE payment_status = 'Completed'
    GROUP BY DATE_FORMAT(payment_date, '%Y-%m')
) AS monthly;


-- 19. 3-month moving average of revenue (moving average window frame)
SELECT
    month,
    revenue,
    ROUND(AVG(revenue) OVER (ORDER BY month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS moving_avg_3month
FROM (
    SELECT DATE_FORMAT(payment_date, '%Y-%m') AS month, SUM(amount) AS revenue
    FROM payments
    WHERE payment_status = 'Completed'
    GROUP BY DATE_FORMAT(payment_date, '%Y-%m')
) AS monthly;


-- 20. Top spending customer per nationality (PARTITION BY)
SELECT *
FROM (
    SELECT
        p.nationality,
        CONCAT(p.first_name, ' ', p.last_name) AS passenger_name,
        SUM(pay.amount) AS total_spent,
        RANK() OVER (PARTITION BY p.nationality ORDER BY SUM(pay.amount) DESC) AS spend_rank_in_country
    FROM passengers p
    JOIN bookings b ON p.passenger_id = b.passenger_id
    JOIN payments pay ON pay.booking_id = b.booking_id
    WHERE pay.payment_status = 'Completed'
    GROUP BY p.nationality, p.passenger_id, p.first_name, p.last_name
) ranked
WHERE spend_rank_in_country = 1
ORDER BY total_spent DESC;


-- 21. Each passenger's most recent booking vs. their first booking (FIRST_VALUE/LAST_VALUE)
SELECT DISTINCT
    p.passenger_id,
    CONCAT(p.first_name, ' ', p.last_name) AS passenger_name,
    FIRST_VALUE(b.booking_date) OVER (PARTITION BY p.passenger_id ORDER BY b.booking_date) AS first_booking_date,
    LAST_VALUE(b.booking_date) OVER (
        PARTITION BY p.passenger_id ORDER BY b.booking_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) AS latest_booking_date
FROM passengers p
JOIN bookings b ON p.passenger_id = b.passenger_id
ORDER BY p.passenger_id;
