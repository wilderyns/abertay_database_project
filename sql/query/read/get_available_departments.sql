-- For when we want all the departmennts EXCEPT the an employee belongs to
SELECT
    d.department_id,
    d.name AS department_name
FROM
    departments d
WHERE
    NOT EXISTS (
        SELECT
            1
        FROM
            department_assignment da
        WHERE
            da.department_id = d.department_id
            AND da.employee_id = :employee_id
            AND da.end_date IS NULL)
ORDER BY
    d.name;

