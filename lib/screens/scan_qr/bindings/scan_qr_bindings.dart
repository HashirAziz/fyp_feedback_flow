import 'package:get/get.dart';
import '../controller/scan_qr_controller.dart';

class ScanQrBindings implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<QRScannerController>(() => QRScannerController());
  }
}
