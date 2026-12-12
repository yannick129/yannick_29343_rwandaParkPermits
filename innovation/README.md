# Live Streamlit innovation
Yannick Credo MUSEMAKWELI | 29343 | Group C

Python 3.13.17, Streamlit 1.68.0, oracledb 26.2.0, pandas 3.1.2; Oracle 21c. PDB `C_29343_YANNICK_PARKS_DB`, local listener `localhost:1521`.

## Run
Keep your tested `app.py` and `pages/01_Employee_Management.py` in this folder. Start Oracle and its listener. In CMD, from this folder run `python -m pip install -r requirements.txt`, then `python -m streamlit run app.py --server.address localhost`. Open the local URL printed in CMD. Enter the viewer or employee password in the corresponding page; never commit credentials. Use Test Mode (Rollback) for demonstrations.

Viewer reads reporting views; employee reads authorized tables and calls four PL/SQL procedures for registration, issuance, cancellation and payment. Bind parameters protect visitor search. Database triggers enforce calendar and permit rules; autonomous audit entries survive rollback. The application is a local prototype, not a public deployment. Password fields are masked, not a substitute for TLS or production authentication.

## Verified results
978 permits, 829 confirmed, 526 visitors, three parks, USD 251255 paid revenue. Four transaction tests succeeded and rolled back; invalid booking date rejected (ORA-20003); injection test returned zero rows. Final counts unchanged; 8 enabled triggers, zero invalid objects and compilation errors; audit totals 11 allowed and 6 denied. See [screenshots](screenshots/). Capacity and filter screenshots should be added from your local evidence if available.
