// widgets/user_type_dropdown.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fyp_feedback_flow/screens/signup/controller/signup_controller.dart';
import 'package:fyp_feedback_flow/theme/colors.dart';

class UserTypeDropdown extends StatelessWidget {
  final SignupController controller;

  const UserTypeDropdown({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'User Type',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.primaryColor,
          ),
        ),
        const SizedBox(height: 8),
        Obx(() {
          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.primaryColor.withValues(alpha: 0.3),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: DropdownButtonFormField<String>(
              value:
                  controller.selectedUserType.value.isEmpty
                      ? null
                      : controller.selectedUserType.value,
              items:
                  controller.userTypes
                      .map(
                        (type) => DropdownMenuItem(
                          value: type,
                          child: Text(
                            type,
                            style: const TextStyle(
                              color: AppColors.primaryColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      )
                      .toList(),
              onChanged: (value) {
                controller.selectedUserType.value = value ?? '';
              },
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                hintText: 'Select your role',
                filled: true,
                fillColor: Colors.white,
              ),
              validator:
                  (value) =>
                      controller.validateRequiredField(value, 'user type'),
              dropdownColor: Colors.white,
              icon: const Icon(
                Icons.arrow_drop_down_rounded,
                color: AppColors.primaryColor,
              ),
            ),
          );
        }),
      ],
    );
  }
}
