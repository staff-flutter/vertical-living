import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vertical_living/views/permissions/permissiondata.dart';

class SessionPermissions {
  SessionPermissions._();
  static final SessionPermissions instance = SessionPermissions._();

  PermissionData? _permission;
  bool _fullAccess = false;
  bool _loaded = false;

  bool get isLoaded => _loaded;
  bool get hasFullAccess => _fullAccess;

  /// Populates the cache directly from a login (or persisted user_data)
  /// JSON payload — no network call needed, since the backend already
  /// includes `permission` in that response.
  void setFromJson(Map<String, dynamic> json) {
    final role = (json['role'] as String? ?? '').toLowerCase();

    if (role == 'owner') {
      _fullAccess = true;
      _permission = null;
      _loaded = true;
      return;
    }

    _fullAccess = false;
    final permJson = json['permission'];
    _permission = (permJson is Map)
        ? PermissionData.fromJson(Map<String, dynamic>.from(permJson))
        : null;
    _loaded = true;
  }

  /// Rehydrates from the `user_data` blob already persisted at login.
  /// Call this on cold start / app resume instead of hitting the network.
  Future<void> restoreFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final userDataStr = prefs.getString('user_data');
    if (userDataStr == null) {
      _permission = null;
      _fullAccess = false;
      _loaded = true;
      return;
    }
    try {
      final json = jsonDecode(userDataStr) as Map<String, dynamic>;
      setFromJson(json);
    } catch (_) {
      _permission = null;
      _fullAccess = false;
      _loaded = true;
    }
  }

  void clear() {
    _permission = null;
    _fullAccess = false;
    _loaded = false;
  }

  bool _check(String moduleKey, bool Function(ModulePermission) test) {
    if (_fullAccess) return true;
    final perm = _permission?.modules[moduleKey];
    if (perm == null) return false;
    return test(perm);
  }

  bool canList(String moduleKey) => _check(moduleKey, (p) => p.list);
  bool canCreate(String moduleKey) => _check(moduleKey, (p) => p.create);
  bool canEdit(String moduleKey) => _check(moduleKey, (p) => p.edit);
  bool canDelete(String moduleKey) => _check(moduleKey, (p) => p.delete);
}
