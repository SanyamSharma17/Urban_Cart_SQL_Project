-- SECTION 1: BUSINESS KPIs

-- Q1. Calculate the total number of orders placed during 2025.

SELECT
    COUNT(*) AS total_orders
FROM orders; 

-- Q2. Calculate total collected revenue from successful payments.

SELECT
    SUM(payment_amount) AS total_revenue
FROM payments
WHERE payment_status = 'Paid'; 


 -- Q3. Calculate the number of unique customers who placed orders.

SELECT
    COUNT(DISTINCT customer_id) AS unique_customers
FROM orders;

-- Q4. Calculate the average paid order value (AOV).

SELECT
    ROUND(AVG(payment_amount), 2) AS average_order_value
FROM payments
WHERE payment_status = 'Paid'; 

-- Q5. Calculate the order cancellation rate using CTE.

WITH Order_Analysis AS (
    SELECT
        COUNT(*) AS total_orders,
        (SELECT COUNT(*)
         FROM orders
         WHERE order_status = 'Cancelled') AS cancelled_orders
    FROM orders
)
SELECT
    total_orders,
    cancelled_orders,
    ROUND(cancelled_orders * 100.0 / total_orders, 2)
        AS cancellation_rate
FROM Order_Analysis;

-- Q6. Calculate monthly collected revenue.

SELECT
    DATE_FORMAT(o.order_date, '%Y-%m') AS month,
    SUM(p.payment_amount) AS monthly_revenue
FROM orders o
JOIN payments p
ON o.order_id = p.order_id
WHERE p.payment_status = 'Paid'
GROUP BY month
ORDER BY month ASC;

-- Q7. Identify the highest revenue-generating month.

SELECT
    DATE_FORMAT(o.order_date, '%Y-%m') AS month,
    SUM(p.payment_amount) AS monthly_revenue
FROM orders o
JOIN payments p
ON o.order_id = p.order_id
WHERE p.payment_status = 'Paid'
GROUP BY month
ORDER BY monthly_revenue DESC
LIMIT 1;


-- Q8. Calculate quarterly collected revenue.
SELECT
    YEAR(o.order_date) AS year,
    QUARTER(o.order_date) AS quarter,
    SUM(p.payment_amount) AS quarterly_revenue
FROM orders o
JOIN payments p
ON o.order_id = p.order_id
WHERE p.payment_status = 'Paid'
GROUP BY year, quarter
ORDER BY year, quarter; 

-- Q9. Identify the top 5 cities by collected revenue.
 SELECT
    c.city,
    SUM(p.payment_amount) AS total_revenue
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
JOIN payments p
ON o.order_id = p.order_id
WHERE p.payment_status = 'Paid'
GROUP BY c.city
ORDER BY total_revenue DESC
LIMIT 5;

-- Q10. Calculate each state's percentage contribution to revenue.

WITH State_Revenue AS (
    SELECT
        c.state,
        SUM(p.payment_amount) AS total_revenue
    FROM customers c
    JOIN orders o
    ON c.customer_id = o.customer_id
    JOIN payments p
    ON o.order_id = p.order_id
    WHERE p.payment_status = 'Paid'
    GROUP BY c.state
)
SELECT
    state,
    total_revenue,
    ROUND(total_revenue * 100.0 /
        SUM(total_revenue) OVER(), 2) AS revenue_percentage
FROM State_Revenue
ORDER BY total_revenue DESC;

-- =========================================
-- SECTION 3: CUSTOMER BEHAVIOUR ANALYSIS
-- =========================================

-- Q11. Identify the top 10 spending customers.
 SELECT
    c.customer_id,
    c.customer_name,
    SUM(p.payment_amount) AS total_spending
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
JOIN payments p
ON o.order_id = p.order_id
WHERE p.payment_status = 'Paid'
GROUP BY c.customer_id, c.customer_name
ORDER BY total_spending DESC, c.customer_id
LIMIT 10;

-- Q12. Identify customers who placed multiple orders.
 SELECT
    c.customer_id,
    c.customer_name,
    COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(o.order_id) > 1
ORDER BY total_orders DESC;

-- Q13 . Identify customers who have never placed an order.
 SELECT
    c.customer_id,
    c.customer_name,
    c.city,
    c.state
FROM customers c
LEFT JOIN orders o
ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL; 

-- Q14. Identify customers whose total spending is above average.
 WITH Customer_Spending AS (
    SELECT
        c.customer_id,
        c.customer_name,
        SUM(p.payment_amount) AS total_spending
    FROM customers c
    JOIN orders o
    ON c.customer_id = o.customer_id
    JOIN payments p
    ON o.order_id = p.order_id
    WHERE p.payment_status = 'Paid'
    GROUP BY c.customer_id, c.customer_name
)
SELECT *
FROM Customer_Spending
WHERE total_spending > (
    SELECT AVG(total_spending)
    FROM Customer_Spending
)
ORDER BY total_spending DESC;  

-- =========================================
-- SECTION 4: PAYMENT ANALYSIS
-- =========================================

-- Q15. Identify the most popular payment method.

SELECT
    payment_method,
    COUNT(*) AS total_transactions
FROM payments
GROUP BY payment_method
ORDER BY total_transactions DESC;  

-- Q16. Calculate collected revenue by payment method.

SELECT
    payment_method,
    SUM(payment_amount) AS total_revenue
FROM payments
WHERE payment_status = 'Paid'
GROUP BY payment_method
ORDER BY total_revenue DESC; 

-- Q17. Calculate the total refunded amount.

SELECT
    COUNT(*) AS refunded_transactions,
    SUM(payment_amount) AS total_refunded_amount
FROM payments
WHERE payment_status = 'Refunded'; 

-- Q18. Calculate the transaction value of cancelled orders.

SELECT
    COUNT(o.order_id) AS cancelled_orders,
    SUM(p.payment_amount) AS cancelled_order_value
FROM orders o
JOIN payments p
ON o.order_id = p.order_id
WHERE o.order_status = 'Cancelled'; 

-- =========================================
-- SECTION 5: DELIVERY PERFORMANCE ANALYSIS
-- =========================================

-- Q19 . Calculate the average delivery time in days.

SELECT
    ROUND(AVG(DATEDIFF(d.actual_date, o.order_date)), 2)
        AS average_delivery_days
FROM orders o
JOIN deliveries d
ON o.order_id = d.order_id
WHERE o.order_status = 'Delivered'
AND d.actual_date IS NOT NULL; 

-- Q20. Categorise deliveries based on delivery performance.
 SELECT
    CASE
        WHEN d.actual_date < d.expected_date THEN 'Early'
        WHEN d.actual_date = d.expected_date THEN 'On Time'
        ELSE 'Late'
    END AS delivery_status,
    COUNT(*) AS total_deliveries
FROM deliveries d
JOIN orders o
ON d.order_id = o.order_id
WHERE o.order_status = 'Delivered'
AND d.actual_date IS NOT NULL
GROUP BY delivery_status
ORDER BY total_deliveries DESC;