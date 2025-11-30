-- Lab 1: Online Shopping Database #mysql
-- Sections:
-- a) Create entities Customer, Product, and Orders using appropriate attributes
-- b) Define the primary key and foreign key constraints
-- c) Display all customers who placed an order

DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS Product;
DROP TABLE IF EXISTS Customer;

-- a) Create entities Customer, Product, and Orders using appropriate attributes
CREATE TABLE Customer (
    customer_id   SERIAL PRIMARY KEY,
    first_name    VARCHAR(50) NOT NULL,
    last_name     VARCHAR(50) NOT NULL,
    email         VARCHAR(100) UNIQUE NOT NULL,
    city          VARCHAR(50) NOT NULL,
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Product (
    product_id    SERIAL PRIMARY KEY,
    product_name  VARCHAR(100) NOT NULL,
    category      VARCHAR(50) NOT NULL,
    price         DECIMAL(10,2) NOT NULL CHECK (price > 0),
    stock_qty     INT NOT NULL CHECK (stock_qty >= 0)
);

CREATE TABLE Orders (
    order_id      SERIAL PRIMARY KEY,
    customer_id   INT NOT NULL,
    order_date    DATE NOT NULL DEFAULT CURRENT_DATE,
    total_amount  DECIMAL(10,2) NOT NULL,
    -- b) Define the primary key and foreign key constraints
    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id)
        REFERENCES Customer(customer_id)
        ON DELETE CASCADE
);

-- c) Display all customers who placed an order
SELECT DISTINCT c.*
FROM Customer c
JOIN Orders o ON o.customer_id = c.customer_id;
