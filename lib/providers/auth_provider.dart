import 'package:flutter/material.dart';
import '../core/services/auth_service.dart';
import '../models/profile_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  
  ProfileModel? _userProfile;
  bool _isLoading = false;
  String? _errorMessage;

  ProfileModel? get userProfile => _userProfile;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _userProfile != null;

  AuthProvider() {
    _init();
  }

  Future<void> _init() async {
    final user = _authService.currentUser;
    if (user != null) {
      await fetchUserProfile(user.id);
    }
  }

  Future<void> fetchUserProfile(String userId) async {
    _setLoading(true);
    _userProfile = await _authService.getUserProfile(userId);
    _setLoading(false);
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    print("----- AUTHENTICATION AUDIT -----");
    print("1. Attempting login for email: '$email'");
    
    try {
      final response = await _authService.signInWithEmail(email: email, password: password);
      print("2. Authentication Response received successfully.");
      print("3. Session Active: ${response.session != null}");
      
      if (response.user != null) {
        print("4. User ID: ${response.user!.id}");
        print("5. Email Confirmed At: ${response.user!.emailConfirmedAt}");
        
        await fetchUserProfile(response.user!.id);
        
        if (_userProfile == null) {
          print("6. WARNING: Profile not found for User ID: ${response.user!.id} in the 'profiles' table.");
        } else {
          print("6. Profile found. Role mapped as: ${_userProfile!.role}");
        }
        print("----- END AUDIT -----");
        return true;
      }
      print("4. User is null in AuthResponse.");
      print("----- END AUDIT -----");
      return false;
    } on AuthException catch (e) {
      print("!!! AuthException Caught !!!");
      print("Message: ${e.message}");
      print("Status Code: ${e.statusCode}");
      print("----- END AUDIT -----");
      
      _errorMessage = e.message;
      _setLoading(false);
      return false;
    } catch (e) {
      print("!!! Unexpected Error Caught !!!");
      print("Error: $e");
      print("----- END AUDIT -----");
      
      _errorMessage = 'An unexpected error occurred';
      _setLoading(false);
      return false;
    }
  }

  Future<bool> register(String email, String password, String role, String fullName) async {
    _setLoading(true);
    try {
      final response = await _authService.signUpWithEmail(
        email: email, 
        password: password, 
        role: role, 
        fullName: fullName
      );
      if (response.user != null) {
        await fetchUserProfile(response.user!.id);
        return true;
      }
      return false;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      _setLoading(false);
      return false;
    } catch (e) {
      _errorMessage = 'An unexpected error occurred';
      _setLoading(false);
      return false;
    }
  }

  Future<void> logout() async {
    _setLoading(true);
    await _authService.signOut();
    _userProfile = null;
    _setLoading(false);
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
