import 'package:get/get.dart';
import '../../../theme/colors.dart';
import '../model/timing_model.dart';
import '../repository/timing_repository.dart';

class TimingController extends GetxController {
  final TimingRepository _repository = TimingRepository();

  var timings = Rx<BusTimingModel>(
    BusTimingModel(
      morningStart: '06:00',
      morningEnd: '08:00',
      morningReturnStart: '12:30',
      morningReturnEnd: '13:30',
      eveningStart: '14:30',
      eveningEnd: '15:30',
      eveningReturnStart: '17:00',
      eveningReturnEnd: '19:30',
    ),
  );

  var isLoading = false.obs;
  var isUpdating = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchTimings();
  }

  Future<void> fetchTimings() async {
    try {
      isLoading.value = true;
      final fetchedTimings = await _repository.getTimings();
      if (fetchedTimings != null) {
        timings.value = fetchedTimings;
      }
      update(); // Force UI update
    } catch (e) {
      Get.snackbar('Error', 'Failed to load timings');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateTimings() async {
    try {
      isUpdating.value = true;
      await _repository.updateTimings(timings.value);
      Get.snackbar(
        'Success',
        'Timings updated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.successColor,
        colorText: AppColors.secondaryColor,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update timings',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.errorColor,
        colorText: AppColors.secondaryColor,
      );
    } finally {
      isUpdating.value = false;
    }
  }

  void updateTiming(String field, String value) {
    switch (field) {
      case 'morningStart':
        timings.value.morningStart = value;
        break;
      case 'morningEnd':
        timings.value.morningEnd = value;
        break;
      case 'morningReturnStart':
        timings.value.morningReturnStart = value;
        break;
      case 'morningReturnEnd':
        timings.value.morningReturnEnd = value;
        break;
      case 'eveningStart':
        timings.value.eveningStart = value;
        break;
      case 'eveningEnd':
        timings.value.eveningEnd = value;
        break;
      case 'eveningReturnStart':
        timings.value.eveningReturnStart = value;
        break;
      case 'eveningReturnEnd':
        timings.value.eveningReturnEnd = value;
        break;
    }

    // Create a new instance to trigger reactivity
    timings.value = BusTimingModel(
      id: timings.value.id,
      morningStart: timings.value.morningStart,
      morningEnd: timings.value.morningEnd,
      morningReturnStart: timings.value.morningReturnStart,
      morningReturnEnd: timings.value.morningReturnEnd,
      eveningStart: timings.value.eveningStart,
      eveningEnd: timings.value.eveningEnd,
      eveningReturnStart: timings.value.eveningReturnStart,
      eveningReturnEnd: timings.value.eveningReturnEnd,
    );

    update(); // Force UI update
  }
}
