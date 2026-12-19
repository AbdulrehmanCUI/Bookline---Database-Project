-- ============================================================
-- Online Bookstore and Order Processing System
-- 00_create_user.sql : creates the BOOKSTORE schema (run ONCE as SYS / a DBA)
-- ============================================================
-- Run in SQL*Plus or SQL Developer while connected as SYSDBA, e.g.
--   sqlplus / as sysdba   then   @00_create_user.sql
-- The schema lives in the pluggable database FREEPDB1 (Oracle Database Free).
-- Change the password below if you like; it is only a local test password.
--
-- SQL Developer connection for the project:
--   Username : bookstore
--   Password : choose a local password and keep it out of public repositories
--   Hostname : localhost   Port : 1521   Service name : FREEPDB1
-- ============================================================

ALTER SESSION SET CONTAINER = FREEPDB1;

CREATE USER bookstore IDENTIFIED BY "CHANGE_ME_LOCAL_PASSWORD"
    DEFAULT TABLESPACE users
    QUOTA UNLIMITED ON users;

GRANT CREATE SESSION, CREATE TABLE, CREATE TRIGGER, CREATE VIEW,
      CREATE SEQUENCE, CREATE PROCEDURE TO bookstore;
