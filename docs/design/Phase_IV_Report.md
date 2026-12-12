# Phase IV — Tables and Data Loading

**Rwanda Parks Visitor and Permit Tracking System**  
Yannick Credo MUSEMAKWELI | 29343 | Group C | INSY 8311

## Environment
Oracle 21c, SQL Developer, schema YANNICK_ADMIN, PDB C_29343_YANNICK_PARKS_DB. Tables use PARKS_DATA and indexes use PARKS_IDX.

## Physical design and integrity
The ten business tables separate parks, activities, visitor categories, visitors, rates, daily capacity, permits, revenue, system users and audit logs. The ERD and dictionary document attributes, keys, normalization and relationships. Three text-based preparation tables hold raw, cleaned and rejected records. The schema export records 59 table constraints and 10 foreign keys. Revenue records cascade when their permit is deleted; audit records retain their history with a null user reference when the user is deleted; other foreign keys prevent deletion of referenced parents. Oracle does not provide declarative ON UPDATE CASCADE.

## Indexes and views
The 16 primary/unique key indexes and nine additional indexes total 25. IDX_AUDIT_USER, IDX_PERMIT_CAPACITY, IDX_PERMIT_RATE, IDX_PERMIT_VISITOR, IDX_RATE_CATEGORY, IDX_REVENUE_PERMIT and IDX_VISITOR_CATEGORY support foreign-key joins. Existing composite unique indexes cover the other foreign keys. IDX_PERMIT_STATUS_DATE supports status/date filtering; IDX_VISITOR_LASTNAME supports case-insensitive surname searches. The recorded visitor lookup changed from a full table scan (plan hash 657790187) to an index range scan and table rowid access (3307238078). This is an access-path comparison, not a measured speedup.

VW_PERMIT_DETAILS joins booking and reference data; VW_PARK_REVENUE aggregates paid revenue by park and currency; VW_CONFIRMED_PERMITS is read-only to prevent changes through the view. Recorded view counts: 978, 3 and 829 respectively.

## Data preparation and loading
The recorded SQL Developer import loaded 1,000 rows into STG_PARK_PERMITS. Duplicate removal left 990; 12 rows with missing booking dates were quarantined; six malformed price strings were corrected. Final accepted rows: 978. Parent reference tables were loaded before visitors, rates, capacity, permits and revenue.

| Table | Recorded rows |
|---|---:|
| NATIONAL_PARKS | 3 |
| VISITOR_CATEGORIES | 3 |
| PARK_ACTIVITIES | 3 |
| VISITORS | 526 |
| PERMIT_RATES | 9 |
| DAILY_CAPACITY | 610 |
| PERMITS | 978 |
| REVENUE_LOGS | 978 |
| SYSTEM_USERS | 0 |
| AUDIT_LOGS | 0 |
| Total | 3110 |

## Validation and reporting
The recorded final validation returned zero issues for all 13 checks, including orphan permits/revenue, duplicate IDs, inconsistent activity/category, booking dates, invalid table constraints, indexes and views. The 59 table constraints were enabled and validated. The read-only view constraint is excluded from that table-constraint count. SET NULL and NO ACTION were demonstrated with rollback; the CASCADE rule is present in the export, but its test screenshot must be confirmed before submission. The reconstructed test scripts also cover rejection and default behavior.

| Park | Permits | Paid revenue (USD) |
|---|---:|---:|
| Akagera | 434 | 19145 |
| Volcanoes | 360 | 220100 |
| Nyungwe | 184 | 12010 |
| Total | 978 | 251255 |

Permit statuses: 829 confirmed, 99 pending, 50 cancelled. The correlated subquery identified 243 permits priced above the average rate in their currency. These are project dataset results, not official tourism statistics.

## Reproduction and limitations
The SQL files were reconstructed from the database export and earlier recorded work; they have not been independently executed in Oracle. Use a fresh schema for DDL and loading, not the populated project schema. Review the original CSV provenance, licence and anonymization before publishing; the raw CSV is deliberately excluded from this package. Confirm all required screenshot evidence, especially the CASCADE and constraint rejection tests, and ensure the PDB name is visible. The three included final screenshots are selected evidence, not a complete screenshot set.
