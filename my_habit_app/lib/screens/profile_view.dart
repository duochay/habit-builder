import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:my_habit_app/providers/user_provider.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF8),
      appBar: AppBar(
        title: const Text(
          "Thông tin cá nhân",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () {
            // ✅ Quay lại trang Cài đặt (đảm bảo đúng route)
            context.go('/settings');
          },
        ),
      ),

      body: Consumer<UserProvider>(
        builder: (context, userProvider, _) {
          if (userProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (userProvider.errorMessage != null) {
            return Center(
              child: Text(
                "Lỗi: ${userProvider.errorMessage}",
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          final user = userProvider.user;
          if (user == null) {
            return const Center(
              child: Text(
                "Không có dữ liệu người dùng.\nVui lòng đăng nhập lại.",
                textAlign: TextAlign.center,
              ),
            );
          }

          // 🗓️ Định dạng ngày tham gia (từ createdAt trong DB)
          final joinDate = user.createdAt != null
              ? DateFormat('dd/MM/yyyy').format(DateTime.parse(user.createdAt!))
              : "Chưa xác định";

          // 🖼️ Ảnh đại diện (ưu tiên từ DB)
          final ImageProvider avatarImage = user.profilePictureUrl != null &&
                  user.profilePictureUrl!.isNotEmpty
              ? NetworkImage(user.profilePictureUrl!)
              : const AssetImage("assets/images/oip.jpg");

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
            child: Column(
              children: [
                // 🌿 Ảnh đại diện
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: CircleAvatar(
                    radius: 55,
                    backgroundImage: avatarImage,
                  ),
                ),

                const SizedBox(height: 14),

                // 👤 Tên người dùng
                Text(
                  user.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),

                // ✉️ Email
                Text(
                  user.email,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 25),

                // 🪙 Thông tin điểm & ngày tham gia
                _buildInfoCard(
                  icon: Icons.star,
                  title: "Điểm hiện tại",
                  value: "${user.totalPoints}",
                  iconColor: Colors.amber[700]!,
                ),
                _buildInfoCard(
                  icon: Icons.calendar_today,
                  title: "Ngày tham gia",
                  value: joinDate,
                  iconColor: Colors.indigo,
                ),

                const SizedBox(height: 30),

                // 🔧 Nút cập nhật
                ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Tính năng cập nhật sẽ được bổ sung sau ✨"),
                      ),
                    );
                  },
                  icon: const Icon(Icons.edit),
                  label: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                    child: Text("Cập nhật thông tin",
                        style: TextStyle(fontSize: 16)),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// 🎨 Thẻ hiển thị thông tin cá nhân
  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
    required Color iconColor,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        trailing: Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }
}
