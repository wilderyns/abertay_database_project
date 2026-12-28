<?php

namespace App\Controller;

use App\Form\ProjectType;
use App\Service\SqlService;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Routing\Attribute\Route;
use Symfony\Component\Routing\Requirement\Requirement;
use App\Form\ProjectAssignmentType;
use Doctrine\DBAL\Exception\DriverException;
use Symfony\Component\Form\FormError;
use Symfony\Component\Form\FormFactoryInterface;

#[Route('/projects')]
final class ProjectController extends AbstractController
{
    public function __construct(private readonly SqlService $sql, private readonly FormFactoryInterface $formFactory) {}

    #[Route('', name: 'app_projects', methods: ['GET'])]
    public function index(): Response
    {
        return $this->render('projects/index.html.twig', [
            'projects' => $this->sql->query('get_projects'),
        ]);
    }

    #[Route('/new', name: 'app_project_new', methods: ['GET', 'POST'])]
    #[Route(
        '/{id}/edit',
        name: 'app_project_edit',
        requirements: ['id' => Requirement::UUID],
        methods: ['GET', 'POST'],
    )]
    public function edit(Request $request, ?string $id = null): Response
    {
        $editing = $id !== null;
        $project = null;

        // Retrieve the existing project when editing.
        if ($editing) {
            $project = $this->sql->single('get_project', [
                'project_id' => $id,
            ]);

            if (!$project) {
                throw $this->createNotFoundException('Project not found.');
            }
        }

        // Retrieve available departments.
        $departments = $this->sql->query('get_departments');

        $departmentChoices = array_column($departments, 'department_name', 'department_id');

        // Retrieve available locations.
        $locations = $this->sql->query('get_locations');

        $locationChoices = [];

        foreach ($locations as $location) {
            $locationChoices[$location['location_id']] = sprintf(
                '%s (%s)',
                $location['location_name'],
                $location['department_name'],
            );
        }

        // Create the project form.
        $form = $this->createForm(ProjectType::class, $project, [
            'editing' => $editing,
            'departments' => $departmentChoices,
            'locations' => $locationChoices,
        ]);

        $form->handleRequest($request);

        if ($form->isSubmitted() && $form->isValid()) {
            $data = $form->getData();

            $params = [
                'name' => $data['name'],
                'department_id' => $data['department_id'],
                'location_id' => $data['location_id'],
            ];

            if ($editing) {
                $params['project_id'] = $id;
                $params['version'] = $data['version'];

                $result = $this->sql->single('update_project', $params);
            } else {
                $result = $this->sql->single('add_project', $params);
            }

            if (!$result) {
                $this->addFlash('error', 'Project could not be saved. Please review the latest details.');

                return $this->redirectToRoute('app_projects');
            }

            $this->addFlash('success', $editing ? 'Project updated successfully.' : 'Project created successfully.');

            return $this->redirectToRoute('app_project_edit', [
                'id' => $result['project_id'],
            ]);
        }

        $assignmentForms = [];
        $newAssignmentForm = null;
        $availableEmployees = [];

        if ($editing) {
            // Retrieve employees currently assigned to the project.
            $assignments = $this->sql->query('get_assigned_project_employees', [
                'project_id' => $id,
            ]);

            // Create a named form for each existing assignment.
            foreach ($assignments as $assignment) {
                $employeeId = $assignment['employee_id'];

                $assignmentForm = $this->formFactory->createNamed(
                    'assignment_' . $employeeId,
                    ProjectAssignmentType::class,
                    $assignment,
                    ['editing' => true],
                );

                $assignmentForm->handleRequest($request);

                if ($assignmentForm->isSubmitted() && $assignmentForm->isValid()) {
                    $data = $assignmentForm->getData();

                    try {
                        $this->sql->action('assign_project', [
                            'project_id' => $id,
                            'employee_id' => $employeeId,
                            'hours_per_week' => $data['hours_per_week'],
                        ]);

                        $this->addFlash('success', 'Weekly hours updated.');

                        return $this->redirectToRoute('app_project_edit', [
                            'id' => $id,
                        ]);
                    } catch (DriverException $e) {
                        if (!in_array($e->getSQLState(), ['P0001', '22023'], true)) {
                            throw $e;
                        }

                        $assignmentForm->addError(new FormError('Check employee eligibility and weekly hours.'));
                    }
                }

                $assignmentForms[$employeeId] = [
                    'form' => $assignmentForm->createView(),
                    'employee_name' => $assignment['employee_name'],
                    'email' => $assignment['email'],
                    'department' => $assignment['department'],
                ];
            }

            // Retrieve employees available for assignment.
            $availableEmployees = $this->sql->query('get_unassigned_project_employees', [
                'project_id' => $id,
            ]);

            $employeeChoices = [];

            foreach ($availableEmployees as $employee) {
                $employeeChoices[$employee['employee_id']] = sprintf(
                    '%s (%s)',
                    $employee['employee_name'],
                    $employee['email'],
                );
            }

            // Create a blank form for new assignments.
            $newAssignmentForm = $this->formFactory->createNamed('new_assignment', ProjectAssignmentType::class, null, [
                'employees' => $employeeChoices,
            ]);

            $newAssignmentForm->handleRequest($request);

            if ($newAssignmentForm->isSubmitted() && $newAssignmentForm->isValid()) {
                $data = $newAssignmentForm->getData();

                try {
                    $this->sql->action('assign_project', [
                        'project_id' => $id,
                        'employee_id' => $data['employee_id'],
                        'hours_per_week' => $data['hours_per_week'],
                    ]);

                    $this->addFlash('success', 'Employee assigned successfully.');

                    return $this->redirectToRoute('app_project_edit', [
                        'id' => $id,
                    ]);
                } catch (DriverException $e) {
                    if (!in_array($e->getSQLState(), ['P0001', '22023'], true)) {
                        throw $e;
                    }

                    $newAssignmentForm->addError(new FormError('Check employee eligibility and weekly hours.'));
                }
            }
        }

        return $this->render('projects/edit.html.twig', [
            'form' => $form,
            'project' => $project,
            'editing' => $editing,
            'locations' => $locations,
            'assignmentForms' => $assignmentForms,
            'newAssignmentForm' => $newAssignmentForm,
            'availableEmployees' => $availableEmployees,
        ]);
    }

    #[Route(
        '/{id}/employees/{employeeId}/remove',
        name: 'app_project_employee_remove',
        requirements: [
            'id' => Requirement::UUID,
            'employeeId' => Requirement::UUID,
        ],
        methods: ['POST'],
    )]
    public function removeEmployee(string $id, string $employeeId, Request $request): Response
    {
        if (
            !$this->isCsrfTokenValid('remove_assignment_' . $id . '_' . $employeeId, $request->request->get('_token'))
        ) {
            throw $this->createAccessDeniedException('Invalid CSRF token.');
        }

        $removed = $this->sql->single('delete_project_employee', [
            'project_id' => $id,
            'employee_id' => $employeeId,
        ]);

        if (!$removed) {
            $this->addFlash('error', 'Project assignment could not be found.');
        } else {
            $this->addFlash('success', 'Employee removed from project.');
        }

        return $this->redirectToRoute('app_project_edit', [
            'id' => $id,
        ]);
    }

    /**
     * Deletes a project.
     */
    #[Route('/{id}/delete', name: 'app_project_delete', requirements: ['id' => Requirement::UUID], methods: ['POST'])]
    public function delete(string $id, Request $request): Response
    {
        if (!$this->isCsrfTokenValid('delete_project_' . $id, $request->request->get('_token'))) {
            throw $this->createAccessDeniedException('Invalid CSRF token.');
        }

        try {
            $this->sql->action('delete_project', [
                'project_id' => $id,
                'version' => $request->request->getInt('version'),
            ]);
            $this->addFlash('success', 'Project deleted successfully.');
        } catch (DriverException $e) {
            if ($e->getSQLState() === 'P0001') {
                $this->addFlash('error', 'Project could not be deleted. It may have active assignments.');
            } else {
                throw $e;
            }
        }

        return $this->redirectToRoute('app_projects');
    }
}
