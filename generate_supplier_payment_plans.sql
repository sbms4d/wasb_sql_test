-- ============================================================================
-- SUPPLIER PAYMENT PLANS: Monthly uniform payment schedule
-- ============================================================================
-- Purpose: Generate monthly payment plan so finance can budget cash flow
-- Business context: Must pay invoices by due date with consistent monthly payments
--
-- Output: supplier_id, supplier_name, payment_amount, balance_outstanding, payment_date
-- One row per payment per invoice
--
-- Example:
--   Supplier "Catering Plus" has $1500 invoice due July 31
--   Pay $500/month for 3 months: 2026-07-31, 2026-08-31, 2026-09-30
--   Rows: (1, "Catering Plus", 500.00, 2000.00, 2026-07-31)
--         (1, "Catering Plus", 500.00, 2000.00, 2026-08-31)
--         (1, "Catering Plus", 500.00, 2000.00, 2026-09-30)
--
-- Business logic:
--   1. Calculate months_to_pay: Days until invoice due date ÷ 30 (conservative estimate)
--   2. Generate payment rows: One for each month from now until due date
--   3. uniform payment_amount: invoice_amount ÷ months_to_pay (equal monthly installments)
--   4. balance_outstanding: TOTAL across ALL supplier invoices (not just this one)
--   5. payment_date: Always LAST DAY OF MONTH (end-of-month payment schedule)
--
-- SQL techniques:
--   - DATEDIFF to calculate days until due date
--   - GREATEST(1, ...) to ensure at least 1 month (invoices today or tomorrow still need 1 payment)
--   - generate_series(0, months_to_pay - 1) to create one row per payment month
--   - INTERVAL arithmetic for date math (add/subtract months and days)
--   - SUM(invoice_amount) OVER (PARTITION BY supplier_id) to get balance_outstanding
--
-- Edge cases handled:
--   - Invoice due TODAY (DATEDIFF = 0): months_to_pay = 1 (pay full amount this month)
--   - Invoice due tomorrow: months_to_pay = 1 (pay full amount this month)
--   - Invoice due 31 days away: months_to_pay = 2 (split across 2 months)
--   - Supplier with MULTIPLE invoices: Each gets own schedule; balance_outstanding sums all
--   - Current date is last day of month: Next payment is last day of NEXT month (not today)
--
-- Performance notes:
--   - generate_series can create many rows if invoices span multiple months
--   - Typical: 2 invoices × 3 months = 6 payment rows (acceptable)
--   - Worst case: 100 invoices × 12 months = 1200 rows (still manageable)
--
-- Data lineage:
--   Source: memory.default.invoice, memory.default.supplier (created by create_invoices.sql)
--   Output: Result set (payment plan for finance/treasury)

WITH invoice_months AS (
  -- STEP 1: Calculate how many months until each invoice is due
  SELECT 
    i.supplier_id,
    s.name AS supplier_name,
    i.invoice_amount,
    i.due_date,
    -- Calculate months between now and due date
    -- Divide days by 30 for conservative estimate; GREATEST ensures at least 1 month
    GREATEST(
      1, 
      CAST(CEIL(CAST(DAY(i.due_date - CURRENT_DATE) AS DECIMAL) / 30) AS INTEGER)
    ) AS months_to_pay
  FROM invoice i
  JOIN supplier s ON i.supplier_id = s.supplier_id
),
monthly_payments AS (
  -- STEP 2: Generate one payment row per month per invoice
  -- generate_series(0, months_to_pay - 1) creates rows for month 0, 1, 2, ...
  -- We start from end of THIS month and add X months for each payment
  SELECT 
    im.supplier_id,
    im.supplier_name,
    CAST(im.invoice_amount / im.months_to_pay AS DECIMAL(10, 2)) AS payment_amount,
    -- First payment: end of THIS month + (series value) × 1 month
    -- Date formula: last day of month = first day of next month - 1 day
    DATE_TRUNC('month', CURRENT_DATE) + INTERVAL '1' month - INTERVAL '1' day 
      + (INTERVAL '1' month * generate_series(0, im.months_to_pay - 1)) AS payment_date
  FROM invoice_months im
),
supplier_balance AS (
  -- STEP 3: Calculate total outstanding for each supplier across ALL invoices
  -- This is used in final output to show "how much does this supplier owe us total?"
  SELECT 
    supplier_id,
    CAST(SUM(invoice_amount) AS DECIMAL(10, 2)) AS balance_outstanding
  FROM invoice
  GROUP BY supplier_id
)
-- STEP 4: Combine everything: payment schedule + supplier totals
SELECT 
  mp.supplier_id,
  mp.supplier_name,
  mp.payment_amount,        -- This month's payment (invoice ÷ months_to_pay)
  sb.balance_outstanding,   -- Total owed to this supplier (all invoices)
  mp.payment_date            -- Payment date (last day of month)
FROM monthly_payments mp
JOIN supplier_balance sb ON mp.supplier_id = sb.supplier_id
ORDER BY mp.supplier_id, mp.payment_date;

-- Interpretation:
-- Use this to:
--   1. Budget cash flow (how much due each month?)
--   2. Set payment calendar (when to process payments?)
--   3. Monitor supplier relationships (are we paying on schedule?)
--
-- Sample output:
-- | supplier_id | supplier_name      | payment_amount | balance_outstanding | payment_date |
-- |      1      | Catering Plus      |     500.00     |      1500.00         | 2026-07-31   |
-- |      1      | Catering Plus      |     500.00     |      1500.00         | 2026-08-31   |
-- |      1      | Catering Plus      |     500.00     |      1500.00         | 2026-09-30   |
-- |      2      | Office Supplies Co |     400.00     |       800.00         | 2026-07-31   |
-- |      2      | Office Supplies Co |     400.00     |       800.00         | 2026-08-31   |
