\echo Creating customers
WITH sales AS (
    -- Retrieve current sales employees.
    SELECT
        ARRAY_AGG(s.employee_id ORDER BY s.employee_id) AS staff
    FROM
        demo_staff s
        INNER JOIN departments d USING (department_id)
    WHERE
        d.name = 'Sales'
),
names AS (
    -- Retrieve a pool of first and last names.
    SELECT
        ARRAY_AGG(DISTINCT first_name) AS first_names,
        ARRAY_AGG(DISTINCT last_name) AS last_names
    FROM
        employees)
INSERT INTO customers (employee_id, first_name, last_name)
SELECT
    staff[1 + FLOOR(RANDOM() * CARDINALITY(staff))::INT],
    first_names[1 + FLOOR(RANDOM() * CARDINALITY(first_names))::INT],
    last_names[1 + FLOOR(RANDOM() * CARDINALITY(last_names))::INT]
FROM
    sales
    CROSS JOIN names
    CROSS JOIN GENERATE_SERIES(1, 250);

