\echo Creating department assignments
-- Assign employees to departments in a round robin fashion with weighted probabilities.
WITH staff AS (
    SELECT
        employee_id,
        start_date,
        end_date,
        FLOOR(RANDOM() * 100)::INT AS lottery,
        ROW_NUMBER() OVER (PARTITION BY end_date IS NULL ORDER BY start_date,
            national_insurance) AS n
    FROM
        employees
),
placements AS (
    SELECT
        s.*,
        d.department_id,
        -- Generate a random transfer date for 300 employees.
        CASE WHEN s.end_date IS NULL
            AND s.n <= 300
            AND CURRENT_DATE - s.start_date >= 365 THEN
            s.start_date + 180 + FLOOR(RANDOM() * (CURRENT_DATE - s.start_date - 359))::INT
        END AS transfer_date
    FROM
        staff s
        -- Assign departments using weighted probabilities.
        INNER JOIN departments d ON d.name = CASE WHEN lottery < 30 THEN
            'Engineering'
        WHEN lottery < 42 THEN
            'Finance'
        WHEN lottery < 50 THEN
            'Human Resources'
        WHEN lottery < 80 THEN
            'Operations'
        ELSE
            'Sales'
        END)
INSERT INTO department_assignment (employee_id, department_id, start_date, end_date)
-- Previous department assignments.
SELECT
    employee_id,
    (
        SELECT
            d.department_id
        FROM
            departments d
        WHERE
            d.department_id <> p.department_id
        ORDER BY
            RANDOM()
        LIMIT 1),
start_date,
transfer_date - 1
FROM
    placements p
WHERE
    transfer_date IS NOT NULL
UNION ALL
-- Current or final department assignments.
SELECT
    employee_id,
    department_id,
    COALESCE(transfer_date, start_date),
    end_date
FROM
    placements;

