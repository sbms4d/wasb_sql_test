USE memory.default;

-- Raw staging table for incoming invoice data, corrected typo invoice_ammount
CREATE TABLE IF NOT EXISTS invoice_raw (
supplier_name VARCHAR,
invoice_amount DECIMAL(8,2),
due_date DATE);

INSERT INTO invoice_raw (supplier_name, invoice_amount, due_date) VALUES
('Party Animals', 6000, last_day_of_month(date_add('month', 3, DATE '2026-02-02'))),
('Catering Plus', 2000, last_day_of_month(date_add('month', 2, DATE '2026-02-02'))),
('Catering Plus', 1500, last_day_of_month(date_add('month', 3, DATE '2026-02-02'))),
('Daves Discos', 500, last_day_of_month(date_add('month', 1, DATE '2026-02-02'))),
('Entertainment tonight', 6000, last_day_of_month(date_add('month', 3, DATE '2026-02-02'))),
('Ice Ice Baby', 4000, last_day_of_month(date_add('month', 6, DATE '2026-02-02')));


-- One row per supplier, with deterministic IDs assigned alphabetically by supplier name.
CREATE TABLE IF NOT EXISTS supplier as (
SELECT 
   CAST(ROW_NUMBER() OVER (ORDER BY supplier_name)as TINYINT) as supplier_id,
   supplier_name as name
FROM invoice_raw
GROUP BY supplier_name);

-- Final invoice table with corrected typo invoice_ammount
CREATE TABLE IF NOT EXISTS invoice as(
SELECT s.supplier_id,
       i.invoice_amount,
       i.due_date
  FROM invoice_raw i
  JOIN supplier s
    ON i.supplier_name = s.name);