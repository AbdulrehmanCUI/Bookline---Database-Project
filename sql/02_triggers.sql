-- ============================================================
-- Online Bookstore and Order Processing System
-- 02_triggers.sql : rules that a simple declarative constraint cannot enforce (Part V)
-- Run as user BOOKSTORE after 01_tables.sql.
-- ============================================================
-- Error numbers used by the triggers
--   -20001 / -20002  a book cannot be both an EBook and a PrintedBook (disjoint)
--   -20003           an order's delivery address must belong to the order's customer
--   -20004           not enough stock for an order item
-- ============================================================

-- ------------------------------------------------------------
-- 1. Disjoint specialization of BOOK (from Member 3's script)
--    A CHECK constraint cannot look at another table, so a trigger on each
--    subclass table refuses an ISBN that is already in the other subclass.
-- ------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_ebook_disjoint
BEFORE INSERT OR UPDATE OF isbn ON ebook
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM printedbook WHERE isbn = :NEW.isbn;
    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20001,
            'ISBN ' || :NEW.isbn || ' is already a PrintedBook; a book cannot be both (disjoint).');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_printedbook_disjoint
BEFORE INSERT OR UPDATE OF isbn ON printedbook
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM ebook WHERE isbn = :NEW.isbn;
    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20002,
            'ISBN ' || :NEW.isbn || ' is already an EBook; a book cannot be both (disjoint).');
    END IF;
END;
/

-- ------------------------------------------------------------
-- 2. Business rule 10: an order is delivered to an address that belongs
--    to the same customer who placed the order (not to another customer
--    and not to a publisher).
-- ------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_orders_address_owner
BEFORE INSERT OR UPDATE OF customer_customer_id, address_address_id ON orders
FOR EACH ROW
DECLARE
    v_owner address.customer_customer_id%TYPE;
BEGIN
    SELECT customer_customer_id INTO v_owner
    FROM   address
    WHERE  address_id = :NEW.address_address_id;

    IF v_owner IS NULL OR v_owner <> :NEW.customer_customer_id THEN
        RAISE_APPLICATION_ERROR(-20003,
            'Address ' || :NEW.address_address_id ||
            ' does not belong to customer ' || :NEW.customer_customer_id || '.');
    END IF;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        NULL;   -- a missing address is reported by the foreign key ORDERS_ADDRESS_FK
END;
/

-- ------------------------------------------------------------
-- 3. Order items: copy the purchase-time price and manage stock
--    * If unit_price is not given, the current book price is copied in
--      (business rule 14: later price changes do not alter past orders).
--    * Printed / physical books lose stock when sold and get it back when an
--      item is removed. A NULL stock_quantity means a digital book with
--      unlimited copies, so it is not tracked.
-- ------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_order_item_stock
BEFORE INSERT OR UPDATE OF quantity OR DELETE ON order_item
FOR EACH ROW
DECLARE
    v_stock book.stock_quantity%TYPE;
    v_price book.price%TYPE;
    v_need  NUMBER;
BEGIN
    IF INSERTING OR UPDATING THEN
        SELECT stock_quantity, price INTO v_stock, v_price
        FROM   book
        WHERE  isbn = :NEW.book_isbn;

        IF INSERTING AND :NEW.unit_price IS NULL THEN
            :NEW.unit_price := v_price;
        END IF;

        v_need := :NEW.quantity - CASE WHEN UPDATING THEN :OLD.quantity ELSE 0 END;

        IF v_stock IS NOT NULL THEN
            IF v_need > v_stock THEN
                RAISE_APPLICATION_ERROR(-20004,
                    'Not enough stock for ISBN ' || :NEW.book_isbn ||
                    ': requested ' || v_need || ', available ' || v_stock || '.');
            END IF;
            UPDATE book SET stock_quantity = stock_quantity - v_need
            WHERE  isbn = :NEW.book_isbn;
        END IF;
    ELSE  -- DELETING: put the copies back on the shelf
        UPDATE book SET stock_quantity = stock_quantity + :OLD.quantity
        WHERE  isbn = :OLD.book_isbn
        AND    stock_quantity IS NOT NULL;
    END IF;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        NULL;   -- a missing book is reported by the foreign key ORDER_ITEM_BOOK_FK
END;
/

-- ------------------------------------------------------------
-- 4. Derived attribute: orders.total_amount = SUM(quantity * unit_price)
--    The trigger keeps the stored total equal to its items after every
--    INSERT, UPDATE or DELETE on order_item.
--    When a whole order is deleted, its items are removed by ON DELETE CASCADE
--    while ORDERS itself is changing (ORA-04091, mutating table). The order is
--    disappearing anyway, so that one case is safely skipped.
-- ------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_order_item_total
AFTER INSERT OR UPDATE OR DELETE ON order_item
FOR EACH ROW
DECLARE
    e_mutating EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_mutating, -4091);
BEGIN
    IF INSERTING OR UPDATING THEN
        UPDATE orders
        SET    total_amount = total_amount + (:NEW.quantity * :NEW.unit_price)
        WHERE  order_id = :NEW.orders_order_id;
    END IF;
    IF UPDATING OR DELETING THEN
        UPDATE orders
        SET    total_amount = total_amount - (:OLD.quantity * :OLD.unit_price)
        WHERE  order_id = :OLD.orders_order_id;
    END IF;
EXCEPTION
    WHEN e_mutating THEN
        NULL;   -- the parent order is being deleted (cascade); nothing to maintain
END;
/

SELECT trigger_name, table_name, status FROM user_triggers ORDER BY table_name, trigger_name;
