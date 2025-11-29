import 'package:flutter/material.dart';
import 'package:fyp_feedback_flow/core/app_constants.dart';
import 'package:get/get.dart';
import 'package:fyp_feedback_flow/theme/colors.dart';
import '../signup/models/user_model.dart';
import 'profile_controller.dart';

class ProfileScreen extends StatelessWidget {
  final ProfileController controller = Get.put(ProfileController());

  ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          // Custom App Bar with Gradient
          _buildCustomAppBar(),

          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return _buildLoadingState();
              }

              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Profile Card with Avatar
                    _buildProfileCard(),
                    const SizedBox(height: 24),

                    // Information Sections
                    _buildInformationSections(),
                    const SizedBox(height: 24),

                    // Update Button
                    _buildUpdateButton(),
                    const SizedBox(height: 20),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomAppBar() {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryColor,
            AppColors.primaryColor.withValues(alpha: 0.8),
            Colors.blue[700]!,
          ],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(25),
          bottomRight: Radius.circular(25),
        ),
      ),
      child: Stack(
        children: [
          // Background Pattern
          Positioned(
            top: 10,
            right: 20,
            child: Opacity(
              opacity: 0.1,
              child: Icon(Icons.person, size: 80, color: Colors.white),
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.only(top: 50, left: 20, right: 20),
            child: Row(
              children: [
                // Back Button
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Get.back(),
                  ),
                ),

                const Spacer(),

                // Title
                const Text(
                  'My Profile',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const Spacer(),

                // Reset Button
                Obx(
                  () =>
                      controller.hasChanges
                          ? Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: IconButton(
                              icon: const Icon(
                                Icons.refresh,
                                color: Colors.white,
                              ),
                              onPressed: controller.resetForm,
                              tooltip: 'Reset Changes',
                            ),
                          )
                          : const SizedBox(width: 48),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation(AppColors.primaryColor),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Loading Profile...',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Avatar with Status
          Stack(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primaryColor, Colors.blue[700]!],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryColor.withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(Icons.person, size: 40, color: Colors.white),
              ),
              Positioned(
                bottom: 4,
                right: 4,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(width: 16),

          // User Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.currentUser.value?.name ?? 'Loading...',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: 6),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _getUserTypeColor().withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _getUserTypeColor().withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    controller.userTypeDisplay.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: _getUserTypeColor(),
                      letterSpacing: 0.5,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                Row(
                  children: [
                    Icon(Icons.email, size: 14, color: Colors.grey[600]),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        controller.currentUser.value?.email ?? '',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInformationSections() {
    return Column(
      children: [
        // Personal Information Section
        _buildSection(
          title: 'Personal Information',
          icon: Icons.person_outline,
          child: _buildPersonalInfoSection(),
        ),

        const SizedBox(height: 20),

        // Academic/Professional Information
        if (controller.currentUser.value is! AdminModel)
          _buildSection(
            title: _getSectionTitle(),
            icon: _getSectionIcon(),
            child: _buildUserTypeSpecificFields(),
          ),
      ],
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 20, color: AppColors.primaryColor),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),

          // Section Content
          Padding(padding: const EdgeInsets.all(20), child: child),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoSection() {
    return Column(
      children: [
        _buildFormField(
          controller: controller.nameController,
          label: 'Full Name',
          icon: Icons.person,
          validator: (value) {
            if (value == null || value.isEmpty) return 'Please enter your name';
            return null;
          },
        ),

        const SizedBox(height: 16),

        _buildFormField(
          controller: controller.emailController,
          label: 'Email Address',
          icon: Icons.email,
          keyboardType: TextInputType.emailAddress,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your email';
            }
            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
              return 'Please enter a valid email';
            }
            return null;
          },
        ),

        const SizedBox(height: 16),

        _buildFormField(
          controller: controller.phoneController,
          label: 'Phone Number',
          icon: Icons.phone,
          keyboardType: TextInputType.phone,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter phone number';
            }
            if (!RegExp(r'^[0-9]{11,13}$').hasMatch(value)) {
              return 'Please enter valid phone number';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey[600]),
        prefixIcon: Icon(icon, color: AppColors.primaryColor),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.primaryColor, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey[50],
      ),
      validator: validator,
    );
  }

  Widget _buildUserTypeSpecificFields() {
    final user = controller.currentUser.value;

    if (user is StudentModel) {
      return _buildStudentFields();
    } else if (user is FacultyStaffModel) {
      return _buildFacultyStaffFields();
    } else if (user is DriverConductorModel) {
      return _buildDriverConductorFields();
    } else if (user is AdminModel) {
      return _buildAdminFields();
    }

    return const SizedBox.shrink();
  }

  Widget _buildStudentFields() {
    return Column(
      children: [
        _buildFormField(
          controller: controller.systemIdController,
          label: 'System ID',
          icon: Icons.badge,
        ),

        const SizedBox(height: 16),

        _buildFormField(
          controller: controller.departmentController,
          label: 'Department',
          icon: Icons.school,
        ),

        const SizedBox(height: 16),

        _buildDropdownField(
          value:
              controller.semesterController.text.isEmpty
                  ? null
                  : controller.semesterController.text,
          label: 'Semester',
          icon: Icons.class_,
          items: controller.semesters,
          onChanged:
              (value) => controller.semesterController.text = value ?? '',
        ),

        const SizedBox(height: 16),

        Obx(
          () => _buildDropdownField(
            value:
                controller.selectedShift.value.isEmpty
                    ? null
                    : controller.selectedShift.value,
            label: 'Shift',
            icon: Icons.schedule,
            items: controller.shifts,
            onChanged: (value) => controller.selectedShift.value = value ?? '',
          ),
        ),

        const SizedBox(height: 16),

        Obx(
          () => _buildDropdownField(
            value:
                controller.selectedBusRoute.value.isEmpty
                    ? null
                    : controller.selectedBusRoute.value,
            label: 'Bus Route',
            icon: Icons.directions_bus,
            items: controller.busRoutes,
            onChanged:
                (value) => controller.selectedBusRoute.value = value ?? '',
          ),
        ),
      ],
    );
  }

  Widget _buildFacultyStaffFields() {
    return Column(
      children: [
        _buildFormField(
          controller: controller.departmentController,
          label: 'Department',
          icon: Icons.school,
        ),

        const SizedBox(height: 16),

        Obx(
          () => _buildDropdownField(
            value:
                controller.selectedBusRoute.value.isEmpty
                    ? null
                    : controller.selectedBusRoute.value,
            label: 'Bus Route',
            icon: Icons.directions_bus,
            items: controller.busRoutes,
            onChanged:
                (value) => controller.selectedBusRoute.value = value ?? '',
          ),
        ),
      ],
    );
  }

  Widget _buildDriverConductorFields() {
    return Obx(
      () => _buildDropdownField(
        value:
            controller.selectedBusRoute.value.isEmpty
                ? null
                : controller.selectedBusRoute.value,
        label: 'Bus Route',
        icon: Icons.directions_bus,
        items: controller.busRoutes,
        onChanged: (value) => controller.selectedBusRoute.value = value ?? '',
      ),
    );
  }

  Widget _buildAdminFields() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue[100]!),
      ),
      child: Row(
        children: [
          Icon(Icons.info, color: Colors.blue[600], size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Admin accounts have limited editable fields for security purposes.',
              style: TextStyle(
                color: Colors.blue[800],
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownField({
    required String? value,
    required String label,
    required IconData icon,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey[600]),
        prefixIcon: Icon(icon, color: AppColors.primaryColor),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.primaryColor, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey[50],
      ),
      items:
          items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item, style: const TextStyle(fontSize: 14)),
            );
          }).toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildUpdateButton() {
    return Obx(() {
      final hasChanges = controller.hasChanges;
      final isUpdating = controller.isUpdating.value;

      return Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          gradient:
              hasChanges
                  ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primaryColor, Colors.blue[700]!],
                  )
                  : null,
          color: hasChanges ? null : Colors.grey[400],
          borderRadius: BorderRadius.circular(16),
          boxShadow:
              hasChanges
                  ? [
                    BoxShadow(
                      color: AppColors.primaryColor.withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                  : null,
        ),
        child: ElevatedButton(
          onPressed:
              hasChanges && !isUpdating ? controller.updateProfile : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child:
              isUpdating
                  ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(Colors.white),
                    ),
                  )
                  : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        hasChanges ? Icons.save : Icons.check_circle,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        hasChanges ? 'UPDATE PROFILE' : 'NO CHANGES',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
        ),
      );
    });
  }

  // Helper Methods
  Color _getUserTypeColor() {
    switch (controller.currentUser.value?.userType) {
      case 'student':
        return Colors.green;
      case 'faculty_staff':
        return Colors.orange;
      case 'driver_conductor':
        return Colors.purple;
      case 'admin':
        return Colors.red;
      default:
        return AppColors.primaryColor;
    }
  }

  String _getSectionTitle() {
    switch (controller.currentUser.value?.userType) {
      case 'student':
        return 'Academic Information';
      case 'faculty_staff':
        return 'Professional Information';
      case 'driver_conductor':
        return 'Work Information';
      default:
        return 'Information';
    }
  }

  IconData _getSectionIcon() {
    switch (controller.currentUser.value?.userType) {
      case AppConstants.student:
        return Icons.school;
      case AppConstants.facultyStaff:
        return Icons.work;
      case AppConstants.driverConductor:
        return Icons.directions_bus;
      default:
        return Icons.info;
    }
  }
}
