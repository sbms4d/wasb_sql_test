USE memory.default;

WITH RECURSIVE manager_walk (
    root_employee_id,
    next_employee_id,
    path,
    cycle_start_employee_id,
    depth
) AS (
    SELECT
        employee_id,
        manager_id,
        ARRAY[employee_id],
        CAST(NULL AS TINYINT),
        1
    FROM employee

    UNION ALL

    SELECT
        mw.root_employee_id,
        e.manager_id,
        concat(mw.path, ARRAY[mw.next_employee_id]),
        CASE
            WHEN contains(mw.path, mw.next_employee_id)
                THEN mw.next_employee_id
            ELSE CAST(NULL AS TINYINT)
        END,
        mw.depth + 1
    FROM manager_walk mw
    JOIN employee e
        ON mw.next_employee_id = e.employee_id
    WHERE mw.cycle_start_employee_id IS NULL
      AND mw.next_employee_id IS NOT NULL
      AND mw.depth < 10
),

cycle_rows (
    cycle_path
) AS (
    SELECT
        slice(
            path,
            array_position(path, cycle_start_employee_id),
            cardinality(path) - array_position(path, cycle_start_employee_id) + 1
        )
    FROM manager_walk
    WHERE cycle_start_employee_id IS NOT NULL
),

cycle_members (
    employee_id
) AS (
    SELECT DISTINCT
        member_id
    FROM cycle_rows
    CROSS JOIN UNNEST(
        slice(cycle_path, 1, cardinality(cycle_path) - 1)
    ) AS t(member_id)
)

SELECT
    employee_id
FROM cycle_members
ORDER BY employee_id;