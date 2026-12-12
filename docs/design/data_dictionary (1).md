# Rwanda Parks Visitor and Permit Tracking System
## Phase IV — Final physical data dictionary

**Student:** Yannick Credo MUSEMAKWELI | **ID:** 29343 | **Group:** C

Oracle 21c; schema YANNICK_ADMIN; tablespace PARKS_DATA; key indexes PARKS_IDX. Source: phase4_database_structure.txt. Primary keys imply NOT NULL.


## NATIONAL_PARKS

Stores parks.

| Column | Oracle type | Nullable | Named constraints / default | Purpose |
|---|---|---|---|---|
| PARK_ID | VARCHAR2(10) | No | PK_NATIONAL_PARKS (PRIMARY KEY) | Park identifier |
| PARK_NAME | VARCHAR2(100) | No | UQ_PARK_NAME (UNIQUE); NN_PARK_NAME (NOT NULL) | Park name |

**Key justification:** park_id identifies a park independently of its name.

**3NF rationale:** Non-key attributes describe the identified entity; referenced entity details are stored separately. This assumes the documented business dependencies hold.

## PARK_ACTIVITIES

Stores activities offered by parks.

| Column | Oracle type | Nullable | Named constraints / default | Purpose |
|---|---|---|---|---|
| ACTIVITY_ID | VARCHAR2(10) | No | PK_PARK_ACTIVITIES (PRIMARY KEY) | Activity identifier |
| PARK_ID | VARCHAR2(10) | No | UQ_PARK_ACTIVITY (UNIQUE); FK_ACTIVITY_PARK (FOREIGN KEY); NN_ACTIVITY_PARK (NOT NULL) | References NATIONAL_PARKS |
| ACTIVITY_NAME | VARCHAR2(100) | No | UQ_PARK_ACTIVITY (UNIQUE); NN_ACTIVITY_NAME (NOT NULL) | Name of activity |

**Key justification:** activity_id identifies an activity.

**3NF rationale:** Non-key attributes describe the identified entity; referenced entity details are stored separately. This assumes the documented business dependencies hold.

## VISITOR_CATEGORIES

Stores visitor classifications.

| Column | Oracle type | Nullable | Named constraints / default | Purpose |
|---|---|---|---|---|
| CATEGORY_ID | NUMBER(10,0) | No | PK_VISITOR_CATEGORIES (PRIMARY KEY) | Category identifier |
| CATEGORY_NAME | VARCHAR2(30) | No | UQ_CATEGORY_NAME (UNIQUE); NN_CATEGORY_NAME (NOT NULL) | Classification name |

**Key justification:** category_id is a stable numeric identifier.

**3NF rationale:** Non-key attributes describe the identified entity; referenced entity details are stored separately. This assumes the documented business dependencies hold.

## VISITORS

Stores visitor identities.

| Column | Oracle type | Nullable | Named constraints / default | Purpose |
|---|---|---|---|---|
| VISITOR_ID | VARCHAR2(10) | No | PK_VISITORS (PRIMARY KEY) | Visitor identifier |
| CATEGORY_ID | NUMBER(10,0) | No | FK_VISITOR_CATEGORY (FOREIGN KEY); NN_VISITOR_CATEGORY (NOT NULL) | References VISITOR_CATEGORIES |
| FIRST_NAME | VARCHAR2(80) | No | NN_FIRST_NAME (NOT NULL) | Given name |
| LAST_NAME | VARCHAR2(80) | No | NN_LAST_NAME (NOT NULL) | Family name |

**Key justification:** visitor_id identifies a visitor independently of their name.

**3NF rationale:** Non-key attributes describe the identified entity; referenced entity details are stored separately. This assumes the documented business dependencies hold.

## PERMIT_RATES

Stores prices by activity and visitor category.

| Column | Oracle type | Nullable | Named constraints / default | Purpose |
|---|---|---|---|---|
| RATE_ID | NUMBER(10,0) | No | PK_PERMIT_RATES (PRIMARY KEY) | Rate identifier |
| ACTIVITY_ID | VARCHAR2(10) | No | UQ_ACTIVITY_CATEGORY (UNIQUE); FK_RATE_ACTIVITY (FOREIGN KEY); NN_RATE_ACTIVITY (NOT NULL) | References PARK_ACTIVITIES |
| CATEGORY_ID | NUMBER(10,0) | No | UQ_ACTIVITY_CATEGORY (UNIQUE); FK_RATE_CATEGORY (FOREIGN KEY); NN_RATE_CATEGORY (NOT NULL) | References VISITOR_CATEGORIES |
| PERMIT_PRICE | NUMBER(10,2) | No | CK_PERMIT_PRICE (CHECK); NN_PERMIT_PRICE (NOT NULL) | Nonnegative permit price |
| CURRENCY | CHAR(3) | No | CK_CURRENCY (CHECK); NN_CURRENCY (NOT NULL) | Currency code USD |

**Check expressions:** CK_PERMIT_PRICE: `permit_price >= 0`; CK_CURRENCY: `currency = 'USD'`.

**Key justification:** rate_id identifies a rate; activity and category form an alternate key.

**3NF rationale:** Price and currency depend on the activity/category pair, an alternate key.

## DAILY_CAPACITY

Stores daily limits for activities.

| Column | Oracle type | Nullable | Named constraints / default | Purpose |
|---|---|---|---|---|
| CAPACITY_ID | NUMBER(10,0) | No | PK_DAILY_CAPACITY (PRIMARY KEY) | Capacity identifier |
| ACTIVITY_ID | VARCHAR2(10) | No | UQ_ACTIVITY_DATE (UNIQUE); FK_CAPACITY_ACTIVITY (FOREIGN KEY); NN_CAPACITY_ACTIVITY (NOT NULL) | References PARK_ACTIVITIES |
| VISIT_DATE | DATE | No | UQ_ACTIVITY_DATE (UNIQUE); NN_VISIT_DATE (NOT NULL) | Scheduled visit date |
| DAILY_CAPACITY | NUMBER(6,0) | No | CK_DAILY_CAPACITY (CHECK); NN_DAILY_CAPACITY (NOT NULL) | Positive maximum visitor count |

**Check expressions:** CK_DAILY_CAPACITY: `daily_capacity > 0`.

**Key justification:** capacity_id identifies a daily capacity record.

**3NF rationale:** Capacity depends on the activity/date pair, an alternate key.

## PERMITS

Stores permit bookings.

| Column | Oracle type | Nullable | Named constraints / default | Purpose |
|---|---|---|---|---|
| PERMIT_ID | VARCHAR2(15) | No | PK_PERMITS (PRIMARY KEY) | Booking identifier |
| VISITOR_ID | VARCHAR2(10) | No | FK_PERMIT_VISITOR (FOREIGN KEY); NN_PERMIT_VISITOR (NOT NULL) | References VISITORS |
| RATE_ID | NUMBER(10,0) | No | FK_PERMIT_RATE (FOREIGN KEY); NN_PERMIT_RATE (NOT NULL) | References PERMIT_RATES |
| CAPACITY_ID | NUMBER(10,0) | No | FK_PERMIT_CAPACITY (FOREIGN KEY); NN_PERMIT_CAPACITY (NOT NULL) | References DAILY_CAPACITY |
| BOOKING_DATE | DATE | No | NN_BOOKING_DATE (NOT NULL) | Date booking was made |
| TIME_SLOT | VARCHAR2(5) | No | NN_TIME_SLOT (NOT NULL) | Scheduled time as HH:MM |
| PERMIT_STATUS | VARCHAR2(15) | No | CK_PERMIT_STATUS (CHECK); NN_PERMIT_STATUS (NOT NULL); DEFAULT 'Pending' | Booking state |

**Check expressions:** CK_PERMIT_STATUS: `permit_status IN ('Confirmed', 'Cancelled', 'Pending')`.

**Key justification:** permit_id uses the source booking_id.

**3NF rationale:** Booking attributes depend on permit ID; visitor, rate and capacity details are separate. Matching rate/category and capacity/activity requires cross-table validation.

## REVENUE_LOGS

Stores payment records.

| Column | Oracle type | Nullable | Named constraints / default | Purpose |
|---|---|---|---|---|
| REVENUE_ID | NUMBER(10,0) | No | PK_REVENUE_LOGS (PRIMARY KEY) | Payment record identifier |
| PERMIT_ID | VARCHAR2(15) | No | FK_REVENUE_PERMIT (FOREIGN KEY); NN_REVENUE_PERMIT (NOT NULL) | References PERMITS |
| PAYMENT_STATUS | VARCHAR2(10) | No | CK_PAYMENT_STATUS (CHECK); NN_PAYMENT_STATUS (NOT NULL); DEFAULT 'Unpaid' | Payment state |
| AMOUNT | NUMBER(10,2) | No | CK_REVENUE_AMOUNT (CHECK); NN_REVENUE_AMOUNT (NOT NULL) | Nonnegative payment amount |

**Check expressions:** CK_PAYMENT_STATUS: `payment_status IN ('Paid', 'Unpaid')`; CK_REVENUE_AMOUNT: `amount >= 0`.

**Key justification:** revenue_id distinguishes individual payment records.

**3NF rationale:** Payment attributes depend on revenue ID; permit details are separate. Multiple payments per permit are allowed by the schema.

## SYSTEM_USERS

Stores administrative user identities.

| Column | Oracle type | Nullable | Named constraints / default | Purpose |
|---|---|---|---|---|
| USER_ID | NUMBER(10,0) | No | PK_SYSTEM_USERS (PRIMARY KEY) | System user identifier |
| USERNAME | VARCHAR2(80) | No | UQ_USERNAME (UNIQUE); NN_USERNAME (NOT NULL) | Unique login name |
| ROLE_NAME | VARCHAR2(30) | No | NN_ROLE_NAME (NOT NULL) | Assigned role |

**Key justification:** user_id identifies a user independently of username.

**3NF rationale:** Non-key attributes describe the identified entity; referenced entity details are stored separately. This assumes the documented business dependencies hold.

## AUDIT_LOGS

Stores system action history.

| Column | Oracle type | Nullable | Named constraints / default | Purpose |
|---|---|---|---|---|
| AUDIT_ID | NUMBER(10,0) | No | PK_AUDIT_LOGS (PRIMARY KEY) | Audit event identifier |
| USER_ID | NUMBER(10,0) | Yes | FK_AUDIT_USER (FOREIGN KEY) | References SYSTEM_USERS |
| ACTION_NAME | VARCHAR2(100) | No | NN_ACTION_NAME (NOT NULL) | Recorded action |
| ACTION_TIME | TIMESTAMP (6) | No | NN_ACTION_TIME (NOT NULL); DEFAULT SYSTIMESTAMP | Event timestamp |

**Key justification:** audit_id identifies each audit event.

**3NF rationale:** Non-key attributes describe the identified entity; referenced entity details are stored separately. This assumes the documented business dependencies hold.

## STG_PARK_PERMITS

Raw imported CSV records.

| Column | Oracle type | Nullable | Named constraints / default | Purpose |
|---|---|---|---|---|
| VISITOR_ID | VARCHAR2(100) | Yes | None | Visitor id (source text) |
| FIRST_NAME | VARCHAR2(100) | Yes | None | First name (source text) |
| LAST_NAME | VARCHAR2(100) | Yes | None | Last name (source text) |
| VISITOR_CATEGORY | VARCHAR2(100) | Yes | None | Visitor category (source text) |
| PARK_ID | VARCHAR2(100) | Yes | None | Park id (source text) |
| PARK_NAME | VARCHAR2(150) | Yes | None | Park name (source text) |
| ACTIVITY_ID | VARCHAR2(100) | Yes | None | Activity id (source text) |
| ACTIVITY_NAME | VARCHAR2(150) | Yes | None | Activity name (source text) |
| BOOKING_ID | VARCHAR2(100) | Yes | None | Booking id (source text) |
| BOOKING_DATE | VARCHAR2(100) | Yes | None | Booking date (source text) |
| VISIT_DATE | VARCHAR2(100) | Yes | None | Visit date (source text) |
| TIME_SLOT | VARCHAR2(100) | Yes | None | Time slot (source text) |
| DAILY_CAPACITY | VARCHAR2(100) | Yes | None | Daily capacity (source text) |
| PERMIT_PRICE | VARCHAR2(100) | Yes | None | Permit price (source text) |
| CURRENCY | VARCHAR2(100) | Yes | None | Currency (source text) |
| PAYMENT_STATUS | VARCHAR2(100) | Yes | None | Payment status (source text) |
| PERMIT_STATUS | VARCHAR2(100) | Yes | None | Permit status (source text) |

**Normalization:** intentionally denormalized ETL working table; no primary key or foreign keys declared.

## CLN_PARK_PERMITS

Standardized and cleaned records.

| Column | Oracle type | Nullable | Named constraints / default | Purpose |
|---|---|---|---|---|
| VISITOR_ID | VARCHAR2(100) | Yes | None | Visitor id (source text) |
| FIRST_NAME | VARCHAR2(100) | Yes | None | First name (source text) |
| LAST_NAME | VARCHAR2(100) | Yes | None | Last name (source text) |
| VISITOR_CATEGORY | VARCHAR2(100) | Yes | None | Visitor category (source text) |
| PARK_ID | VARCHAR2(100) | Yes | None | Park id (source text) |
| PARK_NAME | VARCHAR2(150) | Yes | None | Park name (source text) |
| ACTIVITY_ID | VARCHAR2(100) | Yes | None | Activity id (source text) |
| ACTIVITY_NAME | VARCHAR2(150) | Yes | None | Activity name (source text) |
| BOOKING_ID | VARCHAR2(100) | Yes | None | Booking id (source text) |
| BOOKING_DATE | VARCHAR2(100) | Yes | None | Booking date (source text) |
| VISIT_DATE | VARCHAR2(100) | Yes | None | Visit date (source text) |
| TIME_SLOT | VARCHAR2(100) | Yes | None | Time slot (source text) |
| DAILY_CAPACITY | VARCHAR2(100) | Yes | None | Daily capacity (source text) |
| PERMIT_PRICE | VARCHAR2(100) | Yes | None | Permit price (source text) |
| CURRENCY | VARCHAR2(100) | Yes | None | Currency (source text) |
| PAYMENT_STATUS | VARCHAR2(100) | Yes | None | Payment status (source text) |
| PERMIT_STATUS | VARCHAR2(100) | Yes | None | Permit status (source text) |

**Normalization:** intentionally denormalized ETL working table; no primary key or foreign keys declared.

## REJ_PARK_PERMITS

Quarantined records and rejection reasons.

| Column | Oracle type | Nullable | Named constraints / default | Purpose |
|---|---|---|---|---|
| VISITOR_ID | VARCHAR2(100) | Yes | None | Visitor id (source text) |
| FIRST_NAME | VARCHAR2(100) | Yes | None | First name (source text) |
| LAST_NAME | VARCHAR2(100) | Yes | None | Last name (source text) |
| VISITOR_CATEGORY | VARCHAR2(100) | Yes | None | Visitor category (source text) |
| PARK_ID | VARCHAR2(100) | Yes | None | Park id (source text) |
| PARK_NAME | VARCHAR2(150) | Yes | None | Park name (source text) |
| ACTIVITY_ID | VARCHAR2(100) | Yes | None | Activity id (source text) |
| ACTIVITY_NAME | VARCHAR2(150) | Yes | None | Activity name (source text) |
| BOOKING_ID | VARCHAR2(100) | Yes | None | Booking id (source text) |
| BOOKING_DATE | VARCHAR2(100) | Yes | None | Booking date (source text) |
| VISIT_DATE | VARCHAR2(100) | Yes | None | Visit date (source text) |
| TIME_SLOT | VARCHAR2(100) | Yes | None | Time slot (source text) |
| DAILY_CAPACITY | VARCHAR2(100) | Yes | None | Daily capacity (source text) |
| PERMIT_PRICE | VARCHAR2(100) | Yes | None | Permit price (source text) |
| CURRENCY | VARCHAR2(100) | Yes | None | Currency (source text) |
| PAYMENT_STATUS | VARCHAR2(100) | Yes | None | Payment status (source text) |
| PERMIT_STATUS | VARCHAR2(100) | Yes | None | Permit status (source text) |
| REJECTION_REASON | VARCHAR2(100) | Yes | None | Rejection reason (source text) |

**Normalization:** intentionally denormalized ETL working table; no primary key or foreign keys declared.

## Foreign key deletion decision table

| Constraint | Child | Parent | Delete rule | Rationale |
|---|---|---|---|---|
| FK_AUDIT_USER | AUDIT_LOGS.USER_ID | SYSTEM_USERS.USER_ID | SET NULL | Preserve audit history when user is removed. |
| FK_CAPACITY_ACTIVITY | DAILY_CAPACITY.ACTIVITY_ID | PARK_ACTIVITIES.ACTIVITY_ID | NO ACTION | Protect referenced parent while children exist. |
| FK_ACTIVITY_PARK | PARK_ACTIVITIES.PARK_ID | NATIONAL_PARKS.PARK_ID | NO ACTION | Protect referenced parent while children exist. |
| FK_PERMIT_VISITOR | PERMITS.VISITOR_ID | VISITORS.VISITOR_ID | NO ACTION | Protect referenced parent while children exist. |
| FK_PERMIT_RATE | PERMITS.RATE_ID | PERMIT_RATES.RATE_ID | NO ACTION | Protect referenced parent while children exist. |
| FK_PERMIT_CAPACITY | PERMITS.CAPACITY_ID | DAILY_CAPACITY.CAPACITY_ID | NO ACTION | Protect referenced parent while children exist. |
| FK_RATE_ACTIVITY | PERMIT_RATES.ACTIVITY_ID | PARK_ACTIVITIES.ACTIVITY_ID | NO ACTION | Protect referenced parent while children exist. |
| FK_RATE_CATEGORY | PERMIT_RATES.CATEGORY_ID | VISITOR_CATEGORIES.CATEGORY_ID | NO ACTION | Protect referenced parent while children exist. |
| FK_REVENUE_PERMIT | REVENUE_LOGS.PERMIT_ID | PERMITS.PERMIT_ID | CASCADE | Remove dependent revenue records; production financial retention requires review. |
| FK_VISITOR_CATEGORY | VISITORS.CATEGORY_ID | VISITOR_CATEGORIES.CATEGORY_ID | NO ACTION | Protect referenced parent while children exist. |

Oracle has no declarative ON UPDATE CASCADE; keep identifiers stable.

## Implementation limitations

- Source dataset is synthetic according to the earlier dictionary; lecturer approval is needed if real data is mandatory.
- Revenue amount derivation requires confirmation from the loading script.
- Cross-table date, category and activity consistency is not guaranteed by individual foreign keys alone.
- SYSTEM_USERS and AUDIT_LOGS are operational tables, not imported visitor records.
- This document describes exported DDL; it does not independently execute or test the database.
