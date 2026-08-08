-- Generate one payment per supplier per month.
-- Payments start at the end of the current month.
-- Each invoice is divided evenly across the months available
-- before its due date. The final payment is adjusted for rounding
-- so that the supplier is never overpaid.

WITH invoice_schedule AS (
    SELECT
        supplier_id,
        invoice_ammount,
        due_date,
        date_diff(
            'month',
            date_trunc('month', current_date),
            date_trunc('month', due_date)
        ) AS payment_months
    FROM invoice
),

monthly_invoice_payments AS (
    SELECT
        supplier_id,
        invoice_ammount,
        payment_months,
        month_offset,
        CAST(invoice_ammount / payment_months AS DECIMAL(12, 2))
            AS rounded_monthly_payment
    FROM invoice_schedule
    CROSS JOIN UNNEST(
        sequence(0, payment_months - 1)
    ) AS t(month_offset)
),

adjusted_invoice_payments AS (
    SELECT
        supplier_id,
        month_offset,
        CASE
            WHEN month_offset = payment_months - 1 THEN
                CAST(invoice_ammount AS DECIMAL(12, 2))
                - SUM(rounded_monthly_payment) OVER (
                    PARTITION BY supplier_id, invoice_ammount
                    ORDER BY month_offset
                    ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
                )
            ELSE rounded_monthly_payment
        END AS payment_amount
    FROM monthly_invoice_payments
),

supplier_payments AS (
    SELECT
        supplier_id,
        month_offset,
        CAST(SUM(payment_amount) AS DECIMAL(8, 2)) AS payment_amount
    FROM adjusted_invoice_payments
    GROUP BY supplier_id, month_offset
),

supplier_balances AS (
    SELECT
        supplier_id,
        SUM(invoice_ammount) AS total_invoice_amount
    FROM invoice
    GROUP BY supplier_id
)

SELECT
    sp.supplier_id,
    s.name AS supplier_name,
    sp.payment_amount,

    CAST(
        sb.total_invoice_amount
        - SUM(sp.payment_amount) OVER (
            PARTITION BY sp.supplier_id
            ORDER BY sp.month_offset
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        )
        AS DECIMAL(8, 2)
    ) AS balance_outstanding,

    last_day_of_month(
        date_add('month', sp.month_offset, current_date)
    ) AS payment_date

FROM supplier_payments sp
JOIN supplier s
    ON s.supplier_id = sp.supplier_id
JOIN supplier_balances sb
    ON sb.supplier_id = sp.supplier_id

ORDER BY
    sp.supplier_id,
    payment_date;