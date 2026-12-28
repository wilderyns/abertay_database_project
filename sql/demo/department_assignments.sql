\echo Creating department assignments
-- Assign employees to departments in a round robin fashion
WITH staff AS (
    SELECT
        employee_id,
        start_date,
        end_date,
        ROW_NUMBER() OVER (PARTITION BY end_date IS NULL ORDER BY start_date,
            national_insurance) AS n
    FROM
        employees
),
depts AS (
    SELECT
        department_id,
        ROW_NUMBER() OVER (ORDER BY name,
            department_id) AS n
    FROM
        departments
),
placements AS (
    SELECT
        s.*,
        d.department_id,
        previous.department_id AS previous_id,
        CASE WHEN s.end_date IS NULL
            AND s.n <= 300
            AND s.start_date + 365 <= CURRENT_DATE THEN
            s.start_date + 365
        END AS transfer_date
    FROM
        staff s
        -- The part that makes this a round robin assignment; the magical modulo operator
        INNER JOIN depts d ON d.n = 1 + (s.n - 1) % 5
        INNER JOIN depts previous ON previous.n = 1 + s.n % 5)
INSERT INTO department_assignment (employee_id, department_id, start_date, end_date)
-- Previous department assignments.
SELECT
    employee_id,
    previous_id,
    start_date,
    transfer_date - 1
FROM
    placements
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

