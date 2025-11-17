import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:my_habit_app/widgets/custom_bottom_nav.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  String _language = "Tiếng Việt";

  @override
  void initState() {
    super.initState();
    _loadLanguage();
  }

  /// 🧩 Load ngôn ngữ đã lưu từ SharedPreferences
  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLang = prefs.getString("language") ?? "vi";
    setState(() {
      _language = savedLang == "vi" ? "Tiếng Việt" : "English";
    });
  }

  /// 💾 Lưu ngôn ngữ được chọn
  Future<void> _saveLanguage(String langCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("language", langCode);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF8),
      appBar: AppBar(
        title: Text("settings".tr()),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),

      /// ✅ Dùng thanh điều hướng chung
      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 4),

      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            _buildSettingItem(
              icon: Icons.person_outline,
              title: "personal_info".tr(),
              subtitle: "Xem và chỉnh sửa hồ sơ của bạn",
              onTap: () => context.push('/settings/profile'),
            ),
            _buildSettingItem(
              icon: Icons.feedback_outlined,
              title: "feedback".tr(),
              subtitle: "Gửi phản hồi hoặc báo lỗi",
              onTap: () => _showFeedbackDialog(context),
            ),
            _buildSettingItem(
              icon: Icons.language_outlined,
              title: "language".tr(),
              subtitle: _language,
              onTap: () => _showLanguageSheet(context),
            ),
            const SizedBox(height: 30),
            Center(
              child: TextButton.icon(
                onPressed: () => _confirmLogout(context),
                icon: const Icon(Icons.logout, color: Colors.red),
                label: Text("logout".tr(),
                    style: const TextStyle(color: Colors.red)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ⚙️ Tạo item trong danh sách cài đặt
  Widget _buildSettingItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.indigo.shade50,
          child: Icon(icon, color: Colors.indigo),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle,
            style: const TextStyle(fontSize: 12, color: Colors.grey)),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }

  /// 💬 Gửi phản hồi
  void _showFeedbackDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text("feedback".tr()),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: "Nhập nội dung phản hồi...".tr(),
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("cancel".tr())),
          ElevatedButton(
            onPressed: () async {
              final feedback = controller.text.trim();
              if (feedback.isEmpty) {
                Fluttertoast.showToast(msg: "Vui lòng nhập nội dung!");
                return;
              }

              final prefs = await SharedPreferences.getInstance();
              List<String> feedbacks = prefs.getStringList("feedbacks") ?? [];
              feedbacks.add(feedback);
              await prefs.setStringList("feedbacks", feedbacks);

              Navigator.pop(context);
              Fluttertoast.showToast(msg: "feedback_thanks".tr());
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
            child: Text("Gửi".tr()),
          ),
        ],
      ),
    );
  }

  /// 🌍 Tùy chọn ngôn ngữ
  void _showLanguageSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          children: [
            Center(
              child: Text(
                "choose_language".tr(),
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ),
            const SizedBox(height: 16),

            // 🇻🇳 Tiếng Việt
            ListTile(
              leading: const Icon(Icons.language, color: Colors.indigo),
              title: Text("vietnamese".tr()),
              onTap: () async {
                await context.setLocale(const Locale('vi'));
                await _saveLanguage("vi");
                setState(() => _language = "Tiếng Việt");
                Navigator.pop(context);
                Fluttertoast.showToast(msg: "Đã chuyển sang Tiếng Việt 🇻🇳");
              },
            ),

            // 🇬🇧 English
            ListTile(
              leading: const Icon(Icons.language, color: Colors.indigo),
              title: Text("english".tr()),
              onTap: () async {
                await context.setLocale(const Locale('en'));
                await _saveLanguage("en");
                setState(() => _language = "English");
                Navigator.pop(context);
                Fluttertoast.showToast(msg: "Switched to English 🇬🇧");
              },
            ),
          ],
        ),
      ),
    );
  }

  /// 🔐 Xác nhận đăng xuất
  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text("confirm".tr()),
        content: Text("logout_confirm".tr()),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("cancel".tr())),
          ElevatedButton(
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.clear();
              Navigator.pop(context);
              Fluttertoast.showToast(msg: "logout_success".tr());
              context.go('/auth');
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: Text("logout".tr()),
          ),
        ],
      ),
    );
  }
}
