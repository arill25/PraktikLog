<?php

use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return view('welcome');
});

use Illuminate\Support\Facades\Storage;

Route::get('/media/{filename}', function ($filename) {
    $filename = basename($filename);
    $path = 'attachments/' . $filename;

    if (!Storage::disk('public')->exists($path)) {
        abort(404, 'File lampiran tidak ditemukan.');
    }

    return response()->file(
        Storage::disk('public')->path($path),
        [
            'Access-Control-Allow-Origin' => '*',
            'Access-Control-Allow-Methods' => 'GET, OPTIONS',
            'Cache-Control' => 'public, max-age=3600',
        ]
    );
})->where('filename', '[^/]+');

