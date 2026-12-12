-- Yannick Credo MUSEMAKWELI | Student ID: 29343 | Group C
-- Rwanda Parks Visitor and Permit Tracking System | Phase VI
-- Reconstruction; install only after setup on a baseline schema.
CREATE OR REPLACE TRIGGER trg_parks_security
BEFORE INSERT OR UPDATE OR DELETE ON national_parks
DECLARE op VARCHAR2(10);
BEGIN
 IF INSERTING THEN op:='INSERT'; ELSIF UPDATING THEN op:='UPDATE'; ELSE op:='DELETE'; END IF;
 sp_enforce_security('NATIONAL_PARKS',op);
END;
/
CREATE OR REPLACE TRIGGER trg_activities_security
BEFORE INSERT OR UPDATE OR DELETE ON park_activities
DECLARE op VARCHAR2(10);
BEGIN
 IF INSERTING THEN op:='INSERT'; ELSIF UPDATING THEN op:='UPDATE'; ELSE op:='DELETE'; END IF;
 sp_enforce_security('PARK_ACTIVITIES',op);
END;
/
CREATE OR REPLACE TRIGGER trg_categories_security
BEFORE INSERT OR UPDATE OR DELETE ON visitor_categories
DECLARE op VARCHAR2(10);
BEGIN
 IF INSERTING THEN op:='INSERT'; ELSIF UPDATING THEN op:='UPDATE'; ELSE op:='DELETE'; END IF;
 sp_enforce_security('VISITOR_CATEGORIES',op);
END;
/
CREATE OR REPLACE TRIGGER trg_visitors_security
BEFORE INSERT OR UPDATE OR DELETE ON visitors
DECLARE op VARCHAR2(10);
BEGIN
 IF INSERTING THEN op:='INSERT'; ELSIF UPDATING THEN op:='UPDATE'; ELSE op:='DELETE'; END IF;
 sp_enforce_security('VISITORS',op);
END;
/
CREATE OR REPLACE TRIGGER trg_rates_security
BEFORE INSERT OR UPDATE OR DELETE ON permit_rates
DECLARE op VARCHAR2(10);
BEGIN
 IF INSERTING THEN op:='INSERT'; ELSIF UPDATING THEN op:='UPDATE'; ELSE op:='DELETE'; END IF;
 sp_enforce_security('PERMIT_RATES',op);
END;
/
CREATE OR REPLACE TRIGGER trg_capacity_security
BEFORE INSERT OR UPDATE OR DELETE ON daily_capacity
DECLARE op VARCHAR2(10);
BEGIN
 IF INSERTING THEN op:='INSERT'; ELSIF UPDATING THEN op:='UPDATE'; ELSE op:='DELETE'; END IF;
 sp_enforce_security('DAILY_CAPACITY',op);
END;
/
CREATE OR REPLACE TRIGGER trg_revenue_security
BEFORE INSERT OR UPDATE OR DELETE ON revenue_logs
DECLARE op VARCHAR2(10);
BEGIN
 IF INSERTING THEN op:='INSERT'; ELSIF UPDATING THEN op:='UPDATE'; ELSE op:='DELETE'; END IF;
 sp_enforce_security('REVENUE_LOGS',op);
END;
/
CREATE OR REPLACE TRIGGER trg_permits_security
FOR INSERT OR UPDATE OR DELETE ON permits
COMPOUND TRIGGER
 TYPE ids IS TABLE OF NUMBER INDEX BY PLS_INTEGER;
 g_ids ids; g_n PLS_INTEGER:=0; g_op VARCHAR2(10);
 BEFORE STATEMENT IS BEGIN
 IF INSERTING THEN g_op:='INSERT'; ELSIF UPDATING THEN g_op:='UPDATE'; ELSE g_op:='DELETE'; END IF;
 sp_enforce_security('PERMITS',g_op,0);
 END BEFORE STATEMENT;
 BEFORE EACH ROW IS
 a VARCHAR2(10); b VARCHAR2(10); c NUMBER; d NUMBER; vd DATE; cap NUMBER;
 BEGIN
 IF NOT DELETING THEN
 SELECT activity_id,visit_date,daily_capacity INTO a,vd,cap FROM daily_capacity WHERE capacity_id=:NEW.capacity_id FOR UPDATE;
 SELECT activity_id,category_id INTO b,c FROM permit_rates WHERE rate_id=:NEW.rate_id;
 SELECT category_id INTO d FROM visitors WHERE visitor_id=:NEW.visitor_id;
 IF a<>b OR c<>d OR TRUNC(:NEW.booking_date)>TRUNC(vd) THEN
 sp_log_security('PERMITS',g_op,'DENIED','Incompatible permit information.');
 RAISE_APPLICATION_ERROR(-20022,'Incompatible permit information.'); END IF;
 g_n:=g_n+1; g_ids(g_n):=:NEW.capacity_id;
 END IF;
 END BEFORE EACH ROW;
 AFTER STATEMENT IS n NUMBER; cap NUMBER;
 BEGIN
 FOR i IN 1..g_n LOOP
 SELECT daily_capacity INTO cap FROM daily_capacity WHERE capacity_id=g_ids(i);
 SELECT COUNT(*) INTO n FROM permits WHERE capacity_id=g_ids(i) AND permit_status IN ('Confirmed','Pending');
 IF n>cap THEN sp_log_security('PERMITS',g_op,'DENIED','Daily capacity exceeded.'); RAISE_APPLICATION_ERROR(-20023,'Daily capacity exceeded.'); END IF;
 END LOOP;
 sp_log_security('PERMITS',g_op,'ALLOWED','Date and permit security checks passed.');
 END AFTER STATEMENT;
END;
/
SET SERVEROUTPUT ON
SET LINESIZE 100
SET PAGESIZE 40
SET FEEDBACK OFF
SET VERIFY OFF
SHOW CON_NAME
COLUMN object_name FORMAT A32
SELECT object_name,status FROM user_objects WHERE object_type='TRIGGER' ORDER BY object_name;
