-- For when you fall out with your boss
-- There's lots of caveats to this deletion function detailed within it
-- Namely you can't delete an employee that is assigned to something or has previously been assigned to something
-- But just deleting an employee is bad form anyway
SELECT
    delete_employee (:employee_id, :version) AS employee_name;

