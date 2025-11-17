<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
         Schema::create('habits', function (Blueprint $table) {
        $table->id();
        $table->foreignId('user_id')->constrained()->onDelete('cascade');
        $table->string('ten_thoi_quen');
        $table->text('mo_ta')->nullable();
        $table->integer('diem')->default(0);
        $table->integer('so_ngay_lien_tiep')->default(0);
        $table->integer('longest_streak')->default(0);
        $table->timestamps();  
    });

    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('habits');
    }
};
