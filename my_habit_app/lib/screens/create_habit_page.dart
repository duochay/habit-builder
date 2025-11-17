import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:my_habit_app/providers/habit_provider.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:my_habit_app/widgets/custom_bottom_nav.dart';

class CreateHabitPage extends StatefulWidget {
  final String? initialName;
  const CreateHabitPage({super.key, this.initialName});

  @override
  State<CreateHabitPage> createState() => _CreateHabitPageState();
}

class _CreateHabitPageState extends State<CreateHabitPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  final TextEditingController _descController = TextEditingController();

  String repeatType = 'daily';
  int repeatDay = 1;
  String timeOfDay = 'morning';
  bool reminder = false;

  // 🟢 Thêm biến cho ngày kết thúc
  bool enableEndDate = false;
  DateTime? endDate;

  List<int> selectedWeekdays = [];
  List<int> selectedMonthDays = [];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName ?? "");
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final green = Colors.green.shade600;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: green,
        title: const Text(
          'Tạo thói quen',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInputCard(),
              const SizedBox(height: 25),

              _buildSectionTitle("Khoảng thời gian & sự lặp lại", green),
              const SizedBox(height: 12),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildChoiceChip("Hằng ngày", "daily", green),
                  _buildChoiceChip("Hằng tuần", "weekly", green),
                  _buildChoiceChip("Hằng tháng", "monthly", green),
                ],
              ),
              const SizedBox(height: 16),

              if (repeatType == 'daily') _buildDailySelector(green),
              if (repeatType == 'weekly') _buildWeeklySelector(green),
              if (repeatType == 'monthly') _buildMonthlySelector(green),

              const SizedBox(height: 25),
              _buildSectionTitle("Thời gian trong ngày", green),
              const SizedBox(height: 12),

              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 3.5,
                children: [
                  _buildTimeChip('Buổi sáng', 'morning', Icons.wb_sunny, green),
                  _buildTimeChip(
                      'Buổi chiều', 'afternoon', Icons.wb_sunny_outlined, green),
                  _buildTimeChip(
                      'Buổi tối', 'evening', Icons.cloud_outlined, green),
                  _buildTimeChip(
                      'Buổi đêm', 'night', Icons.nightlight_round, green),
                ],
              ),

              const SizedBox(height: 25),
              SwitchListTile(
                value: reminder,
                onChanged: (v) => setState(() => reminder = v),
                activeColor: green,
                title: const Text('Lời nhắc nhở'),
                secondary: Icon(Icons.notifications_outlined, color: green),
              ),

              const Divider(height: 32),

              /// 🟢 Thêm phần Ngày kết thúc
              SwitchListTile(
                value: enableEndDate,
                onChanged: (v) => setState(() => enableEndDate = v),
                activeColor: green,
                title: const Text('Ngày kết thúc'),
                secondary: Icon(Remix.calendar_event_line, color: green),
              ),

              if (enableEndDate)
                ListTile(
                  leading: const Icon(Icons.date_range, color: Colors.green),
                  title: Text(
                    endDate == null
                        ? 'Chọn ngày kết thúc'
                        : DateFormat('dd/MM/yyyy').format(endDate!),
                    style: const TextStyle(fontSize: 16),
                  ),
                  trailing: const Icon(Icons.keyboard_arrow_down),
                  onTap: _selectEndDate,
                ),

              const SizedBox(height: 35),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    backgroundColor: green,
                  ),
                  onPressed: _submit,
                  child: const Text(
                    'Tạo thói quen',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 2),
    );
  }

  /// 🧱 Widget tiêu đề section
  Widget _buildSectionTitle(String title, Color color) {
    return Text(
      title,
      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
    );
  }

  /// 📋 Nhập tên & mô tả
  Widget _buildInputCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Tên thói quen *',
                prefixIcon: Icon(Icons.flag_outlined, color: Colors.green),
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  v == null || v.isEmpty ? 'Nhập tên thói quen' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Mô tả',
                prefixIcon: Icon(Icons.notes_outlined, color: Colors.green),
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 🔁 Lặp lại hằng ngày
  Widget _buildDailySelector(Color green) {
    return Row(
      children: [
        const Text("Mỗi"),
        const SizedBox(width: 8),
        DropdownButton<int>(
          value: repeatDay,
          items: List.generate(30, (i) => i + 1)
              .map((e) => DropdownMenuItem(value: e, child: Text("$e")))
              .toList(),
          onChanged: (v) {
            setState(() => repeatDay = v ?? 1);
          },
        ),
        const Text("ngày"),
      ],
    );
  }

  /// 🔁 Lặp lại hằng tuần
  Widget _buildWeeklySelector(Color green) {
    const days = ['CN', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          children: List.generate(7, (i) {
            return FilterChip(
              label: Text(days[i]),
              selected: selectedWeekdays.contains(i == 0 ? 7 : i),
              selectedColor: green,
              checkmarkColor: Colors.white,
              onSelected: (val) {
                setState(() {
                  final dayValue = i == 0 ? 7 : i;
                  if (val) {
                    selectedWeekdays.add(dayValue);
                  } else {
                    selectedWeekdays.remove(dayValue);
                  }
                });
              },
            );
          }),
        ),
      ],
    );
  }

  /// 🔁 Lặp lại hằng tháng
  Widget _buildMonthlySelector(Color green) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: List.generate(31, (i) {
            final day = i + 1;
            return FilterChip(
              label: Text(day.toString()),
              selected: selectedMonthDays.contains(day),
              selectedColor: green,
              checkmarkColor: Colors.white,
              onSelected: (val) {
                setState(() {
                  if (val) {
                    selectedMonthDays.add(day);
                  } else {
                    selectedMonthDays.remove(day);
                  }
                });
              },
            );
          }),
        ),
      ],
    );
  }

  /// ☀️ Buổi sáng / chiều / tối / đêm
  Widget _buildTimeChip(
      String label, String value, IconData icon, Color green) {
    final isSelected = timeOfDay == value;
    return ChoiceChip(
      avatar: Icon(icon,
          size: 20, color: isSelected ? Colors.white : Colors.black54),
      label: Text(label),
      selected: isSelected,
      selectedColor: green,
      backgroundColor: Colors.grey.shade200,
      labelStyle: TextStyle(
        fontSize: 14,
        color: isSelected ? Colors.white : Colors.black,
      ),
      onSelected: (_) => setState(() => timeOfDay = value),
    );
  }

  /// 📅 Chọn ngày kết thúc
  Future<void> _selectEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: endDate ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
      locale: const Locale('vi', 'VN'),
    );
    if (picked != null) {
      setState(() => endDate = picked);
    }
  }

  /// 🟢 Submit tạo thói quen
  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      final habitData = {
        'ten_thoi_quen': _nameController.text.trim(),
        'mo_ta': _descController.text.trim(),
        'repeat_type': repeatType,
        'repeat_day': repeatDay,
        'repeat_days': repeatType == 'weekly' ? selectedWeekdays : [],
        'month_days': repeatType == 'monthly' ? selectedMonthDays : [],
        'time_of_day': timeOfDay,
        'reminder': reminder ? 1 : 0,
        'end_date': enableEndDate && endDate != null
            ? endDate!.toIso8601String()
            : null,
        'created_at': DateTime.now().toIso8601String(),
      };

      final provider = context.read<HabitProvider>();
      final success = await provider.createHabit(habitData);

      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tạo thói quen thành công!')),
        );
        await provider.fetchHabits();
        Future.delayed(const Duration(milliseconds: 600), () {
          if (mounted) context.go('/');
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Không thể tạo thói quen. Vui lòng thử lại.')),
        );
      }
    }
  }

  /// 🔘 Nút chọn loại lặp lại
  Widget _buildChoiceChip(String label, String value, Color green) {
    return ChoiceChip(
      label: Text(label),
      selected: repeatType == value,
      selectedColor: green,
      backgroundColor: Colors.grey.shade200,
      labelStyle: TextStyle(
        color: repeatType == value ? Colors.white : Colors.black,
        fontWeight: FontWeight.w500,
      ),
      onSelected: (_) => setState(() => repeatType = value),
    );
  }
}
