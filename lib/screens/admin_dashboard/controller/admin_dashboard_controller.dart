import 'package:fyp_feedback_flow/core/repository/auth_repository.dart';
import 'package:fyp_feedback_flow/routes/app_routes.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/admin_dashboard_model.dart';
import '../repository/admin_dashboard_repository.dart';

class AdminDashboardController extends GetxController {
  final AdminDashboardRepository repository;
  AdminDashboardController({required this.repository});

  final Rx<DashboardStats?> _stats = Rx<DashboardStats?>(null);
  final RxBool _isLoading = false.obs;
  final RxString _error = ''.obs;
  final RxString _selectedDataType = 'routes'.obs;
  final RxString _selectedSubType = ''.obs;
  final RxString _selectedChartType = 'bar'.obs;

  DashboardStats? get stats => _stats.value;
  bool get isLoading => _isLoading.value;
  String get error => _error.value;
  String get selectedDataType => _selectedDataType.value;
  String get selectedSubType => _selectedSubType.value;
  String get selectedChartType => _selectedChartType.value;

  // Available options
  final List<String> dataTypes = ['routes', 'userType', 'feedbackType'];
  final List<String> chartTypes = ['bar', 'line', 'pie'];

  List<String> get availableSubTypes {
    if (_stats.value == null) return [];

    switch (_selectedDataType.value) {
      case 'routes':
        return _stats.value!.feedbacksByRoute.keys.toList();
      case 'userType':
        return _stats.value!.feedbacksByUserType.keys.toList();
      case 'feedbackType':
        return _stats.value!.feedbacksByType.keys.toList();
      default:
        return [];
    }
  }

  @override
  void onInit() {
    super.onInit();
    loadDashboardStats();
  }

  Future<void> loadDashboardStats() async {
    _isLoading.value = true;
    _error.value = '';

    try {
      final dashboardStats = await repository.getDashboardStats();
      _stats.value = dashboardStats;
      // Auto-select first subtype
      if (availableSubTypes.isNotEmpty) {
        _selectedSubType.value = availableSubTypes.first;
      }
    } catch (e) {
      _error.value = 'Failed to load dashboard: $e';
    } finally {
      _isLoading.value = false;
    }
  }

  void setDataType(String type) {
    _selectedDataType.value = type;
    _selectedSubType.value = '';
    if (availableSubTypes.isNotEmpty) {
      _selectedSubType.value = availableSubTypes.first;
    }
  }

  void setSubType(String subtype) {
    _selectedSubType.value = subtype;
  }

  void setChartType(String type) {
    _selectedChartType.value = type;
  }

  void refreshData() {
    loadDashboardStats();
  }

  // Get chart data based on selections
  Map<String, int> getChartData() {
    if (_stats.value == null || _selectedSubType.value.isEmpty) return {};

    switch (_selectedDataType.value) {
      case 'routes':
        final routeStats = _stats.value!.routeWiseStats[_selectedSubType.value];
        if (routeStats != null) {
          return {
            'Positive': routeStats.positiveCount,
            'Negative': routeStats.negativeCount,
            'Neutral': routeStats.neutralCount,
          };
        }
        break;

      case 'userType':
        final userTypeStats =
            _stats.value!.userTypeWiseStats[_selectedSubType.value];
        if (userTypeStats != null) {
          return userTypeStats.routeWiseSentiments;
        }
        break;

      case 'feedbackType':
        final feedbackStats =
            _stats.value!.feedbackTypeWiseStats[_selectedSubType.value];
        if (feedbackStats != null) {
          final result = <String, int>{};
          feedbackStats.routeUserWiseStats.forEach((route, sentiments) {
            result[route] = sentiments.values.reduce((a, b) => a + b);
          });
          return result;
        }
        break;
    }

    return {};
  }

  String getChartTitle() {
    if (_selectedSubType.value.isEmpty) return 'Select Data Type';

    switch (_selectedDataType.value) {
      case 'routes':
        return '${_selectedSubType.value} - Sentiment Analysis';
      case 'userType':
        return '${_selectedSubType.value}s - Route-wise Feedbacks';
      case 'feedbackType':
        return '${_selectedSubType.value} Feedbacks - Route-wise';
      default:
        return 'Data Analysis';
    }
  }

  String getXAxisLabel() {
    switch (_selectedDataType.value) {
      case 'routes':
        return 'Sentiments';
      case 'userType':
      case 'feedbackType':
        return 'Bus Routes';
      default:
        return 'Categories';
    }
  }

  String getYAxisLabel() {
    return 'Number of Feedbacks';
  }

  String getDataTypeLabel(String type) {
    switch (type) {
      case 'routes':
        return 'Bus Routes';
      case 'userType':
        return 'User Types';
      case 'feedbackType':
        return 'Feedback Types';
      default:
        return type;
    }
  }

  String getSubTypeLabel(String dataType) {
    switch (dataType) {
      case 'routes':
        return 'Select Bus Route';
      case 'userType':
        return 'Select User Type';
      case 'feedbackType':
        return 'Select Feedback Type';
      default:
        return 'Select Sub Type';
    }
  }

  String getChartTypeLabel(String type) {
    switch (type) {
      case 'bar':
        return 'Bar Chart';
      case 'line':
        return 'Line Chart';
      case 'pie':
        return 'Pie Chart';
      default:
        return type;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    final authRepo =
        Get.isRegistered<AuthRepository>()
            ? Get.find<AuthRepository>()
            : AuthRepository();
    await authRepo.logout();

    Get.offAllNamed(AppRoutes.loginScreen);
  }
}
