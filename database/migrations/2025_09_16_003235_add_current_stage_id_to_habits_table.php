<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('habits', function (Blueprint $table) {
            // Thêm cột 'current_stage_id' sau cột 'longest_streak'
            $table->unsignedBigInteger('current_stage_id')->nullable()->after('longest_streak');
        });
    }

    public function down(): void
    {
        Schema::table('habits', function (Blueprint $table) {
            // Xóa cột khi rollback
            $table->dropColumn('current_stage_id');
        });
    }
};