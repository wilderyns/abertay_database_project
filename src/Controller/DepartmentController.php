<?php

namespace App\Controller;

use App\Form\DepartmentManagerType;
use App\Form\DepartmentType;
use App\Service\SqlService;
use Doctrine\DBAL\Exception\DriverException;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\Form\FormError;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Routing\Attribute\Route;
use Symfony\Component\Routing\Requirement\Requirement;
use App\Form\LocationType;
use Symfony\Component\Form\FormFactoryInterface;

#[Route('/departments')]
final class DepartmentController extends AbstractController
{
    public function __construct(private readonly SqlService $sql, private readonly FormFactoryInterface $formFactory) {}

    #[Route('', name: 'app_departments', methods: ['GET'])]
    public function index(): Response
    {
        return $this->render('departments/index.html.twig', [
            'departments' => $this->sql->query('get_departments'),
        ]);
    }

    #[Route('/new', name: 'app_department_new', methods: ['GET', 'POST'])]
    public function new(Request $request): Response
    {
        $form = $this->createForm(DepartmentType::class);

        $form->handleRequest($request);

        if ($form->isSubmitted() && $form->isValid()) {
            $data = $form->getData();

            $department = $this->sql->single('add_department', [
                'name' => $data['name'],
            ]);

            if (!$department) {
                throw new \RuntimeException('Department creation failed.');
            }

            $this->addFlash('success', 'Department created successfully.');

            return $this->redirectToRoute('app_department_edit', [
                'id' => $department['department_id'],
            ]);
        }

        return $this->render('departments/new.html.twig', [
            'form' => $form,
        ]);
    }

    #[Route(
        '/{id}/edit',
        name: 'app_department_edit',
        requirements: ['id' => Requirement::UUID],
        methods: ['GET', 'POST'],
    )]
    public function edit(string $id, Request $request): Response
    {
        $department = $this->sql->single('get_department', [
            'department_id' => $id,
        ]);

        if (!$department) {
            throw $this->createNotFoundException('Department not found.');
        }

        // Edit department details.
        $form = $this->createForm(DepartmentType::class, $department, [
            'editing' => true,
        ]);

        $form->handleRequest($request);

        if ($form->isSubmitted() && $form->isValid()) {
            $data = $form->getData();

            $updated = $this->sql->single('update_department', [
                'department_id' => $id,
                'name' => $data['name'],
                'version' => $data['version'],
            ]);

            if (!$updated) {
                $this->addFlash('error', 'This department has been modified.');
            } else {
                $this->addFlash('success', 'Department updated successfully.');
            }

            return $this->redirectToRoute('app_department_edit', [
                'id' => $id,
            ]);
        }

        // Retrieve department employees.
        $employees = $this->sql->query('get_department_employees', [
            'department_id' => $id,
        ]);

        // Retrieve management history.
        $managerHistory = $this->sql->query('get_manager_history', [
            'department_id' => $id,
        ]);

        // Exclude the existing manager from appointment choices.
        $employeeChoices = [];

        foreach ($employees as $employee) {
            if ($employee['employee_id'] === $department['manager_id']) {
                continue;
            }

            $label = sprintf('%s (%s)', $employee['employee_name'], $employee['email']);

            $employeeChoices[$label] = $employee['employee_id'];
        }

        // Appoint a department manager.
        $managerForm = $this->createForm(
            DepartmentManagerType::class,
            ['start_date' => date('Y-m-d')],
            ['employees' => $employeeChoices],
        );

        $managerForm->handleRequest($request);

        if ($managerForm->isSubmitted() && $managerForm->isValid()) {
            $data = $managerForm->getData();

            try {
                $this->sql->action('assign_department_manager', [
                    'department_id' => $id,
                    'employee_id' => $data['employee_id'],
                    'start_date' => $data['start_date'],
                ]);

                $this->addFlash('success', 'Manager appointed successfully.');

                return $this->redirectToRoute('app_department_edit', [
                    'id' => $id,
                ]);
            } catch (DriverException $e) {
                if ($e->getSQLState() !== 'P0001') {
                    throw $e;
                }

                $managerForm->addError(
                    new FormError('Appointment rejected. Check the appointment date and employee eligibility.'),
                );
            }
        }

        // Retrieve department locations.
        $locations = $this->sql->query('get_department_locations', [
            'department_id' => $id,
        ]);

        $locationForms = [];

        // Create an individual form for each location.
        foreach ($locations as $location) {
            $locationId = $location['location_id'];

            $locationForm = $this->formFactory->createNamed('location_' . $locationId, LocationType::class, $location);

            $locationForm->handleRequest($request);

            if ($locationForm->isSubmitted() && $locationForm->isValid()) {
                $data = $locationForm->getData();

                $updated = $this->sql->single('update_location', [
                    'department_id' => $id,
                    'location_id' => $locationId,
                    'name' => $data['name'],
                ]);

                if (!$updated) {
                    $this->addFlash('error', 'Location could not be updated.');
                } else {
                    $this->addFlash('success', 'Location updated successfully.');
                }

                return $this->redirectToRoute('app_department_edit', [
                    'id' => $id,
                ]);
            }

            $locationForms[$locationId] = [
                'form' => $locationForm->createView(),
                'project_count' => $location['project_count'],
            ];
        }

        // Create a blank form for adding locations.
        $newLocationForm = $this->formFactory->createNamed('new_location', LocationType::class);

        $newLocationForm->handleRequest($request);

        if ($newLocationForm->isSubmitted() && $newLocationForm->isValid()) {
            $data = $newLocationForm->getData();

            $this->sql->single('add_location', [
                'department_id' => $id,
                'name' => $data['name'],
            ]);

            $this->addFlash('success', 'Location added successfully.');

            return $this->redirectToRoute('app_department_edit', [
                'id' => $id,
            ]);
        }

        return $this->render('departments/edit.html.twig', [
            'department' => $department,
            'form' => $form,
            'managerForm' => $managerForm,
            'managerHistory' => $managerHistory,
            'employees' => $employees,
            'eligibleEmployees' => $employeeChoices,
            'locationForms' => $locationForms,
            'newLocationForm' => $newLocationForm,
        ]);
    }

    #[Route(
        '/{id}/locations/{locationId}/delete',
        name: 'app_location_delete',
        requirements: [
            'id' => Requirement::UUID,
            'locationId' => Requirement::UUID,
        ],
        methods: ['POST'],
    )]
    public function deleteLocation(string $id, string $locationId, Request $request): Response
    {
        if (!$this->isCsrfTokenValid('delete_location_' . $locationId, $request->request->get('_token'))) {
            throw $this->createAccessDeniedException('Invalid CSRF token.');
        }

        $deleted = $this->sql->single('delete_location', [
            'department_id' => $id,
            'location_id' => $locationId,
        ]);

        if (!$deleted) {
            $this->addFlash('error', 'Location unavailable or still assigned to projects.');
        } else {
            $this->addFlash('success', 'Location removed successfully.');
        }

        return $this->redirectToRoute('app_department_edit', [
            'id' => $id,
        ]);
    }

    /**
     * Delete a department.
     */
    #[Route(
        '/{id}/delete',
        name: 'app_department_delete',
        requirements: ['id' => Requirement::UUID],
        methods: ['POST'],
    )]
    public function delete(string $id, Request $request): Response
    {
        // Validate the CSRF token.
        if (!$this->isCsrfTokenValid('delete_department_' . $id, $request->request->getString('_token'))) {
            throw $this->createAccessDeniedException('Invalid CSRF token.');
        }

        try {
            $this->sql->action('delete_department', [
                'department_id' => $id,
                'version' => $request->request->getInt('version'),
            ]);
            $this->addFlash('success', 'Department deleted successfully.');

            return $this->redirectToRoute('app_departments');
        } catch (DriverException $e) {
            $message = 'Unable to delete department.';

            // Retrieve the exception raised by PostgreSQL.
            if ($e->getSQLState() === 'P0001' && preg_match('/ERROR:\s+([^\r\n]+)/', $e->getMessage(), $matches)) {
                $message = $matches[1];
            }

            $this->addFlash('error', $message);

            return $this->redirectToRoute('app_department_edit', [
                'id' => $id,
            ]);
        }
    }
}
