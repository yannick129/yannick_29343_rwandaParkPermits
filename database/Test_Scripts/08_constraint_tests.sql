-- Yannick Credo MUSEMAKWELI | 29343 | Group C | Phase IV
-- Rwanda Parks Visitor and Permit Tracking System
-- Run with F5 in PARKS_ADMIN. Use a dedicated session with no pending changes.
SET SERVEROUTPUT ON
SHOW CON_NAME
DECLARE
  v_count NUMBER;
  PROCEDURE reject(p_label VARCHAR2,p_sql VARCHAR2,p_code NUMBER) IS
  BEGIN
    SAVEPOINT individual_test;
    BEGIN
      EXECUTE IMMEDIATE p_sql;
      ROLLBACK TO individual_test;
      RAISE_APPLICATION_ERROR(-20001,p_label||': unexpectedly accepted');
    EXCEPTION WHEN OTHERS THEN
      IF SQLCODE != p_code THEN RAISE; END IF;
      DBMS_OUTPUT.PUT_LINE('PASS '||p_label||': '||SQLERRM);
      ROLLBACK TO individual_test;
    END;
  END;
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
  reject('PK',q'~INSERT INTO national_parks VALUES ('ZZT29343','Other test park')~',-1);
  reject('UQ',q'~INSERT INTO national_parks VALUES ('ZZU29343','Test Park 29343')~',-1);
  reject('FK',q'~UPDATE park_activities SET park_id='ZZM29343' WHERE activity_id='ZZT29343'~',-2291);
  reject('NN',q'~UPDATE visitors SET first_name=NULL WHERE visitor_id='ZZT29343'~',-1407);
  reject('CK capacity',q'~UPDATE daily_capacity SET daily_capacity=0 WHERE capacity_id=9999999343~',-2290);
  reject('CK price',q'~UPDATE permit_rates SET permit_price=-1 WHERE rate_id=9999999343~',-2290);
  reject('CK currency',q'~UPDATE permit_rates SET currency='RWF' WHERE rate_id=9999999343~',-2290);
  reject('CK permit status',q'~UPDATE permits SET permit_status='Invalid' WHERE permit_id='ZZT29343'~',-2290);
  reject('CK payment status',q'~UPDATE revenue_logs SET payment_status='Invalid' WHERE revenue_id=9999999343~',-2290);
  reject('CK amount',q'~UPDATE revenue_logs SET amount=-1 WHERE revenue_id=9999999343~',-2290);
  reject('Read only view',q'~UPDATE vw_confirmed_permits SET time_slot='09:00' WHERE permit_id='ZZT29343'~',-42399);
  SELECT COUNT(*) INTO v_count FROM permits WHERE permit_id='ZZT29343' AND permit_status='Pending';
  IF v_count != 1 THEN RAISE_APPLICATION_ERROR(-20002,'permit default failed'); END IF;
  DBMS_OUTPUT.PUT_LINE('PASS permit default');
  SELECT COUNT(*) INTO v_count FROM revenue_logs WHERE revenue_id=9999999343 AND payment_status='Unpaid';
  IF v_count != 1 THEN RAISE_APPLICATION_ERROR(-20002,'payment default failed'); END IF;
  DBMS_OUTPUT.PUT_LINE('PASS payment default');
  SELECT COUNT(*) INTO v_count FROM audit_logs WHERE audit_id=9999999343 AND action_time IS NOT NULL;
  IF v_count != 1 THEN RAISE_APPLICATION_ERROR(-20002,'timestamp default failed'); END IF;
  DBMS_OUTPUT.PUT_LINE('PASS timestamp default');
  ROLLBACK TO phase4_test;
EXCEPTION WHEN OTHERS THEN
  ROLLBACK TO phase4_test;
  RAISE;
END;
/
