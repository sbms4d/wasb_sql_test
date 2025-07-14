-- When interacting with trino, `USE` the `memory.default` catalogue.schema.
USE memory.default;

-- Main query to generate supplier payment plans with $1500 flat monthly payments
WITH supplier_totals AS (
    -- Calculate total amount due for each supplier across all invoices
    SELECT 
        s.supplier_id,
        s.name AS supplier_name,
        SUM(i.invoice_amount) AS total_due
    FROM SUPPLIER s
    JOIN INVOICE i ON s.supplier_id = i.supplier_id
    GROUP BY s.supplier_id, s.name
),
payment_installments AS (
    -- Generate payment installments for each supplier
    SELECT 
        st.supplier_id,
        st.supplier_name,
        st.total_due,
        -- Calculate number of payments needed (total_due / 1500, rounded up)
        CEIL(st.total_due / 1500.00) AS payment_count,
        -- Generate payment numbers (1, 2, 3, etc.)
        payment_number
    FROM supplier_totals st
    CROSS JOIN UNNEST(sequence(1, CAST(CEIL(st.total_due / 1500.00) AS BIGINT))) AS t(payment_number)
),
calculated_payments AS (
    -- Calculate payment amounts and dates
    SELECT 
        pi.supplier_id,
        pi.supplier_name,
        pi.total_due,
        -- Payment amount is $1500, except for final payment which is remaining balance
        CASE 
            WHEN pi.payment_number = pi.payment_count THEN 
                pi.total_due - (1500.00 * (pi.payment_number - 1))
            ELSE 1500.00
        END AS payment_amount,
        -- Payment date is last day of month, starting from current month
        DATE_ADD('month', pi.payment_number - 1, LAST_DAY_OF_MONTH(CURRENT_DATE)) AS payment_date,
        pi.payment_number
    FROM payment_installments pi
)
-- Final result with running balance calculation
SELECT 
    cp.supplier_id,
    cp.supplier_name,
    ROUND(cp.payment_amount, 2) AS payment_amount,
    ROUND(cp.total_due - SUM(cp.payment_amount) OVER (
        PARTITION BY cp.supplier_id 
        ORDER BY cp.payment_date
    ), 2) AS balance_outstanding,
    cp.payment_date
FROM calculated_payments cp
ORDER BY cp.supplier_name, cp.payment_date;

-- Verify payment plan calculations
SELECT 
    s.supplier_id,
    s.name AS supplier_name,
    COUNT(*) AS invoice_count,
    SUM(i.invoice_amount) AS total_invoice_amount,
    CEIL(SUM(i.invoice_amount) / 1500.00) AS estimated_payments_needed
FROM SUPPLIER s
LEFT JOIN INVOICE i ON s.supplier_id = i.supplier_id
GROUP BY s.supplier_id, s.name
ORDER BY s.supplier_id;
