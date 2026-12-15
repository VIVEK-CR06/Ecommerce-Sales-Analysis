use sql_project_2;

-- ============================= --
-- CUSTOMER TABLE DATA PROFILING --
-- ============================= --
-- 1. Unique countries

SELECT DISTINCT country_code
FROM stg_customers
ORDER BY country_code;
-- 2. Acquisition channels

SELECT DISTINCT acquisition_channel
FROM stg_customers
ORDER BY acquisition_channel;

-- 3. Customer segments

SELECT DISTINCT customer_segment
FROM stg_customers
ORDER BY customer_segment;

-- 4. Registration date range

SELECT
    MIN(created_at) AS first_registration,
    MAX(created_at) AS last_registration
FROM stg_customers;

-- date validity

SELECT
    COUNT(*) AS total_customers,
    SUM(STR_TO_DATE(created_at, '%Y-%m-%d') IS NULL) AS invalid_dates
FROM stg_customers;

-- ======================================= --
-- PRODUCTS TABLE PROFILING --
-- ======================================= --

select count(*) from stg_products;

select * from stg_products limit 10;

describe stg_products;

-- null value checking --

SELECT
    SUM(product_id IS NULL) AS null_product_id,
    SUM(sku IS NULL) AS null_sku,
    SUM(product_name IS NULL) AS null_product_name,
    SUM(category IS NULL) AS null_category,
    SUM(unit_cost IS NULL) AS null_unit_cost,
    SUM(list_price IS NULL) AS null_list_price
FROM stg_products;

-- Check duplicate product IDs

SELECT product_id, COUNT(*) AS duplicate_count
FROM stg_products
GROUP BY product_id
HAVING COUNT(*) > 1;

-- Check duplicate SKUs

SELECT sku, COUNT(*) AS duplicate_count
FROM stg_products
GROUP BY sku
HAVING COUNT(*) > 1;

-- Check unique product categories

SELECT DISTINCT category
FROM stg_products
ORDER BY category;

-- Check product price ranges
SELECT
    MIN(CAST(unit_cost AS DECIMAL(12,2))) AS min_unit_cost,
    MAX(CAST(unit_cost AS DECIMAL(12,2))) AS max_unit_cost,
    MIN(CAST(list_price AS DECIMAL(12,2))) AS min_list_price,
    MAX(CAST(list_price AS DECIMAL(12,2))) AS max_list_price
FROM stg_products;

-- check price consistency

SELECT *
FROM stg_products
WHERE CAST(list_price AS DECIMAL(12,2))
    < CAST(unit_cost AS DECIMAL(12,2));
    
-- =========================================== --
-- ORDERS TABLE PROFILING --
-- =========================================== --

select count(*) from stg_orders;

select * from stg_orders limit 10;

describe stg_orders;

-- Check NULL and empty values
SELECT
    SUM(NULLIF(TRIM(order_id), '') IS NULL) AS missing_order_id,
    SUM(NULLIF(TRIM(customer_id), '') IS NULL) AS missing_customer_id,
    SUM(NULLIF(TRIM(ordered_at), '') IS NULL) AS missing_ordered_at,
    SUM(NULLIF(TRIM(order_status), '') IS NULL) AS missing_order_status,
    SUM(NULLIF(TRIM(currency), '') IS NULL) AS missing_currency,
    SUM(NULLIF(TRIM(subtotal), '') IS NULL) AS missing_subtotal,
    SUM(NULLIF(TRIM(tax_amount), '') IS NULL) AS missing_tax,
    SUM(NULLIF(TRIM(shipping_amount), '') IS NULL) AS missing_shipping,
    SUM(NULLIF(TRIM(order_total), '') IS NULL) AS missing_order_total
FROM stg_orders;

-- check duplicates 

SELECT
    order_id,
    COUNT(*) AS duplicate_count
FROM stg_orders
GROUP BY order_id
HAVING COUNT(*) > 1;

-- Check order statuses
SELECT
    order_status,
    COUNT(*) AS total_orders
FROM stg_orders
GROUP BY order_status
ORDER BY total_orders DESC;

-- Check currencies
SELECT DISTINCT currency
FROM stg_orders
ORDER BY currency;

-- order date range

SELECT
    MIN(STR_TO_DATE(ordered_at, '%Y-%m-%d %H:%i:%s')) AS first_order_date,
    MAX(STR_TO_DATE(ordered_at, '%Y-%m-%d %H:%i:%s')) AS last_order_date
FROM stg_orders;

SELECT ordered_at
FROM stg_orders
LIMIT 10;

SELECT
    ordered_at,
    LENGTH(ordered_at) AS date_length
FROM stg_orders
LIMIT 10;

SELECT
    MIN(STR_TO_DATE(
        REPLACE(ordered_at, 'T', ' '),
        '%Y-%m-%d %H:%i:%sZ'
    )) AS first_order_date,

    MAX(STR_TO_DATE(
        REPLACE(ordered_at, 'T', ' '),
        '%Y-%m-%d %H:%i:%sZ'
    )) AS last_order_date
FROM stg_orders;

-- check numerical values

SELECT
    MIN(CAST(subtotal AS DECIMAL(12,2))) AS min_subtotal,
    MAX(CAST(subtotal AS DECIMAL(12,2))) AS max_subtotal,
    MIN(CAST(tax_amount AS DECIMAL(12,2))) AS min_tax,
    MAX(CAST(tax_amount AS DECIMAL(12,2))) AS max_tax,
    MIN(CAST(shipping_amount AS DECIMAL(12,2))) AS min_shipping,
    MAX(CAST(shipping_amount AS DECIMAL(12,2))) AS max_shipping,
    MIN(CAST(order_total AS DECIMAL(12,2))) AS min_order_total,
    MAX(CAST(order_total AS DECIMAL(12,2))) AS max_order_total
FROM stg_orders;

SELECT COUNT(*) AS inconsistent_orders
FROM stg_orders
WHERE ABS(
    CAST(order_total AS DECIMAL(12,2)) -
    (
        CAST(subtotal AS DECIMAL(12,2)) +
        CAST(tax_amount AS DECIMAL(12,2)) +
        CAST(shipping_amount AS DECIMAL(12,2))
    )
) > 0.01;

SELECT COUNT(*) AS unmatched_customers
FROM stg_orders o
LEFT JOIN stg_customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- ========================================= --
-- ORDER ITEM TABLE PROFILING --
-- ========================================= --

select count(*) from stg_order_items;

select * from stg_order_items limit 10;

describe stg_order_items;

-- checking missing values and nulls

SELECT
    SUM(NULLIF(TRIM(order_item_id), '') IS NULL) AS missing_order_item_id,
    SUM(NULLIF(TRIM(order_id), '') IS NULL) AS missing_order_id,
    SUM(NULLIF(TRIM(product_id), '') IS NULL) AS missing_product_id,
    SUM(NULLIF(TRIM(quantity), '') IS NULL) AS missing_quantity,
    SUM(NULLIF(TRIM(unit_price), '') IS NULL) AS missing_unit_price,
    SUM(NULLIF(TRIM(discount_amount), '') IS NULL) AS missing_discount_amount,
    SUM(NULLIF(TRIM(line_total), '') IS NULL) AS missing_line_total
FROM stg_order_items;

-- checking duplicate values

SELECT
    order_item_id,
    COUNT(*) AS duplicate_count
FROM stg_order_items
GROUP BY order_item_id
HAVING COUNT(*) > 1;

-- checking numeric range

SELECT
    MIN(CAST(quantity AS UNSIGNED)) AS min_quantity,
    MAX(CAST(quantity AS UNSIGNED)) AS max_quantity,
    MIN(CAST(unit_price AS DECIMAL(12,2))) AS min_unit_price,
    MAX(CAST(unit_price AS DECIMAL(12,2))) AS max_unit_price,
    MIN(CAST(discount_amount AS DECIMAL(12,2))) AS min_discount,
    MAX(CAST(discount_amount AS DECIMAL(12,2))) AS max_discount,
    MIN(CAST(line_total AS DECIMAL(12,2))) AS min_line_total,
    MAX(CAST(line_total AS DECIMAL(12,2))) AS max_line_total
FROM stg_order_items;

-- checking line total miss match

SELECT COUNT(*) AS calculation_mismatches
FROM stg_order_items
WHERE ABS(
    CAST(line_total AS DECIMAL(12,2)) -
    (
        CAST(quantity AS DECIMAL(12,2)) *
        CAST(unit_price AS DECIMAL(12,2)) -
        CAST(discount_amount AS DECIMAL(12,2))
    )
) > 0.01;

-- checking order id matching

SELECT COUNT(*) AS unmatched_orders
FROM stg_order_items oi
LEFT JOIN stg_orders o
    ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;

-- checking product_id matching

SELECT COUNT(*) AS unmatched_products
FROM stg_order_items oi
LEFT JOIN stg_products p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;

-- ===================================== --
-- PAYMENT TABLE PROFILING --
-- ===================================== --

select count(*) from stg_payments;

select * from stg_payments limit 10;

describe stg_payments;

-- checking missing values and nulls

select
	sum(nullif(trim(payment_id), '') is null) as null_payments,
    sum(nullif(trim(order_id), '') is null) as null_order_id,
    sum(nullif(trim(paid_at), '') is null) as null_paid,
    sum(nullif(trim(payment_method), '') is null) as null_payment_method,
    sum(nullif(trim(payment_status), '') is null) as null_payment_status,
    sum(nullif(trim(amount), '') is null) as null_amount
from stg_payments;

-- checking duplicate values --

select
	payment_id,
    count(*) as duplicate_rows
    from stg_payments
    group by payment_id
having count(*) >1;

select distinct payment_method from stg_payments;

select distinct payment_status from stg_payments;

-- checking payment date range

SELECT
    MIN(STR_TO_DATE(
        REPLACE(paid_at, 'T', ' '),
        '%Y-%m-%d %H:%i:%sZ'
    )) AS first_paid_date,

    MAX(STR_TO_DATE(
        REPLACE(paid_at, 'T', ' '),
        '%Y-%m-%d %H:%i:%sZ'
    )) AS last_paid_date
from stg_payments;

-- payment amount range

select
	max(cast(amount as decimal(12,2))) as max_amount,
    min(cast(amount as decimal(12,2))) as min_amount
    from stg_payments;
    
select count(*) as mismatched_orders
from stg_payments as p
left join stg_orders as o
on p.order_id = o.order_id
where o.order_id is null;

-- =========================================== --
-- REFUND TABLE PROFILING --
-- =========================================== --

select count(*) from stg_refunds;

select * from stg_refunds limit 10;

describe stg_refunds;

-- checking null values and missing values 

select
	sum(nullif(trim(refund_id),"") is null) as null_refund_id,
    sum(nullif(trim(payment_id),"") is null) as null_payment_id,
    sum(nullif(trim(order_id),"") is null) as null_order_id,
    sum(nullif(trim(refunded_at),"") is null) as null_refund_at,
    sum(nullif(trim(refund_reason),"") is null) as null_refund_reason,
    sum(nullif(trim(amount),"") is null) as null_amount
from stg_refunds;

-- checking duplicate

select
refund_id,
count(*) as duplicates
from stg_refunds
group by refund_id
having count(*) > 1;

select distinct refund_reason from stg_refunds;

-- checking date range

SELECT
    MIN(STR_TO_DATE(
        REPLACE(refunded_at, 'T', ' '),
        '%Y-%m-%d %H:%i:%sZ'
    )) AS first_refund_date,

    MAX(STR_TO_DATE(
        REPLACE(refunded_at, 'T', ' '),
        '%Y-%m-%d %H:%i:%sZ'
    )) AS last_refund_date
from stg_refunds;

-- checking amount range

select
	min(cast(amount as decimal(12,2))) as min_amount,
    max(cast(amount as decimal(12,2))) as max_amount
from stg_refunds;

-- checking payment relationship

select
count(*) as mismatch
from stg_refunds as r
left join stg_payments as p
on r.payment_id = p.payment_id
where p.payment_id is null;

select
count(*) as mismatch
from stg_refunds as r
left join stg_orders as o
on r.order_id = o.order_id
where o.order_id is null;

SELECT COUNT(*) AS invalid_refund_amounts
FROM stg_refunds
WHERE CAST(amount AS DECIMAL(12,2)) <= 0;
