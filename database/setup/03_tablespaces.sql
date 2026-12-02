-- Student: Yannick Credo MUSEMAKWELI
-- Student ID: 29343
-- Group: C
-- Project: Rwanda Parks Visitor and Permit Tracking System
-- Phase III
-- File: 03_tablespaces.sql

-- Run as SYSDBA in the project PDB; Oracle Managed Files required.
ALTER SESSION SET CONTAINER = c_29343_yannick_parks_db;
CREATE TABLESPACE parks_data DATAFILE SIZE 100M
AUTOEXTEND ON NEXT 10M MAXSIZE 1G;
CREATE TABLESPACE parks_idx DATAFILE SIZE 50M
AUTOEXTEND ON NEXT 10M MAXSIZE 500M;
CREATE TEMPORARY TABLESPACE parks_temp TEMPFILE SIZE 50M
AUTOEXTEND ON NEXT 10M MAXSIZE 500M;
ALTER USER yannick_admin DEFAULT TABLESPACE parks_data
TEMPORARY TABLESPACE parks_temp;
ALTER USER yannick_admin QUOTA UNLIMITED ON parks_data;
ALTER USER yannick_admin QUOTA UNLIMITED ON parks_idx;
