import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fyp_feedback_flow/core/app_constants.dart';

abstract class UserModel {
  final String uid;
  final String email;
  final String name;
  final String password;
  final String? profilePicture;
  final String userType;
  final DateTime createdAt;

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
  }) : super(userType: 'student');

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
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory StudentModel.fromMap(Map<String, dynamic> map) {
    return StudentModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      password: map['password'] ?? '',
      profilePicture: map['profilePicture'],
      systemId: map['systemId'] ?? '',
      shift: map['shift'] ?? 'Morning',
      semester: map['semester'] ?? '',
      department: map['department'] ?? '',
      busNumber: map['busNumber'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      feeStatus: map['feeStatus'] ?? 'Paid',
      createdAt:
          map['createdAt'] != null
              ? DateTime.parse(map['createdAt'])
              : DateTime.now(),
    );
  }

  // Helper methods
  bool get isFeePaid => feeStatus.toLowerCase() == 'paid';
  String get displayInfo => '$name ($systemId) - $department - $shift';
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
      'createdAt': createdAt.toIso8601String(),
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
      createdAt:
          map['createdAt'] != null
              ? DateTime.parse(map['createdAt'])
              : DateTime.now(),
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
      'createdAt': createdAt.toIso8601String(),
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
      createdAt:
          map['createdAt'] != null
              ? DateTime.parse(map['createdAt'])
              : DateTime.now(),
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
      'createdAt': createdAt.toIso8601String(),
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
      createdAt:
          map['createdAt'] != null
              ? DateTime.parse(map['createdAt'])
              : DateTime.now(),
    );
  }

  String get displayInfo => '$name - $busNumber';
}
