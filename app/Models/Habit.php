<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Carbon;

class Habit extends Model
{
    use HasFactory;

    protected $table = 'habits';

    protected $fillable = [
        'user_id',
        'ten_thoi_quen',
        'mo_ta',
        'diem',
        'so_ngay_lien_tiep',
        'longest_streak',
        'current_stage_id',
        'repeat_type',
        'repeat_day',
        'repeat_days',
        'month_days',
        'time_of_day',
        'reminder',
        'start_date',
        'end_date',
    ];

    protected $casts = [
        'reminder'     => 'boolean',
        'repeat_days'  => 'array',
        'month_days'   => 'array',
    ];

    /* ===========================
     * 🔗 Quan hệ
     * =========================== */
    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function completions()
    {
        return $this->hasMany(HabitCompletion::class);
    }

    public function gamificationElement()
    {
        return $this->belongsTo(GamificationElement::class, 'current_stage_id');
    }

    /* ===========================
     * 🧠 Helper: Kiểm tra thói quen có áp dụng cho ngày cụ thể không
     * =========================== */
    public function appliesToDate($selectedDate)
    {
        if (!$selectedDate instanceof Carbon) {
            $selectedDate = Carbon::parse($selectedDate);
        }

        switch ($this->repeat_type) {
            case 'daily':
                return true;

            case 'weekly':
                // CN=0, T2=1,...T7=6
                $dayOfWeek = $selectedDate->dayOfWeek % 7;
                $days = is_array($this->repeat_days) ? $this->repeat_days : [];
                return in_array($dayOfWeek, $days);

            case 'monthly':
                $day = $selectedDate->day;
                $monthDays = is_array($this->month_days) ? $this->month_days : [];
                return in_array($day, $monthDays);

            default:
                return false;
        }
    }

    /* ===========================
     * 🎯 Tự động encode/decode JSON
     * =========================== */
    public function setRepeatDaysAttribute($value)
    {
        $this->attributes['repeat_days'] = is_array($value)
            ? json_encode($value)
            : $value;
    }

    public function setMonthDaysAttribute($value)
    {
        $this->attributes['month_days'] = is_array($value)
            ? json_encode($value)
            : $value;
    }

    public function getRepeatDaysAttribute($value)
    {
        return $value ? json_decode($value, true) : [];
    }

    public function getMonthDaysAttribute($value)
    {
        return $value ? json_decode($value, true) : [];
    }
}
