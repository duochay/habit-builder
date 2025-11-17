import 'package:go_router/go_router.dart';

// Screens
import 'package:my_habit_app/screens/auth_screen.dart';
import 'package:my_habit_app/screens/main_page.dart';
import 'package:my_habit_app/screens/notifications_page.dart';
import 'package:my_habit_app/screens/create_habit_page.dart';
import 'package:my_habit_app/screens/stats_view.dart';
import 'package:my_habit_app/screens/setting_page.dart';
import 'package:my_habit_app/screens/profile_view.dart';
import 'package:my_habit_app/screens/suggestion_page.dart';
import 'package:my_habit_app/screens/suggestion_detail_page.dart';

class AppRoutes {
  static final GoRouter router = GoRouter(
    initialLocation: '/auth',
    routes: [
      // 🔐 Đăng nhập
      GoRoute(
        path: '/auth',
        builder: (context, state) => const AuthScreen(),
      ),

      // 🏠 Trang chủ
      GoRoute(
        path: '/',
        builder: (context, state) => const MainPage(),
      ),

      // 🔔 Thông báo
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsPage(),
      ),

      // ➕ Thêm thói quen
      GoRoute(
        path: '/create-habit',
        builder: (context, state) {
          final initialName = state.extra as String?;
          return CreateHabitPage(initialName: initialName);
        },
      ),

      // 📊 Thống kê
      GoRoute(
        path: '/stats',
        builder: (context, state) => const StatsView(),
      ),

      // ⚙️ Cài đặt
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsView(),
        routes: [
          // 👤 Hồ sơ cá nhân (nằm bên trong /settings)
          GoRoute(
            path: 'profile',
            builder: (context, state) => const ProfileView(),
          ),
        ],
      ),

      // 🌱 Gợi ý thói quen
      GoRoute(
        path: '/suggestion',
        builder: (context, state) => const SuggestionPage(),
      ),
      GoRoute(
        path: '/suggestion-detail/:category',
        builder: (context, state) {
          final category = state.pathParameters['category'] ?? '';
          return SuggestionDetailPage(category: category);
        },
      ),
    ],
  );
}
