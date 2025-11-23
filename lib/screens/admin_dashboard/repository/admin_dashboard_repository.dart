import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/admin_dashboard_model.dart';

class AdminDashboardRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<DashboardStats> getDashboardStats() async {
    try {
      final feedbacksSnapshot = await _firestore.collection('feedback').get();
      final usersSnapshot = await _firestore.collection('users').get();

      final feedbacks = feedbacksSnapshot.docs;
      final users = usersSnapshot.docs;

      // Basic counts
      int positiveCount = 0;
      int negativeCount = 0;
      int neutralCount = 0;
      final Map<String, int> routeCount = {};
      final Map<String, int> typeCount = {};
      final Map<String, int> userTypeCount = {};
      final Map<String, int> dailyCount = {};

      // Detailed statistics
      final Map<String, RouteStats> routeWiseStats = {};
      final Map<String, UserTypeStats> userTypeWiseStats = {};
      final Map<String, FeedbackTypeStats> feedbackTypeWiseStats = {};

      // Temporary storage for detailed data
      final Map<String, Map<String, int>> routeSentimentCount = {};
      final Map<String, Map<String, Map<String, int>>>
      userTypeRouteSentimentCount = {};
      final Map<String, Map<String, Map<String, int>>>
      feedbackTypeRouteUserCount = {};

      for (final doc in feedbacks) {
        final data = doc.data() as Map<String, dynamic>? ?? {};

        final sentiment =
            data['sentiment']?.toString().toLowerCase() ?? 'neutral';
        final route = data['route']?.toString() ?? 'Unknown';
        final feedbackType = data['feedbackType']?.toString() ?? 'text';
        final userType = data['userType']?.toString() ?? 'student';

        // Basic sentiment count
        switch (sentiment) {
          case 'positive':
            positiveCount++;
            break;
          case 'negative':
            negativeCount++;
            break;
          default:
            neutralCount++;
        }

        // Route count
        routeCount[route] = (routeCount[route] ?? 0) + 1;

        // Feedback type count
        typeCount[feedbackType] = (typeCount[feedbackType] ?? 0) + 1;

        // User type count
        userTypeCount[userType] = (userTypeCount[userType] ?? 0) + 1;

        // Route-wise sentiment tracking
        if (!routeSentimentCount.containsKey(route)) {
          routeSentimentCount[route] = {
            'positive': 0,
            'negative': 0,
            'neutral': 0,
          };
        }
        routeSentimentCount[route]![sentiment] =
            (routeSentimentCount[route]![sentiment] ?? 0) + 1;

        // UserType-wise route sentiment tracking
        if (!userTypeRouteSentimentCount.containsKey(userType)) {
          userTypeRouteSentimentCount[userType] = {};
        }
        if (!userTypeRouteSentimentCount[userType]!.containsKey(route)) {
          userTypeRouteSentimentCount[userType]![route] = {
            'positive': 0,
            'negative': 0,
            'neutral': 0,
          };
        }
        userTypeRouteSentimentCount[userType]![route]![sentiment] =
            (userTypeRouteSentimentCount[userType]![route]![sentiment] ?? 0) +
            1;

        // FeedbackType-wise route user tracking
        if (!feedbackTypeRouteUserCount.containsKey(feedbackType)) {
          feedbackTypeRouteUserCount[feedbackType] = {};
        }
        if (!feedbackTypeRouteUserCount[feedbackType]!.containsKey(route)) {
          feedbackTypeRouteUserCount[feedbackType]![route] = {
            'positive': 0,
            'negative': 0,
            'neutral': 0,
          };
        }
        feedbackTypeRouteUserCount[feedbackType]![route]![sentiment] =
            (feedbackTypeRouteUserCount[feedbackType]![route]![sentiment] ??
                0) +
            1;

        // Daily count
        final createdAt = data['createdAt'];
        if (createdAt != null) {
          DateTime date;
          if (createdAt is Timestamp) {
            date = createdAt.toDate();
          } else if (createdAt is DateTime) {
            date = createdAt;
          } else {
            date = DateTime.now();
          }
          final dayKey = '${date.day}/${date.month}';
          dailyCount[dayKey] = (dailyCount[dayKey] ?? 0) + 1;
        }
      }

      // Create RouteStats objects
      routeSentimentCount.forEach((route, sentiments) {
        routeWiseStats[route] = RouteStats(
          routeName: route,
          totalFeedbacks: sentiments.values.reduce((a, b) => a + b),
          positiveCount: sentiments['positive'] ?? 0,
          negativeCount: sentiments['negative'] ?? 0,
          neutralCount: sentiments['neutral'] ?? 0,
        );
      });

      // Create UserTypeStats objects
      userTypeRouteSentimentCount.forEach((userType, routeData) {
        int totalForUserType = 0;
        int positiveForUserType = 0;
        int negativeForUserType = 0;
        int neutralForUserType = 0;
        final Map<String, int> routeWiseCount = {};

        routeData.forEach((route, sentiments) {
          final total = sentiments.values.reduce((a, b) => a + b);
          totalForUserType += total;
          positiveForUserType += sentiments['positive'] ?? 0;
          negativeForUserType += sentiments['negative'] ?? 0;
          neutralForUserType += sentiments['neutral'] ?? 0;
          routeWiseCount[route] = total;
        });

        userTypeWiseStats[userType] = UserTypeStats(
          userType: userType,
          totalFeedbacks: totalForUserType,
          routeWiseSentiments: routeWiseCount,
          positiveCount: positiveForUserType,
          negativeCount: negativeForUserType,
          neutralCount: neutralForUserType,
        );
      });

      // Create FeedbackTypeStats objects
      feedbackTypeRouteUserCount.forEach((feedbackType, routeData) {
        int totalForFeedbackType = 0;
        final Map<String, Map<String, int>> routeStats = {};

        routeData.forEach((route, sentiments) {
          final total = sentiments.values.reduce((a, b) => a + b);
          totalForFeedbackType += total;
          routeStats[route] = {...sentiments};
        });

        feedbackTypeWiseStats[feedbackType] = FeedbackTypeStats(
          feedbackType: feedbackType,
          totalFeedbacks: totalForFeedbackType,
          routeUserWiseStats: routeStats,
        );
      });

      return DashboardStats(
        totalFeedbacks: feedbacks.length,
        positiveFeedbacks: positiveCount,
        negativeFeedbacks: negativeCount,
        neutralFeedbacks: neutralCount,
        totalUsers: users.length,
        feedbacksByRoute: routeCount,
        feedbacksByType: typeCount,
        feedbacksByUserType: userTypeCount,
        dailyFeedbacks: dailyCount,
        routeWiseStats: routeWiseStats,
        userTypeWiseStats: userTypeWiseStats,
        feedbackTypeWiseStats: feedbackTypeWiseStats,
      );
    } catch (e) {
      throw Exception('Error fetching dashboard stats: $e');
    }
  }
}
