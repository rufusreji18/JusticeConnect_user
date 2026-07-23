class ChatMessage {
  final String messageId;
  final String senderId;
  final String receiverId;
  final String caseId;
  final String? message;
  final String? fileAttachment;
  final DateTime sentTime;
  final String messageStatus; // 'sent', 'delivered', 'read'

  ChatMessage({
    required this.messageId,
    required this.senderId,
    required this.receiverId,
    required this.caseId,
    this.message,
    this.fileAttachment,
    required this.sentTime,
    required this.messageStatus,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      messageId: json['message_id'] as String,
      senderId: json['sender_id'] as String,
      receiverId: json['receiver_id'] as String,
      caseId: json['case_id'] as String,
      message: json['message'] as String?,
      fileAttachment: json['file_attachment'] as String?,
      sentTime: json['sent_time'] != null ? DateTime.parse(json['sent_time'] as String) : DateTime.now(),
      messageStatus: json['message_status'] as String? ?? 'sent',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message_id': messageId,
      'sender_id': senderId,
      'receiver_id': receiverId,
      'case_id': caseId,
      'message': message,
      'file_attachment': fileAttachment,
      'sent_time': sentTime.toIso8601String(),
      'message_status': messageStatus,
    };
  }

  bool get isMedia => fileAttachment != null && fileAttachment!.isNotEmpty;
}
