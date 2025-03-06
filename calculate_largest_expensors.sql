-- This query identifies employees whose total expenses exceed 1000 and retrieves their information along with their manager's name.
WITH
    employees AS (
        SELECT
            employee_id,
            first_name,
            last_name,
            manager_id
        FROM
            EMPLOYEE
    ),
    expenses AS (
        SELECT
            employee_id,
            unit_price * quantity AS expensed_amount
        FROM
            EXPENSE
    ),
    employees_names AS (
        SELECT
            e.employee_id,
            CONCAT (e.first_name, ' ', e.last_name) AS employee_name,
            e.manager_id
        FROM
            employees e
    ),
    employees_with_manager AS (
        SELECT
            e.employee_id,
            e.employee_name,
            e.manager_id,
            m.employee_name AS manager_name
        FROM
            employees_names e
            JOIN employees_names m ON e.manager_id = m.employee_id
    ),
    expense_totals AS (
        SELECT
            employee_id,
            SUM(expensed_amount) AS total_expensed_amount
        FROM
            expenses
        GROUP BY
            employee_id
        HAVING
            SUM(expensed_amount) > 1000
    )
SELECT
    e.employee_id,
    e.employee_name,
    e.manager_id,
    e.manager_name,
    et.total_expensed_amount
FROM
    employees_with_manager e
    JOIN expense_totals et ON e.employee_id = et.employee_id
ORDER BY
    et.total_expensed_amount DESC;