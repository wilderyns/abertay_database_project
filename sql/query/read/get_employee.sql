-- We call this when in the edit employee view so we want everything
SELECT
    *,
    xmin::TEXT AS version
FROM
    employees
WHERE
    employee_id = :employee_id;

