-- Generate a monthly payment plan by supplier, dynamically
WITH invoice_data AS (
    SELECT
        company_name,
        invoice_amount,
        due_date,
        DATE_TRUNC('month', CURRENT_DATE) + INTERVAL '1' MONTH - INTERVAL '1' DAY AS start_date
    FROM INVOICE
),
date_sequence AS (
    -- Gera até 24 meses (ajuste conforme necessário)
    SELECT DATE_TRUNC('month', CURRENT_DATE) + INTERVAL '1' MONTH - INTERVAL '1' DAY AS payment_date
    UNION ALL
    SELECT payment_date + INTERVAL '1' MONTH
    FROM date_sequence
    WHERE payment_date + INTERVAL '1' MONTH <= DATE '2030-12-31'
),
expanded_payments AS (
-- Expands each invoice into N monthly installments (from start to due_date)
    SELECT
        company_name,
        d.payment_date,
        i.invoice_amount / (MONTHS_BETWEEN(i.due_date, i.start_date) + 1) AS monthly_amount
    FROM invoice_data i
    JOIN date_sequence d ON d.payment_date BETWEEN i.start_date AND i.due_date
),
supplier_monthly_payments AS (
-- Adds the amounts by supplier and month (if you have multiple invoices)
    SELECT
        supplier_id,
        supplier_name,
        payment_date,
        ROUND(SUM(monthly_amount), 2) AS payment_amount
    FROM expanded_payments
    GROUP BY supplier_id, supplier_name, payment_date
),
final_schedule AS (
-- Calculates the outstanding balance (future installments)
    SELECT
        *,
        SUM(payment_amount) OVER (
            PARTITION BY supplier_id
            ORDER BY payment_date
            ROWS BETWEEN CURRENT ROW AND UNBOUNDED FOLLOWING
        ) - payment_amount AS balance_outstanding
    FROM supplier_monthly_payments
)
SELECT
    company_name,
    payment_amount,
    ROUND(balance_outstanding, 2) AS balance_outstanding,
    payment_date
FROM final_schedule
ORDER BY company_name, payment_date;
