import 'package:flutter/material.dart';
import 'scanned_student_model.dart';

class ScanResultModel {
  final ScannedStudentModel student;
  final bool isValid;
  final String message;
  final DateTime scannedAt;
  final String qrData;
  final String scanType;
  final String scanSubType;
  final bool isDuplicate;

  ScanResultModel({
    required this.student,
    required this.isValid,
    required this.message,
    required this.scannedAt,
    required this.qrData,
    required this.scanType,
    required this.scanSubType,
    required this.isDuplicate,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toFirestoreMap() {
    return {
      'studentUid': student.uid,
      'systemId': student.systemId,
      'studentName': student.name,
      'isValid': isValid,
      'message': message,
      'scannedAt': scannedAt.toIso8601String(),
      'scanType': scanType,
      'scanSubType': scanSubType,
      'isDuplicate': isDuplicate,
      'qrData': qrData,
    };
  }

  // Convert to Map for internal use
  Map<String, dynamic> toMap() {
    return {
      'student': student.toMap(),
      'isValid': isValid,
      'message': message,
      'scannedAt': scannedAt.toIso8601String(),
      'qrData': qrData,
      'scanType': scanType,
      'scanSubType': scanSubType,
      'isDuplicate': isDuplicate,
    };
  }

  // Create from Map (for Firestore)
  factory ScanResultModel.fromFirestoreMap(
    Map<String, dynamic> map,
    ScannedStudentModel student,
  ) {
    return ScanResultModel(
      student: student,
      isValid: map['isValid'] ?? false,
      message: map['message'] ?? '',
      scannedAt: DateTime.parse(map['scannedAt']),
      scanType: map['scanType'] ?? '',
      scanSubType: map['scanSubType'] ?? '',
      qrData: map['qrData'] ?? '',
      isDuplicate: map['isDuplicate'] ?? false,
    );
  }

  // Helper method to check if scan was successful
  bool get isSuccess => isValid && !isDuplicate;

  // Get status color for UI
  Color get statusColor {
    if (!isValid) return Colors.red;
    if (isDuplicate) return Colors.orange;
    return Colors.green;
  }

  // Get status icon for UI
  IconData get statusIcon {
    if (!isValid) return Icons.error;
    if (isDuplicate) return Icons.warning;
    return Icons.check_circle;
  }

  // Get formatted scan time
  String get formattedTime {
    return '${scannedAt.hour.toString().padLeft(2, '0')}:${scannedAt.minute.toString().padLeft(2, '0')}';
  }

  // Get formatted scan date
  String get formattedDate {
    return '${scannedAt.day}/${scannedAt.month}/${scannedAt.year}';
  }

  // Get detailed status message
  String get detailedStatus {
    if (isValid && !isDuplicate) {
      return 'VALID - $message';
    } else if (isDuplicate) {
      return 'DUPLICATE - $message';
    } else {
      return 'INVALID - $message';
    }
  }

  // Get short status for display
  String get shortStatus {
    if (isValid && !isDuplicate) return 'Valid';
    if (isDuplicate) return 'Duplicate';
    return 'Invalid';
  }

  @override
  String toString() {
    return 'ScanResultModel{student: ${student.name}, isValid: $isValid, isDuplicate: $isDuplicate, message: $message, scannedAt: $scannedAt}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScanResultModel &&
          runtimeType == other.runtimeType &&
          student.systemId == other.student.systemId &&
          scannedAt == other.scannedAt;

  @override
  int get hashCode => student.systemId.hashCode ^ scannedAt.hashCode;
}
