# Rwanda Parks Visitor and Permit Tracking System

**Student:** Yannick Credo MUSEMAKWELI | **ID:** 29343 | **Group:** C  
**Course:** INSY 8311 – Database Development using PL/SQL  
**Institution:** Adventist University of Central Africa (AUCA)  
**Lecturer:** Eric Maniraguha | **Academic year:** 2026–2027, Semester I

[GitHub repository](https://github.com/yannick129/yannick_29343_rwandaParkPermits) · [Presentation](innovation/presentation/C_29343_Yannick_RwandaParks_presentation.pptx) · [Innovation report](innovation/Innovation_Report.pdf)

## Project overview

This academic project demonstrates a centralized Oracle database for managing visitors, national parks, activities, permit reservations, daily capacity, payments and management reporting. It covers Volcanoes, Akagera and Nyungwe National Parks. The system addresses potential booking duplication, overbooking, inconsistent records, unauthorized modifications and difficulties tracking revenue. It is a prototype, not an official operational park booking service.

## Objectives

- Maintain consistent visitor, activity, permit and payment records.
- Prevent overbooking through capacity checks, locking and database triggers.
- Determine permit prices by activity and visitor category.
- Automate booking, cancellation and payment workflows using PL/SQL.
- Enforce access control and maintain audit records.
- Provide interactive reporting and user-friendly web interfaces.

## Architecture

```mermaid
flowchart TD
    A[Management / Employee / Visitor] --> B[Streamlit interface]
    B --> C[Python and oracledb]
    C --> D[Oracle PL/SQL procedures, functions and packages]
    D --> E[Oracle tables and constraints]
    E --> F[Security triggers and audit logs]
    E --> G[Reporting views]
    G --> B
```

## Phase I – Business process modeling

The booking workflow covers visitor registration, park and activity selection, capacity validation, category-based pricing, pending permit creation, employee payment recording, confirmation and reporting. Unpaid eligible permits can be cancelled.

- [Project proposal](docs/proposal/Project%20Proposal.pdf)
- [Business process explanation](docs/business_proccess/business_process_explanation.pdf)
- Tool: Draw.io (diagrams.net)
- [View BPMN Diagram on Draw.io](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&viewer-ui=classic&highlight=0000ff&edit=_blank&layers=1&nav=1&dark=auto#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)

## Phase II – Data sourcing and normalization

### Dataset card

| Item | Description |
|---|---|
| File | [park_permits_with_visitor_names.csv](data/raw_data/park_permits_with_visitor_names.csv) |
| Format | CSV, 17 fields |
| Raw size | 1,000 records |
| Record meaning | One permit booking with visitor, park, activity, capacity, price and status information |
| Provenance | Illustrative project dataset; original source, collection date and reuse license not independently verified |
| Contextual reference | [NISR tourism and transport statistics](https://statistics.gov.rw/statistical-publications/ict-water-sanitation-energy-tourism-and-transport/tourism-transport) |

The dataset is not verified as official NISR booking data. All reported figures are academic project results. Visitor names should be treated as potentially personal information until their synthetic or anonymized status is confirmed.

### Normalization

- UNF: combined booking dataset containing repeated visitor and park information.
- 1NF: atomic field values and individual booking records.
- 2NF: separate attributes that depend on only part of a composite business key.
- 3NF: separate transitive dependencies into visitor categories, parks, activities, rates and capacity tables.

For example, park name depends on park ID, not permit ID; permit price depends on activity and visitor category. Separating these entities reduces duplication and update anomalies.

## Phase III – Database creation and configuration

| Component | Configuration |
|---|---|
| Database | Oracle Database 21c Enterprise Edition |
| Tool | Oracle SQL Developer, Windows |
| PDB | `C_29343_YANNICK_PARKS_DB` |
| Administrator | `YANNICK_ADMIN` |
| Open mode | READ WRITE |
| Recovery mode | ARCHIVELOG |
| Enterprise Manager Express | Port 5543 |

| Tablespace | Initial | Maximum | Autoextend |
|---|---:|---:|---|
| PARKS_DATA | 100 MB | 1024 MB | YES |
| PARKS_IDX | 50 MB | 500 MB | YES |
| PARKS_TEMP | 50 MB | 500 MB | YES |

[Setup scripts](database/setup/) · [Implementation evidence](screenshots/phase3/)

## Phase IV – Database design, implementation and loading

### Entity relationship diagram

![Physical ERD](docs/design/ERD.png)

[Editable Graphviz source](docs/design/erd.dot) · [Graphviz online editor](https://dreampuf.github.io/GraphvizOnline/) · [Data dictionary](docs/design/data_dictionary.md) · [Phase IV report](docs/design/Phase_IV_Report.md) · [Oracle schema export](docs/design/phase4_database_structure.txt)

The original physical ERD represents the Phase IV schema; later security and visitor authentication extensions are not included in this diagram.

| Main table | Purpose |
|---|---|
| NATIONAL_PARKS | Park identifiers and names |
| PARK_ACTIVITIES | Activities offered by parks |
| VISITOR_CATEGORIES | Local, EAC resident and foreign tourist categories |
| VISITORS | Visitor identity, names and category |
| PERMIT_RATES | Activity/category pricing in USD |
| DAILY_CAPACITY | Activity capacity by visit date |
| PERMITS | Visitor bookings, rate, capacity, booking date, time slot and status |
| REVENUE_LOGS | Payment status and amount |
| SYSTEM_USERS | System user identities and roles |
| AUDIT_LOGS | Audited actions |

One park has many activities; each activity has rates and daily capacity records; each visitor may have many permits; a permit may have multiple revenue records under the physical schema.

### Integrity and indexes

Phase IV implemented 59 named table constraints: 10 primary keys, 6 unique constraints, 10 foreign keys, 6 check constraints and 27 NOT NULL constraints. Defaults initialize permit and payment status. Foreign key deletion rules include CASCADE (permit to revenue), SET NULL (user to audit) and NO ACTION (park to activity). Oracle does not provide ON UPDATE CASCADE for foreign keys.

25 valid indexes were present at Phase IV completion, including foreign key, composite and function-based indexes. Index storage uses PARKS_IDX.

### ETL and validation

| Quality step | Records |
|---|---:|
| Raw staging records | 1,000 |
| Duplicate records removed | 10 |
| Distinct records | 990 |
| Invalid price formats repaired | 6 |
| Missing booking dates rejected | 12 |
| Valid permits loaded | 978 |

`STG_PARK_PERMITS` receives raw text; `CLN_PARK_PERMITS` stores cleaned records; `REJ_PARK_PERMITS` retains rejected records and reasons. Parent tables are loaded before dependent tables. Validation checked orphan records, duplicate identifiers, date consistency, constraints, indexes and views.

### Reporting views

- `VW_PERMIT_DETAILS`: joined booking details.
- `VW_PARK_REVENUE`: paid revenue grouped by park and currency.
- `VW_CONFIRMED_PERMITS`: read-only confirmed bookings.

[DDL scripts](database/ddl/) · [ETL scripts](database/dml/) · [Constraint and validation tests](database/Test_Scripts/) · [Screenshots](screenshots/phase4/)

## Phase V – PL/SQL development

| Procedures | Functions |
|---|---|
| SP_REGISTER_VISITOR | FN_CHECK_DAILY_CAPACITY |
| SP_ISSUE_PERMIT | FN_PERMIT_PRICE |
| SP_CANCEL_PERMIT | FN_VISITOR_PERMIT_COUNT |
| SP_RECORD_PAYMENT | FN_PARK_REVENUE |

`PKG_PARK_MANAGEMENT` groups operations and demonstrates explicit and parameterized cursors, BULK COLLECT and FORALL. Analytical queries use RANK, DENSE_RANK, ROW_NUMBER, SUM OVER and LAG. Exceptions use custom application errors. The caller controls COMMIT and ROLLBACK.

Permit issuance locks the capacity record and validates category, activity, dates and remaining capacity. Payment recording confirms the permit; duplicate payments and cancellation of paid permits are rejected. Tests demonstrated capacity changing from 94 to 93, payment of USD 1,500, and bulk cancellation of 93 expired pending permits, with test changes rolled back.

[PL/SQL scripts and tests](database/plsql%20phase%205/)

## Phase VI – Advanced programming, security and auditing

- Eight enabled security triggers, including compound trigger `TRG_PERMITS_SECURITY` for permit validation.
- Weekday and holiday DML restrictions, with weekend operations allowed under academic test rules.
- HOLIDAYS table, audit sequence and autonomous audit logging.
- Employee and viewer roles with restricted privileges; viewers access reporting views, employees execute authorized procedures.
- Bind-variable SQL injection prevention.
- SQL Trace and TKPROF analysis for visitor registration and permit issuance.
- Composite index `IDX_PERMIT_CAP_STATUS` on `(capacity_id, permit_status)` removed additional table access from the tested capacity query plan. A runtime speedup was not measured.

Security tests demonstrated denied weekday insert/update/delete, allowed weekend insert, denied holiday insert, rejected direct overbooking and invalid booking dates. The Phase VI baseline contained 27 valid indexes, eight valid enabled triggers and zero invalid objects or compilation errors.

[Security scripts](database/plsql%20phase%206/triggers/) · [Verification queries](database/plsql%20phase%206/querries/) · [Phase VI report](docs/phase6/phase6_report.pdf) · [Performance analysis](docs/phase6/performance_analysis.md) · [Visitor trace report](docs/phase6/visitor_tkprof.txt) · [Permit trace report](docs/phase6/permit_tkprof.txt) · [Screenshots](screenshots/phase6/)

## Phase VII – Innovation and final validation

The innovation is an interactive Streamlit web application connected to Oracle through Python and oracledb. It makes database operations accessible without requiring users to write SQL.

| Dashboard | Features |
|---|---|
| Management | Permit statistics, revenue charts, park/status filters and reporting |
| Employee | Visitor registration, permit issuance, cancellation, payment recording, capacity monitoring and secure search |
| Visitor | Personal profile, permits and payment history; extended design adds self-registration, email/password authentication, park/activity selection and self-service booking |

The original management and employee dashboards were tested. The extended visitor portal uses bcrypt hashing, session tokens and ownership-filtered procedures; full end-to-end verification of the extended registration and booking workflow remains pending. No real payment gateway is integrated.

[Application source](innovation/app.py) · [Employee page](innovation/pages/01_Employee_Management.py) · [Visitor page](innovation/pages/02_Visitor_Dashboard.py) · [Innovation instructions](innovation/README.md) · [Innovation report](innovation/Innovation_Report.pdf) · [Testing files](database/tests%20phase%207/Phase_VII_Testing_Files/tests/) · [Presentation](innovation/presentation/C_29343_Yannick_RwandaParks_presentation.pptx)

### Data pipeline

![Data pipeline](innovation/pipeline/data_pipeline.png)

[Editable Draw.io source](innovation/pipeline/data_pipeline.drawio) · [Open Draw.io](https://app.diagrams.net/)

Data source → quality analysis and design → database setup → cleaning and loading → PL/SQL business logic → security and performance → innovation → final reports.

## Verified baseline results

These results were recorded before the latest visitor portal extension; subsequent committed transactions may change them.

| Metric | Result |
|---|---:|
| National parks | 3 |
| Activities | 3 |
| Visitor categories | 3 |
| Visitors | 526 |
| Daily capacity records | 610 |
| Permits | 978 |
| Confirmed | 829 |
| Pending | 99 |
| Cancelled | 50 |
| Revenue records | 978 |
| Paid revenue (USD) | 251,255 |
| Enabled security triggers | 8 |
| Invalid database objects | 0 |
| Compilation errors | 0 |
| Remaining temporary test visitors/permits | 0 |
| Allowed audit entries | 11 |
| Denied audit entries | 6 |

| Park | Permits | Paid revenue (USD) |
|---|---:|---:|
| Volcanoes | 360 | 220,100 |
| Akagera | 434 | 19,145 |
| Nyungwe | 184 | 12,010 |
| Total | 978 | 251,255 |

## How to run

### Database

1. Install Oracle Database 21c and Oracle SQL Developer.
2. Review and run the setup scripts in numerical order with appropriate administrative privileges. Connect to the project PDB as YANNICK_ADMIN.
3. Run Phase IV DDL scripts 01–04, create staging tables using script 05, import the CSV using SQL Developer, then run cleaning and loading scripts 06–07.
4. Run Phase IV tests 08–10 in a dedicated test session.
5. Compile Phase V functions, procedures and package (11–13), then run analytical queries and tests (14–15).
6. Review Phase VI security scripts 01–08 and verification queries. Configure roles and account passwords locally.
7. Verify object status and compilation errors before launching the application.

Scripts are for controlled setup or testing, not blind execution against an existing database. Some packaged scripts were reconstructed from implementation work rather than exported verbatim; review against the live schema before rebuilding. The visitor self-service extension may require additional database objects beyond the original scripts.

### Streamlit application

```bash
git clone https://github.com/yannick129/yannick_29343_rwandaParkPermits.git
cd yannick_29343_rwandaParkPermits/innovation
python -m pip install -r requirements.txt
python -m pip install bcrypt
python -m streamlit run app.py
```

Open `http://localhost:8501` (or the port displayed in the terminal). The local Oracle service is `localhost:1521/C_29343_YANNICK_PARKS_DB`. Use the configured viewer and employee accounts. If using the extended visitor portal, configure `PARKS_WEB_PASSWORD` in the launching environment and ensure its required procedures and tables exist. Never commit passwords or session tokens.

## Challenges, limitations and future work

Data duplicates and invalid formats were addressed through staging and cleaning. Concurrency was addressed through record locking and capacity validation. Compound triggers addressed mutating-table restrictions; role separation and bind variables improved security. Index analysis improved the tested execution-plan structure.

Remaining work includes verified dataset provenance and licensing, complete holiday calendar, final visitor portal testing, updated ERD and deployment scripts, email/category verification, stronger session security, real payment integration, time-slot-specific capacity, and production deployment. Revenue analytics use booking periods rather than actual payment timestamps. The prototype does not establish actual park attendance or official financial statistics.

[Challenges and future work](innovation/Challenges_and_Future_Work.md) · [Research log](docs/research/research_log.md)

## References

National Institute of Statistics of Rwanda. (n.d.). *Tourism and transport statistics*. https://statistics.gov.rw/ (contextual reference, not verified booking dataset source).

Oracle Corporation. (n.d.). *Oracle Database 21c documentation*. https://docs.oracle.com/en/database/oracle/oracle-database/21/

Streamlit. (n.d.). *Streamlit documentation*. https://docs.streamlit.io/

Oracle Corporation. (n.d.). *python-oracledb documentation*. https://python-oracledb.readthedocs.io/

JGraph. (n.d.). *Draw.io documentation*. https://www.drawio.com/doc/

---

**Academic project status:** Core database implementation, PL/SQL, security and original innovation demonstrated; visitor self-service extension requires final verification.
