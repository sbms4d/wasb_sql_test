-- Create brz_invoices table
    USE memory.default;
DROP TABLE IF EXISTS brz_invoices;
CREATE TABLE brz_invoices (
    company_name VARCHAR(100),
    invoice_amount DECIMAL(8, 2),
    due_date_in_months INT
);

-- Insert data from invoices_due/*.txt files
INSERT INTO brz_invoices (company_name, invoice_amount, due_date_in_months) VALUES ('Party Animals', 6000.0, 3);
INSERT INTO brz_invoices (company_name, invoice_amount, due_date_in_months) VALUES ('Catering Plus', 2000.0, 2);
INSERT INTO brz_invoices (company_name, invoice_amount, due_date_in_months) VALUES ('Catering Plus', 1500.0, 3);
INSERT INTO brz_invoices (company_name, invoice_amount, due_date_in_months) VALUES ('Dave"s Discos', 500.0, 0);
INSERT INTO brz_invoices (company_name, invoice_amount, due_date_in_months) VALUES ('Entertainment tonight', 6000.0, 3);
INSERT INTO brz_invoices (company_name, invoice_amount, due_date_in_months) VALUES ('Ice Ice Baby', 4000.0, 6);