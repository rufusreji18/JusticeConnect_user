import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF0F2C59); // Deep Navy
  static const Color secondary = Color(0xFF1E56A0); // Royal Blue
  static const Color background = Color(0xFFF8F9FA); // Very Light Gray
  static const Color cardColor = Colors.white;
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF757575);
  
  static const Color success = Color(0xFF28A745);
  static const Color warning = Color(0xFFFFC107);
  static const Color error = Color(0xFFDC3545);
  static const Color pending = Color(0xFFFD7E14);
}

class AppConstants {
  static const double defaultPadding = 16.0;
  static const double defaultRadius = 12.0;

  static const String termsText = '''
Welcome to JusticeConnect. By accessing or using our platform, you agree to be bound by these Terms and Conditions.

1. Services Provided: JusticeConnect connects users with legal professionals, manages case documents, schedules consultations, and provides informational AI assistance.
2. Not Legal Advice: Automated AI assistance is provided for general guidance only and does not constitute formal legal representation.
3. User Conduct: You agree to provide accurate information and refrain from submitting fraudulent or unauthorized legal documents.
4. Confidentiality: Attorney-client privileged communications are respected in accordance with professional legal ethics.
''';

  static const String privacyPolicyText = '''
Your privacy is critically important to us at JusticeConnect.

1. Data Collection: We collect information provided during registration, case registration, and document uploads.
2. Data Usage: Your information is strictly used to match you with advocates and coordinate your hearings and appointments.
3. Security: All sensitive case documents and chats are stored with encryption and accessible only by authorized participants.
4. Third-Party Sharing: We never sell your personal data to third parties.
''';
}
