class Lawyer {
  final String lawyerId;
  final String userId;
  final String barCouncilNo;
  final List<String> specialization;
  final int experience;
  final String? qualification;
  final double consultationFee;
  final String? officeAddress;
  final String? city;
  final String? state;
  final String availabilityStatus; // 'Available', 'Unavailable'
  final String verificationStatus; // 'Pending', 'Verified', 'Rejected'
  final double rating;

  // Joined properties from USERS table
  final String? fullName;
  final String? profilePhoto;

  Lawyer({
    required this.lawyerId,
    required this.userId,
    required this.barCouncilNo,
    required this.specialization,
    required this.experience,
    this.qualification,
    required this.consultationFee,
    this.officeAddress,
    this.city,
    this.state,
    required this.availabilityStatus,
    required this.verificationStatus,
    required this.rating,
    this.fullName,
    this.profilePhoto,
  });

  factory Lawyer.fromJson(Map<String, dynamic> json) {
    // If the json has nested 'users' or joined fields at top level
    final userJson = json['users'] as Map<String, dynamic>?;
    final name = userJson != null ? userJson['full_name'] as String? : json['full_name'] as String?;
    final photo = userJson != null ? userJson['profile_photo'] as String? : json['profile_photo'] as String?;

    return Lawyer(
      lawyerId: json['lawyer_id'] as String,
      userId: json['user_id'] as String,
      barCouncilNo: json['bar_council_no'] as String? ?? '',
      specialization: json['specialization'] != null
          ? List<String>.from(json['specialization'] as List)
          : [],
      experience: json['experience'] as int? ?? 0,
      qualification: json['qualification'] as String?,
      consultationFee: (json['consultation_fee'] as num? ?? 0.0).toDouble(),
      officeAddress: json['office_address'] as String?,
      city: json['city'] as String?,
      state: json['state'] as String?,
      availabilityStatus: json['availability_status'] as String? ?? 'Available',
      verificationStatus: json['verification_status'] as String? ?? 'Pending',
      rating: (json['rating'] as num? ?? 5.0).toDouble(),
      fullName: name,
      profilePhoto: photo,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'lawyer_id': lawyerId,
      'user_id': userId,
      'bar_council_no': barCouncilNo,
      'specialization': specialization,
      'experience': experience,
      'qualification': qualification,
      'consultation_fee': consultationFee,
      'office_address': officeAddress,
      'city': city,
      'state': state,
      'availability_status': availabilityStatus,
      'verification_status': verificationStatus,
      'rating': rating,
    };
  }
}
