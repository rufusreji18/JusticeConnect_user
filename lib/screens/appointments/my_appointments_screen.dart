import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants.dart';
import '../../services/supabase_service.dart';
import '../../models/appointment.dart';

class MyAppointmentsScreen extends StatefulWidget {
  const MyAppointmentsScreen({Key? key}) : super(key: key);

  @override
  State<MyAppointmentsScreen> createState() => _MyAppointmentsScreenState();
}

class _MyAppointmentsScreenState extends State<MyAppointmentsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = false;
  List<Appointment> _appointments = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadAppointments();
  }

  Future<void> _loadAppointments() async {
    setState(() {
      _isLoading = true;
    });
    final service = Provider.of<SupabaseService>(context, listen: false);
    final data = await service.getAppointments();
    if (mounted) {
      setState(() {
        _appointments = data;
        _isLoading = false;
      });
    }
  }

  Future<void> _handleCancel(String id) async {
    final reasonController = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text("Cancel Consultation", style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text("Please specify your reason for cancelling this scheduled session:"),
              const SizedBox(height: 12),
              TextFormField(
                controller: reasonController,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: "Enter reason...",
                  contentPadding: EdgeInsets.all(12),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text("Keep Booking"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, minimumSize: const Size(100, 42)),
              onPressed: () async {
                Navigator.pop(dialogCtx);
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (ctx) => const Center(child: CircularProgressIndicator()),
                );

                final service = Provider.of<SupabaseService>(context, listen: false);
                await service.cancelAppointment(id, reasonController.text.trim());
                
                if (mounted) {
                  Navigator.pop(context); // close loader
                  _loadAppointments();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Consultation cancelled successfully"), backgroundColor: AppColors.success),
                  );
                }
              },
              child: const Text("Cancel"),
            ),
          ],
        );
      },
    );
  }

  Future<void> _joinOnlineCall(String? url) async {
    if (url == null || url.isEmpty) return;
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Could not launch call link: $url")),
      );
    }
  }

  void _showFeedbackDialog(Appointment appt) {
    int rating = 5;
    final commentsController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text("Submit Feedback", style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text("Rate your consultation with ${appt.lawyerName ?? 'Counsel'}:"),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (idx) {
                      final starVal = idx + 1;
                      return IconButton(
                        icon: Icon(
                          starVal <= rating ? Icons.star_rounded : Icons.star_border_rounded,
                          color: Colors.amber,
                          size: 32,
                        ),
                        onPressed: () {
                          setDialogState(() {
                            rating = starVal;
                          });
                        },
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: commentsController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: "Write your feedback comments here...",
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogCtx),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(dialogCtx);
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (ctx) => const Center(child: CircularProgressIndicator()),
                    );

                    final service = Provider.of<SupabaseService>(context, listen: false);
                    await service.submitFeedback(
                      caseId: appt.caseId ?? 'general-query',
                      lawyerId: appt.lawyerId,
                      rating: rating,
                      comments: commentsController.text.trim(),
                    );

                    if (mounted) {
                      Navigator.pop(context); // close loading
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Thank you for your feedback."),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    }
                  },
                  child: const Text("Submit"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("My Appointments"),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textLight,
          tabs: const [
            Tab(text: "Upcoming"),
            Tab(text: "Past History"),
          ],
        ),
      ),
      backgroundColor: AppColors.background,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildAppointmentsList(upcoming: true),
                _buildAppointmentsList(upcoming: false),
              ],
            ),
    );
  }

  Widget _buildAppointmentsList({required bool upcoming}) {
    final now = DateTime.now().subtract(const Duration(days: 1));
    final filtered = _appointments.where((appt) {
      final isFuture = appt.appointmentDate.isAfter(now);
      final isCancelledOrComp = appt.status == 'Cancelled' || appt.status == 'Completed';
      
      if (upcoming) {
        return isFuture && !isCancelledOrComp;
      } else {
        return !isFuture || isCancelledOrComp;
      }
    }).toList();

    if (filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calendar_today_outlined, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              "No Appointments Scheduled",
              style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 4),
            Text(
              upcoming ? "You have no upcoming consultations." : "You have no past consultation history.",
              style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filtered.length,
      itemBuilder: (context, idx) {
        final appt = filtered[idx];
        return _buildAppointmentCard(appt);
      },
    );
  }

  Widget _buildAppointmentCard(Appointment appt) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundImage: appt.lawyerPhoto != null ? NetworkImage(appt.lawyerPhoto!) : null,
                  child: appt.lawyerPhoto == null ? const Icon(Icons.person) : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appt.lawyerName ?? 'Advocate Counsel',
                        style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        appt.caseTitle != null ? "Case: ${appt.caseTitle}" : "General Consultation",
                        style: GoogleFonts.inter(fontSize: 11, color: AppColors.textLight, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(appt.status).withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    appt.status,
                    style: TextStyle(
                      color: _getStatusColor(appt.status),
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 24, color: AppColors.border),
            Row(
              children: [
                const Icon(Icons.access_time_rounded, size: 16, color: AppColors.textLight),
                const SizedBox(width: 8),
                Text(
                  "${DateFormat('EEE, dd MMM yyyy').format(appt.appointmentDate)} at ${appt.appointmentTime}",
                  style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  appt.meetingType == 'Online' ? Icons.videocam_outlined : Icons.business_outlined,
                  size: 16,
                  color: AppColors.textLight,
                ),
                const SizedBox(width: 8),
                Text(
                  "Type: ${appt.meetingType} Consultation",
                  style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
                ),
              ],
            ),
            if (appt.status == 'Cancelled' && appt.cancellationReason != null) ...[
              const SizedBox(height: 8),
              Text(
                "Reason: ${appt.cancellationReason}",
                style: const TextStyle(fontSize: 11, color: AppColors.error, fontStyle: FontStyle.italic),
              ),
            ],
            
            // Action Panel
            const Divider(height: 24, color: AppColors.border),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (appt.status == 'Pending' || appt.status == 'Confirmed') ...[
                  TextButton(
                    onPressed: () => _handleCancel(appt.appointmentId),
                    child: const Text("Cancel Session", style: TextStyle(color: AppColors.error)),
                  ),
                  const SizedBox(width: 12),
                ],
                if (appt.status == 'Confirmed' && appt.meetingType == 'Online' && appt.meetingLink != null)
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      minimumSize: const Size(120, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: () => _joinOnlineCall(appt.meetingLink),
                    icon: const Icon(Icons.videocam_rounded, size: 16),
                    label: const Text("Join Session", style: TextStyle(fontSize: 12)),
                  ),
                if (appt.status == 'Completed')
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      minimumSize: const Size(120, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: () => _showFeedbackDialog(appt),
                    icon: const Icon(Icons.rate_review_outlined, size: 16),
                    label: const Text("Give Feedback", style: TextStyle(fontSize: 12)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return AppColors.warning;
      case 'confirmed':
        return AppColors.success;
      case 'cancelled':
        return AppColors.error;
      case 'completed':
      default:
        return AppColors.textLight;
    }
  }
}
