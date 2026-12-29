\echo Creating products
-- This fictional company sells Apple products because I'm not very creative.
INSERT INTO products (name)
SELECT
    p.model || ' ' || s.storage || ' - ' || c.colour
FROM (
    VALUES ('iPhone 18'),
        ('iPhone 18 Air'),
        ('iPhone 18 Pro'),
        ('iPhone 18 Pro Max')) AS p (model)
    CROSS JOIN (
        VALUES ('256GB'), ('512GB'), ('1TB')) AS s (storage)
    CROSS JOIN (
        VALUES ('Midnight'), ('Silver'), ('Deep Blue'), ('Cosmic Orange')) AS c (colour);

INSERT INTO products (name)
SELECT
    p.model || ' ' || s.storage || ' - ' || c.colour
FROM (
    VALUES ('iPad Mini'),
        ('iPad Air'),
        ('iPad Pro 11"'),
        ('iPad Pro 13"')) AS p (model)
    CROSS JOIN (
        VALUES ('256GB'), ('512GB'), ('1TB')) AS s (storage)
    CROSS JOIN (
        VALUES ('Space Black'), ('Silver')) AS c (colour);

INSERT INTO products (name)
SELECT
    p.model || ' - ' || c.colour
FROM (
    VALUES ('Apple Watch SE 3'),
        ('Apple Watch Series 12 42mm'),
        ('Apple Watch Series 12 46mm'),
        ('Apple Watch Ultra 4')) AS p (model)
    CROSS JOIN (
        VALUES ('Black'), ('Silver'), ('Natural')) AS c (colour);

INSERT INTO products (name)
VALUES
    ('MacBook Air 13" M5'),
    ('MacBook Air 15" M5'),
    ('MacBook Pro 14" M5 Pro'),
    ('MacBook Pro 16" M5 Max'),
    ('Mac Mini M5'),
    ('Mac Studio M5 Ultra'),
    ('iMac 24" M5'),
    ('Mac Pro M5 Ultra');

INSERT INTO products (name)
VALUES
    ('HomePod'),
    ('HomePod Mini'),
    ('HomeView'),
    ('Apple TV 4K'),
    ('AirPods 4'),
    ('AirPods Pro 3'),
    ('AirPods Max 2'),
    ('Apple Pencil Pro'),
    ('Apple Cleaning Cloth');

