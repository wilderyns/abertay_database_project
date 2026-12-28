<?php

namespace App\Controller;

use App\Form\NameType;
use App\Service\SqlService;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Routing\Attribute\Route;
use Symfony\Component\Routing\Requirement\Requirement;
use App\Form\StockMovementType;
use Doctrine\DBAL\Exception\DriverException;
use Symfony\Component\Form\FormError;

final class InventoryController extends AbstractController
{
    public function __construct(private readonly SqlService $sql) {}

    #[Route('/products', name: 'app_products', methods: ['GET'])]
    public function products(): Response
    {
        return $this->render('inventory/index.html.twig', [
            'title' => 'Products',
            'label' => 'product',
            'rows' => $this->sql->query('get_products'),
            'newRoute' => 'app_product_new',
            'editRoute' => 'app_product_edit',
            'editKey' => 'product_id',
        ]);
    }

    #[Route('/warehouses', name: 'app_warehouses', methods: ['GET'])]
    public function warehouses(): Response
    {
        return $this->render('inventory/index.html.twig', [
            'title' => 'Warehouses',
            'label' => 'warehouse',
            'rows' => $this->sql->query('get_warehouses'),
            'newRoute' => 'app_warehouse_new',
            'editRoute' => 'app_warehouse_edit',
            'editKey' => 'warehouse_id',
        ]);
    }

    #[Route('/products/new', name: 'app_product_new', methods: ['GET', 'POST'])]
    #[Route(
        '/products/{id}/edit',
        name: 'app_product_edit',
        requirements: ['id' => Requirement::UUID],
        methods: ['GET', 'POST'],
    )]
    public function product(Request $request, ?string $id = null): Response
    {
        return $this->editRecord($request, 'product', $id);
    }

    #[Route('/warehouses/new', name: 'app_warehouse_new', methods: ['GET', 'POST'])]
    #[Route(
        '/warehouses/{id}/edit',
        name: 'app_warehouse_edit',
        requirements: ['id' => Requirement::UUID],
        methods: ['GET', 'POST'],
    )]
    public function warehouse(Request $request, ?string $id = null): Response
    {
        return $this->editRecord($request, 'warehouse', $id);
    }

    #[Route('/inventory', name: 'app_inventory', methods: ['GET', 'POST'])]
    public function inventory(Request $request): Response
    {
        // Retrieve available products and warehouses.
        $products = $this->sql->query('get_products');
        $warehouses = $this->sql->query('get_warehouses');

        $productChoices = array_column($products, 'product_name', 'product_id');

        $warehouseChoices = array_column($warehouses, 'warehouse_name', 'warehouse_id');

        // Create the stock movement form.
        $form = $this->createForm(StockMovementType::class, null, [
            'products' => $productChoices,
            'warehouses' => $warehouseChoices,
        ]);

        $form->handleRequest($request);

        if ($form->isSubmitted() && $form->isValid()) {
            $data = $form->getData();

            $destination = $data['destination_id'] ?: null;

            try {
                $this->sql->action('move_stock', [
                    'action' => $data['action'],
                    'product_id' => $data['product_id'],
                    'warehouse_id' => $data['warehouse_id'],
                    'destination_id' => $destination,
                    'quantity' => $data['quantity'],
                ]);

                $message = match ($data['action']) {
                    'receive' => 'Stock received successfully.',
                    'reduce' => 'Stock quantity reduced successfully.',
                    'transfer' => 'Stock transferred successfully.',
                };

                $this->addFlash('success', $message);

                return $this->redirectToRoute('app_inventory');
            } catch (DriverException $e) {
                switch ($e->getSQLState()) {
                    case '22023':
                        $form->get('quantity')->addError(new FormError('Enter a valid whole quantity.'));
                        break;

                    case 'P1002':
                        $form
                            ->get('destination_id')
                            ->addError(
                                new FormError(
                                    'Select a different destination for transfers. Leave it empty for other operations.',
                                ),
                            );
                        break;

                    case 'P1003':
                        $form->get('product_id')->addError(new FormError('The selected product no longer exists.'));
                        break;

                    case 'P1004':
                        $form->get('quantity')->addError(new FormError('Insufficient stock at this warehouse.'));
                        break;

                    case '22003':
                        $form
                            ->get('quantity')
                            ->addError(new FormError('The resulting stock exceeds the maximum quantity.'));
                        break;

                    case '23503':
                        $form->addError(new FormError('The selected warehouse or product is unavailable.'));
                        break;

                    default:
                        throw $e;
                }
            }
        }

        return $this->render('inventory/stock.html.twig', [
            'form' => $form,
            'inventory' => $this->sql->query('get_inventory'),
            'products' => $products,
            'warehouses' => $warehouses,
        ]);
    }

    private function editRecord(Request $request, string $type, ?string $id): Response
    {
        $editing = $id !== null;
        $record = null;

        $idField = $type . '_id';
        $indexRoute = 'app_' . $type . 's';
        $editRoute = 'app_' . $type . '_edit';

        // Retrieve the existing record.
        if ($editing) {
            $record = $this->sql->single('get_' . $type, [
                $idField => $id,
            ]);

            if (!$record) {
                throw $this->createNotFoundException(ucfirst($type) . ' not found.');
            }
        }

        // Construct the shared form.
        $form = $this->createForm(NameType::class, $record, [
            'editing' => $editing,
            'name_label' => ucfirst($type) . ' name',
        ]);

        $form->handleRequest($request);

        if ($form->isSubmitted() && $form->isValid()) {
            $data = $form->getData();

            $params = [
                'name' => $data['name'],
            ];

            if ($editing) {
                $params[$idField] = $id;
                $params['version'] = $data['version'];

                $result = $this->sql->single('update_' . $type, $params);
            } else {
                $result = $this->sql->single('add_' . $type, $params);
            }

            if (!$result) {
                $this->addFlash('error', 'Record could not be saved. Please review the latest details.');

                return $this->redirectToRoute($indexRoute);
            }

            $this->addFlash(
                'success',
                ucfirst($type) . ($editing ? ' updated successfully.' : ' created successfully.'),
            );

            return $this->redirectToRoute($editRoute, [
                'id' => $result[$idField],
            ]);
        }

        return $this->render('inventory/edit.html.twig', [
            'form' => $form,
            'record' => $record,
            'editing' => $editing,
            'type' => $type,
            'indexRoute' => $indexRoute,
        ]);
    }
    #[Route(
        '/products/{id}/delete',
        name: 'app_product_delete',
        requirements: ['id' => Requirement::UUID],
        methods: ['POST'],
    )]
    public function deleteProduct(string $id, Request $request): Response
    {
        if (!$this->isCsrfTokenValid('delete_product_' . $id, $request->request->getString('_token'))) {
            throw $this->createAccessDeniedException('Invalid CSRF token.');
        }

        try {
            $this->sql->action('delete_product', [
                'product_id' => $id,
                'version' => $request->request->getString('version'),
            ]);

            $this->addFlash('success', 'Product deleted successfully.');

            return $this->redirectToRoute('app_products');
        } catch (DriverException $e) {
            $message = 'Unable to delete product.';

            if ($e->getSQLState() === 'P0001' && preg_match('/ERROR:\s+([^\r\n]+)/', $e->getMessage(), $matches)) {
                $message = $matches[1];
            }

            $this->addFlash('error', $message);

            return $this->redirectToRoute('app_product_edit', [
                'id' => $id,
            ]);
        }
    }
    #[Route(
        '/warehouses/{id}/delete',
        name: 'app_warehouse_delete',
        requirements: ['id' => Requirement::UUID],
        methods: ['POST'],
    )]
    public function deleteWarehouse(string $id, Request $request): Response
    {
        if (!$this->isCsrfTokenValid('delete_warehouse_' . $id, $request->request->getString('_token'))) {
            throw $this->createAccessDeniedException('Invalid CSRF token.');
        }

        try {
            $this->sql->action('delete_warehouse', [
                'warehouse_id' => $id,
                'version' => $request->request->getString('version'),
            ]);

            $this->addFlash('success', 'Warehouse deleted successfully.');

            return $this->redirectToRoute('app_warehouses');
        } catch (DriverException $e) {
            $message = 'Unable to delete warehouse.';

            if ($e->getSQLState() === 'P0001' && preg_match('/ERROR:\s+([^\r\n]+)/', $e->getMessage(), $matches)) {
                $message = $matches[1];
            }

            $this->addFlash('error', $message);

            return $this->redirectToRoute('app_warehouse_edit', [
                'id' => $id,
            ]);
        }
    }
}
