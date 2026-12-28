-- Selects all the employee details we want to show in the employee list from the employee view
SELECT
    employee_id,
    employee_name,
    department,
    supervisor,
    email,
    phone,
    town,
    start_date,
    end_date,
    weekly_hours,
    -- Window functions, hell yeah! We want the total count so pagination works but don't want *just* the count, so OVER() lets us annotate the result of the aggregate function as opposed to replacing it
    COUNT(*) OVER () AS total_count
FROM
    vw_employees
WHERE
    -- Search using STRPOS with the passed search parameter lowercasing and joining the term
    STRPOS(LOWER(CONCAT_WS(' ', employee_name, department, supervisor, email, phone, town)), LOWER(CAST(:search AS TEXT))) > 0
ORDER BY
    last_name,
    first_name,
    employee_id
LIMIT CAST(:limit AS INTEGER)
OFFSET CAST(:offset AS BIGINT);

