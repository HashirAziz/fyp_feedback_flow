class AppConstants {
  static const String appName = "FYP Feedback Flow";
  static const String userTypeKey = "userType";
  static const String transportHead = "admin";
  static const String student = "student";
  static const String facultyStaff = "faculty/staff";
  static const String driverConductor = "driver/conductor";
  static const int morningStart = 6; // 6 AM
  static const int morningEnd = 8; // 8 AM
  static const int returnMorningStart = 12; // 12 PM
  static const int returnMorningEnd = 13; // 1 PM
  static const int eveningStart = 14; // 2 PM
  static const int eveningEnd = 15; // 3 PM
  static const int returnEveningStart = 18; // 6 PM
  static const int returnEveningEnd = 19; // 7 PM

  // QR Code Settings
  static const int qrExpiryHours = 2;
  static const String requiredFeeStatus = 'Paid';

  // Time Format
  static const String timeFormat = 'h:mm a';
}

class Time {
  final int hour;
  final int minute;

  const Time({required this.hour, required this.minute});

  int get totalMinutes => hour * 60 + minute;

  String get formattedTime {
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour =
        hour > 12
            ? hour - 12
            : hour == 0
            ? 12
            : hour;
    return '$displayHour:${minute.toString().padLeft(2, '0')} $period';
  }

  DateTime toDateTime([DateTime? baseDate]) {
    final date = baseDate ?? DateTime.now();
    return DateTime(date.year, date.month, date.day, hour, minute);
  }
}
