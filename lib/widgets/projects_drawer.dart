import 'package:flutter/material.dart';
import 'package:vertical_living/views/ProjectsDrawer/hr_department.dart';
import 'package:vertical_living/views/ProjectsDrawer/internalQuote.dart';
import 'package:vertical_living/views/ProjectsDrawer/rateConfigStaff.dart';
import 'package:vertical_living/views/ProjectsDrawer/staff_tasks_page.dart';
import 'package:vertical_living/views/ProjectsDrawer/accounting/accounts_page.dart';
import 'package:vertical_living/views/ProjectsDrawer/rateconfigMaterialPage.dart';
// import 'package:vertical_living/views/accounting/filterform.dart';
import 'package:vertical_living/widgets/logout_widget.dart';
import '../models/user_role.dart';
import '../models/organization.dart';
import '../utiils/responsive_helper.dart';
import '../views/organization_details_page.dart';
import 'ticket_icon_widget.dart';

class ProjectsDrawer extends StatelessWidget {
  final String organizationName;
  final UserRole userRole;
  final Organization? organization;

  const ProjectsDrawer({
    Key? key,
    required this.organizationName,
    required this.userRole,
    this.organization,
  }) : super(key: key);

  final List<String> projects = const [
    'Projects',
    'Reference Design',
    'Organization',
    'Common Order',
    'HR Dept',
    'Logistics',
    'Procurement',
    'Accounting',
    'Rate Config (Material)',
    'Rate Config (Staff)',
    'Internal Quote',
    'Quote Variant',
    'Quotes for Clients',
    'Work Library',

    'Staff Tasks',

    'Product Inventory',
  ];

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            // ===================== HEADER =====================
            Container(
              padding: EdgeInsets.all(responsive.getSpacing(16)),
              decoration: BoxDecoration(
                color: const Color(0xFF2563EB),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: responsive.getIconContainerSize(40),
                        height: responsive.getIconContainerSize(40),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            'assets/icons/app_icon.png',
                            width: responsive.getIconContainerSize(40),
                            height: responsive.getIconContainerSize(40),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      SizedBox(width: responsive.getSpacing(12)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              organizationName,
                              style: TextStyle(
                                fontSize: responsive.getFontSize(16),
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: responsive.getSpacing(4)),
                            Text(
                              userRole.toString().split('.').last.toUpperCase(),
                              style: TextStyle(
                                fontSize: responsive.getFontSize(12),
                                color: const Color(0xFFE0EDFF),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Icon(
                          Icons.close,
                          color: Colors.white,
                          size: responsive.getIconSize(24),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ===================== PROJECTS LIST =====================
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: projects.map((project) {
                    return ListTile(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: responsive.getSpacing(16),
                        vertical: responsive.getSpacing(4),
                      ),
                      title: Text(
                        project,
                        style: TextStyle(
                          fontSize: responsive.getFontSize(14),
                          color: const Color(0xFF374151),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        if (project == 'Organization' && organization != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => OrganizationDetailsPage(
                                organization: organization!,
                                userRole: userRole,
                              ),
                            ),
                          );
                        }
                        else if(project == 'HR Dept' && organization!=null){
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => HumanResourcesPage(organizationId: organization!.id,)
                            ),
                          );
                        }
                        else if(project == 'Accounting' && organization!=null){
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => AccountingPage(organizationId: organization!.id,

                                )
                            ),
                          );
                        }
                        else if(project == 'Staff Tasks' && organization!=null){
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => StaffTasksPage(
                                  organizationId: organization!.id, 
                                  userRole: userRole.toString().split('.').last,
                                )
                            ),
                          );
                        }
                        else if(project == 'Rate Config (Material)' && organization!=null){
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => RateConfigMaterialsPage(
                                  organizationId: organization!.id,
                                  userRole: userRole.toString().split('.').last,
                                )
                            ),
                          );
                        }
                        else if(project == 'Rate Config (Staff)' && organization!=null){
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => LabourRateConfigPage(
                                  organizationId: organization!.id,
                                  userRole: userRole.toString().split('.').last,
                                )
                            ),
                          );
                        }
                        else if(project == 'Internal Quote' && organization!=null){
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => InternalQuoteEntryPage(

                                  userRole: userRole.toString().split('.').last, organizationID:  organization!.id,
                                )
                            ),
                          );
                        }


                        else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('$project : updating soon')),
                          );
                        }
                      },
                      hoverColor: const Color(0xFFF3F4F6),
                    );
                  }).toList(),
                ),
              ),
            ),

            // ===================== TICKET ICON =====================
            if (organization != null) ...[
              const Divider(height: 1),
              TicketIconWidget(
                organizationId: organization!.id,
                organization: organization!,
                userRole: userRole,
              ),
            ],
            const Divider(height: 1),

            // ===================== LOGOUT BUTTON =====================
            const LogoutButtonWidget(
              showAsListTile: true,
              label: 'Logout',
              icon: Icons.logout,
              iconColor: Colors.red,
              textColor: Colors.red, title: '',
            ),
          ],
        ),
      ),
    );
  }
}
