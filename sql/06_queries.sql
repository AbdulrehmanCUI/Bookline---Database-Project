-- ============================================================
-- Online Bookstore and Order Processing System
-- 06_queries.sql : SQL queries in English and SQL (Part VII)
-- Run as user BOOKSTORE after 03_sample_data.sql and 04_dml.sql.
-- Each query starts with the information need in plain English.
-- Money is in PKR. Cancelled orders are left out of sales figures.
-- ============================================================
SET PAGESIZE 200 LINESIZE 220 FEEDBACK ON
ALTER SESSION SET NLS_DATE_FORMAT = 'YYYY-MM-DD';
COLUMN customer_name FORMAT A16
COLUMN title         FORMAT A30
COLUMN author_name   FORMAT A16
COLUMN publisher_name FORMAT A24
COLUMN category_name FORMAT A17
COLUMN city          FORMAT A11
COLUMN courier_name  FORMAT A20
COLUMN email         FORMAT A26
COLUMN sales_month   FORMAT A11
COLUMN source        FORMAT A12
COLUMN delivery_rating FORMAT A15
COLUMN registration_date FORMAT A17
COLUMN shipped_date  FORMAT A12
COLUMN delivered_date FORMAT A14

-- ============================================================
-- (a) Joins of three or more tables
-- ============================================================

PROMPT ### Q01 | (a) Join of 4 tables | List customer, order and book details: for every order line show the customer, the order, the book bought, the quantity, the price paid and the line total.
SELECT c.first_name || ' ' || c.last_name AS customer_name,
       o.order_id, o.order_date, o.status,
       b.title, oi.quantity, oi.unit_price,
       oi.quantity * oi.unit_price AS line_total
FROM   customer c
JOIN   orders o      ON o.customer_customer_id = c.customer_id
JOIN   order_item oi ON oi.orders_order_id     = o.order_id
JOIN   book b        ON b.isbn                 = oi.book_isbn
ORDER  BY o.order_id, b.title;

PROMPT ### Q02 | (a) Join of 4 tables | Show every book with each of its authors (in author order) and its publisher.
SELECT b.title,
       a.first_name || ' ' || a.last_name AS author_name,
       ba.author_order,
       p.publisher_name,
       b.price
FROM   book b
JOIN   book_author ba ON ba.book_isbn   = b.isbn
JOIN   author a       ON a.author_id    = ba.author_author_id
JOIN   publisher p    ON p.publisher_id = b.publisher_publisher_id
ORDER  BY b.title, ba.author_order;

PROMPT ### Q03 | (a) Join of 5 tables with outer joins | For every order show the customer, the delivery city, the payment status and the delivery status, including orders that have no payment or delivery yet.
SELECT o.order_id,
       c.first_name || ' ' || c.last_name AS customer_name,
       a.city,
       o.status,
       NVL(p.payment_status, 'NO PAYMENT')   AS payment_status,
       NVL(d.delivery_status, 'NO DELIVERY') AS delivery_status
FROM   orders o
JOIN   customer c      ON c.customer_id       = o.customer_customer_id
JOIN   address a       ON a.address_id        = o.address_address_id
LEFT   JOIN payment p  ON p.orders_order_id   = o.order_id
LEFT   JOIN delivery d ON d.orders_order_id   = o.order_id
ORDER  BY o.order_id;

-- ============================================================
-- (b) Joins with GROUP BY and aggregate functions
-- ============================================================

PROMPT ### Q04 | (b) GROUP BY with SUM, COUNT, AVG | Calculate total sales and the average order value for each month (cancelled orders excluded).
SELECT TO_CHAR(o.order_date, 'YYYY-MM')                     AS sales_month,
       COUNT(DISTINCT o.order_id)                          AS orders_placed,
       SUM(oi.quantity)                                    AS copies_sold,
       SUM(oi.quantity * oi.unit_price)                    AS total_sales,
       ROUND(SUM(oi.quantity * oi.unit_price)
             / COUNT(DISTINCT o.order_id), 2)              AS avg_order_value
FROM   orders o
JOIN   order_item oi ON oi.orders_order_id = o.order_id
WHERE  o.status <> 'CANCELLED'
GROUP  BY TO_CHAR(o.order_date, 'YYYY-MM')
ORDER  BY sales_month;

PROMPT ### Q05 | (b) GROUP BY over 4 tables | Calculate the copies sold and the sales revenue for each book category, highest revenue first (a book in two categories counts in both).
SELECT c.category_name,
       COUNT(DISTINCT oi.orders_order_id) AS orders_count,
       SUM(oi.quantity)                   AS copies_sold,
       SUM(oi.quantity * oi.unit_price)   AS revenue
FROM   category c
JOIN   book_category bc ON bc.category_category_id = c.category_id
JOIN   order_item oi    ON oi.book_isbn            = bc.book_isbn
JOIN   orders o         ON o.order_id              = oi.orders_order_id
WHERE  o.status <> 'CANCELLED'
GROUP  BY c.category_name
ORDER  BY revenue DESC;

PROMPT ### Q06 | (b) GROUP BY with HAVING | Find customers who have spent more than 8000 PKR in total, with their number of orders and their largest order.
SELECT c.customer_id,
       c.first_name || ' ' || c.last_name AS customer_name,
       COUNT(o.order_id)    AS orders_count,
       SUM(o.total_amount)  AS total_spent,
       MAX(o.total_amount)  AS largest_order
FROM   customer c
JOIN   orders o ON o.customer_customer_id = c.customer_id
WHERE  o.status <> 'CANCELLED'
GROUP  BY c.customer_id, c.first_name, c.last_name
HAVING SUM(o.total_amount) > 8000
ORDER  BY total_spent DESC;

PROMPT ### Q07 | (b) Outer join with GROUP BY, MIN, MAX, AVG | For each publisher show how many books it publishes and the cheapest, dearest and average price (publishers with no books included).
SELECT p.publisher_name,
       COUNT(b.isbn)          AS books,
       MIN(b.price)           AS min_price,
       MAX(b.price)           AS max_price,
       ROUND(AVG(b.price), 2) AS avg_price
FROM   publisher p
LEFT   JOIN book b ON b.publisher_publisher_id = p.publisher_id
GROUP  BY p.publisher_name
ORDER  BY books DESC, p.publisher_name;

-- ============================================================
-- (c) Subqueries
-- ============================================================

PROMPT ### Q08 | (c) Correlated subquery | Find books priced above the average price of their own category.
SELECT c.category_name, b.title, b.price,
       (SELECT ROUND(AVG(b2.price), 2)
        FROM   book b2
        JOIN   book_category bc2 ON bc2.book_isbn = b2.isbn
        WHERE  bc2.category_category_id = bc.category_category_id) AS category_avg
FROM   book b
JOIN   book_category bc ON bc.book_isbn   = b.isbn
JOIN   category c       ON c.category_id  = bc.category_category_id
WHERE  b.price > (SELECT AVG(b2.price)
                  FROM   book b2
                  JOIN   book_category bc2 ON bc2.book_isbn = b2.isbn
                  WHERE  bc2.category_category_id = bc.category_category_id)
ORDER  BY c.category_name, b.price DESC;

PROMPT ### Q09 | (c) Scalar subquery | Find orders whose total is greater than the average order total (cancelled orders excluded).
SELECT o.order_id, o.order_date,
       c.first_name || ' ' || c.last_name AS customer_name,
       o.total_amount
FROM   orders o
JOIN   customer c ON c.customer_id = o.customer_customer_id
WHERE  o.status <> 'CANCELLED'
AND    o.total_amount > (SELECT AVG(total_amount) FROM orders WHERE status <> 'CANCELLED')
ORDER  BY o.total_amount DESC;

PROMPT ### Q10 | (c) NOT EXISTS subquery | List registered customers who have never placed an order.
SELECT c.customer_id, c.first_name || ' ' || c.last_name AS customer_name,
       c.email, c.registration_date
FROM   customer c
WHERE  NOT EXISTS (SELECT 1 FROM orders o WHERE o.customer_customer_id = c.customer_id)
ORDER  BY c.customer_id;

PROMPT ### Q11 | (c) Subquery in HAVING | Find the best-selling book(s): the book(s) with the most copies sold.
SELECT b.isbn, b.title, SUM(oi.quantity) AS copies_sold
FROM   book b
JOIN   order_item oi ON oi.book_isbn = b.isbn
JOIN   orders o      ON o.order_id   = oi.orders_order_id
WHERE  o.status <> 'CANCELLED'
GROUP  BY b.isbn, b.title
HAVING SUM(oi.quantity) = (SELECT MAX(SUM(oi2.quantity))
                           FROM   order_item oi2
                           JOIN   orders o2 ON o2.order_id = oi2.orders_order_id
                           WHERE  o2.status <> 'CANCELLED'
                           GROUP  BY oi2.book_isbn);

-- ============================================================
-- (d) Set operators
-- ============================================================

PROMPT ### Q12 | (d) UNION | Combine the books written by two selected authors, Sara Ahmed and Omar Raza, into one list without duplicates.
SELECT b.isbn, b.title
FROM   book b
JOIN   book_author ba ON ba.book_isbn = b.isbn
JOIN   author a       ON a.author_id  = ba.author_author_id
WHERE  a.first_name = 'Sara' AND a.last_name = 'Ahmed'
UNION
SELECT b.isbn, b.title
FROM   book b
JOIN   book_author ba ON ba.book_isbn = b.isbn
JOIN   author a       ON a.author_id  = ba.author_author_id
WHERE  a.first_name = 'Omar' AND a.last_name = 'Raza'
ORDER  BY title;

PROMPT ### Q13 | (d) UNION ALL | The same two authors with UNION ALL: a co-written book appears once for each author, so the overlap is visible.
SELECT 'Sara Ahmed' AS source, b.isbn, b.title
FROM   book b
JOIN   book_author ba ON ba.book_isbn = b.isbn
JOIN   author a       ON a.author_id  = ba.author_author_id
WHERE  a.first_name = 'Sara' AND a.last_name = 'Ahmed'
UNION ALL
SELECT 'Omar Raza', b.isbn, b.title
FROM   book b
JOIN   book_author ba ON ba.book_isbn = b.isbn
JOIN   author a       ON a.author_id  = ba.author_author_id
WHERE  a.first_name = 'Omar' AND a.last_name = 'Raza'
ORDER  BY 3, 1;

PROMPT ### Q14 | (d) INTERSECT | Find customers who have bought both Fiction and Computer Science books.
SELECT c.customer_id, c.first_name || ' ' || c.last_name AS customer_name
FROM   customer c
JOIN   orders o         ON o.customer_customer_id  = c.customer_id
JOIN   order_item oi    ON oi.orders_order_id      = o.order_id
JOIN   book_category bc ON bc.book_isbn            = oi.book_isbn
JOIN   category cat     ON cat.category_id         = bc.category_category_id
WHERE  cat.category_name = 'Fiction' AND o.status <> 'CANCELLED'
INTERSECT
SELECT c.customer_id, c.first_name || ' ' || c.last_name
FROM   customer c
JOIN   orders o         ON o.customer_customer_id  = c.customer_id
JOIN   order_item oi    ON oi.orders_order_id      = o.order_id
JOIN   book_category bc ON bc.book_isbn            = oi.book_isbn
JOIN   category cat     ON cat.category_id         = bc.category_category_id
WHERE  cat.category_name = 'Computer Science' AND o.status <> 'CANCELLED'
ORDER  BY 1;

PROMPT ### Q15 | (d) MINUS | List the books in the catalogue that have never been ordered.
SELECT isbn, title FROM book
MINUS
SELECT b.isbn, b.title
FROM   book b
JOIN   order_item oi ON oi.book_isbn = b.isbn
ORDER  BY 2;

-- ============================================================
-- (e) Filtering, sorting and date ranges
-- ============================================================

PROMPT ### Q16 | (e) Date range and sorting | Show orders placed between 1 October and 30 November 2026, largest first.
SELECT o.order_id, o.order_date, o.status,
       c.first_name || ' ' || c.last_name AS customer_name,
       o.total_amount
FROM   orders o
JOIN   customer c ON c.customer_id = o.customer_customer_id
WHERE  o.order_date BETWEEN DATE '2026-10-01' AND DATE '2026-11-30'
ORDER  BY o.total_amount DESC;

PROMPT ### Q17 | (e) Filtering with IS NOT NULL and sorting | Show the books that are running low (fewer than 10 copies in stock), lowest stock first, so they can be re-ordered.
SELECT b.isbn, b.title, p.publisher_name, b.stock_quantity
FROM   book b
JOIN   publisher p ON p.publisher_id = b.publisher_publisher_id
WHERE  b.stock_quantity IS NOT NULL
AND    b.stock_quantity < 10
ORDER  BY b.stock_quantity, b.title;

PROMPT ### Q18 | (e) Date arithmetic with CASE | For delivered orders, show how many days the delivery took and flag deliveries slower than 5 days.
SELECT d.orders_order_id AS order_id, d.courier_name,
       d.shipped_date, d.delivered_date,
       d.delivered_date - d.shipped_date AS days_taken,
       CASE WHEN d.delivered_date - d.shipped_date > 5 THEN 'LATE' ELSE 'ON TIME' END AS delivery_rating
FROM   delivery d
WHERE  d.delivery_status = 'DELIVERED'
ORDER  BY days_taken DESC, order_id;

PROMPT ### Q19 | (e) Filtering on several conditions | List orders that are not yet paid (payment pending or missing) and not cancelled, oldest first, so staff can follow them up.
SELECT o.order_id, o.order_date, o.status,
       c.first_name || ' ' || c.last_name AS customer_name, c.email,
       o.total_amount, NVL(p.payment_status, 'NO PAYMENT') AS payment_status
FROM   orders o
JOIN   customer c     ON c.customer_id     = o.customer_customer_id
LEFT   JOIN payment p ON p.orders_order_id = o.order_id
WHERE  o.status <> 'CANCELLED'
AND    (p.payment_status IS NULL OR p.payment_status = 'PENDING')
ORDER  BY o.order_date;
