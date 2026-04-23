USE memory.default;

-- NOTE: all tables must be created first (see create_employees.sql, create_expenses.sql, create_invoices.sql)
-- Data integrity and business logic tests
-- Each test should return 0 rows if data is valid

-- Test 1: Every expense must have a valid employee_id
    SELECT 'FAIL: expense has invalid employee_id' AS test, COUNT(*) AS failures
    FROM expense ex
        LEFT JOIN employee e ON e.employee_id = ex.employee_id
    WHERE e.employee_id IS NULL
UNION ALL

    -- Test 2: Every invoice must have a valid supplier_id
    SELECT 'FAIL: invoice has invalid supplier_id' AS test, COUNT(*) AS failures
    FROM invoice i
        LEFT JOIN supplier s ON s.supplier_id = i.supplier_id
    WHERE s.supplier_id IS NULL
UNION ALL

    -- Test 3: No NULL employee_id in employee table
    SELECT 'FAIL: employee has NULL employee_id' AS test, COUNT(*) AS failures
    FROM employee
    WHERE employee_id IS NULL
UNION ALL

    -- Test 4: No NULL manager_id in employee table (except CEO)
    SELECT 'FAIL: employee has NULL manager_id' AS test, COUNT(*) AS failures
    FROM employee
    WHERE manager_id IS NULL
UNION ALL

    -- Test 5: unit_price and quantity must be greater than 0
    SELECT 'FAIL: expense has unit_price or quantity <= 0' AS test, COUNT(*) AS failures
    FROM expense
    WHERE unit_price <= 0 OR quantity <= 0
UNION ALL

    -- Test 6: invoice_ammount must be greater than 0
    SELECT 'FAIL: invoice has invoice_ammount <= 0' AS test, COUNT(*) AS failures
    FROM invoice
    WHERE invoice_ammount <= 0
UNION ALL

    -- Test 7: due_date must be in the future
    SELECT 'FAIL: invoice has due_date in the past' AS test, COUNT(*) AS failures
    FROM invoice
    WHERE due_date < current_date
UNION ALL

    -- Test 8: payment plan total must equal sum of invoices per supplier
    SELECT 'FAIL: payment plan total does not match invoice total' AS test, COUNT(*) AS failures
    FROM (
    SELECT i.supplier_id
        FROM (
        SELECT supplier_id, SUM(invoice_ammount) AS total_invoiced
            FROM invoice
            GROUP BY supplier_id
    ) i
            JOIN (
        WITH exploded AS  (
            SELECT
                s.supplier_id,
                date_diff('month', date_trunc('month', current_date), i.due_date) AS months_due,
                month_number,
                CASE
                    WHEN month_number < date_diff('month', date_trunc('month', current_date), i.due_date)
                    THEN CAST(FLOOR(i.invoice_ammount / date_diff('month', date_trunc('month', current_date), i.due_date)) AS DECIMAL(8,2))
                    ELSE i.invoice_ammount - CAST(FLOOR(i.invoice_ammount / date_diff('month', date_trunc('month', current_date), i.due_date)) AS DECIMAL(8,2))
                         * (date_diff('month', date_trunc('month', current_date), i.due_date) - 1)
                END AS monthly_rate
            FROM invoice i
                INNER JOIN supplier s ON s.supplier_id = i.supplier_id
            CROSS JOIN UNNEST(SEQUENCE(1, date_diff('month', date_trunc('month', current_date), i.due_date))) AS t(month_number)
        )
SELECT supplier_id, SUM(monthly_rate) AS total_planned
FROM exploded
GROUP BY supplier_id
) p ON i.supplier_id = p.supplier_id
    WHERE ABS
(i.total_invoiced - p.total_planned) > DECIMAL '0.01'
)
union all
-- Test 9: last payment balance_outstanding must be 0 for each supplier
SELECT 'FAIL: last payment balance is not 0 for some supplier' AS test, COUNT(*) AS failures
FROM (
    WITH exploded AS
(
        SELECT
    s.supplier_id,
    date_diff('month', date_trunc('month', current_date), i.due_date) AS months_due,
    month_number,
    date_trunc('month', current_date + month_number * interval '1'
month)
                + interval '1' month - interval '1' day AS payment_date,
            CASE
                WHEN month_number < date_diff
('month', date_trunc
('month', current_date), i.due_date)
                THEN CAST
(FLOOR
(i.invoice_ammount / date_diff
('month', date_trunc
('month', current_date), i.due_date)) AS DECIMAL
(8,2))
                ELSE i.invoice_ammount - CAST
(FLOOR
(i.invoice_ammount / date_diff
('month', date_trunc
('month', current_date), i.due_date)) AS DECIMAL
(8,2))
                     *
(date_diff
('month', date_trunc
('month', current_date), i.due_date) - 1)
END AS monthly_rate
        FROM invoice i
        INNER JOIN supplier s ON s.supplier_id = i.supplier_id
        CROSS JOIN UNNEST
(SEQUENCE
(1, date_diff
('month', date_trunc
('month', current_date), i.due_date))) AS t
(month_number)
    ),
    monthly AS
(
        SELECT supplier_id, payment_date, SUM(monthly_rate) AS payment_amount
FROM exploded
GROUP BY supplier_id, payment_date
    )
,
    plan AS
(
        SELECT
    supplier_id,
    payment_date,
    SUM(payment_amount) OVER (PARTITION BY supplier_id) -
            SUM(payment_amount) OVER (
                PARTITION BY supplier_id
                ORDER BY payment_date
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
            ) AS balance_outstanding,
    ROW_NUMBER() OVER (PARTITION BY supplier_id ORDER BY payment_date DESC) AS rn
FROM monthly
    )
SELECT supplier_id
FROM plan
WHERE rn = 1 AND balance_outstanding <> 0
)
UNION ALL

-- Test 10: no negative payment amounts in payment plan
SELECT 'FAIL: payment plan has negative payment_amount' AS test, COUNT(*) AS failures
FROM (
    WITH exploded AS
(
        SELECT
    s.supplier_id,
    date_diff('month', date_trunc('month', current_date), i.due_date) AS months_due,
    month_number,
    CASE
                WHEN month_number < date_diff('month', date_trunc('month', current_date), i.due_date)
                THEN CAST(FLOOR(i.invoice_ammount / date_diff('month', date_trunc('month', current_date), i.due_date)) AS DECIMAL(8,2))
                ELSE i.invoice_ammount - CAST(FLOOR(i.invoice_ammount / date_diff('month', date_trunc('month', current_date), i.due_date)) AS DECIMAL(8,2))
                     * (date_diff('month', date_trunc('month', current_date), i.due_date) - 1)
            END AS monthly_rate
FROM invoice i
    INNER JOIN supplier s ON s.supplier_id = i.supplier_id
        CROSS JOIN UNNEST(SEQUENCE(1, date_diff('month', date_trunc('month', current_date), i.due_date))) AS t(month_number)
    )
SELECT supplier_id
FROM exploded
WHERE monthly_rate < 0
);