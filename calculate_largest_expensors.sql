USE memory.default;
-- We're preparing total expenses for employees
with expense_totals as (
    select
        employee_id,
        sum(unit_price * quantity) as total_expensed_amount
    from
        expense
    group by
        employee_id
    having 
        sum(unit_price * quantity) > 1000
),

-- lookup for employee name
employee_lookup as (
    select
        e.employee_id,
        e.first_name || ' ' || e.last_name as employee_name,
        e.manager_id,
        m.first_name || ' ' || m.last_name as manager_name
    from
        employee e
    left join employee m on e.manager_id = m.employee_id
)

-- Final query combining both
select
    et.employee_id,
    el.employee_name,
    el.manager_id,
    el.manager_name,
    et.total_expensed_amount
from
    expense_totals et
join
    employee_lookup el on et.employee_id = el.employee_id
order by
    et.total_expensed_amount desc