-- Name: B Yakshita
-- ERP Number: RU-25-10371
-- Unit: 3
-- Question: Q3.2
-- Practical Title: Retail Analytics Using Joins, Subqueries & Aggregates
-- Database: PostgreSQL

-- OBJECTIVE:
-- Analyse retail orders using joins, aggregates, grouping and subqueries.

DROP SCHEMA IF EXISTS u3_retail CASCADE;
CREATE SCHEMA u3_retail;
SET search_path TO u3_retail;

CREATE TABLE customer (
    customer_id INTEGER PRIMARY KEY,
    customer_name VARCHAR(80) NOT NULL,
    city VARCHAR(60)
);
CREATE TABLE product (
    product_id INTEGER PRIMARY KEY,
    product_name VARCHAR(80) NOT NULL,
    category VARCHAR(50) NOT NULL,
    price NUMERIC(10,2) NOT NULL CHECK (price >= 0)
);
CREATE TABLE orders (
    order_id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customer(customer_id),
    order_date DATE NOT NULL
);
CREATE TABLE order_item (
    order_id INTEGER REFERENCES orders(order_id) ON DELETE CASCADE,
    product_id INTEGER REFERENCES product(product_id),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(10,2) NOT NULL CHECK (unit_price >= 0),
    PRIMARY KEY (order_id, product_id)
);

INSERT INTO customer VALUES
(1,'Asha Patel','Bhilai'),(2,'Ravi Kumar','Durg'),
(3,'Neha Singh','Raipur'),(4,'Dev Shah','Bhilai');
INSERT INTO product VALUES
(101,'Keyboard','Electronics',1200),(102,'Mouse','Electronics',600),
(103,'Notebook','Stationery',80),(104,'Desk Lamp','Home',900),
(105,'Water Bottle','Home',350),(106,'Pen Set','Stationery',150);
INSERT INTO orders VALUES
(1001,1,'2026-11-05'),(1002,1,'2026-12-02'),
(1003,2,'2026-12-10'),(1004,3,'2026-12-12');
INSERT INTO order_item VALUES
(1001,101,1,1200),(1001,102,2,600),
(1002,103,5,80),(1002,104,1,900),
(1003,102,1,600),(1003,105,2,350),
(1004,101,1,1200),(1004,104,2,900);

-- 1. Customer-wise order totals (INNER JOIN + GROUP BY).
SELECT c.customer_id, c.customer_name,
       SUM(oi.quantity * oi.unit_price) AS total_spent
FROM customer c
JOIN orders o ON o.customer_id = c.customer_id
JOIN order_item oi ON oi.order_id = o.order_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_spent DESC;

-- 2. Products never ordered (LEFT JOIN).
SELECT p.product_id, p.product_name
FROM product p
LEFT JOIN order_item oi ON oi.product_id = p.product_id
WHERE oi.product_id IS NULL;

-- 3. Highest-value order.
SELECT o.order_id, SUM(oi.quantity * oi.unit_price) AS order_value
FROM orders o JOIN order_item oi ON oi.order_id = o.order_id
GROUP BY o.order_id
ORDER BY order_value DESC
LIMIT 1;

-- 4. Monthly revenue.
SELECT DATE_TRUNC('month', o.order_date)::date AS revenue_month,
       SUM(oi.quantity * oi.unit_price) AS monthly_revenue
FROM orders o JOIN order_item oi ON oi.order_id = o.order_id
GROUP BY DATE_TRUNC('month', o.order_date)
ORDER BY revenue_month;

-- 5. Category-wise sales with HAVING.
SELECT p.category, SUM(oi.quantity * oi.unit_price) AS category_sales
FROM product p JOIN order_item oi ON oi.product_id = p.product_id
GROUP BY p.category
HAVING SUM(oi.quantity * oi.unit_price) > 500
ORDER BY category_sales DESC;

-- 6. Customers spending above the average customer spend (subquery).
WITH customer_totals AS (
    SELECT c.customer_id, c.customer_name,
           COALESCE(SUM(oi.quantity * oi.unit_price),0) AS total_spent
    FROM customer c
    LEFT JOIN orders o ON o.customer_id = c.customer_id
    LEFT JOIN order_item oi ON oi.order_id = o.order_id
    GROUP BY c.customer_id, c.customer_name
)
SELECT * FROM customer_totals
WHERE total_spent > (SELECT AVG(total_spent) FROM customer_totals);

-- 7. Correlated subquery: products priced above their category average.
SELECT p.product_id, p.product_name, p.category, p.price
FROM product p
WHERE p.price > (
    SELECT AVG(p2.price) FROM product p2 WHERE p2.category = p.category
);
