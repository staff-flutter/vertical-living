// import 'package:flutter/material.dart';

// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/utiils/responsive_helper.dart';
// import 'admin_login_page.dart';

// class RoleSelectionPage extends StatefulWidget {
//   const RoleSelectionPage({Key? key}) : super(key: key);

//   @override
//   State<RoleSelectionPage> createState() => _RoleSelectionPageState();
// }

// class _RoleSelectionPageState extends State<RoleSelectionPage>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;

//   @override
//   void initState() {
//     super.initState();
//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 600),
//       vsync: this,
//     );

//     _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
//     );

//     _animationController.forward();
//   }

//   @override
//   void dispose() {
//     _animationController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);

//     return Scaffold(
//       backgroundColor: const Color(0xFFE8F0FE),
//       appBar: AppBar(
//         backgroundColor: Colors.white,
//         elevation: 0,
//         title: Row(
//           children: [
//             Container(
//               width: responsive.getIconContainerSize(32),
//               height: responsive.getIconContainerSize(32),
//               decoration: BoxDecoration(
//                 color: const Color(0xFF2563EB),
//                 borderRadius: BorderRadius.circular(6),
//               ),
//               child: Icon(
//                 Icons.apartment,
//                 color: Colors.white,
//                 size: responsive.getIconSize(20),
//               ),
//             ),
//             SizedBox(width: responsive.getSpacing(8)),
//             Text(
//               'Vertical living',
//               style: TextStyle(
//                 fontSize: responsive.getFontSize(16),
//                 fontWeight: FontWeight.w600,
//                 color: const Color(0xFF374151),
//               ),
//             ),
//           ],
//         ),
//       ),
//       body: SafeArea(
//         child: FadeTransition(
//         opacity: _fadeAnimation,
//         child: Center(
//           child: SingleChildScrollView(
//             padding: EdgeInsets.all(responsive.getSpacing(24)),
//             child: Container(
//               constraints: BoxConstraints(
//                 maxWidth: responsive.getMaxCardWidth(),
//               ),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(20),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.1),
//                     blurRadius: 20,
//                     offset: const Offset(0, 10),
//                   ),
//                 ],
//               ),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   _buildHeader(responsive),
//                   const Divider(height: 1),
//                   _buildRolesList(responsive),
//                 ],
//               ),
//             ),
//           ),
//         ),
//         ),
//       ),
//     );
//   }

//   Widget _buildHeader(ResponsiveHelper responsive) {
//     return Padding(
//       padding: EdgeInsets.all(responsive.getSpacing(24)),
//       child: Column(
//         children: [
//           Container(
//             width: responsive.getIconContainerSize(64),
//             height: responsive.getIconContainerSize(64),
//             decoration: BoxDecoration(
//               color: const Color(0xFF2563EB).withOpacity(0.1),
//               shape: BoxShape.circle,
//             ),
//             child: Icon(
//               Icons.people_alt,
//               color: const Color(0xFF2563EB),
//               size: responsive.getIconSize(32),
//             ),
//           ),
//           SizedBox(height: responsive.getSpacing(16)),
//           Text(
//             'Select Your Role',
//             style: TextStyle(
//               fontSize: responsive.getFontSize(24),
//               fontWeight: FontWeight.bold,
//               color: const Color(0xFF1E293B),
//             ),
//           ),
//           SizedBox(height: responsive.getSpacing(8)),
//           Text(
//             'Choose your access level to continue',
//             style: TextStyle(
//               fontSize: responsive.getFontSize(14),
//               color: const Color(0xFF64748B),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildRolesList(ResponsiveHelper responsive) {
//     final roles = [
//       UserRole.owner,
//       UserRole.staff,
//       UserRole.cto,
//       UserRole.worker,
//       UserRole.client,
//     ];

//     return ListView.separated(
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       padding: EdgeInsets.all(responsive.getSpacing(16)),
//       itemCount: roles.length,
//       separatorBuilder: (context, index) =>
//           SizedBox(height: responsive.getSpacing(8)),
//       itemBuilder: (context, index) {
//         return _buildRoleCard(responsive, roles[index]);
//       },
//     );
//   }

//   Widget _buildRoleCard(ResponsiveHelper responsive, UserRole role) {
//     return Material(
//       color: Colors.transparent,
//       child: InkWell(
//         onTap: () => _handleRoleSelection(role),
//         borderRadius: BorderRadius.circular(12),
//         child: Container(
//           padding: EdgeInsets.all(responsive.getSpacing(16)),
//           decoration: BoxDecoration(
//             color: const Color(0xFFF9FAFB),
//             borderRadius: BorderRadius.circular(12),
//             border: Border.all(color: const Color(0xFFE5E7EB)),
//           ),
//           child: Row(
//             children: [
//               Container(
//                 width: responsive.getIconContainerSize(48),
//                 height: responsive.getIconContainerSize(48),
//                 decoration: BoxDecoration(
//                   color: _getRoleColor(role).withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: Icon(
//                   role.icon,
//                   color: _getRoleColor(role),
//                   size: responsive.getIconSize(24),
//                 ),
//               ),
//               SizedBox(width: responsive.getSpacing(16)),
//               Expanded(
//                 child: Text(
//                   role.displayName,
//                   style: TextStyle(
//                     fontSize: responsive.getFontSize(16),
//                     fontWeight: FontWeight.w600,
//                     color: const Color(0xFF374151),
//                   ),
//                 ),
//               ),
//               Icon(
//                 Icons.chevron_right,
//                 color: const Color(0xFF9CA3AF),
//                 size: responsive.getIconSize(24),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Color _getRoleColor(UserRole role) {
//     switch (role) {
//       case UserRole.owner:
//         return const Color(0xFFDC2626);
//       case UserRole.staff:
//         return const Color(0xFF2563EB);
//       case UserRole.cto:
//         return const Color(0xFF7C3AED);
//       case UserRole.worker:
//         return const Color(0xFFEA580C);
//       case UserRole.client:
//         return const Color(0xFF059669);
//     }
//   }

//   void _handleRoleSelection(UserRole role) {
//     // Navigate to specific login page based on role
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => AdminLoginPage(userRole: role),
//       ),
//     );
//   }
// }
