USE memory.default;


WITH months as (
-- For each invoice, compute how many end-of-month payments are needed
 SELECT
    supplier_id,
    invoice_amount,
    due_date,
    date_diff('month', last_day_of_month(DATE '2026-02-02'), due_date) + 1 AS months_to_pay
FROM invoice 
),

monthly_rates as (
-- Uniform monthly rate per invoice (invoice amount spread across months_to_pay)
 SELECT 
    supplier_id,
    invoice_amount,
    due_date,
    months_to_pay,
   ROUND(invoice_amount/months_to_pay, 2) as rate_amount
 FROM months
),

invoice_payment_schedule as (
-- Month offsets per invoice
 SELECT 
     supplier_id,
     invoice_amount,
     due_date,
     months_to_pay,
     rate_amount,
     sequence(0, months_to_pay - 1) AS month_offsets
FROM monthly_rates
 ),
 
invoice_payment_schedule_exploded as (
-- One row per invoice per month payment
 SELECT 
     supplier_id,
     invoice_amount,
     due_date,
     months_to_pay,
     rate_amount,
     month_index
FROM invoice_payment_schedule
CROSS JOIN UNNEST (month_offsets) AS t(month_index)
),

invoice_payment_calendar AS (
-- Convert offsets into actual end-of-month payment dates
 SELECT
     supplier_id,
     invoice_amount,
     rate_amount,
     last_day_of_month(date_add('month',month_index,last_day_of_month(DATE '2026-02-02'))) AS payment_date
 FROM invoice_payment_schedule_exploded
),

supplier_payment_amount as (
-- Suppliers receive a single aggregated payment per month across all their invoices
  SELECT
     supplier_id,
     SUM(rate_amount) as payment_amount,
     payment_date
     
FROM invoice_payment_calendar
GROUP BY supplier_id, payment_date
),

monthly_plan AS (
-- Compute remaining balance after each monthly payment
    SELECT 
        spa.supplier_id,
        s.name AS supplier_name,
        spa.payment_amount,
        ROUND(
            SUM(spa.payment_amount) OVER (PARTITION BY spa.supplier_id)
            - SUM(spa.payment_amount) OVER (
                PARTITION BY spa.supplier_id
                ORDER BY spa.payment_date
            ),
            2
        ) AS balance_outstanding,
        spa.payment_date
    FROM supplier_payment_amount spa
    JOIN supplier s
        ON s.supplier_id = spa.supplier_id
)
SELECT 
    supplier_id,
    supplier_name,
    CAST(payment_amount AS DECIMAL (18,2)) as payment_amount,
    CAST(balance_outstanding AS DECIMAL (18,2)) as balance_outstanding,
    payment_date
FROM monthly_plan
ORDER BY supplier_id, payment_date;