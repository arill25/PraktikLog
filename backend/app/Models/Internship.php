<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Internship extends Model
{
    use HasFactory;

    protected $fillable = [
        'company_id',
        'name',
        'description',
        'start_date',
        'end_date',
    ];

    // Program magang dimiliki oleh satu perusahaan
    public function company(): BelongsTo
    {
        return $this->belongsTo(Company::class);
    }

    // Satu program magang dapat memiliki banyak penempatan
    public function assignments(): HasMany
    {
        return $this->hasMany(InternshipAssignment::class);
    }
}
