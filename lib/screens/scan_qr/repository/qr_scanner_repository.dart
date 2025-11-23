import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/scan_result_model.dart';
import '../models/scanned_student_model.dart';

class QRScannerRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<ScannedStudentModel?> getStudentDataBySystemId(String systemId) async {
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
        final studentData = doc.data();

        return ScannedStudentModel.fromMap(studentData, doc.id);
      } else {
        // Also check without userType filter as fallback
        final fallbackQuery =
            await _firestore
                .collection('users')
                .where('systemId', isEqualTo: systemId)
                .limit(1)
                .get();

        if (fallbackQuery.docs.isNotEmpty) {
          final doc = fallbackQuery.docs.first;
          final studentData = doc.data();
          return ScannedStudentModel.fromMap(studentData, doc.id);
        }

        return null;
      }
    } catch (e) {
      throw Exception('Error fetching student data: $e');
    }
  }

  // Get current user data (driver/conductor)
  Future<Map<String, dynamic>?> getCurrentUserData() async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser != null) {
        final userDoc =
            await _firestore.collection('users').doc(currentUser.uid).get();

        if (userDoc.exists) {
          final userData = userDoc.data()!;
          return {'uid': currentUser.uid, ...userData};
        }
      }
      return null;
    } catch (e) {
      throw Exception('Error fetching current user data: $e');
    }
  }

  Future<void> saveScanHistory(ScanResultModel result) async {
    try {
      // Get current user data (who is scanning)
      final currentUser = await getCurrentUserData();

      // Prepare scan data using Firestore format
      final scanData =
          result.toFirestoreMap()..addAll({
            // Add scanner user information
            'scannerUid': currentUser?['uid'] ?? 'unknown',
            'scannerName': currentUser?['name'] ?? 'Unknown Scanner',
            'scannerEmail': currentUser?['email'] ?? '',
            'scannerUserType': currentUser?['userType'] ?? 'conductor',
            'scannerBusNumber': currentUser?['busNumber'] ?? '',
          });
      await _firestore.collection('scanHistory').add(scanData);
    } catch (e) {
      throw Exception('Error saving scan history: $e');
    }
  }

  // Get scan count within specific time frame
  Future<int> getScanCountInTimeFrame(
    String systemId,
    String session,
    DateTime startTime,
    DateTime endTime,
  ) async {
    try {
      final querySnapshot =
          await _firestore
              .collection('scanHistory')
              .where('systemId', isEqualTo: systemId)
              .where('scanType', isEqualTo: session)
              .where(
                'scannedAt',
                isGreaterThanOrEqualTo: startTime.toIso8601String(),
              )
              .where(
                'scannedAt',
                isLessThanOrEqualTo: endTime.toIso8601String(),
              )
              .get();

      return querySnapshot.docs.length;
    } catch (e) {
      throw Exception('Error getting scan count: $e');
    }
  }

  // Get today's scan history for a student
  Future<List<Map<String, dynamic>>> getTodayScanHistory(
    String systemId,
  ) async {
    try {
      final startOfDay = DateTime(
        DateTime.now().year,
        DateTime.now().month,
        DateTime.now().day,
      );

      final querySnapshot =
          await _firestore
              .collection('scanHistory')
              .where('systemId', isEqualTo: systemId)
              .where(
                'scannedAt',
                isGreaterThanOrEqualTo: startOfDay.toIso8601String(),
              )
              .orderBy('scannedAt', descending: true)
              .get();

      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        return {...data, 'id': doc.id};
      }).toList();
    } catch (e) {
      throw Exception('Error getting today\'s scan history: $e');
    }
  }

  // Get current session scan summary
  Future<Map<String, dynamic>> getCurrentSessionScanSummary(
    String systemId,
  ) async {
    try {
      final now = DateTime.now();
      final currentSession = _getCurrentSession(now);
      final sessionTime = _getSessionTimes(currentSession);

      if (sessionTime == null) {
        return {'goingScans': 0, 'returnScans': 0, 'totalScans': 0};
      }

      // Going time scans
      final goingStart = DateTime(
        now.year,
        now.month,
        now.day,
        sessionTime['startHour']!,
        sessionTime['startMinute']!,
      );
      final goingEnd = DateTime(
        now.year,
        now.month,
        now.day,
        sessionTime['endHour']!,
        sessionTime['endMinute']!,
      );

      final goingScans = await getScanCountInTimeFrame(
        systemId,
        currentSession,
        goingStart,
        goingEnd,
      );

      // Return time scans
      final returnStart = DateTime(
        now.year,
        now.month,
        now.day,
        sessionTime['returnStartHour']!,
        sessionTime['returnStartMinute']!,
      );
      final returnEnd = DateTime(
        now.year,
        now.month,
        now.day,
        sessionTime['returnEndHour']!,
        sessionTime['returnEndMinute']!,
      );

      final returnScans = await getScanCountInTimeFrame(
        systemId,
        currentSession,
        returnStart,
        returnEnd,
      );

      return {
        'goingScans': goingScans,
        'returnScans': returnScans,
        'totalScans': goingScans + returnScans,
        'session': currentSession,
      };
    } catch (e) {
      throw Exception('Error getting scan summary: $e');
    }
  }

  String _getCurrentSession(DateTime now) {
    final hour = now.hour;
    if (hour >= 6 && hour < 12) return 'morning';
    if (hour >= 12 && hour < 18) return 'evening';
    return 'unknown';
  }

  Map<String, int>? _getSessionTimes(String session) {
    const sessionTimes = {
      'morning': {
        'startHour': 6,
        'startMinute': 0,
        'endHour': 8,
        'endMinute': 0,
        'returnStartHour': 12,
        'returnStartMinute': 30,
        'returnEndHour': 13,
        'returnEndMinute': 30,
      },
      'evening': {
        'startHour': 14,
        'startMinute': 0,
        'endHour': 16,
        'endMinute': 0,
        'returnStartHour': 18,
        'returnStartMinute': 0,
        'returnEndHour': 20,
        'returnEndMinute': 0,
      },
    };

    return sessionTimes[session];
  }
}
