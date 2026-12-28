SELECT
    *
FROM
    dependants
WHERE
    employee_id = :employee_id
ORDER BY
    dob,
    first_name;

