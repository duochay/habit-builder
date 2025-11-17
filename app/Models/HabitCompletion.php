<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Carbon;

class HabitCompletion extends Model
{
    use HasFactory;

    protected $table = 'habit_completions';

    protected $fillable = [
        'habit_id',
        'completion_date',
        'created_at',
        'updated_at',
    ];

    protected $casts = [
        'completion_date' => 'date',
    ];

    /* ===========================
     * 🔗 Quan hệ
     * =========================== */
    public function habit()
    {
        return $this->belongsTo(Habit::class);
    }

    /* ===========================
     * 🧠 Helper: Kiểm tra xem completion có trùng ngày không
     * =========================== */
    public function isSameDate($date)
    {
        if (!$date instanceof Carbon) {
            $date = Carbon::parse($date);
        }

        return $this->completion_date->isSameDay($date);
    }

    /* ===========================
     * 🕒 Scope lọc theo ngày cụ thể
     * =========================== */
    public function scopeOnDate($query, $date)
    {
        if (!$date instanceof Carbon) {
            $date = Carbon::parse($date);
        }

        return $query->whereDate('completion_date', $date->toDateString());
    }

    /* ===========================
     * 🧾 Scope lọc trong khoảng thời gian
     * =========================== */
    public function scopeBetweenDates($query, $start, $end)
    {
        $start = Carbon::parse($start)->startOfDay();
        $end   = Carbon::parse($end)->endOfDay();

        return $query->whereBetween('completion_date', [$start, $end]);
    }

    /* ===========================
     * 🧩 Lấy thông tin chi tiết có sẵn
     * =========================== */
    public function getFormattedDateAttribute()
    {
        return $this->completion_date
            ? $this->completion_date->format('d/m/Y')
            : null;
    }
}
