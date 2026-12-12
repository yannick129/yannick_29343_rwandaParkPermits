-- Yannick Credo MUSEMAKWELI | Student ID: 29343 | Group C
-- Rwanda Parks Visitor and Permit Tracking System | Phase VI
-- Run as authorized administrator. Existing roles/users are reused.
-- For a fresh database, create PARKS_EMPLOYEE and PARKS_VIEWER securely first.
DECLARE n NUMBER; BEGIN
 FOR r IN (SELECT 'PARKS_EMPLOYEE_ROLE' nm FROM dual UNION ALL SELECT 'PARKS_VIEWER_ROLE' FROM dual) LOOP
 SELECT COUNT(*) INTO n FROM dba_roles WHERE role=r.nm;
 IF n=0 THEN EXECUTE IMMEDIATE 'CREATE ROLE '||r.nm; END IF;
 END LOOP;
END;
/
GRANT CREATE SESSION TO parks_employee, parks_viewer;
GRANT parks_employee_role TO parks_employee;
GRANT parks_viewer_role TO parks_viewer;
GRANT SELECT ON daily_capacity TO parks_employee_role;
GRANT SELECT ON national_parks TO parks_employee_role;
GRANT SELECT ON park_activities TO parks_employee_role;
GRANT SELECT ON permits TO parks_employee_role;
GRANT SELECT ON permit_rates TO parks_employee_role;
GRANT SELECT ON visitors TO parks_employee_role;
GRANT SELECT ON visitor_categories TO parks_employee_role;
GRANT EXECUTE ON sp_cancel_permit TO parks_employee_role;
GRANT EXECUTE ON sp_issue_permit TO parks_employee_role;
GRANT EXECUTE ON sp_record_payment TO parks_employee_role;
GRANT EXECUTE ON sp_register_visitor TO parks_employee_role;
GRANT SELECT ON vw_confirmed_permits TO parks_viewer_role;
GRANT SELECT ON vw_park_revenue TO parks_viewer_role;
GRANT SELECT ON vw_permit_details TO parks_viewer_role;
SET SERVEROUTPUT ON
SET LINESIZE 100
SET PAGESIZE 40
SET FEEDBACK OFF
SET VERIFY OFF
SHOW CON_NAME
COLUMN grantee FORMAT A22
COLUMN table_name FORMAT A28
COLUMN privilege FORMAT A10
SELECT grantee,table_name,privilege FROM user_tab_privs_made WHERE grantee IN ('PARKS_EMPLOYEE_ROLE','PARKS_VIEWER_ROLE') ORDER BY grantee,table_name;
