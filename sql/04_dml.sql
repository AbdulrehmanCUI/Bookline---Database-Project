-- ============================================================
-- Online Bookstore and Order Processing System
-- 04_dml.sql : INSERT, UPDATE and DELETE examples (Part VI)
-- Run as user BOOKSTORE after 03_sample_data.sql.
-- Each step shows the data before and after the change.
-- ============================================================
SET DEFINE OFF
SET PAGESIZE 100 LINESIZE 180 FEEDBACK ON
COLUMN title FORMAT A30
COLUMN email FORMAT A28
COLUMN street_address FORMAT A28
COLUMN first_name FORMAT A12
COLUMN last_name FORMAT A12
COLUMN city FORMAT A12
COLUMN tracking_number FORMAT A15

-- ------------------------------------------------------------
-- INSERT 1: a new customer registers and saves an address
-- ------------------------------------------------------------
PROMPT === INSERT: new customer 9 with a home address ===
INSERT INTO customer (customer_id, first_name, last_name, email, phone)
VALUES (9, 'Maryam', 'Shafiq', 'maryam.shafiq@example.com', '0308-1000009');

INSERT INTO address (address_id, customer_customer_id, street_address, city, state_province, postal_code, country, address_type)
VALUES (14, 9, 'House 21, DHA Phase 2', 'Islamabad', 'ICT', '44000', 'Pakistan', 'HOME');

SELECT c.customer_id, c.first_name, c.last_name, c.email, a.address_id, a.street_address, a.city
FROM   customer c JOIN address a ON a.customer_customer_id = c.customer_id
WHERE  c.customer_id = 9;

-- ------------------------------------------------------------
-- INSERT 2: the customer places an order with two books.
-- The triggers copy the current price, reduce the stock of the printed
-- book and compute the order total automatically.
-- ------------------------------------------------------------
PROMPT === Stock of 'Physics Around Us' before the order ===
SELECT isbn, title, stock_quantity FROM book WHERE isbn = '9789690000080';

PROMPT === INSERT: order 1013 with two order items ===
INSERT INTO orders (order_id, order_date, status, customer_customer_id, address_address_id)
VALUES (1013, DATE '2026-12-17', 'PENDING', 9, 14);

INSERT INTO order_item (orders_order_id, book_isbn, quantity) VALUES (1013, '9789690000080', 2);
INSERT INTO order_item (orders_order_id, book_isbn, quantity) VALUES (1013, '9789690000028', 1);

SELECT orders_order_id, book_isbn, quantity, unit_price FROM order_item WHERE orders_order_id = 1013;
SELECT order_id, status, total_amount FROM orders WHERE order_id = 1013;

PROMPT === Stock of 'Physics Around Us' after the order (reduced by 2) ===
SELECT isbn, title, stock_quantity FROM book WHERE isbn = '9789690000080';

-- ------------------------------------------------------------
-- UPDATE 1: the customer changes the quantity of one item.
-- The order total and the stock follow automatically.
-- ------------------------------------------------------------
PROMPT === UPDATE: quantity of 'Physics Around Us' in order 1013 from 2 to 1 ===
UPDATE order_item SET quantity = 1
WHERE  orders_order_id = 1013 AND book_isbn = '9789690000080';

SELECT order_id, total_amount FROM orders WHERE order_id = 1013;
SELECT isbn, stock_quantity FROM book WHERE isbn = '9789690000080';

-- ------------------------------------------------------------
-- UPDATE 2: a price rise. Old orders keep the price they were sold at
-- because order_item stores unit_price (business rule 14).
-- ------------------------------------------------------------
PROMPT === UPDATE: price of 'The River of Stars' from 1200 to 1250 ===
UPDATE book SET price = 1250 WHERE isbn = '9789690000042';

SELECT b.isbn, b.title, b.price AS current_price, oi.orders_order_id, oi.unit_price AS price_paid
FROM   book b JOIN order_item oi ON oi.book_isbn = b.isbn
WHERE  b.isbn = '9789690000042'
ORDER  BY oi.orders_order_id;

-- ------------------------------------------------------------
-- UPDATE 3: order 1010 is shipped. The order status and the delivery
-- record are updated together in one transaction.
-- ------------------------------------------------------------
PROMPT === UPDATE: order 1010 is shipped ===
UPDATE orders   SET status = 'SHIPPED' WHERE order_id = 1010;
UPDATE delivery SET delivery_status = 'SHIPPED', tracking_number = 'CLE-300010',
                    shipped_date = DATE '2026-12-16'
WHERE  orders_order_id = 1010;

SELECT o.order_id, o.status, d.delivery_status, d.tracking_number, d.shipped_date
FROM   orders o JOIN delivery d ON d.orders_order_id = o.order_id
WHERE  o.order_id = 1010;

-- ------------------------------------------------------------
-- DELETE 1: one item is removed from order 1013.
-- The total is recalculated by the trigger.
-- ------------------------------------------------------------
PROMPT === DELETE: remove 'SQL for Beginners' from order 1013 ===
DELETE FROM order_item WHERE orders_order_id = 1013 AND book_isbn = '9789690000028';
SELECT order_id, total_amount FROM orders WHERE order_id = 1013;

-- ------------------------------------------------------------
-- DELETE 2: the customer cancels and the whole order is deleted.
-- ON DELETE CASCADE removes its remaining items and the stock is returned.
-- ------------------------------------------------------------
PROMPT === DELETE: order 1013 (its items are removed by ON DELETE CASCADE) ===
DELETE FROM orders WHERE order_id = 1013;
SELECT COUNT(*) AS items_left_for_1013 FROM order_item WHERE orders_order_id = 1013;
SELECT isbn, stock_quantity FROM book WHERE isbn = '9789690000080';

-- ------------------------------------------------------------
-- DELETE 3: the customer closes the account. The address goes first,
-- because the foreign key would block deleting a customer who still has one.
-- ------------------------------------------------------------
PROMPT === DELETE: customer 9 and the address ===
DELETE FROM address  WHERE address_id = 14;
DELETE FROM customer WHERE customer_id = 9;
SELECT COUNT(*) AS customer_9_rows FROM customer WHERE customer_id = 9;

COMMIT;
