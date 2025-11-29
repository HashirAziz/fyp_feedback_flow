import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../screens/admin_dashboard/admin_dashboard_screen.dart';
import '../screens/admin_dashboard/bindings/admin_dashboard_bindings.dart';
import '../screens/bus_routes/bus_routes_screen.dart';
import '../screens/bus_timings/timing_management_screen.dart';
import '../screens/chatbot/chatbot_screen.dart';
import '../screens/driver_dashboard/driver_dashboard_bindings.dart';
import '../screens/driver_dashboard/driver_dashboard_page.dart';
import '../screens/feedback_submitted_successfully.dart';
import '../screens/forgot_password_screen.dart';
import '../screens/generate_qr_code/bindings/generate_qr_code_bindings.dart';
import '../screens/generate_qr_code/generate_qr_code_page.dart';
import '../screens/get_started/get_started_screen.dart';
import '../screens/home/binding/home_binding.dart';
import '../screens/home/home_screen.dart';
import '../screens/login/login_screen.dart';
import '../screens/profile/profile_bindings.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/scan_qr/bindings/scan_qr_bindings.dart';
import '../screens/scan_qr/scan_qr_page.dart';
import '../screens/select_role_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/signup/create_new_account.dart';
import '../screens/splash/bindings/splash_bindings.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/student_feedback/binding/student_feedback_bindings.dart';
import '../screens/student_feedback/student_feedback_page.dart';
import '../screens/upload_fee_challan/upload_fee_challan_screen.dart';
import '../screens/verify_fee_challan/student_verification_list_screen.dart';
import '../screens/verify_fee_challan/verify_fee_challan_screen.dart';
import '../screens/view_feedback/bindings/view_feedback_bindings.dart';
import '../screens/view_feedback/view_feedback_page.dart';

class AppRoutes {
  static const String splashScreen = '/';
  static const String getStartedScreen = '/get-started-screen';
  static const String loginScreen = '/login-screen';
  static const String signUpScreen = '/sign-up-screen';
  static const String forgotPasswordScreen = '/forgot-password-screen';
  static const String homeScreen = '/home-screen';
  static const String chatbotScreen = '/chatbot-screen';
  static const String feedbackScreen = '/feedback-screen';
  static const String feedbackSubmittedSuccessfullyScreen =
      '/feedback-submitted-successfully-screen';
  static const String selectRoleScreen = '/select-role-screen';
  static const String routesMapScreen = '/routes-map-screen';
  static const String viewFeedbackScreen = '/view-feedback-screen';
  static const String adminDashboardScreen = '/admin-dashboard-screen';
  static const String qrCodeScreen = '/qr-code-screen';
  static const String scanQrCodeScreen = '/scan-qr-code-screen';
  static const String driverConductorDashboardScreen =
      '/driver-conductor-dashboard-screen';
  static const String profileScreen = '/profile-screen';
  static const String uploadFeeChallanScreen = '/upload-fee-challan-screen';
  static const String busTimingScreen = '/bus-timing-screen';
  static const String settingsScreen = '/settings-screen';
  static const String verifyFeeChallanScreen = '/verify-fee-challan-screen';
  static const String verifyStudentListScreen = '/verify-student-list-screen';

  static List<GetPage<dynamic>>? pages = [
    GetPage(
      name: splashScreen,
      page: () => SplashScreen(),
      binding: SplashBindings(),
    ),
    GetPage(
      name: adminDashboardScreen,
      // page: () => FeedbackStatsPage(),
      page: () => AdminDashboardScreen(),
      binding: AdminDashboardBindings(),
    ),
    GetPage(name: loginScreen, page: () => LoginScreen()),
    GetPage(name: signUpScreen, page: () => CreateNewAccountScreen()),
    GetPage(
      name: forgotPasswordScreen,
      page: () => const ForgotPasswordScreen(),
    ),
    GetPage(
      name: homeScreen,
      page: () => const HomeScreen(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: viewFeedbackScreen,
      page:
          () => ViewFeedbackScreen(
            currentUserId: FirebaseAuth.instance.currentUser?.uid ?? '',
          ),
      binding: ViewFeedbackBindings(),
    ),
    GetPage(name: chatbotScreen, page: () => const ChatbotScreen()),
    GetPage(
      name: feedbackSubmittedSuccessfullyScreen,
      page: () => const FeedbackSubmittedSuccessfully(),
    ),
    GetPage(
      name: feedbackScreen,
      page: () => FeedbackScreen(),
      binding: StudentFeedbackBindings(),
    ),
    GetPage(
      name: qrCodeScreen,
      page: () => const QRGeneratorScreen(),
      binding: GenerateQrCodeBindings(),
    ),

    GetPage(
      name: scanQrCodeScreen,
      page: () => const QRScannerScreen(),
      binding: ScanQrBindings(),
    ),

    GetPage(
      name: driverConductorDashboardScreen,
      page: () => const DriverDashboardPage(),
      binding: DriverDashboardBindings(),
    ),

    GetPage(
      name: profileScreen,
      page: () => ProfileScreen(),
      binding: ProfileBindings(),
    ),

    GetPage(name: selectRoleScreen, page: () => SelectRoleScreen()),
    GetPage(name: getStartedScreen, page: () => GetStartedScreen()),
    GetPage(name: routesMapScreen, page: () => const RoutesMapScreen()),
    GetPage(name: uploadFeeChallanScreen, page: () => UploadFeeChallanScreen()),
    GetPage(name: busTimingScreen, page: () => TimingManagementScreen()),
    GetPage(name: settingsScreen, page: () => SettingsScreen()),
    GetPage(name: verifyFeeChallanScreen, page: () => VerifyFeeChallanScreen()),
    GetPage(
      name: verifyStudentListScreen,
      page: () => StudentVerificationListScreen(),
    ),
  ];
}
