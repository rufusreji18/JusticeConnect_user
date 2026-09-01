import 'user_model.dart';

class LawyerModel {
  final String id;
  final String userId;
  final String? barCouncilNumber;
  final String? specialization;
  final int experienceYears;
  final double consultationFee;
  final String? location;
  final double rating;
  final int totalReviews;
  final String verificationStatus;
  final String? bio;
  final String? languages;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  
  // Joined from user table
  final UserModel? userProfile;

  LawyerModel({
    required this.id,
    required this.userId,
    this.barCouncilNumber,
    this.specialization,
    required this.experienceYears,
    required this.consultationFee,
    this.location,
    required this.rating,
    required this.totalReviews,
    required this.verificationStatus,
    this.bio,
    this.languages,
    this.createdAt,
    this.updatedAt,
    this.userProfile,
  });

  factory LawyerModel.fromJson(Map<String, dynamic> json) {
    return LawyerModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      barCouncilNumber: json['bar_council_number'] as String?,
      specialization: json['specialization'] as String?,
      experienceYears: json['experience_years'] as int? ?? 0,
      consultationFee: (json['consultation_fee'] as num?)?.toDouble() ?? 0.0,
      location: json['location'] as String?,
      rating: (json['rating'] as num?)?.toDouble() ?? 5.0,
      totalReviews: json['total_reviews'] as int? ?? 0,
      verificationStatus: json['verification_status'] as String? ?? 'Pending',
      bio: json['bio'] as String?,
      languages: json['languages'] as String?,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
      userProfile: json['users'] != null ? UserModel.fromJson(json['users']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'bar_council_number': barCouncilNumber,
      'specialization': specialization,
      'experience_years': experienceYears,
      'consultation_fee': consultationFee,
      'location': location,
      'verification_status': verificationStatus,
      'bio': bio,
      'languages': languages,
    };
  }
}
