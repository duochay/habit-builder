import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:my_habit_app/providers/user_provider.dart';
import 'package:my_habit_app/providers/habit_provider.dart';
import 'package:my_habit_app/widgets/custom_bottom_nav.dart';

class StatsView extends StatefulWidget {
  const StatsView({super.key});

  @override
  State<StatsView> createState() => _StatsViewState();
}

class _StatsViewState extends State<StatsView>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 10))
          ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final habitProvider = context.watch<HabitProvider>();
    final habits = habitProvider.habits;

    return Scaffold(
      body: Stack(
        children: [
          /// 🌲 Nền rừng động với mây bay & ánh sáng
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return Stack(
                  children: [
                    Image.asset(
                      'assets/images/forest_bg.jpg',
                      fit: BoxFit.cover,
                    ),
                    Positioned(
                      top: 40 + 15 * sin(_controller.value * 2 * pi),
                      left: -200 + 150 * _controller.value,
                      child: Opacity(
                        opacity: 0.5,
                        child: Image.asset(
                          'assets/images/cloud1.png',
                          width: 300,
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: Alignment(
                                0.3 - _controller.value * 0.6,
                                -0.3 + _controller.value * 0.3),
                            radius: 1.2,
                            colors: [
                              Colors.white.withOpacity(0.18),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          /// 📊 Nội dung chính
          RefreshIndicator(
            onRefresh: () async {
              await context.read<UserProvider>().fetchUser();
              await context.read<HabitProvider>().fetchHabits();
            },
            child: Consumer<UserProvider>(
              builder: (context, userProvider, _) {
                if (userProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (userProvider.user == null) {
                  return const Center(child: Text("Không có dữ liệu người dùng."));
                }

                final user = userProvider.user!;
                int totalHabits = habits.length;
                int totalStreak =
                    habits.fold(0, (sum, h) => sum + (h.soNgayLienTiep ?? 0));
                int longestStreak = habits.isNotEmpty
                    ? habits
                        .map((h) => h.longestStreak ?? 0)
                        .reduce((a, b) => a > b ? a : b)
                    : 0;

                return CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverAppBar(
                      pinned: true,
                      backgroundColor: Colors.transparent,
                      elevation: 0,
                      expandedHeight: 100,
                      flexibleSpace: const FlexibleSpaceBar(
                        title: Text(
                          "Thống kê",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 22,
                            shadows: [
                              Shadow(
                                  color: Colors.black54,
                                  blurRadius: 6,
                                  offset: Offset(0, 2))
                            ],
                          ),
                        ),
                        centerTitle: true,
                      ),
                    ),

                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            _buildUserCard(user.name, user.totalPoints),
                            const SizedBox(height: 12),
                            _buildStatRow(
                              totalHabits,
                              totalStreak,
                              longestStreak,
                              user.totalPoints,
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              "Cây thói quen",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                                color: Colors.white,
                                shadows: [
                                  Shadow(
                                      color: Colors.black54,
                                      blurRadius: 6,
                                      offset: Offset(0, 2))
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            _buildTreeCard(user.totalPoints, habitProvider),
                            const SizedBox(height: 80),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 3),
    );
  }

  /// 🌿 User Card
  Widget _buildUserCard(String name, int points) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 28,
            backgroundImage: AssetImage("assets/images/oip.jpg"),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.white),
              ),
              const SizedBox(height: 2),
              Text("Điểm hiện tại: $points",
                  style: const TextStyle(color: Colors.white70)),
            ],
          )
        ],
      ),
    );
  }

  /// 📈 Stat Row
  Widget _buildStatRow(
      int totalHabits, int totalStreak, int longestStreak, int points) {
    final stats = [
      {'icon': Icons.check_circle, 'label': 'Thói quen', 'value': '$totalHabits'},
      {'icon': Icons.local_fire_department, 'label': 'Tổng streak', 'value': '$totalStreak'},
      {'icon': Icons.emoji_events, 'label': 'Chuỗi dài', 'value': '$longestStreak'},
      {'icon': Icons.star_border_rounded, 'label': 'Điểm', 'value': '$points'},
    ];

    return SizedBox(
      height: 95,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: stats.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final s = stats[i];
          return _buildMiniStatCard(
            icon: s['icon'] as IconData,
            label: s['label'] as String,
            value: s['value'] as String,
          );
        },
      ),
    );
  }

  Widget _buildMiniStatCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      width: 110,
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 22),
          const SizedBox(height: 4),
          Text(value,
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white)),
          Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }

  /// 🌳 Tree card with dynamic image + Shopee-style blending
  Widget _buildTreeCard(int totalPoints, HabitProvider habitProvider) {
    final level = _getTreeLevel(totalPoints);
    final stage = level['stage'];
    final title = level['title'];
    final nextTarget = level['nextTarget'];
    final pointsNeeded = nextTarget - totalPoints;

    final now = DateTime.now();
    final hour = now.hour;
    bool isCompletedToday = habitProvider.isAllCompletedToday();

    String imagePath;
    if (isCompletedToday) {
      imagePath = 'assets/images/tree_states/$stage.1.jpg';
    } else if (hour >= 17 && hour < 22) {
      imagePath = 'assets/images/tree_states/$stage.2.jpg';
    } else if (hour >= 22 || hour < 6) {
      imagePath = 'assets/images/tree_states/$stage.3.jpg';
    } else {
      imagePath = 'assets/images/tree_states/$stage.1.jpg';
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Column(
          children: [
            // 🌿 Blend tự nhiên
            Transform.translate(
              offset: Offset(0, sin(_controller.value * 2 * pi) * 3),
              child: Transform.rotate(
                angle: 0.02 * sin(_controller.value * 2 * pi),
                child: ShaderMask(
                  shaderCallback: (bounds) => const RadialGradient(
                    center: Alignment.center,
                    radius: 1.1,
                    colors: [Colors.white, Colors.transparent],
                    stops: [0.85, 1],
                  ).createShader(bounds),
                  blendMode: BlendMode.dstIn,
                  child: Image.asset(
                    imagePath,
                    height: 280,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.eco_outlined, size: 90, color: Colors.white70),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: Colors.white,
                shadows: [
                  Shadow(color: Colors.black45, blurRadius: 6, offset: Offset(0, 2)),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text("Tổng điểm: $totalPoints",
                style: const TextStyle(color: Colors.white70, fontSize: 14)),
            const SizedBox(height: 10),
            Container(
              width: 240,
              height: 8,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: const LinearGradient(
                  colors: [Colors.lightGreenAccent, Colors.green],
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: (totalPoints / nextTarget).clamp(0.0, 1.0),
                  color: Colors.transparent,
                  backgroundColor: Colors.transparent,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              pointsNeeded > 0
                  ? "Cần thêm $pointsNeeded điểm để phát triển 🌿"
                  : "Cây đã đạt cấp tối đa 🌲",
              style: const TextStyle(fontSize: 13, color: Colors.white),
            ),
          ],
        );
      },
    );
  }

  /// 🎯 Tree growth levels
  Map<String, dynamic> _getTreeLevel(int points) {
    if (points < 50) return {'stage': 1, 'title': 'Hạt giống', 'nextTarget': 50};
    if (points < 150) return {'stage': 2, 'title': 'Mầm non', 'nextTarget': 150};
    if (points < 300) return {'stage': 3, 'title': 'Cây nhỏ', 'nextTarget': 300};
    if (points < 500) return {'stage': 4, 'title': 'Cây lớn', 'nextTarget': 500};
    if (points < 800) return {'stage': 5, 'title': 'Cây mạnh mẽ', 'nextTarget': 800};
    return {'stage': 6, 'title': 'Cây vĩ đại', 'nextTarget': points};
  }
}
