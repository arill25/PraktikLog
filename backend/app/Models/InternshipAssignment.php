<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class InternshipAssignment extends Model
{
    use HasFactory;

    protected $fillable = [
        'student_id',
        'lecturer_id',
        'internship_id',
    ];

    // Mahasiswa yang mengikuti program magang
    public function student(): BelongsTo
    {
        return $this->belongsTo(User::class, 'student_id');
    }

    // Dosen pembimbing mahasiswa
    public function lecturer(): BelongsTo
    {
        return $this->belongsTo(User::class, 'lecturer_id');
    }

    // Program magang yang diikuti
    public function internship(): BelongsTo
    {
        return $this->belongsTo(Internship::class);
    }

    // Daftar laporan aktivitas mahasiswa
    public function dailyLogs(): HasMany
    {
        return $this->hasMany(DailyLog::class, 'assignment_id');
    }
}
