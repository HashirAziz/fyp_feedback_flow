class ScannedStudentModel {
  final String uid;
  final String name;
  final String systemId;
  final String? profilePicture;
  final String shift;
  final String semester;
  final String department;
  final String busNumber;
  final String phoneNumber;
  final String feeStatus;
  final String email;
  final String userType;
  final String? createdAt;
  final String? updatedAt;

  ScannedStudentModel({
    required this.uid,
    required this.name,
    required this.systemId,
    this.profilePicture,
    required this.shift,
    required this.semester,
    required this.department,
    required this.busNumber,
    required this.phoneNumber,
    required this.feeStatus,
    required this.email,
    required this.userType,
    this.createdAt,
    this.updatedAt,
  });

  factory ScannedStudentModel.fromMap(
    Map<String, dynamic> map,
    String documentId,
  ) {
    return ScannedStudentModel(
      uid: documentId,
      name: map['name'] ?? '',
      systemId: map['systemId'] ?? map['id'] ?? '',
      profilePicture: map['profilePicture'] ?? map['profileImage'] ?? '',
      shift: map['shift'] ?? 'Morning',
      semester: map['semester'] ?? '',
      department: map['department'] ?? '',
      busNumber: map['busNumber'] ?? 'NUML Bus #9',
      phoneNumber: map['phoneNumber'] ?? '',
      feeStatus: map['feeStatus'] ?? 'Paid',
      email: map['email'] ?? '',
      userType: map['userType'] ?? 'student',
      createdAt:
          map['createdAt']?.toString() ?? map['timestamp']?.toString() ?? '',
      updatedAt: map['updatedAt']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'systemId': systemId,
      'profilePicture': profilePicture,
      'shift': shift,
      'semester': semester,
      'department': department,
      'busNumber': busNumber,
      'phoneNumber': phoneNumber,
      'feeStatus': feeStatus,
      'email': email,
      'userType': userType,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  // Helper method to check if student data is valid
  bool get isValid {
    return systemId.isNotEmpty && name.isNotEmpty && userType == 'student';
  }

  // Helper method to get display info
  String get displayInfo {
    return '$name ($systemId) - $department - $shift';
  }

  // Helper method to check if fee is paid
  bool get isFeePaid {
    return feeStatus.toLowerCase().contains('paid');
  }

  // Copy with method for updates
  ScannedStudentModel copyWith({
    String? uid,
    String? name,
    String? systemId,
    String? profilePicture,
    String? shift,
    String? semester,
    String? department,
    String? busNumber,
    String? phoneNumber,
    String? feeStatus,
    String? email,
    String? userType,
    String? createdAt,
    String? updatedAt,
  }) {
    return ScannedStudentModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      systemId: systemId ?? this.systemId,
      profilePicture: profilePicture ?? this.profilePicture,
      shift: shift ?? this.shift,
      semester: semester ?? this.semester,
      department: department ?? this.department,
      busNumber: busNumber ?? this.busNumber,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      feeStatus: feeStatus ?? this.feeStatus,
      email: email ?? this.email,
      userType: userType ?? this.userType,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'ScannedStudentModel{'
        'uid: $uid, '
        'name: $name, '
        'systemId: $systemId, '
        'shift: $shift, '
        'semester: $semester, '
        'department: $department, '
        'busNumber: $busNumber, '
        'feeStatus: $feeStatus, '
        'userType: $userType'
        '}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScannedStudentModel &&
          runtimeType == other.runtimeType &&
          systemId == other.systemId;

  @override
  int get hashCode => systemId.hashCode;
}
