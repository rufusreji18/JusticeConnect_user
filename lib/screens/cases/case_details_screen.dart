import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/case_provider.dart';
import '../../providers/hearing_provider.dart';
import '../../providers/document_provider.dart';
import '../../models/case_model.dart';
import '../../models/hearing_model.dart';
import '../../models/document_model.dart';
import '../../utils/constants.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/custom_button.dart';

class CaseDetailsScreen extends StatefulWidget {
  const CaseDetailsScreen({super.key});

  @override
  State<CaseDetailsScreen> createState() => _CaseDetailsScreenState();
}

class _CaseDetailsScreenState extends State<CaseDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final String caseId = ModalRoute.of(context)!.settings.arguments as String;
      Provider.of<HearingProvider>(context, listen: false).loadHearings(caseId);
      Provider.of<DocumentProvider>(context, listen: false).loadDocuments(caseId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final String caseId = ModalRoute.of(context)!.settings.arguments as String;
    final caseProvider = Provider.of<CaseProvider>(context);
    final caseData = caseProvider.cases.firstWhere((c) => c.id == caseId, orElse: () => caseProvider.cases.first);
    final hearings = Provider.of<HearingProvider>(context).hearings;
    final documents = Provider.of<DocumentProvider>(context).documents;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Case Details'),
        elevation: 0,
      ),
      body: DefaultTabController(
        length: 3,
        child: Column(
          children: [
            // Header
            Container(
              color: AppColors.primary,
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('ID: ${caseData.id}', style: const TextStyle(color: Colors.white70)),
                      StatusBadge(status: caseData.status),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    caseData.caseTitle,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.category, color: Colors.white70, size: 16),
                      const SizedBox(width: 8),
                      Text(caseData.category, style: const TextStyle(color: Colors.white70)),
                      const SizedBox(width: 24),
                      const Icon(Icons.flag, color: Colors.white70, size: 16),
                      const SizedBox(width: 8),
                      Text(caseData.priority, style: const TextStyle(color: Colors.white70)),
                    ],
                  ),
                ],
              ),
            ),
            const TabBar(
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorColor: AppColors.primary,
              tabs: [
                Tab(text: 'Progress'),
                Tab(text: 'Hearings'),
                Tab(text: 'Documents'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildProgressTab(caseData),
                  _buildHearingsTab(hearings),
                  _buildDocumentsTab(documents),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: caseData.lawyerId != null
          ? Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5)),
                ],
              ),
              child: CustomButton(
                text: 'Chat with Lawyer',
                onPressed: () {
                  Navigator.pushNamed(context, '/chat_room', arguments: caseData.lawyerId);
                },
              ),
            )
          : null,
    );
  }

  Widget _buildProgressTab(CaseModel caseData) {
    final statuses = ['Pending', 'Accepted', 'In Progress', 'Resolved', 'Closed'];
    int currentIndex = statuses.indexOf(caseData.status);
    if (currentIndex == -1) currentIndex = 0;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Case Status Tracker', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
        const SizedBox(height: 24),
        ...List.generate(statuses.length, (index) {
          final isCompleted = index <= currentIndex;
          final isCurrent = index == currentIndex;
          return _buildTimelineStep(
            statuses[index],
            isCompleted,
            isCurrent,
            isLast: index == statuses.length - 1,
          );
        }),
        const SizedBox(height: 32),
        const Text('Case Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
        const SizedBox(height: 16),
        _buildDetailRow('Lawyer', caseData.lawyer?.name ?? 'Not Assigned'),
        _buildDetailRow('Registered', DateFormat('dd MMM yyyy').format(caseData.registeredDate ?? DateTime.now())),
        const SizedBox(height: 16),
        const Text('Description', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
        const SizedBox(height: 8),
        Text(caseData.description ?? '', style: const TextStyle(height: 1.5)),
      ],
    );
  }

  Widget _buildTimelineStep(String title, bool isCompleted, bool isCurrent, {bool isLast = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: isCompleted ? AppColors.success : Colors.grey.shade300,
                shape: BoxShape.circle,
                border: isCurrent ? Border.all(color: AppColors.primary, width: 3) : null,
              ),
              child: isCompleted ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 40,
                color: isCompleted ? AppColors.success : Colors.grey.shade300,
              ),
          ],
        ),
        const SizedBox(width: 16),
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
              color: isCurrent ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _buildHearingsTab(List<HearingModel> hearings) {
    if (hearings.isEmpty) return const Center(child: Text('No hearings scheduled.'));
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: hearings.length,
      itemBuilder: (context, index) {
        final h = hearings[index];
        return Card(
          elevation: 1,
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(DateFormat('dd MMM yyyy').format(h.hearingDate), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    StatusBadge(status: h.status),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 8),
                    Text(h.hearingTime),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 8),
                    Text(h.courtroomNumber ?? 'N/A'),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.person, size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 8),
                    Text(h.judgeName ?? 'N/A'),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDocumentsTab(List<DocumentModel> documents) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: SizedBox(
            width: double.infinity,
            child: CustomButton(
              text: 'Upload Document',
              isOutlined: true,
              icon: Icons.upload_file,
              onPressed: () {
                // Mock document upload
              },
            ),
          ),
        ),
        Expanded(
          child: documents.isEmpty
              ? const Center(child: Text('No documents uploaded.'))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: documents.length,
                  itemBuilder: (context, index) {
                    final d = documents[index];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                      leading: Icon(
                        d.documentType == 'pdf' ? Icons.picture_as_pdf : Icons.image,
                        color: AppColors.primary,
                        size: 32,
                      ),
                      title: Text(d.documentName, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(d.uploadedAt != null ? DateFormat('dd MMM yyyy').format(d.uploadedAt!) : 'N/A'),
                      trailing: StatusBadge(status: d.verificationStatus),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
