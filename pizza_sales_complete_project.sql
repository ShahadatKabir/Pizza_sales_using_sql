create database pizzahut;

-- RETRIEVE THE TOTAL NUMBER OF ORDERS PLACED-- 

select count(order_id) as total_orders from orders;


-- identify the highest-periced pizza

SELECT 
    pizza_types.name, pizzas.price
FROM
    pizza_types
        JOIN
    pizzas ON pizza_types.pizza_type_id = pizzas.pizza_type_id
ORDER BY pizzas.price DESC
LIMIT 1;


/*calcualte the total revenue generated from pizza salse*/


SELECT 
    ROUND(SUM(order_details.quantity * pizzas.price),2) 
             AS total_sales
FROM
    order_details
        JOIN
    pizzas ON pizzas.pizza_id = order_details.pizza_id



-- identify the most common pizza size ordered


-- SELECT 
--     quantity, COUNT(order_details_id)
-- FROM
--     order_details
-- GROUP BY quantity;

SELECT 
    pizzas.size,
    COUNT(order_details.order_details_id) AS order_count
FROM
    pizzas
        JOIN
    order_details ON pizzas.pizza_id = order_details.pizza_id
GROUP BY pizzas.size
ORDER BY order_count DESC
LIMIT 1;


-- list the top 5 most ordered pizza types along with their quantities

SELECT 
    pizza_types.name, SUM(order_details.quantity) AS quantity
FROM
    pizza_types
        JOIN
    pizzas ON pizza_types.pizza_type_id = pizzas.pizza_type_id
        JOIN
    order_details ON order_details.pizza_id = pizzas.pizza_id
GROUP BY pizza_types.name
ORDER BY quantity DESC
LIMIT 5;


-- join the necessary tables to find the total quantity of each pizza category ordered.

SELECT 
    pizza_types.category,
    SUM(order_details.quantity) AS quantity
FROM
    pizza_types
        JOIN
    pizzas ON pizza_types.pizza_type_id = pizzas.pizza_type_id
        JOIN
    order_details ON order_details.pizza_id = pizzas.pizza_id
GROUP BY pizza_types.category
ORDER BY quantity DESC;



-- determine the distribution of orders by hour of the day-- 

select hour(order_time) as hour, count(order_id) as order_count from orders
group by hour (order_time);

-- join relevant tables to find the category-wise distribution of pizzas

select category , count(name) from pizza_types
group by category;

-- group the orders by date and calculate the average number of pizzas ordered per day

SELECT 
    ROUND(AVG(quantity), 0) as avg_pizza_ordered_per_day
FROM
    (SELECT 
        orders.order_date, SUM(order_details.quantity) AS quantity
    FROM
        orders
    JOIN order_details ON orders.order_id = order_details.order_id
    GROUP BY orders.order_date) AS order_quantity;
    
    
    -- --Determine the top 3 most order pizza types based on revenue

select pizza_types.name,
SUM(order_details.quantity * pizzas.price) as revnue
from pizza_types join pizzas
on pizzas.pizza_type_id= pizza_types.pizza_type_id
join order_details
on order_details.pizza_id = pizzas.pizza_id
group by pizza_types.name order by revnue desc limit 3;

-- calculate the percentage contribution of each pizza type to total revenue

select pizza_types.category,
round(sum(order_details.quantity*pizzas.price) / (select 
round(sum(order_details.quantity * pizzas.price),2) as total_sales
from order_details join pizzas on pizzas.pizza_id=order_details.pizza_id)*100,2) as revenue
from pizza_types join pizzas
on pizza_types.pizza_type_id = pizzas.pizza_type_id
join order_details
on order_details.pizza_id = pizzas.pizza_id
group by pizza_types.category order by revenue desc;

-- Analyze the cumalative revenue generated over time.

select order_date,
sum(revenue) over (order by order_date) as revenue
from
(select orders.order_date,
sum(order_details.quantity*pizzas.price) as revenue
from order_details join pizzas
on order_details.pizza_id=pizzas.pizza_id
join orders
on orders.order_id=order_details.order_id
group by orders.order_date) as sales;

-- determine the top 3 most ordered pizza types
-- based on revenue for each pizza category
select name,revenue from 
(select category,name,revenue,
rank() over (partition by category order by revenue desc) as rn
from
(select pizza_types.category,pizza_types.name,
sum((order_details.quantity)*pizzas.price) as revenue
from pizza_types join pizzas
on pizza_types.pizza_type_id=pizzas.pizza_type_id
join order_details
on order_details.pizza_id= pizzas.pizza_id
group by pizza_types.category,pizza_types.name) as a) as b
where rn<=3;