class Organization {
  final String id;
  final String name;
  final String type;
  final String address;
  final String phoneNumber;
  final String? logoUrl;
  final String? userId;
  final String? planType;
  final String? planStatus;
  final String? planValidTill;
  final List<String>? staff;

  Organization({
    required this.id,
    required this.name,
    required this.type,
    required this.address,
    required this.phoneNumber,
    this.logoUrl,
    this.userId,
    this.planType,
    this.planStatus,
    this.planValidTill,
    this.staff,
  });

  factory Organization.fromJson(Map<String, dynamic> json) {
    return Organization(
      id: json['_id'] ?? '',
      name: json['organizationName'] ?? '',
      type: json['type'] ?? '',
      address: json['address'] ?? '',
      phoneNumber: json['organizationPhoneNo']?.toString() ?? '',
      logoUrl: json['logoUrl'],
      userId: json['userId'],
      planType: json['planType'],
      planStatus: json['planStatus'],
      planValidTill: json['planValidTill'],
      staff: json['staff'] != null ? List<String>.from(json['staff']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'organizationName': name,
      'type': type,
      'address': address,
      'organizationPhoneNo': phoneNumber,
      'logoUrl': logoUrl,
      'userId': userId,
      'planType': planType,
      'planStatus': planStatus,
      'planValidTill': planValidTill,
      'staff': staff,
    };
  }

  Organization copyWith({
    String? id,
    String? name,
    String? type,
    String? address,
    String? phoneNumber,
    String? logoUrl,
    String? userId,
    String? planType,
    String? planStatus,
    String? planValidTill,
    List<String>? staff,
  }) {
    return Organization(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      address: address ?? this.address,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      logoUrl: logoUrl ?? this.logoUrl,
      userId: userId ?? this.userId,
      planType: planType ?? this.planType,
      planStatus: planStatus ?? this.planStatus,
      planValidTill: planValidTill ?? this.planValidTill,
      staff: staff ?? this.staff,
    );
  }
}
