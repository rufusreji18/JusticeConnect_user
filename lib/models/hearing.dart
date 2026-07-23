class Hearing {
  final String hearingId;
  final String caseId;
  final String? clerkId;
  final DateTime hearingDate;
  final String hearingTime; // e.g. "10:00:00"
  final String courtroom;
  final String? judgeName;
  final String? proceedings;
  final String hearingStatus; // 'Scheduled', 'Completed', 'Adjourned', 'Cancelled'
  final DateTime? nextHearingDate;

  Hearing({
    required this.hearingId,
    required this.caseId,
    this.clerkId,
    required this.hearingDate,
    required this.hearingTime,
    required this.courtroom,
    this.judgeName,
    this.proceedings,
    required this.hearingStatus,
    this.nextHearingDate,
  });

  factory Hearing.fromJson(Map<String, dynamic> json) {
    return Hearing(
      hearingId: json['hearing_id'] as String,
      caseId: json['case_id'] as String,
      clerkId: json['clerk_id'] as String?,
      hearingDate: json['hearing_date'] != null ? DateTime.parse(json['hearing_date'] as String) : DateTime.now(),
      hearingTime: json['hearing_time'] as String? ?? '10:00 AM',
      courtroom: json['courtroom'] as String? ?? 'N/A',
      judgeName: json['judge_name'] as String?,
      proceedings: json['proceedings'] as String?,
      hearingStatus: json['hearing_status'] as String? ?? 'Scheduled',
      nextHearingDate: json['next_hearing_date'] != null ? DateTime.tryParse(json['next_hearing_date'] as String) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'hearing_id': hearingId,
      'case_id': caseId,
      'clerk_id': clerkId,
      'hearing_date': hearingDate.toIso8601String().substring(0, 10),
      'hearing_time': hearingTime,
      'courtroom': courtroom,
      'judge_name': judgeName,
      'proceedings': proceedings,
      'hearing_status': hearingStatus,
      'next_hearing_date': nextHearingDate?.toIso8601String().substring(0, 10),
    };
  }
}
