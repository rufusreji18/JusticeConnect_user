import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/constants.dart';
import 'core/env.dart';
import 'services/supabase_service.dart';
import 'services/notification_service.dart';
import 'models/lawyer.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/auth/welcome_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/auth/email_verification_screen.dart';
import 'screens/dashboard/bottom_nav_wrapper.dart';
import 'screens/dashboard/notification_center.dart';
import 'screens/lawyers/lawyer_profile_screen.dart';
import 'screens/appointments/booking_screen.dart';
import 'screens/appointments/my_appointments_screen.dart';
import 'screens/cases/case_tracking_screen.dart';
import 'screens/chat/chat_room_screen.dart';
import 'screens/complaints/complaint_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize environment variables from .env
  await Env.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SupabaseService()),
        ChangeNotifierProvider(create: (_) => NotificationService()),
      ],
      child: const JusticeConnectApp(),
    ),
  );
}

class JusticeConnectApp extends StatelessWidget {
  const JusticeConnectApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JusticeConnect',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/':
            return MaterialPageRoute(builder: (_) => const SplashScreen());
          
          case '/welcome':
            return MaterialPageRoute(builder: (_) => const WelcomeScreen());
          
          case '/login':
            return MaterialPageRoute(builder: (_) => const LoginScreen());
          
          case '/register':
            return MaterialPageRoute(builder: (_) => const RegisterScreen());
          
          case '/forgot-password':
            return MaterialPageRoute(builder: (_) => const ForgotPasswordScreen());
          
          case '/email-verification':
            final email = settings.arguments as String? ?? 'user@example.com';
            return MaterialPageRoute(
              builder: (_) => EmailVerificationScreen(email: email),
            );
          
          case '/dashboard':
            return MaterialPageRoute(builder: (_) => const BottomNavWrapper());
          
          case '/notifications':
            return MaterialPageRoute(builder: (_) => const NotificationCenter());
          
          case '/lawyer-profile':
            final lawyer = settings.arguments as Lawyer;
            return MaterialPageRoute(
              builder: (_) => LawyerProfileScreen(lawyer: lawyer),
            );
          
          case '/book-appointment':
            final lawyer = settings.arguments as Lawyer;
            return MaterialPageRoute(
              builder: (_) => BookingScreen(lawyer: lawyer),
            );
          
          case '/appointments':
            return MaterialPageRoute(builder: (_) => const MyAppointmentsScreen());
          
          case '/case-details':
            final caseId = settings.arguments as String;
            return MaterialPageRoute(
              builder: (_) => CaseTrackingScreen(caseId: caseId),
            );
          
          case '/chat-room':
            final args = settings.arguments as Map<String, dynamic>;
            return MaterialPageRoute(
              builder: (_) => ChatRoomScreen(
                caseId: args['caseId'] as String,
                receiverId: args['receiverId'] as String,
                lawyerName: args['lawyerName'] as String,
              ),
            );
          
          case '/complaints':
            return MaterialPageRoute(builder: (_) => const ComplaintScreen());

          default:
            return MaterialPageRoute(
              builder: (_) => Scaffold(
                body: Center(child: Text('Route ${settings.name} not defined')),
              ),
            );
        }
      },
    );
  }
}
