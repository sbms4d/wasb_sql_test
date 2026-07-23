-- ============================================================================
-- EXPENSE ACCOUNTABILITY REPORT: Employees exceeding spend limits
-- ============================================================================
-- Purpose: Identify who spent >1000 and hold their managers accountable
-- Business context: After last night's Christmas party disaster, the Chief of Staff
--   needs to know which employees exceeded limits and who approved the spending
--
-- Output: employee_id, employee_name, manager_id, manager_name, total_expensed_amount
-- Filtered: Only employees with total > 1000
-- Sorted: Highest spenders first (descending)
--
-- Business logic:
--   1. Calculate expense per line item: unit_price * quantity
--   2. Sum all expenses PER EMPLOYEE (GROUP BY employee_id)
--   3. Filter: Only show employees with sum > 1000 (HAVING clause)
--   4. Include manager info for accountability (LEFT JOIN to employee table)
--   5. If no manager, show "No Manager" (for top-level staff)
--   6. Sort by total descending (biggest overspenders first)
--
-- SQL techniques:
--   - CONCAT() to format "FirstName LastName" from two columns
--   - COALESCE() to handle NULL manager_name (default to "No Manager")
--   - LEFT JOIN on both expense and manager to handle missing data gracefully
--   - GROUP BY all non-aggregated columns to avoid ambiguity
--   - HAVING (not WHERE) to filter post-aggregation
--   - CAST to DECIMAL(10,2) to avoid floating-point rounding errors on currency
--
-- Edge cases handled:
--   - Employee with NO manager (manager_id IS NULL): Shows "No Manager"
--   - Employee with NO expenses: Not shown (no expense rows to JOIN)
--   - Employee with expenses totaling EXACTLY 1000: Not shown (threshold is > 1000, not >=)
--   - Manager deleted but still referenced: Handled by LEFT JOIN (shows "No Manager")
--   - NULL unit_price or quantity: SUM() ignores NULLs, so totals remain accurate
--
-- Performance notes:
--   - Indexes on expense(employee_id) and employee(employee_id, manager_id) would speed joins
--   - LEFT JOINs are more expensive than INNER JOINs; use if missing data is possible
--   - GROUP BY cost scales O(n log n) in typical SQL engines; acceptable for <100k rows
--
-- Data lineage:
--   Source: memory.default.employee, memory.default.expense (created by earlier scripts)
--   Output: Result set (report for Chief of Staff)

SELECT 
  e.employee_id,
  CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
  e.manager_id,
  COALESCE(CONCAT(m.first_name, ' ', m.last_name), 'No Manager') AS manager_name,
  CAST(SUM(ex.unit_price * ex.quantity) AS DECIMAL(10, 2)) AS total_expensed_amount
FROM employee e
LEFT JOIN expense ex ON e.employee_id = ex.employee_id
LEFT JOIN employee m ON e.manager_id = m.employee_id
GROUP BY 
  e.employee_id, 
  e.first_name, 
  e.last_name, 
  e.manager_id, 
  m.first_name, 
  m.last_name
HAVING SUM(ex.unit_price * ex.quantity) > 1000
ORDER BY total_expensed_amount DESC;

-- Interpretation:
-- Rows show employees who spent >1000 with their manager
-- Use this to:
--   1. Identify accountability (who approved? manager_id)
--   2. Set corrective action (review process with this manager)
--   3. Prevent recurrence (policy training or pre-approval workflows)
--
-- Sample output:
-- | employee_id | employee_name | manager_id | manager_name | total_expensed_amount |
-- |      1      | Alice Smith   |     NULL   | No Manager   |       1250.00         |
-- |      2      | Bob Jones     |      1     | Alice Smith  |       1100.00         |
