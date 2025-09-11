CREATE TABLE IF NOT EXISTS expense 
(
	employee_id TINYINT,
	unit_price DECIMAL(8, 2),
	quantity TINYINT
);

CREATE OR REPLACE VIEW recipes_cleaned AS
	WITH 
	receipts_from_last_night
	AS
	(
		SELECT * 
		FROM ( 
		  VALUES 
			   ('Employee: Alex Jacobson', 'Items: Drinks, lots of drinks', 'Unit Price: 6.50', 'Quantity: 14'), -- drinkies.txt
			   ('Employee: Alex Jacobson', 'Items: More Drinks', 'Unit Price: 11.00', 'Quantity: 20'), -- drinks.txt
			   ('Employee: Alex Jacobson', 'Items: So Many Drinks!', 'Unit Price: 22.00', 'Quantity: 18'), -- drinkss.txt
			   ('Employee: Alex Jacobson', 'Items: I bought everyone in the bar a drink!', 'Unit Price: 13.00', 'Quantity: 75'), -- duh_i_think_i_got_too_many.txt
			   ('Employee: Andrea Ghibaudi', 'Items: Flights from Mexico back to New York', 'Unit Price: 300', 'Quantity: 1'), -- i_got_lost_on_the_way_home_and_now_im_in_mexico.txt
			   ('Employee: Darren Poynton', 'Items: Ubers to get us all home', 'Unit Price: 40.00', 'Quantity: 9'), -- ubers.txt
			   ('Employee: Umberto Torrielli', 'Items: I had too much fun and needed something to eat', 'Unit Price: 17.50', 'Quantity: 4') -- we_stopped_for_a_kebabs.txt
		) AS t(employee, items, unit_price, quantity)

	),

	receipts_from_last_night_cleaned AS (
		SELECT 
			split(employee, ': ')[2] AS employee,
			CAST(split(unit_price, ': ')[2] AS DECIMAL(8,2)) AS unit_price,
			CAST(split(quantity, ': ')[2] AS TINYINT) AS quantity
		FROM receipts_from_last_night
	)
	SELECT e.employee_id, r.unit_price, r.quantity
	FROM receipts_from_last_night_cleaned AS r
	LEFT JOIN employee AS e
		ON r.employee = e.first_name || ' ' || e.last_name;

INSERT INTO expense (employee_id, unit_price, quantity)
SELECT employee_id, unit_price, quantity 
FROM recipes_cleaned;
