enum CustomerStatus {
  active(1),
  inactive(2),
  suspended(3);

  const CustomerStatus(this.value);

  final int value;

  static CustomerStatus fromValue(int value) => CustomerStatus.values.firstWhere((e) => e.value == value);

  String get label => switch (this) {
        CustomerStatus.active => 'Active',
        CustomerStatus.inactive => 'Inactive',
        CustomerStatus.suspended => 'Suspended',
      };
}

class Customer {
  const Customer({
    required this.id,
    required this.name,
    required this.code,
    required this.contactPersonName,
    required this.phoneNumber,
    required this.address,
    required this.city,
    required this.region,
    required this.latitude,
    required this.longitude,
    required this.status,
    required this.creditLimit,
    required this.openingBalance,
    required this.notes,
  });

  final String id;
  final String name;
  final String code;
  final String? contactPersonName;
  final String? phoneNumber;
  final String? address;
  final String? city;
  final String? region;
  final double latitude;
  final double longitude;
  final CustomerStatus status;
  final double creditLimit;
  final double openingBalance;
  final String? notes;

  factory Customer.fromJson(Map<String, dynamic> json) => Customer(
        id: json['id'] as String,
        name: json['name'] as String,
        code: json['code'] as String,
        contactPersonName: json['contactPersonName'] as String?,
        phoneNumber: json['phoneNumber'] as String?,
        address: json['address'] as String?,
        city: json['city'] as String?,
        region: json['region'] as String?,
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        status: CustomerStatus.fromValue(json['status'] as int),
        creditLimit: (json['creditLimit'] as num).toDouble(),
        openingBalance: (json['openingBalance'] as num).toDouble(),
        notes: json['notes'] as String?,
      );
}
