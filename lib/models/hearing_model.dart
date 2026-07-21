import 'case_model.dart';
import 'bench_clerk_model.dart';

class HearingModel {
  final String id;
  final String caseId;
  final String benchClerkId;
  final DateTime hearingDate;
  final String courtNumber;
  final String status; // scheduled, completed, cancelled
  final DateTime? createdAt;
  
  final CaseModel? caseDetails;
  final BenchClerkModel? benchClerk;

  HearingModel({
    required this.id,
    required this.caseId,
    required this.benchClerkId,
    required this.hearingDate,
    required this.courtNumber,
    required this.status,
    this.createdAt,
    this.caseDetails,
    this.benchClerk,
  });

  factory HearingModel.fromJson(Map<String, dynamic> json) {
    return HearingModel(
      id: json['id'],
      caseId: json['case_id'],
      benchClerkId: json['bench_clerk_id'],
      hearingDate: DateTime.parse(json['hearing_date']),
      courtNumber: json['court_number'],
      status: json['status'] ?? 'scheduled',
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      caseDetails: json['cases'] != null ? CaseModel.fromJson(json['cases']) : null,
      benchClerk: json['bench_clerks'] != null ? BenchClerkModel.fromJson(json['bench_clerks']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'case_id': caseId,
      'bench_clerk_id': benchClerkId,
      'hearing_date': hearingDate.toIso8601String(),
      'court_number': courtNumber,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
