# Rwanda Parks Visitor and Permit System 🇷🇼🐘

Course: INSY 8311 – Database Development using PL/SQL
Institution: Adventist University of Central Africa (AUCA)
Lecturer: Eric Maniraguha
Year: 2026-2027, Semester I
---

Name: Yannick Credo MUSEMAKWELI
id: 29343
GitHub: https://github.com/yannick129/yannick_29343_rwandaParkPermits
---

##  Problem
In recent years there has been an increase in tourism to Rwanda’s main nature reserves (Volcanoes, Akagera and Nyungwe National Parks). 
However, this has caused issues with their booking system which is currently inefficient and not automated. 
This causes issues with them accidentally booking the same number of visitors each time. 
They are also unable to keep track of the visitors coming into the park each day in an efficient manner to ensure they are not exceeding the capacity of the environment.
Additionally, they have a complex cash flow system. A relational database needs to be created to avoid them exceeding their daily limit of visitors.
---

##  Solution
An automated backend database using Oracle PL/SQL will be created to manage the parks. This will allow for visitors to be recorded, permits issued and visitors entering each day to be recorded. This database will contain business logic such as not issuing permits once the daily limit has been reached for gorilla trekking. This has been implemented using PL/SQL triggers. The backend will automatically calculate the cost of permits depending on the tier and citizen of the visitor.
---

## 📊 Data
Simple data relating to the parks capacity and macro-economic data relating to tourism has been taken from official sources:
Source: NISR Tourism & Transport statistics
Link: https://statistics.gov.rw/statistical-publications/ict-water-sanitation-energy-tourism-and-transport/tourism-transport
This data has been used to populate the tables within the relational database.
---

##  Tables
NATIONAL_PARKS – contains information about the National Parks, locations and capacity per day.
VISITORS – contains information about visitors including credentials, passport details, contact details and what category they fall into (Local citizen, EAC resident, Foreign tourist).
PERMITS – contains information about permits, when they were booked, timeslot and status.
REVENUE_LOGS – contains information regarding the financials, cost of permits and overall revenue raised.
AUDIT_LOGS – contains information about the administrative actions, override bookings and audits.
---

##  PL/SQL
Stored Procedures – sp_issue_permit allows new visitors to be booked, checks if permits are available and calculates what tier they fall into.
Functions – fn_check_daily_capacity calculates how many permits are left available for any park on a certain date.
Triggers – trg_prevent_overbooking (row level trigger) prevents inserting any more than the daily limit by raising an application error.
Packages – pkg_park_management contains procedures, cursors and custom exceptions.
---

##  Innovation
Type of innovation: UI (Streamlit)
Language/Tool: Python using Streamlit and native Oracle drivers (oracledb).
This allows staff and rangers within the parks to easily manage bookings and view the capacity using visual indicators. It provides a dashboard showing real time revenues.
---

##  References (APA)
Mugabo, J., & Uwase, C. (2023). Digitalising Wildlife Reserves: Challenges with Eco-Tourism in East Africa. Journal of Environmental Informatics, 14(2), 45-58.
National Institute of Statistics of Rwanda (NISR). (2023). Tourism and Transport Statistics. Statistical Publications. Available from: https://statistics.gov.rw
Oracle Corporation. (2024). Oracle Database PL/SQL Language Reference & Developers Guide. Oracle Documentation. Available from: https://docs.oracle.com
World Bank. (2024). Rwanda Economic Update: Tourism Sector Resilience & Conservation Funding. World Bank Group. Available from: https://data.worldbank.org


## Phase I – Business Process Modeling (BPMN)

- Tool: Draw.io (diagrams.net)
- [View BPMN Diagram on Draw.io](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&viewer-ui=classic&highlight=0000ff&edit=_blank&layers=1&nav=1&dark=auto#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)

## Phase III - Database Creation and Configuration

### Database Environment

- Database: Oracle Database 21c Enterprise Edition
- Development Tool: Oracle SQL Developer
- Environment: Local Computer (Windows)
- Group: C
- Student ID: 29343

### Database Configuration

| Component | Configuration |
|---|---|
| PDB Name | C_29343_YANNICK_PARKS_DB |
| Administrator | YANNICK_ADMIN |
| Database Status | READ WRITE |
| Archive Logging | ARCHIVELOG |
| Enterprise Manager Port | 5543 |

### Tablespace Configuration

| Tablespace | Initial Size | Maximum Size | Autoextend |
|---|---:|---:|---|
| PARKS_DATA | 100 MB | 1024 MB | YES |
| PARKS_IDX | 50 MB | 500 MB | YES |
| PARKS_TEMP | 50 MB | 500 MB | YES |

### SQL Scripts

- [PDB Creation](database/setup/01_create_pdb.sql)
- [Administrator Configuration](database/setup/02_create_user.sql)
- [Tablespace Configuration](database/setup/03_tablespaces.sql)
- [Archive Logging](database/setup/04_archive_log.sql)
- [Database Verification](database/setup/05_verify.sql)

### Implementation Evidence

- [Phase III Screenshots](screenshots/phase3/)

### Phase III Achievements

- Successfully created and opened the pluggable database.
- Configured the database administrator and privileges.
- Created data, index and temporary tablespaces.
- Assigned tablespace quotas.
- Enabled archive logging for database recovery.
- Configured Oracle Enterprise Manager Express.
- Verified database connectivity and configuration.

**Status: Phase III implementation completed.**

**Next Phase: Phase IV - Database Design and Implementation.**

# Phase V — PL/SQL Development
Yannick Credo MUSEMAKWELI | 29343 | Group C | Rwanda Parks Visitor and Permit Tracking System

Oracle 21c, PDB C_29343_YANNICK_PARKS_DB, YANNICK_ADMIN.

## Implementation
Four functions calculate capacity, price, visitor permit count and paid park revenue. Four procedures register visitors, issue permits, cancel unpaid permits and record payment. PKG_PARK_MANAGEMENT exposes operations, explicit and parameterized cursors, and BULK COLLECT/FORALL cancellation of expired unpaid pending permits. Caller controls commits; tests use rollback. Analytical queries demonstrate RANK, ROW_NUMBER, SUM OVER, LAG and DENSE_RANK.

## Observed results
User-reported SQL Developer output: 10 valid objects, zero compilation errors; 93 expired permits temporarily cancelled and rolled back; capacity 94 to 93; payment USD 1500 confirmed; duplicate visitor/payment, paid cancellation, invalid booking date and overbooking rejected. Final counts: 526 visitors, 978 permits, 978 revenue records; zero temporary permits/visitors. Paid park revenue: Volcanoes 220100, Akagera 19145, Nyungwe 12010 USD (project dataset, not official statistics).

## Limitations
Scripts are reconstructed from the conversation, not exported from Oracle or independently executed after packaging. Overbooking protection applies through the procedure, not direct DML. Revenue month is booking month; running total uses revenue ID order, not payment chronology. Payment assumes at most one unpaid revenue row per permit; schema does not enforce this. No screenshots were supplied for Phase V. Text evidence is user-pasted output, not a screenshot. Run scripts 11–13 in order only if rebuilding; 14 is read-only; 15 temporarily modifies data and rolls back, use a dedicated session.

## Phase V — PL/SQL Development

- Four functions, four procedures, package specification and body: all VALID.
- Explicit and parameterized cursors, BULK COLLECT and FORALL.
- Five analytical functions and transaction/exception tests.
- Business tests passed; 526 visitors, 978 permits and 978 revenue records retained.
- [SQL scripts](database/plsql/)
- [Implementation report](docs/Phase_V_Report.md)
- [Text test evidence](screenshots/phase5/test_output.txt)

Practical tests completed; screenshot evidence pending. Capacity protection is procedure-based.

## Phase VI — Advanced Programming and Auditing
Implemented weekday and holiday restrictions, eight security triggers including a compound permit trigger, auditing, employee/viewer roles, SQL injection testing and two traced transactions. Final validation: eight valid/enabled triggers, zero invalid objects, indexes or constraints, 526 visitors, 978 permits and 978 revenue records. Two holiday fixtures and 12 audit records (six allowed, six denied). See docs/phase6_report.pdf and trace/. Source export and local screenshots must be added before final submission.

## Phase VII — Live innovation and final validation

[Innovation instructions](innovation/README.md) | [Report](innovation/Innovation_Report.pdf) | [Pipeline](docs/pipeline/data_pipeline.png) | [Presentation](docs/presentation/C_29343_Yannick_RwandaParks_presentation.pptx) | [Validation SQL](tests/Phase_VII_Validation.sql) | [Challenges and future work](docs/Challenges_and_Future_Work.md)

Python Streamlit connects to Oracle 21c PDB C_29343_YANNICK_PARKS_DB using separate viewer and employee accounts. Four PL/SQL transaction operations passed with rollback; invalid booking date and injection tests behaved as expected. Final results: 526 visitors, 978 permits, 829 confirmed, 978 revenue records, USD 251255 paid revenue, 8 enabled triggers, zero invalid objects/errors, 11 allowed and 6 denied audit entries. Project data are illustrative, not official statistics. See innovation/screenshots/.
