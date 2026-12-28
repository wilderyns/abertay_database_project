SELECT
    CURRENT_DATABASE() AS database_name,
    CURRENT_USER AS username,
    CURRENT_SETTING('server_version') AS version,
    NOW() AS server_time,
    (
        SELECT
            COUNT(*)
        FROM
            information_schema.tables
        WHERE
            table_schema = 'public'
            AND table_type = 'BASE TABLE') AS table_count,
    (
        SELECT
            COUNT(*)
        FROM
            information_schema.views
        WHERE
            table_schema = 'public') AS view_count,
    (
        SELECT
            COUNT(*)
        FROM
            information_schema.routines
        WHERE
            routine_schema = 'public'
            AND routine_type = 'PROCEDURE') AS procedure_count,
    (
        SELECT
            COUNT(*)
        FROM
            information_schema.routines
        WHERE
            routine_schema = 'public'
            AND routine_type = 'FUNCTION') AS function_count;

