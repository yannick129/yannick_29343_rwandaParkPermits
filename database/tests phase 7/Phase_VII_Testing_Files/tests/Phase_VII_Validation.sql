-- Yannick Credo MUSEMAKWELI | 29343 | Group C
-- Rwanda Parks Visitor and Permit Tracking System | Phase VII
SET LINESIZE 85
SET PAGESIZE 30
SET FEEDBACK OFF
SET VERIFY OFF
COLUMN verification FORMAT A35
COLUMN permit_id FORMAT A15
COLUMN permit_status FORMAT A15
COLUMN result FORMAT A12
SHOW USER
SHOW CON_NAME
SELECT 'Total Visitors' verification, COUNT(*) total FROM visitors
UNION ALL SELECT 'Total Permits',COUNT(*) FROM permits
UNION ALL SELECT 'Total Revenue Records',COUNT(*) FROM revenue_logs
UNION ALL SELECT 'Remaining Test Visitors',COUNT(*) FROM visitors WHERE visitor_id='TEST7001'
UNION ALL SELECT 'Remaining Test Permits',COUNT(*) FROM permits WHERE permit_id IN ('TESTP7001','TESTP7002')
UNION ALL SELECT 'Invalid Database Objects',COUNT(*) FROM user_objects WHERE status='INVALID'
UNION ALL SELECT 'Enabled Security Triggers',COUNT(*) FROM user_triggers WHERE status='ENABLED'
UNION ALL SELECT 'Compilation Errors',COUNT(*) FROM user_errors WHERE attribute='ERROR';
SELECT permit_id,permit_status FROM permits WHERE permit_id IN ('B0205','B0671');
SELECT SUM(amount) total_paid_usd FROM revenue_logs WHERE payment_status='Paid';
SELECT result,COUNT(*) total FROM audit_logs GROUP BY result;
