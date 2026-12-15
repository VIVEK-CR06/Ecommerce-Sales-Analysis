use sql_project_2;

-- PRIMARY KEY VALIDATION

SELECT COUNT(*) - COUNT(DISTINCT customer_id) AS duplicate_ids
FROM customers;

SELECT COUNT(*) - COUNT(DISTINCT product_id) AS duplicate_ids
FROM products;

SELECT COUNT(*) - COUNT(DISTINCT order_id) AS duplicate_ids
FROM orders;

SELECT COUNT(*) - COUNT(DISTINCT order_item_id) AS duplicate_ids
FROM order_items;

SELECT COUNT(*) - COUNT(DISTINCT payment_id) AS duplicate_ids
FROM payments;

SELECT COUNT(*) - COUNT(DISTINCT refund_id) AS duplicate_ids
FROM refunds;

-- FOREIGN KEY VALIDATION

-- Order → Customer
SELECT COUNT(*) AS unmatched_customers
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- Order items → Orders
SELECT COUNT(*) AS unmatched_orders
FROM order_items oi
LEFT JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;

-- Order items → Products
SELECT COUNT(*) AS unmatched_products
FROM order_items oi
LEFT JOIN products p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;

-- Payments → Orders
SELECT COUNT(*) AS unmatched_orders
FROM payments p
LEFT JOIN orders o
    ON p.order_id = o.order_id
WHERE o.order_id IS NULL;

-- Refunds → Payments
SELECT COUNT(*) AS unmatched_payments
FROM refunds r
LEFT JOIN payments p
    ON r.payment_id = p.payment_id
WHERE p.payment_id IS NULL;

-- Refunds → Orders
SELECT COUNT(*) AS unmatched_orders
FROM refunds r
LEFT JOIN orders o
    ON r.order_id = o.order_id
WHERE o.order_id IS NULL;

-- CHECK NULL VALUES FROM FINAL TABLES

SELECT
    SUM(customer_id IS NULL) AS null_customer_id,
    SUM(created_at IS NULL) AS null_created_at,
    SUM(country_code IS NULL) AS null_country,
    SUM(acquisition_channel IS NULL) AS null_channel,
    SUM(customer_segment IS NULL) AS null_segment
FROM customers;

SELECT
    SUM(product_id IS NULL) AS null_product_id,
    SUM(sku IS NULL) AS null_sku,
    SUM(product_name IS NULL) AS null_product_name,
    SUM(category IS NULL) AS null_category,
    SUM(unit_cost IS NULL) AS null_unit_cost,
    SUM(list_price IS NULL) AS null_list_price
FROM products;

SELECT
    SUM(order_id IS NULL) AS null_order_id,
    SUM(customer_id IS NULL) AS null_customer_id,
    SUM(ordered_at IS NULL) AS null_ordered_at,
    SUM(order_status IS NULL) AS null_status,
    SUM(currency IS NULL) AS null_currency,
    SUM(subtotal IS NULL) AS null_subtotal,
    SUM(tax_amount IS NULL) AS null_tax,
    SUM(shipping_amount IS NULL) AS null_shipping,
    SUM(order_total IS NULL) AS null_order_total
FROM orders;

SELECT
    SUM(order_item_id IS NULL) AS null_item_id,
    SUM(order_id IS NULL) AS null_order_id,
    SUM(product_id IS NULL) AS null_product_id,
    SUM(quantity IS NULL) AS null_quantity,
    SUM(unit_price IS NULL) AS null_unit_price,
    SUM(discount_amount IS NULL) AS null_discount,
    SUM(line_total IS NULL) AS null_line_total
FROM order_items;

SELECT
    SUM(payment_id IS NULL) AS null_payment_id,
    SUM(order_id IS NULL) AS null_order_id,
    SUM(paid_at IS NULL) AS null_paid_at,
    SUM(payment_method IS NULL) AS null_method,
    SUM(payment_status IS NULL) AS null_status,
    SUM(amount IS NULL) AS null_amount
FROM payments;

SELECT
    SUM(refund_id IS NULL) AS null_refund_id,
    SUM(payment_id IS NULL) AS null_payment_id,
    SUM(order_id IS NULL) AS null_order_id,
    SUM(refunded_at IS NULL) AS null_refunded_at,
    SUM(refund_reason IS NULL) AS null_reason,
    SUM(amount IS NULL) AS null_amount
FROM refunds;

-- FINANCIAL CONSISTENCY VALIDATION

SELECT COUNT(*) AS calculation_mismatches
FROM orders
WHERE ABS(
    order_total - (subtotal + tax_amount + shipping_amount)
) > 0.01;

SELECT COUNT(*) AS calculation_mismatches
FROM order_items
WHERE ABS(
    line_total - ((quantity * unit_price) - discount_amount)
) > 0.01;

SELECT COUNT(*) AS invalid_refunds
FROM refunds
WHERE amount <= 0;

SELECT COUNT(*) AS invalid_payments
FROM payments
WHERE amount <= 0;

-- DATE RANGE VALIDATONS

SELECT
    MIN(ordered_at) AS first_order,
    MAX(ordered_at) AS last_order
FROM orders;

SELECT
    MIN(paid_at) AS first_payment,
    MAX(paid_at) AS last_payment
FROM payments;

SELECT
    MIN(refunded_at) AS first_refund,
    MAX(refunded_at) AS last_refund
FROM refunds;

-- DATA TYPE VALIDATIONS

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'sql_project_2'
  AND TABLE_NAME IN (
      'customers',
      'products',
      'orders',
      'order_items',
      'payments',
      'refunds'
  )
ORDER BY TABLE_NAME, ORDINAL_POSITION;