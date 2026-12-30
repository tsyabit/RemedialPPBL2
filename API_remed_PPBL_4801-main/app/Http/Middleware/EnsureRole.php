<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class EnsureRole
{
    public function handle(Request $request, Closure $next, string $role): Response
    {
        if ($request->user()?->role !== $role) {
            $message = $role === 'admin'
                ? 'Hanya admin yang berhak melakukan aksi ini.'
                : "Hanya {$role} yang dapat melakukan aksi ini.";

            return response()->json(['message' => $message], 403);
        }

        return $next($request);
    }
}
