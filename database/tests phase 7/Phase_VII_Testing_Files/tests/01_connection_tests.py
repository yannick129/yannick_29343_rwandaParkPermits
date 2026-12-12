import getpass
import oracledb
for user, table, expected in [('PARKS_VIEWER','VW_PERMIT_DETAILS',978),('PARKS_EMPLOYEE','VISITORS',526)]:
    with oracledb.connect(user=user,password=getpass.getpass(user+' password: '),dsn='localhost:1521/C_29343_YANNICK_PARKS_DB') as conn:
        with conn.cursor() as cur:
            cur.execute('SELECT COUNT(*) FROM YANNICK_ADMIN.'+table)
            count=cur.fetchone()[0]
            print(user, count, 'PASS' if count==expected else 'CHECK BASELINE')
