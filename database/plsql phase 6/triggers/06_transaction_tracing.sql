-- Yannick Credo MUSEMAKWELI | Student ID: 29343 | Group C
-- Rwanda Parks Visitor and Permit Tracking System | Phase VI
SET SERVEROUTPUT ON
SET LINESIZE 100
SET PAGESIZE 40
SET FEEDBACK OFF
SET VERIFY OFF
SHOW CON_NAME
-- Run as YANNICK_ADMIN, clean session. Trace files generated on database host.
ALTER SESSION SET TRACEFILE_IDENTIFIER='VISITOR_TX';
ALTER SESSION SET SQL_TRACE=TRUE;
DECLARE c NUMBER; BEGIN
 SAVEPOINT trace_test; pkg_security_test.set_test_date(DATE '2026-12-12');
 SELECT MIN(category_id) INTO c FROM visitor_categories;
 sp_register_visitor('T6TRACE',c,'Trace','Visitor');
 ROLLBACK TO trace_test; pkg_security_test.reset_test_date;
EXCEPTION WHEN OTHERS THEN ROLLBACK TO trace_test; pkg_security_test.reset_test_date; RAISE; END;
/
ALTER SESSION SET SQL_TRACE=FALSE;
COLUMN trace_file FORMAT A90
SELECT value trace_file FROM v$diag_info WHERE name='Default Trace File';
ALTER SESSION SET TRACEFILE_IDENTIFIER='PERMIT_TX';
ALTER SESSION SET SQL_TRACE=TRUE;
DECLARE v VARCHAR2(10); r NUMBER; c NUMBER; d DATE; BEGIN
 SAVEPOINT trace_test; pkg_security_test.set_test_date(DATE '2026-12-12');
 SELECT visitor_id,rate_id,capacity_id,visit_date INTO v,r,c,d FROM (
 SELECT v.visitor_id,r.rate_id,c.capacity_id,c.visit_date FROM visitors v JOIN permit_rates r ON r.category_id=v.category_id JOIN daily_capacity c ON c.activity_id=r.activity_id WHERE fn_check_daily_capacity(c.capacity_id)>0 ORDER BY c.capacity_id,v.visitor_id) WHERE ROWNUM=1;
 sp_issue_permit('T6TRACEPERMIT',v,r,c,d,'09:00');
 ROLLBACK TO trace_test; pkg_security_test.reset_test_date;
EXCEPTION WHEN OTHERS THEN ROLLBACK TO trace_test; pkg_security_test.reset_test_date; RAISE; END;
/
ALTER SESSION SET SQL_TRACE=FALSE;
SELECT value trace_file FROM v$diag_info WHERE name='Default Trace File';
-- Format both actual trace files using Oracle 21c TKPROF at the Windows command prompt.
