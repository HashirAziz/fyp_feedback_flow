import 'package:get/get.dart';
import './driver_dashboard_controller.dart';

class DriverDashboardBindings implements Bindings {
    @override
    void dependencies() {
        Get.put(DriverDashboardController());
    }
}