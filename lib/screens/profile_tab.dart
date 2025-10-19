import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:animate_do/animate_do.dart';
import '../controller/profile_controller.dart';
import '../controller/main_controller.dart';
import 'edit_profile_page.dart';
import 'feedback_list_page.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
    AnimationController(vsync: this, duration: const Duration(seconds: 20))
      ..repeat(); // Infinite animation
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ---- BUBBLE WIDGET ----
  Widget _buildBubble(double size, double top, double left, int delay) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, child) {
        double animationValue =
        sin((_controller.value * 2 * pi) + delay); // Smooth floating
        return Positioned(
          top: top + animationValue * 15,
          left: left,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.15),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ProfileController profileController = Get.find<ProfileController>();
    final MainController mainController = Get.find<MainController>();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: RefreshIndicator(
        onRefresh: profileController.refreshProfile,
        child: Stack(
          children: [
            // ---- BUBBLE BACKGROUND ----
            Positioned.fill(
              child: Stack(
                children: [
                  _buildBubble(80, 100, 30, 0),
                  _buildBubble(50, 200, 120, 2),
                  _buildBubble(100, 400, 80, 4),
                  _buildBubble(60, 250, 250, 1),
                  _buildBubble(90, 500, 200, 3),
                  _buildBubble(40, 150, 300, 5),
                ],
              ),
            ),

            // ---- MAIN CONTENT ----
            SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  // ---- HEADER ----
                  Stack(
                    children: [
                      // Gradient background
                      Container(
                        height: 320,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF4A90E2), Color(0xFF6BCB77)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(40),
                            bottomRight: Radius.circular(40),
                          ),
                        ),
                      ),

                      // ---- PROFILE CONTENT ----
                      Positioned.fill(
                        child: SafeArea(
                          child: Column(
                            children: [
                              const SizedBox(height: 32),

                              // Avatar
                              ZoomIn(
                                delay: const Duration(milliseconds: 300),
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: const LinearGradient(
                                      colors: [Colors.white, Colors.white70],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.25),
                                        blurRadius: 20,
                                        spreadRadius: 2,
                                      )
                                    ],
                                  ),
                                  child: CircleAvatar(
                                    radius: 65,
                                    backgroundColor: Colors.white,
                                    child: Obx(() {
                                      final user =
                                          mainController.currentUser.value;
                                      if (user == null) {
                                        return const Icon(Icons.person,
                                            size: 70, color: Color(0xFF4A90E2));
                                      }

                                      // Condition: male/female icon
                                      if (user.fullName
                                          .toLowerCase()
                                          .contains("women")) {
                                        return const Icon(Icons.female,
                                            size: 70, color: Colors.pink);
                                      } else if (user.fullName
                                          .toLowerCase()
                                          .contains("men")) {
                                        return const Icon(Icons.male,
                                            size: 70, color: Colors.blue);
                                      } else {
                                        return const Icon(Icons.person,
                                            size: 70, color: Color(0xFF4A90E2));
                                      }
                                    }),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 20),

                              // User info
                              Obx(() {
                                final user = mainController.currentUser.value;
                                if (user == null) return const SizedBox.shrink();

                                return Column(
                                  children: [
                                    FadeInDown(
                                      delay: const Duration(milliseconds: 500),
                                      child: Text(
                                        user.fullName,
                                        style: const TextStyle(
                                          fontSize: 40,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    FadeInUp(
                                      delay: const Duration(milliseconds: 600),
                                      child: Text(
                                        user.email,
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.white.withOpacity(0.9),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              }),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 40),

                  // ---- MENU ----
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    child: Column(
                      children: [
                        _buildMenuTile(
                          icon: Icons.edit,
                          title: "Edit Profile",
                          subtitle: "Update your personal information",
                          iconColor: Colors.blue,
                          onTap: () {
                            final user = mainController.getCurrentUser();
                            if (user != null) {
                              Get.to(() => EditProfilePage(user: user));
                            }
                          },
                        ),
                        _buildMenuTile(
                          icon: Icons.lock_outline,
                          title: "Privacy & Security",
                          subtitle: "Control your privacy settings",
                          iconColor: Colors.green,
                          onTap: profileController.showPrivacySettings,
                        ),
                        _buildMenuTile(
                          icon: Icons.help_outline,
                          title: "Help & Support",
                          subtitle: "Get help or contact support",
                          iconColor: Colors.purple,
                          onTap: profileController.showHelpSupport,
                        ),
                        _buildMenuTile(
                          icon: Icons.feedback,
                          title: "View Feedback",
                          subtitle: "See submitted feedback & responses",
                          iconColor: Colors.deepPurple,
                          onTap: () {
                            Get.to(() => const FeedbackListPage());
                          },
                        ),
                        _buildMenuTile(
                          icon: Icons.info_outline,
                          title: "App Info",
                          subtitle: "Version, updates, and more",
                          iconColor: Colors.indigo,
                          onTap: () {
                            Get.dialog(
                              AlertDialog(
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20)),
                                title: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.indigo.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Icon(Icons.medical_services,
                                          color: Colors.indigo, size: 28),
                                    ),
                                    const SizedBox(width: 12),
                                    const Text('MediCare',
                                        style: TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold)),
                                  ],
                                ),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildAppInfoRow('Version', '1.0.0'),
                                    const SizedBox(height: 8),
                                    _buildAppInfoRow('Build', '2024.12.20'),
                                    const SizedBox(height: 8),
                                    _buildAppInfoRow('Platform', 'Flutter'),
                                    const SizedBox(height: 16),
                                    const Text(
                                      'Your personal medicine reminder and health companion.',
                                      style: TextStyle(
                                          fontSize: 14, color: Colors.grey),
                                    ),
                                  ],
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Get.back(),
                                    child: const Text('OK'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        _buildMenuTile(
                          icon: Icons.logout,
                          title: "Logout",
                          subtitle: "Sign out of your account",
                          iconColor: Colors.red,
                          onTap: profileController.logout,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---- MENU TILE ----
  Widget _buildMenuTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return FadeInUp(
      duration: const Duration(milliseconds: 400),
      child: Container(
        margin: const EdgeInsets.only(bottom: 18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.9),
                    Colors.white.withOpacity(0.7)
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: ListTile(
                contentPadding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                leading: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: iconColor, size: 26),
                ),
                title: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                subtitle: Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                  ),
                ),
                trailing: Icon(
                  Icons.arrow_forward_ios,
                  size: 18,
                  color: Colors.grey[400],
                ),
                onTap: onTap,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---- APP INFO ROW ----
  Widget _buildAppInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 14, fontWeight: FontWeight.w500, color: Colors.grey)),
        Text(value,
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2C3E50))),
      ],
    );
  }
}
