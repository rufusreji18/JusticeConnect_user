import 'package:flutter_dotenv/flutter_dotenv.dart';

class Env {
  static Future<void> init() async {
    try {
      await dotenv.load(fileName: ".env");
    } catch (e) {
      // Fallback or log if env load failed
      print("Warning: Could not load .env file. Using fallback environment variables. $e");
    }
  }

  static String get supabaseUrl {
    return dotenv.env['SUPABASE_URL'] ?? 'https://your-project-id.supabase.co';
  }

  static String get supabaseAnonKey {
    return dotenv.env['SUPABASE_ANON_KEY'] ?? 'your-supabase-anon-key-here';
  }

  static String get groqApiKey {
    return dotenv.env['GROQ_API_KEY'] ?? 'your-groq-api-key-here';
  }

  static String get razorpayKeyId {
    return dotenv.env['RAZORPAY_KEY_ID'] ?? 'rzp_test_your_razorpay_key_id';
  }
}
