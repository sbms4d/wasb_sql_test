-- SUPPLIER and INVOICE tables (data from finance/invoice_due/*.txt)
USE memory.default;

DROP TABLE IF EXISTS supplier;
DROP TABLE IF EXISTS invoice;
DROP TABLE IF EXISTS raw_invoice;

CREATE TABLE supplier (
    supplier_id TINYINT,
    name        VARCHAR
);

CREATE TABLE invoice (
    supplier_id     TINYINT,
    invoice_amount  DECIMAL(8,2),
    due_date        DATE
);

-- Stage raw lines:  <supplier_name>,<amount>,<YYYY-MM>
CREATE TABLE raw_invoice AS
SELECT
    trim(split_part(line, ',', 1))                             AS supplier_name,
    CAST(split_part(line, ',', 2) AS DECIMAL(8,2))             AS invoice_amount,
    last_day_of_month(CAST(concat(split_part(line,',',3),'-01') AS DATE)) AS due_date
FROM (
    VALUES
        -- awesome_animals.txt
        ('Party Animals,6000.00,2025-03'),
        -- brilliant_bottles.txt
        ('Catering Plus,2000.00,2025-07'),
        -- crazy_catering.txt
        ('Catering Plus,1500.00,2025-08'),
        -- disco_dj.txt
        ('Dave''s Discos,500.00,2025-02'),
        -- excellent_entertainment.txt
        ('Entertainment tonight,6000.00,2025-06'),
        -- fantastic_ice_sculptures.txt
        ('Ice Ice Baby,4000.00,2025-09')
) AS t(line);

-- Supplier IDs (alphabetical order)
INSERT INTO supplier (supplier_id, name)
SELECT CAST(row_number() OVER (ORDER BY supplier_name) AS TINYINT), supplier_name
FROM (SELECT DISTINCT supplier_name FROM raw_invoice);

-- Load invoices with the generated supplier_id
INSERT INTO invoice (supplier_id, invoice_amount, due_date)
SELECT s.supplier_id, r.invoice_amount, r.due_date
FROM raw_invoice r
JOIN supplier s ON s.name = r.supplier_name;
