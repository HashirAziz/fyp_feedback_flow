import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../screens/signup/models/user_model.dart';

class UserService extends GetxService {
  static UserService get instance => Get.find<UserService>();

  final Rx<UserModel?> _currentUser = Rx<UserModel?>(null);
  UserModel? get currentUser => _currentUser.value;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void onInit() {
    super.onInit();
    print('UserService initialized');
  }

  // Set current user
  void setUser(UserModel user) {
    _currentUser.value = user;
    print('User set: ${user.name} (${user.userType})');
  }

  // Clear current user (on logout)
  void clearUser() {
    _currentUser.value = null;
    print('User cleared');
  }

  // Check if user is logged in
  bool get isLoggedIn => _currentUser.value != null;

  // Get user type
  String? get userType => _currentUser.value?.userType;

  // Fetch user data from Firestore and create appropriate model
  Future<UserModel?> fetchUserData(String uid) async {
    try {
      final DocumentSnapshot userDoc =
          await _firestore.collection('users').doc(uid).get();

      if (!userDoc.exists) {
        print('User document $uid does not exist');
        return null;
      }

      final Map<String, dynamic> data = userDoc.data() as Map<String, dynamic>;

      final String userType =
          data['userType']?.toString().toLowerCase() ?? 'student';

      switch (userType) {
        case 'student':
          return StudentModel.fromDocument(userDoc);

        case 'facultystaff':
        case 'faculty/staff':
          return FacultyStaffModel.fromMap({...data, 'uid': userDoc.id});

        case 'transporthead':
        case 'admin':
          return AdminModel.fromMap({...data, 'uid': userDoc.id});

        case 'driverconductor':
        case 'driver/conductor':
          return DriverConductorModel.fromMap({...data, 'uid': userDoc.id});

        default:
          print('Unknown user type: $userType, defaulting to Student');
          return StudentModel.fromDocument(userDoc);
      }
    } catch (e) {
      print('Error fetching user data: $e');
      return null;
    }
  }

  // Update user data in Firestore and locally
  Future<void> updateUserData(Map<String, dynamic> updateData) async {
    if (_currentUser.value == null) {
      throw Exception('No user logged in');
    }

    try {
      await _firestore.collection('users').doc(_currentUser.value!.uid).update({
        ...updateData,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Update local user data based on type
      if (_currentUser.value is StudentModel) {
        final student = _currentUser.value as StudentModel;
        if (updateData.containsKey('feeImage') ||
            updateData.containsKey('feeStatus')) {
          _currentUser.value = student.copyWith(
            feeImage: updateData['feeImage'],
            feeStatus: updateData['feeStatus'],
            feeFileName: updateData['feeFileName'],
            feeUploadDate:
                updateData['feeUploadDate'] != null
                    ? (updateData['feeUploadDate'] as Timestamp).toDate()
                    : student.feeUploadDate,
          );
        }
      }

      print('User data updated successfully');
    } catch (e) {
      print('Error updating user data: $e');
      throw Exception('Failed to update user data: $e');
    }
  }

  // Stream for real-time user updates
  Stream<UserModel?> getUserStream(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .asyncMap((snapshot) async {
          if (!snapshot.exists) return null;
          return await fetchUserData(uid);
        })
        .handleError((error) {
          print('Error in user stream: $error');
          return null;
        });
  }

  // Helper methods for specific user types
  StudentModel? get studentUser {
    return _currentUser.value is StudentModel
        ? _currentUser.value as StudentModel
        : null;
  }

  FacultyStaffModel? get facultyStaffUser {
    return _currentUser.value is FacultyStaffModel
        ? _currentUser.value as FacultyStaffModel
        : null;
  }

  AdminModel? get adminUser {
    return _currentUser.value is AdminModel
        ? _currentUser.value as AdminModel
        : null;
  }

  DriverConductorModel? get driverConductorUser {
    return _currentUser.value is DriverConductorModel
        ? _currentUser.value as DriverConductorModel
        : null;
  }

  // Check if current user can perform certain actions
  bool get canUploadFeeChallan => _currentUser.value is StudentModel;
  bool get canManageFeedback =>
      _currentUser.value is AdminModel ||
      _currentUser.value is FacultyStaffModel;
  bool get canViewAdminDashboard => _currentUser.value is AdminModel;

  // Get user display info
  String get userDisplayInfo {
    if (_currentUser.value == null) return 'Not logged in';

    if (_currentUser.value is StudentModel) {
      return (_currentUser.value as StudentModel).displayInfo;
    } else if (_currentUser.value is FacultyStaffModel) {
      return (_currentUser.value as FacultyStaffModel).displayInfo;
    } else if (_currentUser.value is AdminModel) {
      return (_currentUser.value as AdminModel).displayInfo;
    } else if (_currentUser.value is DriverConductorModel) {
      return (_currentUser.value as DriverConductorModel).displayInfo;
    }

    return _currentUser.value!.name;
  }
}
