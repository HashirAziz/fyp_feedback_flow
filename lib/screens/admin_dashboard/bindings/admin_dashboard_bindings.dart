import 'package:get/get.dart';

import '../controller/admin_dashboard_controller.dart';
import '../repository/admin_dashboard_repository.dart';

class AdminDashboardBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AdminDashboardRepository>(() => AdminDashboardRepository());
    Get.lazyPut<AdminDashboardController>(
      () => AdminDashboardController(
        repository: Get.find<AdminDashboardRepository>(),
      ),
    );
  }
}
