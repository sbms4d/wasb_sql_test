USE memory.default;

-- manager_id must point to a real employee
SELECT 'manager_fk_valid' AS test, COUNT(*) = 0 AS pass
FROM   employee e
LEFT   JOIN employee m ON m.employee_id = e.manager_id
WHERE  e.manager_id IS NOT NULL
  AND  m.employee_id IS NULL

UNION ALL

-- employees cannot be their own manager
SELECT 'no_self_manager', COUNT(*) = 0
FROM   employee
WHERE  employee_id = manager_id;
