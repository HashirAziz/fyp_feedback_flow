import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/progress_utils.dart';
import '../controller/student_feedback_controller.dart';

Widget buildTextFeedbackSection() {
  final StudentFeedbackController feedbackController =
      Get.find<StudentFeedbackController>();

  return Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withValues(alpha: 0.1),
          blurRadius: 10,
          offset: const Offset(0, 2),
        ),
      ],
      border: Border.all(color: Colors.blue.withValues(alpha: 0.1)),
    ),
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.text_fields,
                  color: Colors.blue[700],
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Text Feedback',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Warning message if both fields are filled
          Obx(
            () =>
                feedbackController.isBothFieldsFilled.value
                    ? Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: const [
                          Icon(Icons.warning, color: Colors.red, size: 20),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Please use only one feedback method at a time.',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    )
                    : const SizedBox.shrink(),
          ),
          const SizedBox(height: 12),

          TextField(
            controller: feedbackController.textFeedbackController,
            onChanged: feedbackController.onTextFeedbackChanged,
            maxLines: 4,
            style: const TextStyle(color: Colors.black87),
            decoration: const InputDecoration(
              filled: true,
              fillColor: Colors.transparent,
              hintText: "Type your feedback or suggestions here...",
              hintStyle: TextStyle(color: Colors.grey),
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(16),
            ),
          ),
          const SizedBox(height: 16),

          Obx(
            () => SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed:
                    feedbackController.isReadyToSubmit.value &&
                            feedbackController.textFeedbackController.text
                                .trim()
                                .isNotEmpty
                        ? () async {
                          if (feedbackController.isBothFieldsFilled.value) {
                            Get.snackbar(
                              'Error',
                              'Please use only one feedback method',
                              backgroundColor: Colors.red,
                              colorText: Colors.white,
                            );
                            return;
                          }

                          try {
                            await feedbackController.submitTextFeedback(
                              feedbackController.textFeedbackController.text
                                  .trim(),
                            );

                            ProgressUtils.showSuccess(
                              title: 'Feedback Submitted',
                              message: 'Thank you for your valuable feedback!',
                            );
                          } catch (e) {
                            Get.snackbar(
                              'Error',
                              'Failed to submit feedback: $e',
                              backgroundColor: Colors.red,
                              colorText: Colors.white,
                            );
                          }
                        }
                        : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      feedbackController.isReadyToSubmit.value &&
                              feedbackController.textFeedbackController.text
                                  .trim()
                                  .isNotEmpty
                          ? Colors.blue
                          : Colors.grey,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child:
                    feedbackController.isLoading.value
                        ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                        : const Text(
                          "Submit Text Feedback",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
