-- Student: Yannick Credo MUSEMAKWELI
-- Student ID: 29343
-- Group: C
-- Project: Rwanda Parks Visitor and Permit Tracking System
-- Phase III
-- File: 02_create_user.sql

-- Administrator was created by CREATE PLUGGABLE DATABASE.
-- Run as SYSDBA.
ALTER SESSION SET CONTAINER = c_29343_yannick_parks_db;
GRANT DBA TO yannick_admin;
SHOW CON_NAME;
SELECT username, account_status FROM dba_users
WHERE username = 'YANNICK_ADMIN';
SELECT granted_role FROM dba_role_privs
WHERE grantee = 'YANNICK_ADMIN';
-- Connect separately as yannick_admin using the PDB service name.
