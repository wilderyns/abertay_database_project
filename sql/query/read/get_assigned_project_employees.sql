-- Get all employees assigned to a given (project_id) project
SELECT
    e.employee_id,
    e.employee_name,
    e.email,
    COALESCE(d.name, 'Unassigned') AS department,
    pa.hours_per_week
FROM
    project_assignment pa
    INNER JOIN employees e ON e.employee_id = pa.employee_id
    LEFT JOIN department_assignment da ON da.employee_id = e.employee_id
        AND da.end_date IS NULL
    LEFT JOIN departments d ON d.department_id = da.department_id
WHERE
    pa.project_id = :project_id
ORDER BY
    e.last_name,
    e.first_name;

