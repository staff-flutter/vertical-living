// // import 'package:flutter/material.dart';

// // abstract final class AppColors {
// //   // Gradient
// //   static const gradient = LinearGradient(
// //     begin: Alignment.topCenter,
// //     end: Alignment.bottomCenter,
// //     colors: [Color(0xFF5B89FF), Color(0xFFA4B9FF)],
// //   );

// //   // Core
// //   static const accentBlue = Color(0xFF5B89FF);
// //   static const borderColor = Color(0xFF5B89FF);

// //   // Text
// //   static const textPrimary = Color(0xFF343D49);
// //   static const textSecond = Color(0xFF64748B);
// //   static const textMuted = Color(0xFF94A3B8);

// //   // Backgrounds
// //   static const bgCard = Color(0xFFF8FAFF);
// //   static const bgItem = Color(0xFFF1F5FF);
// // }
// import 'package:flutter/material.dart';
// abstract final class AppColors {
//   // Gradient
//   static const gradient = LinearGradient(
//     begin: Alignment.topCenter,
//     end: Alignment.bottomCenter,
//     colors: [Color(0xFF5B89FF), Color(0xFFA4B9FF)],
//   );

//   // ✅ 3-stop extended gradient (used in stage timings card)
//   static const gradientExtended = LinearGradient(
//     begin: Alignment.topCenter,
//     end: Alignment.bottomCenter,
//     colors: [Color(0xFF5B89FF), Color(0xFFA2B8FF), Color(0xFFA4B9FF)],
//   );

//   // ✅ Darker gradient for "Completed" button state
//   static const gradientCompleted = LinearGradient(
//     begin: Alignment.topCenter,
//     end: Alignment.bottomCenter,
//     colors: [Color(0xFF3D6ADB), Color(0xFF7A96E8), Color(0xFF8FA8F0)],
//     stops: [0.0, 0.5, 1.0],
//   );

//   // Core
//   static const accentBlue = Color(0xFF5B89FF);
//   static const borderColor = Color(0xFF5B89FF);

//   // Text
//   static const textPrimary = Color(0xFF343D49);
//   static const textSecond = Color(0xFF64748B);
//   static const textMuted = Color(0xFF94A3B8);

//   // Backgrounds
//   static const bgCard = Color(0xFFF8FAFF);
//   static const bgItem = Color(0xFFF1F5FF);
//   static const bgMain = Color(0xFFF8FAFC);
//   static const bgSurface = Colors.white;
// }
import 'package:flutter/material.dart';

abstract final class AppColors {
  // Gradient
  static const gradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF5B89FF), Color(0xFFA4B9FF)],
  );

  // 3-stop extended gradient (used in stage timings card)
  static const gradientExtended = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF5B89FF), Color(0xFFA2B8FF), Color(0xFFA4B9FF)],
  );

  // Darker gradient for "Completed" button state
  static const gradientCompleted = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF3D6ADB), Color(0xFF7A96E8), Color(0xFF8FA8F0)],
    stops: [0.0, 0.5, 1.0],
  );

  // Core
  static const accentBlue = Color(0xFF5B89FF);
  static const borderColor = Color(0xFF5B89FF);

  // Text
  static const textPrimary = Color(0xFF343D49);
  static const textSecond = Color(0xFF64748B);
  static const textMuted = Color(0xFF94A3B8);

  // Backgrounds
  static const bgCard = Color(0xFFF8FAFF);
  static const bgItem = Color(0xFFF1F5FF);
  static const bgMain = Color(0xFFF8FAFC);
  static const bgSurface = Colors.white;

  // Status / semantic (red reserved strictly for destructive actions)
  static const statusActiveBg = Color(0xFFE3FBEA);
  static const statusActiveText = Color(0xFF16A34A);
  static const statusInactiveBg = Color(0xFFF1F5F9);
  static const statusInactiveText = Color(0xFF64748B);
  static const destructiveRed = Color(0xFFE0433D);
}
