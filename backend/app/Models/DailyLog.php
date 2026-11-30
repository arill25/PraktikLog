<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class DailyLog extends Model
{
    use HasFactory;

    protected $fillable = [
        'assignment_id',
        'activity_date',
        'title',
        'description',
        'start_time',
        'end_time',
        'status',
    ];

    protected function casts(): array
    {
        return [
            'activity_date' => 'date',
        ];
    }

    // Laporan dimiliki oleh satu penempatan magang
    public function assignment(): BelongsTo
    {
        return $this->belongsTo(
            InternshipAssignment::class,
            'assignment_id'
        );
    }

    // Satu laporan dapat memiliki banyak lampiran
    public function attachments(): HasMany
    {
        return $this->hasMany(LogAttachment::class);
    }

    // Satu laporan dapat memiliki banyak komentar dosen
    public function comments(): HasMany
    {
        return $this->hasMany(LogComment::class);
    }
}
