import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'controller/student_feedback_controller.dart';
import 'widget/chatbot_section.dart';
import 'widget/header_section.dart';
import 'widget/text_feedback_section.dart';
import 'widget/voice_feedback_section.dart';

class FeedbackScreen extends StatelessWidget {
  FeedbackScreen({super.key});

  final StudentFeedbackController feedbackController =
      Get.find<StudentFeedbackController>();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.blue,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Get.back(),
          ),
          title: const Text(
            'Submit Feedback',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Section
              buildHeaderSection(),
              const SizedBox(height: 30),

              // Text Feedback Section
              buildTextFeedbackSection(),
              const SizedBox(height: 25),

              // Voice Feedback Section
              buildVoiceFeedbackSection(),
              const SizedBox(height: 30),

              // Chatbot Section
              buildChatbotSection(),
            ],
          ),
        ),
      ),
    );
  }
}
