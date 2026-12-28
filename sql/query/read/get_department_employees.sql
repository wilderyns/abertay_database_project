SELECT
    e.employee_id,
    e.employee_name,
    e.email,
    e.phone,
    da.start_date AS assigned_since
FROM
    department_assignment da
    INNER JOIN employees e ON da.employee_id = e.employee_id
WHERE
    da.department_id = :department_id
    AND da.end_date IS NULL
    AND e.start_date <= CURRENT_DATE
    AND (e.end_date IS NULL
        OR e.end_date >= CURRENT_DATE)
ORDER BY
    e.last_name,
    e.first_name;

