use sql_project_2;

select * from customers limit 10;
select * from orders limit 10;
select * from order_items limit 10;
select * from products limit 10;
select * from payments limit 10;
select * from refunds limit 10;


-- Q1. What is the distribution of orders by status?
select order_status,
count(*) as count,
ROUND(
    COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders),
    2
) AS percentage
from orders
group by order_status;

-- Q2. What are the total sales, number of completed orders, and average order value?

	WITH completed_orders AS (
    SELECT
        order_id,
        subtotal
    FROM orders
    WHERE order_status = 'completed'
)
SELECT
    SUM(subtotal) AS total_sales,
    COUNT(order_id) AS total_completed_orders,
    ROUND(AVG(subtotal), 2) AS average_order_value
FROM completed_orders;

-- Q3. Which product categories generate the highest sales revenue?

select 
	p.category,
    sum(oi.line_total) as revenue
    from products as p
    inner join order_items as oi
    on p.product_id = oi.product_id
    inner join orders as o
    on oi.order_id = o.order_id
    where o.order_status =  'completed'
    group by p.category
    order by revenue desc;
    
-- q4. Which 10 products generate the highest sales revenue?

with compeleted as (
	select
		order_id
	from orders
    where order_status = 'completed'
)

select
	p.product_id,
	p.product_name,
    sum(oi.line_total) as revenue
    from compeleted as c
    inner join order_items as oi
    on c.order_id = oi.order_id
    inner join products as p
    on oi.product_id = p.product_id
    group by p.product_id,p.product_name
    order by revenue desc
    limit 10;
    
-- Q5. How do sales change month by month over the three-year period?

with completed as (
	select 
		order_id,
        subtotal,
        date_format(ordered_at, '%Y-%m') as month
	from orders
    where order_status = 'completed'
)
select
	month,
    sum(subtotal) as total_sales,
    count(order_id) as total_orders
    from completed
    group by month
    order by month;
    
-- Q6. Measure annual sales growth and compare business performance across years.

with year_sale as (
select
	date_format(ordered_at,'%Y') as year,
    sum(subtotal) as revenue
    from orders
    where order_status = 'completed'
    group by date_format(ordered_at,'%Y')
),

previous as(
select
	year,
    revenue,
    lag(revenue) over(
		order by year) as previous_revenue
from year_sale)

select
	year,
    revenue,
    previous_revenue,
    round(((revenue - previous_revenue)/previous_revenue)*100,2) as revenue_growth
    from previous
    order by year;
    
-- Q7. Who are the top 10 customers based on total purchase value?

with completed as (
	select
    order_id,
    order_total,
    customer_id
    from orders
    where order_status = 'completed'
)

select
	c.customer_id,
    c.customer_segment as segment,
    sum(co.order_total) as purchase_value,
    count(co.order_id) as total_orders
    from completed as co
    inner join customers as c
    on co.customer_id = c.customer_id
    group by c.customer_id,c.customer_segment
    order by purchase_value desc
    limit 10;
    
-- Q8. Which customer segment generates the highest total purchase value?

with complete as(
	select
		order_id,
        order_total,
        customer_id
	from orders
    where order_status = 'completed'
)

select
	c.customer_segment as segment,
    count(distinct co.customer_id) as total_customers,
    count(co.order_id) as total_orders,
    sum(co.order_total) as total_spending
from complete as co
inner join customers as c
on co.customer_id = c.customer_id
group by c.customer_segment
order by total_spending desc;

-- Q9 Which customer acquisition channels bring in the most customers and generate the highest purchase value?

with complete as(
	select
		order_id,
        order_total,
        customer_id
	from orders
    where order_status = 'completed'
)

select
	c.acquisition_channel,
    count(distinct co.customer_id) as total_customers,
    count(co.order_id) as total_orders,
    sum(co.order_total) as total_spending
from complete as co
inner join customers as c
on co.customer_id = c.customer_id
group by c.acquisition_channel
order by total_spending desc;

-- Q10. How many customers are making repeat purchases, and how much purchase value do they generate?

with customerss as (
	select
		customer_id,
        count(order_id) as total_orders,
        sum(order_total) as purchase_value
	from orders
    where order_status = 'completed'
    group by customer_id)
   
select
	case
		when total_orders = 1 then 'one-time'
        else 'repeat'
	end as customer_type,
    count(distinct customer_id) as total_customers,
    sum(total_orders) as total_orders,
    sum(purchase_value) as purchase_value
from customerss
group by customer_type;

-- Q11. How frequently do customers place completed orders?

with customerss as(
	select
		customer_id,
        count(order_id) as total_orders
	from orders 
    where order_status = 'completed'
    group by customer_id)
    
select
	case
		when total_orders = 1 then '1 order'
        when total_orders <=5 then '2-5 orders'
        when total_orders <=10 then '6-10 orders'
        else 'more than 10 orders'
	end as purchase_frequency,
    count(customer_id) as total_customers
from customerss
group by purchase_frequency
order by  purchase_frequency;

-- Q12. Which customer segment has the highest average order value (AOV)?

with segment as (
	select
		c.customer_segment,
        count(o.order_id) as total_orders,
        sum(o.order_total) as purchase_value
	from customers as c
    inner join orders as o
    on c.customer_id = o.customer_id
    where o.order_status = 'completed'
    group by c.customer_segment)
    
select
	customer_segment,
    total_orders,
    round((purchase_value / total_orders),2) as avg_order_value
from segment
order by total_orders desc;

-- Q13. Which countries generate the highest number of customers and completed-order purchase value?

select
	c.country_code,
    count(distinct c.customer_id) as customers,
    count(o.order_id) as total_orders,
    sum(o.order_total) as purchase_value
from customers as c
inner join orders as o
on c.customer_id = o.customer_id
where o.order_status= 'completed'
group by c.country_code
order by purchase_value desc;

-- Q14. Which payment methods are used most frequently, and which generate the highest successful payment value?

select
	payment_method,
    count(payment_id) as successful_payments,
    sum(amount) as payment_value
from payments
where payment_status = 'succeeded'
group by payment_method
order by payment_value desc;

-- Q15. What percentage of payment attempts are successful versus failed?

with pay as(
select
	payment_status,
    count(payment_id) as indivudal,
    (select count(*) from payments) as total_payments
from payments
group by payment_status)

select
	payment_status,
    indivudal,
    round(((indivudal / total_payments) * 100),2) as percentage
from pay;

-- Q16. What are the most common reasons for customers requesting refunds?

select
	refund_reason,
    count(refund_id) as total_refunds,
    sum(amount) as total_refund_amount
from refunds
group by refund_reason
order by total_refunds desc;

-- Q17. How does refund activity change month by month?

select
	date_format(refunded_at,'%Y-%m') as month,
    count(refund_id) as total_refund,
    sum(amount) as refunded_amount
from refunds
group by date_format(refunded_at,'%Y-%m')
order by month;

-- Q18. What percentage of sales value is being refunded?

with completed as (
	select
		sum(subtotal) as total_sales
        from orders
        where order_status = 'completed'
	
    ),

refunddd as(
	select
		sum(amount) as total_refunds
        from refunds)
        
select 
	total_sales,
    total_refunds,
    round(((total_refunds / total_sales) * 100),2) as refund_rate
from completed as c
cross join refunddd as r;

-- Q19. What is the net revenue after deducting refunds from completed-order sales?

with completed as (
	select
		sum(subtotal) as total_sales
        from orders
        where order_status = 'completed'
	
    ),

refunddd as(
	select
		sum(amount) as total_refunds
        from refunds)
        
select 
	total_sales,
    total_refunds,
    round((total_sales - total_refunds),2) as net_revenue
from completed as c
cross join refunddd as r;

-- Q20. What are the key performance metrics of the e-commerce business across the dataset?

with order_count as (
	select
		count(order_id) as total_orders,
        sum(case when order_status = 'completed' then 1 else 0 end) as completed_orders,
        sum(case when order_status = 'completed' then order_total end) as total_sales
        from orders),

customer_count as (
	select
		count(distinct customer_id) as total_customers
	from customers),
    
payment_count as(
	select
		count(payment_id) as successful_payments
	from payments
    where payment_status = 'succeeded'),
    
refund_count as(
	select
		count(refund_id) as total_refunds,
        sum(amount) as refund_amount
	from refunds)
    
select
	o.total_orders,
    o.completed_orders,
    c.total_customers,
    o.total_sales,
    p.successful_payments,
    r.total_refunds,
    r.refund_amount
    from order_count as o
    cross join customer_count as c
    cross join payment_count as p
    cross join refund_count as r;
    
-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

SELECT
    o.order_id,
    o.customer_id,
    o.ordered_at,
    o.order_status,
    o.subtotal,
    o.tax_amount,
    o.shipping_amount,
    o.order_total
FROM orders AS o
WHERE o.order_status = 'completed'
ORDER BY o.ordered_at, o.order_id
LIMIT 45000 OFFSET 0;     

SELECT
    o.order_id,
    o.customer_id,
    o.ordered_at,
    o.order_status,
    o.subtotal,
    o.tax_amount,
    o.shipping_amount,
    o.order_total
FROM orders AS o
WHERE o.order_status = 'completed'
ORDER BY o.ordered_at, o.order_id
LIMIT 44114 OFFSET 45000;
        
        
SELECT
    p.product_id,
    p.product_name,
    p.category,
    SUM(oi.quantity) AS total_quantity_sold,
    SUM(oi.line_total) AS total_revenue
FROM order_items AS oi
INNER JOIN orders AS o
    ON oi.order_id = o.order_id
INNER JOIN products AS p
    ON oi.product_id = p.product_id
WHERE o.order_status = 'completed'
GROUP BY
    p.product_id,
    p.product_name,
    p.category
ORDER BY total_revenue DESC;

SELECT
    c.customer_segment,
    COUNT(DISTINCT c.customer_id) AS total_customers,
    COUNT(o.order_id) AS total_orders,
    SUM(o.order_total) AS total_revenue
FROM customers AS c
INNER JOIN orders AS o
    ON c.customer_id = o.customer_id
WHERE o.order_status = 'completed'
GROUP BY c.customer_segment
ORDER BY total_revenue DESC;

SELECT
    c.acquisition_channel,
    COUNT(DISTINCT c.customer_id) AS total_customers,
    COUNT(o.order_id) AS total_orders,
    SUM(o.order_total) AS total_revenue
FROM customers AS c
INNER JOIN orders AS o
    ON c.customer_id = o.customer_id
WHERE o.order_status = 'completed'
GROUP BY c.acquisition_channel
ORDER BY total_revenue DESC;

SELECT
    c.customer_id,
    c.customer_segment,
    COUNT(o.order_id) AS total_orders,
    SUM(o.order_total) AS total_spending
FROM customers AS c
INNER JOIN orders AS o
    ON c.customer_id = o.customer_id
WHERE o.order_status = 'completed'
GROUP BY
    c.customer_id,
    c.customer_segment
ORDER BY total_spending DESC
LIMIT 10;

WITH customer_orders AS (
    SELECT
        customer_id,
        COUNT(order_id) AS total_orders,
        SUM(order_total) AS total_spending
    FROM orders
    WHERE order_status = 'completed'
    GROUP BY customer_id
)

SELECT
    CASE
        WHEN total_orders = 1 THEN 'One-time'
        ELSE 'Repeat'
    END AS customer_type,
    COUNT(*) AS total_customers,
    SUM(total_orders) AS total_orders,
    SUM(total_spending) AS total_spending
FROM customer_orders
GROUP BY customer_type
ORDER BY total_customers DESC;

WITH customer_orders AS (
    SELECT
        customer_id,
        COUNT(order_id) AS total_orders
    FROM orders
    WHERE order_status = 'completed'
    GROUP BY customer_id
)

SELECT
    CASE
        WHEN total_orders = 1 THEN '1 Order'
        WHEN total_orders BETWEEN 2 AND 5 THEN '2-5 Orders'
        WHEN total_orders BETWEEN 6 AND 10 THEN '6-10 Orders'
        ELSE 'More than 10 Orders'
    END AS purchase_frequency,
    COUNT(*) AS total_customers
FROM customer_orders
GROUP BY purchase_frequency
order by purchase_frequency;