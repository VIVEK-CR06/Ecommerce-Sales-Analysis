use sql_project_2;

-- ====================================== --
-- CUSTOMER TABLE --
-- ====================================== --

-- 1. Check total records
SELECT COUNT(*) AS total_customers
FROM stg_customers;

-- 2. Check duplicate customer IDs
SELECT COUNT(*) AS duplicate_customers
FROM (
    SELECT customer_id
    FROM stg_customers
    GROUP BY customer_id
    HAVING COUNT(*) > 1
) AS duplicates;

-- 3. Check missing values
SELECT
    SUM(NULLIF(TRIM(customer_id), '') IS NULL) AS missing_customer_id,
    SUM(NULLIF(TRIM(created_at), '') IS NULL) AS missing_created_at,
    SUM(NULLIF(TRIM(country_code), '') IS NULL) AS missing_country,
    SUM(NULLIF(TRIM(acquisition_channel), '') IS NULL) AS missing_channel,
    SUM(NULLIF(TRIM(customer_segment), '') IS NULL) AS missing_segment
FROM stg_customers;

-- Check country codes
SELECT DISTINCT country_code
FROM stg_customers
ORDER BY country_code;

-- Check acquisition channels
SELECT DISTINCT acquisition_channel
FROM stg_customers
ORDER BY acquisition_channel;

-- Check customer segments
SELECT DISTINCT customer_segment
FROM stg_customers
ORDER BY customer_segment;

-- making final table

INSERT INTO customers (
    customer_id,
    created_at,
    country_code,
    acquisition_channel,
    customer_segment
)
SELECT
    TRIM(customer_id),
    STR_TO_DATE(created_at, '%Y-%m-%d'),
    TRIM(country_code),
    TRIM(acquisition_channel),
    TRIM(customer_segment)
FROM stg_customers;

describe customers;

select count(*) from customers;

select * from customers limit 10;
-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- ================================================== --
-- PRODUCT TABLE --
-- ================================================== --

-- check total count
select count(*) from stg_products;

-- check duplicate values
select product_id,
		count(*) as duplicates
from stg_products
group by product_id
having count(*) >1;

-- Check missing values
SELECT
    SUM(NULLIF(TRIM(product_id), '') IS NULL) AS missing_product_id,
    SUM(NULLIF(TRIM(sku), '') IS NULL) AS missing_sku,
    SUM(NULLIF(TRIM(product_name), '') IS NULL) AS missing_product_name,
    SUM(NULLIF(TRIM(category), '') IS NULL) AS missing_category,
    SUM(NULLIF(TRIM(unit_cost), '') IS NULL) AS missing_unit_cost,
    SUM(NULLIF(TRIM(list_price), '') IS NULL) AS missing_list_price
FROM stg_products;

-- Check product categories
SELECT DISTINCT category
FROM stg_products
ORDER BY category;

-- Check product names for extra spaces
SELECT product_id, product_name
FROM stg_products
WHERE product_name <> TRIM(product_name);

-- Check SKU values for extra spaces
SELECT sku
FROM stg_products
WHERE sku <> TRIM(sku);

-- Check invalid prices
SELECT *
FROM stg_products
WHERE CAST(unit_cost AS DECIMAL(12,2)) <= 0
   OR CAST(list_price AS DECIMAL(12,2)) <= 0
   OR CAST(list_price AS DECIMAL(12,2)) < CAST(unit_cost AS DECIMAL(12,2));
   
-- creating final table

INSERT INTO products (
    product_id,
    sku,
    product_name,
    category,
    unit_cost,
    list_price
)
SELECT
    TRIM(product_id),
    TRIM(sku),
    TRIM(product_name),
    TRIM(category),
    CAST(unit_cost AS DECIMAL(12,2)),
    CAST(list_price AS DECIMAL(12,2))
FROM stg_products;

select count(*) from products;

select * from products limit 10;

describe products;
-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- ================================================ --
-- ORDERS TABLE --
-- ================================================ --

-- Total orders
SELECT COUNT(*) AS total_orders
FROM stg_orders;

-- Duplicate order IDs
SELECT order_id, COUNT(*) AS duplicates
FROM stg_orders
GROUP BY order_id
HAVING COUNT(*) > 1;

-- Missing values
SELECT
    SUM(NULLIF(TRIM(order_id), '') IS NULL) AS missing_order_id,
    SUM(NULLIF(TRIM(customer_id), '') IS NULL) AS missing_customer_id,
    SUM(NULLIF(TRIM(ordered_at), '') IS NULL) AS missing_ordered_at,
    SUM(NULLIF(TRIM(order_status), '') IS NULL) AS missing_status,
    SUM(NULLIF(TRIM(currency), '') IS NULL) AS missing_currency,
    SUM(NULLIF(TRIM(subtotal), '') IS NULL) AS missing_subtotal,
    SUM(NULLIF(TRIM(tax_amount), '') IS NULL) AS missing_tax,
    SUM(NULLIF(TRIM(shipping_amount), '') IS NULL) AS missing_shipping,
    SUM(NULLIF(TRIM(order_total), '') IS NULL) AS missing_order_total
FROM stg_orders;

-- Check order statuses
SELECT DISTINCT order_status
FROM stg_orders
ORDER BY order_status;

-- Check currencies
SELECT DISTINCT currency
FROM stg_orders;

-- Check invalid order totals
SELECT COUNT(*) AS invalid_order_totals
FROM stg_orders
WHERE ABS(
    CAST(order_total AS DECIMAL(12,2))
    - CAST(subtotal AS DECIMAL(12,2))
    - CAST(tax_amount AS DECIMAL(12,2))
    - CAST(shipping_amount AS DECIMAL(12,2))
) > 0.01;

-- Check negative financial values
SELECT COUNT(*) AS negative_values
FROM stg_orders
WHERE CAST(subtotal AS DECIMAL(12,2)) < 0
   OR CAST(tax_amount AS DECIMAL(12,2)) < 0
   OR CAST(shipping_amount AS DECIMAL(12,2)) < 0
   OR CAST(order_total AS DECIMAL(12,2)) < 0;

-- Check unmatched customer IDs
SELECT COUNT(*) AS unmatched_customers
FROM stg_orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- final table creation

INSERT INTO orders (
    order_id,
    customer_id,
    ordered_at,
    order_status,
    currency,
    subtotal,
    tax_amount,
    shipping_amount,
    order_total
)
SELECT
    TRIM(order_id),
    TRIM(customer_id),
    STR_TO_DATE(
        REPLACE(ordered_at, 'T', ' '),
        '%Y-%m-%d %H:%i:%sZ'
    ),
    TRIM(order_status),
    TRIM(currency),
    CAST(subtotal AS DECIMAL(12,2)),
    CAST(tax_amount AS DECIMAL(12,2)),
    CAST(shipping_amount AS DECIMAL(12,2)),
    CAST(order_total AS DECIMAL(12,2))
FROM stg_orders;

select count(*) from orders;

select * from orders limit 10;

describe orders;
-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- ================================================== --
-- ORDER ITEMS TABLE --
-- ================================================== --

-- check counts
select count(*) from stg_order_items;

-- check duplicate vlaues
select order_item_id,count(*) as duplicates
from stg_order_items 
group by order_item_id
having count(*) >1;

-- check missing and null values
SELECT
    SUM(NULLIF(TRIM(order_item_id), '') IS NULL) AS missing_item_id,
    SUM(NULLIF(TRIM(order_id), '') IS NULL) AS missing_order_id,
    SUM(NULLIF(TRIM(product_id), '') IS NULL) AS missing_product_id,
    SUM(NULLIF(TRIM(quantity), '') IS NULL) AS missing_quantity,
    SUM(NULLIF(TRIM(unit_price), '') IS NULL) AS missing_unit_price,
    SUM(NULLIF(TRIM(discount_amount), '') IS NULL) AS missing_discount,
    SUM(NULLIF(TRIM(line_total), '') IS NULL) AS missing_line_total
FROM stg_order_items;

-- Check invalid quantities
SELECT COUNT(*) AS invalid_quantity
FROM stg_order_items
WHERE CAST(quantity AS UNSIGNED) <= 0;

-- Check negative prices and discounts
SELECT COUNT(*) AS invalid_amounts
FROM stg_order_items
WHERE CAST(unit_price AS DECIMAL(12,2)) <= 0
   OR CAST(discount_amount AS DECIMAL(12,2)) < 0
   OR CAST(line_total AS DECIMAL(12,2)) < 0;

-- Verify line total calculation
SELECT COUNT(*) AS calculation_mismatches
FROM stg_order_items
WHERE ABS(
    CAST(line_total AS DECIMAL(12,2))
    - (
        CAST(quantity AS UNSIGNED)
        * CAST(unit_price AS DECIMAL(12,2))
        - CAST(discount_amount AS DECIMAL(12,2))
    )
) > 0.01;

-- Check unmatched orders
SELECT COUNT(*) AS unmatched_orders
FROM stg_order_items oi
LEFT JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;

-- Check unmatched products
SELECT COUNT(*) AS unmatched_products
FROM stg_order_items oi
LEFT JOIN products p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;

-- final table creation
INSERT INTO order_items (
    order_item_id,
    order_id,
    product_id,
    quantity,
    unit_price,
    discount_amount,
    line_total
)
SELECT
    TRIM(order_item_id),
    TRIM(order_id),
    TRIM(product_id),
    CAST(quantity AS UNSIGNED),
    CAST(unit_price AS DECIMAL(12,2)),
    CAST(discount_amount AS DECIMAL(12,2)),
    CAST(line_total AS DECIMAL(12,2))
FROM stg_order_items;

select count(*) from order_items;

select * from order_items limit 10;

describe order_items;
-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- ============================================================= --
-- PAYMENTS TABLE --
-- ============================================================= --

-- Total payments
SELECT COUNT(*) AS total_payments
FROM stg_payments;

-- Check duplicate payment IDs
SELECT payment_id, COUNT(*) AS duplicates
FROM stg_payments
GROUP BY payment_id
HAVING COUNT(*) > 1;

-- Check missing values
SELECT
    SUM(NULLIF(TRIM(payment_id), '') IS NULL) AS missing_payment_id,
    SUM(NULLIF(TRIM(order_id), '') IS NULL) AS missing_order_id,
    SUM(NULLIF(TRIM(paid_at), '') IS NULL) AS missing_paid_at,
    SUM(NULLIF(TRIM(payment_method), '') IS NULL) AS missing_method,
    SUM(NULLIF(TRIM(payment_status), '') IS NULL) AS missing_status,
    SUM(NULLIF(TRIM(amount), '') IS NULL) AS missing_amount
FROM stg_payments;

-- Check payment methods
SELECT DISTINCT payment_method
FROM stg_payments
ORDER BY payment_method;

-- Check payment statuses
SELECT DISTINCT payment_status
FROM stg_payments
ORDER BY payment_status;

-- Check invalid payment amounts
SELECT COUNT(*) AS invalid_amounts
FROM stg_payments
WHERE CAST(amount AS DECIMAL(12,2)) <= 0;

-- Check unmatched orders
SELECT COUNT(*) AS unmatched_orders
FROM stg_payments p
LEFT JOIN orders o
    ON p.order_id = o.order_id
WHERE o.order_id IS NULL;

-- final table creation

INSERT INTO payments (
    payment_id,
    order_id,
    paid_at,
    payment_method,
    payment_status,
    amount
)
SELECT
    TRIM(payment_id),
    TRIM(order_id),
    STR_TO_DATE(
        REPLACE(paid_at, 'T', ' '),
        '%Y-%m-%d %H:%i:%sZ'
    ),
    TRIM(payment_method),
    TRIM(payment_status),
    CAST(amount AS DECIMAL(12,2))
FROM stg_payments;

select count(*) from payments;

select * from payments limit 10;

describe payments;
-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- ====================================================== --
-- REFUNDS TABLE --
-- ====================================================== --

-- check total count
select count(*) from stg_refunds;

-- check duplicate values
select refund_id,count(*) as duplicates
from stg_refunds
group by refund_id
having count(*) >1;

-- check missing and null values
SELECT
    SUM(NULLIF(TRIM(refund_id), '') IS NULL) AS missing_refund_id,
    SUM(NULLIF(TRIM(payment_id), '') IS NULL) AS missing_payment_id,
    SUM(NULLIF(TRIM(order_id), '') IS NULL) AS missing_order_id,
    SUM(NULLIF(TRIM(refunded_at), '') IS NULL) AS missing_refunded_at,
    SUM(NULLIF(TRIM(refund_reason), '') IS NULL) AS missing_reason,
    SUM(NULLIF(TRIM(amount), '') IS NULL) AS missing_amount
FROM stg_refunds;

-- Check refund reasons
SELECT DISTINCT refund_reason
FROM stg_refunds
ORDER BY refund_reason;

-- Check invalid refund amounts
SELECT COUNT(*) AS invalid_amounts
FROM stg_refunds
WHERE CAST(amount AS DECIMAL(12,2)) <= 0;

-- Check unmatched payment IDs
SELECT COUNT(*) AS unmatched_payments
FROM stg_refunds r
LEFT JOIN payments p
    ON r.payment_id = p.payment_id
WHERE p.payment_id IS NULL;

-- Check unmatched order IDs
SELECT COUNT(*) AS unmatched_orders
FROM stg_refunds r
LEFT JOIN orders o
    ON r.order_id = o.order_id
WHERE o.order_id IS NULL;

-- final table creation
INSERT INTO refunds (
    refund_id,
    payment_id,
    order_id,
    refunded_at,
    refund_reason,
    amount
)
SELECT
    TRIM(refund_id),
    TRIM(payment_id),
    TRIM(order_id),
    STR_TO_DATE(
        REPLACE(refunded_at, 'T', ' '),
        '%Y-%m-%d %H:%i:%sZ'
    ),
    TRIM(refund_reason),
    CAST(amount AS DECIMAL(12,2))
FROM stg_refunds;

select count(*) from refunds;

select * from refunds limit 10;

describe refunds;

-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- final check 

SELECT 'customers' AS table_name, COUNT(*) AS total_rows FROM customers
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'payments', COUNT(*) FROM payments
UNION ALL
SELECT 'refunds', COUNT(*) FROM refunds;
