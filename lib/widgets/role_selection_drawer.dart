import 'package:flutter/material.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/widgets/ticket_icon_widget.dart';
import '../views/profile/privacy_policy_page.dart';
import '../views/profile/account_data_deletion_page.dart';
import 'logout_widget.dart';
import 'notification_icon_widget.dart';

class RoleSelectionDrawer extends StatelessWidget {
  final UserRole currentRole;
  final Function(UserRole) onRoleSelected;
  const RoleSelectionDrawer({
    Key? key,
    required this.currentRole,
    required this.onRoleSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            _buildHeader(responsive),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _buildRoleItem(context, responsive, UserRole.owner),
                  _buildRoleItem(context, responsive, UserRole.staff),
                  _buildRoleItem(context, responsive, UserRole.cto),
                  _buildRoleItem(context, responsive, UserRole.worker),
                  _buildRoleItem(context, responsive, UserRole.client),
                ],
              ),
            ),

            const Divider(height: 1),
            Row(
              children: [
                const Expanded(child: NotificationIconWidget()),
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => PrivacyPolicyPage()),
                      );
                    },
                    child: const Text(
                      'Privacy Policy',
                      style: TextStyle(color: Colors.blue),
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 1),

            // ✅ FIXED: Use LogoutButtonWidget correctly
            Row(
              children: [
                Expanded(
                  child: LogoutButtonWidget(
                    showAsListTile: true,
                    label: 'Logout',
                    icon: Icons.logout,
                    iconColor: Colors.red,
                    textColor: Colors.red,
                    title: '',
                  ),
                ),

                // Expanded(
                //   child: TextButton(
                //     onPressed: (){
                //       Navigator.push(context, MaterialPageRoute(builder: (_)=>const AccountDataDeletionPage()));
                //     },
                //     child:const Text('Delete Account',style: TextStyle(color: Colors.red)),
                //   ),
                // )
              ],
            ),
          ],
        ),
      ),
    );
  }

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
                  'Vertical living',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(18),
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF333333),
                  ),
                ),
                Text(
                  'Current: ${currentRole.displayName}',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(12),
                    color: const Color(0xFF666666),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleItem(
    BuildContext context,
    ResponsiveHelper responsive,
    UserRole role,
  ) {
    final isSelected = role == currentRole;

    return Container(
      color: isSelected ? const Color(0xFFE0E7FF) : Colors.transparent,
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(
          horizontal: responsive.getSpacing(20),
          vertical: responsive.getSpacing(4),
        ),
        leading: Icon(
          role.icon,
          size: responsive.getIconSize(24),
          color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF666666),
        ),
        title: Text(
          role.displayName,
          style: TextStyle(
            fontSize: responsive.getFontSize(15),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected
                ? const Color(0xFF2563EB)
                : const Color(0xFF333333),
          ),
        ),
        trailing: Icon(
          Icons.chevron_right,
          size: responsive.getIconSize(20),
          color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF999999),
        ),
        onTap: isSelected
            ? null
            : () {
                Navigator.pop(context);
                onRoleSelected(role);
              },
      ),
    );
  }
}
