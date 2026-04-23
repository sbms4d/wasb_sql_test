USE memory.default;

DROP TABLE IF EXISTS invoice;
DROP TABLE IF EXISTS supplier;
DROP TABLE IF EXISTS invoices_raw;

-- Raw invoice data exactly as in finance/invoices_due, no modifications
CREATE TABLE invoices_raw (
  company_name   VARCHAR,
  invoice_amount DECIMAL(8, 2),
  months_due     TINYINT
);

INSERT INTO invoices_raw VALUES
  ('Catering Plus',         DECIMAL '2000.00', 2),
  ('Catering Plus',         DECIMAL '1500.00', 3),
  ('Dave''s Discos',        DECIMAL '500.00',  1),
  ('Entertainment Tonight', DECIMAL '6000.00', 3),
  ('Ice Ice Baby',          DECIMAL '4000.00', 6),
  ('Party Animals',         DECIMAL '6000.00', 3);

-- Create supplier table
-- Deduplicate first, then apply RANK() for supplier_id
CREATE TABLE supplier (
  supplier_id TINYINT,
  name        VARCHAR
);

INSERT INTO supplier
SELECT
  CAST(RANK() OVER (ORDER BY company_name asc) AS TINYINT) AS supplier_id,
  company_name AS name
FROM (SELECT DISTINCT company_name FROM invoices_raw);

-- Create invoice table
-- invoice_ammount is intentional typo from README spec
CREATE TABLE invoice (
  supplier_id     TINYINT,
  invoice_ammount DECIMAL(8, 2),
  due_date        DATE
);

INSERT INTO invoice
SELECT
  s.supplier_id,
  r.invoice_amount,
  date_trunc('month', current_date + r.months_due * interval '1' month)
    + interval '1' month - interval '1' day AS due_date
FROM invoices_raw r
INNER JOIN supplier s ON s.name = r.company_name;