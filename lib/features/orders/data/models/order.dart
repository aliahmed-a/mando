enum PaymentType {
  cash(1),
  credit(2);

  const PaymentType(this.value);

  final int value;

  static PaymentType fromValue(int value) => PaymentType.values.firstWhere((e) => e.value == value);

  String get label => switch (this) {
        PaymentType.cash => 'Cash',
        PaymentType.credit => 'Credit',
      };
}

enum OrderStatus {
  submitted(1),
  cancelled(2);

  const OrderStatus(this.value);

  final int value;

  static OrderStatus fromValue(int value) => OrderStatus.values.firstWhere((e) => e.value == value);

  String get label => switch (this) {
        OrderStatus.submitted => 'Submitted',
        OrderStatus.cancelled => 'Cancelled',
      };
}

class OrderItem {
  const OrderItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
  });

  final String productId;
  final String productName;
  final double quantity;
  final double unitPrice;
  final double lineTotal;

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        productId: json['productId'] as String,
        productName: json['productName'] as String,
        quantity: (json['quantity'] as num).toDouble(),
        unitPrice: (json['unitPrice'] as num).toDouble(),
        lineTotal: (json['lineTotal'] as num).toDouble(),
      );
}

class Order {
  const Order({
    required this.id,
    required this.orderNumber,
    required this.visitId,
    required this.customerName,
    required this.paymentType,
    required this.status,
    required this.totalAmount,
    required this.notes,
    required this.cancelledByUserName,
    required this.cancelledAtUtc,
    required this.cancellationReason,
    required this.rowVersion,
    required this.items,
    required this.createdAtUtc,
  });

  final String id;
  final String orderNumber;
  final String visitId;
  final String customerName;
  final PaymentType paymentType;
  final OrderStatus status;
  final double totalAmount;
  final String? notes;
  final String? cancelledByUserName;
  final DateTime? cancelledAtUtc;
  final String? cancellationReason;
  final String rowVersion;
  final List<OrderItem> items;
  final DateTime createdAtUtc;

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json['id'] as String,
        orderNumber: json['orderNumber'] as String,
        visitId: json['visitId'] as String,
        customerName: json['customerName'] as String,
        paymentType: PaymentType.fromValue(json['paymentType'] as int),
        status: OrderStatus.fromValue(json['status'] as int),
        totalAmount: (json['totalAmount'] as num).toDouble(),
        notes: json['notes'] as String?,
        cancelledByUserName: json['cancelledByUserName'] as String?,
        cancelledAtUtc: json['cancelledAtUtc'] == null ? null : DateTime.parse(json['cancelledAtUtc'] as String),
        cancellationReason: json['cancellationReason'] as String?,
        rowVersion: json['rowVersion'] as String,
        items: (json['items'] as List).map((e) => OrderItem.fromJson(e as Map<String, dynamic>)).toList(),
        createdAtUtc: DateTime.parse(json['createdAtUtc'] as String),
      );
}
