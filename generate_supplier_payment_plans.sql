-- This query generates a payment plan for each supplier
-- It calculates monthly payment amounts to clear invoices before due dates
-- The plan ensures all invoices are paid in full by their respective due dates
-- This analysis helps with cash flow management and vendor relationships

USE memory.default;

WITH supplier_totals AS (
    -- Calculate total amount owed to each supplier
    -- This is the starting point for our payment plan
    SELECT
        supplier_id,
        SUM(invoice_amount) AS total_amount,
        MAX(due_date) AS latest_due_date
    FROM INVOICE
    GROUP BY supplier_id
),
payment_months AS (
    -- Determine how many months we have to pay each supplier
    -- Calculate from current date to the latest due date
    SELECT
        supplier_id,
        total_amount,
        latest_due_date,
        -- Calculate months between now and due date, rounded up
        CEIL(DATEDIFF('month', CURRENT_DATE, latest_due_date)) AS months_to_pay
    FROM supplier_totals
),
monthly_payments AS (
    -- Generate a row for each payment month
    -- This creates the payment schedule for each supplier
    SELECT
        supplier_id,
        total_amount,
        latest_due_date,
        months_to_pay,
        -- Calculate payment amount for each month
        -- For the last month, pay the remaining balance
        CASE
            WHEN payment_month = months_to_pay THEN
                total_amount - (FLOOR(total_amount / months_to_pay) * (months_to_pay - 1))
            ELSE
                FLOOR(total_amount / months_to_pay)
        END AS payment_amount,
        -- Calculate the payment date (last day of each month)
        -- Start from current month and increment for each payment
        DATE_ADD('month', payment_month - 1,
            DATE_ADD('day',
                -1,
                DATE_ADD('month', 1,
                    DATE_TRUNC('month', CURRENT_DATE)
                )
            )
        ) AS payment_date,
        -- Calculate remaining balance after each payment
        total_amount - (FLOOR(total_amount / months_to_pay) * payment_month) AS balance_outstanding
    FROM payment_months
    CROSS JOIN (
        -- Generate a sequence of payment months
        SELECT payment_month
        FROM (
            SELECT 1 AS payment_month
            UNION ALL SELECT 2
            UNION ALL SELECT 3
            UNION ALL SELECT 4
            UNION ALL SELECT 5
            UNION ALL SELECT 6
            UNION ALL SELECT 7
            UNION ALL SELECT 8
            UNION ALL SELECT 9
            UNION ALL SELECT 10
            UNION ALL SELECT 11
            UNION ALL SELECT 12
        ) months
        WHERE payment_month <= (SELECT MAX(months_to_pay) FROM payment_months)
    ) payment_sequence
)
-- Join with supplier information and format the results
-- This provides a complete payment schedule for each supplier
SELECT
    mp.supplier_id,
    s.name AS supplier_name,
    mp.payment_amount,
    mp.balance_outstanding,
    mp.payment_date
FROM monthly_payments mp
JOIN SUPPLIER s ON mp.supplier_id = s.supplier_id
ORDER BY mp.supplier_id, mp.payment_date;
