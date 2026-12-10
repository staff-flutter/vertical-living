// import 'package:flutter/material.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/project.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/services/RateConfiguration/materialwithlabourrateconfig.dart';
// import 'package:vertical_living/services/SessionpermissionService.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/views/ProjectsDrawer/Designlab/designlablistscreen.dart';
// import 'package:vertical_living/views/ProjectsDrawer/instantcalc/Instantcalculatorpage.dart';
// import 'package:vertical_living/views/ProjectsDrawer/Rateconfig/labourrateitems.dart';
// import 'package:vertical_living/views/ProjectsDrawer/Rateconfig/material_with_labour_rate_config_items_page.dart';
// import 'package:vertical_living/views/ProjectsDrawer/Rateconfig/materialwithlabourrate.dart';
// import 'package:vertical_living/views/ProjectsDrawer/Rateconfig/rateconfigmaterials.dart';
// import 'package:vertical_living/views/ProjectsDrawer/Rateconfig/rateconfigpresales.dart';
// import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/internalquotelist.dart';
// import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/presales_quotes_screen.dart';
// import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/quotevariantlist.dart';
// import 'package:vertical_living/views/ProjectsDrawer/accounting1/accountinglandingpage.dart';
// import 'package:vertical_living/views/ProjectsDrawer/cutlist/cutlistmanagementscreen.dart';
// import 'package:vertical_living/views/ProjectsDrawer/hr_department.dart';
// import 'package:vertical_living/views/ProjectsDrawer/internalQuote.dart';
// import 'package:vertical_living/views/ProjectsDrawer/logistics_page.dart';
// import 'package:vertical_living/views/ProjectsDrawer/material_inventory.dart';
// import 'package:vertical_living/views/ProjectsDrawer/pincodemodule/executionpartnersscreen.dart';
// import 'package:vertical_living/views/ProjectsDrawer/pincodemodule/partnerprojectallocation.dart';
// import 'package:vertical_living/views/ProjectsDrawer/pincodemodule/pincodemasterscreen.dart';
// import 'package:vertical_living/views/ProjectsDrawer/procurement_page.dart';
// import 'package:vertical_living/views/ProjectsDrawer/staff_tasks_page.dart';
// import 'package:vertical_living/views/dashboard/organization_details_page.dart';
// import 'package:vertical_living/views/orders/common_orders_page.dart';
// import 'package:vertical_living/views/profile/privacy_policy_page.dart';
// import 'package:vertical_living/views/project/projects_page.dart';
// import 'package:vertical_living/views/project/reference_designs_page.dart';
// import 'package:vertical_living/views/sub_contract/sub_contract_page.dart';
// import 'package:vertical_living/views/tools/tools_hardware_dashboard.dart';
// import 'package:vertical_living/views/work_library/work_library_page.dart';
// import 'package:vertical_living/widgets/logout_widget.dart';
// import 'package:vertical_living/widgets/notification_icon_widget.dart';
// import 'package:vertical_living/widgets/ticket_icon_widget.dart';
// import 'package:flutter/material.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/clientqoutes.dart';

// class ProjectsDrawer extends StatelessWidget {
//   final String organizationName;
//   final UserRole userRole;
//   final Organization? organization;
//   final Project? currentProject;

//   const ProjectsDrawer({
//     Key? key,
//     required this.organizationName,
//     required this.userRole,
//     this.organization,
//     this.currentProject,
//   }) : super(key: key);

//   // ── Drawer label -> permission module key ───────────────────────────────
//   // TODO — VERIFY 'Work Library' -> 'worktemplates': no exact 1:1 match
//   // found in ORG_MODULES, best guess by name similarity. Everything else
//   // below matches ORG_MODULES exactly (confirmed against web source
//   // 2026-07-03). `null` = not gated (either core nav, or no active module
//   // key exists on the backend for that feature yet).
//   static const Map<String, String?> _moduleKeyForLabel = {
//     'Accounting': 'accounts',
//     'Common Order':
//         null, // 'commonorder' is commented out / inactive in ORG_MODULES
//     'Cutlist Management':
//         'cutlist', // TODO — VERIFY: guessed by name similarity, not yet confirmed against ORG_MODULES
//     'Design Lab':
//         'designlab', // TODO — VERIFY: guessed by name similarity, mirrors the Cutlist Management pattern — not yet confirmed against ORG_MODULES
//     'HR Dept': 'hr',
//     'Instant Cost Calculator':
//         'instantcostcalculator', // TODO — VERIFY: guessed by name similarity, not yet confirmed against ORG_MODULES
//     'Logistics': 'logistics',
//     'Organization': null, // core nav, not module-gated
//     'Procurement': 'procurement',
//     'Product Inventory': 'productinventory',
//     'Projects': 'project_configuration',
//     'Reference Design': 'referencedesign',
//     'Staff Tasks': 'stafftask',
//     'Sub Contract': 'subcontract',
//     'Tools & Hardware': 'toolhardware',
//     'Work Library': 'worktemplates',
//   };

//   bool _isPermitted(String label) {
//     final moduleKey = _moduleKeyForLabel[label];
//     if (moduleKey == null) return true; // not gated
//     return SessionPermissions.instance.hasFullAccess ||
//         SessionPermissions.instance.canList(moduleKey);
//   }

//   static const List<Map<String, dynamic>> _menuItems = [
//     {'label': 'Accounting', 'icon': Icons.account_balance_wallet_outlined},
//     {'label': 'Common Order', 'icon': Icons.shopping_bag_outlined},
//     {'label': 'Cutlist Management', 'icon': Icons.content_cut_outlined},
//     {'label': 'Design Lab', 'icon': Icons.palette_outlined},
//     {'label': 'HR Dept', 'icon': Icons.people_outline},
//     {'label': 'Instant Cost Calculator', 'icon': Icons.calculate_outlined},
//     {'label': 'Logistics', 'icon': Icons.local_shipping_outlined},
//     {'label': 'Organization', 'icon': Icons.business_outlined},
//     {'label': 'Procurement', 'icon': Icons.inventory_2_outlined},
//     {'label': 'Product Inventory', 'icon': Icons.warehouse_outlined},
//     {'label': 'Projects', 'icon': Icons.folder_outlined},
//     {'label': 'Reference Design', 'icon': Icons.design_services_outlined},
//     {'label': 'Staff Tasks', 'icon': Icons.task_alt_outlined},
//     {'label': 'Sub Contract', 'icon': Icons.handshake_outlined},
//     {'label': 'Tools & Hardware', 'icon': Icons.build_outlined},
//     {'label': 'Work Library', 'icon': Icons.library_books_outlined},
//   ];

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);

//     return Drawer(
//       backgroundColor: Colors.white,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
//       ),
//       child: Column(
//         children: [
//           _buildHeader(r),
//           Expanded(
//             child: ListView(
//               padding: const EdgeInsets.only(top: 6),
//               children: [
//                 // ── Regular menu items — filtered to only visible (permitted)
//                 // items first, so dividers never sit next to a hidden item ──
//                 ...(() {
//                   final visibleItems = _menuItems
//                       .where((item) => _isPermitted(item['label'] as String))
//                       .toList();
//                   if (visibleItems.isEmpty) return <Widget>[];
//                   return List.generate(visibleItems.length * 2 - 1, (i) {
//                     if (i.isOdd) {
//                       return Divider(
//                         height: 1,
//                         indent: 20,
//                         endIndent: 20,
//                         color: AppColors.borderColor.withOpacity(0.12),
//                       );
//                     }
//                     final item = visibleItems[i ~/ 2];
//                     return _buildMenuItem(
//                       context,
//                       r,
//                       label: item['label'] as String,
//                       icon: item['icon'] as IconData,
//                     );
//                   });
//                 })(),

//                 Divider(
//                   height: 1,
//                   indent: 20,
//                   endIndent: 20,
//                   color: AppColors.borderColor.withOpacity(0.12),
//                 ),

//                 // ── Pincode Module expandable ──
//                 // Placed alphabetically ahead of "Quote Engine" (Q) and
//                 // "Rate Configuration" (R) among the expandable sections.
//                 _PincodeModuleSection(
//                   r: r,
//                   organization: organization,
//                   onNavigate: (widget) {
//                     Navigator.pop(context);
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(builder: (_) => widget),
//                     );
//                   },
//                   onNoOrg: () {
//                     Navigator.pop(context);
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(
//                         content: Text('Please select an organization first'),
//                       ),
//                     );
//                   },
//                   onRestricted: (label) =>
//                       _showRestrictedMessage(context, label),
//                 ),

//                 Divider(
//                   height: 1,
//                   indent: 20,
//                   endIndent: 20,
//                   color: AppColors.borderColor.withOpacity(0.12),
//                 ),

//                 // ── Quote Engine expandable ──
//                 _QuoteEngineSection(
//                   r: r,
//                   organization: organization,
//                   userRole: userRole,
//                   onNavigate: (widget) {
//                     Navigator.pop(context);
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(builder: (_) => widget),
//                     );
//                   },
//                   onNoOrg: () {
//                     Navigator.pop(context);
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(
//                         content: Text('Please select an organization first'),
//                       ),
//                     );
//                   },
//                   onRestricted: (label) =>
//                       _showRestrictedMessage(context, label),
//                 ),

//                 Divider(
//                   height: 1,
//                   indent: 20,
//                   endIndent: 20,
//                   color: AppColors.borderColor.withOpacity(0.12),
//                 ),

//                 // ── Rate Configuration expandable (now scrolls like Quote Engine) ──
//                 _RateConfigSection(
//                   r: r,
//                   organization: organization,
//                   onNavigate: (widget) {
//                     Navigator.pop(context);
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(builder: (_) => widget),
//                     );
//                   },
//                   onNoOrg: () {
//                     Navigator.pop(context);
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(
//                         content: Text('Please select an organization first'),
//                       ),
//                     );
//                   },
//                   onRestricted: (label) =>
//                       _showRestrictedMessage(context, label),
//                 ),
//               ],
//             ),
//           ),
//           _buildFooter(context, r),
//         ],
//       ),
//     );
//   }

//   // ── Header ──────────────────────────────────────────────────────────────────

//   Widget _buildHeader(ResponsiveHelper r) {
//     return Container(
//       width: double.infinity,
//       decoration: const BoxDecoration(gradient: AppColors.gradient),
//       padding: EdgeInsets.fromLTRB(
//         r.getSpacing(16),
//         r.getSpacing(48),
//         r.getSpacing(16),
//         r.getSpacing(20),
//       ),
//       child: Row(
//         children: [
//           Container(
//             width: r.getIconContainerSize(44),
//             height: r.getIconContainerSize(44),
//             decoration: BoxDecoration(
//               color: Colors.white.withOpacity(0.2),
//               borderRadius: BorderRadius.circular(12),
//               border: Border.all(color: Colors.white.withOpacity(0.3)),
//             ),
//             child: ClipRRect(
//               borderRadius: BorderRadius.circular(11),
//               child: Image.asset(
//                 'assets/icons/app_icon.png',
//                 fit: BoxFit.cover,
//               ),
//             ),
//           ),
//           SizedBox(width: r.getSpacing(12)),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   organizationName,
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: r.getFontSize(16),
//                     fontWeight: FontWeight.w700,
//                     color: Colors.white,
//                   ),
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//                 const SizedBox(height: 2),
//                 Text(
//                   userRole.name.toUpperCase(),
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: r.getFontSize(11),
//                     color: Colors.white.withOpacity(0.8),
//                     fontWeight: FontWeight.w500,
//                     letterSpacing: 0.5,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const NotificationIconWidget(),
//         ],
//       ),
//     );
//   }

//   // ── Menu Item ────────────────────────────────────────────────────────────────

//   Widget _buildMenuItem(
//     BuildContext context,
//     ResponsiveHelper r, {
//     required String label,
//     required IconData icon,
//   }) {
//     // Hidden entirely if not permitted — see _isPermitted().
//     if (!_isPermitted(label)) return const SizedBox.shrink();

//     return Material(
//       color: Colors.transparent,
//       child: InkWell(
//         onTap: () => _handleTap(context, label),
//         splashColor: AppColors.accentBlue.withOpacity(0.05),
//         highlightColor: AppColors.accentBlue.withOpacity(0.03),
//         child: Padding(
//           padding: EdgeInsets.symmetric(
//             horizontal: r.getSpacing(20),
//             vertical: r.getSpacing(13),
//           ),
//           child: Row(
//             children: [
//               Icon(icon, color: AppColors.textSecond, size: r.getIconSize(20)),
//               SizedBox(width: r.getSpacing(16)),
//               Expanded(
//                 child: Text(
//                   label,
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: r.getFontSize(14),
//                     fontWeight: FontWeight.w400,
//                     color: AppColors.textPrimary,
//                   ),
//                 ),
//               ),
//               Icon(
//                 Icons.chevron_right_rounded,
//                 size: r.getIconSize(18),
//                 color: AppColors.textMuted,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   void _showRestrictedMessage(BuildContext context, String label) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text("You don't have access to $label"),
//         behavior: SnackBarBehavior.floating,
//         backgroundColor: AppColors.textSecond,
//       ),
//     );
//   }

//   // ── Footer ───────────────────────────────────────────────────────────────────

//   Widget _buildFooter(BuildContext context, ResponsiveHelper r) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         border: Border(
//           top: BorderSide(color: AppColors.borderColor.withOpacity(0.15)),
//         ),
//       ),
//       padding: EdgeInsets.fromLTRB(
//         r.getSpacing(12),
//         r.getSpacing(8),
//         r.getSpacing(12),
//         r.getSpacing(16) + MediaQuery.of(context).padding.bottom,
//       ),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Row(
//             children: [
//               if (organization != null)
//                 Expanded(
//                   child: TicketIconWidget(
//                     organizationId: organization!.id,
//                     organization: organization!,
//                     userRole: userRole,
//                   ),
//                 ),
//               Expanded(
//                 child: _footerBtn(
//                   label: 'Privacy Policy',
//                   icon: Icons.privacy_tip_outlined,
//                   onTap: () {
//                     Navigator.pop(context);
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(builder: (_) => PrivacyPolicyPage()),
//                     );
//                   },
//                   r: r,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 4),
//           Center(
//             child: LogoutButtonWidget(
//               showAsListTile: true,
//               label: 'Logout',
//               icon: Icons.logout_rounded,
//               iconColor: AppColors.textSecond,
//               textColor: AppColors.textSecond,
//               title: '',
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _footerBtn({
//     required String label,
//     required IconData icon,
//     required VoidCallback onTap,
//     required ResponsiveHelper r,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Padding(
//         padding: const EdgeInsets.symmetric(vertical: 8),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(icon, size: r.getIconSize(15), color: AppColors.textSecond),
//             const SizedBox(width: 5),
//             Text(
//               label,
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: r.getFontSize(12),
//                 color: AppColors.textSecond,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ── Navigation ───────────────────────────────────────────────────────────────
//   // NOTE: permission check already happened in _buildMenuItem's onTap — by the
//   // time this runs, `label` is guaranteed permitted. This method is unchanged
//   // from before other than that guarantee.

//   void _handleTap(BuildContext context, String label) {
//     Navigator.pop(context);
//     if (organization == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Please select an organization first')),
//       );
//       return;
//     }
//     final orgId = organization!.id;

//     switch (label) {
//       case 'Accounting':
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (_) => AccountingLandingPage(organizationId: orgId),
//           ),
//         );
//         break;
//       case 'Common Order':
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (_) => CommonOrdersPage(
//               organization: organization!,
//               userRole: userRole,
//             ),
//           ),
//         );
//         break;
//       case 'Cutlist Management':
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (_) => CutlistManagementScreen(organizationId: orgId),
//           ),
//         );
//         break;
//       case 'Design Lab':
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (_) => DesignLabListScreen(organizationId: orgId),
//           ),
//         );
//         break;
//       case 'HR Dept':
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (_) => HumanResourcesPage(organizationId: orgId),
//           ),
//         );
//         break;
//       case 'Instant Cost Calculator':
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (_) => InstantCostCalculatorPage(organizationId: orgId),
//           ),
//         );
//         break;
//       case 'Logistics':
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (_) => LogisticsShipmentsPage(
//               organization: organization!,
//               userRole: userRole,
//             ),
//           ),
//         );
//         break;
//       case 'Organization':
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (_) => OrganizationDetailsPage(
//               organization: organization!,
//               userRole: userRole,
//             ),
//           ),
//         );
//         break;
//       case 'Procurement':
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (_) => ProcurementListPage(
//               organization: organization!,
//               userRole: userRole,
//             ),
//           ),
//         );
//         break;
//       case 'Product Inventory':
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (_) => MaterialInventoryPage(
//               organizationId: orgId,
//               userRole: userRole,
//             ),
//           ),
//         );
//         break;
//       case 'Projects':
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (_) =>
//                 ProjectsPage(organization: organization!, userRole: userRole),
//           ),
//         );
//         break;
//       case 'Reference Design':
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (_) => ReferenceDesignsPage(organizationId: orgId),
//           ),
//         );
//         break;
//       case 'Staff Tasks':
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (_) =>
//                 StaffTasksPage(organizationId: orgId, userRole: userRole.name),
//           ),
//         );
//         break;
//       case 'Sub Contract':
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (_) =>
//                 SubContractPage(organizationId: orgId, userRole: userRole.name),
//           ),
//         );
//         break;
//       case 'Tools & Hardware':
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (_) => ToolsHardwareDashboard(
//               organization: organization!,
//               userRole: userRole,
//             ),
//           ),
//         );
//         break;
//       case 'Work Library':
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (_) =>
//                 WorkLibraryPage(organisationId: orgId, userRole: userRole.name),
//           ),
//         );
//         break;
//       default:
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(SnackBar(content: Text('$label: updating soon')));
//     }
//   }
// }

// // ─── Pincode Module Expandable Section ────────────────────────────────────

// class _PincodeModuleSection extends StatefulWidget {
//   final ResponsiveHelper r;
//   final Organization? organization;
//   final void Function(Widget page) onNavigate;
//   final VoidCallback onNoOrg;
//   final void Function(String label) onRestricted;

//   const _PincodeModuleSection({
//     required this.r,
//     required this.organization,
//     required this.onNavigate,
//     required this.onNoOrg,
//     required this.onRestricted,
//   });

//   @override
//   State<_PincodeModuleSection> createState() => _PincodeModuleSectionState();
// }

// class _PincodeModuleSectionState extends State<_PincodeModuleSection> {
//   bool _expanded = false;

//   // TODO — VERIFY: no confirmed ORG_MODULES key exists yet for the pincode
//   // module (it's brand new), so this guesses 'pincode' as the module key,
//   // matching the pattern used elsewhere in this file for unconfirmed keys.
//   // Replace with the real key once the backend/ORG_MODULES value is known.
//   static const _subItems = [
//     {
//       'label': 'Pincode Master',
//       'icon': Icons.location_on_outlined,
//       'active': true,
//       'moduleKey': 'pincode',
//     },
//     {
//       'label': 'Partner Project Allocation',
//       'icon': Icons.link_rounded,
//       'active': true,
//       'moduleKey': 'pincode',
//     },
//     {
//       'label': 'Execution Partner',
//       'icon': Icons.groups_outlined,
//       'active': true,
//       'moduleKey': 'pincode',
//     },
//   ];

//   bool _isPermitted(String moduleKey) =>
//       SessionPermissions.instance.hasFullAccess ||
//       SessionPermissions.instance.canList(moduleKey);

//   void _onSubTap(String label, bool active, String moduleKey) {
//     if (!active) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('$label: coming soon'),
//           behavior: SnackBarBehavior.floating,
//           backgroundColor: AppColors.textSecond,
//         ),
//       );
//       return;
//     }

//     if (!_isPermitted(moduleKey)) {
//       widget.onRestricted(label);
//       return;
//     }

//     if (widget.organization == null) {
//       widget.onNoOrg();
//       return;
//     }

//     final orgId = widget.organization!.id;

//     switch (label) {
//       case 'Pincode Master':
//         widget.onNavigate(PincodeMasterScreen(organizationId: orgId));
//         break;
//       case 'Partner Project Allocation':
//         widget.onNavigate(
//           PartnerProjectAllocationScreen(organizationId: orgId),
//         );
//         break;
//       case 'Execution Partner':
//         widget.onNavigate(ExecutionPartnersScreen(organizationId: orgId));
//         break;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final r = widget.r;

//     return Column(
//       children: [
//         // ── Header row ──────────────────────────────────────
//         Material(
//           color: Colors.transparent,
//           child: InkWell(
//             onTap: () => setState(() => _expanded = !_expanded),
//             splashColor: AppColors.accentBlue.withOpacity(0.05),
//             highlightColor: AppColors.accentBlue.withOpacity(0.03),
//             child: Padding(
//               padding: EdgeInsets.symmetric(
//                 horizontal: r.getSpacing(20),
//                 vertical: r.getSpacing(13),
//               ),
//               child: Row(
//                 children: [
//                   Icon(
//                     Icons.pin_drop_outlined,
//                     color: _expanded
//                         ? AppColors.accentBlue
//                         : AppColors.textSecond,
//                     size: r.getIconSize(20),
//                   ),
//                   SizedBox(width: r.getSpacing(16)),
//                   Expanded(
//                     child: Text(
//                       'Pincode Module',
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: r.getFontSize(14),
//                         fontWeight: _expanded
//                             ? FontWeight.w600
//                             : FontWeight.w400,
//                         color: _expanded
//                             ? AppColors.accentBlue
//                             : AppColors.textPrimary,
//                       ),
//                     ),
//                   ),
//                   AnimatedRotation(
//                     turns: _expanded ? 0.5 : 0,
//                     duration: const Duration(milliseconds: 200),
//                     child: Icon(
//                       Icons.keyboard_arrow_down_rounded,
//                       size: r.getIconSize(20),
//                       color: _expanded
//                           ? AppColors.accentBlue
//                           : AppColors.textMuted,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),

//         // ── Animated sub-items ──────────────────────────────
//         AnimatedCrossFade(
//           duration: const Duration(milliseconds: 200),
//           crossFadeState: _expanded
//               ? CrossFadeState.showFirst
//               : CrossFadeState.showSecond,
//           firstChild: Container(
//             margin: const EdgeInsets.only(bottom: 4),
//             decoration: BoxDecoration(
//               color: AppColors.bgCard,
//               border: Border(
//                 left: BorderSide(
//                   color: AppColors.accentBlue.withOpacity(0.25),
//                   width: 2,
//                 ),
//               ),
//             ),
//             child: Column(
//               children: _subItems
//                   .where((item) {
//                     final active = item['active'] as bool;
//                     final moduleKey = item['moduleKey'] as String;
//                     return !active || _isPermitted(moduleKey);
//                   })
//                   .map((item) {
//                     final label = item['label'] as String;
//                     final icon = item['icon'] as IconData;
//                     final active = item['active'] as bool;
//                     final moduleKey = item['moduleKey'] as String;

//                     return Material(
//                       color: Colors.transparent,
//                       child: InkWell(
//                         onTap: () => _onSubTap(label, active, moduleKey),
//                         splashColor: AppColors.accentBlue.withOpacity(0.05),
//                         child: Padding(
//                           padding: EdgeInsets.only(
//                             left: r.getSpacing(36),
//                             right: r.getSpacing(20),
//                             top: r.getSpacing(12),
//                             bottom: r.getSpacing(12),
//                           ),
//                           child: Row(
//                             children: [
//                               Icon(
//                                 icon,
//                                 size: r.getIconSize(17),
//                                 color: active
//                                     ? AppColors.accentBlue
//                                     : AppColors.textMuted,
//                               ),
//                               SizedBox(width: r.getSpacing(12)),
//                               Expanded(
//                                 child: Text(
//                                   label,
//                                   style: TextStyle(
//                                     fontFamily: 'Poppins',
//                                     fontSize: r.getFontSize(13),
//                                     fontWeight: active
//                                         ? FontWeight.w500
//                                         : FontWeight.w400,
//                                     color: active
//                                         ? AppColors.textPrimary
//                                         : AppColors.textMuted,
//                                   ),
//                                 ),
//                               ),
//                               if (active)
//                                 Icon(
//                                   Icons.chevron_right_rounded,
//                                   size: r.getIconSize(16),
//                                   color: AppColors.accentBlue,
//                                 )
//                               else
//                                 Container(
//                                   padding: const EdgeInsets.symmetric(
//                                     horizontal: 6,
//                                     vertical: 2,
//                                   ),
//                                   decoration: BoxDecoration(
//                                     color: AppColors.bgItem,
//                                     borderRadius: BorderRadius.circular(4),
//                                   ),
//                                   child: const Text(
//                                     'Soon',
//                                     style: TextStyle(
//                                       color: AppColors.textMuted,
//                                       fontSize: 9,
//                                       fontWeight: FontWeight.w500,
//                                     ),
//                                   ),
//                                 ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     );
//                   })
//                   .toList(),
//             ),
//           ),
//           secondChild: const SizedBox.shrink(),
//         ),
//       ],
//     );
//   }
// }

// // ─── Quote Engine Expandable Section ──────────────────────────────────────────

// class _QuoteEngineSection extends StatefulWidget {
//   final UserRole userRole;
//   final ResponsiveHelper r;
//   final Organization? organization;
//   final void Function(Widget page) onNavigate;
//   final VoidCallback onNoOrg;
//   final void Function(String label) onRestricted;

//   const _QuoteEngineSection({
//     required this.r,
//     required this.organization,
//     required this.onNavigate,
//     required this.onNoOrg,
//     required this.userRole,
//     required this.onRestricted,
//   });

//   @override
//   State<_QuoteEngineSection> createState() => _QuoteEngineSectionState();
// }

// class _QuoteEngineSectionState extends State<_QuoteEngineSection>
//     with SingleTickerProviderStateMixin {
//   bool _expanded = false;

//   // ── Sub-items: 'active' = navigation wired up. 'moduleKey' = permission
//   // gate (matches ORG_MODULES exactly — confirmed 2026-07-03). ──────────────
//   static const _subItems = [
//     {
//       'label': 'Pre Sales Quote',
//       'icon': Icons.request_quote_outlined,
//       'active': true,
//       'moduleKey': 'presales',
//     },
//     {
//       'label': 'Internal Quote',
//       'icon': Icons.description_outlined,
//       'active': true,
//       'moduleKey': 'internalquote',
//     },
//     {
//       'label': 'Quote Variant',
//       'icon': Icons.difference_outlined,
//       'active': true,
//       'moduleKey': 'quotevariant',
//     },
//     {
//       'label': 'Quotes for Clients',
//       'icon': Icons.person_outline_rounded,
//       'active': true,
//       'moduleKey': 'clientquote',
//     },
//   ];

//   bool _isPermitted(String moduleKey) =>
//       SessionPermissions.instance.hasFullAccess ||
//       SessionPermissions.instance.canList(moduleKey);

//   void _onSubTap(String label, bool active, String moduleKey) {
//     if (!active) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('$label: coming soon'),
//           behavior: SnackBarBehavior.floating,
//           backgroundColor: AppColors.textSecond,
//         ),
//       );
//       return;
//     }

//     if (!_isPermitted(moduleKey)) {
//       widget.onRestricted(label);
//       return;
//     }

//     // Guard: org must be selected
//     if (widget.organization == null) {
//       widget.onNoOrg();
//       return;
//     }

//     final orgId = widget.organization!.id;

//     switch (label) {
//       case 'Pre Sales Quote':
//         widget.onNavigate(PreSalesQuotesScreen(organizationId: orgId));
//         break;
//       case 'Quotes for Clients':
//         widget.onNavigate(ClientQuotesPage(organizationId: orgId));
//         break;
//       case 'Internal Quote':
//         widget.onNavigate(
//           InternalQuoteListScreen(organizationId: widget.organization!.id),
//         );
//         break;
//       case 'Quote Variant':
//         widget.onNavigate(
//           QuoteVariantListScreen(organizationId: widget.organization!.id),
//         );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final r = widget.r;

//     return Column(
//       children: [
//         // ── Header row ──────────────────────────────────────
//         Material(
//           color: Colors.transparent,
//           child: InkWell(
//             onTap: () => setState(() => _expanded = !_expanded),
//             splashColor: AppColors.accentBlue.withOpacity(0.05),
//             highlightColor: AppColors.accentBlue.withOpacity(0.03),
//             child: Padding(
//               padding: EdgeInsets.symmetric(
//                 horizontal: r.getSpacing(20),
//                 vertical: r.getSpacing(13),
//               ),
//               child: Row(
//                 children: [
//                   Icon(
//                     Icons.auto_awesome_outlined,
//                     color: _expanded
//                         ? AppColors.accentBlue
//                         : AppColors.textSecond,
//                     size: r.getIconSize(20),
//                   ),
//                   SizedBox(width: r.getSpacing(16)),
//                   Expanded(
//                     child: Text(
//                       'Quote Engine',
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: r.getFontSize(14),
//                         fontWeight: _expanded
//                             ? FontWeight.w600
//                             : FontWeight.w400,
//                         color: _expanded
//                             ? AppColors.accentBlue
//                             : AppColors.textPrimary,
//                       ),
//                     ),
//                   ),
//                   AnimatedRotation(
//                     turns: _expanded ? 0.5 : 0,
//                     duration: const Duration(milliseconds: 200),
//                     child: Icon(
//                       Icons.keyboard_arrow_down_rounded,
//                       size: r.getIconSize(20),
//                       color: _expanded
//                           ? AppColors.accentBlue
//                           : AppColors.textMuted,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),

//         // ── Animated sub-items ──────────────────────────────
//         AnimatedCrossFade(
//           duration: const Duration(milliseconds: 200),
//           crossFadeState: _expanded
//               ? CrossFadeState.showFirst
//               : CrossFadeState.showSecond,
//           firstChild: Container(
//             margin: const EdgeInsets.only(bottom: 4),
//             decoration: BoxDecoration(
//               color: AppColors.bgCard,
//               border: Border(
//                 left: BorderSide(
//                   color: AppColors.accentBlue.withOpacity(0.25),
//                   width: 2,
//                 ),
//               ),
//             ),
//             child: Column(
//               children: _subItems
//                   .where((item) {
//                     // Hide entirely if the module is permission-restricted.
//                     // "Coming soon" items still show (not a permission issue).
//                     final active = item['active'] as bool;
//                     final moduleKey = item['moduleKey'] as String;
//                     return !active || _isPermitted(moduleKey);
//                   })
//                   .map((item) {
//                     final label = item['label'] as String;
//                     final icon = item['icon'] as IconData;
//                     final active = item['active'] as bool;
//                     final moduleKey = item['moduleKey'] as String;

//                     return Material(
//                       color: Colors.transparent,
//                       child: InkWell(
//                         onTap: () => _onSubTap(label, active, moduleKey),
//                         splashColor: AppColors.accentBlue.withOpacity(0.05),
//                         child: Padding(
//                           padding: EdgeInsets.only(
//                             left: r.getSpacing(36),
//                             right: r.getSpacing(20),
//                             top: r.getSpacing(12),
//                             bottom: r.getSpacing(12),
//                           ),
//                           child: Row(
//                             children: [
//                               Icon(
//                                 icon,
//                                 size: r.getIconSize(17),
//                                 color: active
//                                     ? AppColors.accentBlue
//                                     : AppColors.textMuted,
//                               ),
//                               SizedBox(width: r.getSpacing(12)),
//                               Expanded(
//                                 child: Text(
//                                   label,
//                                   style: TextStyle(
//                                     fontFamily: 'Poppins',
//                                     fontSize: r.getFontSize(13),
//                                     fontWeight: active
//                                         ? FontWeight.w500
//                                         : FontWeight.w400,
//                                     color: active
//                                         ? AppColors.textPrimary
//                                         : AppColors.textMuted,
//                                   ),
//                                 ),
//                               ),
//                               if (active)
//                                 Icon(
//                                   Icons.chevron_right_rounded,
//                                   size: r.getIconSize(16),
//                                   color: AppColors.accentBlue,
//                                 )
//                               else
//                                 Container(
//                                   padding: const EdgeInsets.symmetric(
//                                     horizontal: 6,
//                                     vertical: 2,
//                                   ),
//                                   decoration: BoxDecoration(
//                                     color: AppColors.bgItem,
//                                     borderRadius: BorderRadius.circular(4),
//                                   ),
//                                   child: Text(
//                                     'Soon',
//                                     style: TextStyle(
//                                       color: AppColors.textMuted,
//                                       fontSize: 9,
//                                       fontWeight: FontWeight.w500,
//                                     ),
//                                   ),
//                                 ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     );
//                   })
//                   .toList(),
//             ),
//           ),
//           secondChild: const SizedBox.shrink(),
//         ),
//       ],
//     );
//   }
// }

// class _RateConfigSection extends StatefulWidget {
//   final ResponsiveHelper r;
//   final Organization? organization;
//   final void Function(Widget page) onNavigate;
//   final VoidCallback onNoOrg;
//   final void Function(String label) onRestricted;

//   const _RateConfigSection({
//     required this.r,
//     required this.organization,
//     required this.onNavigate,
//     required this.onNoOrg,
//     required this.onRestricted,
//   });

//   @override
//   State<_RateConfigSection> createState() => _RateConfigSectionState();
// }

// class _RateConfigSectionState extends State<_RateConfigSection> {
//   bool _expanded = false;

//   // moduleKey mapping matches ORG_MODULES exactly (confirmed 2026-07-03).
//   static const _subItems = [
//     {
//       'label': 'Rate Config (Pre Sales)',
//       'icon': Icons.rate_review_outlined,
//       'active': true,
//       'moduleKey': 'presalesmaterialrateconfig',
//     },
//     {
//       'label': 'Rate Config (Material)',
//       'icon': Icons.category_outlined,
//       'active': true,
//       'moduleKey': 'materialrateconfig',
//     },
//     {
//       'label': 'Rate Config (Staff)',
//       'icon': Icons.people_outline,
//       'active': true,
//       'moduleKey': 'labourratequote',
//     },
//     {
//       'label': 'Rate Config (Material & Staff)',
//       'icon': Icons.tune_outlined,
//       'active': true,
//       'moduleKey': 'materialwithlabourratequote',
//     },
//   ];

//   bool _isPermitted(String moduleKey) =>
//       SessionPermissions.instance.hasFullAccess ||
//       SessionPermissions.instance.canList(moduleKey);

//   Future<void> _onSubTap(String label, bool active, String moduleKey) async {
//     if (!active) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('$label: coming soon'),
//           behavior: SnackBarBehavior.floating,
//           backgroundColor: AppColors.textSecond,
//         ),
//       );
//       return;
//     }

//     if (!_isPermitted(moduleKey)) {
//       widget.onRestricted(label);
//       return;
//     }

//     if (widget.organization == null) {
//       widget.onNoOrg();
//       return;
//     }

//     final orgId = widget.organization!.id;

//     switch (label) {
//       case 'Rate Config (Pre Sales)':
//         widget.onNavigate(RateConfigPreSalesPage(organizationId: orgId));
//         break;
//       case 'Rate Config (Material)':
//         widget.onNavigate(RateConfigMaterialsPage(organizationId: orgId));
//         break;
//       case 'Rate Config (Staff)':
//         widget.onNavigate(LabourRateConfigPage(organizationId: orgId));
//         break;
//       case 'Rate Config (Material & Staff)':
//         await _openMaterialWithLabourDirect(orgId);
//         break;
//     }
//   }

//   Future<void> _openMaterialWithLabourDirect(String orgId) async {
//     final service = MaterialWithLabourRateConfigService();
//     try {
//       final categories = await service.getCategories(orgId);
//       final list = categories.whereType<Map<String, dynamic>>().toList();

//       if (list.isEmpty) {
//         widget.onNavigate(
//           MaterialWithLabourRateConfigPage(organizationId: orgId),
//         );
//         return;
//       }

//       widget.onNavigate(
//         MaterialWithLabourRateConfigItemsPage(
//           organizationId: orgId,
//           category: list.first,
//         ),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('Failed to load category: $e')));
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final r = widget.r;

//     return Column(
//       children: [
//         // Header row
//         Material(
//           color: Colors.transparent,
//           child: InkWell(
//             onTap: () => setState(() => _expanded = !_expanded),
//             splashColor: AppColors.accentBlue.withOpacity(0.05),
//             highlightColor: AppColors.accentBlue.withOpacity(0.03),
//             child: Padding(
//               padding: EdgeInsets.symmetric(
//                 horizontal: r.getSpacing(20),
//                 vertical: r.getSpacing(13),
//               ),
//               child: Row(
//                 children: [
//                   Icon(
//                     Icons.settings_outlined,
//                     color: _expanded
//                         ? AppColors.accentBlue
//                         : AppColors.textSecond,
//                     size: r.getIconSize(20),
//                   ),
//                   SizedBox(width: r.getSpacing(16)),
//                   Expanded(
//                     child: Text(
//                       'Rate Configuration',
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: r.getFontSize(14),
//                         fontWeight: _expanded
//                             ? FontWeight.w600
//                             : FontWeight.w400,
//                         color: _expanded
//                             ? AppColors.accentBlue
//                             : AppColors.textPrimary,
//                       ),
//                     ),
//                   ),
//                   AnimatedRotation(
//                     turns: _expanded ? 0.5 : 0,
//                     duration: const Duration(milliseconds: 200),
//                     child: Icon(
//                       Icons.keyboard_arrow_down_rounded,
//                       size: r.getIconSize(20),
//                       color: _expanded
//                           ? AppColors.accentBlue
//                           : AppColors.textMuted,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),

//         // Animated sub-items
//         AnimatedCrossFade(
//           duration: const Duration(milliseconds: 200),
//           crossFadeState: _expanded
//               ? CrossFadeState.showFirst
//               : CrossFadeState.showSecond,
//           firstChild: Container(
//             margin: const EdgeInsets.only(bottom: 4),
//             decoration: BoxDecoration(
//               color: AppColors.bgCard,
//               border: Border(
//                 left: BorderSide(
//                   color: AppColors.accentBlue.withOpacity(0.25),
//                   width: 2,
//                 ),
//               ),
//             ),
//             child: Column(
//               children: _subItems
//                   .where((item) {
//                     // Hide entirely if the module is permission-restricted.
//                     // "Coming soon" items still show (not a permission issue).
//                     final active = item['active'] as bool;
//                     final moduleKey = item['moduleKey'] as String;
//                     return !active || _isPermitted(moduleKey);
//                   })
//                   .map((item) {
//                     final label = item['label'] as String;
//                     final icon = item['icon'] as IconData;
//                     final active = item['active'] as bool;
//                     final moduleKey = item['moduleKey'] as String;

//                     return Material(
//                       color: Colors.transparent,
//                       child: InkWell(
//                         onTap: () => _onSubTap(label, active, moduleKey),
//                         splashColor: AppColors.accentBlue.withOpacity(0.05),
//                         child: Padding(
//                           padding: EdgeInsets.only(
//                             left: r.getSpacing(36),
//                             right: r.getSpacing(20),
//                             top: r.getSpacing(12),
//                             bottom: r.getSpacing(12),
//                           ),
//                           child: Row(
//                             children: [
//                               Icon(
//                                 icon,
//                                 size: r.getIconSize(17),
//                                 color: active
//                                     ? AppColors.accentBlue
//                                     : AppColors.textMuted,
//                               ),
//                               SizedBox(width: r.getSpacing(12)),
//                               Expanded(
//                                 child: Text(
//                                   label,
//                                   style: TextStyle(
//                                     fontFamily: 'Poppins',
//                                     fontSize: r.getFontSize(13),
//                                     fontWeight: active
//                                         ? FontWeight.w500
//                                         : FontWeight.w400,
//                                     color: active
//                                         ? AppColors.textPrimary
//                                         : AppColors.textMuted,
//                                   ),
//                                 ),
//                               ),
//                               if (active)
//                                 Icon(
//                                   Icons.chevron_right_rounded,
//                                   size: r.getIconSize(16),
//                                   color: AppColors.accentBlue,
//                                 )
//                               else
//                                 Container(
//                                   padding: const EdgeInsets.symmetric(
//                                     horizontal: 6,
//                                     vertical: 2,
//                                   ),
//                                   decoration: BoxDecoration(
//                                     color: AppColors.bgItem,
//                                     borderRadius: BorderRadius.circular(4),
//                                   ),
//                                   child: const Text(
//                                     'Soon',
//                                     style: TextStyle(
//                                       color: AppColors.textMuted,
//                                       fontSize: 9,
//                                       fontWeight: FontWeight.w500,
//                                     ),
//                                   ),
//                                 ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     );
//                   })
//                   .toList(),
//             ),
//           ),
//           secondChild: const SizedBox.shrink(),
//         ),
//       ],
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/RateConfiguration/materialwithlabourrateconfig.dart';
import 'package:vertical_living/services/SessionpermissionService.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/views/ProjectsDrawer/Designlab/designlablistscreen.dart';
import 'package:vertical_living/views/ProjectsDrawer/EBModule/ebdashboardscreen.dart';
import 'package:vertical_living/views/ProjectsDrawer/EBModule/eblogslistscreen.dart';
import 'package:vertical_living/views/ProjectsDrawer/EBModule/premiseslistscreen.dart';
import 'package:vertical_living/views/ProjectsDrawer/EBModule/tarifflistscreen.dart';
import 'package:vertical_living/views/ProjectsDrawer/instantcalc/Instantcalculatorpage.dart';
import 'package:vertical_living/views/ProjectsDrawer/Rateconfig/labourrateitems.dart';
import 'package:vertical_living/views/ProjectsDrawer/Rateconfig/material_with_labour_rate_config_items_page.dart';
import 'package:vertical_living/views/ProjectsDrawer/Rateconfig/materialwithlabourrate.dart';
import 'package:vertical_living/views/ProjectsDrawer/Rateconfig/rateconfigmaterials.dart';
import 'package:vertical_living/views/ProjectsDrawer/Rateconfig/rateconfigpresales.dart';
import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/internalquotelist.dart';
import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/presales_quotes_screen.dart';
import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/quotevariantlist.dart';
import 'package:vertical_living/views/ProjectsDrawer/accounting1/accountinglandingpage.dart';
import 'package:vertical_living/views/ProjectsDrawer/cutlist/cutlistmanagementscreen.dart';
import 'package:vertical_living/views/ProjectsDrawer/hr_department.dart';
import 'package:vertical_living/views/ProjectsDrawer/internalQuote.dart';
import 'package:vertical_living/views/ProjectsDrawer/logistics_page.dart';
import 'package:vertical_living/views/ProjectsDrawer/material_inventory.dart';
import 'package:vertical_living/views/ProjectsDrawer/pincodemodule/executionpartnersscreen.dart';
import 'package:vertical_living/views/ProjectsDrawer/pincodemodule/partnerprojectallocation.dart';
import 'package:vertical_living/views/ProjectsDrawer/pincodemodule/pincodemasterscreen.dart';
import 'package:vertical_living/views/ProjectsDrawer/procurement_page.dart';
import 'package:vertical_living/views/ProjectsDrawer/staff_tasks_page.dart';
import 'package:vertical_living/views/dashboard/organization_details_page.dart';
import 'package:vertical_living/views/orders/common_orders_page.dart';
import 'package:vertical_living/views/profile/privacy_policy_page.dart';
import 'package:vertical_living/views/project/projects_page.dart';
import 'package:vertical_living/views/project/reference_designs_page.dart';
import 'package:vertical_living/views/sub_contract/sub_contract_page.dart';
import 'package:vertical_living/views/tools/tools_hardware_dashboard.dart';
import 'package:vertical_living/views/work_library/work_library_page.dart';
import 'package:vertical_living/widgets/logout_widget.dart';
import 'package:vertical_living/widgets/notification_icon_widget.dart';
import 'package:vertical_living/widgets/ticket_icon_widget.dart';
import 'package:flutter/material.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/clientqoutes.dart';

class ProjectsDrawer extends StatelessWidget {
  final String organizationName;
  final UserRole userRole;
  final Organization? organization;
  final Project? currentProject;
  const ProjectsDrawer({
    Key? key,
    required this.organizationName,
    required this.userRole,
    this.organization,
    this.currentProject,
  }) : super(key: key);

  // ── Drawer label -> permission module key ───────────────────────────────
  // TODO — VERIFY 'Work Library' -> 'worktemplates': no exact 1:1 match
  // found in ORG_MODULES, best guess by name similarity. Everything else
  // below matches ORG_MODULES exactly (confirmed against web source
  // 2026-07-03). `null` = not gated (either core nav, or no active module
  // key exists on the backend for that feature yet).
  static const Map<String, String?> _moduleKeyForLabel = {
    'Accounting': 'accounts',
    'Common Order':
        null, // 'commonorder' is commented out / inactive in ORG_MODULES
    'Cutlist Management':
        'cutlist', // TODO — VERIFY: guessed by name similarity, not yet confirmed against ORG_MODULES
    'Design Lab':
        'designlab', // TODO — VERIFY: guessed by name similarity, mirrors the Cutlist Management pattern — not yet confirmed against ORG_MODULES
    'HR Dept': 'hr',
    'Instant Cost Calculator':
        'instantcostcalculator', // TODO — VERIFY: guessed by name similarity, not yet confirmed against ORG_MODULES
    'Logistics': 'logistics',
    'Organization': null, // core nav, not module-gated
    'Procurement': 'procurement',
    'Product Inventory': 'productinventory',
    'Projects': 'project_configuration',
    'Reference Design': 'referencedesign',
    'Staff Tasks': 'stafftask',
    'Sub Contract': 'subcontract',
    'Tools & Hardware': 'toolhardware',
    'Work Library': 'worktemplates',
  };

  bool _isPermitted(String label) {
    final moduleKey = _moduleKeyForLabel[label];
    if (moduleKey == null) return true; // not gated
    return SessionPermissions.instance.hasFullAccess ||
        SessionPermissions.instance.canList(moduleKey);
  }

  static const List<Map<String, dynamic>> _menuItems = [
    {'label': 'Accounting', 'icon': Icons.account_balance_wallet_outlined},
    {'label': 'Common Order', 'icon': Icons.shopping_bag_outlined},
    {'label': 'Cutlist Management', 'icon': Icons.content_cut_outlined},
    {'label': 'Design Lab', 'icon': Icons.palette_outlined},
    {'label': 'HR Dept', 'icon': Icons.people_outline},
    {'label': 'Instant Cost Calculator', 'icon': Icons.calculate_outlined},
    {'label': 'Logistics', 'icon': Icons.local_shipping_outlined},
    {'label': 'Organization', 'icon': Icons.business_outlined},
    {'label': 'Procurement', 'icon': Icons.inventory_2_outlined},
    {'label': 'Product Inventory', 'icon': Icons.warehouse_outlined},
    {'label': 'Projects', 'icon': Icons.folder_outlined},
    {'label': 'Reference Design', 'icon': Icons.design_services_outlined},
    {'label': 'Staff Tasks', 'icon': Icons.task_alt_outlined},
    {'label': 'Sub Contract', 'icon': Icons.handshake_outlined},
    {'label': 'Tools & Hardware', 'icon': Icons.build_outlined},
    {'label': 'Work Library', 'icon': Icons.library_books_outlined},
  ];

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);

    return Drawer(
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
      ),
      child: Column(
        children: [
          _buildHeader(r),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(top: 6),
              children: [
                // ── Regular menu items — filtered to only visible (permitted)
                // items first, so dividers never sit next to a hidden item ──
                ...(() {
                  final visibleItems = _menuItems
                      .where((item) => _isPermitted(item['label'] as String))
                      .toList();
                  if (visibleItems.isEmpty) return <Widget>[];
                  return List.generate(visibleItems.length * 2 - 1, (i) {
                    if (i.isOdd) {
                      return Divider(
                        height: 1,
                        indent: 20,
                        endIndent: 20,
                        color: AppColors.borderColor.withOpacity(0.12),
                      );
                    }
                    final item = visibleItems[i ~/ 2];
                    return _buildMenuItem(
                      context,
                      r,
                      label: item['label'] as String,
                      icon: item['icon'] as IconData,
                    );
                  });
                })(),

                Divider(
                  height: 1,
                  indent: 20,
                  endIndent: 20,
                  color: AppColors.borderColor.withOpacity(0.12),
                ),

                // ── EB Management expandable ──
                // Placed alphabetically ahead of "Pincode Module" (P) among
                // the expandable sections.
                _EBManagementSection(
                  r: r,
                  organization: organization,
                  onNavigate: (widget) {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => widget),
                    );
                  },
                  onNoOrg: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please select an organization first'),
                      ),
                    );
                  },
                  onRestricted: (label) =>
                      _showRestrictedMessage(context, label),
                ),

                Divider(
                  height: 1,
                  indent: 20,
                  endIndent: 20,
                  color: AppColors.borderColor.withOpacity(0.12),
                ),

                // ── Pincode Module expandable ──
                // Placed alphabetically ahead of "Quote Engine" (Q) and
                // "Rate Configuration" (R) among the expandable sections.
                _PincodeModuleSection(
                  r: r,
                  organization: organization,
                  onNavigate: (widget) {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => widget),
                    );
                  },
                  onNoOrg: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please select an organization first'),
                      ),
                    );
                  },
                  onRestricted: (label) =>
                      _showRestrictedMessage(context, label),
                ),

                Divider(
                  height: 1,
                  indent: 20,
                  endIndent: 20,
                  color: AppColors.borderColor.withOpacity(0.12),
                ),

                // ── Quote Engine expandable ──
                _QuoteEngineSection(
                  r: r,
                  organization: organization,
                  userRole: userRole,
                  onNavigate: (widget) {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => widget),
                    );
                  },
                  onNoOrg: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please select an organization first'),
                      ),
                    );
                  },
                  onRestricted: (label) =>
                      _showRestrictedMessage(context, label),
                ),

                Divider(
                  height: 1,
                  indent: 20,
                  endIndent: 20,
                  color: AppColors.borderColor.withOpacity(0.12),
                ),

                // ── Rate Configuration expandable (now scrolls like Quote Engine) ──
                _RateConfigSection(
                  r: r,
                  organization: organization,
                  onNavigate: (widget) {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => widget),
                    );
                  },
                  onNoOrg: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please select an organization first'),
                      ),
                    );
                  },
                  onRestricted: (label) =>
                      _showRestrictedMessage(context, label),
                ),
              ],
            ),
          ),
          _buildFooter(context, r),
        ],
      ),
    );
  }

  // ── Header ──────────────────────────────────────────────────────────────────

  Widget _buildHeader(ResponsiveHelper r) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(gradient: AppColors.gradient),
      padding: EdgeInsets.fromLTRB(
        r.getSpacing(16),
        r.getSpacing(48),
        r.getSpacing(16),
        r.getSpacing(20),
      ),
      child: Row(
        children: [
          Container(
            width: r.getIconContainerSize(44),
            height: r.getIconContainerSize(44),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(0.3)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: Image.asset(
                'assets/icons/app_icon.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
          SizedBox(width: r.getSpacing(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  organizationName,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(16),
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  userRole.name.toUpperCase(),
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(11),
                    color: Colors.white.withOpacity(0.8),
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          const NotificationIconWidget(),
        ],
      ),
    );
  }

  // ── Menu Item ────────────────────────────────────────────────────────────────

  Widget _buildMenuItem(
    BuildContext context,
    ResponsiveHelper r, {
    required String label,
    required IconData icon,
  }) {
    // Hidden entirely if not permitted — see _isPermitted().
    if (!_isPermitted(label)) return const SizedBox.shrink();

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _handleTap(context, label),
        splashColor: AppColors.accentBlue.withOpacity(0.05),
        highlightColor: AppColors.accentBlue.withOpacity(0.03),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: r.getSpacing(20),
            vertical: r.getSpacing(13),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.textSecond, size: r.getIconSize(20)),
              SizedBox(width: r.getSpacing(16)),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(14),
                    fontWeight: FontWeight.w400,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: r.getIconSize(18),
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRestrictedMessage(BuildContext context, String label) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("You don't have access to $label"),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.textSecond,
      ),
    );
  }

  // ── Footer ───────────────────────────────────────────────────────────────────

  Widget _buildFooter(BuildContext context, ResponsiveHelper r) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: AppColors.borderColor.withOpacity(0.15)),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        r.getSpacing(12),
        r.getSpacing(8),
        r.getSpacing(12),
        r.getSpacing(16) + MediaQuery.of(context).padding.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (organization != null)
                Expanded(
                  child: TicketIconWidget(
                    organizationId: organization!.id,
                    organization: organization!,
                    userRole: userRole,
                  ),
                ),
              Expanded(
                child: _footerBtn(
                  label: 'Privacy Policy',
                  icon: Icons.privacy_tip_outlined,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => PrivacyPolicyPage()),
                    );
                  },
                  r: r,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Center(
            child: LogoutButtonWidget(
              showAsListTile: true,
              label: 'Logout',
              icon: Icons.logout_rounded,
              iconColor: AppColors.textSecond,
              textColor: AppColors.textSecond,
              title: '',
            ),
          ),
        ],
      ),
    );
  }

  Widget _footerBtn({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    required ResponsiveHelper r,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: r.getIconSize(15), color: AppColors.textSecond),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(12),
                color: AppColors.textSecond,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Navigation ───────────────────────────────────────────────────────────────
  // NOTE: permission check already happened in _buildMenuItem's onTap — by the
  // time this runs, `label` is guaranteed permitted. This method is unchanged
  // from before other than that guarantee.

  void _handleTap(BuildContext context, String label) {
    Navigator.pop(context);
    if (organization == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an organization first')),
      );
      return;
    }
    final orgId = organization!.id;

    switch (label) {
      case 'Accounting':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AccountingLandingPage(organizationId: orgId),
          ),
        );
        break;
      case 'Common Order':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CommonOrdersPage(
              organization: organization!,
              userRole: userRole,
            ),
          ),
        );
        break;
      case 'Cutlist Management':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CutlistManagementScreen(organizationId: orgId),
          ),
        );
        break;
      case 'Design Lab':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DesignLabListScreen(organizationId: orgId),
          ),
        );
        break;
      case 'HR Dept':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => HumanResourcesPage(organizationId: orgId),
          ),
        );
        break;
      case 'Instant Cost Calculator':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => InstantCostCalculatorPage(organizationId: orgId),
          ),
        );
        break;
      case 'Logistics':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => LogisticsShipmentsPage(
              organization: organization!,
              userRole: userRole,
            ),
          ),
        );
        break;
      case 'Organization':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OrganizationDetailsPage(
              organization: organization!,
              userRole: userRole,
            ),
          ),
        );
        break;
      case 'Procurement':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProcurementListPage(
              organization: organization!,
              userRole: userRole,
            ),
          ),
        );
        break;
      case 'Product Inventory':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MaterialInventoryPage(
              organizationId: orgId,
              userRole: userRole,
            ),
          ),
        );
        break;
      case 'Projects':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                ProjectsPage(organization: organization!, userRole: userRole),
          ),
        );
        break;
      case 'Reference Design':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ReferenceDesignsPage(organizationId: orgId),
          ),
        );
        break;
      case 'Staff Tasks':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                StaffTasksPage(organizationId: orgId, userRole: userRole.name),
          ),
        );
        break;
      case 'Sub Contract':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                SubContractPage(organizationId: orgId, userRole: userRole.name),
          ),
        );
        break;
      case 'Tools & Hardware':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ToolsHardwareDashboard(
              organization: organization!,
              userRole: userRole,
            ),
          ),
        );
        break;
      case 'Work Library':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                WorkLibraryPage(organisationId: orgId, userRole: userRole.name),
          ),
        );
        break;
      default:
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('$label: updating soon')));
    }
  }
}

// ─── EB Management Expandable Section ─────────────────────────────────────
// Matches the screenshot: EB Dashboard, Premises, EB Logs, Tariff Settings.
// Only "Premises" is wired up (the module you've built so far) — the other
// three are marked 'active: false' ("Soon" badge) until their screens exist.

class _EBManagementSection extends StatefulWidget {
  final ResponsiveHelper r;
  final Organization? organization;
  final void Function(Widget page) onNavigate;
  final VoidCallback onNoOrg;
  final void Function(String label) onRestricted;

  const _EBManagementSection({
    required this.r,
    required this.organization,
    required this.onNavigate,
    required this.onNoOrg,
    required this.onRestricted,
  });

  @override
  State<_EBManagementSection> createState() => _EBManagementSectionState();
}

class _EBManagementSectionState extends State<_EBManagementSection> {
  bool _expanded = false;

  // TODO — VERIFY: no confirmed ORG_MODULES key exists yet for the EB
  // (Electricity Billing) module, so 'ebmanagement' is a guess following the
  // same pattern used for Pincode Module. Replace with the real key once the
  // backend/ORG_MODULES value is known.
  static const _subItems = [
    {
      'label': 'EB Dashboard',
      'icon': Icons.dashboard_outlined,
      'active': true,
      'moduleKey': 'ebmanagement',
    },
    {
      'label': 'Premises',
      'icon': Icons.apartment_outlined,
      'active': true,
      'moduleKey': 'ebmanagement',
    },
    {
      'label': 'EB Logs',
      'icon': Icons.receipt_long_outlined,
      'active': true,
      'moduleKey': 'ebmanagement',
    },
    {
      'label': 'Tariff Settings',
      'icon': Icons.tune_outlined,
      'active': true,
      'moduleKey': 'ebmanagement',
    },
  ];

  bool _isPermitted(String moduleKey) =>
      SessionPermissions.instance.hasFullAccess ||
      SessionPermissions.instance.canList(moduleKey);

  void _onSubTap(String label, bool active, String moduleKey) {
    if (!active) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$label: coming soon'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.textSecond,
        ),
      );
      return;
    }

    if (!_isPermitted(moduleKey)) {
      widget.onRestricted(label);
      return;
    }

    if (widget.organization == null) {
      widget.onNoOrg();
      return;
    }

    final orgId = widget.organization!.id;

    switch (label) {
      case 'EB Dashboard':
        widget.onNavigate(ElectricityDashboardScreen(organizationId: orgId));
        break;
      case 'Premises':
        widget.onNavigate(PremisesListScreen(organizationId: orgId));
        break;
      case 'EB Logs':
        widget.onNavigate(EBLogsListScreen(organizationId: orgId));
        break;
      case 'Tariff Settings':
        widget.onNavigate(TariffListScreen(organizationId: orgId));
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.r;

    return Column(
      children: [
        // ── Header row ──────────────────────────────────────
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            splashColor: AppColors.accentBlue.withOpacity(0.05),
            highlightColor: AppColors.accentBlue.withOpacity(0.03),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: r.getSpacing(20),
                vertical: r.getSpacing(13),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.bolt_outlined,
                    color: _expanded
                        ? AppColors.accentBlue
                        : AppColors.textSecond,
                    size: r.getIconSize(20),
                  ),
                  SizedBox(width: r.getSpacing(16)),
                  Expanded(
                    child: Text(
                      'EB Management',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(14),
                        fontWeight: _expanded
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: _expanded
                            ? AppColors.accentBlue
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: r.getIconSize(20),
                      color: _expanded
                          ? AppColors.accentBlue
                          : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // ── Animated sub-items ──────────────────────────────
        AnimatedCrossFade(
          duration: const Duration(milliseconds: 200),
          crossFadeState: _expanded
              ? CrossFadeState.showFirst
              : CrossFadeState.showSecond,
          firstChild: Container(
            margin: const EdgeInsets.only(bottom: 4),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              border: Border(
                left: BorderSide(
                  color: AppColors.accentBlue.withOpacity(0.25),
                  width: 2,
                ),
              ),
            ),
            child: Column(
              children: _subItems
                  .where((item) {
                    final active = item['active'] as bool;
                    final moduleKey = item['moduleKey'] as String;
                    return !active || _isPermitted(moduleKey);
                  })
                  .map((item) {
                    final label = item['label'] as String;
                    final icon = item['icon'] as IconData;
                    final active = item['active'] as bool;
                    final moduleKey = item['moduleKey'] as String;

                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => _onSubTap(label, active, moduleKey),
                        splashColor: AppColors.accentBlue.withOpacity(0.05),
                        child: Padding(
                          padding: EdgeInsets.only(
                            left: r.getSpacing(36),
                            right: r.getSpacing(20),
                            top: r.getSpacing(12),
                            bottom: r.getSpacing(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                icon,
                                size: r.getIconSize(17),
                                color: active
                                    ? AppColors.accentBlue
                                    : AppColors.textMuted,
                              ),
                              SizedBox(width: r.getSpacing(12)),
                              Expanded(
                                child: Text(
                                  label,
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: r.getFontSize(13),
                                    fontWeight: active
                                        ? FontWeight.w500
                                        : FontWeight.w400,
                                    color: active
                                        ? AppColors.textPrimary
                                        : AppColors.textMuted,
                                  ),
                                ),
                              ),
                              if (active)
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: r.getIconSize(16),
                                  color: AppColors.accentBlue,
                                )
                              else
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.bgItem,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Text(
                                    'Soon',
                                    style: TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  })
                  .toList(),
            ),
          ),
          secondChild: const SizedBox.shrink(),
        ),
      ],
    );
  }
}

// ─── Pincode Module Expandable Section ────────────────────────────────────

class _PincodeModuleSection extends StatefulWidget {
  final ResponsiveHelper r;
  final Organization? organization;
  final void Function(Widget page) onNavigate;
  final VoidCallback onNoOrg;
  final void Function(String label) onRestricted;

  const _PincodeModuleSection({
    required this.r,
    required this.organization,
    required this.onNavigate,
    required this.onNoOrg,
    required this.onRestricted,
  });

  @override
  State<_PincodeModuleSection> createState() => _PincodeModuleSectionState();
}

class _PincodeModuleSectionState extends State<_PincodeModuleSection> {
  bool _expanded = false;

  // TODO — VERIFY: no confirmed ORG_MODULES key exists yet for the pincode
  // module (it's brand new), so this guesses 'pincode' as the module key,
  // matching the pattern used elsewhere in this file for unconfirmed keys.
  // Replace with the real key once the backend/ORG_MODULES value is known.
  static const _subItems = [
    {
      'label': 'Pincode Master',
      'icon': Icons.location_on_outlined,
      'active': true,
      'moduleKey': 'pincode',
    },
    {
      'label': 'Partner Project Allocation',
      'icon': Icons.link_rounded,
      'active': true,
      'moduleKey': 'pincode',
    },
    {
      'label': 'Execution Partner',
      'icon': Icons.groups_outlined,
      'active': true,
      'moduleKey': 'pincode',
    },
  ];

  bool _isPermitted(String moduleKey) =>
      SessionPermissions.instance.hasFullAccess ||
      SessionPermissions.instance.canList(moduleKey);

  void _onSubTap(String label, bool active, String moduleKey) {
    if (!active) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$label: coming soon'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.textSecond,
        ),
      );
      return;
    }

    if (!_isPermitted(moduleKey)) {
      widget.onRestricted(label);
      return;
    }

    if (widget.organization == null) {
      widget.onNoOrg();
      return;
    }

    final orgId = widget.organization!.id;

    switch (label) {
      case 'Pincode Master':
        widget.onNavigate(PincodeMasterScreen(organizationId: orgId));
        break;
      case 'Partner Project Allocation':
        widget.onNavigate(
          PartnerProjectAllocationScreen(organizationId: orgId),
        );
        break;
      case 'Execution Partner':
        widget.onNavigate(ExecutionPartnersScreen(organizationId: orgId));
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.r;

    return Column(
      children: [
        // ── Header row ──────────────────────────────────────
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            splashColor: AppColors.accentBlue.withOpacity(0.05),
            highlightColor: AppColors.accentBlue.withOpacity(0.03),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: r.getSpacing(20),
                vertical: r.getSpacing(13),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.pin_drop_outlined,
                    color: _expanded
                        ? AppColors.accentBlue
                        : AppColors.textSecond,
                    size: r.getIconSize(20),
                  ),
                  SizedBox(width: r.getSpacing(16)),
                  Expanded(
                    child: Text(
                      'Pincode Module',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(14),
                        fontWeight: _expanded
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: _expanded
                            ? AppColors.accentBlue
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: r.getIconSize(20),
                      color: _expanded
                          ? AppColors.accentBlue
                          : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // ── Animated sub-items ──────────────────────────────
        AnimatedCrossFade(
          duration: const Duration(milliseconds: 200),
          crossFadeState: _expanded
              ? CrossFadeState.showFirst
              : CrossFadeState.showSecond,
          firstChild: Container(
            margin: const EdgeInsets.only(bottom: 4),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              border: Border(
                left: BorderSide(
                  color: AppColors.accentBlue.withOpacity(0.25),
                  width: 2,
                ),
              ),
            ),
            child: Column(
              children: _subItems
                  .where((item) {
                    final active = item['active'] as bool;
                    final moduleKey = item['moduleKey'] as String;
                    return !active || _isPermitted(moduleKey);
                  })
                  .map((item) {
                    final label = item['label'] as String;
                    final icon = item['icon'] as IconData;
                    final active = item['active'] as bool;
                    final moduleKey = item['moduleKey'] as String;

                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => _onSubTap(label, active, moduleKey),
                        splashColor: AppColors.accentBlue.withOpacity(0.05),
                        child: Padding(
                          padding: EdgeInsets.only(
                            left: r.getSpacing(36),
                            right: r.getSpacing(20),
                            top: r.getSpacing(12),
                            bottom: r.getSpacing(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                icon,
                                size: r.getIconSize(17),
                                color: active
                                    ? AppColors.accentBlue
                                    : AppColors.textMuted,
                              ),
                              SizedBox(width: r.getSpacing(12)),
                              Expanded(
                                child: Text(
                                  label,
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: r.getFontSize(13),
                                    fontWeight: active
                                        ? FontWeight.w500
                                        : FontWeight.w400,
                                    color: active
                                        ? AppColors.textPrimary
                                        : AppColors.textMuted,
                                  ),
                                ),
                              ),
                              if (active)
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: r.getIconSize(16),
                                  color: AppColors.accentBlue,
                                )
                              else
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.bgItem,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Text(
                                    'Soon',
                                    style: TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  })
                  .toList(),
            ),
          ),
          secondChild: const SizedBox.shrink(),
        ),
      ],
    );
  }
}

// ─── Quote Engine Expandable Section ──────────────────────────────────────────

class _QuoteEngineSection extends StatefulWidget {
  final UserRole userRole;
  final ResponsiveHelper r;
  final Organization? organization;
  final void Function(Widget page) onNavigate;
  final VoidCallback onNoOrg;
  final void Function(String label) onRestricted;

  const _QuoteEngineSection({
    required this.r,
    required this.organization,
    required this.onNavigate,
    required this.onNoOrg,
    required this.userRole,
    required this.onRestricted,
  });

  @override
  State<_QuoteEngineSection> createState() => _QuoteEngineSectionState();
}

class _QuoteEngineSectionState extends State<_QuoteEngineSection>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;

  // ── Sub-items: 'active' = navigation wired up. 'moduleKey' = permission
  // gate (matches ORG_MODULES exactly — confirmed 2026-07-03). ──────────────
  static const _subItems = [
    {
      'label': 'Pre Sales Quote',
      'icon': Icons.request_quote_outlined,
      'active': true,
      'moduleKey': 'presales',
    },
    {
      'label': 'Internal Quote',
      'icon': Icons.description_outlined,
      'active': true,
      'moduleKey': 'internalquote',
    },
    {
      'label': 'Quote Variant',
      'icon': Icons.difference_outlined,
      'active': true,
      'moduleKey': 'quotevariant',
    },
    {
      'label': 'Quotes for Clients',
      'icon': Icons.person_outline_rounded,
      'active': true,
      'moduleKey': 'clientquote',
    },
  ];

  bool _isPermitted(String moduleKey) =>
      SessionPermissions.instance.hasFullAccess ||
      SessionPermissions.instance.canList(moduleKey);

  void _onSubTap(String label, bool active, String moduleKey) {
    if (!active) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$label: coming soon'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.textSecond,
        ),
      );
      return;
    }

    if (!_isPermitted(moduleKey)) {
      widget.onRestricted(label);
      return;
    }

    // Guard: org must be selected
    if (widget.organization == null) {
      widget.onNoOrg();
      return;
    }

    final orgId = widget.organization!.id;

    switch (label) {
      case 'Pre Sales Quote':
        widget.onNavigate(PreSalesQuotesScreen(organizationId: orgId));
        break;
      case 'Quotes for Clients':
        widget.onNavigate(ClientQuotesPage(organizationId: orgId));
        break;
      case 'Internal Quote':
        widget.onNavigate(
          InternalQuoteListScreen(organizationId: widget.organization!.id),
        );
        break;
      case 'Quote Variant':
        widget.onNavigate(
          QuoteVariantListScreen(organizationId: widget.organization!.id),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.r;

    return Column(
      children: [
        // ── Header row ──────────────────────────────────────
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            splashColor: AppColors.accentBlue.withOpacity(0.05),
            highlightColor: AppColors.accentBlue.withOpacity(0.03),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: r.getSpacing(20),
                vertical: r.getSpacing(13),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.auto_awesome_outlined,
                    color: _expanded
                        ? AppColors.accentBlue
                        : AppColors.textSecond,
                    size: r.getIconSize(20),
                  ),
                  SizedBox(width: r.getSpacing(16)),
                  Expanded(
                    child: Text(
                      'Quote Engine',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(14),
                        fontWeight: _expanded
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: _expanded
                            ? AppColors.accentBlue
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: r.getIconSize(20),
                      color: _expanded
                          ? AppColors.accentBlue
                          : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // ── Animated sub-items ──────────────────────────────
        AnimatedCrossFade(
          duration: const Duration(milliseconds: 200),
          crossFadeState: _expanded
              ? CrossFadeState.showFirst
              : CrossFadeState.showSecond,
          firstChild: Container(
            margin: const EdgeInsets.only(bottom: 4),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              border: Border(
                left: BorderSide(
                  color: AppColors.accentBlue.withOpacity(0.25),
                  width: 2,
                ),
              ),
            ),
            child: Column(
              children: _subItems
                  .where((item) {
                    // Hide entirely if the module is permission-restricted.
                    // "Coming soon" items still show (not a permission issue).
                    final active = item['active'] as bool;
                    final moduleKey = item['moduleKey'] as String;
                    return !active || _isPermitted(moduleKey);
                  })
                  .map((item) {
                    final label = item['label'] as String;
                    final icon = item['icon'] as IconData;
                    final active = item['active'] as bool;
                    final moduleKey = item['moduleKey'] as String;

                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => _onSubTap(label, active, moduleKey),
                        splashColor: AppColors.accentBlue.withOpacity(0.05),
                        child: Padding(
                          padding: EdgeInsets.only(
                            left: r.getSpacing(36),
                            right: r.getSpacing(20),
                            top: r.getSpacing(12),
                            bottom: r.getSpacing(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                icon,
                                size: r.getIconSize(17),
                                color: active
                                    ? AppColors.accentBlue
                                    : AppColors.textMuted,
                              ),
                              SizedBox(width: r.getSpacing(12)),
                              Expanded(
                                child: Text(
                                  label,
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: r.getFontSize(13),
                                    fontWeight: active
                                        ? FontWeight.w500
                                        : FontWeight.w400,
                                    color: active
                                        ? AppColors.textPrimary
                                        : AppColors.textMuted,
                                  ),
                                ),
                              ),
                              if (active)
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: r.getIconSize(16),
                                  color: AppColors.accentBlue,
                                )
                              else
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.bgItem,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'Soon',
                                    style: TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  })
                  .toList(),
            ),
          ),
          secondChild: const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _RateConfigSection extends StatefulWidget {
  final ResponsiveHelper r;
  final Organization? organization;
  final void Function(Widget page) onNavigate;
  final VoidCallback onNoOrg;
  final void Function(String label) onRestricted;

  const _RateConfigSection({
    required this.r,
    required this.organization,
    required this.onNavigate,
    required this.onNoOrg,
    required this.onRestricted,
  });

  @override
  State<_RateConfigSection> createState() => _RateConfigSectionState();
}

class _RateConfigSectionState extends State<_RateConfigSection> {
  bool _expanded = false;

  // moduleKey mapping matches ORG_MODULES exactly (confirmed 2026-07-03).
  static const _subItems = [
    {
      'label': 'Rate Config (Pre Sales)',
      'icon': Icons.rate_review_outlined,
      'active': true,
      'moduleKey': 'presalesmaterialrateconfig',
    },
    {
      'label': 'Rate Config (Material)',
      'icon': Icons.category_outlined,
      'active': true,
      'moduleKey': 'materialrateconfig',
    },
    {
      'label': 'Rate Config (Staff)',
      'icon': Icons.people_outline,
      'active': true,
      'moduleKey': 'labourratequote',
    },
    {
      'label': 'Rate Config (Material & Staff)',
      'icon': Icons.tune_outlined,
      'active': true,
      'moduleKey': 'materialwithlabourratequote',
    },
  ];

  bool _isPermitted(String moduleKey) =>
      SessionPermissions.instance.hasFullAccess ||
      SessionPermissions.instance.canList(moduleKey);

  Future<void> _onSubTap(String label, bool active, String moduleKey) async {
    if (!active) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$label: coming soon'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.textSecond,
        ),
      );
      return;
    }

    if (!_isPermitted(moduleKey)) {
      widget.onRestricted(label);
      return;
    }

    if (widget.organization == null) {
      widget.onNoOrg();
      return;
    }

    final orgId = widget.organization!.id;

    switch (label) {
      case 'Rate Config (Pre Sales)':
        widget.onNavigate(RateConfigPreSalesPage(organizationId: orgId));
        break;
      case 'Rate Config (Material)':
        widget.onNavigate(RateConfigMaterialsPage(organizationId: orgId));
        break;
      case 'Rate Config (Staff)':
        widget.onNavigate(LabourRateConfigPage(organizationId: orgId));
        break;
      case 'Rate Config (Material & Staff)':
        await _openMaterialWithLabourDirect(orgId);
        break;
    }
  }

  Future<void> _openMaterialWithLabourDirect(String orgId) async {
    final service = MaterialWithLabourRateConfigService();
    try {
      final categories = await service.getCategories(orgId);
      final list = categories.whereType<Map<String, dynamic>>().toList();

      if (list.isEmpty) {
        widget.onNavigate(
          MaterialWithLabourRateConfigPage(organizationId: orgId),
        );
        return;
      }

      widget.onNavigate(
        MaterialWithLabourRateConfigItemsPage(
          organizationId: orgId,
          category: list.first,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to load category: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.r;

    return Column(
      children: [
        // Header row
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            splashColor: AppColors.accentBlue.withOpacity(0.05),
            highlightColor: AppColors.accentBlue.withOpacity(0.03),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: r.getSpacing(20),
                vertical: r.getSpacing(13),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.settings_outlined,
                    color: _expanded
                        ? AppColors.accentBlue
                        : AppColors.textSecond,
                    size: r.getIconSize(20),
                  ),
                  SizedBox(width: r.getSpacing(16)),
                  Expanded(
                    child: Text(
                      'Rate Configuration',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(14),
                        fontWeight: _expanded
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: _expanded
                            ? AppColors.accentBlue
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: r.getIconSize(20),
                      color: _expanded
                          ? AppColors.accentBlue
                          : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Animated sub-items
        AnimatedCrossFade(
          duration: const Duration(milliseconds: 200),
          crossFadeState: _expanded
              ? CrossFadeState.showFirst
              : CrossFadeState.showSecond,
          firstChild: Container(
            margin: const EdgeInsets.only(bottom: 4),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              border: Border(
                left: BorderSide(
                  color: AppColors.accentBlue.withOpacity(0.25),
                  width: 2,
                ),
              ),
            ),
            child: Column(
              children: _subItems
                  .where((item) {
                    // Hide entirely if the module is permission-restricted.
                    // "Coming soon" items still show (not a permission issue).
                    final active = item['active'] as bool;
                    final moduleKey = item['moduleKey'] as String;
                    return !active || _isPermitted(moduleKey);
                  })
                  .map((item) {
                    final label = item['label'] as String;
                    final icon = item['icon'] as IconData;
                    final active = item['active'] as bool;
                    final moduleKey = item['moduleKey'] as String;

                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => _onSubTap(label, active, moduleKey),
                        splashColor: AppColors.accentBlue.withOpacity(0.05),
                        child: Padding(
                          padding: EdgeInsets.only(
                            left: r.getSpacing(36),
                            right: r.getSpacing(20),
                            top: r.getSpacing(12),
                            bottom: r.getSpacing(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                icon,
                                size: r.getIconSize(17),
                                color: active
                                    ? AppColors.accentBlue
                                    : AppColors.textMuted,
                              ),
                              SizedBox(width: r.getSpacing(12)),
                              Expanded(
                                child: Text(
                                  label,
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: r.getFontSize(13),
                                    fontWeight: active
                                        ? FontWeight.w500
                                        : FontWeight.w400,
                                    color: active
                                        ? AppColors.textPrimary
                                        : AppColors.textMuted,
                                  ),
                                ),
                              ),
                              if (active)
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: r.getIconSize(16),
                                  color: AppColors.accentBlue,
                                )
                              else
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.bgItem,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Text(
                                    'Soon',
                                    style: TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  })
                  .toList(),
            ),
          ),
          secondChild: const SizedBox.shrink(),
        ),
      ],
    );
  }
}
