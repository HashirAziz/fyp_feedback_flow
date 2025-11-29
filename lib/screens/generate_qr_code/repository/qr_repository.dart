import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../signup/models/user_model.dart';

class QRRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<StudentModel?> getStudentData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        final data = doc.data()!;

        // Check if user is student
        if (data['userType'] != 'student') {
          return null;
        }

        return StudentModel(
          uid: uid,
          email: data['email'] ?? '',
          name: data['name'] ?? '',
          password: data['password'] ?? '',
          profilePicture: data['profilePicture'],
          systemId: data['systemId'] ?? '',
          shift: data['shift'] ?? '',
          semester: data['semester'] ?? '',
          department: data['department'] ?? '',
          busNumber: data['busNumber'] ?? '',
          phoneNumber: data['phoneNumber'] ?? '',
          feeStatus: data['feeStatus'] ?? '',
          createdAt: data['createdAt'],
          feeImage: data['feeImage'] ?? '',
        );
      }
      return null;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to fetch student data',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return null;
    }
  }

  // NEW METHOD: Get student data by system ID
  Future<StudentModel?> getStudentDataBySystemId(String systemId) async {
    try {
      final querySnapshot =
          await _firestore
              .collection('users')
              .where('systemId', isEqualTo: systemId)
              .where('userType', isEqualTo: 'student')
              .limit(1)
              .get();

      if (querySnapshot.docs.isNotEmpty) {
        final doc = querySnapshot.docs.first;
        final data = doc.data();

        return StudentModel(
          uid: doc.id,
          email: data['email'] ?? '',
          name: data['name'] ?? '',
          password: data['password'] ?? '',
          profilePicture: data['profilePicture'],
          systemId: data['systemId'] ?? '',
          shift: data['shift'] ?? '',
          semester: data['semester'] ?? '',
          department: data['department'] ?? '',
          busNumber: data['busNumber'] ?? '',
          phoneNumber: data['phoneNumber'] ?? '',
          feeStatus: data['feeStatus'] ?? '',
          createdAt: data['createdAt'],
          feeImage: data['feeImage'] ?? '',
        );
      }
      return null;
    } catch (e) {
      return throw Exception('Failed to fetch student data by system ID');
    }
  }

  Future<bool> checkFeeStatus(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        final data = doc.data()!;
        return data['feeStatus'] == 'Paid';
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
