/*-----------------------------------------------------------
  generate_supplier_payment_plans.sql

  Supplier‑payment plan

  - Builds a separate uniform schedule for EACH invoice
    and aggregates to one payment per supplier‑month.
  - Counts the months from first‑payment month up to
    (but NOT including) the invoice’s due‑month, 
    so every invoice is cleared before its due date.
  - Allows uneven totals when invoices overlap, as spec states.
  - Last slice is a remainder to eliminate rounding drift;
    balance_outstanding always finishes at 0.00 (future proofing).
-----------------------------------------------------------*/

USE memory.default;

-- first payment = end of this month
WITH params AS (                                       
    SELECT last_day_of_month(current_date) AS first_payment_date
),

-- per‑invoice payment schedule
inv_schedule AS (                               
    SELECT
        i.supplier_id,
        s.name                             AS supplier_name,
        i.invoice_amount,
        i.due_date,
        p.first_payment_date,
        -- number of monthly instalments (≥ 1) – clears before due‑month
        GREATEST(
            date_diff(
                'month',
                p.first_payment_date,
                last_day_of_month(i.due_date)
            ),
            1
        )                                  AS num_payments,
        -- uniform monthly instalment (rounded once to 2 dp)
        ROUND(
            i.invoice_amount /
            GREATEST(
                date_diff(
                    'month',
                    p.first_payment_date,
                    last_day_of_month(i.due_date)
                ),
                1
            ),
            2
        )                                  AS monthly_payment
    FROM invoice  i
    JOIN supplier s ON i.supplier_id = s.supplier_id
    CROSS JOIN params p
),

-- explode into one row per month
invoice_months AS (                                   
    SELECT
        supplier_id,
        supplier_name,
        DATE_ADD('month', m, first_payment_date) AS payment_date,
        -- final slice gets tidy remainder
        CASE
            WHEN m < num_payments - 1
                 THEN monthly_payment
            ELSE CAST(
                     invoice_amount 
                       - (monthly_payment * (num_payments - 1))
                     AS DECIMAL(18,2)
                 )
        END AS payment_amount
    FROM inv_schedule
    CROSS JOIN UNNEST(sequence(0, num_payments - 1)) AS t (m)
),

-- aggregate by supplier & month
supplier_months AS (                                  
    SELECT
        supplier_id,
        supplier_name,
        last_day_of_month(payment_date)     AS payment_date,
        ROUND(SUM(payment_amount), 2)       AS payment_amount
    FROM invoice_months
    GROUP BY
        supplier_id,
        supplier_name,
        last_day_of_month(payment_date)
),

-- running balance per supplier
running_balance AS (                                  
    SELECT
        sm.*,
        inv.total_amt
          - SUM(sm.payment_amount) OVER (
                PARTITION BY sm.supplier_id
                ORDER BY sm.payment_date
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
            ) AS balance_outstanding
    FROM supplier_months sm
    JOIN (
        SELECT supplier_id, SUM(invoice_amount) AS total_amt
        FROM invoice
        GROUP BY supplier_id
    ) inv ON sm.supplier_id = inv.supplier_id
)

SELECT
    supplier_id,
    supplier_name,
    payment_amount,
    balance_outstanding,
    payment_date
FROM running_balance
ORDER BY supplier_id, payment_date;
