class ChatMessageModel {
  final String id;
  final String caseId;
  final String senderId;
  final String receiverId;
  final String message;
  final String? attachmentPath;
  final bool isRead;
  final DateTime? createdAt;

  ChatMessageModel({
    required this.id,
    required this.caseId,
    required this.senderId,
    required this.receiverId,
    required this.message,
    this.attachmentPath,
    required this.isRead,
    this.createdAt,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json['id'] as String,
      caseId: json['case_id'] as String,
      senderId: json['sender_id'] as String,
      receiverId: json['receiver_id'] as String,
      message: json['message'] as String,
      attachmentPath: json['attachment_path'] as String?,
      isRead: json['is_read'] as bool? ?? false,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'case_id': caseId,
      'sender_id': senderId,
      'receiver_id': receiverId,
      'message': message,
      'attachment_path': attachmentPath,
      'is_read': isRead,
    };
  }

  bool get isAI => senderId == 'ai';
  String get text => message;
  DateTime get timestamp => createdAt ?? DateTime.now();
}
