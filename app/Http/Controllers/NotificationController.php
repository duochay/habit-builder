<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Notification;
use Illuminate\Support\Facades\Log;

class NotificationController extends Controller
{
    /**
     * 📋 Lấy danh sách thông báo của user hiện tại
     */
    public function index(Request $request)
    {
        try {
            $user = $request->user();
            $notifications = Notification::where('user_id', $user->id)
                ->orderByDesc('created_at')
                ->get();

            Log::info("📨 Notifications fetched", ['user_id' => $user->id, 'count' => $notifications->count()]);

            return response()->json($notifications);
        } catch (\Throwable $e) {
            Log::error("NotificationController@index error: " . $e->getMessage());
            return response()->json(['message' => 'Server error'], 500);
        }
    }

    /**
     * 📨 Tạo thông báo thủ công (nếu cần)
     */
    public function store(Request $request)
    {
        try {
            $user = $request->user();

            $data = $request->validate([
                'message' => 'required|string|max:500',
                'habit_id' => 'nullable|integer',
                'scheduled_time' => 'nullable|date',
            ]);

            $notification = Notification::create([
                'user_id' => $user->id,
                'habit_id' => $data['habit_id'] ?? null,
                'message' => $data['message'],
                'scheduled_time' => $data['scheduled_time'] ?? now(),
                'is_read' => false,
                'created_at' => now(),
            ]);

            return response()->json($notification, 201);
        } catch (\Throwable $e) {
            Log::error("NotificationController@store error: " . $e->getMessage());
            return response()->json(['message' => 'Server error'], 500);
        }
    }

    /**
     * 👁️ Đánh dấu thông báo là đã đọc
     */
    public function markAsRead(Request $request, $id)
    {
        try {
            $user = $request->user();

            $notification = Notification::where('user_id', $user->id)
                ->where('id', $id)
                ->firstOrFail();

            $notification->update(['is_read' => true]);

            return response()->json(['message' => 'Marked as read']);
        } catch (\Throwable $e) {
            Log::error("NotificationController@markAsRead error: " . $e->getMessage());
            return response()->json(['message' => 'Server error'], 500);
        }
    }

    /**
     * 🗑️ Xóa thông báo
     */
    public function destroy(Request $request, $id)
    {
        try {
            $user = $request->user();

            $notification = Notification::where('user_id', $user->id)
                ->where('id', $id)
                ->first();

            if (!$notification) {
                return response()->json(['message' => 'Notification not found'], 404);
            }

            $notification->delete();

            return response()->json(['message' => 'Deleted successfully']);
        } catch (\Throwable $e) {
            Log::error("NotificationController@destroy error: " . $e->getMessage());
            return response()->json(['message' => 'Server error'], 500);
        }
    }
}
