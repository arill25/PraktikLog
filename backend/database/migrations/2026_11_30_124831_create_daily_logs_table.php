
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('daily_logs', function (Blueprint $table) {
            $table->id();

            $table->foreignId('assignment_id')
                ->constrained('internship_assignments')
                ->cascadeOnDelete();

            $table->date('activity_date');
            $table->string('title');
            $table->text('description');
            $table->time('start_time')->nullable();
            $table->time('end_time')->nullable();

            $table->enum('status', ['draft', 'submitted'])
                ->default('draft');

            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('daily_logs');
    }
};
