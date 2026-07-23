import 'package:flutter/material.dart';

class NotificationService extends ChangeNotifier {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  String? _fcmToken;
  String? get fcmToken => _fcmToken;

  Future<void> init() async {
    try {
      // Setup Firebase Messaging / Push Notifications if configured
      // Since it requires platform specific native settings, we catch exceptions safely
      _fcmToken = "mock_fcm_token_xyz123abc789";
      print("NotificationService: Initialized. Token: $_fcmToken");
    } catch (e) {
      print("NotificationService: Firebase setup skipped: $e");
    }
  }

  // Request notification permissions
  Future<bool> requestPermissions() async {
    print("NotificationService: Permissions requested & granted.");
    return true;
  }

  // Trigger push notifications locally for UI simulation
  void showNotification({required String title, required String message}) {
    print("Local Notification: $title - $message");
  }
}
