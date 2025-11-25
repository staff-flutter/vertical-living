class Shop {
  final String id;
  final String shopName;
  final String address;
  final String contactPerson;
  final String phoneNumber;
  final String organizationId;
  final DateTime createdAt;
  final DateTime updatedAt;

  Shop({
    required this.id,
    required this.shopName,
    required this.address,
    required this.contactPerson,
    required this.phoneNumber,
    required this.organizationId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Shop.fromMap(Map<String, dynamic> map) {
    return Shop(
      id: map['_id'] ?? '',
      shopName: map['shopName'] ?? '',
      address: map['address'] ?? '',
      contactPerson: map['contactPerson'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      organizationId: map['organizationId'] ?? '',
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(map['updatedAt'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      '_id': id,
      'shopName': shopName,
      'address': address,
      'contactPerson': contactPerson,
      'phoneNumber': phoneNumber,
      'organizationId': organizationId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}