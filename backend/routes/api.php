<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\AuthController;

Route::post('/login', [AuthController::class, 'login']);

Route::middleware('auth:sanctum')->group(function () {

    // Mengambil informasi akun yang sedang login
    Route::get('/me', function (Request $request) {
        return response()->json([
            'success' => true,
            'message' => 'Data pengguna berhasil diambil.',
            'user' => $request->user(),
        ]);
    });

    // Logout pengguna
    Route::post('/logout', [AuthController::class, 'logout']);

});