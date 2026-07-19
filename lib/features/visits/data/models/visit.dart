enum VisitStatus {
  inProgress(1),
  completed(2),
  cancelled(3);

  const VisitStatus(this.value);

  final int value;

  static VisitStatus fromValue(int value) => VisitStatus.values.firstWhere((e) => e.value == value);

  String get label => switch (this) {
        VisitStatus.inProgress => 'In Progress',
        VisitStatus.completed => 'Completed',
        VisitStatus.cancelled => 'Cancelled',
      };
}

enum VisitOutcome {
  pending(1),
  successful(2),
  noOrder(3),
  customerUnavailable(4),
  cancelled(5);

  const VisitOutcome(this.value);

  final int value;

  static VisitOutcome fromValue(int value) => VisitOutcome.values.firstWhere((e) => e.value == value);

  String get label => switch (this) {
        VisitOutcome.pending => 'Pending',
        VisitOutcome.successful => 'Successful',
        VisitOutcome.noOrder => 'No Order',
        VisitOutcome.customerUnavailable => 'Customer Unavailable',
        VisitOutcome.cancelled => 'Cancelled',
      };
}

class Visit {
  const Visit({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.checkInAtUtc,
    required this.checkOutAtUtc,
    required this.status,
    required this.outcome,
    required this.notes,
    required this.rowVersion,
  });

  final String id;
  final String customerId;
  final String customerName;
  final DateTime checkInAtUtc;
  final DateTime? checkOutAtUtc;
  final VisitStatus status;
  final VisitOutcome outcome;
  final String? notes;
  final String rowVersion;

  factory Visit.fromJson(Map<String, dynamic> json) => Visit(
        id: json['id'] as String,
        customerId: json['customerId'] as String,
        customerName: json['customerName'] as String,
        checkInAtUtc: DateTime.parse(json['checkInAtUtc'] as String),
        checkOutAtUtc: json['checkOutAtUtc'] == null ? null : DateTime.parse(json['checkOutAtUtc'] as String),
        status: VisitStatus.fromValue(json['status'] as int),
        outcome: VisitOutcome.fromValue(json['outcome'] as int),
        notes: json['notes'] as String?,
        rowVersion: json['rowVersion'] as String,
      );
}
