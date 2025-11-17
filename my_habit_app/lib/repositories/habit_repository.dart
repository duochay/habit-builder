import 'package:my_habit_app/services/api_service.dart';
import 'package:my_habit_app/models/habit.dart';
import 'dart:convert';

class HabitRepository {
  Future<List<Habit>> getHabits() async {
    final response = await ApiService.getHabits();
    if (response.statusCode == 200) {
      final List<dynamic> jsonList = jsonDecode(response.body)['habits'];
      return jsonList.map((json) => Habit.fromJson(json)).toList();
    }
    throw Exception('Failed to load habits');
  }

  Future<void> completeHabit(int habitId) async {
    final response = await ApiService.completeHabit(habitId);
    if (response.statusCode != 200) {
      throw Exception('Failed to complete habit');
    }
  }
}