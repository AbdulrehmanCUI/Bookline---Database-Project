-- ============================================================
-- Online Bookstore and Order Processing System
-- 05_constraint_tests.sql : test cases for constraints and triggers (Parts VI and IX)
-- Run as user BOOKSTORE after 04_dml.sql (T29 expects the price change made there).
-- Every test prints its ID and the expected result, then runs the statement.
-- Invalid statements MUST fail; the Oracle error is the evidence.
-- Everything is rolled back at the end, so the sample data is unchanged.
-- ============================================================
SET DEFINE OFF
SET ECHO ON
SET PAGESIZE 100 LINESIZE 180 FEEDBACK ON
WHENEVER SQLERROR CONTINUE

-- ---------- Valid records succeed ----------
PROMPT TEST T01 | Valid customer insert | EXPECT: 1 row created
INSERT INTO customer (customer_id, first_name, last_name, email) VALUES (50, 'Test', 'Valid', 'test.valid@example.com');

PROMPT TEST T02 | Valid address owned by a publisher (union U) | EXPECT: 1 row created
INSERT INTO address (address_id, publisher_publisher_id, street_address, city, country, address_type)
VALUES (50, 2, 'Plot 7, Jinnah Avenue', 'Islamabad', 'Pakistan', 'OFFICE');

-- ---------- Primary key and UNIQUE ----------
PROMPT TEST T03 | Duplicate primary key customer_id = 1 | EXPECT: ORA-00001 CUSTOMER_PK
INSERT INTO customer (customer_id, first_name, last_name, email) VALUES (1, 'Copy', 'Customer', 'copy@example.com');

PROMPT TEST T04 | Duplicate e-mail (alternate key) | EXPECT: ORA-00001 CUSTOMER_EMAIL_UN
INSERT INTO customer (customer_id, first_name, last_name, email) VALUES (51, 'Second', 'Ayesha', 'ayesha.khan@example.com');

PROMPT TEST T05 | Same book twice in one order (composite PK of ORDER_ITEM) | EXPECT: ORA-00001 ORDER_ITEM_PK
INSERT INTO order_item (orders_order_id, book_isbn, quantity) VALUES (1001, '9789690000011', 1);

PROMPT TEST T06 | Second payment for order 1001 (1:1 relationship) | EXPECT: ORA-00001 PAYMENT_ORDER_UN
INSERT INTO payment (payment_id, orders_order_id, payment_method, payment_status, amount) VALUES (50, 1001, 'CARD', 'PENDING', 100);

PROMPT TEST T07 | Second delivery for order 1001 (1:1 relationship) | EXPECT: ORA-00001 DELIVERY_ORDER_UN
INSERT INTO delivery (delivery_id, orders_order_id, delivery_status) VALUES (50, 1001, 'PREPARING');

-- ---------- NOT NULL ----------
PROMPT TEST T08 | Book without a title | EXPECT: ORA-01400 cannot insert NULL
INSERT INTO book (isbn, title, price, publication_date, publisher_publisher_id) VALUES ('9789690000500', NULL, 500, DATE '2026-01-01', 1);

PROMPT TEST T09 | Book without a publisher (total participation in "publishes") | EXPECT: ORA-01400 cannot insert NULL
INSERT INTO book (isbn, title, price, publication_date, publisher_publisher_id) VALUES ('9789690000501', 'Orphan Book', 500, DATE '2026-01-01', NULL);

-- ---------- Foreign keys ----------
PROMPT TEST T10 | Book with a publisher that does not exist | EXPECT: ORA-02291 BOOK_PUBLISHER_FK
INSERT INTO book (isbn, title, price, publication_date, publisher_publisher_id) VALUES ('9789690000502', 'Lost Publisher', 500, DATE '2026-01-01', 999);

PROMPT TEST T11 | Phone number for a customer that does not exist | EXPECT: ORA-02291 CUSTOMERPHONE_CUSTOMER_FK
INSERT INTO customerphone (phone_number, phone_type, customer_customer_id) VALUES ('0399-9999999', 'MOBILE', 999);

PROMPT TEST T12 | Delete a publisher that still has books | EXPECT: ORA-02292 BOOK_PUBLISHER_FK
DELETE FROM publisher WHERE publisher_id = 1;

PROMPT TEST T13 | Manager row for an employee that does not exist (subclass needs superclass) | EXPECT: ORA-02291 MANAGER_EMPLOYEE_FK
INSERT INTO manager (employee_id, department) VALUES (999, 'Finance');

-- ---------- CHECK constraints ----------
PROMPT TEST T14 | Negative book price | EXPECT: ORA-02290 BOOK_PRICE_CK
INSERT INTO book (isbn, title, price, publication_date, publisher_publisher_id) VALUES ('9789690000503', 'Free Money', -10, DATE '2026-01-01', 1);

PROMPT TEST T15 | ISBN with 7 characters | EXPECT: ORA-02290 BOOK_ISBN_CK
INSERT INTO book (isbn, title, price, publication_date, publisher_publisher_id) VALUES ('1234567', 'Short ISBN', 500, DATE '2026-01-01', 1);

PROMPT TEST T16 | Order item with quantity 0 | EXPECT: ORA-02290 ORDER_ITEM_QUANTITY_CK
INSERT INTO order_item (orders_order_id, book_isbn, quantity) VALUES (1012, '9789690000042', 0);

PROMPT TEST T17 | Order status not in the allowed list | EXPECT: ORA-02290 ORDERS_STATUS_CK
UPDATE orders SET status = 'PROCESSING' WHERE order_id = 1012;

PROMPT TEST T18 | Badly formed e-mail | EXPECT: ORA-02290 CUSTOMER_EMAIL_CK
INSERT INTO customer (customer_id, first_name, last_name, email) VALUES (52, 'Bad', 'Email', 'not-an-email');

PROMPT TEST T19 | Delivered before it was shipped | EXPECT: ORA-02290 DELIVERY_DATES_CK
UPDATE delivery SET delivered_date = DATE '2026-07-01' WHERE delivery_id = 1;

PROMPT TEST T20 | Payment marked PAID without a payment date | EXPECT: ORA-02290 PAYMENT_PAID_DATE_CK
UPDATE payment SET payment_status = 'PAID' WHERE payment_id = 10;

PROMPT TEST T21 | Warehouse shift not in the allowed list | EXPECT: ORA-02290 WAREHOUSESTAFF_SHIFT_CK
UPDATE warehousestaff SET shift = 'WEEKEND' WHERE employee_id = 3;

-- ---------- Category / union (U) on ADDRESS ----------
PROMPT TEST T22 | Address owned by a customer AND a publisher | EXPECT: ORA-02290 ADDRESS_OWNER_CK
INSERT INTO address (address_id, customer_customer_id, publisher_publisher_id, street_address, city, country)
VALUES (51, 1, 1, 'Two Owners Street', 'Lahore', 'Pakistan');

PROMPT TEST T23 | Address with no owner at all | EXPECT: ORA-02290 ADDRESS_OWNER_CK
INSERT INTO address (address_id, street_address, city, country) VALUES (52, 'Nobody Street', 'Lahore', 'Pakistan');

-- ---------- Triggers ----------
PROMPT TEST T24 | Printed book also inserted as an e-book (disjoint) | EXPECT: ORA-20001 trg_ebook_disjoint
INSERT INTO ebook (isbn, file_size_mb, file_format) VALUES ('9789690000011', 5, 'PDF');

PROMPT TEST T25 | E-book also inserted as a printed book (disjoint) | EXPECT: ORA-20002 trg_printedbook_disjoint
INSERT INTO printedbook (isbn, weight_grams, page_count) VALUES ('9789690000028', 300, 200);

PROMPT TEST T26 | Order delivered to another customer's address | EXPECT: ORA-20003 trg_orders_address_owner
INSERT INTO orders (order_id, status, customer_customer_id, address_address_id) VALUES (5001, 'PENDING', 2, 1);

PROMPT TEST T27 | Order delivered to a publisher's address | EXPECT: ORA-20003 trg_orders_address_owner
INSERT INTO orders (order_id, status, customer_customer_id, address_address_id) VALUES (5002, 'PENDING', 2, 11);

PROMPT TEST T28 | Order more copies than are in stock | EXPECT: ORA-20004 trg_order_item_stock
INSERT INTO order_item (orders_order_id, book_isbn, quantity) VALUES (1012, '9789690000066', 50);

PROMPT TEST T29 | Order total follows its items (trigger on ORDER_ITEM) | EXPECT: total rises from 4400 to 5650
SELECT order_id, total_amount FROM orders WHERE order_id = 1012;
INSERT INTO order_item (orders_order_id, book_isbn, quantity) VALUES (1012, '9789690000042', 1);
SELECT order_id, total_amount FROM orders WHERE order_id = 1012;

PROMPT TEST T30 | Overlapping roles are allowed: employee 1 also becomes a support agent | EXPECT: 1 row created
INSERT INTO supportagent (employee_id, language) VALUES (1, 'Punjabi');

PROMPT TEST T31 | Order sent to an address that does not exist | EXPECT: ORA-02291 ORDERS_ADDRESS_FK
INSERT INTO orders (order_id, status, customer_customer_id, address_address_id) VALUES (5003, 'PENDING', 1, 999);

-- Undo every change made by the tests
ROLLBACK;
SET ECHO OFF
PROMPT All constraint tests finished and rolled back.
