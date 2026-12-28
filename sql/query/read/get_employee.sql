-- We call this when in the edit employee view so we want everything
SELECT
    *,
    xmin::TEXT AS version,
    get_employee_hours (employee_id) AS weekly_hours
FROM
    employees
WHERE
    employee_id = :employee_id;

