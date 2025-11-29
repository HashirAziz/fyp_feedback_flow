import 'package:flutter/material.dart';
import 'package:fyp_feedback_flow/core/extension/time_of_day_extensions.dart';

class BusTiming {
  final String displayName;
  final TimeOfDay goingStart;
  final TimeOfDay goingEnd;
  final TimeOfDay returnStart;
  final TimeOfDay returnEnd;

  BusTiming({
    required this.displayName,
    required this.goingStart,
    required this.goingEnd,
    required this.returnStart,
    required this.returnEnd,
  });

  String get goingTimeRange =>
      '${goingStart.formattedTime} - ${goingEnd.formattedTime}';
  String get returnTimeRange =>
      '${returnStart.formattedTime} - ${returnEnd.formattedTime}';

  @override
  String toString() {
    return 'BusTiming{displayName: $displayName, going: $goingTimeRange, return: $returnTimeRange}';
  }
}

class QRValidationResult {
  final bool isValid;
  final String message;

  QRValidationResult({required this.isValid, required this.message});

  // Convert to Map for Firebase
  Map<String, dynamic> toMap() {
    return {'isValid': isValid, 'message': message};
  }

  // Create from Map
  factory QRValidationResult.fromMap(Map<String, dynamic> map) {
    return QRValidationResult(
      isValid: map['isValid'] ?? false,
      message: map['message'] ?? '',
    );
  }
}
