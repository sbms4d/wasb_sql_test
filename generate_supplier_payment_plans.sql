WITH
today AS (
    SELECT date_trunc('month', current_date) AS month_start
),
invoice_terms AS (
    SELECT
        invoice.supplier_id,
        invoice.invoice_ammount,
        today.month_start,
        date_diff(
            'month',
            today.month_start,
            date_trunc('month', invoice.due_date)
        ) AS months_to_pay
    FROM memory.default.invoice AS invoice
    CROSS JOIN today
),
invoice_payments AS (
    SELECT
        invoice_terms.supplier_id,
        payment_no,
        last_day_of_month(
            date_add('month', payment_no, invoice_terms.month_start)
        ) AS payment_date,
        CASE
            WHEN payment_no = invoice_terms.months_to_pay - 1 THEN
                invoice_terms.invoice_ammount
                - ROUND(
                    invoice_terms.invoice_ammount
                    / CAST(invoice_terms.months_to_pay AS DECIMAL(8, 0)),
                    2
                ) * CAST(invoice_terms.months_to_pay - 1 AS DECIMAL(8, 0))
            ELSE ROUND(
                invoice_terms.invoice_ammount
                / CAST(invoice_terms.months_to_pay AS DECIMAL(8, 0)),
                2
            )
        END AS payment_amount
    FROM invoice_terms
    CROSS JOIN UNNEST(
        sequence(CAST(0 AS BIGINT), invoice_terms.months_to_pay - 1)
    ) AS payment_numbers (payment_no)
),
monthly_supplier_payment AS (
    SELECT
        supplier_id,
        payment_date,
        SUM(payment_amount) AS payment_amount
    FROM invoice_payments
    GROUP BY supplier_id, payment_date
)
SELECT
    monthly_supplier_payment.supplier_id,
    supplier.name AS supplier_name,
    CAST(monthly_supplier_payment.payment_amount AS DECIMAL(12, 2))
        AS payment_amount,
    CAST(
        SUM(monthly_supplier_payment.payment_amount) OVER (
            PARTITION BY monthly_supplier_payment.supplier_id
        ) - SUM(monthly_supplier_payment.payment_amount) OVER (
            PARTITION BY monthly_supplier_payment.supplier_id
            ORDER BY monthly_supplier_payment.payment_date
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        )
        AS DECIMAL(12, 2)
    ) AS balance_outstanding,
    monthly_supplier_payment.payment_date
FROM monthly_supplier_payment
JOIN memory.default.supplier AS supplier
    ON supplier.supplier_id = monthly_supplier_payment.supplier_id
ORDER BY
    monthly_supplier_payment.supplier_id,
    monthly_supplier_payment.payment_date;
