<?php

namespace App\Console;

use Illuminate\Console\Scheduling\Schedule;
use Illuminate\Foundation\Console\Kernel as ConsoleKernel;

class Kernel extends ConsoleKernel
{
    /**
     * Đăng ký lịch chạy tự động
     */
    protected function schedule(Schedule $schedule)
    {
        // Chạy lệnh gửi thông báo nhắc nhở mỗi tối 21:00
        $schedule->command('habits:notify')->dailyAt('21:00');

        // (Tùy chọn) Gửi tổng hợp thói quen chưa hoàn thành vào 00:00
        // $schedule->command('habits:notify-summary')->dailyAt('00:00');
    }

    /**
     * Đăng ký command (tự động load từ app/Console/Commands)
     */
    protected function commands()
    {
        $this->load(__DIR__ . '/Commands');
    }
}
