import 'package:flutter/material.dart';

enum UserRole {
  owner,
  staff,
  cto,
  worker,
  client,
}

extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.owner:
        return 'Admin Login';
      case UserRole.staff:
        return 'Staff Login';
      case UserRole.cto:
        return 'CTO Login';
      case UserRole.worker:
        return 'Worker Login';
      case UserRole.client:
        return 'Client Login';
    }
  }

  IconData get icon {
    switch (this) {
      case UserRole.owner:
        return Icons.admin_panel_settings;
      case UserRole.staff:
        return Icons.people;
      case UserRole.cto:
        return Icons.engineering;
      case UserRole.worker:
        return Icons.construction;
      case UserRole.client:
        return Icons.person;
    }
  }
}