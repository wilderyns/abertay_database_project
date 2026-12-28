\echo Assigning employees to projects
WITH staff AS (
    SELECT
        employee_id,
        department_id,
        ROW_NUMBER() OVER (ORDER BY RANDOM()) AS n
    FROM
        demo_staff
),
choices AS (
    SELECT
        s.employee_id,
        p.project_id,
        s.n,
        ROW_NUMBER() OVER (PARTITION BY s.employee_id ORDER BY RANDOM() + CASE WHEN s.department_id = p.department_id THEN
                0
            ELSE
                0.5
            END) AS preference
    FROM
        staff s
        CROSS JOIN projects p
    WHERE
        s.n <= 750)
INSERT INTO project_assignment (employee_id, project_id, hours_per_week)
SELECT
    employee_id,
    project_id,
    4 + FLOOR(RANDOM() * 19) / 2
FROM
    choices
WHERE
    preference <= 1 + n % 3;

