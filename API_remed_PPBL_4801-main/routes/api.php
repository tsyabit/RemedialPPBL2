<?php

use App\Http\Controllers\AuthController;
use App\Http\Controllers\LowonganController;
use App\Http\Controllers\LamaranController;
use Illuminate\Support\Facades\Route;

Route::post('register', [AuthController::class, 'register']);
Route::post('login', [AuthController::class, 'login']);

Route::get('lowongan', [LowonganController::class, 'index']);
Route::get('lowongan/{id}', [LowonganController::class, 'show'])->whereNumber('id');

Route::middleware('auth:sanctum')->group(function () {
    Route::post('logout', [AuthController::class, 'logout']);
    Route::get('me', [AuthController::class, 'me']);

    Route::middleware('role:admin')->group(function () {
        Route::post('lowongan', [LowonganController::class, 'store']);
        Route::patch('lowongan/{id}', [LowonganController::class, 'update'])->whereNumber('id');
        Route::delete('lowongan/{id}', [LowonganController::class, 'destroy'])->whereNumber('id');
    });

    Route::get('lamaran', [LamaranController::class, 'index']);
    Route::post('lamaran', [LamaranController::class, 'store'])->middleware('role:pelamar');
    Route::match(['POST', 'PATCH'], 'lamaran/{id}', [LamaranController::class, 'update'])->whereNumber('id');
    Route::delete('lamaran/{id}', [LamaranController::class, 'destroy'])->whereNumber('id');
});
