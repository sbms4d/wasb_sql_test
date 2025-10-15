USE memory.default;

-- Goal: Calculate monthly payment plans per supplier to fully pay off invoices
-- Payments should be evenly spread across months until each invoice's due date
-- One payment per supplier per month, summing all invoice payments due that month

-- -----------------------------------
-- Step 1: Join Supplier & Invoice
-- -----------------------------------

WITH supplier_invoices AS (
  SELECT
    s.supplier_id,
    s.name AS supplier_name,
    i.invoice_ammount,
    i.due_date
  FROM supplier s
  JOIN invoice i ON s.supplier_id = i.supplier_id
),

-- ----------------------------------------------------
-- Step 2: Determine Payment Period for Each Invoice
-- ----------------------------------------------------
-- Calculate:
-- - the last day of the current month
-- - how many months until each invoice's due date (inclusive)
payment_schedule AS (
  SELECT
    supplier_id,
    supplier_name,
    invoice_ammount,
    due_date,
    -- Calculate last day of this month
    last_day_of_current_month,
    -- Calculate number of months for payment duration (1-based)
    months_to_pay
  FROM (
    SELECT
      supplier_id,
      supplier_name,
      invoice_ammount,
      due_date,
      date_trunc('month', current_date) + INTERVAL '1' month - INTERVAL '1' day AS last_day_of_current_month,
      -- Months difference between last day of current month and due_date, +1 to be inclusive
      date_diff('month', date_trunc('month', current_date), date_trunc('month', due_date)) + 1 AS months_to_pay
    FROM supplier_invoices
  )
),

-- --------------------------------------------------------
-- Step 3: Create Monthly Offsets for Each Invoice
-- --------------------------------------------------------
-- Generate a sequence like [0, 1, 2] if months_to_pay = 3
invoice_payments AS (
  SELECT
    supplier_id,
    supplier_name,
    invoice_ammount,
    due_date,
    months_to_pay,
    last_day_of_current_month,
    -- Generate sequence 0..months_to_pay-1 for months to pay
    sequence(0, months_to_pay - 1) AS payment_month_offsets
  FROM payment_schedule
),

-- ----------------------------------------------------------------------
-- Step 4: Expand Each Invoice into Rows: One Per Payment Month
-- ----------------------------------------------------------------------
-- Calculates:
-- - payment_date: end of each future month
-- - monthly_payment_amount: equal split of invoice_ammount
payments_exploded AS (
  SELECT
    supplier_id,
    supplier_name,
    invoice_ammount,
    due_date,
    months_to_pay,
    last_day_of_current_month,
    offset,
    -- Calculate payment date as last day of month for each payment offset
    date_add('month', offset, last_day_of_current_month) AS payment_date,
    -- Monthly payment per invoice (uniform)
    invoice_ammount / months_to_pay AS monthly_payment_amount
  FROM invoice_payments
  CROSS JOIN UNNEST(payment_month_offsets) AS t(offset)
),

-- -----------------------------------------------------------
-- Step 5: Aggregate Payments Per Supplier Per Payment Date
-- -----------------------------------------------------------
-- If a supplier has multiple invoices, payments are combined monthly
supplier_payments AS (
  SELECT
    supplier_id,
    supplier_name,
    payment_date,
    SUM(monthly_payment_amount) AS payment_amount
  FROM payments_exploded
  GROUP BY supplier_id, supplier_name, payment_date
),

-- -------------------------------------------
-- Step 6: Calculate Balance Outstanding
-- -------------------------------------------
-- Just sum of all invoices per supplier
supplier_balances AS (
  SELECT
    supplier_id,
    SUM(invoice_ammount) AS balance_outstanding
  FROM supplier_invoices
  GROUP BY supplier_id
)

-- Final Output: Payment Plan View
SELECT
  sp.supplier_id,
  sp.supplier_name,
  sp.payment_amount,
  sb.balance_outstanding,
  sp.payment_date
FROM supplier_payments sp
JOIN supplier_balances sb ON sp.supplier_id = sb.supplier_id
ORDER BY sp.supplier_id, sp.payment_date;
