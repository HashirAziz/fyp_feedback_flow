import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/progress_utils.dart';
import '../model/feedback_model.dart';
import '../repository/view_feedback_repository.dart';

class ViewFeedbackController extends GetxController {
  final ViewFeedbackRepository viewFeedbackRepo;
  ViewFeedbackController({required this.viewFeedbackRepo});

  // Observable variables
  final RxList<ViewFeedback> _feedbacks = <ViewFeedback>[].obs;
  final RxBool _isLoading = false.obs;
  final RxBool _isLoadingMore = false.obs;
  final RxBool _hasMoreData = true.obs;
  final RxString _error = ''.obs;
  String? userType;

  // Getters
  List<ViewFeedback> get feedbacks => _feedbacks;
  bool get isLoading => _isLoading.value;
  bool get isLoadingMore => _isLoadingMore.value;
  bool get hasMoreData => _hasMoreData.value;
  String get error => _error.value;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args != null) {
      userType = args;
    }
  }

  // For initial load
  Future<void> loadInitialFeedbacks(String userId) async {
    _isLoading.value = true;
    _error.value = '';

    try {
      final initialFeedbacks = await viewFeedbackRepo.getFeedbacksPaginated(
        userId: userId,
        userType: userType,
        lastDocument: null,
      );

      _feedbacks.clear();
      _feedbacks.addAll(initialFeedbacks);
      _hasMoreData.value =
          initialFeedbacks.length == ViewFeedbackRepository.pageSize;
    } catch (e) {
      _error.value = 'Failed to load feedbacks: $e';
    } finally {
      _isLoading.value = false;
    }
  }

  // For loading more data
  Future<void> loadMoreFeedbacks(String userId) async {
    if (_isLoadingMore.value || !_hasMoreData.value) return;

    _isLoadingMore.value = true;

    try {
      final lastDocument = await viewFeedbackRepo.getLastDocument(
        userId: userId,
        currentFeedbacks: _feedbacks,
      );

      final newFeedbacks = await viewFeedbackRepo.getFeedbacksPaginated(
        userId: userId,
        userType: userType,
        lastDocument: lastDocument,
      );

      if (newFeedbacks.isNotEmpty) {
        _feedbacks.addAll(newFeedbacks);
        _hasMoreData.value =
            newFeedbacks.length == ViewFeedbackRepository.pageSize;
      } else {
        _hasMoreData.value = false;
      }
    } catch (e) {
      _error.value = 'Failed to load more feedbacks: $e';
    } finally {
      _isLoadingMore.value = false;
    }
  }

  // Refresh data
  Future<void> refreshFeedbacks(String userId) async {
    _hasMoreData.value = true;
    await loadInitialFeedbacks(userId);
  }

  // Delete feedback
  Future<void> deleteFeedbackFunction(String feedbackId) async {
    try {
      await viewFeedbackRepo.deleteFeedback(feedbackId);
      // Remove from local list
      _feedbacks.removeWhere((feedback) => feedback.id == feedbackId);
    } catch (e) {
      _error.value = 'Failed to delete feedback: $e';
    }
  }

  void showDeleteDialog(ViewFeedback feedback) {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Feedback'),
        content: const Text('Are you sure you want to delete this feedback?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Get.back();
              deleteFeedback(feedback);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void deleteFeedback(ViewFeedback feedback) {
    deleteFeedbackFunction(feedback.id)
        .then((_) {
          ProgressUtils.showSuccess(
            title: 'Success',
            message: 'Feedback deleted successfully',
          );
        })
        .catchError((error) {
          ProgressUtils.showError(
            title: 'Error',
            message: 'Failed to delete feedback: $error',
          );
        });
  }

  // Clear all data
  void clearData() {
    _feedbacks.clear();
    _isLoading.value = false;
    _isLoadingMore.value = false;
    _hasMoreData.value = true;
    _error.value = '';
  }
}
