<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\InternshipAssignment;
use Illuminate\Http\Request;

class MahasiswaDashboardController extends Controller
{
    public function index(Request $request)
    {
        $user = $request->user();

        // Memastikan akun yang mengakses adalah mahasiswa
        if ($user->role !== 'mahasiswa') {
            return response()->json([
                'success' => false,
                'message' => 'Akses hanya untuk mahasiswa.',
            ], 403);
        }

        // Mengambil data penempatan magang mahasiswa
        $assignment = InternshipAssignment::with([
            'student.studentProfile',
            'lecturer.lecturerProfile',
            'internship.company',
        ])
        ->withCount([
            'dailyLogs as total_logs',
            'dailyLogs as draft_logs' => function ($query) {
                $query->where('status', 'draft');
            },
            'dailyLogs as submitted_logs' => function ($query) {
                $query->where('status', 'submitted');
            },
        ])
        ->where('student_id', $user->id)
        ->first();

        // Jika mahasiswa belum memiliki penempatan magang
        if (!$assignment) {
            return response()->json([
                'success' => true,
                'message' => 'Data penempatan magang belum tersedia.',
                'user' => [
                    'name' => $user->name,
                    'email' => $user->email,
                    'profile' => $user->studentProfile,
                ],
                'assignment' => null,
                'statistics' => [
                    'total_logs' => 0,
                    'draft_logs' => 0,
                    'submitted_logs' => 0,
                ],
            ]);
        }

        return response()->json([
            'success' => true,
            'message' => 'Data dashboard mahasiswa berhasil diambil.',

            'user' => [
                'name' => $user->name,
                'email' => $user->email,
                'profile' => $user->studentProfile,
            ],

            'assignment' => [
                'id' => $assignment->id,

                'internship' => [
                    'name' => $assignment->internship->name,
                    'description' => $assignment->internship->description,
                    'start_date' => $assignment->internship->start_date,
                    'end_date' => $assignment->internship->end_date,

                    'company' => $assignment->internship->company,
                ],

                'lecturer' => [
                    'name' => $assignment->lecturer->name,
                    'email' => $assignment->lecturer->email,
                    'profile' => $assignment->lecturer->lecturerProfile,
                ],
            ],

            'statistics' => [
                'total_logs' => $assignment->total_logs,
                'draft_logs' => $assignment->draft_logs,
                'submitted_logs' => $assignment->submitted_logs,
            ],
        ]);
    }
}
