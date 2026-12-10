// // // import 'package:flutter/material.dart';
// // // import 'package:flutter_bloc/flutter_bloc.dart';
// // // //import 'package:vertical_living/views/installation_page.dart';
// // // import 'package:vertical_living/views/project/inventory.dart';
// // // import 'package:vertical_living/views/invite_workers.dart';
// // // import 'package:vertical_living/views/project/installation_page.dart';
// // // import 'package:vertical_living/views/project/material_check.dart';
// // // import 'package:vertical_living/views/project/order_material.dart';

// // // import 'package:vertical_living/views/project/project_delivery.dart';
// // // import 'package:vertical_living/views/project/projects_page.dart';

// // // import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
// // // import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
// // // import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
// // // import 'package:vertical_living/models/organization.dart';
// // // import 'package:vertical_living/models/project.dart';
// // // import 'package:vertical_living/models/project_stage_state.dart';
// // // import 'package:vertical_living/models/user_role.dart';
// // // import 'package:vertical_living/utils/responsive_helper.dart';
// // // import 'package:vertical_living/utils/toast_helper.dart';
// // // import 'package:vertical_living/views/client/invite_clients.dart';
// // // // import 'package:vertical_living/views/client_requirments.dart';
// // // import 'package:vertical_living/views/project/Quality_check_page.dart';
// // // import 'package:vertical_living/views/project/cleaning_sanitation.dart';
// // // import 'package:vertical_living/views/project/modular_units_page.dart';
// // // import 'package:vertical_living/views/project/payment_page.dart';
// // // import 'package:vertical_living/views/project/prerequisites_page.dart';

// // // // import 'package:vertical_living/views/site_measurement_page.dart';
// // // // import 'package:vertical_living/views/technical_consultation_page.dart';
// // // import 'package:vertical_living/views/project/reference_designs_page.dart';
// // // import 'package:vertical_living/widgets/logout_widget.dart';
// // // import 'package:vertical_living/widgets/stage_timing_widget.dart';
// // // import 'package:vertical_living/widgets/ticket_icon_widget.dart';

// // // import '../views/profile/account_data_deletion_page.dart';
// // // import '../views/profile/privacy_policy_page.dart';
// // // import '../views/project/client_requirments.dart';
// // // import '../views/project/sample_design_file_page.dart';
// // // import '../views/project/site_measurement_page.dart';
// // // import '../views/project/technical_consultation_page.dart';
// // // import '../views/schedule/work_schedule_overview_page.dart';
// // // import 'notification_icon_widget.dart';

// // // class ProjectDetailPageDrawer extends StatefulWidget {
// // //   final Project project;
// // //   final Organization organization;
// // //   final UserRole userRole;

// // //   const ProjectDetailPageDrawer({
// // //     Key? key,
// // //     required this.project,
// // //     required this.organization,
// // //     required this.userRole,
// // //   }) : super(key: key);

// // //   @override
// // //   State<ProjectDetailPageDrawer> createState() =>
// // //       _ProjectDetailPageDrawerState();
// // // }

// // // class _ProjectDetailPageDrawerState extends State<ProjectDetailPageDrawer> {
// // //   ProjectStageState? _stageState;

// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     // Always load the current state
// // //     _stageState = ProjectStageBloc.getCurrentState(widget.project.id);
// // //     context.read<ProjectStageBloc>().add(LoadProjectStage(widget.project.id));
// // //   }

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     final responsive = ResponsiveHelper(context);

// // //     return BlocListener<ProjectStageBloc, ProjectStageBlocState>(
// // //       listener: (context, state) {
// // //         if (state is ProjectStageLoaded) {
// // //           //DEBUG
// // //           setState(() {
// // //             _stageState = state.stageState;
// // //           });
// // //         }
// // //       },
// // //       child: Drawer(
// // //         backgroundColor: Colors.white,
// // //         child: SafeArea(
// // //           child: Column(
// // //             children: [
// // //               // Header
// // //               _buildHeader(responsive),
// // //               const Divider(height: 1),

// // //               // Navigation Items
// // //               Expanded(
// // //                 child: ListView(
// // //                   padding: EdgeInsets.zero,
// // //                   children: [
// // //                     // _buildNavItem(
// // //                     //   context,
// // //                     //   responsive,
// // //                     //   'Reference Designs',
// // //                     //   Icons.photo_library,
// // //                     //       () {
// // //                     //     Navigator.pop(context);
// // //                     //     Navigator.push(
// // //                     //       context,
// // //                     //       MaterialPageRoute(
// // //                     //         builder: (_) => ReferenceDesignsPage(
// // //                     //           projectId: widget.project.id,
// // //                     //           organizationId: widget.organization.id,
// // //                     //         ),
// // //                     //       ),
// // //                     //     );
// // //                     //   },
// // //                     // ),
// // //                     _buildNavItem(
// // //                       context,
// // //                       responsive,
// // //                       'Inventory',
// // //                       Icons.inventory,
// // //                       () {
// // //                         Navigator.pop(context);
// // //                         Navigator.push(
// // //                           context,
// // //                           MaterialPageRoute(
// // //                             builder: (_) => InventoryPage(
// // //                               project: widget.project,
// // //                               organization: widget.organization,
// // //                               userRole: widget.userRole,
// // //                             ),
// // //                           ),
// // //                         );
// // //                       },
// // //                     ),
// // //                     _buildNavItem(
// // //                       context,
// // //                       responsive,
// // //                       'Invite Workers',
// // //                       Icons.people,
// // //                       () {
// // //                         Navigator.pop(context);
// // //                         Navigator.push(
// // //                           context,
// // //                           MaterialPageRoute(
// // //                             builder: (_) => InviteWorkersPage(
// // //                               project: widget.project,
// // //                               organization: widget.organization,
// // //                               userRole: widget.userRole,
// // //                             ),
// // //                           ),
// // //                         );
// // //                       },
// // //                     ),
// // //                     _buildNavItem(
// // //                       context,
// // //                       responsive,
// // //                       'Invite Client',
// // //                       Icons.person_add_alt,
// // //                       () {
// // //                         Navigator.pop(context);
// // //                         Navigator.push(
// // //                           context,
// // //                           MaterialPageRoute(
// // //                             builder: (_) => InviteClientsPage(
// // //                               project: widget.project,
// // //                               organization: widget.organization,
// // //                               userRole: widget.userRole,
// // //                             ),
// // //                           ),
// // //                         );
// // //                       },
// // //                     ),
// // //                     _buildStageNavItem(
// // //                       context,
// // //                       responsive,
// // //                       'Prerequisites',
// // //                       Icons.checklist,
// // //                       'prerequisites',
// // //                       true,
// // //                       true,
// // //                       () {
// // //                         Navigator.pop(context);
// // //                         Navigator.push(
// // //                           context,
// // //                           MaterialPageRoute(
// // //                             builder: (_) => ProjectPrerequisitesPage(
// // //                               project: widget.project,
// // //                               organization: widget.organization,
// // //                               userRole: widget.userRole,
// // //                               stageState: _stageState,
// // //                             ),
// // //                           ),
// // //                         );
// // //                       },
// // //                     ),
// // //                     _buildStageNavItem(
// // //                       context,
// // //                       responsive,
// // //                       'Requirement Form',
// // //                       Icons.assignment,
// // //                       'requirementform',
// // //                       true,
// // //                       true,
// // //                       () {
// // //                         Navigator.pop(context);
// // //                         Navigator.push(
// // //                           context,
// // //                           MaterialPageRoute(
// // //                             builder: (_) => ClientRequirementPage(
// // //                               project: widget.project,
// // //                               organization: widget.organization,
// // //                               userRole: widget.userRole,
// // //                             ),
// // //                           ),
// // //                         );
// // //                       },
// // //                     ),
// // //                     _buildStageNavItem(
// // //                       context,
// // //                       responsive,
// // //                       'Site Measurement',
// // //                       Icons.straighten,
// // //                       'sitemeasurement',
// // //                       true,
// // //                       true,
// // //                       () {
// // //                         Navigator.pop(context);
// // //                         Navigator.push(
// // //                           context,
// // //                           MaterialPageRoute(
// // //                             builder: (_) => SiteMeasurementPage(
// // //                               project: widget.project,
// // //                               organization: widget.organization,
// // //                               userRole: widget.userRole,
// // //                             ),
// // //                           ),
// // //                         );
// // //                       },
// // //                     ),
// // //                     _buildStageNavItem(
// // //                       context,
// // //                       responsive,
// // //                       'Sample Designs',
// // //                       Icons.design_services,
// // //                       'sampledesign',
// // //                       _stageState?.sampleDesignCompleted ?? false,
// // //                       _stageState?.siteMeasurementCompleted ?? false,
// // //                       () {
// // //                         final currentState = ProjectStageBloc.getCurrentState(
// // //                           widget.project.id,
// // //                         );
// // //                         // if (currentState?.siteMeasurementCompleted != true) {
// // //                         //   Navigator.pop(context);
// // //                         //   ToastHelper.showError('Cannot proceed: The previous stage is not completed. Please complete the previous stage first.');
// // //                         //   return;
// // //                         // }
// // //                         Navigator.pop(context);
// // //                         Navigator.push(
// // //                           context,
// // //                           MaterialPageRoute(
// // //                             builder: (_) => SampleDesignFilesPage(
// // //                               project: widget.project,
// // //                               organization: widget.organization,
// // //                               userRole: widget.userRole,
// // //                               siteMeasurementCompleted:
// // //                                   currentState?.siteMeasurementCompleted ??
// // //                                   false,
// // //                             ),
// // //                           ),
// // //                         );
// // //                       },
// // //                     ),
// // //                     _buildStageNavItem(
// // //                       context,
// // //                       responsive,
// // //                       'Work Schedule',
// // //                       Icons.schedule,
// // //                       'workschedule',
// // //                       _stageState?.workScheduleCompleted ?? false,
// // //                       _stageState?.sampleDesignCompleted ?? false,
// // //                       () {
// // //                         final currentState = ProjectStageBloc.getCurrentState(
// // //                           widget.project.id,
// // //                         );
// // //                         Navigator.pop(context);
// // //                         Navigator.push(
// // //                           context,
// // //                           MaterialPageRoute(
// // //                             builder: (_) => WorkScheduleOverviewPage(
// // //                               project: widget.project,
// // //                               organization: widget.organization,
// // //                               userRole: widget.userRole,
// // //                               sampleDesignCompleted:
// // //                                   currentState?.sampleDesignCompleted ?? false,
// // //                             ),
// // //                           ),
// // //                         );
// // //                       },
// // //                     ),
// // //                     _buildStageNavItem(
// // //                       context,
// // //                       responsive,
// // //                       'Technical Consultant',
// // //                       Icons.engineering,
// // //                       'technicalconsultation',
// // //                       true,
// // //                       true,
// // //                       () {
// // //                         Navigator.pop(context);
// // //                         Navigator.push(
// // //                           context,
// // //                           MaterialPageRoute(
// // //                             builder: (_) => TechnicalConsultationPage(
// // //                               project: widget.project,
// // //                               organization: widget.organization,
// // //                               userRole: widget.userRole,
// // //                             ),
// // //                           ),
// // //                         );
// // //                       },
// // //                     ),

// // //                     _buildStageNavItem(
// // //                       context,
// // //                       responsive,
// // //                       'Payment Stage',
// // //                       Icons.payment,
// // //                       'payment',
// // //                       true,
// // //                       true,
// // //                       () {
// // //                         // final currentState = ProjectStageBloc.getCurrentState(widget.project.id);
// // //                         // if (currentState?.techConsultationCompleted != true) {
// // //                         //   Navigator.pop(context);
// // //                         //   ToastHelper.showError('Please complete Technical Consultation first');
// // //                         //   return;
// // //                         // }
// // //                         Navigator.pop(context);
// // //                         Navigator.push(
// // //                           context,
// // //                           MaterialPageRoute(
// // //                             builder: (_) => PaymentPage(
// // //                               project: widget.project,
// // //                               organization: widget.organization,
// // //                               userRole: widget.userRole,
// // //                             ),
// // //                           ),
// // //                         );
// // //                       },
// // //                     ),
// // //                     _buildStageNavItem(
// // //                       context,
// // //                       responsive,
// // //                       'Modular Units',
// // //                       Icons.view_module,
// // //                       'modularunits',
// // //                       true,
// // //                       true,
// // //                       () {
// // //                         Navigator.pop(context);
// // //                         Navigator.push(
// // //                           context,
// // //                           MaterialPageRoute(
// // //                             builder: (_) => ModularUnitsPage(
// // //                               project: widget.project,
// // //                               organization: widget.organization,
// // //                               userRole: widget.userRole,
// // //                             ),
// // //                           ),
// // //                         );
// // //                       },
// // //                     ),
// // //                     _buildStageNavItem(
// // //                       context,
// // //                       responsive,
// // //                       'Ordering Material',
// // //                       Icons.shopping_cart,
// // //                       'orderingmaterial',
// // //                       _stageState?.orderingMaterialCompleted ?? false,
// // //                       true,
// // //                       () {
// // //                         Navigator.pop(context);
// // //                         Navigator.push(
// // //                           context,
// // //                           MaterialPageRoute(
// // //                             builder: (_) => OrderMaterialPage(
// // //                               project: widget.project,
// // //                               organization: widget.organization,
// // //                               userRole: widget.userRole,
// // //                               paymentCompleted: true,
// // //                             ),
// // //                           ),
// // //                         );
// // //                       },
// // //                     ),

// // //                     _buildStageNavItem(
// // //                       context,
// // //                       responsive,
// // //                       'Material Arrival',
// // //                       Icons.local_shipping,
// // //                       'materialarrival',
// // //                       _stageState?.materialArrivalCompleted ?? false,
// // //                       true,
// // //                       () {
// // //                         Navigator.pop(context);
// // //                         Navigator.push(
// // //                           context,
// // //                           MaterialPageRoute(
// // //                             builder: (_) => MaterialCheckPage(
// // //                               project: widget.project,
// // //                               organization: widget.organization,
// // //                               userRole: widget.userRole,
// // //                               ordermaterailCompleted: true,
// // //                             ),
// // //                           ),
// // //                         );
// // //                       },
// // //                     ),
// // //                     _buildStageNavItem(
// // //                       context,
// // //                       responsive,
// // //                       'Installation & Execution',
// // //                       Icons.view_module,
// // //                       'installationpage',
// // //                       _stageState?.installationCompleted ?? false,
// // //                       true,
// // //                       () {
// // //                         Navigator.pop(context);
// // //                         Navigator.push(
// // //                           context,
// // //                           MaterialPageRoute(
// // //                             builder: (_) => InstallationPage(
// // //                               project: widget.project,
// // //                               organization: widget.organization,
// // //                               userRole: widget.userRole,
// // //                             ),
// // //                           ),
// // //                         );
// // //                       },
// // //                     ),
// // //                     _buildStageNavItem(
// // //                       context,
// // //                       responsive,
// // //                       'Quality Check',
// // //                       Icons.check_circle,
// // //                       'qualityCheck',
// // //                       true,
// // //                       true,
// // //                       () {
// // //                         Navigator.pop(context);
// // //                         Navigator.push(
// // //                           context,
// // //                           MaterialPageRoute(
// // //                             builder: (_) => QualityCheckOverviewPage(
// // //                               project: widget.project,
// // //                               organization: widget.organization,
// // //                               userRole: widget.userRole,
// // //                             ),
// // //                           ),
// // //                         );
// // //                       },
// // //                     ),
// // //                     _buildStageNavItem(
// // //                       context,
// // //                       responsive,
// // //                       'Cleaning And Sanitation',
// // //                       Icons.cleaning_services_outlined,
// // //                       'cleaning',
// // //                       _stageState?.CleaningCompleted ?? false,
// // //                       _stageState?.QualityCheckCompleted ?? false,
// // //                       () {
// // //                         final currentState = ProjectStageBloc.getCurrentState(
// // //                           widget.project.id,
// // //                         );

// // //                         Navigator.pop(context);
// // //                         Navigator.push(
// // //                           context,
// // //                           MaterialPageRoute(
// // //                             builder: (_) => CleaningOverviewPage(
// // //                               project: widget.project,
// // //                               organization: widget.organization,
// // //                               userRole: widget.userRole,
// // //                             ),
// // //                           ),
// // //                         );
// // //                       },
// // //                     ),
// // //                     _buildStageNavItem(
// // //                       context,
// // //                       responsive,
// // //                       'Project Delivery',
// // //                       Icons.production_quantity_limits_sharp,
// // //                       'project',
// // //                       _stageState?.productDeliveryCompleted ?? false,
// // //                       _stageState?.CleaningCompleted ?? false,
// // //                       () {
// // //                         final currentState = ProjectStageBloc.getCurrentState(
// // //                           widget.project.id,
// // //                         );

// // //                         Navigator.pop(context);
// // //                         Navigator.push(
// // //                           context,
// // //                           MaterialPageRoute(
// // //                             builder: (_) => ProjectDeliveryPage(
// // //                               project: widget.project,

// // //                               userRole: widget.userRole,
// // //                               organizationId: widget.organization,
// // //                             ),
// // //                           ),
// // //                         );
// // //                       },
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ),
// // //               const Divider(height: 1),

// // //               // Ticket Icon Button - Available for all user roles
// // //               // TicketIconWidget(
// // //               //   organizationId: widget.organization.id,
// // //               //   organization: widget.organization,
// // //               //   userRole: widget.userRole,
// // //               //   project: widget.project,
// // //               // ),
// // //               Row(
// // //                 children: [
// // //                   Expanded(
// // //                     child: TicketIconWidget(
// // //                       organizationId: widget.organization.id,
// // //                       organization: widget.organization,
// // //                       userRole: widget.userRole,
// // //                       project: widget.project,
// // //                       //
// // //                     ),
// // //                   ),
// // //                   Expanded(
// // //                     child: TextButton(
// // //                       onPressed: () {
// // //                         Navigator.pop(context);
// // //                         Navigator.push(
// // //                           context,
// // //                           MaterialPageRoute(
// // //                             builder: (_) => PrivacyPolicyPage(),
// // //                           ),
// // //                         );
// // //                       },
// // //                       child: const Text(
// // //                         'Privacy Policy',
// // //                         style: TextStyle(color: Colors.blue),
// // //                       ),
// // //                     ),
// // //                   ),
// // //                 ],
// // //               ),
// // //               const Divider(height: 1),

// // //               // Notification Button

// // //               // const Expanded(
// // //               //   child: NotificationIconWidget(),
// // //               // ),
// // //               // const Divider(height: 1),

// // //               // Logout Button
// // //               Row(
// // //                 children: [
// // //                   Expanded(
// // //                     child: LogoutButtonWidget(
// // //                       showAsListTile: true,
// // //                       label: 'Logout',
// // //                       icon: Icons.logout,
// // //                       iconColor: Colors.red,
// // //                       textColor: Colors.red,
// // //                       title: '',
// // //                     ),
// // //                   ),
// // //                   Expanded(
// // //                     child: TextButton(
// // //                       onPressed: () {
// // //                         Navigator.push(
// // //                           context,
// // //                           MaterialPageRoute(
// // //                             builder: (_) => AccountDataDeletionPage(
// // //                               organization: widget.organization,
// // //                               project: widget.project,
// // //                               userRole: widget.userRole,
// // //                               drawerType: 'project_detail',
// // //                             ),
// // //                           ),
// // //                         );
// // //                       },
// // //                       child: Text(
// // //                         'Delete Account',
// // //                         style: TextStyle(color: Colors.red),
// // //                       ),
// // //                     ),
// // //                   ),
// // //                 ],
// // //               ),
// // //             ],
// // //           ),
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   Widget _buildHeader(ResponsiveHelper responsive) {
// // //     return Container(
// // //       padding: EdgeInsets.all(responsive.getSpacing(16)),
// // //       color: Colors.white,
// // //       child: Column(
// // //         children: [
// // //           Row(
// // //             children: [
// // //               Container(
// // //                 width: responsive.getIconContainerSize(48),
// // //                 height: responsive.getIconContainerSize(48),
// // //                 decoration: BoxDecoration(
// // //                   borderRadius: BorderRadius.circular(8),
// // //                 ),
// // //                 child: ClipRRect(
// // //                   borderRadius: BorderRadius.circular(8),
// // //                   child: Image.asset(
// // //                     'assets/icons/app_icon.png',
// // //                     width: responsive.getIconContainerSize(48),
// // //                     height: responsive.getIconContainerSize(48),
// // //                     fit: BoxFit.cover,
// // //                   ),
// // //                 ),
// // //               ),
// // //               SizedBox(width: responsive.getSpacing(12)),
// // //               Expanded(
// // //                 child: Column(
// // //                   crossAxisAlignment: CrossAxisAlignment.start,
// // //                   children: [
// // //                     TextButton(
// // //                       onPressed: () {
// // //                         Navigator.push(
// // //                           context,
// // //                           MaterialPageRoute(
// // //                             builder: (_) => ProjectsPage(
// // //                               organization: widget.organization,
// // //                               userRole: widget.userRole,
// // //                             ),
// // //                           ),
// // //                         );
// // //                       },
// // //                       child: Text(
// // //                         widget.project.name,
// // //                         style: TextStyle(
// // //                           fontSize: responsive.getFontSize(20),
// // //                           color: const Color(0xFF666666),
// // //                         ),
// // //                         overflow: TextOverflow.ellipsis,
// // //                       ),
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ),
// // //               SizedBox(width: responsive.getSpacing(16)),
// // //               const Expanded(child: NotificationIconWidget()),
// // //             ],
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   Widget _buildNavItem(
// // //     BuildContext context,
// // //     ResponsiveHelper responsive,
// // //     String title,
// // //     IconData icon,
// // //     VoidCallback onTap,
// // //   ) {
// // //     return Container(
// // //       color: Colors.transparent,
// // //       child: ListTile(
// // //         contentPadding: EdgeInsets.symmetric(
// // //           horizontal: responsive.getSpacing(20),
// // //           vertical: responsive.getSpacing(4),
// // //         ),
// // //         leading: Icon(
// // //           icon,
// // //           size: responsive.getIconSize(24),
// // //           color: const Color(0xFF666666),
// // //         ),
// // //         title: Text(
// // //           title,
// // //           style: TextStyle(
// // //             fontSize: responsive.getFontSize(15),
// // //             fontWeight: FontWeight.w500,
// // //             color: const Color(0xFF333333),
// // //           ),
// // //         ),
// // //         trailing: Icon(
// // //           Icons.chevron_right,
// // //           size: responsive.getIconSize(20),
// // //           color: const Color(0xFF999999),
// // //         ),
// // //         onTap: onTap,
// // //       ),
// // //     );
// // //   }

// // //   Widget _buildStageNavItem(
// // //     BuildContext context,
// // //     ResponsiveHelper responsive,
// // //     String title,
// // //     IconData icon,
// // //     String stageName,
// // //     bool isCompleted,
// // //     bool canStart,
// // //     VoidCallback onTap,
// // //   ) {
// // //     // Check if stage is actually completed based on completedAt field
// // //     bool actuallyCompleted = isCompleted;

// // //     return Container(
// // //       margin: EdgeInsets.symmetric(
// // //         horizontal: responsive.getSpacing(12),
// // //         vertical: responsive.getSpacing(4),
// // //       ),

// // //       child: Column(
// // //         children: [
// // //           ListTile(
// // //             contentPadding: EdgeInsets.symmetric(
// // //               horizontal: responsive.getSpacing(16),
// // //               vertical: responsive.getSpacing(8),
// // //             ),
// // //             leading: Icon(
// // //               icon,
// // //               size: responsive.getIconSize(24),
// // //               // color: actuallyCompleted ? const Color(0xFF10B981) : const Color(0xFF666666),
// // //             ),
// // //             title: Text(
// // //               title,
// // //               style: TextStyle(
// // //                 fontSize: responsive.getFontSize(15),
// // //                 fontWeight: FontWeight.w500,
// // //                 // color: actuallyCompleted ? const Color(0xFF10B981) : const Color(0xFF333333),
// // //               ),
// // //             ),

// // //             onTap: onTap,
// // //           ),
// // //           Padding(
// // //             padding: EdgeInsets.fromLTRB(
// // //               responsive.getSpacing(16),
// // //               0,
// // //               responsive.getSpacing(16),
// // //               responsive.getSpacing(12),
// // //             ),
// // //             // child: StageTimingWidget(
// // //             //   projectId: widget.project.id,
// // //             //   stageName: stageName,
// // //             //   isCompleted: actuallyCompleted,
// // //             //   canStart: canStart,
// // //             // ),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }
// // // }
// // import 'package:flutter/material.dart';
// // import 'package:flutter_bloc/flutter_bloc.dart';

// // import 'package:vertical_living/views/invite_workers.dart';
// // import 'package:vertical_living/views/project/installation_page.dart';
// // import 'package:vertical_living/views/project/inventory.dart';
// // import 'package:vertical_living/views/project/material_check.dart';
// // import 'package:vertical_living/views/project/order_material.dart';
// // import 'package:vertical_living/views/project/project_delivery.dart';
// // import 'package:vertical_living/views/project/projects_page.dart';

// // import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
// // import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
// // import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
// // import 'package:vertical_living/models/organization.dart';
// // import 'package:vertical_living/models/project.dart';
// // import 'package:vertical_living/models/project_stage_state.dart';
// // import 'package:vertical_living/models/user_role.dart';
// // import 'package:vertical_living/utils/responsive_helper.dart';
// // import 'package:vertical_living/utils/toast_helper.dart';
// // import 'package:vertical_living/views/client/invite_clients.dart';
// // import 'package:vertical_living/views/project/Quality_check_page.dart';
// // import 'package:vertical_living/views/project/cleaning_sanitation.dart';
// // import 'package:vertical_living/views/project/modular_units_page.dart';
// // import 'package:vertical_living/views/project/payment_page.dart';
// // import 'package:vertical_living/views/project/prerequisites_page.dart';
// // import 'package:vertical_living/views/project/reference_designs_page.dart';
// // import 'package:vertical_living/widgets/logout_widget.dart';
// // import 'package:vertical_living/widgets/stage_timing_widget.dart';
// // import 'package:vertical_living/widgets/ticket_icon_widget.dart';
// // import 'package:vertical_living/theme/app_colors.dart';

// // import '../views/profile/account_data_deletion_page.dart';
// // import '../views/profile/privacy_policy_page.dart';
// // import '../views/project/client_requirments.dart';
// // import '../views/project/sample_design_file_page.dart';
// // import '../views/project/site_measurement_page.dart';
// // import '../views/project/technical_consultation_page.dart';
// // import '../views/schedule/work_schedule_overview_page.dart';
// // import 'notification_icon_widget.dart';

// // class ProjectDetailPageDrawer extends StatefulWidget {
// //   final Project project;
// //   final Organization organization;
// //   final UserRole userRole;

// //   const ProjectDetailPageDrawer({
// //     Key? key,
// //     required this.project,
// //     required this.organization,
// //     required this.userRole,
// //   }) : super(key: key);

// //   @override
// //   State<ProjectDetailPageDrawer> createState() =>
// //       _ProjectDetailPageDrawerState();
// // }

// // class _ProjectDetailPageDrawerState extends State<ProjectDetailPageDrawer> {
// //   ProjectStageState? _stageState;

// //   // Total stage count for progress bar
// //   static const int _totalStages = 13;

// //   int get _completedStages {
// //     if (_stageState == null) return 0;
// //     int count = 0;
// //     if (_stageState!.prerequisitesCompleted) count++;
// //     if (_stageState!.clientRequirementsCompleted) count++;
// //     if (_stageState!.siteMeasurementCompleted) count++;
// //     if (_stageState!.sampleDesignCompleted) count++;
// //     if (_stageState!.workScheduleCompleted) count++;
// //     if (_stageState!.orderingMaterialCompleted) count++;
// //     if (_stageState!.materialArrivalCompleted) count++;
// //     if (_stageState!.installationCompleted) count++;
// //     if (_stageState!.QualityCheckCompleted) count++;
// //     if (_stageState!.CleaningCompleted) count++;
// //     if (_stageState!.productDeliveryCompleted) count++;
// //     return count;
// //   }

// //   @override
// //   void initState() {
// //     super.initState();
// //     _stageState = ProjectStageBloc.getCurrentState(widget.project.id);
// //     context.read<ProjectStageBloc>().add(LoadProjectStage(widget.project.id));
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     final r = ResponsiveHelper(context);

// //     return BlocListener<ProjectStageBloc, ProjectStageBlocState>(
// //       listener: (context, state) {
// //         if (state is ProjectStageLoaded) {
// //           setState(() => _stageState = state.stageState);
// //         }
// //       },
// //       child: Drawer(
// //         backgroundColor: Colors.white,
// //         shape: const RoundedRectangleBorder(
// //           borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
// //         ),
// //         child: SafeArea(
// //           child: Column(
// //             children: [
// //               _buildHeader(r),
// //               Expanded(
// //                 child: ListView(
// //                   padding: EdgeInsets.zero,
// //                   children: [
// //                     // ── GENERAL section ───────────────────────────────────
// //                     _sectionHeader('General', 3, r),
// //                     _buildNavItem(
// //                       context,
// //                       r,
// //                       'Inventory',
// //                       Icons.inventory_2_outlined,
// //                       isGeneral: true,
// //                       onTap: () {
// //                         Navigator.pop(context);
// //                         Navigator.push(
// //                           context,
// //                           MaterialPageRoute(
// //                             builder: (_) => InventoryPage(
// //                               project: widget.project,
// //                               organization: widget.organization,
// //                               userRole: widget.userRole,
// //                             ),
// //                           ),
// //                         );
// //                       },
// //                     ),
// //                     _buildNavItem(
// //                       context,
// //                       r,
// //                       'Invite Workers',
// //                       Icons.people_outline,
// //                       isGeneral: true,
// //                       onTap: () {
// //                         Navigator.pop(context);
// //                         Navigator.push(
// //                           context,
// //                           MaterialPageRoute(
// //                             builder: (_) => InviteWorkersPage(
// //                               project: widget.project,
// //                               organization: widget.organization,
// //                               userRole: widget.userRole,
// //                             ),
// //                           ),
// //                         );
// //                       },
// //                     ),
// //                     _buildNavItem(
// //                       context,
// //                       r,
// //                       'Invite Client',
// //                       Icons.person_add_alt_outlined,
// //                       isGeneral: true,
// //                       onTap: () {
// //                         Navigator.pop(context);
// //                         Navigator.push(
// //                           context,
// //                           MaterialPageRoute(
// //                             builder: (_) => InviteClientsPage(
// //                               project: widget.project,
// //                               organization: widget.organization,
// //                               userRole: widget.userRole,
// //                             ),
// //                           ),
// //                         );
// //                       },
// //                     ),

// //                     SizedBox(height: r.getSpacing(4)),

// //                     // ── PROJECT STAGES section ────────────────────────────
// //                     _sectionHeader('Project Stages', _totalStages, r),
// //                     _buildStageNavItem(
// //                       context,
// //                       r,
// //                       'Prerequisites',
// //                       Icons.checklist_outlined,
// //                       onTap: () {
// //                         Navigator.pop(context);
// //                         Navigator.push(
// //                           context,
// //                           MaterialPageRoute(
// //                             builder: (_) => ProjectPrerequisitesPage(
// //                               project: widget.project,
// //                               organization: widget.organization,
// //                               userRole: widget.userRole,
// //                               stageState: _stageState,
// //                             ),
// //                           ),
// //                         );
// //                       },
// //                     ),
// //                     _buildStageNavItem(
// //                       context,
// //                       r,
// //                       'Requirement Form',
// //                       Icons.assignment_outlined,
// //                       onTap: () {
// //                         Navigator.pop(context);
// //                         Navigator.push(
// //                           context,
// //                           MaterialPageRoute(
// //                             builder: (_) => ClientRequirementPage(
// //                               project: widget.project,
// //                               organization: widget.organization,
// //                               userRole: widget.userRole,
// //                             ),
// //                           ),
// //                         );
// //                       },
// //                     ),
// //                     _buildStageNavItem(
// //                       context,
// //                       r,
// //                       'Site Measurement',
// //                       Icons.straighten_outlined,
// //                       onTap: () {
// //                         Navigator.pop(context);
// //                         Navigator.push(
// //                           context,
// //                           MaterialPageRoute(
// //                             builder: (_) => SiteMeasurementPage(
// //                               project: widget.project,
// //                               organization: widget.organization,
// //                               userRole: widget.userRole,
// //                             ),
// //                           ),
// //                         );
// //                       },
// //                     ),
// //                     _buildStageNavItem(
// //                       context,
// //                       r,
// //                       'Sample Designs',
// //                       Icons.design_services_outlined,
// //                       onTap: () {
// //                         final currentState = ProjectStageBloc.getCurrentState(
// //                           widget.project.id,
// //                         );
// //                         Navigator.pop(context);
// //                         Navigator.push(
// //                           context,
// //                           MaterialPageRoute(
// //                             builder: (_) => SampleDesignFilesPage(
// //                               project: widget.project,
// //                               organization: widget.organization,
// //                               userRole: widget.userRole,
// //                               siteMeasurementCompleted:
// //                                   currentState?.siteMeasurementCompleted ??
// //                                   false,
// //                             ),
// //                           ),
// //                         );
// //                       },
// //                     ),
// //                     _buildStageNavItem(
// //                       context,
// //                       r,
// //                       'Work Schedule',
// //                       Icons.schedule_outlined,
// //                       onTap: () {
// //                         final currentState = ProjectStageBloc.getCurrentState(
// //                           widget.project.id,
// //                         );
// //                         Navigator.pop(context);
// //                         Navigator.push(
// //                           context,
// //                           MaterialPageRoute(
// //                             builder: (_) => WorkScheduleOverviewPage(
// //                               project: widget.project,
// //                               organization: widget.organization,
// //                               userRole: widget.userRole,
// //                               sampleDesignCompleted:
// //                                   currentState?.sampleDesignCompleted ?? false,
// //                             ),
// //                           ),
// //                         );
// //                       },
// //                     ),
// //                     _buildStageNavItem(
// //                       context,
// //                       r,
// //                       'Technical Consultant',
// //                       Icons.engineering_outlined,
// //                       onTap: () {
// //                         Navigator.pop(context);
// //                         Navigator.push(
// //                           context,
// //                           MaterialPageRoute(
// //                             builder: (_) => TechnicalConsultationPage(
// //                               project: widget.project,
// //                               organization: widget.organization,
// //                               userRole: widget.userRole,
// //                             ),
// //                           ),
// //                         );
// //                       },
// //                     ),
// //                     _buildStageNavItem(
// //                       context,
// //                       r,
// //                       'Payment Stage',
// //                       Icons.payment_outlined,
// //                       onTap: () {
// //                         Navigator.pop(context);
// //                         Navigator.push(
// //                           context,
// //                           MaterialPageRoute(
// //                             builder: (_) => PaymentPage(
// //                               project: widget.project,
// //                               organization: widget.organization,
// //                               userRole: widget.userRole,
// //                             ),
// //                           ),
// //                         );
// //                       },
// //                     ),
// //                     _buildStageNavItem(
// //                       context,
// //                       r,
// //                       'Modular Units',
// //                       Icons.view_module_outlined,
// //                       onTap: () {
// //                         Navigator.pop(context);
// //                         Navigator.push(
// //                           context,
// //                           MaterialPageRoute(
// //                             builder: (_) => ModularUnitsPage(
// //                               project: widget.project,
// //                               organization: widget.organization,
// //                               userRole: widget.userRole,
// //                             ),
// //                           ),
// //                         );
// //                       },
// //                     ),
// //                     _buildStageNavItem(
// //                       context,
// //                       r,
// //                       'Ordering Material',
// //                       Icons.shopping_cart_outlined,
// //                       onTap: () {
// //                         Navigator.pop(context);
// //                         Navigator.push(
// //                           context,
// //                           MaterialPageRoute(
// //                             builder: (_) => OrderMaterialPage(
// //                               project: widget.project,
// //                               organization: widget.organization,
// //                               userRole: widget.userRole,
// //                               paymentCompleted: true,
// //                             ),
// //                           ),
// //                         );
// //                       },
// //                     ),
// //                     _buildStageNavItem(
// //                       context,
// //                       r,
// //                       'Material Arrival',
// //                       Icons.local_shipping_outlined,
// //                       onTap: () {
// //                         Navigator.pop(context);
// //                         Navigator.push(
// //                           context,
// //                           MaterialPageRoute(
// //                             builder: (_) => MaterialCheckPage(
// //                               project: widget.project,
// //                               organization: widget.organization,
// //                               userRole: widget.userRole,
// //                               ordermaterailCompleted: true,
// //                             ),
// //                           ),
// //                         );
// //                       },
// //                     ),
// //                     _buildStageNavItem(
// //                       context,
// //                       r,
// //                       'Installation & Execution',
// //                       Icons.construction_outlined,
// //                       onTap: () {
// //                         Navigator.pop(context);
// //                         Navigator.push(
// //                           context,
// //                           MaterialPageRoute(
// //                             builder: (_) => InstallationPage(
// //                               project: widget.project,
// //                               organization: widget.organization,
// //                               userRole: widget.userRole,
// //                             ),
// //                           ),
// //                         );
// //                       },
// //                     ),
// //                     _buildStageNavItem(
// //                       context,
// //                       r,
// //                       'Quality Check',
// //                       Icons.verified_outlined,
// //                       onTap: () {
// //                         Navigator.pop(context);
// //                         Navigator.push(
// //                           context,
// //                           MaterialPageRoute(
// //                             builder: (_) => QualityCheckOverviewPage(
// //                               project: widget.project,
// //                               organization: widget.organization,
// //                               userRole: widget.userRole,
// //                             ),
// //                           ),
// //                         );
// //                       },
// //                     ),
// //                     _buildStageNavItem(
// //                       context,
// //                       r,
// //                       'Cleaning & Sanitation',
// //                       Icons.cleaning_services_outlined,
// //                       onTap: () {
// //                         Navigator.pop(context);
// //                         Navigator.push(
// //                           context,
// //                           MaterialPageRoute(
// //                             builder: (_) => CleaningOverviewPage(
// //                               project: widget.project,
// //                               organization: widget.organization,
// //                               userRole: widget.userRole,
// //                             ),
// //                           ),
// //                         );
// //                       },
// //                     ),
// //                     _buildStageNavItem(
// //                       context,
// //                       r,
// //                       'Project Delivery',
// //                       Icons.local_shipping_outlined,
// //                       onTap: () {
// //                         Navigator.pop(context);
// //                         Navigator.push(
// //                           context,
// //                           MaterialPageRoute(
// //                             builder: (_) => ProjectDeliveryPage(
// //                               project: widget.project,
// //                               userRole: widget.userRole,
// //                               organizationId: widget.organization,
// //                             ),
// //                           ),
// //                         );
// //                       },
// //                     ),
// //                     const SizedBox(height: 16),
// //                   ],
// //                 ),
// //               ),

// //               // ── Footer ────────────────────────────────────────────────
// //               _buildFooter(r),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   // ── Header with gradient + progress ──────────────────────────────────────

// //   Widget _buildHeader(ResponsiveHelper r) {
// //     final completed = _completedStages;
// //     final progress = _totalStages > 0 ? completed / _totalStages : 0.0;

// //     return Container(
// //       decoration: const BoxDecoration(
// //         gradient: AppColors.gradient,
// //         borderRadius: BorderRadius.only(bottomRight: Radius.circular(24)),
// //       ),
// //       padding: EdgeInsets.fromLTRB(
// //         r.getSpacing(16),
// //         r.getSpacing(20),
// //         r.getSpacing(16),
// //         r.getSpacing(16),
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           // App icon + project name + notification
// //           Row(
// //             children: [
// //               // App icon
// //               Container(
// //                 width: r.getIconContainerSize(42),
// //                 height: r.getIconContainerSize(42),
// //                 decoration: BoxDecoration(
// //                   color: Colors.white.withOpacity(0.2),
// //                   borderRadius: BorderRadius.circular(12),
// //                   border: Border.all(color: Colors.white.withOpacity(0.3)),
// //                 ),
// //                 child: ClipRRect(
// //                   borderRadius: BorderRadius.circular(11),
// //                   child: Image.asset(
// //                     'assets/icons/app_icon.png',
// //                     fit: BoxFit.cover,
// //                   ),
// //                 ),
// //               ),
// //               SizedBox(width: r.getSpacing(12)),
// //               Expanded(
// //                 child: GestureDetector(
// //                   onTap: () => Navigator.push(
// //                     context,
// //                     MaterialPageRoute(
// //                       builder: (_) => ProjectsPage(
// //                         organization: widget.organization,
// //                         userRole: widget.userRole,
// //                       ),
// //                     ),
// //                   ),
// //                   child: Column(
// //                     crossAxisAlignment: CrossAxisAlignment.start,
// //                     children: [
// //                       Text(
// //                         widget.project.name,
// //                         style: TextStyle(
// //                           fontFamily: 'Poppins',
// //                           fontSize: r.getFontSize(15),
// //                           fontWeight: FontWeight.w600,
// //                           color: Colors.white,
// //                         ),
// //                         overflow: TextOverflow.ellipsis,
// //                       ),
// //                       Text(
// //                         'Project workspace',
// //                         style: TextStyle(
// //                           fontFamily: 'Poppins',
// //                           fontSize: r.getFontSize(10),
// //                           color: Colors.white.withOpacity(0.65),
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //               ),
// //               const NotificationIconWidget(),
// //             ],
// //           ),

// //           SizedBox(height: r.getSpacing(16)),

// //           // Progress section
// //           Row(
// //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //             children: [
// //               Text(
// //                 '$completed of $_totalStages stages done',
// //                 style: TextStyle(
// //                   fontFamily: 'Poppins',
// //                   fontSize: r.getFontSize(11),
// //                   color: Colors.white.withOpacity(0.85),
// //                   fontWeight: FontWeight.w500,
// //                 ),
// //               ),
// //               Container(
// //                 padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
// //                 decoration: BoxDecoration(
// //                   color: Colors.white.withOpacity(0.2),
// //                   borderRadius: BorderRadius.circular(20),
// //                 ),
// //                 child: Text(
// //                   '${(progress * 100).toInt()}%',
// //                   style: TextStyle(
// //                     fontFamily: 'Poppins',
// //                     fontSize: r.getFontSize(10),
// //                     color: Colors.white,
// //                     fontWeight: FontWeight.w600,
// //                   ),
// //                 ),
// //               ),
// //             ],
// //           ),
// //           SizedBox(height: r.getSpacing(8)),

// //           // Progress bar
// //           ClipRRect(
// //             borderRadius: BorderRadius.circular(6),
// //             child: LinearProgressIndicator(
// //               value: progress,
// //               minHeight: 6,
// //               backgroundColor: Colors.white.withOpacity(0.2),
// //               valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
// //             ),
// //           ),
// //           SizedBox(height: r.getSpacing(4)),
// //           Text(
// //             '${_totalStages - completed} stages remaining',
// //             style: TextStyle(
// //               fontFamily: 'Poppins',
// //               fontSize: r.getFontSize(9),
// //               color: Colors.white.withOpacity(0.55),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   // ── Section header ────────────────────────────────────────────────────────

// //   Widget _sectionHeader(String title, int count, ResponsiveHelper r) {
// //     return Padding(
// //       padding: EdgeInsets.fromLTRB(
// //         r.getSpacing(16),
// //         r.getSpacing(14),
// //         r.getSpacing(16),
// //         r.getSpacing(6),
// //       ),
// //       child: Row(
// //         children: [
// //           Text(
// //             title.toUpperCase(),
// //             style: TextStyle(
// //               fontFamily: 'Poppins',
// //               fontSize: r.getFontSize(10),
// //               fontWeight: FontWeight.w600,
// //               color: AppColors.textMuted,
// //               letterSpacing: 0.8,
// //             ),
// //           ),
// //           const Spacer(),
// //           Container(
// //             padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
// //             decoration: BoxDecoration(
// //               color: AppColors.accentBlue.withOpacity(0.1),
// //               borderRadius: BorderRadius.circular(20),
// //             ),
// //             child: Text(
// //               '$count',
// //               style: TextStyle(
// //                 fontFamily: 'Poppins',
// //                 fontSize: r.getFontSize(10),
// //                 fontWeight: FontWeight.w600,
// //                 color: AppColors.accentBlue,
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   // ── General nav item (gradient icon) ─────────────────────────────────────

// //   Widget _buildNavItem(
// //     BuildContext context,
// //     ResponsiveHelper r,
// //     String title,
// //     IconData icon, {
// //     bool isGeneral = false,
// //     required VoidCallback onTap,
// //   }) {
// //     return Padding(
// //       padding: EdgeInsets.symmetric(
// //         horizontal: r.getSpacing(12),
// //         vertical: r.getSpacing(2),
// //       ),
// //       child: Material(
// //         color: Colors.transparent,
// //         child: InkWell(
// //           onTap: onTap,
// //           borderRadius: BorderRadius.circular(12),
// //           child: Container(
// //             padding: EdgeInsets.symmetric(
// //               horizontal: r.getSpacing(10),
// //               vertical: r.getSpacing(10),
// //             ),
// //             decoration: BoxDecoration(
// //               color: AppColors.bgItem,
// //               borderRadius: BorderRadius.circular(12),
// //               border: Border.all(color: AppColors.accentBlue.withOpacity(0.12)),
// //             ),
// //             child: Row(
// //               children: [
// //                 // Gradient icon box
// //                 Container(
// //                   width: r.getIconContainerSize(34),
// //                   height: r.getIconContainerSize(34),
// //                   decoration: BoxDecoration(
// //                     gradient: AppColors.gradient,
// //                     borderRadius: BorderRadius.circular(9),
// //                   ),
// //                   child: Icon(
// //                     icon,
// //                     color: Colors.white,
// //                     size: r.getIconSize(17),
// //                   ),
// //                 ),
// //                 SizedBox(width: r.getSpacing(12)),
// //                 Expanded(
// //                   child: Text(
// //                     title,
// //                     style: TextStyle(
// //                       fontFamily: 'Poppins',
// //                       fontSize: r.getFontSize(13),
// //                       fontWeight: FontWeight.w600,
// //                       color: AppColors.textPrimary,
// //                     ),
// //                   ),
// //                 ),
// //                 Icon(
// //                   Icons.chevron_right_rounded,
// //                   size: r.getIconSize(18),
// //                   color: AppColors.accentBlue.withOpacity(0.6),
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   // ── Stage nav item (subtle, plain icon) ───────────────────────────────────

// //   Widget _buildStageNavItem(
// //     BuildContext context,
// //     ResponsiveHelper r,
// //     String title,
// //     IconData icon, {
// //     required VoidCallback onTap,
// //   }) {
// //     return Padding(
// //       padding: EdgeInsets.symmetric(
// //         horizontal: r.getSpacing(12),
// //         vertical: r.getSpacing(2),
// //       ),
// //       child: Material(
// //         color: Colors.transparent,
// //         child: InkWell(
// //           onTap: onTap,
// //           borderRadius: BorderRadius.circular(10),
// //           child: Padding(
// //             padding: EdgeInsets.symmetric(
// //               horizontal: r.getSpacing(10),
// //               vertical: r.getSpacing(9),
// //             ),
// //             child: Row(
// //               children: [
// //                 // Plain muted icon box
// //                 Container(
// //                   width: r.getIconContainerSize(30),
// //                   height: r.getIconContainerSize(30),
// //                   decoration: BoxDecoration(
// //                     color: AppColors.bgCard,
// //                     borderRadius: BorderRadius.circular(8),
// //                     border: Border.all(
// //                       color: AppColors.borderColor.withOpacity(0.2),
// //                     ),
// //                   ),
// //                   child: Icon(
// //                     icon,
// //                     color: AppColors.textSecond,
// //                     size: r.getIconSize(15),
// //                   ),
// //                 ),
// //                 SizedBox(width: r.getSpacing(12)),
// //                 Expanded(
// //                   child: Text(
// //                     title,
// //                     style: TextStyle(
// //                       fontFamily: 'Poppins',
// //                       fontSize: r.getFontSize(13),
// //                       fontWeight: FontWeight.w400,
// //                       color: AppColors.textPrimary,
// //                     ),
// //                     overflow: TextOverflow.ellipsis,
// //                   ),
// //                 ),
// //                 Icon(
// //                   Icons.chevron_right_rounded,
// //                   size: r.getIconSize(16),
// //                   color: AppColors.borderColor.withOpacity(0.5),
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   // ── Footer ────────────────────────────────────────────────────────────────
// //   Widget _buildFooter(ResponsiveHelper r) {
// //     return Container(
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         border: Border(
// //           top: BorderSide(
// //             color: AppColors.borderColor.withOpacity(0.15),
// //             width: 1,
// //           ),
// //         ),
// //       ),
// //       child: Padding(
// //         padding: EdgeInsets.fromLTRB(
// //           r.getSpacing(12),
// //           r.getSpacing(8),
// //           r.getSpacing(12),
// //           r.getSpacing(10),
// //         ),
// //         child: Column(
// //           mainAxisSize: MainAxisSize.min,
// //           children: [
// //             Row(
// //               children: [
// //                 Expanded(
// //                   child: TicketIconWidget(
// //                     organizationId: widget.organization.id,
// //                     organization: widget.organization,
// //                     userRole: widget.userRole,
// //                     project: widget.project,
// //                   ),
// //                 ),
// //                 Expanded(
// //                   child: _footerBtn(
// //                     label: 'Privacy Policy',
// //                     icon: Icons.privacy_tip_outlined,
// //                     color: AppColors.textSecond,
// //                     onTap: () {
// //                       Navigator.pop(context);
// //                       Navigator.push(
// //                         context,
// //                         MaterialPageRoute(builder: (_) => PrivacyPolicyPage()),
// //                       );
// //                     },
// //                     r: r,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //             const SizedBox(height: 4),
// //             Center(
// //               child: _footerBtn(
// //                 label: 'Logout',
// //                 icon: Icons.logout_rounded,
// //                 color: AppColors.textSecond,
// //                 onTap: () {
// //                   // same logout logic as LogoutButtonWidget
// //                 },
// //                 r: r,
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _footerBtn({
// //     required String label,
// //     required IconData icon,
// //     required Color color,
// //     required VoidCallback onTap,
// //     required ResponsiveHelper r,
// //   }) {
// //     return GestureDetector(
// //       onTap: onTap,
// //       child: Padding(
// //         padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
// //         child: Row(
// //           mainAxisAlignment: MainAxisAlignment.center,
// //           children: [
// //             Icon(icon, size: r.getIconSize(15), color: color),
// //             const SizedBox(width: 5),
// //             Text(
// //               label,
// //               style: TextStyle(
// //                 fontFamily: 'Poppins',
// //                 fontSize: r.getFontSize(12),
// //                 color: color,
// //                 fontWeight: FontWeight.w500,
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';

// import 'package:vertical_living/services/SessionpermissionService.dart';
// import 'package:vertical_living/views/invite_workers.dart';
// import 'package:vertical_living/views/project/installation_page.dart';
// import 'package:vertical_living/views/project/inventory.dart';
// import 'package:vertical_living/views/project/material_check.dart';
// import 'package:vertical_living/views/project/order_material.dart';
// import 'package:vertical_living/views/project/project_delivery.dart';
// import 'package:vertical_living/views/project/projects_page.dart';

// import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/project.dart';
// import 'package:vertical_living/models/project_stage_state.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/views/client/invite_clients.dart';
// import 'package:vertical_living/views/project/Quality_check_page.dart';
// import 'package:vertical_living/views/project/cleaning_sanitation.dart';
// import 'package:vertical_living/views/project/modular_units_page.dart';
// import 'package:vertical_living/views/project/payment_page.dart';
// import 'package:vertical_living/views/project/prerequisites_page.dart';
// import 'package:vertical_living/views/project/reference_designs_page.dart';
// import 'package:vertical_living/widgets/logout_widget.dart';
// import 'package:vertical_living/widgets/stage_timing_widget.dart';
// import 'package:vertical_living/widgets/ticket_icon_widget.dart';
// import 'package:vertical_living/theme/app_colors.dart';

// import '../views/profile/account_data_deletion_page.dart';
// import '../views/profile/privacy_policy_page.dart';
// import '../views/project/client_requirments.dart';
// import '../views/project/sample_design_file_page.dart';
// import '../views/project/site_measurement_page.dart';
// import '../views/project/technical_consultation_page.dart';
// import '../views/schedule/work_schedule_overview_page.dart';
// import 'notification_icon_widget.dart';

// class ProjectDetailPageDrawer extends StatefulWidget {
//   final Project project;
//   final Organization organization;
//   final UserRole userRole;

//   const ProjectDetailPageDrawer({
//     Key? key,
//     required this.project,
//     required this.organization,
//     required this.userRole,
//   }) : super(key: key);

//   @override
//   State<ProjectDetailPageDrawer> createState() =>
//       _ProjectDetailPageDrawerState();
// }

// class _ProjectDetailPageDrawerState extends State<ProjectDetailPageDrawer> {
//   ProjectStageState? _stageState;

//   // Total stage count for progress bar
//   static const int _totalStages = 13;

//   // ── Nav label -> permission module key ───────────────────────────────────
//   // Matches PermissionCategoryMap ('Organization Departments' + 'Project
//   // Stages') exactly — confirmed against web source 2026-07-03.
//   static const Map<String, String> _generalModuleKeyForLabel = {
//     'Inventory': 'inventory',
//     'Invite Workers': 'inviteworker',
//     'Invite Client': 'inviteclient',
//   };

//   static const Map<String, String> _stageModuleKeyForLabel = {
//     'Prerequisites': 'prerequisites',
//     'Requirement Form': 'clientrequirement',
//     'Site Measurement': 'sitemeasurement',
//     'Sample Designs': 'sampledesign',
//     'Work Schedule': 'workschedule',
//     'Technical Consultant': 'technicalconsultant',
//     'Payment Stage': 'paymentconfirmation',
//     'Modular Units': 'modularunit',
//     'Ordering Material': 'ordermaterial',
//     'Material Arrival': 'materialarrival',
//     'Installation & Execution': 'installation',
//     'Quality Check': 'qualitycheck',
//     'Cleaning & Sanitation': 'cleaning',
//     'Project Delivery': 'projectdelivery',
//   };

//   bool _isPermitted(String moduleKey) =>
//       SessionPermissions.instance.hasFullAccess ||
//       SessionPermissions.instance.canList(moduleKey);

//   void _showRestrictedMessage(String label) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text("You don't have access to $label"),
//         behavior: SnackBarBehavior.floating,
//         backgroundColor: AppColors.textSecond,
//       ),
//     );
//   }

//   int get _completedStages {
//     if (_stageState == null) return 0;
//     int count = 0;
//     if (_stageState!.prerequisitesCompleted) count++;
//     if (_stageState!.clientRequirementsCompleted) count++;
//     if (_stageState!.siteMeasurementCompleted) count++;
//     if (_stageState!.sampleDesignCompleted) count++;
//     if (_stageState!.workScheduleCompleted) count++;
//     if (_stageState!.orderingMaterialCompleted) count++;
//     if (_stageState!.materialArrivalCompleted) count++;
//     if (_stageState!.installationCompleted) count++;
//     if (_stageState!.QualityCheckCompleted) count++;
//     if (_stageState!.CleaningCompleted) count++;
//     if (_stageState!.productDeliveryCompleted) count++;
//     return count;
//   }

//   @override
//   void initState() {
//     super.initState();
//     _stageState = ProjectStageBloc.getCurrentState(widget.project.id);
//     context.read<ProjectStageBloc>().add(LoadProjectStage(widget.project.id));
//   }

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);

//     return BlocListener<ProjectStageBloc, ProjectStageBlocState>(
//       listener: (context, state) {
//         if (state is ProjectStageLoaded) {
//           setState(() => _stageState = state.stageState);
//         }
//       },
//       child: Drawer(
//         backgroundColor: Colors.white,
//         shape: const RoundedRectangleBorder(
//           borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
//         ),
//         child: SafeArea(
//           child: Column(
//             children: [
//               _buildHeader(r),
//               Expanded(
//                 child: ListView(
//                   padding: EdgeInsets.zero,
//                   children: [
//                     // ── GENERAL section ───────────────────────────────────
//                     _sectionHeader('General', 3, r),
//                     _buildNavItem(
//                       context,
//                       r,
//                       'Inventory',
//                       Icons.inventory_2_outlined,
//                       isGeneral: true,
//                       moduleKey: _generalModuleKeyForLabel['Inventory']!,
//                       onTap: () {
//                         Navigator.pop(context);
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) => InventoryPage(
//                               project: widget.project,
//                               organization: widget.organization,
//                               userRole: widget.userRole,
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                     _buildNavItem(
//                       context,
//                       r,
//                       'Invite Workers',
//                       Icons.people_outline,
//                       isGeneral: true,
//                       moduleKey: _generalModuleKeyForLabel['Invite Workers']!,
//                       onTap: () {
//                         Navigator.pop(context);
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) => InviteWorkersPage(
//                               project: widget.project,
//                               organization: widget.organization,
//                               userRole: widget.userRole,
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                     _buildNavItem(
//                       context,
//                       r,
//                       'Invite Client',
//                       Icons.person_add_alt_outlined,
//                       isGeneral: true,
//                       moduleKey: _generalModuleKeyForLabel['Invite Client']!,
//                       onTap: () {
//                         Navigator.pop(context);
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) => InviteClientsPage(
//                               project: widget.project,
//                               organization: widget.organization,
//                               userRole: widget.userRole,
//                             ),
//                           ),
//                         );
//                       },
//                     ),

//                     SizedBox(height: r.getSpacing(4)),

//                     // ── PROJECT STAGES section ────────────────────────────
//                     _sectionHeader('Project Stages', _totalStages, r),
//                     _buildStageNavItem(
//                       context,
//                       r,
//                       'Prerequisites',
//                       Icons.checklist_outlined,
//                       moduleKey: _stageModuleKeyForLabel['Prerequisites']!,
//                       onTap: () {
//                         Navigator.pop(context);
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) => ProjectPrerequisitesPage(
//                               project: widget.project,
//                               organization: widget.organization,
//                               userRole: widget.userRole,
//                               stageState: _stageState,
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                     _buildStageNavItem(
//                       context,
//                       r,
//                       'Requirement Form',
//                       Icons.assignment_outlined,
//                       moduleKey: _stageModuleKeyForLabel['Requirement Form']!,
//                       onTap: () {
//                         Navigator.pop(context);
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) => ClientRequirementPage(
//                               project: widget.project,
//                               organization: widget.organization,
//                               userRole: widget.userRole,
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                     _buildStageNavItem(
//                       context,
//                       r,
//                       'Site Measurement',
//                       Icons.straighten_outlined,
//                       moduleKey: _stageModuleKeyForLabel['Site Measurement']!,
//                       onTap: () {
//                         Navigator.pop(context);
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) => SiteMeasurementPage(
//                               project: widget.project,
//                               organization: widget.organization,
//                               userRole: widget.userRole,
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                     _buildStageNavItem(
//                       context,
//                       r,
//                       'Sample Designs',
//                       Icons.design_services_outlined,
//                       moduleKey: _stageModuleKeyForLabel['Sample Designs']!,
//                       onTap: () {
//                         final currentState = ProjectStageBloc.getCurrentState(
//                           widget.project.id,
//                         );
//                         Navigator.pop(context);
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) => SampleDesignFilesPage(
//                               project: widget.project,
//                               organization: widget.organization,
//                               userRole: widget.userRole,
//                               siteMeasurementCompleted:
//                                   currentState?.siteMeasurementCompleted ??
//                                   false,
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                     _buildStageNavItem(
//                       context,
//                       r,
//                       'Work Schedule',
//                       Icons.schedule_outlined,
//                       moduleKey: _stageModuleKeyForLabel['Work Schedule']!,
//                       onTap: () {
//                         final currentState = ProjectStageBloc.getCurrentState(
//                           widget.project.id,
//                         );
//                         Navigator.pop(context);
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) => WorkScheduleOverviewPage(
//                               project: widget.project,
//                               organization: widget.organization,
//                               userRole: widget.userRole,
//                               sampleDesignCompleted:
//                                   currentState?.sampleDesignCompleted ?? false,
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                     _buildStageNavItem(
//                       context,
//                       r,
//                       'Technical Consultant',
//                       Icons.engineering_outlined,
//                       moduleKey:
//                           _stageModuleKeyForLabel['Technical Consultant']!,
//                       onTap: () {
//                         Navigator.pop(context);
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) => TechnicalConsultationPage(
//                               project: widget.project,
//                               organization: widget.organization,
//                               userRole: widget.userRole,
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                     _buildStageNavItem(
//                       context,
//                       r,
//                       'Payment Stage',
//                       Icons.payment_outlined,
//                       moduleKey: _stageModuleKeyForLabel['Payment Stage']!,
//                       onTap: () {
//                         Navigator.pop(context);
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) => PaymentPage(
//                               project: widget.project,
//                               organization: widget.organization,
//                               userRole: widget.userRole,
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                     _buildStageNavItem(
//                       context,
//                       r,
//                       'Modular Units',
//                       Icons.view_module_outlined,
//                       moduleKey: _stageModuleKeyForLabel['Modular Units']!,
//                       onTap: () {
//                         Navigator.pop(context);
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) => ModularUnitsPage(
//                               project: widget.project,
//                               organization: widget.organization,
//                               userRole: widget.userRole,
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                     _buildStageNavItem(
//                       context,
//                       r,
//                       'Ordering Material',
//                       Icons.shopping_cart_outlined,
//                       moduleKey: _stageModuleKeyForLabel['Ordering Material']!,
//                       onTap: () {
//                         Navigator.pop(context);
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) => OrderMaterialPage(
//                               project: widget.project,
//                               organization: widget.organization,
//                               userRole: widget.userRole,
//                               paymentCompleted: true,
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                     _buildStageNavItem(
//                       context,
//                       r,
//                       'Material Arrival',
//                       Icons.local_shipping_outlined,
//                       moduleKey: _stageModuleKeyForLabel['Material Arrival']!,
//                       onTap: () {
//                         Navigator.pop(context);
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) => MaterialCheckPage(
//                               project: widget.project,
//                               organization: widget.organization,
//                               userRole: widget.userRole,
//                               ordermaterailCompleted: true,
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                     _buildStageNavItem(
//                       context,
//                       r,
//                       'Installation & Execution',
//                       Icons.construction_outlined,
//                       moduleKey:
//                           _stageModuleKeyForLabel['Installation & Execution']!,
//                       onTap: () {
//                         Navigator.pop(context);
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) => InstallationPage(
//                               project: widget.project,
//                               organization: widget.organization,
//                               userRole: widget.userRole,
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                     _buildStageNavItem(
//                       context,
//                       r,
//                       'Quality Check',
//                       Icons.verified_outlined,
//                       moduleKey: _stageModuleKeyForLabel['Quality Check']!,
//                       onTap: () {
//                         Navigator.pop(context);
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) => QualityCheckOverviewPage(
//                               project: widget.project,
//                               organization: widget.organization,
//                               userRole: widget.userRole,
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                     _buildStageNavItem(
//                       context,
//                       r,
//                       'Cleaning & Sanitation',
//                       Icons.cleaning_services_outlined,
//                       moduleKey:
//                           _stageModuleKeyForLabel['Cleaning & Sanitation']!,
//                       onTap: () {
//                         Navigator.pop(context);
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) => CleaningOverviewPage(
//                               project: widget.project,
//                               organization: widget.organization,
//                               userRole: widget.userRole,
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                     _buildStageNavItem(
//                       context,
//                       r,
//                       'Project Delivery',
//                       Icons.local_shipping_outlined,
//                       moduleKey: _stageModuleKeyForLabel['Project Delivery']!,
//                       onTap: () {
//                         Navigator.pop(context);
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) => ProjectDeliveryPage(
//                               project: widget.project,
//                               userRole: widget.userRole,
//                               organizationId: widget.organization,
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                     const SizedBox(height: 16),
//                   ],
//                 ),
//               ),

//               // ── Footer ────────────────────────────────────────────────
//               _buildFooter(r),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   // ── Header with gradient + progress ──────────────────────────────────────

//   Widget _buildHeader(ResponsiveHelper r) {
//     final completed = _completedStages;
//     final progress = _totalStages > 0 ? completed / _totalStages : 0.0;

//     return Container(
//       decoration: const BoxDecoration(
//         gradient: AppColors.gradient,
//         borderRadius: BorderRadius.only(bottomRight: Radius.circular(24)),
//       ),
//       padding: EdgeInsets.fromLTRB(
//         r.getSpacing(16),
//         r.getSpacing(20),
//         r.getSpacing(16),
//         r.getSpacing(16),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // App icon + project name + notification
//           Row(
//             children: [
//               // App icon
//               Container(
//                 width: r.getIconContainerSize(42),
//                 height: r.getIconContainerSize(42),
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.2),
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(color: Colors.white.withOpacity(0.3)),
//                 ),
//                 child: ClipRRect(
//                   borderRadius: BorderRadius.circular(11),
//                   child: Image.asset(
//                     'assets/icons/app_icon.png',
//                     fit: BoxFit.cover,
//                   ),
//                 ),
//               ),
//               SizedBox(width: r.getSpacing(12)),
//               Expanded(
//                 child: GestureDetector(
//                   onTap: () => Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (_) => ProjectsPage(
//                         organization: widget.organization,
//                         userRole: widget.userRole,
//                       ),
//                     ),
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         widget.project.name,
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: r.getFontSize(15),
//                           fontWeight: FontWeight.w600,
//                           color: Colors.white,
//                         ),
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                       Text(
//                         'Project workspace',
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: r.getFontSize(10),
//                           color: Colors.white.withOpacity(0.65),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               const NotificationIconWidget(),
//             ],
//           ),

//           SizedBox(height: r.getSpacing(16)),

//           // Progress section
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 '$completed of $_totalStages stages done',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: r.getFontSize(11),
//                   color: Colors.white.withOpacity(0.85),
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//               Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.2),
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Text(
//                   '${(progress * 100).toInt()}%',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: r.getFontSize(10),
//                     color: Colors.white,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: r.getSpacing(8)),

//           // Progress bar
//           ClipRRect(
//             borderRadius: BorderRadius.circular(6),
//             child: LinearProgressIndicator(
//               value: progress,
//               minHeight: 6,
//               backgroundColor: Colors.white.withOpacity(0.2),
//               valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
//             ),
//           ),
//           SizedBox(height: r.getSpacing(4)),
//           Text(
//             '${_totalStages - completed} stages remaining',
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: r.getFontSize(9),
//               color: Colors.white.withOpacity(0.55),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── Section header ────────────────────────────────────────────────────────

//   Widget _sectionHeader(String title, int count, ResponsiveHelper r) {
//     return Padding(
//       padding: EdgeInsets.fromLTRB(
//         r.getSpacing(16),
//         r.getSpacing(14),
//         r.getSpacing(16),
//         r.getSpacing(6),
//       ),
//       child: Row(
//         children: [
//           Text(
//             title.toUpperCase(),
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: r.getFontSize(10),
//               fontWeight: FontWeight.w600,
//               color: AppColors.textMuted,
//               letterSpacing: 0.8,
//             ),
//           ),
//           const Spacer(),
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
//             decoration: BoxDecoration(
//               color: AppColors.accentBlue.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(20),
//             ),
//             child: Text(
//               '$count',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: r.getFontSize(10),
//                 fontWeight: FontWeight.w600,
//                 color: AppColors.accentBlue,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── General nav item (gradient icon) ─────────────────────────────────────

//   Widget _buildNavItem(
//     BuildContext context,
//     ResponsiveHelper r,
//     String title,
//     IconData icon, {
//     bool isGeneral = false,
//     required String moduleKey,
//     required VoidCallback onTap,
//   }) {
//     final permitted = _isPermitted(moduleKey);

//     return Padding(
//       padding: EdgeInsets.symmetric(
//         horizontal: r.getSpacing(12),
//         vertical: r.getSpacing(2),
//       ),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           onTap: permitted ? onTap : () => _showRestrictedMessage(title),
//           borderRadius: BorderRadius.circular(12),
//           child: Container(
//             padding: EdgeInsets.symmetric(
//               horizontal: r.getSpacing(10),
//               vertical: r.getSpacing(10),
//             ),
//             decoration: BoxDecoration(
//               color: AppColors.bgItem,
//               borderRadius: BorderRadius.circular(12),
//               border: Border.all(color: AppColors.accentBlue.withOpacity(0.12)),
//             ),
//             child: Row(
//               children: [
//                 // Gradient icon box (dimmed if restricted)
//                 Container(
//                   width: r.getIconContainerSize(34),
//                   height: r.getIconContainerSize(34),
//                   decoration: BoxDecoration(
//                     gradient: permitted ? AppColors.gradient : null,
//                     color: permitted
//                         ? null
//                         : AppColors.textMuted.withOpacity(0.25),
//                     borderRadius: BorderRadius.circular(9),
//                   ),
//                   child: Icon(
//                     icon,
//                     color: permitted
//                         ? Colors.white
//                         : AppColors.textMuted.withOpacity(0.7),
//                     size: r.getIconSize(17),
//                   ),
//                 ),
//                 SizedBox(width: r.getSpacing(12)),
//                 Expanded(
//                   child: Text(
//                     title,
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: r.getFontSize(13),
//                       fontWeight: FontWeight.w600,
//                       color: permitted
//                           ? AppColors.textPrimary
//                           : AppColors.textMuted.withOpacity(0.6),
//                     ),
//                   ),
//                 ),
//                 if (permitted)
//                   Icon(
//                     Icons.chevron_right_rounded,
//                     size: r.getIconSize(18),
//                     color: AppColors.accentBlue.withOpacity(0.6),
//                   )
//                 else
//                   Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 6,
//                       vertical: 2,
//                     ),
//                     decoration: BoxDecoration(
//                       color: AppColors.bgItem,
//                       borderRadius: BorderRadius.circular(4),
//                     ),
//                     child: Text(
//                       'Restricted',
//                       style: TextStyle(
//                         color: AppColors.textMuted,
//                         fontSize: 9,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   // ── Stage nav item (subtle, plain icon) ───────────────────────────────────

//   Widget _buildStageNavItem(
//     BuildContext context,
//     ResponsiveHelper r,
//     String title,
//     IconData icon, {
//     required String moduleKey,
//     required VoidCallback onTap,
//   }) {
//     final permitted = _isPermitted(moduleKey);

//     return Padding(
//       padding: EdgeInsets.symmetric(
//         horizontal: r.getSpacing(12),
//         vertical: r.getSpacing(2),
//       ),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           onTap: permitted ? onTap : () => _showRestrictedMessage(title),
//           borderRadius: BorderRadius.circular(10),
//           child: Padding(
//             padding: EdgeInsets.symmetric(
//               horizontal: r.getSpacing(10),
//               vertical: r.getSpacing(9),
//             ),
//             child: Row(
//               children: [
//                 // Plain muted icon box (further dimmed if restricted)
//                 Container(
//                   width: r.getIconContainerSize(30),
//                   height: r.getIconContainerSize(30),
//                   decoration: BoxDecoration(
//                     color: AppColors.bgCard,
//                     borderRadius: BorderRadius.circular(8),
//                     border: Border.all(
//                       color: AppColors.borderColor.withOpacity(0.2),
//                     ),
//                   ),
//                   child: Icon(
//                     icon,
//                     color: permitted
//                         ? AppColors.textSecond
//                         : AppColors.textMuted.withOpacity(0.5),
//                     size: r.getIconSize(15),
//                   ),
//                 ),
//                 SizedBox(width: r.getSpacing(12)),
//                 Expanded(
//                   child: Text(
//                     title,
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: r.getFontSize(13),
//                       fontWeight: FontWeight.w400,
//                       color: permitted
//                           ? AppColors.textPrimary
//                           : AppColors.textMuted.withOpacity(0.6),
//                     ),
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ),
//                 if (permitted)
//                   Icon(
//                     Icons.chevron_right_rounded,
//                     size: r.getIconSize(16),
//                     color: AppColors.borderColor.withOpacity(0.5),
//                   )
//                 else
//                   Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 6,
//                       vertical: 2,
//                     ),
//                     decoration: BoxDecoration(
//                       color: AppColors.bgItem,
//                       borderRadius: BorderRadius.circular(4),
//                     ),
//                     child: Text(
//                       'Restricted',
//                       style: TextStyle(
//                         color: AppColors.textMuted,
//                         fontSize: 9,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   // ── Footer ────────────────────────────────────────────────────────────────
//   Widget _buildFooter(ResponsiveHelper r) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         border: Border(
//           top: BorderSide(
//             color: AppColors.borderColor.withOpacity(0.15),
//             width: 1,
//           ),
//         ),
//       ),
//       child: Padding(
//         padding: EdgeInsets.fromLTRB(
//           r.getSpacing(12),
//           r.getSpacing(8),
//           r.getSpacing(12),
//           r.getSpacing(10),
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Row(
//               children: [
//                 Expanded(
//                   child: TicketIconWidget(
//                     organizationId: widget.organization.id,
//                     organization: widget.organization,
//                     userRole: widget.userRole,
//                     project: widget.project,
//                   ),
//                 ),
//                 Expanded(
//                   child: _footerBtn(
//                     label: 'Privacy Policy',
//                     icon: Icons.privacy_tip_outlined,
//                     color: AppColors.textSecond,
//                     onTap: () {
//                       Navigator.pop(context);
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(builder: (_) => PrivacyPolicyPage()),
//                       );
//                     },
//                     r: r,
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 4),
//             Center(
//               child: _footerBtn(
//                 label: 'Logout',
//                 icon: Icons.logout_rounded,
//                 color: AppColors.textSecond,
//                 onTap: () {
//                   // same logout logic as LogoutButtonWidget
//                 },
//                 r: r,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _footerBtn({
//     required String label,
//     required IconData icon,
//     required Color color,
//     required VoidCallback onTap,
//     required ResponsiveHelper r,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Padding(
//         padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(icon, size: r.getIconSize(15), color: color),
//             const SizedBox(width: 5),
//             Text(
//               label,
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: r.getFontSize(12),
//                 color: color,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:vertical_living/services/SessionpermissionService.dart';
import 'package:vertical_living/views/invite_workers.dart';
import 'package:vertical_living/views/project/installation_page.dart';
import 'package:vertical_living/views/project/inventory.dart';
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
import 'package:vertical_living/views/project/Quality_check_page.dart';
import 'package:vertical_living/views/project/cleaning_sanitation.dart';
import 'package:vertical_living/views/project/modular_units_page.dart';
import 'package:vertical_living/views/project/payment_page.dart';
import 'package:vertical_living/views/project/prerequisites_page.dart';
import 'package:vertical_living/views/project/reference_designs_page.dart';
import 'package:vertical_living/widgets/logout_widget.dart';
import 'package:vertical_living/widgets/stage_timing_widget.dart';
import 'package:vertical_living/widgets/ticket_icon_widget.dart';
import 'package:vertical_living/theme/app_colors.dart';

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
  State<ProjectDetailPageDrawer> createState() =>
      _ProjectDetailPageDrawerState();
}

class _ProjectDetailPageDrawerState extends State<ProjectDetailPageDrawer> {
  ProjectStageState? _stageState;

  // Total stage count for progress bar
  static const int _totalStages = 13;

  // ── Nav label -> permission module key ───────────────────────────────────
  // Matches PermissionCategoryMap ('Organization Departments' + 'Project
  // Stages') exactly — confirmed against web source 2026-07-03.
  static const Map<String, String> _generalModuleKeyForLabel = {
    'Inventory': 'inventory',
    'Invite Workers': 'inviteworker',
    'Invite Client': 'inviteclient',
  };

  static const Map<String, String> _stageModuleKeyForLabel = {
    'Prerequisites': 'prerequisites',
    'Requirement Form': 'clientrequirement',
    'Site Measurement': 'sitemeasurement',
    'Sample Designs': 'sampledesign',
    'Work Schedule': 'workschedule',
    'Technical Consultant': 'technicalconsultant',
    'Payment Stage': 'paymentconfirmation',
    'Modular Units': 'modularunit',
    'Ordering Material': 'ordermaterial',
    'Material Arrival': 'materialarrival',
    'Installation & Execution': 'installation',
    'Quality Check': 'qualitycheck',
    'Cleaning & Sanitation': 'cleaning',
    'Project Delivery': 'projectdelivery',
  };

  bool _isPermitted(String moduleKey) =>
      SessionPermissions.instance.hasFullAccess ||
      SessionPermissions.instance.canList(moduleKey);

  void _showRestrictedMessage(String label) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("You don't have access to $label"),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.textSecond,
      ),
    );
  }

  int get _completedStages {
    if (_stageState == null) return 0;
    int count = 0;
    if (_stageState!.prerequisitesCompleted) count++;
    if (_stageState!.clientRequirementsCompleted) count++;
    if (_stageState!.siteMeasurementCompleted) count++;
    if (_stageState!.sampleDesignCompleted) count++;
    if (_stageState!.workScheduleCompleted) count++;
    if (_stageState!.orderingMaterialCompleted) count++;
    if (_stageState!.materialArrivalCompleted) count++;
    if (_stageState!.installationCompleted) count++;
    if (_stageState!.QualityCheckCompleted) count++;
    if (_stageState!.CleaningCompleted) count++;
    if (_stageState!.productDeliveryCompleted) count++;
    return count;
  }

  @override
  void initState() {
    super.initState();
    _stageState = ProjectStageBloc.getCurrentState(widget.project.id);
    context.read<ProjectStageBloc>().add(LoadProjectStage(widget.project.id));
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);

    return BlocListener<ProjectStageBloc, ProjectStageBlocState>(
      listener: (context, state) {
        if (state is ProjectStageLoaded) {
          setState(() => _stageState = state.stageState);
        }
      },
      child: Drawer(
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(r),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    // ── GENERAL section ───────────────────────────────────
                    _sectionHeader('General', 3, r),
                    _buildNavItem(
                      context,
                      r,
                      'Inventory',
                      Icons.inventory_2_outlined,
                      isGeneral: true,
                      moduleKey: _generalModuleKeyForLabel['Inventory']!,
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => InventoryPage(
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
                      r,
                      'Invite Workers',
                      Icons.people_outline,
                      isGeneral: true,
                      moduleKey: _generalModuleKeyForLabel['Invite Workers']!,
                      onTap: () {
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
                      r,
                      'Invite Client',
                      Icons.person_add_alt_outlined,
                      isGeneral: true,
                      moduleKey: _generalModuleKeyForLabel['Invite Client']!,
                      onTap: () {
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

                    SizedBox(height: r.getSpacing(4)),

                    // ── PROJECT STAGES section ────────────────────────────
                    _sectionHeader('Project Stages', _totalStages, r),
                    _buildStageNavItem(
                      context,
                      r,
                      'Prerequisites',
                      Icons.checklist_outlined,
                      moduleKey: _stageModuleKeyForLabel['Prerequisites']!,
                      onTap: () {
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
                      r,
                      'Requirement Form',
                      Icons.assignment_outlined,
                      moduleKey: _stageModuleKeyForLabel['Requirement Form']!,
                      onTap: () {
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
                      r,
                      'Site Measurement',
                      Icons.straighten_outlined,
                      moduleKey: _stageModuleKeyForLabel['Site Measurement']!,
                      onTap: () {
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
                      r,
                      'Sample Designs',
                      Icons.design_services_outlined,
                      moduleKey: _stageModuleKeyForLabel['Sample Designs']!,
                      onTap: () {
                        final currentState = ProjectStageBloc.getCurrentState(
                          widget.project.id,
                        );
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SampleDesignFilesPage(
                              project: widget.project,
                              organization: widget.organization,
                              userRole: widget.userRole,
                              siteMeasurementCompleted:
                                  currentState?.siteMeasurementCompleted ??
                                  false,
                            ),
                          ),
                        );
                      },
                    ),
                    _buildStageNavItem(
                      context,
                      r,
                      'Work Schedule',
                      Icons.schedule_outlined,
                      moduleKey: _stageModuleKeyForLabel['Work Schedule']!,
                      onTap: () {
                        final currentState = ProjectStageBloc.getCurrentState(
                          widget.project.id,
                        );
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => WorkScheduleOverviewPage(
                              project: widget.project,
                              organization: widget.organization,
                              userRole: widget.userRole,
                              sampleDesignCompleted:
                                  currentState?.sampleDesignCompleted ?? false,
                            ),
                          ),
                        );
                      },
                    ),
                    _buildStageNavItem(
                      context,
                      r,
                      'Technical Consultant',
                      Icons.engineering_outlined,
                      moduleKey:
                          _stageModuleKeyForLabel['Technical Consultant']!,
                      onTap: () {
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
                      r,
                      'Payment Stage',
                      Icons.payment_outlined,
                      moduleKey: _stageModuleKeyForLabel['Payment Stage']!,
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PaymentPage(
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
                      r,
                      'Modular Units',
                      Icons.view_module_outlined,
                      moduleKey: _stageModuleKeyForLabel['Modular Units']!,
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ModularUnitsPage(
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
                      r,
                      'Ordering Material',
                      Icons.shopping_cart_outlined,
                      moduleKey: _stageModuleKeyForLabel['Ordering Material']!,
                      onTap: () {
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
                      r,
                      'Material Arrival',
                      Icons.local_shipping_outlined,
                      moduleKey: _stageModuleKeyForLabel['Material Arrival']!,
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MaterialCheckPage(
                              project: widget.project,
                              organization: widget.organization,
                              userRole: widget.userRole,
                              ordermaterailCompleted: true,
                            ),
                          ),
                        );
                      },
                    ),
                    _buildStageNavItem(
                      context,
                      r,
                      'Installation & Execution',
                      Icons.construction_outlined,
                      moduleKey:
                          _stageModuleKeyForLabel['Installation & Execution']!,
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => InstallationPage(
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
                      r,
                      'Quality Check',
                      Icons.verified_outlined,
                      moduleKey: _stageModuleKeyForLabel['Quality Check']!,
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => QualityCheckOverviewPage(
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
                      r,
                      'Cleaning & Sanitation',
                      Icons.cleaning_services_outlined,
                      moduleKey:
                          _stageModuleKeyForLabel['Cleaning & Sanitation']!,
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CleaningOverviewPage(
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
                      r,
                      'Project Delivery',
                      Icons.local_shipping_outlined,
                      moduleKey: _stageModuleKeyForLabel['Project Delivery']!,
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProjectDeliveryPage(
                              project: widget.project,
                              userRole: widget.userRole,
                              organizationId: widget.organization,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),

              // ── Footer ────────────────────────────────────────────────
              _buildFooter(r),
            ],
          ),
        ),
      ),
    );
  }

  // ── Header with gradient + progress ──────────────────────────────────────

  Widget _buildHeader(ResponsiveHelper r) {
    final completed = _completedStages;
    final progress = _totalStages > 0 ? completed / _totalStages : 0.0;

    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.gradient,
        borderRadius: BorderRadius.only(bottomRight: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
        r.getSpacing(16),
        r.getSpacing(20),
        r.getSpacing(16),
        r.getSpacing(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // App icon + project name + notification
          Row(
            children: [
              // App icon
              Container(
                width: r.getIconContainerSize(42),
                height: r.getIconContainerSize(42),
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
                child: GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProjectsPage(
                        organization: widget.organization,
                        userRole: widget.userRole,
                      ),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.project.name,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(15),
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Project workspace',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(10),
                          color: Colors.white.withOpacity(0.65),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const NotificationIconWidget(),
            ],
          ),

          SizedBox(height: r.getSpacing(16)),

          // Progress section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$completed of $_totalStages stages done',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(11),
                  color: Colors.white.withOpacity(0.85),
                  fontWeight: FontWeight.w500,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${(progress * 100).toInt()}%',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(10),
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: r.getSpacing(8)),

          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: Colors.white.withOpacity(0.2),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          SizedBox(height: r.getSpacing(4)),
          Text(
            '${_totalStages - completed} stages remaining',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(9),
              color: Colors.white.withOpacity(0.55),
            ),
          ),
        ],
      ),
    );
  }

  // ── Section header ────────────────────────────────────────────────────────

  Widget _sectionHeader(String title, int count, ResponsiveHelper r) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        r.getSpacing(16),
        r.getSpacing(14),
        r.getSpacing(16),
        r.getSpacing(6),
      ),
      child: Row(
        children: [
          Text(
            title.toUpperCase(),
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(10),
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
              letterSpacing: 0.8,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.accentBlue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(10),
                fontWeight: FontWeight.w600,
                color: AppColors.accentBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── General nav item (gradient icon) ─────────────────────────────────────

  Widget _buildNavItem(
    BuildContext context,
    ResponsiveHelper r,
    String title,
    IconData icon, {
    bool isGeneral = false,
    required String moduleKey,
    required VoidCallback onTap,
  }) {
    // Hidden entirely if not permitted — see _isPermitted().
    if (!_isPermitted(moduleKey)) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: r.getSpacing(12),
        vertical: r.getSpacing(2),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: r.getSpacing(10),
              vertical: r.getSpacing(10),
            ),
            decoration: BoxDecoration(
              color: AppColors.bgItem,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.accentBlue.withOpacity(0.12)),
            ),
            child: Row(
              children: [
                Container(
                  width: r.getIconContainerSize(34),
                  height: r.getIconContainerSize(34),
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: r.getIconSize(17),
                  ),
                ),
                SizedBox(width: r.getSpacing(12)),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(13),
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: r.getIconSize(18),
                  color: AppColors.accentBlue.withOpacity(0.6),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Stage nav item (subtle, plain icon) ───────────────────────────────────

  Widget _buildStageNavItem(
    BuildContext context,
    ResponsiveHelper r,
    String title,
    IconData icon, {
    required String moduleKey,
    required VoidCallback onTap,
  }) {
    final permitted = _isPermitted(moduleKey);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: r.getSpacing(12),
        vertical: r.getSpacing(2),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: permitted ? onTap : () => _showRestrictedMessage(title),
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: r.getSpacing(10),
              vertical: r.getSpacing(9),
            ),
            child: Row(
              children: [
                // Plain muted icon box (further dimmed if restricted)
                Container(
                  width: r.getIconContainerSize(30),
                  height: r.getIconContainerSize(30),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.borderColor.withOpacity(0.2),
                    ),
                  ),
                  child: Icon(
                    icon,
                    color: permitted
                        ? AppColors.textSecond
                        : AppColors.textMuted.withOpacity(0.5),
                    size: r.getIconSize(15),
                  ),
                ),
                SizedBox(width: r.getSpacing(12)),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(13),
                      fontWeight: FontWeight.w400,
                      color: permitted
                          ? AppColors.textPrimary
                          : AppColors.textMuted.withOpacity(0.6),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (permitted)
                  Icon(
                    Icons.chevron_right_rounded,
                    size: r.getIconSize(16),
                    color: AppColors.borderColor.withOpacity(0.5),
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
      ),
    );
  }

  // ── Footer ────────────────────────────────────────────────────────────────
  Widget _buildFooter(ResponsiveHelper r) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: AppColors.borderColor.withOpacity(0.15),
            width: 1,
          ),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          r.getSpacing(12),
          r.getSpacing(8),
          r.getSpacing(12),
          r.getSpacing(10),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: TicketIconWidget(
                    organizationId: widget.organization.id,
                    organization: widget.organization,
                    userRole: widget.userRole,
                    project: widget.project,
                  ),
                ),
                Expanded(
                  child: _footerBtn(
                    label: 'Privacy Policy',
                    icon: Icons.privacy_tip_outlined,
                    color: AppColors.textSecond,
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
              child: _footerBtn(
                label: 'Logout',
                icon: Icons.logout_rounded,
                color: AppColors.textSecond,
                onTap: () {
                  // same logout logic as LogoutButtonWidget
                },
                r: r,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _footerBtn({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    required ResponsiveHelper r,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: r.getIconSize(15), color: color),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(12),
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
