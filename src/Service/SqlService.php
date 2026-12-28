<?php

namespace App\Service;

use Doctrine\DBAL\Connection;
use RuntimeException;
use Symfony\Component\DependencyInjection\Attribute\Autowire;

final class SqlService
{
    public function __construct(
        private readonly Connection $connection,
        #[Autowire('%kernel.project_dir%')] private readonly string $projectDir,
    ) {}

    /**
     * Retrieve multiple records.
     * @param string $name
     * @param array $params
     * @return array
     */
    public function query(string $name, array $params = []): array
    {
        $sql = $this->loadQuery($name);

        return $this->connection->fetchAllAssociative($sql, $params);
    }

    /**
     * Retrieve a single record.
     * @param string $name
     * @param array $params
     * @return array
     */
    public function single(string $name, array $params = []): ?array
    {
        $sql = $this->loadQuery($name);

        return $this->connection->fetchAssociative($sql, $params) ?: null;
    }

    /**
     * Execute a stored procedure. If the procedure is a CRUD operation (create, read, update, delete), the corresponding sql query will be run (which should in turn call the needed procedure with parameters). Otherwise the procedure's call will be loaded from the actions directory.
     * @param string $name
     * @param array $params
     */
    public function action(string $name, array $params = []): void
    {
        $prefix = explode('_', $name, 2)[0];
        $sql = match ($prefix) {
            'create', 'delete' => $this->loadQuery($name),
            default => $this->load('actions', $name),
        };

        $this->connection->executeStatement($sql, $params);
    }

    private function loadQuery(string $name): string
    {
        $prefix = explode('_', $name, 2)[0];
        $operation = match ($prefix) {
            'add', 'create' => 'create',
            'get' => 'read',
            'update' => 'update',
            'delete' => 'delete',
            default => throw new RuntimeException("Unknown SQL query prefix: {$name}"),
        };

        return $this->load("query/{$operation}", $name);
    }

    /**
     * Load a SQL file from the project directory.
     */
    private function load(string $directory, string $name): string
    {
        if (!preg_match('/^[a-zA-Z0-9_]+$/D', $name)) {
            throw new RuntimeException('Invalid SQL filename.');
        }

        $path = "{$this->projectDir}/sql/{$directory}/{$name}.sql";

        if (!is_readable($path)) {
            throw new RuntimeException("Cannot read SQL file: {$name}.sql");
        }

        $sql = file_get_contents($path);

        if ($sql === false || trim($sql) === '') {
            throw new RuntimeException("Empty SQL file: {$name}.sql");
        }

        return $sql;
    }
}
