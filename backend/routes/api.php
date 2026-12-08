<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\MahasiswaDashboardController;
use App\Http\Controllers\Api\DosenDashboardController;
use App\Http\Controllers\Api\DailyLogController;
use App\Http\Controllers\Api\DosenLogController;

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

    // Dashboard mahasiswa
    Route::get('/mahasiswa/dashboard', [
        MahasiswaDashboardController::class,
        'index'
    ]);

    Route::get('/dosen/dashboard', [
        DosenDashboardController::class,
        'index'
    ]);

    // API laporan aktivitas mahasiswa
    Route::get('/mahasiswa/logs', [DailyLogController::class, 'index']);
    Route::post('/mahasiswa/logs', [DailyLogController::class, 'store']);
    Route::get('/mahasiswa/logs/{id}', [DailyLogController::class, 'show']);
    Route::put('/mahasiswa/logs/{id}', [DailyLogController::class, 'update']);

    // API monitoring laporan dosen
    Route::get('/dosen/logs', [DosenLogController::class, 'index']);
    Route::get('/dosen/logs/{id}', [DosenLogController::class, 'show']);
    Route::post('/dosen/logs/{id}/comments', [
        DosenLogController::class,
        'storeComment'
    ]);
});