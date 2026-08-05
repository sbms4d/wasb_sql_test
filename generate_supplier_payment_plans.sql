WITH
-- For each invoice, compute N payment periods and generate one row per period (0 through N-1).
-- N = number of months between end of current month and the invoice due date.
invoice_periods AS (
    SELECT
        i.supplier_id,
        i.invoice_ammount,
        date_diff('month', last_day_of_month(current_date), i.due_date) AS n_periods,
        period
    FROM memory.default.invoice AS i
    CROSS JOIN UNNEST(SEQUENCE(
        CAST(0 AS BIGINT),
        date_diff('month', last_day_of_month(current_date), i.due_date) - 1
    )) AS t(period)
),
-- Calculate the payment amount for each invoice in each period.
-- Base amount is truncated (floored) to the cent; the final period absorbs the remainder
-- so the invoice total is paid exactly.
invoice_payments AS (
    SELECT
        supplier_id,
        last_day_of_month(date_add('month', CAST(period AS INTEGER), current_date)) AS payment_date,
        CASE
            WHEN period = n_periods - 1
                THEN invoice_ammount
                     - CAST(n_periods - 1 AS DECIMAL(10, 0))
                       * TRUNCATE(invoice_ammount / CAST(n_periods AS DECIMAL(10, 0)), 2)
            ELSE TRUNCATE(invoice_ammount / CAST(n_periods AS DECIMAL(10, 0)), 2)
        END AS period_payment
    FROM invoice_periods
),
-- Aggregate payments across all invoices for each supplier into one row per month.
monthly_payments AS (
    SELECT
        supplier_id,
        payment_date,
        SUM(period_payment) AS payment_amount
    FROM invoice_payments
    GROUP BY supplier_id, payment_date
),
-- Total invoice balance per supplier, used to compute balance_outstanding.
supplier_totals AS (
    SELECT
        supplier_id,
        SUM(invoice_ammount) AS total_balance
    FROM memory.default.invoice
    GROUP BY supplier_id
)
SELECT
    mp.supplier_id,
    s.name                                                           AS supplier_name,
    CAST(mp.payment_amount AS DECIMAL(10, 2))                        AS payment_amount,
    -- Running balance: total owed minus cumulative payments up to and including this row.
    CAST(
        st.total_balance
        - SUM(mp.payment_amount) OVER (
            PARTITION BY mp.supplier_id
            ORDER BY mp.payment_date
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
          )
        AS DECIMAL(10, 2)
    )                                                                AS balance_outstanding,
    mp.payment_date
FROM monthly_payments          AS mp
JOIN memory.default.supplier   AS s  ON s.supplier_id  = mp.supplier_id
JOIN supplier_totals           AS st ON st.supplier_id = mp.supplier_id
ORDER BY mp.supplier_id ASC, mp.payment_date ASC;
