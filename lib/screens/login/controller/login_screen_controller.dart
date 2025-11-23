import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp_feedback_flow/routes/app_routes.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreenController extends GetxController {
  late AnimationController animationController;
  late Animation<double> scaleAnimation;
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  RxBool isLoading = false.obs;
  RxBool passwordVisible = false.obs;
  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);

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

  // Fetch user role from Firestore
  Future<String?> _getUserRoleFromFirestore(String uid) async {
    try {
      final docSnapshot = await _firestore.collection('users').doc(uid).get();

      if (docSnapshot.exists) {
        final userData = docSnapshot.data();
        return userData?['userType']?.toString();
      }
      return null;
    } catch (e) {
      debugPrint('Error fetching user role from Firestore: $e');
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

  Future<void> signInWithGoogle() async {
    try {
      showDialog(
        context: Get.context!,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        Get.back();
        return;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await auth.signInWithCredential(
        credential,
      );

      // Get user type from dialog
      final String? selectedUserType = await Get.dialog<String>(
        AlertDialog(
          title: const Text('Select User Type'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('Student'),
                onTap: () => Get.back(result: 'student'),
              ),
              ListTile(
                title: const Text('Transport Head'),
                onTap: () => Get.back(result: 'transportHead'),
              ),
              ListTile(
                title: const Text('Driver/Conductor'),
                onTap: () => Get.back(result: 'driverConductor'),
              ),
              ListTile(
                title: const Text('Faculty/Staff'),
                onTap: () => Get.back(result: 'facultyStaff'),
              ),
            ],
          ),
        ),
      );

      Get.back(); // Close the loading dialog

      final User? user = userCredential.user;
      if (user != null) {
        // Save user data to Firestore
        final userData = {
          'email': user.email,
          'name': user.displayName,
          'userType': selectedUserType ?? 'unknown',
          'uid': user.uid,
          'createdAt': FieldValue.serverTimestamp(),
        };

        await _firestore
            .collection('users')
            .doc(user.uid)
            .set(userData, SetOptions(merge: true));

        // Save user type to shared preferences
        final prefs = await SharedPreferences.getInstance();
        if (selectedUserType != null) {
          await prefs.setString('userType', selectedUserType);
        }

        // Navigate based on selected user type
        if (selectedUserType != null) {
          _navigateBasedOnUserRole(selectedUserType);
        } else {
          Get.offAllNamed(AppRoutes.homeScreen);
        }
      }
    } catch (error) {
      Get.back(); // Close the loading dialog
      Get.snackbar(
        'Error',
        'Google Sign-In failed. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      debugPrint('Google Sign-In Error: $error');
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
        // Fetch user role from Firestore
        final userRole = await _getUserRoleFromFirestore(user.uid);

        if (userRole != null && userRole.isNotEmpty) {
          // Save user type to shared preferences
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('userType', userRole);

          // Navigate based on user role from Firestore
          _navigateBasedOnUserRole(userRole);
        } else {
          // If no role found in Firestore, show role selection dialog
          final String? selectedUserType = await Get.dialog<String>(
            AlertDialog(
              title: const Text('Select User Type'),
              content: const Text(
                'No user role found. Please select your role:',
              ),
              actions: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      title: const Text('Student'),
                      onTap: () => Get.back(result: 'student'),
                    ),
                    ListTile(
                      title: const Text('Transport Head'),
                      onTap: () => Get.back(result: 'transportHead'),
                    ),
                    ListTile(
                      title: const Text('Driver/Conductor'),
                      onTap: () => Get.back(result: 'driverConductor'),
                    ),
                    ListTile(
                      title: const Text('Faculty/Staff'),
                      onTap: () => Get.back(result: 'facultyStaff'),
                    ),
                  ],
                ),
              ],
            ),
          );

          if (selectedUserType != null) {
            // Save selected role to Firestore
            await _firestore.collection('users').doc(user.uid).set({
              'userType': selectedUserType,
              'email': user.email,
              'updatedAt': FieldValue.serverTimestamp(),
            }, SetOptions(merge: true));

            // Save to shared preferences
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('userType', selectedUserType);

            _navigateBasedOnUserRole(selectedUserType);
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

  // Check if user is already logged in and navigate accordingly
  Future<void> checkExistingLogin() async {
    final user = auth.currentUser;
    if (user != null) {
      try {
        final userRole = await _getUserRoleFromFirestore(user.uid);
        if (userRole != null && userRole.isNotEmpty) {
          _navigateBasedOnUserRole(userRole);
        } else {
          // If user exists but no role, go to home screen as default
          Get.offAllNamed(AppRoutes.homeScreen);
        }
      } catch (e) {
        debugPrint('Error checking existing login: $e');
        Get.offAllNamed(AppRoutes.homeScreen);
      }
    }
  }
}
