import 'package:flutter/material.dart';
import 'tabs/admin_home_tab.dart';
import 'tabs/admin_verification_tab.dart';
import 'tabs/admin_users_tab.dart';
import 'tabs/admin_reports_tab.dart';
import 'tabs/admin_profile_tab.dart';
import 'admin_notifications_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _currentIndex = 0;

  final List<Widget> _tabs = [
    const AdminHomeTab(),
    const AdminVerificationTab(),
    const AdminUsersTab(),
    const AdminReportsTab(),
    const AdminProfileTab(),
  ];

  final List<String> _titles = [
    "Dashboard",
    "Verification",
    "User Management",
    "Reports",
    "Admin Profile",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF4F6F9),
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xff021B5B), Color(0xff04298A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xffD4AF37), width: 2),
              ),
              child: const CircleAvatar(
                radius: 16,
                backgroundColor: Colors.white24,
                child: Icon(Icons.person, size: 20, color: Colors.white),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Welcome Back,",
                  style: TextStyle(fontSize: 12, color: Colors.white70),
                ),
                Text(
                  _titles[_currentIndex],
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ],
        ),
        elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.notifications_outlined, color: Colors.white),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AdminNotificationsScreen()),
                );
              },
            ),
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _tabs[_currentIndex],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xff021B5B),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          backgroundColor: const Color(0xff021B5B),
          type: BottomNavigationBarType.fixed,
          selectedItemColor: const Color(0xffD4AF37),
          unselectedItemColor: Colors.white70,
          showUnselectedLabels: true,
          elevation: 0,
          items: [
            _buildNavItem(Icons.dashboard, "Dashboard", 0),
            _buildNavItem(Icons.verified_user, "Verify", 1),
            _buildNavItem(Icons.people, "Users", 2),
            _buildNavItem(Icons.bar_chart, "Reports", 3),
            _buildNavItem(Icons.person, "Profile", 4),
          ],
        ),
      ),
    );
  }

  BottomNavigationBarItem _buildNavItem(IconData icon, String label, int index) {
    bool isSelected = _currentIndex == index;
    return BottomNavigationBarItem(
      icon: Container(
        padding: const EdgeInsets.only(top: 8, bottom: 4),
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: isSelected ? const Color(0xffD4AF37) : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Icon(icon),
      ),
      label: label,
    );
  }
}

