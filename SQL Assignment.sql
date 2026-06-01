#DROP DATABASE ecommerce_project;
CREATE DATABASE IF NOT EXISTS  ecommerce_project;

USE ecommerce_project;

USE ecommerce_project;

CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    city VARCHAR(50)
);

CREATE TABLE categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(50) NOT NULL,
    description VARCHAR(150)
);

CREATE TABLE suppliers (
    supplier_id INT PRIMARY KEY AUTO_INCREMENT,
    supplier_name VARCHAR(100) NOT NULL,
    contact_email VARCHAR(100),
    country VARCHAR(50)
);

CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    stock_quantity INT NOT NULL,
    category_id INT,
    supplier_id INT,
    FOREIGN KEY (category_id) REFERENCES categories(category_id),
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    order_date DATE NOT NULL,
    order_status VARCHAR(30),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    payment_date DATE NOT NULL,
    payment_method VARCHAR(30),
    amount DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);


USE ecommerce_project;

INSERT INTO customers (first_name, last_name, email, city) VALUES
('John', 'Smith', 'john.smith@email.com', 'London'),
('Emma', 'Brown', 'emma.brown@email.com', 'Manchester'),
('Michael', 'Wilson', 'michael.wilson@email.com', 'Birmingham'),
('Sophia', 'Davis', 'sophia.davis@email.com', 'Leeds'),
('Daniel', 'Miller', 'daniel.miller@email.com', 'Liverpool');

INSERT INTO categories (category_name, description) VALUES
('Electronics', 'Electronic devices and accessories'),
('Computers', 'Laptops and computer equipment'),
('Home Office', 'Products used for home working'),
('Gaming', 'Gaming accessories and devices');

INSERT INTO suppliers (supplier_name, contact_email, country) VALUES
('TechSource Ltd', 'contact@techsource.com', 'United Kingdom'),
('DigitalHub Supply', 'sales@digitalhub.com', 'Germany'),
('OfficePro Distributors', 'info@officepro.com', 'United Kingdom'),
('GameZone Wholesale', 'support@gamezone.com', 'Netherlands');

INSERT INTO products (product_name, price, stock_quantity, category_id, supplier_id) VALUES
('Laptop', 850.00, 20, 2, 1),
('Wireless Mouse', 25.00, 100, 1, 2),
('Mechanical Keyboard', 75.00, 60, 4, 4),
('Office Chair', 140.00, 30, 3, 3),
('Gaming Headset', 95.00, 45, 4, 4);

INSERT INTO orders (customer_id, order_date, order_status) VALUES
(1, '2026-05-01', 'Completed'),
(2, '2026-05-03', 'Completed'),
(3, '2026-05-05', 'Processing'),
(1, '2026-05-10', 'Completed'),
(4, '2026-05-12', 'Cancelled');

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 1, 850.00),
(1, 2, 2, 25.00),
(2, 3, 1, 75.00),
(3, 5, 2, 95.00),
(4, 4, 1, 140.00),
(5, 2, 1, 25.00);

INSERT INTO payments (order_id, payment_date, payment_method, amount) VALUES
(1, '2026-05-01', 'Credit Card', 900.00),
(2, '2026-05-03', 'PayPal', 75.00),
(3, '2026-05-05', 'Credit Card', 190.00),
(4, '2026-05-10', 'Debit Card', 140.00),
(5, '2026-05-12', 'Credit Card', 25.00);

SELECT * FROM customers;
SELECT * FROM products;
SELECT * FROM orders;
SELECT * FROM order_items;
SELECT * FROM payments;

CREATE VIEW customer_order_summary AS
SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    COUNT(o.order_id) AS total_orders,
    SUM(p.amount) AS total_spent
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
LEFT JOIN payments p ON o.order_id = p.order_id
GROUP BY c.customer_id, customer_name;

SELECT * FROM customer_order_summary;


CREATE VIEW monthly_sales_performance AS
SELECT 
    DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
    COUNT(o.order_id) AS total_orders,
    SUM(p.amount) AS total_revenue
FROM orders o
JOIN payments p ON o.order_id = p.order_id
WHERE o.order_status = 'Completed'
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m');

SELECT * FROM monthly_sales_performance;

SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    SUM(p.amount) AS total_spent
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN payments p ON o.order_id = p.order_id
GROUP BY c.customer_id, customer_name
ORDER BY total_spent DESC;


-- Task 5: Query Performance Improvement

CREATE INDEX idx_orders_customer
ON orders(customer_id);

CREATE INDEX idx_payments_order
ON payments(order_id);

SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    SUM(p.amount) AS total_spent,
    CASE
        WHEN SUM(p.amount) >= 500 THEN 'High Spender'
        WHEN SUM(p.amount) >= 100 THEN 'Medium Spender'
        ELSE 'Low Spender'
    END AS spending_category
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN payments p ON o.order_id = p.order_id
GROUP BY c.customer_id, customer_name;

SELECT
    p.product_name,
    SUM(oi.quantity * oi.unit_price) AS total_sales,
    RANK() OVER (
        ORDER BY SUM(oi.quantity * oi.unit_price) DESC
    ) AS sales_rank
FROM products p
JOIN order_items oi
    ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name;

