-- Yannick Credo MUSEMAKWELI | 29343 | Group C
-- Rwanda Parks Visitor and Permit Tracking System | Phase VI
SET LINESIZE 100
SET PAGESIZE 30
SET FEEDBACK OFF
COLUMN db_username FORMAT A18
COLUMN table_name FORMAT A18
COLUMN operation FORMAT A8
COLUMN result FORMAT A8
COLUMN details FORMAT A40
SHOW CON_NAME
SELECT audit_id,db_username,table_name,operation,result,details FROM audit_logs ORDER BY audit_id;
SELECT result,COUNT(*) total FROM audit_logs GROUP BY result;
SELECT holiday_date,holiday_name FROM holidays ORDER BY holiday_date;
