<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Notification extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'habit_id',
        'message',
        'scheduled_time',
        'is_read',
    ];

    public $timestamps = true;

    /**
     * Quan hệ: Notification thuộc về 1 User
     */
    public function user()
    {
        return $this->belongsTo(User::class);
    }

    /**
     * Quan hệ: Notification có thể liên kết với 1 Habit
     */
    public function habit()
    {
        return $this->belongsTo(Habit::class);
    }
}
