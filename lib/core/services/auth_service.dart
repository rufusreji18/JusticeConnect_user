import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';
import '../../models/profile_model.dart';

class AuthService {
  final SupabaseClient _client = SupabaseService().client;

  User? get currentUser => _client.auth.currentUser;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    required String role,
    required String fullName,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
      );
      
      if (response.user != null) {
        // Create profile
        await _client.from('profiles').insert({
          'id': response.user!.id,
          'email': email,
          'role': role,
          'full_name': fullName,
        });
      }
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      return await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _client.auth.resetPasswordForEmail(email);
  }

  Future<ProfileModel?> getUserProfile(String userId) async {
    try {
      // First try to find the user in the standard 'profiles' table
      final data = await _client
          .from('profiles')
          .select()
          .eq('id', userId)
          .single();
      return ProfileModel.fromJson(data);
    } catch (e) {
      // If not found in 'profiles', fallback to 'adminprofiles' table
      try {
        final adminData = await _client
            .from('adminprofiles')
            .select()
            .eq('id', userId)
            .single();
            
        // Map the adminprofile data to a ProfileModel. 
        // We ensure the role defaults to 'admin' if it's not explicitly set in the table.
        return ProfileModel(
          id: adminData['id'],
          email: adminData['email'] ?? '',
          role: adminData['role'] ?? 'admin',
          fullName: adminData['full_name'] ?? 'Admin',
          phoneNumber: adminData['phone_number'],
          profileImageUrl: adminData['profile_image_url'],
          createdAt: adminData['created_at'] != null ? DateTime.parse(adminData['created_at']) : null,
        );
      } catch (adminError) {
        print("ERROR fetching from adminprofiles: $adminError");
        return null;
      }
    }
  }
}
