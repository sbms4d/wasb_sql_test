import csv
import re
from datetime import datetime
from pathlib import Path
import unittest

BASE_DIR = Path(__file__).resolve().parent.parent

class TestDataAndSolutions(unittest.TestCase):
    def test_employee_csv_is_complete(self):
        employees_path = BASE_DIR / 'hr' / 'employee_index.csv'
        with employees_path.open(newline='') as csvfile:
            rows = list(csv.DictReader(csvfile))

        self.assertEqual(len(rows), 9)
        ids = {int(row['employee_id']) for row in rows}
        self.assertEqual(ids, set(range(1, 10)))
        manager_ids = {int(row['manager_id']) for row in rows if row['manager_id']}
        self.assertTrue(manager_ids.issubset(ids))

    def test_receipt_files_parse_correctly(self):
        receipt_dir = BASE_DIR / 'finance' / 'receipts_from_last_night'
        receipt_files = sorted(receipt_dir.glob('*.txt'))
        self.assertEqual(len(receipt_files), 7)

        employee_totals = {}
        for receipt_file in receipt_files:
            text = receipt_file.read_text(encoding='utf-8')
            employee_match = re.search(r'Employee:\s*(.+)', text)
            price_match = re.search(r'Unit Price:\s*([0-9]+(?:\.[0-9]+)?)', text)
            quantity_match = re.search(r'Quantity:\s*([0-9]+)', text)
            self.assertIsNotNone(employee_match, f'Missing employee in {receipt_file.name}')
            self.assertIsNotNone(price_match, f'Missing unit price in {receipt_file.name}')
            self.assertIsNotNone(quantity_match, f'Missing quantity in {receipt_file.name}')

            employee = employee_match.group(1).strip()
            unit_price = float(price_match.group(1))
            quantity = int(quantity_match.group(1))
            employee_totals.setdefault(employee, 0.0)
            employee_totals[employee] += unit_price * quantity

        expected_totals = {
            'Alex Jacobson': 6.50 * 14 + 11.00 * 20 + 22.00 * 18 + 13.00 * 75,
            'Andrea Ghibaudi': 300.00 * 1,
            'Darren Poynton': 40.00 * 9,
            'Umberto Torrielli': 17.50 * 4,
        }
        self.assertEqual(employee_totals, expected_totals)

    def test_invoice_files_parse_correctly(self):
        invoice_dir = BASE_DIR / 'finance' / 'invoices_due'
        invoice_files = sorted(invoice_dir.glob('*.txt'))
        self.assertEqual(len(invoice_files), 6)

        supplier_set = set()
        due_months = {}
        for invoice_file in invoice_files:
            text = invoice_file.read_text(encoding='utf-8')
            supplier_match = re.search(r'Company Name:\s*(.+)', text)
            amount_match = re.search(r'Invoice Amount:\s*([0-9]+)', text)
            due_match = re.search(r'Due Date:\s*(.+)', text)
            self.assertIsNotNone(supplier_match)
            self.assertIsNotNone(amount_match)
            self.assertIsNotNone(due_match)

            supplier = supplier_match.group(1).strip()
            supplier_set.add(supplier)
            due_months[supplier] = due_match.group(1).strip()

        self.assertEqual(supplier_set, {
            'Party Animals',
            'Catering Plus',
            "Dave's Discos",
            'Entertainment tonight',
            'Ice Ice Baby',
        })
        self.assertTrue(all(due in {'1 month from now', '2 months from now', '3 months from now', '6 months from now'}
                            for due in due_months.values()))

    def test_sql_solution_files_exist(self):
        sql_files = [
            'create_employees.sql',
            'create_expenses.sql',
            'create_invoices.sql',
            'find_manager_cycles.sql',
            'calculate_largest_expensors.sql',
            'generate_supplier_payment_plans.sql',
        ]
        for filename in sql_files:
            path = BASE_DIR / filename
            self.assertTrue(path.exists(), f'{filename} is missing')
            self.assertGreater(path.stat().st_size, 0, f'{filename} should not be empty')

    def test_find_manager_cycles_contains_recursive(self):
        text = (BASE_DIR / 'find_manager_cycles.sql').read_text(encoding='utf-8').lower()
        self.assertIn('recursive', text)
        self.assertIn('contains(', text)

    def test_calculate_largest_expensors_contains_expected_columns(self):
        text = (BASE_DIR / 'calculate_largest_expensors.sql').read_text(encoding='utf-8').lower()
        self.assertIn('total_expensed_amount', text)
        self.assertIn('order by', text)
        self.assertIn('manager_name', text)

    def test_generate_supplier_payment_plans_contains_payment_date(self):
        text = (BASE_DIR / 'generate_supplier_payment_plans.sql').read_text(encoding='utf-8').lower()
        self.assertIn('payment_date', text)
        self.assertIn('payment_amount', text)
        self.assertIn('balance_outstanding', text)

if __name__ == '__main__':
    unittest.main()
