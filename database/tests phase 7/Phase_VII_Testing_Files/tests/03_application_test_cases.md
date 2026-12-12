# Phase VII application tests
Yannick Credo MUSEMAKWELI | 29343 | Group C

Run the existing Streamlit application locally. Authenticate as PARKS_EMPLOYEE for employee tests. Keep Test Mode (Rollback) checked. Do not disable security triggers. Successful writes depend on the database security calendar; the observed tests ran on Saturday 12 December 2026.

| Test | Inputs | Expected / observed result | Evidence |
|---|---|---|---|
| Viewer dashboard | PARKS_VIEWER | 978 permits, 829 confirmed, 3 parks, USD 251255 | 02 |
| Employee connection | PARKS_EMPLOYEE | 526 visitors | 05, 06 |
| Secure search | V0002 | One match; screenshot not supplied | 08 pending evidence |
| Injection prevention | `' OR '1'='1` | Zero matches | 09 |
| Register visitor | TEST7001, Test, Visitor, Local | Allowed and rolled back | 10 |
| Issue permit | TESTP7001, V0002, rate 2, capacity 1, 2026-01-01, 08:00 | Allowed and rolled back | 11 |
| Cancel permit | B0205 | Allowed and rolled back | 12 |
| Record payment | 979, B0671 | Allowed and rolled back | 13 |
| Invalid booking | TESTP7002, V0002, rate 2, capacity 1, 2026-01-10, 08:00 | ORA-20003 | 14 |
| Final integrity | Run Phase_VII_Validation.sql as administrator | Original counts retained | 15 |

Capacity and filter screenshots were requested but not supplied. Historical dates are test fixtures, not live bookings. Autonomous audit entries persist after rollback.
