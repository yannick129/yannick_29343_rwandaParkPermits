-- Yannick Credo MUSEMAKWELI | 29343 | Group C
-- Rwanda Parks Visitor and Permit Tracking System | Phase VI
SET LINESIZE 100
SET PAGESIZE 30
COLUMN plan_table_output FORMAT A95
SHOW CON_NAME
EXPLAIN PLAN SET STATEMENT_ID='P6_CURRENT' FOR SELECT COUNT(*) FROM permits WHERE capacity_id=1 AND permit_status IN ('Confirmed','Pending');
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY('PLAN_TABLE','P6_CURRENT','BASIC +COST'));
SELECT index_name,status FROM user_indexes WHERE index_name='IDX_PERMIT_CAP_STATUS';
