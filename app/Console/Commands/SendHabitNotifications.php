<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use App\Models\User;
use App\Models\Habit;
use App\Models\Notification;
use Carbon\Carbon;
use Illuminate\Support\Facades\Log;

class SendHabitNotifications extends Command
{
    protected $signature = 'habits:notify';
    protected $description = 'Tự động gửi thông báo nhắc nhở thói quen chưa hoàn thành';

    public function handle()
    {
        $now = Carbon::now();
        $today = Carbon::today();

        Log::info('⏰ Running habit notification check at ' . $now->toDateTimeString());

        $users = User::with(['habits.completions'])->get();

        foreach ($users as $user) {
            $pendingHabits = $user->habits->filter(function ($habit) use ($today) {
                if (!$habit->reminder) return false; // chỉ gửi nếu bật nhắc nhở
                $completedToday = $habit->completions->where('completion_date', $today->toDateString())->isNotEmpty();
                return !$completedToday;
            });

            if ($pendingHabits->isNotEmpty()) {
                $habitNames = $pendingHabits->pluck('ten_thoi_quen')->implode(', ');

                Notification::create([
                    'user_id' => $user->id,
                    'habit_id' => null,
                    'message' => "⏰ Bạn còn chưa hoàn thành: $habitNames",
                    'scheduled_time' => $now,
                    'is_read' => false,
                    'created_at' => $now,
                ]);

                Log::info("📨 Notification sent to user {$user->id} for {$pendingHabits->count()} habits.");
            }
        }

        $this->info('✅ Habit notifications created successfully.');
    }
}
