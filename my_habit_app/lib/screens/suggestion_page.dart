import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SuggestionPage extends StatelessWidget {
  const SuggestionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = [
      {"title": "Đang thịnh hành", "image": "assets/images/trending.jpg"},
      {"title": "Sức khỏe & Thể hình", "image": "assets/images/fitness.jpg"},
      {"title": "Tự chăm sóc", "image": "assets/images/selfcare.jpg"},
      {"title": "Sự kiện", "image": "assets/images/event.jpg"},
      {"title": "Tiết kiệm", "image": "assets/images/money.jpg"},
      {"title": "Tập trung", "image": "assets/images/focus.jpg"},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Thói quen mới"),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Nút tạo thói quen mới
          GestureDetector(
            onTap: () => context.push('/create-habit'),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                children: [
                  Icon(Icons.add_circle, color: Colors.green),
                  SizedBox(width: 10),
                  Text(
                    "Tạo thói quen mới",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Center(
              child: Text("Hoặc", style: TextStyle(color: Colors.grey))),
          const SizedBox(height: 20),

          // Danh sách chủ đề gợi ý
          ...categories.map((c) => Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      c["image"]!,
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                    ),
                  ),
                  title: Text(
                    c["title"]!,
                    style: const TextStyle(
                        fontWeight: FontWeight.w500, fontSize: 16),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    // ✅ Truyền category qua path parameter
                    context.push('/suggestion-detail/${c["title"]}');
                  },
                ),
              )),
        ],
      ),
    );
  }
}
