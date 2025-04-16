# This script reads data from the HR and Finance files and creates SQL files to load it into our database.
# It processes employee data, expense receipts, and supplier invoices to generate SQL files.

import os
import csv
import re
from datetime import datetime, timedelta
import calendar

def escape_sql_string(s):
    """
    Escapes special characters in strings for SQL safety
    Prevents SQL injection vulnerabilities
    """
    return s.replace("'", "''")

def read_employee_data():
    """
    Reads the employee data from hr/employee_index.csv
    This file contains our employee list with their managers and roles
    """
    employees = []
    with open('hr/employee_index.csv', 'r') as f:
        reader = csv.DictReader(f)
        for row in reader:
            employees.append({
                'employee_id': int(row['employee_id']),
                'first_name': row['first_name'],
                'last_name': row['last_name'],
                'job_title': row['job_title'],
                'manager_id': int(row['manager_id']) if row['manager_id'] else None
            })
    return employees

def read_expense_data():
    """
    Reads all expense receipts from finance/receipts_from_last_night
    Each receipt is a text file with employee name, items bought, unit price and quantity
    """
    expenses = []
    expense_dir = 'finance/receipts_from_last_night'

    # Get list of employees to match names to IDs
    employees = read_employee_data()

    for filename in os.listdir(expense_dir):
        if filename.endswith('.txt'):
            with open(os.path.join(expense_dir, filename), 'r') as f:
                content = f.read()

                # Get who submitted the expense
                employee_match = re.search(r'Employee: (.*?)\n', content)
                if not employee_match:
                    continue
                employee_name = employee_match.group(1)

                # Get how much they spent and how many they bought
                price_match = re.search(r'Unit Price: ([\d.]+)', content)
                quantity_match = re.search(r'Quantity: (\d+)', content)

                if price_match and quantity_match:
                    unit_price = float(price_match.group(1))
                    quantity = int(quantity_match.group(1))

                    # Find the employee's ID from their name
                    employee_id = None
                    for emp in employees:
                        if f"{emp['first_name']} {emp['last_name']}" == employee_name:
                            employee_id = emp['employee_id']
                            break

                    if employee_id:
                        expenses.append({
                            'employee_id': employee_id,
                            'unit_price': unit_price,
                            'quantity': quantity
                        })

    return expenses

def read_invoice_data():
    """
    Reads all supplier invoices from finance/invoices_due
    Each invoice is a text file with supplier name, items, amount and due date
    We need to assign supplier IDs since they're not in the files
    """
    invoices = []
    invoice_dir = 'finance/invoices_due'
    suppliers = set()  # Using a set to get unique supplier names

    for filename in os.listdir(invoice_dir):
        if filename.endswith('.txt'):
            with open(os.path.join(invoice_dir, filename), 'r') as f:
                content = f.read()

                # Get supplier name and amount
                company_match = re.search(r'Company Name: (.*?)\n', content)
                amount_match = re.search(r'Invoice Amount: ([\d.]+)', content)

                if company_match and amount_match:
                    company_name = company_match.group(1)
                    amount = float(amount_match.group(1))
                    suppliers.add(company_name)

                    # Calculate when we need to pay by (3 months from now)
                    today = datetime.now()
                    months_to_add = 3
                    year = today.year + (today.month + months_to_add - 1) // 12
                    month = (today.month + months_to_add - 1) % 12 + 1
                    last_day = calendar.monthrange(year, month)[1]
                    due_date = datetime(year, month, last_day)

                    invoices.append({
                        'company_name': company_name,
                        'amount': amount,
                        'due_date': due_date.strftime('%Y-%m-%d')
                    })

    # Create supplier IDs by sorting names alphabetically
    supplier_ids = {name: idx + 1 for idx, name in enumerate(sorted(suppliers))}

    # Add the supplier ID to each invoice
    for invoice in invoices:
        invoice['supplier_id'] = supplier_ids[invoice['company_name']]

    return invoices, supplier_ids

def generate_sql_files():
    """
    Creates all the SQL files we need:
    1. create_employees.sql - Creates employee table and loads employee data
    2. create_expenses.sql - Creates expense table and loads all receipts
    3. create_invoices.sql - Creates supplier and invoice tables and loads all invoices
    """
    # First, let's handle the employees
    employees = read_employee_data()
    with open('create_employees.sql', 'w') as f:
        f.write('-- This file creates the EMPLOYEE table and loads our employee data\n')
        f.write('-- Establishes the organizational structure with employee-manager relationships\n')
        f.write('USE memory.default;\n\n')
        f.write('CREATE TABLE EMPLOYEE (\n')
        f.write('    employee_id TINYINT,\n')
        f.write('    first_name VARCHAR,\n')
        f.write('    last_name VARCHAR,\n')
        f.write('    job_title VARCHAR,\n')
        f.write('    manager_id TINYINT\n')
        f.write(');\n\n')

        # Load data from employee_index.csv
        f.write('-- Loading data from hr/employee_index.csv\n')
        f.write('-- Populates the employee table with all staff information\n')
        f.write('INSERT INTO EMPLOYEE VALUES\n')
        for i, emp in enumerate(employees):
            f.write(f"    ({emp['employee_id']}, '{escape_sql_string(emp['first_name'])}', '{escape_sql_string(emp['last_name'])}', '{escape_sql_string(emp['job_title'])}', {emp['manager_id']})")
            if i < len(employees) - 1:
                f.write(',\n')
            else:
                f.write(';\n')

    # Next, let's handle all those receipts from last night
    expenses = read_expense_data()
    with open('create_expenses.sql', 'w') as f:
        f.write('-- This file creates the EXPENSE table and loads all our receipts\n')
        f.write('-- Tracks all company expenses with employee attribution\n')
        f.write('USE memory.default;\n\n')
        f.write('CREATE TABLE EXPENSE (\n')
        f.write('    employee_id TINYINT,\n')
        f.write('    unit_price DECIMAL(8, 2),\n')
        f.write('    quantity TINYINT\n')
        f.write(');\n\n')

        # Load data from all receipt files
        f.write('-- Loading data from finance/receipts_from_last_night/*.txt\n')
        f.write('-- Records all expense transactions with their details\n')
        f.write('INSERT INTO EXPENSE VALUES\n')
        for i, exp in enumerate(expenses):
            f.write(f"    ({exp['employee_id']}, {exp['unit_price']}, {exp['quantity']})")
            if i < len(expenses) - 1:
                f.write(',\n')
            else:
                f.write(';\n')

    # Finally, handle the supplier invoices
    invoices, supplier_ids = read_invoice_data()
    with open('create_invoices.sql', 'w') as f:
        f.write('-- This file creates the SUPPLIER and INVOICE tables and loads our invoice data\n')
        f.write('-- Establishes vendor relationships and payment obligations\n')
        f.write('USE memory.default;\n\n')

        # Create and populate SUPPLIER table
        f.write('-- First create the SUPPLIER table\n')
        f.write('-- Maintains a list of all vendors with unique identifiers\n')
        f.write('CREATE TABLE SUPPLIER (\n')
        f.write('    supplier_id TINYINT,\n')
        f.write('    name VARCHAR\n')
        f.write(');\n\n')

        f.write('-- Load supplier data from finance/invoices_due/*.txt\n')
        f.write('-- Assigns unique IDs to each supplier alphabetically\n')
        f.write('INSERT INTO SUPPLIER VALUES\n')
        suppliers_list = sorted(supplier_ids.items(), key=lambda x: x[1])
        for i, (name, id) in enumerate(suppliers_list):
            f.write(f"    ({id}, '{escape_sql_string(name)}')")
            if i < len(suppliers_list) - 1:
                f.write(',\n')
            else:
                f.write(';\n\n')

        # Create and populate INVOICE table
        f.write('-- Now create the INVOICE table\n')
        f.write('-- Tracks all outstanding payments to suppliers with due dates\n')
        f.write('CREATE TABLE INVOICE (\n')
        f.write('    supplier_id TINYINT,\n')
        f.write('    invoice_amount DECIMAL(8, 2),\n')
        f.write('    due_date DATE\n')
        f.write(');\n\n')

        f.write('-- Load invoice data from finance/invoices_due/*.txt\n')
        f.write('-- Records all invoices with their payment deadlines\n')
        f.write('INSERT INTO INVOICE VALUES\n')
        for i, inv in enumerate(invoices):
            f.write(f"    ({inv['supplier_id']}, {inv['amount']}, DATE '{inv['due_date']}')")
            if i < len(invoices) - 1:
                f.write(',\n')
            else:
                f.write(';\n')

if __name__ == '__main__':
    generate_sql_files()