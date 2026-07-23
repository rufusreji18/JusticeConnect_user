import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/constants.dart';
import '../../services/supabase_service.dart';
import '../../services/payment_service.dart';
import '../../models/lawyer.dart';
import '../../models/case.dart';

class BookingScreen extends StatefulWidget {
  final Lawyer lawyer;

  const BookingScreen({Key? key, required this.lawyer}) : super(key: key);

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTime? _selectedDate;
  String? _selectedTime;
  String _meetingType = 'Online';
  String? _linkedCaseId;

  List<CaseModel> _userCases = [];
  bool _isLoadingCases = false;

  final List<String> _timeSlots = [
    "09:30 AM",
    "11:00 AM",
    "12:30 PM",
    "02:30 PM",
    "04:00 PM",
    "05:30 PM",
  ];

  @override
  void initState() {
    super.initState();
    _loadUserCases();
  }

  Future<void> _loadUserCases() async {
    setState(() {
      _isLoadingCases = true;
    });
    final service = Provider.of<SupabaseService>(context, listen: false);
    final cases = await service.getCases();
    if (mounted) {
      setState(() {
        _userCases = cases.where((c) => c.status.toLowerCase() == 'accepted' || c.status.toLowerCase() == 'active').toList();
        _isLoadingCases = false;
      });
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now().add(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _handleBookingPayment() async {
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a date for the consultation"), backgroundColor: AppColors.error),
      );
      return;
    }
    if (_selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select an available time slot"), backgroundColor: AppColors.error),
      );
      return;
    }

    // Show loading overlay
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(child: CircularProgressIndicator()),
    );

    final service = Provider.of<SupabaseService>(context, listen: false);
    final user = service.currentUser;

    try {
      // 1. Create a Pending Appointment in database
      final appt = await service.bookAppointment(
        lawyerId: widget.lawyer.lawyerId,
        caseId: _linkedCaseId,
        date: _selectedDate!,
        time: _selectedTime!,
        meetingType: _meetingType,
      );

      if (!mounted) return;
      Navigator.pop(context); // Close loading indicator

      // 2. Launch Razorpay payment sheet via PaymentService
      PaymentService().startPayment(
        context: context,
        amount: widget.lawyer.consultationFee,
        appointmentId: appt.appointmentId,
        userName: user?.fullName ?? 'Citizen Client',
        userEmail: user?.email ?? 'client@justiceconnect.com',
        userPhone: user?.phone ?? '9999988888',
        onSuccess: (transactionId) async {
          // Show database loading again
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (ctx) => const Center(child: CircularProgressIndicator()),
          );

          // 3. Update appointment to Confirmed and log payments record
          await service.confirmPayment(
            appointmentId: appt.appointmentId,
            amount: widget.lawyer.consultationFee,
            method: 'Razorpay PG',
            transactionId: transactionId,
          );

          if (mounted) {
            Navigator.pop(context); // Close database loading
            _showSuccessOverlay();
          }
        },
        onFailure: (errorMessage) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Payment Failed: $errorMessage"),
              backgroundColor: AppColors.error,
            ),
          );
        },
      );
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Close loading
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Booking failed: $e"), backgroundColor: AppColors.error),
        );
      }
    }
  }

  void _showSuccessOverlay() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              const CircleAvatar(
                radius: 36,
                backgroundColor: Color(0xFFD1FAE5),
                child: Icon(Icons.check_circle_rounded, color: AppColors.success, size: 54),
              ),
              const SizedBox(height: 24),
              Text(
                "Booking Confirmed!",
                style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 12),
              Text(
                "Payment of ₹${widget.lawyer.consultationFee.toInt()} was processed successfully. You will receive notifications regarding updates.",
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondary, height: 1.45),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx); // pop success dialog
                  Navigator.pushReplacementNamed(context, '/appointments'); // go to appointments screen
                },
                child: const Text("View Appointments"),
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
        title: const Text("Book Consultation"),
      ),
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Lawyer card summary
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundImage: lawyer.profilePhoto != null ? NetworkImage(lawyer.profilePhoto!) : null,
                      child: lawyer.profilePhoto == null ? const Icon(Icons.person) : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lawyer.fullName ?? 'Lawyer',
                            style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            lawyer.specialization.join(', '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Consultation Fee: ₹${lawyer.consultationFee.toInt()}",
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Date picker field
            Text(
              "Select Date",
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 10),
            InkWell(
              onTap: _selectDate,
              child: Card(
                elevation: 0.5,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: AppColors.border.withOpacity(0.8)),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.calendar_month_rounded, color: AppColors.primary),
                          const SizedBox(width: 12),
                          Text(
                            _selectedDate != null
                                ? DateFormat('EEEE, dd MMMM yyyy').format(_selectedDate!)
                                : "Choose consultation date",
                            style: TextStyle(
                              color: _selectedDate != null ? AppColors.textPrimary : AppColors.textLight,
                              fontWeight: _selectedDate != null ? FontWeight.w600 : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textLight),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Time Slots Grid
            Text(
              "Select Time Slot",
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 2.2,
              ),
              itemCount: _timeSlots.length,
              itemBuilder: (context, idx) {
                final slot = _timeSlots[idx];
                final isSelected = _selectedTime == slot;
                return ChoiceChip(
                  label: Text(
                    slot,
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: AppColors.primary,
                  backgroundColor: Colors.white,
                  checkmarkColor: Colors.white,
                  showCheckmark: false,
                  side: BorderSide(color: isSelected ? AppColors.primary : AppColors.border),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  onSelected: (selected) {
                    setState(() {
                      _selectedTime = selected ? slot : null;
                    });
                  },
                );
              },
            ),
            const SizedBox(height: 24),

            // Meeting Type
            Text(
              "Consultation Type",
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildMeetingTypeCard("Online", Icons.videocam_rounded, "Virtual meeting link will be generated"),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMeetingTypeCard("Offline", Icons.home_work_rounded, "In-office face-to-face counsel session"),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Link Case Dropdown
            Text(
              "Link Case (Optional)",
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            _isLoadingCases
                ? const Center(child: LinearProgressIndicator())
                : DropdownButtonFormField<String>(
                    value: _linkedCaseId,
                    items: [
                      const DropdownMenuItem<String>(
                        value: null,
                        child: Text("None (General Query consultation)"),
                      ),
                      ..._userCases.map((c) => DropdownMenuItem(
                            value: c.caseId,
                            child: Text(c.caseTitle, overflow: TextOverflow.ellipsis),
                          ))
                    ],
                    onChanged: (val) {
                      setState(() {
                        _linkedCaseId = val;
                      });
                    },
                    decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 16)),
                  ),
            const SizedBox(height: 36),

            // Proceed to payment checkout
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 52),
              ),
              onPressed: _handleBookingPayment,
              child: Text("Proceed to Pay ₹${lawyer.consultationFee.toInt()}"),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildMeetingTypeCard(String type, IconData icon, String desc) {
    final isSelected = _meetingType == type;
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isSelected ? AppColors.primary : AppColors.border,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: () {
          setState(() {
            _meetingType = type;
          });
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: isSelected ? AppColors.primary : AppColors.textLight, size: 24),
              const SizedBox(height: 12),
              Text(
                "$type Meeting",
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 4),
              Text(
                desc,
                style: TextStyle(fontSize: 10, color: AppColors.textSecondary, height: 1.3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
