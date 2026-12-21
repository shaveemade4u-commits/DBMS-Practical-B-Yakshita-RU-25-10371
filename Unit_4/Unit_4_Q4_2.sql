-- Name: B Yakshita
-- ERP Number: RU-25-10371
-- Unit: 4
-- Question: Q4.2
-- Practical Title: Normalization Case Study: 1NF to BCNF
-- Database: PostgreSQL

-- OBJECTIVE:
-- Identify anomalies and functional dependencies, then decompose an order
-- relation into normalized tables with primary and foreign keys.

-- UNNORMALIZED/1NF STARTING RELATION:
-- ORDER_LINE(Order_ID, Order_Date, Customer_ID, Customer_Name, Customer_City,
--            Product_ID, Product_Name, Unit_Price, Quantity)
-- Each row stores one product per order, so all values are atomic (1NF).
--
-- Functional dependencies:
-- Order_ID -> Order_Date, Customer_ID
-- Customer_ID -> Customer_Name, Customer_City
-- Product_ID -> Product_Name, Unit_Price
-- (Order_ID, Product_ID) -> Quantity
--
-- Candidate key: (Order_ID, Product_ID)
-- Partial dependencies: Order_ID -> Order_Date, Customer_ID;
--                      Product_ID -> Product_Name, Unit_Price.
-- Transitive dependency: Order_ID -> Customer_ID -> Customer details.
--
-- Decomposition:
-- Customer(Customer_ID, Customer_Name, Customer_City)
-- Orders(Order_ID, Order_Date, Customer_ID)
-- Product(Product_ID, Product_Name, Unit_Price)
-- Order_Item(Order_ID, Product_ID, Quantity)
-- These relations remove partial/transitive dependencies and satisfy BCNF
-- under the stated functional dependencies (each determinant is a key).

DROP SCHEMA IF EXISTS u4_normalization CASCADE;
CREATE SCHEMA u4_normalization;
SET search_path TO u4_normalization;

CREATE TABLE customer (
    customer_id INTEGER PRIMARY KEY,
    customer_name VARCHAR(80) NOT NULL,
    customer_city VARCHAR(60) NOT NULL
);
CREATE TABLE orders (
    order_id INTEGER PRIMARY KEY,
    order_date DATE NOT NULL,
    customer_id INTEGER NOT NULL REFERENCES customer(customer_id)
);
CREATE TABLE product (
    product_id INTEGER PRIMARY KEY,
    product_name VARCHAR(80) NOT NULL,
    unit_price NUMERIC(10,2) NOT NULL CHECK (unit_price >= 0)
);
CREATE TABLE order_item (
    order_id INTEGER REFERENCES orders(order_id),
    product_id INTEGER REFERENCES product(product_id),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    PRIMARY KEY (order_id, product_id)
);

INSERT INTO customer VALUES
(1,'Asha Patel','Bhilai'),(2,'Ravi Kumar','Durg');
INSERT INTO orders VALUES
(1001,'2026-12-01',1),(1002,'2026-12-03',2);
INSERT INTO product VALUES
(10,'Keyboard',1200),(20,'Mouse',600),(30,'Notebook',80);
INSERT INTO order_item VALUES
(1001,10,1),(1001,20,2),(1002,30,5);

-- Anomalies in the original combined table:
-- Update anomaly: customer city repeated on every order line must be updated
--                 in multiple rows.
-- Insertion anomaly: a customer cannot be stored without an order.
-- Deletion anomaly: deleting the only order line could remove the only copy
--                   of customer/product details.
--
-- Normalization steps:
-- 1NF: atomic values, one product per order line.
-- 2NF: remove attributes dependent on only part of composite key.
-- 3NF: remove transitive dependencies such as Customer_ID -> Customer_Name.
-- BCNF: every determinant in the decomposed relations is a candidate key.

SELECT * FROM customer ORDER BY customer_id;
SELECT * FROM orders ORDER BY order_id;
SELECT * FROM product ORDER BY product_id;
SELECT * FROM order_item ORDER BY order_id, product_id;

-- Reconstruct original order details (join verifies lossless decomposition).
SELECT o.order_id, o.order_date, c.customer_name, c.customer_city,
       p.product_name, p.unit_price, oi.quantity
FROM order_item oi
JOIN orders o ON o.order_id = oi.order_id
JOIN customer c ON c.customer_id = o.customer_id
JOIN product p ON p.product_id = oi.product_id
ORDER BY o.order_id, p.product_id;
