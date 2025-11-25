class AdminUser {
  final String id;
  final String fullName;
  final String email;
  final String phoneNumber;

  AdminUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
  });

  Map<String, dynamic> toJson() {
    return {
      'id':id,
      'fullName': fullName,
      'email': email,
      'phoneNumber': phoneNumber,
    };
  }
}