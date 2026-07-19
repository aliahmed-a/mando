import 'payment.dart' show PaymentStatus;

enum PaymentActionType {
  submitted(1),
  approved(2),
  rejected(3),
  reversed(4);

  const PaymentActionType(this.value);

  final int value;

  static PaymentActionType fromValue(int value) => PaymentActionType.values.firstWhere((e) => e.value == value);

  String get label => switch (this) {
        PaymentActionType.submitted => 'Payment Submitted',
        PaymentActionType.approved => 'Payment Approved',
        PaymentActionType.rejected => 'Payment Rejected',
        PaymentActionType.reversed => 'Payment Reversed',
      };
}

class PaymentActionHistoryEntry {
  const PaymentActionHistoryEntry({
    required this.id,
    required this.paymentId,
    required this.actionType,
    required this.previousStatus,
    required this.newStatus,
    required this.performedByUserId,
    required this.performedByUserName,
    required this.balanceBeforeAction,
    required this.balanceAfterAction,
    required this.comment,
    required this.actionAtUtc,
  });

  final String id;
  final String paymentId;
  final PaymentActionType actionType;
  final PaymentStatus? previousStatus;
  final PaymentStatus newStatus;
  final String performedByUserId;
  final String performedByUserName;
  final double? balanceBeforeAction;
  final double? balanceAfterAction;
  final String? comment;
  final DateTime actionAtUtc;

  factory PaymentActionHistoryEntry.fromJson(Map<String, dynamic> json) => PaymentActionHistoryEntry(
        id: json['id'] as String,
        paymentId: json['paymentId'] as String,
        actionType: PaymentActionType.fromValue(json['actionType'] as int),
        previousStatus:
            json['previousStatus'] == null ? null : PaymentStatus.fromValue(json['previousStatus'] as int),
        newStatus: PaymentStatus.fromValue(json['newStatus'] as int),
        performedByUserId: json['performedByUserId'] as String,
        performedByUserName: json['performedByUserName'] as String,
        balanceBeforeAction: (json['balanceBeforeAction'] as num?)?.toDouble(),
        balanceAfterAction: (json['balanceAfterAction'] as num?)?.toDouble(),
        comment: json['comment'] as String?,
        actionAtUtc: DateTime.parse(json['actionAtUtc'] as String),
      );
}
