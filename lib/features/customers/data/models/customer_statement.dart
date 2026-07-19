import '../../../payments/data/models/payment.dart' show PaymentMethod, PaymentStatus;

class CustomerStatementOrder {
  const CustomerStatementOrder({
    required this.id,
    required this.orderNumber,
    required this.visitId,
    required this.totalAmount,
    required this.createdAtUtc,
  });

  final String id;
  final String orderNumber;
  final String visitId;
  final double totalAmount;
  final DateTime createdAtUtc;

  factory CustomerStatementOrder.fromJson(Map<String, dynamic> json) => CustomerStatementOrder(
        id: json['id'] as String,
        orderNumber: json['orderNumber'] as String,
        visitId: json['visitId'] as String,
        totalAmount: (json['totalAmount'] as num).toDouble(),
        createdAtUtc: DateTime.parse(json['createdAtUtc'] as String),
      );
}

class CustomerStatementPayment {
  const CustomerStatementPayment({
    required this.id,
    required this.paymentNumber,
    required this.visitId,
    required this.amount,
    required this.paymentMethod,
    required this.status,
    required this.reference,
    required this.createdAtUtc,
    required this.reviewedAtUtc,
  });

  final String id;
  final String paymentNumber;
  final String visitId;
  final double amount;
  final PaymentMethod paymentMethod;
  final PaymentStatus status;
  final String? reference;
  final DateTime createdAtUtc;
  final DateTime? reviewedAtUtc;

  factory CustomerStatementPayment.fromJson(Map<String, dynamic> json) => CustomerStatementPayment(
        id: json['id'] as String,
        paymentNumber: json['paymentNumber'] as String,
        visitId: json['visitId'] as String,
        amount: (json['amount'] as num).toDouble(),
        paymentMethod: PaymentMethod.fromValue(json['paymentMethod'] as int),
        status: PaymentStatus.fromValue(json['status'] as int),
        reference: json['reference'] as String?,
        createdAtUtc: DateTime.parse(json['createdAtUtc'] as String),
        reviewedAtUtc: json['reviewedAtUtc'] == null ? null : DateTime.parse(json['reviewedAtUtc'] as String),
      );
}

class CustomerStatement {
  const CustomerStatement({
    required this.customerId,
    required this.customerName,
    required this.customerCode,
    required this.assignedSalesRepId,
    required this.assignedSalesRepName,
    required this.openingBalance,
    required this.totalOrders,
    required this.approvedPayments,
    required this.currentBalance,
    required this.ordersCount,
    required this.paymentsCount,
    required this.recentOrders,
    required this.recentPayments,
  });

  final String customerId;
  final String customerName;
  final String customerCode;
  final String assignedSalesRepId;
  final String assignedSalesRepName;
  final double openingBalance;
  final double totalOrders;
  final double approvedPayments;
  final double currentBalance;
  final int ordersCount;
  final int paymentsCount;
  final List<CustomerStatementOrder> recentOrders;
  final List<CustomerStatementPayment> recentPayments;

  factory CustomerStatement.fromJson(Map<String, dynamic> json) => CustomerStatement(
        customerId: json['customerId'] as String,
        customerName: json['customerName'] as String,
        customerCode: json['customerCode'] as String,
        assignedSalesRepId: json['assignedSalesRepId'] as String,
        assignedSalesRepName: json['assignedSalesRepName'] as String,
        openingBalance: (json['openingBalance'] as num).toDouble(),
        totalOrders: (json['totalOrders'] as num).toDouble(),
        approvedPayments: (json['approvedPayments'] as num).toDouble(),
        currentBalance: (json['currentBalance'] as num).toDouble(),
        ordersCount: json['ordersCount'] as int,
        paymentsCount: json['paymentsCount'] as int,
        recentOrders:
            (json['recentOrders'] as List).map((e) => CustomerStatementOrder.fromJson(e as Map<String, dynamic>)).toList(),
        recentPayments: (json['recentPayments'] as List)
            .map((e) => CustomerStatementPayment.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
