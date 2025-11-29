import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp_feedback_flow/routes/app_routes.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../services/user_service.dart';
import '../../signup/models/user_model.dart';

class LoginScreenController extends GetxController {
  late AnimationController animationController;
  late Animation<double> scaleAnimation;
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final UserService _userService = Get.put(UserService());

  RxBool isLoading = false.obs;
  RxBool passwordVisible = false.obs;

  void togglePasswordVisibility() {
    passwordVisible.value = !passwordVisible.value;
  }

  @override
  void onClose() {
    animationController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  // Fetch user data and store in UserService
  Future<UserModel?> _fetchAndStoreUserData(String uid) async {
    try {
      final userData = await _userService.fetchUserData(uid);
      if (userData != null) {
        _userService.setUser(userData);
        print('User data stored in UserService: ${userData.name}');
      }
      return userData;
    } catch (e) {
      debugPrint('Error fetching and storing user data: $e');
      return null;
    }
  }

  // Navigate based on user role
  void _navigateBasedOnUserRole(String userRole) {
    final role = userRole.toLowerCase();

    switch (role) {
      case 'student':
      case 'faculty/staff':
        Get.offAllNamed(AppRoutes.homeScreen);
        break;
      case 'transporthead':
      case 'admin':
        Get.offAllNamed(AppRoutes.adminDashboardScreen);
        break;
      case 'driver/conductor':
        Get.offAllNamed(AppRoutes.driverConductorDashboardScreen);
        break;
      default:
        Get.snackbar(
          'Error',
          'Unknown user role: $userRole',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        // Default to home screen for unknown roles
        Get.offAllNamed(AppRoutes.homeScreen);
    }
  }

  Future<void> signInWithEmailPassword() async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter both email and password.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    isLoading.value = true;

    try {
      final UserCredential userCredential = await auth
          .signInWithEmailAndPassword(
            email: emailController.text.trim(),
            password: passwordController.text.trim(),
          );

      final User? user = userCredential.user;

      if (user != null) {
        // Fetch user data and store in UserService
        final userData = await _fetchAndStoreUserData(user.uid);

        if (userData != null) {
          // Save user type to shared preferences
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('userType', userData.userType);

          // Navigate based on user role
          _navigateBasedOnUserRole(userData.userType);
        } else {
          // If no user data found, show role selection dialog
          await _handleNewUser(user);
        }
      } else {
        Get.snackbar(
          'Error',
          'Login failed. Please try again.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } on FirebaseAuthException catch (e) {
      _handleAuthError(e);
    } catch (e) {
      Get.snackbar(
        'Error',
        'An unexpected error occurred. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      debugPrint('Login error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Handle new user (no existing data in Firestore)
  Future<void> _handleNewUser(User user) async {
    final String? selectedUserType = await Get.dialog<String>(
      AlertDialog(
        title: const Text('Select User Type'),
        content: const Text('No user data found. Please select your role:'),
        actions: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.school),
                title: const Text('Student'),
                onTap: () => Get.back(result: 'student'),
              ),
              ListTile(
                leading: const Icon(Icons.work),
                title: const Text('Faculty/Staff'),
                onTap: () => Get.back(result: 'faculty/staff'),
              ),
              ListTile(
                leading: const Icon(Icons.admin_panel_settings),
                title: const Text('Transport Head'),
                onTap: () => Get.back(result: 'transporthead'),
              ),
              ListTile(
                leading: const Icon(Icons.directions_bus),
                title: const Text('Driver/Conductor'),
                onTap: () => Get.back(result: 'driver/conductor'),
              ),
            ],
          ),
        ],
      ),
    );

    if (selectedUserType != null) {
      // Create basic user data in Firestore
      final userData = {
        'userType': selectedUserType,
        'email': user.email,
        'name': user.email?.split('@').first ?? 'User',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await _firestore.collection('users').doc(user.uid).set(userData);

      // Create appropriate user model and store in UserService
      final userModel = await _createUserModel(
        user.uid,
        selectedUserType,
        userData,
      );
      if (userModel != null) {
        _userService.setUser(userModel);

        // Save to shared preferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('userType', selectedUserType);

        _navigateBasedOnUserRole(selectedUserType);
      }
    } else {
      Get.snackbar(
        'Error',
        'Please select a user role to continue.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Create appropriate user model based on type
  Future<UserModel?> _createUserModel(
    String uid,
    String userType,
    Map<String, dynamic> data,
  ) async {
    switch (userType.toLowerCase()) {
      case 'student':
        return StudentModel(
          uid: uid,
          email: data['email'] ?? '',
          name: data['name'] ?? '',
          password: '',
          systemId: '',
          shift: 'Morning',
          semester: '',
          department: '',
          busNumber: '',
          phoneNumber: '',
          feeStatus: 'Not Uploaded',
          createdAt: DateTime.now().toIso8601String(),
        );

      case 'faculty/staff':
        return FacultyStaffModel(
          uid: uid,
          email: data['email'] ?? '',
          name: data['name'] ?? '',
          password: '',
          phoneNumber: '',
          department: '',
          busNumber: '',
          createdAt: DateTime.now().toIso8601String(),
        );

      case 'transporthead':
      case 'admin':
        return AdminModel(
          uid: uid,
          email: data['email'] ?? '',
          name: data['name'] ?? '',
          password: '',
          createdAt: DateTime.now().toIso8601String(),
        );

      case 'driver/conductor':
        return DriverConductorModel(
          uid: uid,
          email: data['email'] ?? '',
          name: data['name'] ?? '',
          password: '',
          phoneNumber: '',
          busNumber: '',
          createdAt: DateTime.now().toIso8601String(),
        );

      default:
        return null;
    }
  }

  // Handle Firebase auth errors
  void _handleAuthError(FirebaseAuthException e) {
    String errorMessage = 'Login failed. Please try again.';
    if (e.code == 'user-not-found') {
      errorMessage = 'No user found with this email.';
    } else if (e.code == 'wrong-password') {
      errorMessage = 'Incorrect password.';
    } else if (e.code == 'invalid-email') {
      errorMessage = 'Invalid email format.';
    } else if (e.code == 'user-disabled') {
      errorMessage = 'This account has been disabled.';
    }

    Get.snackbar(
      'Error',
      errorMessage,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
  }

  // Check if user is already logged in and navigate accordingly
  Future<void> checkExistingLogin() async {
    final user = auth.currentUser;
    if (user != null) {
      try {
        final userData = await _fetchAndStoreUserData(user.uid);
        if (userData != null) {
          _navigateBasedOnUserRole(userData.userType);
        } else {
          // If user exists but no data, go to home screen as default
          Get.offAllNamed(AppRoutes.homeScreen);
        }
      } catch (e) {
        debugPrint('Error checking existing login: $e');
        Get.offAllNamed(AppRoutes.homeScreen);
      }
    }
  }
}
