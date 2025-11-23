class DashboardStats {
  final int totalFeedbacks;
  final int positiveFeedbacks;
  final int negativeFeedbacks;
  final int neutralFeedbacks;
  final int totalUsers;
  final Map<String, int> feedbacksByRoute;
  final Map<String, int> feedbacksByType;
  final Map<String, int> feedbacksByUserType;
  final Map<String, int> dailyFeedbacks;
  final Map<String, RouteStats> routeWiseStats;
  final Map<String, UserTypeStats> userTypeWiseStats;
  final Map<String, FeedbackTypeStats> feedbackTypeWiseStats;

  DashboardStats({
    required this.totalFeedbacks,
    required this.positiveFeedbacks,
    required this.negativeFeedbacks,
    required this.neutralFeedbacks,
    required this.totalUsers,
    required this.feedbacksByRoute,
    required this.feedbacksByType,
    required this.feedbacksByUserType,
    required this.dailyFeedbacks,
    required this.routeWiseStats,
    required this.userTypeWiseStats,
    required this.feedbackTypeWiseStats,
  });
}

class RouteStats {
  final String routeName;
  final int totalFeedbacks;
  final int positiveCount;
  final int negativeCount;
  final int neutralCount;

  RouteStats({
    required this.routeName,
    required this.totalFeedbacks,
    required this.positiveCount,
    required this.negativeCount,
    required this.neutralCount,
  });
}

class UserTypeStats {
  final String userType;
  final int totalFeedbacks;
  final Map<String, int> routeWiseSentiments; // {route: count}
  final int positiveCount;
  final int negativeCount;
  final int neutralCount;

  UserTypeStats({
    required this.userType,
    required this.totalFeedbacks,
    required this.routeWiseSentiments,
    required this.positiveCount,
    required this.negativeCount,
    required this.neutralCount,
  });
}

class FeedbackTypeStats {
  final String feedbackType;
  final int totalFeedbacks;
  final Map<String, Map<String, int>>
  routeUserWiseStats; // {route: {sentiment: count}}

  FeedbackTypeStats({
    required this.feedbackType,
    required this.totalFeedbacks,
    required this.routeUserWiseStats,
  });
}
