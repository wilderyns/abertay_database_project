-- Delete your least favourite place. Mine is probably Slough.
DELETE FROM locations l
WHERE l.location_id = :location_id
    AND l.department_id = :department_id
    AND NOT EXISTS (
        SELECT
            1
        FROM
            projects p
        WHERE
            p.location_id = l.location_id)
RETURNING
    location_id;

