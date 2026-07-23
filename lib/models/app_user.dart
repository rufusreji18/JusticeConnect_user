class AppUser {
  final String userId;
  final String fullName;
  final String email;
  final String? phone;
  final String? gender;
  final DateTime? dob;
  final String? address;
  final String? profilePhoto;
  final String role;
  final String accountStatus;
  final bool emailVerified;
  final DateTime? lastLogin;
  final DateTime createdAt;

  AppUser({
    required this.userId,
    required this.fullName,
    required this.email,
    this.phone,
    this.gender,
    this.dob,
    this.address,
    this.profilePhoto,
    required this.role,
    required this.accountStatus,
    required this.emailVerified,
    this.lastLogin,
    required this.createdAt,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      userId: json['user_id'] as String,
      fullName: json['full_name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String?,
      gender: json['gender'] as String?,
      dob: json['dob'] != null ? DateTime.tryParse(json['dob'] as String) : null,
      address: json['address'] as String?,
      profilePhoto: json['profile_photo'] as String?,
      role: json['role'] as String? ?? 'User',
      accountStatus: json['account_status'] as String? ?? 'Active',
      emailVerified: json['email_verified'] as bool? ?? false,
      lastLogin: json['last_login'] != null ? DateTime.tryParse(json['last_login'] as String) : null,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'gender': gender,
      'dob': dob?.toIso8601String().substring(0, 10), // Date-only representation
      'address': address,
      'profile_photo': profilePhoto,
      'role': role,
      'account_status': accountStatus,
      'email_verified': emailVerified,
      'last_login': lastLogin?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  AppUser copyWith({
    String? fullName,
    String? phone,
    String? gender,
    DateTime? dob,
    String? address,
    String? profilePhoto,
    String? accountStatus,
    bool? emailVerified,
    DateTime? lastLogin,
  }) {
    return AppUser(
      userId: userId,
      fullName: fullName ?? this.fullName,
      email: email,
      phone: phone ?? this.phone,
      gender: gender ?? this.gender,
      dob: dob ?? this.dob,
      address: address ?? this.address,
      profilePhoto: profilePhoto ?? this.profilePhoto,
      role: role,
      accountStatus: accountStatus ?? this.accountStatus,
      emailVerified: emailVerified ?? this.emailVerified,
      lastLogin: lastLogin ?? this.lastLogin,
      createdAt: createdAt,
    );
  }
}
