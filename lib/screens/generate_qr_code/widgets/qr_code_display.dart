import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../theme/colors.dart';
import '../controller/generate_qr_code_controller.dart';

class QRCodeDisplay extends StatelessWidget {
  const QRCodeDisplay({super.key});

  @override
  Widget build(BuildContext context) {
    final GenerateQrCodeController controller =
        Get.find<GenerateQrCodeController>();
    return Obx(() {
      if (controller.qrDataString.value.isEmpty) {
        return _buildPlaceholder();
      }

      return Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: QrImageView(
              data: controller.qrDataString.value,
              version: QrVersions.auto,
              size: 200,
              backgroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          _buildStatusIndicator(),
          const SizedBox(height: 16),
          Text(
            'System ID: ${controller.studentData.value?.systemId ?? ''}',
            style: TextStyle(color: AppColors.greyColor, fontSize: 14),
          ),
        ],
      );
    });
  }

  Widget _buildStatusIndicator() {
    final GenerateQrCodeController controller =
        Get.find<GenerateQrCodeController>();
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color:
            controller.isQRValid.value
                ? AppColors.successColor.withValues(alpha: 0.1)
                : AppColors.errorColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color:
              controller.isQRValid.value
                  ? AppColors.successColor
                  : AppColors.errorColor,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                controller.isQRValid.value ? Icons.check_circle : Icons.error,
                color:
                    controller.isQRValid.value
                        ? AppColors.successColor
                        : AppColors.errorColor,
              ),
              const SizedBox(width: 8),
              Text(
                controller.isQRValid.value
                    ? 'QR Code Valid'
                    : 'QR Code Invalid',
                style: TextStyle(
                  color:
                      controller.isQRValid.value
                          ? AppColors.successColor
                          : AppColors.errorColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (controller.validationMessage.value.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              controller.validationMessage.value,
              textAlign: TextAlign.center,
              style: TextStyle(
                color:
                    controller.isQRValid.value
                        ? AppColors.successColor
                        : AppColors.errorColor,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: 200,
      height: 200,
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.qr_code_2, size: 50, color: Colors.grey[400]),
          const SizedBox(height: 8),
          Text(
            'Generate QR Code',
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
        ],
      ),
    );
  }
}
