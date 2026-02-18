import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/views/auth/common_login_page.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';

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
      // Get current user role to call appropriate logout API
      final prefs = await SharedPreferences.getInstance();
      final userRoleString = prefs.getString('user_role');
      
      // Call role-specific logout API
      final apiService = ApiService();
      if (userRoleString != null) {
        switch (userRoleString.toLowerCase()) {
          case 'cto':
            await apiService.logoutCTO();
            break;
          case 'staff':
            await apiService.logoutStaff();
            break;
          case 'worker':
            await apiService.logoutWorker();
            break;
          case 'client':
            await apiService.logoutClient();
            break;
          default:
            await apiService.logout(); // owner/admin logout
        }
      } else {
        await apiService.logout(); // fallback to default logout
      }

      // Clear all app data including cookies and cache
      await ApiService.clearAllAppData();

      // Clear ProjectStageBloc persistent cache
      try {
        await ProjectStageBloc.clearAllCache();
      } catch (e) {
        }

      // Navigate to common login page and clear all routes
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const CommonLoginPage()),
          (route) => false,
        );
      }
    } catch (e) {
      // Even if API call fails, clear all data and navigate
      await ApiService.clearAllAppData();

      // Clear ProjectStageBloc persistent cache
      try {
        await ProjectStageBloc.clearAllCache();
      } catch (e) {
        }

      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const CommonLoginPage()),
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