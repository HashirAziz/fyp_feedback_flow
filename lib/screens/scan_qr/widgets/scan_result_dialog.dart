import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../theme/colors.dart';
import '../models/scan_result_model.dart';
import '../controller/scan_qr_controller.dart';

class ScanResultDialog extends StatelessWidget {
  final ScanResultModel result;
  final VoidCallback onScanNext;

  const ScanResultDialog({
    super.key,
    required this.result,
    required this.onScanNext,
  });

  @override
  Widget build(BuildContext context) {
    final scannerController = Get.find<QRScannerController>();

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon
            Icon(
              result.isValid ? Icons.check_circle : Icons.error,
              color: result.isValid ? Colors.green : Colors.red,
              size: 64,
            ),
            const SizedBox(height: 16),

            // Title
            Text(
              result.isValid ? 'Valid QR Code' : 'Invalid QR Code',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: result.isValid ? Colors.green : Colors.red,
              ),
            ),
            const SizedBox(height: 8),

            // Student Info
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  //? Display Profile picture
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
                        result.student.profilePicture?.isNotEmpty == true
                            ? ClipOval(
                              child: Image.memory(
                                base64.decode(result.student.profilePicture!),
                                fit: BoxFit.cover,
                              ),
                            )
                            : Icon(
                              Icons.person,
                              size: 30,
                              color: AppColors.primaryColor.withValues(
                                alpha: 0.5,
                              ),
                            ),
                  ),
                  const SizedBox(width: 16),

                  Text(
                    result.student.name,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'ID: ${result.student.systemId}',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  Text(
                    'Shift: ${result.student.shift}',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  Text(
                    'Fee Status: ${result.student.feeStatus}',
                    style: TextStyle(
                      color:
                          result.student.feeStatus == 'Verified'
                              ? Colors.green
                              : Colors.red,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Message
            Text(
              result.message,
              style: TextStyle(
                color: result.isValid ? Colors.green : Colors.red,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            // Current Session Info
            FutureBuilder(
              future: scannerController.getCurrentSessionBusTiming(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return CircularProgressIndicator();
                }
                if (snapshot.hasData && snapshot.data != null) {
                  final busTiming = snapshot.data!;
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Current Session Timings',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.blue[700],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Going: ${busTiming.goingTimeRange}',
                          style: TextStyle(fontSize: 12),
                        ),
                        Text(
                          'Return: ${busTiming.returnTimeRange}',
                          style: TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  );
                }
                return SizedBox();
              },
            ),
            const SizedBox(height: 16),

            // Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onScanNext,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      result.isValid ? Colors.green : Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('Scan Next QR Code'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
