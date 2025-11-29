import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fyp_feedback_flow/core/app_constants.dart';
import 'package:get/get.dart';
import 'package:fyp_feedback_flow/routes/app_routes.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/repository/auth_repository.dart';

class SplashController extends GetxController
    with GetSingleTickerProviderStateMixin {
  static SplashController get instance => Get.find();

  late AnimationController animationController;
  late Animation<double> scaleAnimation;

  final AuthRepository _authRepository = AuthRepository.instance;

  @override
  void onInit() {
    super.onInit();
    initAnimations();
    checkAuthenticationStatus();
  }

  void initAnimations() {
    animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);

    scaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: animationController, curve: Curves.easeInOut),
    );
  }

  Future<void> checkAuthenticationStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final userType =
        prefs.getString(AppConstants.userTypeKey)?.toLowerCase().toString() ??
        '';
    try {
      // Wait for 3 seconds for splash screen to show
      await Future.delayed(const Duration(seconds: 3));

      // Stop animation
      animationController.stop();

      // Check if user is logged in
      final bool isLoggedIn = await _authRepository.isUserLoggedIn();

      // Navigate to appropriate screen
      if (isLoggedIn) {
        if (userType == AppConstants.transportHead) {
          Get.offNamed(AppRoutes.adminDashboardScreen);
        } else if (userType == AppConstants.student) {
          Get.offNamed(AppRoutes.homeScreen);
        } else if (userType == AppConstants.facultyStaff) {
          Get.offNamed(AppRoutes.homeScreen);
        } else if (userType == AppConstants.driverConductor) {
          Get.offNamed(AppRoutes.driverConductorDashboardScreen);
        } else {
          Get.offNamed(AppRoutes.getStartedScreen);
        }
      } else {
        Get.offNamed(AppRoutes.getStartedScreen);
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error in splash screen: $e');
      }
      // If there's any error, redirect to login screen
      Get.offNamed(AppRoutes.getStartedScreen);
    }
  }

  @override
  void onClose() {
    animationController.dispose();
    super.onClose();
  }
}
