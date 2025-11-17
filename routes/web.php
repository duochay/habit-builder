<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Web\HomeController;
use App\Http\Controllers\AuthController;

Route::any('/login', function () {
    // trả JSON cho API client, hoặc chuyển sang view nếu bạn muốn
    return response()->json(['message' => 'Unauthenticated. Use API /api/login'], 401);
})->name('login');


Route::get('/', [HomeController::class,'index']);

