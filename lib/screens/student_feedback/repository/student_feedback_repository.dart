import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FeedbackRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Submit feedback to Firestore
  Future<void> submitFeedback({
    required String feedbackText,
    required String sentiment,
    required String feedbackType,
  }) async {
    try {
      final User? user = _auth.currentUser;
      if (user == null) throw Exception("User not logged in");

      // Get user data from users collection
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      final userData = userDoc.data();

      // Prepare feedback data
      final feedbackData = {
        'userId': user.uid,
        'userEmail': userData?['email'] ?? user.email ?? 'Unknown',
        'userName': userData?['name'] ?? 'Unknown User',
        'userType': userData?['userType'] ?? 'student',
        'route': userData?['busNumber'] ?? 'Not specified',
        'feedbackText': feedbackText,
        'sentiment': sentiment,
        'feedbackType': feedbackType,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      // Add to feedback collection
      await _firestore.collection('feedback').add(feedbackData);
    } catch (e) {
      throw Exception('Failed to submit feedback: $e');
    }
  }

  // Get user profile data
  Future<Map<String, dynamic>> getUserProfile() async {
    try {
      final User? user = _auth.currentUser;
      if (user == null) throw Exception("User not logged in");

      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      final userData = userDoc.data() ?? {};
      return userData;
    } catch (e) {
      throw Exception('Failed to get user profile: $e');
    }
  }

  // Get feedback history for current user
  Future<List<Map<String, dynamic>>> getUserFeedbackHistory() async {
    try {
      final User? user = _auth.currentUser;
      if (user == null) throw Exception("User not logged in");

      final querySnapshot =
          await _firestore
              .collection('feedback')
              .where('userId', isEqualTo: user.uid)
              .orderBy('createdAt', descending: true)
              .get();

      final feedbackList =
          querySnapshot.docs.map((doc) {
            final data = doc.data();
            return {
              'id': doc.id,
              ...data,
              'createdAt': data['createdAt']?.toDate().toString() ?? 'Unknown',
            };
          }).toList();
      return feedbackList;
    } catch (e) {
      throw Exception('Failed to get feedback history: $e');
    }
  }
}
