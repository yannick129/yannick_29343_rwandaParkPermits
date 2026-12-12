-- Yannick Credo MUSEMAKWELI | Student ID: 29343 | Group C
-- Rwanda Parks Visitor and Permit Tracking System | Phase VI
-- Reconstruction for a Phase IV/V baseline ONLY; not for an already upgraded schema.
CREATE TABLE holidays (holiday_date DATE PRIMARY KEY, holiday_name VARCHAR2(100) NOT NULL) TABLESPACE parks_data;
INSERT INTO holidays VALUES (DATE '2027-01-01','New Year Day');
INSERT INTO holidays VALUES (DATE '2027-01-02','Day after New Year');
ALTER TABLE audit_logs ADD (db_username VARCHAR2(128), table_name VARCHAR2(30), operation VARCHAR2(10), result VARCHAR2(7), details VARCHAR2(200));
ALTER TABLE audit_logs ADD CONSTRAINT ck_audit_result CHECK (result IN ('ALLOWED','DENIED'));
CREATE SEQUENCE seq_audit_id START WITH 1;
COMMIT;
CREATE OR REPLACE PACKAGE pkg_security_test AS
 PROCEDURE set_test_date(p_date DATE);
 PROCEDURE reset_test_date;
 FUNCTION effective_date RETURN DATE;
END;
/
CREATE OR REPLACE PACKAGE BODY pkg_security_test AS
 g_date DATE;
 PROCEDURE set_test_date(p_date DATE) IS BEGIN
 IF SYS_CONTEXT('USERENV','SESSION_USER') <> 'YANNICK_ADMIN' THEN RAISE_APPLICATION_ERROR(-20021,'Administrator only'); END IF;
 g_date:=TRUNC(p_date); END;
 PROCEDURE reset_test_date IS BEGIN g_date:=NULL; END;
 FUNCTION effective_date RETURN DATE IS BEGIN RETURN NVL(g_date,TRUNC(SYSDATE)); END;
END;
/
CREATE OR REPLACE FUNCTION fn_is_restricted(p_date DATE) RETURN NUMBER IS
 n NUMBER;
BEGIN
 SELECT COUNT(*) INTO n FROM holidays WHERE holiday_date=TRUNC(p_date);
 IF TRUNC(p_date)-TRUNC(p_date,'IW') < 5 OR n>0 THEN RETURN 1; END IF;
 RETURN 0;
END;
/
CREATE OR REPLACE PROCEDURE sp_log_security(p_table VARCHAR2,p_operation VARCHAR2,p_result VARCHAR2,p_details VARCHAR2) IS
 PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
 INSERT INTO audit_logs(audit_id,action_name,db_username,table_name,operation,result,details)
 VALUES(seq_audit_id.NEXTVAL,p_operation,SYS_CONTEXT('USERENV','SESSION_USER'),p_table,p_operation,p_result,p_details);
 COMMIT;
EXCEPTION WHEN OTHERS THEN ROLLBACK; RAISE;
END;
/
CREATE OR REPLACE PROCEDURE sp_enforce_security(p_table VARCHAR2,p_operation VARCHAR2,p_log_allowed NUMBER DEFAULT 1) IS
 d DATE:=pkg_security_test.effective_date;
BEGIN
 IF fn_is_restricted(d)=1 THEN
 sp_log_security(p_table,p_operation,'DENIED','Restricted date: '||TO_CHAR(d,'YYYY-MM-DD'));
 RAISE_APPLICATION_ERROR(-20020,'Operation denied: weekdays and holidays are restricted.');
 END IF;
 IF p_log_allowed=1 THEN sp_log_security(p_table,p_operation,'ALLOWED','Date security check passed.'); END IF;
END;
/
SET SERVEROUTPUT ON
SET LINESIZE 100
SET PAGESIZE 40
SET FEEDBACK OFF
SET VERIFY OFF
SHOW CON_NAME
SELECT holiday_date,holiday_name FROM holidays ORDER BY holiday_date;
