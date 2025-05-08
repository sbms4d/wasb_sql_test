USE memory.default;

-- INVOICE table definition
CREATE TABLE INVOICE (
    supplier_id TINYINT,
    invoice_amount DECIMAL(8, 2),
    due_date DATE
);

-- SUPPLIER table definition
CREATE TABLE SUPPLIER (
    supplier_id TINYINT,
    name VARCHAR
);

-- Populate SUPPLIER table with 
INSERT INTO SUPPLIER 
    SELECT
        row_number() over(order by company_name) AS supplier_id
        , company_name AS supplier_name
    FROM (SELECT DISTINCT company_name FROM brz_invoices)
;

-- Populate INVOICE table with data from brz_invoices and new supplier_id from SUPPLIER
INSERT INTO INVOICE 
    SELECT
        sup.supplier_id AS supplier_id
        , inv_t.invoice_amount AS invoice_amount
        , last_day_of_month(date_add('month', inv_t.due_date_in_months, now())) AS due_date
    FROM brz_invoices AS inv_t
    INNER JOIN SUPPLIER AS sup 
        ON inv_t.company_name = sup.name
;