import 'profile_model.dart';

class ComplaintModel {
  final String id;
  final String userId;
  final String title;
  final String description;
  final String status; // pending, resolved, ignored
  final DateTime? createdAt;
  
  final ProfileModel? user;

  ComplaintModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.status,
    this.createdAt,
    this.user,
  });

  factory ComplaintModel.fromJson(Map<String, dynamic> json) {
    return ComplaintModel(
      id: json['id'],
      userId: json['user_id'],
      title: json['title'],
      description: json['description'],
      status: json['status'] ?? 'pending',
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      user: json['profiles'] != null ? ProfileModel.fromJson(json['profiles']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'description': description,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
