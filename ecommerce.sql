CREATE database ecommerce;
USE ecommerce;

-- -----------------------------------------------------
-- 2. Create Tables
-- -----------------------------------------------------

-- Customers Table
CREATE TABLE customers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    address VARCHAR(255)
);

-- Orders Table
CREATE TABLE orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    total_amount DECIMAL(10,2),
    FOREIGN KEY (customer_id) REFERENCES customers(id)
);

-- Products Table
CREATE TABLE products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2),
    description VARCHAR(255)
);

-- -----------------------------------------------------
-- 3. Insert Sample Data
-- -----------------------------------------------------

-- Insert into customers
INSERT INTO customers (name, email, address) VALUES
('Alice Johnson', 'alice@example.com', '123 Main St'),
('Bob Smith', 'bob@example.com', '456 Oak Ave'),
('Charlie Brown', 'charlie@example.com', '789 Pine Rd');

-- Insert into products
INSERT INTO products (name, price, description) VALUES
('Product A', 25.00, 'High-quality item A'),
('Product B', 35.00, 'Durable item B'),
('Product C', 50.00, 'Popular item C'),
('Product D', 75.00, 'Premium item D');

-- Insert into orders
INSERT INTO orders (customer_id, order_date, total_amount) VALUES
(1, CURDATE() - INTERVAL 10 DAY, 100.00),
(2, CURDATE() - INTERVAL 20 DAY, 200.00),
(3, CURDATE() - INTERVAL 40 DAY, 80.00),
(1, CURDATE() - INTERVAL 5 DAY, 175.00);

-- -----------------------------------------------------
-- 4. Queries
-- -----------------------------------------------------

-- (i) Retrieve all customers who have placed an order in the last 30 days
SELECT DISTINCT c.*
FROM customers c
JOIN orders o ON c.id = o.customer_id
WHERE o.order_date >= CURDATE() - INTERVAL 30 DAY;

-- (ii) Get the total amount of all orders placed by each customer
SELECT c.name, SUM(o.total_amount) AS total_spent
FROM customers c
JOIN orders o ON c.id = o.customer_id
GROUP BY c.id, c.name;

-- (iii) Update the price of Product C to 45.00
UPDATE products
SET price = 45.00
WHERE name = 'Product C';

-- (iv) Add a new column discount to the products table
ALTER TABLE products
ADD COLUMN discount DECIMAL(5,2) DEFAULT 0.00;

-- (v) Retrieve the top 3 products with the highest price
SELECT *
FROM products
ORDER BY price DESC
LIMIT 3;

-- (vi) Get the names of customers who have ordered Product A
-- (Assuming normalization with order_items later, but here is a pre-normalization placeholder)
-- Since products are not linked yet, we’ll do it after normalization.

-- (vii) Join orders and customers to retrieve customer name and order date
SELECT c.name, o.order_date
FROM orders o
JOIN customers c ON o.customer_id = c.id;

-- (viii) Retrieve the orders with a total amount greater than 150.00
SELECT *
FROM orders
WHERE total_amount > 150.00;

-- (ix) Normalize: Create order_items table
CREATE TABLE order_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    FOREIGN KEY (order_id) REFERENCES orders(id),
    FOREIGN KEY (product_id) REFERENCES products(id)
);

-- Insert some sample order items
INSERT INTO order_items (order_id, product_id, quantity) VALUES
(1, 1, 2),   -- Order 1: 2x Product A
(1, 2, 1),   -- Order 1: 1x Product B
(2, 3, 1),   -- Order 2: 1x Product C
(3, 1, 1),   -- Order 3: 1x Product A
(4, 4, 2);   -- Order 4: 2x Product D

-- (vi revised) Get the names of customers who have ordered Product A
SELECT DISTINCT c.name
FROM customers c
JOIN orders o ON c.id = o.customer_id
JOIN order_items oi ON o.id = oi.order_id
JOIN products p ON oi.product_id = p.id
WHERE p.name = 'Product A';

-- (x) Retrieve the average total of all orders
SELECT AVG(total_amount) AS avg_order_total
FROM orders;

