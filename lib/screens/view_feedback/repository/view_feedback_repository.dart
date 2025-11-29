import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/feedback_model.dart';

class ViewFeedbackRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const int pageSize = 10;

  // New method for pagination
  Future<List<ViewFeedback>> getFeedbacksPaginated({
    required String userId,
    String? userType,
    required DocumentSnapshot? lastDocument,
  }) async {
    try {
      Query query =
          userType == 'admin'
              ? _firestore
                  .collection('feedback')
                  .orderBy('createdAt', descending: true)
                  .limit(pageSize)
              : _firestore
                  .collection('feedback')
                  .where('userId', isEqualTo: userId)
                  .orderBy('createdAt', descending: true)
                  .limit(pageSize);

      // If lastDocument is provided, start after it
      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      final snapshot = await query.get();

      if (snapshot.docs.isEmpty) {
        return throw ('No more feedbacks available.');
      }

      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>? ?? {};
        return ViewFeedback.fromMap(data, doc.id);
      }).toList();
    } catch (e) {
      throw ('$e');
    }
  }

  // Get last document for pagination
  Future<DocumentSnapshot?> getLastDocument({
    required String userId,
    required List<ViewFeedback> currentFeedbacks,
  }) async {
    if (currentFeedbacks.isEmpty) return null;

    try {
      final lastFeedback = currentFeedbacks.last;
      return await _firestore.collection('feedback').doc(lastFeedback.id).get();
    } catch (e) {
      return null;
    }
  }

  Future<void> deleteFeedback(String feedbackId) async {
    await _firestore.collection('feedback').doc(feedbackId).delete();
  }
}
