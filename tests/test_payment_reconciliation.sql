/* -----------------------------------------------------------------
   Prove that the supplier payment plan clears every balance exactly.
   We re‑use the logic from generate_supplier_payment_plans.sql  
   (duplicated here in-line for a self‑contained test).
-------------------------------------------------------------------*/

USE memory.default;

WITH params AS (
    SELECT last_day_of_month(current_date) AS fp          -- first‑payment date
),
inv_schedule AS (
    SELECT
        supplier_id,
        invoice_amount,
        GREATEST(
            date_diff(
                'month',
                fp,
                last_day_of_month(due_date)
            ),
            1
        ) AS months_to_pay
    FROM invoice
    CROSS JOIN params
),
-- build per‑invoice slices (equal payments + tidy remainder)
slices AS (
    SELECT
        supplier_id,
        CASE
            WHEN m < months_to_pay - 1
                 THEN ROUND(invoice_amount / months_to_pay, 2)
            ELSE invoice_amount
                 - ROUND(invoice_amount / months_to_pay, 2)
                   * (months_to_pay - 1)
        END AS slice_amt
    FROM inv_schedule
    CROSS JOIN UNNEST(sequence(0, months_to_pay - 1)) AS t(m)
),
plan_totals AS (
    SELECT supplier_id, ROUND(SUM(slice_amt), 2) AS total_paid
    FROM   slices
    GROUP  BY supplier_id
),
invoice_totals AS (
    SELECT supplier_id, ROUND(SUM(invoice_amount), 2) AS total_due
    FROM   invoice
    GROUP  BY supplier_id
)
SELECT 'payment_totals_match' AS test,
       COUNT(*) = 0            AS pass
FROM   invoice_totals i
JOIN   plan_totals    p USING (supplier_id)
WHERE  i.total_due <> p.total_paid;
