\echo Checking database connection
SELECT
    CURRENT_DATABASE() AS database_name,
    CURRENT_USER AS username;

\echo Checking database VERSION
SELECT
    VERSION();

\echo Counting existing tables
SELECT
    COUNT(*) AS table_count
FROM
    information_schema.tables
WHERE
    table_schema = 'public'
    AND table_type = 'BASE TABLE';

\echo Testing PL/pgSQL execution
DO $$
BEGIN
    RAISE NOTICE 'Hello from Postgres';
    RAISE NOTICE 'Current user: %', CURRENT_USER;
    RAISE NOTICE 'Current database: %', CURRENT_DATABASE();
END;
$$
LANGUAGE plpgsql;

\echo Table list:
SELECT
    table_name
FROM
    information_schema.tables
WHERE
    table_schema = 'public';

