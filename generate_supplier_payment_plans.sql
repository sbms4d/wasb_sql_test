USE memory.default;

WITH invoice_months AS (
    SELECT
        supplier_id,
        invoice_ammount,
        date_diff(
            'month',
            date_trunc('month', current_date),
            date_trunc('month', due_date)
        ) AS months_to_pay
    FROM invoice
),

invoice_payment_rows AS (
    SELECT
        im.supplier_id,
        im.invoice_ammount,
        im.months_to_pay,
        month_offset,
        CAST(
            round(im.invoice_ammount / CAST(im.months_to_pay AS DECIMAL(8, 2)), 2)
            AS DECIMAL(8, 2)
        ) AS regular_payment
    FROM invoice_months im
    CROSS JOIN UNNEST(sequence(CAST(0 AS BIGINT), im.months_to_pay - 1)) AS t(month_offset)
),

invoice_payments AS (
    SELECT
        supplier_id,
        month_offset,
        CASE
            WHEN month_offset = months_to_pay - 1 THEN
                CAST(
                    invoice_ammount - regular_payment * CAST(months_to_pay - 1 AS DECIMAL(8, 2))
                    AS DECIMAL(8, 2)
                )
            ELSE regular_payment
        END AS invoice_payment_amount
    FROM invoice_payment_rows
),

monthly_supplier_payments AS (
    SELECT
        supplier_id,
        last_day_of_month(date_add('month', month_offset, current_date)) AS payment_date,
        CAST(SUM(invoice_payment_amount) AS DECIMAL(8, 2)) AS payment_amount
    FROM invoice_payments
    GROUP BY supplier_id, month_offset
),

supplier_totals AS (
    SELECT
        supplier_id,
        CAST(SUM(invoice_ammount) AS DECIMAL(8, 2)) AS total_due
    FROM invoice
    GROUP BY supplier_id
)

SELECT
    m.supplier_id,
    s.name AS supplier_name,
    m.payment_amount,
    CAST(
        st.total_due
        - SUM(m.payment_amount) OVER (
            PARTITION BY m.supplier_id
            ORDER BY m.payment_date
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        )
        AS DECIMAL(8, 2)
    ) AS balance_outstanding,
    m.payment_date
FROM monthly_supplier_payments m
JOIN supplier s
    ON m.supplier_id = s.supplier_id
JOIN supplier_totals st
    ON m.supplier_id = st.supplier_id
ORDER BY
    m.supplier_id,
    m.payment_date;