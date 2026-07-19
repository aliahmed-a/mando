import 'product.dart' show ProductStatus;

enum ProductActionType {
  created(1),
  updated(2),
  statusChanged(3);

  const ProductActionType(this.value);

  final int value;

  static ProductActionType fromValue(int value) => ProductActionType.values.firstWhere((e) => e.value == value);

  String get label => switch (this) {
        ProductActionType.created => 'Product Created',
        ProductActionType.updated => 'Product Updated',
        ProductActionType.statusChanged => 'Status Changed',
      };
}

class ProductActionHistoryEntry {
  const ProductActionHistoryEntry({
    required this.id,
    required this.productId,
    required this.actionType,
    required this.previousName,
    required this.newName,
    required this.previousCode,
    required this.newCode,
    required this.previousUnitPrice,
    required this.newUnitPrice,
    required this.previousStatus,
    required this.newStatus,
    required this.performedByUserId,
    required this.performedByUserName,
    required this.comment,
    required this.actionAtUtc,
  });

  final String id;
  final String productId;
  final ProductActionType actionType;
  final String? previousName;
  final String newName;
  final String? previousCode;
  final String newCode;
  final double? previousUnitPrice;
  final double newUnitPrice;
  final ProductStatus? previousStatus;
  final ProductStatus newStatus;
  final String performedByUserId;
  final String performedByUserName;
  final String? comment;
  final DateTime actionAtUtc;

  factory ProductActionHistoryEntry.fromJson(Map<String, dynamic> json) => ProductActionHistoryEntry(
        id: json['id'] as String,
        productId: json['productId'] as String,
        actionType: ProductActionType.fromValue(json['actionType'] as int),
        previousName: json['previousName'] as String?,
        newName: json['newName'] as String,
        previousCode: json['previousCode'] as String?,
        newCode: json['newCode'] as String,
        previousUnitPrice: (json['previousUnitPrice'] as num?)?.toDouble(),
        newUnitPrice: (json['newUnitPrice'] as num).toDouble(),
        previousStatus: json['previousStatus'] == null ? null : ProductStatus.fromValue(json['previousStatus'] as int),
        newStatus: ProductStatus.fromValue(json['newStatus'] as int),
        performedByUserId: json['performedByUserId'] as String,
        performedByUserName: json['performedByUserName'] as String,
        comment: json['comment'] as String?,
        actionAtUtc: DateTime.parse(json['actionAtUtc'] as String),
      );
}
