import '../../../../core/network/api_client.dart';
import '../bloc/notification_bloc.dart';

class NotificationResult {
  final bool isSuccess;
  final String? message;
  final List<NotificationModel>? notifications;
  final int? totalCount;
  final int? unreadCount;

  NotificationResult({
    required this.isSuccess,
    this.message,
    this.notifications,
    this.totalCount,
    this.unreadCount,
  });
}

class NotificationRepository {
  final ApiClient _apiClient;

  NotificationRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  Future<NotificationResult> getNotifications({
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/api/v1/notifications',
        queryParameters: {
          'page': page,
          'pageSize': pageSize,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data!;
        final notificationsList = (data['notifications'] ?? [])
            .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
            .toList();

        return NotificationResult(
          isSuccess: true,
          notifications: notificationsList,
          totalCount: data['totalCount'] ?? data['total_count'] ?? notificationsList.length,
          unreadCount: data['unreadCount'] ?? data['unread_count'] ?? 0,
        );
      }

      return NotificationResult(
        isSuccess: false,
        message: response.data?['message'] ?? 'Failed to load notifications',
      );
    } catch (e) {
      return NotificationResult(isSuccess: false, message: e.toString());
    }
  }

  Future<NotificationResult> markAsRead(String notificationId) async {
    try {
      final response = await _apiClient.put<Map<String, dynamic>>(
        '/api/v1/notifications/$notificationId/read',
      );

      return NotificationResult(
        isSuccess: response.statusCode == 200,
        message: response.data?['message'],
      );
    } catch (e) {
      return NotificationResult(isSuccess: false, message: e.toString());
    }
  }

  Future<NotificationResult> markAllAsRead() async {
    try {
      final response = await _apiClient.put<Map<String, dynamic>>(
        '/api/v1/notifications/read-all',
      );

      return NotificationResult(
        isSuccess: response.statusCode == 200,
        message: response.data?['message'],
      );
    } catch (e) {
      return NotificationResult(isSuccess: false, message: e.toString());
    }
  }
}