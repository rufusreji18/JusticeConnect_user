import 'package:flutter/material.dart';
import '../utils/constants.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final double fontSize;
  
  const StatusBadge({
    super.key, 
    required this.status,
    this.fontSize = 12.0,
  });

  Color _getColor() {
    switch (status.toLowerCase()) {
      case 'confirmed':
      case 'completed':
      case 'verified':
      case 'resolved':
      case 'closed':
        return AppColors.success;
      case 'pending':
      case 'pending verification':
      case 'upcoming':
        return AppColors.pending;
      case 'in progress':
      case 'accepted':
        return AppColors.secondary;
      case 'cancelled':
      case 'rejected':
      case 'error':
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColor();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
