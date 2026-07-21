import 'profile_model.dart';

class MessageModel {
  final String id;
  final String caseId;
  final String senderId;
  final String content;
  final DateTime? createdAt;
  
  final ProfileModel? sender;

  MessageModel({
    required this.id,
    required this.caseId,
    required this.senderId,
    required this.content,
    this.createdAt,
    this.sender,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'],
      caseId: json['case_id'],
      senderId: json['sender_id'],
      content: json['content'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      sender: json['profiles'] != null ? ProfileModel.fromJson(json['profiles']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'case_id': caseId,
      'sender_id': senderId,
      'content': content,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
