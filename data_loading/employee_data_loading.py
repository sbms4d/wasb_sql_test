import pandas as pd
import os

def generate_sql_from_csv():
    """
    Reads employee data from CSV and generates SQL INSERT statements
    to save in a .sql file.
    """
    # Get the absolute path to the CSV file
    file_path = os.path.join('hr', 'employee_index.csv')
    
    # Check if the file exists
    if not os.path.exists(file_path):
        print(f"Error: File not found at {file_path}")
        print(f"Current working directory: {os.getcwd()}")
        return False
    
    try:
        # Read the CSV file into a pandas DataFrame
        df = pd.read_csv(file_path)
        
        # Generate SQL INSERT statements
        insert_statements = []
        for _, row in df.iterrows():
            values = f"({row['employee_id']}, '{row['first_name']}', '{row['last_name']}', '{row['job_title']}', {row['manager_id']})"
            insert_statements.append(values)
        
        # Combine all INSERT statements
        all_values = ",\n    ".join(insert_statements)
        sql_insert = f"""-- Insert data from CSV
INSERT INTO brz_employees (employee_id, first_name, last_name, job_title, manager_id) VALUES
    {all_values};
"""
        
        # Create or append to the SQL file
        with open('data_loading\output_queries\brz_employees.sql', 'a') as f:
            f.write(sql_insert)
        
        print(f"Successfully generated SQL INSERT statements for {len(df)} employee records")
        print(f"Appended to employee_data.sql")
        return True
        
    except Exception as e:
        print(f"Error processing the data: {e}")
        return False

if __name__ == "__main__":
    generate_sql_from_csv()