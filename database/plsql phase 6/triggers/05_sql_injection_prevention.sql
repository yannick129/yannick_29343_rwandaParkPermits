-- Yannick Credo MUSEMAKWELI | Student ID: 29343 | Group C
-- Rwanda Parks Visitor and Permit Tracking System | Phase VI
CREATE OR REPLACE FUNCTION fn_secure_visitor_search(p_visitor_id VARCHAR2) RETURN NUMBER IS n NUMBER;
BEGIN
 SELECT COUNT(*) INTO n FROM visitors WHERE visitor_id=p_visitor_id;
 RETURN n;
END;
/
GRANT EXECUTE ON fn_secure_visitor_search TO parks_employee_role;
SET SERVEROUTPUT ON
SET LINESIZE 100
SET PAGESIZE 40
SET FEEDBACK OFF
SET VERIFY OFF
SHOW CON_NAME
SELECT fn_secure_visitor_search('V0002') normal_search, fn_secure_visitor_search(q'[' OR 1=1 --]') injection_search FROM dual;
