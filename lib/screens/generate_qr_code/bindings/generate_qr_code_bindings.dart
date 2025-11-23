import 'package:get/get.dart';
import '../controller/generate_qr_code_controller.dart';

class GenerateQrCodeBindings implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<GenerateQrCodeController>(() => GenerateQrCodeController());
  }
}
