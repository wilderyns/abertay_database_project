\echo Creating projects
INSERT INTO projects (department_id, location_id, name)
SELECT
    d.department_id,
    l.location_id,
    p.project
FROM (
    VALUES
        -- Engineering
        ('Engineering', 'Engineering', 'Portsmouth Skunkworks', 'Prototype assembly'),
        ('Engineering', 'Engineering', 'Portsmouth Development Hub', 'Battery testing'),
        ('Engineering', 'Engineering', 'Southampton Design Office', 'Packaging redesign'),
        ('Engineering', 'Engineering', 'Slough Test Centre', 'Product safety testing'),
        ('Engineering', 'Engineering', 'Portsmouth Skunkworks', 'Innovative design research'),
        ('Engineering', 'Engineering', 'Portsmouth Development Hub', 'Material fatigue testing'),
        ('Engineering', 'Operations', 'Southampton Distribution Centre', 'Conveyor automation'),
        ('Engineering', 'Finance', 'London Accountants', 'Network upgrade'),
        -- Finance
        ('Finance', 'Finance', 'London Accountants', 'Annual audit'),
        ('Finance', 'Finance', 'Winchester Office', 'Payroll review'),
        ('Finance', 'Finance', 'London Accountants', 'Budget forecast'),
        ('Finance', 'Operations', 'Liverpool Depot', 'Stock valuation'),
        -- Human Resources
        ('Human Resources', 'Human Resources', 'Winchester Training Centre', 'Apprenticeship scheme'),
        ('Human Resources', 'Human Resources', 'London HR Office', 'Corruption review'),
        ('Human Resources', 'Human Resources', 'Winchester Training Centre', 'Leadership training'),
        ('Human Resources', 'Engineering', 'Portsmouth Skunkworks', 'Safety induction'),
        -- Operations
        ('Operations', 'Operations', 'Portsmouth Depot', 'Fleet replacement'),
        ('Operations', 'Operations', 'Southampton Distribution Centre', 'Loading bay expansion'),
        ('Operations', 'Operations', 'London Depot', 'Route planning'),
        ('Operations', 'Operations', 'Liverpool Depot', 'Stocktake'),
        ('Operations', 'Operations', 'Portsmouth Depot', 'Delivery tracking'),
        ('Operations', 'Operations', 'London Depot', 'Returns processing'),
        ('Operations', 'Operations', 'Southampton Distribution Centre', 'Barcode rollout'),
        ('Operations', 'Engineering', 'Slough Test Centre', 'Equipment relocation'),
        -- Sales
        ('Sales', 'Sales', 'London Sales Office', 'Customer retention'),
        ('Sales', 'Sales', 'Winchester Office', 'Southern expansion'),
        ('Sales', 'Sales', 'Portsmouth Sales Office', 'Trade exhibition'),
        ('Sales', 'Sales', 'London Sales Office', 'Contract renewals'),
        ('Sales', 'Sales', 'Winchester Office', 'Account reviews'),
        ('Sales', 'Engineering', 'Southampton Design Office', 'Product launch')) AS p (department, OWNER, site, project)
        INNER JOIN departments d ON d.name = p.department
        INNER JOIN departments o ON o.name = p.owner
        INNER JOIN locations l ON l.name = p.site
            AND l.department_id = o.department_id;

