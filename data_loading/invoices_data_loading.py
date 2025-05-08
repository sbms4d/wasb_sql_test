import os
import re
import glob
def parse_invoice_file(file_path):
    """Parse an invoice text file and extract relevant information."""
    
    with open(file_path, 'r') as file:
        content = file.read()
    
    # Extract invoice amount
    company_name_match = re.search(r'Company Name: (.+)', content)
    company_name = str(company_name_match.group(1)) if company_name_match else ""
    company_name = company_name.replace("\'", "\"")
    amount_match = re.search(r'Invoice Amount: (\d+)', content)
    invoice_amount = float(amount_match.group(1)) if amount_match else 0.0
    
    # Extract due date in months
    due_date_match = re.search(r'Due Date: (\d+) months', content)
    due_date_in_months = int(due_date_match.group(1)) if due_date_match else 0
    
    return {
        'company_name': company_name,
        'invoice_amount': invoice_amount,
        'due_date_in_months': due_date_in_months
    }
    
def generate_invoices_sql():
    """Generate SQL for brz_invoices table."""
    # Create table
    sql = """-- Create brz_invoices table
    USE memory.default;
DROP TABLE IF EXISTS brz_invoices;
CREATE TABLE brz_invoices (
    company_name VARCHAR(100),
    invoice_amount DECIMAL(8, 2),
    due_date_in_months INT
);

-- Insert data from invoices_due/*.txt files
"""
    
    # Get all invoice files
    invoice_files = glob.glob('finance\\invoices_due\\*.txt')
    
    # Process each file and generate INSERT statements
    inserts = []
    for file_path in invoice_files:
        invoice_data = parse_invoice_file(file_path)
        insert = f"INSERT INTO brz_invoices (company_name, invoice_amount, due_date_in_months) VALUES " \
                f"('{invoice_data['company_name']}', {invoice_data['invoice_amount']}, {invoice_data['due_date_in_months']});"
        inserts.append(insert)
    
    return sql + "\n".join(inserts)

def main():
    """Generate SQL files for both tables."""
    # Generate SQL for invoices
    invoices_sql = generate_invoices_sql()
    with open('data_loading\\output_queries\\brz_invoices.sql', 'w') as file:
        file.write(invoices_sql)
        
        
if __name__ == "__main__":
    main()