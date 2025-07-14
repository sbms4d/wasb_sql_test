-- create invoice and suplier table

-- --- SUPPLIER TABLE ---

-- Drop the SUPPLIER table if it already exists to ensure a clean creation.
DROP TABLE IF EXISTS memory.default.SUPPLIER;

-- Create the SUPPLIER table
CREATE TABLE memory.default.SUPPLIER (
    supplier_id TINYINT,
    name VARCHAR
);

-- Insert unique supplier names and assign supplier_ids alphabetically.
-- We use a CTE (Common Table Expression) to generate unique names,
-- order them, and assign a row number as the supplier_id.
INSERT INTO memory.default.SUPPLIER (supplier_id, name)
WITH UniqueSuppliers AS (
    SELECT DISTINCT "Company Name" AS supplier_name
    FROM (
        VALUES
            ROW('Party Animals', 'Zebra Lion Giraffe Hippo', 6000.00, '3 months from now'),
            ROW('Catering Plus', 'Champagne Whiskey Vodka Gin Rum Beer Wine', 2000.00, '2 months from now'),
            ROW('Catering Plus', 'Pizzas Burgers Hotdogs Cauliflour Wings Caviar', 1500.00, '3 months from now'),
            ROW('Daves Discos', 'Dave Dave Equipment', 500.00, '1 month from now'),
            ROW('Entertainment tonight', 'Portable Lazer tag go carts virtual darts virtual shooting puppies', 6000.00, '3 months from now'),
            ROW('Ice Ice Baby', 'Ice Luge Lifesize ice sculpture of Umberto', 4000.00, '6 months from now')
    ) AS RawInvoiceData ("Company Name", "Invoice Items", "Invoice Amount", "Due Date String")
),
RankedSuppliers AS (
    SELECT
        supplier_name,
        ROW_NUMBER() OVER (ORDER BY supplier_name ASC) AS id_rank
    FROM
        UniqueSuppliers
)
SELECT
    CAST(id_rank AS TINYINT) AS supplier_id, -- Cast to TINYINT
    supplier_name AS name
FROM
    RankedSuppliers;


-- --- INVOICE TABLE ---

-- Drop the INVOICE table if it already exists to ensure a clean creation.
DROP TABLE IF EXISTS memory.default.INVOICE;

-- Create the INVOICE table
CREATE TABLE memory.default.INVOICE (
    supplier_id TINYINT,
    invoice_amount DECIMAL(8, 2),
    due_date DATE
);

-- Insert data into the INVOICE table.
-- Supplier ID is retrieved by joining with the SUPPLIER table.
-- Due Date is calculated based on current date and the "months from now" string,
-- ensuring it's the last day of the month.
INSERT INTO memory.default.INVOICE (supplier_id, invoice_amount, due_date)
SELECT
    s.supplier_id,
    invoice_data."Invoice Amount",
    -- Calculate due_date:
    -- 1. Extract number of months from the "Due Date String" (e.g., '3')
    -- 2. Add these months to the CURRENT_DATE
    -- 3. Get the last day of that resulting month
    LAST_DAY_OF_MONTH(
        DATE_ADD(
            'month',
            CAST(REGEXP_EXTRACT(invoice_data."Due Date String", '(\d+)') AS BIGINT),
            CURRENT_DATE
        )
    ) AS due_date
FROM
    (VALUES
        -- Raw data from your input, including the "Due Date String"
        ROW('Party Animals', 'Zebra Lion Giraffe Hippo', 6000.00, '3 months from now'),
        ROW('Catering Plus', 'Champagne Whiskey Vodka Gin Rum Beer Wine', 2000.00, '2 months from now'),
        ROW('Catering Plus', 'Pizzas Burgers Hotdogs Cauliflour Wings Caviar', 1500.00, '3 months from now'),
        ROW('Daves Discos', 'Dave Dave Equipment', 500.00, '1 month from now'),
        ROW('Entertainment tonight', 'Portable Lazer tag go carts virtual darts virtual shooting puppies', 6000.00, '3 months from now'),
        ROW('Ice Ice Baby', 'Ice Luge Lifesize ice sculpture of Umberto', 4000.00, '6 months from now')
    ) AS invoice_data ("Company Name", "Invoice Items", "Invoice Amount", "Due Date String")
JOIN
    memory.default.SUPPLIER s
ON
    invoice_data."Company Name" = s.name;


-- --- TEST QUERIES (Uncomment to run) ---

-- Verify SUPPLIER table content
-- SELECT * FROM memory.default.SUPPLIER ORDER BY supplier_id;

-- Verify INVOICE table content
-- SELECT * FROM memory.default.INVOICE ORDER BY due_date ASC, supplier_id;

-- Show columns of SUPPLIER table
-- SHOW COLUMNS FROM memory.default.SUPPLIER;

-- Show columns of INVOICE table
-- SHOW COLUMNS FROM memory.default.INVOICE;
