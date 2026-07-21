import 'package:flutter/material.dart';

class AdminNotificationsScreen extends StatelessWidget {
  const AdminNotificationsScreen({super.key});

  Widget _buildNotificationItem(String title, String subtitle, IconData icon, Color color, String time) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.2),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 13, color: Colors.black54)),
        trailing: Text(time, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        onTap: () {
          // Handle notification click
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Notifications"),
        backgroundColor: const Color(0xff021B5B),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.only(top: 16, bottom: 40),
        children: [
          _buildNotificationItem(
            "New Lawyer Registration",
            "Adv. Ramesh Kumar has submitted a registration request.",
            Icons.gavel,
            Colors.blue,
            "10m ago",
          ),
          _buildNotificationItem(
            "New Bench Clerk Registration",
            "Suresh Menon is pending verification.",
            Icons.admin_panel_settings,
            Colors.orange,
            "1h ago",
          ),
          _buildNotificationItem(
            "User Report",
            "A user has reported an issue with a case ID #7782.",
            Icons.report_problem,
            Colors.red,
            "2h ago",
          ),
          _buildNotificationItem(
            "Verification Request",
            "3 new verification requests need your attention.",
            Icons.fact_check,
            Colors.green,
            "1d ago",
          ),
        ],
      ),
    );
  }
}
