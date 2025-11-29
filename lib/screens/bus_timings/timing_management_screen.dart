import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/colors.dart';
import 'controller/timing_controller.dart';
import 'widget/time_picker_field.dart';
import 'widget/timing_section.dart';

class TimingManagementScreen extends StatelessWidget {
  final TimingController controller = Get.put(TimingController());

  TimingManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: const Text('Bus Timings Management'),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: AppColors.secondaryColor,
        elevation: 0,
        centerTitle: true,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Morning Timings Section
                TimingSection(
                  title: 'Morning Schedule',
                  children: [
                    TimePickerField(
                      label: 'Morning Start',
                      value: controller.timings.value.morningStart,
                      onChanged:
                          (value) =>
                              controller.updateTiming('morningStart', value),
                    ),
                    const SizedBox(height: 12),
                    TimePickerField(
                      label: 'Morning End',
                      value: controller.timings.value.morningEnd,
                      onChanged:
                          (value) =>
                              controller.updateTiming('morningEnd', value),
                    ),
                    const SizedBox(height: 12),
                    TimePickerField(
                      label: 'Morning Return Start',
                      value: controller.timings.value.morningReturnStart,
                      onChanged:
                          (value) => controller.updateTiming(
                            'morningReturnStart',
                            value,
                          ),
                    ),
                    const SizedBox(height: 12),
                    TimePickerField(
                      label: 'Morning Return End',
                      value: controller.timings.value.morningReturnEnd,
                      onChanged:
                          (value) => controller.updateTiming(
                            'morningReturnEnd',
                            value,
                          ),
                    ),
                  ],
                ),

                // Evening Timings Section
                TimingSection(
                  title: 'Evening Schedule',
                  children: [
                    TimePickerField(
                      label: 'Evening Start',
                      value: controller.timings.value.eveningStart,
                      onChanged:
                          (value) =>
                              controller.updateTiming('eveningStart', value),
                    ),
                    const SizedBox(height: 12),
                    TimePickerField(
                      label: 'Evening End',
                      value: controller.timings.value.eveningEnd,
                      onChanged:
                          (value) =>
                              controller.updateTiming('eveningEnd', value),
                    ),
                    const SizedBox(height: 12),
                    TimePickerField(
                      label: 'Evening Return Start',
                      value: controller.timings.value.eveningReturnStart,
                      onChanged:
                          (value) => controller.updateTiming(
                            'eveningReturnStart',
                            value,
                          ),
                    ),
                    const SizedBox(height: 12),
                    TimePickerField(
                      label: 'Evening Return End',
                      value: controller.timings.value.eveningReturnEnd,
                      onChanged:
                          (value) => controller.updateTiming(
                            'eveningReturnEnd',
                            value,
                          ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Update Button
                Obx(() {
                  return SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed:
                          controller.isUpdating.value
                              ? null
                              : () => controller.updateTimings(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColor,
                        foregroundColor: AppColors.secondaryColor,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      child:
                          controller.isUpdating.value
                              ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AppColors.secondaryColor,
                                  ),
                                ),
                              )
                              : const Text(
                                'Update Timings',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      }),
    );
  }
}
