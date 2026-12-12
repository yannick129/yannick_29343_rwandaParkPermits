-- Yannick Credo MUSEMAKWELI | 29343 | Group C | Phase IV
-- Rwanda Parks Visitor and Permit Tracking System
-- Run with F5 in PARKS_ADMIN. Use a dedicated session with no pending changes.
SET SERVEROUTPUT ON
SHOW CON_NAME
-- Expected counts refer to the original Phase IV load.
SELECT 'national_parks' table_name, COUNT(*) actual_count, 3 expected_count FROM national_parks
UNION ALL
SELECT 'visitor_categories' table_name, COUNT(*) actual_count, 3 expected_count FROM visitor_categories
UNION ALL
SELECT 'park_activities' table_name, COUNT(*) actual_count, 3 expected_count FROM park_activities
UNION ALL
SELECT 'visitors' table_name, COUNT(*) actual_count, 526 expected_count FROM visitors
UNION ALL
SELECT 'permit_rates' table_name, COUNT(*) actual_count, 9 expected_count FROM permit_rates
UNION ALL
SELECT 'daily_capacity' table_name, COUNT(*) actual_count, 610 expected_count FROM daily_capacity
UNION ALL
SELECT 'permits' table_name, COUNT(*) actual_count, 978 expected_count FROM permits
UNION ALL
SELECT 'revenue_logs' table_name, COUNT(*) actual_count, 978 expected_count FROM revenue_logs
UNION ALL
SELECT 'system_users' table_name, COUNT(*) actual_count, 0 expected_count FROM system_users
UNION ALL
SELECT 'audit_logs' table_name, COUNT(*) actual_count, 0 expected_count FROM audit_logs
UNION ALL
SELECT 'stg_park_permits' table_name, COUNT(*) actual_count, 1000 expected_count FROM stg_park_permits
UNION ALL
SELECT 'cln_park_permits' table_name, COUNT(*) actual_count, 978 expected_count FROM cln_park_permits
UNION ALL
SELECT 'rej_park_permits' table_name, COUNT(*) actual_count, 12 expected_count FROM rej_park_permits;

-- All issue counts should be zero.
SELECT 'missing permits' check_name, COUNT(*) issue_count FROM cln_park_permits c WHERE NOT EXISTS (SELECT 1 FROM permits p WHERE p.permit_id=c.booking_id)
UNION ALL
SELECT 'permits without visitors' check_name, COUNT(*) issue_count FROM permits p WHERE NOT EXISTS (SELECT 1 FROM visitors v WHERE v.visitor_id=p.visitor_id)
UNION ALL
SELECT 'permits without rates' check_name, COUNT(*) issue_count FROM permits p WHERE NOT EXISTS (SELECT 1 FROM permit_rates r WHERE r.rate_id=p.rate_id)
UNION ALL
SELECT 'permits without capacity' check_name, COUNT(*) issue_count FROM permits p WHERE NOT EXISTS (SELECT 1 FROM daily_capacity d WHERE d.capacity_id=p.capacity_id)
UNION ALL
SELECT 'revenue without permits' check_name, COUNT(*) issue_count FROM revenue_logs l WHERE NOT EXISTS (SELECT 1 FROM permits p WHERE p.permit_id=l.permit_id)
UNION ALL
SELECT 'permits without revenue' check_name, COUNT(*) issue_count FROM permits p WHERE NOT EXISTS (SELECT 1 FROM revenue_logs l WHERE l.permit_id=p.permit_id)
UNION ALL
SELECT 'duplicate IDs' check_name, COUNT(*) issue_count FROM (SELECT permit_id FROM permits GROUP BY permit_id HAVING COUNT(*)>1)
UNION ALL
SELECT 'booking after visit' check_name, COUNT(*) issue_count FROM permits p JOIN daily_capacity d ON d.capacity_id=p.capacity_id WHERE p.booking_date>d.visit_date
UNION ALL
SELECT 'activity mismatch' check_name, COUNT(*) issue_count FROM permits p JOIN daily_capacity d ON d.capacity_id=p.capacity_id JOIN permit_rates r ON r.rate_id=p.rate_id WHERE d.activity_id<>r.activity_id
UNION ALL
SELECT 'category mismatch' check_name, COUNT(*) issue_count FROM permits p JOIN visitors v ON v.visitor_id=p.visitor_id JOIN permit_rates r ON r.rate_id=p.rate_id WHERE v.category_id<>r.category_id
UNION ALL
SELECT 'invalid table constraints' check_name, COUNT(*) issue_count FROM user_constraints WHERE constraint_type IN ('P','U','R','C') AND (status<>'ENABLED' OR validated<>'VALIDATED')
UNION ALL
SELECT 'invalid indexes' check_name, COUNT(*) issue_count FROM user_indexes WHERE status<>'VALID'
UNION ALL
SELECT 'invalid views' check_name, COUNT(*) issue_count FROM user_objects WHERE object_type='VIEW' AND status<>'VALID';

SELECT constraint_type, COUNT(*) FROM user_constraints GROUP BY constraint_type;
SELECT table_name,constraint_name,delete_rule FROM user_constraints WHERE constraint_type='R' ORDER BY table_name;
SELECT index_name,table_name,tablespace_name,status FROM user_indexes ORDER BY index_name;
SELECT object_name,status FROM user_objects WHERE object_type='VIEW';
SELECT park_name,COUNT(*) total_permits FROM vw_permit_details GROUP BY park_name ORDER BY total_permits DESC;
SELECT c.category_name,COUNT(*) total_visitors FROM visitors v JOIN visitor_categories c ON c.category_id=v.category_id GROUP BY c.category_name ORDER BY total_visitors DESC;
SELECT permit_status,COUNT(*) total_permits FROM permits GROUP BY permit_status;
SELECT * FROM vw_park_revenue ORDER BY total_revenue DESC;
SELECT COUNT(*) above_average_permits FROM permits p JOIN permit_rates r ON r.rate_id=p.rate_id WHERE r.permit_price>(SELECT AVG(r2.permit_price) FROM permit_rates r2 WHERE r2.currency=r.currency);
SELECT 'VW_PERMIT_DETAILS' view_name,COUNT(*) row_count FROM vw_permit_details UNION ALL SELECT 'VW_PARK_REVENUE',COUNT(*) FROM vw_park_revenue UNION ALL SELECT 'VW_CONFIRMED_PERMITS',COUNT(*) FROM vw_confirmed_permits;
-- Compare access paths without dropping existing indexes; hints request alternative paths.
EXPLAIN PLAN SET STATEMENT_ID='P4_FULL' FOR SELECT /*+ FULL(p) */ p.* FROM permits p WHERE visitor_id=(SELECT MIN(visitor_id) FROM visitors);
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL,'P4_FULL','BASIC +PREDICATE'));
EXPLAIN PLAN SET STATEMENT_ID='P4_INDEX' FOR SELECT /*+ INDEX(p IDX_PERMIT_VISITOR) */ p.* FROM permits p WHERE visitor_id=(SELECT MIN(visitor_id) FROM visitors);
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL,'P4_INDEX','BASIC +PREDICATE'));
ROLLBACK;
