class RecentVisitSummary {
  const RecentVisitSummary({
    required this.customerName,
    required this.checkInAtUtc,
    required this.status,
    required this.outcome,
  });

  final String customerName;
  final DateTime checkInAtUtc;
  final String status;
  final String outcome;

  factory RecentVisitSummary.fromJson(Map<String, dynamic> json) => RecentVisitSummary(
        customerName: json['customerName'] as String,
        checkInAtUtc: DateTime.parse(json['checkInAtUtc'] as String),
        status: json['status'] as String,
        outcome: json['outcome'] as String,
      );
}

class RecentOrderSummary {
  const RecentOrderSummary({
    required this.orderNumber,
    required this.customerName,
    required this.totalAmount,
    required this.createdAtUtc,
  });

  final String orderNumber;
  final String customerName;
  final double totalAmount;
  final DateTime createdAtUtc;

  factory RecentOrderSummary.fromJson(Map<String, dynamic> json) => RecentOrderSummary(
        orderNumber: json['orderNumber'] as String,
        customerName: json['customerName'] as String,
        totalAmount: (json['totalAmount'] as num).toDouble(),
        createdAtUtc: DateTime.parse(json['createdAtUtc'] as String),
      );
}

class RecentPaymentSummary {
  const RecentPaymentSummary({
    required this.paymentNumber,
    required this.customerName,
    required this.amount,
    required this.createdAtUtc,
  });

  final String paymentNumber;
  final String customerName;
  final double amount;
  final DateTime createdAtUtc;

  factory RecentPaymentSummary.fromJson(Map<String, dynamic> json) => RecentPaymentSummary(
        paymentNumber: json['paymentNumber'] as String,
        customerName: json['customerName'] as String,
        amount: (json['amount'] as num).toDouble(),
        createdAtUtc: DateTime.parse(json['createdAtUtc'] as String),
      );
}

class SalesRepDashboardSummary {
  const SalesRepDashboardSummary({
    required this.myCustomersCount,
    required this.myActiveCustomersCount,
    required this.myVisitsCount,
    required this.myInProgressVisitsCount,
    required this.myOrdersCount,
    required this.myTotalSales,
    required this.myPaymentsCount,
    required this.myApprovedPaymentsTotal,
    required this.myPendingPaymentsCount,
    required this.recentVisits,
    required this.recentOrders,
    required this.recentPayments,
  });

  final int myCustomersCount;
  final int myActiveCustomersCount;
  final int myVisitsCount;
  final int myInProgressVisitsCount;
  final int myOrdersCount;
  final double myTotalSales;
  final int myPaymentsCount;
  final double myApprovedPaymentsTotal;
  final int myPendingPaymentsCount;
  final List<RecentVisitSummary> recentVisits;
  final List<RecentOrderSummary> recentOrders;
  final List<RecentPaymentSummary> recentPayments;

  factory SalesRepDashboardSummary.fromJson(Map<String, dynamic> json) => SalesRepDashboardSummary(
        myCustomersCount: json['myCustomersCount'] as int,
        myActiveCustomersCount: json['myActiveCustomersCount'] as int,
        myVisitsCount: json['myVisitsCount'] as int,
        myInProgressVisitsCount: json['myInProgressVisitsCount'] as int,
        myOrdersCount: json['myOrdersCount'] as int,
        myTotalSales: (json['myTotalSales'] as num).toDouble(),
        myPaymentsCount: json['myPaymentsCount'] as int,
        myApprovedPaymentsTotal: (json['myApprovedPaymentsTotal'] as num).toDouble(),
        myPendingPaymentsCount: json['myPendingPaymentsCount'] as int,
        recentVisits: (json['recentVisits'] as List)
            .map((e) => RecentVisitSummary.fromJson(e as Map<String, dynamic>))
            .toList(),
        recentOrders: (json['recentOrders'] as List)
            .map((e) => RecentOrderSummary.fromJson(e as Map<String, dynamic>))
            .toList(),
        recentPayments: (json['recentPayments'] as List)
            .map((e) => RecentPaymentSummary.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
