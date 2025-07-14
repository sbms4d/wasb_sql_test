import os
import psycopg2

# directory with expense files
dir_path = './finance/receipts_from_last_night'

# connect to PostgreSQL DB (docker image used)
conn = psycopg2.connect(
    dbname='postgres',
    user='postgres',
    password='XXX',
    host='localhost'
)
cur = conn.cursor()

# drop and create temp table, used for partial processing (general approach is to use DB for processing, avoiding the "dreaded" N+1 query issue)
cur.execute("""
DROP TABLE IF EXISTS expenses_tmp;  
CREATE TABLE expenses_tmp (
  employee VARCHAR,
  unit_price DECIMAL(8, 2),
  quantity SMALLINT
);""")

#iterate through directory: read each file as a dictionary of key:value of columns of one row, and parsed textlines as columns
for filename in os.listdir(dir_path):
    with open(os.path.join(dir_path, filename)) as f:
        lines = f.read().splitlines()
        data = {}
        for line in lines:
            if line.startswith('Employee:'):
                data['employee'] = line.split(':',1)[1].strip()
            elif line.startswith('Unit Price:'):
                data['unit_price'] = float(line.split(':',1)[1].strip())
            elif line.startswith('Quantity:'):
                data['quantity'] = int(line.split(':',1)[1].strip())

#insert line (a better implementation would be to bulk insert multiple lines)
        cur.execute("""
            INSERT INTO expenses_tmp(employee, unit_price, quantity)
            VALUES (%s, %s, %s)
        """, (data['employee'], data['unit_price'], data['quantity']))

        cur.execute("""
            --drop table expenses if it exists, then create it
            DROP TABLE IF EXISTS expenses;
            CREATE TABLE expenses(
            employee_id SMALLINT,
            unit_price DECIMAL(8, 2),
            quantity SMALLINT
            );
           
            --insert expense lines, with lookup data from the employee table    
            INSERT INTO expenses
            SELECT emp.employee_id,
                exp.unit_price,
                exp.quantity
             FROM expenses_tmp exp INNER JOIN employee emp
            ON concat(emp.first_name,' ',emp.last_name)=exp.employee
        """)

conn.commit()
cur.close()
conn.close()