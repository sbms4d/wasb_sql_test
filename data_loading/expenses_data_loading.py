import os
import re
import glob

def parse_expense_file(file_path):
    """Parse an expense receipt text file and extract relevant information."""
    with open(file_path, 'r') as file:
        content = file.read()
    
    # Extract employee name
    employee_match = re.search(r'Employee: (.+)', content)
    employee_name = employee_match.group(1) if employee_match else ""
    
    # Extract unit price
    price_match = re.search(r'Unit Price: (\d+\.\d+)', content)
    unit_price = float(price_match.group(1)) if price_match else 0.0
    
    # Extract quantity
    quantity_match = re.search(r'Quantity: (\d+)', content)
    quantity = int(quantity_match.group(1)) if quantity_match else 0
    
    return {
        'employee_name': employee_name if employee_name is not None else "",
        'unit_price': unit_price,
        'quantity': quantity
    }

def generate_expenses_sql():
    """Generate SQL for brz_expenses table."""
    # Create table
    sql = """-- Create brz_expenses table
USE memory.default;
DROP TABLE IF EXISTS brz_expenses;
CREATE TABLE brz_expenses (
    employee_full_name VARCHAR,
    unit_price DECIMAL(8, 2),
    quantity TINYINT
);

-- Insert data from receipts_from_last_night/*.txt files
"""
    
    # Get all receipt files
    receipt_files = glob.glob('finance\\receipts_from_last_night\\*.txt')
    
    # Process each file and generate INSERT statements
    inserts = []
    for file_path in receipt_files:
        expense_data = parse_expense_file(file_path)
        insert = f"INSERT INTO brz_expenses (employee_full_name, unit_price, quantity) VALUES " \
                f"(\'{expense_data['employee_name']}\', {expense_data['unit_price']}, {expense_data['quantity']});"
        inserts.append(insert)
    
    return sql + "\n".join(inserts)

def main():
    # Generate SQL for expenses
    expenses_sql = generate_expenses_sql()
    with open('data_loading\\output_queries\\brz_expenses.sql', 'w') as file:
        file.write(expenses_sql)

if __name__ == "__main__":
    main()