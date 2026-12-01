<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\User;
use Illuminate\Support\Facades\Hash;

class UserSeeder extends Seeder
{
    public function run(): void
    {
        // Akun mahasiswa untuk pengujian
        $mahasiswa = User::updateOrCreate(
            ['email' => 'mahasiswa@praktiklog.test'],
            [
                'name' => 'Mahasiswa PraktikLog',
                'password' => Hash::make('mahasiswa123'),
                'role' => 'mahasiswa',
            ]
        );

        // Profil mahasiswa
        $mahasiswa->studentProfile()->updateOrCreate(
            ['user_id' => $mahasiswa->id],
            [
                'nim' => '230001',
                'program_studi' => 'Informatika',
                'fakultas' => 'Teknik',
            ]
        );

        // Akun dosen untuk pengujian
        $dosen = User::updateOrCreate(
            ['email' => 'dosen@praktiklog.test'],
            [
                'name' => 'Dosen PraktikLog',
                'password' => Hash::make('dosen123'),
                'role' => 'dosen',
            ]
        );

        // Profil dosen
        $dosen->lecturerProfile()->updateOrCreate(
            ['user_id' => $dosen->id],
            [
                'nidn' => '0012345678',
                'program_studi' => 'Informatika',
                'fakultas' => 'Teknik',
            ]
        );
    }
}
