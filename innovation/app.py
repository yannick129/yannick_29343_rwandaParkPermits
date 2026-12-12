
import streamlit as st
import oracledb
import pandas as pd

st.set_page_config(
    page_title="Rwanda Parks Management System",
    page_icon="🌿",
    layout="wide"
)

st.title("🌿 Rwanda Parks Management System")
st.caption("Yannick Credo MUSEMAKWELI | 29343 | Group C")

st.sidebar.header("Oracle Database Connection")

password = st.sidebar.text_input(
    "PARKS_VIEWER Password",
    type="password"
)

if not password:
    st.info("Enter your Oracle password to access the dashboard.")
    st.stop()

try:
    with oracledb.connect(
        user="PARKS_VIEWER",
        password=password,
        dsn="localhost:1521/C_29343_YANNICK_PARKS_DB"
    ) as conn:

        def query(sql):
            with conn.cursor() as cursor:
                cursor.execute(sql)
                columns = [c[0] for c in cursor.description]
                return pd.DataFrame(
                    cursor.fetchall(),
                    columns=columns
                )

        permits = query("""
            SELECT *
            FROM YANNICK_ADMIN.VW_PERMIT_DETAILS
        """)

        revenue = query("""
            SELECT *
            FROM YANNICK_ADMIN.VW_PARK_REVENUE
        """)

    st.sidebar.success("Oracle Database Connected")

    st.header("Management Dashboard")

    c1, c2, c3, c4 = st.columns(4)

    c1.metric("Total Permits", len(permits))

    c2.metric(
        "Confirmed Permits",
        int((permits["PERMIT_STATUS"] == "Confirmed").sum())
    )

    c3.metric(
        "National Parks",
        permits["PARK_NAME"].nunique()
    )

    c4.metric(
        "Paid Revenue",
        f"${revenue['TOTAL_REVENUE'].sum():,.2f}"
    )

    st.divider()

    left, right = st.columns(2)

    with left:
        st.subheader("Permits by National Park")
        st.bar_chart(
            permits.groupby("PARK_NAME").size()
        )

    with right:
        st.subheader("Revenue by National Park")
        st.bar_chart(
            revenue.set_index("PARK_NAME")["TOTAL_REVENUE"]
        )

    st.subheader("Permit Status Distribution")
    st.bar_chart(
        permits["PERMIT_STATUS"].value_counts()
    )

    st.divider()

    st.subheader("Interactive Permit Reports")

    park = st.selectbox(
        "Select National Park",
        ["All Parks"] + sorted(
            permits["PARK_NAME"].unique().tolist()
        )
    )

    status = st.selectbox(
        "Select Permit Status",
        ["All Statuses", "Confirmed", "Pending", "Cancelled"]
    )

    filtered = permits.copy()

    if park != "All Parks":
        filtered = filtered[filtered["PARK_NAME"] == park]

    if status != "All Statuses":
        filtered = filtered[
            filtered["PERMIT_STATUS"] == status
        ]

    st.write("Matching permits:", len(filtered))

    st.dataframe(
        filtered.drop(
            columns=["FIRST_NAME", "LAST_NAME"],
            errors="ignore"
        ),
        use_container_width=True
    )

    st.caption("Live data retrieved from Oracle Database 21c")

except oracledb.DatabaseError as error:
    st.error(f"Oracle Database Error: {error}")
