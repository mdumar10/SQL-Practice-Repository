# /*

# SQL Practice Journey — Day 6

Topics Practiced:

* Window Functions
* ROW_NUMBER / RANK / DENSE_RANK
* CTEs
* Running Totals
* LAG Function
* GROUP BY + Analytical Queries
* Revenue Analysis
* User Activity Analysis

Database Used:
food_delivery_db

Notes:

* Solved most questions independently.
* Still improving on multi-step analytical SQL problems.
* Focus today was understanding:
  GROUP BY → CTE → Window Functions workflow.

======================================================
*/

USE food_delivery_db;

SELECT * FROM users;
SELECT * FROM restaurants;
SELECT * FROM orders;
SELECT * FROM order_items;
SELECT * FROM app_events;

-- Q1 — Top 2 Highest Orders Per Restaurant

SELECT
    restaurant_id,
    order_id,
    order_amount
FROM (

    SELECT
        restaurant_id,
        order_id,
        order_amount,

        ROW_NUMBER() OVER (
            PARTITION BY restaurant_id
            ORDER BY order_amount DESC
        ) AS rn

    FROM orders
    WHERE restaurant_id IS NOT NULL

) t

WHERE rn <= 2;


-- Q2 — Latest Order Per City

SELECT
    city,
    user_name,
    order_id,
    order_time

FROM (

    SELECT
        u.city,
        u.user_name,
        o.order_id,
        o.order_time,

        ROW_NUMBER() OVER (
            PARTITION BY u.city
            ORDER BY o.order_time DESC
        ) AS rn

    FROM users u
    JOIN orders o
        ON u.user_id = o.user_id

) t

WHERE rn = 1;


-- Q3 — Previous Event Per User

SELECT
    user_id,
    event_type,
    event_time,

    LAG(event_type) OVER (
        PARTITION BY user_id
        ORDER BY event_time ASC
    ) AS previous_event

FROM app_events;


-- Q4 — Running Orders Count Per User

SELECT
    user_id,
    order_time,

    COUNT(order_id) OVER (
        PARTITION BY user_id
        ORDER BY order_time
    ) AS running_order_count

FROM orders;


-- Q5 — Difference Between Current and Previous Order

SELECT
    user_id,
    current_amount,
    previous_amount,

    current_amount - previous_amount AS total_difference

FROM (

    SELECT
        user_id,

        order_amount AS current_amount,

        LAG(order_amount) OVER (
            PARTITION BY user_id
            ORDER BY order_time ASC
        ) AS previous_amount

    FROM orders

) t;


-- Q6 — Rank Restaurants By Revenue
-- Not able to complete fully yet

/*
SELECT
    r.restaurant_name,
    SUM(o.order_amount) AS total_revenue,

    ROW_NUMBER() OVER (
        ORDER BY SUM(o.order_amount) DESC
    ) AS revenue_rank

FROM restaurants r
JOIN orders o
    ON r.restaurant_id = o.restaurant_id

GROUP BY r.restaurant_name;
*/


-- Q7 — Dense Rank Users By Spending

WITH cte AS (

    SELECT
        u.user_name,

        SUM(o.order_amount) AS total_spending

    FROM users u
    JOIN orders o
        ON u.user_id = o.user_id

    GROUP BY u.user_name
)

SELECT
    user_name,
    total_spending,

    DENSE_RANK() OVER (
        ORDER BY total_spending DESC
    ) AS spending_rank

FROM cte;

-- Took around 10 minutes


-- Q8 — Latest 3 App Events Per User

SELECT
    user_id,
    event_type,
    event_time

FROM (

    SELECT
        user_id,
        event_type,
        event_time,

        ROW_NUMBER() OVER (
            PARTITION BY user_id
            ORDER BY event_time DESC
        ) AS rn

    FROM app_events

) t

WHERE rn <= 3;


-- Q9 — Time Gap Between App Events

WITH cte AS (

    SELECT
        user_id,

        event_time AS current_event_time,

        LAG(event_time) OVER (
            PARTITION BY user_id
            ORDER BY event_time ASC
        ) AS previous_event_time

    FROM app_events
)

SELECT
    user_id,
    current_event_time,
    previous_event_time,

    TIMESTAMPDIFF(
        MINUTE,
        previous_event_time,
        current_event_time
    ) AS time_gap_minutes

FROM cte;


-- Q10 — Running Revenue Per Restaurant

SELECT
    restaurant_id,
    order_time,
    order_amount,

    SUM(order_amount) OVER (
        PARTITION BY restaurant_id
        ORDER BY order_time ASC
    ) AS running_revenue

FROM orders;


-- Hard Q1 — Top Spending Restaurant Per City
-- Started but not completed yet

SELECT
    city,
    restaurant_name,
    total_revenue;



-- ////////////   harder sql 

-- Hard Q2 — User Daily Revenue Ranking
-- For each day, who spent the most money inside each city
-- city
-- order_date
-- user_name
-- daily_user_revenue
-- revenue_rank
with cte as (
select 
		u.city,
		DATE(o.order_time) AS order_date,
		u.user_name,
		SUM(o.order_amount) AS daily_user_revenue
from users u 
join orders o 
on u.user_id = o.user_id
group by
		 u.city,
        DATE(o.order_time),
        o.user_id,
        u.user_name)
select*
from(
select 
city,
        order_date,
        user_name,
        daily_user_revenue,

row_number()over(partition by city ,order_date
order by daily_user_revenue desc) as rn 
from cte 


)t
WHERE rn = 1;

-- Most Active User Per Day
-- Who used the app the most each day?

with cte as (
SELECT 
    DATE(ae.event_time) AS event_date,

    u.user_name,

    COUNT(*) AS total_events

FROM users u
JOIN app_events ae
ON ae.user_id = u.user_id

GROUP BY 
    DATE(ae.event_time),
    u.user_name)
select*
from(
select
event_date,
user_name,
total_events,
rank()over(
partition by event_date
order by total_events desc ) as rn 
from cte 
)t
WHERE rn = 1;


-- Find the total revenue per payment method for only delivered orders.
-- Output columns: payment_method, total_orders, total_revenue
SELECT
    payment_method,

    COUNT(order_id) AS total_orders,

    SUM(order_amount) AS total_revenue

FROM orders

WHERE order_status = 'Delivered'

GROUP BY payment_method;



-- Problem 3 (SQL Interview Level)

-- Question:
-- Find the top spending user per city along with their total spending and rank.
-- But only show users whose total spending is above 1000.



WITH cte AS (

    SELECT 
        u.user_name,
        u.user_id,
        u.city,

        SUM(o.order_amount) AS cust_spending 

    FROM users u 
    JOIN orders o 
    ON u.user_id = o.user_id

    GROUP BY
        u.user_id,
        u.user_name,
        u.city
)

SELECT 
    user_name,
    user_id,
    city,
    cust_spending,

    ROW_NUMBER() OVER (
        PARTITION BY city
        ORDER BY cust_spending DESC
    ) AS ranking

FROM cte

WHERE cust_spending > 1000;





