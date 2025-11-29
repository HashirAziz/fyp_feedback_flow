import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/colors.dart';
import 'controller/fee_controller.dart';
import 'widgets/existing_challan_widget.dart';
import 'widgets/image_preview_widget.dart';
import 'widgets/source_selection_widget.dart';
import 'widgets/upload_button_widget.dart';

class UploadFeeChallanScreen extends StatelessWidget {
  UploadFeeChallanScreen({super.key});

  final FeeController feeController = Get.put(FeeController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.primaryColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Upload Fee Challan',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: Obx(() {
        if (feeController.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderSection(),
              const SizedBox(height: 24),

              // Show different sections based on state
              _buildContentSection(),

              // Error Message
              if (feeController.errorMessage.isNotEmpty) ...[
                _buildErrorMessage(),
              ],
            ],
          ),
        );
      }),
    );
  }

  Widget _buildContentSection() {
    return Obx(() {
      final hasExistingChallan = feeController.hasExistingChallan;
      final canModify = feeController.canModifyFee;
      final hasSelectedImage = feeController.hasSelectedImage;

      print(
        'UI State - hasExistingChallan: $hasExistingChallan, canModify: $canModify, hasSelectedImage: $hasSelectedImage',
      );

      // If fee is verified and has existing challan - show only existing challan
      if (hasExistingChallan && !canModify) {
        return Column(
          children: [
            ExistingChallanWidget(
              user: feeController.currentUser.value,
              onRemove: feeController.removeExistingChallan,
              isRemoving: feeController.isRemoving.value,
              canModify: canModify,
            ),
          ],
        );
      }

      // If has existing challan but can modify - show existing + upload options
      if (hasExistingChallan && canModify) {
        return Column(
          children: [
            ExistingChallanWidget(
              user: feeController.currentUser.value,
              onRemove: feeController.removeExistingChallan,
              isRemoving: feeController.isRemoving.value,
              canModify: canModify,
            ),
            const SizedBox(height: 24),
            if (hasSelectedImage) ...[
              ImagePreviewWidget(
                imageBase64: feeController.selectedImageBase64.value,
                fileName: feeController.fileName.value,
                onRemove: feeController.clearSelectedImage,
              ),
              const SizedBox(height: 16),
              UploadButtonWidget(
                isUploading: feeController.isUploading.value,
                hasImage: hasSelectedImage,
                onUpload: feeController.uploadFeeChallan,
                uploadStatus: feeController.uploadStatus.value,
              ),
              const SizedBox(height: 16),
            ] else ...[
              SourceSelectionWidget(
                onGalleryTap: feeController.pickImageFromGallery,
                onCameraTap: feeController.takePictureFromCamera,
                hasImage: hasSelectedImage,
              ),
              const SizedBox(height: 16),
            ],
            _buildInstructionsSection(),
          ],
        );
      }

      // If no existing challan and can modify - show upload options
      if (!hasExistingChallan && canModify) {
        return Column(
          children: [
            _buildNoChallanSection(),
            const SizedBox(height: 24),
            if (hasSelectedImage) ...[
              ImagePreviewWidget(
                imageBase64: feeController.selectedImageBase64.value,
                fileName: feeController.fileName.value,
                onRemove: feeController.clearSelectedImage,
              ),
              const SizedBox(height: 16),
              UploadButtonWidget(
                isUploading: feeController.isUploading.value,
                hasImage: hasSelectedImage,
                onUpload: feeController.uploadFeeChallan,
                uploadStatus: feeController.uploadStatus.value,
              ),
            ] else ...[
              SourceSelectionWidget(
                onGalleryTap: feeController.pickImageFromGallery,
                onCameraTap: feeController.takePictureFromCamera,
                hasImage: hasSelectedImage,
              ),
            ],
            const SizedBox(height: 24),
            _buildInstructionsSection(),
          ],
        );
      }

      // Default fallback
      return _buildNoChallanSection();
    });
  }

  Widget _buildHeaderSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.primaryColor.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.receipt_long, size: 48, color: AppColors.primaryColor),
          const SizedBox(height: 12),
          Text(
            'Fee Challan Management',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textColor,
            ),
          ),
          const SizedBox(height: 8),
          Obx(() {
            if (feeController.isFeeVerified) {
              return Text(
                'Your fee challan has been verified and is locked for modifications.',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.successColor,
                  height: 1.4,
                ),
              );
            } else if (feeController.hasExistingChallan) {
              return Text(
                'You have an existing fee challan. You can remove it and upload a new one if needed.',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.greyColor,
                  height: 1.4,
                ),
              );
            } else {
              return Text(
                'Upload a clear picture of your fee challan. Make sure all details are visible.',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.greyColor,
                  height: 1.4,
                ),
              );
            }
          }),
        ],
      ),
    );
  }

  Widget _buildNoChallanSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.greyColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.greyColor.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Icon(Icons.receipt_long, size: 48, color: AppColors.greyColor),
          const SizedBox(height: 12),
          Text(
            'No Fee Challan Uploaded',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.greyColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Please upload your fee challan using the options below.',
            style: TextStyle(fontSize: 14, color: AppColors.greyColor),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorMessage() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.errorColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.errorColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: AppColors.errorColor, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              feeController.errorMessage.value,
              style: TextStyle(color: AppColors.errorColor, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionsSection() {
    return Container(
      margin: const EdgeInsets.only(top: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.secondaryColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.greyColor.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Instructions',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textColor,
            ),
          ),
          const SizedBox(height: 12),
          _buildInstructionItem('1. Ensure good lighting when taking picture'),
          _buildInstructionItem('2. Capture the entire challan in frame'),
          _buildInstructionItem('3. Make sure all text is clear and readable'),
          _buildInstructionItem('4. Avoid glare and shadows on the document'),
          _buildInstructionItem('5. File size should be less than 5MB'),
        ],
      ),
    );
  }

  Widget _buildInstructionItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle, size: 16, color: AppColors.successColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 14, color: AppColors.greyColor),
            ),
          ),
        ],
      ),
    );
  }
}
