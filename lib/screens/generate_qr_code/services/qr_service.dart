import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:fyp_feedback_flow/core/extension/time_of_day_extensions.dart';
import 'dart:convert';

import '../models/qr_data_model.dart';
import '../models/qr_validation_result_model.dart';
import '../../signup/models/user_model.dart';

class QRService {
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
  static const String requiredFeeStatus = 'Verified';

  Future<Map<String, BusTiming>> fetchBusTimingsFromFirebase() async {
    try {
      final doc =
          await _firestore
              .collection('busTimings')
              .doc('hl19fxVROQiu46SeIwLE')
              .get();

      print('Fetched bus timings from Firebase: ${doc.data()}');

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
      print('Error fetching bus timings from Firebase: $e');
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

  // Generate short QR data with consistent key names
  String generateShortQRData(QRDataModel qrData) {
    final shortData = {
      'id': qrData.systemId,
      'name': qrData.studentName,
      't': qrData.generatedAt.millisecondsSinceEpoch,
      's': qrData.shift,
      'f': qrData.feeStatus,
    };
    return json.encode(shortData);
  }

  // Parse short QR data and extract system ID
  String extractSystemIdFromQR(String qrDataString) {
    try {
      final Map<String, dynamic> data = json.decode(qrDataString);
      return data['id'] ?? '';
    } catch (e) {
      throw Exception('Invalid QR code format: $e');
    }
  }

  // Parse complete QR data (for validation)
  QRDataModel parseQRData(String qrDataString, StudentModel student) {
    try {
      final Map<String, dynamic> data = json.decode(qrDataString);
      return QRDataModel(
        studentName: data['name'] ?? student.name,
        systemId: data['id'] ?? student.systemId,
        shift: data['s'] ?? student.shift,
        feeStatus: data['f'] ?? student.feeStatus,
        generatedAt: DateTime.fromMillisecondsSinceEpoch(data['t']),
      );
    } catch (e) {
      throw Exception('Invalid QR code data: $e');
    }
  }

  // Alternative method to parse QR data directly from string
  QRDataModel parseQRDataDirectly(String qrDataString) {
    try {
      final Map<String, dynamic> data = json.decode(qrDataString);
      return QRDataModel(
        studentName: data['name'] ?? '',
        systemId: data['id'] ?? '',
        shift: data['s'] ?? '',
        feeStatus: data['f'] ?? '',
        generatedAt: DateTime.fromMillisecondsSinceEpoch(data['t'] ?? 0),
      );
    } catch (e) {
      throw Exception('Invalid QR code data: $e');
    }
  }

  // Check if QR code is valid based on time and shift
  Future<QRValidationResult> isQRValid(QRDataModel qrData) async {
    final now = DateTime.now();
    final generatedTime = qrData.generatedAt;

    // Check if generated within expiry time
    if (now.difference(generatedTime).inHours > qrExpiryHours) {
      return QRValidationResult(
        isValid: false,
        message: 'QR code has expired. Please generate a new one.',
      );
    }

    // Check fee status
    if (qrData.feeStatus != requiredFeeStatus) {
      return QRValidationResult(
        isValid: false,
        message: 'Fee status is not $requiredFeeStatus. QR code is invalid.',
      );
    }

    return await _isWithinValidTime(now, qrData.shift);
  }

  Future<QRValidationResult> _isWithinValidTime(
    DateTime currentTime,
    String shift,
  ) async {
    final busTimings = await fetchBusTimingsFromFirebase();
    final shiftKey = shift.toLowerCase();
    final timing = busTimings[shiftKey];

    if (timing == null) {
      return QRValidationResult(
        isValid: false,
        message: 'Invalid shift information',
      );
    }

    final totalMinutes = currentTime.hour * 60 + currentTime.minute;

    // Check going time
    if (totalMinutes >= timing.goingStart.totalMinutes &&
        totalMinutes <= timing.goingEnd.totalMinutes) {
      return QRValidationResult(
        isValid: true,
        message:
            'Valid for ${timing.displayName} going time (${timing.goingTimeRange})',
      );
    }

    // Check return time
    if (totalMinutes >= timing.returnStart.totalMinutes &&
        totalMinutes <= timing.returnEnd.totalMinutes) {
      return QRValidationResult(
        isValid: true,
        message:
            'Valid for ${timing.displayName} return time (${timing.returnTimeRange})',
      );
    }

    return QRValidationResult(
      isValid: false,
      message:
          'QR code is only valid during ${timing.displayName.toLowerCase()} bus timings:\n'
          '• Going: ${timing.goingTimeRange}\n'
          '• Return: ${timing.returnTimeRange}',
    );
  }

  // Get next valid time for display
  Future<String> getNextValidTime(String shift) async {
    final busTimings = await fetchBusTimingsFromFirebase();
    final shiftKey = shift.toLowerCase();
    final timing = busTimings[shiftKey];

    if (timing == null) return 'Not available';

    final now = DateTime.now();
    final totalMinutes = now.hour * 60 + now.minute;

    if (shiftKey == 'morning') {
      if (totalMinutes < timing.goingStart.totalMinutes) {
        return '${timing.goingStart.formattedTime} (${timing.displayName} Going)';
      } else if (totalMinutes < timing.returnStart.totalMinutes) {
        return '${timing.returnStart.formattedTime} (${timing.displayName} Return)';
      } else if (totalMinutes < 24 * 60) {
        return 'Tomorrow ${timing.goingStart.formattedTime} (${timing.displayName} Going)';
      }
    } else if (shiftKey == 'evening') {
      if (totalMinutes < timing.goingStart.totalMinutes) {
        return '${timing.goingStart.formattedTime} (${timing.displayName} Going)';
      } else if (totalMinutes < timing.returnStart.totalMinutes) {
        return '${timing.returnStart.formattedTime} (${timing.displayName} Return)';
      } else if (totalMinutes < 24 * 60) {
        return 'Tomorrow ${timing.goingStart.formattedTime} (${timing.displayName} Going)';
      }
    }

    return 'Not available';
  }

  // Get current time slot status
  Future<String> getCurrentTimeSlot(String shift) async {
    final busTimings = await fetchBusTimingsFromFirebase();
    final shiftKey = shift.toLowerCase();
    final timing = busTimings[shiftKey];

    if (timing == null) return 'Invalid shift';

    final now = DateTime.now();
    final totalMinutes = now.hour * 60 + now.minute;

    if (totalMinutes >= timing.goingStart.totalMinutes &&
        totalMinutes <= timing.goingEnd.totalMinutes) {
      return '${timing.displayName} Going (${timing.goingTimeRange})';
    } else if (totalMinutes >= timing.returnStart.totalMinutes &&
        totalMinutes <= timing.returnEnd.totalMinutes) {
      return '${timing.displayName} Return (${timing.returnTimeRange})';
    }

    return 'No active time slot';
  }

  // Check if current time is within any valid bus timing
  Future<bool> isCurrentlyValidTime(String shift) async {
    final result = await _isWithinValidTime(DateTime.now(), shift);
    return result.isValid;
  }

  // Get bus timing for a shift
  Future<BusTiming?> getBusTiming(String shift) async {
    final busTimings = await fetchBusTimingsFromFirebase();
    return busTimings[shift.toLowerCase()];
  }
}
