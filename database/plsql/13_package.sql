CREATE OR REPLACE PACKAGE pkg_park_management AS
 PROCEDURE issue_permit(p_permit_id VARCHAR2,p_visitor_id VARCHAR2,p_rate_id NUMBER,p_capacity_id NUMBER,p_booking_date DATE,p_time_slot VARCHAR2);
 PROCEDURE record_payment(p_revenue_id NUMBER,p_permit_id VARCHAR2);
 FUNCTION remaining_capacity(p_capacity_id NUMBER) RETURN NUMBER;
 PROCEDURE park_revenue_report;
 PROCEDURE visitor_permit_report(p_visitor_id VARCHAR2);
 PROCEDURE bulk_cancel_expired(p_cutoff_date DATE);
END pkg_park_management;
/
CREATE OR REPLACE PACKAGE BODY pkg_park_management AS
 PROCEDURE issue_permit(p_permit_id VARCHAR2,p_visitor_id VARCHAR2,p_rate_id NUMBER,p_capacity_id NUMBER,p_booking_date DATE,p_time_slot VARCHAR2) IS
 BEGIN sp_issue_permit(p_permit_id,p_visitor_id,p_rate_id,p_capacity_id,p_booking_date,p_time_slot); END;
 PROCEDURE record_payment(p_revenue_id NUMBER,p_permit_id VARCHAR2) IS BEGIN sp_record_payment(p_revenue_id,p_permit_id); END;
 FUNCTION remaining_capacity(p_capacity_id NUMBER) RETURN NUMBER IS BEGIN RETURN fn_check_daily_capacity(p_capacity_id); END;
 PROCEDURE park_revenue_report IS
 CURSOR c_parks IS SELECT park_id,park_name FROM national_parks ORDER BY park_name;
 v_park c_parks%ROWTYPE;
 BEGIN OPEN c_parks; LOOP FETCH c_parks INTO v_park; EXIT WHEN c_parks%NOTFOUND; DBMS_OUTPUT.PUT_LINE(v_park.park_name||': USD '||fn_park_revenue(v_park.park_id)); END LOOP; CLOSE c_parks; END;
 PROCEDURE visitor_permit_report(p_visitor_id VARCHAR2) IS
 CURSOR c_permits(v_id VARCHAR2) IS SELECT permit_id,booking_date,permit_status FROM permits WHERE visitor_id=v_id;
 v_count NUMBER:=0;
 BEGIN FOR rec IN c_permits(p_visitor_id) LOOP DBMS_OUTPUT.PUT_LINE(rec.permit_id||' | '||TO_CHAR(rec.booking_date,'YYYY-MM-DD')||' | '||rec.permit_status); v_count:=v_count+1; END LOOP; DBMS_OUTPUT.PUT_LINE('Total permits: '||v_count); END;
 PROCEDURE bulk_cancel_expired(p_cutoff_date DATE) IS
 TYPE t_permit_ids IS TABLE OF permits.permit_id%TYPE; v_ids t_permit_ids;
 BEGIN SAVEPOINT bulk_start;
 SELECT p.permit_id BULK COLLECT INTO v_ids FROM permits p JOIN daily_capacity d ON p.capacity_id=d.capacity_id WHERE p.permit_status='Pending' AND d.visit_date<TRUNC(p_cutoff_date) AND NOT EXISTS(SELECT 1 FROM revenue_logs r WHERE r.permit_id=p.permit_id AND r.payment_status='Paid') FOR UPDATE OF p.permit_status;
 IF v_ids.COUNT>0 THEN FORALL i IN 1..v_ids.COUNT UPDATE permits SET permit_status='Cancelled' WHERE permit_id=v_ids(i) AND permit_status='Pending'; DBMS_OUTPUT.PUT_LINE('Expired permits cancelled: '||SQL%ROWCOUNT); ELSE DBMS_OUTPUT.PUT_LINE('No expired permits found.'); END IF;
 EXCEPTION WHEN OTHERS THEN ROLLBACK TO bulk_start; RAISE;
 END;
END pkg_park_management;
/
