-- Student: Yannick Credo MUSEMAKWELI
-- Student ID: 29343
-- Group: C
-- Project: Rwanda Parks Visitor and Permit Tracking System
-- Phase III
-- File: 04_archive_log.sql

-- Archive logging preserves redo logs for database recovery.
-- It is configured at CDB level because PDBs share redo logs.
-- Enabling it requires a restart and adequate archive storage.
-- Local installation only; back up first and check other users.
-- Run in SQL*Plus as SYSDBA, not as the application administrator.
ALTER SESSION SET CONTAINER = CDB$ROOT;
SELECT log_mode FROM v$database;
-- Only execute the next four commands if NOARCHIVELOG.
SHUTDOWN IMMEDIATE;
STARTUP MOUNT;
ALTER DATABASE ARCHIVELOG;
ALTER DATABASE OPEN;
SELECT log_mode FROM v$database;
SHOW PDBS;
-- If project PDB is MOUNTED, open it before saving state.
-- ALTER PLUGGABLE DATABASE c_29343_yannick_parks_db OPEN READ WRITE;
ALTER PLUGGABLE DATABASE c_29343_yannick_parks_db SAVE STATE;
