import 'package:flutter/material.dart';

class RatePage extends StatelessWidget {
  const RatePage({super.key});

  @override
  Widget build(BuildContext context) {
    double rating = 0;
    return Scaffold(
      appBar: AppBar(title: const Text('Đánh giá ứng dụng')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text('Bạn đánh giá ứng dụng này bao nhiêu sao?', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 16),
            StatefulBuilder(
              builder: (context, setState) => Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return IconButton(
                    icon: Icon(
                      index < rating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                    ),
                    onPressed: () {
                      setState(() {
                        rating = index + 1.0;
                      });
                    },
                  );
                }),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                // Xử lý gửi đánh giá (gửi lên API nếu có)
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Bạn đã đánh giá $rating sao!')),
                );
              },
              child: const Text('Gửi đánh giá'),
            ),
          ],
        ),
      ),
    );
  }
}