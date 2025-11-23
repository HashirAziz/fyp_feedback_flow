// widgets/voice_feedback_section.dart
import 'package:flutter/material.dart';
import 'package:fyp_feedback_flow/utils/progress_utils.dart';
import 'package:get/get.dart';
import '../controller/student_feedback_controller.dart';

Widget buildVoiceFeedbackSection() {
  final StudentFeedbackController feedbackController =
      Get.find<StudentFeedbackController>();

  return Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withValues(
            alpha: 0.1,
          ), // Fixed: withValues(alpha: instead of withValues
          blurRadius: 10,
          offset: const Offset(0, 2),
        ),
      ],
      border: Border.all(color: Colors.blue.withValues(alpha: 0.1)), // Fixed
    ),
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Obx(
                () => Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color:
                        feedbackController.isRecording.value
                            ? Colors.red.withValues(alpha: 0.1) // Fixed
                            : Colors.blue.withValues(alpha: 0.1), // Fixed
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.mic,
                    color:
                        feedbackController.isRecording.value
                            ? Colors.red
                            : Colors.blue,
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Voice Feedback',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Speech Availability Status
          Obx(() {
            if (!feedbackController.isSpeechAvailable.value) {
              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1), // Fixed
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.warning, color: Colors.orange, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Speech recognition not available. Please check permissions.',
                        style: TextStyle(color: Colors.orange, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              );
            }
            return const SizedBox();
          }),

          // Recording Status with Live Transcription
          Obx(() {
            if (feedbackController.isRecording.value) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.05), // Fixed
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.red.withValues(alpha: 0.3),
                  ), // Fixed
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(Icons.record_voice_over, color: Colors.red[700]),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Recording... Speak now (Click Stop when done)',
                            style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Container(
                          width: 12,
                          height: 12,
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (feedbackController.lastWords.value.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue.withValues(alpha: 0.05), // Fixed
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Live Transcription:',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.blue,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              feedbackController.lastWords.value,
                              style: const TextStyle(
                                color: Colors.black87,
                                fontSize: 14,
                              ),
                            ),
                            if (feedbackController.confidenceLevel.value > 0)
                              Text(
                                'Confidence: ${(feedbackController.confidenceLevel.value * 100).toStringAsFixed(1)}%',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey[600],
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              );
            }
            return const SizedBox();
          }),

          const SizedBox(height: 12),

          // Final Recorded Text Display
          Obx(() {
            if (feedbackController.recordedText.isNotEmpty &&
                !feedbackController.isRecording.value) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.05), // Fixed
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.green.withValues(alpha: 0.3), // Fixed
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: Colors.green[700],
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Voice recorded successfully',
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      feedbackController.recordedText.value,
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              );
            }
            return const SizedBox();
          }),

          const SizedBox(height: 12),

          TextField(
            controller: feedbackController.voiceFeedbackController,
            onChanged: feedbackController.onVoiceFeedbackChanged,
            maxLines: 3,
            style: const TextStyle(color: Colors.black87),
            decoration: const InputDecoration(
              filled: true,
              fillColor: Colors.transparent,
              hintText: "Voice feedback will appear here after recording...",
              hintStyle: TextStyle(color: Colors.grey),
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(16),
            ),
          ),
          const SizedBox(height: 16),

          // FIXED: Using Column with proper spacing for buttons
          Column(
            children: [
              // First Row: Record and Cancel buttons
              Row(
                children: [
                  // Record Button
                  Obx(
                    () => Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed:
                            feedbackController.isSpeechAvailable.value
                                ? () {
                                  feedbackController.toggleRecording();
                                }
                                : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              feedbackController.isRecording.value
                                  ? Colors.red
                                  : Colors.blue,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              feedbackController.isRecording.value
                                  ? Icons.stop
                                  : Icons.mic,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              feedbackController.isRecording.value
                                  ? 'Stop Recording'
                                  : 'Start Recording',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // Cancel Button (only when recording)
                  Obx(() {
                    if (feedbackController.isRecording.value) {
                      return Expanded(
                        flex: 1,
                        child: ElevatedButton(
                          onPressed: () {
                            feedbackController.cancelRecording();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.cancel, size: 20),
                              SizedBox(width: 8),
                              Text(
                                'Cancel',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    return const SizedBox();
                  }),
                ],
              ),

              const SizedBox(height: 12),

              // Second Row: Submit button (full width)
              Obx(
                () => SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed:
                        feedbackController.isReadyToSubmit.value &&
                                feedbackController.voiceFeedbackController.text
                                    .trim()
                                    .isNotEmpty &&
                                !feedbackController.isRecording.value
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
                                await feedbackController.submitVoiceFeedback(
                                  feedbackController
                                      .voiceFeedbackController
                                      .text
                                      .trim(),
                                );

                                ProgressUtils.showSuccess(
                                  title: 'Feedback Submitted',
                                  message:
                                      'Your voice feedback has been submitted successfully. Thank you!',
                                );
                              } catch (e) {
                                Get.snackbar(
                                  'Error',
                                  'Failed to submit voice feedback: $e',
                                  backgroundColor: Colors.red,
                                  colorText: Colors.white,
                                );
                              }
                            }
                            : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          feedbackController.isReadyToSubmit.value &&
                                  feedbackController
                                      .voiceFeedbackController
                                      .text
                                      .trim()
                                      .isNotEmpty &&
                                  !feedbackController.isRecording.value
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
                              'Submit Voice Feedback',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
