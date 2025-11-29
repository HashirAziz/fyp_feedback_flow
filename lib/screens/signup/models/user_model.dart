import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fyp_feedback_flow/core/app_constants.dart';

abstract class UserModel {
  String uid;
  final String email;
  final String name;
  final String password;
  final String? profilePicture;
  final String userType;
  final String createdAt;

  UserModel({
    required this.uid,
    required this.email,
    required this.name,
    required this.password,
    this.profilePicture,
    required this.userType,
    required this.createdAt,
  });

  Map<String, dynamic> toMap();
}

class StudentModel extends UserModel {
  final String systemId;
  final String shift;
  final String semester;
  final String department;
  final String busNumber;
  final String phoneNumber;
  final String feeStatus;
  final String? feeImage;
  final String? feeFileName;
  final DateTime? feeUploadDate;
  final DateTime? createdAtDateTime;

  StudentModel({
    required super.uid,
    required super.email,
    required super.name,
    required super.password,
    super.profilePicture,
    required this.systemId,
    required this.shift,
    required this.semester,
    required this.department,
    required this.busNumber,
    required this.phoneNumber,
    required this.feeStatus,
    required super.createdAt,
    this.feeImage,
    this.feeFileName,
    this.feeUploadDate,
  }) : createdAtDateTime = DateTime.tryParse(createdAt),
       super(userType: 'student');

  // Copy with method for updating fee-related fields
  StudentModel copyWith({
    String? feeImage,
    String? feeStatus,
    String? feeFileName,
    DateTime? feeUploadDate,
    String? profilePicture,
    String? busNumber,
    String? phoneNumber,
  }) {
    return StudentModel(
      uid: uid,
      email: email,
      name: name,
      password: password,
      profilePicture: profilePicture ?? this.profilePicture,
      systemId: systemId,
      shift: shift,
      semester: semester,
      department: department,
      busNumber: busNumber ?? this.busNumber,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      feeStatus: feeStatus ?? this.feeStatus,
      createdAt: createdAt,
      feeImage: feeImage ?? this.feeImage,
      feeFileName: feeFileName ?? this.feeFileName,
      feeUploadDate: feeUploadDate ?? this.feeUploadDate,
    );
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'password': password,
      'profilePicture': profilePicture,
      'userType': userType,
      'systemId': systemId,
      'shift': shift,
      'semester': semester,
      'department': department,
      'busNumber': busNumber,
      'phoneNumber': phoneNumber,
      'feeStatus': feeStatus,
      'createdAt': createdAt,
      'updatedAt': FieldValue.serverTimestamp(),
      'feeImage': feeImage,
      'feeFileName': feeFileName,
      'feeUploadDate':
          feeUploadDate != null ? Timestamp.fromDate(feeUploadDate!) : null,
    };
  }

  factory StudentModel.fromMap(Map<String, dynamic> map) {
    // Handle null map case
    if (map.isEmpty) {
      return StudentModel.empty();
    }

    // Parse feeUploadDate safely
    DateTime? parseFeeUploadDate(dynamic dateData) {
      if (dateData == null) return null;
      try {
        if (dateData is Timestamp) {
          return dateData.toDate();
        } else if (dateData is String) {
          return DateTime.parse(dateData);
        } else if (dateData is Map) {
          // Handle Firestore timestamp format
          final seconds = dateData['_seconds'] as int?;
          final nanoseconds = dateData['_nanoseconds'] as int?;
          if (seconds != null) {
            return DateTime.fromMillisecondsSinceEpoch(
              seconds * 1000 + (nanoseconds ?? 0) ~/ 1000000,
            );
          }
        }
        return null;
      } catch (e) {
        print('Error parsing feeUploadDate: $e');
        return null;
      }
    }

    return StudentModel(
      uid: map['uid']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      password: map['password']?.toString() ?? '',
      profilePicture: map['profilePicture']?.toString(),
      systemId: map['systemId']?.toString() ?? '',
      shift: map['shift']?.toString() ?? 'Morning',
      semester: map['semester']?.toString() ?? '',
      department: map['department']?.toString() ?? '',
      busNumber: map['busNumber']?.toString() ?? '',
      phoneNumber: map['phoneNumber']?.toString() ?? '',
      feeStatus: map['feeStatus']?.toString() ?? 'Not Uploaded',
      createdAt:
          map['createdAt']?.toString() ?? DateTime.now().toIso8601String(),
      feeImage: map['feeImage']?.toString(),
      feeFileName: map['feeFileName']?.toString(),
      feeUploadDate: parseFeeUploadDate(map['feeUploadDate']),
    );
  }

  // Factory method from Firestore DocumentSnapshot - FIXED
  factory StudentModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data();

    // Handle case where document doesn't exist or has no data
    if (data == null) {
      return StudentModel.empty()..uid = doc.id;
    }

    // Ensure data is Map<String, dynamic>
    final Map<String, dynamic> map;
    if (data is Map<String, dynamic>) {
      map = data;
    } else {
      // If it's not the expected type, create empty map
      map = {};
    }

    return StudentModel.fromMap({
      ...map,
      'uid': doc.id, // Use document ID as uid
    });
  }

  // Alternative factory method with better error handling
  factory StudentModel.fromDocument(DocumentSnapshot doc) {
    try {
      final data = doc.data();
      if (data == null) {
        print('Document ${doc.id} has no data');
        return StudentModel.empty()..uid = doc.id;
      }

      if (data is! Map<String, dynamic>) {
        print('Document ${doc.id} has invalid data type: ${data.runtimeType}');
        return StudentModel.empty()..uid = doc.id;
      }

      return StudentModel.fromMap({...data, 'uid': doc.id});
    } catch (e) {
      print('Error creating StudentModel from document ${doc.id}: $e');
      return StudentModel.empty()..uid = doc.id;
    }
  }

  // Helper methods for fee management
  bool get hasFeeImage => feeImage != null && feeImage!.isNotEmpty;
  bool get isFeeVerified => feeStatus.toLowerCase() == 'verified';
  bool get isFeePending => feeStatus.toLowerCase() == 'pending verification';
  bool get isFeeRejected => feeStatus.toLowerCase() == 'rejected';
  bool get isFeeNotUploaded => feeStatus.toLowerCase() == 'not uploaded';
  bool get canModifyFee => !isFeeVerified;

  bool get isFeePaid => feeStatus.toLowerCase() == 'paid';
  String get displayInfo => '$name ($systemId) - $department - $shift';

  // Get formatted upload date
  String get formattedUploadDate {
    if (feeUploadDate == null) return 'Not uploaded';
    return '${feeUploadDate!.day}/${feeUploadDate!.month}/${feeUploadDate!.year}';
  }

  // Get status color for UI
  String get feeStatusDisplay {
    switch (feeStatus.toLowerCase()) {
      case 'verified':
        return 'Verified';
      case 'pending verification':
        return 'Pending Verification';
      case 'rejected':
        return 'Rejected';
      case 'paid':
        return 'Paid';
      default:
        return 'Not Uploaded';
    }
  }

  // Convert to JSON for API calls
  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'systemId': systemId,
      'shift': shift,
      'semester': semester,
      'department': department,
      'busNumber': busNumber,
      'phoneNumber': phoneNumber,
      'feeStatus': feeStatus,
      'feeImage': feeImage,
      'feeFileName': feeFileName,
      'feeUploadDate': feeUploadDate?.toIso8601String(),
      'createdAt': createdAt,
      'hasFeeImage': hasFeeImage,
      'canModifyFee': canModifyFee,
    };
  }

  // Create empty student for initialization
  static StudentModel empty() {
    return StudentModel(
      uid: '',
      email: '',
      name: '',
      password: '',
      systemId: '',
      shift: 'Morning',
      semester: '',
      department: '',
      busNumber: '',
      phoneNumber: '',
      feeStatus: 'Not Uploaded',
      createdAt: DateTime.now().toIso8601String(),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StudentModel &&
        other.uid == uid &&
        other.feeImage == feeImage &&
        other.feeStatus == feeStatus &&
        other.feeFileName == feeFileName &&
        other.feeUploadDate == feeUploadDate;
  }

  @override
  int get hashCode {
    return uid.hashCode ^
        feeImage.hashCode ^
        feeStatus.hashCode ^
        feeFileName.hashCode ^
        feeUploadDate.hashCode;
  }

  @override
  String toString() {
    return 'StudentModel(uid: $uid, name: $name, systemId: $systemId, feeStatus: $feeStatus, hasFeeImage: $hasFeeImage)';
  }
}

class FacultyStaffModel extends UserModel {
  final String phoneNumber;
  final String department;
  final String busNumber;

  FacultyStaffModel({
    required super.uid,
    required super.email,
    required super.name,
    required super.password,
    super.profilePicture,
    required this.phoneNumber,
    required this.department,
    required this.busNumber,
    required super.createdAt,
  }) : super(userType: AppConstants.facultyStaff);

  @override
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'password': password,
      'profilePicture': profilePicture,
      'userType': userType,
      'phoneNumber': phoneNumber,
      'department': department,
      'busNumber': busNumber,
      'createdAt': createdAt,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory FacultyStaffModel.fromMap(Map<String, dynamic> map) {
    return FacultyStaffModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      password: map['password'] ?? '',
      profilePicture: map['profilePicture'],
      phoneNumber: map['phoneNumber'] ?? '',
      department: map['department'] ?? '',
      busNumber: map['busNumber'] ?? '',
      createdAt: map['createdAt'] ?? DateTime.now().toIso8601String(),
    );
  }

  String get displayInfo => '$name - $department';
}

class AdminModel extends UserModel {
  AdminModel({
    required super.uid,
    required super.email,
    required super.name,
    required super.password,
    super.profilePicture,
    required super.createdAt,
  }) : super(userType: AppConstants.transportHead);

  @override
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'password': password,
      'profilePicture': profilePicture,
      'userType': userType,
      'createdAt': createdAt,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory AdminModel.fromMap(Map<String, dynamic> map) {
    return AdminModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      password: map['password'] ?? '',
      profilePicture: map['profilePicture'],
      createdAt: map['createdAt'] ?? DateTime.now().toIso8601String(),
    );
  }

  String get displayInfo => '$name (Admin)';
}

class DriverConductorModel extends UserModel {
  final String phoneNumber;
  final String busNumber;

  DriverConductorModel({
    required super.uid,
    required super.email,
    required super.name,
    required super.password,
    super.profilePicture,
    required this.phoneNumber,
    required this.busNumber,
    required super.createdAt,
  }) : super(userType: AppConstants.driverConductor);

  @override
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'password': password,
      'profilePicture': profilePicture,
      'userType': userType,
      'phoneNumber': phoneNumber,
      'busNumber': busNumber,
      'createdAt': createdAt,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory DriverConductorModel.fromMap(Map<String, dynamic> map) {
    return DriverConductorModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      password: map['password'] ?? '',
      profilePicture: map['profilePicture'],
      phoneNumber: map['phoneNumber'] ?? '',
      busNumber: map['busNumber'] ?? '',
      createdAt: map['createdAt'] ?? DateTime.now().toIso8601String(),
    );
  }

  String get displayInfo => '$name - $busNumber';
}
