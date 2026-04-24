USE memory.default;
-- Return number of payments from current date
WITH invoice_plan AS (
    SELECT
        supplier_id,
        invoice_ammount,
        due_date,
        date_diff('month', last_day_of_month(current_date), due_date) AS n_payments
    FROM invoice
),
-- Return payment monthly payment and transpose data
per_invoice_payments AS (
    SELECT
        ip.supplier_id,
        ip.invoice_ammount / ip.n_payments AS payment_portion,
        last_day_of_month(date_add('month', payment_index - 1, current_date)) AS payment_date
    FROM invoice_plan ip
    CROSS JOIN UNNEST(sequence(1, ip.n_payments)) AS t (payment_index)
),
-- Agregate by supplier / monthly payment
supplier_monthly AS (
    SELECT
        supplier_id,
        payment_date,
        SUM(payment_portion) AS payment_amount
    FROM per_invoice_payments
    GROUP BY supplier_id, payment_date
),
-- agregate by supplier 
supplier_totals AS (
    SELECT
        supplier_id,
        SUM(invoice_ammount) AS total_supplier
    FROM invoice
    GROUP BY supplier_id
)
-- Final query
SELECT
    sm.supplier_id,
    s.name AS supplier_name,
    CAST(sm.payment_amount AS DECIMAL(8, 2)) AS payment_amount,
    CAST(
        st.total_supplier - SUM(sm.payment_amount) OVER (
            PARTITION BY sm.supplier_id
            ORDER BY sm.payment_date
        )
        AS DECIMAL(8, 2)
    ) AS balance_outstanding,
    sm.payment_date
FROM supplier_monthly sm
JOIN supplier s         ON s.supplier_id  = sm.supplier_id
JOIN supplier_totals st ON st.supplier_id = sm.supplier_id
ORDER BY sm.supplier_id, sm.payment_date;