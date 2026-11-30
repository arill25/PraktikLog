<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class LogAttachment extends Model
{
    use HasFactory;

    protected $fillable = [
        'daily_log_id',
        'file_name',
        'file_path',
        'file_type',
        'file_size',
    ];

    // Lampiran dimiliki oleh satu laporan harian
    public function dailyLog(): BelongsTo
    {
        return $this->belongsTo(DailyLog::class);
    }
}
