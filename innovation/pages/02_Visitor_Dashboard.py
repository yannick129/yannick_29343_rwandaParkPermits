
# Author: Yannick Credo MUSEMAKWELI
# Student ID: 29343
# Group: C
# Project: Rwanda Parks Visitor and Permit Tracking System

import streamlit as st
import oracledb
import pandas as pd
import bcrypt
import secrets
import os

st.set_page_config(
    page_title="Rwanda Parks Visitor Portal",
    page_icon="🌳",
    layout="wide"
)

DSN = "localhost:1521/C_29343_YANNICK_PARKS_DB"
DB_USER = "PARKS_WEB_APP"
DB_PASSWORD = os.getenv("PARKS_WEB_PASSWORD")

st.title("🌳 Rwanda Parks Visitor Portal")
st.caption("Explore • Discover • Book • Experience Rwanda")

if not DB_PASSWORD:
    st.error("Application database password is not configured.")
    st.stop()


# ==========================================
# DATABASE CONNECTION
# ==========================================

def connect():
    return oracledb.connect(
        user=DB_USER,
        password=DB_PASSWORD,
        dsn=DSN
    )


def query(sql, params=None):
    with connect() as conn:
        with conn.cursor() as cur:
            cur.execute(sql, params or {})
            columns = [c[0] for c in cur.description]
            return pd.DataFrame(
                cur.fetchall(),
                columns=columns
            )


def personal_data(procedure):
    with connect() as conn:
        with conn.cursor() as cur:
            with conn.cursor() as result:
                cur.callproc(
                    "YANNICK_ADMIN." + procedure,
                    [st.session_state.visitor_token, result]
                )

                columns = [
                    c[0] for c in result.description
                ]

                return pd.DataFrame(
                    result.fetchall(),
                    columns=columns
                )


def show_error(error):
    if isinstance(error, oracledb.DatabaseError):
        detail = error.args[0]

        if detail.code == 20112:
            st.session_state.visitor_token = None
            st.warning("Session expired. Please sign in again.")
            st.rerun()

        elif 20000 <= detail.code <= 20999:
            st.error(detail.message.splitlines()[0])

        else:
            st.error("Database operation failed. Contact support.")
    else:
        st.error("Operation failed. Please try again.")


# ==========================================
# SESSION MANAGEMENT
# ==========================================

if "visitor_token" not in st.session_state:
    st.session_state.visitor_token = None


# ==========================================
# REGISTRATION
# ==========================================

def register(first_name, last_name, email, password):

    password_hash = bcrypt.hashpw(
        password.encode("utf-8"),
        bcrypt.gensalt(rounds=12)
    ).decode("utf-8")

    with connect() as conn:
        with conn.cursor() as cur:

            visitor_id = cur.var(str, size=10)

            cur.callproc(
                "YANNICK_ADMIN.SP_WEB_REGISTER_VISITOR",
                [
                    first_name,
                    last_name,
                    email,
                    password_hash,
                    visitor_id
                ]
            )

            conn.commit()

            return visitor_id.getvalue()


# ==========================================
# AUTHENTICATION
# ==========================================

def login(email, password):

    if len(password.encode("utf-8")) > 72:
        return False

    with connect() as conn:
        with conn.cursor() as cur:

            visitor_id = cur.var(str, size=10)
            password_hash = cur.var(str, size=255)
            account_status = cur.var(str, size=15)

            cur.callproc(
                "YANNICK_ADMIN.SP_WEB_LOGIN",
                [
                    email,
                    visitor_id,
                    password_hash,
                    account_status
                ]
            )

            stored_hash = password_hash.getvalue()

            if not stored_hash:
                return False

            if account_status.getvalue() != "Active":
                return False

            valid = bcrypt.checkpw(
                password.encode("utf-8"),
                stored_hash.encode("utf-8")
            )

            if not valid:
                return False

            token = secrets.token_hex(32)

            cur.callproc(
                "YANNICK_ADMIN.SP_WEB_CREATE_SESSION",
                [visitor_id.getvalue(), token]
            )

            conn.commit()

            st.session_state.visitor_token = token

            return True


# ==========================================
# PUBLIC HOME PAGE
# ==========================================

if not st.session_state.visitor_token:

    st.header("Discover Rwanda's National Parks")

    col1, col2, col3 = st.columns(3)

    with col1:
        st.subheader("🦍 Volcanoes")
        st.write("Gorilla Trekking")

    with col2:
        st.subheader("🦒 Akagera")
        st.write("Game Drive")

    with col3:
        st.subheader("🌿 Nyungwe")
        st.write("Chimpanzee Trekking")

    st.divider()

    login_tab, register_tab = st.tabs(
        ["Sign In", "Create Account"]
    )

    with login_tab:

        st.subheader("Welcome back")

        with st.form("visitor_login"):

            email = st.text_input("Email address")

            password = st.text_input(
                "Password",
                type="password"
            )

            submitted = st.form_submit_button(
                "Sign In",
                type="primary"
            )

            if submitted:
                try:
                    if login(email.strip(), password):
                        st.rerun()
                    else:
                        st.error("Invalid email or password.")

                except Exception as error:
                    show_error(error)

    with register_tab:

        st.subheader("Create your visitor account")

        with st.form("visitor_registration"):

            col1, col2 = st.columns(2)

            first_name = col1.text_input(
                "First Name", max_chars=80
            )

            last_name = col2.text_input(
                "Last Name", max_chars=80
            )

            email = st.text_input(
                "Email Address", max_chars=254
            )

            password = st.text_input(
                "Create Password",
                type="password"
            )

            confirm_password = st.text_input(
                "Confirm Password",
                type="password"
            )

            st.info(
                "New accounts initially use Foreign Tourist "
                "pricing until category eligibility is verified."
            )

            submitted = st.form_submit_button(
                "Create Account",
                type="primary"
            )

            if submitted:

                if not all([
                    first_name.strip(),
                    last_name.strip(),
                    email.strip(),
                    password
                ]):
                    st.error("Complete all required fields.")

                elif len(password) < 12:
                    st.error(
                        "Password must have at least 12 characters."
                    )

                elif len(password.encode("utf-8")) > 72:
                    st.error("Password is too long.")

                elif password != confirm_password:
                    st.error("Passwords do not match.")

                else:
                    try:
                        visitor_id = register(
                            first_name.strip(),
                            last_name.strip(),
                            email.strip(),
                            password
                        )

                        st.success(
                            f"Account created! Visitor ID: "
                            f"{visitor_id}. You can now sign in."
                        )

                    except Exception as error:
                        show_error(error)

    st.stop()


# ==========================================
# AUTHENTICATED VISITOR
# ==========================================

try:

    profile = personal_data("SP_WEB_MY_PROFILE")

    if profile.empty:
        st.session_state.visitor_token = None
        st.rerun()

    visitor = profile.iloc[0]

    st.sidebar.success(
        f"Welcome, {visitor['FIRST_NAME']}"
    )

    st.sidebar.write(
        "Visitor ID:", visitor["VISITOR_ID"]
    )

    page = st.sidebar.radio(
        "Visitor Services",
        [
            "Overview",
            "Explore Parks",
            "Book a Permit",
            "My Permits",
            "My Payments",
            "Permit Prices",
            "My Profile"
        ]
    )

    if st.sidebar.button("Logout"):

        with connect() as conn:
            with conn.cursor() as cur:

                cur.callproc(
                    "YANNICK_ADMIN.SP_WEB_LOGOUT",
                    [st.session_state.visitor_token]
                )

                conn.commit()

        st.session_state.visitor_token = None
        st.rerun()

    permits = personal_data("SP_WEB_MY_PERMITS")
    payments = personal_data("SP_WEB_MY_PAYMENTS")


    # ======================================
    # OVERVIEW
    # ======================================

    if page == "Overview":

        st.header(f"Welcome, {visitor['FIRST_NAME']}!")

        confirmed = len(
            permits[
                permits["PERMIT_STATUS"] == "Confirmed"
            ]
        )

        pending = len(
            permits[
                permits["PERMIT_STATUS"] == "Pending"
            ]
        )

        paid = payments[
            payments["PAYMENT_STATUS"] == "Paid"
        ]["AMOUNT"].sum()

        c1, c2, c3, c4 = st.columns(4)

        c1.metric("My Permits", len(permits))
        c2.metric("Confirmed", confirmed)
        c3.metric("Pending", pending)
        c4.metric("Total Paid", f"${paid:,.2f}")

        st.subheader("My Recent Bookings")

        if permits.empty:
            st.info("You have not booked any permits yet.")
        else:
            st.dataframe(permits, hide_index=True)


    # ======================================
    # EXPLORE PARKS
    # ======================================

    elif page == "Explore Parks":

        st.header("Explore National Parks")

        parks = query("""
            SELECT
                p.park_name,
                a.activity_name
            FROM YANNICK_ADMIN.NATIONAL_PARKS p
            JOIN YANNICK_ADMIN.PARK_ACTIVITIES a
                ON p.park_id = a.park_id
            ORDER BY p.park_name
        """)

        for _, park in parks.iterrows():

            with st.container(border=True):

                st.subheader(park["PARK_NAME"])
                st.write("Activity:", park["ACTIVITY_NAME"])


    # ======================================
    # BOOK A PERMIT
    # ======================================

    elif page == "Book a Permit":

        st.header("Book Your Adventure")

        availability = query("""
            SELECT *
            FROM YANNICK_ADMIN.VW_WEB_AVAILABILITY
            WHERE visit_date >= TRUNC(SYSDATE)
              AND available_slots > 0
            ORDER BY visit_date
        """)

        if availability.empty:
            st.warning("No future booking dates available.")

        else:

            park = st.selectbox(
                "Select National Park",
                sorted(
                    availability["PARK_NAME"].unique()
                )
            )

            park_data = availability[
                availability["PARK_NAME"] == park
            ]

            activity = st.selectbox(
                "Select Activity",
                sorted(
                    park_data["ACTIVITY_NAME"].unique()
                )
            )

            dates = park_data[
                park_data["ACTIVITY_NAME"] == activity
            ].copy()

            dates["DATE_LABEL"] = (
                pd.to_datetime(dates["VISIT_DATE"])
                .dt.strftime("%d %B %Y")
                + " | "
                + dates["AVAILABLE_SLOTS"].astype(str)
                + " available"
            )

            capacity_id = st.selectbox(
                "Select Visit Date",
                dates["CAPACITY_ID"].tolist(),
                format_func=lambda value: dates.loc[
                    dates["CAPACITY_ID"] == value,
                    "DATE_LABEL"
                ].iloc[0]
            )

            selected = dates[
                dates["CAPACITY_ID"] == capacity_id
            ].iloc[0]

            time_slot = st.selectbox(
                "Preferred Time",
                ["08:00", "10:00", "14:00"]
            )

            price = query("""
                SELECT
                    r.permit_price,
                    r.currency
                FROM YANNICK_ADMIN.PERMIT_RATES r
                JOIN YANNICK_ADMIN.VISITOR_CATEGORIES c
                    ON r.category_id = c.category_id
                WHERE r.activity_id = :activity_id
                  AND c.category_name = :category
            """, {
                "activity_id": selected["ACTIVITY_ID"],
                "category": visitor["CATEGORY_NAME"]
            })

            if price.empty:
                st.warning("No price configured.")

            else:

                amount = price.iloc[0]["PERMIT_PRICE"]
                currency = price.iloc[0]["CURRENCY"]

                st.divider()
                st.subheader("Booking Summary")

                st.write("Park:", park)
                st.write("Activity:", activity)
                st.write("Date:", selected["DATE_LABEL"])
                st.write("Time:", time_slot)
                st.write("Category:", visitor["CATEGORY_NAME"])

                c1, c2 = st.columns(2)

                c1.metric(
                    "Permit Price",
                    f"{currency} {amount:,.2f}"
                )

                c2.metric(
                    "Available Slots",
                    int(selected["AVAILABLE_SLOTS"])
                )

                agree = st.checkbox(
                    "I confirm my booking details."
                )

                if st.button(
                    "Submit Booking",
                    type="primary",
                    disabled=not agree
                ):

                    with connect() as conn:
                        with conn.cursor() as cur:

                            permit_id = cur.var(
                                str, size=15
                            )

                            cur.callproc(
                                "YANNICK_ADMIN.SP_WEB_BOOK_PERMIT",
                                [
                                    st.session_state.visitor_token,
                                    int(capacity_id),
                                    time_slot,
                                    permit_id
                                ]
                            )

                            conn.commit()

                            st.success(
                                "Booking successful! Permit ID: "
                                + permit_id.getvalue()
                            )

                            st.info(
                                "Status: Pending. "
                                "Contact an authorized employee "
                                "for payment verification."
                            )


    # ======================================
    # MY PERMITS
    # ======================================

    elif page == "My Permits":

        st.header("My Permits")

        status = st.selectbox(
            "Filter by status",
            ["All", "Confirmed", "Pending", "Cancelled"]
        )

        filtered = permits.copy()

        if status != "All":
            filtered = filtered[
                filtered["PERMIT_STATUS"] == status
            ]

        st.dataframe(filtered, hide_index=True)

        st.subheader("Cancel a Booking")

        pending = permits[
            permits["PERMIT_STATUS"] == "Pending"
        ]

        if pending.empty:
            st.info("No pending permits to cancel.")

        else:

            permit_id = st.selectbox(
                "Select Permit",
                pending["PERMIT_ID"].tolist()
            )

            confirm = st.checkbox(
                "I confirm that I want to cancel this permit."
            )

            if st.button(
                "Cancel Permit",
                disabled=not confirm
            ):

                with connect() as conn:
                    with conn.cursor() as cur:

                        cur.callproc(
                            "YANNICK_ADMIN.SP_WEB_CANCEL_PERMIT",
                            [
                                st.session_state.visitor_token,
                                permit_id
                            ]
                        )

                        conn.commit()

                st.rerun()

        st.divider()

        st.subheader("Download Confirmed Permit")

        confirmed = permits[
            permits["PERMIT_STATUS"] == "Confirmed"
        ]

        if confirmed.empty:
            st.info("No confirmed permits available.")

        else:

            ticket_id = st.selectbox(
                "Select Confirmed Permit",
                confirmed["PERMIT_ID"].tolist()
            )

            ticket = confirmed[
                confirmed["PERMIT_ID"] == ticket_id
            ].iloc[0]

            ticket_text = f"""
RWANDA PARKS - VISITOR PERMIT
============================

Permit ID: {ticket['PERMIT_ID']}
Visitor: {visitor['FIRST_NAME']} {visitor['LAST_NAME']}
Visitor ID: {visitor['VISITOR_ID']}
Park: {ticket['PARK_NAME']}
Activity: {ticket['ACTIVITY_NAME']}
Visit Date: {ticket['VISIT_DATE']}
Time: {ticket['TIME_SLOT']}
Price: {ticket['CURRENCY']} {ticket['PERMIT_PRICE']}
Status: {ticket['PERMIT_STATUS']}

Academic demonstration permit.
Not an official park admission ticket.
"""

            st.download_button(
                "Download Permit",
                data=ticket_text,
                file_name=f"Permit_{ticket_id}.txt",
                mime="text/plain"
            )


    # ======================================
    # PAYMENT HISTORY
    # ======================================

    elif page == "My Payments":

        st.header("My Payment History")

        paid = payments[
            payments["PAYMENT_STATUS"] == "Paid"
        ]["AMOUNT"].sum()

        c1, c2 = st.columns(2)

        c1.metric("Total Paid", f"${paid:,.2f}")

        c2.metric(
            "Payment Records",
            len(payments)
        )

        st.dataframe(payments, hide_index=True)

        st.subheader("Pending Bookings")

        pending = permits[
            permits["PERMIT_STATUS"] == "Pending"
        ]

        st.dataframe(
            pending[
                [
                    "PERMIT_ID",
                    "PARK_NAME",
                    "PERMIT_PRICE",
                    "CURRENCY",
                    "PERMIT_STATUS"
                ]
            ],
            hide_index=True
        )

        st.info(
            "Payments are recorded and verified by "
            "authorized employees. Online payment "
            "integration is not yet available."
        )


    # ======================================
    # PERMIT PRICES
    # ======================================

    elif page == "Permit Prices":

        st.header("Park Activities and Prices")

        rates = query("""
            SELECT
                p.park_name,
                a.activity_name,
                c.category_name,
                r.permit_price,
                r.currency
            FROM YANNICK_ADMIN.PERMIT_RATES r
            JOIN YANNICK_ADMIN.PARK_ACTIVITIES a
                ON r.activity_id = a.activity_id
            JOIN YANNICK_ADMIN.NATIONAL_PARKS p
                ON a.park_id = p.park_id
            JOIN YANNICK_ADMIN.VISITOR_CATEGORIES c
                ON r.category_id = c.category_id
            ORDER BY p.park_name, c.category_name
        """)

        only_my_category = st.checkbox(
            "Show prices for my category",
            value=True
        )

        if only_my_category:

            rates = rates[
                rates["CATEGORY_NAME"]
                == visitor["CATEGORY_NAME"]
            ]

        st.dataframe(rates, hide_index=True)


    # ======================================
    # PERSONAL PROFILE
    # ======================================

    elif page == "My Profile":

        st.header("My Personal Profile")

        st.write("Visitor ID:", visitor["VISITOR_ID"])
        st.write("First Name:", visitor["FIRST_NAME"])
        st.write("Last Name:", visitor["LAST_NAME"])
        st.write("Email:", visitor["EMAIL"])
        st.write("Category:", visitor["CATEGORY_NAME"])

        verified = visitor["CATEGORY_VERIFIED"] == "Y"

        if verified:
            st.success("Visitor category verified.")
        else:
            st.warning("Visitor category not yet verified.")

        st.info(
            "Contact an authorized employee for "
            "profile or category corrections."
        )

    st.divider()

    st.caption(
        "Rwanda Parks Management System | "
        "Yannick Credo MUSEMAKWELI | "
        "29343 | Group C"
    )

except Exception as error:
    show_error(error)
