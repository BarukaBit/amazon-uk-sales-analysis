


CREATE TABLE CUSTOMER (
    customer_id VARCHAR (10) PRIMARY KEY,
	customer_name VARCHAR (40),
	region	VARCHAR (10),
    is_prime_member	VARCHAR (4),
    account_created_date DATE 
);

ALTER TABLE customer
    DROP COLUMN customer_name,
    ADD COLUMN first_name VARCHAR(30) AFTER customer_id,
    ADD COLUMN last_name  VARCHAR(30) AFTER first_name
    ;
    
    
SELECT * 
FROM CUSTOMER;    


SELECT *
FROM customer
LIMIT  100;


-- How many customers are in each region?--
SELECT region, COUNT(*)  AS TOTAL_CUSTOMERS
FROM customer
GROUP BY region 
ORDER BY TOTAL_CUSTOMERS 
;

-- How many customers are Prime members, and how many aren't? --
SELECT is_prime_member , COUNT(*) AS Total_Customers
FROM customer
GROUP BY is_prime_member
;


SELECT *
FROM customer
;
-- How many customers created an account in each year? --
SELECT YEAR(account_created_date) AS SIGN_UP_YEAR,
        COUNT(*) AS C_PER_YEAR
FROM customer
GROUP BY YEAR(account_created_date)
ORDER BY SIGN_UP_YEAR 
;


SELECT *
FROM customer
;

-- How many Prime members are in each region, highest first?--
SELECT region, COUNT(*) AS prime_members
FROM customer
WHERE is_prime_member = 'YES'
GROUP BY region
ORDER BY prime_members DESC
;

-- this shows the percentage of each region's customers who are Prime:--
SELECT region,
       COUNT(*) AS total_customers,
       SUM(is_prime_member = 'YES') AS prime_members,
       ROUND(SUM(is_prime_member = 'YES') * 100 / COUNT(*), 1) AS prime_percent
FROM customer
GROUP BY region
ORDER BY prime_percent DESC
;


USE amazon_sales_db;

CREATE TABLE orders (
    order_item_id          VARCHAR(20) PRIMARY KEY,
    order_id               VARCHAR(20),
    order_date             DATE,
    customer_id            VARCHAR(20),
    product_id             VARCHAR(20),
    quantity               INT,
    unit_list_price_gbp    DECIMAL(10,2),
    discount_pct           DECIMAL(5,2),
    unit_selling_price_gbp DECIMAL(10,2),
    shipping_mode          VARCHAR(30),
    shipping_fee_gbp       DECIMAL(10,2),
    payment_method         VARCHAR(50),
    order_status           VARCHAR(20),
    total_revenue_gbp      DECIMAL(10,2),
    total_cost_gbp         DECIMAL(10,2),
    net_profit_gbp         DECIMAL(10,2),
    customer_rating        VARCHAR(5),
    FOREIGN KEY (customer_id) REFERENCES customer(customer_id)
)
;


SELECT COUNT(*) AS total_customers,
       MIN(customer_id) AS first_id,
       MAX(customer_id) AS last_id
FROM customer
;


DESCRIBE customer;

ALTER TABLE customer
    MODIFY region VARCHAR(30),
    MODIFY is_prime_member VARCHAR(5)
    ;

DROP TABLE orders;


TRUNCATE TABLE customer;


select * 
from customer;



CREATE TABLE orders (
    order_item_id          VARCHAR(20) PRIMARY KEY,
    order_id               VARCHAR(20),
    order_date             DATE,
    customer_id            VARCHAR(10),
    product_id             VARCHAR(20),
    quantity               INT,
    unit_list_price_gbp    DECIMAL(10,2),
    discount_pct           DECIMAL(5,2),
    unit_selling_price_gbp DECIMAL(10,2),
    shipping_mode          VARCHAR(30),
    shipping_fee_gbp       DECIMAL(10,2),
    payment_method         VARCHAR(50),
    order_status           VARCHAR(20),
    total_revenue_gbp      DECIMAL(10,2),
    total_cost_gbp         DECIMAL(10,2),
    net_profit_gbp         DECIMAL(10,2),
    customer_rating        VARCHAR(5),
    FOREIGN KEY (customer_id) REFERENCES customer(customer_id)
)
;



SELECT *
FROM orders;


SELECT COUNT(*) AS total_customers,
       MIN(customer_id) AS first_id,
       MAX(customer_id) AS last_id
FROM ORDERS
;


SELECT COUNT(*) AS total_rows,
       MAX(order_item_id) AS last_item
FROM orders;



TRUNCATE TABLE orders;


SELECT COUNT(*) FROM amazon_sales_db.orders
;




SELECT COUNT(*) AS total_rows,
       MAX(order_item_id) AS last_item
FROM orders
;


UPDATE orders
SET customer_rating = NULL
WHERE order_item_id <> '' AND customer_rating = '';

ALTER TABLE orders MODIFY customer_rating INT;

UPDATE orders
SET shipping_mode = 'Standard Delivery'
WHERE order_item_id <> '' AND shipping_mode = 'Standard'
;


select * 
from orders
;


SELECT COUNT(*) AS total_orders,
       COUNT(customer_rating) AS rated,
       COUNT(*) - COUNT(customer_rating) AS not_rated
FROM orders;

-- do Prime members spend more than non-members?--
SELECT c.is_prime_member,
       COUNT(DISTINCT c.customer_id) AS customers,
       SUM(o.total_revenue_gbp) AS total_revenue,
       ROUND(SUM(o.total_revenue_gbp) / COUNT(DISTINCT c.customer_id), 2) AS revenue_per_customer
FROM customer c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status = 'Delivered'
GROUP BY c.is_prime_member
;



-- do Prime members order more often, but spend less each time? --
SELECT c.is_prime_member,
       ROUND(COUNT(DISTINCT o.order_id) / COUNT(DISTINCT c.customer_id), 2) AS orders_per_customer,
       ROUND(SUM(o.total_revenue_gbp) / COUNT(DISTINCT o.order_id), 2) AS avg_order_value
FROM customer c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status = 'Delivered'
GROUP BY c.is_prime_member
;


SELECT c.is_prime_member,
       ROUND(SUM(o.total_revenue_gbp - o.shipping_fee_gbp) / COUNT(DISTINCT o.order_id), 2) AS avg_product_value,
       ROUND(SUM(o.shipping_fee_gbp) / COUNT(DISTINCT o.order_id), 2) AS avg_shipping_per_order
FROM customer c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status = 'Delivered'
GROUP BY c.is_prime_member
;



CREATE TABLE products (
    product_id     VARCHAR(20) PRIMARY KEY,
    product_name   VARCHAR(150),
    category       VARCHAR(50),
    sub_category   VARCHAR(50),
    brand          VARCHAR(50),
    unit_cost_gbp  DECIMAL(10,2),
    list_price_gbp DECIMAL(10,2),
    avg_rating     DECIMAL(2,1),
    review_count   INT
)
;


SELECT * 
FROM products
;


ALTER TABLE orders
ADD FOREIGN KEY (product_id) REFERENCES products(product_id)
;




-- what are our total revenue and profit from delivered orders?--
SELECT COUNT(DISTINCT order_id)  AS delivered_orders,
       SUM(quantity)             AS units_sold,
       SUM(total_revenue_gbp)    AS total_revenue,
       SUM(net_profit_gbp)       AS total_profit,
       ROUND(SUM(net_profit_gbp) / SUM(total_revenue_gbp) * 100, 1) AS profit_margin_pct
FROM orders
WHERE order_status = 'Delivered'
;



-- how do revenue and profit change month by month? --
SELECT DATE_FORMAT(order_date, '%Y-%m') AS order_month,
       COUNT(DISTINCT order_id)         AS delivered_orders,
       SUM(total_revenue_gbp)           AS total_revenue,
       SUM(net_profit_gbp)              AS total_profit
FROM orders
WHERE order_status = 'Delivered'
GROUP BY order_month
ORDER BY order_month
;



SELECT DATE_FORMAT(order_date, '%Y-%m') AS order_month,
       ROUND(AVG(discount_pct), 1) AS avg_discount_pct
FROM orders
WHERE order_status = 'Delivered'
GROUP BY order_month
ORDER BY order_month
;


-- which region brings in the most revenue?--
SELECT c.region,
       COUNT(DISTINCT c.customer_id) AS customers,
       SUM(o.total_revenue_gbp) AS total_revenue,
       ROUND(SUM(o.total_revenue_gbp) / COUNT(DISTINCT c.customer_id), 2) AS revenue_per_customer
FROM customer c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status = 'Delivered'
GROUP BY c.region
ORDER BY total_revenue DESC
;


-- who are the top 10 customers by spending? --
SELECT c.customer_id,
       c.first_name,
       c.last_name,
       c.region,
       COUNT(DISTINCT o.order_id) AS orders_made,
       SUM(o.total_revenue_gbp) AS total_spent
FROM customer c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status = 'Delivered'
GROUP BY c.customer_id, c.first_name, c.last_name, c.region
ORDER BY total_spent DESC
LIMIT 10
;


-- what percentage of order items are returned or not delivered?  --
SELECT order_status,
       COUNT(*) AS items,
       ROUND(COUNT(*) * 100 / (SELECT COUNT(*) FROM orders), 1) AS pct_of_items
FROM orders
GROUP BY order_status
ORDER BY items DESC
;

-- which shipping mode is used most, and which gets the best ratings? --
SELECT shipping_mode,
       COUNT(*) AS items,
       COUNT(customer_rating) AS rated_items,
       ROUND(AVG(customer_rating), 2) AS avg_rating
FROM orders
GROUP BY shipping_mode
ORDER BY items DESC
;


UPDATE orders
SET shipping_mode = 'Standard Delivery'
WHERE order_item_id <> '' AND shipping_mode = 'Standard'
;


-- which payment method is most popular? --
SELECT payment_method,
       COUNT(*) AS items,
       SUM(total_revenue_gbp) AS total_revenue
FROM orders
WHERE order_status = 'Delivered'
GROUP BY payment_method
ORDER BY items DESC
;



select *
FROM orders
;


-- do bigger discounts reduce profit?--
SELECT discount_pct,
       COUNT(*) AS items,
       ROUND(AVG(net_profit_gbp), 2) AS avg_profit_per_item,
       ROUND(SUM(net_profit_gbp) / SUM(total_revenue_gbp) * 100, 1) AS profit_margin_pct
FROM orders
WHERE order_status = 'Delivered'
GROUP BY discount_pct
ORDER BY discount_pct
;


-- which products make the most profit? --
SELECT p.product_name,
       p.category,
       SUM(o.quantity) AS units_sold,
       SUM(o.net_profit_gbp) AS total_profit
FROM products p
JOIN orders o ON p.product_id = o.product_id
WHERE o.order_status = 'Delivered'
GROUP BY p.product_id, p.product_name, p.category
ORDER BY total_profit DESC
LIMIT 10
;

SELECT MAX(account_created_date) AS latest_signup
FROM customer;



SELECT MIN(order_date) AS first_order,
       MAX(order_date) AS last_order
FROM orders;
