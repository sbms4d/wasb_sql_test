-- When interacting with trino, USE the memory.default catalogue.schema.
USE memory.default;


-- load to table using INSERT 
CREATE TABLE IF NOT EXISTS employee 
AS
SELECT * 
FROM (
  VALUES
   (1, 'Ian', 'James', 'CEO', 4),
   (2, 'Umberto', 'Torrielli', 'CSO', 1),
   (3,	'Alex',	'Jacobson', 'MD EMEA', 2),
   (4,	'Darren', 'Poynton', 'CFO', 2),
   (5,	'Tim',	'Beard', 'MD APAC', 2),
   (6,	'Gemma', 'Dodd', 'COS', 1),
   (7,	'Lisa',	'Platten', 'CHR', 6),
   (8,	'Stefano', 'Camisaca', 'GM Activation', 2),
   (9,	'Andrea', 'Ghibaudi', 'MD NAM', 2) 
) as t(employee_id, first_name, last_name, job_title, manager_id);

--2. Set the mxployee_id and manager_id columns to the TINYINT data type.
ALTER TABLE  IF EXISTS  exployee  ALTER COLUMN exployee_id SET DATA TYPE TINYINT;
ALTER TABLE  IF EXISTS  exployee  ALTER COLUMN manager_id SET DATA TYPE TINYINT;