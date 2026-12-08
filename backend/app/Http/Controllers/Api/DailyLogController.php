<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\DailyLog;
use App\Models\InternshipAssignment;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;

class DailyLogController extends Controller
{
    // Memastikan pengguna adalah mahasiswa
    private function checkMahasiswa(Request $request)
    {
        if ($request->user()->role !== 'mahasiswa') {
            return response()->json([
                'success' => false,
                'message' => 'Akses hanya untuk mahasiswa.',
            ], 403);
        }

        return null;
    }

    // Mengambil riwayat laporan mahasiswa
    public function index(Request $request)
    {
        if ($error = $this->checkMahasiswa($request)) {
            return $error;
        }

        $logs = DailyLog::with([
            'attachments',
            'comments.lecturer',
        ])
        ->whereHas('assignment', function ($query) use ($request) {
            $query->where('student_id', $request->user()->id);
        })
        ->orderByDesc('activity_date')
        ->orderByDesc('created_at')
        ->get();

        return response()->json([
            'success' => true,
            'message' => 'Riwayat aktivitas berhasil diambil.',
            'data' => $logs,
        ]);
    }
   
    // Membuat laporan aktivitas baru beserta lampirannya
    public function store(Request $request)
    {
        if ($error = $this->checkMahasiswa($request)) {
            return $error;
        }

        $validated = $request->validate([
            'activity_date' => 'required|date',
            'title' => 'required|string|max:255',
            'description' => 'required|string',
            'start_time' => 'nullable|date_format:H:i',
            'end_time' => 'nullable|date_format:H:i',
            'status' => 'required|in:draft,submitted',

            // Validasi lampiran
            'attachments' => 'nullable|array|max:5',
            'attachments.*' => 'file|mimes:jpg,jpeg,png,pdf|max:5120',
        ]);

        if (
            !empty($validated['start_time']) &&
            !empty($validated['end_time']) &&
            $validated['end_time'] <= $validated['start_time']
        ) {
            return response()->json([
                'success' => false,
                'message' => 'Waktu selesai harus setelah waktu mulai.',
            ], 422);
        }

        $assignment = InternshipAssignment::where(
            'student_id',
            $request->user()->id
        )->first();

        if (!$assignment) {
            return response()->json([
                'success' => false,
                'message' => 'Penempatan magang belum tersedia.',
            ], 404);
        }

        // Pisahkan data lampiran dari data laporan
        $files = $request->file('attachments', []);
        unset($validated['attachments']);

        // Menyimpan file dan data laporan
        $storedPaths = [];

        try {
            $log = DB::transaction(function () use (
                $validated,
                $assignment,
                $files,
                &$storedPaths
            ) {
                $log = DailyLog::create([
                    ...$validated,
                    'assignment_id' => $assignment->id,
                ]);

                foreach ($files as $file) {
                    $path = $file->store('attachments', 'public');

                    $storedPaths[] = $path;

                    $log->attachments()->create([
                        'file_name' => $file->getClientOriginalName(),
                        'file_path' => $path,
                        'file_type' => $file->getMimeType(),
                        'file_size' => $file->getSize(),
                    ]);
                }

                return $log->load('attachments');
            });
        } catch (\Throwable $e) {
            // Hapus file jika transaksi database gagal
            Storage::disk('public')->delete($storedPaths);

            throw $e;
        }

        return response()->json([
            'success' => true,
            'message' => $validated['status'] === 'draft'
                ? 'Laporan berhasil disimpan sebagai draft.'
                : 'Laporan berhasil dikirim.',
            'data' => $log,
        ], 201);
    }

    // Melihat detail laporan
    public function show(Request $request, $id)
    {
        if ($error = $this->checkMahasiswa($request)) {
            return $error;
        }

        $log = DailyLog::with([
            'attachments',
            'comments.lecturer',
        ])
        ->whereHas('assignment', function ($query) use ($request) {
            $query->where('student_id', $request->user()->id);
        })
        ->find($id);

        if (!$log) {
            return response()->json([
                'success' => false,
                'message' => 'Laporan tidak ditemukan.',
            ], 404);
        }

        return response()->json([
            'success' => true,
            'message' => 'Detail laporan berhasil diambil.',
            'data' => $log,
        ]);
    }

    // Mengubah laporan yang masih berstatus draft
    public function update(Request $request, $id)
    {
        if ($error = $this->checkMahasiswa($request)) {
            return $error;
        }

        $log = DailyLog::whereHas('assignment', function ($query) use ($request) {
            $query->where('student_id', $request->user()->id);
        })->find($id);

        if (!$log) {
            return response()->json([
                'success' => false,
                'message' => 'Laporan tidak ditemukan.',
            ], 404);
        }

        if ($log->status !== 'draft') {
            return response()->json([
                'success' => false,
                'message' => 'Laporan yang sudah dikirim tidak dapat diubah.',
            ], 403);
        }

        $validated = $request->validate([
            'activity_date' => 'sometimes|required|date',
            'title' => 'sometimes|required|string|max:255',
            'description' => 'sometimes|required|string',
            'start_time' => 'sometimes|nullable|date_format:H:i',
            'end_time' => 'sometimes|nullable|date_format:H:i',
            'status' => 'sometimes|required|in:draft,submitted',
        ]);

        $startTime = $validated['start_time'] ?? $log->start_time;
        $endTime = $validated['end_time'] ?? $log->end_time;

        if (
            $startTime &&
            $endTime &&
            $endTime <= $startTime
        ) {
            return response()->json([
                'success' => false,
                'message' => 'Waktu selesai harus setelah waktu mulai.',
            ], 422);
        }

        $log->update($validated);

        return response()->json([
            'success' => true,
            'message' => $log->status === 'submitted'
                ? 'Laporan berhasil dikirim.'
                : 'Draft laporan berhasil diperbarui.',
            'data' => $log->fresh(),
        ]);
    }
}
