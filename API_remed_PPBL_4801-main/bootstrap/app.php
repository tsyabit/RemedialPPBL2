<?php

use App\Http\Middleware\EnsureRole;
use Illuminate\Auth\AuthenticationException;
use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;
use Illuminate\Http\Request;
use Symfony\Component\HttpKernel\Exception\MethodNotAllowedHttpException;
use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__.'/../routes/web.php',
        api: __DIR__.'/../routes/api.php',
        commands: __DIR__.'/../routes/console.php',
        health: '/up',
    )
    ->withMiddleware(function (Middleware $middleware): void {
        $middleware->alias(['role' => EnsureRole::class]);
    })
    ->withExceptions(function (Exceptions $exceptions): void {
        $exceptions->shouldRenderJsonWhen(fn (Request $request, Throwable $e) => true);

        $exceptions->render(function (AuthenticationException $e, Request $request) {
            return response()->json(['message' => 'Sesi habis atau token tidak valid. Silakan login kembali.'], 401);
        });

        $exceptions->render(function (NotFoundHttpException $e, Request $request) {
            $notFoundModel = $e->getPrevious() instanceof \Illuminate\Database\Eloquent\ModelNotFoundException;

            return response()->json([
                'message' => $notFoundModel ? 'Data tidak ditemukan.' : 'Endpoint tidak ditemukan.',
            ], 404);
        });

        $exceptions->render(function (MethodNotAllowedHttpException $e, Request $request) {
            return response()->json(['message' => 'Metode HTTP tidak diizinkan untuk endpoint ini.'], 405);
        });
    })->create();
