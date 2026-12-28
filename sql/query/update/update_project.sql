UPDATE
    projects
SET
    name = :name,
    department_id = :department_id,
    location_id = :location_id
WHERE
    project_id = :project_id
    AND xmin::TEXT = :version
RETURNING
    project_id;

