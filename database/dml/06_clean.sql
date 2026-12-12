-- Phase IV | Yannick Credo MUSEMAKWELI | 29343 | Group C
-- Rwanda Parks Visitor and Permit Tracking System
-- Reconstructed script: run only in a fresh test schema after DDL.
CREATE TABLE CLN_PARK_PERMITS (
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
CREATE TABLE REJ_PARK_PERMITS (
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
    permit_status VARCHAR2(100),
    rejection_reason VARCHAR2(100)
) TABLESPACE PARKS_DATA;

INSERT INTO cln_park_permits (visitor_id, first_name, last_name, visitor_category, park_id, park_name, activity_id, activity_name, booking_id, booking_date, visit_date, time_slot, daily_capacity, permit_price, currency, payment_status, permit_status)
SELECT DISTINCT visitor_id, first_name, last_name, visitor_category, park_id, park_name, activity_id, activity_name, booking_id, booking_date, visit_date, time_slot, daily_capacity, permit_price, currency, payment_status, permit_status FROM stg_park_permits;
SELECT COUNT(*) AS distinct_rows FROM cln_park_permits; -- 990
UPDATE cln_park_permits SET
 park_name = CASE park_id WHEN 'P01' THEN 'Volcanoes National Park' WHEN 'P02' THEN 'Akagera National Park' WHEN 'P03' THEN 'Nyungwe National Park' ELSE TRIM(park_name) END,
 activity_name = CASE activity_id WHEN 'A01' THEN 'Gorilla Trekking' WHEN 'A02' THEN 'Game Drive' WHEN 'A03' THEN 'Chimpanzee Trekking' ELSE TRIM(activity_name) END,
 visitor_category = INITCAP(TRIM(visitor_category)),
 permit_price = REGEXP_REPLACE(TRIM(permit_price), '[[:space:]]+USD$', '', 1, 0, 'i');
INSERT INTO rej_park_permits (visitor_id, first_name, last_name, visitor_category, park_id, park_name, activity_id, activity_name, booking_id, booking_date, visit_date, time_slot, daily_capacity, permit_price, currency, payment_status, permit_status, rejection_reason)
SELECT visitor_id, first_name, last_name, visitor_category, park_id, park_name, activity_id, activity_name, booking_id, booking_date, visit_date, time_slot, daily_capacity, permit_price, currency, payment_status, permit_status, 'Missing booking date' FROM cln_park_permits WHERE TRIM(booking_date) IS NULL;
DELETE FROM cln_park_permits WHERE TRIM(booking_date) IS NULL;
COMMIT;
SELECT COUNT(*) AS accepted_rows FROM cln_park_permits; -- 978
SELECT COUNT(*) AS rejected_rows FROM rej_park_permits; -- 12
SELECT COUNT(*) AS invalid_rows FROM cln_park_permits
WHERE booking_id IS NULL OR visitor_id IS NULL OR first_name IS NULL OR last_name IS NULL
OR VALIDATE_CONVERSION(booking_date AS DATE, 'FXYYYY-MM-DD') = 0
OR visit_date IS NULL OR VALIDATE_CONVERSION(visit_date AS DATE, 'FXYYYY-MM-DD') = 0
OR permit_price IS NULL OR VALIDATE_CONVERSION(permit_price AS NUMBER) = 0
OR daily_capacity IS NULL OR VALIDATE_CONVERSION(daily_capacity AS NUMBER) = 0;
SELECT booking_id, COUNT(*) FROM cln_park_permits GROUP BY booking_id HAVING COUNT(*) > 1;
