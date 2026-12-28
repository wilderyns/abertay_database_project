SELECT
    employee_id,
    employee_name,
    email
FROM
    employees
WHERE
    employee_id IS DISTINCT FROM CAST(:employee_id AS UUID)
    AND end_date IS NULL
ORDER BY
    employee_name;

