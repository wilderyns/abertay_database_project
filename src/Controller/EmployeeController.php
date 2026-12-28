<?php

namespace App\Controller;

use App\Form\EmployeeType;
use App\Service\SqlService;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Routing\Attribute\Route;
use Doctrine\DBAL\Exception\UniqueConstraintViolationException;
use Symfony\Component\Form\FormError;
use App\Form\DepartmentAssignmentType;
use Doctrine\DBAL\Exception\DriverException;
use App\Form\DependantType;
use Symfony\Component\Form\FormFactoryInterface;
use Symfony\Component\Routing\Requirement\Requirement;

#[Route('/employees')]
final class EmployeeController extends AbstractController
{
    public function __construct(private readonly SqlService $sql, private readonly FormFactoryInterface $formFactory) {}
    #[Route('', name: 'app_employees', methods: ['GET'])]
    public function index(Request $request): Response
    {
        $search = trim($request->query->getString('search', ''));
        $page = max(1, $request->query->getInt('page', 1));
        $limit = 25;

        $offset = ($page - 1) * $limit;

        $employees = $this->sql->query('get_employees', [
            'search' => $search,
            'limit' => $limit,
            'offset' => $offset,
        ]);

        // Return to the first page if the requested page is empty.
        if (!$employees && $page > 1) {
            return $this->redirectToRoute('app_employees', [
                'search' => $search,
            ]);
        }

        $total = (int) ($employees[0]['total_count'] ?? 0);
        $totalPages = max(1, (int) ceil($total / $limit));

        // Remove pagination metadata from the displayed records.
        foreach ($employees as $index => $employee) {
            unset($employees[$index]['total_count']);
        }

        return $this->render('employees/index.html.twig', [
            'employees' => $employees,
            'search' => $search,
            'page' => $page,
            'total' => $total,
            'totalPages' => $totalPages,
            'firstRecord' => $total > 0 ? $offset + 1 : 0,
            'lastRecord' => $offset + count($employees),
        ]);
    }

    #[Route(
        '/{id}/edit',
        name: 'app_employee_edit',
        requirements: ['id' => '[a-fA-F0-9]{8}-(?:[a-fA-F0-9]{4}-){3}[a-fA-F0-9]{12}'],
        methods: ['GET', 'POST'],
    )]
    public function edit(string $id, Request $request): Response
    {
        $employee = $this->sql->single('get_employee', [
            'employee_id' => $id,
        ]);

        if (!$employee) {
            throw $this->createNotFoundException('Employee not found.');
        }

        // Retrieve department assignment history.
        $departmentHistory = $this->sql->query('get_department_history', [
            'employee_id' => $id,
        ]);

        // Retrieve departments available for assignment.
        $departments = $this->sql->query('get_available_departments', [
            'employee_id' => $id,
        ]);

        $departmentChoices = [];

        foreach ($departments as $department) {
            $departmentChoices[$department['department_name']] = $department['department_id'];
        }

        $assignmentForm = $this->createForm(
            DepartmentAssignmentType::class,
            [
                'start_date' => date('Y-m-d'),
            ],
            [
                'departments' => $departmentChoices,
                'employment_start' => $employee['start_date'],
            ],
        );

        $assignmentForm->handleRequest($request);

        if ($assignmentForm->isSubmitted() && $assignmentForm->isValid()) {
            $assignment = $assignmentForm->getData();

            try {
                $this->sql->action('assign_department', [
                    'employee_id' => $id,
                    'department_id' => $assignment['department_id'],
                    'start_date' => $assignment['start_date'],
                ]);

                $this->addFlash('success', 'Department assigned successfully.');

                return $this->redirectToRoute('app_employee_edit', [
                    'id' => $id,
                ]);
            } catch (DriverException $e) {
                if ($e->getSQLState() !== 'P0001') {
                    throw $e;
                }

                $assignmentForm->addError(new FormError('The assignment was rejected.'));
            }
        }

        // Retrieve eligible supervisors.
        $supervisors = $this->sql->query('get_supervisors', [
            'employee_id' => $id,
            'current_supervisor' => $employee['supervisor_id'],
        ]);

        // Build the supervisor dropdown.
        $choices = [];

        foreach ($supervisors as $supervisor) {
            $label = sprintf('%s (%s)', $supervisor['employee_name'], $supervisor['email']);

            $choices[$label] = $supervisor['employee_id'];
        }

        $form = $this->createForm(EmployeeType::class, $employee, [
            'supervisors' => $choices,
        ]);

        $form->handleRequest($request);

        if ($form->isSubmitted() && $form->isValid()) {
            $data = $form->getData();
            // Normalise optional fields.
            $data['end_date'] = $data['end_date'] ?: null;
            $data['address2'] = $data['address2'] ?: null;
            $data['county'] = $data['county'] ?: null;
            $data['supervisor_id'] = $data['supervisor_id'] ?: null;

            // Validate employment chronology.
            if ($data['dob'] >= $data['start_date']) {
                $form->get('start_date')->addError(new FormError('Start date must be after the date of birth.'));
            }

            if ($data['end_date'] !== null && $data['end_date'] <= $data['start_date']) {
                $form->get('end_date')->addError(new FormError('Leaving date must be after the start date.'));
            }

            if ($form->isValid()) {
                // Only pass editable form fields to the SQL query.
                $params = array_intersect_key($data, $form->all());
                $params['employee_id'] = $id;

                try {
                    $updated = $this->sql->single('update_employee', $params);

                    if (!$updated) {
                        $this->addFlash('error', 'This employee has been modified. Please review the latest details.');

                        return $this->redirectToRoute('app_employee_edit', [
                            'id' => $id,
                        ]);
                    }

                    $this->addFlash('success', 'Employee updated successfully.');

                    return $this->redirectToRoute('app_employees');
                } catch (UniqueConstraintViolationException $e) {
                    $form
                        ->get('national_insurance')
                        ->addError(new FormError('This National Insurance number is already in use.'));
                }
            }
        }

        // Retrieve employee dependants.
        $dependants = $this->sql->query('get_dependants', [
            'employee_id' => $id,
        ]);

        $dependantForms = [];

        // Create an individual form for each existing dependant.
        foreach ($dependants as $dependant) {
            $dependantId = $dependant['dependant_id'];

            $dependantForm = $this->formFactory->createNamed(
                'dependant_' . $dependantId,
                DependantType::class,
                $dependant,
            );

            $dependantForm->handleRequest($request);

            if ($dependantForm->isSubmitted() && $dependantForm->isValid()) {
                $data = $dependantForm->getData();

                $updated = $this->sql->single('update_dependant', [
                    'employee_id' => $id,
                    'dependant_id' => $dependantId,
                    'first_name' => $data['first_name'],
                    'dob' => $data['dob'],
                    'relationship' => $data['relationship'],
                ]);

                if (!$updated) {
                    $this->addFlash('error', 'Dependant could not be updated.');
                } else {
                    $this->addFlash('success', 'Dependant updated successfully.');
                }

                return $this->redirectToRoute('app_employee_edit', [
                    'id' => $id,
                ]);
            }

            $dependantForms[$dependantId] = $dependantForm->createView();
        }

        // Create a blank form for adding dependants.
        $newDependantForm = $this->formFactory->createNamed('new_dependant', DependantType::class);

        $newDependantForm->handleRequest($request);

        if ($newDependantForm->isSubmitted() && $newDependantForm->isValid()) {
            $data = $newDependantForm->getData();

            $this->sql->single('add_dependant', [
                'employee_id' => $id,
                'first_name' => $data['first_name'],
                'dob' => $data['dob'],
                'relationship' => $data['relationship'],
            ]);

            $this->addFlash('success', 'Dependant added successfully.');

            return $this->redirectToRoute('app_employee_edit', [
                'id' => $id,
            ]);
        }

        return $this->render('employees/edit.html.twig', [
            'employee' => $employee,
            'form' => $form,
            'assignmentForm' => $assignmentForm,
            'departmentHistory' => $departmentHistory,
            'dependantForms' => $dependantForms,
            'newDependantForm' => $newDependantForm,
        ]);
    }

    #[Route(
        '/{id}/dependants/{dependantId}/delete',
        name: 'app_dependant_delete',
        requirements: [
            'id' => '[a-fA-F0-9]{8}-(?:[a-fA-F0-9]{4}-){3}[a-fA-F0-9]{12}',
            'dependantId' => '[a-fA-F0-9]{8}-(?:[a-fA-F0-9]{4}-){3}[a-fA-F0-9]{12}',
        ],
        methods: ['POST'],
    )]
    public function deleteDependant(string $id, string $dependantId, Request $request): Response
    {
        if (!$this->isCsrfTokenValid('delete_dependant_' . $dependantId, $request->request->get('_token'))) {
            throw $this->createAccessDeniedException('Invalid CSRF token.');
        }

        $deleted = $this->sql->single('delete_dependant', [
            'employee_id' => $id,
            'dependant_id' => $dependantId,
        ]);

        if (!$deleted) {
            throw $this->createNotFoundException('Dependant not found.');
        }

        $this->addFlash('success', 'Dependant removed successfully.');

        return $this->redirectToRoute('app_employee_edit', [
            'id' => $id,
        ]);
    }

    /**
     * Delete an employee.
     */
    #[Route('/{id}/delete', name: 'app_employee_delete', requirements: ['id' => Requirement::UUID], methods: ['POST'])]
    public function delete(string $id, Request $request): Response
    {
        // Validate the CSRF token.
        if (!$this->isCsrfTokenValid('delete_employee_' . $id, $request->request->getString('_token'))) {
            throw $this->createAccessDeniedException('Invalid CSRF token.');
        }

        try {
            // Attempt to delete the employee.
            $this->sql->action('delete_employee', [
                'employee_id' => $id,
                'version' => $request->request->getString('version'),
            ]);

            $this->addFlash('success', 'Employee deleted successfully.');

            return $this->redirectToRoute('app_employees');
        } catch (DriverException $e) {
            // Extract the exception raised by the PostgreSQL procedure.
            $message = 'Unable to delete employee.';

            if ($e->getSQLState() === 'P0001' && preg_match('/ERROR:\s+([^\r\n]+)/', $e->getMessage(), $matches)) {
                $message = $matches[1];
            }

            $this->addFlash('error', $message);

            return $this->redirectToRoute('app_employee_edit', [
                'id' => $id,
            ]);
        }
    }

    /**
     * Create a new employee.
     */
    #[Route('/add', name: 'app_employee_add', methods: ['GET', 'POST'])]
    public function add(Request $request): Response
    {
        // Retrieve all available supervisors.
        $supervisors = [];
        foreach (
            $this->sql->query('get_supervisors', [
                'employee_id' => null,
            ])
            as $supervisor
        ) {
            $label = $supervisor['employee_name'] . ' (' . $supervisor['email'] . ')';

            $supervisors[$label] = $supervisor['employee_id'];
        }

        // Build the employee form.
        $form = $this->createForm(
            EmployeeType::class,
            [],
            [
                'supervisors' => $supervisors,
                'editing' => false,
            ],
        );

        $form->handleRequest($request);

        if ($form->isSubmitted() && $form->isValid()) {
            $data = $form->getData();

            try {
                $employee = $this->sql->single('add_employee', [
                    'first_name' => $data['first_name'],
                    'last_name' => $data['last_name'],
                    'national_insurance' => $data['national_insurance'],
                    'salary' => $data['salary'],
                    'dob' => $data['dob'],
                    'email' => $data['email'],
                    'phone' => $data['phone'],
                    'phone_type' => $data['phone_type'],
                    'address1' => $data['address1'],
                    'address2' => $data['address2'] ?: null,
                    'town' => $data['town'],
                    'county' => $data['county'],
                    'postcode' => $data['postcode'],
                    'start_date' => $data['start_date'],
                    'end_date' => $data['end_date'] ?: null,
                    'supervisor_id' => $data['supervisor_id'] ?: null,
                ]);

                $this->addFlash('success', $employee['employee_name'] . ' created successfully.');

                return $this->redirectToRoute('app_employee_edit', [
                    'id' => $employee['employee_id'],
                ]);
            } catch (UniqueConstraintViolationException $e) {
                $form->addError(
                    new FormError(
                        'An employee with these details already exists. ' .
                            'Please check the National Insurance number and email address.',
                    ),
                );
            } catch (DriverException $e) {
                $form->addError(new FormError('Unable to create employee. Please check the supplied details.'));
            }
        }

        return $this->render('employees/add.html.twig', [
            'form' => $form->createView(),
        ]);
    }
}
