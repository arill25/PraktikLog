<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class LogComment extends Model
{
    use HasFactory;

    protected $fillable = [
        'daily_log_id',
        'lecturer_id',
        'comment',
    ];

    // Komentar terhubung dengan satu laporan harian
    public function dailyLog(): BelongsTo
    {
        return $this->belongsTo(DailyLog::class);
    }

    // Mengetahui dosen yang memberikan komentar
    public function lecturer(): BelongsTo
    {
        return $this->belongsTo(User::class, 'lecturer_id');
    }
}
