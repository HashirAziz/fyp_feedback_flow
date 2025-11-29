import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/repository/auth_repository.dart';
import '../../../routes/app_routes.dart';
import '../widget/menu_items.dart';

class HomeController extends GetxController {
  final List<HomeMenuItem> menuItems = [
    HomeMenuItem(
      title: 'Feedback',
      subtitle: 'Share your experience',
      icon: Icons.feedback_rounded,
      route: AppRoutes.feedbackScreen,
      color: const Color(0xFF3B82F6),
    ),
    HomeMenuItem(
      title: 'View Feedback',
      subtitle: 'Check responses',
      icon: Icons.view_list_rounded,
      route: AppRoutes.viewFeedbackScreen,
      color: const Color(0xFFF59E0B),
    ),
    HomeMenuItem(
      title: 'QR Code',
      subtitle: 'Generate codes',
      icon: Icons.qr_code_2_rounded,
      route: AppRoutes.qrCodeScreen,
      color: const Color(0xFF10B981),
    ),
    HomeMenuItem(
      title: 'Fee Challan',
      subtitle: 'Upload documents',
      icon: Icons.receipt_long_rounded,
      route: AppRoutes.uploadFeeChallanScreen,
      color: const Color(0xFF8B5CF6),
    ),
    HomeMenuItem(
      title: 'Chat Support',
      subtitle: 'Get help instantly',
      icon: Icons.chat_bubble_outline_rounded,
      route: AppRoutes.chatbotScreen,
      color: const Color(0xFFEF4444),
    ),
    HomeMenuItem(
      title: 'Profile',
      subtitle: 'Manage account',
      icon: Icons.person_outline_rounded,
      route: AppRoutes.profileScreen,
      color: const Color(0xFF6B7280),
    ),
  ];

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    final firebaseAuth =
        Get.isRegistered<AuthRepository>()
            ? Get.find<AuthRepository>()
            : AuthRepository();
    await firebaseAuth.logout();
    Get.offAllNamed(AppRoutes.loginScreen);
  }
}
