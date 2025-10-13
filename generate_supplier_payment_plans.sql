USE memory.default;

-- Aggregate all invoices for each supplier to get a total amount and final due date.
WITH supplier_invoice AS (
    SELECT
        s.supplier_id,
        s.name AS supplier_name,
        CAST(SUM(i.invoice_amount) AS DECIMAL(10, 2)) AS sum_invoice_amt,
        MAX(i.due_date) AS latest_due_date
    FROM
        INVOICE i
    LEFT JOIN
        SUPPLIER s
            ON i.supplier_id = s.supplier_id
    GROUP BY
        s.supplier_id, 
        s.name
),

-- Calculate the number of payments and the amount for a standard and final payment.
payment_details AS (
    SELECT
        supplier_id,
        supplier_name,
        sum_invoice_amt,
        DATE_DIFF('month', CURRENT_DATE, latest_due_date) + 1 AS payment_num,
        CAST(FLOOR(sum_invoice_amt / (DATE_DIFF('month', CURRENT_DATE, latest_due_date) + 1)) AS DECIMAL(10, 2)) AS payment_amt_monthly,
        CAST(MOD(sum_invoice_amt, (DATE_DIFF('month', CURRENT_DATE, latest_due_date) + 1)) AS DECIMAL(10, 2)) AS last_payment_adjustment
    FROM
        supplier_invoice
),

-- Generate the payment schedule rows and calculate values for each month.
payment_schedule AS (
    SELECT
        d.supplier_id,
        d.supplier_name,
        d.sum_invoice_amt,
        -- Use a CASE statement to determine the payment amount for this specific row (seq)
        CASE
            WHEN seq = d.payment_num - 1 THEN d.payment_amt_monthly + d.last_payment_adjustment -- Last payment
            ELSE d.payment_amt_monthly -- Rest of payments
        END AS payment_amount,
        LAST_DAY_OF_MONTH(DATE_ADD('month', seq, CURRENT_DATE)) AS payment_date,
        seq
    FROM
        payment_details d
    CROSS JOIN
        UNNEST(SEQUENCE(0, d.payment_num - 1)) AS t(seq)
)
-- Calculate the running balance and display the final report.
SELECT
    supplier_id,
    supplier_name,
    payment_amount,
    -- Use a window function to get the running total of payments and subtract from the total
    sum_invoice_amt - SUM(payment_amount) OVER (PARTITION BY supplier_id ORDER BY payment_date) AS balance_outstanding,
    payment_date
FROM
    payment_schedule
ORDER BY
    supplier_id, 
    payment_date;