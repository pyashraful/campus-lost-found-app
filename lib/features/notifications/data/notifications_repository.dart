import '../../../core/network/api_client.dart';

class AppNotification {
  final String id;
  final String type;
  final String message;
  final String? reportId;
  final bool isRead;
  final DateTime createdAt;

  const AppNotification({
    required this.id,
    required this.type,
    required this.message,
    required this.isRead,
    required this.createdAt,
    this.reportId,
  });

  AppNotification asRead() => AppNotification(
    id: id,
    type: type,
    message: message,
    reportId: reportId,
    isRead: true,
    createdAt: createdAt,
  );

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id: json['id'].toString(),
        type: json['type'].toString(),
        message: json['message'].toString(),
        reportId: json['related_report_id']?.toString(),
        isRead: json['is_read'] == true,
        createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
      );
}

class NotificationsPage {
  final List<AppNotification> items;
  final int unread;

  const NotificationsPage(this.items, this.unread);
}

class NotificationsRepository {
  final ApiClient api;

  NotificationsRepository(this.api);

  Future<NotificationsPage> load() async {
    final json = await api.get(
      '/notifications',
      query: {'limit': 50},
    ) as Map<String, dynamic>;
    return NotificationsPage([
      for (final n in (json['items'] as List).cast<Map<String, dynamic>>())
        AppNotification.fromJson(n),
    ], json['unread_count'] as int? ?? 0);
  }

  Future<void> markRead(String id) => api.patch('/notifications/$id/read');

  Future<void> markAllRead() => api.post('/notifications/read-all');
}
