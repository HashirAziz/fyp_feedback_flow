class ViewFeedback {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String feedbackText;
  final String feedbackType;
  final String route;
  final String sentiment;
  final String userEmail;
  final String userId;
  final String userName;
  final String userType;

  ViewFeedback({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.feedbackText,
    required this.feedbackType,
    required this.route,
    required this.sentiment,
    required this.userEmail,
    required this.userId,
    required this.userName,
    required this.userType,
  });

  factory ViewFeedback.fromMap(Map<String, dynamic> map, String id) {
    return ViewFeedback(
      id: id,
      createdAt: _parseDate(map['createdAt']),
      updatedAt: _parseDate(map['updatedAt']),
      feedbackText: map['feedbackText'] ?? '',
      feedbackType: map['feedbackType'] ?? '',
      route: map['route'] ?? '',
      sentiment: map['sentiment'] ?? '',
      userEmail: map['userEmail'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      userType: map['userType'] ?? '',
    );
  }

  static DateTime _parseDate(dynamic date) {
    if (date is DateTime) return date;
    if (date is String) {
      try {
        return DateTime.parse(date);
      } catch (e) {
        return DateTime.now();
      }
    }
    return DateTime.now();
  }

  Map<String, dynamic> toMap() {
    return {
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'feedbackText': feedbackText,
      'feedbackType': feedbackType,
      'route': route,
      'sentiment': sentiment,
      'userEmail': userEmail,
      'userId': userId,
      'userName': userName,
      'userType': userType,
    };
  }
}
