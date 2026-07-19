class CustomerBalance {
  const CustomerBalance({
    required this.openingBalance,
    required this.totalOrders,
    required this.approvedPayments,
    required this.currentBalance,
  });

  final double openingBalance;
  final double totalOrders;
  final double approvedPayments;
  final double currentBalance;

  factory CustomerBalance.fromJson(Map<String, dynamic> json) => CustomerBalance(
        openingBalance: (json['openingBalance'] as num).toDouble(),
        totalOrders: (json['totalOrders'] as num).toDouble(),
        approvedPayments: (json['approvedPayments'] as num).toDouble(),
        currentBalance: (json['currentBalance'] as num).toDouble(),
      );
}
