import 'profile_model.dart';

class BenchClerkModel {
  final String id;
  final String courtNumber;
  final bool isVerified;
  final String? documentUrl;
  
  final ProfileModel? profile;

  BenchClerkModel({
    required this.id,
    required this.courtNumber,
    this.isVerified = false,
    this.documentUrl,
    this.profile,
  });

  factory BenchClerkModel.fromJson(Map<String, dynamic> json) {
    return BenchClerkModel(
      id: json['id'],
      courtNumber: json['court_number'],
      isVerified: json['is_verified'] ?? false,
      documentUrl: json['document_url'],
      profile: json['profiles'] != null ? ProfileModel.fromJson(json['profiles']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'court_number': courtNumber,
      'is_verified': isVerified,
      'document_url': documentUrl,
    };
  }
}
