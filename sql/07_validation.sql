-- ============================================================
-- Online Bookstore and Order Processing System
-- 07_validation.sql : checks for rules that are validated rather than declared (Parts V and IX)
-- Every check counts the rows that BREAK a rule, so each result must be 0.
-- ============================================================
SET PAGESIZE 100 LINESIZE 160 FEEDBACK OFF
COLUMN rule_checked FORMAT A78

SELECT 'V1 Every employee has at least one role (total specialization)' AS rule_checked,
       COUNT(*) AS violations
FROM   employee e
WHERE  NOT EXISTS (SELECT 1 FROM manager        m WHERE m.employee_id = e.employee_id)
AND    NOT EXISTS (SELECT 1 FROM warehousestaff w WHERE w.employee_id = e.employee_id)
AND    NOT EXISTS (SELECT 1 FROM supportagent   s WHERE s.employee_id = e.employee_id)
UNION ALL
SELECT 'V2 No book is both an EBook and a PrintedBook (disjoint)',
       COUNT(*)
FROM   ebook e JOIN printedbook p ON p.isbn = e.isbn
UNION ALL
SELECT 'V3 Every book has at least one author',
       COUNT(*)
FROM   book b
WHERE  NOT EXISTS (SELECT 1 FROM book_author ba WHERE ba.book_isbn = b.isbn)
UNION ALL
SELECT 'V4 Every non-pending order has at least one order item',
       COUNT(*)
FROM   orders o
WHERE  o.status <> 'PENDING'
AND    NOT EXISTS (SELECT 1 FROM order_item oi WHERE oi.orders_order_id = o.order_id)
UNION ALL
SELECT 'V5 orders.total_amount equals SUM(quantity * unit_price)',
       COUNT(*)
FROM   orders o
WHERE  o.total_amount <> (SELECT NVL(SUM(oi.quantity * oi.unit_price), 0)
                          FROM   order_item oi WHERE oi.orders_order_id = o.order_id)
UNION ALL
SELECT 'V6 Every order is delivered to an address of its own customer',
       COUNT(*)
FROM   orders o JOIN address a ON a.address_id = o.address_address_id
WHERE  a.customer_customer_id IS NULL OR a.customer_customer_id <> o.customer_customer_id
UNION ALL
SELECT 'V7 Every address has exactly one owner (union U)',
       COUNT(*)
FROM   address
WHERE  NOT ((customer_customer_id IS NOT NULL AND publisher_publisher_id IS NULL)
         OR (customer_customer_id IS NULL     AND publisher_publisher_id IS NOT NULL))
UNION ALL
SELECT 'V8 Every payment amount equals its order total',
       COUNT(*)
FROM   payment p JOIN orders o ON o.order_id = p.orders_order_id
WHERE  p.amount <> o.total_amount;
