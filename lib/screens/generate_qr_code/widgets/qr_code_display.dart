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
        return Container(
          padding: const EdgeInsets.all(40),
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.qr_code_2,
                size: 80,
                color: AppColors.greyColor.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 16),
              Text(
                'No QR Code Generated',
                style: TextStyle(
                  color: AppColors.greyColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Generate a QR code to display here',
                style: TextStyle(
                  color: AppColors.greyColor.withValues(alpha: 0.7),
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      }

      return Container(
        padding: const EdgeInsets.all(24),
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            QrImageView(
              data: controller.qrDataString.value,
              version: QrVersions.auto,
              size: 200,
              backgroundColor: Colors.white,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color:
                    controller.isQRValid.value
                        ? AppColors.successColor.withValues(alpha: 0.1)
                        : AppColors.errorColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    controller.isQRValid.value
                        ? Icons.check_circle
                        : Icons.error,
                    size: 16,
                    color:
                        controller.isQRValid.value
                            ? AppColors.successColor
                            : AppColors.errorColor,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    controller.isQRValid.value ? 'Valid' : 'Invalid',
                    style: TextStyle(
                      color:
                          controller.isQRValid.value
                              ? AppColors.successColor
                              : AppColors.errorColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              controller.validationMessage.value,
              style: TextStyle(color: AppColors.greyColor, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    });
  }
}
