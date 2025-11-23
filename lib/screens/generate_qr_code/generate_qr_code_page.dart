// screens/qr_generator_screen.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/colors.dart';
import 'controller/generate_qr_code_controller.dart';
import 'widgets/qr_code_display.dart';
import 'widgets/time_info_widget.dart';

class QRGeneratorScreen extends StatelessWidget {
  const QRGeneratorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GenerateQrCodeController qrController =
        Get.find<GenerateQrCodeController>();
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: const Text('QR Code Generator'),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Obx(() {
        if (qrController.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
            ),
          );
        }

        if (qrController.errorMessage.value.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: AppColors.errorColor,
                ),
                const SizedBox(height: 16),
                Text(
                  qrController.errorMessage.value,
                  style: TextStyle(color: AppColors.greyColor, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: qrController.loadStudentData,
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Student Info Card
              _buildStudentInfoCard(),
              const SizedBox(height: 24),

              // Time Information
              TimeInfoWidget(),
              const SizedBox(height: 24),

              // QR Code Display
              Center(child: QRCodeDisplay()),
              const SizedBox(height: 24),

              // Generate Button
              _buildActionButtons(),
              const SizedBox(height: 20),

              // Instructions
              _buildInstructions(),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildStudentInfoCard() {
    final GenerateQrCodeController qrController =
        Get.find<GenerateQrCodeController>();
    return Obx(() {
      final student = qrController.studentData.value;
      if (student == null) return const SizedBox();

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Profile Picture
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primaryColor.withValues(alpha: 0.3),
                ),
              ),
              child:
                  student.profilePicture?.isNotEmpty == true
                      ? ClipOval(
                        child: Image.memory(
                          base64.decode(student.profilePicture!),
                          fit: BoxFit.cover,
                        ),
                      )
                      : Icon(
                        Icons.person,
                        size: 30,
                        color: AppColors.primaryColor.withValues(alpha: 0.5),
                      ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    student.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    student.systemId,
                    style: TextStyle(color: AppColors.greyColor),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color:
                          student.feeStatus == 'Paid'
                              ? AppColors.successColor.withValues(alpha: 0.1)
                              : AppColors.errorColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'Fee: ${student.feeStatus}',
                      style: TextStyle(
                        color:
                            student.feeStatus == 'Paid'
                                ? AppColors.successColor
                                : AppColors.errorColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  // Main screen mein generate button update karein
  Widget _buildActionButtons() {
    final GenerateQrCodeController qrController =
        Get.find<GenerateQrCodeController>();
    return Obx(() {
      final student = qrController.studentData.value;
      final canGenerate = student?.feeStatus == 'Paid';
      final canGenerateNow = qrController.canGenerateQRNow();

      return Column(
        children: [
          ElevatedButton(
            onPressed:
                canGenerate && canGenerateNow
                    ? qrController.generateQRCode
                    : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Generate QR Code',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),

          if (!canGenerate) ...[
            const SizedBox(height: 12),
            Text(
              'Fee status must be "Paid" to generate QR code',
              style: TextStyle(color: AppColors.errorColor, fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ] else if (!canGenerateNow) ...[
            const SizedBox(height: 12),
            Text(
              'QR code can only be generated during bus timings',
              style: TextStyle(color: Colors.orange, fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      );
    });
  }

  Widget _buildInstructions() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Instructions:',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryColor,
            ),
          ),
          const SizedBox(height: 8),
          _buildInstructionItem(
            '1. QR code will only be generated if fee status is "Paid"',
          ),
          _buildInstructionItem('2. QR code is only valid during bus timings'),
          _buildInstructionItem(
            '3. Each QR code expires after 2 hours for security',
          ),
          _buildInstructionItem('4. Generate new QR code when needed'),
        ],
      ),
    );
  }

  Widget _buildInstructionItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• '),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: AppColors.greyColor, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
