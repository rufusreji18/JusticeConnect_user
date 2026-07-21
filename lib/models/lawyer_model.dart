import 'profile_model.dart';

class LawyerModel {
  final String id;
  final String barCouncilNumber;
  final int experienceYears;
  final String? specialization;
  final bool isVerified;
  final String? certificateUrl;
  
  // Can optionally hold the profile info
  final ProfileModel? profile;

  LawyerModel({
    required this.id,
    required this.barCouncilNumber,
    required this.experienceYears,
    this.specialization,
    this.isVerified = false,
    this.certificateUrl,
    this.profile,
  });

  factory LawyerModel.fromJson(Map<String, dynamic> json) {
    return LawyerModel(
      id: json['id'],
      barCouncilNumber: json['bar_council_number'],
      experienceYears: json['experience_years'],
      specialization: json['specialization'],
      isVerified: json['is_verified'] ?? false,
      certificateUrl: json['certificate_url'],
      profile: json['profiles'] != null ? ProfileModel.fromJson(json['profiles']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bar_council_number': barCouncilNumber,
      'experience_years': experienceYears,
      'specialization': specialization,
      'is_verified': isVerified,
      'certificate_url': certificateUrl,
    };
  }
}
