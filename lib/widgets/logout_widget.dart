// // // import 'package:flutter/material.dart';
// // // import 'package:shared_preferences/shared_preferences.dart';
// // // import 'package:vertical_living/services/core/api_service_auth.dart';
// // // import 'package:vertical_living/theme/app_colors.dart';
// // // import 'package:vertical_living/views/auth/common_login_page.dart';
// // // import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';

// // // class LogoutWidget extends StatelessWidget {
// // //   const LogoutWidget({super.key});

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return ListTile(
// // //       leading: const Icon(Icons.logout, color: AppColors.textSecond),
// // //       title: const Text(
// // //         'Logout',
// // //         style: TextStyle(
// // //           color: AppColors.textSecond,
// // //           fontWeight: FontWeight.w600,
// // //         ),
// // //       ),
// // //       onTap: () => _handleLogout(context),
// // //     );
// // //   }

// // //   Future<void> _handleLogout(BuildContext context) async {
// // //     try {
// // //       // Get current user role to call appropriate logout API
// // //       final prefs = await SharedPreferences.getInstance();
// // //       final userRoleString = prefs.getString('user_role');

// // //       // Call role-specific logout API
// // //       final apiService = ApiService();
// // //       if (userRoleString != null) {
// // //         switch (userRoleString.toLowerCase()) {
// // //           case 'cto':
// // //             await apiService.logoutCTO();
// // //             break;
// // //           case 'staff':
// // //             await apiService.logoutStaff();
// // //             break;
// // //           case 'worker':
// // //             await apiService.logoutWorker();
// // //             break;
// // //           case 'client':
// // //             await apiService.logoutClient();
// // //             break;
// // //           default:
// // //             await apiService.logout(); // owner/admin logout
// // //         }
// // //       } else {
// // //         await apiService.logout(); // fallback to default logout
// // //       }

// // //       // Clear all app data including cookies and cache
// // //       await ApiService.clearAllAppData();

// // //       // Clear ProjectStageBloc persistent cache
// // //       try {
// // //         await ProjectStageBloc.clearAllCache();
// // //       } catch (e) {}

// // //       // Navigate to common login page and clear all routes
// // //       if (context.mounted) {
// // //         Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
// // //           MaterialPageRoute(builder: (context) => const CommonLoginPage()),
// // //           (route) => false,
// // //         );
// // //       }
// // //     } catch (e) {
// // //       // Even if API call fails, clear all data and navigate
// // //       await ApiService.clearAllAppData();

// // //       // Clear ProjectStageBloc persistent cache
// // //       try {
// // //         await ProjectStageBloc.clearAllCache();
// // //       } catch (e) {}

// // //       if (context.mounted) {
// // //         Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
// // //           MaterialPageRoute(builder: (context) => const CommonLoginPage()),
// // //           (route) => false,
// // //         );
// // //       }
// // //     }
// // //   }
// // // }

// // class LogoutButtonWidget extends StatelessWidget {
// //   final bool showAsListTile;
// //   final String label;
// //   final IconData icon;
// //   final Color iconColor;
// //   final Color textColor;
// //   final String title;

// //   const LogoutButtonWidget({
// //     super.key,
// //     this.showAsListTile = true,
// //     required this.label,
// //     required this.icon,
// //     required this.iconColor,
// //     required this.textColor,
// //     required this.title,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return const LogoutWidget();
// //   }
// // }
// import 'package:flutter/material.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/views/auth/common_login_page.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';

// class LogoutWidget extends StatelessWidget {
//   const LogoutWidget({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return ListTile(
//       leading: const Icon(Icons.logout, color: AppColors.textSecond),
//       title: const Text(
//         'Logout',
//         style: TextStyle(
//           color: AppColors.textSecond,
//           fontWeight: FontWeight.w600,
//         ),
//       ),
//       onTap: () => _handleLogout(context),
//     );
//   }

//   Future<void> _handleLogout(BuildContext context) async {
//     try {
//       // ── Single unified logout call — backend clears the correct
//       //    cookie based on the role encoded in the JWT ──
//       await ApiService().logout();

//       // Clear all app data (SharedPreferences + cookies + cache)
//       await ApiService.clearAllAppData();

//       try {
//         await ProjectStageBloc.clearAllCache();
//       } catch (_) {}

//       if (context.mounted) {
//         Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
//           MaterialPageRoute(builder: (_) => const CommonLoginPage()),
//           (route) => false,
//         );
//       }
//     } catch (_) {
//       // Even if the API call fails, clear everything locally and redirect
//       await ApiService.clearAllAppData();

//       try {
//         await ProjectStageBloc.clearAllCache();
//       } catch (_) {}

//       if (context.mounted) {
//         Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
//           MaterialPageRoute(builder: (_) => const CommonLoginPage()),
//           (route) => false,
//         );
//       }
//     }
//   }
// }

// class LogoutButtonWidget extends StatelessWidget {
//   final bool showAsListTile;
//   final String label;
//   final IconData icon;
//   final Color iconColor;
//   final Color textColor;
//   final String title;

//   const LogoutButtonWidget({
//     super.key,
//     this.showAsListTile = true,
//     required this.label,
//     required this.icon,
//     required this.iconColor,
//     required this.textColor,
//     required this.title,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return const LogoutWidget();
//   }
// }
import 'package:flutter/material.dart';
import 'package:vertical_living/authscope.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';

// ── FIX ──────────────────────────────────────────────────────────────────
// This used to call Navigator.of(context, rootNavigator: true)
// .pushAndRemoveUntil(..., CommonLoginPage()) directly — a fourth place in
// the app independently deciding to show the login screen, bypassing
// MyApp's _currentIsLoggedIn entirely. If MyApp ever rebuilt `home:` after
// this ran (a lifecycle event, a resume, anything), it would swap right
// back to the dashboard because MyApp never found out you'd logged out —
// stomping the login screen this widget had just pushed.
//
// Now it clears everything locally (unchanged) and calls
// AuthScope.of(context).logout(), which is the one place that actually
// flips MyApp's state and swaps `home:` to CommonLoginPage.
class LogoutWidget extends StatelessWidget {
  const LogoutWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.logout, color: AppColors.textSecond),
      title: const Text(
        'Logout',
        style: TextStyle(
          color: AppColors.textSecond,
          fontWeight: FontWeight.w600,
        ),
      ),
      onTap: () => _handleLogout(context),
    );
  }

  Future<void> _handleLogout(BuildContext context) async {
    try {
      await ApiService().logout();
      await ApiService.clearAllAppData();
      try {
        await ProjectStageBloc.clearAllCache();
      } catch (_) {}

      debugPrint(
        '🟢 about to call AuthScope.of(context).logout() — mounted=${context.mounted}',
      );
      if (context.mounted) {
        AuthScope.of(context).logout();
        debugPrint('🟢 AuthScope.of(context).logout() returned normally');
      } else {
        debugPrint('🔴 context unmounted before logout() could be called');
      }
    } catch (e, st) {
      debugPrint('🔴 logout flow threw: $e\n$st');
      await ApiService.clearAllAppData();
      try {
        await ProjectStageBloc.clearAllCache();
      } catch (_) {}
      if (context.mounted) {
        AuthScope.of(context).logout();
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
