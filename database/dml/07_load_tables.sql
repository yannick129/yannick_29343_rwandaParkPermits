-- Phase IV | Yannick Credo MUSEMAKWELI | 29343 | Group C
-- Rwanda Parks Visitor and Permit Tracking System
-- Reconstructed script: run only in a fresh test schema after DDL.
-- Parent tables first. Surrogate IDs assigned deterministically; original IDs may differ.
-- Revenue amount uses the permit price; paid-only reporting filters payment_status.
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
INSERT INTO national_parks SELECT DISTINCT park_id, park_name FROM cln_park_permits;
INSERT INTO visitor_categories (category_id, category_name)
SELECT ROW_NUMBER() OVER (ORDER BY visitor_category), visitor_category FROM (SELECT DISTINCT visitor_category FROM cln_park_permits);
INSERT INTO park_activities (activity_id, park_id, activity_name) SELECT DISTINCT activity_id, park_id, activity_name FROM cln_park_permits;
INSERT INTO visitors (visitor_id, category_id, first_name, last_name)
SELECT DISTINCT s.visitor_id, c.category_id, s.first_name, s.last_name FROM cln_park_permits s JOIN visitor_categories c ON c.category_name=s.visitor_category;
INSERT INTO permit_rates (rate_id, activity_id, category_id, permit_price, currency)
SELECT ROW_NUMBER() OVER (ORDER BY activity_id, category_id), activity_id, category_id, permit_price, currency
FROM (SELECT DISTINCT s.activity_id, c.category_id, TO_NUMBER(s.permit_price) permit_price, s.currency FROM cln_park_permits s JOIN visitor_categories c ON c.category_name=s.visitor_category);
INSERT INTO daily_capacity (capacity_id, activity_id, visit_date, daily_capacity)
SELECT ROW_NUMBER() OVER (ORDER BY activity_id, visit_date), activity_id, visit_date, daily_capacity
FROM (SELECT DISTINCT activity_id, TO_DATE(visit_date,'YYYY-MM-DD') visit_date, TO_NUMBER(daily_capacity) daily_capacity FROM cln_park_permits);
INSERT INTO permits (permit_id, visitor_id, rate_id, capacity_id, booking_date, time_slot, permit_status)
SELECT s.booking_id, s.visitor_id, r.rate_id, d.capacity_id, TO_DATE(s.booking_date,'YYYY-MM-DD'), s.time_slot, s.permit_status
FROM cln_park_permits s JOIN visitor_categories c ON c.category_name=s.visitor_category
JOIN permit_rates r ON r.activity_id=s.activity_id AND r.category_id=c.category_id
JOIN daily_capacity d ON d.activity_id=s.activity_id AND d.visit_date=TO_DATE(s.visit_date,'YYYY-MM-DD');
INSERT INTO revenue_logs (revenue_id, permit_id, payment_status, amount)
SELECT ROW_NUMBER() OVER (ORDER BY booking_id), booking_id, payment_status, TO_NUMBER(permit_price) FROM cln_park_permits;
-- SYSTEM_USERS and AUDIT_LOGS are intentionally empty.
COMMIT;
SELECT 'national_parks' AS table_name, COUNT(*) AS row_count FROM national_parks
UNION ALL
SELECT 'visitor_categories' AS table_name, COUNT(*) AS row_count FROM visitor_categories
UNION ALL
SELECT 'park_activities' AS table_name, COUNT(*) AS row_count FROM park_activities
UNION ALL
SELECT 'visitors' AS table_name, COUNT(*) AS row_count FROM visitors
UNION ALL
SELECT 'permit_rates' AS table_name, COUNT(*) AS row_count FROM permit_rates
UNION ALL
SELECT 'daily_capacity' AS table_name, COUNT(*) AS row_count FROM daily_capacity
UNION ALL
SELECT 'permits' AS table_name, COUNT(*) AS row_count FROM permits
UNION ALL
SELECT 'revenue_logs' AS table_name, COUNT(*) AS row_count FROM revenue_logs
UNION ALL
SELECT 'system_users' AS table_name, COUNT(*) AS row_count FROM system_users
UNION ALL
SELECT 'audit_logs' AS table_name, COUNT(*) AS row_count FROM audit_logs;
