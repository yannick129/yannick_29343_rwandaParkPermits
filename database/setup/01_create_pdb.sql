-- Student: Yannick Credo MUSEMAKWELI
-- Student ID: 29343
-- Group: C
-- Project: Rwanda Parks Visitor and Permit Tracking System
-- Phase III
-- File: 01_create_pdb.sql

-- Run as SYSDBA in CDB$ROOT on a fresh setup only.
-- Replace the password placeholder locally before running.
ALTER SESSION SET CONTAINER = CDB$ROOT;
CREATE PLUGGABLE DATABASE c_29343_yannick_parks_db
ADMIN USER yannick_admin IDENTIFIED BY "REPLACE_WITH_LOCAL_PASSWORD"
ROLES = (DBA);
ALTER PLUGGABLE DATABASE c_29343_yannick_parks_db OPEN READ WRITE;
ALTER PLUGGABLE DATABASE c_29343_yannick_parks_db SAVE STATE;
SHOW PDBS;
