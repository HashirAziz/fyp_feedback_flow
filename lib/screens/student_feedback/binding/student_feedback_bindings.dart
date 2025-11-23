import 'package:get/get.dart';
import '../controller/student_feedback_controller.dart';
import '../repository/student_feedback_repository.dart';

class StudentFeedbackBindings implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FeedbackRepository>(() => FeedbackRepository());
    Get.lazyPut<StudentFeedbackController>(
      () => StudentFeedbackController(
        feedbackRepository: Get.find<FeedbackRepository>(),
      ),
    );
  }
}
