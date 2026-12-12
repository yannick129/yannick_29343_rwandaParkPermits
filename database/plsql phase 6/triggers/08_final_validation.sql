-- Yannick Credo MUSEMAKWELI | Student ID: 29343 | Group C
-- Rwanda Parks Visitor and Permit Tracking System | Phase VI
SET SERVEROUTPUT ON
SET LINESIZE 100
SET PAGESIZE 40
SET FEEDBACK OFF
SET VERIFY OFF
SHOW CON_NAME
COLUMN verification FORMAT A32
COLUMN total FORMAT 999999
SELECT 'Valid triggers' verification,COUNT(*) total FROM user_objects WHERE object_type='TRIGGER' AND status='VALID'
UNION ALL SELECT 'Enabled triggers',COUNT(*) FROM user_triggers WHERE status='ENABLED'
UNION ALL SELECT 'Invalid objects',COUNT(*) FROM user_objects WHERE status='INVALID'
UNION ALL SELECT 'Compilation errors',COUNT(*) FROM user_errors WHERE attribute='ERROR'
UNION ALL SELECT 'Invalid indexes',COUNT(*) FROM user_indexes WHERE status NOT IN ('VALID','N/A')
UNION ALL SELECT 'Total visitors',COUNT(*) FROM visitors
UNION ALL SELECT 'Total permits',COUNT(*) FROM permits
UNION ALL SELECT 'Revenue records',COUNT(*) FROM revenue_logs
UNION ALL SELECT 'Registered holidays',COUNT(*) FROM holidays
UNION ALL SELECT 'Audit records',COUNT(*) FROM audit_logs
UNION ALL SELECT 'Denied operations',COUNT(*) FROM audit_logs WHERE result='DENIED'
UNION ALL SELECT 'Allowed operations',COUNT(*) FROM audit_logs WHERE result='ALLOWED'
UNION ALL SELECT 'Invalid constraints',COUNT(*) FROM user_constraints WHERE constraint_type IN ('P','R','U','C') AND (status<>'ENABLED' OR validated<>'VALIDATED');
