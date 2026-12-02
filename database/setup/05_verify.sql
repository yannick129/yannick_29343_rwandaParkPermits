-- Student: Yannick Credo MUSEMAKWELI
-- Student ID: 29343
-- Group: C
-- Project: Rwanda Parks Visitor and Permit Tracking System
-- Phase III
-- File: 05_verify.sql

-- Run as SYSDBA. Read-only verification queries except session switches.
SET LINESIZE 150
COLUMN username FORMAT A20
COLUMN tablespace_name FORMAT A20
COLUMN default_tablespace FORMAT A20
COLUMN temporary_tablespace FORMAT A20
ALTER SESSION SET CONTAINER = CDB$ROOT;
SHOW PDBS;
SELECT log_mode FROM v$database;
ALTER SESSION SET CONTAINER = c_29343_yannick_parks_db;
SHOW CON_NAME;
SELECT username, account_status, default_tablespace, temporary_tablespace
FROM dba_users WHERE username = 'YANNICK_ADMIN';
SELECT granted_role FROM dba_role_privs WHERE grantee = 'YANNICK_ADMIN';
SELECT tablespace_name, status FROM dba_tablespaces
WHERE tablespace_name IN ('PARKS_DATA','PARKS_IDX','PARKS_TEMP');
SELECT tablespace_name, bytes/1024/1024 AS size_mb, autoextensible,
maxbytes/1024/1024 AS max_mb FROM dba_data_files
WHERE tablespace_name IN ('PARKS_DATA','PARKS_IDX');
SELECT tablespace_name, bytes/1024/1024 AS size_mb, autoextensible,
maxbytes/1024/1024 AS max_mb FROM dba_temp_files
WHERE tablespace_name = 'PARKS_TEMP';
SELECT tablespace_name, max_bytes FROM dba_ts_quotas
WHERE username = 'YANNICK_ADMIN';
-- EM Express was configured with:
-- EXEC DBMS_XDB_CONFIG.SETHTTPSPORT(5543);
SELECT DBMS_XDB_CONFIG.GETHTTPSPORT FROM dual;
SELECT SYSDATE FROM dual;
-- Separately run SHOW USER and SHOW CON_NAME as PARKS_ADMIN.
