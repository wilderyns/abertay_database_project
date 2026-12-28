-- Get all the department details
SELECT
    d.department_id,
    d.name,
    d.xmin::text AS version,
    dm.employee_id AS manager_id,
    m.employee_name AS manager_name,
    dm.start_date AS manager_start_date
FROM
    departments d
    LEFT JOIN department_manager dm ON d.department_id = dm.department_id
    AND dm.end_date IS NULL
    LEFT JOIN employees m ON dm.employee_id = m.employee_id
WHERE
    d.department_id = :department_id;
