import 'package:my_habit_app/services/api_service.dart';
import 'package:my_habit_app/models/user.dart';
import 'dart:convert';

class UserRepository {
  Future<User> getUser() async {
    final response = await ApiService.getUser();
    if (response.statusCode == 200) {
      return User.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to load user data');
  }
}