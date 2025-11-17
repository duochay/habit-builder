import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SuggestionDetailPage extends StatelessWidget {
  final String category;
  const SuggestionDetailPage({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final Map<String, List<String>> suggestions = {
      "Đang thịnh hành": [
        "Học một kỹ năng mới",
        "Ngủ 8 tiếng",
        "Thiền",
        "Hoàn thành nhiệm vụ dự án",
      ],
      "Sức khỏe & Thể hình": [
        "Tập thể dục",
        "Chạy bộ 30 phút",
        "Uống đủ nước",
      ],
      "Tự chăm sóc": [
        "Đọc sách",
        "Viết nhật ký",
        "Đi ngủ sớm",
      ],
      "Sự kiện": [
        "Tham dự hội thảo",
        "Đi xem phim",
        "Tham gia workshop",
      ],
      "Tiết kiệm": [
        "Tiết kiệm 50k mỗi ngày",
        "Ghi lại chi tiêu",
        "Không mua cà phê hôm nay",
      ],
      "Tập trung": [
        "Pomodoro 25 phút",
        "Không dùng mạng xã hội",
        "Hoàn thành công việc quan trọng",
      ],
    };

    final habits = suggestions[category] ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Text(category),
        centerTitle: true,
      ),
      body: habits.isEmpty
          ? const Center(
              child: Text(
                "Chưa có gợi ý cho chủ đề này.",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.separated(
              itemCount: habits.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final habit = habits[index];
                return ListTile(
                  leading: const Icon(Icons.check_circle_outline,
                      color: Colors.green),
                  title: Text(
                    habit,
                    style: const TextStyle(fontSize: 16),
                  ),
                  onTap: () {
                    // ✅ Khi chọn thói quen → mở CreateHabitPage, điền sẵn tên
                    context.push('/create-habit', extra: habit);
                  },
                );
              },
            ),
    );
  }
}
