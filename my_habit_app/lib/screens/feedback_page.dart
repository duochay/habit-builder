import 'package:flutter/material.dart';

class FeedbackPage extends StatelessWidget {
  const FeedbackPage({super.key});

  @override
  Widget build(BuildContext context) {
    final _controller = TextEditingController();
    return Scaffold(
      appBar: AppBar(title: const Text('Nhận xét')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text('Gửi nhận xét về ứng dụng:', style: TextStyle(fontSize: 16)),
            TextField(
              controller: _controller,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: 'Nhập nhận xét của bạn...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                // Xử lý gửi nhận xét (gửi lên API nếu có)
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Cảm ơn bạn đã gửi nhận xét!')),
                );
                _controller.clear();
              },
              child: const Text('Gửi nhận xét'),
            ),
          ],
        ),
      ),
    );
  }
}