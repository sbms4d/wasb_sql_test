USE memory.default;

-- Creating EXPENSE table to store last night's receipts.
CREATE TABLE EXPENSE (
  employee_id TINYINT,
  unit_price DECIMAL(8,2),
  quantity TINYINT
)
COMMENT 'Expense table loaded from finance/receipts_from_last_night files';

-- Inserting receipt data from finance/receipts_from_last_night

-- From drinkies.txt:
-- Employee: Alex Jacobson (employee_id: 3), Unit Price: 6.50, Quantity: 14
INSERT INTO EXPENSE VALUES (3, 6.50, 14);

-- From drinks.txt:
-- Employee: Alex Jacobson (employee_id: 3), Unit Price: 11.00, Quantity: 20
INSERT INTO EXPENSE VALUES (3, 11.00, 20);

-- From drinkss.txt:
-- Employee: Alex Jacobson (employee_id: 3), record incomplete (no unit price/quantity provided).
-- We set unit_price and quantity to 0 to indicate missing data.
INSERT INTO EXPENSE VALUES (3, 0.00, 0);

-- From duh_i_think_i_got_too_many.txt:
-- Employee: Alex Jacobson (employee_id: 3), Unit Price: 13.00, Quantity: 75
INSERT INTO EXPENSE VALUES (3, 13.00, 75);

-- From i_got_lost_on_the_way_home_and_now_im_in_mexico.txt:
-- Employee: Andrea Ghibaudi (employee_id: 9), Unit Price: 300, Quantity: 1
INSERT INTO EXPENSE VALUES (9, 300.00, 1);

-- From ubers.txt:
-- Employee: Darren Poynton (employee_id: 4), Unit Price: 40.00, Quantity: 9
INSERT INTO EXPENSE VALUES (4, 40.00, 9);

-- From we_stopped_for_a_kebabs.txt:
-- Employee: Umberto Torrielli (employee_id: 2), Unit Price: 17.50, Quantity: 4
INSERT INTO EXPENSE VALUES (2, 17.50, 4);

-- Comment: Using direct inserts to simulate the imported receipts from text files.
