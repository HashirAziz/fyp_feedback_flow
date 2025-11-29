import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:fyp_feedback_flow/core/extension/time_of_day_extensions.dart';
import '../../generate_qr_code/models/qr_validation_result_model.dart';
import '../models/scanned_student_model.dart';

class QRScannerService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Default bus timings if Firebase fails
  static final Map<String, BusTiming> _defaultBusTimings = {
    'morning': BusTiming(
      displayName: 'Morning',
      goingStart: TimeOfDay(hour: 6, minute: 0),
      goingEnd: TimeOfDay(hour: 8, minute: 0),
      returnStart: TimeOfDay(hour: 12, minute: 30),
      returnEnd: TimeOfDay(hour: 13, minute: 30),
    ),
    'evening': BusTiming(
      displayName: 'Evening',
      goingStart: TimeOfDay(hour: 14, minute: 0),
      goingEnd: TimeOfDay(hour: 15, minute: 0),
      returnStart: TimeOfDay(hour: 18, minute: 30),
      returnEnd: TimeOfDay(hour: 19, minute: 30),
    ),
  };

  // QR code expiry hours
  static const int qrExpiryHours = 2;

  // Firebase سے bus timings fetch کریں
  Future<Map<String, BusTiming>> fetchBusTimingsFromFirebase() async {
    try {
      final doc =
          await _firestore
              .collection('busTimings')
              .doc('hl19fxVROQiu46SeIwLE')
              .get();

      print('Scanner - Fetched bus timings from Firebase: ${doc.data()}');

      if (doc.exists) {
        final data = doc.data()!;
        return {
          'morning': BusTiming(
            displayName: 'Morning',
            goingStart: _parseTimeString(data['morningStart']),
            goingEnd: _parseTimeString(data['morningEnd']),
            returnStart: _parseTimeString(data['morningReturnStart']),
            returnEnd: _parseTimeString(data['morningReturnEnd']),
          ),
          'evening': BusTiming(
            displayName: 'Evening',
            goingStart: _parseTimeString(data['eveningStart']),
            goingEnd: _parseTimeString(data['eveningEnd']),
            returnStart: _parseTimeString(data['eveningReturnStart']),
            returnEnd: _parseTimeString(data['eveningReturnEnd']),
          ),
        };
      }

      // Fallback to default timings if Firebase data not found
      return _defaultBusTimings;
    } catch (e) {
      print('Scanner - Error fetching bus timings from Firebase: $e');
      return _defaultBusTimings;
    }
  }

  // String سے TimeOfDay میں convert کریں
  TimeOfDay _parseTimeString(String timeString) {
    try {
      final parts = timeString.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      return TimeOfDay(hour: hour, minute: minute);
    } catch (e) {
      throw Exception('Invalid time format: $timeString');
    }
  }

  // Extract system ID from QR code
  String extractSystemIdFromQR(String qrData) {
    try {
      final jsonData = jsonDecode(qrData);
      return jsonData['id']?.toString() ?? '';
    } catch (e) {
      throw Exception('Invalid QR code format: $e');
    }
  }

  // Determine current session based on time
  String getCurrentSession() {
    final now = DateTime.now();
    final hour = now.hour;

    if (hour >= 0 && hour < 12) {
      return 'morning';
    } else {
      return 'evening';
    }
  }

  // Check if current time is within valid scan time for a session
  Future<bool> _isWithinValidScanTime(String session) async {
    final busTimings = await fetchBusTimingsFromFirebase();
    final timing = busTimings[session.toLowerCase()];

    if (timing == null) return false;

    final now = DateTime.now();
    final totalMinutes = now.hour * 60 + now.minute;

    // Check going time
    final inGoingTime =
        totalMinutes >= timing.goingStart.totalMinutes &&
        totalMinutes <= timing.goingEnd.totalMinutes;

    // Check return time
    final inReturnTime =
        totalMinutes >= timing.returnStart.totalMinutes &&
        totalMinutes <= timing.returnEnd.totalMinutes;

    return inGoingTime || inReturnTime;
  }

  // Check if QR is already scanned in current time frame
  Future<bool> isQRAlreadyScannedInTimeFrame(
    String systemId,
    String session,
  ) async {
    try {
      final now = DateTime.now();
      final busTimings = await fetchBusTimingsFromFirebase();
      final timing = busTimings[session.toLowerCase()];

      if (timing == null) return false;

      final totalMinutes = now.hour * 60 + now.minute;

      // Determine if we're in going time or return time
      if (totalMinutes >= timing.goingStart.totalMinutes &&
          totalMinutes <= timing.goingEnd.totalMinutes) {
        // We're in going time
      } else if (totalMinutes >= timing.returnStart.totalMinutes &&
          totalMinutes <= timing.returnEnd.totalMinutes) {
        // We're in return time
      } else {
        // Not in any valid time frame
        return false;
      }

      // This would need to be implemented in repository
      // For now, return false
      return false;
    } catch (e) {
      throw Exception('Error checking duplicate scan: $e');
    }
  }

  // Get current scan type (going or return)
  Future<String> getCurrentScanType(String session) async {
    final busTimings = await fetchBusTimingsFromFirebase();
    final timing = busTimings[session.toLowerCase()];

    if (timing == null) return 'unknown';

    final now = DateTime.now();
    final totalMinutes = now.hour * 60 + now.minute;

    if (totalMinutes >= timing.goingStart.totalMinutes &&
        totalMinutes <= timing.goingEnd.totalMinutes) {
      return 'going';
    } else if (totalMinutes >= timing.returnStart.totalMinutes &&
        totalMinutes <= timing.returnEnd.totalMinutes) {
      return 'return';
    } else {
      return 'unknown';
    }
  }

  // Validate QR code with time-based restrictions
  Future<ValidationResult> validateQRCode(
    ScannedStudentModel student,
    String scannedData,
  ) async {
    try {
      // Extract data from QR
      final jsonData = jsonDecode(scannedData);
      final qrSystemId = jsonData['id']?.toString() ?? '';
      final qrName = jsonData['name']?.toString() ?? '';
      final qrTimestamp =
          jsonData['t'] != null
              ? DateTime.fromMillisecondsSinceEpoch(jsonData['t'])
              : DateTime.now();
      final qrSession = jsonData['s']?.toString().toLowerCase() ?? '';
      final qrFeeStatus = jsonData['f']?.toString() ?? '';

      // Basic validation
      if (qrSystemId != student.systemId) {
        return ValidationResult(
          isValid: false,
          message: 'QR code does not match student record',
        );
      }

      if (qrName != student.name) {
        return ValidationResult(
          isValid: false,
          message: 'Name mismatch in QR code',
        );
      }

      // Check fee status
      if (qrFeeStatus != 'Paid' && student.feeStatus != 'Paid') {
        return ValidationResult(
          isValid: false,
          message: 'Fee status is not Paid. QR code is invalid.',
        );
      }

      // Get current session
      final currentSession = getCurrentSession();

      // Check if QR is for correct session
      if (qrSession != currentSession) {
        return ValidationResult(
          isValid: false,
          message:
              'This QR is for $qrSession session. Current session: ${currentSession.toUpperCase()}',
        );
      }

      // Check if current time is within valid scan time
      final isValidTime = await _isWithinValidScanTime(currentSession);
      if (!isValidTime) {
        final busTimings = await fetchBusTimingsFromFirebase();
        final timing = busTimings[currentSession];

        if (timing != null) {
          return ValidationResult(
            isValid: false,
            message:
                'Scanning not allowed at this time. Valid times:\n'
                '• Going: ${timing.goingTimeRange}\n'
                '• Return: ${timing.returnTimeRange}',
          );
        }
      }

      // Check for duplicate scan in current time frame
      final isDuplicate = await isQRAlreadyScannedInTimeFrame(
        student.systemId,
        currentSession,
      );

      if (isDuplicate) {
        final scanType = await getCurrentScanType(currentSession);
        return ValidationResult(
          isValid: false,
          message:
              'This QR code was already scanned for ${currentSession.toUpperCase()} $scanType',
          isDuplicate: true,
        );
      }

      // Check if QR code is expired (more than 2 hours old)
      final now = DateTime.now();
      final timeDifference = now.difference(qrTimestamp).inHours;
      if (timeDifference > qrExpiryHours) {
        return ValidationResult(
          isValid: false,
          message: 'QR code has expired. Please generate a new one.',
        );
      }

      // All validations passed
      final scanType = await getCurrentScanType(currentSession);
      return ValidationResult(
        isValid: true,
        message: 'Valid QR code for ${currentSession.toUpperCase()} $scanType',
        scanType: currentSession,
        scanSubType: scanType,
      );
    } catch (e) {
      return ValidationResult(
        isValid: false,
        message: 'Invalid QR code format: $e',
      );
    }
  }

  // Get current session times for display
  Future<Map<String, String>> getCurrentSessionTimes() async {
    final currentSession = getCurrentSession();
    final busTimings = await fetchBusTimingsFromFirebase();
    final timing = busTimings[currentSession];

    if (timing == null) {
      return {'going': 'N/A', 'return': 'N/A'};
    }

    return {'going': timing.goingTimeRange, 'return': timing.returnTimeRange};
  }

  // Get bus timing for a session
  Future<BusTiming?> getBusTiming(String session) async {
    final busTimings = await fetchBusTimingsFromFirebase();
    return busTimings[session.toLowerCase()];
  }
}

class ValidationResult {
  final bool isValid;
  final String message;
  final String? scanType;
  final String? scanSubType; // 'going' or 'return'
  final bool isDuplicate;

  ValidationResult({
    required this.isValid,
    required this.message,
    this.scanType,
    this.scanSubType,
    this.isDuplicate = false,
  });
}
