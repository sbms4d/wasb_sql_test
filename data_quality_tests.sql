-- =====================================================================
-- DATA QUALITY & INTEGRITY ASSURANCE SUITE (CDP INGESTION GATE)
-- Author: Marcin Siwy
-- Purpose: Validate data constraints, detect anomalies, and prevent corrupt data ingestion.
-- =====================================================================

USE memory.default;

-- TEST 1: Referential Integrity Check (Orphaned Expenses)
-- Verifies if there are any expenses logged for employees who do not exist in the HR registry.
SELECT COUNT(*) AS orphaned_expenses_count
FROM expense e
LEFT JOIN employee ev ON e.employee_id = ev.employee_id
WHERE ev.employee_id IS NULL;

-- TEST 2: Negative/Zero Value Financial Anomaly Detection
-- Ensures no invoice or expense possesses zero or negative balances before pipeline processing.
SELECT 'invoice_amount_anomaly' AS check_type, COUNT(*) AS anomaly_count 
FROM invoice WHERE invoice_amount <= 0
UNION ALL
SELECT 'expense_unit_price_anomaly', COUNT(*) 
FROM expense WHERE unit_price <= 0;

-- TEST 3: Primary Key Uniqueness & Duplication Check
-- Validates that core entity keys (supplier_id) remain completely unique after dynamic indexing.
SELECT supplier_id, COUNT(*) as duplicate_records
FROM supplier
GROUP BY supplier_id
HAVING COUNT(*) > 1;