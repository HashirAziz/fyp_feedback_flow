import 'package:get/get.dart';
import '../controller/view_feedback_controller.dart';
import '../repository/view_feedback_repository.dart';

class ViewFeedbackBindings implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ViewFeedbackRepository>(() => ViewFeedbackRepository());
    Get.lazyPut<ViewFeedbackController>(
      () => ViewFeedbackController(
        viewFeedbackRepo: Get.find<ViewFeedbackRepository>(),
      ),
    );
  }
}
