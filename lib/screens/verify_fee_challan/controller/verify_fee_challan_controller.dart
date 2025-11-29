import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../signup/models/user_model.dart';
import '../repository/verify_fee_challan_repository.dart';

class VerifyFeeChallanController extends GetxController {
  final _repository = VerifyFeeChallanRepository();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Reactive variables
  var isLoading = false.obs;
  var students = <StudentModel>[].obs;
  var filteredStudents = <StudentModel>[].obs;
  var selectedTabIndex = 0.obs;
  var selectedStudent = Rxn<StudentModel>();

  // Tabs for filtering
  final List<String> tabs = ['All', 'Pending', 'Verified', 'Rejected'];

  // Status colors
  final Map<String, Color> statusColors = {
    'Verified': const Color(0xFF10B981),
    'Rejected': const Color(0xFFEF4444),
    'Pending Verification': const Color(0xFFF59E0B),
  };

  @override
  void onInit() {
    super.onInit();
    fetchAllStudents();
  }

  // Fetch all students from Firestore
  Future<void> fetchAllStudents() async {
    try {
      isLoading.value = true;

      final result = await _repository.getAllStudents();
      students.value = result;
      filterStudentsByTab(selectedTabIndex.value);
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load students: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Filter students based on selected tab
  void filterStudentsByTab(int tabIndex) {
    selectedTabIndex.value = tabIndex;

    switch (tabIndex) {
      case 0: // All
        filteredStudents.value = students;
        break;
      case 1: // Pending
        filteredStudents.value =
            students
                .where((student) => student.feeStatus == 'Pending Verification')
                .toList();
        break;
      case 2: // Verified
        filteredStudents.value =
            students
                .where((student) => student.feeStatus == 'Verified')
                .toList();
        break;
      case 3: // Rejected
        filteredStudents.value =
            students
                .where((student) => student.feeStatus == 'Rejected')
                .toList();
        break;
    }
    update();
  }

  // Set selected student for detail view
  void setSelectedStudent(StudentModel student) {
    selectedStudent.value = student;
    update();
  }

  // Verify student fee status
  Future<void> verifyStudent(String studentId) async {
    try {
      isLoading.value = true;

      await _firestore.collection('users').doc(studentId).update({
        'feeStatus': 'Verified',
        'lastUpdated': DateTime.now().toIso8601String(),
      });

      // Update local state
      final index = students.indexWhere((student) => student.uid == studentId);
      if (index != -1) {
        students[index] = students[index].copyWith(feeStatus: 'Verified');
      }

      filterStudentsByTab(selectedTabIndex.value);

      Get.snackbar(
        'Success',
        'Student verified successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF10B981),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );

      // Close detail screen if open
      if (Get.isDialogOpen ?? false) Get.back();
      if (Get.currentRoute.contains('detail')) Get.back();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to verify student: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Reject student fee status
  Future<void> rejectStudent(String studentId) async {
    try {
      isLoading.value = true;

      await _firestore.collection('users').doc(studentId).update({
        'feeStatus': 'Rejected',
        'lastUpdated': DateTime.now().toIso8601String(),
      });

      // Update local state
      final index = students.indexWhere((student) => student.uid == studentId);
      if (index != -1) {
        students[index] = students[index].copyWith(feeStatus: 'Rejected');
      }

      filterStudentsByTab(selectedTabIndex.value);

      Get.snackbar(
        'Success',
        'Student rejected successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );

      // Close detail screen if open
      if (Get.isDialogOpen ?? false) Get.back();
      if (Get.currentRoute.contains('detail')) Get.back();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to reject student: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Get status text for display
  String getStatusText(String status) {
    switch (status) {
      case 'Verified':
        return 'Verified';
      case 'Rejected':
        return 'Rejected';
      case 'Pending Verification':
        return 'Pending';
      default:
        return status;
    }
  }

  // Get status color
  Color getStatusColor(String status) {
    return statusColors[status] ?? const Color(0xFF6B7280);
  }

  // Get statistics
  Map<String, int> getStatistics() {
    return {
      'total': students.length,
      'pending':
          students.where((s) => s.feeStatus == 'Pending Verification').length,
      'verified': students.where((s) => s.feeStatus == 'Verified').length,
      'rejected': students.where((s) => s.feeStatus == 'Rejected').length,
    };
  }

  // Refresh data
  Future<void> refreshData() async {
    await fetchAllStudents();
  }

  // Search students
  void searchStudents(String query) {
    if (query.isEmpty) {
      filterStudentsByTab(selectedTabIndex.value);
      return;
    }

    final filtered =
        students.where((student) {
          return student.name.toLowerCase().contains(query.toLowerCase()) ||
              student.email.toLowerCase().contains(query.toLowerCase()) ||
              student.department.toLowerCase().contains(query.toLowerCase()) ||
              student.busNumber.toLowerCase().contains(query.toLowerCase());
        }).toList();

    filteredStudents.value = filtered;
  }

  // Get student by ID
  StudentModel? getStudentById(String studentId) {
    try {
      return students.firstWhere((student) => student.uid == studentId);
    } catch (e) {
      return null;
    }
  }

  // Clear selected student
  void clearSelectedStudent() {
    selectedStudent.value = null;
    update();
  }

  // Check if student exists
  bool studentExists(String studentId) {
    return students.any((student) => student.uid == studentId);
  }

  // Get students count by status
  int getStudentsCountByStatus(String status) {
    return students.where((student) => student.feeStatus == status).length;
  }

  // Initialize real-time listener (call this if you want real-time updates)
  void initializeRealTimeListener() {
    ever(students, (_) {
      filterStudentsByTab(selectedTabIndex.value);
    });
  }

  // Dispose controller
  @override
  void onClose() {
    selectedStudent.close();
    super.onClose();
  }
}
