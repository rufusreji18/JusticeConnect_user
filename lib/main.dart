import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'config/supabase_config.dart';
import 'theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/case_provider.dart';
import 'providers/lawyer_provider.dart';
import 'providers/appointment_provider.dart';
import 'providers/chat_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/document_provider.dart';
import 'providers/hearing_provider.dart';
import 'providers/payment_provider.dart';
import 'providers/ai_query_provider.dart';
import 'providers/feedback_provider.dart';
import 'providers/complaint_provider.dart';

import 'screens/splash/splash_screen.dart';
import 'screens/onboarding/welcome_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/auth/email_verification_screen.dart';
import 'screens/home/main_wrapper.dart';
import 'screens/notifications/notifications_screen.dart';
import 'screens/lawyers/lawyer_directory_screen.dart';
import 'screens/lawyers/lawyer_profile_screen.dart';
import 'screens/cases/register_case_screen.dart';
import 'screens/cases/case_details_screen.dart';
import 'screens/appointments/book_appointment_screen.dart';
import 'screens/appointments/mock_payment_screen.dart';
import 'screens/appointments/appointment_confirmation_screen.dart';
import 'screens/chat/chat_room_screen.dart';
import 'screens/profile/edit_profile_screen.dart';
import 'screens/support/feedback_screen.dart';
import 'screens/support/complaints_screen.dart';
import 'screens/support/help_support_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.initialize();
  runApp(const JusticeConnectApp());
}

class JusticeConnectApp extends StatelessWidget {
  const JusticeConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CaseProvider()),
        ChangeNotifierProvider(create: (_) => LawyerProvider()),
        ChangeNotifierProvider(create: (_) => AppointmentProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => DocumentProvider()),
        ChangeNotifierProvider(create: (_) => HearingProvider()),
        ChangeNotifierProvider(create: (_) => PaymentProvider()),
        ChangeNotifierProvider(create: (_) => AIQueryProvider()),
        ChangeNotifierProvider(create: (_) => FeedbackProvider()),
        ChangeNotifierProvider(create: (_) => ComplaintProvider()),
      ],
      child: MaterialApp(
        title: 'JusticeConnect',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashScreen(),
          '/welcome': (context) => const WelcomeScreen(),
          '/login': (context) => const LoginScreen(),
          '/signup': (context) => const SignupScreen(),
          '/email_verify': (context) => const EmailVerificationScreen(),
          '/home': (context) => const MainWrapper(),
          '/notifications': (context) => const NotificationsScreen(),
          '/lawyers': (context) => const LawyerDirectoryScreen(),
          '/lawyer_profile': (context) => const LawyerProfileScreen(),
          '/register_case': (context) => const RegisterCaseScreen(),
          '/case_details': (context) => const CaseDetailsScreen(),
          '/book_appointment': (context) => const BookAppointmentScreen(),
          '/mock_payment': (context) => const MockPaymentScreen(),
          '/appointment_confirmation': (context) => const AppointmentConfirmationScreen(),
          '/chat_room': (context) => const ChatRoomScreen(),
          '/edit_profile': (context) => const EditProfileScreen(),
          '/feedback': (context) => const FeedbackScreen(),
          '/complaints': (context) => const ComplaintScreen(),
          '/help_support': (context) => const HelpSupportScreen(),
        },
      ),
    );
  }
}
