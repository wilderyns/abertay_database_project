<?php

namespace App\Controller;

use App\Service\ScriptService;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Routing\Attribute\Route;

final class ScriptController extends AbstractController
{
    #[Route('/scripts', name: 'app_scripts', methods: ['GET'])]
    public function index(): Response
    {
        return $this->render('scripts/index.html.twig', [
            'scripts' => ScriptService::SCRIPTS,
        ]);
    }

    #[Route('/scripts/{name}', name: 'app_scripts_run', methods: ['POST'])]
    public function run(string $name, Request $request, ScriptService $scripts): Response
    {
        if (!isset(ScriptService::SCRIPTS[$name])) {
            throw $this->createNotFoundException('Unknown script.');
        }

        if (!$this->isCsrfTokenValid('run_' . $name, $request->request->get('_token'))) {
            throw $this->createAccessDeniedException('Invalid CSRF token.');
        }

        if (ScriptService::SCRIPTS[$name]['destructive'] && $request->request->get('confirm') !== 'yes') {
            $this->addFlash('error', 'Please confirm the destructive operation.');

            return $this->redirectToRoute('app_scripts');
        }

        $result = $scripts->run($name);

        $this->addFlash('script_result', $result);

        return $this->redirectToRoute('app_scripts');
    }
}
