-- ============================================================
-- Online Bookstore and Order Processing System
-- run_all.sql : rebuilds the whole database and saves the output of every step
--
-- How to run (from a command prompt opened in this "sql" folder):
--   1. Once only, as a DBA:   sqlplus / as sysdba @00_create_user.sql
--   2. Then:                  sqlplus bookstore/YOUR_ORACLE_PASSWORD@localhost:1521/FREEPDB1 @run_all.sql
-- Each step writes its output to ..\evidence\<step>.txt
-- The scripts can also be opened and run one by one in SQL Developer (F5).
-- ============================================================
SET TERMOUT ON
SET TRIMSPOOL ON
SET SERVEROUTPUT ON

SET ECHO ON
SPOOL ..\evidence\01_tables_output.txt
@01_tables.sql
SPOOL OFF

SET ECHO ON
SPOOL ..\evidence\02_triggers_output.txt
@02_triggers.sql
SPOOL OFF

SET ECHO ON
SPOOL ..\evidence\03_sample_data_output.txt
@03_sample_data.sql
SPOOL OFF

SET ECHO ON
SPOOL ..\evidence\04_dml_output.txt
@04_dml.sql
SPOOL OFF

SET ECHO ON
SPOOL ..\evidence\05_constraint_tests_output.txt
@05_constraint_tests.sql
SPOOL OFF

SET ECHO ON
SPOOL ..\evidence\06_queries_output.txt
@06_queries.sql
SPOOL OFF

SET ECHO ON
SPOOL ..\evidence\07_validation_output.txt
@07_validation.sql
SPOOL OFF

EXIT
