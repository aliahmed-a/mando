enum ProductStatus {
  active(1),
  inactive(2);

  const ProductStatus(this.value);

  final int value;

  static ProductStatus fromValue(int value) => ProductStatus.values.firstWhere((e) => e.value == value);

  String get label => switch (this) {
        ProductStatus.active => 'Active',
        ProductStatus.inactive => 'Inactive',
      };
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.code,
    required this.description,
    required this.unitPrice,
    required this.status,
  });

  final String id;
  final String name;
  final String code;
  final String? description;
  final double unitPrice;
  final ProductStatus status;

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'] as String,
        name: json['name'] as String,
        code: json['code'] as String,
        description: json['description'] as String?,
        unitPrice: (json['unitPrice'] as num).toDouble(),
        status: ProductStatus.fromValue(json['status'] as int),
      );
}
