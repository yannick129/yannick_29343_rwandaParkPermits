-- Yannick Credo MUSEMAKWELI | 29343 | Group C | Phase IV
-- Rwanda Parks Visitor and Permit Tracking System
-- Run with F5 in PARKS_ADMIN. Use a dedicated session with no pending changes.
SET SERVEROUTPUT ON
SHOW CON_NAME
DECLARE
  v_count NUMBER;
BEGIN
  SAVEPOINT phase4_test;
  INSERT INTO national_parks VALUES ('ZZT29343','Test Park 29343');
  INSERT INTO visitor_categories VALUES (9999999343,'Test Category 29343');
  INSERT INTO park_activities VALUES ('ZZT29343','ZZT29343','Test Activity');
  INSERT INTO visitors VALUES ('ZZT29343',9999999343,'Test','Visitor');
  INSERT INTO permit_rates VALUES (9999999343,'ZZT29343',9999999343,100,'USD');
  INSERT INTO daily_capacity VALUES (9999999343,'ZZT29343',DATE '2027-01-02',10);
  INSERT INTO permits (permit_id,visitor_id,rate_id,capacity_id,booking_date,time_slot) VALUES ('ZZT29343','ZZT29343',9999999343,9999999343,DATE '2027-01-01','08:00');
  INSERT INTO revenue_logs (revenue_id,permit_id,amount) VALUES (9999999343,'ZZT29343',100);
  INSERT INTO system_users VALUES (9999999343,'test29343','Tester');
  INSERT INTO audit_logs (audit_id,user_id,action_name) VALUES (9999999343,9999999343,'Test');
  DELETE FROM permits WHERE permit_id='ZZT29343';
  SELECT COUNT(*) INTO v_count FROM revenue_logs WHERE revenue_id=9999999343;
  IF v_count != 0 THEN RAISE_APPLICATION_ERROR(-20003,'CASCADE failed'); END IF;
  DBMS_OUTPUT.PUT_LINE('PASS CASCADE: child removed');
  DELETE FROM system_users WHERE user_id=9999999343;
  SELECT COUNT(*) INTO v_count FROM audit_logs WHERE audit_id=9999999343 AND user_id IS NULL;
  IF v_count != 1 THEN RAISE_APPLICATION_ERROR(-20004,'SET NULL failed'); END IF;
  DBMS_OUTPUT.PUT_LINE('PASS SET NULL: audit retained');
  BEGIN
    DELETE FROM national_parks WHERE park_id='ZZT29343';
    RAISE_APPLICATION_ERROR(-20005,'NO ACTION failed');
  EXCEPTION WHEN OTHERS THEN
    IF SQLCODE != -2292 THEN RAISE; END IF;
    DBMS_OUTPUT.PUT_LINE('PASS NO ACTION: '||SQLERRM);
  END;
  ROLLBACK TO phase4_test;
EXCEPTION WHEN OTHERS THEN
  ROLLBACK TO phase4_test;
  RAISE;
END;
/
