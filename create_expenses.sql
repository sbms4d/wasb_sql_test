-- ============================================================================
-- EXPENSE TABLE: Itemized receipts from last night's Christmas party disaster
-- ============================================================================
-- Purpose: Load expense line items for reconciliation and accountability
-- Columns: employee_id (FK), unit_price (DECIMAL), quantity (TINYINT)
--
-- Business logic:
--   - Each row represents ONE PURCHASED ITEM (not a transaction total)
--   - Expense amount per line = unit_price * quantity
--   - Total employee spending = SUM(unit_price * quantity) grouped by employee_id
--   - Used to calculate who exceeded spending limits (>1000)
--
-- Type safety:
--   - unit_price as DECIMAL(8,2) to handle currency without floating-point errors
--   - quantity as TINYINT (max 255 units per item, sufficient for expense tracking)
--   - employee_id as TINYINT to match EMPLOYEE table
--
-- Edge cases handled:
--   - Quantity of 0 (cancelled items) will be included but contribute $0 to totals
--   - Unit price can be fractional (e.g., 15.99) — DECIMAL preserves precision
--   - Missing employee_id in EXPENSE (orphaned lines) will be handled by LEFT JOIN in queries
--
-- Data lineage:
--   Source: finance/receipts_from_last_night/ directory (CSV files)
--   Target: memory.default.expense (in-memory Presto table)

CREATE TABLE expense AS
SELECT 
  CAST(employee_id AS TINYINT) AS employee_id,
  CAST(unit_price AS DECIMAL(8, 2)) AS unit_price,
  CAST(quantity AS TINYINT) AS quantity
FROM memory.default.expense_source;

-- Verification query (optional, run separately if needed):
-- SELECT COUNT(*) AS total_line_items,
--        COUNT(DISTINCT employee_id) AS employees_with_expenses,
--        SUM(unit_price * quantity) AS total_spending,
--        MAX(unit_price * quantity) AS largest_single_item
-- FROM expense;
