import 'visit.dart' show VisitOutcome, VisitStatus;

enum VisitActionType {
  started(1),
  completed(2),
  cancelled(3);

  const VisitActionType(this.value);

  final int value;

  static VisitActionType fromValue(int value) => VisitActionType.values.firstWhere((e) => e.value == value);

  String get label => switch (this) {
        VisitActionType.started => 'Visit Started',
        VisitActionType.completed => 'Visit Completed',
        VisitActionType.cancelled => 'Visit Cancelled',
      };
}

class VisitActionHistoryEntry {
  const VisitActionHistoryEntry({
    required this.id,
    required this.visitId,
    required this.actionType,
    required this.previousStatus,
    required this.newStatus,
    required this.previousOutcome,
    required this.newOutcome,
    required this.performedByUserId,
    required this.performedByUserName,
    required this.comment,
    required this.actionAtUtc,
  });

  final String id;
  final String visitId;
  final VisitActionType actionType;
  final VisitStatus? previousStatus;
  final VisitStatus newStatus;
  final VisitOutcome? previousOutcome;
  final VisitOutcome newOutcome;
  final String performedByUserId;
  final String performedByUserName;
  final String? comment;
  final DateTime actionAtUtc;

  factory VisitActionHistoryEntry.fromJson(Map<String, dynamic> json) => VisitActionHistoryEntry(
        id: json['id'] as String,
        visitId: json['visitId'] as String,
        actionType: VisitActionType.fromValue(json['actionType'] as int),
        previousStatus: json['previousStatus'] == null ? null : VisitStatus.fromValue(json['previousStatus'] as int),
        newStatus: VisitStatus.fromValue(json['newStatus'] as int),
        previousOutcome:
            json['previousOutcome'] == null ? null : VisitOutcome.fromValue(json['previousOutcome'] as int),
        newOutcome: VisitOutcome.fromValue(json['newOutcome'] as int),
        performedByUserId: json['performedByUserId'] as String,
        performedByUserName: json['performedByUserName'] as String,
        comment: json['comment'] as String?,
        actionAtUtc: DateTime.parse(json['actionAtUtc'] as String),
      );
}
