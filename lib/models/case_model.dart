import 'user_model.dart';

class CaseModel {
  final String id;
  final String userId;
  final String? lawyerId;
  final String caseTitle;
  final String caseId; // Human readable
  final String category;
  final String? description;
  final String priority;
  final String status;
  final String? oppositeParty;
  final String? location;
  final DateTime? registeredDate;
  final DateTime? updatedAt;
  
  final UserModel? lawyer;

  CaseModel({
    required this.id,
    required this.userId,
    this.lawyerId,
    required this.caseTitle,
    required this.caseId,
    required this.category,
    this.description,
    required this.priority,
    required this.status,
    this.oppositeParty,
    this.location,
    this.registeredDate,
    this.updatedAt,
    this.lawyer,
  });

  factory CaseModel.fromJson(Map<String, dynamic> json) {
    UserModel? lawyerData;
    if (json['lawyer'] != null) {
      lawyerData = UserModel.fromJson(json['lawyer']);
    } else if (json['users'] != null) {
      lawyerData = UserModel.fromJson(json['users']);
    }

    return CaseModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      lawyerId: json['lawyer_id'] as String?,
      caseTitle: json['case_title'] as String,
      caseId: json['case_id'] as String,
      category: json['category'] as String,
      description: json['description'] as String?,
      priority: json['priority'] as String? ?? 'Medium',
      status: json['status'] as String? ?? 'Pending',
      oppositeParty: json['opposite_party'] as String?,
      location: json['location'] as String?,
      registeredDate: json['registered_date'] != null ? DateTime.parse(json['registered_date']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
      lawyer: lawyerData,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) 'id': id,
      'user_id': userId,
      'lawyer_id': lawyerId,
      'case_title': caseTitle,
      'case_id': caseId,
      'category': category,
      'description': description,
      'priority': priority,
      'status': status,
      'opposite_party': oppositeParty,
      'location': location,
    };
  }
}
