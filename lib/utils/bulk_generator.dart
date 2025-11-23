import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BulkFeedbackGenerator {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // All sample data in one place
  final List<Map<String, dynamic>> sampleFeedbacks = [
    {
      'text': "Driver is very professional and always on time",
      'sentiment': 'Positive',
      'route': 'NUML Bus #1',
    },
    {
      'text': "Bus is clean and driver follows safety rules",
      'sentiment': 'Positive',
      'route': 'NUML Bus #2',
    },
    {
      'text': "Driver is rude and doesn't stop properly",
      'sentiment': 'Negative',
      'route': 'NUML Bus #3',
    },
    {
      'text': "Bus is always overcrowded and uncomfortable",
      'sentiment': 'Negative',
      'route': 'NUML Bus #4',
    },
    {
      'text': "Average service, could be better",
      'sentiment': 'Neutral',
      'route': 'NUML Bus #5',
    },
    {
      'text': "Excellent driving skills and friendly behavior",
      'sentiment': 'Positive',
      'route': 'NUML Bus #6',
    },
    {
      'text': "Driver uses mobile while driving, feels unsafe",
      'sentiment': 'Negative',
      'route': 'NUML Bus #7',
    },
    {
      'text': "Comfortable seats and good air conditioning",
      'sentiment': 'Positive',
      'route': 'NUML Bus #8',
    },
    {
      'text': "Bus is often late and schedule is not maintained",
      'sentiment': 'Negative',
      'route': 'NUML Bus #9',
    },
    {
      'text': "Standard service, nothing special",
      'sentiment': 'Neutral',
      'route': 'NUML Bus #10',
    },
    {
      'text': "Very cooperative driver and helpful attitude",
      'sentiment': 'Positive',
      'route': 'NUML Bus #1',
    },
    {
      'text': "Bus breaks down frequently causing delays",
      'sentiment': 'Negative',
      'route': 'NUML Bus #2',
    },
    {
      'text': "Good maintenance and clean environment",
      'sentiment': 'Positive',
      'route': 'NUML Bus #3',
    },
    {
      'text': "Driver doesn't follow the designated route",
      'sentiment': 'Negative',
      'route': 'NUML Bus #4',
    },
    {
      'text': "Acceptable service for daily commute",
      'sentiment': 'Neutral',
      'route': 'NUML Bus #5',
    },
    {
      'text': "Perfect timing and safe driving experience",
      'sentiment': 'Positive',
      'route': 'NUML Bus #6',
    },
    {
      'text': "Seats are broken and uncomfortable",
      'sentiment': 'Negative',
      'route': 'NUML Bus #7',
    },
    {
      'text': "Driver is polite and follows all protocols",
      'sentiment': 'Positive',
      'route': 'NUML Bus #8',
    },
    {
      'text': "Air conditioning not working properly",
      'sentiment': 'Negative',
      'route': 'NUML Bus #9',
    },
    {
      'text': "Regular service without any major issues",
      'sentiment': 'Neutral',
      'route': 'NUML Bus #10',
    },
    {
      'text': "Great communication from driver about delays",
      'sentiment': 'Positive',
      'route': 'NUML Bus #1',
    },
    {
      'text': "Bus smells bad and needs cleaning",
      'sentiment': 'Negative',
      'route': 'NUML Bus #2',
    },
    {
      'text': "Smooth ride with professional driver",
      'sentiment': 'Positive',
      'route': 'NUML Bus #3',
    },
    {
      'text': "Driver is impatient and rude to students",
      'sentiment': 'Negative',
      'route': 'NUML Bus #4',
    },
    {
      'text': "Basic service that meets requirements",
      'sentiment': 'Neutral',
      'route': 'NUML Bus #5',
    },
  ];

  final List<String> userNames = [
    "Ali Ahmed",
    "Fatima Khan",
    "Usman Malik",
    "Ayesha Raza",
    "Bilal Hassan",
    "Sara Javed",
    "Omar Farooq",
    "Zainab Shah",
    "Hamza Iqbal",
    "Mariam Akhtar",
    "Ahmed Khan",
    "Sanaullah Butt",
    "Rabia Tariq",
    "Waseem Akram",
    "Hina Aslam",
  ];

  final List<String> userEmails = [
    "ali.ahmed@numl.edu.pk",
    "fatima.khan@numl.edu.pk",
    "usman.malik@numl.edu.pk",
    "ayesha.raza@numl.edu.pk",
    "bilal.hassan@numl.edu.pk",
    "sara.javed@numl.edu.pk",
    "omar.farooq@numl.edu.pk",
    "zainab.shah@numl.edu.pk",
    "hamza.iqbal@numl.edu.pk",
    "mariam.akhtar@numl.edu.pk",
    "ahmed.khan@numl.edu.pk",
    "sana.butt@numl.edu.pk",
    "rabia.tariq@numl.edu.pk",
    "waseem.akram@numl.edu.pk",
    "hina.aslam@numl.edu.pk",
  ];

  Future<void> generateBulkFeedbacks(int count) async {
    try {
      // Show loading dialog
      Get.dialog(
        const AlertDialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.purple),
              ),
              SizedBox(height: 16),
              Text(
                'Adding 25 Sample Feedbacks...',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
        barrierDismissible: false,
      );

      int successCount = 0;

      for (int i = 0; i < count; i++) {
        try {
          await _addFeedbackToFirestore(i);
          successCount++;
        } catch (e) {
          throw ('Error adding feedback #$i: $e');
        }
      }

      Get.back(); // Close loading dialog

      // Show success message
      Get.snackbar(
        '✅ Success!',
        'Added $successCount sample feedbacks to database',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 4),
        icon: const Icon(Icons.check_circle, color: Colors.white),
      );
    } catch (e) {
      Get.back();
      Get.snackbar(
        '❌ Error',
        'Failed to add sample feedbacks: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> _addFeedbackToFirestore(int index) async {
    final feedbackData = sampleFeedbacks[index % sampleFeedbacks.length];
    final userIndex = index % userNames.length;

    final data = {
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'feedbackText': feedbackData['text'],
      'feedbackType': 'text',
      'route': feedbackData['route'],
      'sentiment': feedbackData['sentiment'],
      'userEmail': userEmails[userIndex],
      'userId': 'sample_user_${DateTime.now().millisecondsSinceEpoch + index}',
      'userName': userNames[userIndex],
      'userType': 'student',
    };

    await _firestore.collection('feedback').add(data);
  }
}
