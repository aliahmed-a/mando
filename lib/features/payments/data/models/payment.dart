enum PaymentMethod {
  cash(1),
  bankTransfer(2),
  electronicPayment(3);

  const PaymentMethod(this.value);

  final int value;

  static PaymentMethod fromValue(int value) => PaymentMethod.values.firstWhere((e) => e.value == value);

  String get label => switch (this) {
        PaymentMethod.cash => 'Cash',
        PaymentMethod.bankTransfer => 'Bank Transfer',
        PaymentMethod.electronicPayment => 'Electronic Payment',
      };

  bool get requiresReference => this != PaymentMethod.cash;
}

enum PaymentStatus {
  pending(1),
  approved(2),
  rejected(3),
  reversed(4);

  const PaymentStatus(this.value);

  final int value;

  static PaymentStatus fromValue(int value) => PaymentStatus.values.firstWhere((e) => e.value == value);

  String get label => switch (this) {
        PaymentStatus.pending => 'Pending',
        PaymentStatus.approved => 'Approved',
        PaymentStatus.rejected => 'Rejected',
        PaymentStatus.reversed => 'Reversed',
      };
}

class Payment {
  const Payment({
    required this.id,
    required this.paymentNumber,
    required this.visitId,
    required this.customerName,
    required this.amount,
    required this.paymentMethod,
    required this.status,
    required this.reference,
    required this.notes,
    required this.rejectionReason,
    required this.reviewedByUserName,
    required this.reviewedAtUtc,
    required this.createdAtUtc,
  });

  final String id;
  final String paymentNumber;
  final String visitId;
  final String customerName;
  final double amount;
  final PaymentMethod paymentMethod;
  final PaymentStatus status;
  final String? reference;
  final String? notes;
  final String? rejectionReason;
  final String? reviewedByUserName;
  final DateTime? reviewedAtUtc;
  final DateTime createdAtUtc;

  factory Payment.fromJson(Map<String, dynamic> json) => Payment(
        id: json['id'] as String,
        paymentNumber: json['paymentNumber'] as String,
        visitId: json['visitId'] as String,
        customerName: json['customerName'] as String,
        amount: (json['amount'] as num).toDouble(),
        paymentMethod: PaymentMethod.fromValue(json['paymentMethod'] as int),
        status: PaymentStatus.fromValue(json['status'] as int),
        reference: json['reference'] as String?,
        notes: json['notes'] as String?,
        rejectionReason: json['rejectionReason'] as String?,
        reviewedByUserName: json['reviewedByUserName'] as String?,
        reviewedAtUtc: json['reviewedAtUtc'] == null ? null : DateTime.parse(json['reviewedAtUtc'] as String),
        createdAtUtc: DateTime.parse(json['createdAtUtc'] as String),
      );
}
