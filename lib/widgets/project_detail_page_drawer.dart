import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vertical_living/views/invite_clients_page.dart';
import 'package:vertical_living/views/invite_workers.dart';
import 'package:vertical_living/views/material_check.dart';
import 'package:vertical_living/views/modular_units_page.dart';
import 'package:vertical_living/views/order_material.dart';
import 'package:vertical_living/views/payment_page.dart';
import '../services/ticket_service.dart';
import '../bloc/project_stage/project_stage_bloc.dart';
import '../bloc/project_stage/project_stage_event.dart';
import '../bloc/project_stage/project_stage_state.dart';
import '../models/organization.dart';
import '../models/project.dart';
import '../models/project_stage_state.dart';
import '../models/user_role.dart';
import '../utiils/responsive_helper.dart';
import '../utiils/toast_helper.dart';
import '../views/client_requirments.dart';
import '../views/prerequisites_page.dart';
import '../views/sample_design_file_page.dart';
import '../views/site_measurement_page.dart';
import '../views/technical_consultation_page.dart';
import '../views/work_schedule_overview_page.dart';
import '../widgets/logout_widget.dart';
import '../widgets/stage_timing_widget.dart';
import '../widgets/ticket_icon_widget.dart';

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
                    _stageState?.prerequisitesCompleted ?? false,
                    true,
                        () {
                      Navigator.pop(context);
                      Navigator.pushReplacement(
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
                    _stageState?.clientRequirementsCompleted ?? false,
                    _stageState?.prerequisitesCompleted ?? false,
                        () {
                      final currentState = ProjectStageBloc.getCurrentState(widget.project.id);
                      if (currentState?.prerequisitesCompleted != true) {
                        Navigator.pop(context);
                        ToastHelper.showError('Please complete Prerequisites first');
                        return;
                      }
                      Navigator.pop(context);
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ClientRequirementPage(
                            project: widget.project,
                            organization: widget.organization,
                            userRole: widget.userRole,
                            selectedPrerequisites: currentState?.selectedPrerequisites.entries
                                .where((e) => e.value)
                                .map((e) => e.key)
                                .toList() ?? [],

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
                    _stageState?.siteMeasurementCompleted ?? false,
                    _stageState?.prerequisitesCompleted ?? false,
                        () {
                      final currentState = ProjectStageBloc.getCurrentState(widget.project.id);
                      if (currentState?.prerequisitesCompleted != true) {
                        Navigator.pop(context);
                        ToastHelper.showError('Please complete Prerequisites first');
                        return;
                      }
                      Navigator.pop(context);
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SiteMeasurementPage(
                            project: widget.project,
                            organization: widget.organization,
                            userRole: widget.userRole,
                            prerequisitesCompleted: currentState?.prerequisitesCompleted ?? false,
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
                      if (currentState?.prerequisitesCompleted != true) {
                        Navigator.pop(context);
                        ToastHelper.showError('Please complete Prerequisites first');
                        return;
                      }
                      Navigator.pop(context);
                      Navigator.pushReplacement(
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
                      if (currentState?.prerequisitesCompleted != true) {
                        Navigator.pop(context);
                        ToastHelper.showError('Please complete Prerequisites first');
                        return;
                      }
                      Navigator.pop(context);
                      Navigator.pushReplacement(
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
                    _stageState?.techConsultationCompleted ?? false,
                    _stageState?.workScheduleCompleted ?? false,
                        () {
                      final currentState = ProjectStageBloc.getCurrentState(widget.project.id);
                      if (currentState?.prerequisitesCompleted != true) {
                        Navigator.pop(context);
                        ToastHelper.showError('Please complete Prerequisites first');
                        return;
                      }
                      Navigator.pop(context);
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TechnicalConsultationPage(
                            project: widget.project,
                            organization: widget.organization,
                            userRole: widget.userRole,
                            workScheduleCompleted: currentState?.workScheduleCompleted ?? false,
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
                    _stageState?.paymentCompleted ?? false,
                    _stageState?.techConsultationCompleted ?? false,
                        () {
                      // final currentState = ProjectStageBloc.getCurrentState(widget.project.id);
                      // if (currentState?.techConsultationCompleted != true) {
                      //   Navigator.pop(context);
                      //   ToastHelper.showError('Please complete Technical Consultation first');
                      //   return;
                      // }
                      Navigator.pop(context);
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_)=>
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
                    _stageState?.modularUnitsCompleted ?? false,
                    _stageState?.paymentCompleted ?? false,
                        () {
                      final currentState = ProjectStageBloc.getCurrentState(widget.project.id);
                      if (currentState?.paymentCompleted != true) {
                        Navigator.pop(context);
                        ToastHelper.showError('Please complete Payment Stage first');
                        return;
                      }
                      Navigator.pop(context);
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_)=>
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
                    _stageState?.modularUnitsCompleted ?? false,
                        () {
                      final currentState = ProjectStageBloc.getCurrentState(widget.project.id);
                      if (currentState?.modularUnitsCompleted != true) {
                        Navigator.pop(context);
                        ToastHelper.showError('Please complete Modular Units first');
                        return;
                      }
                      Navigator.pop(context);
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_)=>
                          OrderMaterialPage(project: widget.project,
                              organization: widget.organization,
                              userRole: widget.userRole)
                      ));
                    },
                  ),
                  _buildStageNavItem(
                    context,
                    responsive,
                    'Material Arrival',
                    Icons.local_shipping,
                    'materialarrival',
                    _stageState?.materialArrivalCompleted ?? false,
                    _stageState?.orderingMaterialCompleted ?? false,
                        () {
                      final currentState = ProjectStageBloc.getCurrentState(widget.project.id);
                      if (currentState?.orderingMaterialCompleted != true) {
                        Navigator.pop(context);
                        ToastHelper.showError('Please complete Ordering Material first');
                        return;
                      }
                      Navigator.pop(context);
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_)=>
                          MaterialCheckPage(project: widget.project,
                              organization: widget.organization,
                              userRole: widget.userRole)
                      ));
                    },
                  ),
                  _buildNavItem(
                    context,
                    responsive,
                    'Installation & Execution',
                    Icons.view_module,
                        () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Modular Units coming soon')),
                      );
                    },
                  ),
                  _buildNavItem(
                    context,
                    responsive,
                    'Quality Check',
                    Icons.high_quality_outlined,
                        () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Modular Units coming soon')),
                      );
                    },
                  ),
                  _buildNavItem(
                    context,
                    responsive,
                    'Cleaning and Sanitation',
                    Icons.cleaning_services,
                        () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Modular Units coming soon')),
                      );
                    },
                  ),
                  _buildNavItem(
                    context,
                    responsive,
                    'Project Delivery',
                    Icons.delivery_dining_outlined,
                        () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Modular Units coming soon')),
                      );
                    },
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            // Ticket Icon Button - Available for all user roles
            TicketIconWidget(
              organizationId: widget.organization.id,
              organization: widget.organization,
              userRole: widget.userRole,
              project: widget.project,
            ),
            const Divider(height: 1),

            // Logout Button
            const LogoutButtonWidget(
              showAsListTile: true,
              label: 'Logout',
              icon: Icons.logout,
              iconColor: Colors.red,
              textColor: Colors.red,
              title: '',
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
                    Text(
                      'Vertical Living',
                      style: TextStyle(
                        fontSize: responsive.getFontSize(18),
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF333333),
                      ),
                    ),
                    Text(
                      widget.project.name,
                      style: TextStyle(
                        fontSize: responsive.getFontSize(12),
                        color: const Color(0xFF666666),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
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
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: actuallyCompleted ? const Color(0xFF10B981) : const Color(0xFFE5E7EB),
        ),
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
              color: actuallyCompleted ? const Color(0xFF10B981) : const Color(0xFF666666),
            ),
            title: Text(
              title,
              style: TextStyle(
                fontSize: responsive.getFontSize(15),
                fontWeight: FontWeight.w500,
                color: actuallyCompleted ? const Color(0xFF10B981) : const Color(0xFF333333),
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (actuallyCompleted)
                  Icon(
                    Icons.check_circle,
                    size: responsive.getIconSize(20),
                    color: const Color(0xFF10B981),
                  ),
                SizedBox(width: responsive.getSpacing(8)),
                Icon(
                  Icons.chevron_right,
                  size: responsive.getIconSize(20),
                  color: const Color(0xFF999999),
                ),
              ],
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
            child: StageTimingWidget(
              projectId: widget.project.id,
              stageName: stageName,
              isCompleted: actuallyCompleted,
              canStart: canStart,
            ),
          ),
        ],
      ),
    );
  }


}
