import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants.dart';
import '../../services/supabase_service.dart';
import 'home_dashboard.dart';
import '../ai_assistant/ai_chat_screen.dart';
import '../lawyers/lawyer_search_screen.dart';
import '../cases/my_cases_screen.dart';
import '../profile/profile_screen.dart';
import 'notification_center.dart';

class BottomNavWrapper extends StatefulWidget {
  const BottomNavWrapper({Key? key}) : super(key: key);

  @override
  State<BottomNavWrapper> createState() => _BottomNavWrapperState();
}

class _BottomNavWrapperState extends State<BottomNavWrapper> {
  int _currentIndex = 0;

  // Pages corresponding to Bottom navigation items
  final List<Widget> _pages = [
    const HomeDashboard(),
    const AiChatScreen(),
    const LawyerSearchScreen(),
    const MyCasesScreen(),
    const ProfileScreen(),
  ];

  final List<String> _titles = [
    "JusticeConnect",
    "AI Legal Assistant",
    "Find a Lawyer",
    "My Cases",
    "My Profile",
  ];

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<SupabaseService>(context).currentUser;
    final notifications = Provider.of<SupabaseService>(context).mockNotifications; // in-memory reference
    final unreadCount = notifications.where((n) => n.status == 'unread' && n.userId == user?.userId).length;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: _currentIndex == 0
            ? IconButton(
                icon: const Icon(Icons.menu_rounded, color: AppColors.primary),
                onPressed: () {},
              )
            : null,
        title: _currentIndex == 0
            ? RichText(
                text: TextSpan(
                  text: "Justice",
                  style: GoogleFonts.outfit(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                  children: const [
                    TextSpan(
                      text: "Connect",
                      style: TextStyle(
                        color: AppColors.accent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              )
            : Text(
                _titles[_currentIndex],
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
        actions: [
          // Notification Bell with Badge
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_none_rounded, size: 24),
                onPressed: () {
                  Navigator.pushNamed(context, '/notifications');
                },
              ),
              if (unreadCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppColors.error,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      "$unreadCount",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          if (_currentIndex == 0 && user != null) ...[
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () {
                setState(() {
                  _currentIndex = 4; // Navigate to Profile
                });
              },
              child: CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.primaryLight.withOpacity(0.2),
                backgroundImage: user.profilePhoto != null ? NetworkImage(user.profilePhoto!) : null,
                child: user.profilePhoto == null
                    ? const Icon(Icons.person, size: 16, color: AppColors.primary)
                    : null,
              ),
            ),
          ],
          const SizedBox(width: 16),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textLight,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
        elevation: 8,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.psychology_outlined),
            activeIcon: Icon(Icons.psychology),
            label: "AI Assistant",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.gavel_outlined),
            activeIcon: Icon(Icons.gavel),
            label: "Lawyers",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.folder_open_outlined),
            activeIcon: Icon(Icons.folder),
            label: "Cases",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}
