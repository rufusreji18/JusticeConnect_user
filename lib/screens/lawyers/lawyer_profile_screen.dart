import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';
import '../../core/constants.dart';
import '../../services/supabase_service.dart';
import '../../models/lawyer.dart';
import '../../models/case.dart';

class LawyerProfileScreen extends StatefulWidget {
  final Lawyer lawyer;

  const LawyerProfileScreen({Key? key, required this.lawyer}) : super(key: key);

  @override
  State<LawyerProfileScreen> createState() => _LawyerProfileScreenState();
}

class _LawyerProfileScreenState extends State<LawyerProfileScreen> {
  bool _isCheckingCases = true;
  bool _hasAcceptedCase = false;
  String? _activeCaseId;

  @override
  void initState() {
    super.initState();
    _checkCaseStatus();
  }

  Future<void> _checkCaseStatus() async {
    final service = Provider.of<SupabaseService>(context, listen: false);
    final cases = await service.getCases();
    
    // Check if this user has any active/accepted case with this lawyer
    final match = cases.firstWhere(
      (c) => c.lawyerId == widget.lawyer.lawyerId && c.status.toLowerCase() == 'accepted',
      orElse: () => cases.firstWhere(
        (c) => c.lawyerId == widget.lawyer.lawyerId,
        orElse: () => CaseModel(caseId: '', userId: '', caseTitle: '', category: '', priority: '', status: '', createdDate: DateTime.now()),
      ),
    );

    if (mounted) {
      setState(() {
        _hasAcceptedCase = match.caseId.isNotEmpty && match.status.toLowerCase() == 'accepted';
        if (match.caseId.isNotEmpty) {
          _activeCaseId = match.caseId;
        }
        _isCheckingCases = false;
      });
    }
  }

  void _showRequestBottomSheet() {
    final _formKey = GlobalKey<FormState>();
    final titleController = TextEditingController();
    final descController = TextEditingController();
    String category = widget.lawyer.specialization.first;
    String priority = 'Medium';
    
    List<File> attachments = [];
    List<String> attachmentNames = [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        "Submit Case Request",
                        style: GoogleFonts.outfit(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Case Title
                      const Text("Case Title", style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: titleController,
                        validator: (value) => value == null || value.trim().isEmpty ? "Title is required" : null,
                        decoration: const InputDecoration(hintText: "Enter case heading / issue name"),
                      ),
                      const SizedBox(height: 16),

                      // Legal Category
                      const Text("Legal Category", style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: category,
                        items: widget.lawyer.specialization
                            .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                            .toList(),
                        onChanged: (val) {
                          setSheetState(() {
                            category = val ?? widget.lawyer.specialization.first;
                          });
                        },
                        decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12)),
                      ),
                      const SizedBox(height: 16),

                      // Description
                      const Text("Brief Description", style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: descController,
                        maxLines: 3,
                        validator: (value) => value == null || value.trim().isEmpty ? "Provide description of the issue" : null,
                        decoration: const InputDecoration(hintText: "State facts of your matter..."),
                      ),
                      const SizedBox(height: 16),

                      // Priority dropdown
                      const Text("Priority Level", style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: priority,
                        items: ['Low', 'Medium', 'High']
                            .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                            .toList(),
                        onChanged: (val) {
                          setSheetState(() {
                            priority = val ?? 'Medium';
                          });
                        },
                        decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12)),
                      ),
                      const SizedBox(height: 16),

                      // Document upload attachment list
                      const Text("Evidence / Attachments (Optional)", style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      ...attachmentNames.map((name) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          children: [
                            const Icon(Icons.file_present_rounded, size: 16, color: AppColors.primary),
                            const SizedBox(width: 8),
                            Expanded(child: Text(name, style: const TextStyle(fontSize: 12))),
                            IconButton(
                              icon: const Icon(Icons.cancel, size: 16, color: Colors.red),
                              onPressed: () {
                                setSheetState(() {
                                  final idx = attachmentNames.indexOf(name);
                                  attachmentNames.removeAt(idx);
                                  attachments.removeAt(idx);
                                });
                              },
                            ),
                          ],
                        ),
                      )).toList(),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 44),
                        ),
                        onPressed: () async {
                          final result = await FilePicker.platform.pickFiles(allowMultiple: true);
                          if (result != null) {
                            setSheetState(() {
                              for (var file in result.files) {
                                if (file.path != null) {
                                  attachments.add(File(file.path!));
                                  attachmentNames.add(file.name);
                                }
                              }
                            });
                          }
                        },
                        icon: const Icon(Icons.upload_file_outlined),
                        label: const Text("Attach Documents"),
                      ),
                      const SizedBox(height: 24),

                      // Submit
                      ElevatedButton(
                        onPressed: () async {
                          if (!_formKey.currentState!.validate()) return;
                          
                          Navigator.pop(sheetCtx); // close bottom sheet
                          
                          // Show loading dialogue
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (ctx) => const Center(child: CircularProgressIndicator()),
                          );

                          final service = Provider.of<SupabaseService>(context, listen: false);
                          await service.createCaseRequest(
                            title: titleController.text.trim(),
                            category: category,
                            description: descController.text.trim(),
                            priority: priority,
                            lawyerId: widget.lawyer.lawyerId,
                            attachments: attachments,
                          );

                          if (mounted) {
                            Navigator.pop(context); // pop loading dialog
                            _showSuccessDialog();
                            _checkCaseStatus();
                          }
                        },
                        child: const Text("Send Request"),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              const CircleAvatar(
                radius: 36,
                backgroundColor: Color(0xFFE0F2FE),
                child: Icon(Icons.check_circle, color: AppColors.success, size: 54),
              ),
              const SizedBox(height: 24),
              Text(
                "Request Sent Successfully",
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "Your legal request has been dispatched to ${widget.lawyer.fullName}. You can track the response status in your 'Cases' list.",
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text("Got It"),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final lawyer = widget.lawyer;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Lawyer Profile"),
      ),
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 36,
                          backgroundImage: lawyer.profilePhoto != null
                              ? NetworkImage(lawyer.profilePhoto!)
                              : null,
                          child: lawyer.profilePhoto == null
                              ? const Icon(Icons.person, size: 36)
                              : null,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    lawyer.fullName ?? 'Lawyer',
                                    style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(Icons.verified, color: AppColors.primaryLight, size: 18),
                                ],
                              ),
                              Text(
                                lawyer.qualification ?? 'B.A. LL.B',
                                style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondary),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Bar Reg: ${lawyer.barCouncilNo}",
                                style: GoogleFonts.inter(fontSize: 11, color: AppColors.textLight, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 32, color: AppColors.border),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatCol("Experience", "${lawyer.experience} Years"),
                        _buildStatCol("Rating", "★ ${lawyer.rating}"),
                        _buildStatCol("Consultation", "₹${lawyer.consultationFee.toInt()}"),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Specializations
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Practice Specializations", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: lawyer.specialization.map((spec) => Chip(
                        label: Text(spec, style: const TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.bold)),
                        backgroundColor: AppColors.primary.withOpacity(0.06),
                        side: BorderSide.none,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      )).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Office Address
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Office Details", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.location_on_outlined, color: AppColors.primaryLight, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            "${lawyer.officeAddress ?? 'Address Not Listed'}\n${lawyer.city}, ${lawyer.state}",
                            style: GoogleFonts.inter(fontSize: 13, height: 1.4, color: AppColors.textSecondary),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined, color: AppColors.primaryLight, size: 18),
                        const SizedBox(width: 12),
                        Text(
                          "Availability: ${lawyer.availabilityStatus}",
                          style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Profile Workflow Actions
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: _showRequestBottomSheet,
              icon: const Icon(Icons.send_rounded),
              label: const Text("Send Case Request"),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: () {
                Navigator.pushNamed(context, '/book-appointment', arguments: lawyer);
              },
              icon: const Icon(Icons.today_rounded),
              label: const Text("Book Consultation"),
            ),
            const SizedBox(height: 12),
            
            // Chat action: Only available if request accepted
            if (!_isCheckingCases)
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: _hasAcceptedCase ? AppColors.success : AppColors.textLight,
                  side: BorderSide(color: _hasAcceptedCase ? AppColors.success : AppColors.border),
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: _hasAcceptedCase && _activeCaseId != null
                    ? () {
                        // Switch to Chat room
                        Navigator.pushNamed(
                          context,
                          '/chat-room',
                          arguments: {
                            'caseId': _activeCaseId!,
                            'receiverId': lawyer.userId,
                            'lawyerName': lawyer.fullName ?? 'Lawyer',
                          },
                        );
                      }
                    : null,
                icon: const Icon(Icons.chat_bubble_outline_rounded),
                label: Text(
                  _hasAcceptedCase ? "Start Chat Room" : "Chat (Awaiting Case Acceptance)",
                ),
              ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCol(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: GoogleFonts.inter(fontSize: 11, color: AppColors.textLight),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
      ],
    );
  }
}
