import '../../../orders/data/models/order.dart' show PaymentType;
import '../../../payments/data/models/payment.dart' show PaymentMethod, PaymentStatus;
import 'visit.dart';

class VisitTimelineOrder {
  const VisitTimelineOrder({
    required this.id,
    required this.orderNumber,
    required this.totalAmount,
    required this.paymentType,
    required this.createdAtUtc,
  });

  final String id;
  final String orderNumber;
  final double totalAmount;
  final PaymentType paymentType;
  final DateTime createdAtUtc;

  factory VisitTimelineOrder.fromJson(Map<String, dynamic> json) => VisitTimelineOrder(
        id: json['id'] as String,
        orderNumber: json['orderNumber'] as String,
        totalAmount: (json['totalAmount'] as num).toDouble(),
        paymentType: PaymentType.fromValue(json['paymentType'] as int),
        createdAtUtc: DateTime.parse(json['createdAtUtc'] as String),
      );
}

class VisitTimelinePayment {
  const VisitTimelinePayment({
    required this.id,
    required this.paymentNumber,
    required this.amount,
    required this.paymentMethod,
    required this.status,
    required this.rejectionReason,
    required this.createdAtUtc,
  });

  final String id;
  final String paymentNumber;
  final double amount;
  final PaymentMethod paymentMethod;
  final PaymentStatus status;
  final String? rejectionReason;
  final DateTime createdAtUtc;

  factory VisitTimelinePayment.fromJson(Map<String, dynamic> json) => VisitTimelinePayment(
        id: json['id'] as String,
        paymentNumber: json['paymentNumber'] as String,
        amount: (json['amount'] as num).toDouble(),
        paymentMethod: PaymentMethod.fromValue(json['paymentMethod'] as int),
        status: PaymentStatus.fromValue(json['status'] as int),
        rejectionReason: json['rejectionReason'] as String?,
        createdAtUtc: DateTime.parse(json['createdAtUtc'] as String),
      );
}

class VisitTimeline {
  const VisitTimeline({
    required this.visitId,
    required this.customerName,
    required this.checkInAtUtc,
    required this.checkOutAtUtc,
    required this.status,
    required this.outcome,
    required this.notes,
    required this.ordersCount,
    required this.paymentsCount,
    required this.orders,
    required this.payments,
  });

  final String visitId;
  final String customerName;
  final DateTime checkInAtUtc;
  final DateTime? checkOutAtUtc;
  final VisitStatus status;
  final VisitOutcome outcome;
  final String? notes;
  final int ordersCount;
  final int paymentsCount;
  final List<VisitTimelineOrder> orders;
  final List<VisitTimelinePayment> payments;

  factory VisitTimeline.fromJson(Map<String, dynamic> json) => VisitTimeline(
        visitId: json['visitId'] as String,
        customerName: json['customerName'] as String,
        checkInAtUtc: DateTime.parse(json['checkInAtUtc'] as String),
        checkOutAtUtc: json['checkOutAtUtc'] == null ? null : DateTime.parse(json['checkOutAtUtc'] as String),
        status: VisitStatus.fromValue(json['status'] as int),
        outcome: VisitOutcome.fromValue(json['outcome'] as int),
        notes: json['notes'] as String?,
        ordersCount: json['ordersCount'] as int,
        paymentsCount: json['paymentsCount'] as int,
        orders: (json['orders'] as List).map((e) => VisitTimelineOrder.fromJson(e as Map<String, dynamic>)).toList(),
        payments: (json['payments'] as List)
            .map((e) => VisitTimelinePayment.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
