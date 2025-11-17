<?php

namespace App\Http\Controllers;

use App\Models\Habit;
use App\Models\HabitCompletion;
use App\Models\GamificationElement;
use App\Models\Achievement;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Log;

class HabitController extends Controller
{
    /**
     * 📋 Lấy danh sách thói quen của user hiện tại
     */
    public function index()
    {
        try {
            $user = auth()->user();
            if (!$user) {
                return response()->json(['message' => 'Unauthorized'], 401);
            }

            $habits = $user->habits()->with('completions')->get();

            Log::info('📦 HabitController@index -> user habits fetched', [
                'count' => $habits->count(),
                'user_id' => $user->id,
            ]);

            return response()->json($habits);
        } catch (\Throwable $e) {
            Log::error('HabitController@index error: ' . $e->getMessage(), [
                'trace' => $e->getTraceAsString()
            ]);
            return response()->json(['message' => 'Server error'], 500);
        }
    }

    /**
     * 🟢 Tạo thói quen mới
     */
    public function store(Request $request)
    {
        try {
            $user = auth()->user();
            if (!$user) {
                return response()->json(['message' => 'Unauthorized'], 401);
            }

            $data = $request->validate([
                'ten_thoi_quen' => 'required|string|max:255',
                'mo_ta'         => 'nullable|string',
                'repeat_type'   => 'required|in:daily,weekly,monthly',
                'repeat_day'    => 'nullable|integer|min:1|max:31',
                'repeat_days'   => 'nullable',
                'month_days'    => 'nullable',
                'time_of_day'   => 'required|in:morning,afternoon,evening,night',
                'reminder'      => 'boolean',
                'end_date'      => 'nullable|date|after_or_equal:today',
            ]);

            $data['repeat_days'] = json_encode($request->repeat_days ?? []);
            $data['month_days']  = json_encode($request->month_days ?? []);
            $data['end_date'] = !empty($data['end_date'])
                ? Carbon::parse($data['end_date'])->toDateString()
                : null;

            if ($data['repeat_type'] === 'daily' && empty($data['repeat_day'])) {
                $data['repeat_day'] = 1;
            }

            $habit = $user->habits()->create(array_merge($data, [
                'diem'              => 0,
                'so_ngay_lien_tiep' => 0,
                'longest_streak'    => 0,
                'current_stage_id'  => null,
                'is_active'         => true,
            ]));

            Log::info('✅ Habit created successfully', [
                'user_id' => $user->id,
                'habit'   => $habit->toArray(),
            ]);

            return response()->json($habit, 201);
        } catch (\Throwable $e) {
            Log::error('HabitController@store error: ' . $e->getMessage(), [
                'trace' => $e->getTraceAsString()
            ]);
            return response()->json(['message' => 'Server error'], 500);
        }
    }

    /**
     * 🟡 Cập nhật thói quen
     */
    public function update(Request $request, $id)
    {
        try {
            $user = auth()->user();
            if (!$user) {
                return response()->json(['message' => 'Unauthorized'], 401);
            }

            $habit = Habit::findOrFail($id);
            if ($habit->user_id !== $user->id) {
                return response()->json(['message' => 'Forbidden'], 403);
            }

            $validated = $request->validate([
                'ten_thoi_quen' => 'sometimes|string|max:255',
                'mo_ta'         => 'nullable|string',
                'repeat_type'   => 'sometimes|in:daily,weekly,monthly',
                'repeat_day'    => 'nullable|integer|min:1|max:31',
                'repeat_days'   => 'nullable',
                'month_days'    => 'nullable',
                'time_of_day'   => 'sometimes|in:morning,afternoon,evening,night',
                'reminder'      => 'nullable|boolean',
                'end_date'      => 'nullable|date|after_or_equal:today',
            ]);

            $validated['repeat_days'] = json_encode($request->repeat_days ?? []);
            $validated['month_days']  = json_encode($request->month_days ?? []);

            if ($request->has('end_date')) {
                $validated['end_date'] = !empty($validated['end_date'])
                    ? Carbon::parse($validated['end_date'])->toDateString()
                    : null;
            }

            if (($validated['repeat_type'] ?? null) === 'daily' && empty($validated['repeat_day'])) {
                $validated['repeat_day'] = 1;
            }

            $habit->update($validated);

            Log::info('🟡 Habit updated successfully', [
                'habit_id' => $habit->id,
                'user_id'  => $user->id,
                'payload'  => $validated
            ]);

            return response()->json(['habit' => $habit->fresh()]);
        } catch (\Throwable $e) {
            Log::error('HabitController@update error: ' . $e->getMessage(), [
                'trace' => $e->getTraceAsString()
            ]);
            return response()->json(['message' => 'Server error'], 500);
        }
    }

    /**
     * ✅ Đánh dấu hoàn thành thói quen (đã tối ưu streak logic)
     */
    public function complete($id)
    {
        try {
            $user = auth()->user();
            if (!$user) return response()->json(['message' => 'Unauthorized'], 401);

            $habit = Habit::findOrFail($id);
            if ($habit->user_id !== $user->id) {
                return response()->json(['message' => 'Forbidden'], 403);
            }

            $today = Carbon::today();

            if ($today->isFuture()) {
                return response()->json(['message' => 'Invalid completion date'], 400);
            }

            return DB::transaction(function () use ($habit, $today, $user) {
                // 🔍 Đã hoàn thành hôm nay chưa?
                $already = $habit->completions()->whereDate('completion_date', $today)->exists();
                if ($already) {
                    return response()->json(['message' => 'Đã hoàn thành hôm nay'], 409);
                }

                // 🟢 Lấy lần hoàn thành gần nhất
                $last = $habit->completions()->orderByDesc('completion_date')->first();

                // 🧩 Ghi nhận completion mới
                $habit->completions()->create(['completion_date' => $today->toDateString()]);

                // 🔁 Tính streak chính xác theo khoảng cách ngày
                if ($last) {
                    $daysDiff = Carbon::parse($last->completion_date)->diffInDays($today);
                    if ($daysDiff === 1) {
                        $habit->so_ngay_lien_tiep += 1; // liền kề -> tăng
                    } else {
                        $habit->so_ngay_lien_tiep = 1; // bỏ lỡ -> reset
                    }
                } else {
                    $habit->so_ngay_lien_tiep = 1; // lần đầu
                }

                // 🏆 Cập nhật chuỗi dài nhất
                $habit->longest_streak = max($habit->longest_streak, $habit->so_ngay_lien_tiep);

                // 🎯 Cộng điểm
                $habit->diem += 10;
                $habit->save();

                $user->increment('total_points', 10);
                $this->checkAchievements($user);

                // 🎮 Cập nhật stage (nếu có)
                $stageId = GamificationElement::where('min_streak', '<=', $habit->so_ngay_lien_tiep)
                    ->orderByDesc('min_streak')
                    ->value('id');
                $habit->update(['current_stage_id' => $stageId]);

                // 📝 Ghi log
                DB::table('habit_logs')->insert([
                    'habit_id'   => $habit->id,
                    'log_type'   => 'completed',
                    'log_date'   => now(),
                    'details'    => 'Hoàn thành thói quen vào ' . now(),
                    'created_at' => now(),
                    'updated_at' => now(),
                ]);

                Log::info('✅ Habit completed (updated streak logic)', [
                    'habit_id' => $habit->id,
                    'user_id'  => $user->id,
                    'streak'   => $habit->so_ngay_lien_tiep,
                    'longest'  => $habit->longest_streak,
                    'points'   => $habit->diem,
                    'total_points' => $user->total_points,
                ]);

                return response()->json($habit->fresh(['completions']));
            });
        } catch (\Throwable $e) {
            Log::error('HabitController@complete error: ' . $e->getMessage(), [
                'trace' => $e->getTraceAsString()
            ]);
            return response()->json(['message' => 'Server error'], 500);
        }
    }

    /**
     * 🔴 Xóa dữ liệu thói quen kể từ hôm nay trở đi
     */
    public function destroy($id)
    {
        try {
            $user = auth()->user();
            if (!$user) return response()->json(['message' => 'Unauthorized'], 401);

            $habit = Habit::find($id);
            if (!$habit) return response()->json(['message' => 'Habit not found'], 404);

            if ($habit->user_id !== $user->id) {
                return response()->json(['message' => 'Forbidden'], 403);
            }

            $today = now()->startOfDay();

            DB::transaction(function () use ($habit, $today) {
                $habit->completions()->whereDate('completion_date', '>=', $today)->delete();

                DB::table('habit_logs')
                    ->where('habit_id', $habit->id)
                    ->whereDate('log_date', '>=', $today)
                    ->delete();

                if (Schema::hasColumn('habits', 'is_active')) {
                    $habit->update(['is_active' => false]);
                } else {
                    $habit->delete();
                }
            });

            return response()->json(['message' => 'Đã xóa dữ liệu kể từ hôm nay trở đi.'], 200);
        } catch (\Throwable $e) {
            Log::error('HabitController@destroy error: ' . $e->getMessage(), [
                'trace' => $e->getTraceAsString()
            ]);
            return response()->json(['message' => 'Error deleting habit data'], 500);
        }
    }

    /**
     * 🏆 Kiểm tra achievements khi user đạt mốc điểm
     */
    private function checkAchievements($user)
    {
        $unlocked = $user->achievements()->pluck('achievement_id');
        $potential = Achievement::whereNotIn('id', $unlocked)
            ->where('points_required', '<=', $user->total_points)
            ->get();

        $user->achievements()->syncWithoutDetaching($potential->pluck('id')->all());
    }
}
