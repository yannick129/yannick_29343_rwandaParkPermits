CREATE OR REPLACE FUNCTION fn_check_daily_capacity(p_capacity_id NUMBER) RETURN NUMBER IS
 v_capacity NUMBER; v_booked NUMBER;
BEGIN
 SELECT daily_capacity INTO v_capacity FROM daily_capacity WHERE capacity_id=p_capacity_id;
 SELECT COUNT(*) INTO v_booked FROM permits WHERE capacity_id=p_capacity_id AND permit_status IN ('Confirmed','Pending');
 RETURN GREATEST(v_capacity-v_booked,0);
END;
/
CREATE OR REPLACE FUNCTION fn_permit_price(p_rate_id NUMBER) RETURN NUMBER IS v_price NUMBER;
BEGIN SELECT permit_price INTO v_price FROM permit_rates WHERE rate_id=p_rate_id; RETURN v_price; END;
/
CREATE OR REPLACE FUNCTION fn_visitor_permit_count(p_visitor_id VARCHAR2) RETURN NUMBER IS v_total NUMBER;
BEGIN SELECT COUNT(*) INTO v_total FROM permits WHERE visitor_id=p_visitor_id; RETURN v_total; END;
/
CREATE OR REPLACE FUNCTION fn_park_revenue(p_park_id VARCHAR2) RETURN NUMBER IS v_revenue NUMBER;
BEGIN SELECT NVL(SUM(l.amount),0) INTO v_revenue FROM revenue_logs l JOIN permits p ON l.permit_id=p.permit_id JOIN permit_rates r ON p.rate_id=r.rate_id JOIN park_activities a ON r.activity_id=a.activity_id WHERE a.park_id=p_park_id AND l.payment_status='Paid'; RETURN v_revenue; END;
/
