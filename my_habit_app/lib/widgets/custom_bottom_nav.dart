import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';

/// 🌐 Thanh điều hướng chung dùng cho toàn bộ app
///
/// ✅ Dùng như sau:
/// ```dart
/// bottomNavigationBar: CustomBottomNavBar(currentIndex: 0),
/// ```
class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;

  const CustomBottomNavBar({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: currentIndex,
      selectedItemColor: Colors.indigo,
      unselectedItemColor: Colors.grey,
      onTap: (index) {
        if (index == currentIndex) return; // tránh load lại cùng trang
        switch (index) {
          case 0:
            context.go('/');
            break;
          case 1:
            context.go('/notifications');
            break;
          case 2:
            context.go('/suggestion');
            break;
          case 3:
            context.go('/stats');
            break;
          case 4:
            context.go('/settings');
            break;
        }
      },
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Remix.home_4_line),
          label: "Trang chủ",
        ),
        BottomNavigationBarItem(
          icon: Icon(Remix.notification_line),
          label: "Thông báo",
        ),
        BottomNavigationBarItem(
          icon: Icon(Remix.add_circle_line),
          label: "Thêm",
        ),
        BottomNavigationBarItem(
          icon: Icon(Remix.bar_chart_2_line),
          label: "Cây",
        ),
        BottomNavigationBarItem(
          icon: Icon(Remix.settings_3_line),
          label: "Cài đặt",
        ),
      ],
    );
  }
}
