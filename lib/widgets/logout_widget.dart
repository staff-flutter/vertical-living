import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service_auth.dart';
import '../views/role_selection_page.dart';

class LogoutWidget extends StatelessWidget {
  const LogoutWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(
        Icons.logout,
        color: Colors.red,
      ),
      title: const Text(
        'Logout',
        style: TextStyle(
          color: Colors.red,
          fontWeight: FontWeight.w600,
        ),
      ),
      onTap: () => _handleLogout(context),
    );
  }

  Future<void> _handleLogout(BuildContext context) async {
    try {
      // Call logout API
      final apiService = ApiService();
      await apiService.logout();

      // Clear local storage
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      // Navigate to role selection page and clear all routes
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => RoleSelectionPage()),
          (route) => false,
        );
      }
    } catch (e) {
      // Even if API call fails, clear local storage and navigate
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => RoleSelectionPage()),
          (route) => false,
        );
      }
    }
  }
}

class LogoutButtonWidget extends StatelessWidget {
  final bool showAsListTile;
  final String label;
  final IconData icon;
  final Color iconColor;
  final Color textColor;
  final String title;

  const LogoutButtonWidget({
    super.key,
    this.showAsListTile = true,
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.textColor,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return const LogoutWidget();
  }
}