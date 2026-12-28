SELECT
    d.name AS department,
    da.start_date,
    da.end_date,
    CASE WHEN da.end_date IS NULL THEN
        'Current'
    ELSE
        'Previous'
    END AS status
FROM
    department_assignment da
    INNER JOIN departments d ON da.department_id = d.department_id
WHERE
    da.employee_id = :employee_id
ORDER BY
    da.start_date DESC;

