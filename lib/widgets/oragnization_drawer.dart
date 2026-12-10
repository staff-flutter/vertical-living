// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:vertical_living/bloc/organization/organization_bloc.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utiils/toast_helper.dart';
// import 'package:vertical_living/views/dashboard/organization_details_page.dart';
// import 'package:vertical_living/views/invite_cto_page.dart';
// import 'package:vertical_living/views/invite_staff_page.dart';
// import 'package:vertical_living/views/permissions/users.dart';
// import 'package:vertical_living/views/project/projects_page.dart';
// import '../views/profile/privacy_policy_page.dart';
// import 'logout_widget.dart';
// import 'notification_icon_widget.dart';

// class OrganizationrolesDrawer extends StatelessWidget {
//   final UserRole currentRole;
//   final Function(UserRole) onRoleSelected;
//   final Organization organization;

//   const OrganizationrolesDrawer({
//     Key? key,
//     required this.currentRole,
//     required this.onRoleSelected,
//     required this.organization,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);

//     return Drawer(
//       backgroundColor: AppColors.bgSurface,
//       child: SafeArea(
//         child: Column(
//           children: [
//             // ── HEADER ──────────────────────────────────────────────────
//             _buildHeader(context, responsive),

//             // ── NAV ITEMS ───────────────────────────────────────────────
//             Expanded(
//               child: ListView(
//                 padding: EdgeInsets.symmetric(
//                   vertical: responsive.getSpacing(8),
//                 ),
//                 children: [
//                   _navItem(
//                     context,
//                     responsive,
//                     'Invite CTO',
//                     Icons.person_add_outlined,
//                     () => _navigateToCTO(context),
//                   ),
//                   _navItem(
//                     context,
//                     responsive,
//                     'Invite Staffs',
//                     Icons.people_outline,
//                     () => _navigateToStaff(context),
//                   ),
//                   _navItem(
//                     context,
//                     responsive,
//                     'Org Details',
//                     Icons.apartment_outlined,
//                     () => _navigateToOrganization(context),
//                   ),
//                   _navItem(
//                     context,
//                     responsive,
//                     'Projects',
//                     Icons.folder_special_outlined,
//                     () => _navigateToProjects(context),
//                   ),
//                   _navItem(
//                     context,
//                     responsive,
//                     'Roles And Permission',
//                     Icons.shield_outlined,
//                     () => _navigatetoRolesAndPermission(context),
//                   ),
//                   _navItem(
//                     context,
//                     responsive,
//                     'Upgrade Plan',
//                     Icons.trending_up_outlined,
//                     () {
//                       Navigator.pop(context);
//                       ToastHelper.showSuccess(
//                         'Upgrade will be updated soon...',
//                       );
//                     },
//                   ),
//                   _navItem(
//                     context,
//                     responsive,
//                     'User Profile',
//                     Icons.person_outline,
//                     () {
//                       Navigator.pop(context);
//                       ToastHelper.showSuccess('User Profile coming soon');
//                     },
//                   ),
//                 ],
//               ),
//             ),

//             // ── BOTTOM SECTION ───────────────────────────────────────────
//             Divider(height: 1, color: AppColors.accentBlue.withOpacity(0.12)),

//             // Privacy Policy
//             _navItem(
//               context,
//               responsive,
//               'Privacy Policy',
//               Icons.privacy_tip_outlined,
//               () {
//                 Navigator.pop(context);
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (_) => PrivacyPolicyPage()),
//                 );
//               },
//             ),

//             Divider(height: 1, color: AppColors.accentBlue.withOpacity(0.12)),

//             // Logout — centered
//             Padding(
//               padding: EdgeInsets.symmetric(
//                 horizontal: responsive.getSpacing(20),
//                 vertical: responsive.getSpacing(12),
//               ),
//               child: Center(
//                 child: LogoutButtonWidget(
//                   showAsListTile: false,
//                   label: 'Logout',
//                   icon: Icons.logout_rounded,
//                   iconColor: AppColors.accentBlue,
//                   textColor: AppColors.accentBlue,
//                   title: '',
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ── HEADER ────────────────────────────────────────────────────────────────
//   Widget _buildHeader(BuildContext context, ResponsiveHelper responsive) {
//     return Container(
//       decoration: const BoxDecoration(gradient: AppColors.gradient),
//       padding: EdgeInsets.fromLTRB(
//         responsive.getSpacing(16),
//         responsive.getSpacing(20),
//         responsive.getSpacing(16),
//         responsive.getSpacing(20),
//       ),
//       child: Row(
//         children: [
//           Container(
//             width: responsive.getIconContainerSize(48),
//             height: responsive.getIconContainerSize(48),
//             decoration: BoxDecoration(
//               color: Colors.white.withOpacity(0.25),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Icon(
//               Icons.apartment_rounded,
//               color: Colors.white,
//               size: responsive.getIconSize(26),
//             ),
//           ),
//           SizedBox(width: responsive.getSpacing(12)),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'Vertical Living',
//                   style: TextStyle(
//                     fontSize: responsive.getFontSize(17),
//                     fontWeight: FontWeight.w700,
//                     color: Colors.white,
//                     fontFamily: 'Poppins',
//                   ),
//                 ),
//                 SizedBox(height: responsive.getSpacing(2)),
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 8,
//                     vertical: 2,
//                   ),
//                   decoration: BoxDecoration(
//                     color: Colors.white.withOpacity(0.2),
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: Text(
//                     currentRole.displayName,
//                     style: TextStyle(
//                       fontSize: responsive.getFontSize(11),
//                       fontWeight: FontWeight.w600,
//                       color: Colors.white,
//                       fontFamily: 'Poppins',
//                     ),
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

//   // ── NAV ITEM ──────────────────────────────────────────────────────────────
//   Widget _navItem(
//     BuildContext context,
//     ResponsiveHelper responsive,
//     String title,
//     IconData icon,
//     VoidCallback onTap,
//   ) {
//     return Material(
//       color: Colors.transparent,
//       child: InkWell(
//         onTap: onTap,
//         splashColor: AppColors.accentBlue.withOpacity(0.08),
//         highlightColor: AppColors.accentBlue.withOpacity(0.05),
//         child: Padding(
//           padding: EdgeInsets.symmetric(
//             horizontal: responsive.getSpacing(20),
//             vertical: responsive.getSpacing(13),
//           ),
//           child: Row(
//             children: [
//               Container(
//                 width: 34,
//                 height: 34,
//                 decoration: BoxDecoration(
//                   color: AppColors.bgItem,
//                   borderRadius: BorderRadius.circular(9),
//                 ),
//                 child: Icon(
//                   icon,
//                   size: responsive.getIconSize(18),
//                   color: AppColors.textSecond,
//                 ),
//               ),
//               SizedBox(width: responsive.getSpacing(14)),
//               Expanded(
//                 child: Text(
//                   title,
//                   style: TextStyle(
//                     fontSize: responsive.getFontSize(14),
//                     fontWeight: FontWeight.w500,
//                     color: AppColors.textPrimary,
//                     fontFamily: 'Poppins',
//                   ),
//                 ),
//               ),
//               Icon(
//                 Icons.chevron_right,
//                 size: responsive.getIconSize(18),
//                 color: AppColors.textMuted,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   // ── NAVIGATION HELPERS ────────────────────────────────────────────────────
//   void _navigateToOrganization(BuildContext context) {
//     final bloc = context.read<OrganizationBloc>();
//     Navigator.pop(context);
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (newContext) => BlocProvider.value(
//           value: bloc,
//           child: OrganizationDetailsPage(
//             organization: organization,
//             userRole: currentRole,
//           ),
//         ),
//       ),
//     );
//   }

//   void _navigatetoRolesAndPermission(BuildContext context) {
//     Navigator.pop(context); // Close drawer
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => RolesAndPermissionsPage(organization: organization),
//       ),
//     );
//   }

//   void _navigateToProjects(BuildContext context) {
//     final bloc = context.read<OrganizationBloc>();
//     Navigator.pop(context);
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (newContext) => BlocProvider.value(
//           value: bloc,
//           child: ProjectsPage(
//             organization: organization,
//             userRole: currentRole,
//           ),
//         ),
//       ),
//     );
//   }

//   void _navigateToStaff(BuildContext context) {
//     final bloc = context.read<OrganizationBloc>();
//     Navigator.pop(context);
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (newContext) => BlocProvider.value(
//           value: bloc,
//           child: InviteStaffPage(
//             organization: organization,
//             userRole: currentRole,
//           ),
//         ),
//       ),
//     );
//   }

//   void _navigateToCTO(BuildContext context) {
//     final bloc = context.read<OrganizationBloc>();
//     Navigator.pop(context);
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (newContext) => BlocProvider.value(
//           value: bloc,
//           child: InviteCTOPage(
//             organization: organization,
//             userRole: currentRole,
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vertical_living/bloc/organization/organization_bloc.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/SessionpermissionService.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/views/dashboard/organization_details_page.dart';
import 'package:vertical_living/views/invite_cto_page.dart';
import 'package:vertical_living/views/invite_staff_page.dart';
import 'package:vertical_living/views/permissions/users.dart';
import 'package:vertical_living/views/project/projects_page.dart';
import '../views/profile/privacy_policy_page.dart';
import '../views/profile/user_profile_page.dart';
import 'logout_widget.dart';
import 'notification_icon_widget.dart';
import 'package:vertical_living/widgets/UpgradeplanPage.dart';

class OrganizationrolesDrawer extends StatelessWidget {
  final UserRole currentRole;
  final Function(UserRole) onRoleSelected;
  final Organization organization;

  const OrganizationrolesDrawer({
    Key? key,
    required this.currentRole,
    required this.onRoleSelected,
    required this.organization,
  }) : super(key: key);

  // ── Drawer label -> permission module key ──────────────────────────────
  // TODO — VERIFY THESE, same caveat as ProjectsDrawer's mapping: inferred
  // by name similarity against the module catalog, not confirmed against
  // your backend. `null` = not gated by a module (either core navigation,
  // or gated by `ownerOnly` instead — see below).
  static const Map<String, String?> _moduleKeyForLabel = {
    'Invite CTO': 'invitecto',
    'Invite Staffs': 'invitestaff',
    'Org Details': null,
    'Projects': 'project_configuration',
    'Upgrade Plan': null,
    'User Profile': null,
  };

  // Labels that should ONLY ever be visible to the organization owner,
  // regardless of any module permission (there's no "roles" module key —
  // managing other people's permissions is inherently an owner action).
  static const Set<String> _ownerOnlyLabels = {'Roles And Permission'};

  bool _isPermitted(String label) {
    if (_ownerOnlyLabels.contains(label)) {
      return SessionPermissions.instance.hasFullAccess;
    }
    final moduleKey = _moduleKeyForLabel[label];
    if (moduleKey == null) return true; // not gated
    return SessionPermissions.instance.canList(moduleKey);
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Drawer(
      backgroundColor: AppColors.bgSurface,
      child: SafeArea(
        child: Column(
          children: [
            // ── HEADER ──────────────────────────────────────────────────
            _buildHeader(context, responsive),

            // ── NAV ITEMS ───────────────────────────────────────────────
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(
                  vertical: responsive.getSpacing(8),
                ),
                children: [
                  _navItem(
                    context,
                    responsive,
                    'Invite CTO',
                    Icons.person_add_outlined,
                    () => _navigateToCTO(context),
                  ),
                  _navItem(
                    context,
                    responsive,
                    'Invite Staffs',
                    Icons.people_outline,
                    () => _navigateToStaff(context),
                  ),
                  _navItem(
                    context,
                    responsive,
                    'Org Details',
                    Icons.apartment_outlined,
                    () => _navigateToOrganization(context),
                  ),
                  _navItem(
                    context,
                    responsive,
                    'Projects',
                    Icons.folder_special_outlined,
                    () => _navigateToProjects(context),
                  ),
                  _navItem(
                    context,
                    responsive,
                    'Roles And Permission',
                    Icons.shield_outlined,
                    () => _navigatetoRolesAndPermission(context),
                  ),
                  _navItem(
                    context,
                    responsive,
                    'Upgrade Plan',
                    Icons.trending_up_outlined,
                    () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SubscriptionPlanPage(
                            userRole: currentRole,
                            organization: organization,
                          ),
                        ),
                      );
                    },
                  ),
                  _navItem(
                    context,
                    responsive,
                    'User Profile',
                    Icons.person_outline,
                    () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => UserProfilePage(
                            userRole: currentRole,
                            organization: organization,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // ── BOTTOM SECTION ───────────────────────────────────────────
            Divider(height: 1, color: AppColors.accentBlue.withOpacity(0.12)),

            // Privacy Policy
            _navItem(
              context,
              responsive,
              'Privacy Policy',
              Icons.privacy_tip_outlined,
              () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => PrivacyPolicyPage()),
                );
              },
            ),

            Divider(height: 1, color: AppColors.accentBlue.withOpacity(0.12)),

            // Logout — centered
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: responsive.getSpacing(20),
                vertical: responsive.getSpacing(12),
              ),
              child: Center(
                child: LogoutButtonWidget(
                  showAsListTile: false,
                  label: 'Logout',
                  icon: Icons.logout_rounded,
                  iconColor: AppColors.accentBlue,
                  textColor: AppColors.accentBlue,
                  title: '',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── HEADER ────────────────────────────────────────────────────────────────
  Widget _buildHeader(BuildContext context, ResponsiveHelper responsive) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.gradient),
      padding: EdgeInsets.fromLTRB(
        responsive.getSpacing(16),
        responsive.getSpacing(20),
        responsive.getSpacing(16),
        responsive.getSpacing(20),
      ),
      child: Row(
        children: [
          Container(
            width: responsive.getIconContainerSize(48),
            height: responsive.getIconContainerSize(48),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.25),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.apartment_rounded,
              color: Colors.white,
              size: responsive.getIconSize(26),
            ),
          ),
          SizedBox(width: responsive.getSpacing(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Vertical Living',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(17),
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    fontFamily: 'Poppins',
                  ),
                ),
                SizedBox(height: responsive.getSpacing(2)),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    currentRole.displayName,
                    style: TextStyle(
                      fontSize: responsive.getFontSize(11),
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      fontFamily: 'Poppins',
                    ),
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

  // ── NAV ITEM ──────────────────────────────────────────────────────────────
  Widget _navItem(
    BuildContext context,
    ResponsiveHelper responsive,
    String title,
    IconData icon,
    VoidCallback onTap,
  ) {
    final permitted = _isPermitted(title);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: permitted ? onTap : () => _showRestrictedMessage(context, title),
        splashColor: AppColors.accentBlue.withOpacity(0.08),
        highlightColor: AppColors.accentBlue.withOpacity(0.05),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: responsive.getSpacing(20),
            vertical: responsive.getSpacing(13),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.bgItem,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  icon,
                  size: responsive.getIconSize(18),
                  color: permitted
                      ? AppColors.textSecond
                      : AppColors.textMuted.withOpacity(0.5),
                ),
              ),
              SizedBox(width: responsive.getSpacing(14)),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: responsive.getFontSize(14),
                    fontWeight: FontWeight.w500,
                    color: permitted
                        ? AppColors.textPrimary
                        : AppColors.textMuted.withOpacity(0.6),
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
              if (permitted)
                Icon(
                  Icons.chevron_right,
                  size: responsive.getIconSize(18),
                  color: AppColors.textMuted,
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
                    'Restricted',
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

  // ── NAVIGATION HELPERS ────────────────────────────────────────────────────
  void _navigateToOrganization(BuildContext context) {
    final bloc = context.read<OrganizationBloc>();
    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (newContext) => BlocProvider.value(
          value: bloc,
          child: OrganizationDetailsPage(
            organization: organization,
            userRole: currentRole,
          ),
        ),
      ),
    );
  }

  void _navigatetoRolesAndPermission(BuildContext context) {
    Navigator.pop(context); // Close drawer
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RolesAndPermissionsPage(organization: organization),
      ),
    );
  }

  void _navigateToProjects(BuildContext context) {
    final bloc = context.read<OrganizationBloc>();
    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (newContext) => BlocProvider.value(
          value: bloc,
          child: ProjectsPage(
            organization: organization,
            userRole: currentRole,
          ),
        ),
      ),
    );
  }

  void _navigateToStaff(BuildContext context) {
    final bloc = context.read<OrganizationBloc>();
    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (newContext) => BlocProvider.value(
          value: bloc,
          child: InviteStaffPage(
            organization: organization,
            userRole: currentRole,
          ),
        ),
      ),
    );
  }

  void _navigateToCTO(BuildContext context) {
    final bloc = context.read<OrganizationBloc>();
    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (newContext) => BlocProvider.value(
          value: bloc,
          child: InviteCTOPage(
            organization: organization,
            userRole: currentRole,
          ),
        ),
      ),
    );
  }
}
