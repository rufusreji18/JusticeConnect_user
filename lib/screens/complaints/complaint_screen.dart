import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/constants.dart';
import '../../services/supabase_service.dart';
import '../../models/complaint.dart';

class ComplaintScreen extends StatefulWidget {
  const ComplaintScreen({Key? key}) : super(key: key);

  @override
  State<ComplaintScreen> createState() => _ComplaintScreenState();
}

class _ComplaintScreenState extends State<ComplaintScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _descController = TextEditingController();

  List<Complaint> _complaints = [];
  bool _isLoading = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _fetchComplaints();
  }

  Future<void> _fetchComplaints() async {
    setState(() {
      _isLoading = true;
    });
    final service = Provider.of<SupabaseService>(context, listen: false);
    final data = await service.getComplaints();
    if (mounted) {
      setState(() {
        _complaints = data;
        _isLoading = false;
      });
    }
  }

  Future<void> _handleSubmitComplaint() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    final service = Provider.of<SupabaseService>(context, listen: false);
    try {
      await service.submitComplaint(
        subject: _subjectController.text.trim(),
        description: _descController.text.trim(),
      );

      _subjectController.clear();
      _descController.clear();

      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 12),
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: Color(0xFFD1FAE5),
                  child: Icon(Icons.check, color: AppColors.success, size: 40),
                ),
                const SizedBox(height: 16),
                Text(
                  "Complaint Logged",
                  style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Your grievance has been registered. An admin will review it shortly.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, height: 1.3),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text("OK"),
                ),
              ],
            ),
          ),
        );
        _fetchComplaints();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Submission failed: $e"), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _descController.dispose();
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
        title: const Text("Support & Complaints"),
      ),
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Grievance form card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        "Submit a Complaint",
                        style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Grievances regarding lawyer misconduct or portal bugs can be filed here.",
                        style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary),
                      ),
                      const Divider(height: 24),
                      
                      // Subject
                      const Text("Subject", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _subjectController,
                        validator: (value) => value == null || value.trim().isEmpty ? "Subject is required" : null,
                        decoration: const InputDecoration(hintText: "Brief subject of your complaint"),
                      ),
                      const SizedBox(height: 16),

                      // Description
                      const Text("Detailed Description", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _descController,
                        maxLines: 4,
                        validator: (value) => value == null || value.trim().isEmpty ? "Provide a description" : null,
                        decoration: const InputDecoration(hintText: "State dates, case references, and detailed facts..."),
                      ),
                      const SizedBox(height: 20),

                      ElevatedButton(
                        onPressed: _isSubmitting ? null : _handleSubmitComplaint,
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white)),
                              )
                            : const Text("Submit Complaint"),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // History Header
            Text(
              "Complaint History",
              style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 12),

            // Complaints history lists
            _isLoading
                ? const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()))
                : _complaints.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _complaints.length,
                        itemBuilder: (context, idx) {
                          final comp = _complaints[idx];
                          return _buildComplaintCard(comp);
                        },
                      ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: Column(
            children: [
              Icon(Icons.assignment_outlined, size: 36, color: Colors.grey[400]),
              const SizedBox(height: 10),
              const Text("No complaints logged previously."),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildComplaintCard(Complaint comp) {
    Color statusColor;
    switch (comp.status.toLowerCase()) {
      case 'open':
        statusColor = AppColors.primary;
        break;
      case 'in progress':
        statusColor = AppColors.warning;
        break;
      case 'resolved':
        statusColor = AppColors.success;
        break;
      case 'closed':
      default:
        statusColor = AppColors.textLight;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  comp.subject,
                  style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    comp.status,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              "Filed on: ${DateFormat('dd MMM yyyy').format(comp.createdAt)}",
              style: const TextStyle(fontSize: 10, color: AppColors.textLight),
            ),
            const Divider(height: 16),
            Text(
              comp.description,
              style: const TextStyle(fontSize: 12.5, height: 1.35, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
