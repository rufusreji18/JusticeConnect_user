import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/lawyer_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';

class LawyerProfileScreen extends StatelessWidget {
  const LawyerProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final String lawyerId = ModalRoute.of(context)!.settings.arguments as String;
    final lawyerProvider = Provider.of<LawyerProvider>(context, listen: false);
    final lawyer = lawyerProvider.getLawyerById(lawyerId);

    if (lawyer == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('Lawyer not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lawyer Profile'),
        elevation: 0,
        backgroundColor: AppColors.primary,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Section
            Container(
              color: AppColors.primary,
              width: double.infinity,
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundImage: lawyer.userProfile?.profileImage != null ? NetworkImage(lawyer.userProfile!.profileImage!) : null,
                    child: lawyer.userProfile?.profileImage == null ? const Icon(Icons.person, size: 50) : null,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        lawyer.userProfile?.name ?? 'Unknown Lawyer',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (lawyer.verificationStatus == 'Verified')
                        const Icon(Icons.verified, color: Colors.blue, size: 24),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    lawyer.specialization ?? 'General Practice',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            
            // Details Section
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatColumn('Experience', '${lawyer.experienceYears} Years'),
                      _buildStatColumn('Rating', '${lawyer.rating} ⭐'),
                      _buildStatColumn('Fee', '₹${lawyer.consultationFee.toInt()}'),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 24),
                  
                  // About
                  const Text(
                    'About',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    lawyer.bio ?? 'No bio provided.',
                    style: const TextStyle(color: AppColors.textSecondary, height: 1.5),
                  ),
                  const SizedBox(height: 24),

                  // Info Cards
                  _buildInfoCard(Icons.location_on, 'Location', lawyer.location ?? 'Unknown'),
                  _buildInfoCard(Icons.badge, 'Bar Council No', lawyer.barCouncilNumber ?? 'N/A'),
                  _buildInfoCard(Icons.language, 'Languages', lawyer.languages ?? 'English'),
                  
                  const SizedBox(height: 24),
                  const Text(
                    'Practice Areas',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: (lawyer.specialization?.split(',') ?? ['General']).map((area) => Chip(
                      label: Text(area.trim()),
                      backgroundColor: AppColors.primary.withOpacity(0.05),
                      side: BorderSide(color: AppColors.primary.withOpacity(0.2)),
                    )).toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5)),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: CustomButton(
                text: 'Chat',
                isOutlined: true,
                onPressed: () {
                  Navigator.pushNamed(context, '/chat_room', arguments: lawyer.id);
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: CustomButton(
                text: 'Book Appointment',
                onPressed: () {
                  Navigator.pushNamed(context, '/book_appointment', arguments: lawyer.id);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatColumn(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _buildInfoCard(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
