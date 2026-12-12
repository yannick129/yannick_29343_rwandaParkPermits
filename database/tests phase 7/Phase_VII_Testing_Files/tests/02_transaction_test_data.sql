-- Yannick Credo MUSEMAKWELI | 29343 | Group C
SET LINESIZE 85
SET PAGESIZE 30
SET FEEDBACK OFF
SET VERIFY OFF
COLUMN visitor_id FORMAT A12
COLUMN visit_date FORMAT A12
COLUMN permit_id FORMAT A15
SHOW CON_NAME
SELECT v.visitor_id,r.rate_id,d.capacity_id,TO_CHAR(d.visit_date,'YYYY-MM-DD') visit_date
FROM visitors v JOIN permit_rates r ON v.category_id=r.category_id
JOIN daily_capacity d ON r.activity_id=d.activity_id
WHERE fn_check_daily_capacity(d.capacity_id)>0 FETCH FIRST 3 ROWS ONLY;
SELECT p.permit_id,p.permit_status FROM permits p WHERE p.permit_status='Pending'
AND NOT EXISTS (SELECT 1 FROM revenue_logs l WHERE l.permit_id=p.permit_id AND l.payment_status='Paid') FETCH FIRST 3 ROWS ONLY;
SELECT NVL(MAX(revenue_id),0)+1 next_revenue_id FROM revenue_logs;
