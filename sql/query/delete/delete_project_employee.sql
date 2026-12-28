DELETE FROM project_assignment
WHERE project_id = :project_id
    AND employee_id = :employee_id
RETURNING
    employee_id;

