<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\InternshipAssignment;
use Illuminate\Http\Request;

class DosenDashboardController extends Controller
{
    public function index(Request $request)
    {
        $user = $request->user();

        // Memastikan akun yang mengakses adalah dosen
        if ($user->role !== 'dosen') {
            return response()->json([
                'success' => false,
                'message' => 'Akses hanya untuk dosen.',
            ], 403);
        }

        // Mengambil seluruh mahasiswa bimbingan dosen
        $assignments = InternshipAssignment::with([
            'student.studentProfile',
            'internship.company',
        ])
        ->withCount([
            'dailyLogs as total_logs',
            'dailyLogs as submitted_logs' => function ($query) {
                $query->where('status', 'submitted');
            },
            'dailyLogs as draft_logs' => function ($query) {
                $query->where('status', 'draft');
            },
        ])
        ->where('lecturer_id', $user->id)
        ->get();

        // Menghitung statistik mahasiswa dan laporan
        $statistics = [
            'total_students' => $assignments->count(),
            'total_logs' => $assignments->sum('total_logs'),
            'submitted_logs' => $assignments->sum('submitted_logs'),
            'draft_logs' => $assignments->sum('draft_logs'),
        ];

        // Menyusun daftar mahasiswa bimbingan
        $students = $assignments->map(function ($assignment) {
            return [
                'assignment_id' => $assignment->id,

                'student' => [
                    'name' => $assignment->student->name,
                    'email' => $assignment->student->email,
                    'profile' => $assignment->student->studentProfile,
                ],

                'internship' => [
                    'name' => $assignment->internship->name,
                    'company' => $assignment->internship->company->name,
                    'start_date' => $assignment->internship->start_date,
                    'end_date' => $assignment->internship->end_date,
                ],

                'statistics' => [
                    'total_logs' => $assignment->total_logs,
                    'submitted_logs' => $assignment->submitted_logs,
                    'draft_logs' => $assignment->draft_logs,
                ],
            ];
        });

        return response()->json([
            'success' => true,
            'message' => 'Data dashboard dosen berhasil diambil.',

            'user' => [
                'name' => $user->name,
                'email' => $user->email,
                'profile' => $user->lecturerProfile,
            ],

            'statistics' => $statistics,
            'students' => $students,
        ]);
    }
}
