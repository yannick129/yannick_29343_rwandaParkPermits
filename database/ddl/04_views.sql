-- Phase IV | Yannick Credo MUSEMAKWELI | 29343 | Group C
-- Rwanda Parks Visitor and Permit Tracking System
-- Run only on a fresh schema with PARKS_DATA and PARKS_IDX available.

CREATE OR REPLACE VIEW "VW_CONFIRMED_PERMITS" ("PERMIT_ID", "VISITOR_ID", "BOOKING_DATE", "TIME_SLOT", "PERMIT_STATUS") AS 
  SELECT permit_id,
       visitor_id,
       booking_date,
       time_slot,
       permit_status
FROM PERMITS
WHERE permit_status = 'Confirmed'
WITH READ ONLY;

CREATE OR REPLACE VIEW "VW_PARK_REVENUE" ("PARK_ID", "PARK_NAME", "CURRENCY", "TOTAL_PERMITS", "TOTAL_REVENUE") AS 
  SELECT n.park_id,
       n.park_name,
       r.currency,
       COUNT(DISTINCT p.permit_id) AS total_permits,
       SUM(l.amount) AS total_revenue
FROM NATIONAL_PARKS n
JOIN PARK_ACTIVITIES a
    ON n.park_id = a.park_id
JOIN PERMIT_RATES r
    ON a.activity_id = r.activity_id
JOIN PERMITS p
    ON r.rate_id = p.rate_id
JOIN REVENUE_LOGS l
    ON p.permit_id = l.permit_id
WHERE l.payment_status = 'Paid'
GROUP BY n.park_id, n.park_name, r.currency;

CREATE OR REPLACE VIEW "VW_PERMIT_DETAILS" ("PERMIT_ID", "FIRST_NAME", "LAST_NAME", "PARK_NAME", "ACTIVITY_NAME", "CATEGORY_NAME", "BOOKING_DATE", "VISIT_DATE", "TIME_SLOT", "PERMIT_PRICE", "CURRENCY", "PERMIT_STATUS") AS 
  SELECT p.permit_id,
       v.first_name,
       v.last_name,
       n.park_name,
       a.activity_name,
       c.category_name,
       p.booking_date,
       d.visit_date,
       p.time_slot,
       r.permit_price,
       r.currency,
       p.permit_status
FROM PERMITS p
JOIN VISITORS v
    ON p.visitor_id = v.visitor_id
JOIN PERMIT_RATES r
    ON p.rate_id = r.rate_id
JOIN PARK_ACTIVITIES a
    ON r.activity_id = a.activity_id
JOIN NATIONAL_PARKS n
    ON a.park_id = n.park_id
JOIN VISITOR_CATEGORIES c
    ON r.category_id = c.category_id
JOIN DAILY_CAPACITY d
    ON p.capacity_id = d.capacity_id;
