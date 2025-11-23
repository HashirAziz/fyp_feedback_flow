// widgets/custom_text_field.dart
import 'package:flutter/material.dart';
import 'package:fyp_feedback_flow/theme/colors.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String label;
  final String hintText;
  final String? Function(String?) validator;
  final IconData icon;
  final TextInputType keyboardType;
  final bool obscureText;
  final bool showPassword;
  final VoidCallback? onTogglePassword;
  final bool isDropdown;
  final List<String>? dropdownItems;
  final Function(String)? onDropdownChanged;
  final String? dropdownValue; // Separate value for dropdowns
  final bool enabled;

  const CustomTextField({
    super.key,
    this.controller,
    required this.label,
    required this.hintText,
    required this.validator,
    required this.icon,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.showPassword = false,
    this.onTogglePassword,
    this.isDropdown = false,
    this.dropdownItems,
    this.onDropdownChanged,
    this.dropdownValue,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.primaryColor,
          ),
        ),
        const SizedBox(height: 8),
        Container(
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
          child: isDropdown ? _buildDropdown() : _buildTextFormField(),
        ),
      ],
    );
  }

  Widget _buildTextFormField() {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText && !showPassword,
      enabled: enabled,
      style: const TextStyle(
        color: AppColors.primaryColor,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(
          color: AppColors.greyColor,
          fontWeight: FontWeight.w400,
        ),
        border: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        prefixIcon: Icon(
          icon,
          color: AppColors.primaryColor.withValues(alpha: 0.7),
        ),
        suffixIcon:
            onTogglePassword != null
                ? IconButton(
                  icon: Icon(
                    showPassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: AppColors.primaryColor.withValues(alpha: 0.7),
                  ),
                  onPressed: onTogglePassword,
                )
                : null,
        filled: true,
        fillColor: Colors.white,
      ),
      validator: validator,
    );
  }

  Widget _buildDropdown() {
    return DropdownButtonFormField<String>(
      value: dropdownValue?.isEmpty ?? true ? null : dropdownValue,
      items:
          dropdownItems
              ?.map(
                (item) => DropdownMenuItem(
                  value: item,
                  child: Text(
                    item,
                    style: const TextStyle(
                      color: AppColors.primaryColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              )
              .toList(),
      onChanged:
          enabled
              ? (value) {
                onDropdownChanged?.call(value ?? '');
              }
              : null,
      decoration: InputDecoration(
        border: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        hintText: hintText,
        prefixIcon: Icon(
          icon,
          color: AppColors.primaryColor.withValues(alpha: 0.7),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      validator: validator,
      dropdownColor: Colors.white,
      icon: Icon(Icons.arrow_drop_down_rounded, color: AppColors.primaryColor),
    );
  }
}
