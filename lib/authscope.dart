import 'package:flutter/material.dart';
import 'package:vertical_living/models/user_role.dart';

// ── FIX, root cause ────────────────────────────────────────────────────
// Four separate widgets (CommonLoginPage, OrganizationDashboardView,
// LogoutWidget, and MyApp itself) all needed a way to say "show login" or
// "show dashboard now." Threading a callback through every constructor
// between MyApp and wherever LogoutWidget happens to be nested (a drawer,
// a settings page, wherever) doesn't scale and is easy to miss — which is
// exactly how LogoutWidget ended up with its own direct
// Navigator.pushAndRemoveUntil(..., CommonLoginPage()) call.
//
// AuthScope fixes this once: MyApp provides it near the top of the tree,
// and ANY descendant widget can call AuthScope.of(context).logout() or
// .loginSuccess(role) without needing it passed through its constructor.
// MyApp remains the only place that actually flips _currentIsLoggedIn and
// rebuilds `home:` — everyone else just calls through this scope.
class AuthScope extends InheritedWidget {
  final void Function(UserRole role) loginSuccess;
  final VoidCallback logout;

  const AuthScope({
    super.key,
    required this.loginSuccess,
    required this.logout,
    required super.child,
  });

  static AuthScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AuthScope>();
    assert(
      scope != null,
      'No AuthScope found in context — make sure this widget is under MyApp.',
    );
    return scope!;
  }

  @override
  bool updateShouldNotify(AuthScope oldWidget) =>
      loginSuccess != oldWidget.loginSuccess || logout != oldWidget.logout;
}
