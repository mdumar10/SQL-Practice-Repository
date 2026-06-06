/*
===========================================================
SQL PRACTICE - INTERVIEW PROBLEMS
Topics: Joins, Aggregations, CTE, Window Functions
Dataset: E-commerce (customers, orders, payments, items)
===========================================================
*/

-- =========================================================
-- BASE TABLE EXPLORATION
-- =========================================================

SELECT * FROM customers LIMIT 20;
SELECT * FROM orders LIMIT 20;
SELECT * FROM order_items LIMIT 20;
SELECT * FROM order_payments LIMIT 20;
SELECT * FROM order_reviews LIMIT 20;
SELECT * FROM products LIMIT 20;
SELECT * FROM sellers LIMIT 20;
SELECT * FROM product_category LIMIT 20;
SELECT * FROM geolocation LIMIT 20;

-- =========================================================
-- Q1: Top 3 Customers by Total Spending per State
-- =========================================================

WITH cte AS (
    SELECT
        c.customer_state,
        c.customer_unique_id,
        SUM(op.payment_value) AS total_spending
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_payments op
        ON o.order_id = op.order_id
    GROUP BY
        c.customer_state,
        c.customer_unique_id
)

SELECT
    customer_state,
    customer_unique_id,
    total_spending
FROM (
    SELECT
        customer_state,
        customer_unique_id,
        total_spending,
        ROW_NUMBER() OVER (
            PARTITION BY customer_state
            ORDER BY total_spending DESC
        ) AS rn
    FROM cte
) t
WHERE rn <= 3;

-- =========================================================
-- Q2: Average Order Value per State (Only Successful Payments)
-- =========================================================

WITH successful_payments AS (
    SELECT
        o.order_id,
        c.customer_state,
        op.payment_value
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_payments op
        ON o.order_id = op.order_id
    WHERE op.payment_status = 'success'
),

order_level AS (
    SELECT
        order_id,
        customer_state,
        SUM(payment_value) AS order_revenue
    FROM successful_payments
    GROUP BY order_id, customer_state
)

SELECT
    customer_state,
    SUM(order_revenue) / COUNT(DISTINCT order_id) AS aov
FROM order_level
GROUP BY customer_state;

-- =========================================================
-- Q3: Top 3 Customers by Number of Orders per State
-- =========================================================

WITH cte AS (
    SELECT
        c.customer_state,
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    GROUP BY
        c.customer_state,
        c.customer_unique_id
)

SELECT
    customer_state,
    customer_unique_id,
    total_orders
FROM (
    SELECT
        customer_state,
        customer_unique_id,
        total_orders,
        ROW_NUMBER() OVER (
            PARTITION BY customer_state
            ORDER BY total_orders DESC
        ) AS rn
    FROM cte
) t
WHERE rn <= 3;

-- =========================================================
-- Q4: Top Product Category per State
-- =========================================================

WITH cte AS (
    SELECT
        c.customer_state,
        COALESCE(p.product_category_name, 'unknown') AS product_category_name,
        SUM(oi.price) AS revenue
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN products p
        ON p.product_id = oi.product_id
    GROUP BY
        c.customer_state,
        p.product_category_name
)

SELECT
    customer_state,
    product_category_name,
    revenue
FROM (
    SELECT
        customer_state,
        product_category_name,
        revenue,
        ROW_NUMBER() OVER (
            PARTITION BY customer_state
            ORDER BY revenue DESC
        ) AS rn
    FROM cte
) t
WHERE rn = 1;

-- =========================================================
-- Q5: Top 10 Sellers by Revenue
-- =========================================================

SELECT
    seller_id,
    SUM(price) AS total_revenue
FROM order_items
GROUP BY seller_id
ORDER BY total_revenue DESC
LIMIT 10;

-- =========================================================
-- Q6: Orders per Customer State
-- =========================================================

SELECT
    c.customer_state,
    COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
GROUP BY c.customer_state;

-- =========================================================
-- Q7: Most Sold Product Category
-- =========================================================

SELECT
    p.product_category_name,
    COUNT(oi.order_id) AS units_sold
FROM products p
JOIN order_items oi
    ON p.product_id = oi.product_id
GROUP BY p.product_category_name
ORDER BY units_sold DESC
LIMIT 1;

-- =========================================================
-- Q8: Top Seller in Each State
-- =========================================================

WITH cte AS (
    SELECT
        s.seller_state,
        s.seller_id,
        SUM(oi.price) AS seller_revenue
    FROM order_items oi
    JOIN sellers s
        ON s.seller_id = oi.seller_id
    GROUP BY s.seller_id, s.seller_state
)

SELECT
    seller_state,
    seller_id,
    seller_revenue
FROM (
    SELECT
        seller_state,
        seller_id,
        seller_revenue,
        ROW_NUMBER() OVER (
            PARTITION BY seller_state
            ORDER BY seller_revenue DESC
        ) AS rn
    FROM cte
) t
WHERE rn = 1;
