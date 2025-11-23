import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class AuthRepository extends GetxController {
  static AuthRepository get instance =>
      Get.isRegistered<AuthRepository>()
          ? Get.find<AuthRepository>()
          : Get.put(AuthRepository());

  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Check if user is logged in
  Future<bool> isUserLoggedIn() async {
    try {
      final user = _auth.currentUser;
      return user != null;
    } catch (e) {
      if (kDebugMode) {
        print('Error checking user login status: $e');
      }
      return false;
    }
  }

  // Get current user
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  // Stream to listen to auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Logout user
  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (e) {
      if (kDebugMode) {
        print('Error during logout: $e');
      }
    }
  }
}
