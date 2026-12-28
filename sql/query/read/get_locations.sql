SELECT
    l.location_id,
    l.name AS location_name,
    d.name AS department_name
FROM
    locations l
    INNER JOIN departments d ON l.department_id = d.department_id
ORDER BY
    d.name,
    l.name;

