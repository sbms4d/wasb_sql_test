
CREATE TABLE IF NOT EXISTS invoice
(
	supplier_id TINYINT,
	invoice_amount DECIMAL(8, 2),
	due_date DATE
);

CREATE TABLE IF NOT EXISTS supplier
(
	supplier_id TINYINT,
	supplier_name VARCHAR
);


CREATE OR REPLACE VIEW invoices_cleaned 
AS 
	WITH  
	invoices_due
	AS 
	(SELECT * 
		FROM ( 
		  VALUES 
			('Invoice', '-------','Company Name: Party Animals', 'Invoice Items: Zebra, Lion, Giraffe, Hippo', 'Invoice Amount: 6000', 'Due Date: 3 months from now'), -- awesome_animals.txt
			('Invoice', '-------', 'Company Name: Catering Plus',  'Invoice Items: Champagne, Whiskey, Vodka, Gin, Rum, Beer, Wine.','Invoice Amount: 2000','Due Date: 2 months from now'), -- brilliant_bottles.txt
			('Invoice', '-------', 'Company Name: Catering Plus', 'Invoice Items: Pizzas, Burgers, Hotdogs, Cauliflour Wings, Caviar', 'Invoice Amount: 1500','Due Date: 3 months from now'), -- crazy_catering.txt
			('Invoice', '-------', 'Company Name: Dave''s Discos', 'Invoice Items: Dave, Dave Equipment', 'Invoice Amount: 500', 'Due Date: 1 month from now'), -- disco_dj.txt
			('Invoice', '-------', 'Company Name: Entertainment tonight', 'Invoice Items: Portable Lazer tag, go carts, virtual darts, virtual shooting, puppies.', 'Invoice Amount: 6000',  'Due Date: 3 months from now'), -- excellent_entertainment.txt
			('Invoice', '-------', 'Company Name: Ice Ice Baby', 'Invoice Items: Ice Luge, Lifesize ice sculpture of Umberto',  'Invoice Amount: 4000',  'Due Date: 6 months from now')
		) as t(header_part_1, header_part_2, company_name, invoice_items,invoice_amount_raw,  due_date_raw )
	),
	invoices_due_cleaned AS 
	(
	   SELECT SPLIT(company_name, ': ')[2] AS supplier_name, 
			  CAST(SPLIT(invoice_amount_raw, ': ')[2] AS DECIMAL(8, 2))  AS invoice_amount,  
			  current_date + CAST(regexp_extract(due_date_raw,  '([0-9]+)', 1) AS INTEGER) * INTERVAL '1' MONTH  AS  due_date_raw
	   FROM invoices_due
	),

	suppliers_raw AS 
	(
		SELECT DISTINCT supplier_name 
		FROM invoices_due_cleaned
	),

	suppliers AS
	(
		SELECT ROW_NUMBER() OVER (ORDER BY supplier_name ASC) AS supplier_id,  supplier_name
		FROM suppliers_raw
	)

	SELECT s.supplier_id,
	       s.supplier_name,
		   invoice_amount,
		   date_trunc('month' ,due_date_raw) + interval '1' MONTH - INTERVAL '1' DAY AS due_date
	FROM invoices_due_cleaned AS i
	LEFT JOIN suppliers AS s 
	ON s.supplier_name = i.supplier_name;

TRUNCATE TABLE invoice; 
INSERT INTO invoice
SELECT supplier_id, invoice_amount, due_date
FROM invoices_cleaned;

TRUNCATE TABLE supplier;
INSERT INTO supplier
SELECT DISTINCT supplier_id, supplier_name
FROM invoices_cleaned;