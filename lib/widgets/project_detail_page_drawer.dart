import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vertical_living/views/installation_page.dart';

import 'package:vertical_living/views/invite_workers.dart';
import 'package:vertical_living/views/project/material_check.dart';

import 'package:vertical_living/views/project/order_material.dart';

import 'package:vertical_living/views/project/project_delivery.dart';
import 'package:vertical_living/views/project/projects_page.dart';

import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/project_stage_state.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/views/client/invite_clients.dart';
// import 'package:vertical_living/views/client_requirments.dart';
import 'package:vertical_living/views/project/Quality_check_page.dart';
import 'package:vertical_living/views/project/cleaning_sanitation.dart';
import 'package:vertical_living/views/project/modular_units_page.dart';
import 'package:vertical_living/views/project/payment_page.dart';
import 'package:vertical_living/views/project/prerequisites_page.dart';

// import 'package:vertical_living/views/site_measurement_page.dart';
// import 'package:vertical_living/views/technical_consultation_page.dart';
import 'package:vertical_living/views/project/reference_designs_page.dart';
import 'package:vertical_living/widgets/logout_widget.dart';
import 'package:vertical_living/widgets/stage_timing_widget.dart';
import 'package:vertical_living/widgets/ticket_icon_widget.dart';

import '../views/profile/account_data_deletion_page.dart';
import '../views/profile/privacy_policy_page.dart';
import '../views/project/client_requirments.dart';
import '../views/project/sample_design_file_page.dart';
import '../views/project/site_measurement_page.dart';
import '../views/project/technical_consultation_page.dart';
import '../views/schedule/work_schedule_overview_page.dart';
import 'notification_icon_widget.dart';

class ProjectDetailPageDrawer extends StatefulWidget {
  final Project project;
  final Organization organization;
  final UserRole userRole;

  const ProjectDetailPageDrawer({
    Key? key,
    required this.project,
    required this.organization,
    required this.userRole,
  }) : super(key: key);

  @override
  State<ProjectDetailPageDrawer> createState() => _ProjectDetailPageDrawerState();
}

class _ProjectDetailPageDrawerState extends State<ProjectDetailPageDrawer> {
  ProjectStageState? _stageState;

  @override
  void initState() {
    super.initState();
    // Always load the current state
    _stageState = ProjectStageBloc.getCurrentState(widget.project.id);
    context.read<ProjectStageBloc>().add(LoadProjectStage(widget.project.id));
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return BlocListener<ProjectStageBloc, ProjectStageBlocState>(
      listener: (context, state) {
        if (state is ProjectStageLoaded) {
          //DEBUG
          setState(() {
            _stageState = state.stageState;
          });
        }
      },
      child: Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(responsive),
            const Divider(height: 1),

            // Navigation Items
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  // _buildNavItem(
                  //   context,
                  //   responsive,
                  //   'Reference Designs',
                  //   Icons.photo_library,
                  //       () {
                  //     Navigator.pop(context);
                  //     Navigator.push(
                  //       context,
                  //       MaterialPageRoute(
                  //         builder: (_) => ReferenceDesignsPage(
                  //           projectId: widget.project.id,
                  //           organizationId: widget.organization.id,
                  //         ),
                  //       ),
                  //     );
                  //   },
                  // ),
                  _buildNavItem(
                    context,
                    responsive,
                    'Inventory',
                    Icons.inventory,
                        () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Inventory coming soon')),
                      );
                    },
                  ),
                  _buildNavItem(
                    context,
                    responsive,
                    'Invite Workers',
                    Icons.people,
                        () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => InviteWorkersPage(
                            project: widget.project,
                            organization: widget.organization,
                            userRole: widget.userRole,
                          ),
                        ),
                      );
                    },
                  ),
                  _buildNavItem(
                    context,
                    responsive,
                    'Invite Client',
                    Icons.person_add_alt,
                        () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => InviteClientsPage(
                            project: widget.project,
                            organization: widget.organization,
                            userRole: widget.userRole,
                          ),
                        ),
                      );
                    },
                  ),
                  _buildStageNavItem(
                    context,
                    responsive,
                    'Prerequisites',
                    Icons.checklist,
                    'prerequisites',
                    true,
                    true,
                        () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProjectPrerequisitesPage(
                            project: widget.project,
                            organization: widget.organization,
                            userRole: widget.userRole,
                            stageState: _stageState,
                          ),
                        ),
                      );
                    },
                  ),
                  _buildStageNavItem(
                    context,
                    responsive,
                    'Requirement Form',
                    Icons.assignment,
                    'requirementform',
                    true,
                    true,
                        () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ClientRequirementPage(
                            project: widget.project,
                            organization: widget.organization,
                            userRole: widget.userRole,

                          ),
                        ),
                      );
                    },
                  ),
                  _buildStageNavItem(
                    context,
                    responsive,
                    'Site Measurement',
                    Icons.straighten,
                    'sitemeasurement',
                    true,
                    true,
                        () {

                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SiteMeasurementPage(
                            project: widget.project,
                            organization: widget.organization,
                            userRole: widget.userRole,
                          ),
                        ),
                      );
                    },
                  ),
                  _buildStageNavItem(
                    context,
                    responsive,
                    'Sample Designs',
                    Icons.design_services,
                    'sampledesign',
                    _stageState?.sampleDesignCompleted ?? false,
                    _stageState?.siteMeasurementCompleted ?? false,
                        () {
                      final currentState = ProjectStageBloc.getCurrentState(widget.project.id);
                      // if (currentState?.siteMeasurementCompleted != true) {
                      //   Navigator.pop(context);
                      //   ToastHelper.showError('Cannot proceed: The previous stage is not completed. Please complete the previous stage first.');
                      //   return;
                      // }
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SampleDesignFilesPage(
                            project: widget.project,
                            organization: widget.organization,
                            userRole: widget.userRole,
                            siteMeasurementCompleted: currentState?.siteMeasurementCompleted ?? false,
                          ),
                        ),
                      );
                    },
                  ),
                  _buildStageNavItem(
                    context,
                    responsive,
                    'Work Schedule',
                    Icons.schedule,
                    'workschedule',
                    _stageState?.workScheduleCompleted ?? false,
                    _stageState?.sampleDesignCompleted ?? false,
                        () {
                      final currentState = ProjectStageBloc.getCurrentState(widget.project.id);
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => WorkScheduleOverviewPage(
                            project: widget.project,
                            organization: widget.organization,
                            userRole: widget.userRole,
                            sampleDesignCompleted: currentState?.sampleDesignCompleted ?? false,
                          ),
                        ),
                      );
                    },
                  ),
                  _buildStageNavItem(
                    context,
                    responsive,
                    'Technical Consultant',
                    Icons.engineering,
                    'technicalconsultation',
                    true,
                    true,
                        () {

                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TechnicalConsultationPage(
                            project: widget.project,
                            organization: widget.organization,
                            userRole: widget.userRole,
                             ),
                        ),
                      );
                    },
                  ),

                  _buildStageNavItem(
                    context,
                    responsive,
                    'Payment Stage',
                    Icons.payment,
                    'payment',
                    true,
                    true,
                        () {
                      // final currentState = ProjectStageBloc.getCurrentState(widget.project.id);
                      // if (currentState?.techConsultationCompleted != true) {
                      //   Navigator.pop(context);
                      //   ToastHelper.showError('Please complete Technical Consultation first');
                      //   return;
                      // }
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_)=>
                      PaymentPage(project: widget.project,
                          organization: widget.organization,
                          userRole: widget.userRole)
                      ));
                    },
                  ),
                  _buildStageNavItem(
                    context,
                    responsive,
                    'Modular Units',
                    Icons.view_module,
                    'modularunits',
                    true,
                    true,
                        () {

                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_)=>
                          ModularUnitsPage(project: widget.project,
                              organization: widget.organization,
                              userRole: widget.userRole)
                      ));
                    },
                  ),
                  _buildStageNavItem(
                    context,
                    responsive,
                    'Ordering Material',
                    Icons.shopping_cart,
                    'orderingmaterial',
                    _stageState?.orderingMaterialCompleted ?? false,
                    true,
                        () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => OrderMaterialPage(
                            project: widget.project,
                            organization: widget.organization,
                            userRole: widget.userRole,
                            paymentCompleted: true,
                          ),
                        ),
                      );
                    },
                  ),

                  _buildStageNavItem(
                    context,
                    responsive,
                    'Material Arrival',
                    Icons.local_shipping,
                    'materialarrival',
                    _stageState?.materialArrivalCompleted ?? false,
                    true,
                        () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_)=>
                          MaterialCheckPage(project: widget.project,
                              organization: widget.organization,
                              userRole: widget.userRole,ordermaterailCompleted: true)
                      ));
                    },
                  ),
                  _buildStageNavItem(
                    context,
                    responsive,
                    'Installation & Execution',
                    Icons.view_module,
                    'installationpage',
                    _stageState?.installationCompleted ?? false,
                    true,
                        () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_)=>
                          InstallationPage(project: widget.project,
                              organization: widget.organization,
                              userRole: widget.userRole)
                      ));
                    },
                  ),
                  _buildStageNavItem(
                    context,
                    responsive,
                    'Quality Check',
                    Icons.check_circle,
                    'qualityCheck',
                    true,
                    true,
                        () {

                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_)=>
                          QualityCheckOverviewPage(project: widget.project,
                              organization: widget.organization,
                              userRole: widget.userRole)
                      ));
                    },
                  ),
                  _buildStageNavItem(
                    context,
                    responsive,
                    'Cleaning And Sanitation',
                    Icons.cleaning_services_outlined,
                    'cleaning',
                    _stageState?.CleaningCompleted ?? false,
                    _stageState?.QualityCheckCompleted ?? false,
                        () {
                      final currentState = ProjectStageBloc.getCurrentState(widget.project.id);

                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_)=>
                          CleaningOverviewPage(project: widget.project,
                              organization: widget.organization,
                              userRole: widget.userRole)
                      ));
                    },
                  ),
                  _buildStageNavItem(
                    context,
                    responsive,
                    'Project Delivery',
                    Icons.production_quantity_limits_sharp,
                    'project',
                    _stageState?.productDeliveryCompleted ?? false,
                    _stageState?.CleaningCompleted ?? false,
                        () {
                      final currentState = ProjectStageBloc.getCurrentState(widget.project.id);

                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_)=>
                          ProjectDeliveryPage(project: widget.project,

                              userRole: widget.userRole, organizationId: widget.organization,)
                      ));
                    },
                  ),

                ],
              ),
            ),
            const Divider(height: 1),

            // Ticket Icon Button - Available for all user roles
            // TicketIconWidget(
            //   organizationId: widget.organization.id,
            //   organization: widget.organization,
            //   userRole: widget.userRole,
            //   project: widget.project,
            // ),
            Row(
              children: [
                Expanded(
                  child: TicketIconWidget(
                      organizationId: widget.organization.id,
                      organization: widget.organization,
                      userRole: widget.userRole,
                      project: widget.project,
                    //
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
            const Divider(height: 1),
            
            // Notification Button

            // const Expanded(
            //   child: NotificationIconWidget(),
            // ),
            // const Divider(height: 1),

            // Logout Button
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
                        organization: widget.organization,
                        project: widget.project,
                        userRole: widget.userRole,
                        drawerType: 'project_detail',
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
    ));
  }

  Widget _buildHeader(ResponsiveHelper responsive) {
    return Container(
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      color: Colors.white,
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: responsive.getIconContainerSize(48),
                height: responsive.getIconContainerSize(48),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    'assets/icons/app_icon.png',
                    width: responsive.getIconContainerSize(48),
                    height: responsive.getIconContainerSize(48),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              SizedBox(width: responsive.getSpacing(12)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    TextButton(
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_)=>ProjectsPage(organization: widget.organization, userRole: widget.userRole)));
                      },
                      child: Text(
                        widget.project.name,
                        style: TextStyle(
                          fontSize: responsive.getFontSize(20),
                          color: const Color(0xFF666666),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),


                  ],
                ),
              ),
              SizedBox(width: responsive.getSpacing(16)),
              const Expanded(
                child: NotificationIconWidget(),
              ),
            ],
          ),
        ],
      ),
    );
  }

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

  Widget _buildStageNavItem(
      BuildContext context,
      ResponsiveHelper responsive,
      String title,
      IconData icon,
      String stageName,
      bool isCompleted,
      bool canStart,
      VoidCallback onTap,
      ) {
    // Check if stage is actually completed based on completedAt field
    bool actuallyCompleted = isCompleted;
    
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: responsive.getSpacing(12),
        vertical: responsive.getSpacing(4),
      ),

      child: Column(
        children: [
          ListTile(
            contentPadding: EdgeInsets.symmetric(
              horizontal: responsive.getSpacing(16),
              vertical: responsive.getSpacing(8),
            ),
            leading: Icon(
              icon,
              size: responsive.getIconSize(24),
              // color: actuallyCompleted ? const Color(0xFF10B981) : const Color(0xFF666666),
            ),
            title: Text(
              title,
              style: TextStyle(
                fontSize: responsive.getFontSize(15),
                fontWeight: FontWeight.w500,
                // color: actuallyCompleted ? const Color(0xFF10B981) : const Color(0xFF333333),
              ),
            ),

            onTap: onTap,
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              responsive.getSpacing(16),
              0,
              responsive.getSpacing(16),
              responsive.getSpacing(12),
            ),
            // child: StageTimingWidget(
            //   projectId: widget.project.id,
            //   stageName: stageName,
            //   isCompleted: actuallyCompleted,
            //   canStart: canStart,
            // ),
          ),
        ],
      ),
    );
  }

}
