import 'customer.dart' show CustomerStatus;

enum CustomerCreditExposureLevel {
  settledOrCredit(1),
  outstandingWithinLimit(2),
  nearCreditLimit(3),
  overCreditLimit(4),
  unboundedExposure(5);

  const CustomerCreditExposureLevel(this.value);

  final int value;

  static CustomerCreditExposureLevel fromValue(int value) =>
      CustomerCreditExposureLevel.values.firstWhere((e) => e.value == value);

  String get label => switch (this) {
        CustomerCreditExposureLevel.settledOrCredit => 'Settled / Credit',
        CustomerCreditExposureLevel.outstandingWithinLimit => 'Outstanding (Within Limit)',
        CustomerCreditExposureLevel.nearCreditLimit => 'Near Credit Limit',
        CustomerCreditExposureLevel.overCreditLimit => 'Over Credit Limit',
        CustomerCreditExposureLevel.unboundedExposure => 'Unbounded Exposure',
      };
}

class CustomerCreditProfile {
  const CustomerCreditProfile({
    required this.customerId,
    required this.customerName,
    required this.customerCode,
    required this.customerStatus,
    required this.assignedSalesRepId,
    required this.assignedSalesRepName,
    required this.openingBalance,
    required this.totalOrders,
    required this.approvedPayments,
    required this.currentBalance,
    required this.creditLimit,
    required this.remainingCredit,
    required this.creditUtilizationRatio,
    required this.overLimitAmount,
    required this.exposureLevel,
    required this.requiresAdministrativeAttention,
    required this.canStartVisit,
    required this.canCreateOrder,
    required this.canCreatePayment,
    required this.hasInProgressVisit,
    required this.pendingPaymentsCount,
    required this.pendingPaymentsAmount,
    required this.approvalBlockedPendingPaymentsCount,
    required this.approvalBlockedPendingPaymentsAmount,
    required this.lastOrderDateUtc,
    required this.lastApprovedPaymentDateUtc,
    required this.daysSinceLastApprovedPayment,
    required this.recommendedAction,
  });

  final String customerId;
  final String customerName;
  final String customerCode;
  final CustomerStatus customerStatus;
  final String assignedSalesRepId;
  final String assignedSalesRepName;
  final double openingBalance;
  final double totalOrders;
  final double approvedPayments;
  final double currentBalance;
  final double creditLimit;
  final double? remainingCredit;
  final double? creditUtilizationRatio;
  final double? overLimitAmount;
  final CustomerCreditExposureLevel exposureLevel;
  final bool requiresAdministrativeAttention;
  final bool canStartVisit;
  final bool canCreateOrder;
  final bool canCreatePayment;
  final bool hasInProgressVisit;
  final int pendingPaymentsCount;
  final double pendingPaymentsAmount;
  final int approvalBlockedPendingPaymentsCount;
  final double approvalBlockedPendingPaymentsAmount;
  final DateTime? lastOrderDateUtc;
  final DateTime? lastApprovedPaymentDateUtc;
  final int? daysSinceLastApprovedPayment;
  final String recommendedAction;

  factory CustomerCreditProfile.fromJson(Map<String, dynamic> json) => CustomerCreditProfile(
        customerId: json['customerId'] as String,
        customerName: json['customerName'] as String,
        customerCode: json['customerCode'] as String,
        customerStatus: CustomerStatus.fromValue(json['customerStatus'] as int),
        assignedSalesRepId: json['assignedSalesRepId'] as String,
        assignedSalesRepName: json['assignedSalesRepName'] as String,
        openingBalance: (json['openingBalance'] as num).toDouble(),
        totalOrders: (json['totalOrders'] as num).toDouble(),
        approvedPayments: (json['approvedPayments'] as num).toDouble(),
        currentBalance: (json['currentBalance'] as num).toDouble(),
        creditLimit: (json['creditLimit'] as num).toDouble(),
        remainingCredit: (json['remainingCredit'] as num?)?.toDouble(),
        creditUtilizationRatio: (json['creditUtilizationRatio'] as num?)?.toDouble(),
        overLimitAmount: (json['overLimitAmount'] as num?)?.toDouble(),
        exposureLevel: CustomerCreditExposureLevel.fromValue(json['exposureLevel'] as int),
        requiresAdministrativeAttention: json['requiresAdministrativeAttention'] as bool,
        canStartVisit: json['canStartVisit'] as bool,
        canCreateOrder: json['canCreateOrder'] as bool,
        canCreatePayment: json['canCreatePayment'] as bool,
        hasInProgressVisit: json['hasInProgressVisit'] as bool,
        pendingPaymentsCount: json['pendingPaymentsCount'] as int,
        pendingPaymentsAmount: (json['pendingPaymentsAmount'] as num).toDouble(),
        approvalBlockedPendingPaymentsCount: json['approvalBlockedPendingPaymentsCount'] as int,
        approvalBlockedPendingPaymentsAmount: (json['approvalBlockedPendingPaymentsAmount'] as num).toDouble(),
        lastOrderDateUtc: json['lastOrderDateUtc'] == null ? null : DateTime.parse(json['lastOrderDateUtc'] as String),
        lastApprovedPaymentDateUtc: json['lastApprovedPaymentDateUtc'] == null
            ? null
            : DateTime.parse(json['lastApprovedPaymentDateUtc'] as String),
        daysSinceLastApprovedPayment: json['daysSinceLastApprovedPayment'] as int?,
        recommendedAction: json['recommendedAction'] as String,
      );
}
