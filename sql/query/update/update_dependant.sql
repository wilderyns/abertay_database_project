UPDATE dependants
SET
    first_name = :first_name,
    dob = :dob,
    relationship = :relationship
WHERE
    dependant_id = :dependant_id
    AND employee_id = :employee_id
RETURNING
    dependant_id;
