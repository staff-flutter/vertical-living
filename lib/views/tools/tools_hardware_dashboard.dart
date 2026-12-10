// // import 'package:flutter/material.dart';
// // import 'package:vertical_living/models/organization.dart';
// // import 'package:vertical_living/models/user_role.dart';
// // import 'package:vertical_living/utils/responsive_helper.dart';
// // import 'package:vertical_living/views/tools/handover_hub_page.dart';
// // import 'package:vertical_living/views/tools/tool_history_page.dart';
// // import 'package:vertical_living/views/tools/tool_master_page.dart';
// // import 'package:vertical_living/views/tools/tool_rooms_page.dart';

// // class ToolsHardwareDashboard extends StatelessWidget {
// //   final Organization organization;
// //   final UserRole userRole;

// //   const ToolsHardwareDashboard({
// //     Key? key,
// //     required this.organization,
// //     required this.userRole,
// //   }) : super(key: key);

// //   @override
// //   Widget build(BuildContext context) {
// //     final r = ResponsiveHelper(context);

// //     return SafeArea(
// //       child: Scaffold(
// //         backgroundColor: const Color(0xFFF8FAFC),
// //         appBar: AppBar(
// //           title: Text(
// //             'Tools & Hardware Management',
// //             style: TextStyle(
// //               fontSize: r.getFontSize(18),
// //               fontWeight: FontWeight.w600,
// //               color: Colors.white,
// //             ),
// //           ),
// //           backgroundColor: const Color(0xFF3B82F6),
// //           elevation: 0,
// //           iconTheme: const IconThemeData(color: Colors.white),
// //         ),
// //         body: Padding(
// //           padding: r.getPagePadding(),
// //           child: GridView.count(
// //             crossAxisCount: r.getAdaptiveColumns(
// //               mobileColumns: 1,
// //               tabletColumns: 2,
// //               desktopColumns: 4,
// //             ),
// //             crossAxisSpacing: r.getSpacing(16),
// //             mainAxisSpacing: r.getSpacing(16),
// //             childAspectRatio: 1.2,
// //             children: [
// //               _buildDashboardCard(
// //                 context: context,
// //                 r: r,
// //                 icon: Icons.swap_horiz,
// //                 title: 'Handover Hub',
// //                 description:
// //                     'Generate and verify OTPs for secure asset movement',
// //                 color: const Color(0xFF10B981),
// //                 onTap: () => Navigator.push(
// //                   context,
// //                   MaterialPageRoute(
// //                     builder: (context) => HandoverHubPage(
// //                       organization: organization,
// //                       userRole: userRole,
// //                     ),
// //                   ),
// //                 ),
// //               ),
// //               _buildDashboardCard(
// //                 context: context,
// //                 r: r,
// //                 icon: Icons.build,
// //                 title: 'Tool Master',
// //                 description: 'Centralized registry to manage tools',
// //                 color: const Color(0xFF3B82F6),
// //                 onTap: () => Navigator.push(
// //                   context,
// //                   MaterialPageRoute(
// //                     builder: (context) => ToolMasterPage(
// //                       organization: organization,
// //                       userRole: userRole,
// //                     ),
// //                   ),
// //                 ),
// //               ),
// //               _buildDashboardCard(
// //                 context: context,
// //                 r: r,
// //                 icon: Icons.history,
// //                 title: 'History Log',
// //                 description: 'Track tool usage and maintenance history',
// //                 color: const Color(0xFF8B5CF6),
// //                 onTap: () {
// //                   Navigator.push(
// //                     context,
// //                     MaterialPageRoute(builder: (context) => ToolHistoryPage()),
// //                   );
// //                 },
// //               ),
// //               _buildDashboardCard(
// //                 context: context,
// //                 r: r,
// //                 icon: Icons.store,
// //                 title: 'Tool Rooms',
// //                 description: 'Manage storage locations and access control',
// //                 color: const Color(0xFFF59E0B),
// //                 onTap: () => Navigator.push(
// //                   context,
// //                   MaterialPageRoute(
// //                     builder: (context) => ToolRoomsPage(
// //                       organization: organization,
// //                       userRole: userRole,
// //                     ),
// //                   ),
// //                 ),
// //               ),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildDashboardCard({
// //     required BuildContext context,
// //     required ResponsiveHelper r,
// //     required IconData icon,
// //     required String title,
// //     required String description,
// //     required Color color,
// //     required VoidCallback onTap,
// //   }) {
// //     return Material(
// //       color: Colors.white,
// //       borderRadius: BorderRadius.circular(16),
// //       elevation: 2,
// //       child: InkWell(
// //         onTap: onTap,
// //         borderRadius: BorderRadius.circular(16),
// //         child: Container(
// //           padding: r.getCardPadding(),
// //           decoration: BoxDecoration(
// //             borderRadius: BorderRadius.circular(16),
// //             border: Border.all(color: Colors.grey.shade200),
// //           ),
// //           child: Column(
// //             mainAxisAlignment: MainAxisAlignment.center,
// //             children: [
// //               Container(
// //                 padding: const EdgeInsets.all(16),
// //                 decoration: BoxDecoration(
// //                   color: color.withOpacity(0.1),
// //                   borderRadius: BorderRadius.circular(12),
// //                 ),
// //                 child: Icon(icon, size: r.getIconSize(32), color: color),
// //               ),
// //               SizedBox(height: r.getSpacing(16)),
// //               Text(
// //                 title,
// //                 style: TextStyle(
// //                   fontSize: r.getFontSize(18),
// //                   fontWeight: FontWeight.w600,
// //                   color: const Color(0xFF1F2937),
// //                 ),
// //                 textAlign: TextAlign.center,
// //               ),
// //               SizedBox(height: r.getSpacing(8)),
// //               Text(
// //                 description,
// //                 style: TextStyle(
// //                   fontSize: r.getFontSize(14),
// //                   color: const Color(0xFF6B7280),
// //                 ),
// //                 textAlign: TextAlign.center,
// //                 maxLines: 2,
// //                 overflow: TextOverflow.ellipsis,
// //               ),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }
// import 'package:flutter/material.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/views/tools/handover_hub_page.dart';
// import 'package:vertical_living/views/tools/tool_history_page.dart';
// import 'package:vertical_living/views/tools/tool_master_page.dart';
// import 'package:vertical_living/views/tools/tool_rooms_page.dart';

// class ToolsHardwareDashboard extends StatelessWidget {
//   final Organization organization;
//   final UserRole userRole;

//   const ToolsHardwareDashboard({
//     Key? key,
//     required this.organization,
//     required this.userRole,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);

//     return Scaffold(
//       backgroundColor: AppColors.bgItem,
//       appBar: AppBar(
//         backgroundColor: AppColors.bgItem,
//         elevation: 0,
//         titleSpacing: 0,
//         iconTheme: const IconThemeData(color: AppColors.textPrimary),
//         title: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             const Text(
//               'Tools & Hardware',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 18,
//                 fontWeight: FontWeight.w600,
//                 color: AppColors.textPrimary,
//               ),
//             ),
//             Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Container(
//                   width: 6,
//                   height: 6,
//                   decoration: const BoxDecoration(
//                     gradient: AppColors.gradient,
//                     shape: BoxShape.circle,
//                   ),
//                 ),
//                 const SizedBox(width: 6),
//                 ShaderMask(
//                   shaderCallback: (bounds) =>
//                       AppColors.gradient.createShader(bounds),
//                   child: const Text(
//                     'Manage tools & hardware operations',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: 10,
//                       color: Colors.white,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),

//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
//           child: GridView.count(
//             crossAxisCount: r.getAdaptiveColumns(
//               mobileColumns: 1,
//               tabletColumns: 2,
//               desktopColumns: 4,
//             ),
//             crossAxisSpacing: 14,
//             mainAxisSpacing: 14,
//             childAspectRatio: 1.05,
//             children: [
//               _buildDashboardCard(
//                 context: context,
//                 icon: Icons.swap_horiz_outlined,
//                 title: 'Handover Hub',
//                 subtitle: 'Generate and verify OTPs for secure asset movement',
//                 color: const Color(0xFF10B981),
//                 onTap: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (_) => HandoverHubPage(
//                         organization: organization,
//                         userRole: userRole,
//                       ),
//                     ),
//                   );
//                 },
//               ),

//               _buildDashboardCard(
//                 context: context,
//                 icon: Icons.build_outlined,
//                 title: 'Tool Master',
//                 subtitle: 'Centralized registry to manage all tools',
//                 color: AppColors.accentBlue,
//                 onTap: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (_) => ToolMasterPage(
//                         organization: organization,
//                         userRole: userRole,
//                       ),
//                     ),
//                   );
//                 },
//               ),

//               _buildDashboardCard(
//                 context: context,
//                 icon: Icons.history_outlined,
//                 title: 'History Log',
//                 subtitle: 'Track usage and maintenance activities',
//                 color: const Color(0xFF8B5CF6),
//                 onTap: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(builder: (_) => ToolHistoryPage()),
//                   );
//                 },
//               ),

//               _buildDashboardCard(
//                 context: context,
//                 icon: Icons.store_outlined,
//                 title: 'Tool Rooms',
//                 subtitle: 'Manage storage rooms and access',
//                 color: const Color(0xFFF59E0B),
//                 onTap: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (_) => ToolRoomsPage(
//                         organization: organization,
//                         userRole: userRole,
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildDashboardCard({
//     required BuildContext context,
//     required IconData icon,
//     required String title,
//     required String subtitle,
//     required Color color,
//     required VoidCallback onTap,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(18),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.04),
//               blurRadius: 10,
//               offset: const Offset(0, 3),
//             ),
//           ],
//         ),

//         child: Padding(
//           padding: const EdgeInsets.all(18),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Container(
//                 width: 54,
//                 height: 54,
//                 decoration: BoxDecoration(
//                   color: color.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(16),
//                 ),
//                 child: Icon(icon, color: color, size: 26),
//               ),

//               const Spacer(),

//               Text(
//                 title,
//                 style: const TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 16,
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.textPrimary,
//                 ),
//               ),

//               const SizedBox(height: 8),

//               Text(
//                 subtitle,
//                 style: const TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 12,
//                   height: 1.5,
//                   color: AppColors.textSecond,
//                 ),
//                 maxLines: 3,
//                 overflow: TextOverflow.ellipsis,
//               ),

//               const SizedBox(height: 16),

//               Row(
//                 children: [
//                   ShaderMask(
//                     shaderCallback: (bounds) =>
//                         AppColors.gradient.createShader(bounds),
//                     child: const Text(
//                       'Open Module',
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: 12,
//                         fontWeight: FontWeight.w600,
//                         color: Colors.white,
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 6),
//                   Icon(Icons.arrow_forward_rounded, size: 16, color: color),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/views/tools/handover_hub_page.dart';
import 'package:vertical_living/views/tools/tool_history_page.dart';
import 'package:vertical_living/views/tools/tool_master_page.dart';
import 'package:vertical_living/views/tools/tool_rooms_page.dart';

class ToolsHardwareDashboard extends StatelessWidget {
  final Organization organization;
  final UserRole userRole;

  const ToolsHardwareDashboard({
    Key? key,
    required this.organization,
    required this.userRole,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);

    final List<_ModuleItem> modules = [
      _ModuleItem(
        icon: Icons.swap_horiz_rounded,
        title: 'Handover Hub',
        subtitle: 'Generate and verify OTPs for secure asset movement',
        color: AppColors.accentBlue,
        tag: 'OTP · Security',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                HandoverHubPage(organization: organization, userRole: userRole),
          ),
        ),
      ),
      _ModuleItem(
        icon: Icons.build_rounded,
        title: 'Tool Master',
        subtitle: 'Centralized registry to manage all tools',
        color: AppColors.accentBlue,
        tag: 'Registry · Inventory',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                ToolMasterPage(organization: organization, userRole: userRole),
          ),
        ),
      ),
      _ModuleItem(
        icon: Icons.history_rounded,
        title: 'History Log',
        subtitle: 'Track usage and maintenance activities',
        color: AppColors.accentBlue,
        tag: 'Logs · Reports',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ToolHistoryPage()),
        ),
      ),
      _ModuleItem(
        icon: Icons.store_rounded,
        title: 'Tool Rooms',
        subtitle: 'Manage storage rooms and access',
        color: AppColors.accentBlue,
        tag: 'Rooms · Access',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                ToolRoomsPage(organization: organization, userRole: userRole),
          ),
        ),
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: AppBar(
        backgroundColor: AppColors.bgItem,
        elevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textSecond),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Tools & Hardware',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            ShaderMask(
              shaderCallback: (bounds) =>
                  AppColors.gradient.createShader(bounds),
              child: const Text(
                'Manage tools & hardware operations',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  color: Colors.white,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Section label
                  Row(
                    children: [
                      const Text(
                        'ALL MODULES',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.4,
                          color: AppColors.textSecond,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          height: 1,
                          color: Colors.black.withOpacity(0.06),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),

          // ── Module Cards ─────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final item = modules[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _ModuleCard(item: item),
                );
              }, childCount: modules.length),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

// ── Data model ────────────────────────────────────────────────────────────────

class _ModuleItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final String tag;
  final VoidCallback onTap;

  const _ModuleItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.tag,
    required this.onTap,
  });
}

// ── Card widget ───────────────────────────────────────────────────────────────

class _ModuleCard extends StatefulWidget {
  final _ModuleItem item;

  const _ModuleCard({required this.item});

  @override
  State<_ModuleCard> createState() => _ModuleCardState();
}

class _ModuleCardState extends State<_ModuleCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        item.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: item.color.withOpacity(0.08),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // Left accent bar
              Container(
                width: 5,
                height: 90,
                decoration: BoxDecoration(
                  color: item.color,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    bottomLeft: Radius.circular(20),
                  ),
                ),
              ),

              const SizedBox(width: 16),

              // Icon
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: item.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(item.icon, color: item.color, size: 24),
              ),

              const SizedBox(width: 14),

              // Text block
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Tag chip
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: item.color.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item.tag,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.4,
                            color: item.color,
                          ),
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        item.title,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),

                      const SizedBox(height: 3),

                      Text(
                        item.subtitle,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11,
                          height: 1.4,
                          color: AppColors.textSecond,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),

              // Arrow
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: item.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    color: item.color,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
