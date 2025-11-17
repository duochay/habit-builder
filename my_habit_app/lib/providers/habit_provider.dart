import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:my_habit_app/models/habit.dart';
import 'package:my_habit_app/services/api_service.dart';

class HabitProvider with ChangeNotifier {
  List<Habit> _habits = [];
  String filter = 'all';
  bool isLoading = false;
  String? errorMessage;

  /// ================================
  /// 🧭 Getter danh sách thói quen theo bộ lọc
  /// ================================
  List<Habit> get habits {
    if (filter == 'completed') {
      return _habits.where((h) => h.isCompleted).toList();
    } else if (filter == 'pending') {
      return _habits.where((h) => !h.isCompleted).toList();
    }
    return _habits;
  }

  /// ================================
  /// 🟦 Lấy danh sách thói quen từ API
  /// ================================
  Future<void> fetchHabits() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final response = await ApiService.getHabits();
      debugPrint("📦 fetchHabits -> ${response.statusCode}");

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);

        if (body is List) {
          _habits = Habit.fromJsonList(body);
        } else if (body is Map<String, dynamic> && body.containsKey('habits')) {
          _habits = Habit.fromJsonList(body['habits']);
        } else {
          errorMessage = "⚠️ Dữ liệu trả về không hợp lệ";
          _habits = [];
        }

        debugPrint("====== 🧭 HABIT DATA CHECK (${_habits.length}) ======");
        for (final h in _habits) {
          debugPrint(
              "🧠 [${h.id}] ${h.tenThoiQuen} | start=${h.createdAt} | repeatType=${h.repeatType} | completed=${h.isCompleted}");
        }
        debugPrint("====== END HABIT DATA ======");
      } else {
        errorMessage = '❌ Không thể tải danh sách (mã ${response.statusCode})';
        _habits = [];
      }
    } catch (e, s) {
      errorMessage = 'Lỗi khi tải danh sách: $e';
      debugPrint("❌ fetchHabits error: $e\n$s");
      _habits = [];
    }

    isLoading = false;
    notifyListeners();
  }

  /// ================================
  /// 📅 Lọc thói quen theo ngày
  /// ================================
  List<Habit> getHabitsForDate(DateTime selectedDate) {
    final filtered = _habits.where((habit) {
      if (habit.createdAt != null &&
          selectedDate.isBefore(DateTime(
              habit.createdAt!.year, habit.createdAt!.month, habit.createdAt!.day))) {
        return false;
      }
      return habit.appliesToDate(selectedDate);
    }).toList();

    debugPrint("📅 Lọc cho ngày ${selectedDate.toIso8601String()} → ${filtered.length} kết quả");
    return filtered;
  }

  /// ================================
  /// 🟢 Tạo thói quen mới
  /// ================================
  Future<bool> createHabit(Map<String, dynamic> data) async {
    try {
      data['created_at'] ??= DateTime.now().toIso8601String();

      if (data['repeat_days'] is List) {
        data['repeat_days'] = jsonEncode(data['repeat_days']);
      }
      if (data['month_days'] is List) {
        data['month_days'] = jsonEncode(data['month_days']);
      }

      if (data['end_date'] is DateTime) {
        data['end_date'] = (data['end_date'] as DateTime).toIso8601String();
      }

      final response = await ApiService.createHabit(data);
      debugPrint("🟢 createHabit -> ${response.statusCode}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final body = jsonDecode(response.body);
        Habit? newHabit = (body is Map<String, dynamic>) ? Habit.fromJson(body) : null;

        if (newHabit != null) {
          _habits.add(newHabit);
        } else {
          await fetchHabits();
        }

        notifyListeners();
        return true;
      } else {
        errorMessage = 'Không thể tạo thói quen (mã ${response.statusCode})';
        notifyListeners();
        return false;
      }
    } catch (e, s) {
      errorMessage = 'Lỗi khi tạo thói quen: $e';
      debugPrint("❌ createHabit error: $e\n$s");
      notifyListeners();
      return false;
    }
  }

  /// ================================
  /// 🟡 Cập nhật thói quen (có hỗ trợ end_date)
  /// ================================
  Future<bool> updateHabit(int habitId, Map<String, dynamic> data) async {
    try {
      if (data['repeat_days'] is List) {
        data['repeat_days'] = jsonEncode(data['repeat_days']);
      }
      if (data['month_days'] is List) {
        data['month_days'] = jsonEncode(data['month_days']);
      }

      if (data['end_date'] is DateTime) {
        data['end_date'] = (data['end_date'] as DateTime).toIso8601String();
      }

      if (data['end_date'] == null || data['end_date'].toString().isEmpty) {
        data.remove('end_date');
      }

      debugPrint("📤 updateHabit payload: $data");

      final response = await ApiService.updateHabit(habitId, data);
      debugPrint("🟡 updateHabit($habitId) -> ${response.statusCode}");

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);

        final habitData =
            body is Map<String, dynamic> && body.containsKey('habit')
                ? body['habit']
                : body;

        final updated = Habit.fromJson(habitData);
        final index = _habits.indexWhere((h) => h.id == habitId);

        if (index != -1) {
          _habits[index] = updated;
        }

        debugPrint("✅ Habit cập nhật thành công: ${updated.tenThoiQuen}");
        notifyListeners();
        return true;
      } else {
        errorMessage = 'Không thể cập nhật (mã ${response.statusCode})';
        debugPrint("⚠️ updateHabit thất bại: ${response.statusCode}");
        notifyListeners();
        return false;
      }
    } catch (e, s) {
      errorMessage = 'Lỗi khi cập nhật: $e';
      debugPrint("❌ updateHabit error: $e\n$s");
      notifyListeners();
      return false;
    }
  }

  /// ================================
  /// 🔴 Xóa thói quen
  /// ================================
  Future<bool> deleteHabit(int habitId) async {
    try {
      debugPrint("🗑️ Đang gửi yêu cầu xóa thói quen ID=$habitId...");

      final response = await ApiService.deleteHabit(habitId);
      debugPrint("🔴 deleteHabit($habitId) -> ${response.statusCode}");

      if (response.statusCode == 200 || response.statusCode == 204) {
        _habits.removeWhere((h) => h.id == habitId);
        notifyListeners();
        debugPrint("✅ Đã xóa toàn bộ dữ liệu habit ID=$habitId");
        return true;
      } else {
        errorMessage = 'Không thể xóa (mã ${response.statusCode})';
        debugPrint("⚠️ deleteHabit thất bại: ${response.statusCode}");
        notifyListeners();
        return false;
      }
    } catch (e, s) {
      errorMessage = 'Lỗi khi xóa: $e';
      debugPrint("❌ deleteHabit error: $e\n$s");
      notifyListeners();
      return false;
    }
  }

  /// ================================
  /// ✅ Hoàn thành thói quen
  /// ================================
  Future<bool> completeHabit(int habitId) async {
    try {
      final response = await ApiService.completeHabit(habitId);
      debugPrint("✅ completeHabit($habitId) -> ${response.statusCode}");

      if (response.statusCode == 200) {
        await ApiService.addHabitLog(
          habitId: habitId,
          logType: "completed",
          logDate: DateTime.now(),
          details: "Thói quen hoàn thành lúc ${DateTime.now()}",
        );

        final index = _habits.indexWhere((h) => h.id == habitId);
        if (index != -1) {
          _habits[index] = _habits[index].copyWith(isCompleted: true);
        }

        await fetchHabits();
        debugPrint("🏁 Đã hoàn thành habit #$habitId");
        notifyListeners();
        return true;
      } else {
        errorMessage = 'Không thể hoàn thành (mã ${response.statusCode})';
        notifyListeners();
        return false;
      }
    } catch (e, s) {
      errorMessage = 'Lỗi khi hoàn thành: $e';
      debugPrint("❌ completeHabit error: $e\n$s");
      notifyListeners();
      return false;
    }
  }

  /// ================================
  /// ⚙️ Thay đổi bộ lọc
  /// ================================
  void setFilter(String newFilter) {
    filter = newFilter;
    debugPrint("⚙️ Bộ lọc đổi sang: $newFilter");
    notifyListeners();
  }

  /// ================================
  /// 🕓 Làm mới dữ liệu
  /// ================================
  Future<void> refresh() async {
    debugPrint("🔄 Refresh habit list...");
    await fetchHabits();
  }

  /// ================================
  /// 🧹 Reset lỗi
  /// ================================
  void clearError() {
    errorMessage = null;
    notifyListeners();
  }

  /// ================================
  /// 🌿 Kiểm tra xem tất cả thói quen hôm nay đã hoàn thành chưa
  /// ================================
  bool isAllCompletedToday() {
    if (_habits.isEmpty) return false;

    final today = DateTime.now();

    return _habits.every((habit) {
      // nếu có field completedDates (List<DateTime>), kiểm tra theo ngày
      if (habit.completedDates.isNotEmpty) {
  final isDoneToday = habit.completedDates.any((d) =>
      d.year == today.year && d.month == today.month && d.day == today.day);
  if (!isDoneToday) return false;
}


      // fallback: chỉ dùng isCompleted
      return habit.isCompleted;
    });
  }
}
