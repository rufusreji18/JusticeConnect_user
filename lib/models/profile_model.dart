class ProfileModel {
  final String id;
  final String email;
  final String role;
  final String fullName;
  final String? phoneNumber;
  final String? profileImageUrl;
  final DateTime? createdAt;

  ProfileModel({
    required this.id,
    required this.email,
    required this.role,
    required this.fullName,
    this.phoneNumber,
    this.profileImageUrl,
    this.createdAt,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'],
      email: json['email'],
      role: json['role'],
      fullName: json['full_name'],
      phoneNumber: json['phone_number'],
      profileImageUrl: json['profile_image_url'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'role': role,
      'full_name': fullName,
      'phone_number': phoneNumber,
      'profile_image_url': profileImageUrl,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
