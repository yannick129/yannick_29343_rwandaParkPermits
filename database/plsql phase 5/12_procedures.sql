CREATE OR REPLACE PROCEDURE sp_register_visitor(p_visitor_id VARCHAR2,p_category_id NUMBER,p_first_name VARCHAR2,p_last_name VARCHAR2) IS
BEGIN INSERT INTO visitors(visitor_id,category_id,first_name,last_name) VALUES(p_visitor_id,p_category_id,p_first_name,p_last_name); DBMS_OUTPUT.PUT_LINE('Visitor registered successfully.');
EXCEPTION WHEN DUP_VAL_ON_INDEX THEN RAISE_APPLICATION_ERROR(-20001,'Visitor ID already exists.'); END;
/
CREATE OR REPLACE PROCEDURE sp_issue_permit(p_permit_id VARCHAR2,p_visitor_id VARCHAR2,p_rate_id NUMBER,p_capacity_id NUMBER,p_booking_date DATE,p_time_slot VARCHAR2) IS
 v_activity VARCHAR2(10); v_visit_date DATE; v_rate_activity VARCHAR2(10); v_rate_category NUMBER; v_visitor_category NUMBER;
BEGIN
 SELECT activity_id,visit_date INTO v_activity,v_visit_date FROM daily_capacity WHERE capacity_id=p_capacity_id FOR UPDATE;
 SELECT activity_id,category_id INTO v_rate_activity,v_rate_category FROM permit_rates WHERE rate_id=p_rate_id;
 SELECT category_id INTO v_visitor_category FROM visitors WHERE visitor_id=p_visitor_id;
 IF v_activity<>v_rate_activity OR v_rate_category<>v_visitor_category THEN RAISE_APPLICATION_ERROR(-20002,'Incompatible activity or visitor category.'); END IF;
 IF TRUNC(p_booking_date)>TRUNC(v_visit_date) THEN RAISE_APPLICATION_ERROR(-20003,'Invalid booking date.'); END IF;
 IF fn_check_daily_capacity(p_capacity_id)<=0 THEN RAISE_APPLICATION_ERROR(-20004,'Daily capacity reached.'); END IF;
 INSERT INTO permits(permit_id,visitor_id,rate_id,capacity_id,booking_date,time_slot,permit_status) VALUES(p_permit_id,p_visitor_id,p_rate_id,p_capacity_id,p_booking_date,p_time_slot,'Pending');
 DBMS_OUTPUT.PUT_LINE('Permit issued successfully.');
END;
/
CREATE OR REPLACE PROCEDURE sp_cancel_permit(p_permit_id VARCHAR2) IS v_status VARCHAR2(15); v_paid NUMBER;
BEGIN
 SELECT permit_status INTO v_status FROM permits WHERE permit_id=p_permit_id FOR UPDATE;
 SELECT COUNT(*) INTO v_paid FROM revenue_logs WHERE permit_id=p_permit_id AND payment_status='Paid';
 IF v_paid>0 THEN RAISE_APPLICATION_ERROR(-20005,'Paid permit requires refund processing.'); END IF;
 IF v_status='Cancelled' THEN RAISE_APPLICATION_ERROR(-20006,'Permit already cancelled.'); END IF;
 UPDATE permits SET permit_status='Cancelled' WHERE permit_id=p_permit_id;
 DBMS_OUTPUT.PUT_LINE('Permit cancelled successfully.');
END;
/
CREATE OR REPLACE PROCEDURE sp_record_payment(p_revenue_id NUMBER,p_permit_id VARCHAR2) IS v_rate_id NUMBER; v_amount NUMBER; v_status VARCHAR2(15); v_paid NUMBER;
BEGIN
 SELECT rate_id,permit_status INTO v_rate_id,v_status FROM permits WHERE permit_id=p_permit_id FOR UPDATE;
 IF v_status='Cancelled' THEN RAISE_APPLICATION_ERROR(-20007,'Cannot pay for a cancelled permit.'); END IF;
 SELECT COUNT(*) INTO v_paid FROM revenue_logs WHERE permit_id=p_permit_id AND payment_status='Paid';
 IF v_paid>0 THEN RAISE_APPLICATION_ERROR(-20008,'Permit already paid.'); END IF;
 v_amount:=fn_permit_price(v_rate_id);
 UPDATE revenue_logs SET payment_status='Paid',amount=v_amount WHERE permit_id=p_permit_id AND payment_status='Unpaid';
 IF SQL%ROWCOUNT=0 THEN INSERT INTO revenue_logs(revenue_id,permit_id,payment_status,amount) VALUES(p_revenue_id,p_permit_id,'Paid',v_amount); END IF;
 UPDATE permits SET permit_status='Confirmed' WHERE permit_id=p_permit_id;
 DBMS_OUTPUT.PUT_LINE('Payment recorded successfully.');
END;
/
