import 'package:flutter/material.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';

class MockPaymentScreen extends StatefulWidget {
  const MockPaymentScreen({super.key});

  @override
  State<MockPaymentScreen> createState() => _MockPaymentScreenState();
}

class _MockPaymentScreenState extends State<MockPaymentScreen> {
  bool _isProcessing = false;
  String _selectedMethod = 'UPI';

  void _processPayment(Map<String, dynamic> args) async {
    setState(() => _isProcessing = true);
    // Simulate payment gateway delay
    await Future.delayed(const Duration(seconds: 2));
    
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/appointment_confirmation', arguments: args);
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final fee = args['fee'] as double;

    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: _isProcessing
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Processing Payment...', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
                  ),
                  child: Column(
                    children: [
                      const Text('Total Amount', style: TextStyle(color: Colors.white70, fontSize: 16)),
                      const SizedBox(height: 8),
                      Text('₹${fee.toInt()}', style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                const Text('Select Payment Method', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                _buildMethodCard('UPI', Icons.account_balance_wallet),
                _buildMethodCard('Card', Icons.credit_card),
                _buildMethodCard('Net Banking', Icons.account_balance),
                const SizedBox(height: 32),
                CustomButton(
                  text: 'Pay Now',
                  onPressed: () => _processPayment(args),
                ),
              ],
            ),
    );
  }

  Widget _buildMethodCard(String title, IconData icon) {
    final isSelected = _selectedMethod == title;
    return Card(
      elevation: isSelected ? 2 : 0,
      color: isSelected ? AppColors.primary.withOpacity(0.05) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
        side: BorderSide(color: isSelected ? AppColors.primary : Colors.grey.shade300),
      ),
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: () => setState(() => _selectedMethod = title),
        leading: Icon(icon, color: isSelected ? AppColors.primary : AppColors.textSecondary),
        title: Text(title, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
        trailing: isSelected ? const Icon(Icons.check_circle, color: AppColors.primary) : null,
      ),
    );
  }
}
