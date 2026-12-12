-- Phase IV | Yannick Credo MUSEMAKWELI | 29343 | Group C
-- Rwanda Parks Visitor and Permit Tracking System
-- Reconstructed script: run only in a fresh test schema after DDL.
CREATE TABLE STG_PARK_PERMITS (
    visitor_id VARCHAR2(100),
    first_name VARCHAR2(100),
    last_name VARCHAR2(100),
    visitor_category VARCHAR2(100),
    park_id VARCHAR2(100),
    park_name VARCHAR2(150),
    activity_id VARCHAR2(100),
    activity_name VARCHAR2(150),
    booking_id VARCHAR2(100),
    booking_date VARCHAR2(100),
    visit_date VARCHAR2(100),
    time_slot VARCHAR2(100),
    daily_capacity VARCHAR2(100),
    permit_price VARCHAR2(100),
    currency VARCHAR2(100),
    payment_status VARCHAR2(100),
    permit_status VARCHAR2(100)
) TABLESPACE PARKS_DATA;

-- SQL Developer: right-click STG_PARK_PERMITS > Import Data.
-- Choose park_permits_with_visitor_names.csv; header enabled; Insert method.
-- Map columns by NAME, not position; all target columns are text.
-- Finish import and commit before running 06_clean.sql.
SELECT COUNT(*) AS raw_rows FROM stg_park_permits; -- expected 1000
SELECT booking_id, COUNT(*) FROM stg_park_permits GROUP BY booking_id HAVING COUNT(*) > 1;
SELECT COUNT(*) AS missing_booking_dates FROM stg_park_permits WHERE TRIM(booking_date) IS NULL;
SELECT COUNT(*) AS nonnumeric_prices FROM stg_park_permits WHERE NOT REGEXP_LIKE(TRIM(permit_price), '^[0-9]+([.][0-9]+)?$');
