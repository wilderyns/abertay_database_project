SELECT
    l.location_id,
    l.name,
    COUNT(p.project_id) AS project_count
FROM
    locations l
    LEFT JOIN projects p ON p.location_id = l.location_id
WHERE
    l.department_id = :department_id
GROUP BY
    l.location_id,
    l.name
ORDER BY
    l.name;

