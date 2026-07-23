class Appointment {
  final String appointmentId;
  final String userId;
  final String lawyerId;
  final String? caseId;
  final DateTime appointmentDate;
  final String appointmentTime;
  final String meetingType; // 'Online', 'Offline'
  final String? meetingLink;
  final String status; // 'Pending', 'Confirmed', 'Cancelled', 'Completed'
  final String? cancellationReason;

  // Joined fields for display
  final String? lawyerName;
  final String? lawyerPhoto;
  final String? caseTitle;

  Appointment({
    required this.appointmentId,
    required this.userId,
    required this.lawyerId,
    this.caseId,
    required this.appointmentDate,
    required this.appointmentTime,
    required this.meetingType,
    this.meetingLink,
    required this.status,
    this.cancellationReason,
    this.lawyerName,
    this.lawyerPhoto,
    this.caseTitle,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    final lawyerProfile = json['lawyer_profile'] as Map<String, dynamic>?;
    final lawyerUser = lawyerProfile != null ? lawyerProfile['users'] as Map<String, dynamic>? : null;
    final name = lawyerUser != null ? lawyerUser['full_name'] as String? : json['lawyer_name'] as String?;
    final photo = lawyerUser != null ? lawyerUser['profile_photo'] as String? : json['lawyer_photo'] as String?;

    return Appointment(
      appointmentId: json['appointment_id'] as String,
      userId: json['user_id'] as String,
      lawyerId: json['lawyer_id'] as String,
      caseId: json['case_id'] as String?,
      appointmentDate: json['appointment_date'] != null
          ? DateTime.parse(json['appointment_date'] as String)
          : DateTime.now(),
      appointmentTime: json['appointment_time'] as String? ?? '',
      meetingType: json['meeting_type'] as String? ?? 'Online',
      meetingLink: json['meeting_link'] as String?,
      status: json['status'] as String? ?? 'Pending',
      cancellationReason: json['cancellation_reason'] as String?,
      lawyerName: name,
      lawyerPhoto: photo,
      caseTitle: json['cases'] != null ? json['cases']['case_title'] as String? : json['case_title'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'appointment_id': appointmentId,
      'user_id': userId,
      'lawyer_id': lawyerId,
      'case_id': caseId,
      'appointment_date': appointmentDate.toIso8601String().substring(0, 10),
      'appointment_time': appointmentTime,
      'meeting_type': meetingType,
      'meeting_link': meetingLink,
      'status': status,
      'cancellation_reason': cancellationReason,
    };
  }
}
