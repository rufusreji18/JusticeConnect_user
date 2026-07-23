class Payment {
  final String paymentId;
  final String appointmentId;
  final String userId;
  final String lawyerId;
  final double amount;
  final String paymentMethod;
  final String transactionId;
  final String paymentStatus; // 'Pending', 'Success', 'Failed', 'Refunded'
  final DateTime paymentDate;

  Payment({
    required this.paymentId,
    required this.appointmentId,
    required this.userId,
    required this.lawyerId,
    required this.amount,
    required this.paymentMethod,
    required this.transactionId,
    required this.paymentStatus,
    required this.paymentDate,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      paymentId: json['payment_id'] as String,
      appointmentId: json['appointment_id'] as String,
      userId: json['user_id'] as String,
      lawyerId: json['lawyer_id'] as String,
      amount: (json['amount'] as num? ?? 0.0).toDouble(),
      paymentMethod: json['payment_method'] as String? ?? 'Razorpay',
      transactionId: json['transaction_id'] as String? ?? '',
      paymentStatus: json['payment_status'] as String? ?? 'Pending',
      paymentDate: json['payment_date'] != null ? DateTime.parse(json['payment_date'] as String) : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'payment_id': paymentId,
      'appointment_id': appointmentId,
      'user_id': userId,
      'lawyer_id': lawyerId,
      'amount': amount,
      'payment_method': paymentMethod,
      'transaction_id': transactionId,
      'payment_status': paymentStatus,
      'payment_date': paymentDate.toIso8601String(),
    };
  }
}
