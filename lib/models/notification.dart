class NotificationModel {
  final String notificationId;
  final String userId;
  final String? senderId;
  final String? relatedCaseId;
  final String title;
  final String message;
  final String notificationType; // 'Request', 'Chat', 'Hearing', 'Document', 'Payment', 'Appointment'
  final String status; // 'unread', 'read'
  final DateTime createdAt;

  NotificationModel({
    required this.notificationId,
    required this.userId,
    this.senderId,
    this.relatedCaseId,
    required this.title,
    required this.message,
    required this.notificationType,
    required this.status,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      notificationId: json['notification_id'] as String,
      userId: json['user_id'] as String,
      senderId: json['sender_id'] as String?,
      relatedCaseId: json['related_case_id'] as String?,
      title: json['title'] as String? ?? 'Notification',
      message: json['message'] as String? ?? '',
      notificationType: json['notification_type'] as String? ?? 'General',
      status: json['status'] as String? ?? 'unread',
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'notification_id': notificationId,
      'user_id': userId,
      'sender_id': senderId,
      'related_case_id': relatedCaseId,
      'title': title,
      'message': message,
      'notification_type': notificationType,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }

  bool get isUnread => status == 'unread';
}
