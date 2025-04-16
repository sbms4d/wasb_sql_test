USE memory.default;

-- Creating the INVOICE table to store supplier invoice details.
CREATE TABLE INVOICE (
  supplier_id TINYINT,
  invoice_ammount DECIMAL(8,2),
  due_date DATE
)
COMMENT 'Invoice table loaded from finance/invoices_due files';

-- Creating the SUPPLIER table to store supplier details.
CREATE TABLE SUPPLIER (
  supplier_id TINYINT,
  name VARCHAR
)
COMMENT 'Supplier table derived from invoice file company names';

-- Inserting supplier data.
-- Suppliers sorted alphabetically:
-- 1: Catering Plus
-- 2: Dave''s Discos
-- 3: Entertainment tonight
-- 4: Ice Ice Baby
-- 5: Party Animals

INSERT INTO SUPPLIER VALUES
  (1, 'Catering Plus'),
  (2, 'Dave''s Discos'),
  (3, 'Entertainment tonight'),
  (4, 'Ice Ice Baby'),
  (5, 'Party Animals');

-- Inserting invoice data from invoice files:
-- awesome_animals.txt:
--   Company Name: Party Animals, Invoice Amount: 6000, Due Date: 3 months from now (assume 2025-07-31)
INSERT INTO INVOICE VALUES (5, 6000.00, DATE '2025-07-31');

-- brilliant_bottles.txt:
--   Company Name: Catering Plus, Invoice Amount: 2000, Due Date: 2 months from now (assume 2025-06-30)
INSERT INTO INVOICE VALUES (1, 2000.00, DATE '2025-06-30');

-- crazy_catering.txt:
--   Company Name: Catering Plus, Invoice Amount: 1500, Due Date: 3 months from now (assume 2025-07-31)
INSERT INTO INVOICE VALUES (1, 1500.00, DATE '2025-07-31');

-- disco_dj.txt:
--   Company Name: Dave's Discos, Invoice Amount: 500, Due Date: 1 month from now (assume 2025-05-31)
INSERT INTO INVOICE VALUES (2, 500.00, DATE '2025-05-31');

-- excellent_entertainment.txt:
--   Company Name: Entertainment tonight, Invoice Amount: 6000, Due Date: 3 months from now (assume 2025-07-31)
INSERT INTO INVOICE VALUES (3, 6000.00, DATE '2025-07-31');

-- fantastic_ice_sculptures.txt:
--   Company Name: Ice Ice Baby, Invoice Amount: 4000, Due Date: 6 months from now (assume 2025-10-31)
INSERT INTO INVOICE VALUES (4, 4000.00, DATE '2025-10-31');

-- Comment: Due dates set to the last day of the respective month based on "n months from now".
