import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/appointment_model.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';

class AppointmentConfirmationScreen extends StatefulWidget {
  const AppointmentConfirmationScreen({super.key});

  @override
  State<AppointmentConfirmationScreen> createState() => _AppointmentConfirmationScreenState();
}

class _AppointmentConfirmationScreenState extends State<AppointmentConfirmationScreen> {
  bool _isSaved = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isSaved) {
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      final userId = Provider.of<AuthProvider>(context, listen: false).userProfile?.id ?? '';
      final appointment = AppointmentModel(
        id: 'APP-${DateTime.now().millisecondsSinceEpoch}',
        userId: userId,
        lawyerId: args['lawyerId'],
        appointmentDate: args['date'] as DateTime,
        appointmentTime: args['time'] as String,
        appointmentType: args['type'] as String,
        status: 'Confirmed',
        consultationFee: args['fee'] as double,
        meetingLink: args['type'] == 'Online' ? 'https://meet.google.com/mock-link' : null,
      );
      
      // Save it to provider
      Provider.of<AppointmentProvider>(context, listen: false).bookAppointment(appointment);
      _isSaved = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final date = args['date'] as DateTime;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle, color: AppColors.success, size: 80),
              const SizedBox(height: 24),
              const Text(
                'Payment Successful',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.success),
              ),
              const SizedBox(height: 8),
              Text('Transaction ID: JC2026${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}', style: const TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 48),
              
              // Ticket details
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
                ),
                child: Column(
                  children: [
                    const Text('Appointment Confirmed', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 16),
                    _buildRow('Lawyer', args['lawyerName']),
                    const SizedBox(height: 12),
                    _buildRow('Date', DateFormat('dd MMM yyyy').format(date)),
                    const SizedBox(height: 12),
                    _buildRow('Time', args['time']),
                    const SizedBox(height: 12),
                    _buildRow('Type', args['type']),
                    if (args['type'] == 'Online') ...[
                      const SizedBox(height: 12),
                      _buildRow('Meeting Link', 'Available on dashboard'),
                    ]
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: CustomButton(
                  text: 'View Appointments',
                  onPressed: () {
                    Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
                    // Navigate to appointments tab in wrapper - not easily done without global state for nav,
                    // but we go to home.
                  },
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: CustomButton(
                  text: 'Back to Home',
                  isOutlined: true,
                  onPressed: () {
                    Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}
