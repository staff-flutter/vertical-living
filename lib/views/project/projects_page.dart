// // // import 'dart:async';
// // // import 'package:flutter/material.dart';
// // // import 'package:flutter_bloc/flutter_bloc.dart';
// // // import 'package:intl/intl.dart';
// // // import 'package:vertical_living/views/project/Quality_check_page.dart';
// // // import 'package:vertical_living/views/project/cleaning_sanitation.dart';
// // // import 'package:vertical_living/views/project/installation_page.dart';
// // // import 'package:vertical_living/views/project/prerequisites_page.dart';
// // // import 'package:vertical_living/views/project/project_delivery.dart';
// // // import 'package:vertical_living/bloc/project/project_bloc.dart';
// // // import 'package:vertical_living/bloc/project/project_event.dart';
// // // import 'package:vertical_living/bloc/project/project_state.dart';
// // // import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
// // // import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
// // // import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
// // // import 'package:vertical_living/models/organization.dart';
// // // import 'package:vertical_living/models/project.dart';
// // // import 'package:vertical_living/models/user_role.dart';
// // // import 'package:vertical_living/utils/responsive_helper.dart';
// // // import 'package:vertical_living/utils/toast_helper.dart';
// // // import 'package:vertical_living/utils/error_helper.dart';
// // // import 'package:vertical_living/widgets/projects_drawer.dart';
// // // import 'package:vertical_living/widgets/project_progress_bar.dart';
// // // import 'package:vertical_living/widgets/back_button_widget.dart';

// // // import '../dashboard/organization_details_page.dart';
// // // import '../dialogs/create_project_dialog.dart';
// // // import '../schedule/work_schedule_overview_page.dart';
// // // import 'client_requirments.dart';

// // // import 'site_measurement_page.dart';
// // // import 'sample_design_file_page.dart';

// // // import 'technical_consultation_page.dart';
// // // import 'payment_page.dart';
// // // import 'modular_units_page.dart';
// // // import 'order_material.dart';
// // // import 'material_check.dart';

// // // class ProjectsPage extends StatefulWidget {
// // //   final Organization organization;
// // //   final UserRole userRole;

// // //   const ProjectsPage({
// // //     Key? key,
// // //     required this.organization,
// // //     required this.userRole,
// // //   }) : super(key: key);

// // //   @override
// // //   State<ProjectsPage> createState() => _ProjectsPageState();
// // // }

// // // class _ProjectsPageState extends State<ProjectsPage> {
// // //   List<Project> _projects = [];

// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     _loadProjects();
// // //   }

// // //   void _loadProjects() {
// // //     context.read<ProjectBloc>().add(GetAllProjects(widget.organization.id));
// // //   }

// // //   void _showCreateProjectDialog() {
// // //     showDialog(
// // //       context: context,
// // //       builder: (context) => BlocProvider.value(
// // //         value: BlocProvider.of<ProjectBloc>(context),
// // //         child: CreateProjectDialog(organizationId: widget.organization.id),
// // //       ),
// // //     );
// // //   }

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     final responsive = ResponsiveHelper(context);

// // //     return BlocProvider(
// // //       create: (context) => ProjectStageBloc(),
// // //       child: SafeArea(
// // //         child: Scaffold(
// // //           backgroundColor: Colors.white,
// // //           appBar: AppBar(
// // //             backgroundColor: Colors.white,
// // //             elevation: 0,
// // //             leading: Padding(
// // //               padding: EdgeInsets.only(left: responsive.getSpacing(16)),
// // //               child: BackButtonWidget(
// // //                 color: const Color(0xFF1F2937),
// // //                 onPressed: () {
// // //                   Navigator.push(
// // //                     context,
// // //                     MaterialPageRoute(
// // //                       builder: (context) => OrganizationDetailsPage(
// // //                         organization: widget.organization,
// // //                         userRole: widget.userRole,
// // //                       ),
// // //                     ),
// // //                   );
// // //                 },
// // //               ),
// // //             ),
// // //             title: Row(
// // //               children: [
// // //                 Icon(
// // //                   Icons.folder_special,
// // //                   color: const Color(0xFF2563EB),
// // //                   size: responsive.getIconSize(24),
// // //                 ),
// // //                 SizedBox(width: responsive.getSpacing(8)),
// // //                 Text(
// // //                   'Projects',
// // //                   style: TextStyle(
// // //                     fontSize: responsive.getFontSize(20),
// // //                     fontWeight: FontWeight.w700,
// // //                     color: const Color(0xFF1F2937),
// // //                   ),
// // //                 ),
// // //               ],
// // //             ),
// // //             centerTitle: false,
// // //             actions: [
// // //               Builder(
// // //                 builder: (context) => IconButton(
// // //                   icon: Icon(
// // //                     Icons.menu,
// // //                     color: const Color(0xFF1F2937),
// // //                     size: responsive.getIconSize(24),
// // //                   ),
// // //                   onPressed: () => Scaffold.of(context).openDrawer(),
// // //                 ),
// // //               ),
// // //               Padding(
// // //                 padding: EdgeInsets.only(right: responsive.getSpacing(16)),
// // //                 child: FloatingActionButton(
// // //                   onPressed: () => _showCreateProjectDialog(),
// // //                   backgroundColor: const Color(0xFF2563EB),
// // //                   elevation: 2,
// // //                   shape: RoundedRectangleBorder(
// // //                     borderRadius: BorderRadius.circular(12),
// // //                   ),
// // //                   child: Icon(
// // //                     Icons.add,
// // //                     size: responsive.getIconSize(24),
// // //                     color: Colors.white,
// // //                   ),
// // //                 ),
// // //               ),
// // //             ],
// // //           ),
// // //           drawer: ProjectsDrawer(
// // //             organizationName: widget.organization.name,
// // //             userRole: widget.userRole,
// // //             organization: widget.organization,
// // //           ),
// // //           body: SafeArea(
// // //             child: BlocListener<ProjectBloc, ProjectState>(
// // //               listener: (context, state) {
// // //                 if (state is ProjectCreated) {
// // //                   ToastHelper.showSuccess('Project created successfully!');
// // //                   _loadProjects();
// // //                 } else if (state is ProjectsLoaded) {
// // //                   setState(() {
// // //                     _projects = state.projects
// // //                         .map((p) => Project.fromJson(p))
// // //                         .toList();
// // //                   });
// // //                 } else if (state is ProjectDeleted) {
// // //                   ToastHelper.showSuccess('Project deleted successfully!');
// // //                   _loadProjects();
// // //                 } else if (state is ProjectUpdated) {
// // //                   ToastHelper.showSuccess('Project updated successfully!');
// // //                   _loadProjects();
// // //                 } else if (state is ProjectError) {
// // //                   final userFriendlyError = ErrorHelper.getUserFriendlyError(
// // //                     state.message,
// // //                     null,
// // //                   );
// // //                   ToastHelper.showError(userFriendlyError);
// // //                 }
// // //               },
// // //               child: BlocBuilder<ProjectBloc, ProjectState>(
// // //                 builder: (context, state) {
// // //                   if (state is ProjectLoading) {
// // //                     return const Center(
// // //                       child: CircularProgressIndicator(
// // //                         color: Color(0xFF2563EB),
// // //                       ),
// // //                     );
// // //                   }

// // //                   return _projects.isEmpty
// // //                       ? _buildEmptyState(responsive)
// // //                       : _buildProjectsList(responsive);
// // //                 },
// // //               ),
// // //             ),
// // //           ),
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   Widget _buildEmptyState(ResponsiveHelper responsive) {
// // //     return Center(
// // //       child: SingleChildScrollView(
// // //         child: Column(
// // //           mainAxisAlignment: MainAxisAlignment.center,
// // //           children: [
// // //             Container(
// // //               width: responsive.getIconContainerSize(100),
// // //               height: responsive.getIconContainerSize(100),
// // //               decoration: BoxDecoration(
// // //                 color: const Color(0xFFFDE047),
// // //                 borderRadius: BorderRadius.circular(20),
// // //               ),
// // //               child: Icon(
// // //                 Icons.folder,
// // //                 size: responsive.getIconSize(60),
// // //                 color: const Color(0xFFF59E0B),
// // //               ),
// // //             ),
// // //             SizedBox(height: responsive.getSpacing(32)),
// // //             Text(
// // //               'No Projects Found',
// // //               style: TextStyle(
// // //                 fontSize: responsive.getFontSize(20),
// // //                 fontWeight: FontWeight.w700,
// // //                 color: const Color(0xFF374151),
// // //               ),
// // //             ),
// // //             SizedBox(height: responsive.getSpacing(12)),
// // //             Padding(
// // //               padding: EdgeInsets.symmetric(
// // //                 horizontal: responsive.getSpacing(32),
// // //               ),
// // //               child: Text(
// // //                 'Looks like you haven\'t added any projects yet. Click the "+" button to get started and create your first project.',
// // //                 style: TextStyle(
// // //                   fontSize: responsive.getFontSize(14),
// // //                   color: const Color(0xFF6B7280),
// // //                   height: 1.5,
// // //                 ),
// // //                 textAlign: TextAlign.center,
// // //               ),
// // //             ),
// // //             SizedBox(height: responsive.getSpacing(40)),
// // //             Padding(
// // //               padding: EdgeInsets.symmetric(
// // //                 horizontal: responsive.getSpacing(24),
// // //               ),
// // //               child: SizedBox(
// // //                 width: double.infinity,
// // //                 height: responsive.getButtonHeight(),
// // //                 child: ElevatedButton(
// // //                   onPressed: () => _showCreateProjectDialog(),
// // //                   style: ElevatedButton.styleFrom(
// // //                     backgroundColor: const Color(0xFF2563EB),
// // //                     shape: RoundedRectangleBorder(
// // //                       borderRadius: BorderRadius.circular(8),
// // //                     ),
// // //                     elevation: 0,
// // //                   ),
// // //                   child: Text(
// // //                     'Create New Project',
// // //                     style: TextStyle(
// // //                       fontSize: responsive.getFontSize(16),
// // //                       fontWeight: FontWeight.w600,
// // //                       color: Colors.white,
// // //                     ),
// // //                   ),
// // //                 ),
// // //               ),
// // //             ),
// // //             SizedBox(height: responsive.getSpacing(60)),
// // //           ],
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   Widget _buildProjectsList(ResponsiveHelper responsive) {
// // //     return RefreshIndicator(
// // //       color: const Color(0xFF2563EB),
// // //       onRefresh: () async {
// // //         _loadProjects();
// // //       },
// // //       child: ListView.builder(
// // //         padding: EdgeInsets.all(responsive.getSpacing(16)),
// // //         itemCount: _projects.length,
// // //         itemBuilder: (context, index) {
// // //           return _buildProjectCard(responsive, _projects[index]);
// // //         },
// // //       ),
// // //     );
// // //   }

// // //   Widget _buildProjectCard(ResponsiveHelper responsive, Project project) {
// // //     return GestureDetector(
// // //       onTap: () => _navigateToProjectDetails(project),
// // //       child: Container(
// // //         margin: EdgeInsets.only(bottom: responsive.getSpacing(12)),
// // //         decoration: BoxDecoration(
// // //           color: Colors.white,
// // //           borderRadius: BorderRadius.circular(12),
// // //           border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
// // //           boxShadow: [
// // //             BoxShadow(
// // //               color: Colors.black.withOpacity(0.05),
// // //               blurRadius: 4,
// // //               offset: const Offset(0, 2),
// // //             ),
// // //           ],
// // //         ),
// // //         child: Padding(
// // //           padding: EdgeInsets.all(responsive.getSpacing(16)),
// // //           child: Column(
// // //             crossAxisAlignment: CrossAxisAlignment.start,
// // //             children: [
// // //               Row(
// // //                 crossAxisAlignment: CrossAxisAlignment.start,
// // //                 children: [
// // //                   Container(
// // //                     width: responsive.getIconContainerSize(48),
// // //                     height: responsive.getIconContainerSize(48),
// // //                     decoration: BoxDecoration(
// // //                       color: const Color(0xFFEEF2FF),
// // //                       borderRadius: BorderRadius.circular(8),
// // //                     ),
// // //                     child: Icon(
// // //                       Icons.folder,
// // //                       color: const Color(0xFF2563EB),
// // //                       size: responsive.getIconSize(24),
// // //                     ),
// // //                   ),
// // //                   SizedBox(width: responsive.getSpacing(12)),
// // //                   Expanded(
// // //                     child: Column(
// // //                       crossAxisAlignment: CrossAxisAlignment.start,
// // //                       children: [
// // //                         Text(
// // //                           project.name,
// // //                           style: TextStyle(
// // //                             fontSize: responsive.getFontSize(16),
// // //                             fontWeight: FontWeight.w700,
// // //                             color: const Color(0xFF1F2937),
// // //                           ),
// // //                           maxLines: 1,
// // //                           overflow: TextOverflow.ellipsis,
// // //                         ),
// // //                         SizedBox(height: responsive.getSpacing(6)),
// // //                         Row(
// // //                           children: [
// // //                             Icon(
// // //                               Icons.calendar_today,
// // //                               size: responsive.getIconSize(13),
// // //                               color: const Color(0xFF9CA3AF),
// // //                             ),
// // //                             SizedBox(width: responsive.getSpacing(6)),
// // //                             Text(
// // //                               'Start: ${DateFormat('dd-MM-yyyy').format(project.startDate)}',
// // //                               style: TextStyle(
// // //                                 fontSize: responsive.getFontSize(12),
// // //                                 color: const Color(0xFF6B7280),
// // //                               ),
// // //                             ),
// // //                           ],
// // //                         ),
// // //                       ],
// // //                     ),
// // //                   ),
// // //                   Container(
// // //                     padding: EdgeInsets.symmetric(
// // //                       horizontal: responsive.getSpacing(10),
// // //                       vertical: responsive.getSpacing(6),
// // //                     ),
// // //                     decoration: BoxDecoration(
// // //                       color: project.priorityColor.withOpacity(0.1),
// // //                       borderRadius: BorderRadius.circular(16),
// // //                     ),
// // //                     child: Text(
// // //                       project.priority,
// // //                       style: TextStyle(
// // //                         fontSize: responsive.getFontSize(12),
// // //                         fontWeight: FontWeight.w600,
// // //                         color: project.priorityColor,
// // //                       ),
// // //                     ),
// // //                   ),
// // //                 ],
// // //               ),
// // //               SizedBox(height: responsive.getSpacing(16)),
// // //               Row(
// // //                 children: [
// // //                   Expanded(
// // //                     child: _buildDetailItem(
// // //                       responsive,
// // //                       'Start',
// // //                       DateFormat('dd-MM-yyyy').format(project.startDate),
// // //                     ),
// // //                   ),
// // //                   SizedBox(width: responsive.getSpacing(8)),
// // //                   Expanded(
// // //                     child: _buildDetailItem(
// // //                       responsive,
// // //                       'End',
// // //                       project.endDate != null
// // //                           ? DateFormat('dd-MM-yyyy').format(project.endDate!)
// // //                           : 'N/A',
// // //                     ),
// // //                   ),
// // //                   SizedBox(width: responsive.getSpacing(8)),
// // //                   Expanded(
// // //                     child: _buildDetailItem(
// // //                       responsive,
// // //                       'Duration',
// // //                       '${project.durationDays}d',
// // //                     ),
// // //                   ),
// // //                 ],
// // //               ),
// // //               SizedBox(height: responsive.getSpacing(16)),
// // //               BlocProvider(
// // //                 create: (context) =>
// // //                     ProjectStageBloc()..add(LoadProjectStage(project.id)),
// // //                 child: Column(
// // //                   children: [
// // //                     CompactProgressBar(
// // //                       project: project.id,
// // //                       completionPercentage: project.completionPercentage,
// // //                     ),
// // //                     SizedBox(height: responsive.getSpacing(12)),
// // //                     _buildCompletionInfo(responsive, project.id),
// // //                   ],
// // //                 ),
// // //               ),
// // //               SizedBox(height: responsive.getSpacing(16)),
// // //               Row(
// // //                 children: [
// // //                   Expanded(
// // //                     child: OutlinedButton.icon(
// // //                       onPressed: () => _navigateToProjectDetails(project),
// // //                       style: OutlinedButton.styleFrom(
// // //                         foregroundColor: const Color(0xFF2563EB),
// // //                         side: const BorderSide(color: Color(0xFF2563EB)),
// // //                         shape: RoundedRectangleBorder(
// // //                           borderRadius: BorderRadius.circular(6),
// // //                         ),
// // //                       ),
// // //                       icon: Icon(
// // //                         Icons.visibility,
// // //                         size: responsive.getIconSize(16),
// // //                       ),
// // //                       label: Text(
// // //                         'View',
// // //                         style: TextStyle(
// // //                           fontSize: responsive.getFontSize(12),
// // //                           fontWeight: FontWeight.w600,
// // //                         ),
// // //                       ),
// // //                     ),
// // //                   ),
// // //                   SizedBox(width: responsive.getSpacing(8)),
// // //                   Expanded(
// // //                     child: OutlinedButton.icon(
// // //                       onPressed: () => _showDeleteConfirmation(project),
// // //                       style: OutlinedButton.styleFrom(
// // //                         foregroundColor: Colors.red,
// // //                         side: const BorderSide(color: Colors.red),
// // //                         shape: RoundedRectangleBorder(
// // //                           borderRadius: BorderRadius.circular(6),
// // //                         ),
// // //                       ),
// // //                       icon: Icon(
// // //                         Icons.delete_outline,
// // //                         size: responsive.getIconSize(16),
// // //                       ),
// // //                       label: Text(
// // //                         'Delete',
// // //                         style: TextStyle(
// // //                           fontSize: responsive.getFontSize(12),
// // //                           fontWeight: FontWeight.w600,
// // //                         ),
// // //                       ),
// // //                     ),
// // //                   ),
// // //                   SizedBox(width: responsive.getSpacing(8)),
// // //                   Expanded(
// // //                     child: OutlinedButton.icon(
// // //                       onPressed: () => _showEditProjectDialog(project),
// // //                       style: OutlinedButton.styleFrom(
// // //                         foregroundColor: const Color(0xFFF59E0B),
// // //                         side: const BorderSide(color: Color(0xFFF59E0B)),
// // //                         shape: RoundedRectangleBorder(
// // //                           borderRadius: BorderRadius.circular(6),
// // //                         ),
// // //                       ),
// // //                       icon: Icon(Icons.edit, size: responsive.getIconSize(16)),
// // //                       label: Text(
// // //                         'Edit',
// // //                         style: TextStyle(
// // //                           fontSize: responsive.getFontSize(12),
// // //                           fontWeight: FontWeight.w600,
// // //                         ),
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

// // //   Widget _buildDetailItem(
// // //     ResponsiveHelper responsive,
// // //     String label,
// // //     String value,
// // //   ) {
// // //     return Column(
// // //       crossAxisAlignment: CrossAxisAlignment.start,
// // //       children: [
// // //         Text(
// // //           label,
// // //           style: TextStyle(
// // //             fontSize: responsive.getFontSize(11),
// // //             color: const Color(0xFF9CA3AF),
// // //             fontWeight: FontWeight.w500,
// // //           ),
// // //         ),
// // //         SizedBox(height: responsive.getSpacing(4)),
// // //         Text(
// // //           value,
// // //           style: TextStyle(
// // //             fontSize: responsive.getFontSize(13),
// // //             fontWeight: FontWeight.w600,
// // //             color: const Color(0xFF1F2937),
// // //           ),
// // //           maxLines: 1,
// // //           overflow: TextOverflow.ellipsis,
// // //         ),
// // //       ],
// // //     );
// // //   }

// // //   void _navigateToProjectDetails(Project project) async {
// // //     final stageBloc = ProjectStageBloc();
// // //     stageBloc.add(LoadProjectStage(project.id));

// // //     await for (final state in stageBloc.stream) {
// // //       if (state is ProjectStageLoaded) {
// // //         final nextPage = _getNextIncompleteStage(state.stageState, project);
// // //         Navigator.push(
// // //           context,
// // //           MaterialPageRoute(builder: (context) => nextPage),
// // //         );
// // //         break;
// // //       } else if (state is ProjectStageError) {
// // //         Navigator.push(
// // //           context,
// // //           MaterialPageRoute(
// // //             builder: (context) => ProjectPrerequisitesPage(
// // //               project: project,
// // //               organization: widget.organization,
// // //               userRole: widget.userRole,
// // //             ),
// // //           ),
// // //         );
// // //         break;
// // //       }
// // //     }
// // //   }

// // //   Widget _getNextIncompleteStage(dynamic stageState, Project project) {
// // //     // Stage 1: Prerequisites
// // //     if (!stageState.prerequisitesCompleted) {
// // //       return ProjectPrerequisitesPage(
// // //         project: project,
// // //         organization: widget.organization,
// // //         userRole: widget.userRole,
// // //       );
// // //     }

// // //     // Stage 2: Client Requirements
// // //     if (!stageState.clientRequirementsCompleted) {
// // //       return ClientRequirementPage(
// // //         project: project,
// // //         organization: widget.organization,
// // //         userRole: widget.userRole,
// // //       );
// // //     }

// // //     // Stage 3: Site Measurement
// // //     if (!stageState.siteMeasurementCompleted) {
// // //       return SiteMeasurementPage(
// // //         project: project,
// // //         organization: widget.organization,
// // //         userRole: widget.userRole,
// // //         prerequisitesCompleted: true,
// // //       );
// // //     }

// // //     // Stage 4: Sample Design
// // //     if (!stageState.sampleDesignCompleted) {
// // //       return SampleDesignFilesPage(
// // //         project: project,
// // //         organization: widget.organization,
// // //         userRole: widget.userRole,
// // //         siteMeasurementCompleted: true,
// // //       );
// // //     }

// // //     // Stage 5: Work Schedule
// // //     if (!stageState.workScheduleCompleted) {
// // //       //
// // //       //
// // //       // final projectWithStaff = Project(
// // //       //   id: project.id,
// // //       //   name: project.name,
// // //       //   description: project.description,
// // //       //   tags: project.tags,
// // //       //   durationDays: project.durationDays,
// // //       //   startDate: project.startDate,
// // //       //   endDate: project.endDate,
// // //       //   dueDate: project.dueDate,
// // //       //   priority: project.priority,
// // //       //   status: project.status,
// // //       //   organizationId: project.organizationId,
// // //       //   staffList: widget.organization.staff,
// // //       //   createdAt: project.createdAt,
// // //       //   updatedAt: project.updatedAt,
// // //       //   completionPercentage: project.completionPercentage,
// // //       //
// // //       // );
// // //       //
// // //       //
// // //       return WorkScheduleOverviewPage(
// // //         project: project,
// // //         organization: widget.organization,
// // //         userRole: widget.userRole,
// // //         sampleDesignCompleted: true,
// // //       );
// // //     }

// // //     // Stage 6: Technical Consultation
// // //     if (!stageState.techConsultationCompleted) {
// // //       return TechnicalConsultationPage(
// // //         project: project,
// // //         organization: widget.organization,
// // //         userRole: widget.userRole,
// // //       );
// // //     }

// // //     // Stage 7: Payment
// // //     if (!stageState.paymentCompleted) {
// // //       return PaymentPage(
// // //         project: project,
// // //         organization: widget.organization,
// // //         userRole: widget.userRole,
// // //       );
// // //     }

// // //     // Stage 8: Ordering Material (does NOT depend on Modular Units)
// // //     if (!stageState.orderingMaterialCompleted) {
// // //       return OrderMaterialPage(
// // //         project: project,
// // //         organization: widget.organization,
// // //         userRole: widget.userRole,
// // //         paymentCompleted: true,
// // //       );
// // //     }

// // //     // Stage 8.5: Modular Units (can be done in parallel or after ordering material)
// // //     if (!stageState.modularUnitsCompleted) {
// // //       return ModularUnitsPage(
// // //         project: project,
// // //         organization: widget.organization,
// // //         userRole: widget.userRole,
// // //       );
// // //     }

// // //     // Stage 10: Material Arrival
// // //     if (!stageState.materialArrivalCompleted) {
// // //       return MaterialCheckPage(
// // //         project: project,
// // //         organization: widget.organization,
// // //         userRole: widget.userRole,
// // //         ordermaterailCompleted: true,
// // //       );
// // //     }

// // //     // All stages completed - go to last stage
// // //     if (!stageState.installationCompleted) {
// // //       return InstallationPage(
// // //         project: project,
// // //         organization: widget.organization,
// // //         userRole: widget.userRole,
// // //       );
// // //     }
// // //     if (!stageState.QualityCheckCompleted) {
// // //       return QualityCheckOverviewPage(
// // //         project: project,
// // //         organization: widget.organization,
// // //         userRole: widget.userRole,
// // //       );
// // //     }
// // //     if (!stageState.CleaningCompleted) {
// // //       return CleaningOverviewPage(
// // //         project: project,
// // //         organization: widget.organization,
// // //         userRole: widget.userRole,
// // //       );
// // //     }
// // //     if (!stageState.projectDeliveryCompleted) {
// // //       return ProjectDeliveryPage(
// // //         project: project,
// // //         organizationId: widget.organization,
// // //         userRole: widget.userRole,
// // //       );
// // //     }
// // //     return ProjectDeliveryPage(
// // //       project: project,
// // //       organizationId: widget.organization,
// // //       userRole: widget.userRole,
// // //     );
// // //   }

// // //   void _showDeleteConfirmation(Project project) {
// // //     showDialog(
// // //       context: context,
// // //       builder: (dialogContext) => AlertDialog(
// // //         title: const Text('Delete Project'),
// // //         content: Text('Are you sure you want to delete "${project.name}"?'),
// // //         actions: [
// // //           TextButton(
// // //             onPressed: () => Navigator.pop(dialogContext),
// // //             child: const Text('Cancel'),
// // //           ),
// // //           TextButton(
// // //             onPressed: () {
// // //               Navigator.pop(dialogContext);
// // //               context.read<ProjectBloc>().add(DeleteProject(project.id));
// // //             },
// // //             child: const Text('Delete', style: TextStyle(color: Colors.red)),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   void _showEditProjectDialog(Project project) {
// // //     ToastHelper.showError(
// // //       'Edit feature is not available yet. Please contact support if needed.',
// // //     );
// // //   }

// // //   Widget _buildCompletionInfo(ResponsiveHelper responsive, String projectId) {
// // //     return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
// // //       builder: (context, state) {
// // //         if (state is! ProjectStageLoaded) {
// // //           return SizedBox.shrink();
// // //         }

// // //         final stageState = state.stageState;
// // //         DateTime? lastCompletedDate;
// // //         String lastCompletedStage = '';

// // //         // Find the most recent completion date
// // //         if (stageState.materialArrivalCompletedDate != null) {
// // //           lastCompletedDate = stageState.materialArrivalCompletedDate;
// // //           lastCompletedStage = 'Material Check';
// // //         } else if (stageState.orderingMaterialCompletedDate != null) {
// // //           lastCompletedDate = stageState.orderingMaterialCompletedDate;
// // //           lastCompletedStage = 'Order Material';
// // //         } else if (stageState.modularUnitsCompletedDate != null) {
// // //           lastCompletedDate = stageState.modularUnitsCompletedDate;
// // //           lastCompletedStage = 'Modular Units';
// // //         } else if (stageState.paymentCompletedDate != null) {
// // //           lastCompletedDate = stageState.paymentCompletedDate;
// // //           lastCompletedStage = 'Payment';
// // //         } else if (stageState.techConsultationCompletedDate != null) {
// // //           lastCompletedDate = stageState.techConsultationCompletedDate;
// // //           lastCompletedStage = 'Technical Consultation';
// // //         } else if (stageState.workScheduleCompletedDate != null) {
// // //           lastCompletedDate = stageState.workScheduleCompletedDate;
// // //           lastCompletedStage = 'Work Schedule';
// // //         } else if (stageState.sampleDesignCompletedDate != null) {
// // //           lastCompletedDate = stageState.sampleDesignCompletedDate;
// // //           lastCompletedStage = 'Sample Design';
// // //         } else if (stageState.siteMeasurementCompletedDate != null) {
// // //           lastCompletedDate = stageState.siteMeasurementCompletedDate;
// // //           lastCompletedStage = 'Site Measurement';
// // //         } else if (stageState.clientRequirementsCompletedDate != null) {
// // //           lastCompletedDate = stageState.clientRequirementsCompletedDate;
// // //           lastCompletedStage = 'Client Requirements';
// // //         } else if (stageState.prerequisitesCompletedDate != null) {
// // //           lastCompletedDate = stageState.prerequisitesCompletedDate;
// // //           lastCompletedStage = 'Prerequisites';
// // //         }

// // //         if (lastCompletedDate == null) {
// // //           return SizedBox.shrink();
// // //         }

// // //         return Container(
// // //           padding: EdgeInsets.symmetric(
// // //             horizontal: responsive.getSpacing(12),
// // //             vertical: responsive.getSpacing(8),
// // //           ),
// // //           decoration: BoxDecoration(
// // //             color: const Color(0xFFF0F9FF),
// // //             borderRadius: BorderRadius.circular(8),
// // //             border: Border.all(color: const Color(0xFF0EA5E9), width: 1),
// // //           ),
// // //           child: Row(
// // //             children: [
// // //               Icon(
// // //                 Icons.check_circle,
// // //                 color: const Color(0xFF0EA5E9),
// // //                 size: responsive.getIconSize(16),
// // //               ),
// // //               SizedBox(width: responsive.getSpacing(8)),
// // //               Expanded(
// // //                 child: Text(
// // //                   'Last completed: $lastCompletedStage on ${DateFormat('dd-MM-yyyy HH:mm').format(lastCompletedDate)}',
// // //                   style: TextStyle(
// // //                     fontSize: responsive.getFontSize(11),
// // //                     color: const Color(0xFF0369A1),
// // //                     fontWeight: FontWeight.w500,
// // //                   ),
// // //                   maxLines: 1,
// // //                   overflow: TextOverflow.ellipsis,
// // //                 ),
// // //               ),
// // //             ],
// // //           ),
// // //         );
// // //       },
// // //     );
// // //   }
// // // }
// // // import 'dart:async';
// // // import 'package:flutter/material.dart';
// // // import 'package:flutter_bloc/flutter_bloc.dart';
// // // import 'package:intl/intl.dart';
// // // import 'package:vertical_living/services/core/api_service_auth.dart';
// // // import 'package:vertical_living/services/project_service.dart';
// // // import 'package:vertical_living/views/project/Quality_check_page.dart';
// // // import 'package:vertical_living/views/project/cleaning_sanitation.dart';
// // // import 'package:vertical_living/views/project/installation_page.dart';
// // // import 'package:vertical_living/views/project/prerequisites_page.dart';
// // // import 'package:vertical_living/views/project/project_delivery.dart';
// // // import 'package:vertical_living/bloc/project/project_bloc.dart';
// // // import 'package:vertical_living/bloc/project/project_event.dart';
// // // import 'package:vertical_living/bloc/project/project_state.dart';
// // // import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
// // // import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
// // // import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
// // // import 'package:vertical_living/models/organization.dart';
// // // import 'package:vertical_living/models/project.dart';
// // // import 'package:vertical_living/models/user_role.dart';
// // // import 'package:vertical_living/utils/responsive_helper.dart';
// // // import 'package:vertical_living/utils/toast_helper.dart';
// // // import 'package:vertical_living/utils/error_helper.dart';
// // // import 'package:vertical_living/widgets/projects_drawer.dart';
// // // import 'package:vertical_living/theme/app_colors.dart';

// // // import '../dashboard/organization_details_page.dart';
// // // import '../dialogs/create_project_dialog.dart';
// // // import '../schedule/work_schedule_overview_page.dart';
// // // import 'client_requirments.dart';
// // // import 'site_measurement_page.dart';
// // // import 'sample_design_file_page.dart';
// // // import 'technical_consultation_page.dart';
// // // import 'payment_page.dart';
// // // import 'modular_units_page.dart';
// // // import 'order_material.dart';
// // // import 'material_check.dart';

// // // class ProjectsPage extends StatefulWidget {
// // //   final Organization organization;
// // //   final UserRole userRole;

// // //   const ProjectsPage({
// // //     Key? key,
// // //     required this.organization,
// // //     required this.userRole,
// // //   }) : super(key: key);

// // //   @override
// // //   State<ProjectsPage> createState() => _ProjectsPageState();
// // // }

// // // class _ProjectsPageState extends State<ProjectsPage> {
// // //   List<Project> _projects = [];
// // //   List<Project> _filtered = [];
// // //   final _searchCtrl = TextEditingController();
// // //   String _activeTab = 'All';

// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     _loadProjects();
// // //     _searchCtrl.addListener(_applyFilter);
// // //   }

// // //   @override
// // //   void dispose() {
// // //     _searchCtrl.dispose();
// // //     super.dispose();
// // //   }

// // //   void _loadProjects() =>
// // //       context.read<ProjectBloc>().add(GetAllProjects(widget.organization.id));

// // //   void _applyFilter() {
// // //     final q = _searchCtrl.text.toLowerCase();
// // //     setState(() {
// // //       _filtered = _projects.where((p) {
// // //         final match = p.name.toLowerCase().contains(q);
// // //         if (_activeTab == 'Active')
// // //           return match && p.completionPercentage < 100;
// // //         if (_activeTab == 'Done') return match && p.completionPercentage >= 100;
// // //         return match;
// // //       }).toList();
// // //     });
// // //   }

// // //   void _setTab(String tab) {
// // //     setState(() => _activeTab = tab);
// // //     _applyFilter();
// // //   }

// // //   void _showCreateProjectDialog() {
// // //     showDialog(
// // //       context: context,
// // //       builder: (ctx) => BlocProvider.value(
// // //         value: BlocProvider.of<ProjectBloc>(ctx),
// // //         child: CreateProjectDialog(organizationId: widget.organization.id),
// // //       ),
// // //     );
// // //   }

// // //   int get _total => _projects.length;
// // //   int get _done => _projects.where((p) => p.completionPercentage >= 100).length;
// // //   int get _active =>
// // //       _projects.where((p) => p.completionPercentage < 100).length;

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     final responsive = ResponsiveHelper(context);

// // //     return BlocProvider(
// // //       create: (_) => ProjectStageBloc(),
// // //       child: Scaffold(
// // //         backgroundColor: AppColors.bgItem,
// // //         drawer: ProjectsDrawer(
// // //           organizationName: widget.organization.name,
// // //           userRole: widget.userRole,
// // //           organization: widget.organization,
// // //         ),
// // //         floatingActionButton: GestureDetector(
// // //           onTap: _showCreateProjectDialog,
// // //           child: Container(
// // //             width: 56,
// // //             height: 56,
// // //             decoration: BoxDecoration(
// // //               gradient: const LinearGradient(
// // //                 begin: Alignment.topLeft,
// // //                 end: Alignment.bottomRight,
// // //                 colors: [
// // //                   Color(0xFF4B75F0),
// // //                   Color(0xFF7EA8FF),
// // //                   Color(0xFFA4B9FF),
// // //                 ],
// // //               ),
// // //               borderRadius: BorderRadius.circular(18),
// // //               boxShadow: [
// // //                 BoxShadow(
// // //                   color: AppColors.accentBlue.withOpacity(0.40),
// // //                   blurRadius: 16,
// // //                   spreadRadius: 1,
// // //                   offset: const Offset(0, 6),
// // //                 ),
// // //               ],
// // //             ),
// // //             child: const Icon(Icons.add_rounded, color: Colors.white, size: 26),
// // //           ),
// // //         ),
// // //         body: BlocListener<ProjectBloc, ProjectState>(
// // //           listener: (ctx, state) {
// // //             if (state is ProjectCreated) {
// // //               ToastHelper.showSuccess('Project created successfully!');
// // //               _loadProjects();
// // //             } else if (state is ProjectsLoaded) {
// // //               setState(() {
// // //                 _projects = state.projects
// // //                     .map((p) => Project.fromJson(p))
// // //                     .toList();
// // //                 _filtered = List.from(_projects);
// // //               });
// // //               _applyFilter();
// // //             } else if (state is ProjectDeleted) {
// // //               ToastHelper.showSuccess('Project deleted successfully!');
// // //               _loadProjects();
// // //             } else if (state is ProjectUpdated) {
// // //               ToastHelper.showSuccess('Project updated successfully!');
// // //               _loadProjects();
// // //             } else if (state is ProjectError) {
// // //               ToastHelper.showError(
// // //                 ErrorHelper.getUserFriendlyError(state.message, null),
// // //               );
// // //             }
// // //           },
// // //           child: BlocBuilder<ProjectBloc, ProjectState>(
// // //             builder: (ctx, state) {
// // //               if (state is ProjectLoading) {
// // //                 return const Center(
// // //                   child: CircularProgressIndicator(color: AppColors.accentBlue),
// // //                 );
// // //               }
// // //               return CustomScrollView(
// // //                 physics: const AlwaysScrollableScrollPhysics(),
// // //                 slivers: [
// // //                   SliverToBoxAdapter(child: _buildHeader(context)),
// // //                   if (_projects.isNotEmpty)
// // //                     SliverToBoxAdapter(
// // //                       child: Padding(
// // //                         padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
// // //                         child: Text(
// // //                           '${_filtered.length} project${_filtered.length == 1 ? '' : 's'}',
// // //                           style: const TextStyle(
// // //                             fontFamily: 'Poppins',
// // //                             fontSize: 11,
// // //                             fontWeight: FontWeight.w700,
// // //                             color: AppColors.textMuted,
// // //                             letterSpacing: 0.07,
// // //                           ),
// // //                         ),
// // //                       ),
// // //                     ),
// // //                   if (_projects.isEmpty)
// // //                     SliverFillRemaining(
// // //                       hasScrollBody: false,
// // //                       child: _buildEmptyState(),
// // //                     )
// // //                   else if (_filtered.isEmpty)
// // //                     SliverFillRemaining(
// // //                       hasScrollBody: false,
// // //                       child: Center(
// // //                         child: Column(
// // //                           mainAxisSize: MainAxisSize.min,
// // //                           children: const [
// // //                             Icon(
// // //                               Icons.search_off_rounded,
// // //                               size: 46,
// // //                               color: AppColors.textMuted,
// // //                             ),
// // //                             SizedBox(height: 12),
// // //                             Text(
// // //                               'No results found',
// // //                               style: TextStyle(
// // //                                 fontFamily: 'Poppins',
// // //                                 fontSize: 15,
// // //                                 fontWeight: FontWeight.w600,
// // //                                 color: AppColors.textSecond,
// // //                               ),
// // //                             ),
// // //                           ],
// // //                         ),
// // //                       ),
// // //                     )
// // //                   else
// // //                     SliverPadding(
// // //                       padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
// // //                       sliver: SliverList(
// // //                         delegate: SliverChildBuilderDelegate(
// // //                           (_, i) => _buildCard(responsive, _filtered[i]),
// // //                           childCount: _filtered.length,
// // //                         ),
// // //                       ),
// // //                     ),
// // //                 ],
// // //               );
// // //             },
// // //           ),
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   // ─────────────────────────────────────────────────────────────── HEADER ──

// // //   Widget _buildHeader(BuildContext context) {
// // //     return Container(
// // //       decoration: const BoxDecoration(
// // //         gradient: LinearGradient(
// // //           begin: Alignment.topLeft,
// // //           end: Alignment.bottomRight,
// // //           colors: [Color(0xFF4B75F0), Color(0xFF6B9BFF), Color(0xFFA8C0FF)],
// // //         ),
// // //         borderRadius: BorderRadius.only(
// // //           bottomLeft: Radius.circular(32),
// // //           bottomRight: Radius.circular(32),
// // //         ),
// // //       ),
// // //       child: SafeArea(
// // //         bottom: false,
// // //         child: Stack(
// // //           clipBehavior: Clip.hardEdge,
// // //           children: [
// // //             Positioned(right: -50, top: -50, child: _ring(200)),
// // //             Positioned(right: 10, top: 10, child: _ring(110, opacity: 0.08)),
// // //             Positioned(
// // //               left: -28,
// // //               bottom: 50,
// // //               child: Container(
// // //                 width: 80,
// // //                 height: 80,
// // //                 decoration: BoxDecoration(
// // //                   shape: BoxShape.circle,
// // //                   color: Colors.white.withOpacity(0.05),
// // //                 ),
// // //               ),
// // //             ),
// // //             Padding(
// // //               padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
// // //               child: Column(
// // //                 crossAxisAlignment: CrossAxisAlignment.start,
// // //                 mainAxisSize: MainAxisSize.min,
// // //                 children: [
// // //                   Row(
// // //                     children: [
// // //                       Builder(
// // //                         builder: (bCtx) => GestureDetector(
// // //                           onTap: () => Scaffold.of(bCtx).openDrawer(),
// // //                           child: _headerBtn(Icons.menu_rounded),
// // //                         ),
// // //                       ),
// // //                       const SizedBox(width: 12),
// // //                       const Expanded(
// // //                         child: Text(
// // //                           'Projects',
// // //                           style: TextStyle(
// // //                             fontFamily: 'Poppins',
// // //                             fontSize: 20,
// // //                             fontWeight: FontWeight.w700,
// // //                             color: Colors.white,
// // //                             letterSpacing: -0.3,
// // //                           ),
// // //                           overflow: TextOverflow.ellipsis,
// // //                           maxLines: 1,
// // //                         ),
// // //                       ),
// // //                       const SizedBox(width: 8),
// // //                       GestureDetector(
// // //                         onTap: () => Navigator.pushReplacement(
// // //                           context,
// // //                           MaterialPageRoute(
// // //                             builder: (_) => OrganizationDetailsPage(
// // //                               organization: widget.organization,
// // //                               userRole: widget.userRole,
// // //                             ),
// // //                           ),
// // //                         ),
// // //                         child: _headerBtn(
// // //                           Icons.arrow_back_ios_new_rounded,
// // //                           size: 16,
// // //                         ),
// // //                       ),
// // //                     ],
// // //                   ),
// // //                   const SizedBox(height: 20),
// // //                   Row(
// // //                     children: [
// // //                       _statPill(Icons.grid_view_rounded, '$_total', 'Total'),
// // //                       const SizedBox(width: 8),
// // //                       _statPill(
// // //                         Icons.check_circle_outline_rounded,
// // //                         '$_done',
// // //                         'Done',
// // //                       ),
// // //                       const SizedBox(width: 8),
// // //                       _statPill(Icons.timelapse_rounded, '$_active', 'Active'),
// // //                     ],
// // //                   ),
// // //                   const SizedBox(height: 16),
// // //                   Container(
// // //                     decoration: BoxDecoration(
// // //                       color: Colors.white.withOpacity(0.18),
// // //                       borderRadius: BorderRadius.circular(14),
// // //                       border: Border.all(color: Colors.white.withOpacity(0.28)),
// // //                     ),
// // //                     padding: const EdgeInsets.symmetric(
// // //                       horizontal: 14,
// // //                       vertical: 2,
// // //                     ),
// // //                     child: Row(
// // //                       children: [
// // //                         Icon(
// // //                           Icons.search_rounded,
// // //                           color: Colors.white.withOpacity(0.7),
// // //                           size: 18,
// // //                         ),
// // //                         const SizedBox(width: 10),
// // //                         Expanded(
// // //                           child: TextField(
// // //                             controller: _searchCtrl,
// // //                             style: const TextStyle(
// // //                               fontFamily: 'Poppins',
// // //                               fontSize: 13,
// // //                               color: Colors.white,
// // //                             ),
// // //                             decoration: InputDecoration(
// // //                               border: InputBorder.none,
// // //                               hintText: 'Search projects...',
// // //                               hintStyle: TextStyle(
// // //                                 fontFamily: 'Poppins',
// // //                                 fontSize: 13,
// // //                                 color: Colors.white.withOpacity(0.55),
// // //                               ),
// // //                               isDense: true,
// // //                               contentPadding: const EdgeInsets.symmetric(
// // //                                 vertical: 12,
// // //                               ),
// // //                             ),
// // //                           ),
// // //                         ),
// // //                       ],
// // //                     ),
// // //                   ),
// // //                   const SizedBox(height: 16),
// // //                   SingleChildScrollView(
// // //                     scrollDirection: Axis.horizontal,
// // //                     child: Row(
// // //                       children: ['All', 'Active', 'Done'].map((t) {
// // //                         final on = _activeTab == t;
// // //                         return Padding(
// // //                           padding: const EdgeInsets.only(right: 8),
// // //                           child: GestureDetector(
// // //                             onTap: () => _setTab(t),
// // //                             child: AnimatedContainer(
// // //                               duration: const Duration(milliseconds: 200),
// // //                               padding: const EdgeInsets.symmetric(
// // //                                 horizontal: 18,
// // //                                 vertical: 8,
// // //                               ),
// // //                               decoration: BoxDecoration(
// // //                                 color: on
// // //                                     ? Colors.white
// // //                                     : Colors.white.withOpacity(0.15),
// // //                                 borderRadius: BorderRadius.circular(99),
// // //                                 border: Border.all(
// // //                                   color: on
// // //                                       ? Colors.white
// // //                                       : Colors.white.withOpacity(0.25),
// // //                                 ),
// // //                                 boxShadow: on
// // //                                     ? [
// // //                                         BoxShadow(
// // //                                           color: Colors.black.withOpacity(0.10),
// // //                                           blurRadius: 8,
// // //                                           offset: const Offset(0, 2),
// // //                                         ),
// // //                                       ]
// // //                                     : [],
// // //                               ),
// // //                               child: Text(
// // //                                 t,
// // //                                 style: TextStyle(
// // //                                   fontFamily: 'Poppins',
// // //                                   fontSize: 12,
// // //                                   fontWeight: FontWeight.w600,
// // //                                   color: on
// // //                                       ? AppColors.accentBlue
// // //                                       : Colors.white,
// // //                                 ),
// // //                               ),
// // //                             ),
// // //                           ),
// // //                         );
// // //                       }).toList(),
// // //                     ),
// // //                   ),
// // //                 ],
// // //               ),
// // //             ),
// // //           ],
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   Widget _ring(double size, {double opacity = 0.1}) => Container(
// // //     width: size,
// // //     height: size,
// // //     decoration: BoxDecoration(
// // //       shape: BoxShape.circle,
// // //       border: Border.all(color: Colors.white.withOpacity(opacity), width: 1),
// // //     ),
// // //   );

// // //   Widget _headerBtn(IconData icon, {double size = 20}) => Container(
// // //     width: 40,
// // //     height: 40,
// // //     decoration: BoxDecoration(
// // //       color: Colors.white.withOpacity(0.18),
// // //       borderRadius: BorderRadius.circular(12),
// // //       border: Border.all(color: Colors.white.withOpacity(0.25)),
// // //     ),
// // //     child: Icon(icon, color: Colors.white, size: size),
// // //   );

// // //   Widget _statPill(IconData icon, String num, String label) => Expanded(
// // //     child: Container(
// // //       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
// // //       decoration: BoxDecoration(
// // //         color: Colors.white.withOpacity(0.15),
// // //         borderRadius: BorderRadius.circular(14),
// // //         border: Border.all(color: Colors.white.withOpacity(0.28)),
// // //       ),
// // //       child: Row(
// // //         mainAxisSize: MainAxisSize.min,
// // //         children: [
// // //           Container(
// // //             width: 28,
// // //             height: 28,
// // //             decoration: BoxDecoration(
// // //               color: Colors.white.withOpacity(0.2),
// // //               borderRadius: BorderRadius.circular(8),
// // //             ),
// // //             child: Icon(icon, color: Colors.white, size: 14),
// // //           ),
// // //           const SizedBox(width: 7),
// // //           Flexible(
// // //             child: Column(
// // //               crossAxisAlignment: CrossAxisAlignment.start,
// // //               mainAxisSize: MainAxisSize.min,
// // //               children: [
// // //                 Text(
// // //                   num,
// // //                   style: const TextStyle(
// // //                     fontFamily: 'Poppins',
// // //                     fontSize: 15,
// // //                     fontWeight: FontWeight.w800,
// // //                     color: Colors.white,
// // //                     height: 1,
// // //                   ),
// // //                 ),
// // //                 Text(
// // //                   label,
// // //                   style: TextStyle(
// // //                     fontFamily: 'Poppins',
// // //                     fontSize: 10,
// // //                     color: Colors.white.withOpacity(0.75),
// // //                     fontWeight: FontWeight.w500,
// // //                   ),
// // //                   overflow: TextOverflow.ellipsis,
// // //                   maxLines: 1,
// // //                 ),
// // //               ],
// // //             ),
// // //           ),
// // //         ],
// // //       ),
// // //     ),
// // //   );

// // //   // ───────────────────────────────────────────────────────────────── CARD ──

// // //   Widget _buildCard(ResponsiveHelper responsive, Project project) {
// // //     final isDone = project.completionPercentage >= 100;

// // //     return Container(
// // //       margin: const EdgeInsets.only(bottom: 14),
// // //       decoration: BoxDecoration(
// // //         color: Colors.white,
// // //         borderRadius: BorderRadius.circular(22),
// // //         border: Border.all(color: const Color(0xFFE0E7FF), width: 0.5),
// // //         boxShadow: [
// // //           BoxShadow(
// // //             color: AppColors.accentBlue.withOpacity(0.06),
// // //             blurRadius: 14,
// // //             offset: const Offset(0, 4),
// // //           ),
// // //         ],
// // //       ),
// // //       child: IntrinsicHeight(
// // //         child: Row(
// // //           crossAxisAlignment: CrossAxisAlignment.stretch,
// // //           children: [
// // //             Container(
// // //               width: 4,
// // //               decoration: BoxDecoration(
// // //                 gradient: LinearGradient(
// // //                   begin: Alignment.topCenter,
// // //                   end: Alignment.bottomCenter,
// // //                   colors: isDone
// // //                       ? [AppColors.accentBlue, const Color(0xFFA8C0FF)]
// // //                       : [AppColors.accentBlue, const Color(0xFFA8C0FF)],
// // //                 ),
// // //                 borderRadius: const BorderRadius.only(
// // //                   topLeft: Radius.circular(22),
// // //                   bottomLeft: Radius.circular(22),
// // //                 ),
// // //               ),
// // //             ),
// // //             Expanded(
// // //               child: Padding(
// // //                 padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
// // //                 child: Column(
// // //                   crossAxisAlignment: CrossAxisAlignment.start,
// // //                   mainAxisSize: MainAxisSize.min,
// // //                   children: [
// // //                     Row(
// // //                       crossAxisAlignment: CrossAxisAlignment.start,
// // //                       children: [
// // //                         Expanded(
// // //                           child: Column(
// // //                             crossAxisAlignment: CrossAxisAlignment.start,
// // //                             mainAxisSize: MainAxisSize.min,
// // //                             children: [
// // //                               Text(
// // //                                 project.name,
// // //                                 style: const TextStyle(
// // //                                   fontFamily: 'Poppins',
// // //                                   fontSize: 14,
// // //                                   fontWeight: FontWeight.w700,
// // //                                   color: Color(0xFF1E293B),
// // //                                   letterSpacing: -0.2,
// // //                                 ),
// // //                                 maxLines: 1,
// // //                                 overflow: TextOverflow.ellipsis,
// // //                               ),
// // //                               const SizedBox(height: 4),
// // //                               Row(
// // //                                 children: [
// // //                                   const Icon(
// // //                                     Icons.calendar_today_rounded,
// // //                                     size: 10,
// // //                                     color: AppColors.textMuted,
// // //                                   ),
// // //                                   const SizedBox(width: 4),
// // //                                   Flexible(
// // //                                     child: Text(
// // //                                       DateFormat(
// // //                                         'dd-MM-yyyy',
// // //                                       ).format(project.startDate),
// // //                                       style: const TextStyle(
// // //                                         fontFamily: 'Poppins',
// // //                                         fontSize: 11,
// // //                                         color: AppColors.textMuted,
// // //                                       ),
// // //                                       overflow: TextOverflow.ellipsis,
// // //                                       maxLines: 1,
// // //                                     ),
// // //                                   ),
// // //                                   Container(
// // //                                     margin: const EdgeInsets.symmetric(
// // //                                       horizontal: 5,
// // //                                     ),
// // //                                     width: 3,
// // //                                     height: 3,
// // //                                     decoration: const BoxDecoration(
// // //                                       shape: BoxShape.circle,
// // //                                       color: AppColors.textMuted,
// // //                                     ),
// // //                                   ),
// // //                                   Text(
// // //                                     '${project.durationDays}d',
// // //                                     style: const TextStyle(
// // //                                       fontFamily: 'Poppins',
// // //                                       fontSize: 11,
// // //                                       color: AppColors.textMuted,
// // //                                     ),
// // //                                   ),
// // //                                 ],
// // //                               ),
// // //                             ],
// // //                           ),
// // //                         ),
// // //                         const SizedBox(width: 8),
// // //                         Container(
// // //                           padding: const EdgeInsets.symmetric(
// // //                             horizontal: 10,
// // //                             vertical: 4,
// // //                           ),
// // //                           decoration: BoxDecoration(
// // //                             color: isDone
// // //                                 ? const Color(0xFFECFDF5)
// // //                                 : const Color(0xFFEEF3FF),
// // //                             borderRadius: BorderRadius.circular(99),
// // //                           ),
// // //                           child: Text(
// // //                             isDone ? 'Done' : 'Active',
// // //                             style: TextStyle(
// // //                               fontFamily: 'Poppins',
// // //                               fontSize: 10,
// // //                               fontWeight: FontWeight.w700,
// // //                               color: isDone
// // //                                   ? AppColors.accentBlue
// // //                                   : AppColors.accentBlue,
// // //                             ),
// // //                           ),
// // //                         ),
// // //                       ],
// // //                     ),
// // //                     const SizedBox(height: 12),
// // //                     Row(
// // //                       children: [
// // //                         const Text(
// // //                           'PROGRESS',
// // //                           style: TextStyle(
// // //                             fontFamily: 'Poppins',
// // //                             fontSize: 9,
// // //                             fontWeight: FontWeight.w700,
// // //                             color: AppColors.textMuted,
// // //                             letterSpacing: 0.07,
// // //                           ),
// // //                         ),
// // //                         const Spacer(),
// // //                         Text(
// // //                           '${project.completionPercentage.toStringAsFixed(0)}%',
// // //                           style: TextStyle(
// // //                             fontFamily: 'Poppins',
// // //                             fontSize: 12,
// // //                             fontWeight: FontWeight.w800,
// // //                             color: isDone
// // //                                 ? AppColors.accentBlue
// // //                                 : AppColors.accentBlue,
// // //                           ),
// // //                         ),
// // //                       ],
// // //                     ),
// // //                     const SizedBox(height: 5),
// // //                     ClipRRect(
// // //                       borderRadius: BorderRadius.circular(99),
// // //                       child: LinearProgressIndicator(
// // //                         value: (project.completionPercentage / 100).clamp(
// // //                           0.0,
// // //                           1.0,
// // //                         ),
// // //                         minHeight: 5,
// // //                         backgroundColor: AppColors.bgItem,
// // //                         valueColor: AlwaysStoppedAnimation<Color>(
// // //                           isDone ? AppColors.accentBlue : AppColors.accentBlue,
// // //                         ),
// // //                       ),
// // //                     ),
// // //                     const SizedBox(height: 12),
// // //                     Row(
// // //                       children: [
// // //                         _metaTile(
// // //                           'Start',
// // //                           DateFormat('dd MMM yy').format(project.startDate),
// // //                           isDone,
// // //                         ),
// // //                         const SizedBox(width: 6),
// // //                         _metaTile(
// // //                           'End',
// // //                           project.endDate != null
// // //                               ? DateFormat('dd MMM yy').format(project.endDate!)
// // //                               : 'N/A',
// // //                           isDone,
// // //                         ),
// // //                         const SizedBox(width: 6),
// // //                         _metaTile(
// // //                           'Duration',
// // //                           '${project.durationDays}d',
// // //                           isDone,
// // //                         ),
// // //                       ],
// // //                     ),
// // //                     const SizedBox(height: 12),
// // //                     BlocProvider(
// // //                       create: (_) =>
// // //                           ProjectStageBloc()..add(LoadProjectStage(project.id)),
// // //                       child: _buildStageInfo(isDone),
// // //                     ),
// // //                     const SizedBox(height: 12),
// // //                     Row(
// // //                       children: [
// // //                         _actionBtn(
// // //                           label: 'View',
// // //                           icon: Icons.visibility_rounded,
// // //                           bgColor: AppColors.bgItem,
// // //                           fgColor: AppColors.accentBlue,
// // //                           isGradient: false,
// // //                           onTap: () => _navigateToProjectDetails(project),
// // //                         ),
// // //                         const SizedBox(width: 6),
// // //                         _actionBtn(
// // //                           label: 'Delete',
// // //                           icon: Icons.delete_outline_rounded,
// // //                           bgColor: const Color(0xFFFEF2F2),
// // //                           fgColor: const Color(0xFFEF4444),
// // //                           isGradient: false,
// // //                           onTap: () => _showDeleteConfirmation(project),
// // //                         ),
// // //                         const SizedBox(width: 6),
// // //                         _actionBtn(
// // //                           label: 'Edit',
// // //                           icon: Icons.edit_rounded,
// // //                           bgColor: AppColors.accentBlue,
// // //                           fgColor: Colors.white,
// // //                           isGradient: true,
// // //                           onTap: () => _showEditProjectDialog(project),
// // //                         ),
// // //                       ],
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ),
// // //             ),
// // //           ],
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   Widget _metaTile(String label, String value, bool isDone) => Expanded(
// // //     child: Container(
// // //       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
// // //       decoration: BoxDecoration(
// // //         color: isDone ? const Color(0xFFF0FDF9) : AppColors.bgItem,
// // //         borderRadius: BorderRadius.circular(10),
// // //         border: Border.all(
// // //           color: isDone ? const Color(0xFFCCFBEF) : const Color(0xFFE8EEFF),
// // //         ),
// // //       ),
// // //       child: Column(
// // //         crossAxisAlignment: CrossAxisAlignment.start,
// // //         mainAxisSize: MainAxisSize.min,
// // //         children: [
// // //           Text(
// // //             label,
// // //             style: const TextStyle(
// // //               fontFamily: 'Poppins',
// // //               fontSize: 9,
// // //               fontWeight: FontWeight.w600,
// // //               color: AppColors.textMuted,
// // //               letterSpacing: 0.05,
// // //             ),
// // //           ),
// // //           const SizedBox(height: 2),
// // //           Text(
// // //             value,
// // //             style: const TextStyle(
// // //               fontFamily: 'Poppins',
// // //               fontSize: 11,
// // //               fontWeight: FontWeight.w700,
// // //               color: Color(0xFF1E293B),
// // //             ),
// // //             maxLines: 1,
// // //             overflow: TextOverflow.ellipsis,
// // //           ),
// // //         ],
// // //       ),
// // //     ),
// // //   );

// // //   Widget _actionBtn({
// // //     required String label,
// // //     required IconData icon,
// // //     required Color bgColor,
// // //     required Color fgColor,
// // //     required bool isGradient,
// // //     required VoidCallback onTap,
// // //   }) => Expanded(
// // //     child: GestureDetector(
// // //       onTap: onTap,
// // //       child: Container(
// // //         padding: const EdgeInsets.symmetric(vertical: 9),
// // //         decoration: BoxDecoration(
// // //           color: isGradient ? null : bgColor,
// // //           gradient: isGradient
// // //               ? const LinearGradient(
// // //                   colors: [Color(0xFF4B75F0), Color(0xFF7EA8FF)],
// // //                   begin: Alignment.topLeft,
// // //                   end: Alignment.bottomRight,
// // //                 )
// // //               : null,
// // //           borderRadius: BorderRadius.circular(10),
// // //           boxShadow: isGradient
// // //               ? [
// // //                   BoxShadow(
// // //                     color: AppColors.accentBlue.withOpacity(0.30),
// // //                     blurRadius: 8,
// // //                     offset: const Offset(0, 3),
// // //                   ),
// // //                 ]
// // //               : [],
// // //           border: isGradient
// // //               ? null
// // //               : Border.all(
// // //                   color: bgColor == AppColors.bgItem
// // //                       ? const Color(0xFFE8EEFF)
// // //                       : const Color(0xFFFEE2E2),
// // //                 ),
// // //         ),
// // //         child: Row(
// // //           mainAxisAlignment: MainAxisAlignment.center,
// // //           mainAxisSize: MainAxisSize.min,
// // //           children: [
// // //             Icon(icon, size: 12, color: fgColor),
// // //             const SizedBox(width: 4),
// // //             Flexible(
// // //               child: Text(
// // //                 label,
// // //                 style: TextStyle(
// // //                   fontFamily: 'Poppins',
// // //                   fontSize: 11,
// // //                   fontWeight: FontWeight.w600,
// // //                   color: fgColor,
// // //                 ),
// // //                 overflow: TextOverflow.ellipsis,
// // //                 maxLines: 1,
// // //               ),
// // //             ),
// // //           ],
// // //         ),
// // //       ),
// // //     ),
// // //   );

// // //   Widget _buildStageInfo(bool isDone) {
// // //     return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
// // //       builder: (_, state) {
// // //         if (state is! ProjectStageLoaded) return const SizedBox.shrink();
// // //         final s = state.stageState;
// // //         DateTime? date;
// // //         String stage = '';

// // //         if (s.materialArrivalCompletedDate != null) {
// // //           date = s.materialArrivalCompletedDate;
// // //           stage = 'Material Check';
// // //         } else if (s.orderingMaterialCompletedDate != null) {
// // //           date = s.orderingMaterialCompletedDate;
// // //           stage = 'Order Material';
// // //         } else if (s.modularUnitsCompletedDate != null) {
// // //           date = s.modularUnitsCompletedDate;
// // //           stage = 'Modular Units';
// // //         } else if (s.paymentCompletedDate != null) {
// // //           date = s.paymentCompletedDate;
// // //           stage = 'Payment';
// // //         } else if (s.techConsultationCompletedDate != null) {
// // //           date = s.techConsultationCompletedDate;
// // //           stage = 'Tech Consultation';
// // //         } else if (s.workScheduleCompletedDate != null) {
// // //           date = s.workScheduleCompletedDate;
// // //           stage = 'Work Schedule';
// // //         } else if (s.sampleDesignCompletedDate != null) {
// // //           date = s.sampleDesignCompletedDate;
// // //           stage = 'Sample Design';
// // //         } else if (s.siteMeasurementCompletedDate != null) {
// // //           date = s.siteMeasurementCompletedDate;
// // //           stage = 'Site Measurement';
// // //         } else if (s.clientRequirementsCompletedDate != null) {
// // //           date = s.clientRequirementsCompletedDate;
// // //           stage = 'Client Requirements';
// // //         } else if (s.prerequisitesCompletedDate != null) {
// // //           date = s.prerequisitesCompletedDate;
// // //           stage = 'Prerequisites';
// // //         }

// // //         if (date == null) return const SizedBox.shrink();

// // //         return Container(
// // //           padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
// // //           decoration: BoxDecoration(
// // //             color: isDone ? const Color(0xFFF0FDF9) : AppColors.bgItem,
// // //             borderRadius: BorderRadius.circular(10),
// // //             border: Border.all(
// // //               color: isDone ? const Color(0xFFCCFBEF) : const Color(0xFFE8EEFF),
// // //             ),
// // //           ),
// // //           child: Row(
// // //             children: [
// // //               Container(
// // //                 width: 18,
// // //                 height: 18,
// // //                 decoration: BoxDecoration(
// // //                   gradient: LinearGradient(
// // //                     colors: isDone
// // //                         ? [AppColors.accentBlue, const Color(0xFFA8C0FF)]
// // //                         : [AppColors.accentBlue, const Color(0xFFA8C0FF)],
// // //                   ),
// // //                   borderRadius: BorderRadius.circular(5),
// // //                 ),
// // //                 child: const Icon(
// // //                   Icons.check_rounded,
// // //                   size: 11,
// // //                   color: Colors.white,
// // //                 ),
// // //               ),
// // //               const SizedBox(width: 8),
// // //               Expanded(
// // //                 child: Text(
// // //                   'Last: $stage · ${DateFormat('dd-MM-yyyy HH:mm').format(date)}',
// // //                   style: TextStyle(
// // //                     fontFamily: 'Poppins',
// // //                     fontSize: 10,
// // //                     fontWeight: FontWeight.w500,
// // //                     color: isDone ? AppColors.accentBlue : AppColors.accentBlue,
// // //                   ),
// // //                   maxLines: 1,
// // //                   overflow: TextOverflow.ellipsis,
// // //                 ),
// // //               ),
// // //             ],
// // //           ),
// // //         );
// // //       },
// // //     );
// // //   }

// // //   Widget _buildEmptyState() => Center(
// // //     child: Padding(
// // //       padding: const EdgeInsets.symmetric(horizontal: 40),
// // //       child: Column(
// // //         mainAxisSize: MainAxisSize.min,
// // //         children: [
// // //           Container(
// // //             width: 76,
// // //             height: 76,
// // //             decoration: BoxDecoration(
// // //               gradient: const LinearGradient(
// // //                 colors: [AppColors.accentBlue, Color(0xFFA8C0FF)],
// // //                 begin: Alignment.topLeft,
// // //                 end: Alignment.bottomRight,
// // //               ),
// // //               borderRadius: BorderRadius.circular(22),
// // //               boxShadow: [
// // //                 BoxShadow(
// // //                   color: AppColors.accentBlue.withOpacity(0.25),
// // //                   blurRadius: 18,
// // //                   offset: const Offset(0, 8),
// // //                 ),
// // //               ],
// // //             ),
// // //             child: const Icon(
// // //               Icons.folder_open_rounded,
// // //               size: 36,
// // //               color: Colors.white,
// // //             ),
// // //           ),
// // //           const SizedBox(height: 18),
// // //           const Text(
// // //             'No Projects Yet',
// // //             style: TextStyle(
// // //               fontFamily: 'Poppins',
// // //               fontSize: 17,
// // //               fontWeight: FontWeight.w700,
// // //               color: Color(0xFF1E293B),
// // //             ),
// // //             textAlign: TextAlign.center,
// // //           ),
// // //           const SizedBox(height: 8),
// // //           const Text(
// // //             'Tap the + button to create your first project.',
// // //             textAlign: TextAlign.center,
// // //             style: TextStyle(
// // //               fontFamily: 'Poppins',
// // //               fontSize: 13,
// // //               color: AppColors.textMuted,
// // //               height: 1.5,
// // //             ),
// // //           ),
// // //         ],
// // //       ),
// // //     ),
// // //   );

// // //   // ──────────────────────────────────────────────────────────── NAVIGATION ──

// // //   void _navigateToProjectDetails(Project project) async {
// // //     final bloc = ProjectStageBloc();
// // //     bloc.add(LoadProjectStage(project.id));
// // //     await for (final state in bloc.stream) {
// // //       if (state is ProjectStageLoaded) {
// // //         Navigator.push(
// // //           context,
// // //           MaterialPageRoute(
// // //             builder: (_) => _nextStage(state.stageState, project),
// // //           ),
// // //         );
// // //         break;
// // //       } else if (state is ProjectStageError) {
// // //         Navigator.push(
// // //           context,
// // //           MaterialPageRoute(
// // //             builder: (_) => ProjectPrerequisitesPage(
// // //               project: project,
// // //               organization: widget.organization,
// // //               userRole: widget.userRole,
// // //             ),
// // //           ),
// // //         );
// // //         break;
// // //       }
// // //     }
// // //   }

// // //   Widget _nextStage(dynamic s, Project p) {
// // //     if (!s.prerequisitesCompleted)
// // //       return ProjectPrerequisitesPage(
// // //         project: p,
// // //         organization: widget.organization,
// // //         userRole: widget.userRole,
// // //       );
// // //     if (!s.clientRequirementsCompleted)
// // //       return ClientRequirementPage(
// // //         project: p,
// // //         organization: widget.organization,
// // //         userRole: widget.userRole,
// // //       );
// // //     if (!s.siteMeasurementCompleted)
// // //       return SiteMeasurementPage(
// // //         project: p,
// // //         organization: widget.organization,
// // //         userRole: widget.userRole,
// // //         prerequisitesCompleted: true,
// // //       );
// // //     if (!s.sampleDesignCompleted)
// // //       return SampleDesignFilesPage(
// // //         project: p,
// // //         organization: widget.organization,
// // //         userRole: widget.userRole,
// // //         siteMeasurementCompleted: true,
// // //       );
// // //     if (!s.workScheduleCompleted)
// // //       return WorkScheduleOverviewPage(
// // //         project: p,
// // //         organization: widget.organization,
// // //         userRole: widget.userRole,
// // //         sampleDesignCompleted: true,
// // //       );
// // //     if (!s.techConsultationCompleted)
// // //       return TechnicalConsultationPage(
// // //         project: p,
// // //         organization: widget.organization,
// // //         userRole: widget.userRole,
// // //       );
// // //     if (!s.paymentCompleted)
// // //       return PaymentPage(
// // //         project: p,
// // //         organization: widget.organization,
// // //         userRole: widget.userRole,
// // //       );
// // //     if (!s.orderingMaterialCompleted)
// // //       return OrderMaterialPage(
// // //         project: p,
// // //         organization: widget.organization,
// // //         userRole: widget.userRole,
// // //         paymentCompleted: true,
// // //       );
// // //     if (!s.modularUnitsCompleted)
// // //       return ModularUnitsPage(
// // //         project: p,
// // //         organization: widget.organization,
// // //         userRole: widget.userRole,
// // //       );
// // //     if (!s.materialArrivalCompleted)
// // //       return MaterialCheckPage(
// // //         project: p,
// // //         organization: widget.organization,
// // //         userRole: widget.userRole,
// // //         ordermaterailCompleted: true,
// // //       );
// // //     if (!s.installationCompleted)
// // //       return InstallationPage(
// // //         project: p,
// // //         organization: widget.organization,
// // //         userRole: widget.userRole,
// // //       );
// // //     if (!s.QualityCheckCompleted)
// // //       return QualityCheckOverviewPage(
// // //         project: p,
// // //         organization: widget.organization,
// // //         userRole: widget.userRole,
// // //       );
// // //     if (!s.CleaningCompleted)
// // //       return CleaningOverviewPage(
// // //         project: p,
// // //         organization: widget.organization,
// // //         userRole: widget.userRole,
// // //       );
// // //     return ProjectDeliveryPage(
// // //       project: p,
// // //       organizationId: widget.organization,
// // //       userRole: widget.userRole,
// // //     );
// // //   }

// // //   // ───────────────────────────────────────────────────────── DELETE DIALOG ──

// // //   void _showDeleteConfirmation(Project project) {
// // //     showDialog(
// // //       context: context,
// // //       builder: (ctx) => AlertDialog(
// // //         backgroundColor: AppColors.bgCard,
// // //         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
// // //         titlePadding: EdgeInsets.zero,
// // //         title: Container(
// // //           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
// // //           decoration: const BoxDecoration(
// // //             gradient: AppColors.gradient,
// // //             borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
// // //           ),
// // //           child: Row(
// // //             children: [
// // //               Expanded(
// // //                 child: Text(
// // //                   'Delete "${project.name}"?',
// // //                   style: const TextStyle(
// // //                     fontFamily: 'Poppins',
// // //                     fontWeight: FontWeight.w600,
// // //                     fontSize: 14,
// // //                     color: Colors.white,
// // //                   ),
// // //                   maxLines: 1,
// // //                   overflow: TextOverflow.ellipsis,
// // //                 ),
// // //               ),
// // //               GestureDetector(
// // //                 onTap: () => Navigator.pop(ctx),
// // //                 child: const Icon(Icons.close, color: Colors.white, size: 18),
// // //               ),
// // //             ],
// // //           ),
// // //         ),
// // //         content: const Text(
// // //           'This action cannot be undone. Are you sure?',
// // //           style: TextStyle(
// // //             fontFamily: 'Poppins',
// // //             fontSize: 13,
// // //             color: AppColors.textSecond,
// // //           ),
// // //         ),
// // //         actions: [
// // //           TextButton(
// // //             onPressed: () => Navigator.pop(ctx),
// // //             child: const Text(
// // //               'Cancel',
// // //               style: TextStyle(
// // //                 fontFamily: 'Poppins',
// // //                 color: AppColors.textSecond,
// // //               ),
// // //             ),
// // //           ),
// // //           GestureDetector(
// // //             onTap: () {
// // //               Navigator.pop(ctx);
// // //               context.read<ProjectBloc>().add(DeleteProject(project.id));
// // //             },
// // //             child: Container(
// // //               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
// // //               decoration: BoxDecoration(
// // //                 color: const Color(0xFFEF4444),
// // //                 borderRadius: BorderRadius.circular(10),
// // //               ),
// // //               child: const Text(
// // //                 'Delete',
// // //                 style: TextStyle(
// // //                   fontFamily: 'Poppins',
// // //                   color: Colors.white,
// // //                   fontWeight: FontWeight.w600,
// // //                 ),
// // //               ),
// // //             ),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   // ───────────────────────────────────────────────────────────── EDIT DIALOG ──

// // //   void _showEditProjectDialog(Project project) {
// // //     showDialog(
// // //       context: context,
// // //       barrierDismissible: false,
// // //       builder: (ctx) => _EditProjectDialog(
// // //         project: project,
// // //         onUpdated: () {
// // //           ToastHelper.showSuccess('Project updated successfully!');
// // //           _loadProjects();
// // //         },
// // //       ),
// // //     );
// // //   }
// // // }

// // // // ═══════════════════════════════════════════════════════════════════════════════
// // // //  EDIT PROJECT DIALOG
// // // // ═══════════════════════════════════════════════════════════════════════════════

// // // class _EditProjectDialog extends StatefulWidget {
// // //   final Project project;
// // //   final VoidCallback onUpdated;

// // //   const _EditProjectDialog({required this.project, required this.onUpdated});

// // //   @override
// // //   State<_EditProjectDialog> createState() => _EditProjectDialogState();
// // // }

// // // class _EditProjectDialogState extends State<_EditProjectDialog> {
// // //   final _formKey = GlobalKey<FormState>();
// // //   bool _loading = false;
// // //   bool _acceptedTerms = false;

// // //   // Controllers pre-filled from project
// // //   late final TextEditingController _nameCtrl;
// // //   late final TextEditingController _clientCtrl;
// // //   late final TextEditingController _emailCtrl;
// // //   late final TextEditingController _whatsappCtrl;
// // //   late final TextEditingController _locationCtrl;
// // //   late final TextEditingController _budgetCtrl;
// // //   late final TextEditingController _descCtrl;
// // //   late final TextEditingController _durationCtrl;

// // //   late DateTime _startDate;
// // //   DateTime? _endDate;
// // //   late DateTime _dueDate;
// // //   String _priority = 'none';
// // //   String _status = 'Active';
// // //   String? _designType;

// // //   final _priorities = ['none', 'low', 'medium', 'high', 'urgent'];
// // //   final _statuses = ['Active', 'On Hold', 'Completed', 'Cancelled'];
// // //   final _designTypes = ['Modular', 'Semi-Modular', 'Civil', 'Turnkey', 'Other'];

// // //   static const String _termsText = '''
// // // Terms & Conditions – Vertical Living

// // // By proceeding with project creation, you agree to the following:

// // // Payment Milestones
// // // - Booking Advance: INR 10,000 (fixed) – Site visit, discussion, proposal
// // // - Design Approval: INR 15,000 (fixed) – 2D/3D design, site measurement, BOQ
// // // - Procurement: 80% of total – Material purchase, fabrication initiation
// // // - Execution: 10% of total – Installation, finishing, electrical/plumbing
// // // - Handover: 10% of total – Snag closure, cleaning, final handover

// // // Payment Terms & Conditions
// // // - Delayed Payments: Interest of 2% per month applies after 5 working days.
// // // - GST: Added as applicable by law.
// // // - Forfeiture Clause: If the next milestone is not paid within 7 days, previous fixed payments (INR 25,000) are forfeited. Vertical Living reserves the right to suspend the project.
// // // - Legal Validity: Acceptance via digital/physical signature or email is enforceable under the IT Act, 2000.

// // // By selecting "I accept Terms & Conditions", you confirm that you have read, understood, and agreed to the terms above.
// // // ''';

// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     final p = widget.project;
// // //     _nameCtrl = TextEditingController(text: p.name);
// // //     _clientCtrl = TextEditingController(text: '');
// // //     _emailCtrl = TextEditingController(text: '');
// // //     _whatsappCtrl = TextEditingController(text: '');
// // //     _locationCtrl = TextEditingController(text: '');
// // //     _budgetCtrl = TextEditingController(text: '');
// // //     _descCtrl = TextEditingController(text: p.description ?? '');
// // //     _durationCtrl = TextEditingController(text: p.durationDays.toString());
// // //     _startDate = p.startDate;
// // //     _endDate = p.endDate;
// // //     _dueDate = p.dueDate ?? DateTime.now().add(const Duration(days: 15));
// // //     _priority = 'none';
// // //     _status = 'Active';
// // //     _designType = null;
// // //   }

// // //   @override
// // //   void dispose() {
// // //     _nameCtrl.dispose();
// // //     _clientCtrl.dispose();
// // //     _emailCtrl.dispose();
// // //     _whatsappCtrl.dispose();
// // //     _locationCtrl.dispose();
// // //     _budgetCtrl.dispose();
// // //     _descCtrl.dispose();
// // //     _durationCtrl.dispose();
// // //     super.dispose();
// // //   }

// // //   Future<void> _pickDate(
// // //     BuildContext context, {
// // //     required DateTime initial,
// // //     required ValueChanged<DateTime> onPicked,
// // //   }) async {
// // //     final picked = await showDatePicker(
// // //       context: context,
// // //       initialDate: initial,
// // //       firstDate: DateTime(2020),
// // //       lastDate: DateTime(2035),
// // //       builder: (ctx, child) => Theme(
// // //         data: Theme.of(ctx).copyWith(
// // //           colorScheme: const ColorScheme.light(
// // //             primary: AppColors.accentBlue,
// // //             onPrimary: Colors.white,
// // //             surface: Colors.white,
// // //             onSurface: AppColors.textPrimary,
// // //           ),
// // //         ),
// // //         child: child!,
// // //       ),
// // //     );
// // //     if (picked != null) onPicked(picked);
// // //   }

// // //   Future<void> _submit() async {
// // //     if (!_formKey.currentState!.validate()) return;
// // //     if (!_acceptedTerms) {
// // //       ToastHelper.showError('Please accept the Terms & Conditions');
// // //       return;
// // //     }
// // //     setState(() => _loading = true);
// // //     try {
// // //       final service = ApiService();
// // //       final res = await service.updateProject(
// // //         projectId: widget.project.id,
// // //         projectName: _nameCtrl.text.trim(),
// // //         description: _descCtrl.text.trim(),
// // //         tags: [],
// // //         startDate: _startDate,
// // //         endDate: _endDate ?? _startDate,
// // //         dueDate: _dueDate,
// // //         durationInDays: int.tryParse(_durationCtrl.text) ?? 15,
// // //         priority: _priority,
// // //         status: _status,
// // //       );
// // //       if (!mounted) return;
// // //       if (res.success) {
// // //         Navigator.pop(context);
// // //         widget.onUpdated();
// // //       } else {
// // //         ToastHelper.showError(res.message);
// // //       }
// // //     } catch (e) {
// // //       if (mounted) ToastHelper.showError('Something went wrong: $e');
// // //     } finally {
// // //       if (mounted) setState(() => _loading = false);
// // //     }
// // //   }

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     final screenW = MediaQuery.of(context).size.width;
// // //     final screenH = MediaQuery.of(context).size.height;

// // //     return Dialog(
// // //       backgroundColor: Colors.transparent,
// // //       insetPadding: EdgeInsets.symmetric(
// // //         horizontal: screenW * 0.04,
// // //         vertical: 24,
// // //       ),
// // //       child: ConstrainedBox(
// // //         constraints: BoxConstraints(
// // //           maxWidth: screenW * 0.92,
// // //           maxHeight: screenH * 0.88,
// // //         ),
// // //         child: Container(
// // //           decoration: BoxDecoration(
// // //             color: Colors.white,
// // //             borderRadius: BorderRadius.circular(20),
// // //             boxShadow: [
// // //               BoxShadow(
// // //                 color: AppColors.accentBlue.withOpacity(0.12),
// // //                 blurRadius: 24,
// // //                 offset: const Offset(0, 8),
// // //               ),
// // //             ],
// // //           ),
// // //           child: Column(
// // //             mainAxisSize: MainAxisSize.min,
// // //             children: [
// // //               // ── Gradient title bar ──────────────────────────────────
// // //               Container(
// // //                 padding: const EdgeInsets.symmetric(
// // //                   horizontal: 16,
// // //                   vertical: 14,
// // //                 ),
// // //                 decoration: const BoxDecoration(
// // //                   gradient: AppColors.gradient,
// // //                   borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
// // //                 ),
// // //                 child: Row(
// // //                   children: [
// // //                     Container(
// // //                       width: 32,
// // //                       height: 32,
// // //                       decoration: BoxDecoration(
// // //                         color: Colors.white.withOpacity(0.2),
// // //                         borderRadius: BorderRadius.circular(8),
// // //                       ),
// // //                       child: const Icon(
// // //                         Icons.edit_rounded,
// // //                         color: Colors.white,
// // //                         size: 16,
// // //                       ),
// // //                     ),
// // //                     const SizedBox(width: 10),
// // //                     const Expanded(
// // //                       child: Text(
// // //                         'Edit Project',
// // //                         style: TextStyle(
// // //                           fontFamily: 'Poppins',
// // //                           fontSize: 16,
// // //                           fontWeight: FontWeight.w700,
// // //                           color: Colors.white,
// // //                         ),
// // //                       ),
// // //                     ),
// // //                     GestureDetector(
// // //                       onTap: () => Navigator.pop(context),
// // //                       child: Container(
// // //                         width: 30,
// // //                         height: 30,
// // //                         decoration: BoxDecoration(
// // //                           color: Colors.white.withOpacity(0.2),
// // //                           borderRadius: BorderRadius.circular(8),
// // //                         ),
// // //                         child: const Icon(
// // //                           Icons.close,
// // //                           color: Colors.white,
// // //                           size: 16,
// // //                         ),
// // //                       ),
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ),

// // //               // ── Scrollable form body ────────────────────────────────
// // //               Flexible(
// // //                 child: SingleChildScrollView(
// // //                   padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
// // //                   child: Form(
// // //                     key: _formKey,
// // //                     child: Column(
// // //                       crossAxisAlignment: CrossAxisAlignment.start,
// // //                       children: [
// // //                         // Row 1: Project Name + Client Name
// // //                         _rowFields([
// // //                           _field(
// // //                             controller: _nameCtrl,
// // //                             label: 'Project Name',
// // //                             icon: Icons.folder_outlined,
// // //                             validator: (v) => (v == null || v.trim().isEmpty)
// // //                                 ? 'Required'
// // //                                 : null,
// // //                           ),
// // //                           _field(
// // //                             controller: _clientCtrl,
// // //                             label: 'Client Name',
// // //                             icon: Icons.person_outline,
// // //                           ),
// // //                         ]),
// // //                         const SizedBox(height: 12),

// // //                         // Row 2: Email + WhatsApp
// // //                         _rowFields([
// // //                           _field(
// // //                             controller: _emailCtrl,
// // //                             label: 'Email',
// // //                             icon: Icons.email_outlined,
// // //                             type: TextInputType.emailAddress,
// // //                           ),
// // //                           _field(
// // //                             controller: _whatsappCtrl,
// // //                             label: 'WhatsApp Number',
// // //                             icon: Icons.phone_outlined,
// // //                             type: TextInputType.phone,
// // //                           ),
// // //                         ]),
// // //                         const SizedBox(height: 12),

// // //                         // Row 3: Location + Budget
// // //                         _rowFields([
// // //                           _field(
// // //                             controller: _locationCtrl,
// // //                             label: 'Location',
// // //                             icon: Icons.location_on_outlined,
// // //                           ),
// // //                           _field(
// // //                             controller: _budgetCtrl,
// // //                             label: 'Budget',
// // //                             icon: Icons.currency_rupee,
// // //                             type: TextInputType.number,
// // //                           ),
// // //                         ]),
// // //                         const SizedBox(height: 12),

// // //                         // Row 4: Design Type + Duration
// // //                         _rowFields([
// // //                           _dropdownField(
// // //                             label: 'Design Type',
// // //                             icon: Icons.design_services_outlined,
// // //                             value: _designType,
// // //                             items: _designTypes,
// // //                             onChanged: (v) => setState(() => _designType = v),
// // //                           ),
// // //                           _field(
// // //                             controller: _durationCtrl,
// // //                             label: 'Duration (days)',
// // //                             icon: Icons.timer_outlined,
// // //                             type: TextInputType.number,
// // //                             readOnly: true,
// // //                           ),
// // //                         ]),
// // //                         const SizedBox(height: 12),

// // //                         // Description full width
// // //                         _sectionLabel('Description'),
// // //                         const SizedBox(height: 6),
// // //                         TextFormField(
// // //                           controller: _descCtrl,
// // //                           maxLines: 3,
// // //                           style: const TextStyle(
// // //                             fontFamily: 'Poppins',
// // //                             fontSize: 13,
// // //                             color: AppColors.textPrimary,
// // //                           ),
// // //                           decoration: _inputDecor(
// // //                             'Brief project overview',
// // //                             Icons.description_outlined,
// // //                           ),
// // //                         ),
// // //                         const SizedBox(height: 12),

// // //                         // Date pickers row
// // //                         _sectionLabel('Dates'),
// // //                         const SizedBox(height: 6),
// // //                         Row(
// // //                           children: [
// // //                             Expanded(
// // //                               child: _datePicker(
// // //                                 label: 'Start Date',
// // //                                 date: _startDate,
// // //                                 onTap: () => _pickDate(
// // //                                   context,
// // //                                   initial: _startDate,
// // //                                   onPicked: (d) =>
// // //                                       setState(() => _startDate = d),
// // //                                 ),
// // //                               ),
// // //                             ),
// // //                             const SizedBox(width: 8),
// // //                             Expanded(
// // //                               child: _datePicker(
// // //                                 label: 'End Date',
// // //                                 date: _endDate,
// // //                                 onTap: () => _pickDate(
// // //                                   context,
// // //                                   initial: _endDate ?? DateTime.now(),
// // //                                   onPicked: (d) => setState(() => _endDate = d),
// // //                                 ),
// // //                               ),
// // //                             ),
// // //                             const SizedBox(width: 8),
// // //                             Expanded(
// // //                               child: _datePicker(
// // //                                 label: 'Due Date',
// // //                                 date: _dueDate,
// // //                                 onTap: () => _pickDate(
// // //                                   context,
// // //                                   initial: _dueDate,
// // //                                   onPicked: (d) => setState(() => _dueDate = d),
// // //                                 ),
// // //                               ),
// // //                             ),
// // //                           ],
// // //                         ),
// // //                         const SizedBox(height: 12),

// // //                         // Priority + Status
// // //                         _rowFields([
// // //                           _dropdownField(
// // //                             label: 'Priority',
// // //                             icon: Icons.flag_outlined,
// // //                             value: _priority,
// // //                             items: _priorities,
// // //                             onChanged: (v) =>
// // //                                 setState(() => _priority = v ?? 'none'),
// // //                           ),
// // //                           _dropdownField(
// // //                             label: 'Status',
// // //                             icon: Icons.info_outline,
// // //                             value: _status,
// // //                             items: _statuses,
// // //                             onChanged: (v) =>
// // //                                 setState(() => _status = v ?? 'Active'),
// // //                           ),
// // //                         ]),
// // //                         const SizedBox(height: 14),

// // //                         // Terms & Conditions box
// // //                         _sectionLabel('Terms & Conditions – Vertical Living'),
// // //                         const SizedBox(height: 6),
// // //                         Container(
// // //                           height: 160,
// // //                           padding: const EdgeInsets.all(12),
// // //                           decoration: BoxDecoration(
// // //                             color: AppColors.bgItem,
// // //                             borderRadius: BorderRadius.circular(10),
// // //                             border: Border.all(
// // //                               color: AppColors.borderColor.withOpacity(0.2),
// // //                             ),
// // //                           ),
// // //                           child: SingleChildScrollView(
// // //                             child: Text(
// // //                               _termsText,
// // //                               style: const TextStyle(
// // //                                 fontFamily: 'Poppins',
// // //                                 fontSize: 11,
// // //                                 color: AppColors.textSecond,
// // //                                 height: 1.6,
// // //                               ),
// // //                             ),
// // //                           ),
// // //                         ),
// // //                         const SizedBox(height: 10),

// // //                         // Accept checkbox
// // //                         GestureDetector(
// // //                           onTap: () =>
// // //                               setState(() => _acceptedTerms = !_acceptedTerms),
// // //                           child: Row(
// // //                             children: [
// // //                               Container(
// // //                                 width: 20,
// // //                                 height: 20,
// // //                                 decoration: BoxDecoration(
// // //                                   color: _acceptedTerms
// // //                                       ? AppColors.accentBlue
// // //                                       : Colors.white,
// // //                                   borderRadius: BorderRadius.circular(5),
// // //                                   border: Border.all(
// // //                                     color: _acceptedTerms
// // //                                         ? AppColors.accentBlue
// // //                                         : AppColors.borderColor.withOpacity(
// // //                                             0.4,
// // //                                           ),
// // //                                     width: 1.5,
// // //                                   ),
// // //                                 ),
// // //                                 child: _acceptedTerms
// // //                                     ? const Icon(
// // //                                         Icons.check,
// // //                                         size: 13,
// // //                                         color: Colors.white,
// // //                                       )
// // //                                     : null,
// // //                               ),
// // //                               const SizedBox(width: 10),
// // //                               const Flexible(
// // //                                 child: Text(
// // //                                   'I accept Terms & Conditions',
// // //                                   style: TextStyle(
// // //                                     fontFamily: 'Poppins',
// // //                                     fontSize: 13,
// // //                                     color: AppColors.textPrimary,
// // //                                     fontWeight: FontWeight.w500,
// // //                                   ),
// // //                                 ),
// // //                               ),
// // //                             ],
// // //                           ),
// // //                         ),
// // //                         const SizedBox(height: 16),
// // //                       ],
// // //                     ),
// // //                   ),
// // //                 ),
// // //               ),

// // //               // ── Sticky bottom action bar ────────────────────────────
// // //               Container(
// // //                 padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
// // //                 decoration: BoxDecoration(
// // //                   color: Colors.white,
// // //                   border: Border(
// // //                     top: BorderSide(
// // //                       color: AppColors.borderColor.withOpacity(0.15),
// // //                     ),
// // //                   ),
// // //                   borderRadius: const BorderRadius.vertical(
// // //                     bottom: Radius.circular(20),
// // //                   ),
// // //                 ),
// // //                 child: Row(
// // //                   children: [
// // //                     Expanded(
// // //                       child: GestureDetector(
// // //                         onTap: () => Navigator.pop(context),
// // //                         child: Container(
// // //                           padding: const EdgeInsets.symmetric(vertical: 13),
// // //                           decoration: BoxDecoration(
// // //                             color: AppColors.bgItem,
// // //                             borderRadius: BorderRadius.circular(12),
// // //                             border: Border.all(
// // //                               color: AppColors.borderColor.withOpacity(0.25),
// // //                             ),
// // //                           ),
// // //                           child: const Center(
// // //                             child: Text(
// // //                               'Cancel',
// // //                               style: TextStyle(
// // //                                 fontFamily: 'Poppins',
// // //                                 fontWeight: FontWeight.w600,
// // //                                 fontSize: 13,
// // //                                 color: AppColors.textSecond,
// // //                               ),
// // //                             ),
// // //                           ),
// // //                         ),
// // //                       ),
// // //                     ),
// // //                     const SizedBox(width: 10),
// // //                     Expanded(
// // //                       flex: 2,
// // //                       child: GestureDetector(
// // //                         onTap: _loading ? null : _submit,
// // //                         child: Container(
// // //                           padding: const EdgeInsets.symmetric(vertical: 13),
// // //                           decoration: BoxDecoration(
// // //                             gradient: _loading
// // //                                 ? null
// // //                                 : const LinearGradient(
// // //                                     colors: [
// // //                                       Color(0xFF4B75F0),
// // //                                       Color(0xFF7EA8FF),
// // //                                     ],
// // //                                     begin: Alignment.topLeft,
// // //                                     end: Alignment.bottomRight,
// // //                                   ),
// // //                             color: _loading
// // //                                 ? AppColors.textMuted.withOpacity(0.3)
// // //                                 : null,
// // //                             borderRadius: BorderRadius.circular(12),
// // //                             boxShadow: _loading
// // //                                 ? []
// // //                                 : [
// // //                                     BoxShadow(
// // //                                       color: AppColors.accentBlue.withOpacity(
// // //                                         0.30,
// // //                                       ),
// // //                                       blurRadius: 10,
// // //                                       offset: const Offset(0, 4),
// // //                                     ),
// // //                                   ],
// // //                           ),
// // //                           child: Center(
// // //                             child: _loading
// // //                                 ? const SizedBox(
// // //                                     width: 18,
// // //                                     height: 18,
// // //                                     child: CircularProgressIndicator(
// // //                                       strokeWidth: 2,
// // //                                       color: Colors.white,
// // //                                     ),
// // //                                   )
// // //                                 : const Text(
// // //                                     'Update Project',
// // //                                     style: TextStyle(
// // //                                       fontFamily: 'Poppins',
// // //                                       fontWeight: FontWeight.w700,
// // //                                       fontSize: 13,
// // //                                       color: Colors.white,
// // //                                     ),
// // //                                   ),
// // //                           ),
// // //                         ),
// // //                       ),
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ),
// // //             ],
// // //           ),
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   // ── Form helpers ──────────────────────────────────────────────────────────

// // //   Widget _sectionLabel(String text) => Text(
// // //     text,
// // //     style: const TextStyle(
// // //       fontFamily: 'Poppins',
// // //       fontSize: 12,
// // //       fontWeight: FontWeight.w600,
// // //       color: AppColors.textSecond,
// // //     ),
// // //   );

// // //   /// Two fields side by side — each always Expanded so they split evenly
// // //   Widget _rowFields(List<Widget> fields) => Row(
// // //     children:
// // //         fields
// // //             .map((f) => Expanded(child: f))
// // //             .expand((w) => [w, const SizedBox(width: 8)])
// // //             .toList()
// // //           ..removeLast(),
// // //   );

// // //   Widget _field({
// // //     required TextEditingController controller,
// // //     required String label,
// // //     required IconData icon,
// // //     TextInputType? type,
// // //     bool readOnly = false,
// // //     String? Function(String?)? validator,
// // //   }) {
// // //     return Column(
// // //       crossAxisAlignment: CrossAxisAlignment.start,
// // //       children: [
// // //         _sectionLabel(label),
// // //         const SizedBox(height: 4),
// // //         TextFormField(
// // //           controller: controller,
// // //           keyboardType: type,
// // //           readOnly: readOnly,
// // //           validator: validator,
// // //           style: const TextStyle(
// // //             fontFamily: 'Poppins',
// // //             fontSize: 13,
// // //             color: AppColors.textPrimary,
// // //           ),
// // //           decoration: _inputDecor(label, icon),
// // //         ),
// // //       ],
// // //     );
// // //   }

// // //   Widget _dropdownField({
// // //     required String label,
// // //     required IconData icon,
// // //     required String? value,
// // //     required List<String> items,
// // //     required ValueChanged<String?> onChanged,
// // //   }) {
// // //     return Column(
// // //       crossAxisAlignment: CrossAxisAlignment.start,
// // //       children: [
// // //         _sectionLabel(label),
// // //         const SizedBox(height: 4),
// // //         DropdownButtonFormField<String>(
// // //           value: items.contains(value) ? value : null,
// // //           isExpanded: true,
// // //           dropdownColor: Colors.white,
// // //           style: const TextStyle(
// // //             fontFamily: 'Poppins',
// // //             fontSize: 13,
// // //             color: AppColors.textPrimary,
// // //           ),
// // //           decoration: _inputDecor('Select $label', icon),
// // //           items: items
// // //               .map(
// // //                 (v) => DropdownMenuItem(
// // //                   value: v,
// // //                   child: Text(
// // //                     v,
// // //                     style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
// // //                     overflow: TextOverflow.ellipsis,
// // //                   ),
// // //                 ),
// // //               )
// // //               .toList(),
// // //           onChanged: onChanged,
// // //         ),
// // //       ],
// // //     );
// // //   }

// // //   Widget _datePicker({
// // //     required String label,
// // //     required DateTime? date,
// // //     required VoidCallback onTap,
// // //   }) {
// // //     return GestureDetector(
// // //       onTap: onTap,
// // //       child: Column(
// // //         crossAxisAlignment: CrossAxisAlignment.start,
// // //         children: [
// // //           _sectionLabel(label),
// // //           const SizedBox(height: 4),
// // //           Container(
// // //             padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
// // //             decoration: BoxDecoration(
// // //               color: AppColors.bgItem,
// // //               borderRadius: BorderRadius.circular(10),
// // //               border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
// // //             ),
// // //             child: Row(
// // //               children: [
// // //                 const Icon(
// // //                   Icons.calendar_today_outlined,
// // //                   color: AppColors.accentBlue,
// // //                   size: 14,
// // //                 ),
// // //                 const SizedBox(width: 6),
// // //                 Flexible(
// // //                   child: Text(
// // //                     date != null
// // //                         ? DateFormat('dd-MM-yyyy').format(date)
// // //                         : 'dd-mm-yyyy',
// // //                     style: TextStyle(
// // //                       fontFamily: 'Poppins',
// // //                       fontSize: 11,
// // //                       color: date != null
// // //                           ? AppColors.textPrimary
// // //                           : AppColors.textMuted,
// // //                       fontWeight: FontWeight.w500,
// // //                     ),
// // //                     overflow: TextOverflow.ellipsis,
// // //                   ),
// // //                 ),
// // //               ],
// // //             ),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   InputDecoration _inputDecor(String hint, IconData icon) => InputDecoration(
// // //     hintText: hint,
// // //     hintStyle: const TextStyle(
// // //       fontFamily: 'Poppins',
// // //       color: AppColors.textMuted,
// // //       fontSize: 12,
// // //     ),
// // //     prefixIcon: Icon(icon, color: AppColors.accentBlue, size: 16),
// // //     filled: true,
// // //     fillColor: AppColors.bgItem,
// // //     border: OutlineInputBorder(
// // //       borderRadius: BorderRadius.circular(10),
// // //       borderSide: BorderSide.none,
// // //     ),
// // //     enabledBorder: OutlineInputBorder(
// // //       borderRadius: BorderRadius.circular(10),
// // //       borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
// // //     ),
// // //     focusedBorder: OutlineInputBorder(
// // //       borderRadius: BorderRadius.circular(10),
// // //       borderSide: BorderSide(color: AppColors.accentBlue.withOpacity(0.4)),
// // //     ),
// // //     errorBorder: OutlineInputBorder(
// // //       borderRadius: BorderRadius.circular(10),
// // //       borderSide: const BorderSide(color: Color(0xFFEF4444)),
// // //     ),
// // //     isDense: true,
// // //     contentPadding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
// // //   );
// // // }
// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:intl/intl.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';
// import 'package:vertical_living/services/project_service.dart';
// import 'package:vertical_living/views/project/Quality_check_page.dart';
// import 'package:vertical_living/views/project/cleaning_sanitation.dart';
// import 'package:vertical_living/views/project/installation_page.dart';
// import 'package:vertical_living/views/project/prerequisites_page.dart';
// import 'package:vertical_living/views/project/project_delivery.dart';
// import 'package:vertical_living/bloc/project/project_bloc.dart';
// import 'package:vertical_living/bloc/project/project_event.dart';
// import 'package:vertical_living/bloc/project/project_state.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/project.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/utils/error_helper.dart';
// import 'package:vertical_living/widgets/projects_drawer.dart';
// import 'package:vertical_living/theme/app_colors.dart';

// import '../dashboard/organization_details_page.dart';
// import '../dialogs/create_project_dialog.dart';
// import '../schedule/work_schedule_overview_page.dart';
// import 'client_requirments.dart';
// import 'site_measurement_page.dart';
// import 'sample_design_file_page.dart';
// import 'technical_consultation_page.dart';
// import 'payment_page.dart';
// import 'modular_units_page.dart';
// import 'order_material.dart';
// import 'material_check.dart';

// class ProjectsPage extends StatefulWidget {
//   final Organization organization;
//   final UserRole userRole;

//   const ProjectsPage({
//     Key? key,
//     required this.organization,
//     required this.userRole,
//   }) : super(key: key);

//   @override
//   State<ProjectsPage> createState() => _ProjectsPageState();
// }

// class _ProjectsPageState extends State<ProjectsPage> {
//   List<Project> _projects = [];
//   List<Project> _filtered = [];
//   final _searchCtrl = TextEditingController();
//   String _activeTab = 'All';

//   @override
//   void initState() {
//     super.initState();
//     _loadProjects();
//     _searchCtrl.addListener(_applyFilter);
//   }

//   @override
//   void dispose() {
//     _searchCtrl.dispose();
//     super.dispose();
//   }

//   void _loadProjects() =>
//       context.read<ProjectBloc>().add(GetAllProjects(widget.organization.id));

//   void _applyFilter() {
//     final q = _searchCtrl.text.toLowerCase();
//     setState(() {
//       _filtered = _projects.where((p) {
//         final match = p.name.toLowerCase().contains(q);
//         if (_activeTab == 'Active')
//           return match && p.completionPercentage < 100;
//         if (_activeTab == 'Done') return match && p.completionPercentage >= 100;
//         return match;
//       }).toList();
//     });
//   }

//   void _setTab(String tab) {
//     setState(() => _activeTab = tab);
//     _applyFilter();
//   }

//   void _showCreateProjectDialog() {
//     showDialog(
//       context: context,
//       builder: (ctx) => BlocProvider.value(
//         value: BlocProvider.of<ProjectBloc>(ctx),
//         child: CreateProjectDialog(organizationId: widget.organization.id),
//       ),
//     );
//   }

//   int get _total => _projects.length;
//   int get _done => _projects.where((p) => p.completionPercentage >= 100).length;
//   int get _active =>
//       _projects.where((p) => p.completionPercentage < 100).length;

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);

//     return BlocProvider(
//       create: (_) => ProjectStageBloc(),
//       child: Scaffold(
//         backgroundColor: AppColors.bgItem,
//         drawer: ProjectsDrawer(
//           organizationName: widget.organization.name,
//           userRole: widget.userRole,
//           organization: widget.organization,
//         ),
//         floatingActionButton: GestureDetector(
//           onTap: _showCreateProjectDialog,
//           child: Container(
//             width: 56,
//             height: 56,
//             decoration: BoxDecoration(
//               gradient: const LinearGradient(
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//                 colors: [
//                   Color(0xFF4B75F0),
//                   Color(0xFF7EA8FF),
//                   Color(0xFFA4B9FF),
//                 ],
//               ),
//               borderRadius: BorderRadius.circular(18),
//               boxShadow: [
//                 BoxShadow(
//                   color: AppColors.accentBlue.withOpacity(0.40),
//                   blurRadius: 16,
//                   spreadRadius: 1,
//                   offset: const Offset(0, 6),
//                 ),
//               ],
//             ),
//             child: const Icon(Icons.add_rounded, color: Colors.white, size: 26),
//           ),
//         ),
//         body: BlocListener<ProjectBloc, ProjectState>(
//           listener: (ctx, state) {
//             if (state is ProjectCreated) {
//               ToastHelper.showSuccess('Project created successfully!');
//               _loadProjects();
//             } else if (state is ProjectsLoaded) {
//               setState(() {
//                 _projects = state.projects
//                     .map((p) => Project.fromJson(p))
//                     .toList();
//                 _filtered = List.from(_projects);
//               });
//               _applyFilter();
//             } else if (state is ProjectDeleted) {
//               ToastHelper.showSuccess('Project deleted successfully!');
//               _loadProjects();
//             } else if (state is ProjectUpdated) {
//               ToastHelper.showSuccess('Project updated successfully!');
//               _loadProjects();
//             } else if (state is ProjectError) {
//               ToastHelper.showError(
//                 ErrorHelper.getUserFriendlyError(state.message, null),
//               );
//             }
//           },
//           child: BlocBuilder<ProjectBloc, ProjectState>(
//             builder: (ctx, state) {
//               if (state is ProjectLoading) {
//                 return const Center(
//                   child: CircularProgressIndicator(color: AppColors.accentBlue),
//                 );
//               }
//               return CustomScrollView(
//                 physics: const AlwaysScrollableScrollPhysics(),
//                 slivers: [
//                   SliverToBoxAdapter(child: _buildHeader(context)),
//                   if (_projects.isNotEmpty)
//                     SliverToBoxAdapter(
//                       child: Padding(
//                         padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
//                         child: Text(
//                           '${_filtered.length} project${_filtered.length == 1 ? '' : 's'}',
//                           style: const TextStyle(
//                             fontFamily: 'Poppins',
//                             fontSize: 11,
//                             fontWeight: FontWeight.w700,
//                             color: AppColors.textMuted,
//                             letterSpacing: 0.07,
//                           ),
//                         ),
//                       ),
//                     ),
//                   if (_projects.isEmpty)
//                     SliverFillRemaining(
//                       hasScrollBody: false,
//                       child: _buildEmptyState(),
//                     )
//                   else if (_filtered.isEmpty)
//                     SliverFillRemaining(
//                       hasScrollBody: false,
//                       child: Center(
//                         child: Column(
//                           mainAxisSize: MainAxisSize.min,
//                           children: const [
//                             Icon(
//                               Icons.search_off_rounded,
//                               size: 46,
//                               color: AppColors.textMuted,
//                             ),
//                             SizedBox(height: 12),
//                             Text(
//                               'No results found',
//                               style: TextStyle(
//                                 fontFamily: 'Poppins',
//                                 fontSize: 15,
//                                 fontWeight: FontWeight.w600,
//                                 color: AppColors.textSecond,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     )
//                   else
//                     SliverPadding(
//                       padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
//                       sliver: SliverList(
//                         delegate: SliverChildBuilderDelegate(
//                           (_, i) => _buildCard(responsive, _filtered[i]),
//                           childCount: _filtered.length,
//                         ),
//                       ),
//                     ),
//                 ],
//               );
//             },
//           ),
//         ),
//       ),
//     );
//   }

//   // ─────────────────────────────────────────────────────────────── HEADER ──

//   Widget _buildHeader(BuildContext context) {
//     return Container(
//       decoration: const BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [Color(0xFF4B75F0), Color(0xFF6B9BFF), Color(0xFFA8C0FF)],
//         ),
//         borderRadius: BorderRadius.only(
//           bottomLeft: Radius.circular(32),
//           bottomRight: Radius.circular(32),
//         ),
//       ),
//       child: SafeArea(
//         bottom: false,
//         child: Stack(
//           clipBehavior: Clip.hardEdge,
//           children: [
//             Positioned(right: -50, top: -50, child: _ring(200)),
//             Positioned(right: 10, top: 10, child: _ring(110, opacity: 0.08)),
//             Positioned(
//               left: -28,
//               bottom: 50,
//               child: Container(
//                 width: 80,
//                 height: 80,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   color: Colors.white.withOpacity(0.05),
//                 ),
//               ),
//             ),
//             Padding(
//               padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Row(
//                     children: [
//                       Builder(
//                         builder: (bCtx) => GestureDetector(
//                           onTap: () => Scaffold.of(bCtx).openDrawer(),
//                           child: _headerBtn(Icons.menu_rounded),
//                         ),
//                       ),
//                       const SizedBox(width: 12),
//                       const Expanded(
//                         child: Text(
//                           'Projects',
//                           style: TextStyle(
//                             fontFamily: 'Poppins',
//                             fontSize: 20,
//                             fontWeight: FontWeight.w700,
//                             color: Colors.white,
//                             letterSpacing: -0.3,
//                           ),
//                           overflow: TextOverflow.ellipsis,
//                           maxLines: 1,
//                         ),
//                       ),
//                       const SizedBox(width: 8),
//                       GestureDetector(
//                         onTap: () => Navigator.pushReplacement(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) => OrganizationDetailsPage(
//                               organization: widget.organization,
//                               userRole: widget.userRole,
//                             ),
//                           ),
//                         ),
//                         child: _headerBtn(
//                           Icons.arrow_back_ios_new_rounded,
//                           size: 16,
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 20),
//                   Row(
//                     children: [
//                       _statPill(Icons.grid_view_rounded, '$_total', 'Total'),
//                       const SizedBox(width: 8),
//                       _statPill(
//                         Icons.check_circle_outline_rounded,
//                         '$_done',
//                         'Done',
//                       ),
//                       const SizedBox(width: 8),
//                       _statPill(Icons.timelapse_rounded, '$_active', 'Active'),
//                     ],
//                   ),
//                   const SizedBox(height: 16),
//                   Container(
//                     decoration: BoxDecoration(
//                       color: Colors.white.withOpacity(0.18),
//                       borderRadius: BorderRadius.circular(14),
//                       border: Border.all(color: Colors.white.withOpacity(0.28)),
//                     ),
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 14,
//                       vertical: 2,
//                     ),
//                     child: Row(
//                       children: [
//                         Icon(
//                           Icons.search_rounded,
//                           color: Colors.white.withOpacity(0.7),
//                           size: 18,
//                         ),
//                         const SizedBox(width: 10),
//                         Expanded(
//                           child: TextField(
//                             controller: _searchCtrl,
//                             style: const TextStyle(
//                               fontFamily: 'Poppins',
//                               fontSize: 13,
//                               color: Colors.white,
//                             ),
//                             decoration: InputDecoration(
//                               border: InputBorder.none,
//                               hintText: 'Search projects...',
//                               hintStyle: TextStyle(
//                                 fontFamily: 'Poppins',
//                                 fontSize: 13,
//                                 color: Colors.white.withOpacity(0.55),
//                               ),
//                               isDense: true,
//                               contentPadding: const EdgeInsets.symmetric(
//                                 vertical: 12,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(height: 16),
//                   SingleChildScrollView(
//                     scrollDirection: Axis.horizontal,
//                     child: Row(
//                       children: ['All', 'Active', 'Done'].map((t) {
//                         final on = _activeTab == t;
//                         return Padding(
//                           padding: const EdgeInsets.only(right: 8),
//                           child: GestureDetector(
//                             onTap: () => _setTab(t),
//                             child: AnimatedContainer(
//                               duration: const Duration(milliseconds: 200),
//                               padding: const EdgeInsets.symmetric(
//                                 horizontal: 18,
//                                 vertical: 8,
//                               ),
//                               decoration: BoxDecoration(
//                                 color: on
//                                     ? Colors.white
//                                     : Colors.white.withOpacity(0.15),
//                                 borderRadius: BorderRadius.circular(99),
//                                 border: Border.all(
//                                   color: on
//                                       ? Colors.white
//                                       : Colors.white.withOpacity(0.25),
//                                 ),
//                                 boxShadow: on
//                                     ? [
//                                         BoxShadow(
//                                           color: Colors.black.withOpacity(0.10),
//                                           blurRadius: 8,
//                                           offset: const Offset(0, 2),
//                                         ),
//                                       ]
//                                     : [],
//                               ),
//                               child: Text(
//                                 t,
//                                 style: TextStyle(
//                                   fontFamily: 'Poppins',
//                                   fontSize: 12,
//                                   fontWeight: FontWeight.w600,
//                                   color: on
//                                       ? AppColors.accentBlue
//                                       : Colors.white,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         );
//                       }).toList(),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _ring(double size, {double opacity = 0.1}) => Container(
//     width: size,
//     height: size,
//     decoration: BoxDecoration(
//       shape: BoxShape.circle,
//       border: Border.all(color: Colors.white.withOpacity(opacity), width: 1),
//     ),
//   );

//   Widget _headerBtn(IconData icon, {double size = 20}) => Container(
//     width: 40,
//     height: 40,
//     decoration: BoxDecoration(
//       color: Colors.white.withOpacity(0.18),
//       borderRadius: BorderRadius.circular(12),
//       border: Border.all(color: Colors.white.withOpacity(0.25)),
//     ),
//     child: Icon(icon, color: Colors.white, size: size),
//   );

//   Widget _statPill(IconData icon, String num, String label) => Expanded(
//     child: Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.15),
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: Colors.white.withOpacity(0.28)),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Container(
//             width: 28,
//             height: 28,
//             decoration: BoxDecoration(
//               color: Colors.white.withOpacity(0.2),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Icon(icon, color: Colors.white, size: 14),
//           ),
//           const SizedBox(width: 7),
//           Flexible(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Text(
//                   num,
//                   style: const TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: 15,
//                     fontWeight: FontWeight.w800,
//                     color: Colors.white,
//                     height: 1,
//                   ),
//                 ),
//                 Text(
//                   label,
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: 10,
//                     color: Colors.white.withOpacity(0.75),
//                     fontWeight: FontWeight.w500,
//                   ),
//                   overflow: TextOverflow.ellipsis,
//                   maxLines: 1,
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     ),
//   );

//   // ───────────────────────────────────────────────────────────────── CARD ──

//   Widget _buildCard(ResponsiveHelper responsive, Project project) {
//     final isDone = project.completionPercentage >= 100;

//     return Container(
//       margin: const EdgeInsets.only(bottom: 14),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(22),
//         border: Border.all(color: const Color(0xFFE0E7FF), width: 0.5),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.accentBlue.withOpacity(0.06),
//             blurRadius: 14,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: IntrinsicHeight(
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             Container(
//               width: 4,
//               decoration: const BoxDecoration(
//                 gradient: LinearGradient(
//                   begin: Alignment.topCenter,
//                   end: Alignment.bottomCenter,
//                   colors: [Color(0xFF4B75F0), Color(0xFFA8C0FF)],
//                 ),
//                 borderRadius: BorderRadius.only(
//                   topLeft: Radius.circular(22),
//                   bottomLeft: Radius.circular(22),
//                 ),
//               ),
//             ),
//             Expanded(
//               child: Padding(
//                 padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Row(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             mainAxisSize: MainAxisSize.min,
//                             children: [
//                               Text(
//                                 project.name,
//                                 style: const TextStyle(
//                                   fontFamily: 'Poppins',
//                                   fontSize: 14,
//                                   fontWeight: FontWeight.w700,
//                                   color: Color(0xFF1E293B),
//                                   letterSpacing: -0.2,
//                                 ),
//                                 maxLines: 1,
//                                 overflow: TextOverflow.ellipsis,
//                               ),
//                               const SizedBox(height: 4),
//                               Row(
//                                 children: [
//                                   const Icon(
//                                     Icons.calendar_today_rounded,
//                                     size: 10,
//                                     color: AppColors.textMuted,
//                                   ),
//                                   const SizedBox(width: 4),
//                                   Flexible(
//                                     child: Text(
//                                       DateFormat(
//                                         'dd-MM-yyyy',
//                                       ).format(project.startDate),
//                                       style: const TextStyle(
//                                         fontFamily: 'Poppins',
//                                         fontSize: 11,
//                                         color: AppColors.textMuted,
//                                       ),
//                                       overflow: TextOverflow.ellipsis,
//                                       maxLines: 1,
//                                     ),
//                                   ),
//                                   Container(
//                                     margin: const EdgeInsets.symmetric(
//                                       horizontal: 5,
//                                     ),
//                                     width: 3,
//                                     height: 3,
//                                     decoration: const BoxDecoration(
//                                       shape: BoxShape.circle,
//                                       color: AppColors.textMuted,
//                                     ),
//                                   ),
//                                   Text(
//                                     '${project.durationDays}d',
//                                     style: const TextStyle(
//                                       fontFamily: 'Poppins',
//                                       fontSize: 11,
//                                       color: AppColors.textMuted,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                         ),
//                         const SizedBox(width: 8),
//                         // ── STATUS BADGE: Done = blue gradient bg, Active = light blue ──
//                         Container(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 10,
//                             vertical: 4,
//                           ),
//                           decoration: BoxDecoration(
//                             gradient: isDone
//                                 ? const LinearGradient(
//                                     colors: [
//                                       Color(0xFF4B75F0),
//                                       Color(0xFF7EA8FF),
//                                     ],
//                                     begin: Alignment.topLeft,
//                                     end: Alignment.bottomRight,
//                                   )
//                                 : null,
//                             color: isDone ? null : const Color(0xFFEEF3FF),
//                             borderRadius: BorderRadius.circular(99),
//                           ),
//                           child: Text(
//                             isDone ? 'Done' : 'Active',
//                             style: TextStyle(
//                               fontFamily: 'Poppins',
//                               fontSize: 10,
//                               fontWeight: FontWeight.w700,
//                               color: isDone
//                                   ? Colors.white
//                                   : AppColors.accentBlue,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 12),
//                     Row(
//                       children: [
//                         const Text(
//                           'PROGRESS',
//                           style: TextStyle(
//                             fontFamily: 'Poppins',
//                             fontSize: 9,
//                             fontWeight: FontWeight.w700,
//                             color: AppColors.textMuted,
//                             letterSpacing: 0.07,
//                           ),
//                         ),
//                         const Spacer(),
//                         Text(
//                           '${project.completionPercentage.toStringAsFixed(0)}%',
//                           style: const TextStyle(
//                             fontFamily: 'Poppins',
//                             fontSize: 12,
//                             fontWeight: FontWeight.w800,
//                             color: AppColors.accentBlue,
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 5),
//                     ClipRRect(
//                       borderRadius: BorderRadius.circular(99),
//                       child: LinearProgressIndicator(
//                         value: (project.completionPercentage / 100).clamp(
//                           0.0,
//                           1.0,
//                         ),
//                         minHeight: 5,
//                         backgroundColor: AppColors.bgItem,
//                         valueColor: const AlwaysStoppedAnimation<Color>(
//                           AppColors.accentBlue,
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 12),
//                     Row(
//                       children: [
//                         _metaTile(
//                           'Start',
//                           DateFormat('dd MMM yy').format(project.startDate),
//                           isDone,
//                         ),
//                         const SizedBox(width: 6),
//                         _metaTile(
//                           'End',
//                           project.endDate != null
//                               ? DateFormat('dd MMM yy').format(project.endDate!)
//                               : 'N/A',
//                           isDone,
//                         ),
//                         const SizedBox(width: 6),
//                         _metaTile(
//                           'Duration',
//                           '${project.durationDays}d',
//                           isDone,
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 12),
//                     BlocProvider(
//                       create: (_) =>
//                           ProjectStageBloc()..add(LoadProjectStage(project.id)),
//                       child: _buildStageInfo(isDone),
//                     ),
//                     const SizedBox(height: 12),
//                     Row(
//                       children: [
//                         _actionBtn(
//                           label: 'View',
//                           icon: Icons.visibility_rounded,
//                           bgColor: AppColors.bgItem,
//                           fgColor: AppColors.accentBlue,
//                           isGradient: false,
//                           onTap: () => _navigateToProjectDetails(project),
//                         ),
//                         const SizedBox(width: 6),
//                         _actionBtn(
//                           label: 'Delete',
//                           icon: Icons.delete_outline_rounded,
//                           bgColor: const Color(0xFFFEF2F2),
//                           fgColor: const Color(0xFFEF4444),
//                           isGradient: false,
//                           onTap: () => _showDeleteConfirmation(project),
//                         ),
//                         const SizedBox(width: 6),
//                         _actionBtn(
//                           label: 'Edit',
//                           icon: Icons.edit_rounded,
//                           bgColor: AppColors.accentBlue,
//                           fgColor: Colors.white,
//                           isGradient: true,
//                           onTap: () => _showEditProjectDialog(project),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _metaTile(String label, String value, bool isDone) => Expanded(
//     child: Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
//       decoration: BoxDecoration(
//         // ── Done tiles: soft blue tint instead of green ──
//         color: isDone ? const Color(0xFFEEF3FF) : AppColors.bgItem,
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(
//           color: isDone ? const Color(0xFFBFD0FF) : const Color(0xFFE8EEFF),
//         ),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Text(
//             label,
//             style: const TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: 9,
//               fontWeight: FontWeight.w600,
//               color: AppColors.textMuted,
//               letterSpacing: 0.05,
//             ),
//           ),
//           const SizedBox(height: 2),
//           Text(
//             value,
//             style: const TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: 11,
//               fontWeight: FontWeight.w700,
//               color: Color(0xFF1E293B),
//             ),
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//           ),
//         ],
//       ),
//     ),
//   );

//   Widget _actionBtn({
//     required String label,
//     required IconData icon,
//     required Color bgColor,
//     required Color fgColor,
//     required bool isGradient,
//     required VoidCallback onTap,
//   }) => Expanded(
//     child: GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.symmetric(vertical: 9),
//         decoration: BoxDecoration(
//           color: isGradient ? null : bgColor,
//           gradient: isGradient
//               ? const LinearGradient(
//                   colors: [Color(0xFF4B75F0), Color(0xFF7EA8FF)],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 )
//               : null,
//           borderRadius: BorderRadius.circular(10),
//           boxShadow: isGradient
//               ? [
//                   BoxShadow(
//                     color: AppColors.accentBlue.withOpacity(0.30),
//                     blurRadius: 8,
//                     offset: const Offset(0, 3),
//                   ),
//                 ]
//               : [],
//           border: isGradient
//               ? null
//               : Border.all(
//                   color: bgColor == AppColors.bgItem
//                       ? const Color(0xFFE8EEFF)
//                       : const Color(0xFFFEE2E2),
//                 ),
//         ),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(icon, size: 12, color: fgColor),
//             const SizedBox(width: 4),
//             Flexible(
//               child: Text(
//                 label,
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 11,
//                   fontWeight: FontWeight.w600,
//                   color: fgColor,
//                 ),
//                 overflow: TextOverflow.ellipsis,
//                 maxLines: 1,
//               ),
//             ),
//           ],
//         ),
//       ),
//     ),
//   );

//   Widget _buildStageInfo(bool isDone) {
//     return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
//       builder: (_, state) {
//         if (state is! ProjectStageLoaded) return const SizedBox.shrink();
//         final s = state.stageState;
//         DateTime? date;
//         String stage = '';

//         if (s.materialArrivalCompletedDate != null) {
//           date = s.materialArrivalCompletedDate;
//           stage = 'Material Check';
//         } else if (s.orderingMaterialCompletedDate != null) {
//           date = s.orderingMaterialCompletedDate;
//           stage = 'Order Material';
//         } else if (s.modularUnitsCompletedDate != null) {
//           date = s.modularUnitsCompletedDate;
//           stage = 'Modular Units';
//         } else if (s.paymentCompletedDate != null) {
//           date = s.paymentCompletedDate;
//           stage = 'Payment';
//         } else if (s.techConsultationCompletedDate != null) {
//           date = s.techConsultationCompletedDate;
//           stage = 'Tech Consultation';
//         } else if (s.workScheduleCompletedDate != null) {
//           date = s.workScheduleCompletedDate;
//           stage = 'Work Schedule';
//         } else if (s.sampleDesignCompletedDate != null) {
//           date = s.sampleDesignCompletedDate;
//           stage = 'Sample Design';
//         } else if (s.siteMeasurementCompletedDate != null) {
//           date = s.siteMeasurementCompletedDate;
//           stage = 'Site Measurement';
//         } else if (s.clientRequirementsCompletedDate != null) {
//           date = s.clientRequirementsCompletedDate;
//           stage = 'Client Requirements';
//         } else if (s.prerequisitesCompletedDate != null) {
//           date = s.prerequisitesCompletedDate;
//           stage = 'Prerequisites';
//         }

//         if (date == null) return const SizedBox.shrink();

//         return Container(
//           padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
//           decoration: BoxDecoration(
//             // ── Stage info banner: blue tint for Done, default bg for Active ──
//             color: isDone ? const Color(0xFFEEF3FF) : AppColors.bgItem,
//             borderRadius: BorderRadius.circular(10),
//             border: Border.all(
//               color: isDone ? const Color(0xFFBFD0FF) : const Color(0xFFE8EEFF),
//             ),
//           ),
//           child: Row(
//             children: [
//               Container(
//                 width: 18,
//                 height: 18,
//                 decoration: BoxDecoration(
//                   gradient: const LinearGradient(
//                     colors: [Color(0xFF4B75F0), Color(0xFFA8C0FF)],
//                   ),
//                   borderRadius: BorderRadius.circular(5),
//                 ),
//                 child: const Icon(
//                   Icons.check_rounded,
//                   size: 11,
//                   color: Colors.white,
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Expanded(
//                 child: Text(
//                   'Last: $stage · ${DateFormat('dd-MM-yyyy HH:mm').format(date)}',
//                   style: const TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: 10,
//                     fontWeight: FontWeight.w500,
//                     color: AppColors.accentBlue,
//                   ),
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildEmptyState() => Center(
//     child: Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 40),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Container(
//             width: 76,
//             height: 76,
//             decoration: BoxDecoration(
//               gradient: const LinearGradient(
//                 colors: [Color(0xFF4B75F0), Color(0xFFA8C0FF)],
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//               ),
//               borderRadius: BorderRadius.circular(22),
//               boxShadow: [
//                 BoxShadow(
//                   color: AppColors.accentBlue.withOpacity(0.25),
//                   blurRadius: 18,
//                   offset: const Offset(0, 8),
//                 ),
//               ],
//             ),
//             child: const Icon(
//               Icons.folder_open_rounded,
//               size: 36,
//               color: Colors.white,
//             ),
//           ),
//           const SizedBox(height: 18),
//           const Text(
//             'No Projects Yet',
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: 17,
//               fontWeight: FontWeight.w700,
//               color: Color(0xFF1E293B),
//             ),
//             textAlign: TextAlign.center,
//           ),
//           const SizedBox(height: 8),
//           const Text(
//             'Tap the + button to create your first project.',
//             textAlign: TextAlign.center,
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: 13,
//               color: AppColors.textMuted,
//               height: 1.5,
//             ),
//           ),
//         ],
//       ),
//     ),
//   );

//   // ──────────────────────────────────────────────────────────── NAVIGATION ──

//   void _navigateToProjectDetails(Project project) async {
//     final bloc = ProjectStageBloc();
//     bloc.add(LoadProjectStage(project.id));
//     await for (final state in bloc.stream) {
//       if (state is ProjectStageLoaded) {
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (_) => _nextStage(state.stageState, project),
//           ),
//         );
//         break;
//       } else if (state is ProjectStageError) {
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (_) => ProjectPrerequisitesPage(
//               project: project,
//               organization: widget.organization,
//               userRole: widget.userRole,
//             ),
//           ),
//         );
//         break;
//       }
//     }
//   }

//   Widget _nextStage(dynamic s, Project p) {
//     if (!s.prerequisitesCompleted)
//       return ProjectPrerequisitesPage(
//         project: p,
//         organization: widget.organization,
//         userRole: widget.userRole,
//       );
//     if (!s.clientRequirementsCompleted)
//       return ClientRequirementPage(
//         project: p,
//         organization: widget.organization,
//         userRole: widget.userRole,
//       );
//     if (!s.siteMeasurementCompleted)
//       return SiteMeasurementPage(
//         project: p,
//         organization: widget.organization,
//         userRole: widget.userRole,
//         prerequisitesCompleted: true,
//       );
//     if (!s.sampleDesignCompleted)
//       return SampleDesignFilesPage(
//         project: p,
//         organization: widget.organization,
//         userRole: widget.userRole,
//         siteMeasurementCompleted: true,
//       );
//     if (!s.workScheduleCompleted)
//       return WorkScheduleOverviewPage(
//         project: p,
//         organization: widget.organization,
//         userRole: widget.userRole,
//         sampleDesignCompleted: true,
//       );
//     if (!s.techConsultationCompleted)
//       return TechnicalConsultationPage(
//         project: p,
//         organization: widget.organization,
//         userRole: widget.userRole,
//       );
//     if (!s.paymentCompleted)
//       return PaymentPage(
//         project: p,
//         organization: widget.organization,
//         userRole: widget.userRole,
//       );
//     if (!s.orderingMaterialCompleted)
//       return OrderMaterialPage(
//         project: p,
//         organization: widget.organization,
//         userRole: widget.userRole,
//         paymentCompleted: true,
//       );
//     if (!s.modularUnitsCompleted)
//       return ModularUnitsPage(
//         project: p,
//         organization: widget.organization,
//         userRole: widget.userRole,
//       );
//     if (!s.materialArrivalCompleted)
//       return MaterialCheckPage(
//         project: p,
//         organization: widget.organization,
//         userRole: widget.userRole,
//         ordermaterailCompleted: true,
//       );
//     if (!s.installationCompleted)
//       return InstallationPage(
//         project: p,
//         organization: widget.organization,
//         userRole: widget.userRole,
//       );
//     if (!s.QualityCheckCompleted)
//       return QualityCheckOverviewPage(
//         project: p,
//         organization: widget.organization,
//         userRole: widget.userRole,
//       );
//     if (!s.CleaningCompleted)
//       return CleaningOverviewPage(
//         project: p,
//         organization: widget.organization,
//         userRole: widget.userRole,
//       );
//     return ProjectDeliveryPage(
//       project: p,
//       organizationId: widget.organization,
//       userRole: widget.userRole,
//     );
//   }

//   // ───────────────────────────────────────────────────────── DELETE DIALOG ──

//   void _showDeleteConfirmation(Project project) {
//     showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         backgroundColor: AppColors.bgCard,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         titlePadding: EdgeInsets.zero,
//         title: Container(
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//           decoration: const BoxDecoration(
//             gradient: AppColors.gradient,
//             borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//           ),
//           child: Row(
//             children: [
//               Expanded(
//                 child: Text(
//                   'Delete "${project.name}"?',
//                   style: const TextStyle(
//                     fontFamily: 'Poppins',
//                     fontWeight: FontWeight.w600,
//                     fontSize: 14,
//                     color: Colors.white,
//                   ),
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ),
//               GestureDetector(
//                 onTap: () => Navigator.pop(ctx),
//                 child: const Icon(Icons.close, color: Colors.white, size: 18),
//               ),
//             ],
//           ),
//         ),
//         content: const Text(
//           'This action cannot be undone. Are you sure?',
//           style: TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: 13,
//             color: AppColors.textSecond,
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx),
//             child: const Text(
//               'Cancel',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 color: AppColors.textSecond,
//               ),
//             ),
//           ),
//           GestureDetector(
//             onTap: () {
//               Navigator.pop(ctx);
//               context.read<ProjectBloc>().add(DeleteProject(project.id));
//             },
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               decoration: BoxDecoration(
//                 color: const Color(0xFFEF4444),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: const Text(
//                 'Delete',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   color: Colors.white,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ───────────────────────────────────────────────────────────── EDIT DIALOG ──

//   void _showEditProjectDialog(Project project) {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (ctx) => _EditProjectDialog(
//         project: project,
//         onUpdated: () {
//           ToastHelper.showSuccess('Project updated successfully!');
//           _loadProjects();
//         },
//       ),
//     );
//   }
// }

// // ═══════════════════════════════════════════════════════════════════════════════
// //  EDIT PROJECT DIALOG
// // ═══════════════════════════════════════════════════════════════════════════════

// class _EditProjectDialog extends StatefulWidget {
//   final Project project;
//   final VoidCallback onUpdated;

//   const _EditProjectDialog({required this.project, required this.onUpdated});

//   @override
//   State<_EditProjectDialog> createState() => _EditProjectDialogState();
// }

// class _EditProjectDialogState extends State<_EditProjectDialog> {
//   final _formKey = GlobalKey<FormState>();
//   bool _loading = false;
//   bool _acceptedTerms = false;

//   // Controllers pre-filled from project
//   late final TextEditingController _nameCtrl;
//   late final TextEditingController _clientCtrl;
//   late final TextEditingController _emailCtrl;
//   late final TextEditingController _whatsappCtrl;
//   late final TextEditingController _locationCtrl;
//   late final TextEditingController _budgetCtrl;
//   late final TextEditingController _descCtrl;
//   late final TextEditingController _durationCtrl;

//   late DateTime _startDate;
//   DateTime? _endDate;
//   late DateTime _dueDate;
//   String _priority = 'none';
//   String _status = 'Active';
//   String? _designType;

//   final _priorities = ['none', 'low', 'medium', 'high', 'urgent'];
//   final _statuses = ['Active', 'On Hold', 'Completed', 'Cancelled'];
//   final _designTypes = ['Modular', 'Semi-Modular', 'Civil', 'Turnkey', 'Other'];

//   static const String _termsText = '''
// Terms & Conditions – Vertical Living

// By proceeding with project creation, you agree to the following:

// Payment Milestones
// - Booking Advance: INR 10,000 (fixed) – Site visit, discussion, proposal
// - Design Approval: INR 15,000 (fixed) – 2D/3D design, site measurement, BOQ
// - Procurement: 80% of total – Material purchase, fabrication initiation
// - Execution: 10% of total – Installation, finishing, electrical/plumbing
// - Handover: 10% of total – Snag closure, cleaning, final handover

// Payment Terms & Conditions
// - Delayed Payments: Interest of 2% per month applies after 5 working days.
// - GST: Added as applicable by law.
// - Forfeiture Clause: If the next milestone is not paid within 7 days, previous fixed payments (INR 25,000) are forfeited. Vertical Living reserves the right to suspend the project.
// - Legal Validity: Acceptance via digital/physical signature or email is enforceable under the IT Act, 2000.

// By selecting "I accept Terms & Conditions", you confirm that you have read, understood, and agreed to the terms above.
// ''';

//   @override
//   void initState() {
//     super.initState();
//     final p = widget.project;
//     _nameCtrl = TextEditingController(text: p.name);
//     _clientCtrl = TextEditingController(text: '');
//     _emailCtrl = TextEditingController(text: '');
//     _whatsappCtrl = TextEditingController(text: '');
//     _locationCtrl = TextEditingController(text: '');
//     _budgetCtrl = TextEditingController(text: '');
//     _descCtrl = TextEditingController(text: p.description ?? '');
//     _durationCtrl = TextEditingController(text: p.durationDays.toString());
//     _startDate = p.startDate;
//     _endDate = p.endDate;
//     _dueDate = p.dueDate ?? DateTime.now().add(const Duration(days: 15));
//     _priority = 'none';
//     _status = 'Active';
//     _designType = null;
//   }

//   @override
//   void dispose() {
//     _nameCtrl.dispose();
//     _clientCtrl.dispose();
//     _emailCtrl.dispose();
//     _whatsappCtrl.dispose();
//     _locationCtrl.dispose();
//     _budgetCtrl.dispose();
//     _descCtrl.dispose();
//     _durationCtrl.dispose();
//     super.dispose();
//   }

//   Future<void> _pickDate(
//     BuildContext context, {
//     required DateTime initial,
//     required ValueChanged<DateTime> onPicked,
//   }) async {
//     final picked = await showDatePicker(
//       context: context,
//       initialDate: initial,
//       firstDate: DateTime(2020),
//       lastDate: DateTime(2035),
//       builder: (ctx, child) => Theme(
//         data: Theme.of(ctx).copyWith(
//           colorScheme: const ColorScheme.light(
//             primary: AppColors.accentBlue,
//             onPrimary: Colors.white,
//             surface: Colors.white,
//             onSurface: AppColors.textPrimary,
//           ),
//         ),
//         child: child!,
//       ),
//     );
//     if (picked != null) onPicked(picked);
//   }

//   Future<void> _submit() async {
//     if (!_formKey.currentState!.validate()) return;
//     if (!_acceptedTerms) {
//       ToastHelper.showError('Please accept the Terms & Conditions');
//       return;
//     }
//     setState(() => _loading = true);
//     try {
//       final service = ApiService();
//       final res = await service.updateProject(
//         projectId: widget.project.id,
//         projectName: _nameCtrl.text.trim(),
//         description: _descCtrl.text.trim(),
//         tags: [],
//         startDate: _startDate,
//         endDate: _endDate ?? _startDate,
//         dueDate: _dueDate,
//         durationInDays: int.tryParse(_durationCtrl.text) ?? 15,
//         priority: _priority,
//         status: _status,
//       );
//       if (!mounted) return;
//       if (res.success) {
//         Navigator.pop(context);
//         widget.onUpdated();
//       } else {
//         ToastHelper.showError(res.message);
//       }
//     } catch (e) {
//       if (mounted) ToastHelper.showError('Something went wrong: $e');
//     } finally {
//       if (mounted) setState(() => _loading = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final screenW = MediaQuery.of(context).size.width;
//     final screenH = MediaQuery.of(context).size.height;

//     return Dialog(
//       backgroundColor: Colors.transparent,
//       insetPadding: EdgeInsets.symmetric(
//         horizontal: screenW * 0.04,
//         vertical: 24,
//       ),
//       child: ConstrainedBox(
//         constraints: BoxConstraints(
//           maxWidth: screenW * 0.92,
//           maxHeight: screenH * 0.88,
//         ),
//         child: Container(
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(20),
//             boxShadow: [
//               BoxShadow(
//                 color: AppColors.accentBlue.withOpacity(0.12),
//                 blurRadius: 24,
//                 offset: const Offset(0, 8),
//               ),
//             ],
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               // ── Gradient title bar ──────────────────────────────────
//               Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 16,
//                   vertical: 14,
//                 ),
//                 decoration: const BoxDecoration(
//                   gradient: AppColors.gradient,
//                   borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//                 ),
//                 child: Row(
//                   children: [
//                     Container(
//                       width: 32,
//                       height: 32,
//                       decoration: BoxDecoration(
//                         color: Colors.white.withOpacity(0.2),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: const Icon(
//                         Icons.edit_rounded,
//                         color: Colors.white,
//                         size: 16,
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     const Expanded(
//                       child: Text(
//                         'Edit Project',
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: 16,
//                           fontWeight: FontWeight.w700,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ),
//                     GestureDetector(
//                       onTap: () => Navigator.pop(context),
//                       child: Container(
//                         width: 30,
//                         height: 30,
//                         decoration: BoxDecoration(
//                           color: Colors.white.withOpacity(0.2),
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: const Icon(
//                           Icons.close,
//                           color: Colors.white,
//                           size: 16,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),

//               // ── Scrollable form body ────────────────────────────────
//               Flexible(
//                 child: SingleChildScrollView(
//                   padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
//                   child: Form(
//                     key: _formKey,
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // Row 1: Project Name + Client Name
//                         _rowFields([
//                           _field(
//                             controller: _nameCtrl,
//                             label: 'Project Name',
//                             icon: Icons.folder_outlined,
//                             validator: (v) => (v == null || v.trim().isEmpty)
//                                 ? 'Required'
//                                 : null,
//                           ),
//                           _field(
//                             controller: _clientCtrl,
//                             label: 'Client Name',
//                             icon: Icons.person_outline,
//                           ),
//                         ]),
//                         const SizedBox(height: 12),

//                         // Row 2: Email + WhatsApp
//                         _rowFields([
//                           _field(
//                             controller: _emailCtrl,
//                             label: 'Email',
//                             icon: Icons.email_outlined,
//                             type: TextInputType.emailAddress,
//                           ),
//                           _field(
//                             controller: _whatsappCtrl,
//                             label: 'WhatsApp Number',
//                             icon: Icons.phone_outlined,
//                             type: TextInputType.phone,
//                           ),
//                         ]),
//                         const SizedBox(height: 12),

//                         // Row 3: Location + Budget
//                         _rowFields([
//                           _field(
//                             controller: _locationCtrl,
//                             label: 'Location',
//                             icon: Icons.location_on_outlined,
//                           ),
//                           _field(
//                             controller: _budgetCtrl,
//                             label: 'Budget',
//                             icon: Icons.currency_rupee,
//                             type: TextInputType.number,
//                           ),
//                         ]),
//                         const SizedBox(height: 12),

//                         // Row 4: Design Type + Duration
//                         _rowFields([
//                           _dropdownField(
//                             label: 'Design Type',
//                             icon: Icons.design_services_outlined,
//                             value: _designType,
//                             items: _designTypes,
//                             onChanged: (v) => setState(() => _designType = v),
//                           ),
//                           _field(
//                             controller: _durationCtrl,
//                             label: 'Duration (days)',
//                             icon: Icons.timer_outlined,
//                             type: TextInputType.number,
//                             readOnly: true,
//                           ),
//                         ]),
//                         const SizedBox(height: 12),

//                         // Description full width
//                         _sectionLabel('Description'),
//                         const SizedBox(height: 6),
//                         TextFormField(
//                           controller: _descCtrl,
//                           maxLines: 3,
//                           style: const TextStyle(
//                             fontFamily: 'Poppins',
//                             fontSize: 13,
//                             color: AppColors.textPrimary,
//                           ),
//                           decoration: _inputDecor(
//                             'Brief project overview',
//                             Icons.description_outlined,
//                           ),
//                         ),
//                         const SizedBox(height: 12),

//                         // Date pickers row
//                         _sectionLabel('Dates'),
//                         const SizedBox(height: 6),
//                         Row(
//                           children: [
//                             Expanded(
//                               child: _datePicker(
//                                 label: 'Start Date',
//                                 date: _startDate,
//                                 onTap: () => _pickDate(
//                                   context,
//                                   initial: _startDate,
//                                   onPicked: (d) =>
//                                       setState(() => _startDate = d),
//                                 ),
//                               ),
//                             ),
//                             const SizedBox(width: 8),
//                             Expanded(
//                               child: _datePicker(
//                                 label: 'End Date',
//                                 date: _endDate,
//                                 onTap: () => _pickDate(
//                                   context,
//                                   initial: _endDate ?? DateTime.now(),
//                                   onPicked: (d) => setState(() => _endDate = d),
//                                 ),
//                               ),
//                             ),
//                             const SizedBox(width: 8),
//                             Expanded(
//                               child: _datePicker(
//                                 label: 'Due Date',
//                                 date: _dueDate,
//                                 onTap: () => _pickDate(
//                                   context,
//                                   initial: _dueDate,
//                                   onPicked: (d) => setState(() => _dueDate = d),
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                         const SizedBox(height: 12),

//                         // Priority + Status
//                         _rowFields([
//                           _dropdownField(
//                             label: 'Priority',
//                             icon: Icons.flag_outlined,
//                             value: _priority,
//                             items: _priorities,
//                             onChanged: (v) =>
//                                 setState(() => _priority = v ?? 'none'),
//                           ),
//                           _dropdownField(
//                             label: 'Status',
//                             icon: Icons.info_outline,
//                             value: _status,
//                             items: _statuses,
//                             onChanged: (v) =>
//                                 setState(() => _status = v ?? 'Active'),
//                           ),
//                         ]),
//                         const SizedBox(height: 14),

//                         // Terms & Conditions box
//                         _sectionLabel('Terms & Conditions – Vertical Living'),
//                         const SizedBox(height: 6),
//                         Container(
//                           height: 160,
//                           padding: const EdgeInsets.all(12),
//                           decoration: BoxDecoration(
//                             color: AppColors.bgItem,
//                             borderRadius: BorderRadius.circular(10),
//                             border: Border.all(
//                               color: AppColors.borderColor.withOpacity(0.2),
//                             ),
//                           ),
//                           child: SingleChildScrollView(
//                             child: Text(
//                               _termsText,
//                               style: const TextStyle(
//                                 fontFamily: 'Poppins',
//                                 fontSize: 11,
//                                 color: AppColors.textSecond,
//                                 height: 1.6,
//                               ),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(height: 10),

//                         // Accept checkbox
//                         GestureDetector(
//                           onTap: () =>
//                               setState(() => _acceptedTerms = !_acceptedTerms),
//                           child: Row(
//                             children: [
//                               Container(
//                                 width: 20,
//                                 height: 20,
//                                 decoration: BoxDecoration(
//                                   color: _acceptedTerms
//                                       ? AppColors.accentBlue
//                                       : Colors.white,
//                                   borderRadius: BorderRadius.circular(5),
//                                   border: Border.all(
//                                     color: _acceptedTerms
//                                         ? AppColors.accentBlue
//                                         : AppColors.borderColor.withOpacity(
//                                             0.4,
//                                           ),
//                                     width: 1.5,
//                                   ),
//                                 ),
//                                 child: _acceptedTerms
//                                     ? const Icon(
//                                         Icons.check,
//                                         size: 13,
//                                         color: Colors.white,
//                                       )
//                                     : null,
//                               ),
//                               const SizedBox(width: 10),
//                               const Flexible(
//                                 child: Text(
//                                   'I accept Terms & Conditions',
//                                   style: TextStyle(
//                                     fontFamily: 'Poppins',
//                                     fontSize: 13,
//                                     color: AppColors.textPrimary,
//                                     fontWeight: FontWeight.w500,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                         const SizedBox(height: 16),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),

//               // ── Sticky bottom action bar ────────────────────────────
//               Container(
//                 padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   border: Border(
//                     top: BorderSide(
//                       color: AppColors.borderColor.withOpacity(0.15),
//                     ),
//                   ),
//                   borderRadius: const BorderRadius.vertical(
//                     bottom: Radius.circular(20),
//                   ),
//                 ),
//                 child: Row(
//                   children: [
//                     Expanded(
//                       child: GestureDetector(
//                         onTap: () => Navigator.pop(context),
//                         child: Container(
//                           padding: const EdgeInsets.symmetric(vertical: 13),
//                           decoration: BoxDecoration(
//                             color: AppColors.bgItem,
//                             borderRadius: BorderRadius.circular(12),
//                             border: Border.all(
//                               color: AppColors.borderColor.withOpacity(0.25),
//                             ),
//                           ),
//                           child: const Center(
//                             child: Text(
//                               'Cancel',
//                               style: TextStyle(
//                                 fontFamily: 'Poppins',
//                                 fontWeight: FontWeight.w600,
//                                 fontSize: 13,
//                                 color: AppColors.textSecond,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     Expanded(
//                       flex: 2,
//                       child: GestureDetector(
//                         onTap: _loading ? null : _submit,
//                         child: Container(
//                           padding: const EdgeInsets.symmetric(vertical: 13),
//                           decoration: BoxDecoration(
//                             gradient: _loading
//                                 ? null
//                                 : const LinearGradient(
//                                     colors: [
//                                       Color(0xFF4B75F0),
//                                       Color(0xFF7EA8FF),
//                                     ],
//                                     begin: Alignment.topLeft,
//                                     end: Alignment.bottomRight,
//                                   ),
//                             color: _loading
//                                 ? AppColors.textMuted.withOpacity(0.3)
//                                 : null,
//                             borderRadius: BorderRadius.circular(12),
//                             boxShadow: _loading
//                                 ? []
//                                 : [
//                                     BoxShadow(
//                                       color: AppColors.accentBlue.withOpacity(
//                                         0.30,
//                                       ),
//                                       blurRadius: 10,
//                                       offset: const Offset(0, 4),
//                                     ),
//                                   ],
//                           ),
//                           child: Center(
//                             child: _loading
//                                 ? const SizedBox(
//                                     width: 18,
//                                     height: 18,
//                                     child: CircularProgressIndicator(
//                                       strokeWidth: 2,
//                                       color: Colors.white,
//                                     ),
//                                   )
//                                 : const Text(
//                                     'Update Project',
//                                     style: TextStyle(
//                                       fontFamily: 'Poppins',
//                                       fontWeight: FontWeight.w700,
//                                       fontSize: 13,
//                                       color: Colors.white,
//                                     ),
//                                   ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   // ── Form helpers ──────────────────────────────────────────────────────────

//   Widget _sectionLabel(String text) => Text(
//     text,
//     style: const TextStyle(
//       fontFamily: 'Poppins',
//       fontSize: 12,
//       fontWeight: FontWeight.w600,
//       color: AppColors.textSecond,
//     ),
//   );

//   Widget _rowFields(List<Widget> fields) => Row(
//     children:
//         fields
//             .map((f) => Expanded(child: f))
//             .expand((w) => [w, const SizedBox(width: 8)])
//             .toList()
//           ..removeLast(),
//   );

//   Widget _field({
//     required TextEditingController controller,
//     required String label,
//     required IconData icon,
//     TextInputType? type,
//     bool readOnly = false,
//     String? Function(String?)? validator,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _sectionLabel(label),
//         const SizedBox(height: 4),
//         TextFormField(
//           controller: controller,
//           keyboardType: type,
//           readOnly: readOnly,
//           validator: validator,
//           style: const TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: 13,
//             color: AppColors.textPrimary,
//           ),
//           decoration: _inputDecor(label, icon),
//         ),
//       ],
//     );
//   }

//   Widget _dropdownField({
//     required String label,
//     required IconData icon,
//     required String? value,
//     required List<String> items,
//     required ValueChanged<String?> onChanged,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _sectionLabel(label),
//         const SizedBox(height: 4),
//         DropdownButtonFormField<String>(
//           value: items.contains(value) ? value : null,
//           isExpanded: true,
//           dropdownColor: Colors.white,
//           style: const TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: 13,
//             color: AppColors.textPrimary,
//           ),
//           decoration: _inputDecor('Select $label', icon),
//           items: items
//               .map(
//                 (v) => DropdownMenuItem(
//                   value: v,
//                   child: Text(
//                     v,
//                     style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ),
//               )
//               .toList(),
//           onChanged: onChanged,
//         ),
//       ],
//     );
//   }

//   Widget _datePicker({
//     required String label,
//     required DateTime? date,
//     required VoidCallback onTap,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _sectionLabel(label),
//           const SizedBox(height: 4),
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
//             decoration: BoxDecoration(
//               color: AppColors.bgItem,
//               borderRadius: BorderRadius.circular(10),
//               border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
//             ),
//             child: Row(
//               children: [
//                 const Icon(
//                   Icons.calendar_today_outlined,
//                   color: AppColors.accentBlue,
//                   size: 14,
//                 ),
//                 const SizedBox(width: 6),
//                 Flexible(
//                   child: Text(
//                     date != null
//                         ? DateFormat('dd-MM-yyyy').format(date)
//                         : 'dd-mm-yyyy',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: 11,
//                       color: date != null
//                           ? AppColors.textPrimary
//                           : AppColors.textMuted,
//                       fontWeight: FontWeight.w500,
//                     ),
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   InputDecoration _inputDecor(String hint, IconData icon) => InputDecoration(
//     hintText: hint,
//     hintStyle: const TextStyle(
//       fontFamily: 'Poppins',
//       color: AppColors.textMuted,
//       fontSize: 12,
//     ),
//     prefixIcon: Icon(icon, color: AppColors.accentBlue, size: 16),
//     filled: true,
//     fillColor: AppColors.bgItem,
//     border: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(10),
//       borderSide: BorderSide.none,
//     ),
//     enabledBorder: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(10),
//       borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
//     ),
//     focusedBorder: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(10),
//       borderSide: BorderSide(color: AppColors.accentBlue.withOpacity(0.4)),
//     ),
//     errorBorder: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(10),
//       borderSide: const BorderSide(color: Color(0xFFEF4444)),
//     ),
//     isDense: true,
//     contentPadding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
//   );
// }
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/services/SessionpermissionService.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/services/project_service.dart';
import 'package:vertical_living/views/project/Quality_check_page.dart';
import 'package:vertical_living/views/project/cleaning_sanitation.dart';
import 'package:vertical_living/views/project/installation_page.dart';
import 'package:vertical_living/views/project/prerequisites_page.dart';
import 'package:vertical_living/views/project/project_delivery.dart';
import 'package:vertical_living/bloc/project/project_bloc.dart';
import 'package:vertical_living/bloc/project/project_event.dart';
import 'package:vertical_living/bloc/project/project_state.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/utils/error_helper.dart';
import 'package:vertical_living/widgets/projects_drawer.dart';
import 'package:vertical_living/theme/app_colors.dart';

import '../dashboard/organization_details_page.dart';
import '../dialogs/create_project_dialog.dart';
import '../schedule/work_schedule_overview_page.dart';
import 'client_requirments.dart';
import 'site_measurement_page.dart';
import 'sample_design_file_page.dart';
import 'technical_consultation_page.dart';
import 'payment_page.dart';
import 'modular_units_page.dart';
import 'order_material.dart';
import 'material_check.dart';

class ProjectsPage extends StatefulWidget {
  final Organization organization;
  final UserRole userRole;

  const ProjectsPage({
    Key? key,
    required this.organization,
    required this.userRole,
  }) : super(key: key);

  @override
  State<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends State<ProjectsPage> {
  // TODO — VERIFY: same moduleKey guess used in ProjectsDrawer for the
  // 'Projects' nav item ('project_configuration'). Keep these in sync —
  // if you correct one, correct the other.
  static const String _moduleKey = 'project_configuration';

  bool get _canCreate => SessionPermissions.instance.canCreate(_moduleKey);
  bool get _canEdit => SessionPermissions.instance.canEdit(_moduleKey);
  bool get _canDelete => SessionPermissions.instance.canDelete(_moduleKey);
  bool get _canView =>
      SessionPermissions.instance.hasFullAccess ||
      SessionPermissions.instance.canList(_moduleKey);

  List<Project> _projects = [];
  List<Project> _filtered = [];
  final _searchCtrl = TextEditingController();
  String _activeTab = 'All';

  @override
  void initState() {
    super.initState();
    _loadProjects();
    _searchCtrl.addListener(_applyFilter);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _loadProjects() =>
      context.read<ProjectBloc>().add(GetAllProjects(widget.organization.id));

  void _applyFilter() {
    final q = _searchCtrl.text.toLowerCase();
    setState(() {
      _filtered = _projects.where((p) {
        final match = p.name.toLowerCase().contains(q);
        if (_activeTab == 'Active')
          return match && p.completionPercentage < 100;
        if (_activeTab == 'Done') return match && p.completionPercentage >= 100;
        return match;
      }).toList();
    });
  }

  void _setTab(String tab) {
    setState(() => _activeTab = tab);
    _applyFilter();
  }

  void _showCreateProjectDialog() {
    showDialog(
      context: context,
      builder: (ctx) => BlocProvider.value(
        value: BlocProvider.of<ProjectBloc>(ctx),
        child: CreateProjectDialog(organizationId: widget.organization.id),
      ),
    );
  }

  int get _total => _projects.length;
  int get _done => _projects.where((p) => p.completionPercentage >= 100).length;
  int get _active =>
      _projects.where((p) => p.completionPercentage < 100).length;

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    if (!_canView) {
      return Scaffold(
        backgroundColor: AppColors.bgItem,
        drawer: ProjectsDrawer(
          organizationName: widget.organization.name,
          userRole: widget.userRole,
          organization: widget.organization,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.lock_outline_rounded,
                  size: 48,
                  color: AppColors.textMuted,
                ),
                const SizedBox(height: 16),
                const Text(
                  "You don't have access to Projects",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecond,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return BlocProvider(
      create: (_) => ProjectStageBloc(),
      child: Scaffold(
        backgroundColor: AppColors.bgItem,
        drawer: ProjectsDrawer(
          organizationName: widget.organization.name,
          userRole: widget.userRole,
          organization: widget.organization,
        ),
        floatingActionButton: _canCreate
            ? GestureDetector(
                onTap: _showCreateProjectDialog,
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF4B75F0),
                        Color(0xFF7EA8FF),
                        Color(0xFFA4B9FF),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accentBlue.withOpacity(0.40),
                        blurRadius: 16,
                        spreadRadius: 1,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
              )
            : null, // ← NEW: no create permission, no FAB
        body: BlocListener<ProjectBloc, ProjectState>(
          listener: (ctx, state) {
            if (state is ProjectCreated) {
              ToastHelper.showSuccess('Project created successfully!');
              _loadProjects();
            } else if (state is ProjectsLoaded) {
              setState(() {
                _projects = state.projects
                    .map((p) => Project.fromJson(p))
                    .toList();
                _filtered = List.from(_projects);
              });
              _applyFilter();
            } else if (state is ProjectDeleted) {
              ToastHelper.showSuccess('Project deleted successfully!');
              _loadProjects();
            } else if (state is ProjectUpdated) {
              ToastHelper.showSuccess('Project updated successfully!');
              _loadProjects();
            } else if (state is ProjectError) {
              ToastHelper.showError(
                ErrorHelper.getUserFriendlyError(state.message, null),
              );
            }
          },
          child: BlocBuilder<ProjectBloc, ProjectState>(
            builder: (ctx, state) {
              if (state is ProjectLoading) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.accentBlue),
                );
              }
              return CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(child: _buildHeader(context)),
                  if (_projects.isNotEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                        child: Text(
                          '${_filtered.length} project${_filtered.length == 1 ? '' : 's'}',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textMuted,
                            letterSpacing: 0.07,
                          ),
                        ),
                      ),
                    ),
                  if (_projects.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _buildEmptyState(),
                    )
                  else if (_filtered.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(
                              Icons.search_off_rounded,
                              size: 46,
                              color: AppColors.textMuted,
                            ),
                            SizedBox(height: 12),
                            Text(
                              'No results found',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecond,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (_, i) => _buildCard(responsive, _filtered[i]),
                          childCount: _filtered.length,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────── HEADER ──

  Widget _buildHeader(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF4B75F0), Color(0xFF6B9BFF), Color(0xFFA8C0FF)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(right: -50, top: -50, child: _ring(200)),
            Positioned(right: 10, top: 10, child: _ring(110, opacity: 0.08)),
            Positioned(
              left: -28,
              bottom: 50,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.05),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Builder(
                        builder: (bCtx) => GestureDetector(
                          onTap: () => Scaffold.of(bCtx).openDrawer(),
                          child: _headerBtn(Icons.menu_rounded),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Projects',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: -0.3,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => OrganizationDetailsPage(
                              organization: widget.organization,
                              userRole: widget.userRole,
                            ),
                          ),
                        ),
                        child: _headerBtn(
                          Icons.arrow_back_ios_new_rounded,
                          size: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      _statPill(Icons.grid_view_rounded, '$_total', 'Total'),
                      const SizedBox(width: 8),
                      _statPill(
                        Icons.check_circle_outline_rounded,
                        '$_done',
                        'Done',
                      ),
                      const SizedBox(width: 8),
                      _statPill(Icons.timelapse_rounded, '$_active', 'Active'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white.withOpacity(0.28)),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 2,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.search_rounded,
                          color: Colors.white.withOpacity(0.7),
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _searchCtrl,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              color: Colors.white,
                            ),
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: 'Search projects...',
                              hintStyle: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13,
                                color: Colors.white.withOpacity(0.55),
                              ),
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 12,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['All', 'Active', 'Done'].map((t) {
                        final on = _activeTab == t;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () => _setTab(t),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: on
                                    ? Colors.white
                                    : Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(
                                  color: on
                                      ? Colors.white
                                      : Colors.white.withOpacity(0.25),
                                ),
                                boxShadow: on
                                    ? [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.10),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ]
                                    : [],
                              ),
                              child: Text(
                                t,
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: on
                                      ? AppColors.accentBlue
                                      : Colors.white,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ring(double size, {double opacity = 0.1}) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white.withOpacity(opacity), width: 1),
    ),
  );

  Widget _headerBtn(IconData icon, {double size = 20}) => Container(
    width: 40,
    height: 40,
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.18),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.white.withOpacity(0.25)),
    ),
    child: Icon(icon, color: Colors.white, size: size),
  );

  Widget _statPill(IconData icon, String num, String label) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.white, size: 14),
          ),
          const SizedBox(width: 7),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  num,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 10,
                    color: Colors.white.withOpacity(0.75),
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  // ───────────────────────────────────────────────────────────────── CARD ──

  Widget _buildCard(ResponsiveHelper responsive, Project project) {
    final isDone = project.completionPercentage >= 100;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE0E7FF), width: 0.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentBlue.withOpacity(0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 4,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF4B75F0), Color(0xFFA8C0FF)],
                ),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(22),
                  bottomLeft: Radius.circular(22),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                project.name,
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1E293B),
                                  letterSpacing: -0.2,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.calendar_today_rounded,
                                    size: 10,
                                    color: AppColors.textMuted,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      DateFormat(
                                        'dd-MM-yyyy',
                                      ).format(project.startDate),
                                      style: const TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 11,
                                        color: AppColors.textMuted,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                  ),
                                  Container(
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 5,
                                    ),
                                    width: 3,
                                    height: 3,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                  Text(
                                    '${project.effectiveDurationDays}d',
                                    style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 11,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        // ── STATUS BADGE: Done = blue gradient bg, Active = light blue ──
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            gradient: isDone
                                ? const LinearGradient(
                                    colors: [
                                      Color(0xFF4B75F0),
                                      Color(0xFF7EA8FF),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                : null,
                            color: isDone ? null : const Color(0xFFEEF3FF),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            isDone ? 'Done' : 'Active',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: isDone
                                  ? Colors.white
                                  : AppColors.accentBlue,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text(
                          'PROGRESS',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textMuted,
                            letterSpacing: 0.07,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${project.completionPercentage.toStringAsFixed(0)}%',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.accentBlue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: (project.completionPercentage / 100).clamp(
                          0.0,
                          1.0,
                        ),
                        minHeight: 5,
                        backgroundColor: AppColors.bgItem,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.accentBlue,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _metaTile(
                          'Start',
                          DateFormat('dd MMM yy').format(project.startDate),
                          isDone,
                        ),
                        const SizedBox(width: 6),
                        _metaTile(
                          'End',
                          DateFormat('dd MMM yy').format(project.effectiveEndDate),
                          isDone,
                        ),
                        const SizedBox(width: 6),
                        _metaTile(
                          'Duration',
                          '${project.effectiveDurationDays}d',
                          isDone,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    BlocProvider(
                      create: (_) =>
                          ProjectStageBloc()..add(LoadProjectStage(project.id)),
                      child: _buildStageInfo(isDone),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _actionBtn(
                          label: 'View',
                          icon: Icons.visibility_rounded,
                          bgColor: AppColors.bgItem,
                          fgColor: AppColors.accentBlue,
                          isGradient: false,
                          onTap: () => _navigateToProjectDetails(project),
                        ),
                        if (_canDelete) ...[
                          const SizedBox(width: 6),
                          _actionBtn(
                            label: 'Delete',
                            icon: Icons.delete_outline_rounded,
                            bgColor: const Color(0xFFFEF2F2),
                            fgColor: const Color(0xFFEF4444),
                            isGradient: false,
                            onTap: () => _showDeleteConfirmation(project),
                          ),
                        ],
                        if (_canEdit) ...[
                          const SizedBox(width: 6),
                          _actionBtn(
                            label: 'Edit',
                            icon: Icons.edit_rounded,
                            bgColor: AppColors.accentBlue,
                            fgColor: Colors.white,
                            isGradient: true,
                            onTap: () => _showEditProjectDialog(project),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metaTile(String label, String value, bool isDone) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        // ── Done tiles: soft blue tint instead of green ──
        color: isDone ? const Color(0xFFEEF3FF) : AppColors.bgItem,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDone ? const Color(0xFFBFD0FF) : const Color(0xFFE8EEFF),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
              letterSpacing: 0.05,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E293B),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    ),
  );

  Widget _actionBtn({
    required String label,
    required IconData icon,
    required Color bgColor,
    required Color fgColor,
    required bool isGradient,
    required VoidCallback onTap,
  }) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: isGradient ? null : bgColor,
          gradient: isGradient
              ? const LinearGradient(
                  colors: [Color(0xFF4B75F0), Color(0xFF7EA8FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isGradient
              ? [
                  BoxShadow(
                    color: AppColors.accentBlue.withOpacity(0.30),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : [],
          border: isGradient
              ? null
              : Border.all(
                  color: bgColor == AppColors.bgItem
                      ? const Color(0xFFE8EEFF)
                      : const Color(0xFFFEE2E2),
                ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: fgColor),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: fgColor,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _buildStageInfo(bool isDone) {
    return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
      builder: (_, state) {
        if (state is! ProjectStageLoaded) return const SizedBox.shrink();
        final s = state.stageState;
        DateTime? date;
        String stage = '';

        if (s.materialArrivalCompletedDate != null) {
          date = s.materialArrivalCompletedDate;
          stage = 'Material Check';
        } else if (s.orderingMaterialCompletedDate != null) {
          date = s.orderingMaterialCompletedDate;
          stage = 'Order Material';
        } else if (s.modularUnitsCompletedDate != null) {
          date = s.modularUnitsCompletedDate;
          stage = 'Modular Units';
        } else if (s.paymentCompletedDate != null) {
          date = s.paymentCompletedDate;
          stage = 'Payment';
        } else if (s.techConsultationCompletedDate != null) {
          date = s.techConsultationCompletedDate;
          stage = 'Tech Consultation';
        } else if (s.workScheduleCompletedDate != null) {
          date = s.workScheduleCompletedDate;
          stage = 'Work Schedule';
        } else if (s.sampleDesignCompletedDate != null) {
          date = s.sampleDesignCompletedDate;
          stage = 'Sample Design';
        } else if (s.siteMeasurementCompletedDate != null) {
          date = s.siteMeasurementCompletedDate;
          stage = 'Site Measurement';
        } else if (s.clientRequirementsCompletedDate != null) {
          date = s.clientRequirementsCompletedDate;
          stage = 'Client Requirements';
        } else if (s.prerequisitesCompletedDate != null) {
          date = s.prerequisitesCompletedDate;
          stage = 'Prerequisites';
        }

        if (date == null) return const SizedBox.shrink();

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            // ── Stage info banner: blue tint for Done, default bg for Active ──
            color: isDone ? const Color(0xFFEEF3FF) : AppColors.bgItem,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isDone ? const Color(0xFFBFD0FF) : const Color(0xFFE8EEFF),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4B75F0), Color(0xFFA8C0FF)],
                  ),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 11,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Last: $stage · ${DateFormat('dd-MM-yyyy HH:mm').format(date)}',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: AppColors.accentBlue,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF4B75F0), Color(0xFFA8C0FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: AppColors.accentBlue.withOpacity(0.25),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(
              Icons.folder_open_rounded,
              size: 36,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'No Projects Yet',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E293B),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            _canCreate
                ? 'Tap the + button to create your first project.'
                : "You don't have permission to create projects yet.",
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              color: AppColors.textMuted,
              height: 1.5,
            ),
          ),
        ],
      ),
    ),
  );

  // ──────────────────────────────────────────────────────────── NAVIGATION ──

  void _navigateToProjectDetails(Project project) async {
    final bloc = ProjectStageBloc();
    bloc.add(LoadProjectStage(project.id));
    await for (final state in bloc.stream) {
      if (state is ProjectStageLoaded) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => _nextStage(state.stageState, project),
          ),
        );
        break;
      } else if (state is ProjectStageError) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProjectPrerequisitesPage(
              project: project,
              organization: widget.organization,
              userRole: widget.userRole,
            ),
          ),
        );
        break;
      }
    }
  }

  Widget _nextStage(dynamic s, Project p) {
    if (!s.prerequisitesCompleted)
      return ProjectPrerequisitesPage(
        project: p,
        organization: widget.organization,
        userRole: widget.userRole,
      );
    if (!s.clientRequirementsCompleted)
      return ClientRequirementPage(
        project: p,
        organization: widget.organization,
        userRole: widget.userRole,
      );
    if (!s.siteMeasurementCompleted)
      return SiteMeasurementPage(
        project: p,
        organization: widget.organization,
        userRole: widget.userRole,
        prerequisitesCompleted: true,
      );
    if (!s.sampleDesignCompleted)
      return SampleDesignFilesPage(
        project: p,
        organization: widget.organization,
        userRole: widget.userRole,
        siteMeasurementCompleted: true,
      );
    if (!s.workScheduleCompleted)
      return WorkScheduleOverviewPage(
        project: p,
        organization: widget.organization,
        userRole: widget.userRole,
        sampleDesignCompleted: true,
      );
    if (!s.techConsultationCompleted)
      return TechnicalConsultationPage(
        project: p,
        organization: widget.organization,
        userRole: widget.userRole,
      );
    if (!s.paymentCompleted)
      return PaymentPage(
        project: p,
        organization: widget.organization,
        userRole: widget.userRole,
      );
    if (!s.orderingMaterialCompleted)
      return OrderMaterialPage(
        project: p,
        organization: widget.organization,
        userRole: widget.userRole,
        paymentCompleted: true,
      );
    if (!s.modularUnitsCompleted)
      return ModularUnitsPage(
        project: p,
        organization: widget.organization,
        userRole: widget.userRole,
      );
    if (!s.materialArrivalCompleted)
      return MaterialCheckPage(
        project: p,
        organization: widget.organization,
        userRole: widget.userRole,
        ordermaterailCompleted: true,
      );
    if (!s.installationCompleted)
      return InstallationPage(
        project: p,
        organization: widget.organization,
        userRole: widget.userRole,
      );
    if (!s.QualityCheckCompleted)
      return QualityCheckOverviewPage(
        project: p,
        organization: widget.organization,
        userRole: widget.userRole,
      );
    if (!s.CleaningCompleted)
      return CleaningOverviewPage(
        project: p,
        organization: widget.organization,
        userRole: widget.userRole,
      );
    return ProjectDeliveryPage(
      project: p,
      organizationId: widget.organization,
      userRole: widget.userRole,
    );
  }

  // ───────────────────────────────────────────────────────── DELETE DIALOG ──

  void _showDeleteConfirmation(Project project) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        titlePadding: EdgeInsets.zero,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            gradient: AppColors.gradient,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Delete "${project.name}"?',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(ctx),
                child: const Icon(Icons.close, color: Colors.white, size: 18),
              ),
            ],
          ),
        ),
        content: const Text(
          'This action cannot be undone. Are you sure?',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            color: AppColors.textSecond,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textSecond,
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              Navigator.pop(ctx);
              context.read<ProjectBloc>().add(DeleteProject(project.id));
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Delete',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────── EDIT DIALOG ──

  void _showEditProjectDialog(Project project) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _EditProjectDialog(
        project: project,
        onUpdated: () {
          ToastHelper.showSuccess('Project updated successfully!');
          _loadProjects();
        },
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  EDIT PROJECT DIALOG
// ═══════════════════════════════════════════════════════════════════════════════

class _EditProjectDialog extends StatefulWidget {
  final Project project;
  final VoidCallback onUpdated;

  const _EditProjectDialog({required this.project, required this.onUpdated});

  @override
  State<_EditProjectDialog> createState() => _EditProjectDialogState();
}

class _EditProjectDialogState extends State<_EditProjectDialog> {
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;
  bool _acceptedTerms = false;

  // Controllers pre-filled from project
  late final TextEditingController _nameCtrl;
  late final TextEditingController _clientCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _whatsappCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _budgetCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _durationCtrl;

  late DateTime _startDate;
  DateTime? _endDate;
  late DateTime _dueDate;
  String _priority = 'none';
  String _status = 'Active';
  String? _designType;

  final _priorities = ['none', 'low', 'medium', 'high', 'urgent'];
  final _statuses = ['Active', 'On Hold', 'Completed', 'Cancelled'];
  final _designTypes = ['Modular', 'Semi-Modular', 'Civil', 'Turnkey', 'Other'];

  static const String _termsText = '''
Terms & Conditions – Vertical Living

By proceeding with project creation, you agree to the following:

Payment Milestones
- Booking Advance: INR 10,000 (fixed) – Site visit, discussion, proposal
- Design Approval: INR 15,000 (fixed) – 2D/3D design, site measurement, BOQ
- Procurement: 80% of total – Material purchase, fabrication initiation
- Execution: 10% of total – Installation, finishing, electrical/plumbing
- Handover: 10% of total – Snag closure, cleaning, final handover

Payment Terms & Conditions
- Delayed Payments: Interest of 2% per month applies after 5 working days.
- GST: Added as applicable by law.
- Forfeiture Clause: If the next milestone is not paid within 7 days, previous fixed payments (INR 25,000) are forfeited. Vertical Living reserves the right to suspend the project.
- Legal Validity: Acceptance via digital/physical signature or email is enforceable under the IT Act, 2000.

By selecting "I accept Terms & Conditions", you confirm that you have read, understood, and agreed to the terms above.
''';

  @override
  void initState() {
    super.initState();
    final p = widget.project;
    _nameCtrl = TextEditingController(text: p.name);
    _clientCtrl = TextEditingController(text: '');
    _emailCtrl = TextEditingController(text: '');
    _whatsappCtrl = TextEditingController(text: '');
    _locationCtrl = TextEditingController(text: '');
    _budgetCtrl = TextEditingController(text: '');
    _descCtrl = TextEditingController(text: p.description ?? '');
    _durationCtrl =
        TextEditingController(text: p.effectiveDurationDays.toString());
    _startDate = p.startDate;
    _endDate = p.effectiveEndDate;
    _dueDate = p.dueDate ?? p.effectiveEndDate;
    _priority = 'none';
    _status = 'Active';
    _designType = null;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _clientCtrl.dispose();
    _emailCtrl.dispose();
    _whatsappCtrl.dispose();
    _locationCtrl.dispose();
    _budgetCtrl.dispose();
    _descCtrl.dispose();
    _durationCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(
    BuildContext context, {
    required DateTime initial,
    required ValueChanged<DateTime> onPicked,
  }) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.accentBlue,
            onPrimary: Colors.white,
            surface: Colors.white,
            onSurface: AppColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) onPicked(picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_acceptedTerms) {
      ToastHelper.showError('Please accept the Terms & Conditions');
      return;
    }
    setState(() => _loading = true);
    try {
      final service = ApiService();
      final res = await service.updateProject(
        projectId: widget.project.id,
        projectName: _nameCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        tags: [],
        startDate: _startDate,
        endDate: _endDate ??
            _startDate.add(
              Duration(days: int.tryParse(_durationCtrl.text) ?? 15),
            ),
        dueDate: _dueDate,
        durationInDays: int.tryParse(_durationCtrl.text) ?? 15,
        priority: _priority,
        status: _status,
      );
      if (!mounted) return;
      if (res.success) {
        Navigator.pop(context);
        widget.onUpdated();
      } else {
        ToastHelper.showError(res.message);
      }
    } catch (e) {
      if (mounted) ToastHelper.showError('Something went wrong: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: screenW * 0.04,
        vertical: 24,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: screenW * 0.92,
          maxHeight: screenH * 0.88,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.accentBlue.withOpacity(0.12),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Gradient title bar ──────────────────────────────────
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: const BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.edit_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Edit Project',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Scrollable form body ────────────────────────────────
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Row 1: Project Name + Client Name
                        _rowFields([
                          _field(
                            controller: _nameCtrl,
                            label: 'Project Name',
                            icon: Icons.folder_outlined,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Required'
                                : null,
                          ),
                          _field(
                            controller: _clientCtrl,
                            label: 'Client Name',
                            icon: Icons.person_outline,
                          ),
                        ]),
                        const SizedBox(height: 12),

                        // Row 2: Email + WhatsApp
                        _rowFields([
                          _field(
                            controller: _emailCtrl,
                            label: 'Email',
                            icon: Icons.email_outlined,
                            type: TextInputType.emailAddress,
                          ),
                          _field(
                            controller: _whatsappCtrl,
                            label: 'WhatsApp Number',
                            icon: Icons.phone_outlined,
                            type: TextInputType.phone,
                          ),
                        ]),
                        const SizedBox(height: 12),

                        // Row 3: Location + Budget
                        _rowFields([
                          _field(
                            controller: _locationCtrl,
                            label: 'Location',
                            icon: Icons.location_on_outlined,
                          ),
                          _field(
                            controller: _budgetCtrl,
                            label: 'Budget',
                            icon: Icons.currency_rupee,
                            type: TextInputType.number,
                          ),
                        ]),
                        const SizedBox(height: 12),

                        // Row 4: Design Type + Duration
                        _rowFields([
                          _dropdownField(
                            label: 'Design Type',
                            icon: Icons.design_services_outlined,
                            value: _designType,
                            items: _designTypes,
                            onChanged: (v) => setState(() => _designType = v),
                          ),
                          _field(
                            controller: _durationCtrl,
                            label: 'Duration (days)',
                            icon: Icons.timer_outlined,
                            type: TextInputType.number,
                            readOnly: false,
                            onChanged: (v) {
                              final dur = int.tryParse(v);
                              if (dur != null && dur > 0) {
                                setState(() {
                                  _endDate = _startDate.add(Duration(days: dur));
                                });
                              }
                            },
                          ),
                        ]),
                        const SizedBox(height: 12),

                        // Description full width
                        _sectionLabel('Description'),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _descCtrl,
                          maxLines: 3,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            color: AppColors.textPrimary,
                          ),
                          decoration: _inputDecor(
                            'Brief project overview',
                            Icons.description_outlined,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Date pickers row
                        _sectionLabel('Dates'),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: _datePicker(
                                label: 'Start Date',
                                date: _startDate,
                                onTap: () => _pickDate(
                                  context,
                                  initial: _startDate,
                                  onPicked: (d) => setState(() {
                                    _startDate = d;
                                    final dur = int.tryParse(_durationCtrl.text);
                                    if (dur != null && dur > 0) {
                                      _endDate = _startDate.add(Duration(days: dur));
                                    }
                                  }),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _datePicker(
                                label: 'End Date',
                                date: _endDate,
                                onTap: () => _pickDate(
                                  context,
                                  initial: _endDate ?? _startDate,
                                  onPicked: (d) => setState(() {
                                    _endDate = d;
                                    final diff = _endDate!.difference(_startDate).inDays;
                                    if (diff >= 0) {
                                      _durationCtrl.text = diff.toString();
                                    }
                                  }),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _datePicker(
                                label: 'Due Date',
                                date: _dueDate,
                                onTap: () => _pickDate(
                                  context,
                                  initial: _dueDate,
                                  onPicked: (d) => setState(() => _dueDate = d),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Priority + Status
                        _rowFields([
                          _dropdownField(
                            label: 'Priority',
                            icon: Icons.flag_outlined,
                            value: _priority,
                            items: _priorities,
                            onChanged: (v) =>
                                setState(() => _priority = v ?? 'none'),
                          ),
                          _dropdownField(
                            label: 'Status',
                            icon: Icons.info_outline,
                            value: _status,
                            items: _statuses,
                            onChanged: (v) =>
                                setState(() => _status = v ?? 'Active'),
                          ),
                        ]),
                        const SizedBox(height: 14),

                        // Terms & Conditions box
                        _sectionLabel('Terms & Conditions – Vertical Living'),
                        const SizedBox(height: 6),
                        Container(
                          height: 160,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.bgItem,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.borderColor.withOpacity(0.2),
                            ),
                          ),
                          child: SingleChildScrollView(
                            child: Text(
                              _termsText,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 11,
                                color: AppColors.textSecond,
                                height: 1.6,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Accept checkbox
                        GestureDetector(
                          onTap: () =>
                              setState(() => _acceptedTerms = !_acceptedTerms),
                          child: Row(
                            children: [
                              Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  color: _acceptedTerms
                                      ? AppColors.accentBlue
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(
                                    color: _acceptedTerms
                                        ? AppColors.accentBlue
                                        : AppColors.borderColor.withOpacity(
                                            0.4,
                                          ),
                                    width: 1.5,
                                  ),
                                ),
                                child: _acceptedTerms
                                    ? const Icon(
                                        Icons.check,
                                        size: 13,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                              const SizedBox(width: 10),
                              const Flexible(
                                child: Text(
                                  'I accept Terms & Conditions',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 13,
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ),

              // ── Sticky bottom action bar ────────────────────────────
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(
                      color: AppColors.borderColor.withOpacity(0.15),
                    ),
                  ),
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          decoration: BoxDecoration(
                            color: AppColors.bgItem,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.borderColor.withOpacity(0.25),
                            ),
                          ),
                          child: const Center(
                            child: Text(
                              'Cancel',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                color: AppColors.textSecond,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: GestureDetector(
                        onTap: _loading ? null : _submit,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          decoration: BoxDecoration(
                            gradient: _loading
                                ? null
                                : const LinearGradient(
                                    colors: [
                                      Color(0xFF4B75F0),
                                      Color(0xFF7EA8FF),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                            color: _loading
                                ? AppColors.textMuted.withOpacity(0.3)
                                : null,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: _loading
                                ? []
                                : [
                                    BoxShadow(
                                      color: AppColors.accentBlue.withOpacity(
                                        0.30,
                                      ),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                          ),
                          child: Center(
                            child: _loading
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'Update Project',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Form helpers ──────────────────────────────────────────────────────────

  Widget _sectionLabel(String text) => Text(
    text,
    style: const TextStyle(
      fontFamily: 'Poppins',
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: AppColors.textSecond,
    ),
  );

  Widget _rowFields(List<Widget> fields) => Row(
    children:
        fields
            .map((f) => Expanded(child: f))
            .expand((w) => [w, const SizedBox(width: 8)])
            .toList()
          ..removeLast(),
  );

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? type,
    bool readOnly = false,
    ValueChanged<String>? onChanged,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel(label),
        const SizedBox(height: 4),
        TextFormField(
          controller: controller,
          keyboardType: type,
          readOnly: readOnly,
          onChanged: onChanged,
          validator: validator,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            color: AppColors.textPrimary,
          ),
          decoration: _inputDecor(label, icon),
        ),
      ],
    );
  }

  Widget _dropdownField({
    required String label,
    required IconData icon,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel(label),
        const SizedBox(height: 4),
        DropdownButtonFormField<String>(
          value: items.contains(value) ? value : null,
          isExpanded: true,
          dropdownColor: Colors.white,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            color: AppColors.textPrimary,
          ),
          decoration: _inputDecor('Select $label', icon),
          items: items
              .map(
                (v) => DropdownMenuItem(
                  value: v,
                  child: Text(
                    v,
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _datePicker({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel(label),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.bgItem,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  color: AppColors.accentBlue,
                  size: 14,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    date != null
                        ? DateFormat('dd-MM-yyyy').format(date)
                        : 'dd-mm-yyyy',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      color: date != null
                          ? AppColors.textPrimary
                          : AppColors.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecor(String hint, IconData icon) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(
      fontFamily: 'Poppins',
      color: AppColors.textMuted,
      fontSize: 12,
    ),
    prefixIcon: Icon(icon, color: AppColors.accentBlue, size: 16),
    filled: true,
    fillColor: AppColors.bgItem,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.accentBlue.withOpacity(0.4)),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Color(0xFFEF4444)),
    ),
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
  );
}
