import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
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
import 'package:vertical_living/widgets/project_progress_bar.dart';
import 'package:vertical_living/widgets/back_button_widget.dart';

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
  List<Project> _projects = [];

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  void _loadProjects() {
    context.read<ProjectBloc>().add(GetAllProjects(widget.organization.id));
  }

  void _showCreateProjectDialog() {
    showDialog(
      context: context,
      builder: (context) => BlocProvider.value(
        value: BlocProvider.of<ProjectBloc>(context),
        child: CreateProjectDialog(
          organizationId: widget.organization.id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return BlocProvider(
      create: (context) => ProjectStageBloc(),
      child: WillPopScope(
        onWillPop: () async => false,
        child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: Padding(
            padding: EdgeInsets.only(left: responsive.getSpacing(16)),
            child: BackButtonWidget(
              color: const Color(0xFF1F2937),
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => OrganizationDetailsPage(
                      organization: widget.organization,
                      userRole: widget.userRole,
                    ),
                  ),
                );
              },
            ),
          ),
          title: Row(
            children: [
              Icon(
                Icons.folder_special,
                color: const Color(0xFF2563EB),
                size: responsive.getIconSize(24),
              ),
              SizedBox(width: responsive.getSpacing(8)),
              Text(
                'Projects',
                style: TextStyle(
                  fontSize: responsive.getFontSize(20),
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          centerTitle: false,
          actions: [
            Builder(
              builder: (context) => IconButton(
                icon: Icon(
                  Icons.menu,
                  color: const Color(0xFF1F2937),
                  size: responsive.getIconSize(24),
                ),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(right: responsive.getSpacing(16)),
              child: FloatingActionButton(
                onPressed: () => _showCreateProjectDialog(),
                backgroundColor: const Color(0xFF2563EB),
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.add,
                  size: responsive.getIconSize(24),
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        drawer: ProjectsDrawer(
          organizationName: widget.organization.name,
          userRole: widget.userRole,
          organization: widget.organization,
        ),
        body: SafeArea(
          child: BlocListener<ProjectBloc, ProjectState>(
          listener: (context, state) {
            if (state is ProjectCreated) {
              ToastHelper.showSuccess('Project created successfully!');
              _loadProjects();
            } else if (state is ProjectsLoaded) {
              setState(() {
                _projects = state.projects
                    .map((p) => Project.fromJson(p))
                    .toList();
              });
            } else if (state is ProjectDeleted) {
              ToastHelper.showSuccess('Project deleted successfully!');
              _loadProjects();
            } else if (state is ProjectUpdated) {
              ToastHelper.showSuccess('Project updated successfully!');
              _loadProjects();
            } else if (state is ProjectError) {
              final userFriendlyError = ErrorHelper.getUserFriendlyError(state.message, null);
              ToastHelper.showError(userFriendlyError);
            }
          },
          child: BlocBuilder<ProjectBloc, ProjectState>(
            builder: (context, state) {
              if (state is ProjectLoading) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFF2563EB),
                  ),
                );
              }

              return _projects.isEmpty
                  ? _buildEmptyState(responsive)
                  : _buildProjectsList(responsive);
            },
          ),
        ),
        ),
      ),
    ));
  }

  Widget _buildEmptyState(ResponsiveHelper responsive) {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: responsive.getIconContainerSize(100),
              height: responsive.getIconContainerSize(100),
              decoration: BoxDecoration(
                color: const Color(0xFFFDE047),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Icons.folder,
                size: responsive.getIconSize(60),
                color: const Color(0xFFF59E0B),
              ),
            ),
            SizedBox(height: responsive.getSpacing(32)),
            Text(
              'No Projects Found',
              style: TextStyle(
                fontSize: responsive.getFontSize(20),
                fontWeight: FontWeight.w700,
                color: const Color(0xFF374151),
              ),
            ),
            SizedBox(height: responsive.getSpacing(12)),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: responsive.getSpacing(32),
              ),
              child: Text(
                'Looks like you haven\'t added any projects yet. Click the "+" button to get started and create your first project.',
                style: TextStyle(
                  fontSize: responsive.getFontSize(14),
                  color: const Color(0xFF6B7280),
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: responsive.getSpacing(40)),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: responsive.getSpacing(24),
              ),
              child: SizedBox(
                width: double.infinity,
                height: responsive.getButtonHeight(),
                child: ElevatedButton(
                  onPressed: () => _showCreateProjectDialog(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Create New Project',
                    style: TextStyle(
                      fontSize: responsive.getFontSize(16),
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: responsive.getSpacing(60)),
          ],
        ),
      ),
    );
  }

  Widget _buildProjectsList(ResponsiveHelper responsive) {
    return RefreshIndicator(
      color: const Color(0xFF2563EB),
      onRefresh: () async {
        _loadProjects();
      },
      child: ListView.builder(
        padding: EdgeInsets.all(responsive.getSpacing(16)),
        itemCount: _projects.length,
        itemBuilder: (context, index) {
          return _buildProjectCard(responsive, _projects[index]);
        },
      ),
    );
  }

  Widget _buildProjectCard(ResponsiveHelper responsive, Project project) {
    return GestureDetector(
      onTap: () => _navigateToProjectDetails(project),
      child: Container(
        margin: EdgeInsets.only(bottom: responsive.getSpacing(12)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFFE5E7EB),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(responsive.getSpacing(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: responsive.getIconContainerSize(48),
                    height: responsive.getIconContainerSize(48),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEF2FF),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.folder,
                      color: const Color(0xFF2563EB),
                      size: responsive.getIconSize(24),
                    ),
                  ),
                  SizedBox(width: responsive.getSpacing(12)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          project.name,
                          style: TextStyle(
                            fontSize: responsive.getFontSize(16),
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1F2937),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: responsive.getSpacing(6)),
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today,
                              size: responsive.getIconSize(13),
                              color: const Color(0xFF9CA3AF),
                            ),
                            SizedBox(width: responsive.getSpacing(6)),
                            Text(
                              'Start: ${DateFormat('dd-MM-yyyy').format(project.startDate)}',
                              style: TextStyle(
                                fontSize: responsive.getFontSize(12),
                                color: const Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: responsive.getSpacing(10),
                      vertical: responsive.getSpacing(6),
                    ),
                    decoration: BoxDecoration(
                      color: project.priorityColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      project.priority,
                      style: TextStyle(
                        fontSize: responsive.getFontSize(12),
                        fontWeight: FontWeight.w600,
                        color: project.priorityColor,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: responsive.getSpacing(16)),
              Row(
                children: [
                  Expanded(
                    child: _buildDetailItem(
                      responsive,
                      'Start',
                      DateFormat('dd-MM-yyyy').format(project.startDate),
                    ),
                  ),
                  SizedBox(width: responsive.getSpacing(8)),
                  Expanded(
                    child: _buildDetailItem(
                      responsive,
                      'End',
                      project.endDate != null
                          ? DateFormat('dd-MM-yyyy').format(project.endDate!)
                          : 'N/A',
                    ),
                  ),
                  SizedBox(width: responsive.getSpacing(8)),
                  Expanded(
                    child: _buildDetailItem(
                      responsive,
                      'Duration',
                      '${project.durationDays}d',
                    ),
                  ),
                ],
              ),
              SizedBox(height: responsive.getSpacing(16)),
              BlocProvider(
                create: (context) => ProjectStageBloc()..add(LoadProjectStage(project.id)),
                child: Column(
                  children: [
                    CompactProgressBar(project: project.id, completionPercentage: project.completionPercentage,),
                    SizedBox(height: responsive.getSpacing(12)),
                    _buildCompletionInfo(responsive, project.id),
                  ],
                ),
              ),
              SizedBox(height: responsive.getSpacing(16)),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _navigateToProjectDetails(project),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF2563EB),
                        side: const BorderSide(
                          color: Color(0xFF2563EB),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      icon: Icon(
                        Icons.visibility,
                        size: responsive.getIconSize(16),
                      ),
                      label: Text(
                        'View',
                        style: TextStyle(
                          fontSize: responsive.getFontSize(12),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: responsive.getSpacing(8)),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showDeleteConfirmation(project),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(
                          color: Colors.red,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      icon: Icon(
                        Icons.delete_outline,
                        size: responsive.getIconSize(16),
                      ),
                      label: Text(
                        'Delete',
                        style: TextStyle(
                          fontSize: responsive.getFontSize(12),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: responsive.getSpacing(8)),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showEditProjectDialog(project),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFF59E0B),
                        side: const BorderSide(
                          color: Color(0xFFF59E0B),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      icon: Icon(
                        Icons.edit,
                        size: responsive.getIconSize(16),
                      ),
                      label: Text(
                        'Edit',
                        style: TextStyle(
                          fontSize: responsive.getFontSize(12),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailItem(
      ResponsiveHelper responsive,
      String label,
      String value,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: responsive.getFontSize(11),
            color: const Color(0xFF9CA3AF),
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: responsive.getSpacing(4)),
        Text(
          value,
          style: TextStyle(
            fontSize: responsive.getFontSize(13),
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1F2937),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  void _navigateToProjectDetails(Project project) async {
    final stageBloc = ProjectStageBloc();
    stageBloc.add(LoadProjectStage(project.id));
    
    await for (final state in stageBloc.stream) {
      if (state is ProjectStageLoaded) {
        final nextPage = _getNextIncompleteStage(state.stageState, project);
        Navigator.push(context, MaterialPageRoute(builder: (context) => nextPage));
        break;
      } else if (state is ProjectStageError) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProjectPrerequisitesPage(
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
  
  Widget _getNextIncompleteStage(dynamic stageState, Project project) {
    print('Stage State Debug:');
    print('Prerequisites: ${stageState.prerequisitesCompleted}');
    print('Client Requirements: ${stageState.clientRequirementsCompleted}');
    print('Site Measurement: ${stageState.siteMeasurementCompleted}');
    
    // Stage 1: Prerequisites
    if (!stageState.prerequisitesCompleted) {
      print('Navigating to Prerequisites (Stage 1)');
      return ProjectPrerequisitesPage(
        project: project,
        organization: widget.organization,
        userRole: widget.userRole,
      );
    }
    
    // Stage 2: Client Requirements
    if (!stageState.clientRequirementsCompleted) {
      print('Navigating to Client Requirements (Stage 2)');
      return ClientRequirementPage(
        project: project,
        organization: widget.organization,
        userRole: widget.userRole,

      );
    }
    
    // Stage 3: Site Measurement
    if (!stageState.siteMeasurementCompleted) {
      print('Navigating to Site Measurement (Stage 3)');
      return SiteMeasurementPage(
        project: project,
        organization: widget.organization,
        userRole: widget.userRole,
        prerequisitesCompleted: true,
      );
    }
    
    // Stage 4: Sample Design
    if (!stageState.sampleDesignCompleted) {
      return SampleDesignFilesPage(
        project: project,
        organization: widget.organization,
        userRole: widget.userRole,
        siteMeasurementCompleted: true,
      );
    }
    
    // Stage 5: Work Schedule
    if (!stageState.workScheduleCompleted) {
      // print('=== Navigating to WorkSchedule ===');
      // print('Organization staff: ${widget.organization.staff}');
      // final projectWithStaff = Project(
      //   id: project.id,
      //   name: project.name,
      //   description: project.description,
      //   tags: project.tags,
      //   durationDays: project.durationDays,
      //   startDate: project.startDate,
      //   endDate: project.endDate,
      //   dueDate: project.dueDate,
      //   priority: project.priority,
      //   status: project.status,
      //   organizationId: project.organizationId,
      //   staffList: widget.organization.staff,
      //   createdAt: project.createdAt,
      //   updatedAt: project.updatedAt,
      //   completionPercentage: project.completionPercentage,
      //
      // );
      // print('Project with staff: ${projectWithStaff.staffList}');
      // print('=================================');
      return WorkScheduleOverviewPage(
        project: project,
        organization: widget.organization,
        userRole: widget.userRole,
        sampleDesignCompleted: true,
      );
    }
    
    // Stage 6: Technical Consultation
    if (!stageState.techConsultationCompleted) {
      return TechnicalConsultationPage(
        project: project,
        organization: widget.organization,
        userRole: widget.userRole,
      );
    }
    
    // Stage 7: Payment
    if (!stageState.paymentCompleted) {
      return PaymentPage(project: project,
          organization: widget.organization,
          userRole: widget.userRole);
    }
    
    // Stage 8: Ordering Material (does NOT depend on Modular Units)
    if (!stageState.orderingMaterialCompleted) {
      return OrderMaterialPage(project: project,
          organization: widget.organization,
          userRole: widget.userRole,
          paymentCompleted: true,
          );
    }
    
    // Stage 8.5: Modular Units (can be done in parallel or after ordering material)
    if (!stageState.modularUnitsCompleted) {
      return ModularUnitsPage(project: project,
          organization: widget.organization,
          userRole: widget.userRole,
          );
    }
    
    // Stage 10: Material Arrival
    if (!stageState.materialArrivalCompleted) {
      return MaterialCheckPage(project: project,
          organization: widget.organization,
          userRole: widget.userRole, ordermaterailCompleted: true,
      );
    }
    
    // All stages completed - go to last stage
    if (!stageState.installationCompleted) {
      return InstallationPage(project: project,
        organization: widget.organization,
        userRole: widget.userRole,
      );
    }
    if (!stageState.QualityCheckCompleted) {
      return QualityCheckOverviewPage(project: project,
        organization: widget.organization,
        userRole: widget.userRole,
      );
    }
    if (!stageState.CleaningCompleted) {
      return CleaningOverviewPage(project: project,
        organization: widget.organization,
        userRole: widget.userRole,
      );
    }
    if (!stageState.projectDeliveryCompleted) {
      return ProjectDeliveryPage(project: project,
        organizationId: widget.organization,
        userRole: widget.userRole,
      );
    }
    return ProjectDeliveryPage(project: project,
      organizationId: widget.organization,
      userRole: widget.userRole,
    );

  }

  void _showDeleteConfirmation(Project project) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Project'),
        content: Text('Are you sure you want to delete "${project.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<ProjectBloc>().add(DeleteProject(project.id));
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditProjectDialog(Project project) {
    ToastHelper.showError('Edit feature is not available yet. Please contact support if needed.');
  }

  Widget _buildCompletionInfo(ResponsiveHelper responsive, String projectId) {
    return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
      builder: (context, state) {
        if (state is! ProjectStageLoaded) {
          return SizedBox.shrink();
        }

        final stageState = state.stageState;
        DateTime? lastCompletedDate;
        String lastCompletedStage = '';

        // Find the most recent completion date
        if (stageState.materialArrivalCompletedDate != null) {
          lastCompletedDate = stageState.materialArrivalCompletedDate;
          lastCompletedStage = 'Material Check';
        } else if (stageState.orderingMaterialCompletedDate != null) {
          lastCompletedDate = stageState.orderingMaterialCompletedDate;
          lastCompletedStage = 'Order Material';
        } else if (stageState.modularUnitsCompletedDate != null) {
          lastCompletedDate = stageState.modularUnitsCompletedDate;
          lastCompletedStage = 'Modular Units';
        } else if (stageState.paymentCompletedDate != null) {
          lastCompletedDate = stageState.paymentCompletedDate;
          lastCompletedStage = 'Payment';
        } else if (stageState.techConsultationCompletedDate != null) {
          lastCompletedDate = stageState.techConsultationCompletedDate;
          lastCompletedStage = 'Technical Consultation';
        } else if (stageState.workScheduleCompletedDate != null) {
          lastCompletedDate = stageState.workScheduleCompletedDate;
          lastCompletedStage = 'Work Schedule';
        } else if (stageState.sampleDesignCompletedDate != null) {
          lastCompletedDate = stageState.sampleDesignCompletedDate;
          lastCompletedStage = 'Sample Design';
        } else if (stageState.siteMeasurementCompletedDate != null) {
          lastCompletedDate = stageState.siteMeasurementCompletedDate;
          lastCompletedStage = 'Site Measurement';
        } else if (stageState.clientRequirementsCompletedDate != null) {
          lastCompletedDate = stageState.clientRequirementsCompletedDate;
          lastCompletedStage = 'Client Requirements';
        } else if (stageState.prerequisitesCompletedDate != null) {
          lastCompletedDate = stageState.prerequisitesCompletedDate;
          lastCompletedStage = 'Prerequisites';
        }

        if (lastCompletedDate == null) {
          return SizedBox.shrink();
        }

        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: responsive.getSpacing(12),
            vertical: responsive.getSpacing(8),
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFF0F9FF),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: const Color(0xFF0EA5E9),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.check_circle,
                color: const Color(0xFF0EA5E9),
                size: responsive.getIconSize(16),
              ),
              SizedBox(width: responsive.getSpacing(8)),
              Expanded(
                child: Text(
                  'Last completed: $lastCompletedStage on ${DateFormat('dd-MM-yyyy HH:mm').format(lastCompletedDate)}',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(11),
                    color: const Color(0xFF0369A1),
                    fontWeight: FontWeight.w500,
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
}