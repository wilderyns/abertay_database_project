-- For when you fall out with your dependant
DELETE FROM dependants
WHERE dependant_id = :dependant_id
    AND employee_id = :employee_id
RETURNING
    dependant_id;

