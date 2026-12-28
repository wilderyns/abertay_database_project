\echo Creating locations
INSERT INTO locations (department_id, name)
SELECT
    d.department_id,
    l.site
FROM (
    VALUES ('Engineering', 'Portsmouth Skunkworks'),
        ('Engineering', 'Portsmouth Development Hub'),
        ('Engineering', 'Southampton Design Office'),
        ('Engineering', 'Slough Test Centre'),
        ('Finance', 'London Accountants'),
        ('Finance', 'Winchester Office'),
        ('Human Resources', 'Winchester Training Centre'),
        ('Human Resources', 'London HR Office'),
        ('Operations', 'Portsmouth Depot'),
        ('Operations', 'Southampton Distribution Centre'),
        ('Operations', 'London Depot'),
        ('Operations', 'Liverpool Depot'),
        ('Sales', 'London Sales Office'),
        ('Sales', 'Winchester Office'),
        ('Sales', 'Portsmouth Sales Office')) AS l (department, site)
        INNER JOIN departments d ON d.name = l.department;

