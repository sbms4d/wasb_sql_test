USE memory.default;

-- Generate a payment row for each invoice for every payment period.
WITH payment_schedule AS (
  SELECT
    i.supplier_id,
    last_day_of_month(DATE_ADD('month', offset - 1, CURRENT_DATE)) AS payment_date,
    i.invoice_amount / DATE_DIFF('month', CURRENT_DATE, i.due_date) AS monthly_invoice
  FROM INVOICE i,
       UNNEST(SEQUENCE(1, DATE_DIFF('month', CURRENT_DATE, i.due_date))) AS t(offset)
),
monthly_payment AS (
  SELECT
    ps.supplier_id,
    sup.name AS supplier_name,
    ps.payment_date,
    SUM(ps.monthly_invoice) AS payment_amount
  FROM payment_schedule ps
  JOIN SUPPLIER sup ON ps.supplier_id = sup.supplier_id
  GROUP BY ps.supplier_id, sup.name, ps.payment_date
),
total_invoice AS (
  SELECT supplier_id, SUM(invoice_amount) AS total_due
  FROM INVOICE
  GROUP BY supplier_id
),
final_schedule AS (
  SELECT
    mp.supplier_id,
    mp.supplier_name,
    mp.payment_date,
    mp.payment_amount,
    GREATEST(
      total_due - SUM(mp.payment_amount) OVER (
        PARTITION BY mp.supplier_id
        ORDER BY mp.payment_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
      ),
      0
    ) AS balance_to_pay
  FROM monthly_payment mp
  JOIN total_invoice ti ON mp.supplier_id = ti.supplier_id
)
SELECT 
  supplier_id, 
  supplier_name, 
  payment_amount, 
  balance_to_pay, 
  payment_date
FROM final_schedule
ORDER BY supplier_id, payment_date;
