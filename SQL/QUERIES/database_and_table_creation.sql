create database sql_project_2;

use  sql_project_2;

select database();

CREATE TABLE customers (
    customer_id VARCHAR(50) PRIMARY KEY,
    created_at DATE NOT NULL,
    country_code VARCHAR(10) NOT NULL,
    acquisition_channel VARCHAR(50) NOT NULL,
    customer_segment VARCHAR(50) NOT NULL
);

CREATE TABLE products (
    product_id VARCHAR(50) PRIMARY KEY,
    sku VARCHAR(50) NOT NULL UNIQUE,
    product_name VARCHAR(255) NOT NULL,
    category VARCHAR(100) NOT NULL,
    unit_cost DECIMAL(12,2) NOT NULL,
    list_price DECIMAL(12,2) NOT NULL
);

show tables;

CREATE TABLE orders (
    order_id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50) NOT NULL,
    ordered_at DATETIME NOT NULL,
    order_status VARCHAR(50) NOT NULL,
    currency VARCHAR(10) NOT NULL,
    subtotal DECIMAL(12,2) NOT NULL,
    tax_amount DECIMAL(12,2) NOT NULL,
    shipping_amount DECIMAL(12,2) NOT NULL,
    order_total DECIMAL(12,2) NOT NULL,

    FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    order_item_id VARCHAR(50) PRIMARY KEY,
    order_id VARCHAR(50) NOT NULL,
    product_id VARCHAR(50) NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(12,2) NOT NULL,
    discount_amount DECIMAL(12,2) NOT NULL,
    line_total DECIMAL(12,2) NOT NULL,

    FOREIGN KEY (order_id)
        REFERENCES orders(order_id),

    FOREIGN KEY (product_id)
        REFERENCES products(product_id)
);

CREATE TABLE payments (
    payment_id VARCHAR(50) PRIMARY KEY,
    order_id VARCHAR(50) NOT NULL,
    paid_at DATETIME NOT NULL,
    payment_method VARCHAR(50) NOT NULL,
    payment_status VARCHAR(50) NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);


CREATE TABLE refunds (
    refund_id VARCHAR(50) PRIMARY KEY,
    payment_id VARCHAR(50) NOT NULL,
    order_id VARCHAR(50) NOT NULL,
    refunded_at DATETIME NOT NULL,
    refund_reason VARCHAR(50) NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    FOREIGN KEY (payment_id) REFERENCES payments(payment_id),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

select count(*) from stg_customers;

select * from stg_customers
limit 10;

describe stg_customers;

-- checking null values --

SELECT
    SUM(customer_id IS NULL) AS null_customer_id,
    SUM(created_at IS NULL) AS null_created_at,
    SUM(country_code IS NULL) AS null_country_code,
    SUM(acquisition_channel IS NULL) AS null_acquisition_channel,
    SUM(customer_segment IS NULL) AS null_customer_segment
FROM stg_customers;

-- finding duplicates -- 

select
customer_id,
count(*)
from stg_customers
group by customer_id
having count(*) > 1;

