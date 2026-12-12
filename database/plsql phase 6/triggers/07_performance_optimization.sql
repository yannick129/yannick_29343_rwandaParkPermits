-- Yannick Credo MUSEMAKWELI | Student ID: 29343 | Group C
-- Rwanda Parks Visitor and Permit Tracking System | Phase VI
SET SERVEROUTPUT ON
SET LINESIZE 100
SET PAGESIZE 40
SET FEEDBACK OFF
SET VERIFY OFF
SHOW CON_NAME
-- Baseline comparison uses a NO_INDEX hint; does not drop an existing index.
DECLARE n NUMBER; BEGIN SELECT COUNT(*) INTO n FROM user_indexes WHERE index_name='IDX_PERMIT_CAP_STATUS'; IF n=0 THEN EXECUTE IMMEDIATE 'CREATE INDEX idx_permit_cap_status ON permits(capacity_id,permit_status) TABLESPACE parks_idx'; END IF; END;
/
COLUMN plan_table_output FORMAT A95
EXPLAIN PLAN SET STATEMENT_ID='CAP_BEFORE' FOR SELECT /*+ NO_INDEX(p idx_permit_cap_status) */ COUNT(*) FROM permits p WHERE capacity_id=1 AND permit_status IN ('Confirmed','Pending');
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY('PLAN_TABLE','CAP_BEFORE','BASIC +COST'));
EXPLAIN PLAN SET STATEMENT_ID='CAP_AFTER' FOR SELECT COUNT(*) FROM permits WHERE capacity_id=1 AND permit_status IN ('Confirmed','Pending');
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY('PLAN_TABLE','CAP_AFTER','BASIC +COST'));
SELECT index_name,status FROM user_indexes WHERE index_name='IDX_PERMIT_CAP_STATUS';
