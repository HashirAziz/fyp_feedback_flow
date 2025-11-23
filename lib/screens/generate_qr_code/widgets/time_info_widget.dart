import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../theme/colors.dart';
import '../controller/generate_qr_code_controller.dart';

class TimeInfoWidget extends StatelessWidget {
  const TimeInfoWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final GenerateQrCodeController controller =
        Get.find<GenerateQrCodeController>();
    return Obx(() {
      if (controller.studentData.value == null) return const SizedBox();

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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Time Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryColor,
              ),
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              'Current Shift:',
              controller.studentData.value!.shift,
            ),
            _buildInfoRow(
              'Current Time Slot:',
              controller.currentTimeSlot.value,
            ),
            _buildInfoRow('Next Valid Time:', controller.nextValidTime.value),
            _buildTimeTable(),
          ],
        ),
      );
    });
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                color: AppColors.greyColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: AppColors.textColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeTable() {
    final GenerateQrCodeController controller =
        Get.find<GenerateQrCodeController>();
    final isMorning =
        controller.studentData.value!.shift.toLowerCase() == 'morning';

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.primaryColor.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${isMorning ? 'Morning' : 'Evening'} Shift Timings:',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.primaryColor,
            ),
          ),
          const SizedBox(height: 8),
          if (isMorning) ...[
            _buildTimeSlot('Going Time:', '6:00 AM - 8:00 AM'),
            _buildTimeSlot('Return Time:', '12:30 PM - 1:30 PM'),
          ] else ...[
            _buildTimeSlot('Going Time:', '2:00 PM - 3:00 PM'),
            _buildTimeSlot('Return Time:', '6:30 PM - 7:30 PM'),
          ],
        ],
      ),
    );
  }

  Widget _buildTimeSlot(String time, String range) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              time,
              style: TextStyle(color: AppColors.greyColor, fontSize: 12),
            ),
          ),
          Text(
            range,
            style: TextStyle(
              color: AppColors.textColor,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
