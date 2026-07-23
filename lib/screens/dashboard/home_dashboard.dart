import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/constants.dart';
import '../../services/supabase_service.dart';
import '../../models/lawyer.dart';
import '../../models/case.dart';
import '../../models/hearing.dart';

class HomeDashboard extends StatefulWidget {
  const HomeDashboard({Key? key}) : super(key: key);

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  bool _isLoading = false;
  List<Lawyer> _recommendedLawyers = [];
  List<CaseModel> _recentCases = [];
  List<Hearing> _upcomingHearings = [];

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
    });

    final service = Provider.of<SupabaseService>(context, listen: false);
    
    // Load data from Supabase Service
    final lawyers = await service.searchLawyers();
    final cases = await service.getCases();
    final hearings = await service.getUpcomingHearings();

    if (mounted) {
      setState(() {
        _recommendedLawyers = lawyers.take(3).toList();
        _recentCases = cases.take(2).toList();
        _upcomingHearings = hearings;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<SupabaseService>(context).currentUser;
    final String greetingName = user != null ? user.fullName.split(' ')[0] : 'Citizen';

    return RefreshIndicator(
      onRefresh: _loadDashboardData,
      color: AppColors.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Greeting Header
            Text(
              "Good Morning, $greetingName 👋",
              style: GoogleFonts.outfit(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "How can we help you today?",
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),

            // Search Bar
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  Icon(Icons.search_rounded, color: Colors.grey[400]),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: "Search legal issues, cases, lawyers...",
                        hintStyle: TextStyle(color: Colors.grey[400]),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onTap: () {
                        final wrapper = context.findAncestorStateOfType<State>();
                        if (wrapper != null && wrapper.mounted) {
                          (wrapper as dynamic).setState(() {
                            (wrapper as dynamic)._currentIndex = 2; // Switch to Find a Lawyer
                          });
                        }
                      },
                    ),
                  ),
                  Icon(Icons.tune_rounded, color: Colors.grey[400]),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // AI Banner / Callout Card
            _buildAiCalloutCard(),
            const SizedBox(height: 24),

            // Main Actions Grid
            Text(
              "Quick Actions",
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            _buildActionsGrid(),
            const SizedBox(height: 24),

            // Upcoming Hearings Section
            _buildUpcomingHearingsSection(),
            const SizedBox(height: 24),

            // Recent Cases Section
            _buildRecentCasesSection(),
            const SizedBox(height: 24),

            // Recommended Lawyers Section
            _buildRecommendedLawyersSection(),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildAiCalloutCard() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          )
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "AI Legal Assistant",
                  style: GoogleFonts.outfit(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "Get instant legal guidance and answers to your questions",
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: Colors.white.withOpacity(0.85),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(150, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  onPressed: () {
                    final wrapper = context.findAncestorStateOfType<State>();
                    if (wrapper != null && wrapper.mounted) {
                      (wrapper as dynamic).setState(() {
                        (wrapper as dynamic)._currentIndex = 1; // Switch to AI Chat screen
                      });
                    }
                  },
                  child: Text(
                    "Start Consultation",
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          const Icon(
            Icons.smart_toy_rounded,
            size: 64,
            color: AppColors.accentLight,
          ),
        ],
      ),
    );
  }

  Widget _buildActionsGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.35,
      children: [
        _buildActionItem(
          "Ask AI Assistant",
          Icons.chat_bubble_outline_rounded,
          AppColors.primaryLight,
          () {
            // Switches tab to AI Chat
            final wrapper = context.findAncestorStateOfType<State>();
            if (wrapper != null && wrapper.mounted) {
              // Trigger state change in nav bar
              (wrapper as dynamic).setState(() {
                (wrapper as dynamic)._currentIndex = 1;
              });
            }
          },
        ),
        _buildActionItem(
          "Find a Lawyer",
          Icons.person_search_rounded,
          AppColors.accent,
          () {
            final wrapper = context.findAncestorStateOfType<State>();
            if (wrapper != null && wrapper.mounted) {
              (wrapper as dynamic).setState(() {
                (wrapper as dynamic)._currentIndex = 2;
              });
            }
          },
        ),
        _buildActionItem(
          "Track My Cases",
          Icons.timeline_rounded,
          AppColors.success,
          () {
            final wrapper = context.findAncestorStateOfType<State>();
            if (wrapper != null && wrapper.mounted) {
              (wrapper as dynamic).setState(() {
                (wrapper as dynamic)._currentIndex = 3;
              });
            }
          },
        ),
        _buildActionItem(
          "My Appointments",
          Icons.calendar_month_rounded,
          AppColors.info,
          () {
            // Open Appointments screen directly
            Navigator.pushNamed(context, '/appointments');
          },
        ),
      ],
    );
  }

  Widget _buildActionItem(String title, IconData icon, Color color, VoidCallback onTap) {
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.border.withOpacity(0.5)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: color.withOpacity(0.1),
                child: Icon(icon, color: color, size: 20),
              ),
              Text(
                title,
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUpcomingHearingsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Upcoming Hearings",
          style: GoogleFonts.outfit(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        if (_isLoading)
          const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()))
        else if (_upcomingHearings.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppColors.success.withOpacity(0.1),
                    child: const Icon(Icons.check_circle_outline_rounded, color: AppColors.success),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "All clear",
                          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        Text(
                          "You have no hearings scheduled currently.",
                          style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          ..._upcomingHearings.map((hearing) {
            return Card(
              color: AppColors.warning.withOpacity(0.04),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.warning.withOpacity(0.1),
                  child: const Icon(Icons.gavel_rounded, color: AppColors.warning),
                ),
                title: Text(
                  "Hearing Scheduled - Case: #${hearing.caseId.substring(0, 8)}",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                subtitle: Text(
                  "Date: ${DateFormat('dd MMM yyyy').format(hearing.hearingDate)} at ${hearing.hearingTime}\nCourtroom: ${hearing.courtroom}",
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                onTap: () {
                  Navigator.pushNamed(context, '/case-details', arguments: hearing.caseId);
                },
              ),
            );
          }).toList(),
      ],
    );
  }

  Widget _buildRecentCasesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Recent Cases",
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            TextButton(
              onPressed: () {
                final wrapper = context.findAncestorStateOfType<State>();
                if (wrapper != null && wrapper.mounted) {
                  (wrapper as dynamic).setState(() {
                    (wrapper as dynamic)._currentIndex = 3;
                  });
                }
              },
              child: const Text("View All"),
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (_isLoading)
          const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()))
        else if (_recentCases.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  Icon(Icons.folder_open_outlined, size: 36, color: Colors.grey[400]),
                  const SizedBox(height: 8),
                  const Text("No active cases found. Get started by consulting a lawyer."),
                ],
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _recentCases.length,
            itemBuilder: (context, idx) {
              final c = _recentCases[idx];
              return Card(
                child: ListTile(
                  title: Text(
                    c.caseTitle,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  subtitle: Text("Lawyer: ${c.lawyerName ?? 'Awaiting Response'} • Category: ${c.category}"),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(c.status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      c.status,
                      style: TextStyle(
                        color: _getStatusColor(c.status),
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),
                  ),
                  onTap: () {
                    Navigator.pushNamed(context, '/case-details', arguments: c.caseId);
                  },
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildRecommendedLawyersSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Recommended Lawyers",
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            TextButton(
              onPressed: () {
                final wrapper = context.findAncestorStateOfType<State>();
                if (wrapper != null && wrapper.mounted) {
                  (wrapper as dynamic).setState(() {
                    (wrapper as dynamic)._currentIndex = 2;
                  });
                }
              },
              child: const Text("See All"),
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (_isLoading)
          const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()))
        else if (_recommendedLawyers.isEmpty)
          const Text("No lawyers registered in your area yet.")
        else
          SizedBox(
            height: 170,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _recommendedLawyers.length,
              itemBuilder: (context, idx) {
                final lawyer = _recommendedLawyers[idx];
                return Container(
                  width: 220,
                  margin: const EdgeInsets.only(right: 12),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 18,
                                backgroundImage: lawyer.profilePhoto != null
                                    ? NetworkImage(lawyer.profilePhoto!)
                                    : null,
                                child: lawyer.profilePhoto == null
                                    ? const Icon(Icons.person, size: 18)
                                    : null,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      lawyer.fullName ?? 'Lawyer',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                    Text(
                                      lawyer.specialization.join(', '),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(color: Colors.grey[600], fontSize: 11),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("Fee", style: TextStyle(color: Colors.grey[500], fontSize: 10)),
                                  Text("₹${lawyer.consultationFee.toInt()}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("Rating", style: TextStyle(color: Colors.grey[500], fontSize: 10)),
                                  Row(
                                    children: [
                                      const Icon(Icons.star_rounded, color: Colors.amber, size: 14),
                                      Text(
                                        "${lawyer.rating}",
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 32),
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            onPressed: () {
                              Navigator.pushNamed(context, '/lawyer-profile', arguments: lawyer);
                            },
                            child: const Text("View Profile", style: TextStyle(fontSize: 12)),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return AppColors.warning;
      case 'accepted':
      case 'in progress':
      case 'active':
        return AppColors.primaryLight;
      case 'resolved':
        return AppColors.success;
      case 'closed':
      default:
        return AppColors.textLight;
    }
  }
}
