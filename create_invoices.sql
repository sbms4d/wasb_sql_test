USE memory.default;

-- Rebuild the supplier and invoice fixture exactly from the supplied invoice
-- files. INVOICE is dropped first so this remains safe if relationships are
-- enforced when the scripts are later moved from the Memory connector.
DROP TABLE IF EXISTS invoice;
DROP TABLE IF EXISTS supplier;

CREATE TABLE supplier (
    supplier_id TINYINT,
    name VARCHAR
);

CREATE TABLE invoice (
    supplier_id TINYINT,
    invoice_ammount DECIMAL(8, 2),
    due_date DATE
);

-- Supplier IDs are assigned only after names have been deduplicated. Applying
-- ROW_NUMBER before DISTINCT would incorrectly create two Catering Plus IDs.
INSERT INTO supplier (supplier_id, name)
WITH invoice_supplier_names (supplier_name) AS (
    VALUES
        ('Party Animals'),
        ('Catering Plus'),
        ('Catering Plus'),
        ('Dave''s Discos'),
        ('Entertainment tonight'),
        ('Ice Ice Baby')
),
distinct_supplier_names AS (
    SELECT DISTINCT supplier_name
    FROM invoice_supplier_names
)
SELECT
    CAST(ROW_NUMBER() OVER (ORDER BY supplier_name) AS TINYINT),
    supplier_name
FROM distinct_supplier_names;

-- invoice_ammount intentionally preserves the required schema spelling.
-- Invoice item descriptions are intentionally omitted because neither required
-- table has a column for them. Due dates remain runtime-relative: "N months
-- from now" is the final day of month N in Trino's current session calendar.
INSERT INTO invoice (supplier_id, invoice_ammount, due_date)
WITH invoice_source (supplier_name, invoice_ammount, months_until_due) AS (
    VALUES
        ('Party Animals', DECIMAL '6000.00', CAST(3 AS BIGINT)),
        ('Catering Plus', DECIMAL '2000.00', CAST(2 AS BIGINT)),
        ('Catering Plus', DECIMAL '1500.00', CAST(3 AS BIGINT)),
        ('Dave''s Discos', DECIMAL '500.00', CAST(1 AS BIGINT)),
        ('Entertainment tonight', DECIMAL '6000.00', CAST(3 AS BIGINT)),
        ('Ice Ice Baby', DECIMAL '4000.00', CAST(6 AS BIGINT))
)
SELECT
    supplier.supplier_id,
    invoice_source.invoice_ammount,
    last_day_of_month(
        date_add(
            'month',
            invoice_source.months_until_due,
            date_trunc('month', current_date)
        )
    )
FROM invoice_source
JOIN supplier
    ON supplier.name = invoice_source.supplier_name;
