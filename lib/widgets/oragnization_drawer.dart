import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vertical_living/bloc/organization/organization_bloc.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/utiils/toast_helper.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/views/dashboard/organization_details_page.dart';
import 'package:vertical_living/views/invite_cto_page.dart';
import 'package:vertical_living/views/invite_staff_page.dart';
import 'package:vertical_living/views/project/projects_page.dart';
import 'package:vertical_living/widgets/UpgradeplanPage.dart';
import 'package:vertical_living/widgets/upgrade_plan.dart';
import '../views/profile/account_data_deletion_page.dart';
import '../views/profile/privacy_policy_page.dart';
import 'logout_widget.dart';
import 'notification_icon_widget.dart';
import 'ticket_icon_widget.dart';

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

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            // ===================== HEADER =====================
            _buildHeader(responsive),
            const Divider(height: 1),

            // ===================== NAVIGATION ITEMS =====================
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _buildNavItem(
                    context,
                    responsive,
                    'Invite CTOs',
                    Icons.person,
                        () => _navigateToCTO(context),
                  ),
                  _buildNavItem(
                    context,
                    responsive,
                    'Invite Staff',
                    Icons.people,
                        () => _navigateToStaff(context),
                  ),
                  _buildNavItem(
                    context,
                    responsive,
                    'Organization Details',
                    Icons.apartment,
                        () => _navigateToOrganization(context),
                  ),
                  _buildNavItem(
                    context,
                    responsive,
                    'Projects',
                    Icons.folder_special,
                        () => _navigateToProjects(context),
                  ),
                  _buildNavItem(
                    context,
                    responsive,
                    'Upgrade Plan',
                    Icons.trending_up,
                        () {
                      Navigator.pop(context);
                      ToastHelper.showSuccess('Upgrade will be UPDATED soon...');
                      // Navigator.push(context, MaterialPageRoute(builder: (_)=>SubscriptionPlanPage(userRole: currentRole, organization: organization)));
                    },
                  ),
                  _buildNavItem(
                    context,
                    responsive,
                    'User Profile',
                    Icons.person_outline,
                        () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('User Profile coming soon')),
                      );
                    },
                  ),
                  _buildNavItem(
                    context,
                    responsive,
                    'Modular Units',
                    Icons.settings,
                        () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Modular Units coming soon')),
                      );
                    },
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Row(
              children: [
                // ===================== TICKET ICON =====================
                TicketIconWidget(
                  organizationId: organization.id,
                  organization: organization,
                  userRole: currentRole,
                ),
                Expanded(
                    child: TextButton(
                      onPressed: (){
                        Navigator.pop(context);
                        Navigator.push(context, MaterialPageRoute(builder: (_)=> PrivacyPolicyPage()));
                      },
                      child:const Text('Privacy Policy',style: TextStyle(color: Colors.blue)),
                    ),
                ),

              ],
            ),

            const Divider(height: 1),
            // ===================== LOGOUT BUTTON =====================
            Row(
              children: [
                Expanded(
                  child:   LogoutButtonWidget(
                    showAsListTile: true,
                    label: 'Logout',
                    icon: Icons.logout,
                    iconColor: Colors.red,
                    textColor: Colors.red,
                    title: '',
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: (){
                      Navigator.push(context, MaterialPageRoute(builder: (_)=>AccountDataDeletionPage(
                        organization: organization,
                        userRole: currentRole,
                        drawerType: 'organization',
                      )));
                    },
                    child:Text('Delete Account',style: TextStyle(color: Colors.red)),
                  ),
                )


              ],
            ),
          ],
        ),
      ),
    );
  }

  // ===================== BUILD HEADER =====================
  Widget _buildHeader(ResponsiveHelper responsive) {
    return Container(
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      color: Colors.white,
      child: Row(
        children: [
          Container(
            width: responsive.getIconContainerSize(48),
            height: responsive.getIconContainerSize(48),
            decoration: BoxDecoration(
              color: const Color(0xFF2563EB),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.apartment,
              color: Colors.white,
              size: responsive.getIconSize(28),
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
                    fontSize: responsive.getFontSize(18),
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF333333),
                  ),
                ),
                Text(
                  'Role: ${currentRole.displayName}',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(12),
                    color: const Color(0xFF666666),
                  ),
                ),
              ],
            ),
          ),
          const Expanded(
            child: NotificationIconWidget(),
          ),
        ],
      ),
    );
  }

  // ===================== BUILD NAVIGATION ITEM =====================
  Widget _buildNavItem(
      BuildContext context,
      ResponsiveHelper responsive,
      String title,
      IconData icon,
      VoidCallback onTap,
      ) {
    return Container(
      color: Colors.transparent,
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(
          horizontal: responsive.getSpacing(20),
          vertical: responsive.getSpacing(4),
        ),
        leading: Icon(
          icon,
          size: responsive.getIconSize(24),
          color: const Color(0xFF666666),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: responsive.getFontSize(15),
            fontWeight: FontWeight.w500,
            color: const Color(0xFF333333),
          ),
        ),
        trailing: Icon(
          Icons.chevron_right,
          size: responsive.getIconSize(20),
          color: const Color(0xFF999999),
        ),
        onTap: onTap,
      ),
    );
  }

  // ===================== NAVIGATION METHODS =====================

  void _navigateToOrganization(BuildContext context) {
    final bloc = context.read<OrganizationBloc>();
    Navigator.pop(context); // Close drawer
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

  void _navigateToProjects(BuildContext context) {
    final bloc = context.read<OrganizationBloc>();

    Navigator.pop(context); // Close drawer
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
    Navigator.pop(context); // Close drawer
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
    Navigator.pop(context); // Close drawer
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
