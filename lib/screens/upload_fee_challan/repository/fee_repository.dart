import 'package:cloud_firestore/cloud_firestore.dart';
import '../../signup/models/user_model.dart';

class FeeRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get user data with fee image info
  Future<StudentModel> getUserData(String userId) async {
    try {
      final DocumentSnapshot userDoc =
          await _firestore.collection('users').doc(userId).get();

      if (userDoc.exists) {
        return StudentModel.fromFirestore(userDoc);
      } else {
        throw Exception('User document not found');
      }
    } catch (e) {
      throw Exception('Failed to load user data: $e');
    }
  }

  // Upload/Update fee challan image in user document
  Future<void> uploadFeeChallan(
    String userId,
    String imageBase64,
    String fileName,
  ) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'feeImage': imageBase64,
        'feeFileName': fileName,
        'feeStatus': 'Pending Verification',
        'feeUploadDate': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to upload fee challan: $e');
    }
  }

  // Remove existing fee challan
  Future<void> removeFeeChallan(String userId) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'feeImage': FieldValue.delete(),
        'feeFileName': FieldValue.delete(),
        'feeStatus': 'Not Uploaded',
        'feeUploadDate': FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to remove fee challan: $e');
    }
  }

  // Check if user can modify fee challan (only if status is not "verified")
  Future<bool> canModifyFeeChallan(String userId) async {
    try {
      final DocumentSnapshot userDoc =
          await _firestore.collection('users').doc(userId).get();

      if (userDoc.exists) {
        final student = StudentModel.fromFirestore(userDoc);
        return student.canModifyFee;
      }
      return true;
    } catch (e) {
      throw Exception('Failed to check fee modification permission: $e');
    }
  }

  // Update fee status (for admin use)
  Future<void> updateFeeStatus(
    String userId,
    String status,
    String? remarks,
  ) async {
    try {
      final updateData = {
        'feeStatus': status,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (remarks != null) {
        updateData['feeRemarks'] = remarks;
      }

      if (status.toLowerCase() == 'verified') {
        updateData['feeVerifiedAt'] = FieldValue.serverTimestamp();
      }

      await _firestore.collection('users').doc(userId).update(updateData);
    } catch (e) {
      throw Exception('Failed to update fee status: $e');
    }
  }

  // Stream for real-time user updates
  Stream<StudentModel> getUserStream(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .snapshots()
        .map((snapshot) => StudentModel.fromFirestore(snapshot));
  }
}
