USE memory.default;

create table if not exists supplier (
    supplier_id tinyint,
    name varchar
);


create table if not exists invoice (
    supplier_id tinyint,
    invoice_ammount decimal(8, 2),
    due_date date
);

create table if not exists invoice_raw (
    company_name varchar,
    invoice_amount decimal(8, 2),
    due_date varchar
);

--Load the raw data
insert into invoice_raw (company_name, invoice_amount, due_date) values
('party animals', 6000, '3 months from now'),
('catering plus', 2000, '2 months from now'),
('catering plus', 1500, '3 months from now'),
('dave''s discos', 500, '1 month from now'),
('entertainment tonight', 6000, '3 months from now'),
('ice ice baby', 4000, '6 months from now');

--Translate company names to id's alphabetically and getting due date (based on the current date)
INSERT INTO invoice
SELECT
    dense_rank() over (order by company_name asc) as num,
    invoice_amount,
    date_add('month', cast(split(due_date, ' ')[1] as integer), last_day_of_month(current_date)) as due_date
FROM
    invoice_raw

