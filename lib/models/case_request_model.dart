import 'case_model.dart';
import 'lawyer_model.dart';

class CaseRequestModel {
  final String id;
  final String caseId;
  final String lawyerId;
  final String status; // pending, accepted, rejected
  final DateTime? createdAt;
  
  final CaseModel? caseDetails;
  final LawyerModel? lawyer;

  CaseRequestModel({
    required this.id,
    required this.caseId,
    required this.lawyerId,
    required this.status,
    this.createdAt,
    this.caseDetails,
    this.lawyer,
  });

  factory CaseRequestModel.fromJson(Map<String, dynamic> json) {
    return CaseRequestModel(
      id: json['id'],
      caseId: json['case_id'],
      lawyerId: json['lawyer_id'],
      status: json['status'] ?? 'pending',
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      caseDetails: json['cases'] != null ? CaseModel.fromJson(json['cases']) : null,
      lawyer: json['lawyers'] != null ? LawyerModel.fromJson(json['lawyers']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'case_id': caseId,
      'lawyer_id': lawyerId,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
