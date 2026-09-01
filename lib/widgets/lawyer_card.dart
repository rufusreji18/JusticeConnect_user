import 'package:flutter/material.dart';
import '../models/lawyer_model.dart';
import '../utils/constants.dart';

class LawyerCard extends StatelessWidget {
  final LawyerModel lawyer;
  final VoidCallback onTap;

  const LawyerCard({
    super.key,
    required this.lawyer,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 30,
                backgroundImage: lawyer.userProfile?.profileImage != null ? NetworkImage(lawyer.userProfile!.profileImage!) : null,
                backgroundColor: Colors.grey[200],
                child: lawyer.userProfile?.profileImage == null ? const Icon(Icons.person) : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            lawyer.userProfile?.name ?? 'Unknown Lawyer',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        if (lawyer.verificationStatus == 'Verified')
                          const Icon(Icons.verified, color: AppColors.secondary, size: 18),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      lawyer.specialization ?? 'General',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.star, color: AppColors.warning, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          lawyer.rating.toString(),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        const SizedBox(width: 16),
                        const Icon(Icons.work_outline, color: AppColors.textSecondary, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          '${lawyer.experienceYears} yrs',
                          style: const TextStyle(fontSize: 13),
                        ),
                        const Spacer(),
                        Text(
                          '₹${lawyer.consultationFee.toInt()}',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
