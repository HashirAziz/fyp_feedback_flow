import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp_feedback_flow/core/app_constants.dart';
import 'package:fyp_feedback_flow/routes/app_routes.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../theme/colors.dart';
import '../models/user_model.dart';

class SignupController extends GetxController {
  // Basic Controllers
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();

  // Student Specific
  final systemIdController = TextEditingController();
  final semesterController = TextEditingController();
  final departmentController = TextEditingController();
  final feeStatusController = TextEditingController();

  // Common
  RxString selectedBusRoute = ''.obs;
  RxString selectedShift = ''.obs;
  RxString selectedUserType = ''.obs;

  RxString profilePictureBase64 = ''.obs;

  // UI State
  RxBool showPassword = false.obs;
  RxBool showConfirmPassword = false.obs;
  RxBool isLoading = false.obs;

  // Dropdown Options
  RxList<String> busRoutes =
      <String>[
        'NUML Bus #1',
        'NUML Bus #2',
        'NUML Bus #3',
        'NUML Bus #4',
        'NUML Bus #5',
        'NUML Bus #6',
        'NUML Bus #7',
        'NUML Bus #8',
        'NUML Bus #9',
        'NUML Bus #10',
      ].obs;

  RxList<String> shifts = <String>['Morning', 'Evening'].obs;

  RxList<String> userTypes =
      <String>['Student', 'Faculty/Staff', 'Driver/Conductor', 'Admin'].obs;

  RxList<String> semesters =
      <String>['1st', '2nd', '3rd', '4th', '5th', '6th', '7th', '8th'].obs;

  RxList<String> departments =
      <String>[
        'Computer Science',
        'Software Engineering',
        'Data Science',
        'Artificial Intelligence',
        'Business Administration',
        'Economics',
        'International Relations',
        'Psychology',
        'English Literature',
        'Linguistics',
      ].obs;

  RxList<String> feeStatusOptions = <String>['Paid', 'Unpaid', 'Partial'].obs;

  final auth = FirebaseAuth.instance;
  final firestore = FirebaseFirestore.instance;

  void toggleShowPassword() {
    showPassword.value = !showPassword.value;
  }

  void toggleShowConfirmPassword() {
    showConfirmPassword.value = !showConfirmPassword.value;
  }

  // Check which fields are required based on user type
  bool get isStudent => selectedUserType.value == 'Student';
  bool get isFacultyStaff => selectedUserType.value == 'Faculty/Staff';
  bool get isDriverConductor => selectedUserType.value == 'Driver/Conductor';
  bool get isAdmin => selectedUserType.value == 'Admin';

  String? validateRequiredField(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return 'Please enter $fieldName';
    }
    return null;
  }

  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter email';
    }
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return 'Please enter valid email';
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter password';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  String? validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter phone number';
    }
    if (!RegExp(r'^[0-9]{11,13}$').hasMatch(value)) {
      return 'Please enter valid phone number (11-13 digits)';
    }
    return null;
  }

  String? validateSystemId(String? value) {
    if (isStudent && (value == null || value.isEmpty)) {
      return 'Please enter system ID';
    }
    return null;
  }

  String? validateUserType(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please select user type';
    }
    return null;
  }

  String? validateBusRoute(String? value) {
    if (!isAdmin && (value == null || value.isEmpty)) {
      return 'Please select bus route';
    }
    return null;
  }

  // Update createAccount method with proper userType handling
  Future<void> createAccount(GlobalKey<FormState> formKey) async {
    if (!formKey.currentState!.validate()) return;

    if (passwordController.text != confirmPasswordController.text) {
      Get.snackbar(
        'Error',
        'Passwords do not match',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.errorColor,
        colorText: Colors.white,
      );
      return;
    }

    isLoading.value = true;

    try {
      final userCredential = await auth.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      final userId = userCredential.user?.uid;
      if (userId != null) {
        UserModel userModel;
        final String userType = selectedUserType.value;
        final DateTime createdAt = DateTime.now();

        switch (userType) {
          case 'Student':
            userModel = StudentModel(
              uid: userId,
              email: emailController.text.trim(),
              name: nameController.text.trim(),
              password: passwordController.text.trim(),
              profilePicture:
                  profilePictureBase64.value.isEmpty
                      ? null
                      : profilePictureBase64.value,
              systemId: systemIdController.text.trim(),
              shift: selectedShift.value,
              semester: semesterController.text.trim(),
              department: departmentController.text.trim(),
              busNumber: selectedBusRoute.value,
              phoneNumber: phoneController.text.trim(),
              feeStatus: feeStatusController.text.trim(),
              createdAt: createdAt.toIso8601String(),
              feeImage: '',
            );
            break;

          case 'Faculty/Staff':
            userModel = FacultyStaffModel(
              uid: userId,
              email: emailController.text.trim(),
              name: nameController.text.trim(),
              password: passwordController.text.trim(),
              profilePicture:
                  profilePictureBase64.value.isEmpty
                      ? null
                      : profilePictureBase64.value,
              phoneNumber: phoneController.text.trim(),
              department: departmentController.text.trim(),
              busNumber: selectedBusRoute.value,
              createdAt: createdAt.toIso8601String(),
            );
            break;

          case 'Driver/Conductor':
            userModel = DriverConductorModel(
              uid: userId,
              email: emailController.text.trim(),
              name: nameController.text.trim(),
              password: passwordController.text.trim(),
              profilePicture:
                  profilePictureBase64.value.isEmpty
                      ? null
                      : profilePictureBase64.value,
              phoneNumber: phoneController.text.trim(),
              busNumber: selectedBusRoute.value,
              createdAt: createdAt.toIso8601String(),
            );
            break;

          case 'Admin':
            userModel = AdminModel(
              uid: userId,
              email: emailController.text.trim(),
              name: nameController.text.trim(),
              password: passwordController.text.trim(),
              profilePicture:
                  profilePictureBase64.value.isEmpty
                      ? null
                      : profilePictureBase64.value,
              createdAt: createdAt.toIso8601String(),
            );
            break;

          default:
            throw Exception('Invalid user type: $userType');
        }

        // Store user data in Firestore
        await firestore.collection('users').doc(userId).set(userModel.toMap());

        // Store user preferences locally
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(
          AppConstants.userTypeKey,
          _getUserTypeForStorage(userType),
        );
        // await prefs.setString(AppConstants.userIdKey, userId);
        // await prefs.setString(
        //   AppConstants.userEmailKey,
        //   emailController.text.trim(),
        // );
        // await prefs.setString(
        //   AppConstants.userNameKey,
        //   nameController.text.trim(),
        // );

        Get.snackbar(
          'Success',
          'Account created successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.successColor,
          colorText: Colors.white,
          duration: Duration(seconds: 3),
        );

        // Navigate to appropriate screen
        _navigateToDashboard(userType);
      }
    } on FirebaseAuthException catch (e) {
      String errorMessage = 'Account creation failed';
      if (e.code == 'weak-password') {
        errorMessage = 'Password is too weak (minimum 6 characters)';
      } else if (e.code == 'email-already-in-use') {
        errorMessage =
            'Email is already registered. Please use a different email.';
      } else if (e.code == 'invalid-email') {
        errorMessage = 'Invalid email format';
      } else if (e.code == 'operation-not-allowed') {
        errorMessage = 'Email/password accounts are not enabled';
      }

      Get.snackbar(
        'Registration Failed',
        errorMessage,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: Duration(seconds: 4),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Something went wrong: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Convert display user type to storage format
  String _getUserTypeForStorage(String displayType) {
    switch (displayType) {
      case 'Student':
        return AppConstants.student;
      case 'Faculty/Staff':
        return AppConstants.facultyStaff;
      case 'Driver/Conductor':
        return AppConstants.driverConductor;
      case 'Admin':
        return AppConstants.transportHead;
      default:
        return AppConstants.student;
    }
  }

  // Navigate to appropriate dashboard
  void _navigateToDashboard(String userType) {
    switch (userType) {
      case 'Admin':
        Get.offAllNamed(AppRoutes.adminDashboardScreen);
        break;
      case 'Driver/Conductor':
        Get.offAllNamed(AppRoutes.driverConductorDashboardScreen);
        break;
      case 'Student':
      case 'Faculty/Staff':
      default:
        Get.offAllNamed(AppRoutes.homeScreen);
        break;
    }
  }

  // Reset form fields
  void resetForm() {
    emailController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
    nameController.clear();
    phoneController.clear();
    systemIdController.clear();
    semesterController.clear();
    departmentController.clear();
    feeStatusController.clear();
    selectedBusRoute.value = '';
    selectedShift.value = '';
    selectedUserType.value = '';
    profilePictureBase64.value = '';
    showPassword.value = false;
    showConfirmPassword.value = false;
  }

  // Check if form is valid for current user type
  bool isFormValid() {
    bool basicValid =
        emailController.text.isNotEmpty &&
        passwordController.text.isNotEmpty &&
        confirmPasswordController.text.isNotEmpty &&
        nameController.text.isNotEmpty &&
        selectedUserType.value.isNotEmpty;

    if (!basicValid) return false;

    // Additional validations based on user type
    if (isStudent) {
      return systemIdController.text.isNotEmpty &&
          selectedShift.value.isNotEmpty &&
          semesterController.text.isNotEmpty &&
          departmentController.text.isNotEmpty &&
          selectedBusRoute.value.isNotEmpty &&
          phoneController.text.isNotEmpty &&
          feeStatusController.text.isNotEmpty;
    } else if (isFacultyStaff) {
      return departmentController.text.isNotEmpty &&
          selectedBusRoute.value.isNotEmpty &&
          phoneController.text.isNotEmpty;
    } else if (isDriverConductor) {
      return selectedBusRoute.value.isNotEmpty &&
          phoneController.text.isNotEmpty;
    } else if (isAdmin) {
      return true; // Admin only needs basic info
    }

    return false;
  }

  // Get required fields for current user type
  List<String> getRequiredFields() {
    List<String> fields = ['Email', 'Password', 'Name', 'User Type'];

    if (isStudent) {
      fields.addAll([
        'System ID',
        'Shift',
        'Semester',
        'Department',
        'Bus Route',
        'Phone Number',
        'Fee Status',
      ]);
    } else if (isFacultyStaff) {
      fields.addAll(['Department', 'Bus Route', 'Phone Number']);
    } else if (isDriverConductor) {
      fields.addAll(['Bus Route', 'Phone Number']);
    }

    return fields;
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    nameController.dispose();
    phoneController.dispose();
    systemIdController.dispose();
    semesterController.dispose();
    departmentController.dispose();
    feeStatusController.dispose();
    super.onClose();
  }
}
