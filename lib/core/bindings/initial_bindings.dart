import 'package:get/get.dart';

import '../repository/auth_repository.dart';

class InitialBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthRepository>(() => AuthRepository());
  }
}
