WITH months AS (
    SELECT date_trunc('month', date_add('month', seq, current_date)) + INTERVAL '1' MONTH - INTERVAL '1' day AS payment_date
    FROM UNNEST(sequence(0, date_diff('month', date_trunc('month', current_date), date_trunc('month', (SELECT max(due_date) FROM memory.default.sexi_invoice))))) AS t(seq)
),
invoice_payments AS (
    SELECT
        i.supplier_id,
        i.invoice_amount,
        i.due_date,
        months.payment_date,
        date_trunc('month', current_date) + INTERVAL '1' MONTH - INTERVAL '1' day AS first_payment_date,
        date_diff('month', date_trunc('month', current_date) + INTERVAL '1' MONTH - INTERVAL '1' day, i.due_date) + 1 AS total_months,
        CASE
            WHEN months.payment_date <= i.due_date AND months.payment_date >= (date_trunc('month', current_date) + INTERVAL '1' MONTH - INTERVAL '1' day)
            THEN i.invoice_amount / (date_diff('month', date_trunc('month', current_date) + INTERVAL '1' MONTH - INTERVAL '1' day, i.due_date) + 1)
            ELSE 0
        END AS monthly_payment
    FROM memory.default.sexi_invoice i
    CROSS JOIN months
),
supplier_monthly_payments AS (
    SELECT
        supplier_id,
        payment_date,
        SUM(monthly_payment) AS payment_amount
    FROM invoice_payments
    WHERE monthly_payment > 0
    GROUP BY supplier_id, payment_date
),
supplier_balances AS (
    SELECT supplier_id, SUM(invoice_amount) AS balance_outstanding
    FROM memory.default.sexi_invoice
    GROUP BY supplier_id
)

SELECT
    s.supplier_id,
    sp.name AS supplier_name,
    smp.payment_amount,
    sb.balance_outstanding,
    smp.payment_date
FROM supplier_monthly_payments smp
JOIN supplier_balances sb ON smp.supplier_id = sb.supplier_id
JOIN memory.default.sexi_supplier sp ON sp.supplier_id = smp.supplier_id
JOIN (SELECT DISTINCT supplier_id FROM memory.default.sexi_invoice) s ON s.supplier_id = smp.supplier_id
ORDER BY s.supplier_id, smp.payment_date;
