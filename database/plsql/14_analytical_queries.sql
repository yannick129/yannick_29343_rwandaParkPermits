SELECT park_name,total_revenue,RANK() OVER(ORDER BY total_revenue DESC) revenue_rank FROM vw_park_revenue;
SELECT * FROM (SELECT visitor_id,permit_id,booking_date,ROW_NUMBER() OVER(PARTITION BY visitor_id ORDER BY booking_date,permit_id) permit_number FROM permits) WHERE ROWNUM<=10;
SELECT * FROM (SELECT revenue_id,amount,SUM(amount) OVER(ORDER BY revenue_id ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) running_revenue FROM revenue_logs WHERE payment_status='Paid' ORDER BY revenue_id) WHERE ROWNUM<=10;
-- Booking month, not payment month.
WITH monthly_revenue AS (SELECT TRUNC(p.booking_date,'MM') month_date,SUM(r.amount) revenue FROM permits p JOIN revenue_logs r ON p.permit_id=r.permit_id WHERE r.payment_status='Paid' GROUP BY TRUNC(p.booking_date,'MM')) SELECT TO_CHAR(month_date,'YYYY-MM') month,revenue,LAG(revenue) OVER(ORDER BY month_date) previous_month_revenue FROM monthly_revenue;
SELECT rate_id,activity_id,permit_price,DENSE_RANK() OVER(ORDER BY permit_price DESC) price_rank FROM permit_rates;
