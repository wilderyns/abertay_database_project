-- TESTS!
\set ON_ERROR_STOP on
\echo Running database tests
\ir tests/employees.sql
\ir tests/departments.sql
\ir tests/projects.sql
\echo All database tests completed successfully
