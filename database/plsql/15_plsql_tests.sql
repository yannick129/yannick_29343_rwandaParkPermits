SET SERVEROUTPUT ON;
-- Run in a dedicated session without uncommitted work.
BEGIN pkg_park_management.park_revenue_report; END;
/
DECLARE v_id VARCHAR2(10); BEGIN SELECT MIN(visitor_id) INTO v_id FROM permits; pkg_park_management.visitor_permit_report(v_id); END;
/
BEGIN SAVEPOINT bulk_test; pkg_park_management.bulk_cancel_expired(SYSDATE); ROLLBACK TO bulk_test; EXCEPTION WHEN OTHERS THEN ROLLBACK TO bulk_test; RAISE; END;
/
DECLARE c NUMBER; r NUMBER; v VARCHAR2(10); BEGIN SELECT MIN(capacity_id) INTO c FROM daily_capacity; SELECT MIN(rate_id) INTO r FROM permit_rates; SELECT MIN(visitor_id) INTO v FROM visitors; DBMS_OUTPUT.PUT_LINE('Remaining capacity: '||fn_check_daily_capacity(c)); DBMS_OUTPUT.PUT_LINE('Permit price: '||fn_permit_price(r)); DBMS_OUTPUT.PUT_LINE('Visitor permit count: '||fn_visitor_permit_count(v)); DBMS_OUTPUT.PUT_LINE('Park revenue: '||fn_park_revenue('P01')); END;
/
DECLARE c NUMBER; n NUMBER; BEGIN SAVEPOINT registration_test; SELECT MIN(category_id) INTO c FROM visitor_categories; sp_register_visitor('TESTV29343',c,'Test','Visitor'); BEGIN sp_register_visitor('TESTV29343',c,'Test','Visitor'); RAISE_APPLICATION_ERROR(-20900,'Duplicate accepted'); EXCEPTION WHEN OTHERS THEN IF SQLCODE<>-20001 THEN RAISE; END IF; DBMS_OUTPUT.PUT_LINE('PASS: Duplicate visitor rejected.'); END; ROLLBACK TO registration_test; SELECT COUNT(*) INTO n FROM visitors WHERE visitor_id='TESTV29343'; DBMS_OUTPUT.PUT_LINE('Test visitors remaining: '||n); EXCEPTION WHEN OTHERS THEN ROLLBACK TO registration_test; RAISE; END;
/
DECLARE v VARCHAR2(10); r NUMBER; c NUMBER; d DATE; rid NUMBER; s VARCHAR2(15); pay VARCHAR2(10); amt NUMBER; b NUMBER; n NUMBER;
BEGIN SAVEPOINT final_test;
 SELECT visitor_id,rate_id,capacity_id,visit_date INTO v,r,c,d FROM (SELECT v.visitor_id,r.rate_id,d.capacity_id,d.visit_date FROM visitors v JOIN permit_rates r ON v.category_id=r.category_id JOIN daily_capacity d ON r.activity_id=d.activity_id WHERE fn_check_daily_capacity(d.capacity_id)>=1) WHERE ROWNUM=1;
 SELECT NVL(MAX(revenue_id),0)+1 INTO rid FROM revenue_logs;
 b:=fn_check_daily_capacity(c);
 sp_issue_permit('TESTP29343A',v,r,c,d,'09:00'); SELECT permit_status INTO s FROM permits WHERE permit_id='TESTP29343A'; IF s<>'Pending' OR fn_check_daily_capacity(c)<>b-1 THEN RAISE_APPLICATION_ERROR(-20901,'Issue/capacity failed'); END IF;
 sp_cancel_permit('TESTP29343A'); SELECT permit_status INTO s FROM permits WHERE permit_id='TESTP29343A'; IF s<>'Cancelled' OR fn_check_daily_capacity(c)<>b THEN RAISE_APPLICATION_ERROR(-20902,'Cancellation failed'); END IF;
 sp_issue_permit('TESTP29343B',v,r,c,d,'09:00'); sp_record_payment(rid,'TESTP29343B'); SELECT payment_status,amount INTO pay,amt FROM revenue_logs WHERE permit_id='TESTP29343B'; SELECT permit_status INTO s FROM permits WHERE permit_id='TESTP29343B'; IF pay<>'Paid' OR s<>'Confirmed' OR amt<>fn_permit_price(r) THEN RAISE_APPLICATION_ERROR(-20903,'Payment failed'); END IF;
 BEGIN sp_record_payment(rid+1,'TESTP29343B'); RAISE_APPLICATION_ERROR(-20904,'Duplicate payment accepted'); EXCEPTION WHEN OTHERS THEN IF SQLCODE<>-20008 THEN RAISE; END IF; DBMS_OUTPUT.PUT_LINE('PASS: Duplicate payment rejected.'); END;
 BEGIN sp_cancel_permit('TESTP29343B'); RAISE_APPLICATION_ERROR(-20905,'Paid cancellation accepted'); EXCEPTION WHEN OTHERS THEN IF SQLCODE<>-20005 THEN RAISE; END IF; DBMS_OUTPUT.PUT_LINE('PASS: Paid cancellation rejected.'); END;
 BEGIN sp_issue_permit('TESTP29343C',v,r,c,d+1,'09:00'); RAISE_APPLICATION_ERROR(-20906,'Invalid date accepted'); EXCEPTION WHEN OTHERS THEN IF SQLCODE<>-20003 THEN RAISE; END IF; DBMS_OUTPUT.PUT_LINE('PASS: Invalid booking date rejected.'); END;
 UPDATE daily_capacity SET daily_capacity=(SELECT COUNT(*) FROM permits WHERE capacity_id=c AND permit_status IN ('Pending','Confirmed')) WHERE capacity_id=c;
 BEGIN sp_issue_permit('TESTP29343D',v,r,c,d,'09:00'); RAISE_APPLICATION_ERROR(-20907,'Overbooking accepted'); EXCEPTION WHEN OTHERS THEN IF SQLCODE<>-20004 THEN RAISE; END IF; DBMS_OUTPUT.PUT_LINE('PASS: Overbooking prevented.'); END;
 ROLLBACK TO final_test; SELECT COUNT(*) INTO n FROM permits WHERE permit_id IN ('TESTP29343A','TESTP29343B','TESTP29343C','TESTP29343D'); DBMS_OUTPUT.PUT_LINE('Test permits remaining: '||n); DBMS_OUTPUT.PUT_LINE('ALL BUSINESS TESTS PASSED.');
EXCEPTION WHEN OTHERS THEN ROLLBACK TO final_test; RAISE; END;
/
SELECT 'VISITORS' table_name,COUNT(*) total FROM visitors UNION ALL SELECT 'PERMITS',COUNT(*) FROM permits UNION ALL SELECT 'REVENUE_LOGS',COUNT(*) FROM revenue_logs;
SELECT object_type,status,COUNT(*) total FROM user_objects WHERE object_type IN ('FUNCTION','PROCEDURE','PACKAGE','PACKAGE BODY') GROUP BY object_type,status;
SELECT name,type,line,text FROM user_errors;
