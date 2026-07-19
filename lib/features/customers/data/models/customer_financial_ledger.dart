import '../../../orders/data/models/order.dart' show OrderStatus;
import '../../../payments/data/models/payment.dart' show PaymentMethod, PaymentStatus;

enum CustomerFinancialLedgerEntryType {
  openingBalanceApplied(1),
  openingBalanceAdjusted(2),
  orderBooked(3),
  approvedPaymentApplied(4);

  const CustomerFinancialLedgerEntryType(this.value);

  final int value;

  static CustomerFinancialLedgerEntryType fromValue(int value) =>
      CustomerFinancialLedgerEntryType.values.firstWhere((e) => e.value == value);

  String get label => switch (this) {
        CustomerFinancialLedgerEntryType.openingBalanceApplied => 'Opening Balance',
        CustomerFinancialLedgerEntryType.openingBalanceAdjusted => 'Opening Balance Adjustment',
        CustomerFinancialLedgerEntryType.orderBooked => 'Order Booked',
        CustomerFinancialLedgerEntryType.approvedPaymentApplied => 'Payment Approved',
      };
}

class CustomerFinancialLedgerEntry {
  const CustomerFinancialLedgerEntry({
    required this.occurredAtUtc,
    required this.entryType,
    required this.entityId,
    required this.visitId,
    required this.referenceNumber,
    required this.description,
    required this.deltaAmount,
    required this.runningBalance,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.orderStatus,
    required this.actorUserId,
    required this.actorUserName,
    required this.comment,
  });

  final DateTime occurredAtUtc;
  final CustomerFinancialLedgerEntryType entryType;
  final String? entityId;
  final String? visitId;
  final String? referenceNumber;
  final String description;
  final double deltaAmount;
  final double runningBalance;
  final PaymentMethod? paymentMethod;
  final PaymentStatus? paymentStatus;
  final OrderStatus? orderStatus;
  final String? actorUserId;
  final String? actorUserName;
  final String? comment;

  factory CustomerFinancialLedgerEntry.fromJson(Map<String, dynamic> json) => CustomerFinancialLedgerEntry(
        occurredAtUtc: DateTime.parse(json['occurredAtUtc'] as String),
        entryType: CustomerFinancialLedgerEntryType.fromValue(json['entryType'] as int),
        entityId: json['entityId'] as String?,
        visitId: json['visitId'] as String?,
        referenceNumber: json['referenceNumber'] as String?,
        description: json['description'] as String,
        deltaAmount: (json['deltaAmount'] as num).toDouble(),
        runningBalance: (json['runningBalance'] as num).toDouble(),
        paymentMethod: json['paymentMethod'] == null ? null : PaymentMethod.fromValue(json['paymentMethod'] as int),
        paymentStatus: json['paymentStatus'] == null ? null : PaymentStatus.fromValue(json['paymentStatus'] as int),
        orderStatus: json['orderStatus'] == null ? null : OrderStatus.fromValue(json['orderStatus'] as int),
        actorUserId: json['actorUserId'] as String?,
        actorUserName: json['actorUserName'] as String?,
        comment: json['comment'] as String?,
      );
}

class CustomerFinancialLedger {
  const CustomerFinancialLedger({
    required this.customerId,
    required this.customerName,
    required this.customerCode,
    required this.fromUtc,
    required this.toUtc,
    required this.openingBalanceAtRangeStart,
    required this.netChangeInRange,
    required this.balanceAtRangeEnd,
    required this.currentBalance,
    required this.totalEntriesInRange,
    required this.returnedEntries,
    required this.isTruncated,
    required this.entries,
  });

  final String customerId;
  final String customerName;
  final String customerCode;
  final DateTime? fromUtc;
  final DateTime? toUtc;
  final double openingBalanceAtRangeStart;
  final double netChangeInRange;
  final double balanceAtRangeEnd;
  final double currentBalance;
  final int totalEntriesInRange;
  final int returnedEntries;
  final bool isTruncated;
  final List<CustomerFinancialLedgerEntry> entries;

  factory CustomerFinancialLedger.fromJson(Map<String, dynamic> json) => CustomerFinancialLedger(
        customerId: json['customerId'] as String,
        customerName: json['customerName'] as String,
        customerCode: json['customerCode'] as String,
        fromUtc: json['fromUtc'] == null ? null : DateTime.parse(json['fromUtc'] as String),
        toUtc: json['toUtc'] == null ? null : DateTime.parse(json['toUtc'] as String),
        openingBalanceAtRangeStart: (json['openingBalanceAtRangeStart'] as num).toDouble(),
        netChangeInRange: (json['netChangeInRange'] as num).toDouble(),
        balanceAtRangeEnd: (json['balanceAtRangeEnd'] as num).toDouble(),
        currentBalance: (json['currentBalance'] as num).toDouble(),
        totalEntriesInRange: json['totalEntriesInRange'] as int,
        returnedEntries: json['returnedEntries'] as int,
        isTruncated: json['isTruncated'] as bool,
        entries: (json['entries'] as List)
            .map((e) => CustomerFinancialLedgerEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
