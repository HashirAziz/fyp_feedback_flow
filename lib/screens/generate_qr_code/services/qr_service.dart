import 'dart:convert';
import '../../../core/app_constants.dart';
import '../../signup/models/user_model.dart';
import '../models/qr_data_model.dart';

class QRService {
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
  QRValidationResult isQRValid(QRDataModel qrData) {
    final now = DateTime.now();
    final generatedTime = qrData.generatedAt;

    // Check if generated within expiry time
    if (now.difference(generatedTime).inHours > AppConstants.qrExpiryHours) {
      return QRValidationResult(
        isValid: false,
        message: 'QR code has expired. Please generate a new one.',
      );
    }

    // Check fee status
    if (qrData.feeStatus != AppConstants.requiredFeeStatus) {
      return QRValidationResult(
        isValid: false,
        message:
            'Fee status is not ${AppConstants.requiredFeeStatus}. QR code is invalid.',
      );
    }

    return _isWithinValidTime(now, qrData.shift);
  }

  QRValidationResult _isWithinValidTime(DateTime currentTime, String shift) {
    final shiftKey = shift.toLowerCase();
    final timing = AppConstants.busTimings[shiftKey];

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

    // Not in valid time
    return QRValidationResult(
      isValid: false,
      message:
          'QR code is only valid during ${timing.displayName.toLowerCase()} bus timings:\n'
          '• Going: ${timing.goingTimeRange}\n'
          '• Return: ${timing.returnTimeRange}',
    );
  }

  // Get next valid time for display
  String getNextValidTime(String shift) {
    final shiftKey = shift.toLowerCase();
    final timing = AppConstants.busTimings[shiftKey];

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
  String getCurrentTimeSlot(String shift) {
    final shiftKey = shift.toLowerCase();
    final timing = AppConstants.busTimings[shiftKey];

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
  bool isCurrentlyValidTime(String shift) {
    final result = _isWithinValidTime(DateTime.now(), shift);
    return result.isValid;
  }

  // Get bus timing for a shift
  BusTiming? getBusTiming(String shift) {
    return AppConstants.busTimings[shift.toLowerCase()];
  }
}

class QRValidationResult {
  final bool isValid;
  final String message;

  QRValidationResult({required this.isValid, required this.message});
}
