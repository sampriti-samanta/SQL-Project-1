
-- =====================================================
-- PROJECT: PIZZA SALES ANALYSIS USING SQL
-- AUTHOR: SAMPRITI SAMANTA
-- DATABASE: PIZZA SALES
-- =====================================================


-- =====================================================
-- 1. BASIC ANALYSIS
-- =====================================================

-- Q1. Retrieve the total number of orders placed.

SELECT
    COUNT(order_id) AS total_orders
FROM orders;


-- Q2. Calculate the total revenue generated from pizza sales.

SELECT
    ROUND(SUM(od.quantity * p.price), 2) AS total_sales
FROM order_details od
JOIN pizzas p
    ON p.pizza_id = od.pizza_id;


-- Q3. Identify the highest-priced pizza.

SELECT
    pt.name,
    p.price
FROM pizza_types pt
JOIN pizzas p
    ON pt.pizza_type_id = p.pizza_type_id
ORDER BY p.price DESC
LIMIT 1;


-- Q4. Identify the most common pizza size ordered.

SELECT
    p.size,
    SUM(od.quantity) AS total_quantity
FROM pizzas p
JOIN order_details od
    ON p.pizza_id = od.pizza_id
GROUP BY p.size
ORDER BY total_quantity DESC;


-- Q5. List the top 5 most ordered pizza types
-- along with their quantities.

SELECT
    pt.name,
    SUM(od.quantity) AS quantity
FROM pizza_types pt
JOIN pizzas p
    ON pt.pizza_type_id = p.pizza_type_id
JOIN order_details od
    ON od.pizza_id = p.pizza_id
GROUP BY pt.name
ORDER BY quantity DESC
LIMIT 5;



-- =====================================================
-- 2. INTERMEDIATE ANALYSIS
-- =====================================================

-- Q6. Find the total quantity of each pizza category ordered.

SELECT
    pt.category,
    SUM(od.quantity) AS quantity
FROM pizza_types pt
JOIN pizzas p
    ON pt.pizza_type_id = p.pizza_type_id
JOIN order_details od
    ON od.pizza_id = p.pizza_id
GROUP BY pt.category
ORDER BY quantity DESC;


-- Q7. Determine the distribution of orders by hour of the day.

SELECT
    HOUR(order_time) AS hour,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY HOUR(order_time)
ORDER BY hour;


-- Q8. Find the category-wise distribution of pizza types.

SELECT
    category,
    COUNT(name) AS total_pizza_types
FROM pizza_types
GROUP BY category;


-- Q9. Calculate the average number of pizzas ordered per day.

SELECT
    ROUND(AVG(quantity), 0) AS average_pizza_sales_per_day
FROM (
    SELECT
        o.order_date,
        SUM(od.quantity) AS quantity
    FROM orders o
    JOIN order_details od
        ON o.order_id = od.order_id
    GROUP BY o.order_date
) AS order_quantity;


-- Q10. Determine the top 3 most ordered pizza types
-- based on revenue.

SELECT
    pt.name,
    SUM(od.quantity * p.price) AS revenue
FROM pizza_types pt
JOIN pizzas p
    ON pt.pizza_type_id = p.pizza_type_id
JOIN order_details od
    ON od.pizza_id = p.pizza_id
GROUP BY pt.name
ORDER BY revenue DESC
LIMIT 3;



-- =====================================================
-- 3. ADVANCED ANALYSIS
-- =====================================================

-- Q11. Calculate the percentage contribution of
-- each pizza type to total revenue.

SELECT
    pt.name,
    ROUND(
        SUM(od.quantity * p.price) /
        (SELECT SUM(od2.quantity * p2.price)
         FROM order_details od2
         JOIN pizzas p2
             ON p2.pizza_id = od2.pizza_id) * 100,
        2
    ) AS revenue_percentage
FROM pizza_types pt
JOIN pizzas p
    ON pt.pizza_type_id = p.pizza_type_id
JOIN order_details od
    ON od.pizza_id = p.pizza_id
GROUP BY pt.name
ORDER BY revenue_percentage DESC;


-- Q12. Analyze the cumulative revenue generated over time.

SELECT
    order_date,
    SUM(revenue) OVER (ORDER BY order_date) AS cumulative_revenue
FROM (
    SELECT
        o.order_date,
        SUM(od.quantity * p.price) AS revenue
    FROM order_details od
    JOIN pizzas p
        ON od.pizza_id = p.pizza_id
    JOIN orders o
        ON o.order_id = od.order_id
    GROUP BY o.order_date
) AS sales;


-- Q13. Determine the top 3 most ordered pizza types
-- based on revenue for each pizza category.

SELECT
    category,
    name,
    revenue
FROM (
    SELECT
        category,
        name,
        revenue,
        RANK() OVER (
            PARTITION BY category
            ORDER BY revenue DESC
        ) AS rn
    FROM (
        SELECT
            pt.category,
            pt.name,
            SUM(od.quantity * p.price) AS revenue
        FROM pizza_types pt
        JOIN pizzas p
            ON pt.pizza_type_id = p.pizza_type_id
        JOIN order_details od
            ON p.pizza_id = od.pizza_id
        GROUP BY pt.category, pt.name
    ) AS a
) AS b
WHERE rn <= 3;
