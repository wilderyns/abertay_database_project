-- Used by the action runner to call the assign department manager procedure
CALL public.assign_department_manager (CAST(:department_id AS UUID), CAST(:employee_id AS UUID), CAST(:start_date AS DATE));

