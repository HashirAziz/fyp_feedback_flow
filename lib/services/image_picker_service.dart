import 'dart:io';
import 'dart:convert';
import 'dart:math';
import 'package:image_picker/image_picker.dart';

class ImagePickerService {
  final ImagePicker _imagePicker = ImagePicker();

  Future<String?> pickImageFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 80,
      );

      if (image != null) {
        final File imageFile = File(image.path);
        final bytes = await imageFile.readAsBytes();
        final base64Image = base64Encode(bytes);
        return base64Image;
      }
      return null;
    } catch (e) {
      throw Exception('Failed to pick image from gallery: $e');
    }
  }

  Future<String?> takePictureFromCamera() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 80,
      );

      if (image != null) {
        final File imageFile = File(image.path);
        final bytes = await imageFile.readAsBytes();
        final base64Image = base64Encode(bytes);
        return base64Image;
      }
      return null;
    } catch (e) {
      throw Exception('Failed to take picture: $e');
    }
  }

  String getFileName(String base64Image) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'fee_challan_$timestamp.jpg';
  }

  String formatFileSize(int bytes) {
    if (bytes <= 0) return "0 B";
    const suffixes = ["B", "KB", "MB", "GB"];
    final i = (log(bytes) / log(1024)).floor();
    return '${(bytes / pow(1024, i)).toStringAsFixed(1)} ${suffixes[i]}';
  }
}

// Helper function for log calculation
int log(int x) => (log(x.toDouble() as int) / ln10).round();
double ln10 = 2.302585092994046;
// double log(double x) => x > 0 ? ln(x) : 0;
double ln(double x) {
  if (x <= 0) return 0;
  double oldValue = x - 1.0;
  double newValue = 0.0;
  double term = 1.0;
  int i = 1;

  while (newValue != oldValue) {
    oldValue = newValue;
    term *= (x - 1.0) / x;
    newValue += term / i;
    i++;
    if (i > 100) break; // Safety limit
  }
  return newValue;
}
