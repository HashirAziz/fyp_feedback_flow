import 'package:firebase_auth/firebase_auth.dart';
import 'package:fyp_feedback_flow/routes/app_routes.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DriverDashboardController extends GetxController {
  // Observables
  var currentIndex = 0.obs;
  var isLoading = false.obs;
  var driverName = "".obs;
  var busRoute = "".obs;
  var totalScansToday = 0.obs;
  var validScansToday = 0.obs;
  var invalidScansToday = 0.obs;
  var currentLocation = "".obs;
  var driverEmail = "".obs;
  var driverUid = "".obs;

  // Firebase instances
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void onInit() async {
    super.onInit();
    await loadDriverData();
    loadScanStats();
  }

  // Load driver data from Firestore
  Future<void> loadDriverData() async {
    try {
      isLoading.value = true;

      // Get current user UID (you might need to adjust this based on your auth)
      String? currentUserUid = await getCurrentUserUid();

      if (currentUserUid != null) {
        // Fetch driver data from users collection
        DocumentSnapshot driverDoc =
            await _firestore.collection('users').doc(currentUserUid).get();

        if (driverDoc.exists) {
          Map<String, dynamic> data = driverDoc.data() as Map<String, dynamic>;
          driverName.value = data['name'] ?? 'Driver';
          busRoute.value = data['busNumber'] ?? 'NUML Bus';
          driverEmail.value = data['email'] ?? '';
          currentLocation.value = 'Main Campus'; // Default location
          driverUid.value = currentUserUid;
        }
      }
    } catch (e) {
      // Set default values in case of error
      driverName.value = "Driver";
      busRoute.value = "NUML Bus";
      currentLocation.value = "Main Campus";
      throw Exception('Failed to load driver data');
    } finally {
      isLoading.value = false;
    }
  }

  // Load today's scan statistics
  Future<void> loadScanStats() async {
    try {
      QuerySnapshot scansSnapshot =
          await _firestore
              .collection('scanHistory')
              .where('scannerEmail', isEqualTo: driverEmail.value)
              .get();

      print('Scans Snapshot: ${scansSnapshot.docs.length}');

      int total = scansSnapshot.docs.length;
      int valid =
          scansSnapshot.docs.where((doc) => doc['isValid'] == true).length;
      int invalid = total - valid;

      totalScansToday.value = total;
      validScansToday.value = valid;
      invalidScansToday.value = invalid;
    } catch (e) {
      totalScansToday.value = 0;
      validScansToday.value = 0;
      invalidScansToday.value = 0;
      throw Exception('Failed to load today\'s stats');
    }
  }

  // Get current user UID (adjust based on your authentication)
  Future<String?> getCurrentUserUid() async {
    final user = FirebaseAuth.instance.currentUser;
    return user?.uid;
  }

  // Menu items
  final List<DashboardItem> menuItems = [
    DashboardItem(
      title: "Scan QR Code",
      subtitle: "Scan student QR codes",
      icon: Icons.qr_code_scanner,
      color: Colors.blue,
      route: AppRoutes.scanQrCodeScreen,
    ),
    DashboardItem(
      title: "View Routes",
      subtitle: "Check bus routes & schedule",
      icon: Icons.route,
      color: Colors.green,
      route: AppRoutes.routesMapScreen,
    ),
    DashboardItem(
      title: "Give Feedback",
      subtitle: "Provide your feedback",
      icon: Icons.feedback,
      color: Colors.orange,
      route: AppRoutes.feedbackScreen,
    ),
    DashboardItem(
      title: "Bus Timings",
      subtitle: "Manage bus schedule",
      icon: Icons.schedule,
      color: Colors.red,
      route: AppRoutes.busTimingScreen,
    ),
    DashboardItem(
      title: "My Profile",
      subtitle: "View & update profile",
      icon: Icons.person,
      color: Colors.purple,
      route: AppRoutes.profileScreen,
    ),
  ];

  // Get dynamic stats based on real data
  List<StatItem> get todayStats {
    return [
      StatItem(
        title: "Total Scans",
        value: totalScansToday.value.toString(),
        icon: Icons.qr_code,
        color: Colors.blue,
      ),
      StatItem(
        title: "Valid Scans",
        value: validScansToday.value.toString(),
        icon: Icons.check_circle,
        color: Colors.green,
      ),
      StatItem(
        title: "Invalid Scans",
        value: invalidScansToday.value.toString(),
        icon: Icons.error,
        color: Colors.red,
      ),
      StatItem(
        title: "On Time",
        value:
            totalScansToday.value > 0
                ? "${((validScansToday.value / totalScansToday.value) * 100).toStringAsFixed(0)}%"
                : "0%",
        icon: Icons.schedule,
        color: Colors.orange,
      ),
    ];
  }

  void onItemTap(int index) {
    currentIndex.value = index;
    Get.toNamed(menuItems[index].route);
  }

  void refreshData() async {
    isLoading.value = true;
    await Future.wait([loadDriverData(), loadScanStats()]);
    isLoading.value = false;
    Get.snackbar(
      'Success',
      'Dashboard updated successfully',
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  // Get recent scan history
  Future<List<Map<String, dynamic>>> getRecentScans() async {
    try {
      QuerySnapshot snapshot =
          await _firestore
              .collection('scanHistory')
              .orderBy('scannedAt', descending: true)
              .limit(5)
              .get();

      return snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        return {
          'id': doc.id,
          'studentName': data['studentName'] ?? 'Unknown',
          'scanType': data['scanType'] ?? 'Unknown',
          'isValid': data['isValid'] ?? false,
          'scannedAt': data['scannedAt'] ?? '',
          'message': data['message'] ?? '',
        };
      }).toList();
    } catch (e) {
      throw Exception('Failed to fetch recent scans');
    }
  }

  Future<void> logout() async {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Logout',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1F2937),
          ),
        ),
        content: Text(
          'Are you sure you want to logout?',
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              Get.back();
              final firebase = FirebaseAuth.instance;
              await firebase.signOut();
              final prefs = await SharedPreferences.getInstance();
              await prefs.clear();
              Get.offAllNamed('/login-screen');
            },
            child: const Text(
              'Logout',
              style: TextStyle(
                color: Color(0xFFEF4444),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DashboardItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String route;

  DashboardItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.route,
  });
}

class StatItem {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  StatItem({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });
}
