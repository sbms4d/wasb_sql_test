-- ==================================
-- QUERY TESTING: largest_expensors
-- ==================================

USE memory.default;

-- Unexpected values
SELECT COUNT(*) AS unexpected_values
FROM largest_expensors
WHERE total_expensed_amount < 1000;  

-- Result count validation
SELECT 
    (SELECT COUNT(*) FROM largest_expensors) AS view_count,
    (SELECT COUNT(DISTINCT emp.employee_id)
     FROM EMPLOYEE AS emp
     INNER JOIN EXPENSE AS exp ON emp.employee_id = exp.employee_id
     GROUP BY emp.employee_id
     HAVING SUM(exp.unit_price * exp.quantity) > 1000) AS direct_count,
    CASE WHEN 
        (SELECT COUNT(*) FROM largest_expensors) = 
        (SELECT COUNT(DISTINCT emp.employee_id) 
         FROM EMPLOYEE AS emp
         INNER JOIN EXPENSE AS exp ON emp.employee_id = exp.employee_id
         GROUP BY emp.employee_id
         HAVING SUM(exp.unit_price * exp.quantity) > 1000)
    THEN 'PASS' ELSE 'FAIL' END AS test_result;