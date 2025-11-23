// screens/signup/create_new_account_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fyp_feedback_flow/routes/app_routes.dart';
import 'package:fyp_feedback_flow/screens/signup/controller/signup_controller.dart';
import 'package:fyp_feedback_flow/theme/colors.dart';
import 'package:fyp_feedback_flow/widgets/profile_picture_widget.dart';
import 'package:fyp_feedback_flow/widgets/user_type_dropdown.dart';
import 'package:fyp_feedback_flow/widgets/custom_text_field.dart';

import 'widgets/student_fields.dart';

class CreateNewAccountScreen extends StatefulWidget {
  const CreateNewAccountScreen({super.key});

  @override
  State<CreateNewAccountScreen> createState() => _CreateNewAccountScreenState();
}

class _CreateNewAccountScreenState extends State<CreateNewAccountScreen> {
  late SignupController _signupController;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _signupController =
        Get.isRegistered<SignupController>()
            ? Get.find<SignupController>()
            : Get.put(SignupController());
  }

  @override
  void dispose() {
    Get.delete<SignupController>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondaryColor,
      appBar: AppBar(
        backgroundColor: AppColors.secondaryColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_rounded,
            color: AppColors.primaryColor,
          ),
          onPressed: () {
            Get.offNamed(AppRoutes.loginScreen);
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Logo and Title
                _buildHeaderSection(),
                const SizedBox(height: 32),

                // Profile Picture
                ProfilePictureWidget(
                  onImageSelected: (base64Image) {
                    _signupController.profilePictureBase64.value = base64Image;
                  },
                ),
                const SizedBox(height: 32),

                // User Type Dropdown
                UserTypeDropdown(controller: _signupController),
                const SizedBox(height: 20),

                // Common Fields
                _buildCommonFields(),
                const SizedBox(height: 16),

                _buildDynamicFields(),

                _buildBusRouteField(),

                // Password Fields
                _buildPasswordFields(),
                const SizedBox(height: 32),

                // Create Account Button and Login
                _buildActionButtons(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Column(
      children: [
        const Text(
          'Create Account',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: AppColors.primaryColor,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Fill in your details to get started',
          style: TextStyle(fontSize: 16, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildCommonFields() {
    return Column(
      children: [
        CustomTextField(
          controller: _signupController.nameController,
          label: 'Full Name',
          hintText: 'Enter your full name',
          validator:
              (value) =>
                  _signupController.validateRequiredField(value, 'full name'),
          icon: Icons.person_outline,
        ),
        const SizedBox(height: 16),
        CustomTextField(
          controller: _signupController.emailController,
          label: 'Email',
          hintText: 'Enter your email',
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter an email';
            }
            if (!value.contains('@')) {
              return 'Please enter a valid email';
            }
            return null;
          },
          icon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 16),
        Obx(() {
          if (_signupController.isAdmin) return const SizedBox();
          return CustomTextField(
            controller: _signupController.phoneController,
            label: 'Phone Number',
            hintText: '03XX-XXXXXXX',
            validator: _signupController.validatePhoneNumber,
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
          );
        }),
      ],
    );
  }

  Widget _buildBusRouteField() {
    return Obx(() {
      if (_signupController.isAdmin) return const SizedBox();
      return Column(
        children: [
          const SizedBox(height: 16),
          CustomTextField(
            label: 'Bus Route',
            hintText: 'Select your bus route',
            validator:
                (value) =>
                    _signupController.validateRequiredField(value, 'bus route'),
            icon: Icons.directions_bus_outlined,
            isDropdown: true,
            dropdownItems: _signupController.busRoutes,
            dropdownValue: _signupController.selectedBusRoute.value,
            onDropdownChanged:
                (value) => _signupController.selectedBusRoute.value = value,
          ),
        ],
      );
    });
  }

  Widget _buildDynamicFields() {
    return Obx(() {
      if (_signupController.isStudent) {
        return StudentFields(controller: _signupController);
      } else if (_signupController.isFacultyStaff) {
        return CustomTextField(
          label: 'Department',
          hintText: 'Select your department',
          validator:
              (value) =>
                  _signupController.validateRequiredField(value, 'department'),
          icon: Icons.business_outlined,
          isDropdown: true,
          dropdownItems: _signupController.departments,
          dropdownValue: _signupController.departmentController.text,
          onDropdownChanged:
              (value) => _signupController.departmentController.text = value,
        );
      }
      return const SizedBox();
    });
  }

  Widget _buildPasswordFields() {
    return Column(
      children: [
        const SizedBox(height: 16),
        CustomTextField(
          controller: _signupController.passwordController,
          label: 'Password',
          hintText: 'Enter your password',
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your password';
            }
            if (value.length < 6) {
              return 'Password must be at least 6 characters';
            }
            return null;
          },
          icon: Icons.lock_outline,
          obscureText: true,
          showPassword: _signupController.showPassword.value,
          onTogglePassword: _signupController.toggleShowPassword,
        ),
        const SizedBox(height: 16),
        CustomTextField(
          controller: _signupController.confirmPasswordController,
          label: 'Confirm Password',
          hintText: 'Confirm your password',
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please confirm your password';
            }
            if (value != _signupController.passwordController.text) {
              return 'Passwords do not match';
            }
            return null;
          },
          icon: Icons.lock_outline,
          obscureText: true,
          showPassword: _signupController.showConfirmPassword.value,
          onTogglePassword: _signupController.toggleShowConfirmPassword,
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        Obx(() {
          return ElevatedButton(
            onPressed:
                _signupController.isLoading.value
                    ? null
                    : () {
                      _signupController.createAccount(_formKey);
                    },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
              shadowColor: AppColors.primaryColor.withValues(alpha: 0.3),
            ),
            child:
                _signupController.isLoading.value
                    ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                    : const Text(
                      'Create Account',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
          );
        }),
        const SizedBox(height: 20),
        _buildLoginButton(),
      ],
    );
  }

  Widget _buildLoginButton() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Already have an account? ',
          style: TextStyle(color: Colors.grey[600], fontSize: 14),
        ),
        GestureDetector(
          onTap: () {
            Get.offNamed(AppRoutes.loginScreen);
          },
          child: const Text(
            'Login',
            style: TextStyle(
              color: AppColors.primaryColor,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
