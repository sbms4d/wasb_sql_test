USE memory.default;

WITH invoice_intervals AS (
    SELECT 
        i.supplier_id,
        s.name AS supplier_name,
        i.invoice_amount,
        i.due_date,
        (CAST(EXTRACT(YEAR FROM i.due_date) AS INT) - CAST(EXTRACT(YEAR FROM CURRENT_DATE) AS INT)) * 12 + 
        (CAST(EXTRACT(MONTH FROM i.due_date) AS INT) - CAST(EXTRACT(MONTH FROM CURRENT_DATE) AS INT)) + 1 AS total_months
    FROM invoice i
    JOIN supplier s ON i.supplier_id = s.supplier_id
),
expanded_payments AS (
    SELECT 
        ii.supplier_id,
        ii.supplier_name,
        ii.due_date,
        CAST(ii.invoice_amount / ii.total_months AS DECIMAL(8,2)) AS payment_amount,
        m.month_index,
        CAST(DATE_TRUNC('month', CURRENT_DATE + INTERVAL '1' MONTH * m.month_index) + INTERVAL '1' MONTH - INTERVAL '1' DAY AS DATE) AS payment_date
    FROM invoice_intervals ii
    CROSS JOIN UNNEST(sequence(0, 11)) AS m(month_index)
    WHERE m.month_index < ii.total_months
),
monthly_aggregates AS (
    SELECT 
        supplier_id,
        supplier_name,
        payment_date,
        SUM(payment_amount) AS monthly_payment_amount
    FROM expanded_payments
    GROUP BY supplier_id, supplier_name, payment_date
)
SELECT 
    ma.supplier_id,
    ma.supplier_name,
    ma.monthly_payment_amount AS payment_amount,
    CAST(SUM(ma.monthly_payment_amount) OVER(PARTITION BY ma.supplier_id) - 
         SUM(ma.monthly_payment_amount) OVER(PARTITION BY ma.supplier_id ORDER BY ma.payment_date) AS DECIMAL(8,2)) AS balance_outstanding,
    ma.payment_date
FROM monthly_aggregates ma
ORDER BY ma.supplier_id, ma.payment_date;