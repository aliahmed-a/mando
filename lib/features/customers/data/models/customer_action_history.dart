import 'customer.dart' show CustomerStatus;

enum CustomerActionType {
  created(1),
  updated(2),
  statusChanged(3),
  financialSettingsAdjusted(4);

  const CustomerActionType(this.value);

  final int value;

  static CustomerActionType fromValue(int value) => CustomerActionType.values.firstWhere((e) => e.value == value);

  String get label => switch (this) {
        CustomerActionType.created => 'Customer Created',
        CustomerActionType.updated => 'Customer Updated',
        CustomerActionType.statusChanged => 'Status Changed',
        CustomerActionType.financialSettingsAdjusted => 'Financial Settings Adjusted',
      };
}

class CustomerActionHistoryEntry {
  const CustomerActionHistoryEntry({
    required this.id,
    required this.customerId,
    required this.actionType,
    required this.previousName,
    required this.newName,
    required this.previousCode,
    required this.newCode,
    required this.previousStatus,
    required this.newStatus,
    required this.previousAssignedSalesRepId,
    required this.previousAssignedSalesRepName,
    required this.newAssignedSalesRepId,
    required this.newAssignedSalesRepName,
    required this.previousCreditLimit,
    required this.newCreditLimit,
    required this.previousOpeningBalance,
    required this.newOpeningBalance,
    required this.performedByUserId,
    required this.performedByUserName,
    required this.comment,
    required this.actionAtUtc,
  });

  final String id;
  final String customerId;
  final CustomerActionType actionType;
  final String? previousName;
  final String newName;
  final String? previousCode;
  final String newCode;
  final CustomerStatus? previousStatus;
  final CustomerStatus newStatus;
  final String? previousAssignedSalesRepId;
  final String? previousAssignedSalesRepName;
  final String newAssignedSalesRepId;
  final String newAssignedSalesRepName;
  final double? previousCreditLimit;
  final double newCreditLimit;
  final double? previousOpeningBalance;
  final double newOpeningBalance;
  final String performedByUserId;
  final String performedByUserName;
  final String? comment;
  final DateTime actionAtUtc;

  factory CustomerActionHistoryEntry.fromJson(Map<String, dynamic> json) => CustomerActionHistoryEntry(
        id: json['id'] as String,
        customerId: json['customerId'] as String,
        actionType: CustomerActionType.fromValue(json['actionType'] as int),
        previousName: json['previousName'] as String?,
        newName: json['newName'] as String,
        previousCode: json['previousCode'] as String?,
        newCode: json['newCode'] as String,
        previousStatus:
            json['previousStatus'] == null ? null : CustomerStatus.fromValue(json['previousStatus'] as int),
        newStatus: CustomerStatus.fromValue(json['newStatus'] as int),
        previousAssignedSalesRepId: json['previousAssignedSalesRepId'] as String?,
        previousAssignedSalesRepName: json['previousAssignedSalesRepName'] as String?,
        newAssignedSalesRepId: json['newAssignedSalesRepId'] as String,
        newAssignedSalesRepName: json['newAssignedSalesRepName'] as String,
        previousCreditLimit: (json['previousCreditLimit'] as num?)?.toDouble(),
        newCreditLimit: (json['newCreditLimit'] as num).toDouble(),
        previousOpeningBalance: (json['previousOpeningBalance'] as num?)?.toDouble(),
        newOpeningBalance: (json['newOpeningBalance'] as num).toDouble(),
        performedByUserId: json['performedByUserId'] as String,
        performedByUserName: json['performedByUserName'] as String,
        comment: json['comment'] as String?,
        actionAtUtc: DateTime.parse(json['actionAtUtc'] as String),
      );
}
