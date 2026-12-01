<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Validation\ValidationException;

class AuthController extends Controller
{
    // Proses login mahasiswa dan dosen
    public function login(Request $request)
    {
        $credentials = $request->validate([
            'email' => ['required', 'email'],
            'password' => ['required', 'string'],
        ]);

        if (!Auth::attempt($credentials)) {
            throw ValidationException::withMessages([
                'email' => ['Email atau password yang dimasukkan salah.'],
            ]);
        }

        $user = $request->user();

        if (!in_array($user->role, ['mahasiswa', 'dosen'])) {
            Auth::logout();

            return response()->json([
                'success' => false,
                'message' => 'Role pengguna tidak valid.',
            ], 403);
        }

        // Hapus token lama untuk perangkat ini sebelum membuat token baru
        $user->tokens()->delete();

        $token = $user->createToken('praktiklog-token')->plainTextToken;

        return response()->json([
            'success' => true,
            'message' => 'Login berhasil.',
            'token' => $token,
            'user' => [
                'id' => $user->id,
                'name' => $user->name,
                'email' => $user->email,
                'role' => $user->role,
            ],
        ]);
    }

    // Proses logout
    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json([
            'success' => true,
            'message' => 'Logout berhasil.',
        ]);
    }
}
