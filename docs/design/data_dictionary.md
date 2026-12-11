# Rwanda Parks Visitor and Permit Tracking System
## Phase IV — Data Dictionary
**Student:** Yannick Credo MUSEMAKWELI | **ID:** 29343 | **Group:** C

Database: Oracle 21c. Schema: YANNICK_ADMIN. Tablespace: PARKS_DATA; indexes: PARKS_IDX.

This dictionary follows the approved ERD. Primary keys are implicitly unique and not null. No action means Oracle's default foreign key delete behavior.

## NATIONAL_PARKS

Stores parks.

| Column | Oracle data type | Nullable | Constraints / default | Purpose |
|---|---|---|---|---|
| park_id | VARCHAR2(10) | No | Primary key | Park identifier |
| park_name | VARCHAR2(100) | No | Unique Not null | Park name |

**Key justification:** park_id identifies a park independently of its name.

**Additional uniqueness:** Unique park_name.

**3NF rationale:** Non-key attributes describe the entity identified by its key; related entity details are stored in their own tables. This assumes the source dependencies hold after cleaning.

## PARK_ACTIVITIES

Stores activities offered by parks.

| Column | Oracle data type | Nullable | Constraints / default | Purpose |
|---|---|---|---|---|
| activity_id | VARCHAR2(10) | No | Primary key | Activity identifier |
| park_id | VARCHAR2(10) | No | Foreign key Not null | References NATIONAL_PARKS |
| activity_name | VARCHAR2(100) | No | Not null | Name of activity |

**Key justification:** activity_id identifies an activity.

**Additional uniqueness:** Unique (park_id, activity_name).

**3NF rationale:** Non-key attributes describe the entity identified by its key; related entity details are stored in their own tables. This assumes the source dependencies hold after cleaning.

## VISITOR_CATEGORIES

Stores visitor classifications.

| Column | Oracle data type | Nullable | Constraints / default | Purpose |
|---|---|---|---|---|
| category_id | NUMBER(10) | No | Primary key | Category identifier |
| category_name | VARCHAR2(30) | No | Unique Not null | Classification name |

**Key justification:** category_id is a stable numeric identifier.

**Additional uniqueness:** Unique category_name.

**3NF rationale:** Non-key attributes describe the entity identified by its key; related entity details are stored in their own tables. This assumes the source dependencies hold after cleaning.

## VISITORS

Stores visitor identities.

| Column | Oracle data type | Nullable | Constraints / default | Purpose |
|---|---|---|---|---|
| visitor_id | VARCHAR2(10) | No | Primary key | Visitor identifier |
| category_id | NUMBER(10) | No | Foreign key Not null | References VISITOR_CATEGORIES |
| first_name | VARCHAR2(80) | No | Not null | Given name |
| last_name | VARCHAR2(80) | No | Not null | Family name |

**Key justification:** visitor_id identifies a visitor independently of their name.

**Additional uniqueness:** None beyond column constraints.

**3NF rationale:** Non-key attributes describe the entity identified by its key; related entity details are stored in their own tables. This assumes the source dependencies hold after cleaning.

## PERMIT_RATES

Stores prices by activity and visitor category.

| Column | Oracle data type | Nullable | Constraints / default | Purpose |
|---|---|---|---|---|
| rate_id | NUMBER(10) | No | Primary key | Rate identifier |
| activity_id | VARCHAR2(10) | No | Foreign key Not null | References PARK_ACTIVITIES |
| category_id | NUMBER(10) | No | Foreign key Not null | References VISITOR_CATEGORIES |
| permit_price | NUMBER(10,2) | No | Not null Check   >= 0 | Nonnegative permit price |
| currency | CHAR(3) | No | Not null Check   = USD | Currency code USD |

**Key justification:** rate_id identifies a rate; activity and category form an alternate key.

**Additional uniqueness:** Unique (activity_id, category_id).

**3NF rationale:** Non-key attributes describe the entity identified by its key; related entity details are stored in their own tables. This assumes the source dependencies hold after cleaning.

## DAILY_CAPACITY

Stores daily limits for activities.

| Column | Oracle data type | Nullable | Constraints / default | Purpose |
|---|---|---|---|---|
| capacity_id | NUMBER(10) | No | Primary key | Capacity identifier |
| activity_id | VARCHAR2(10) | No | Foreign key Not null | References PARK_ACTIVITIES |
| visit_date | DATE | No | Not null | Scheduled visit date |
| daily_capacity | NUMBER(6) | No | Not null Check   > 0 | Positive maximum visitor count |

**Key justification:** capacity_id identifies a daily capacity record.

**Additional uniqueness:** Unique (activity_id, visit_date).

**3NF rationale:** Non-key attributes describe the entity identified by its key; related entity details are stored in their own tables. This assumes the source dependencies hold after cleaning.

## PERMITS

Stores permit bookings.

| Column | Oracle data type | Nullable | Constraints / default | Purpose |
|---|---|---|---|---|
| permit_id | VARCHAR2(15) | No | Primary key | Booking identifier |
| visitor_id | VARCHAR2(10) | No | Foreign key Not null | References VISITORS |
| rate_id | NUMBER(10) | No | Foreign key Not null | References PERMIT_RATES |
| capacity_id | NUMBER(10) | No | Foreign key Not null | References DAILY_CAPACITY |
| booking_date | DATE | No | Not null | Date booking was made |
| time_slot | VARCHAR2(5) | No | Not null | Scheduled time as HH:MM |
| permit_status | VARCHAR2(15) | No | Not null Check; Default Pending; Confirmed / Cancelled / Pending | Booking state |

**Key justification:** permit_id uses the source booking_id.

**Additional uniqueness:** None beyond column constraints.

**3NF rationale:** Non-key attributes describe the entity identified by its key; related entity details are stored in their own tables. This assumes the source dependencies hold after cleaning.

## REVENUE_LOGS

Stores payment records.

| Column | Oracle data type | Nullable | Constraints / default | Purpose |
|---|---|---|---|---|
| revenue_id | NUMBER(10) | No | Primary key | Payment record identifier |
| permit_id | VARCHAR2(15) | No | Foreign key Not null | References PERMITS |
| payment_status | VARCHAR2(10) | No | Not null Check; Default Unpaid; Paid / Unpaid | Payment state |
| amount | NUMBER(10,2) | No | Not null Check   >= 0 | Nonnegative payment amount |

**Key justification:** revenue_id distinguishes individual payment records.

**Additional uniqueness:** None beyond column constraints.

**3NF rationale:** Non-key attributes describe the entity identified by its key; related entity details are stored in their own tables. This assumes the source dependencies hold after cleaning.

## SYSTEM_USERS

Stores administrative user identities.

| Column | Oracle data type | Nullable | Constraints / default | Purpose |
|---|---|---|---|---|
| user_id | NUMBER(10) | No | Primary key | System user identifier |
| username | VARCHAR2(80) | No | Unique Not null | Unique login name |
| role_name | VARCHAR2(30) | No | Not null | Assigned role |

**Key justification:** user_id identifies a user independently of username.

**Additional uniqueness:** Unique username.

**3NF rationale:** Non-key attributes describe the entity identified by its key; related entity details are stored in their own tables. This assumes the source dependencies hold after cleaning.

## AUDIT_LOGS

Stores system action history.

| Column | Oracle data type | Nullable | Constraints / default | Purpose |
|---|---|---|---|---|
| audit_id | NUMBER(10) | No | Primary key | Audit event identifier |
| user_id | NUMBER(10) | Yes | Foreign key   NULL | References SYSTEM_USERS |
| action_name | VARCHAR2(100) | No | Not null | Recorded action |
| action_time | TIMESTAMP | No | Not null; Default SYSTIMESTAMP | Event timestamp |

**Key justification:** audit_id identifies each audit event.

**Additional uniqueness:** None beyond column constraints.

**3NF rationale:** Non-key attributes describe the entity identified by its key; related entity details are stored in their own tables. This assumes the source dependencies hold after cleaning.

## Foreign key delete rules

| Child column | Parent table | Delete rule | Reason |
|---|---|---|---|
| PARK_ACTIVITIES.park_id | NATIONAL_PARKS | NO ACTION | Prevent deletion of referenced records. |
| VISITORS.category_id | VISITOR_CATEGORIES | NO ACTION | Prevent deletion of referenced records. |
| PERMIT_RATES.activity_id | PARK_ACTIVITIES | NO ACTION | Prevent deletion of referenced records. |
| PERMIT_RATES.category_id | VISITOR_CATEGORIES | NO ACTION | Prevent deletion of referenced records. |
| DAILY_CAPACITY.activity_id | PARK_ACTIVITIES | NO ACTION | Prevent deletion of referenced records. |
| PERMITS.visitor_id | VISITORS | NO ACTION | Prevent deletion of referenced records. |
| PERMITS.rate_id | PERMIT_RATES | NO ACTION | Prevent deletion of referenced records. |
| PERMITS.capacity_id | DAILY_CAPACITY | NO ACTION | Prevent deletion of referenced records. |
| REVENUE_LOGS.permit_id | PERMITS | CASCADE | Demonstrates dependent record deletion; production financial retention requires review. |
| AUDIT_LOGS.user_id | SYSTEM_USERS | SET NULL | Retain audit events after user deletion. |

Oracle does not support ON UPDATE CASCADE declaratively. Identifiers should remain stable.

## Implementation notes

- Source data is synthetic; approval for its use is required if real data is mandatory.
- Verify visitor identity, activity/category rates and daily capacity dependencies before loading. Conflicting or incomplete records require documented cleaning or quarantine.
- Validate matching activity/category across permit references and booking date versus visit date using business logic.
- Revenue amount is not directly supplied as a separate payment amount in the source; its derivation must be documented before loading.
- SYSTEM_USERS and AUDIT_LOGS are additional system features.
- Constraint names and execution tests will be defined in the SQL implementation.
