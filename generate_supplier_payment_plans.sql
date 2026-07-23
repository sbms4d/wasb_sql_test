USE memory.default;

WITH params AS (
    SELECT last_day_of_month(current_date) AS first_payment_date
),
invoice_windows AS (
    SELECT
        row_number() OVER (ORDER BY supplier_id, due_date, invoice_ammount) AS invoice_id,
        i.supplier_id,
        i.invoice_ammount,
        i.due_date,
        date_diff('month', p.first_payment_date, i.due_date) AS months_until_due,
        p.first_payment_date
    FROM invoice i
    CROSS JOIN params p
    WHERE i.due_date > p.first_payment_date
),
invoice_monthly_payments AS (
    SELECT
        iw.invoice_id,
        iw.supplier_id,
        iw.invoice_ammount,
        last_day_of_month(date_add('month', payment_index - 1, iw.first_payment_date)) AS payment_date,
        CAST(
            CASE
                WHEN payment_index < iw.months_until_due THEN round(iw.invoice_ammount / iw.months_until_due, 2)
                ELSE iw.invoice_ammount - (round(iw.invoice_ammount / iw.months_until_due, 2) * (iw.months_until_due - 1))
            END
            AS DECIMAL(12, 2)
        ) AS payment_amount
    FROM invoice_windows iw
    CROSS JOIN UNNEST(sequence(1, iw.months_until_due)) AS t (payment_index)
),
supplier_monthly_payments AS (
    SELECT
        supplier_id,
        payment_date,
        CAST(sum(payment_amount) AS DECIMAL(12, 2)) AS payment_amount
    FROM invoice_monthly_payments
    GROUP BY supplier_id, payment_date
),
supplier_totals AS (
    SELECT
        supplier_id,
        CAST(sum(invoice_ammount) AS DECIMAL(12, 2)) AS total_invoiced
    FROM invoice
    GROUP BY supplier_id
),
supplier_balances AS (
    SELECT
        smp.supplier_id,
        smp.payment_date,
        smp.payment_amount,
        CAST(
            st.total_invoiced - sum(smp.payment_amount) OVER (
                PARTITION BY smp.supplier_id
                ORDER BY smp.payment_date
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
            )
            AS DECIMAL(12, 2)
        ) AS balance_outstanding
    FROM supplier_monthly_payments smp
    JOIN supplier_totals st
        ON st.supplier_id = smp.supplier_id
)
SELECT
    sb.supplier_id,
    s.name AS supplier_name,
    sb.payment_amount,
    sb.balance_outstanding,
    sb.payment_date
FROM supplier_balances sb
JOIN supplier s
    ON s.supplier_id = sb.supplier_id
ORDER BY sb.supplier_id, sb.payment_date;
