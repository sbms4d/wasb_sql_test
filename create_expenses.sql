-- Create EXPENSE table for SExI system
CREATE TABLE IF NOT EXISTS memory.default.EXPENSE (
    employee_id TINYINT,
    unit_price DECIMAL(8, 2),
    quantity TINYINT
);

-- Insert expense data from finance/receipts_from_last_night directory

-- drinkies.txt - Alex Jacobson
INSERT INTO memory.default.EXPENSE (employee_id, unit_price, quantity) VALUES (3, 6.50, 14);

-- drinks.txt - Alex Jacobson
INSERT INTO memory.default.EXPENSE (employee_id, unit_price, quantity) VALUES (3, 11.00, 20);

-- drinkss.txt - Alex Jacobson
INSERT INTO memory.default.EXPENSE (employee_id, unit_price, quantity) VALUES (3, 22.00, 18);

-- duh_i_think_i_got_too_many.txt - Alex Jacobson
INSERT INTO memory.default.EXPENSE (employee_id, unit_price, quantity) VALUES (3, 13.00, 75);

-- i_got_lost_on_the_way_home_and_now_im_in_mexico.txt - Andrea Ghibaudi
INSERT INTO memory.default.EXPENSE (employee_id, unit_price, quantity) VALUES (9, 300.00, 1);

-- ubers.txt - Darren Poynton
INSERT INTO memory.default.EXPENSE (employee_id, unit_price, quantity) VALUES (4, 40.00, 9);

-- we_stopped_for_a_kebabs.txt - Umberto Torrielli
INSERT INTO memory.default.EXPENSE (employee_id, unit_price, quantity) VALUES (2, 17.50, 4);
