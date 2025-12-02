import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vertical_living/views/project/projects_page.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/models/project_stage_state.dart';
import 'package:vertical_living/bloc/project/project_bloc.dart';
import 'package:vertical_living/bloc/project/project_event.dart';
import 'package:vertical_living/bloc/project/project_state.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_event.dart' hide UpdatePrerequisitesNotes, UpdatePrerequisitesBoolean;
import 'package:vertical_living/bloc/project_stage/project_stage_state.dart' as stage_state;
import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
import 'package:vertical_living/widgets/back_button_widget.dart';
import 'client_requirments.dart';


class ProjectPrerequisitesPage extends StatefulWidget {
  final Project project;
  final Organization organization;
  final UserRole userRole;
  final ProjectStageState? stageState; // ✅ Make it nullable

  const ProjectPrerequisitesPage({
    Key? key,
    required this.project,
    required this.organization,
    required this.userRole,
    this.stageState, // ✅ Optional now
  }) : super(key: key);

  @override
  State<ProjectPrerequisitesPage> createState() => _ProjectPrerequisitesPageState();
}

class _ProjectPrerequisitesPageState extends State<ProjectPrerequisitesPage> {
  late Map<String, bool> _selectedItems;
  Map<String, dynamic> _prerequisitesData = {};
  String? _prerequisitesId;
  Map<String, TextEditingController> _notesControllers = {};
  Map<String, Timer?> _debounceTimers = {};

  @override
  void initState() {
    super.initState();
    _selectedItems = {
      'Modular Work': false,
      'Electrical Work': false,
      'Plumbing Work': false,
      'Civil Work': false,
      'Decoration Work': false,
      'Carpentry Work': false,
    };
    
    // Initialize notes controllers
    _selectedItems.keys.forEach((key) {
      _notesControllers[key] = TextEditingController();
    });
    
    context.read<ProjectStageBloc>().add(LoadProjectStage(widget.project.id));
    context.read<ProjectBloc>().add(GetPrerequisitesDetails(widget.project.id));
  }

  @override
  void dispose() {
    _notesControllers.values.forEach((controller) => controller.dispose());
    _debounceTimers.values.forEach((timer) => timer?.cancel());
    super.dispose();
  }

  String _getSectionKey(String displayName) {
    // Map display names to actual API section names
    switch (displayName) {
      case 'Modular Work':
        return 'modularWork';
      case 'Electrical Work':
        return 'electricalWork';
      case 'Plumbing Work':
        return 'plumbingWork';
      case 'Civil Work':
        return 'civilWork';
      case 'Decoration Work':
        return 'decorationWork';
      case 'Carpentry Work':
        return 'carpentryWork';
      default:
        return displayName.toLowerCase().replaceAll(' ', '');
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return MultiBlocListener(
      listeners: [
        BlocListener<ProjectStageBloc, stage_state.ProjectStageBlocState>(
          listener: (context, state) {
            if (state is stage_state.ProjectStageLoaded) {
              setState(() {
                _selectedItems = Map.from(_selectedItems)..addAll(state.stageState.selectedPrerequisites);
                _prerequisitesData = state.stageState.prerequisitesData;
              });
            }
          },
        ),
        BlocListener<ProjectBloc, ProjectState>(
          listener: (context, state) {
            if (state is PrerequisitesLoaded) {
              setState(() {
                _prerequisitesData = state.prerequisites;
                _prerequisitesId = state.prerequisites['_id'];
                // Update notes controllers with loaded data
                _selectedItems.keys.forEach((key) {
                  final sectionKey = _getSectionKey(key);
                  if (state.prerequisites[sectionKey] != null) {
                    _notesControllers[key]?.text = state.prerequisites[sectionKey]['notes'] ?? '';
                    _selectedItems[key] = state.prerequisites[sectionKey]['isRequired'] ?? false;
                  }
                });
              });
              context.read<ProjectStageBloc>().add(UpdatePrerequisitesData(widget.project.id, state.prerequisites));
            } else if (state is PrerequisitesUpdated) {
              setState(() {
                _prerequisitesData = state.prerequisites;
              });
              context.read<ProjectStageBloc>().add(UpdatePrerequisitesData(widget.project.id, state.prerequisites));
              ToastHelper.showSuccess('Prerequisites updated successfully');
            } else if (state is ProjectError) {
              ToastHelper.showError(state.message);
            }
          },
        ),
      ],
      child: Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: Padding(
          padding: EdgeInsets.only(left: responsive.getSpacing(12)),
          child: BackButtonWidget(
            color: const Color(0xFF374151),
            onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_)=>ProjectsPage(organization: widget.organization, userRole: widget.userRole))),
          ),
        ),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: Icon(Icons.menu, color: const Color(0xFF374151), size: responsive.getIconSize(24)),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
        ],
        title: Text(
          'Project Prerequisites',
          style: TextStyle(
            fontSize: responsive.getFontSize(18),
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1F2937),
          ),
        ),
      ),
      drawer: ProjectDetailPageDrawer(
        project: widget.project,
        organization: widget.organization,
        userRole: widget.userRole,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(responsive.getSpacing(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Prerequisites List (Clickable)
              ..._selectedItems.entries.map((entry) {
                bool isSelected = _selectedItems[entry.key] ?? false;
                return GestureDetector(
                  onTap: () {
                    setState(() => _selectedItems[entry.key] = !isSelected);
                    context.read<ProjectStageBloc>().add(UpdatePrerequisitesData(widget.project.id, _selectedItems));
                    
                    // Update API if prerequisites ID is available
                    if (_prerequisitesId != null) {
                      final sectionKey = _getSectionKey(entry.key);
                      context.read<ProjectBloc>().add(UpdatePrerequisitesBoolean(
                        _prerequisitesId!,
                        sectionKey,
                        !isSelected,
                      ));
                    }
                  },
                  child: Container(
                    margin: EdgeInsets.only(bottom: responsive.getSpacing(12)),
                    padding: EdgeInsets.all(responsive.getSpacing(12)),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFFDCFCE7) : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? const Color(0xFF10B981) : const Color(0xFFE5E7EB),
                        width: 2,
                      ),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))],
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.chevron_right, color: isSelected ? const Color(0xFF10B981) : const Color(0xFF6B7280)),
                        SizedBox(width: responsive.getSpacing(12)),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.key,
                                style: TextStyle(
                                  fontSize: responsive.getFontSize(16),
                                  fontWeight: FontWeight.w600,
                                  color: isSelected ? const Color(0xFF10B981) : const Color(0xFF1F2937),
                                ),
                              ),
                              SizedBox(height: responsive.getSpacing(2)),
                              Text(
                                'Status: • ${isSelected ? "Selected" : "Not Required"}',
                                style: TextStyle(
                                  fontSize: responsive.getFontSize(12),
                                  color: isSelected ? const Color(0xFF10B981) : const Color(0xFF6B7280),
                                ),
                              ),
                              if (isSelected) ...[
                                SizedBox(height: responsive.getSpacing(8)),
                                TextField(
                                  controller: _notesControllers[entry.key],
                                  decoration: InputDecoration(
                                    hintText: 'Add notes for ${entry.key}',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    contentPadding: EdgeInsets.all(responsive.getSpacing(8)),
                                  ),
                                  maxLines: 2,
                                  onChanged: (value) {
                                    if (_prerequisitesId != null) {
                                      // Cancel previous timer
                                      _debounceTimers[entry.key]?.cancel();
                                      
                                      // Set new timer
                                      _debounceTimers[entry.key] = Timer(Duration(milliseconds: 500), () {
                                        final sectionKey = _getSectionKey(entry.key);
                                        context.read<ProjectBloc>().add(UpdatePrerequisitesNotes(
                                           _prerequisitesId!,
                                          sectionKey,
                                          value,
                                        ) as ProjectEvent);
                                      });
                                    }
                                  },
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (isSelected)
                          Container(
                            width: responsive.getIconContainerSize(28),
                            height: responsive.getIconContainerSize(28),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981),
                              borderRadius: BorderRadius.circular(50),
                            ),
                            child: Center(
                              child: Icon(Icons.check, color: Colors.white, size: responsive.getIconSize(16)),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              }).toList(),

              SizedBox(height: responsive.getSpacing(24)),

              // Prerequisites Summary
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))],
                ),
                padding: EdgeInsets.all(responsive.getSpacing(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Prerequisites Summary',
                      style: TextStyle(
                        fontSize: responsive.getFontSize(16),
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1F2937),
                      ),
                    ),
                    SizedBox(height: responsive.getSpacing(12)),
                    ..._selectedItems.entries
                        .where((e) => e.value)
                        .map((entry) {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: responsive.getSpacing(6)),
                        child: Row(
                          children: [
                            Container(
                              width: responsive.getIconContainerSize(28),
                              height: responsive.getIconContainerSize(28),
                              decoration: BoxDecoration(
                                color: const Color(0xFF10B981),
                                borderRadius: BorderRadius.circular(50),
                              ),
                              child: Center(
                                child: Icon(Icons.check, color: Colors.white, size: responsive.getIconSize(14)),
                              ),
                            ),
                            SizedBox(width: responsive.getSpacing(12)),
                            Text(
                              entry.key,
                              style: TextStyle(
                                fontSize: responsive.getFontSize(13),
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF10B981),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    if (_selectedItems.values.every((e) => !e))
                      Text(
                        'No prerequisites selected yet',
                        style: TextStyle(
                          fontSize: responsive.getFontSize(13),
                          color: const Color(0xFF9CA3AF),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                  ],
                ),
              ),

              SizedBox(height: responsive.getSpacing(24)),

              // Buttons
              BlocBuilder<ProjectBloc, ProjectState>(
                builder: (context, state) {
                  final isLoading = state is ProjectLoading;
                  return SizedBox(
                    width: double.infinity,
                    height: responsive.getButtonHeight(),
                    child: ElevatedButton(
                      onPressed: isLoading ? null : () {
                        context.read<ProjectBloc>().add(GetPrerequisitesDetails(widget.project.id));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF3F4F6),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: isLoading
                          ? SizedBox(
                              height: responsive.getIconSize(20),
                              width: responsive.getIconSize(20),
                              child: const CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              'Refresh Data',
                              style: TextStyle(
                                fontSize: responsive.getFontSize(15),
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF1F2937),
                              ),
                            ),
                    ),
                  );
                },
              ),
              SizedBox(height: responsive.getSpacing(12)),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: responsive.getButtonHeight(),
                      child: ElevatedButton(
                        onPressed: () {
                          context.read<ProjectStageBloc>().add(ResetStage(widget.project.id, 0));
                          setState(() {
                            _selectedItems.updateAll((key, value) => false);
                            _notesControllers.values.forEach((controller) => controller.clear());
                          });
                          ToastHelper.showSuccess('Prerequisites reset successfully');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFDC2626),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        child: Text(
                          'Reset',
                          style: TextStyle(
                            fontSize: responsive.getFontSize(15),
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: responsive.getSpacing(12)),
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: responsive.getButtonHeight(),
                      child: ElevatedButton(
                        onPressed: () {
                          // Mark prerequisites as completed
                          context.read<ProjectStageBloc>().add(CompleteStage(widget.project.id, 0));
                          ToastHelper.showSuccess('Prerequisites marked as complete');
                          
                          // Navigate to Client Requirement Form
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ClientRequirementPage(
                                project: widget.project,
                                organization: widget.organization,
                                userRole: widget.userRole,

                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2563EB),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        child: Text(
                          'Mark Complete & Continue',
                          style: TextStyle(
                            fontSize: responsive.getFontSize(15),
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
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
    ));
  }
}
