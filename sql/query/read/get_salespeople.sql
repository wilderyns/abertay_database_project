SELECT
    e.employee_id,
    e.employee_name,
    e.email
FROM
    employees e
    INNER JOIN department_assignment da ON e.employee_id = da.employee_id
    INNER JOIN departments d ON da.department_id = d.department_id
WHERE
    LOWER(BTRIM(d.name)) = 'sales'
    AND da.start_date <= CURRENT_DATE
    AND da.end_date IS NULL
    AND e.start_date <= CURRENT_DATE
    AND (e.end_date IS NULL
        OR e.end_date >= CURRENT_DATE)
ORDER BY
    e.last_name,
    e.first_name;

