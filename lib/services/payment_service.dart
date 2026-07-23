import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../core/env.dart';
import 'supabase_service.dart';

class PaymentService {
  late Razorpay _razorpay;
  Function(String transactionId)? _onSuccess;
  Function(String errorMessage)? _onFailure;

  static final PaymentService _instance = PaymentService._internal();
  factory PaymentService() => _instance;
  PaymentService._internal() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    print("Razorpay: Success response: ${response.paymentId}");
    if (_onSuccess != null) {
      _onSuccess!(response.paymentId ?? "tx_razorpay_${DateTime.now().millisecondsSinceEpoch}");
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    print("Razorpay: Error response: ${response.message}");
    if (_onFailure != null) {
      _onFailure!(response.message ?? "Payment failed or was cancelled.");
    }
  }

  // Launch payment checkout
  void startPayment({
    required BuildContext context,
    required double amount,
    required String appointmentId,
    required String userName,
    required String userEmail,
    required String userPhone,
    required Function(String transactionId) onSuccess,
    required Function(String error) onFailure,
  }) {
    _onSuccess = onSuccess;
    _onFailure = onFailure;

    // Use Mock Modal Checkout if running in mock mode or on desktop/unsupported platforms
    if (SupabaseService().useMockMode) {
      _showMockPaymentModal(context, amount, appointmentId, userName, userEmail, userPhone);
      return;
    }

    try {
      final options = {
        'key': Env.razorpayKeyId,
        'amount': (amount * 100).toInt(), // in paise
        'name': 'JusticeConnect',
        'description': 'Legal Consultation Fee',
        'prefill': {
          'contact': userPhone.isNotEmpty ? userPhone : '9999999999',
          'email': userEmail,
          'name': userName
        },
        'external': {
          'wallets': ['paytm']
        }
      };

      _razorpay.open(options);
    } catch (e) {
      print("Razorpay native failed to open, launching mock fallback: $e");
      _showMockPaymentModal(context, amount, appointmentId, userName, userEmail, userPhone);
    }
  }

  // Clear references
  void dispose() {
    _razorpay.clear();
  }

  // Mock Payment Flow Overlay
  void _showMockPaymentModal(
    BuildContext context,
    double amount,
    String appointmentId,
    String userName,
    String userEmail,
    String userPhone,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetCtx) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              const Icon(
                Icons.account_balance_wallet_outlined,
                size: 48,
                color: Color(0xFF1E3A8A),
              ),
              const SizedBox(height: 12),
              const Text(
                "JusticeConnect Checkout",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Simulating Razorpay Payment Gateway",
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 24),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Amount Due:",
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    Text(
                      "₹${amount.toStringAsFixed(2)}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Color(0xFF1E3A8A),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(sheetCtx);
                        if (_onFailure != null) {
                          _onFailure!("Payment cancelled by user.");
                        }
                      },
                      child: const Text("Cancel"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1E3A8A),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(sheetCtx);
                        final txId = "pay_mock_${DateTime.now().millisecondsSinceEpoch}";
                        if (_onSuccess != null) {
                          _onSuccess!(txId);
                        }
                      },
                      child: const Text("Pay Success"),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }
}
