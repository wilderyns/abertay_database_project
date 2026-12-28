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

-- Appoint current and previous managers.
INSERT INTO department_manager (department_id, employee_id, start_date, end_date)
SELECT
    department_id,
    employee_id,
    CURRENT_DATE - (position_no::INT - 1) * 365,
    CASE WHEN position_no > 1 THEN
        CURRENT_DATE - (position_no::INT - 2) * 365 - 1
    END
FROM
    demo_staff
WHERE
    position_no <= 4
    AND start_date <= CURRENT_DATE - (position_no::INT - 1) * 365;

