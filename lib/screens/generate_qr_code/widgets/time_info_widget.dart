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
            const SizedBox(height: 12),
            _buildBusTimingsTable(),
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
              value.isNotEmpty ? value : 'Loading...',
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

  Widget _buildBusTimingsTable() {
    final GenerateQrCodeController controller =
        Get.find<GenerateQrCodeController>();

    return FutureBuilder(
      future: controller.getBusTimingsForCurrentShift(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return Text(
            'Unable to load bus timings',
            style: TextStyle(color: AppColors.errorColor),
          );
        }

        final busTiming = snapshot.data!;

        return Container(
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
                '${controller.studentData.value!.shift} Shift Bus Timings:',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryColor,
                ),
              ),
              const SizedBox(height: 8),
              _buildTimeSlot('Going Time:', busTiming.goingTimeRange),
              _buildTimeSlot('Return Time:', busTiming.returnTimeRange),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTimeSlot(String time, String range) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              time,
              style: TextStyle(color: AppColors.greyColor, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              range,
              style: TextStyle(
                color: AppColors.textColor,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
