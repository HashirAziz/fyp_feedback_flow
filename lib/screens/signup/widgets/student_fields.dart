// widgets/student_fields.dart
import 'package:flutter/material.dart';
import 'package:fyp_feedback_flow/screens/signup/controller/signup_controller.dart';
import 'package:fyp_feedback_flow/widgets/custom_text_field.dart';

class StudentFields extends StatelessWidget {
  final SignupController controller;

  const StudentFields({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CustomTextField(
          controller: controller.systemIdController,
          label: 'System ID',
          hintText: 'Enter your system ID',
          validator:
              (value) => controller.validateRequiredField(value, 'system ID'),
          icon: Icons.badge_outlined,
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: 'Shift',
          hintText: 'Select your shift',
          validator:
              (value) => controller.validateRequiredField(value, 'shift'),
          icon: Icons.schedule_outlined,
          isDropdown: true,
          dropdownItems: controller.shifts,
          dropdownValue: controller.selectedShift.value,
          onDropdownChanged: (value) => controller.selectedShift.value = value,
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: 'Semester',
          hintText: 'Select your semester',
          validator:
              (value) => controller.validateRequiredField(value, 'semester'),
          icon: Icons.school_outlined,
          isDropdown: true,
          dropdownItems: controller.semesters,
          dropdownValue: controller.semesterController.text,
          onDropdownChanged:
              (value) => controller.semesterController.text = value,
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: 'Department',
          hintText: 'Select your department',
          validator:
              (value) => controller.validateRequiredField(value, 'department'),
          icon: Icons.business_outlined,
          isDropdown: true,
          dropdownItems: controller.departments,
          dropdownValue: controller.departmentController.text,
          onDropdownChanged:
              (value) => controller.departmentController.text = value,
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: 'Fee Status',
          hintText: 'Select fee status',
          validator:
              (value) => controller.validateRequiredField(value, 'fee status'),
          icon: Icons.payment_outlined,
          isDropdown: true,
          dropdownItems: controller.feeStatusOptions,
          dropdownValue: controller.feeStatusController.text,
          onDropdownChanged:
              (value) => controller.feeStatusController.text = value,
        ),
      ],
    );
  }
}
