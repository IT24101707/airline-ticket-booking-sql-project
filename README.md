# ✈️ Airline Ticket Booking System – SQL Database Project

A relational database project simulating an airline reservation system, built to demonstrate practical SQL skills for a Data Analyst / Business Analyst portfolio: schema design, JOINs, aggregation, subqueries, and window functions applied to real business questions.

## 📌 Project Overview

This project models the core operations of an airline booking platform — passengers reserving seats on flights and paying for them — and then analyzes that data to answer business questions like:
- Which routes generate the most revenue?
- How is revenue trending month over month?
- Which flights are overbooked or underperforming on occupancy?
- Who are the top-spending customers?

## 🗂️ Database Schema (ERD)

```
airports                    flights                        bookings                    payments
---------                   ---------------------------     -----------------------     -----------------------
airport_id (PK)      <---   origin_airport_id (FK)          booking_id (PK)              payment_id (PK)
airport_code                destination_airport_id (FK)     passenger_id (FK)     <---   booking_id (FK)
airport_name                flight_id (PK)         <----    flight_id (FK)               amount
city                        flight_number                   booking_date                 payment_date
country                     departure_datetime              seat_class                   payment_method
                            arrival_datetime                seat_number                  payment_status
                            aircraft_type                   booking_status
                            total_seats
                            base_fare              passengers
                            status                  ----------------
                                          <---       passenger_id (PK)
                                                      first_name / last_name
                                                      email / phone
                                                      nationality
                                                      date_of_birth
                                                      passport_no
                                                      registered_date
```

**Relationships:**
- One `airport` → many `flights` (as origin or destination)
- One `flight` → many `bookings`
- One `passenger` → many `bookings`
- One `booking` → one `payment`

## 📁 Files in This Repository

| File | Description |
|---|---|
| `schema.sql` | DDL — creates the database, 5 tables, foreign keys, and indexes |
| `sample_data.sql` | Sample dataset: 12 airports, 60 passengers, 45 flights, 180 bookings, 180 payments |
| `analysis_queries.sql` | 21 business-focused SQL queries (JOINs, GROUP BY, subqueries, window functions) |
| `README.md` | This file |

## ⚙️ How to Run

1. Open **MySQL Workbench** (or any MySQL 8.0+ client).
2. Run `schema.sql` — creates the `airline_booking_system` database and all tables.
3. Run `sample_data.sql` — populates the tables with sample data.
4. Run any query from `analysis_queries.sql` to explore the analysis.

> Built and tested for **MySQL 8.0+** (uses `DATE_FORMAT`, `RANK()`, `DENSE_RANK()`, `LAG()`, `FIRST_VALUE()`, `LAST_VALUE()`).

## ☁️ Cloud Deployment

This project's database is hosted on **Aiven Cloud (MySQL)**, demonstrating cloud database deployment skills alongside SQL development.

- **Platform**: Aiven.io (managed MySQL service)
- **Connection**: MySQL Workbench via SSL-secured connection
- **Deployment steps**:
  1. Provisioned a free MySQL service on Aiven
  2. Connected via MySQL Workbench (SSL required)
  3. Executed `schema.sql` to create the database structure
  4. Loaded `sample_data.sql` to populate realistic sample data
  5. Ran `analysis_queries.sql` against the live cloud database

This setup reflects real-world practice, where databases are hosted on managed cloud platforms rather than local machines.

## 🔍 Query Highlights

The `analysis_queries.sql` file is organized into 4 sections:

**1. JOINs** — combining passenger, flight, airport, and payment data into full booking views; finding passengers with no bookings; comparing booked seats vs. capacity.

**2. GROUP BY / Business Aggregation** — revenue by route, monthly revenue trend, average fare by seat class, cancellation rate by route, seat occupancy rate per flight, revenue by customer nationality.

**3. Subqueries** — customers spending above the average, flights priced above the average fare, routes with above-average bookings, repeat premium-class passengers.

**4. Window Functions** — `RANK()` / `DENSE_RANK()` for route revenue ranking, `ROW_NUMBER()` for top-5 most popular routes, running cumulative revenue, month-over-month revenue change with `LAG()`, 3-month moving average, top spender per nationality with `PARTITION BY`, and first/latest booking per passenger with `FIRST_VALUE()` / `LAST_VALUE()`.

## 💡 Sample Insight (from the query results)

Running the queries against the sample dataset surfaces patterns like which routes are most profitable, which months show revenue growth vs. decline, and which seat classes drive the most average revenue per booking — the kind of findings a Business Analyst would report to airline management.

## 🛠️ Skills Demonstrated

- Relational schema design & normalization
- Primary/foreign key constraints and indexing
- Multi-table JOINs (INNER, LEFT)
- Aggregation with `GROUP BY` / `HAVING`
- Correlated and non-correlated subqueries
- Window functions: `RANK`, `DENSE_RANK`, `ROW_NUMBER`, `LAG`, `FIRST_VALUE`, `LAST_VALUE`, running totals, moving averages
- Translating business questions into SQL

---
*This is a portfolio project built for practicing SQL and demonstrating analytical thinking for Data Analyst / Business Analyst roles.*
