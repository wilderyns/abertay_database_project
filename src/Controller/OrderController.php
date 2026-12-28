<?php

namespace App\Controller;

use App\Form\OrderType;
use App\Service\SqlService;
use Doctrine\DBAL\Exception\DriverException;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\Form\FormError;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Routing\Attribute\Route;
use Symfony\Component\Routing\Requirement\Requirement;

#[Route('/orders')]
final class OrderController extends AbstractController
{
    public function __construct(private readonly SqlService $sql) {}

    #[Route('', name: 'app_orders', methods: ['GET'])]
    public function index(): Response
    {
        return $this->render('orders/index.html.twig', [
            'orders' => $this->sql->query('get_orders'),
        ]);
    }

    #[Route('/new', name: 'app_order_new', methods: ['GET', 'POST'])]
    public function new(Request $request): Response
    {
        $customers = $this->sql->query('get_customers');
        $products = $this->sql->query('get_products');

        $customerChoices = [];

        foreach ($customers as $customer) {
            $customerChoices[$customer['customer_id']] = sprintf(
                '%s %s (%s)',
                $customer['first_name'],
                $customer['last_name'],
                $customer['salesperson'],
            );
        }

        $form = $this->createForm(
            OrderType::class,
            ['order_date' => date('Y-m-d')],
            [
                'customers' => $customerChoices,
                'products' => $products,
            ],
        );

        $form->handleRequest($request);

        if ($form->isSubmitted() && $form->isValid()) {
            $data = $form->getData();

            $items = [];

            // Collect products with a positive quantity.
            foreach ($products as $product) {
                $productId = $product['product_id'];
                $quantity = $data['quantity_' . $productId] ?? null;

                if ($quantity !== null && (int) $quantity > 0) {
                    $items[$productId] = (int) $quantity;
                }
            }

            try {
                $this->sql->action('create_order', [
                    'customer_id' => $data['customer_id'],
                    'order_date' => $data['order_date'],
                    'products' => json_encode((object) $items, JSON_THROW_ON_ERROR),
                ]);

                $this->addFlash('success', 'Order created successfully.');

                return $this->redirectToRoute('app_orders');
            } catch (DriverException $e) {
                switch ($e->getSQLState()) {
                    case 'P2001':
                        $form->addError(new FormError('Select at least one product.'));
                        break;

                    case 'P2002':
                        $form->addError(new FormError('One or more quantities are invalid.'));
                        break;

                    case '23503':
                        $form->addError(new FormError('A selected customer or product is unavailable.'));
                        break;

                    default:
                        throw $e;
                }
            }
        }

        return $this->render('orders/new.html.twig', [
            'form' => $form,
            'products' => $products,
            'customers' => $customers,
        ]);
    }

    #[Route('/{id}', name: 'app_order_view', requirements: ['id' => Requirement::UUID], methods: ['GET'])]
    public function view(string $id): Response
    {
        $order = $this->sql->single('get_order', [
            'order_id' => $id,
        ]);

        if (!$order) {
            throw $this->createNotFoundException('Order not found.');
        }

        $items = $this->sql->query('get_order_items', [
            'order_id' => $id,
        ]);

        return $this->render('orders/view.html.twig', [
            'order' => $order,
            'items' => $items,
        ]);
    }

    /**
     * Delete an order and its associated products.
     */
    #[Route('/{id}/delete', name: 'app_order_delete', requirements: ['id' => Requirement::UUID], methods: ['POST'])]
    public function delete(string $id, Request $request): Response
    {
        if (!$this->isCsrfTokenValid('delete_order_' . $id, $request->request->getString('_token'))) {
            throw $this->createAccessDeniedException('Invalid CSRF token.');
        }

        try {
            $this->sql->action('delete_order', [
                'order_id' => $id,
                'version' => $request->request->getString('version'),
            ]);

            $this->addFlash('success', 'Order deleted successfully.');

            return $this->redirectToRoute('app_orders');
        } catch (DriverException $e) {
            $message = 'Unable to delete order.';

            if ($e->getSQLState() === 'P0001' && preg_match('/ERROR:\s+([^\r\n]+)/', $e->getMessage(), $matches)) {
                $message = $matches[1];
            }

            $this->addFlash('error', $message);

            return $this->redirectToRoute('app_orders');
        }
    }
}
