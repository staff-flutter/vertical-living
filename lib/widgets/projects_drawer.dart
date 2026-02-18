import 'package:flutter/material.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/views/ProjectsDrawer/accounting/accounts_page.dart';
import 'package:vertical_living/views/ProjectsDrawer/rateconfigMaterialPage.dart';
import 'package:vertical_living/views/ProjectsDrawer/staff_tasks_page.dart';
import 'package:vertical_living/views/dashboard/organization_details_page.dart';
import 'package:vertical_living/views/orders/common_orders_page.dart';
import 'package:vertical_living/views/tools/tools_hardware_dashboard.dart';
import 'package:vertical_living/views/profile/account_data_deletion_page.dart';
import 'package:vertical_living/views/profile/privacy_policy_page.dart';
import 'package:vertical_living/views/project/projects_page.dart';
import 'package:vertical_living/views/project/reference_designs_page.dart';
import 'package:vertical_living/views/quote/client_quotes_page.dart';
import 'package:vertical_living/views/quote/quote_variant_list_page.dart';
import 'package:vertical_living/views/sub_contract/sub_contract_page.dart';
import 'package:vertical_living/views/work_library/work_library_page.dart';
import 'package:vertical_living/widgets/logout_widget.dart';
import 'package:vertical_living/widgets/notification_icon_widget.dart';
import 'package:vertical_living/widgets/ticket_icon_widget.dart';

import '../views/ProjectsDrawer/hr_department.dart';
import '../views/ProjectsDrawer/internalQuote.dart';
import '../views/ProjectsDrawer/logistics_page.dart';
import '../views/ProjectsDrawer/material_inventory.dart';
import '../views/ProjectsDrawer/procurement_page.dart';
import '../views/ProjectsDrawer/rateConfigStaff.dart';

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

  final List<String> projects = const [
    'Projects',
    'Reference Design',
    'Organization',
    'Common Order',
    'Tools & Hardware',
    'Sub Contract',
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
            // HEADER
            Container(
              padding: EdgeInsets.all(responsive.getSpacing(16)),
              decoration: const BoxDecoration(
                color: Color(0xFF2563EB),
              ),
              child: Row(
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
                          userRole.name.toUpperCase(),
                          style: TextStyle(
                            fontSize: responsive.getFontSize(12),
                            color: const Color(0xFFE0EDFF),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: responsive.getSpacing(100)),
                  const Expanded(
                    child: NotificationIconWidget(),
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
            ),

            // LIST
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: projects.map((projectName) {
                    return ListTile(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: responsive.getSpacing(16),
                        vertical: responsive.getSpacing(4),
                      ),
                      title: Text(
                        projectName,
                        style: TextStyle(
                          fontSize: responsive.getFontSize(14),
                          color: const Color(0xFF374151),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      onTap: () {
                        Navigator.pop(context);

                        if (projectName == 'Organization' &&
                            organization != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => OrganizationDetailsPage(
                                organization: organization!,
                                userRole: userRole,
                              ),
                            ),
                          );
                        } else if (projectName == 'Reference Design' &&
                            organization != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ReferenceDesignsPage(

                                organizationId: organization!.id,
                              ),
                            ),
                          );
                        }
                        else if (projectName == 'Common Order' &&
                            organization != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    CommonOrdersPage(organization: organization!, userRole:userRole ,)
                            ),
                          );
                        }
                        else if (projectName == 'Tools & Hardware' &&
                            organization != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ToolsHardwareDashboard(
                                organization: organization!,
                                userRole: userRole,
                              ),
                            ),
                          );
                        }
                        else if (projectName == 'HR Dept' &&
                            organization != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    HumanResourcesPage(organizationId: organization!.id,)
                            ),
                          );
                        }
                        else if (projectName == 'Quote Variant' &&
                            organization != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  QuoteVariantListPage(
                                      organizationId: organization!.id, userRole: userRole),
                            ),
                          );
                        }
                        else if (projectName == 'Quotes for Clients' &&
                            currentProject != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                 ClientQuotesPage(organizationId: organization!.id)
                          ));
                        }
                        else if (projectName == 'Accounting' &&
                            organization != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  AccountingPage(
                                      organizationId: organization!.id),
                            ),
                          );
                        }
                        else if (projectName == 'Sub Contract' &&
                            organization != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                 SubContractPage(organizationId: organization!.id, userRole: userRole.name,)
                            ),
                          );
                        }
                         else if (projectName == 'Work Library' &&
                            organization != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                 WorkLibraryPage(organisationId: organization!.id, userRole: userRole.name,)
                            ),
                          );
                        }
                        else if (projectName == 'Projects' &&
                            organization != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ProjectsPage(
                                organization: organization!, userRole: userRole,
                              ),
                            ),
                          );
                        } else if (projectName == 'Rate Config (Material)' &&
                            organization != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  RateConfigMaterialsPage(
                                    organizationId: organization!.id,
                                    userRole: userRole.name,
                                  ),
                            ),
                          );
                        } else if (projectName == 'Logistics' &&
                            organization != null ) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => LogisticsShipmentsPage(
                                organization: organization!,
                                userRole: userRole

                              ),
                            ),
                          );
                        }else if (projectName == 'Product Inventory' &&
                            organization != null ) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => MaterialInventoryPage(
                                organizationId: organization!.id,
                                userRole: userRole

                              ),
                            ),
                          );
                        } else if (projectName == 'Rate Config (Staff)' &&
                            organization != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => LabourRateConfigPage(
                                organizationId: organization!.id,
                                userRole: userRole.name,
                              ),
                            ),
                          );
                        }
                        else if(projectName=='Procurement' && organization!=null){
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ProcurementListPage(
                                organization: organization!,
                                userRole: userRole,
                              ),
                            ),
                          );
                        }
                        else if (projectName == 'Internal Quote' &&
                            organization != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  InternalQuoteEntryPage(
                                    userRole: userRole.name,
                                    organizationID: organization!.id,
                                  ),
                            ),
                          );
                        } else if (projectName == 'Staff Tasks' && organization != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => StaffTasksPage(
                                organizationId: organization!.id,
                                userRole: userRole.name,
                              ),
                            ),
                          );
                        } else if (projectName == 'Reference Design' &&
                            (organization == null || currentProject == null)) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please select a project first to access Reference Design'),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text(
                                    '$projectName : updating soon')),
                          );
                        }
                      },
                      hoverColor: const Color(0xFFF3F4F6),
                    );
                  }).toList(),
                ),
              ),
            ),

            if (organization != null) ...[
              const Divider(height: 1),
              Row(
                children: [
                  Expanded(
                    child: TicketIconWidget(
                      organizationId: organization!.id,
                      organization: organization!,
                      userRole: userRole,
                    ),
                  ),
                   Expanded(
    child: TextButton(
    onPressed: (){
          Navigator.pop(context);
          Navigator.push(context, MaterialPageRoute(builder: (_)=> PrivacyPolicyPage()));
    },
    child:const Text('Privacy Policy',style: TextStyle(color: Colors.blue)),
    )
    ),
                ],
              ),
            ],
            const Divider(height: 1),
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
                        Navigator.pop(context);
                        Navigator.push(context, MaterialPageRoute(builder: (_)=>AccountDataDeletionPage(
                          organization: organization,
                          userRole: userRole,
                          project: currentProject,
                          drawerType: 'projects',
                        )));
                        },
                      child:const Text('Delete Account',style: TextStyle(color: Colors.red)),
                ),
            )


          ],
        ),]
      )),
    );
  }
}
