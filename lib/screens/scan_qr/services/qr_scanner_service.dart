import 'dart:convert';
import '../models/scanned_student_model.dart';
import '../repository/qr_scanner_repository.dart';

class QRScannerService {
  final QRScannerRepository _repository = QRScannerRepository();

  // Time configurations for different sessions
  static const Map<String, Map<String, int>> _sessionTimes = {
    'morning': {
      'startHour': 0, // 6:00 AM
      'startMinute': 0,
      'endHour': 8, // 8:00 AM
      'endMinute': 0,
      'returnStartHour': 12, // 12:30 PM
      'returnStartMinute': 30,
      'returnEndHour': 13, // 1:30 PM
      'returnEndMinute': 30,
    },
    'evening': {
      'startHour': 14, // 2:00 PM
      'startMinute': 0,
      'endHour': 16, // 4:00 PM
      'endMinute': 0,
      'returnStartHour': 18, // 6:00 PM
      'returnStartMinute': 0,
      'returnEndHour': 01, // 8:00 PM
      'returnEndMinute': 0,
    },
  };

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
  bool _isWithinValidScanTime(String session) {
    final now = DateTime.now();
    final sessionTime = _sessionTimes[session];

    if (sessionTime == null) return false;

    final startTime = DateTime(
      now.year,
      now.month,
      now.day,
      sessionTime['startHour']!,
      sessionTime['startMinute']!,
    );

    final endTime = DateTime(
      now.year,
      now.month,
      now.day,
      sessionTime['endHour']!,
      sessionTime['endMinute']!,
    );

    final returnStartTime = DateTime(
      now.year,
      now.month,
      now.day,
      sessionTime['returnStartHour']!,
      sessionTime['returnStartMinute']!,
    );

    final returnEndTime = DateTime(
      now.year,
      now.month,
      now.day,
      sessionTime['returnEndHour']!,
      sessionTime['returnEndMinute']!,
    );

    // Check if current time is within going time or return time
    return (now.isAfter(startTime) && now.isBefore(endTime)) ||
        (now.isAfter(returnStartTime) && now.isBefore(returnEndTime));
  }

  // Check if QR is already scanned in current time frame
  Future<bool> isQRAlreadyScannedInTimeFrame(
    String systemId,
    String session,
  ) async {
    try {
      final now = DateTime.now();
      DateTime startTime;
      DateTime endTime;

      final sessionTime = _sessionTimes[session];
      if (sessionTime == null) return false;

      // Determine if we're in going time or return time
      final currentGoingStart = DateTime(
        now.year,
        now.month,
        now.day,
        sessionTime['startHour']!,
        sessionTime['startMinute']!,
      );

      final currentGoingEnd = DateTime(
        now.year,
        now.month,
        now.day,
        sessionTime['endHour']!,
        sessionTime['endMinute']!,
      );

      final currentReturnStart = DateTime(
        now.year,
        now.month,
        now.day,
        sessionTime['returnStartHour']!,
        sessionTime['returnStartMinute']!,
      );

      final currentReturnEnd = DateTime(
        now.year,
        now.month,
        now.day,
        sessionTime['returnEndHour']!,
        sessionTime['returnEndMinute']!,
      );

      if (now.isAfter(currentGoingStart) && now.isBefore(currentGoingEnd)) {
        // We're in going time
        startTime = currentGoingStart;
        endTime = currentGoingEnd;
      } else if (now.isAfter(currentReturnStart) &&
          now.isBefore(currentReturnEnd)) {
        // We're in return time
        startTime = currentReturnStart;
        endTime = currentReturnEnd;
      } else {
        // Not in any valid time frame
        return false;
      }

      final scanCount = await _repository.getScanCountInTimeFrame(
        systemId,
        session,
        startTime,
        endTime,
      );

      return scanCount > 0;
    } catch (e) {
      throw Exception('Error checking duplicate scan: $e');
    }
  }

  // Get current scan type (going or return)
  String getCurrentScanType(String session) {
    final now = DateTime.now();
    final sessionTime = _sessionTimes[session];

    if (sessionTime == null) return 'unknown';

    final currentGoingStart = DateTime(
      now.year,
      now.month,
      now.day,
      sessionTime['startHour']!,
      sessionTime['startMinute']!,
    );

    final currentGoingEnd = DateTime(
      now.year,
      now.month,
      now.day,
      sessionTime['endHour']!,
      sessionTime['endMinute']!,
    );

    if (now.isAfter(currentGoingStart) && now.isBefore(currentGoingEnd)) {
      return 'going';
    } else {
      return 'return';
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
      if (!_isWithinValidScanTime(currentSession)) {
        final sessionTime = _sessionTimes[currentSession];
        if (sessionTime != null) {
          final goingTime =
              '${sessionTime['startHour']!.toString().padLeft(2, '0')}:${sessionTime['startMinute']!.toString().padLeft(2, '0')} - ${sessionTime['endHour']!.toString().padLeft(2, '0')}:${sessionTime['endMinute']!.toString().padLeft(2, '0')}';
          final returnTime =
              '${sessionTime['returnStartHour']!.toString().padLeft(2, '0')}:${sessionTime['returnStartMinute']!.toString().padLeft(2, '0')} - ${sessionTime['returnEndHour']!.toString().padLeft(2, '0')}:${sessionTime['returnEndMinute']!.toString().padLeft(2, '0')}';

          return ValidationResult(
            isValid: false,
            message:
                'Scanning not allowed at this time. Valid times: Going $goingTime, Return $returnTime',
          );
        }
      }

      // Check for duplicate scan in current time frame
      final isDuplicate = await isQRAlreadyScannedInTimeFrame(
        student.systemId,
        currentSession,
      );

      if (isDuplicate) {
        final scanType = getCurrentScanType(currentSession);
        return ValidationResult(
          isValid: false,
          message:
              'This QR code was already scanned for ${currentSession.toUpperCase()} $scanType',
          isDuplicate: true,
        );
      }

      // Check if QR code is expired (more than 24 hours old)
      final now = DateTime.now();
      final timeDifference = now.difference(qrTimestamp).inHours;
      if (timeDifference > 24) {
        return ValidationResult(isValid: false, message: 'QR code has expired');
      }

      // All validations passed
      final scanType = getCurrentScanType(currentSession);
      return ValidationResult(
        isValid: true,
        message: 'Valid QR code for ${currentSession.toUpperCase()} $scanType',
        scanType: currentSession,
        scanSubType: scanType,
      );
    } catch (e) {
      return ValidationResult(
        isValid: false,
        message: 'Invalid QR code format',
      );
    }
  }

  // Get current session times for display
  Map<String, String> getCurrentSessionTimes() {
    final currentSession = getCurrentSession();
    final sessionTime = _sessionTimes[currentSession];

    if (sessionTime == null) {
      return {'going': 'N/A', 'return': 'N/A'};
    }

    final goingTime =
        '${sessionTime['startHour']!.toString().padLeft(2, '0')}:${sessionTime['startMinute']!.toString().padLeft(2, '0')} - ${sessionTime['endHour']!.toString().padLeft(2, '0')}:${sessionTime['endMinute']!.toString().padLeft(2, '0')}';
    final returnTime =
        '${sessionTime['returnStartHour']!.toString().padLeft(2, '0')}:${sessionTime['returnStartMinute']!.toString().padLeft(2, '0')} - ${sessionTime['returnEndHour']!.toString().padLeft(2, '0')}:${sessionTime['returnEndMinute']!.toString().padLeft(2, '0')}';

    return {'going': goingTime, 'return': returnTime};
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
