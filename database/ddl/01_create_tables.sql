-- Name: Yannick Credo MUSEMAKWELI
-- Student ID: 29343
-- Group: C
-- Project: Rwanda Parks Visitor and Permit Tracking System
-- Phase IV: Table Creation

-- 1. National Parks

CREATE TABLE NATIONAL_PARKS (
    park_id VARCHAR2(10),
    park_name VARCHAR2(100)
) TABLESPACE PARKS_DATA;


-- 2. Park Activities

CREATE TABLE PARK_ACTIVITIES (
    activity_id VARCHAR2(10),
    park_id VARCHAR2(10),
    activity_name VARCHAR2(100)
) TABLESPACE PARKS_DATA;


-- 3. Visitor Categories

CREATE TABLE VISITOR_CATEGORIES (
    category_id NUMBER(10),
    category_name VARCHAR2(30)
) TABLESPACE PARKS_DATA;


-- 4. Visitors

CREATE TABLE VISITORS (
    visitor_id VARCHAR2(10),
    category_id NUMBER(10),
    first_name VARCHAR2(80),
    last_name VARCHAR2(80)
) TABLESPACE PARKS_DATA;


-- 5. Permit Rates

CREATE TABLE PERMIT_RATES (
    rate_id NUMBER(10),
    activity_id VARCHAR2(10),
    category_id NUMBER(10),
    permit_price NUMBER(10,2),
    currency CHAR(3)
) TABLESPACE PARKS_DATA;


-- 6. Daily Capacity

CREATE TABLE DAILY_CAPACITY (
    capacity_id NUMBER(10),
    activity_id VARCHAR2(10),
    visit_date DATE,
    daily_capacity NUMBER(6)
) TABLESPACE PARKS_DATA;


-- 7. Permits

CREATE TABLE PERMITS (
    permit_id VARCHAR2(15),
    visitor_id VARCHAR2(10),
    rate_id NUMBER(10),
    capacity_id NUMBER(10),
    booking_date DATE,
    time_slot VARCHAR2(5),
    permit_status VARCHAR2(15) DEFAULT 'Pending'
) TABLESPACE PARKS_DATA;


-- 8. Revenue Logs

CREATE TABLE REVENUE_LOGS (
    revenue_id NUMBER(10),
    permit_id VARCHAR2(15),
    payment_status VARCHAR2(10) DEFAULT 'Unpaid',
    amount NUMBER(10,2)
) TABLESPACE PARKS_DATA;


-- 9. System Users

CREATE TABLE SYSTEM_USERS (
    user_id NUMBER(10),
    username VARCHAR2(80),
    role_name VARCHAR2(30)
) TABLESPACE PARKS_DATA;


-- 10. Audit Logs

CREATE TABLE AUDIT_LOGS (
    audit_id NUMBER(10),
    user_id NUMBER(10),
    action_name VARCHAR2(100),
    action_time TIMESTAMP DEFAULT SYSTIMESTAMP
) TABLESPACE PARKS_DATA;