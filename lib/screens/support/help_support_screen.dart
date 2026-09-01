import 'package:flutter/material.dart';
import '../../utils/constants.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  final List<Map<String, String>> faqs = const [
    {
      'question': 'How to register a case?',
      'answer': 'Go to the Cases tab and tap on "Register Case" button at the bottom. Fill in the required details such as Title, Category, Priority, and Description, then submit.'
    },
    {
      'question': 'How to book a lawyer?',
      'answer': 'Navigate to the Find Lawyer section from Quick Actions. Browse the directory, select a lawyer to view their profile, and tap "Book Appointment". You can choose an online or offline consultation.'
    },
    {
      'question': 'How to upload documents?',
      'answer': 'Open a Case from the My Cases screen, go to the Documents tab, and click the "Upload Document" button.'
    },
    {
      'question': 'How does JusticeAI work?',
      'answer': 'JusticeAI is an AI-powered legal assistant. You can ask general legal questions and select categories to get preliminary legal information. Note that this is not official legal advice.'
    },
    {
      'question': 'How can I track my case?',
      'answer': 'Go to the Cases tab, select your active case, and view the "Progress" tab. It shows the visual status tracker from Registration to Closure.'
    }
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help & Support')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
              ),
              child: Row(
                children: [
                  const Icon(Icons.support_agent, color: Colors.white, size: 40),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Contact Support', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                      const SizedBox(height: 4),
                      Text('support@justiceconnect.com', style: TextStyle(color: Colors.white.withOpacity(0.8))),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            const Text('Frequently Asked Questions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
            const SizedBox(height: 16),
            ...faqs.map((faq) => _buildFaqCard(faq['question']!, faq['answer']!)),
          ],
        ),
      ),
    );
  }

  Widget _buildFaqCard(String question, String answer) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        title: Text(question, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
        iconColor: AppColors.primary,
        collapsedIconColor: AppColors.textSecondary,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0).copyWith(top: 0),
            child: Text(answer, style: const TextStyle(color: AppColors.textSecondary, height: 1.5)),
          ),
        ],
      ),
    );
  }
}
