\echo Creating employee dependants
WITH staff AS (
    -- Select up to 400 eligible employees to get dependants.
    SELECT
        employee_id,
        dob,
        ROW_NUMBER() OVER (ORDER BY national_insurance)::INT AS n
    FROM
        employees
    WHERE
        end_date IS NULL
        AND dob <= CURRENT_DATE - INTERVAL '25 years'
    ORDER BY
        national_insurance
    LIMIT 400
),
families AS (
    -- Determine the number of dependants and potential children's ages.
    SELECT
        *,
        CASE WHEN n <= 50 THEN
            3
        WHEN n <= 150 THEN
            2
        ELSE
            1
        END AS size,
        FLOOR(RANDOM() * LEAST (13 * 365, CURRENT_DATE - (dob + INTERVAL '18 years')::DATE - 1460))::INT AS base_age
    FROM
        staff
),
names AS (
    -- Reuse existing first names.
    SELECT
        ARRAY_AGG(DISTINCT first_name ORDER BY first_name) AS pool
    FROM
        employees)
INSERT INTO dependants (employee_id, first_name, dob, relationship)
SELECT
    f.employee_id,
    pool[1 + (f.n + i * 17) % CARDINALITY(pool)],
    CASE WHEN i = 1
        AND f.n % 2 = 0 THEN
        f.dob + (FLOOR(RANDOM() * 3651)::INT - 1825)
    ELSE
        CURRENT_DATE - (base_age + (i - 1) * 730)
    END,
    CASE WHEN i = 1
        AND f.n % 2 = 0 THEN
        'Spouse'
    ELSE
        'Child'
    END
FROM
    families f
    CROSS JOIN names
    CROSS JOIN GENERATE_SERIES(1, f.size) AS series (i);

