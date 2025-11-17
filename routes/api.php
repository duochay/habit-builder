<?php

use Illuminate\Support\Facades\Route;
use Illuminate\Http\Request;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\HabitController;
use App\Http\Controllers\AchievementController;
use App\Http\Controllers\NotificationController;
use App\Http\Controllers\StatsController;

/*
|--------------------------------------------------------------------------
| API Routes
|--------------------------------------------------------------------------
|
| Tất cả route trong nhóm "auth:sanctum" yêu cầu người dùng đăng nhập.
| Cấu trúc được chia nhóm rõ ràng theo chức năng để dễ mở rộng.
|
*/

// =====================
// AUTHENTICATION
// =====================
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);

Route::middleware('auth:sanctum')->group(function () {

    // =====================
    // USER
    // =====================
    Route::get('/user', fn (Request $request) => response()->json(['user' => $request->user()]));
    Route::put('/user', [AuthController::class, 'update']);
    Route::post('/logout', [AuthController::class, 'logout']);

    // =====================
    // HABITS
    // =====================
    Route::get('/habits', [HabitController::class, 'index']);          
    Route::post('/habits', [HabitController::class, 'store']);         
    Route::put('/habits/{id}', [HabitController::class, 'update']);    
    Route::delete('/habits/{id}', [HabitController::class, 'destroy']); 
    Route::post('/habits/{id}/complete', [HabitController::class, 'complete']); 

    // =====================
    // HABIT LOGS (Lịch sử thực hiện)
    // =====================
    Route::get('/habits/{id}/logs', [HabitController::class, 'logs']); 
    Route::post('/habit-logs', [HabitController::class, 'logHabit']);
    Route::post('/habits/{id}/logs', [HabitController::class, 'addLog']); 
    Route::delete('/habits/logs/{log_id}', [HabitController::class, 'deleteLog']); 

    // =====================
    // ACHIEVEMENTS (Thành tựu)
    // =====================
    Route::get('/achievements', [AchievementController::class, 'index']); 

    // =====================
    // STATISTICS (Thống kê tiến độ)
    // =====================
    Route::get('/stats', [StatsController::class, 'index']); 

    // =====================
    // NOTIFICATIONS (Thông báo / Nhắc nhở)
    // =====================
    Route::get('/notifications', [NotificationController::class, 'index']);   // ✅ Lấy danh sách
    Route::post('/notifications', [NotificationController::class, 'store']);  // ✅ Tạo thông báo
    Route::put('/notifications/{id}/read', [NotificationController::class, 'markAsRead']); // ✅ Đánh dấu đã đọc
    Route::delete('/notifications/{id}', [NotificationController::class, 'destroy']); // ✅ Xóa
});
