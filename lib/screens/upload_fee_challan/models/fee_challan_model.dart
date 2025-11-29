class FeeChallanModel {
  final String? id;
  final String userId;
  final String imageBase64;
  final String fileName;
  final DateTime uploadDate;
  final String status; // pending, approved, rejected
  final String? remarks;

  FeeChallanModel({
    this.id,
    required this.userId,
    required this.imageBase64,
    required this.fileName,
    required this.uploadDate,
    this.status = 'pending',
    this.remarks,
  });

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'userId': userId,
      'imageBase64': imageBase64,
      'fileName': fileName,
      'uploadDate': uploadDate.toIso8601String(),
      'status': status,
      if (remarks != null) 'remarks': remarks,
    };
  }

  factory FeeChallanModel.fromJson(Map<String, dynamic> json) {
    return FeeChallanModel(
      id: json['id'],
      userId: json['userId'] ?? '',
      imageBase64: json['imageBase64'] ?? '',
      fileName: json['fileName'] ?? '',
      uploadDate: DateTime.parse(
        json['uploadDate'] ?? DateTime.now().toIso8601String(),
      ),
      status: json['status'] ?? 'pending',
      remarks: json['remarks'],
    );
  }

  FeeChallanModel copyWith({
    String? id,
    String? userId,
    String? imageBase64,
    String? fileName,
    DateTime? uploadDate,
    String? status,
    String? remarks,
  }) {
    return FeeChallanModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      imageBase64: imageBase64 ?? this.imageBase64,
      fileName: fileName ?? this.fileName,
      uploadDate: uploadDate ?? this.uploadDate,
      status: status ?? this.status,
      remarks: remarks ?? this.remarks,
    );
  }
}
