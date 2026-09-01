import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/lawyer_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';

class BookAppointmentScreen extends StatefulWidget {
  const BookAppointmentScreen({super.key});

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  DateTime? _selectedDate;
  String? _selectedTime;
  String _appointmentType = 'Online';
  
  final List<String> _timeSlots = ['09:00 AM', '10:30 AM', '11:00 AM', '02:00 PM', '04:30 PM'];

  @override
  Widget build(BuildContext context) {
    final String lawyerId = ModalRoute.of(context)!.settings.arguments as String;
    final lawyer = Provider.of<LawyerProvider>(context, listen: false).getLawyerById(lawyerId);

    if (lawyer == null) return const Scaffold(body: Center(child: Text('Lawyer not found')));

    return Scaffold(
      appBar: AppBar(title: const Text('Book Appointment')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Lawyer Summary
            Row(
              children: [
                CircleAvatar(backgroundImage: NetworkImage(lawyer.userProfile?.profileImage ?? 'https://i.pravatar.cc/150'), radius: 30),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(lawyer.userProfile?.name ?? 'Lawyer', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
                      Text(lawyer.specialization ?? '', style: const TextStyle(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Step 1: Date
            const Text('1. Select Date', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary)),
            const SizedBox(height: 12),
            InkWell(
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now().add(const Duration(days: 1)),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 30)),
                );
                if (date != null) setState(() => _selectedDate = date);
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _selectedDate == null ? 'Choose a Date' : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                      style: TextStyle(color: _selectedDate == null ? AppColors.textSecondary : AppColors.textPrimary),
                    ),
                    const Icon(Icons.calendar_today, color: AppColors.primary),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Step 2: Time
            const Text('2. Select Time', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _timeSlots.map((time) {
                final isSelected = _selectedTime == time;
                return ChoiceChip(
                  label: Text(time),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) setState(() => _selectedTime = time);
                  },
                  selectedColor: AppColors.primary.withOpacity(0.2),
                  checkmarkColor: AppColors.primary,
                );
              }).toList(),
            ),
            const SizedBox(height: 32),

            // Step 3: Type
            const Text('3. Consultation Type', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('Online'),
                    value: 'Online',
                    groupValue: _appointmentType,
                    onChanged: (val) => setState(() => _appointmentType = val!),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('Offline'),
                    value: 'Offline',
                    groupValue: _appointmentType,
                    onChanged: (val) => setState(() => _appointmentType = val!),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Summary
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.05),
                borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
                border: Border.all(color: AppColors.primary.withOpacity(0.2)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Consultation Fee', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text('₹${lawyer.consultationFee.toInt()}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 18)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            
            SizedBox(
              width: double.infinity,
              child: CustomButton(
                text: 'Proceed to Payment',
                onPressed: () {
                  if (_selectedDate == null || _selectedTime == null) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select date and time')));
                    return;
                  }
                  Navigator.pushNamed(
                    context, 
                    '/mock_payment',
                    arguments: {
                      'lawyerId': lawyer.id,
                      'lawyerName': lawyer.userProfile?.name ?? 'Lawyer',
                      'date': _selectedDate,
                      'time': _selectedTime,
                      'type': _appointmentType,
                      'fee': lawyer.consultationFee,
                    }
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
