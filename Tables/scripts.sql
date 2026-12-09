-- ============================================================
-- PROJECT: E-Commerce SQL Practice Lab
-- DATABASE: MySQL 8.0.16+
--
-- TABLES:
--   1. customers
--   2. categories
--   3. products
--   4. orders
--   5. order_items
--   6. payments
--   7. employees
--
-- MONEY:
--   All amounts represent USD.
--   discount_amount is the TOTAL discount for a line item.
--   Taxes, shipping, and refunds are outside this dataset's scope.
--
-- IMPORTANT:
--   Run this script once in a database without these tables.
-- ============================================================


-- ============================================================
-- OPTIONAL: CREATE AND SELECT A DATABASE
-- Uncomment these statements if needed and permitted.
-- Otherwise, select your existing database before running.
-- ============================================================

-- CREATE DATABASE IF NOT EXISTS sql_practice_lab
--     CHARACTER SET utf8mb4;
--
-- USE sql_practice_lab;


-- ============================================================
-- SECTION 1: CREATE TABLES
-- ============================================================


-- ------------------------------------------------------------
-- 1. CUSTOMERS
-- Grain: One row per customer.
-- ------------------------------------------------------------

CREATE TABLE customers (
                           customer_id INT PRIMARY KEY,
                           customer_name VARCHAR(100) NOT NULL,
                           email VARCHAR(150) UNIQUE,
                           signup_date DATE NOT NULL,
                           city VARCHAR(100)
) ENGINE = InnoDB;


-- ------------------------------------------------------------
-- 2. CATEGORIES
-- Grain: One row per product category.
-- ------------------------------------------------------------

CREATE TABLE categories (
                            category_id INT PRIMARY KEY,
                            category_name VARCHAR(100) NOT NULL UNIQUE
) ENGINE = InnoDB;


-- ------------------------------------------------------------
-- 3. PRODUCTS
-- Grain: One row per product.
-- list_price: Current catalog price.
-- ------------------------------------------------------------

CREATE TABLE products (
                          product_id INT PRIMARY KEY,
                          product_name VARCHAR(150) NOT NULL,
                          category_id INT NOT NULL,
                          list_price DECIMAL(10, 2) NOT NULL,

                          CONSTRAINT fk_products_category
                              FOREIGN KEY (category_id)
                                  REFERENCES categories (category_id),

                          CONSTRAINT chk_products_list_price
                              CHECK (list_price >= 0)
) ENGINE = InnoDB;


-- ------------------------------------------------------------
-- 4. ORDERS
-- Grain: One row per order.
-- ------------------------------------------------------------

CREATE TABLE orders (
                        order_id INT PRIMARY KEY,
                        customer_id INT NOT NULL,
                        order_date DATETIME NOT NULL,
                        order_status VARCHAR(20) NOT NULL,

                        CONSTRAINT fk_orders_customer
                            FOREIGN KEY (customer_id)
                                REFERENCES customers (customer_id),

                        CONSTRAINT chk_orders_status
                            CHECK (
                                order_status IN (
                                                 'pending',
                                                 'completed',
                                                 'cancelled'
                                    )
                                )
) ENGINE = InnoDB;


-- ------------------------------------------------------------
-- 5. ORDER ITEMS
-- Grain: One row per order line.
--
-- Line net amount:
--   (quantity * unit_price) - discount_amount
--
-- unit_price: Price at the time of purchase.
-- discount_amount: Total discount for this line, not per unit.
-- ------------------------------------------------------------

CREATE TABLE order_items (
                             order_item_id INT PRIMARY KEY,
                             order_id INT NOT NULL,
                             product_id INT NOT NULL,
                             quantity INT NOT NULL,
                             unit_price DECIMAL(10, 2) NOT NULL,
                             discount_amount DECIMAL(10, 2) NOT NULL DEFAULT 0.00,

                             CONSTRAINT fk_order_items_order
                                 FOREIGN KEY (order_id)
                                     REFERENCES orders (order_id),

                             CONSTRAINT fk_order_items_product
                                 FOREIGN KEY (product_id)
                                     REFERENCES products (product_id),

                             CONSTRAINT chk_order_items_quantity
                                 CHECK (quantity > 0),

                             CONSTRAINT chk_order_items_unit_price
                                 CHECK (unit_price >= 0),

                             CONSTRAINT chk_order_items_discount
                                 CHECK (
                                     discount_amount >= 0
                                         AND discount_amount <= quantity * unit_price
                                     )
) ENGINE = InnoDB;


-- ------------------------------------------------------------
-- 6. PAYMENTS
-- Grain: One row per payment attempt.
--
-- An order may have:
--   - No payment attempts
--   - A failed attempt followed by a successful attempt
--   - Multiple successful payments that split the order amount
--
-- Only successful payments count as collected money.
-- ------------------------------------------------------------

CREATE TABLE payments (
                          payment_id INT PRIMARY KEY,
                          order_id INT NOT NULL,
                          payment_date DATETIME NOT NULL,
                          amount DECIMAL(10, 2) NOT NULL,
                          payment_status VARCHAR(20) NOT NULL,

                          CONSTRAINT fk_payments_order
                              FOREIGN KEY (order_id)
                                  REFERENCES orders (order_id),

                          CONSTRAINT chk_payments_amount
                              CHECK (amount > 0),

                          CONSTRAINT chk_payments_status
                              CHECK (
                                  payment_status IN (
                                                     'pending',
                                                     'successful',
                                                     'failed'
                                      )
                                  )
) ENGINE = InnoDB;


-- ------------------------------------------------------------
-- 7. EMPLOYEES
-- Grain: One row per employee.
-- manager_id references another employee in this same table.
-- ------------------------------------------------------------

CREATE TABLE employees (
                           employee_id INT PRIMARY KEY,
                           employee_name VARCHAR(100) NOT NULL,
                           manager_id INT NULL,

                           CONSTRAINT fk_employees_manager
                               FOREIGN KEY (manager_id)
                                   REFERENCES employees (employee_id)
) ENGINE = InnoDB;


-- ============================================================
-- SECTION 2: INSERT MOCK DATA
--
-- The transaction covers the inserts, not the CREATE TABLE
-- statements, which cause implicit commits in MySQL.
-- ============================================================

START TRANSACTION;


-- ------------------------------------------------------------
-- CUSTOMERS
--
-- Cara and Gina intentionally have no orders.
-- Cara intentionally has no email.
-- ------------------------------------------------------------

INSERT INTO customers (
    customer_id,
    customer_name,
    email,
    signup_date,
    city
)
VALUES
    (1, 'Asha Patel', 'asha@example.com', '2025-01-02', 'Austin'),
    (2, 'Ben Carter', 'ben@example.com', '2025-01-05', 'Dallas'),
    (3, 'Cara Lee', NULL, '2025-01-12', 'Seattle'),
    (4, 'Dan Wilson', 'dan@example.com', '2025-02-01', 'Austin'),
    (5, 'Ella Brown', 'ella@example.com', '2025-02-15', 'Chicago'),
    (6, 'Finn Davis', 'finn@example.com', '2025-03-10', 'Seattle'),
    (7, 'Gina Lopez', 'gina@example.com', '2025-04-01', 'Boston');


-- ------------------------------------------------------------
-- CATEGORIES
--
-- Storage intentionally has no products.
-- ------------------------------------------------------------

INSERT INTO categories (
    category_id,
    category_name
)
VALUES
    (1, 'Accessories'),
    (2, 'Displays'),
    (3, 'Furniture'),
    (4, 'Video Equipment'),
    (5, 'Storage');


-- ------------------------------------------------------------
-- PRODUCTS
--
-- Laptop Stand and Desk Lamp intentionally have no sales.
-- Keyboard's current list price is 55.00, while historical
-- order lines show its purchase-time price as 50.00.
-- ------------------------------------------------------------

INSERT INTO products (
    product_id,
    product_name,
    category_id,
    list_price
)
VALUES
    (101, 'Keyboard', 1, 55.00),
    (102, 'Mouse', 1, 25.00),
    (103, 'USB Cable', 1, 10.00),
    (104, 'Monitor', 2, 200.00),
    (105, 'Office Chair', 3, 150.00),
    (106, 'Webcam', 4, 80.00),
    (107, 'Laptop Stand', 1, 40.00),
    (108, 'Desk Lamp', 3, 35.00);


-- ------------------------------------------------------------
-- ORDERS
--
-- Data spans January through April 2025.
-- Order 1004 is cancelled.
-- Order 1006 is pending.
-- ------------------------------------------------------------

INSERT INTO orders (
    order_id,
    customer_id,
    order_date,
    order_status
)
VALUES
    (1001, 1, '2025-01-10 09:00:00', 'completed'),
    (1002, 2, '2025-01-20 14:30:00', 'completed'),
    (1003, 1, '2025-02-10 11:15:00', 'completed'),
    (1004, 4, '2025-02-15 16:00:00', 'cancelled'),
    (1005, 5, '2025-03-01 10:00:00', 'completed'),
    (1006, 2, '2025-03-15 13:45:00', 'pending'),
    (1007, 4, '2025-04-01 08:30:00', 'completed'),
    (1008, 5, '2025-04-15 15:20:00', 'completed'),
    (1009, 6, '2025-04-15 15:20:00', 'completed');


-- ------------------------------------------------------------
-- ORDER ITEMS
--
-- Intended order totals:
--   1001:  95.00
--   1002: 200.00
--   1003:  70.00
--   1004: 150.00 -- cancelled, exclude from completed sales
--   1005:  50.00
--   1006: 210.00 -- pending, exclude from completed sales
--   1007: 135.00
--   1008: 105.00
--   1009:  50.00
-- ------------------------------------------------------------

INSERT INTO order_items (
    order_item_id,
    order_id,
    product_id,
    quantity,
    unit_price,
    discount_amount
)
VALUES
    -- Order 1001: 50.00 + 45.00 = 95.00
    (1, 1001, 101, 1, 50.00, 0.00),
    (2, 1001, 102, 2, 25.00, 5.00),

    -- Order 1002: 200.00
    (3, 1002, 104, 1, 200.00, 0.00),

    -- Order 1003: 50.00 + 20.00 = 70.00
    (4, 1003, 101, 1, 50.00, 0.00),
    (5, 1003, 103, 2, 10.00, 0.00),

    -- Order 1004: 150.00, but cancelled
    (6, 1004, 105, 1, 150.00, 0.00),

    -- Order 1005: 50.00
    (7, 1005, 102, 2, 25.00, 0.00),

    -- Order 1006: 200.00 + 10.00 = 210.00, pending
    (8, 1006, 104, 1, 200.00, 0.00),
    (9, 1006, 103, 1, 10.00, 0.00),

    -- Order 1007: 150.00 - 15.00 = 135.00
    (10, 1007, 105, 1, 150.00, 15.00),

    -- Order 1008: 80.00 + 25.00 = 105.00
    (11, 1008, 106, 1, 80.00, 0.00),
    (12, 1008, 102, 1, 25.00, 0.00),

    -- Order 1009: 50.00
    (13, 1009, 101, 1, 50.00, 0.00);


-- ------------------------------------------------------------
-- PAYMENTS
--
-- 1001: Failed attempt, then successful payment.
-- 1003: Two successful payments splitting the order total.
-- 1004: No payments.
-- 1005: Intentionally underpaid by 5.00.
-- 1006: Pending payment, not collected.
-- ------------------------------------------------------------

INSERT INTO payments (
    payment_id,
    order_id,
    payment_date,
    amount,
    payment_status
)
VALUES
    (5001, 1001, '2025-01-10 09:02:00', 95.00, 'failed'),
    (5002, 1001, '2025-01-10 09:05:00', 95.00, 'successful'),

    (5003, 1002, '2025-01-20 14:35:00', 200.00, 'successful'),

    (5004, 1003, '2025-02-10 11:20:00', 30.00, 'successful'),
    (5005, 1003, '2025-02-10 11:25:00', 40.00, 'successful'),

    (5006, 1005, '2025-03-01 10:05:00', 45.00, 'successful'),

    (5007, 1006, '2025-03-15 13:50:00', 210.00, 'pending'),

    (5008, 1007, '2025-04-01 08:35:00', 135.00, 'successful'),

    (5009, 1008, '2025-04-15 15:25:00', 105.00, 'successful'),

    (5010, 1009, '2025-04-15 15:25:00', 50.00, 'successful');


-- ------------------------------------------------------------
-- EMPLOYEES
--
-- Insert managers before employees who reference them.
--
-- Maya
--   Raj
--     Noah
--     Olivia
--   Sofia
--     Liam
-- ------------------------------------------------------------

INSERT INTO employees (
    employee_id,
    employee_name,
    manager_id
)
VALUES
    (1, 'Maya Johnson', NULL);

INSERT INTO employees (
    employee_id,
    employee_name,
    manager_id
)
VALUES
    (2, 'Raj Mehta', 1),
    (3, 'Sofia Garcia', 1);

INSERT INTO employees (
    employee_id,
    employee_name,
    manager_id
)
VALUES
    (4, 'Noah Smith', 2),
    (5, 'Olivia Chen', 2),
    (6, 'Liam Davis', 3);


COMMIT;


-- ============================================================
-- SECTION 3: VERIFY INSERTED ROW COUNTS
--
-- Compare actual_rows against expected_rows.
-- ============================================================

SELECT
    'customers' AS table_name,
    COUNT(*) AS actual_rows,
    7 AS expected_rows
FROM customers

UNION ALL

SELECT
    'categories',
    COUNT(*),
    5
FROM categories

UNION ALL

SELECT
    'products',
    COUNT(*),
    8
FROM products

UNION ALL

SELECT
    'orders',
    COUNT(*),
    9
FROM orders

UNION ALL

SELECT
    'order_items',
    COUNT(*),
    13
FROM order_items

UNION ALL

SELECT
    'payments',
    COUNT(*),
    10
FROM payments

UNION ALL

SELECT
    'employees',
    COUNT(*),
    6
FROM employees;