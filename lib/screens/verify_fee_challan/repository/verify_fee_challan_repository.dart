import 'package:cloud_firestore/cloud_firestore.dart';

import '../../signup/models/user_model.dart';

class VerifyFeeChallanRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionName = 'users';

  Future<List<StudentModel>> getStudentsByFeeStatus(String feeStatus) async {
    try {
      final querySnapshot =
          await _firestore
              .collection(_collectionName)
              .where('feeStatus', isEqualTo: feeStatus)
              .get();

      return querySnapshot.docs
          .map((doc) => StudentModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch students: $e');
    }
  }

  Future<List<StudentModel>> getAllStudents() async {
    try {
      final querySnapshot = await _firestore.collection(_collectionName).get();

      return querySnapshot.docs
          .map((doc) => StudentModel.fromMap(doc.data()))
          .where((student) => student.userType == 'student')
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch students: $e');
    }
  }

  Future<void> updateStudentStatus(String studentId, String newStatus) async {
    try {
      await _firestore.collection(_collectionName).doc(studentId).update({
        'feeStatus': newStatus,
        'lastUpdated': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to update student status: $e');
    }
  }

  Stream<List<StudentModel>> getStudentsStream() {
    return _firestore
        .collection(_collectionName)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map((doc) => StudentModel.fromMap(doc.data()))
                  .toList(),
        );
  }
}
