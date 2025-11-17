import 'dart:convert';
import 'package:flutter/foundation.dart';

/// 🧠 Model đại diện cho 1 Thói Quen (Habit)
class Habit {
  final int id;
  final int userId;
  final String tenThoiQuen;
  final String? moTa;
  final int diem;
  final int soNgayLienTiep;
  final int longestStreak;
  final int? currentStageId;

  // --- Tần suất lặp lại ---
  final String repeatType; // daily | weekly | monthly
  final int repeatDay; // Ví dụ: mỗi 1 tuần / mỗi 2 tháng
  final List<int> repeatDays; // [1,3,5] = T2, T4, T6
  final List<int> monthDays; // [1,15,30]
  final String timeOfDay; // morning | afternoon | evening | night
  final bool reminder;
  final bool isCompleted;

  final DateTime? createdAt; // Ngày tạo thói quen
  final DateTime? endDate; // ✅ Ngày kết thúc thói quen (mới thêm)

  /// 🟢 Danh sách các lần hoàn thành (habit_completions)
  /// Mỗi item có dạng: {"completion_date": "2025-10-06", ...}
  final List<dynamic> completions;

  /// ✅ Danh sách ngày hoàn thành (đã parse sẵn)
  final List<DateTime> completedDates;

  Habit({
    required this.id,
    required this.userId,
    required this.tenThoiQuen,
    this.moTa,
    required this.diem,
    required this.soNgayLienTiep,
    required this.longestStreak,
    this.currentStageId,
    required this.repeatType,
    required this.repeatDay,
    required this.repeatDays,
    required this.monthDays,
    required this.timeOfDay,
    required this.reminder,
    required this.isCompleted,
    this.createdAt,
    this.endDate,
    this.completions = const [],
    this.completedDates = const [],
  });

  /// 🧩 Parse từ JSON trả về từ API Laravel
  factory Habit.fromJson(Map<String, dynamic> json) {
    final completions = json['completions'] ?? [];

    // Parse danh sách ngày hoàn thành từ completions
    final List<DateTime> completedDates = completions
        .map<DateTime?>((c) {
          try {
            if (c is Map && c['completion_date'] != null) {
              return DateTime.tryParse(c['completion_date']);
            }
            if (c is String) {
              return DateTime.tryParse(c);
            }
            return null;
          } catch (_) {
            return null;
          }
        })
        .whereType<DateTime>()
        .toList();

    return Habit(
      id: json['id'],
      userId: json['user_id'],
      tenThoiQuen: json['ten_thoi_quen'] ?? '',
      moTa: json['mo_ta'],
      diem: json['diem'] ?? 0,
      soNgayLienTiep: json['so_ngay_lien_tiep'] ?? 0,
      longestStreak: json['longest_streak'] ?? 0,
      currentStageId: json['current_stage_id'],
      repeatType: json['repeat_type'] ?? 'daily',
      repeatDay: json['repeat_day'] ?? 1,
      repeatDays: _parseIntList(json['repeat_days']),
      monthDays: _parseIntList(json['month_days']),
      timeOfDay: json['time_of_day'] ?? 'morning',
      reminder: json['reminder'] == 1 || json['reminder'] == true,
      isCompleted: json['is_completed'] == 1 || json['is_completed'] == true,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : DateTime.now(),
      endDate: json['end_date'] != null
          ? DateTime.tryParse(json['end_date'])
          : null,
      completions: completions,
      completedDates: completedDates, // ✅ thêm danh sách ngày đã parse
    );
  }

  /// 🧮 Parse danh sách số nguyên (List<int>)
  static List<int> _parseIntList(dynamic value) {
    if (value == null) return [];
    if (value is List) {
      return value.map((e) => int.tryParse(e.toString()) ?? 0).toList();
    }
    if (value is String && value.isNotEmpty) {
      try {
        final parsed = jsonDecode(value);
        if (parsed is List) {
          return parsed.map((e) => int.tryParse(e.toString()) ?? 0).toList();
        }
      } catch (_) {
        return value
            .split(',')
            .map((e) => int.tryParse(e.trim()) ?? 0)
            .toList();
      }
    }
    return [];
  }

  /// ✅ Kiểm tra xem thói quen có áp dụng cho ngày cụ thể không
  bool appliesToDate(DateTime date) {
    final start = createdAt ?? DateTime.now();

    // ❌ Không hiển thị nếu ngày < ngày tạo
    if (date.isBefore(DateTime(start.year, start.month, start.day))) {
      if (kDebugMode) {
        debugPrint(
            "🚫 [${tenThoiQuen}] ẩn vì ${date.toIso8601String()} < ${start.toIso8601String()}");
      }
      return false;
    }

    // ✅ Nếu có ngày kết thúc -> ẩn nếu date > endDate
    if (endDate != null &&
        date.isAfter(DateTime(endDate!.year, endDate!.month, endDate!.day))) {
      if (kDebugMode) {
        debugPrint("🚫 [${tenThoiQuen}] ẩn vì đã qua ngày kết thúc ${endDate!.toIso8601String()}");
      }
      return false;
    }

    final weekday = date.weekday; // Flutter: 1=Mon..7=Sun

    if (kDebugMode) {
      debugPrint(
          "🔍 [Habit:${tenThoiQuen}] type=$repeatType | repeatDay=$repeatDay | repeatDays=$repeatDays | monthDays=$monthDays | date=${date.toIso8601String()} | weekday=$weekday");
    }

    switch (repeatType) {
      case 'daily':
        final diffDays = date.difference(start).inDays;
        return diffDays % repeatDay == 0;

      case 'weekly':
        final diffDays = date.difference(start).inDays;
        final diffWeeks = diffDays ~/ 7;
        if (diffWeeks % repeatDay != 0) return false;
        if (repeatDays.isEmpty) return true;
        return repeatDays.contains(weekday);

      case 'monthly':
        if (monthDays.isEmpty) return false;
        final diffMonths =
            (date.year - start.year) * 12 + (date.month - start.month);
        if (diffMonths % repeatDay != 0) return false;
        return monthDays.contains(date.day);

      default:
        return false;
    }
  }

  /// 🧾 Parse danh sách JSON thành List<Habit>
  static List<Habit> fromJsonList(dynamic body) {
    final List<dynamic> list = body is String ? jsonDecode(body) : body;
    return list.map((e) => Habit.fromJson(e)).toList();
  }

  /// 🧱 Convert sang Map (để gửi API)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'ten_thoi_quen': tenThoiQuen,
      'mo_ta': moTa,
      'diem': diem,
      'so_ngay_lien_tiep': soNgayLienTiep,
      'longest_streak': longestStreak,
      'current_stage_id': currentStageId,
      'repeat_type': repeatType,
      'repeat_day': repeatDay,
      'repeat_days': jsonEncode(repeatDays),
      'month_days': jsonEncode(monthDays),
      'time_of_day': timeOfDay,
      'reminder': reminder ? 1 : 0,
      'is_completed': isCompleted ? 1 : 0,
      'created_at': createdAt?.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'completions': completions,
    };
  }

  /// 🧬 Clone object (copyWith)
  Habit copyWith({
    int? id,
    int? userId,
    String? tenThoiQuen,
    String? moTa,
    int? diem,
    int? soNgayLienTiep,
    int? longestStreak,
    int? currentStageId,
    String? repeatType,
    int? repeatDay,
    List<int>? repeatDays,
    List<int>? monthDays,
    String? timeOfDay,
    bool? reminder,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? endDate,
    List<dynamic>? completions,
    List<DateTime>? completedDates,
  }) {
    return Habit(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      tenThoiQuen: tenThoiQuen ?? this.tenThoiQuen,
      moTa: moTa ?? this.moTa,
      diem: diem ?? this.diem,
      soNgayLienTiep: soNgayLienTiep ?? this.soNgayLienTiep,
      longestStreak: longestStreak ?? this.longestStreak,
      currentStageId: currentStageId ?? this.currentStageId,
      repeatType: repeatType ?? this.repeatType,
      repeatDay: repeatDay ?? this.repeatDay,
      repeatDays: repeatDays ?? this.repeatDays,
      monthDays: monthDays ?? this.monthDays,
      timeOfDay: timeOfDay ?? this.timeOfDay,
      reminder: reminder ?? this.reminder,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      endDate: endDate ?? this.endDate,
      completions: completions ?? this.completions,
      completedDates: completedDates ?? this.completedDates,
    );
  }

  /// ✅ Kiểm tra xem hôm nay đã hoàn thành chưa
  bool isCompletedToday(DateTime date) {
    for (final d in completedDates) {
      if (d.year == date.year && d.month == date.month && d.day == date.day) {
        return true;
      }
    }
    return false;
  }
}
