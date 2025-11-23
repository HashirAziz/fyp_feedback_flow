// controllers/generate_qr_code_controller.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/repository/auth_repository.dart';
import '../../signup/models/user_model.dart';
import '../models/qr_data_model.dart';
import '../repository/qr_repository.dart';
import '../services/qr_service.dart';

class GenerateQrCodeController extends GetxController {
  final QRRepository _qrRepository = QRRepository();
  final QRService _qrService = QRService();
  final AuthRepository _authRepository = AuthRepository.instance;

  // Observables
  var isLoading = false.obs;
  var studentData = Rxn<StudentModel>();
  var qrDataString = ''.obs;
  var isQRValid = false.obs;
  var currentTimeSlot = ''.obs;
  var nextValidTime = ''.obs;
  var errorMessage = ''.obs;
  var validationMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadStudentData();
  }

  Future<void> loadStudentData() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final currentUser = _authRepository.getCurrentUser();

      if (currentUser == null) {
        errorMessage.value = 'User not logged in';
        isLoading.value = false;
        return;
      }

      final student = await _qrRepository.getStudentData(currentUser.uid);

      if (student != null) {
        studentData.value = student;
        updateTimeInfo();
      } else {
        errorMessage.value = 'Student data not found';
      }
    } catch (e) {
      errorMessage.value = 'Failed to load student data: $e';
    } finally {
      isLoading.value = false;
    }
  }

  void generateQRCode() {
    try {
      if (studentData.value == null) {
        errorMessage.value = 'Student data not available';
        return;
      }

      if (studentData.value!.feeStatus != 'Paid') {
        errorMessage.value = 'Fee status is not Paid. Cannot generate QR code.';
        return;
      }

      // Check if current time is valid for QR generation
      if (!_qrService.isCurrentlyValidTime(studentData.value!.shift)) {
        Get.dialog(_buildTimeRestrictionDialog());
        return;
      }

      final qrData = QRDataModel(
        studentName: studentData.value!.name,
        systemId: studentData.value!.systemId,
        shift: studentData.value!.shift,
        feeStatus: studentData.value!.feeStatus,
        generatedAt: DateTime.now(),
      );

      qrDataString.value = _qrService.generateShortQRData(qrData);

      // Update validation status with detailed message
      final validationResult = _qrService.isQRValid(qrData);
      isQRValid.value = validationResult.isValid;
      validationMessage.value = validationResult.message;

      updateTimeInfo();

      Get.snackbar(
        'Success',
        'QR Code generated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      errorMessage.value = 'Failed to generate QR code: $e';
    }
  }

  void updateTimeInfo() {
    if (studentData.value != null) {
      currentTimeSlot.value = _qrService.getCurrentTimeSlot(
        studentData.value!.shift,
      );
      nextValidTime.value = _qrService.getNextValidTime(
        studentData.value!.shift,
      );

      // Auto-check QR validity with detailed message
      if (qrDataString.value.isNotEmpty) {
        try {
          final qrData = _qrService.parseQRData(
            qrDataString.value,
            studentData.value!,
          );
          final validationResult = _qrService.isQRValid(qrData);
          isQRValid.value = validationResult.isValid;
          validationMessage.value = validationResult.message;
        } catch (e) {
          isQRValid.value = false;
          validationMessage.value = 'Invalid QR code data';
        }
      }
    }
  }

  Future<void> validateQRCode(String scannedData) async {
    try {
      isLoading.value = true;

      // Extract system ID from QR code
      final systemId = _qrService.extractSystemIdFromQR(scannedData);

      if (systemId.isEmpty) {
        Get.dialog(_buildErrorDialog('Invalid QR code: System ID not found'));
        return;
      }

      // Fetch complete student data from Firestore using system ID
      final student = await _qrRepository.getStudentDataBySystemId(systemId);

      if (student == null) {
        Get.dialog(
          _buildErrorDialog('Student not found for System ID: $systemId'),
        );
        return;
      }

      // Parse QR data with complete student information
      final qrData = _qrService.parseQRData(scannedData, student);
      final validationResult = _qrService.isQRValid(qrData);

      Get.dialog(_buildValidationDialog(student, qrData, validationResult));
    } catch (e) {
      Get.dialog(
        _buildErrorDialog('Invalid QR code format or corrupted data: $e'),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Widget _buildTimeRestrictionDialog() {
    final shift = studentData.value?.shift ?? '';
    String message = '';

    if (shift.toLowerCase() == 'morning') {
      message =
          'QR codes can only be generated during morning bus timings:\n\n'
          '• Going Time: 6:00 AM - 8:00 AM\n'
          '• Return Time: 12:30 PM - 1:30 PM\n\n'
          'Next available time: ${_qrService.getNextValidTime(shift)}';
    } else if (shift.toLowerCase() == 'evening') {
      message =
          'QR codes can only be generated during evening bus timings:\n\n'
          '• Going Time: 2:00 PM - 3:00 PM\n'
          '• Return Time: 6:30 PM - 7:30 PM\n\n'
          'Next available time: ${_qrService.getNextValidTime(shift)}';
    }

    return AlertDialog(
      title: const Text('QR Generation Restricted'),
      icon: const Icon(Icons.access_time, color: Colors.orange),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Get.back(), child: const Text('OK')),
      ],
    );
  }

  // UPDATED METHOD: Show complete student information in validation dialog
  Widget _buildValidationDialog(
    StudentModel student,
    QRDataModel qrData,
    QRValidationResult result,
  ) {
    return AlertDialog(
      title: Text(result.isValid ? 'Valid QR Code' : 'Invalid QR Code'),
      icon: Icon(
        result.isValid ? Icons.check_circle : Icons.error,
        color: result.isValid ? Colors.green : Colors.red,
        size: 40,
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Student Profile Section
            _buildStudentProfileSection(student),

            const SizedBox(height: 16),

            // QR Validation Details
            _buildValidationDetails(qrData, result),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text('OK', style: TextStyle(fontSize: 16)),
        ),
      ],
    );
  }

  Widget _buildStudentProfileSection(StudentModel student) {
    return Column(
      children: [
        // Profile Picture and Basic Info
        Row(
          children: [
            // Profile Picture
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
              ),
              child:
                  student.profilePicture != null &&
                          student.profilePicture!.isNotEmpty
                      ? ClipOval(
                        child: Image.memory(
                          base64.decode(student.profilePicture!),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              Icons.person,
                              size: 30,
                              color: Colors.blue.withValues(alpha: 0.5),
                            );
                          },
                        ),
                      )
                      : Icon(
                        Icons.person,
                        size: 30,
                        color: Colors.blue.withValues(alpha: 0.5),
                      ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    student.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    student.systemId,
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Student Details
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('Department:', student.department),
              _buildDetailRow('Shift:', student.shift),
              _buildDetailRow('Semester:', student.semester),
              _buildDetailRow('Bus Route:', student.busNumber),
              _buildDetailRow('Fee Status:', student.feeStatus),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isNotEmpty ? value : 'Not available',
              style: const TextStyle(fontWeight: FontWeight.w400),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildValidationDetails(
    QRDataModel qrData,
    QRValidationResult result,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color:
            result.isValid
                ? Colors.green.withValues(alpha: 0.1)
                : Colors.red.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: result.isValid ? Colors.green : Colors.red),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            result.isValid ? '✅ VALID QR CODE' : '❌ INVALID QR CODE',
            style: TextStyle(
              color: result.isValid ? Colors.green : Colors.red,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            result.message,
            style: TextStyle(
              color: result.isValid ? Colors.green : Colors.red,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Generated: ${_formatTime(qrData.generatedAt)}',
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildErrorDialog(String message) {
    return AlertDialog(
      title: const Text('Error'),
      icon: const Icon(Icons.error, color: Colors.red),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Get.back(), child: const Text('OK')),
      ],
    );
  }

  bool canGenerateQRNow() {
    if (studentData.value == null) return false;
    return _qrService.isCurrentlyValidTime(studentData.value!.shift);
  }
}
