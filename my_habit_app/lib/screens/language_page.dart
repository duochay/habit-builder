import 'package:flutter/material.dart';

class LanguagePage extends StatelessWidget {
  const LanguagePage({super.key});

  @override
  Widget build(BuildContext context) {
    final languages = ['Tiếng Việt', 'English'];
    String selected = languages[0];
    return Scaffold(
      appBar: AppBar(title: const Text('Tùy chọn ngôn ngữ')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text('Chọn ngôn ngữ:', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 16),
            StatefulBuilder(
              builder: (context, setState) => DropdownButton<String>(
                value: selected,
                items: languages.map((lang) {
                  return DropdownMenuItem(
                    value: lang,
                    child: Text(lang),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selected = value!;
                  });
                  // Xử lý đổi ngôn ngữ (nếu có)
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}