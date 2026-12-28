\echo Creating department managers
-- Start by creating a temporary table of current employees ranked by length of department service.
-- This table will be reused by supervisor creation too, will drop at the end of the transaction.
CREATE TEMP TABLE demo_staff ON COMMIT DROP AS
SELECT
    a.department_id, a.employee_id, a.start_date, ROW_NUMBER() OVER (PARTITION BY a.department_id ORDER BY a.start_date, e.national_insurance) AS position_no
FROM
    department_assignment a
    INNER JOIN employees e USING (employee_id)
WHERE
    a.end_date IS NULL;

-- Generate random management appointment dates.
WITH appointments AS (
    SELECT
        *,
        CURRENT_DATE - SUM(90 + FLOOR(RANDOM() * 820)::INT) OVER (PARTITION BY department_id ORDER BY position_no)::INT AS appointed
    FROM
        demo_staff
    WHERE
        position_no <= 4)
INSERT INTO department_manager (department_id, employee_id, start_date, end_date)
SELECT
    department_id,
    employee_id,
    appointed,
    LAG(appointed) OVER (PARTITION BY department_id ORDER BY position_no) - 1
FROM
    appointments
WHERE
    start_date <= appointed;

