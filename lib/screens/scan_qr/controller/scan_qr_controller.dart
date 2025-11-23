import 'package:get/get.dart';
import '../models/scan_result_model.dart';
import '../models/scanned_student_model.dart';
import '../repository/qr_scanner_repository.dart';
import '../services/qr_scanner_service.dart';
import '../widgets/scan_result_dialog.dart';

class QRScannerController extends GetxController {
  final QRScannerRepository _repository = QRScannerRepository();
  final QRScannerService _service = QRScannerService();

  // Observables
  var isLoading = false.obs;
  var scanResult = Rxn<ScanResultModel>();
  var errorMessage = ''.obs;
  var positionMessage = ''.obs;
  var scanHistory = <ScanResultModel>[].obs;

  // Show position guidance message
  void showPositionMessage() {
    positionMessage.value = 'Move QR code to center within the frame';
    Future.delayed(const Duration(seconds: 2), () {
      positionMessage.value = '';
    });
  }

  // Clear current scan result
  void clearScanResult() {
    scanResult.value = null;
    errorMessage.value = '';
    positionMessage.value = '';
  }

  Future<void> scanQRCode(String scannedData) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      positionMessage.value = '';

      // Extract system ID from QR code
      final systemId = _service.extractSystemIdFromQR(scannedData);

      if (systemId.isEmpty) {
        errorMessage.value = 'Invalid QR code: System ID not found';

        // Save invalid scan to history
        await _saveInvalidScan(
          scannedData,
          'Invalid QR code: System ID not found',
        );
        return;
      }

      // Fetch student data from repository
      final student = await _repository.getStudentDataBySystemId(systemId);

      if (student == null) {
        errorMessage.value = 'Student not found for System ID: $systemId';

        // Save invalid scan to history
        await _saveInvalidScan(
          scannedData,
          'Student not found for System ID: $systemId',
        );
        return;
      }

      // Validate student data
      if (!student.isValid) {
        errorMessage.value = 'Invalid student data';

        await _saveInvalidScan(scannedData, 'Invalid student data');
        return;
      }

      // Validate QR code with time-based restrictions
      final validationResult = await _service.validateQRCode(
        student,
        scannedData,
      );

      // Get current session and scan type
      final currentSession = _service.getCurrentSession();
      final currentScanType = _service.getCurrentScanType(currentSession);

      // Create scan result
      final result = ScanResultModel(
        student: student,
        isValid: validationResult.isValid,
        message: validationResult.message,
        scannedAt: DateTime.now(),
        qrData: scannedData,
        scanType: currentSession,
        scanSubType: currentScanType,
        isDuplicate: validationResult.isDuplicate,
      );

      scanResult.value = result;

      // Save ALL scans to history (both valid and invalid)
      await _repository.saveScanHistory(result);
      scanHistory.insert(0, result);

      // Show result dialog
      if (Get.isDialogOpen != true) {
        Get.dialog(
          ScanResultDialog(
            result: result,
            onScanNext: () {
              Get.back();
              Future.delayed(const Duration(milliseconds: 500), () {
                clearScanResult();
              });
            },
          ),
          barrierDismissible: false,
        );
      }
    } catch (e) {
      errorMessage.value = 'Scan failed: $e';
      await _saveInvalidScan(scannedData, 'Scan failed: $e');
      throw Exception('Scan failed: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Save invalid scan when student not found or QR is invalid
  Future<void> _saveInvalidScan(String scannedData, String errorMessage) async {
    try {
      final invalidStudent = ScannedStudentModel(
        uid: 'unknown',
        name: 'Unknown Student',
        systemId: 'unknown',
        shift: 'Unknown',
        semester: 'Unknown',
        department: 'Unknown',
        busNumber: 'Unknown',
        phoneNumber: 'Unknown',
        feeStatus: 'Unknown',
        email: 'unknown@example.com',
        userType: 'student',
      );

      final invalidResult = ScanResultModel(
        student: invalidStudent,
        isValid: false,
        message: errorMessage,
        scannedAt: DateTime.now(),
        qrData: scannedData,
        scanType: _service.getCurrentSession(),
        scanSubType: 'unknown',
        isDuplicate: false,
      );

      await _repository.saveScanHistory(invalidResult);
      scanHistory.insert(0, invalidResult);
    } catch (e) {
      throw Exception('Failed to save invalid scan: $e');
    }
  }

  // Get current session times for display
  Map<String, String> getCurrentSessionTimes() {
    return _service.getCurrentSessionTimes();
  }

  // Get current session scan summary
  Future<Map<String, dynamic>> getCurrentSessionScanSummary(
    String systemId,
  ) async {
    try {
      return await _repository.getCurrentSessionScanSummary(systemId);
    } catch (e) {
      throw Exception('Error getting scan summary: $e');
    }
  }

  // Get today's scan count
  Future<int> getTodayScanCount() async {
    try {
      // This would need to be implemented in repository
      return 0;
    } catch (e) {
      throw Exception('Error getting today\'s scan count: $e');
    }
  }
}
