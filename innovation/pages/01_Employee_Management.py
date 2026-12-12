
import streamlit as st
import oracledb
import pandas as pd
from datetime import datetime, date

st.set_page_config(
    page_title="Employee Management",
    page_icon="👤",
    layout="wide"
)

st.title("Employee Management")
st.caption("Yannick Credo MUSEMAKWELI | 29343 | Group C")

# Database authentication

password = st.sidebar.text_input(
    "PARKS_EMPLOYEE Password",
    type="password"
)

if not password:
    st.info("Enter your employee password.")
    st.stop()

# Database connection

def connect():
    return oracledb.connect(
        user="PARKS_EMPLOYEE",
        password=password,
        dsn="localhost:1521/C_29343_YANNICK_PARKS_DB"
    )

# Execute SELECT queries

def query(sql, params=None):
    with connect() as conn:
        with conn.cursor() as cur:
            cur.execute(sql, params or {})
            return pd.DataFrame(
                cur.fetchall(),
                columns=[c[0] for c in cur.description]
            )

# Verify employee identity

try:
    identity = query("""
        SELECT USER AS DB_USER,
        SYS_CONTEXT('USERENV','CON_NAME') AS PDB
        FROM DUAL
    """)

    st.sidebar.success("Employee connected")
    st.sidebar.write(identity.iloc[0]["DB_USER"])
    st.sidebar.caption(identity.iloc[0]["PDB"])

except oracledb.DatabaseError as e:
    st.error(str(e))
    st.stop()

# Transaction testing mode

test_mode = st.sidebar.checkbox(
    "Test Mode (Rollback)",
    value=True
)

if test_mode:
    st.sidebar.info("Test transactions will be rolled back.")
else:
    st.sidebar.warning("Successful transactions will be saved.")

# Execute Oracle PL/SQL procedures

def execute_procedure(name, params):
    try:
        with connect() as conn:
            try:
                with conn.cursor() as cur:
                    cur.callproc(
                        "YANNICK_ADMIN." + name,
                        params
                    )

                if test_mode:
                    conn.rollback()
                    st.success(
                        "TEST PASSED: Operation allowed. "
                        "Changes rolled back."
                    )
                else:
                    conn.commit()
                    st.success(
                        "Operation completed successfully."
                    )

            except oracledb.DatabaseError as e:
                conn.rollback()
                st.error(f"Operation rejected: {e}")

    except oracledb.DatabaseError as e:
        st.error(str(e))

# Navigation

module = st.sidebar.radio(
    "Management Modules",
    [
        "Overview",
        "Register Visitor",
        "Issue Permit",
        "Cancel Permit",
        "Record Payment",
        "Available Capacity",
        "Search Visitors"
    ]
)

# 1. Employee Dashboard

if module == "Overview":

    st.header("Employee Dashboard")

    a, b, c = st.columns(3)

    a.metric("Visitors", int(query("""
        SELECT COUNT(*) AS TOTAL
        FROM YANNICK_ADMIN.VISITORS
    """).iloc[0]["TOTAL"]))

    b.metric("Permits", int(query("""
        SELECT COUNT(*) AS TOTAL
        FROM YANNICK_ADMIN.PERMITS
    """).iloc[0]["TOTAL"]))

    c.metric("National Parks", int(query("""
        SELECT COUNT(*) AS TOTAL
        FROM YANNICK_ADMIN.NATIONAL_PARKS
    """).iloc[0]["TOTAL"]))

    st.info(
        "All transactions are controlled by "
        "Oracle PL/SQL procedures and security triggers."
    )

    if test_mode:
        st.warning("Transaction testing mode is active.")

# 2. Register Visitor

elif module == "Register Visitor":

    st.header("Register New Visitor")

    categories = query("""
        SELECT CATEGORY_ID, CATEGORY_NAME
        FROM YANNICK_ADMIN.VISITOR_CATEGORIES
        ORDER BY CATEGORY_ID
    """)

    with st.form("visitor_form"):

        visitor_id = st.text_input(
            "Visitor ID", max_chars=10
        )

        first_name = st.text_input(
            "First Name", max_chars=80
        )

        last_name = st.text_input(
            "Last Name", max_chars=80
        )

        category = st.selectbox(
            "Visitor Category",
            categories["CATEGORY_ID"].tolist(),
            format_func=lambda x: categories.loc[
                categories["CATEGORY_ID"] == x,
                "CATEGORY_NAME"
            ].iloc[0]
        )

        submitted = st.form_submit_button(
            "Register Visitor"
        )

        if submitted:

            if (
                visitor_id.strip()
                and first_name.strip()
                and last_name.strip()
            ):

                execute_procedure(
                    "SP_REGISTER_VISITOR",
                    [
                        visitor_id.strip(),
                        int(category),
                        first_name.strip(),
                        last_name.strip()
                    ]
                )

            else:
                st.warning("Complete all required fields.")

# 3. Issue Permit

elif module == "Issue Permit":

    st.header("Issue New Permit")

    with st.form("permit_form"):

        permit_id = st.text_input(
            "Permit ID", max_chars=15
        )

        visitor_id = st.text_input(
            "Visitor ID", max_chars=10
        )

        rate_id = st.number_input(
            "Rate ID", min_value=1, step=1
        )

        capacity_id = st.number_input(
            "Capacity ID", min_value=1, step=1
        )

        booking_date = st.date_input(
            "Booking Date", date.today()
        )

        time_slot = st.text_input(
            "Time Slot", value="08:00", max_chars=5
        )

        submitted = st.form_submit_button("Issue Permit")

        if submitted:

            if permit_id.strip() and visitor_id.strip():

                try:
                    datetime.strptime(time_slot, "%H:%M")

                    execute_procedure(
                        "SP_ISSUE_PERMIT",
                        [
                            permit_id.strip(),
                            visitor_id.strip(),
                            int(rate_id),
                            int(capacity_id),
                            datetime.combine(
                                booking_date,
                                datetime.min.time()
                            ),
                            time_slot
                        ]
                    )

                except ValueError:
                    st.warning("Use HH:MM for the time slot.")

            else:
                st.warning("Enter the permit and visitor IDs.")

    st.subheader("Available Permit Rates")

    st.dataframe(query("""
        SELECT RATE_ID, ACTIVITY_ID, CATEGORY_ID,
               PERMIT_PRICE, CURRENCY
        FROM YANNICK_ADMIN.PERMIT_RATES
        ORDER BY RATE_ID
    """))

# 4. Cancel Permit

elif module == "Cancel Permit":

    st.header("Cancel Permit")

    with st.form("cancel_form"):

        permit_id = st.text_input(
            "Permit ID", max_chars=15
        )

        submitted = st.form_submit_button("Cancel Permit")

        if submitted:

            if permit_id.strip():

                execute_procedure(
                    "SP_CANCEL_PERMIT",
                    [permit_id.strip()]
                )

            else:
                st.warning("Enter a permit ID.")

# 5. Record Payment

elif module == "Record Payment":

    st.header("Record Permit Payment")

    with st.form("payment_form"):

        revenue_id = st.number_input(
            "Revenue ID", min_value=1, step=1
        )

        permit_id = st.text_input(
            "Permit ID", max_chars=15
        )

        submitted = st.form_submit_button("Record Payment")

        if submitted:

            if permit_id.strip():

                execute_procedure(
                    "SP_RECORD_PAYMENT",
                    [
                        int(revenue_id),
                        permit_id.strip()
                    ]
                )

            else:
                st.warning("Enter a permit ID.")

# 6. Available Capacity

elif module == "Available Capacity":

    st.header("Daily Capacity Management")

    capacity = query("""
        SELECT D.CAPACITY_ID,
               A.ACTIVITY_NAME,
               D.VISIT_DATE,
               D.DAILY_CAPACITY,
               COUNT(P.PERMIT_ID) AS BOOKED,
               GREATEST(
                   D.DAILY_CAPACITY - COUNT(P.PERMIT_ID),
                   0
               ) AS AVAILABLE
        FROM YANNICK_ADMIN.DAILY_CAPACITY D
        JOIN YANNICK_ADMIN.PARK_ACTIVITIES A
          ON D.ACTIVITY_ID = A.ACTIVITY_ID
        LEFT JOIN YANNICK_ADMIN.PERMITS P
          ON D.CAPACITY_ID = P.CAPACITY_ID
         AND P.PERMIT_STATUS IN ('Confirmed','Pending')
        GROUP BY D.CAPACITY_ID,
                 A.ACTIVITY_NAME,
                 D.VISIT_DATE,
                 D.DAILY_CAPACITY
        ORDER BY D.VISIT_DATE
    """)

    activity = st.selectbox(
        "Activity",
        ["All"] + sorted(
            capacity["ACTIVITY_NAME"].unique().tolist()
        )
    )

    if activity != "All":

        capacity = capacity[
            capacity["ACTIVITY_NAME"] == activity
        ]

    st.metric("Capacity Records", len(capacity))

    st.dataframe(capacity)

# 7. Secure Visitor Search

elif module == "Search Visitors":

    st.header("Secure Visitor Search")

    visitor_id = st.text_input("Visitor ID")

    if st.button("Search"):

        results = query("""
            SELECT VISITOR_ID,
                   FIRST_NAME,
                   LAST_NAME,
                   CATEGORY_ID
            FROM YANNICK_ADMIN.VISITORS
            WHERE VISITOR_ID = :visitor_id
        """, {"visitor_id": visitor_id})

        st.write("Matching visitors:", len(results))

        st.dataframe(results)

        st.caption(
            "SQL bind parameters protect this search "
            "against SQL injection."
        )

st.divider()
st.caption(
    "Rwanda Parks Management System | "
    "Oracle Database 21c | Phase VII"
)
