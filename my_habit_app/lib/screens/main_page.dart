import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:intl/intl.dart';

import 'package:my_habit_app/providers/user_provider.dart';
import 'package:my_habit_app/providers/habit_provider.dart';
import 'package:my_habit_app/models/habit.dart';
import 'package:my_habit_app/widgets/custom_bottom_nav.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int selectedTab = 0;
  DateTime selectedDate = DateTime.now();
  final DateTime today = DateTime.now();
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();

    Future.microtask(() async {
      await context.read<UserProvider>().fetchUser();
      await context.read<HabitProvider>().fetchHabits();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 400), () {
        setState(() => selectedDate = today);
        _scrollToToday();
      });
    });
  }

  void _scrollToToday() {
    const itemWidth = 70.0;
    const margin = 10.0;
    const totalWidth = itemWidth + margin;
    const range = 180;
    final todayIndex = range;
    final offset = totalWidth * todayIndex -
        (MediaQuery.of(context).size.width / 2 - itemWidth / 2);

    _scrollController.animateTo(
      offset,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOut,
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    final habitProvider = context.watch<HabitProvider>();
    final isLoading = habitProvider.isLoading;
    final isToday = _isSameDay(selectedDate, today);

    final habits = habitProvider
        .getHabitsForDate(selectedDate)
        .where((h) => h.createdAt == null ||
            !selectedDate.isBefore(
              DateTime(h.createdAt!.year, h.createdAt!.month, h.createdAt!.day),
            ))
        .toList();

    final completed =
        habits.where((h) => h.isCompletedToday(selectedDate)).toList();
    final pending =
        habits.where((h) => !h.isCompletedToday(selectedDate)).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      body: RefreshIndicator(
        onRefresh: () async {
          await context.read<UserProvider>().fetchUser();
          await habitProvider.fetchHabits();
        },
        child: Stack(
          children: [
            SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(user, habits.length),
                  _buildDateList(),
                  const SizedBox(height: 16),
                  _buildFilterRow(pending, completed),
                  const SizedBox(height: 16),
                  if (isLoading)
                    const Center(child: CircularProgressIndicator())
                  else if (selectedTab == 0 && pending.isEmpty)
                    const Center(
                        child: Text("Không còn thói quen nào chờ hoàn thành."))
                  else if (selectedTab == 1 && completed.isEmpty)
                    const Center(
                        child: Text("Chưa có thói quen nào được hoàn thành."))
                  else if (selectedTab == 0)
                    _buildHabitList(context, habitProvider, pending,
                        showActions: isToday)
                  else
                    _buildHabitList(context, habitProvider, completed,
                        showActions: false),
                ],
              ),
            ),
            if (!isToday)
              Positioned(
                right: 16,
                bottom: 90,
                child: FloatingActionButton.extended(
                  backgroundColor: Colors.red,
                  icon: const Icon(Icons.today, color: Colors.white),
                  label: const Text("Hôm nay",
                      style: TextStyle(color: Colors.white)),
                  onPressed: () {
                    setState(() => selectedDate = today);
                    _scrollToToday();
                  },
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 0),
    );
  }

  Widget _buildHeader(user, int totalHabits) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user?.name ?? 'Người dùng',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 6),
                  Text("${today.day}/${today.month}/${today.year}",
                      style: const TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              color: Colors.green,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("$totalHabits",
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold)),
                const Text("Thói quen",
                    style: TextStyle(color: Colors.white, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterRow(List pending, List completed) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _buildFilterChip(
              "Thói quen", pending.length, selectedTab == 0,
              () => setState(() => selectedTab = 0)),
          const SizedBox(width: 8),
          _buildFilterChip(
              "Đã hoàn thành", completed.length, selectedTab == 1,
              () => setState(() => selectedTab = 1)),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
      String label, int count, bool selected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? Colors.black : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Text(
          "$label - $count",
          style: TextStyle(
              color: selected ? Colors.white : Colors.black,
              fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  Widget _buildDateList() {
    const range = 180;
    return SizedBox(
      height: 90,
      child: ListView.builder(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        itemCount: range * 2 + 1,
        itemBuilder: (context, index) {
          final date = today.add(Duration(days: index - range));
          final isSelected = _isSameDay(date, selectedDate);
          final isToday = _isSameDay(date, today);
          return GestureDetector(
            onTap: () => setState(() => selectedDate = date),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 70,
              margin: const EdgeInsets.symmetric(horizontal: 5),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected ? Colors.green : Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: isToday ? Colors.red : Colors.grey.shade300,
                  width: isToday ? 2 : 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("${date.day}/${date.month}",
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : Colors.black)),
                  Text(
                    ['CN', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7']
                        [date.weekday % 7],
                    style: TextStyle(
                        fontSize: 12,
                        color: isSelected ? Colors.white : Colors.grey),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// 🧩 Danh sách thói quen (kiểu card như hình)
  Widget _buildHabitList(
      BuildContext context, HabitProvider habitProvider, List habits,
      {bool showActions = true}) {
    return Column(
      children: habits.map<Widget>((habit) {
        final isDone = habit.isCompletedToday(selectedDate);

        return Slidable(
          enabled: showActions,
          endActionPane: ActionPane(
            motion: const DrawerMotion(),
            extentRatio: 0.25,
            children: [
              SlidableAction(
                onPressed: (_) async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text("Xác nhận"),
                      content:
                          const Text("Bạn có chắc muốn xóa thói quen này không?"),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text("Hủy")),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red),
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text("Xóa"),
                        ),
                      ],
                    ),
                  );

                  if (confirm == true) {
                    final success =
                        await habitProvider.deleteHabit(habit.id);
                    if (success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('🗑️ Đã xóa thói quen!'),
                          backgroundColor: Colors.green,
                        ),
                      );
                      await habitProvider.fetchHabits();
                      setState(() {});
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('⚠️ Xóa thất bại, vui lòng thử lại!'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                },
                backgroundColor: Colors.red,
                icon: Icons.delete,
                label: 'Xóa',
              ),
            ],
          ),
          child: GestureDetector(
            onDoubleTap: () => _showEditDialog(context, habitProvider, habit),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFD8F3DC),
                borderRadius: BorderRadius.circular(40),
              ),
              child: Row(
                children: [
                  // 🌿 Icon chung
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child:
                        const Icon(Icons.eco, color: Colors.green, size: 28),
                  ),
                  const SizedBox(width: 16),

                  // Tên + mô tả
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          habit.tenThoiQuen,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          habit.moTa?.isNotEmpty == true
                              ? habit.moTa!
                              : "No description",
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 🟢 Nút tròn hoàn thành
                  InkWell(
                    onTap: !showActions || isDone
                        ? null
                        : () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text("Xác nhận"),
                                content: Text(
                                    "Đánh dấu '${habit.tenThoiQuen}' là hoàn thành hôm nay?"),
                                actions: [
                                  TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, false),
                                      child: const Text("Hủy")),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green),
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: const Text("Hoàn thành"),
                                  ),
                                ],
                              ),
                            );

                            if (confirm == true) {
                              final success = await habitProvider
                                  .completeHabit(habit.id);
                              if (success) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        '🎯 Đã hoàn thành: ${habit.tenThoiQuen}!'),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                                await habitProvider.fetchHabits();
                                setState(() {});
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content:
                                        Text('⚠️ Hoàn thành thất bại!'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            }
                          },
                    borderRadius: BorderRadius.circular(100),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDone ? Colors.green : Colors.transparent,
                        border: Border.all(
                          color: isDone ? Colors.green : Colors.white,
                          width: 2,
                        ),
                      ),
                      child: isDone
                          ? const Icon(Icons.check,
                              color: Colors.white, size: 18)
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  /// ✏️ Hộp thoại chỉnh sửa
  Future<void> _showEditDialog(
      BuildContext context, HabitProvider provider, Habit habit) async {
    final nameCtrl = TextEditingController(text: habit.tenThoiQuen);
    final descCtrl = TextEditingController(text: habit.moTa ?? '');
    String timeOfDay = habit.timeOfDay;
    bool reminder = habit.reminder == 1;
    DateTime? endDate = habit.endDate;

    await showDialog(
      context: context,
      builder: (_) {
        return StatefulBuilder(builder: (context, setModalState) {
          return AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text("Cập nhật thói quen"),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration:
                        const InputDecoration(labelText: "Tên thói quen"),
                  ),
                  TextField(
                    controller: descCtrl,
                    decoration: const InputDecoration(labelText: "Mô tả"),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: timeOfDay,
                    items: const [
                      DropdownMenuItem(
                          value: 'morning', child: Text('Buổi sáng')),
                      DropdownMenuItem(
                          value: 'afternoon', child: Text('Buổi chiều')),
                      DropdownMenuItem(
                          value: 'evening', child: Text('Buổi tối')),
                      DropdownMenuItem(value: 'night', child: Text('Buổi đêm')),
                    ],
                    onChanged: (v) => setModalState(() => timeOfDay = v!),
                    decoration: const InputDecoration(labelText: "Thời điểm"),
                  ),
                  SwitchListTile(
                    value: reminder,
                    onChanged: (v) => setModalState(() => reminder = v),
                    title: const Text("Lời nhắc nhở"),
                  ),
                  const SizedBox(height: 8),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(endDate == null
                        ? "Ngày kết thúc: Chưa chọn"
                        : "Ngày kết thúc: ${DateFormat('dd/MM/yyyy').format(endDate!)}"),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: endDate ?? DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate:
                            DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null) setModalState(() => endDate = picked);
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Hủy")),
              ElevatedButton(
                style:
                    ElevatedButton.styleFrom(backgroundColor: Colors.green),
                onPressed: () async {
                  final data = {
                    'ten_thoi_quen': nameCtrl.text.trim(),
                    'mo_ta': descCtrl.text.trim(),
                    'time_of_day': timeOfDay,
                    'reminder': reminder ? 1 : 0,
                    'end_date':
                        endDate != null ? endDate!.toIso8601String() : null,
                  };

                  final ok = await provider.updateHabit(habit.id, data);
                  if (ok) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('✅ Cập nhật thành công!')));
                    await provider.fetchHabits();
                    if (context.mounted) Navigator.pop(context);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('⚠️ Lỗi khi cập nhật, thử lại sau.')));
                  }
                },
                child: const Text("Lưu thay đổi"),
              ),
            ],
          );
        });
      },
    );
  }
}
