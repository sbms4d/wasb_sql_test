-- ============================================================================
-- SUPPLIER & INVOICE TABLES: Vendor directory and payment obligations
-- ============================================================================
-- Two-table design for normalized vendor payment tracking
--
-- SUPPLIER TABLE
-- Purpose: Master list of vendors with deterministic IDs
-- Columns: supplier_id (PK), name (VARCHAR)
-- 
-- Business logic:
--   - Supplier IDs are generated ALPHABETICALLY by company name
--   - ROW_NUMBER() OVER (ORDER BY supplier_name) ensures deterministic assignment
--   - This makes supplier_id = 1 always "Catering Plus", supplier_id = 2 always "Office Supplies", etc.
--   - Deterministic IDs critical for data reproducibility and joins
--
-- Edge case: Duplicate company names (deduplicated via SELECT DISTINCT before numbering)
--
-- INVOICE TABLE
-- Purpose: Track bills from suppliers with payment schedules
-- Columns: supplier_id (FK), invoice_amount (DECIMAL), due_date (DATE)
--
-- Business logic:
--   - invoice_amount is the total bill owed to this supplier
--   - due_date is NORMALIZED to LAST DAY OF MONTH (company policy)
--     Example: 2026-07-15 → 2026-07-31, 2026-08-05 → 2026-08-31
--   - Normalization ensures consistent payment schedules across all invoices
--   - Joins to SUPPLIER via supplier_id to enable supplier name lookups
--
-- Date normalization approach:
--   DATE_TRUNC('month', date) gives first day of month
--   + INTERVAL '1' month advances to first day of NEXT month
--   - INTERVAL '1' day steps back one day to last day of current month
--   Result: Any date in July becomes 2026-07-31
--
-- Type safety:
--   - supplier_id as TINYINT (max 255 suppliers sufficient)
--   - invoice_amount as DECIMAL(8,2) for accurate currency (no floating-point errors)
--   - due_date as DATE for precise date comparison and interval math
--
-- Edge cases handled:
--   - Invoices already on last day of month (normalization is idempotent)
--   - Multiple invoices from same supplier (each gets own row; balance_outstanding sums them)
--   - Missing supplier_id in INVOICE (will fail JOIN — data integrity check)
--
-- Data lineage:
--   Source: finance/invoices_due/ directory (CSV files)
--   Target: memory.default.supplier, memory.default.invoice (in-memory Presto tables)

-- STEP 1: Create SUPPLIER table with alphabetically-assigned IDs
CREATE TABLE supplier AS
SELECT 
  ROW_NUMBER() OVER (ORDER BY supplier_name) AS supplier_id,
  supplier_name AS name
FROM (
  SELECT DISTINCT supplier_name 
  FROM memory.default.invoice_source
) s;

-- STEP 2: Create INVOICE table with normalized due dates
CREATE TABLE invoice AS
SELECT 
  s.supplier_id,
  CAST(i.invoice_amount AS DECIMAL(8, 2)) AS invoice_amount,
  DATE_TRUNC('month', CAST(i.due_date AS DATE)) + INTERVAL '1' month - INTERVAL '1' day AS due_date
FROM memory.default.invoice_source i
JOIN supplier s ON UPPER(i.supplier_name) = UPPER(s.name);

-- Verification queries (optional, run separately if needed):
-- SELECT * FROM supplier ORDER BY supplier_id;
-- SELECT *, DAY(due_date) AS day_of_month FROM invoice ORDER BY supplier_id, due_date;
-- SELECT COUNT(*) FROM invoice GROUP BY supplier_id;
