import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import '../../core/constants.dart';
import '../../services/supabase_service.dart';
import '../../models/case.dart';
import '../../models/hearing.dart';
import '../../models/document.dart';

class CaseTrackingScreen extends StatefulWidget {
  final String caseId;

  const CaseTrackingScreen({Key? key, required this.caseId}) : super(key: key);

  @override
  State<CaseTrackingScreen> createState() => _CaseTrackingScreenState();
}

class _CaseTrackingScreenState extends State<CaseTrackingScreen> {
  bool _isLoading = false;
  CaseModel? _caseDetails;
  List<Hearing> _hearings = [];
  List<DocumentModel> _documents = [];

  bool _isUploadingDoc = false;

  @override
  void initState() {
    super.initState();
    _loadCaseDetails();
  }

  Future<void> _loadCaseDetails() async {
    setState(() {
      _isLoading = true;
    });

    final service = Provider.of<SupabaseService>(context, listen: false);
    final cases = await service.getCases();
    final hearings = await service.getHearings(widget.caseId);
    final docs = await service.getCaseDocuments(widget.caseId);

    // Find current matching case
    final currentCase = cases.firstWhere(
      (c) => c.caseId == widget.caseId,
      orElse: () => CaseModel(caseId: '', userId: '', caseTitle: '', category: '', priority: '', status: '', createdDate: DateTime.now()),
    );

    if (mounted) {
      setState(() {
        if (currentCase.caseId.isNotEmpty) {
          _caseDetails = currentCase;
        }
        _hearings = hearings;
        _documents = docs;
        _isLoading = false;
      });
    }
  }

  Future<void> _uploadDocument() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg', 'docx'],
      );

      if (result != null && result.files.single.path != null) {
        setState(() {
          _isUploadingDoc = true;
        });

        final service = Provider.of<SupabaseService>(context, listen: false);
        await service.uploadCaseDocument(
          caseId: widget.caseId,
          file: File(result.files.single.path!),
          type: 'Case Evidence',
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Document uploaded successfully!"), backgroundColor: AppColors.success),
          );
          _loadCaseDetails();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Upload failed: $e"), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploadingDoc = false;
        });
      }
    }
  }

  Future<void> _deleteDocument(String docId) async {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text("Delete Document"),
        content: const Text("Are you sure you want to permanently delete this uploaded file?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogCtx), child: const Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              Navigator.pop(dialogCtx);
              final service = Provider.of<SupabaseService>(context, listen: false);
              await service.deleteDocument(docId);
              _loadCaseDetails();
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_caseDetails == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Case Details")),
        body: const Center(child: Text("Case details could not be found.")),
      );
    }

    final c = _caseDetails!;
    
    // Check if Clerk requested additional documents (simulation check if document verification status is 'Rejected' or remarks mention it)
    final hasRejections = _documents.any((d) => d.verificationStatus == 'Rejected');
    final clerkRemarks = _documents.firstWhere((d) => d.remarks != null && d.remarks!.isNotEmpty, orElse: () => DocumentModel(documentId: '', uploadedBy: '', documentName: '', filePath: '', uploadDate: DateTime.now(), verificationStatus: '')).remarks;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text("Case Tracking", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16)),
      ),
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Case Info Summary Card
            _buildCaseInfoCard(c),
            const SizedBox(height: 20),

            // Additional Documents Required Alert Banner
            if (hasRejections) _buildClerkAlertBanner(clerkRemarks),
            if (hasRejections) const SizedBox(height: 20),

            // Chat & consultation quick triggers
            _buildQuickActionsRow(c),
            const SizedBox(height: 24),

            // Visual Timeline
            Text(
              "Case Progression Timeline",
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 12),
            _buildProgressTimeline(c.currentStageIndex),
            const SizedBox(height: 24),

            // Hearings Section
            _buildHearingsSection(),
            const SizedBox(height: 24),

            // Document Management Section
            _buildDocumentManagementSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildCaseInfoCard(CaseModel c) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    c.caseTitle,
                    style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: c.priority.toLowerCase() == 'high' ? AppColors.error.withOpacity(0.08) : AppColors.primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    c.priority,
                    style: TextStyle(
                      color: c.priority.toLowerCase() == 'high' ? AppColors.error : AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              "ID: #${c.caseId.toUpperCase()}",
              style: const TextStyle(fontSize: 11, color: AppColors.textLight, fontFamily: 'monospace'),
            ),
            const SizedBox(height: 12),
            Text(
              c.description ?? "No description provided.",
              style: GoogleFonts.inter(fontSize: 13, height: 1.45, color: AppColors.textSecondary),
            ),
            const Divider(height: 28, color: AppColors.border),
            _buildInfoLabelVal("Advocate counsel", c.lawyerName ?? 'Awaiting selection'),
            _buildInfoLabelVal("Assigned Court", c.courtName ?? 'Pending Registration'),
            _buildInfoLabelVal("Courtroom number", c.courtNumber ?? 'Pending Registration'),
            _buildInfoLabelVal("Date Filed", DateFormat('dd MMM yyyy').format(c.createdDate)),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoLabelVal(String label, String val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textLight)),
          Text(val, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        ],
      ),
    );
  }

  Widget _buildClerkAlertBanner(String? remarks) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.error.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.error.withOpacity(0.2)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: AppColors.error, size: 20),
              const SizedBox(width: 8),
              Text(
                "Additional documents required",
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13.5, color: AppColors.error),
              ),
            ],
          ),
          if (remarks != null && remarks.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              "Remarks from Bench Clerk:\n\"$remarks\"",
              style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary, height: 1.35),
            ),
          ],
          const SizedBox(height: 12),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              minimumSize: const Size(120, 36),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: _uploadDocument,
            icon: const Icon(Icons.cloud_upload, size: 16),
            label: const Text("Upload Requested Document", style: TextStyle(fontSize: 11)),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsRow(CaseModel c) {
    final canChat = c.status.toLowerCase() == 'accepted' || c.status.toLowerCase() == 'in progress' || c.status.toLowerCase() == 'active';
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: canChat ? AppColors.success : Colors.grey[300],
              foregroundColor: canChat ? Colors.white : Colors.grey[600],
              minimumSize: const Size(0, 46),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: canChat
                ? () {
                    Navigator.pushNamed(
                      context,
                      '/chat-room',
                      arguments: {
                        'caseId': c.caseId,
                        'receiverId': c.lawyerId ?? '',
                        'lawyerName': c.lawyerName ?? 'Counsel Advocate',
                      },
                    );
                  }
                : null,
            icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
            label: const Text("Secure Chat", style: TextStyle(fontSize: 13)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 46),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              // Navigates to Book Appointment with a mock Lawyer object mapping the assigned profile
              // If none, can navigate directly
              Navigator.pushNamed(context, '/appointments');
            },
            icon: const Icon(Icons.calendar_month, size: 18),
            label: const Text("Schedule Meet", style: TextStyle(fontSize: 13)),
          ),
        ),
      ],
    );
  }

  Widget _buildProgressTimeline(int currentStage) {
    final stages = CaseModel.stages;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
        child: Column(
          children: List.generate(stages.length, (idx) {
            final stageNum = idx + 1;
            final isCompleted = stageNum < currentStage;
            final isActive = stageNum == currentStage;
            final isFuture = stageNum > currentStage;
            
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: isCompleted
                            ? AppColors.success
                            : isActive
                                ? AppColors.primary
                                : Colors.transparent,
                        border: Border.all(
                          color: isCompleted
                              ? AppColors.success
                              : isActive
                                  ? AppColors.primary
                                  : AppColors.border,
                          width: 2,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: isCompleted
                            ? const Icon(Icons.check, size: 14, color: Colors.white)
                            : isActive
                                ? const CircleAvatar(radius: 4, backgroundColor: Colors.white)
                                : null,
                      ),
                    ),
                    if (idx < stages.length - 1)
                      Container(
                        width: 2,
                        height: 36,
                        color: isCompleted ? AppColors.success : AppColors.border,
                      ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stages[idx],
                          style: GoogleFonts.outfit(
                            fontSize: 13.5,
                            fontWeight: isActive || isCompleted ? FontWeight.bold : FontWeight.w500,
                            color: isActive
                                ? AppColors.primary
                                : isCompleted
                                    ? AppColors.textPrimary
                                    : AppColors.textLight,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isActive
                              ? "Current stage of progression"
                              : isCompleted
                                  ? "Passed progression check"
                                  : "Upcoming stage",
                          style: TextStyle(fontSize: 10.5, color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildHearingsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Court Hearings schedule",
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 12),
        if (_hearings.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_outline, color: AppColors.success),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "No court hearings scheduled currently.",
                      style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          ..._hearings.map((h) => Card(
                color: h.hearingStatus.toLowerCase() == 'completed' ? Colors.grey[50] : Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Hearing - ${DateFormat('dd MMM yyyy').format(h.hearingDate)}",
                            style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: h.hearingStatus.toLowerCase() == 'scheduled'
                                  ? AppColors.primary.withOpacity(0.08)
                                  : Colors.grey[200],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              h.hearingStatus,
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                                color: h.hearingStatus.toLowerCase() == 'scheduled' ? AppColors.primary : Colors.grey[700],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 20, color: AppColors.border),
                      _buildHearingMetaRow(Icons.access_time_rounded, "Time", h.hearingTime),
                      _buildHearingMetaRow(Icons.business_outlined, "Courtroom", h.courtroom),
                      if (h.judgeName != null) _buildHearingMetaRow(Icons.person_outline, "Presiding Judge", h.judgeName!),
                      if (h.proceedings != null) _buildHearingMetaRow(Icons.description_outlined, "Proceedings summary", h.proceedings!),
                    ],
                  ),
                ),
              )).toList(),
      ],
    );
  }

  Widget _buildHearingMetaRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 15, color: AppColors.textLight),
          const SizedBox(width: 8),
          Text("$label: ", style: const TextStyle(fontSize: 12, color: AppColors.textLight)),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentManagementSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Document Center",
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textPrimary),
            ),
            IconButton(
              icon: const Icon(Icons.add_circle_outline, color: AppColors.primary),
              onPressed: _isUploadingDoc ? null : _uploadDocument,
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (_isUploadingDoc)
          const Center(child: Padding(padding: EdgeInsets.all(12.0), child: CircularProgressIndicator()))
        else if (_documents.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.folder_open_outlined, size: 36, color: Colors.grey[400]),
                    const SizedBox(height: 10),
                    const Text("No case documents uploaded yet."),
                  ],
                ),
              ),
            ),
          )
        else
          ..._documents.map((doc) {
            Color statusColor;
            switch (doc.verificationStatus.toLowerCase()) {
              case 'verified':
                statusColor = AppColors.success;
                break;
              case 'rejected':
                statusColor = AppColors.error;
                break;
              case 'pending':
              default:
                statusColor = AppColors.warning;
            }

            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: statusColor.withOpacity(0.08),
                  child: Icon(Icons.file_present_rounded, color: statusColor),
                ),
                title: Text(
                  doc.documentName,
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 2),
                    Text(
                      "Uploaded: ${DateFormat('dd MMM yyyy').format(doc.uploadDate)}  •  Status: ${doc.verificationStatus}",
                      style: const TextStyle(fontSize: 10),
                    ),
                    if (doc.remarks != null && doc.remarks!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Text(
                          "Clerk Remarks: \"${doc.remarks}\"",
                          style: const TextStyle(fontSize: 10, color: AppColors.error, fontStyle: FontStyle.italic),
                        ),
                      ),
                  ],
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.grey, size: 20),
                  onPressed: () => _deleteDocument(doc.documentId),
                ),
              ),
            );
          }).toList(),
      ],
    );
  }
}
