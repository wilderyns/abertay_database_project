<?php

namespace App\Controller;

use App\Form\CustomerType;
use App\Service\SqlService;
use Doctrine\DBAL\Exception\DriverException;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\Form\FormError;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Routing\Attribute\Route;
use Symfony\Component\Routing\Requirement\Requirement;

#[Route('/customers')]
final class CustomerController extends AbstractController
{
    public function __construct(private readonly SqlService $sql) {}

    #[Route('', name: 'app_customers', methods: ['GET'])]
    public function index(): Response
    {
        return $this->render('customers/index.html.twig', [
            'customers' => $this->sql->query('get_customers'),
        ]);
    }

    #[Route('/new', name: 'app_customer_new', methods: ['GET', 'POST'])]
    #[Route(
        '/{id}/edit',
        name: 'app_customer_edit',
        requirements: ['id' => Requirement::UUID],
        methods: ['GET', 'POST'],
    )]
    public function edit(Request $request, ?string $id = null): Response
    {
        $editing = $id !== null;
        $customer = null;

        // Retrieve an existing customer.
        if ($editing) {
            $customer = $this->sql->single('get_customer', [
                'customer_id' => $id,
            ]);

            if (!$customer) {
                throw $this->createNotFoundException('Customer not found.');
            }
        }

        // Retrieve eligible salespeople.
        $salespeople = $this->sql->query('get_salespeople');

        $salespersonChoices = [];

        foreach ($salespeople as $salesperson) {
            $salespersonChoices[$salesperson['employee_id']] = sprintf(
                '%s (%s)',
                $salesperson['employee_name'],
                $salesperson['email'],
            );
        }

        // Require reassignment if the current salesperson is no longer eligible.
        $requiresReassignment = $editing && !isset($salespersonChoices[$customer['employee_id']]);

        $formData = $customer;

        if ($requiresReassignment) {
            $formData['employee_id'] = null;
        }

        $form = $this->createForm(CustomerType::class, $formData, [
            'editing' => $editing,
            'salespeople' => $salespersonChoices,
        ]);

        $form->handleRequest($request);

        if ($form->isSubmitted() && $form->isValid()) {
            $data = $form->getData();

            try {
                $this->sql->action('save_customer', [
                    'customer_id' => $id,
                    'first_name' => $data['first_name'],
                    'last_name' => $data['last_name'],
                    'employee_id' => $data['employee_id'],
                    'version' => $data['version'] ?? null,
                ]);

                $this->addFlash(
                    'success',
                    $editing ? 'Customer updated successfully.' : 'Customer created successfully.',
                );

                return $this->redirectToRoute('app_customers');
            } catch (DriverException $e) {
                switch ($e->getSQLState()) {
                    case 'P0001':
                        $form->get('employee_id')->addError(new FormError('Select a current Sales employee.'));
                        break;

                    case 'P1001':
                        $this->addFlash('error', 'This customer has been modified. Please reopen the record.');

                        return $this->redirectToRoute('app_customers');

                    case '22023':
                        $form->addError(new FormError('Both customer names are required.'));
                        break;

                    default:
                        throw $e;
                }
            }
        }

        return $this->render('customers/edit.html.twig', [
            'form' => $form,
            'customer' => $customer,
            'editing' => $editing,
            'salespeople' => $salespeople,
            'requiresReassignment' => $requiresReassignment,
        ]);
    }

    /**
     * Delete a customer.
     */
    #[Route('/{id}/delete', name: 'app_customer_delete', requirements: ['id' => Requirement::UUID], methods: ['POST'])]
    public function delete(string $id, Request $request): Response
    {
        if (!$this->isCsrfTokenValid('delete_customer_' . $id, $request->request->getString('_token'))) {
            throw $this->createAccessDeniedException('Invalid CSRF token.');
        }

        try {
            $this->sql->action('delete_customer', [
                'customer_id' => $id,
                'version' => $request->request->getString('version'),
            ]);

            $this->addFlash('success', 'Customer deleted successfully.');

            return $this->redirectToRoute('app_customers');
        } catch (DriverException $e) {
            $message = 'Unable to delete customer.';

            if ($e->getSQLState() === 'P0001' && preg_match('/ERROR:\s+([^\r\n]+)/', $e->getMessage(), $matches)) {
                $message = $matches[1];
            }

            $this->addFlash('error', $message);

            return $this->redirectToRoute('app_customer_edit', [
                'id' => $id,
            ]);
        }
    }
}
