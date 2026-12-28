SELECT
    e.employee_id,
    e.employee_name AS manager,
    dm.start_date,
    dm.end_date,
    CASE WHEN dm.end_date IS NULL THEN
        'Current'
    ELSE
        'Previous'
    END AS status
FROM
    department_manager dm
    INNER JOIN employees e ON dm.employee_id = e.employee_id
WHERE
    dm.department_id = :department_id
ORDER BY
    dm.start_date DESC;

