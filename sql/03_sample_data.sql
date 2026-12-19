-- ============================================================
-- Online Bookstore and Order Processing System
-- 03_sample_data.sql : sample records for every table (Part VI)
-- Run as user BOOKSTORE after 01_tables.sql and 02_triggers.sql.
-- All people, companies, phone numbers and e-mails are invented.
-- Prices are in Pakistani rupees (PKR).
-- ============================================================
SET DEFINE OFF

-- ---------- PUBLISHER (5) ----------
-- Crescent Academic has no books yet: PUBLISHER takes part in "publishes" partially.
INSERT INTO publisher VALUES (1, 'Indus Publishing House', 'info@induspub.example',   '051-1110001', 'Pakistan');
INSERT INTO publisher VALUES (2, 'Margalla Press',         'contact@margalla.example', '051-1110002', 'Pakistan');
INSERT INTO publisher VALUES (3, 'Harbor Light Press',     'hello@harborlight.example','020-1110003', 'United Kingdom');
INSERT INTO publisher VALUES (4, 'Blue Pine Media',        'books@bluepine.example',   '212-1110004', 'United States');
INSERT INTO publisher VALUES (5, 'Crescent Academic',      'office@crescent.example',  '042-1110005', 'Pakistan');

-- ---------- CATEGORY (6) ----------
INSERT INTO category VALUES (1, 'Fiction',          'Novels and short stories');
INSERT INTO category VALUES (2, 'Computer Science', 'Programming, databases and computing');
INSERT INTO category VALUES (3, 'History',          'World and regional history');
INSERT INTO category VALUES (4, 'Science',          'Physics, chemistry and general science');
INSERT INTO category VALUES (5, 'Children',         'Books for young readers');
INSERT INTO category VALUES (6, 'Business',         'Management and entrepreneurship');

-- ---------- AUTHOR (8) ----------
-- Kamran Javed has written no book in the catalogue yet (partial participation of AUTHOR).
INSERT INTO author VALUES (1, 'Sara',   'Ahmed',     'Pakistan');
INSERT INTO author VALUES (2, 'Omar',   'Raza',      'Pakistan');
INSERT INTO author VALUES (3, 'Hina',   'Qureshi',   'Pakistan');
INSERT INTO author VALUES (4, 'Daniel', 'Brooks',    'United Kingdom');
INSERT INTO author VALUES (5, 'Emily',  'Carter',    'United States');
INSERT INTO author VALUES (6, 'Bilal',  'Siddiqui',  'Pakistan');
INSERT INTO author VALUES (7, 'Laura',  'Bennett',   'United Kingdom');
INSERT INTO author VALUES (8, 'Kamran', 'Javed',     'Pakistan');

-- ---------- CUSTOMER (8) ----------
-- Bilal Hussain (8) has registered but has not ordered yet.
INSERT INTO customer VALUES (1, 'Ayesha', 'Khan',    'ayesha.khan@example.com',   '0300-1000001', DATE '2026-01-10');
INSERT INTO customer VALUES (2, 'Ali',    'Ahmed',   'ali.ahmed@example.com',     '0301-1000002', DATE '2026-02-14');
INSERT INTO customer VALUES (3, 'Sara',   'Malik',   'sara.malik@example.com',    '0302-1000003', DATE '2026-03-05');
INSERT INTO customer VALUES (4, 'Usman',  'Tariq',   'usman.tariq@example.com',   '0303-1000004', DATE '2026-04-22');
INSERT INTO customer VALUES (5, 'Fatima', 'Noor',    'fatima.noor@example.com',   NULL,           DATE '2026-05-30');
INSERT INTO customer VALUES (6, 'Hamza',  'Iqbal',   'hamza.iqbal@example.com',   '0305-1000006', DATE '2026-06-18');
INSERT INTO customer VALUES (7, 'Zainab', 'Raza',    'zainab.raza@example.com',   '0306-1000007', DATE '2026-08-01');
INSERT INTO customer VALUES (8, 'Bilal',  'Hussain', 'bilal.hussain@example.com', '0307-1000008', DATE '2026-11-25');

-- ---------- CUSTOMERPHONE (8): multivalued attribute ----------
INSERT INTO customerphone VALUES ('0311-2000001', 'MOBILE', 1);
INSERT INTO customerphone VALUES ('051-2000001',  'HOME',   1);
INSERT INTO customerphone VALUES ('051-2000011',  'WORK',   1);
INSERT INTO customerphone VALUES ('0312-2000002', 'MOBILE', 2);
INSERT INTO customerphone VALUES ('042-2000003',  'HOME',   3);
INSERT INTO customerphone VALUES ('0314-2000005', 'MOBILE', 5);
INSERT INTO customerphone VALUES ('021-2000006',  'WORK',   6);
INSERT INTO customerphone VALUES ('0316-2000007', 'MOBILE', 7);

-- ---------- ADDRESS (13): category / union - owner is a customer OR a publisher ----------
INSERT INTO address VALUES (1,  1, NULL, 'House 12, Street 4, F-7/2',        'Islamabad',  'ICT',     '44000', 'Pakistan', 'HOME');
INSERT INTO address VALUES (2,  1, NULL, 'Office 5, Blue Area',              'Islamabad',  'ICT',     '44000', 'Pakistan', 'OFFICE');
INSERT INTO address VALUES (3,  2, NULL, '22-B Gulberg III',                 'Lahore',     'Punjab',  '54000', 'Pakistan', 'HOME');
INSERT INTO address VALUES (4,  3, NULL, 'Flat 8, Clifton Block 5',          'Karachi',    'Sindh',   '75600', 'Pakistan', 'HOME');
INSERT INTO address VALUES (5,  3, NULL, 'Hostel 2, University Road',        'Karachi',    'Sindh',   '75270', 'Pakistan', 'OTHER');
INSERT INTO address VALUES (6,  4, NULL, 'House 40, Satellite Town',         'Rawalpindi', 'Punjab',  '46000', 'Pakistan', 'HOME');
INSERT INTO address VALUES (7,  5, NULL, 'House 9, Hayatabad Phase 3',       'Peshawar',   'KPK',     '25000', 'Pakistan', 'HOME');
INSERT INTO address VALUES (8,  6, NULL, 'Plot 17, Shah Rukn-e-Alam Colony', 'Multan',     'Punjab',  '60000', 'Pakistan', 'HOME');
INSERT INTO address VALUES (9,  7, NULL, 'House 3, Model Town',              'Lahore',     'Punjab',  '54700', 'Pakistan', 'HOME');
INSERT INTO address VALUES (10, 8, NULL, 'House 55, G-11/3',                 'Islamabad',  'ICT',     '44000', 'Pakistan', 'HOME');
INSERT INTO address VALUES (11, NULL, 1, 'Plaza 2, I-8 Markaz',              'Islamabad',  'ICT',     '44000', 'Pakistan', 'OFFICE');
INSERT INTO address VALUES (12, NULL, 3, '14 Harbour Street',                'London',     NULL,      'E1 6AN','United Kingdom', 'OFFICE');
INSERT INTO address VALUES (13, NULL, 4, '200 Pine Avenue',                  'New York',   'NY',      '10001', 'United States',  'OFFICE');

-- ---------- BOOK (30) ----------
-- stock_quantity is NULL for e-books (digital copies are not counted).
-- isbn, title, edition, price, publication_date, stock_quantity, publisher
INSERT INTO book VALUES ('9789690000011', 'Database Systems Made Simple', '2nd', 2400, DATE '2024-03-10', 30,   1);
INSERT INTO book VALUES ('9789690000028', 'SQL for Beginners',            '1st', 1500, DATE '2025-01-15', NULL, 1);
INSERT INTO book VALUES ('9789690000035', 'Advanced Oracle PL/SQL',       '1st', 3200, DATE '2025-06-01', 15,   2);
INSERT INTO book VALUES ('9789690000042', 'The River of Stars',           '1st', 1200, DATE '2023-09-20', 25,   3);
INSERT INTO book VALUES ('9789690000059', 'Whispers of the Valley',       '1st',  950, DATE '2024-11-05', 20,   2);
INSERT INTO book VALUES ('9789690000066', 'Empires of the Silk Road',     '2nd', 2800, DATE '2022-05-12', 10,   3);
INSERT INTO book VALUES ('9789690000073', 'A Short History of the Indus', '1st', 1800, DATE '2024-02-01', NULL, 1);
INSERT INTO book VALUES ('9789690000080', 'Physics Around Us',            '3rd', 2100, DATE '2023-08-15', 18,   4);
INSERT INTO book VALUES ('9789690000097', 'Little Explorers',             '1st',  650, DATE '2025-03-03', NULL, 4);
INSERT INTO book VALUES ('9789690000103', 'Startup Basics',               '1st', 1700, DATE '2025-07-19', NULL, 4);
INSERT INTO book VALUES ('9789690000110', 'Midnight Train to Lahore',     '1st', 1100, DATE '2025-10-01', 12,   2);
INSERT INTO book VALUES ('9789690000127', 'Data Science with Python',     '1st', 2900, DATE '2026-01-20', 8,    2);
INSERT INTO book VALUES ('9789690000134', 'The Atlas of Algorithms',      '2nd', 2600, DATE '2024-08-11', 14,   2);
INSERT INTO book VALUES ('9789690000141', 'Fundamentals of Web Design',    '1st', 2200, DATE '2025-02-22', NULL, 4);
INSERT INTO book VALUES ('9789690000158', 'The Last Monsoon',              '1st', 1300, DATE '2024-06-18', 22,   3);
INSERT INTO book VALUES ('9789690000165', 'Principles of Management',      '3rd', 2300, DATE '2023-04-10', NULL, 4);
INSERT INTO book VALUES ('9789690000172', 'Stars Beyond Earth',            '1st', 1900, DATE '2025-05-09', 16,   4);
INSERT INTO book VALUES ('9789690000189', 'The Lahore Chronicle',           '1st', 1750, DATE '2022-10-01', 11,   1);
INSERT INTO book VALUES ('9789690000196', 'Python in Practice',             '2nd', 2700, DATE '2026-02-14', NULL, 2);
INSERT INTO book VALUES ('9789690000202', 'Young Inventors Lab',            '1st', 850,  DATE '2024-09-03', NULL, 4);
INSERT INTO book VALUES ('9789690000219', 'Roads Through History',          '1st', 1600, DATE '2023-11-12', 19,   3);
INSERT INTO book VALUES ('9789690000226', 'The Entrepreneur''s Path',       '1st', 1950, DATE '2025-08-22', 13,   5);
INSERT INTO book VALUES ('9789690000233', 'Ocean of Numbers',               '1st', 1450, DATE '2024-01-25', NULL, 4);
INSERT INTO book VALUES ('9789690000240', 'Tales from the North',           '1st', 1050, DATE '2025-01-05', 24,   2);
INSERT INTO book VALUES ('9789690000257', 'Secure Systems',                 '1st', 3100, DATE '2026-03-18', 9,    2);
INSERT INTO book VALUES ('9789690000264', 'The Little Astronomer',          '1st', 750,  DATE '2025-04-12', NULL, 4);
INSERT INTO book VALUES ('9789690000271', 'Market Minds',                   '2nd', 2100, DATE '2024-12-01', NULL, 5);
INSERT INTO book VALUES ('9789690000288', 'Voices of the Indus',             '1st', 1550, DATE '2023-07-07', 17,   1);
INSERT INTO book VALUES ('9789690000295', 'Computing for Everyone',          '1st', 1800, DATE '2025-09-14', NULL, 1);
INSERT INTO book VALUES ('9789690000301', 'The Hidden Garden',               '1st', 1150, DATE '2024-11-19', 21,   3);

-- ---------- PRINTEDBOOK (16) and EBOOK (12): partial, disjoint ----------
-- 9789690000110 and 9789690000127 are in neither subclass (format not yet decided).
INSERT INTO printedbook VALUES ('9789690000011', 820, 540);
INSERT INTO printedbook VALUES ('9789690000035', 950, 610);
INSERT INTO printedbook VALUES ('9789690000042', 400, 320);
INSERT INTO printedbook VALUES ('9789690000059', 350, 280);
INSERT INTO printedbook VALUES ('9789690000066', 700, 460);
INSERT INTO printedbook VALUES ('9789690000080', 600, 380);
INSERT INTO printedbook VALUES ('9789690000134', 720, 430);
INSERT INTO printedbook VALUES ('9789690000158', 410, 300);
INSERT INTO printedbook VALUES ('9789690000172', 520, 350);
INSERT INTO printedbook VALUES ('9789690000189', 680, 410);
INSERT INTO printedbook VALUES ('9789690000219', 460, 330);
INSERT INTO printedbook VALUES ('9789690000226', 500, 360);
INSERT INTO printedbook VALUES ('9789690000240', 390, 290);
INSERT INTO printedbook VALUES ('9789690000257', 800, 570);
INSERT INTO printedbook VALUES ('9789690000288', 440, 315);
INSERT INTO printedbook VALUES ('9789690000301', 360, 270);

INSERT INTO ebook VALUES ('9789690000028', 4.50, 'PDF');
INSERT INTO ebook VALUES ('9789690000073', 6.20, 'EPUB');
INSERT INTO ebook VALUES ('9789690000097', 12.80, 'PDF');
INSERT INTO ebook VALUES ('9789690000103', 3.10, 'MOBI');
INSERT INTO ebook VALUES ('9789690000141', 5.40, 'PDF');
INSERT INTO ebook VALUES ('9789690000165', 4.80, 'EPUB');
INSERT INTO ebook VALUES ('9789690000196', 7.20, 'MOBI');
INSERT INTO ebook VALUES ('9789690000202', 8.50, 'PDF');
INSERT INTO ebook VALUES ('9789690000233', 6.10, 'EPUB');
INSERT INTO ebook VALUES ('9789690000264', 9.30, 'PDF');
INSERT INTO ebook VALUES ('9789690000271', 5.75, 'MOBI');
INSERT INTO ebook VALUES ('9789690000295', 4.25, 'PDF');

-- ---------- BOOK_AUTHOR (16): M:N ----------
INSERT INTO book_author VALUES ('9789690000011', 1, 1);
INSERT INTO book_author VALUES ('9789690000011', 2, 2);
INSERT INTO book_author VALUES ('9789690000028', 1, 1);
INSERT INTO book_author VALUES ('9789690000035', 2, 1);
INSERT INTO book_author VALUES ('9789690000042', 4, 1);
INSERT INTO book_author VALUES ('9789690000059', 3, 1);
INSERT INTO book_author VALUES ('9789690000066', 7, 1);
INSERT INTO book_author VALUES ('9789690000073', 6, 1);
INSERT INTO book_author VALUES ('9789690000080', 5, 1);
INSERT INTO book_author VALUES ('9789690000097', 5, 1);
INSERT INTO book_author VALUES ('9789690000097', 7, 2);
INSERT INTO book_author VALUES ('9789690000103', 6, 1);
INSERT INTO book_author VALUES ('9789690000103', 4, 2);
INSERT INTO book_author VALUES ('9789690000110', 3, 1);
INSERT INTO book_author VALUES ('9789690000110', 1, 2);
INSERT INTO book_author VALUES ('9789690000127', 2, 1);
INSERT INTO book_author VALUES ('9789690000134', 2, 1);
INSERT INTO book_author VALUES ('9789690000141', 5, 1);
INSERT INTO book_author VALUES ('9789690000158', 1, 1);
INSERT INTO book_author VALUES ('9789690000165', 6, 1);
INSERT INTO book_author VALUES ('9789690000172', 5, 1);
INSERT INTO book_author VALUES ('9789690000189', 6, 1);
INSERT INTO book_author VALUES ('9789690000196', 2, 1);
INSERT INTO book_author VALUES ('9789690000202', 7, 1);
INSERT INTO book_author VALUES ('9789690000219', 4, 1);
INSERT INTO book_author VALUES ('9789690000226', 3, 1);
INSERT INTO book_author VALUES ('9789690000233', 5, 1);
INSERT INTO book_author VALUES ('9789690000240', 3, 1);
INSERT INTO book_author VALUES ('9789690000257', 2, 1);
INSERT INTO book_author VALUES ('9789690000264', 5, 1);
INSERT INTO book_author VALUES ('9789690000271', 6, 1);
INSERT INTO book_author VALUES ('9789690000288', 1, 1);
INSERT INTO book_author VALUES ('9789690000295', 1, 1);
INSERT INTO book_author VALUES ('9789690000301', 7, 1);

-- ---------- BOOK_CATEGORY (15): M:N ----------
INSERT INTO book_category VALUES ('9789690000011', 2);
INSERT INTO book_category VALUES ('9789690000028', 2);
INSERT INTO book_category VALUES ('9789690000035', 2);
INSERT INTO book_category VALUES ('9789690000127', 2);
INSERT INTO book_category VALUES ('9789690000127', 4);
INSERT INTO book_category VALUES ('9789690000042', 1);
INSERT INTO book_category VALUES ('9789690000059', 1);
INSERT INTO book_category VALUES ('9789690000110', 1);
INSERT INTO book_category VALUES ('9789690000066', 3);
INSERT INTO book_category VALUES ('9789690000073', 3);
INSERT INTO book_category VALUES ('9789690000080', 4);
INSERT INTO book_category VALUES ('9789690000080', 5);
INSERT INTO book_category VALUES ('9789690000097', 5);
INSERT INTO book_category VALUES ('9789690000103', 6);
INSERT INTO book_category VALUES ('9789690000103', 2);
INSERT INTO book_category VALUES ('9789690000134', 2);
INSERT INTO book_category VALUES ('9789690000141', 2);
INSERT INTO book_category VALUES ('9789690000158', 1);
INSERT INTO book_category VALUES ('9789690000165', 6);
INSERT INTO book_category VALUES ('9789690000172', 4);
INSERT INTO book_category VALUES ('9789690000189', 3);
INSERT INTO book_category VALUES ('9789690000196', 2);
INSERT INTO book_category VALUES ('9789690000202', 5);
INSERT INTO book_category VALUES ('9789690000219', 3);
INSERT INTO book_category VALUES ('9789690000226', 6);
INSERT INTO book_category VALUES ('9789690000233', 4);
INSERT INTO book_category VALUES ('9789690000240', 1);
INSERT INTO book_category VALUES ('9789690000257', 2);
INSERT INTO book_category VALUES ('9789690000264', 5);
INSERT INTO book_category VALUES ('9789690000271', 6);
INSERT INTO book_category VALUES ('9789690000288', 3);
INSERT INTO book_category VALUES ('9789690000295', 2);
INSERT INTO book_category VALUES ('9789690000301', 1);

-- ---------- EMPLOYEE (6) and role subclasses: total, overlapping ----------
INSERT INTO employee VALUES (1, 'Imran',   'Shah',   150000);
INSERT INTO employee VALUES (2, 'Nadia',   'Aslam',  120000);
INSERT INTO employee VALUES (3, 'Junaid',  'Akhtar',  65000);
INSERT INTO employee VALUES (4, 'Mehwish', 'Ali',     60000);
INSERT INTO employee VALUES (5, 'Kashif',  'Mir',     70000);
INSERT INTO employee VALUES (6, 'Rabia',   'Yousaf',  72000);

INSERT INTO manager VALUES (1, 'Operations');
INSERT INTO manager VALUES (2, 'Customer Service');

INSERT INTO warehousestaff VALUES (3, 'MORNING');
INSERT INTO warehousestaff VALUES (4, 'EVENING');
INSERT INTO warehousestaff VALUES (5, 'NIGHT');

-- Nadia Aslam (2) is both a Manager and a SupportAgent: overlapping roles.
INSERT INTO supportagent VALUES (2, 'Urdu');
INSERT INTO supportagent VALUES (6, 'English');

-- ---------- ORDERS (12) ----------
-- total_amount starts at 0 and is maintained by trg_order_item_total.
INSERT INTO orders (order_id, order_date, status, customer_customer_id, address_address_id) VALUES (1001, DATE '2026-07-05', 'DELIVERED', 1, 1);
INSERT INTO orders (order_id, order_date, status, customer_customer_id, address_address_id) VALUES (1002, DATE '2026-07-18', 'DELIVERED', 2, 3);
INSERT INTO orders (order_id, order_date, status, customer_customer_id, address_address_id) VALUES (1003, DATE '2026-08-02', 'DELIVERED', 3, 4);
INSERT INTO orders (order_id, order_date, status, customer_customer_id, address_address_id) VALUES (1004, DATE '2026-08-21', 'DELIVERED', 1, 2);
INSERT INTO orders (order_id, order_date, status, customer_customer_id, address_address_id) VALUES (1005, DATE '2026-09-09', 'DELIVERED', 4, 6);
INSERT INTO orders (order_id, order_date, status, customer_customer_id, address_address_id) VALUES (1006, DATE '2026-09-27', 'CANCELLED', 5, 7);
INSERT INTO orders (order_id, order_date, status, customer_customer_id, address_address_id) VALUES (1007, DATE '2026-10-11', 'DELIVERED', 2, 3);
INSERT INTO orders (order_id, order_date, status, customer_customer_id, address_address_id) VALUES (1008, DATE '2026-10-30', 'SHIPPED',   6, 8);
INSERT INTO orders (order_id, order_date, status, customer_customer_id, address_address_id) VALUES (1009, DATE '2026-11-08', 'SHIPPED',   3, 5);
INSERT INTO orders (order_id, order_date, status, customer_customer_id, address_address_id) VALUES (1010, DATE '2026-11-22', 'CONFIRMED', 7, 9);
INSERT INTO orders (order_id, order_date, status, customer_customer_id, address_address_id) VALUES (1011, DATE '2026-12-05', 'CONFIRMED', 1, 1);
INSERT INTO orders (order_id, order_date, status, customer_customer_id, address_address_id) VALUES (1012, DATE '2026-12-15', 'PENDING',   4, 6);

-- ---------- ORDER_ITEM (26): M:N between ORDERS and BOOK ----------
-- When unit_price is left out, trg_order_item_stock copies the current book price.
-- The first two lines of 'Database Systems Made Simple' were sold at the old price 2200.
INSERT INTO order_item VALUES (1001, '9789690000011', 1, 2200);
INSERT INTO order_item (orders_order_id, book_isbn, quantity) VALUES (1001, '9789690000042', 2);
INSERT INTO order_item (orders_order_id, book_isbn, quantity) VALUES (1002, '9789690000059', 1);
INSERT INTO order_item (orders_order_id, book_isbn, quantity) VALUES (1002, '9789690000097', 2);
INSERT INTO order_item (orders_order_id, book_isbn, quantity) VALUES (1003, '9789690000066', 1);
INSERT INTO order_item (orders_order_id, book_isbn, quantity) VALUES (1003, '9789690000028', 1);
INSERT INTO order_item (orders_order_id, book_isbn, quantity) VALUES (1004, '9789690000035', 1);
INSERT INTO order_item VALUES (1004, '9789690000011', 1, 2200);
INSERT INTO order_item (orders_order_id, book_isbn, quantity) VALUES (1005, '9789690000080', 2);
INSERT INTO order_item (orders_order_id, book_isbn, quantity) VALUES (1005, '9789690000097', 1);
INSERT INTO order_item (orders_order_id, book_isbn, quantity) VALUES (1006, '9789690000103', 1);
INSERT INTO order_item (orders_order_id, book_isbn, quantity) VALUES (1007, '9789690000042', 1);
INSERT INTO order_item (orders_order_id, book_isbn, quantity) VALUES (1007, '9789690000059', 2);
INSERT INTO order_item (orders_order_id, book_isbn, quantity) VALUES (1007, '9789690000110', 1);
INSERT INTO order_item (orders_order_id, book_isbn, quantity) VALUES (1008, '9789690000073', 1);
INSERT INTO order_item (orders_order_id, book_isbn, quantity) VALUES (1008, '9789690000066', 1);
INSERT INTO order_item (orders_order_id, book_isbn, quantity) VALUES (1009, '9789690000011', 2);
INSERT INTO order_item (orders_order_id, book_isbn, quantity) VALUES (1009, '9789690000028', 1);
INSERT INTO order_item (orders_order_id, book_isbn, quantity) VALUES (1010, '9789690000035', 1);
INSERT INTO order_item (orders_order_id, book_isbn, quantity) VALUES (1010, '9789690000103', 1);
INSERT INTO order_item (orders_order_id, book_isbn, quantity) VALUES (1011, '9789690000080', 1);
INSERT INTO order_item (orders_order_id, book_isbn, quantity) VALUES (1011, '9789690000042', 1);
INSERT INTO order_item (orders_order_id, book_isbn, quantity) VALUES (1011, '9789690000110', 2);
INSERT INTO order_item (orders_order_id, book_isbn, quantity) VALUES (1012, '9789690000059', 1);
INSERT INTO order_item (orders_order_id, book_isbn, quantity) VALUES (1012, '9789690000028', 1);
INSERT INTO order_item (orders_order_id, book_isbn, quantity) VALUES (1012, '9789690000097', 3);

-- ---------- PAYMENT (11): 1:1 with ORDERS ----------
-- The amount is read from the order so it always equals the order total.
-- Order 1012 is still PENDING and has no payment yet (ORDERS participates partially).
INSERT INTO payment SELECT 1, order_id, 'CARD',             'PAID',     DATE '2026-07-05', total_amount FROM orders WHERE order_id = 1001;
INSERT INTO payment SELECT 2, order_id, 'CASH_ON_DELIVERY', 'PAID',     DATE '2026-07-22', total_amount FROM orders WHERE order_id = 1002;
INSERT INTO payment SELECT 3, order_id, 'BANK_TRANSFER',    'PAID',     DATE '2026-08-03', total_amount FROM orders WHERE order_id = 1003;
INSERT INTO payment SELECT 4, order_id, 'WALLET',           'PAID',     DATE '2026-08-21', total_amount FROM orders WHERE order_id = 1004;
INSERT INTO payment SELECT 5, order_id, 'CARD',             'PAID',     DATE '2026-09-09', total_amount FROM orders WHERE order_id = 1005;
INSERT INTO payment SELECT 6, order_id, 'CARD',             'REFUNDED', DATE '2026-09-28', total_amount FROM orders WHERE order_id = 1006;
INSERT INTO payment SELECT 7, order_id, 'CASH_ON_DELIVERY', 'PAID',     DATE '2026-10-16', total_amount FROM orders WHERE order_id = 1007;
INSERT INTO payment SELECT 8, order_id, 'CARD',             'PAID',     DATE '2026-10-30', total_amount FROM orders WHERE order_id = 1008;
INSERT INTO payment SELECT 9, order_id, 'WALLET',           'PAID',     DATE '2026-11-08', total_amount FROM orders WHERE order_id = 1009;
INSERT INTO payment SELECT 10, order_id, 'BANK_TRANSFER',   'PENDING',  NULL,              total_amount FROM orders WHERE order_id = 1010;
INSERT INTO payment SELECT 11, order_id, 'CASH_ON_DELIVERY','PENDING',  NULL,              total_amount FROM orders WHERE order_id = 1011;

-- ---------- DELIVERY (10): 1:1 with ORDERS ----------
-- Cancelled order 1006 and pending order 1012 have no delivery.
INSERT INTO delivery VALUES (1,  1001, 'SwiftEx Couriers',    'SWX-100001', 'DELIVERED',  DATE '2026-07-06', DATE '2026-07-09');
INSERT INTO delivery VALUES (2,  1002, 'Blue Line Logistics', 'BLL-200002', 'DELIVERED',  DATE '2026-07-19', DATE '2026-07-22');
INSERT INTO delivery VALUES (3,  1003, 'CityLink Express',    'CLE-300003', 'DELIVERED',  DATE '2026-08-04', DATE '2026-08-12');
INSERT INTO delivery VALUES (4,  1004, 'SwiftEx Couriers',    'SWX-100004', 'DELIVERED',  DATE '2026-08-22', DATE '2026-08-24');
INSERT INTO delivery VALUES (5,  1005, 'Blue Line Logistics', 'BLL-200005', 'DELIVERED',  DATE '2026-09-10', DATE '2026-09-14');
INSERT INTO delivery VALUES (6,  1007, 'CityLink Express',    'CLE-300007', 'DELIVERED',  DATE '2026-10-12', DATE '2026-10-16');
INSERT INTO delivery VALUES (7,  1008, 'SwiftEx Couriers',    'SWX-100008', 'SHIPPED',    DATE '2026-10-31', NULL);
INSERT INTO delivery VALUES (8,  1009, 'Blue Line Logistics', 'BLL-200009', 'IN_TRANSIT', DATE '2026-11-09', NULL);
INSERT INTO delivery VALUES (9,  1010, 'CityLink Express',    NULL,         'PREPARING',  NULL,              NULL);
INSERT INTO delivery VALUES (10, 1011, 'SwiftEx Couriers',    NULL,         'PREPARING',  NULL,              NULL);

COMMIT;

-- ---------- Row counts of all 19 tables ----------
SELECT 'PUBLISHER' AS table_name, COUNT(*) AS row_count FROM publisher
UNION ALL SELECT 'CATEGORY',       COUNT(*) FROM category
UNION ALL SELECT 'AUTHOR',         COUNT(*) FROM author
UNION ALL SELECT 'CUSTOMER',       COUNT(*) FROM customer
UNION ALL SELECT 'CUSTOMERPHONE',  COUNT(*) FROM customerphone
UNION ALL SELECT 'ADDRESS',        COUNT(*) FROM address
UNION ALL SELECT 'BOOK',           COUNT(*) FROM book
UNION ALL SELECT 'PRINTEDBOOK',    COUNT(*) FROM printedbook
UNION ALL SELECT 'EBOOK',          COUNT(*) FROM ebook
UNION ALL SELECT 'BOOK_AUTHOR',    COUNT(*) FROM book_author
UNION ALL SELECT 'BOOK_CATEGORY',  COUNT(*) FROM book_category
UNION ALL SELECT 'EMPLOYEE',       COUNT(*) FROM employee
UNION ALL SELECT 'MANAGER',        COUNT(*) FROM manager
UNION ALL SELECT 'WAREHOUSESTAFF', COUNT(*) FROM warehousestaff
UNION ALL SELECT 'SUPPORTAGENT',   COUNT(*) FROM supportagent
UNION ALL SELECT 'ORDERS',         COUNT(*) FROM orders
UNION ALL SELECT 'ORDER_ITEM',     COUNT(*) FROM order_item
UNION ALL SELECT 'PAYMENT',        COUNT(*) FROM payment
UNION ALL SELECT 'DELIVERY',       COUNT(*) FROM delivery;
