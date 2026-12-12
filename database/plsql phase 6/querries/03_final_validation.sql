-- Yannick Credo MUSEMAKWELI | 29343 | Group C
-- Rwanda Parks Visitor and Permit Tracking System | Phase VI
SET LINESIZE 85
SET PAGESIZE 30
SET FEEDBACK OFF
COLUMN verification FORMAT A32
SHOW USER
SHOW CON_NAME
SELECT 'Valid triggers' verification,COUNT(*) total FROM user_objects WHERE object_type='TRIGGER' AND status='VALID'
UNION ALL SELECT 'Enabled triggers',COUNT(*) FROM user_triggers WHERE status='ENABLED'
UNION ALL SELECT 'Invalid objects',COUNT(*) FROM user_objects WHERE status='INVALID'
UNION ALL SELECT 'Compilation errors',COUNT(*) FROM user_errors WHERE attribute='ERROR'
UNION ALL SELECT 'Invalid indexes',COUNT(*) FROM user_indexes WHERE status<>'VALID'
UNION ALL SELECT 'Visitors',COUNT(*) FROM visitors
UNION ALL SELECT 'Permits',COUNT(*) FROM permits
UNION ALL SELECT 'Revenue records',COUNT(*) FROM revenue_logs
UNION ALL SELECT 'Holidays',COUNT(*) FROM holidays
UNION ALL SELECT 'Audit records',COUNT(*) FROM audit_logs
UNION ALL SELECT 'Invalid constraints',COUNT(*) FROM user_constraints WHERE constraint_type IN ('P','R','U','C') AND (status<>'ENABLED' OR validated<>'VALIDATED');
