SELECT
    *,
    xmin::TEXT AS version
FROM
    projects
WHERE
    project_id = :project_id;

