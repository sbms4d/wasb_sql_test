USE memory.default;

-- Aggregate the expense fact table once, using DECIMAL arithmetic throughout,
-- before joining employee names or applying the strict reporting threshold.
WITH expense_totals AS (
    SELECT
        employee_id,
        SUM(
            unit_price * CAST(quantity AS DECIMAL(3, 0))
        ) AS total_expensed_amount
    FROM EXPENSE
    GROUP BY employee_id
),
offenders AS (
    SELECT
        employee_id,
        total_expensed_amount
    FROM expense_totals
    WHERE total_expensed_amount > DECIMAL '1000.00'
)
SELECT
    offenders.employee_id,
    CONCAT(employee.first_name, ' ', employee.last_name) AS employee_name,
    employee.manager_id,
    CONCAT(manager.first_name, ' ', manager.last_name) AS manager_name,
    offenders.total_expensed_amount
FROM offenders
JOIN EMPLOYEE AS employee
    ON employee.employee_id = offenders.employee_id
-- Source-data validation requires every manager reference to resolve, so an
-- inner self-join keeps malformed hierarchy data from masquerading as valid.
JOIN EMPLOYEE AS manager
    ON manager.employee_id = employee.manager_id
ORDER BY
    offenders.total_expensed_amount DESC,
    offenders.employee_id ASC;
