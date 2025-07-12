# Silverbullet SExI SQL Test

This repository contains the technical SQL test solution for the fictional "SExI" system (Silverbullet Expenses & Invoices), based on the exercise provided at [https://github.com/sbms4d/wasb_sql_test]

---

## 📂 Repository Structure

- `create_employees.sql`: Creates the `EMPLOYEE` table and loads initial data.
- `create_expenses.sql`: Creates the `EXPENSE` table with staging logic via `TEMP_EXPENSE` to resolve employee full names into IDs.
- `create_invoices.sql`: Creates the `INVOICE` and `SUPPLIER` tables, also using a `TEMP_INVOICE` table and dynamic logic to compute `due_date` from strings like `"3 months from now"`.
- `calculate_largest_expensors.sql`: Identifies employees whose total expenses exceed 1000, including their manager information.
- `generate_supplier_payment_plans.sql`: Dynamically generates a monthly payment schedule for all suppliers and invoices, ensuring even distribution of payments up to the invoice `due_date`.
- `tests/test_data_quality.sql`: Data quality checks to validate uniqueness, referential integrity, and non-null values.

---

## 🔄 Pending: `find_manager_cycles.sql`

This file is currently **not implemented**, as the logic to detect **approval cycles** between employees and managers requires further clarification. I opted not to submit a partially correct or unverified solution.
