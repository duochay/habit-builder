import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

class ApiService {
  /// ============================
  /// 🌐 BASE URL
  /// ============================
  static const String _baseUrl = "http://127.0.0.1:8000/api";

  /// ============================
  /// 🔑 TOKEN HANDLER
  /// ============================
  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token');
  }

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    final clean = token
        .trim()
        .replaceAll('"', '')
        .replaceAll("'", '')
        .replaceAll('}', '');
    await prefs.setString('access_token', clean);
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
  }

  /// ============================
  /// 📬 HEADER BUILDER
  /// ============================
  static Future<Map<String, String>> _getHeaders({bool withAuth = false}) async {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (withAuth) {
      final token = await _getToken();
      if (token != null && token.isNotEmpty) {
        final clean = token
            .trim()
            .replaceAll('"', '')
            .replaceAll("'", '')
            .replaceAll('}', '');
        headers['Authorization'] = 'Bearer $clean';
        debugPrint(
            "🔑 Using token: ${clean.substring(0, clean.length > 12 ? 12 : clean.length)}...");
      }
    }
    return headers;
  }

  /// ============================
  /// 🧾 DEBUG HELPERS
  /// ============================
  static void _logRequest(String method, Uri url, Map<String, String> headers,
      [dynamic body]) {
    debugPrint("➡️ $method $url");
    debugPrint("Headers: $headers");
    if (body != null) debugPrint("Body: $body");
  }

  static void _logResponse(http.Response response) {
    debugPrint("⬅️ Response [${response.statusCode}] ${response.request?.url}");
    debugPrint("Body: ${response.body}");
  }

  /// ============================
  /// 👤 AUTH API
  /// ============================
  static Future<http.Response> login(String email, String password) async {
    final url = Uri.parse('$_baseUrl/login');
    final headers = await _getHeaders();
    final body = jsonEncode({'email': email, 'password': password});

    _logRequest("POST", url, headers, body);
    final res = await http.post(url, headers: headers, body: body);
    _logResponse(res);

    if (res.statusCode == 200) {
      try {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        if (data.containsKey('access_token')) {
          await saveToken(data['access_token'] as String);
          debugPrint("✅ Token saved!");
        }
      } catch (e) {
        debugPrint("❌ Error parsing login response: $e");
      }
    }

    return res;
  }

  static Future<http.Response> register(
      String name, String email, String password) async {
    final url = Uri.parse('$_baseUrl/register');
    final headers = await _getHeaders();
    final body = jsonEncode({'name': name, 'email': email, 'password': password});

    _logRequest("POST", url, headers, body);
    final res = await http.post(url, headers: headers, body: body);
    _logResponse(res);
    return res;
  }

  static Future<http.Response> getUser() async {
    final url = Uri.parse('$_baseUrl/user');
    final headers = await _getHeaders(withAuth: true);

    _logRequest("GET", url, headers);
    final res = await http.get(url, headers: headers);
    _logResponse(res);
    return res;
  }

  /// ============================
  /// 📋 HABITS API
  /// ============================

  /// 🔹 Lấy danh sách thói quen
  static Future<http.Response> getHabits() async {
    final url = Uri.parse('$_baseUrl/habits');
    final headers = await _getHeaders(withAuth: true);

    _logRequest("GET", url, headers);
    final res = await http.get(url, headers: headers);
    _logResponse(res);
    return res;
  }

  /// 🔹 Tạo thói quen mới
  static Future<http.Response> createHabit(Map<String, dynamic> data) async {
    final url = Uri.parse('$_baseUrl/habits');
    final headers = await _getHeaders(withAuth: true);

    if (data['repeat_days'] is List) {
      data['repeat_days'] = jsonEncode(data['repeat_days']);
    }
    if (data['month_days'] is List) {
      data['month_days'] = jsonEncode(data['month_days']);
    }

    if (data['end_date'] is DateTime) {
      data['end_date'] = (data['end_date'] as DateTime).toIso8601String();
    }

    if (!data.containsKey('created_at') || data['created_at'] == null) {
      data['created_at'] = DateTime.now().toIso8601String();
    }

    final body = jsonEncode(data);
    _logRequest("POST", url, headers, body);

    final res = await http.post(url, headers: headers, body: body);
    _logResponse(res);
    return res;
  }

  /// 🔹 Cập nhật thói quen (hỗ trợ end_date)
  static Future<http.Response> updateHabit(
      int habitId, Map<String, dynamic> data) async {
    final url = Uri.parse('$_baseUrl/habits/$habitId');
    final headers = await _getHeaders(withAuth: true);

    // ✅ Chuẩn hóa dữ liệu trước khi gửi
    if (data['repeat_days'] is List) {
      data['repeat_days'] = jsonEncode(data['repeat_days']);
    }
    if (data['month_days'] is List) {
      data['month_days'] = jsonEncode(data['month_days']);
    }

    // ✅ Chuẩn hóa end_date
    if (data['end_date'] is DateTime) {
      data['end_date'] = (data['end_date'] as DateTime).toIso8601String();
    }
    if (data['end_date'] == null || data['end_date'].toString().isEmpty) {
      data.remove('end_date'); // Không gửi nếu null
    }

    final body = jsonEncode(data);
    _logRequest("PUT", url, headers, body);

    final res = await http.put(url, headers: headers, body: body);
    _logResponse(res);
    return res;
  }

  /// 🔹 Xóa thói quen
  static Future<http.Response> deleteHabit(int habitId) async {
    final url = Uri.parse('$_baseUrl/habits/$habitId');
    final headers = await _getHeaders(withAuth: true);

    _logRequest("DELETE", url, headers);
    final res = await http.delete(url, headers: headers);
    _logResponse(res);
    return res;
  }

  /// 🔹 Đánh dấu hoàn thành
  static Future<http.Response> completeHabit(int habitId) async {
    final url = Uri.parse('$_baseUrl/habits/$habitId/complete');
    final headers = await _getHeaders(withAuth: true);

    final body = jsonEncode({'completed_at': DateTime.now().toIso8601String()});
    _logRequest("POST", url, headers, body);

    final res = await http.post(url, headers: headers, body: body);
    _logResponse(res);
    return res;
  }

  /// ============================
  /// 🧱 HABIT LOGS API
  /// ============================
  static Future<http.Response> addHabitLog({
    required int habitId,
    required String logType,
    required DateTime logDate,
    String? details,
  }) async {
    final url = Uri.parse('$_baseUrl/habit-logs');
    final headers = await _getHeaders(withAuth: true);

    final body = jsonEncode({
      'habit_id': habitId,
      'log_type': logType,
      'log_date': logDate.toIso8601String(),
      'details': details ?? 'Auto log',
    });

    _logRequest("POST", url, headers, body);
    final res = await http.post(url, headers: headers, body: body);
    _logResponse(res);
    return res;
  }

  static Future<http.Response> getHabitLogs({int? habitId}) async {
    final url = Uri.parse(habitId != null
        ? '$_baseUrl/habit-logs?habit_id=$habitId'
        : '$_baseUrl/habit-logs');
    final headers = await _getHeaders(withAuth: true);

    _logRequest("GET", url, headers);
    final res = await http.get(url, headers: headers);
    _logResponse(res);
    return res;
  }

  /// ============================
  /// 🏆 ACHIEVEMENTS API
  /// ============================
  static Future<http.Response> getAchievements() async {
    final url = Uri.parse('$_baseUrl/achievements');
    final headers = await _getHeaders(withAuth: true);

    _logRequest("GET", url, headers);
    final res = await http.get(url, headers: headers);
    _logResponse(res);
    return res;
  }

  /// ============================
  /// ⚙️ USER API
  /// ============================
  static Future<http.Response> updateUser(Map<String, dynamic> data) async {
    final url = Uri.parse('$_baseUrl/user');
    final headers = await _getHeaders(withAuth: true);
    final body = jsonEncode(data);

    _logRequest("PUT", url, headers, body);
    final res = await http.put(url, headers: headers, body: body);
    _logResponse(res);
    return res;
  }

  /// ============================
  /// 🔔 NOTIFICATIONS API
  /// ============================

  /// 🔹 Lấy danh sách thông báo
  static Future<http.Response> getNotifications() async {
    final url = Uri.parse('$_baseUrl/notifications');
    final headers = await _getHeaders(withAuth: true);

    _logRequest("GET", url, headers);
    final res = await http.get(url, headers: headers);
    _logResponse(res);
    return res;
  }

  /// 🔹 Tạo thông báo mới
  static Future<http.Response> createNotification(
      Map<String, dynamic> data) async {
    final url = Uri.parse('$_baseUrl/notifications');
    final headers = await _getHeaders(withAuth: true);
    final body = jsonEncode(data);

    _logRequest("POST", url, headers, body);
    final res = await http.post(url, headers: headers, body: body);
    _logResponse(res);
    return res;
  }

  /// 🔹 Đánh dấu đã đọc
  static Future<http.Response> markNotificationAsRead(int id) async {
    final url = Uri.parse('$_baseUrl/notifications/$id/read');
    final headers = await _getHeaders(withAuth: true);

    _logRequest("PUT", url, headers);
    final res = await http.put(url, headers: headers);
    _logResponse(res);
    return res;
  }

  /// 🔹 Xóa thông báo
  static Future<http.Response> deleteNotification(int id) async {
    final url = Uri.parse('$_baseUrl/notifications/$id');
    final headers = await _getHeaders(withAuth: true);

    _logRequest("DELETE", url, headers);
    final res = await http.delete(url, headers: headers);
    _logResponse(res);
    return res;
  }
}
