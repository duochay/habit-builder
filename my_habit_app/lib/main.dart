import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:easy_localization/easy_localization.dart';

// Providers
import 'package:my_habit_app/providers/user_provider.dart';
import 'package:my_habit_app/providers/habit_provider.dart';

// Routes
import 'package:my_habit_app/config/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  // 🔹 Lưu ngôn ngữ người dùng (nếu có)
  final prefs = await SharedPreferences.getInstance();
  final savedLang = prefs.getString("language") ?? "vi"; // mặc định Tiếng Việt

  runApp(
    EasyLocalization(
      supportedLocales: const [
        Locale('vi'),
        Locale('en'),
      ],
      path: 'assets/translations', // 📁 nơi chứa file vi.json & en.json
      fallbackLocale: const Locale('vi'),
      startLocale: Locale(savedLang),
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => UserProvider()),
          ChangeNotifierProvider(create: (_) => HabitProvider()),
        ],
        child: const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Habit Builder',
      // 🌍 Easy Localization configs
      locale: context.locale,
      supportedLocales: context.supportedLocales,
      localizationsDelegates: context.localizationDelegates,

      // 🎨 Theme
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: const Color(0xFFF8FAF8),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          foregroundColor: Colors.black87,
        ),
      ),

      // 🚀 Router setup
      routerConfig: AppRoutes.router,
    );
  }
}
