\echo Assigning employee supervisors
-- Use the demo staff table created in department_managers.sql to assign supervisors to employees.
UPDATE
    employees e
SET
    supervisor_id = supervisor.employee_id
FROM
    demo_staff staff
    INNER JOIN demo_staff supervisor ON supervisor.department_id = staff.department_id
        AND supervisor.position_no = 1 + (staff.position_no - 2) / 25
WHERE
    e.employee_id = staff.employee_id
    AND staff.position_no > 1;

