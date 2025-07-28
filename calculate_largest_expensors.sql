WITH expenses_calculated AS (
    SELECT
        employee_id,
        -- Calculate total expense for each record
        (unit_price * quantity) AS expense
    FROM memory.default.expense
),

expenses_aggregated_filtered AS (
    SELECT
        employee_id,
        -- Sum up the expenses for each employee
        SUM(expense) AS total_expense
    FROM expenses_calculated
    GROUP BY employee_id
)

SELECT
    ex.employee_id,
    em.manager_id,
    ex.total_expense AS total_expensed_amount,
    CONCAT(em.first_name, ' ', em.last_name) AS employee_name,
    CONCAT(ma.first_name, ' ', ma.last_name) AS manager_name
FROM expenses_aggregated_filtered AS ex
LEFT JOIN memory.default.employee AS em ON ex.employee_id = em.employee_id
LEFT JOIN memory.default.employee AS ma ON em.manager_id = ma.employee_id
WHERE ex.total_expense > 1000 -- Filter for employees with total expenses greater than 1000
ORDER BY ex.total_expense DESC;
