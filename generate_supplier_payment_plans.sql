USE memory.default;

-- NOTE: invoice and supplier tables must be created first
-- Generate monthly payment plan per supplier
-- Step 1: explode each invoice into monthly payments
--         floor rate for all months except last to avoid rounding errors
--         last month rate = remainder to ensure exact total
-- Step 2: group by supplier + payment_date to sum rates across multiple invoices
-- Step 3: calculate balance_outstanding using window function
WITH exploded AS (
    SELECT
        s.supplier_id,
        s.name AS supplier_name,
        i.invoice_ammount,
        date_diff('month', date_trunc('month', current_date), i.due_date) AS months_due,
        month_number,
        date_trunc('month', current_date + month_number * interval '1' month)
            + interval '1' month - interval '1' day AS payment_date,
        CASE
            -- All months except last: floor to avoid rounding up
            WHEN month_number < date_diff('month', date_trunc('month', current_date), i.due_date)
            THEN CAST(FLOOR(i.invoice_ammount / date_diff('month', date_trunc('month', current_date), i.due_date)) AS DECIMAL(8,2))
            -- Last month: remainder to ensure invoice total is exact
            ELSE i.invoice_ammount - CAST(FLOOR(i.invoice_ammount / date_diff('month', date_trunc('month', current_date), i.due_date)) AS DECIMAL(8,2))
                 * (date_diff('month', date_trunc('month', current_date), i.due_date) - 1)
        END AS monthly_rate
    FROM invoice i
    INNER JOIN supplier s ON s.supplier_id = i.supplier_id
    CROSS JOIN UNNEST(SEQUENCE(1, date_diff('month', date_trunc('month', current_date), i.due_date))) AS t(month_number)
),
monthly AS (
    -- Group by payment_date (not month_number) to correctly sum rates
    -- across multiple invoices for the same supplier in the same month
    SELECT
        supplier_id,
        supplier_name,
        payment_date,
        SUM(monthly_rate) AS payment_amount
    FROM exploded
    GROUP BY supplier_id, supplier_name, payment_date
)
SELECT
    supplier_id,
    supplier_name,
    payment_amount,
    -- Balance outstanding = total supplier amount minus cumulative payments so far
    SUM(payment_amount) OVER (PARTITION BY supplier_id) -
    SUM(payment_amount) OVER (
        PARTITION BY supplier_id
        ORDER BY payment_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS balance_outstanding,
    payment_date
FROM monthly
ORDER BY supplier_id, payment_date;