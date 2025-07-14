import os
import psycopg2
import re

# directory with invoice files
dir_path = './finance/invoices_due'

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
DROP TABLE IF EXISTS invoice_tmp;  
CREATE TABLE invoice_tmp (
  supplier VARCHAR,
  invoice_amount DECIMAL(8, 2),
  month_offset SMALLINT
);""")

#iterate through directory: read each file as a dictionary of key:value of columns of one row. For due date, use regex to extract digits
for filename in os.listdir(dir_path):
    with open(os.path.join(dir_path, filename)) as f:
        lines = f.read().splitlines()
        data = {}
        for line in lines:
            if line.startswith('Company Name:'):
                    data['company_name'] = line.split(':', 1)[1].strip()
            elif line.startswith('Invoice Amount:'):
                data['invoice_amount'] = float(line.split(':', 1)[1].strip())
            elif line.startswith('Due Date:'):
                    due_date_text = line.split(':', 1)[1].strip()
                    match = re.search(r'(\d+)', due_date_text)
                    data['due_date_months'] = int(match.group(1)) if match else None

#insert line (a better implementation would be to bulk insert multiple lines)
        cur.execute("""
            INSERT INTO invoice_tmp(supplier, invoice_amount, month_offset)
            VALUES (%s, %s, %s)
        """, (data['company_name'], data['invoice_amount'], data['due_date_months']))

        cur.execute("""
            --drop table supplier if it exists, then create it
            DROP TABLE IF EXISTS supplier;
                    
            CREATE TABLE supplier(
            supplier_id SMALLINT,
            name VARCHAR
            );   

            --build the supplier dimension, creating a unique numeric ID for each row (could also use hash function) 
            INSERT INTO supplier
            WITH namelist AS (SELECT DISTINCT supplier FROM invoice_tmp)
            SELECT ROW_NUMBER() OVER (ORDER BY supplier) AS supplier_id,
            supplier       
            FROM namelist;
                    
            --drop table invoice if it exists, then create it
            DROP TABLE IF EXISTS invoice;  
                    
            CREATE TABLE invoice (
            supplier SMALLINT,
            invoice_amount DECIMAL(8, 2),
            due_date DATE
            );        

           --insert invoice lines, calculating due date for each one                
            INSERT INTO invoice
            SELECT sup.supplier_id,
                   inv.invoice_amount,
                    (DATE_TRUNC('month', CURRENT_DATE + make_interval(months => inv.month_offset + 1)) - INTERVAL '1 day')::date 
             FROM invoice_tmp inv INNER JOIN supplier sup
            ON sup.name=inv.supplier

        """)

conn.commit()
cur.close()
conn.close()