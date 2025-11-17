<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable;

    /**
     * Các trường có thể gán hàng loạt.
     *
     * @var array<int, string>
     */
    protected $fillable = [
        'name',
        'email',
        'password',
        'total_points',
        'profile_picture_url',
    ];

    /**
     * Các trường ẩn khi trả về JSON.
     *
     * @var array<int, string>
     */
    protected $hidden = [
        'password',
        'remember_token',
    ];

    /**
     * Kiểu dữ liệu của các trường.
     *
     * @var array<string, string>
     */
    protected $casts = [
        'email_verified_at' => 'datetime',
    ];

    /**
     * Quan hệ: User có nhiều Habit.
     */
    public function habits()
    {
        return $this->hasMany(Habit::class);
    }

    /**
     * Quan hệ: User có nhiều Achievement thông qua bảng trung gian user_achievements.
     */
    public function achievements()
    {
        return $this->belongsToMany(
            Achievement::class,
            'user_achievements',
            'user_id',
            'achievement_id'
        )->withPivot('unlocked_at');
    }

    /**
     * Quan hệ: User có nhiều Token (dùng Sanctum).
     */
    

    /**
     * Mutator: Hash mật khẩu tự động khi set.
     */
    public function setPasswordAttribute($value)
    {
        if (!empty($value)) {
            $this->attributes['password'] = bcrypt($value);
        }
    }

    /**
     * Accessor: Nếu không có avatar thì trả về avatar mặc định.
     */
    public function getProfilePictureUrlAttribute($value)
    {
        return $value ?? asset('images/default-avatar.png');
    }
}
