class QRDataModel {
  final String studentName;
  final String systemId;
  final String shift;
  final String feeStatus;
  final DateTime generatedAt;

  QRDataModel({
    required this.studentName,
    required this.systemId,
    required this.shift,
    required this.feeStatus,
    required this.generatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'studentName': studentName,
      'systemId': systemId,
      'shift': shift,
      'feeStatus': feeStatus,
      'generatedAt': generatedAt.millisecondsSinceEpoch,
    };
  }

  factory QRDataModel.fromMap(Map<String, dynamic> map) {
    return QRDataModel(
      studentName: map['studentName'] ?? '',
      systemId: map['systemId'] ?? '',
      shift: map['shift'] ?? '',
      feeStatus: map['feeStatus'] ?? '',
      generatedAt: DateTime.fromMillisecondsSinceEpoch(map['generatedAt']),
    );
  }
}
