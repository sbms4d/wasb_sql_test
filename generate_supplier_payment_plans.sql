USE memory.default;

WITH invoice_payment_schedule AS (
SELECT
i.supplier_id,
s.name AS supplier_name,
i.invoice_ammount,
i.due_date,
DATE '2026-08-31' AS first_payment_date,
date_diff('month', DATE '2026-08-31', i.due_date) AS payment_months
FROM INVOICE i
JOIN SUPPLIER s
ON i.supplier_id = s.supplier_id
),

invoice_monthly_payments AS (
SELECT
supplier_id,
supplier_name,
date_add('month', month_number, first_payment_date) AS payment_date,
invoice_ammount / CAST(payment_months AS DECIMAL(8,2)) AS invoice_payment_amount
FROM invoice_payment_schedule
CROSS JOIN UNNEST(sequence(0, payment_months - 1)) AS t(month_number)
),

supplier_monthly_payments AS (
SELECT
supplier_id,
supplier_name,
payment_date,
SUM(invoice_payment_amount) AS payment_amount
FROM invoice_monthly_payments
GROUP BY
supplier_id,
supplier_name,
payment_date
),

supplier_totals AS (
SELECT
supplier_id,
SUM(invoice_ammount) AS total_invoice_amount
FROM INVOICE
GROUP BY supplier_id
)

SELECT
p.supplier_id,
p.supplier_name,
p.payment_amount,
t.total_invoice_amount
- SUM(p.payment_amount) OVER (
PARTITION BY p.supplier_id
ORDER BY p.payment_date
ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
) AS balance_outstanding,
p.payment_date
FROM supplier_monthly_payments p
JOIN supplier_totals t
ON p.supplier_id = t.supplier_id
ORDER BY
p.supplier_id,
p.payment_date;