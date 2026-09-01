import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/case_provider.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/notification_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/case_card.dart';
import '../cases/cases_screen.dart';
import '../ai_chat/ai_chat_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final caseProvider = Provider.of<CaseProvider>(context);
    final appointmentProvider = Provider.of<AppointmentProvider>(context);
    final notificationProvider = Provider.of<NotificationProvider>(context);

    final user = authProvider.userProfile;
    final activeCases = caseProvider.cases.length;
    final upcomingAppointments = appointmentProvider.appointments.length;
    final unreadNotifications = notificationProvider.unreadCount;
    final nextHearing = null; // Hearing logic moved to HearingProvider
    final recentCases = caseProvider.cases.take(3).toList();

    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Good Morning,',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            user?.name?.split(' ').first ?? 'User',
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Stack(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.notifications_none, size: 28),
                                onPressed: () {
                                  Navigator.pushNamed(context, '/notifications');
                                },
                              ),
                              if (unreadNotifications > 0)
                                Positioned(
                                  right: 12,
                                  top: 12,
                                  child: Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: const BoxDecoration(
                                      color: AppColors.error,
                                      shape: BoxShape.circle,
                                    ),
                                    constraints: const BoxConstraints(minWidth: 10, minHeight: 10),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(width: 8),
                          CircleAvatar(
                            backgroundImage: NetworkImage(user?.profileImage ?? 'https://i.pravatar.cc/150?img=11'),
                            radius: 22,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Statistics Grid
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth > 700;
                      return GridView.count(
                        crossAxisCount: isWide ? 4 : 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        childAspectRatio: isWide ? 2.3 : 1.9,
                        children: [
                          StatCard(
                            title: 'Active Cases',
                            count: activeCases.toString(),
                            icon: Icons.folder_outlined,
                            color: AppColors.primary,
                          ),
                          const StatCard(
                            title: 'Hearings',
                            count: '0',
                            icon: Icons.gavel_outlined,
                            color: AppColors.pending,
                          ),
                          StatCard(
                            title: 'Appointments',
                            count: upcomingAppointments.toString(),
                            icon: Icons.calendar_today_outlined,
                            color: AppColors.secondary,
                          ),
                          StatCard(
                            title: 'Notifications',
                            count: unreadNotifications.toString(),
                            icon: Icons.notifications_none_outlined,
                            color: AppColors.error,
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 32),

                  // Quick Actions
                  const Text(
                    'Quick Actions',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildQuickAction(context, Icons.search, 'Find Lawyer', () => Navigator.pushNamed(context, '/lawyers')),
                        _buildQuickAction(context, Icons.add_circle_outline, 'Register Case', () => Navigator.pushNamed(context, '/register_case')),
                        _buildQuickAction(context, Icons.calendar_month, 'Book Appt', () => Navigator.pushNamed(context, '/book_appointment')),
                        _buildQuickAction(context, Icons.upload_file, 'Upload Doc', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CasesScreen()))),
                        _buildQuickAction(context, Icons.smart_toy, 'Ask AI', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AIChatScreen()))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Upcoming Hearing
                  if (nextHearing != null) ...[
                    const Text(
                      'Upcoming Hearing',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Property Dispute Case',
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text('25 Aug 2026', style: TextStyle(color: Colors.white, fontSize: 12)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              const Icon(Icons.access_time, color: Colors.white70, size: 16),
                              const SizedBox(width: 8),
                              Text(nextHearing.time, style: const TextStyle(color: Colors.white70)),
                              const SizedBox(width: 24),
                              const Icon(Icons.location_on, color: Colors.white70, size: 16),
                              const SizedBox(width: 8),
                              Text(nextHearing.courtroom, style: const TextStyle(color: Colors.white70)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.person, color: Colors.white70, size: 16),
                              const SizedBox(width: 8),
                              Text(nextHearing.judge, style: const TextStyle(color: Colors.white70)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],

                  // Recent Cases
                  const Text(
                    'Recent Cases',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                  const SizedBox(height: 16),
                  if (recentCases.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.black.withOpacity(0.06)),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
                        ],
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.folder_open_outlined, size: 48, color: AppColors.textSecondary.withOpacity(0.4)),
                          const SizedBox(height: 12),
                          const Text('No recent cases registered', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                          const SizedBox(height: 4),
                          const Text('Register your first case to track hearings and legal documents.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                        ],
                      ),
                    )
                  else
                    ...recentCases.map((c) => CaseCard(
                      caseData: c,
                      onTap: () {
                        Navigator.pushNamed(context, '/case_details', arguments: c.id);
                      },
                    )),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickAction(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 14.0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            width: 96,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.black.withOpacity(0.06)),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 3)),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: AppColors.primary, size: 22),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
