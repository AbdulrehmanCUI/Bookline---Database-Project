-- ============================================================
-- Online Bookstore and Order Processing System
-- 01_tables.sql : DDL for all 20 tables (Part V + account authentication)
-- Run as user BOOKSTORE. Combines the Member 3 and Member 4 scripts
-- into one script, in foreign-key order.
-- ============================================================

-- Drop old objects so the script can be re-run (errors ignored if a table does not exist)
BEGIN
    FOR t IN (SELECT table_name FROM user_tables WHERE table_name IN (
        'DELIVERY','PAYMENT','ORDER_ITEM','ORDERS','BOOK_CATEGORY','BOOK_AUTHOR',
        'PRINTEDBOOK','EBOOK','SUPPORTAGENT','WAREHOUSESTAFF','MANAGER',
        'BOOK','CUSTOMERPHONE','ADDRESS','AUTHOR','CATEGORY','PUBLISHER',
        'EMPLOYEE','CUSTOMER_AUTH','CUSTOMER'))
    LOOP
        EXECUTE IMMEDIATE 'DROP TABLE ' || t.table_name || ' CASCADE CONSTRAINTS PURGE';
    END LOOP;
END;
/

-- ---------- Level 1: tables with no foreign keys ----------

CREATE TABLE customer (
    customer_id       NUMBER(10)    NOT NULL,
    first_name        VARCHAR2(50)  NOT NULL,
    last_name         VARCHAR2(50)  NOT NULL,
    email             VARCHAR2(100) NOT NULL,
    phone             VARCHAR2(20),
    registration_date DATE DEFAULT SYSDATE NOT NULL,
    CONSTRAINT customer_pk       PRIMARY KEY (customer_id),
    CONSTRAINT customer_email_un UNIQUE (email),
    CONSTRAINT customer_email_ck CHECK (email LIKE '%_@_%._%')
);

-- Backend authentication data is separated from the customer's profile.
CREATE TABLE customer_auth (
    customer_id  NUMBER(10)   NOT NULL,
    password_hash VARCHAR2(128) NOT NULL,
    created_at   DATE DEFAULT SYSDATE NOT NULL,
    CONSTRAINT customer_auth_pk PRIMARY KEY (customer_id),
    CONSTRAINT customer_auth_customer_fk FOREIGN KEY (customer_id)
        REFERENCES customer (customer_id) ON DELETE CASCADE
);

CREATE TABLE employee (
    employee_id NUMBER(10)   NOT NULL,
    first_name  VARCHAR2(50) NOT NULL,
    last_name   VARCHAR2(50) NOT NULL,
    salary      NUMBER(10,2),
    CONSTRAINT employee_pk        PRIMARY KEY (employee_id),
    CONSTRAINT employee_salary_ck CHECK (salary > 0)
);

CREATE TABLE publisher (
    publisher_id   NUMBER(10)    NOT NULL,
    publisher_name VARCHAR2(100) NOT NULL,
    email          VARCHAR2(100),
    phone          VARCHAR2(20),
    country        VARCHAR2(60),
    CONSTRAINT publisher_pk      PRIMARY KEY (publisher_id),
    CONSTRAINT publisher_name_un UNIQUE (publisher_name)
);

CREATE TABLE category (
    category_id   NUMBER(10)   NOT NULL,
    category_name VARCHAR2(60) NOT NULL,
    description   VARCHAR2(250),
    CONSTRAINT category_pk      PRIMARY KEY (category_id),
    CONSTRAINT category_name_un UNIQUE (category_name)
);

CREATE TABLE author (
    author_id  NUMBER(10)   NOT NULL,
    first_name VARCHAR2(50) NOT NULL,
    last_name  VARCHAR2(50) NOT NULL,
    country    VARCHAR2(60),
    CONSTRAINT author_pk PRIMARY KEY (author_id)
);

-- ---------- Level 2 ----------

-- Category/union (U): the owner of an address is EITHER a customer OR a publisher
CREATE TABLE address (
    address_id             NUMBER(10)    NOT NULL,
    customer_customer_id   NUMBER(10),
    publisher_publisher_id NUMBER(10),
    street_address         VARCHAR2(150) NOT NULL,
    city                   VARCHAR2(60)  NOT NULL,
    state_province         VARCHAR2(60),
    postal_code            VARCHAR2(15),
    country                VARCHAR2(60)  NOT NULL,
    address_type           VARCHAR2(15),
    CONSTRAINT address_pk PRIMARY KEY (address_id),
    CONSTRAINT address_customer_fk
        FOREIGN KEY (customer_customer_id) REFERENCES customer (customer_id),
    CONSTRAINT address_publisher_fk
        FOREIGN KEY (publisher_publisher_id) REFERENCES publisher (publisher_id),
    CONSTRAINT address_type_ck
        CHECK (address_type IN ('HOME', 'OFFICE', 'OTHER')),
    CONSTRAINT address_owner_ck CHECK (
        (customer_customer_id IS NOT NULL AND publisher_publisher_id IS NULL)
     OR (customer_customer_id IS NULL     AND publisher_publisher_id IS NOT NULL))
);

-- Multivalued attribute: extra phone numbers of a customer, one row per number
CREATE TABLE customerphone (
    phone_number         VARCHAR2(20) NOT NULL,
    phone_type           VARCHAR2(13),
    customer_customer_id NUMBER(10)   NOT NULL,
    CONSTRAINT customerphone_pk PRIMARY KEY (phone_number),
    CONSTRAINT customerphone_customer_fk
        FOREIGN KEY (customer_customer_id) REFERENCES customer (customer_id),
    CONSTRAINT customerphone_type_ck
        CHECK (phone_type IN ('MOBILE', 'HOME', 'WORK'))
);

CREATE TABLE book (
    isbn                   VARCHAR2(13)  NOT NULL,
    title                  VARCHAR2(200) NOT NULL,
    edition                VARCHAR2(30),
    price                  NUMBER(8,2)   NOT NULL,
    publication_date       DATE          NOT NULL,
    stock_quantity         NUMBER(6) DEFAULT 0,
    publisher_publisher_id NUMBER(10)    NOT NULL,
    CONSTRAINT book_pk PRIMARY KEY (isbn),
    CONSTRAINT book_publisher_fk
        FOREIGN KEY (publisher_publisher_id) REFERENCES publisher (publisher_id),
    CONSTRAINT book_isbn_ck  CHECK (LENGTH(isbn) IN (10, 13)),
    CONSTRAINT book_price_ck CHECK (price > 0),
    CONSTRAINT book_stock_ck CHECK (stock_quantity >= 0)
);

-- Employee specialization: total, overlapping (o)
CREATE TABLE manager (
    employee_id NUMBER(10) NOT NULL,
    department  VARCHAR2(50) NOT NULL,
    CONSTRAINT manager_pk PRIMARY KEY (employee_id),
    CONSTRAINT manager_employee_fk
        FOREIGN KEY (employee_id) REFERENCES employee (employee_id) ON DELETE CASCADE
);

CREATE TABLE warehousestaff (
    employee_id NUMBER(10) NOT NULL,
    shift       VARCHAR2(20) NOT NULL,
    CONSTRAINT warehousestaff_pk PRIMARY KEY (employee_id),
    CONSTRAINT warehousestaff_employee_fk
        FOREIGN KEY (employee_id) REFERENCES employee (employee_id) ON DELETE CASCADE,
    CONSTRAINT warehousestaff_shift_ck CHECK (shift IN ('MORNING', 'EVENING', 'NIGHT'))
);

CREATE TABLE supportagent (
    employee_id NUMBER(10) NOT NULL,
    language    VARCHAR2(30) NOT NULL,
    CONSTRAINT supportagent_pk PRIMARY KEY (employee_id),
    CONSTRAINT supportagent_employee_fk
        FOREIGN KEY (employee_id) REFERENCES employee (employee_id) ON DELETE CASCADE
);

-- ---------- Level 3 ----------

-- Book specialization: partial, disjoint (d) - disjointness enforced by triggers
CREATE TABLE ebook (
    isbn         VARCHAR2(13) NOT NULL,
    file_size_mb NUMBER(8,2),
    file_format  VARCHAR2(13),
    CONSTRAINT ebook_pk PRIMARY KEY (isbn),
    CONSTRAINT ebook_book_fk
        FOREIGN KEY (isbn) REFERENCES book (isbn) ON DELETE CASCADE,
    CONSTRAINT ebook_size_ck   CHECK (file_size_mb > 0),
    CONSTRAINT ebook_format_ck CHECK (file_format IN ('PDF', 'EPUB', 'MOBI'))
);

CREATE TABLE printedbook (
    isbn         VARCHAR2(13) NOT NULL,
    weight_grams NUMBER(6),
    page_count   NUMBER(6),
    CONSTRAINT printedbook_pk PRIMARY KEY (isbn),
    CONSTRAINT printedbook_book_fk
        FOREIGN KEY (isbn) REFERENCES book (isbn) ON DELETE CASCADE,
    CONSTRAINT printedbook_weight_ck CHECK (weight_grams > 0),
    CONSTRAINT printedbook_pages_ck  CHECK (page_count > 0)
);

-- M:N BOOK - AUTHOR
CREATE TABLE book_author (
    book_isbn        VARCHAR2(13) NOT NULL,
    author_author_id NUMBER(10)   NOT NULL,
    author_order     NUMBER(2),
    CONSTRAINT book_author_pk PRIMARY KEY (book_isbn, author_author_id),
    CONSTRAINT book_author_book_fk
        FOREIGN KEY (book_isbn) REFERENCES book (isbn),
    CONSTRAINT book_author_author_fk
        FOREIGN KEY (author_author_id) REFERENCES author (author_id),
    CONSTRAINT book_author_order_ck CHECK (author_order >= 1)
);

-- M:N BOOK - CATEGORY
CREATE TABLE book_category (
    book_isbn            VARCHAR2(13) NOT NULL,
    category_category_id NUMBER(10)   NOT NULL,
    CONSTRAINT book_category_pk PRIMARY KEY (book_isbn, category_category_id),
    CONSTRAINT book_category_book_fk
        FOREIGN KEY (book_isbn) REFERENCES book (isbn),
    CONSTRAINT book_category_category_fk
        FOREIGN KEY (category_category_id) REFERENCES category (category_id)
);

CREATE TABLE orders (
    order_id             NUMBER(10)   NOT NULL,
    order_date           DATE DEFAULT SYSDATE NOT NULL,
    status               VARCHAR2(15) DEFAULT 'PENDING' NOT NULL,
    total_amount         NUMBER(10,2) DEFAULT 0 NOT NULL,
    customer_customer_id NUMBER(10)   NOT NULL,
    address_address_id   NUMBER(10)   NOT NULL,
    CONSTRAINT orders_pk PRIMARY KEY (order_id),
    CONSTRAINT orders_customer_fk
        FOREIGN KEY (customer_customer_id) REFERENCES customer (customer_id),
    CONSTRAINT orders_address_fk
        FOREIGN KEY (address_address_id) REFERENCES address (address_id),
    CONSTRAINT orders_status_ck
        CHECK (status IN ('PENDING', 'CONFIRMED', 'SHIPPED', 'DELIVERED', 'CANCELLED')),
    CONSTRAINT orders_total_ck CHECK (total_amount >= 0)
);

-- ---------- Level 4 ----------

-- M:N ORDERS - BOOK, with quantity and purchase-time price
CREATE TABLE order_item (
    orders_order_id NUMBER(10)   NOT NULL,
    book_isbn       VARCHAR2(13) NOT NULL,
    quantity        NUMBER(4)    NOT NULL,
    unit_price      NUMBER(8,2)  NOT NULL,
    CONSTRAINT order_item_pk PRIMARY KEY (orders_order_id, book_isbn),
    CONSTRAINT order_item_orders_fk
        FOREIGN KEY (orders_order_id) REFERENCES orders (order_id) ON DELETE CASCADE,
    CONSTRAINT order_item_book_fk
        FOREIGN KEY (book_isbn) REFERENCES book (isbn),
    CONSTRAINT order_item_quantity_ck CHECK (quantity > 0),
    CONSTRAINT order_item_price_ck    CHECK (unit_price > 0)
);

-- 1:1 ORDERS - PAYMENT (UNIQUE foreign key)
CREATE TABLE payment (
    payment_id      NUMBER(10)   NOT NULL,
    orders_order_id NUMBER(10)   NOT NULL,
    payment_method  VARCHAR2(20) NOT NULL,
    payment_status  VARCHAR2(15) NOT NULL,
    payment_date    DATE,
    amount          NUMBER(10,2) NOT NULL,
    CONSTRAINT payment_pk PRIMARY KEY (payment_id),
    CONSTRAINT payment_orders_fk
        FOREIGN KEY (orders_order_id) REFERENCES orders (order_id) ON DELETE CASCADE,
    CONSTRAINT payment_order_un UNIQUE (orders_order_id),
    CONSTRAINT payment_method_ck
        CHECK (payment_method IN ('CARD', 'CASH_ON_DELIVERY', 'BANK_TRANSFER', 'WALLET')),
    CONSTRAINT payment_status_ck
        CHECK (payment_status IN ('PENDING', 'PAID', 'FAILED', 'REFUNDED')),
    CONSTRAINT payment_amount_ck CHECK (amount > 0),
    CONSTRAINT payment_paid_date_ck
        CHECK (payment_status <> 'PAID' OR payment_date IS NOT NULL)
);

-- 1:1 ORDERS - DELIVERY (UNIQUE foreign key)
CREATE TABLE delivery (
    delivery_id     NUMBER(10)   NOT NULL,
    orders_order_id NUMBER(10)   NOT NULL,
    courier_name    VARCHAR2(60),
    tracking_number VARCHAR2(40),
    delivery_status VARCHAR2(15) NOT NULL,
    shipped_date    DATE,
    delivered_date  DATE,
    CONSTRAINT delivery_pk PRIMARY KEY (delivery_id),
    CONSTRAINT delivery_orders_fk
        FOREIGN KEY (orders_order_id) REFERENCES orders (order_id) ON DELETE CASCADE,
    CONSTRAINT delivery_order_un    UNIQUE (orders_order_id),
    CONSTRAINT delivery_tracking_un UNIQUE (tracking_number),
    CONSTRAINT delivery_status_ck
        CHECK (delivery_status IN ('PREPARING', 'SHIPPED', 'IN_TRANSIT', 'DELIVERED', 'RETURNED')),
    CONSTRAINT delivery_dates_ck
        CHECK (delivered_date IS NULL OR shipped_date IS NULL OR delivered_date >= shipped_date),
    CONSTRAINT delivery_delivered_ck
        CHECK (delivery_status <> 'DELIVERED' OR delivered_date IS NOT NULL)
);

SELECT table_name FROM user_tables ORDER BY table_name;
