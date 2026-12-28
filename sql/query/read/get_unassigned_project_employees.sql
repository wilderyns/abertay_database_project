-- Get all employees not assigned to any project (for easier selection when adding employees to a project)
SELECT
    e.employee_id,
    e.employee_name,
    e.email
FROM
    employees e
WHERE
    e.start_date <= CURRENT_DATE
    AND (e.end_date IS NULL
        OR e.end_date >= CURRENT_DATE)
    AND NOT EXISTS (
        SELECT
            1
        FROM
            project_assignment pa
        WHERE
            pa.project_id = :project_id
            AND pa.employee_id = e.employee_id)
ORDER BY
    e.last_name,
    e.first_name;

