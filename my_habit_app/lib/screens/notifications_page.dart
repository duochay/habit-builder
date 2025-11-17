import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:my_habit_app/services/api_service.dart';
import 'package:my_habit_app/widgets/custom_bottom_nav.dart';
import 'package:intl/intl.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  List<Map<String, dynamic>> _notifications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchNotifications();
  }

  /// 🔹 Gọi API lấy danh sách thông báo từ server
  Future<void> _fetchNotifications() async {
    try {
      setState(() => _isLoading = true);
      final res = await ApiService.getNotifications();

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data is List) {
          setState(() {
            _notifications = List<Map<String, dynamic>>.from(data);
          });
        }
      } else {
        debugPrint("⚠️ Lỗi tải thông báo: ${res.statusCode}");
      }
    } catch (e) {
      debugPrint("❌ Lỗi khi fetch notifications: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  /// 🗑️ Xóa tất cả thông báo (chỉ local hiển thị, không xoá DB)
  Future<void> _clearNotifications() async {
    setState(() => _notifications.clear());
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Đã xóa tất cả thông báo hiển thị.")),
    );
  }

  /// 📆 Hiển thị thời gian dễ đọc
  String _formatTime(String? isoTime) {
    if (isoTime == null) return '';
    try {
      final date = DateTime.parse(isoTime);
      final diff = DateTime.now().difference(date);
      if (diff.inMinutes < 1) return tr('just_now');
      if (diff.inMinutes < 60) return '${diff.inMinutes} ${tr('minutes_ago')}';
      if (diff.inHours < 24) return '${diff.inHours} ${tr('hours_ago')}';
      if (diff.inDays < 7) return '${diff.inDays} ${tr('days_ago')}';
      return DateFormat('dd/MM/yyyy HH:mm').format(date);
    } catch (_) {
      return isoTime ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF8),
      appBar: AppBar(
        title: Text(tr('notifications')),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        actions: [
          if (_notifications.isNotEmpty)
            IconButton(
              icon: const Icon(Remix.delete_bin_5_line, color: Colors.red),
              tooltip: tr('clear_all'),
              onPressed: _clearNotifications,
            )
        ],
      ),

      /// ✅ Thanh điều hướng chung
      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 1),

      body: RefreshIndicator(
        onRefresh: _fetchNotifications,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _notifications.isEmpty
                ? _buildEmptyState()
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _notifications.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final n = _notifications[index];
                      return _buildNotificationCard(n);
                    },
                  ),
      ),

      /// 🔔 Nút thêm thông báo test (tùy chọn)
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.indigo,
        child: const Icon(Remix.refresh_line, color: Colors.white),
        tooltip: "Làm mới",
        onPressed: _fetchNotifications,
      ),
    );
  }

  /// 📨 1 thông báo
  Widget _buildNotificationCard(Map<String, dynamic> item) {
    final message = item['message'] ?? 'Thông báo';
    final createdAt = item['created_at'] ?? '';
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: ListTile(
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: Colors.indigo.withOpacity(0.15),
          child: const Icon(Remix.notification_3_line, color: Colors.indigo),
        ),
        title: Text(
          message,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
        subtitle: Text(
          _formatTime(createdAt),
          style: const TextStyle(color: Colors.grey, fontSize: 12),
        ),
      ),
    );
  }

  /// 🚫 Trạng thái khi không có thông báo
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Remix.notification_off_line,
                size: 80, color: Colors.grey),
            const SizedBox(height: 12),
            Text(
              tr('no_notifications'),
              style: const TextStyle(color: Colors.grey, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: _fetchNotifications,
              icon: const Icon(Remix.refresh_line),
              label: const Text("Làm mới"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            )
          ],
        ),
      ),
    );
  }
}
