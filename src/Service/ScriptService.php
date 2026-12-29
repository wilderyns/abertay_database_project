<?php

namespace App\Service;

use Doctrine\DBAL\Connection;
use InvalidArgumentException;
use RuntimeException;
use Symfony\Component\DependencyInjection\Attribute\Autowire;
use Symfony\Component\Process\Process;

final class ScriptService
{
    public const SCRIPTS = [
        'drop_tables' => [
            'name' => 'Drop tables',
            'file' => '000_drop_tables.sql',
            'description' => 'Little <a href="https://xkcd.com/327/">Bobby Tables</a> we call him.',
            'destructive' => true,
        ],
        'create_tables' => [
            'name' => 'Create tables',
            'file' => '001_create_tables.sql',
            'description' => 'Create tables, relationships, constraints and indexes.',
            'destructive' => false,
        ],
        'import_seeds' => [
            'name' => 'Import seed data',
            'file' => '002_import_seeds.sql',
            'description' => 'Import departments and employees from the seeds.',
            'destructive' => false,
        ],
        'create_procedures' => [
            'name' => 'Create procedures',
            'file' => '003_create_procedures.sql',
            'description' => 'Create or replace PL/pgSQL stored procedures.',
            'destructive' => false,
        ],
        'create_functions' => [
            'name' => 'Create functions',
            'file' => '004_create_functions.sql',
            'description' => 'Create or replace PL/pgSQL functions.',
            'destructive' => false,
        ],
        'create_views' => [
            'name' => 'Create views',
            'file' => '005_create_views.sql',
            'description' => 'Create or replace database views.',
            'destructive' => false,
        ],
        'demo_data' => [
            'name' => 'Import demo data',
            'file' => '006_demo_data.sql',
            'description' =>
                'Runs all the scripts in demo to populate the database with department assignments, managers, orders, and everything else.',
            'destructive' => false,
        ],
        'test' => [
            'name' => 'Database health tests',
            'file' => 'helpers/test.sql',
            'description' => 'Check database connectivity and configuration.',
            'destructive' => false,
        ],
        'employee_tests' => [
            'name' => 'Run dataset tests',
            'file' => '007_employee_tests.sql',
            'description' =>
                'Run a series of tests relating to employees, departments, orders, and all manner of features.',
            'destructive' => false,
        ],
    ];

    public function __construct(
        private readonly Connection $connection,
        #[Autowire('%kernel.project_dir%')] private readonly string $projectDir,
    ) {}

    /**
     * Run a named script
     * @return array including script name and execution output or errors if applicable
     */
    public function run(string $name): array
    {
        if (!isset(self::SCRIPTS[$name])) {
            throw new InvalidArgumentException('Unknown database script.');
        }

        $script = self::SCRIPTS[$name];
        $directory = $this->projectDir . '/sql';
        $file = $directory . '/' . $script['file'];

        if (!is_readable($file) || filesize($file) === 0) {
            throw new RuntimeException('Script is missing or empty.');
        }

        $database = $this->connection->getParams();

        $process = new Process(
            [
                'psql',
                '--no-psqlrc',
                '--no-password',
                '--host',
                $database['host'],
                '--port',
                (string) $database['port'],
                '--username',
                $database['user'],
                '--dbname',
                $database['dbname'],
                '--single-transaction',
                '--set',
                'ON_ERROR_STOP=1',
                '--file',
                $file,
            ],
            $directory,
            [
                'PGPASSWORD' => $database['password'],
            ],
        );

        $process->setTimeout(120);
        $process->run();

        return [
            'name' => $script['name'],
            'success' => $process->isSuccessful(),
            'output' => $process->getOutput(),
            'errors' => $process->getErrorOutput(),
            'exit_code' => $process->getExitCode(),
        ];
    }
}
