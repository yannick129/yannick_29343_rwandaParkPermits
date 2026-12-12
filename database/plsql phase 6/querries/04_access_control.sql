-- Yannick Credo MUSEMAKWELI | 29343 | Group C
-- Rwanda Parks Visitor and Permit Tracking System | Phase VI
SET LINESIZE 90
SET PAGESIZE 30
COLUMN grantee FORMAT A22
COLUMN table_name FORMAT A30
COLUMN privilege FORMAT A10
SHOW CON_NAME
SELECT grantee,table_name,privilege FROM user_tab_privs_made WHERE grantee IN ('PARKS_EMPLOYEE_ROLE','PARKS_VIEWER_ROLE') ORDER BY grantee,table_name,privilege;
