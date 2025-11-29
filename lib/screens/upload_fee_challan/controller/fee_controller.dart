import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../services/image_picker_service.dart';
import '../../../theme/colors.dart';
import '../../signup/models/user_model.dart';
import '../repository/fee_repository.dart';

class FeeController extends GetxController {
  final FeeRepository _feeRepository = FeeRepository();
  final ImagePickerService _imagePickerService = ImagePickerService();

  final Rx<StudentModel> currentUser = Rx<StudentModel>(StudentModel.empty());
  final RxString selectedImageBase64 = ''.obs;
  final RxString fileName = ''.obs;
  final RxBool isLoading = false.obs;
  final RxBool isUploading = false.obs;
  final RxBool isRemoving = false.obs;
  final RxString uploadStatus = ''.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _loadUserData();
    _setupUserStream();
  }

  void _loadUserData() async {
    try {
      isLoading.value = true;
      final String userId = FirebaseAuth.instance.currentUser?.uid ?? '';
      if (userId.isEmpty) {
        errorMessage.value = 'User not logged in';
        return;
      }
      final user = await _feeRepository.getUserData(userId);
      currentUser.value = user;
    } catch (e) {
      errorMessage.value = 'Failed to load user data: $e';
    } finally {
      isLoading.value = false;
    }
  }

  void _setupUserStream() {
    final String userId = FirebaseAuth.instance.currentUser?.uid ?? '';
    if (userId.isEmpty) return;

    _feeRepository
        .getUserStream(userId)
        .listen(
          (user) {
            currentUser.value = user;
            print('User stream updated: hasFeeImage = ${user.hasFeeImage}');
          },
          onError: (error) {
            print('Error in user stream: $error');
            errorMessage.value = 'Stream error: $error';
          },
        );
  }

  Future<void> pickImageFromGallery() async {
    try {
      if (!currentUser.value.canModifyFee) {
        errorMessage.value = 'Cannot modify verified fee challan';
        return;
      }

      errorMessage.value = '';
      final base64Image = await _imagePickerService.pickImageFromGallery();
      if (base64Image != null) {
        selectedImageBase64.value = base64Image;
        fileName.value = _imagePickerService.getFileName(base64Image);
        print('Image selected from gallery: ${fileName.value}');
      }
    } catch (e) {
      errorMessage.value = 'Failed to pick image: $e';
    }
  }

  Future<void> takePictureFromCamera() async {
    try {
      if (!currentUser.value.canModifyFee) {
        errorMessage.value = 'Cannot modify verified fee challan';
        return;
      }

      errorMessage.value = '';
      final base64Image = await _imagePickerService.takePictureFromCamera();
      if (base64Image != null) {
        selectedImageBase64.value = base64Image;
        fileName.value = _imagePickerService.getFileName(base64Image);
        print('Image taken from camera: ${fileName.value}');
      }
    } catch (e) {
      errorMessage.value = 'Failed to take picture: $e';
    }
  }

  Future<void> uploadFeeChallan() async {
    if (selectedImageBase64.isEmpty) {
      errorMessage.value = 'Please select an image first';
      return;
    }

    if (!currentUser.value.canModifyFee) {
      errorMessage.value = 'Cannot modify verified fee challan';
      return;
    }

    try {
      isUploading.value = true;
      uploadStatus.value = 'Uploading...';
      errorMessage.value = '';

      final String userId = currentUser.value.uid;
      if (userId.isEmpty) {
        throw Exception('User ID is empty');
      }

      // Upload to user document
      await _feeRepository.uploadFeeChallan(
        userId,
        selectedImageBase64.value,
        fileName.value,
      );

      uploadStatus.value = 'Upload successful!';

      // Clear selected image after successful upload
      selectedImageBase64.value = '';
      fileName.value = '';

      Get.snackbar(
        'Success',
        'Fee challan uploaded successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.successColor,
        colorText: Colors.white,
      );

      // Force reload user data to get latest from Firestore
      _loadUserData();
    } catch (e) {
      errorMessage.value = 'Upload failed: $e';
      uploadStatus.value = 'Upload failed';

      Get.snackbar(
        'Error',
        'Failed to upload fee challan: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.errorColor,
        colorText: Colors.white,
      );
    } finally {
      isUploading.value = false;
    }
  }

  Future<void> removeExistingChallan() async {
    if (!currentUser.value.canModifyFee) {
      errorMessage.value = 'Cannot remove verified fee challan';
      return;
    }

    try {
      isRemoving.value = true;
      errorMessage.value = '';

      final String userId = currentUser.value.uid;
      if (userId.isEmpty) {
        throw Exception('User ID is empty');
      }

      await _feeRepository.removeFeeChallan(userId);

      Get.snackbar(
        'Success',
        'Fee challan removed successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.successColor,
        colorText: Colors.white,
      );

      // Force reload user data to get latest from Firestore
      _loadUserData();
    } catch (e) {
      errorMessage.value = 'Failed to remove fee challan: $e';

      Get.snackbar(
        'Error',
        'Failed to remove fee challan: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.errorColor,
        colorText: Colors.white,
      );
    } finally {
      isRemoving.value = false;
    }
  }

  void clearSelectedImage() {
    selectedImageBase64.value = '';
    fileName.value = '';
    errorMessage.value = '';
    uploadStatus.value = '';
    print('Selected image cleared');
  }

  bool get hasSelectedImage => selectedImageBase64.isNotEmpty;
  bool get hasExistingChallan => currentUser.value.hasFeeImage;
  bool get isFeeVerified => currentUser.value.isFeeVerified;
  bool get canModifyFee => currentUser.value.canModifyFee;
}
