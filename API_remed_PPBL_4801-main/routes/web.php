<?php

use Illuminate\Support\Facades\Route;

Route::get('/', fn () => response()->json([
    'app' => 'JobFinder Kabupaten Bandung - REST API',
    'status' => 'ok',
    'base_url_api' => url('/api'),
]));
