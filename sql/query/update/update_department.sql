UPDATE
    departments
SET
    name = :name
WHERE
    department_id = :department_id
    AND xmin::TEXT = :version
RETURNING
    department_id,
    name;

