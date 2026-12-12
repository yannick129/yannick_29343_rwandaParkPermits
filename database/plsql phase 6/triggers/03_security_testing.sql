-- Yannick Credo MUSEMAKWELI | Student ID: 29343 | Group C
-- Rwanda Parks Visitor and Permit Tracking System | Phase VI
SET SERVEROUTPUT ON
SET LINESIZE 100
SET PAGESIZE 40
SET FEEDBACK OFF
SET VERIFY OFF
SHOW CON_NAME
-- Run as YANNICK_ADMIN in a clean session. Test data rolled back; audit persists.
DECLARE
 c NUMBER;
 PROCEDURE test(p_label VARCHAR2,p_sql VARCHAR2,p_denied BOOLEAN) IS
 BEGIN
 BEGIN EXECUTE IMMEDIATE p_sql;
 IF p_denied THEN RAISE_APPLICATION_ERROR(-20999,'Expected denial'); END IF;
 EXCEPTION WHEN OTHERS THEN IF NOT p_denied OR SQLCODE<>-20020 THEN RAISE; END IF; END;
 DBMS_OUTPUT.PUT_LINE('PASS: '||p_label);
 END;
BEGIN
 SAVEPOINT security_test;
 SELECT MIN(category_id) INTO c FROM visitor_categories;
 pkg_security_test.set_test_date(DATE '2026-12-14');
 test('Weekday INSERT denied','INSERT INTO visitors VALUES (''T6TEST'', '||c||',''Test'',''Visitor'')',TRUE);
 test('Weekday UPDATE denied','UPDATE visitors SET first_name=first_name WHERE 1=0',TRUE);
 test('Weekday DELETE denied','DELETE FROM visitors WHERE 1=0',TRUE);
 pkg_security_test.set_test_date(DATE '2026-12-12');
 test('Weekend INSERT allowed','INSERT INTO visitors VALUES (''T6TEST'', '||c||',''Test'',''Visitor'')',FALSE);
 pkg_security_test.set_test_date(DATE '2027-01-02');
 test('Holiday INSERT denied','INSERT INTO visitors VALUES (''T6HOL'', '||c||',''Test'',''Visitor'')',TRUE);
 ROLLBACK TO security_test; pkg_security_test.reset_test_date;
EXCEPTION WHEN OTHERS THEN ROLLBACK TO security_test; pkg_security_test.reset_test_date; RAISE;
END;
/
COLUMN db_username FORMAT A18
COLUMN table_name FORMAT A12
COLUMN operation FORMAT A9
COLUMN result FORMAT A8
COLUMN details FORMAT A35
SELECT audit_id,db_username,table_name,operation,result,details FROM audit_logs ORDER BY audit_id DESC FETCH FIRST 5 ROWS ONLY;
