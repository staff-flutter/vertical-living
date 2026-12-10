import 'package:vertical_living/views/permissions/permissiondata.dart';

class AppUser {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String role; // CTO / WORKER / CLIENT / STAFF
  final DateTime? joinedAt;
  final PermissionData? permission;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.joinedAt,
    this.permission,
  });

  String get avatarInitial => name.isNotEmpty ? name[0].toUpperCase() : '?';

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? json['fullName'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? json['phoneNumber'] ?? '').toString(),
      role: (json['role'] ?? '').toString().toUpperCase(),
      joinedAt: _parseDate(json['createdAt'] ?? json['joinedAt']),
      permission: json['permission'] != null && json['permission'] is Map
          ? PermissionData.fromJson(
              Map<String, dynamic>.from(json['permission']),
            )
          : null,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }
}
