import 'user_model.dart';

class AppointmentModel {
  final String id;
  final String userId;
  final String lawyerId;
  final DateTime appointmentDate;
  final String appointmentTime;
  final String appointmentType;
  final String? meetingLink;
  final double consultationFee;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  
  final UserModel? lawyer;

  AppointmentModel({
    required this.id,
    required this.userId,
    required this.lawyerId,
    required this.appointmentDate,
    required this.appointmentTime,
    required this.appointmentType,
    this.meetingLink,
    required this.consultationFee,
    required this.status,
    this.createdAt,
    this.updatedAt,
    this.lawyer,
  });

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    UserModel? lawyerData;
    if (json['lawyer'] != null) {
      lawyerData = UserModel.fromJson(json['lawyer']);
    } else if (json['users'] != null) {
      lawyerData = UserModel.fromJson(json['users']);
    }

    return AppointmentModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      lawyerId: json['lawyer_id'] as String,
      appointmentDate: DateTime.parse(json['appointment_date']),
      appointmentTime: json['appointment_time'] as String,
      appointmentType: json['appointment_type'] as String? ?? 'Online',
      meetingLink: json['meeting_link'] as String?,
      consultationFee: (json['consultation_fee'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? 'Pending',
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
      lawyer: lawyerData,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'lawyer_id': lawyerId,
      'appointment_date': "${appointmentDate.year}-${appointmentDate.month.toString().padLeft(2, '0')}-${appointmentDate.day.toString().padLeft(2, '0')}",
      'appointment_time': appointmentTime,
      'appointment_type': appointmentType,
      'meeting_link': meetingLink,
      'consultation_fee': consultationFee,
      'status': status,
    };
  }
}
