# Online Bookstore and Order Processing System — Final Project

Database Systems-I (CSC270), Project 4. Parts I to IX are included, with Oracle SQL and MongoDB submission materials.

## What is in this folder

| Path | Contents |
|---|---|
| `Online_Bookstore_Final_Report.docx` | The full report. It covers requirements, the ER/EER diagrams, normalization, the relational schema and data dictionary, DDL and constraints, sample data and DML, 19 SQL queries with their outputs, 31 test cases, and viva preparation. |
| `diagrams/` | ER diagram (`ER_diagram.png`, rendered from the team's Data Modeler PDF) and EER diagram (`EER_diagram.png`). |
| `sql/00_create_user.sql` | Creates the `BOOKSTORE` user in `FREEPDB1`. Run it once as SYS. |
| `sql/01_tables.sql` | DDL for all 20 tables with PK, FK, UNIQUE, NOT NULL and CHECK constraints. |
| `sql/02_triggers.sql` | 5 triggers. They enforce the disjoint book formats, make sure an order's address belongs to its customer, manage stock and the purchase price, and keep the order total up to date. |
| `sql/03_sample_data.sql` | Sample data for every table. |
| `sql/04_dml.sql` | INSERT, UPDATE and DELETE demonstration. |
| `sql/05_constraint_tests.sql` | 31 test cases, valid and invalid, all rolled back at the end. |
| `sql/06_queries.sql` | The 19 Part VII queries, each with its English description. |
| `sql/07_validation.sql` | 8 rule checks that must all return 0. |
| `sql/run_all.sql` | Rebuilds everything and saves each output into `evidence/`. |
| `evidence/` | The real SQL*Plus output of every script, as run on Oracle AI Database 26ai Free (release 23.26.4). |
| `java/StaffCustomerDemo.java` | Multiple-inheritance example (StaffCustomer is both a Customer and an Employee). It has not been compiled because no JDK was installed. |
| `mongodb/` | Part VIII MongoDB collection, seed data, queries, report and screenshots. |
| `backend/` | Bookline API server, database configuration and Oracle/MongoDB routes. |

## How to run

1. Start the Oracle service `OracleServiceFREE`.
2. Open a command prompt in the `sql` folder and run:

   ```
   sqlplus / as sysdba @00_create_user.sql
   sqlplus bookstore/YOUR_ORACLE_PASSWORD@localhost:1521/FREEPDB1 @run_all.sql
   ```

   You can also connect in SQL Developer with user `bookstore`, host `localhost`, port `1521` and service `FREEPDB1`. Then run scripts 01 to 07 in order with F5.

The password is only a local test password. Change it in `00_create_user.sql` if you want a different one.

## Still to do by the team

- Fill in the cover page: member names, registration numbers, the instructor and the date.
- Review the MongoDB report and add its section to the combined Word report if required by the instructor.
- Optional: add SQL Developer screenshots of the queries and tests during the demonstration.
