<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\DailyLog;
use Illuminate\Http\Request;

class DosenLogController extends Controller
{
    // Memastikan akun yang mengakses adalah dosen
    private function checkDosen(Request $request)
    {
        if ($request->user()->role !== 'dosen') {
            return response()->json([
                'success' => false,
                'message' => 'Akses hanya untuk dosen.',
            ], 403);
        }

        return null;
    }

    // Mengambil laporan terkirim dari mahasiswa bimbingan
    public function index(Request $request)
    {
        if ($error = $this->checkDosen($request)) {
            return $error;
        }

        $logs = DailyLog::with([
            'assignment.student.studentProfile',
            'assignment.internship.company',
            'comments.lecturer',
            'attachments',
        ])
        ->where('status', 'submitted')
        ->whereHas('assignment', function ($query) use ($request) {
            $query->where('lecturer_id', $request->user()->id);
        })
        ->orderByDesc('activity_date')
        ->orderByDesc('created_at')
        ->get();

        return response()->json([
            'success' => true,
            'message' => 'Daftar laporan berhasil diambil.',
            'data' => $logs,
        ]);
    }

    // Mengambil detail laporan
    public function show(Request $request, $id)
    {
        if ($error = $this->checkDosen($request)) {
            return $error;
        }

        $log = DailyLog::with([
            'assignment.student.studentProfile',
            'assignment.internship.company',
            'comments.lecturer',
            'attachments',
        ])
        ->where('status', 'submitted')
        ->whereHas('assignment', function ($query) use ($request) {
            $query->where('lecturer_id', $request->user()->id);
        })
        ->find($id);

        if (!$log) {
            return response()->json([
                'success' => false,
                'message' => 'Laporan tidak ditemukan atau bukan mahasiswa bimbingan Anda.',
            ], 404);
        }

        return response()->json([
            'success' => true,
            'message' => 'Detail laporan berhasil diambil.',
            'data' => $log,
        ]);
    }

    // Memberikan komentar pada laporan
    public function storeComment(Request $request, $id)
    {
        if ($error = $this->checkDosen($request)) {
            return $error;
        }

        $validated = $request->validate([
            'comment' => 'required|string',
        ]);

        $log = DailyLog::where('status', 'submitted')
            ->whereHas('assignment', function ($query) use ($request) {
                $query->where('lecturer_id', $request->user()->id);
            })
            ->find($id);

        if (!$log) {
            return response()->json([
                'success' => false,
                'message' => 'Laporan tidak ditemukan atau tidak dapat diakses.',
            ], 404);
        }

        $comment = $log->comments()->create([
            'lecturer_id' => $request->user()->id,
            'comment' => $validated['comment'],
        ]);

        $comment->load('lecturer');

        return response()->json([
            'success' => true,
            'message' => 'Komentar berhasil dikirim.',
            'data' => $comment,
        ], 201);
    }
}
