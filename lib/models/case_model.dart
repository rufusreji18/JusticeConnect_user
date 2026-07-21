import 'profile_model.dart';
import 'lawyer_model.dart';

class CaseModel {
  final String id;
  final String title;
  final String description;
  final String userId;
  final String? lawyerId;
  final String status; // pending, active, closed, dismissed
  final DateTime? createdAt;
  
  final ProfileModel? user;
  final LawyerModel? lawyer;

  CaseModel({
    required this.id,
    required this.title,
    required this.description,
    required this.userId,
    this.lawyerId,
    required this.status,
    this.createdAt,
    this.user,
    this.lawyer,
  });

  factory CaseModel.fromJson(Map<String, dynamic> json) {
    return CaseModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      userId: json['user_id'],
      lawyerId: json['lawyer_id'],
      status: json['status'] ?? 'pending',
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      user: json['profiles'] != null ? ProfileModel.fromJson(json['profiles']) : null,
      lawyer: json['lawyers'] != null ? LawyerModel.fromJson(json['lawyers']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'user_id': userId,
      'lawyer_id': lawyerId,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
