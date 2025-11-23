import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp_feedback_flow/core/app_constants.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../signup/models/user_model.dart';

class ProfileController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // User Data
  Rx<UserModel?> currentUser = Rx<UserModel?>(null);
  RxBool isLoading = true.obs;
  RxBool isUpdating = false.obs;

  // Form Controllers
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final departmentController = TextEditingController();
  final semesterController = TextEditingController();
  final systemIdController = TextEditingController();

  // Dropdown Values
  RxString selectedBusRoute = ''.obs;
  RxString selectedShift = ''.obs;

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

  @override
  void onInit() {
    super.onInit();
    loadUserData();
  }

  // Load current user data
  Future<void> loadUserData() async {
    try {
      isLoading.value = true;
      final user = _auth.currentUser;

      if (user != null) {
        final userDoc =
            await _firestore.collection('users').doc(user.uid).get();

        if (userDoc.exists) {
          final userData = userDoc.data()!;
          final userType = userData['userType'] ?? 'student';
          print('Loaded user type: $userType');

          // Create appropriate user model based on type
          switch (userType) {
            case AppConstants.student:
              currentUser.value = StudentModel.fromMap(userData);
              break;
            case AppConstants.facultyStaff:
              currentUser.value = FacultyStaffModel.fromMap(userData);
              break;
            case AppConstants.driverConductor:
              currentUser.value = DriverConductorModel.fromMap(userData);
              break;
            case AppConstants.transportHead:
              currentUser.value = AdminModel.fromMap(userData);
              break;
            default:
              currentUser.value = StudentModel.fromMap(userData);
          }

          // Populate form fields
          _populateFormFields();
        }
      }
    } catch (e) {
      print('Error loading user data: $e');
      Get.snackbar(
        'Error',
        'Failed to load profile data',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Populate form fields with current user data
  void _populateFormFields() {
    if (currentUser.value != null) {
      nameController.text = currentUser.value!.name;
      emailController.text = currentUser.value!.email;
      phoneController.text =
          currentUser.value is StudentModel
              ? (currentUser.value as StudentModel).phoneNumber
              : currentUser.value is FacultyStaffModel
              ? (currentUser.value as FacultyStaffModel).phoneNumber
              : currentUser.value is DriverConductorModel
              ? (currentUser.value as DriverConductorModel).phoneNumber
              : '';

      // Student specific fields
      if (currentUser.value is StudentModel) {
        final student = currentUser.value as StudentModel;
        systemIdController.text = student.systemId;
        departmentController.text = student.department;
        semesterController.text = student.semester;
        selectedBusRoute.value = student.busNumber;
        selectedShift.value = student.shift;
      }
      // Faculty/Staff specific fields
      else if (currentUser.value is FacultyStaffModel) {
        final faculty = currentUser.value as FacultyStaffModel;
        departmentController.text = faculty.department;
        selectedBusRoute.value = faculty.busNumber;
      }
      // Driver/Conductor specific fields
      else if (currentUser.value is DriverConductorModel) {
        final driver = currentUser.value as DriverConductorModel;
        selectedBusRoute.value = driver.busNumber;
      }
    }
  }

  // Update user profile
  Future<void> updateProfile() async {
    try {
      isUpdating.value = true;
      final user = _auth.currentUser;

      if (user == null || currentUser.value == null) {
        throw Exception('User not found');
      }

      // Prepare updated data
      final updatedData = _prepareUpdateData();

      // Update in Firestore
      await _firestore.collection('users').doc(user.uid).update(updatedData);

      // Update email in Firebase Auth if changed
      if (emailController.text.trim() != currentUser.value!.email) {
        await user.updateEmail(emailController.text.trim());
      }

      // Update local SharedPreferences
      await _updateLocalPreferences();

      // Reload user data
      await loadUserData();

      Get.snackbar(
        'Success',
        'Profile updated successfully!',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      print('Error updating profile: $e');
      Get.snackbar(
        'Error',
        'Failed to update profile: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isUpdating.value = false;
    }
  }

  // Prepare update data based on user type
  Map<String, dynamic> _prepareUpdateData() {
    final updatedData = {
      'name': nameController.text.trim(),
      'email': emailController.text.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    // Add fields based on user type
    if (currentUser.value is StudentModel) {
      updatedData.addAll({
        'phoneNumber': phoneController.text.trim(),
        'systemId': systemIdController.text.trim(),
        'department': departmentController.text.trim(),
        'semester': semesterController.text.trim(),
        'busNumber': selectedBusRoute.value,
        'shift': selectedShift.value,
      });
    } else if (currentUser.value is FacultyStaffModel) {
      updatedData.addAll({
        'phoneNumber': phoneController.text.trim(),
        'department': departmentController.text.trim(),
        'busNumber': selectedBusRoute.value,
      });
    } else if (currentUser.value is DriverConductorModel) {
      updatedData.addAll({
        'phoneNumber': phoneController.text.trim(),
        'busNumber': selectedBusRoute.value,
      });
    }

    return updatedData;
  }

  // Update local SharedPreferences
  Future<void> _updateLocalPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userName', nameController.text.trim());
    await prefs.setString('userEmail', emailController.text.trim());
  }

  // Check if form has changes
  bool get hasChanges {
    if (currentUser.value == null) return false;

    bool basicChanged =
        nameController.text.trim() != currentUser.value!.name ||
        emailController.text.trim() != currentUser.value!.email;

    if (currentUser.value is StudentModel) {
      final student = currentUser.value as StudentModel;
      return basicChanged ||
          phoneController.text.trim() != student.phoneNumber ||
          systemIdController.text.trim() != student.systemId ||
          departmentController.text.trim() != student.department ||
          semesterController.text.trim() != student.semester ||
          selectedBusRoute.value != student.busNumber ||
          selectedShift.value != student.shift;
    } else if (currentUser.value is FacultyStaffModel) {
      final faculty = currentUser.value as FacultyStaffModel;
      return basicChanged ||
          phoneController.text.trim() != faculty.phoneNumber ||
          departmentController.text.trim() != faculty.department ||
          selectedBusRoute.value != faculty.busNumber;
    } else if (currentUser.value is DriverConductorModel) {
      final driver = currentUser.value as DriverConductorModel;
      return basicChanged ||
          phoneController.text.trim() != driver.phoneNumber ||
          selectedBusRoute.value != driver.busNumber;
    }

    return basicChanged;
  }

  // Reset form to original values
  void resetForm() {
    _populateFormFields();
  }

  // Get user type for display
  String get userTypeDisplay {
    if (currentUser.value == null) return 'User';
    print('Current user type: ${currentUser.value!.userType}');
    switch (currentUser.value!.userType) {
      case AppConstants.student:
        return 'Student';
      case AppConstants.facultyStaff:
        return 'Faculty/Staff';
      case AppConstants.driverConductor:
        return 'Driver/Conductor';
      case AppConstants.transportHead:
        return 'Admin';
      default:
        return 'User';
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    departmentController.dispose();
    semesterController.dispose();
    systemIdController.dispose();
    super.onClose();
  }
}
