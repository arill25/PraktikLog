<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable;

    /**
     * The attributes that are mass assignable.
     */
    protected $fillable = [
        'name',
        'email',
        'password',
        'role',
    ];

    /**
     * The attributes that should be hidden for serialization.
     */
    protected $hidden = [
        'password',
        'remember_token',
    ];

    /**
     * Get the attributes that should be cast.
     */
    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'password' => 'hashed',
        ];
    }

    // Relasi ke profil mahasiswa
    public function studentProfile(): HasOne
    {
        return $this->hasOne(StudentProfile::class);
    }

    // Relasi ke profil dosen
    public function lecturerProfile(): HasOne
    {
        return $this->hasOne(LecturerProfile::class);
    }

    // Relasi sebagai mahasiswa dalam penempatan magang
    public function studentAssignments(): HasMany
    {
        return $this->hasMany(InternshipAssignment::class, 'student_id');
    }

    // Relasi sebagai dosen pembimbing
    public function lecturerAssignments(): HasMany
    {
        return $this->hasMany(InternshipAssignment::class, 'lecturer_id');
    }

    // Relasi komentar yang diberikan dosen
    public function logComments(): HasMany
    {
        return $this->hasMany(LogComment::class, 'lecturer_id');
    }
}