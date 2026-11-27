-- ONLINE FOOD DELIVERY MANAGEMENT SYSTEM
CREATE DATABASE IF NOT EXISTS food_delivery_db;
USE food_delivery_db;

DROP VIEW IF EXISTS order_summary;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(60),
    phone VARCHAR(15) UNIQUE
);

CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50),
    price DECIMAL(10,2) NOT NULL
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    order_date DATE NOT NULL,
    payment_method VARCHAR(30),
    delivery_status VARCHAR(30),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO customers (customer_name, city, phone) VALUES
('Aarav Shah','Ahmedabad','9876500001'),
('Diya Patel','Gandhinagar','9876500002'),
('Kabir Mehta','Ahmedabad','9876500003'),
('Riya Desai','Vadodara','9876500004'),
('Ishaan Joshi','Surat','9876500005');

INSERT INTO products (product_name, category, price) VALUES
('Veg Biryani','Main Course',180.00),
('Paneer Pizza','Pizza',250.00),
('Masala Dosa','South Indian',120.00),
('Cheese Sandwich','Snacks',100.00),
('Cold Coffee','Beverages',90.00);

INSERT INTO orders (customer_id, order_date, payment_method, delivery_status) VALUES
(1,'2026-11-01','UPI','Delivered'),
(2,'2026-11-02','Cash','Delivered'),
(1,'2026-11-03','Card','Preparing'),
(3,'2026-11-04','UPI','Delivered'),
(4,'2026-11-05','Cash','Out for Delivery'),
(5,'2026-11-06','UPI','Delivered');

INSERT INTO order_items (order_id, product_id, quantity) VALUES
(1,1,2),(1,5,2),(2,2,1),(3,3,2),
(4,4,3),(5,1,1),(6,2,2),(6,5,1);

-- 1. Display all customers
SELECT * FROM customers;

-- 2. Show each order with customer details
SELECT o.order_id, c.customer_name, c.city, o.order_date, o.delivery_status
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id;

-- 3. Calculate revenue for each order
SELECT o.order_id, SUM(oi.quantity * p.price) AS order_revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
GROUP BY o.order_id;

-- 4. Best-selling products by quantity
SELECT p.product_name, SUM(oi.quantity) AS units_sold
FROM products p
JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name
ORDER BY units_sold DESC;

-- 5. Revenue by product category
SELECT p.category, SUM(oi.quantity * p.price) AS category_revenue
FROM products p
JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.category
ORDER BY category_revenue DESC;

-- 6. Create a reusable order summary view
CREATE VIEW order_summary AS
SELECT o.order_id, c.customer_name, o.order_date,
       SUM(oi.quantity * p.price) AS total_amount,
       o.payment_method, o.delivery_status
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
GROUP BY o.order_id, c.customer_name, o.order_date,
         o.payment_method, o.delivery_status;

SELECT * FROM order_summary;
