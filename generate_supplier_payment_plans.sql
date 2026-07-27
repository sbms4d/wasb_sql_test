USE memory.default;

-- Fixed interpretations:
--   * invoice_ammount preserves the required source-schema spelling.
--   * An invoice due N months from now has N payments at offsets 0..N-1,
--     starting at this month-end and therefore finishing before its due date.
--   * current_date is Trino-session-relative; validation uses a UTC session.
--   * Residual cents are distributed across the earliest instalments so
--     payments differ by at most one cent and every invoice reconciles exactly.
--   * Each supplier receives one aggregated payment row per month.
WITH
run_context AS (
    SELECT date_trunc('month', current_date) AS current_month_start
),
invoice_terms AS (
    SELECT
        invoice.supplier_id,
        invoice.invoice_ammount,
        invoice.due_date,
        run_context.current_month_start,
        date_diff(
            'month',
            run_context.current_month_start,
            date_trunc('month', invoice.due_date)
        ) AS payment_count,
        CAST(invoice.invoice_ammount * DECIMAL '100' AS BIGINT) AS invoice_cents
    FROM invoice
    CROSS JOIN run_context
),
valid_invoice_terms AS (
    SELECT
        supplier_id,
        current_month_start,
        payment_count,
        invoice_cents,
        invoice_cents / payment_count AS base_payment_cents,
        invoice_cents % payment_count AS remainder_cents
    FROM invoice_terms
    -- The loaded-data gate requires future-due invoices. This guard prevents a
    -- descending sequence if invalid external data is introduced.
    WHERE payment_count > 0
),
invoice_instalments AS (
    SELECT
        valid_invoice_terms.supplier_id,
        last_day_of_month(
            date_add(
                'month',
                payment_offset,
                valid_invoice_terms.current_month_start
            )
        ) AS payment_date,
        valid_invoice_terms.base_payment_cents
            + IF(
                payment_offset < valid_invoice_terms.remainder_cents,
                CAST(1 AS BIGINT),
                CAST(0 AS BIGINT)
            ) AS payment_cents
    FROM valid_invoice_terms
    CROSS JOIN UNNEST(
        sequence(CAST(0 AS BIGINT), valid_invoice_terms.payment_count - 1)
    ) AS offsets (payment_offset)
),
monthly_payments AS (
    -- Aggregate different invoices before windowing so a supplier has exactly
    -- one row for each payment month.
    SELECT
        supplier_id,
        payment_date,
        SUM(payment_cents) AS payment_cents
    FROM invoice_instalments
    GROUP BY supplier_id, payment_date
),
payment_balances AS (
    SELECT
        monthly_payments.supplier_id,
        monthly_payments.payment_date,
        monthly_payments.payment_cents,
        SUM(monthly_payments.payment_cents) OVER (
            PARTITION BY monthly_payments.supplier_id
        )
            - SUM(monthly_payments.payment_cents) OVER (
                PARTITION BY monthly_payments.supplier_id
                ORDER BY monthly_payments.payment_date
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
            ) AS balance_cents
    FROM monthly_payments
)
SELECT
    payment_balances.supplier_id,
    supplier.name AS supplier_name,
    CAST(
        CAST(payment_balances.payment_cents AS DECIMAL(20, 2))
            / DECIMAL '100'
        AS DECIMAL(20, 2)
    ) AS payment_amount,
    CAST(
        CAST(payment_balances.balance_cents AS DECIMAL(20, 2))
            / DECIMAL '100'
        AS DECIMAL(20, 2)
    ) AS balance_outstanding,
    payment_balances.payment_date
FROM payment_balances
JOIN supplier
    ON supplier.supplier_id = payment_balances.supplier_id
ORDER BY payment_balances.supplier_id, payment_balances.payment_date;
