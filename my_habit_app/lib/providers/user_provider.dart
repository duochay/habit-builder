import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:my_habit_app/models/user.dart';
import 'package:my_habit_app/models/achievement.dart';
import 'package:my_habit_app/services/api_service.dart';

class UserProvider extends ChangeNotifier {
  User? user;
  List<Achievement> achievements = [];
  String? errorMessage;
  bool isLoading = false;

  /// ✅ Reset error message
  void clearError() {
    errorMessage = null;
    notifyListeners();
  }

  /// ✅ Set user trực tiếp (sau khi login/register)
  void setUser(User newUser) {
    user = newUser;
    notifyListeners();
  }

  /// ✅ Gọi API lấy thông tin user từ token (/me)
  Future<void> fetchUser() async {
    _setLoading(true);
    try {
      final response = await ApiService.getUser();
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is Map<String, dynamic>) {
          user = data.containsKey('user')
              ? User.fromJson(data['user'])
              : User.fromJson(data);
        } else {
          errorMessage = "Dữ liệu user không hợp lệ";
          user = null;
        }
      } else {
        errorMessage = "Không thể tải thông tin user (${response.statusCode})";
        user = null;
      }
    } catch (e) {
      errorMessage = "Lỗi khi gọi API: $e";
      user = null;
    }
    _setLoading(false);
  }

  /// ✅ Gọi API lấy achievements
  Future<void> fetchAchievements() async {
    _setLoading(true);
    try {
      final response = await ApiService.getAchievements();
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is List) {
          achievements = Achievement.fromJsonList(data);
        } else if (data is Map<String, dynamic> &&
            data.containsKey('achievements')) {
          achievements = Achievement.fromJsonList(data['achievements']);
        } else {
          achievements = [];
          errorMessage = "Dữ liệu achievements không hợp lệ";
        }
      } else {
        achievements = [];
        errorMessage =
            "Không thể tải achievements (${response.statusCode})";
      }
    } catch (e) {
      achievements = [];
      errorMessage = "Lỗi khi gọi API: $e";
    }
    _setLoading(false);
  }

  /// ✅ Cập nhật thông tin user
  Future<bool> updateUser(Map<String, dynamic> data) async {
    _setLoading(true);
    try {
      final response = await ApiService.updateUser(data);
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        user = User.fromJson(body);
        _setLoading(false);
        return true;
      } else {
        errorMessage = "Không thể cập nhật user (${response.statusCode})";
        _setLoading(false);
        return false;
      }
    } catch (e) {
      errorMessage = "Lỗi khi cập nhật user: $e";
      _setLoading(false);
      return false;
    }
  }

  /// ✅ Đăng xuất
  Future<void> logout() async {
    await ApiService.logout();  
    user = null;
    achievements = [];
    notifyListeners();
  }

  /// ⚡ Helper: set trạng thái loading
  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }
}
