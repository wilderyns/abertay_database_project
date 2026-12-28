<?php

namespace App\Controller;

use App\Service\SqlService;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Routing\Attribute\Route;

final class HealthController extends AbstractController
{
    #[Route('/', name: 'app_home', methods: ['GET'])]
    public function home(): Response
    {
        return $this->redirectToRoute('app_health');
    }

    #[Route('/health', name: 'app_health', methods: ['GET'])]
    public function index(SqlService $sql): Response
    {
        return $this->render('health/index.html.twig', [
            'status' => $sql->single('get_database_status'),
        ]);
    }
}
