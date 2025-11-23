import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/repository/auth_repository.dart';
import '../../../routes/app_routes.dart';
import '../widget/menu_items.dart';

class HomeController extends GetxController {
  final List<HomeMenuItem> menuItems = [
    HomeMenuItem(
      title: 'Type Feedback',
      icon: Icons.feedback,
      route: AppRoutes.feedbackScreen,
      color: Colors.blue,
      gradient: const LinearGradient(
        colors: [Colors.blue, Colors.lightBlue],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    HomeMenuItem(
      title: 'View Feedback',
      icon: Icons.view_list,
      route: AppRoutes.viewFeedbackScreen,
      color: Colors.orange,
      gradient: const LinearGradient(
        colors: [Colors.orange, Colors.amber],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    HomeMenuItem(
      title: 'Generate QR Code',
      icon: Icons.qr_code,
      route: AppRoutes.qrCodeScreen,
      color: Colors.green,
      gradient: const LinearGradient(
        colors: [Colors.green, Colors.lightGreen],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    HomeMenuItem(
      title: 'Profile Settings',
      icon: Icons.person,
      route: AppRoutes.profileScreen,
      color: Colors.purple,
      gradient: const LinearGradient(
        colors: [Colors.purple, Colors.deepPurple],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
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
