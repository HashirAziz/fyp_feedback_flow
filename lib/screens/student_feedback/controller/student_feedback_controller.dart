import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'dart:convert';

import '../repository/student_feedback_repository.dart';

class StudentFeedbackController extends GetxController {
  final FeedbackRepository feedbackRepository;
  StudentFeedbackController({required this.feedbackRepository});

  final TextEditingController textFeedbackController = TextEditingController();
  final TextEditingController voiceFeedbackController = TextEditingController();

  // Speech to Text
  late stt.SpeechToText _speech;
  var isSpeechAvailable = false.obs;
  var lastWords = ''.obs;
  var confidenceLevel = 0.0.obs;

  // Observables
  var isLoading = false.obs;
  var sentimentResult = ''.obs;
  var errorMessage = ''.obs;
  var isRecording = false.obs;
  var recordedText = ''.obs;
  var selectedFeedbackType = 'none'.obs;
  var submissionSuccess = false.obs;

  // Form validation
  var isTextFeedbackFilled = false.obs;
  var isVoiceFeedbackFilled = false.obs;
  var isBothFieldsFilled = false.obs;
  var isReadyToSubmit = false.obs;

  @override
  void onInit() {
    super.onInit();
    _initializeSpeech();
    _setupTextListeners();
  }

  void _setupTextListeners() {
    textFeedbackController.addListener(_updateFormState);
    voiceFeedbackController.addListener(_updateFormState);
  }

  void _updateFormState() {
    final textFilled = textFeedbackController.text.trim().isNotEmpty;
    final voiceFilled = voiceFeedbackController.text.trim().isNotEmpty;

    isTextFeedbackFilled.value = textFilled;
    isVoiceFeedbackFilled.value = voiceFilled;
    isBothFieldsFilled.value = textFilled && voiceFilled;
    isReadyToSubmit.value = textFilled || voiceFilled;
  }

  void _initializeSpeech() async {
    _speech = stt.SpeechToText();
    isSpeechAvailable.value = await _speech.initialize(
      onStatus: (status) {
        if (kDebugMode) {
          print('🎤 Speech status: $status');
        }
        if (status == 'notListening' && isRecording.value) {
          if (lastWords.value.isNotEmpty) {
            _restartListening();
          }
        }
      },
      onError: (error) {
        if (kDebugMode) {
          print('❌ Speech error: $error');
        }
        errorMessage.value = 'Speech recognition error: $error';
      },
    );
  }

  void _restartListening() async {
    try {
      if (isRecording.value && isSpeechAvailable.value) {
        await _speech.listen(
          onResult: (result) {
            lastWords.value = result.recognizedWords;
            confidenceLevel.value = result.confidence;

            if (result.finalResult) {
              if (recordedText.value.isNotEmpty) {
                recordedText.value =
                    '${recordedText.value} ${result.recognizedWords}';
              } else {
                recordedText.value = result.recognizedWords;
              }
              voiceFeedbackController.text = recordedText.value;
              _updateFormState();
            }
          },
          listenFor: const Duration(minutes: 10),
          pauseFor: const Duration(seconds: 5),
          partialResults: true,
          localeId: 'en_US',
          cancelOnError: false,
          listenMode: stt.ListenMode.dictation,
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Failed to restart listening: $e');
      }
    }
  }

  void startRecording() async {
    if (!isSpeechAvailable.value) {
      errorMessage.value = 'Speech recognition not available';
      return;
    }

    // Clear text feedback if exists
    if (textFeedbackController.text.isNotEmpty) {
      textFeedbackController.clear();
      _updateFormState();
      Get.snackbar(
        'Notice',
        'Text feedback cleared. Now recording voice.',
        backgroundColor: Colors.blue,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    }

    try {
      isRecording.value = true;
      recordedText.value = '';
      lastWords.value = '';
      confidenceLevel.value = 0.0;

      await _speech.listen(
        onResult: (result) {
          lastWords.value = result.recognizedWords;
          confidenceLevel.value = result.confidence;

          if (result.finalResult) {
            if (recordedText.value.isNotEmpty) {
              recordedText.value =
                  '${recordedText.value} ${result.recognizedWords}';
            } else {
              recordedText.value = result.recognizedWords;
            }
            voiceFeedbackController.text = recordedText.value;
            _updateFormState();
          }
        },
        listenFor: const Duration(minutes: 10),
        pauseFor: const Duration(seconds: 5),
        partialResults: true,
        localeId: 'en_US',
        cancelOnError: false,
        listenMode: stt.ListenMode.dictation,
      );
    } catch (e) {
      errorMessage.value = 'Failed to start recording: $e';
      isRecording.value = false;
      throw Exception('Start recording error: $e');
    }
  }

  void stopRecording() async {
    try {
      await _speech.stop();
      isRecording.value = false;

      if (recordedText.value.isNotEmpty) {
        _updateFormState();
        Get.snackbar(
          '🎤 Recording Complete',
          'Voice feedback captured successfully',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 2),
        );
      } else {
        _updateFormState();
        Get.snackbar(
          '🎤 No Speech Detected',
          'Please speak clearly and try again.',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      errorMessage.value = 'Failed to stop recording: $e';
      isRecording.value = false;
      throw Exception('Stop recording error: $e');
    }
  }

  void toggleRecording() {
    if (isRecording.value) {
      stopRecording();
    } else {
      startRecording();
    }
  }

  void cancelRecording() async {
    try {
      await _speech.cancel();
      isRecording.value = false;
      recordedText.value = '';
      lastWords.value = '';
      voiceFeedbackController.clear();
      _updateFormState();

      Get.snackbar(
        '🎤 Recording Cancelled',
        'Voice recording has been cancelled',
        backgroundColor: Colors.grey,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      errorMessage.value = 'Failed to cancel recording: $e';
      throw Exception('Cancel recording error: $e');
    }
  }

  // Enhanced feedback submission with better error handling
  Future<void> submitTextFeedback(String feedbackText) async {
    try {
      if (isBothFieldsFilled.value) {
        throw Exception('Please clear voice feedback or use only one method');
      }

      isLoading.value = true;
      errorMessage.value = '';
      submissionSuccess.value = false;
      selectedFeedbackType.value = 'text';

      final sentiment = await _analyzeSentiment(feedbackText);
      sentimentResult.value = sentiment;

      await feedbackRepository.submitFeedback(
        feedbackText: feedbackText,
        sentiment: sentiment,
        feedbackType: 'text',
      );

      submissionSuccess.value = true;
      clearAllFields();

      Get.snackbar(
        '✅ Success',
        'Text feedback submitted successfully!',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      errorMessage.value = 'Failed to submit feedback: $e';
      submissionSuccess.value = false;
      throw Exception('Text feedback submission error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> submitVoiceFeedback(String feedbackText) async {
    try {
      if (isBothFieldsFilled.value) {
        throw Exception('Please clear text feedback or use only one method');
      }

      isLoading.value = true;
      errorMessage.value = '';
      submissionSuccess.value = false;
      selectedFeedbackType.value = 'voice';

      final sentiment = await _analyzeSentiment(feedbackText);
      sentimentResult.value = sentiment;

      await feedbackRepository.submitFeedback(
        feedbackText: feedbackText,
        sentiment: sentiment,
        feedbackType: 'voice',
      );

      submissionSuccess.value = true;
      clearAllFields();

      Get.snackbar(
        '✅ Success',
        'Voice feedback submitted successfully!',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      errorMessage.value = 'Failed to submit voice feedback: $e';
      submissionSuccess.value = false;
      throw Exception('Voice feedback submission error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void clearAllFields() {
    textFeedbackController.clear();
    voiceFeedbackController.clear();
    recordedText.value = '';
    lastWords.value = '';
    sentimentResult.value = '';
    errorMessage.value = '';
    isRecording.value = false;
    selectedFeedbackType.value = 'none';
    confidenceLevel.value = 0.0;
    isTextFeedbackFilled.value = false;
    isVoiceFeedbackFilled.value = false;
    isBothFieldsFilled.value = false;
    isReadyToSubmit.value = false;
    submissionSuccess.value = false;
  }

  void onTextFeedbackChanged(String text) {
    _updateFormState();

    if (text.isNotEmpty && voiceFeedbackController.text.isNotEmpty) {
      voiceFeedbackController.clear();
      recordedText.value = '';
      lastWords.value = '';
      _updateFormState();
      Get.snackbar(
        'Notice',
        'Voice feedback cleared. Using text feedback only.',
        backgroundColor: Colors.blue,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    }
  }

  void onVoiceFeedbackChanged(String text) {
    _updateFormState();

    if (text.isNotEmpty && textFeedbackController.text.isNotEmpty) {
      textFeedbackController.clear();
      _updateFormState();
      Get.snackbar(
        'Notice',
        'Text feedback cleared. Using voice feedback only.',
        backgroundColor: Colors.blue,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    }
  }

  Future<String> _analyzeSentiment(String review) async {
    try {
      const String apiUrl = 'http://10.0.2.2:5000/predict';

      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'reviews': review}),
      );

      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        final sentiment = "${data['predicted_sentiments'][0]}";
        return sentiment;
      } else {
        throw Exception(
          'Failed to analyze sentiment - Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Sentiment analysis error: $e');
    }
  }

  @override
  void onClose() {
    textFeedbackController.dispose();
    voiceFeedbackController.dispose();
    super.onClose();
  }
}
