class HearingModel {
  final String id;
  final String caseId;
  final DateTime hearingDate;
  final String hearingTime;
  final String? courtroomNumber;
  final String? judgeName;
  final String? hearingType;
  final String status;
  final String? notes;
  final DateTime? createdAt;

  HearingModel({
    required this.id,
    required this.caseId,
    required this.hearingDate,
    required this.hearingTime,
    this.courtroomNumber,
    this.judgeName,
    this.hearingType,
    required this.status,
    this.notes,
    this.createdAt,
  });

  factory HearingModel.fromJson(Map<String, dynamic> json) {
    return HearingModel(
      id: json['id'] as String,
      caseId: json['case_id'] as String,
      hearingDate: DateTime.parse(json['hearing_date']),
      hearingTime: json['hearing_time'] as String,
      courtroomNumber: json['courtroom_number'] as String?,
      judgeName: json['judge_name'] as String?,
      hearingType: json['hearing_type'] as String?,
      status: json['status'] as String? ?? 'Upcoming',
      notes: json['notes'] as String?,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'case_id': caseId,
      'hearing_date': "${hearingDate.year}-${hearingDate.month.toString().padLeft(2, '0')}-${hearingDate.day.toString().padLeft(2, '0')}",
      'hearing_time': hearingTime,
      'courtroom_number': courtroomNumber,
      'judge_name': judgeName,
      'hearing_type': hearingType,
      'status': status,
      'notes': notes,
    };
  }
}
