import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import '../../utiils/responsive_helper.dart';
import '../../utiils/toast_helper.dart';
import '../../utiils/error_helper.dart';
import '../../models/organization.dart';
import '../../models/project.dart';
import '../../models/user_role.dart';
import '../../models/requirement_form.dart';
import '../../models/room_item.dart';
import '../bloc/project_stage/project_stage_bloc.dart';
import '../bloc/project_stage/project_stage_event.dart';
import '../bloc/organization/organization_bloc.dart';
import '../bloc/organization/organization_event.dart';
import '../bloc/organization/organization_state.dart';
import '../../widgets/project_detail_page_drawer.dart';
import '../widgets/back_button_widget.dart';
import 'prerequisites_page.dart';
import '../bloc/project_stage/project_stage_state.dart';
import '../services/api_service_auth.dart';
import '../services/requirement_form_service.dart';
import '../services/stage_reset_service.dart';
import '../services/staff_tasks_service.dart';
import '../widgets/generate_form_link_widget.dart';
import '../widgets/room_management_widget.dart';
import '../widgets/file_upload_widget.dart';
import '../widgets/client_data_widget.dart';
import '../widgets/staff_assignment_widget.dart';
import '../utils/stage_completion_helper.dart';
import '../widgets/project_progress_bar.dart';
import '../widgets/stage_timing_widget.dart';
import '../widgets/stage_completion_status.dart';
import '../utils/safe_area_wrapper.dart';
// import '../widgets/image_upload_gallery.dart';

import 'site_measurement_page.dart';

class ClientRequirementPage extends StatefulWidget {
  final Project project;
  final Organization organization;
  final UserRole userRole;
  final List<String> selectedPrerequisites;

  const ClientRequirementPage({
    Key? key,
    required this.project,
    required this.organization,
    required this.userRole,
    required this.selectedPrerequisites,
  }) : super(key: key);

  @override
  State<ClientRequirementPage> createState() => _ClientRequirementPageState();
}

class _ClientRequirementPageState extends State<ClientRequirementPage> {
  RequirementForm? _requirementForm;
  bool _isLoading = true;
  String? _formId;
  String? _shareToken;
  List<ProjectRoom> _rooms = [];
  List<String> _uploadedImages = [];
  Map<String, dynamic> _timers = {};
  bool _timersLoading = false;
  String? _assignedStaffName;
  String? _assignedStaffId;

  @override
  void initState() {
    super.initState();
    context.read<ProjectStageBloc>().add(LoadProjectStage(widget.project.id));
    _loadRequirementForm();


    // _loadTimers();
  }

  Future<void> _loadRequirementForm() async {
    try {
      final response = await RequirementFormService.getRequirementForm(
        projectId: widget.project.id,
      );

      if (response.success && response.data != null) {
        print('Requirement form data loaded: ${response.data}');
        print('Client data in response: ${response.data!['clientData']}');
        
        if (mounted) {
          setState(() {
            _requirementForm = RequirementForm.fromMap(response.data!);
            _formId = _requirementForm!.id;
            _shareToken = _requirementForm!.shareToken;
            _rooms = _requirementForm!.rooms;
            _isLoading = false;
            
            // Load assigned staff information
            final assignedTo = response.data!['assignedTo'] as Map<String, dynamic>?;
            if (assignedTo != null) {
              _assignedStaffId = assignedTo['_id'] as String?;
              _assignedStaffName = assignedTo['staffName'] as String?;
            } else {
              _assignedStaffId = null;
              _assignedStaffName = null;
            }
          });
          
          print('Parsed client data: ${_requirementForm!.clientData?.toMap()}');
        }
      } else {
        if (mounted) {
          setState(() => _isLoading = false);
          ToastHelper.showError('Unable to load requirement form. Please try again.');
        }

        setState(() {
          _assignedStaffId = null;
          _assignedStaffName = null;
        });

      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        final userFriendlyError = ErrorHelper.getUserFriendlyError(e.toString(), null);
        ToastHelper.showError(userFriendlyError);
      }
    }
  }

  // Future<void> _loadTimers() async {
  //   setState(() => _timersLoading = true);
  //   try {
  //     final response = await ApiService.getProjectTimers(projectId: widget.project.id);
  //     print('🔥 Timer API Response: ${response.success}');
  //     print('🔥 Timer API Data: ${response.data}');
  //
  //     if (response.success && response.data != null && mounted) {
  //       final data = response.data;
  //       if (data is Map<String, dynamic>) {
  //         print('🔥 Requirement Form Timer: ${data['requirementform']}');
  //         setState(() => _timers = data);
  //       }
  //     }
  //   } catch (e) {
  //     print('❌ Timer loading failed: $e');
  //   } finally {
  //     if (mounted) setState(() => _timersLoading = false);
  //   }
  // }
  bool _submittingComplete = false;

  Future<void> _onMarkComplete() async {
    if (_submittingComplete || _formId == null) return;
    
    setState(() => _submittingComplete = true);

    try {
      final response = await RequirementFormService.markFormCompleted(
        projectId: widget.project.id,
        formId: _formId!,
      );

      if (response.success) {
        context.read<ProjectStageBloc>().add(CompleteStage(widget.project.id, 1));
        ToastHelper.showSuccess('Client Requirements stage marked as completed');
        await _loadRequirementForm(); // Refresh to show completed status
      } else {
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      final userFriendlyError = ErrorHelper.getUserFriendlyError(e.toString(), null);
      ToastHelper.showError(userFriendlyError);
    } finally {
      setState(() => _submittingComplete = false);
    }
  }

  void _updateClientData(ClientData clientData) {
    setState(() {
      _requirementForm = RequirementForm(
        id: _requirementForm!.id,
        projectId: _requirementForm!.projectId,
        status: _requirementForm!.status,
        isEditable: _requirementForm!.isEditable,
        shareToken: _requirementForm!.shareToken,
        startedAt: _requirementForm!.startedAt,
        completedAt: _requirementForm!.completedAt,
        deadLine: _requirementForm!.deadLine,
        rooms: _requirementForm!.rooms,
        commonFiles: _requirementForm!.commonFiles,
        clientData: clientData,
      );
    });
  }

  void _updateCommonFiles(List<UploadedFile> files) {
    if (mounted) {
      setState(() {
        _requirementForm = RequirementForm(
          id: _requirementForm!.id,
          projectId: _requirementForm!.projectId,
          status: _requirementForm!.status,
          isEditable: _requirementForm!.isEditable,
          shareToken: _requirementForm!.shareToken,
          startedAt: _requirementForm!.startedAt,
          completedAt: _requirementForm!.completedAt,
          deadLine: _requirementForm!.deadLine,
          rooms: _requirementForm!.rooms,
          commonFiles: files,
          clientData: _requirementForm!.clientData,
        );
      });
      // Force immediate UI refresh
      Future.microtask(() => setState(() {}));
    }
  }

  void _updateRooms(List<ProjectRoom> rooms) {
    setState(() {
      _rooms = rooms;
      _requirementForm = RequirementForm(
        id: _requirementForm!.id,
        projectId: _requirementForm!.projectId,
        status: _requirementForm!.status,
        isEditable: _requirementForm!.isEditable,
        shareToken: _requirementForm!.shareToken,
        startedAt: _requirementForm!.startedAt,
        completedAt: _requirementForm!.completedAt,
        deadLine: _requirementForm!.deadLine,
        rooms: rooms,
        commonFiles: _requirementForm!.commonFiles,
        clientData: _requirementForm!.clientData,
      );
    });
  }


  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    
    return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
      builder: (context, state) {
        bool canAccess = false;
        
        if (state is ProjectStageLoaded) {
          canAccess = state.stageState.prerequisitesCompleted;
        }

        return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: Padding(
          padding: EdgeInsets.only(left: responsive.getSpacing(12)),
          child: BackButtonWidget(
            color: const Color(0xFF374151),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => ProjectPrerequisitesPage(
                    project: widget.project,
                    organization: widget.organization,
                    userRole: widget.userRole,
                  ),
                ),
              );
            },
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
        title: Row(
          children: [
            Icon(Icons.edit, color: const Color(0xFF2563EB), size: responsive.getIconSize(24)),
            SizedBox(width: responsive.getSpacing(12)),
            Expanded(
              child: Text(
                'Client Requirement Form',
                style: TextStyle(
                  fontSize: responsive.getFontSize(18),
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1F2937),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      drawer: ProjectDetailPageDrawer(
        project: widget.project,
        organization: widget.organization,
        userRole: widget.userRole,
      ),
      body: SafeArea(
        child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(responsive.getSpacing(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildActionButtons(responsive, canAccess),
                    SizedBox(height: responsive.getSpacing(20)),
                    if (!canAccess)
                      _buildErrorBox(responsive)
                    else if (_requirementForm != null) ...[
                      StageTimingWidget(
                        projectId: widget.project.id,
                        stageName: 'requirementform',
                        isCompleted: state is ProjectStageLoaded ? state.stageState.clientRequirementsCompleted : false,
                        canStart: canAccess,
                      ),
                      SizedBox(height: responsive.getSpacing(20)),
                      _buildStageTimings(responsive),
                      SizedBox(height: responsive.getSpacing(20)),
                      _buildPrerequisitesSummary(responsive),
                      SizedBox(height: responsive.getSpacing(20)),
                      StaffAssignmentWidget(
                        project: widget.project,
                        organization: widget.organization,
                        userRole: widget.userRole,
                        stageName: 'RequirementFormModel',
                        assignedStaffId: _assignedStaffId,
                        assignedStaffName: _assignedStaffName,
                        onStaffAssigned: (staffId, staffName) {
                          setState(() {
                            _assignedStaffId = staffId;
                            _assignedStaffName = staffName;
                          });
                        },
                      ),
                      SizedBox(height: responsive.getSpacing(20)),
                      ClientDataWidget(
                        projectId: widget.project.id,
                        organizationId: widget.organization.id,
                        token: _shareToken,
                        initialData: _requirementForm!.clientData,
                        onDataUpdated: (clientData) => _updateClientData(clientData),
                        isEditable: _requirementForm!.isEditable,
                      ),
                      SizedBox(height: responsive.getSpacing(20)),
                      if (_formId != null)
                        FileUploadWidget(
                          projectId: widget.project.id,
                          formId: _formId!,
                          initialFiles: _requirementForm!.commonFiles,
                          onFilesUpdated: (files) => _updateCommonFiles(files),
                          title: 'Common File Uploads',
                        ),
                      SizedBox(height: responsive.getSpacing(20)),
                      // ImageUploadGallery(
                      //   title: 'Client Requirement Images',
                      //   imageUrls: _uploadedImages,
                      //   onImagesSelected: (images) => _handleImageUpload(images),
                      //   onImageRemoved: (index) => _removeImage(index),
                      // ),
                      SizedBox(height: responsive.getSpacing(20)),
                      RoomManagementWidget(
                        projectId: widget.project.id,
                        rooms: _rooms,
                        onRoomsUpdated: (rooms) => _updateRooms(rooms),
                      ),
                      SizedBox(height: responsive.getSpacing(40)),
                      GenerateFormLinkWidget(projectId: widget.project.id),
                    ] else
                      Center(
                        child: Text(
                          'No requirement form data available',
                          style: TextStyle(
                            fontSize: responsive.getFontSize(16),
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ),
    );
      },
    );
  }

  // ===================== ACTION BUTTONS =====================
  Widget _buildActionButtons(ResponsiveHelper responsive, bool canAccess) {
    return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
      builder: (context, state) {
        bool isCompleted = false;
        if (state is ProjectStageLoaded) {
          isCompleted = state.stageState.clientRequirementsCompleted;
        }
        
        return Column(
          children: [
            () {
              final completedAt = _requirementForm?.completedAt;
              final isStageCompleted = completedAt != null;

              return SizedBox(
                width: double.infinity,
                height: responsive.getButtonHeight(),
                child: ElevatedButton.icon(
                  onPressed: !canAccess
                      ? null
                      : isStageCompleted
                          ? null
                          : _submittingComplete
                              ? null
                              : _onMarkComplete,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isStageCompleted
                        ? const Color(0xFF059669)
                        : !canAccess
                        ? const Color(0xFFD1D5DB)
                        : const Color(0xFF10B981),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  icon: _submittingComplete
                      ? SizedBox(
                          width: responsive.getIconSize(18),
                          height: responsive.getIconSize(18),
                          child: const CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Icon(
                          isStageCompleted ? Icons.check_circle : Icons.check_circle_outline,
                          size: responsive.getIconSize(20),
                        ),
                  label: Text(
                    _submittingComplete
                        ? 'Marking...'
                        : isStageCompleted
                        ? 'Completed ✓'
                        : 'Mark Complete',
                    style: TextStyle(fontSize: responsive.getFontSize(16), fontWeight: FontWeight.w600, color: Colors.white),
                  ),
                ),
              );
            }(),
            SizedBox(height: responsive.getSpacing(12)),
            SizedBox(
              width: double.infinity,
              height: responsive.getButtonHeight(),
              child: ElevatedButton.icon(
                onPressed: canAccess ? () async {
                  try {
                    final response = await StageResetService.resetRequirementForm(
                      projectId: widget.project.id,
                    );
                    if (response.success) {
                      context.read<ProjectStageBloc>().add(ResetStage(widget.project.id, 1));
                      ToastHelper.showSuccess('Client Requirements stage reset successfully');
                    } else {
                      ToastHelper.showError('Failed to reset stage: ${response.message}');
                    }
                  } catch (e) {
                    ToastHelper.showError('Error resetting stage: ${e.toString()}');
                  }
                } : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: canAccess ? const Color(0xFFDC2626) : const Color(0xFFD1D5DB),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                icon: Icon(Icons.restart_alt, size: responsive.getIconSize(20)),
                label: Text(
                  'Reset Stage',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(16),
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            SizedBox(height: responsive.getSpacing(12)),
            SizedBox(
              width: double.infinity,
              height: responsive.getButtonHeight(),
              child: ElevatedButton.icon(
                onPressed: canAccess ? () => ToastHelper.showSuccess('Document shared') : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: canAccess ? const Color(0xFF10B981) : const Color(0xFFD1D5DB),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                icon: Icon(Icons.share, size: responsive.getIconSize(20)),
                label: Text(
                  'Share Doc',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(16),
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

          ],
        );
      },
    );
  }

  // ===================== ERROR BOX =====================
  Widget _buildErrorBox(ResponsiveHelper responsive) {
    return Container(
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      decoration: BoxDecoration(
        color: const Color(0xFFFEE2E2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFCA5A5)),
      ),
      child: Row(
        children: [
          Icon(Icons.warning, color: const Color(0xFFDC2626), size: responsive.getIconSize(24)),
          SizedBox(width: responsive.getSpacing(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Error Occurred', style: TextStyle(fontSize: responsive.getFontSize(14), fontWeight: FontWeight.w600, color: const Color(0xFFDC2626))),
                SizedBox(height: responsive.getSpacing(4)),
                Text('Complete prerequisites first', style: TextStyle(fontSize: responsive.getFontSize(12), color: const Color(0xFFA5161D))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===================== STAGE TIMINGS =====================
  Widget _buildStageTimings(ResponsiveHelper responsive) {
    final deadline = _requirementForm?.deadLine ?? DateTime.now().add(const Duration(days: 15));
    final remaining = deadline.difference(DateTime.now());
    final remainingText = remaining.isNegative ? 'Overdue' : '${remaining.inDays}d ${remaining.inHours % 24}h ${remaining.inMinutes % 60}m';
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2563EB), width: 2),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.schedule, color: const Color(0xFF2563EB), size: responsive.getIconSize(24)),
              SizedBox(width: responsive.getSpacing(12)),
              Text('Stage Timings', style: TextStyle(fontSize: responsive.getFontSize(16), fontWeight: FontWeight.w700, color: const Color(0xFF1F2937))),
            ],
          ),
          SizedBox(height: responsive.getSpacing(16)),
          _buildTimingItem(responsive, Icons.play_circle, 'Started On', 
            _requirementForm?.startedAt != null ? DateFormat('dd MMM yyyy, hh:mm a').format(_requirementForm!.startedAt!) : 'Not Started', 0xFF3B82F6, false),
          SizedBox(height: responsive.getSpacing(12)),
          _buildTimingItem(responsive, Icons.check_circle, 'Completed On', 
            _requirementForm?.completedAt != null ? DateFormat('dd MMM yyyy, hh:mm a').format(_requirementForm!.completedAt!) : 'Not Available', 0xFF10B981, false),
          SizedBox(height: responsive.getSpacing(12)),
          _buildEditableTimingItem(responsive, Icons.calendar_today, 'Deadline', 
            DateFormat('dd MMM yyyy, hh:mm a').format(deadline), 0xFFA855F7, () => _showDeadlinePicker()),
          SizedBox(height: responsive.getSpacing(12)),
          _buildTimingItem(responsive, Icons.access_time, 'Remaining', remainingText, 0xFFF59E0B, false),
        ],
      ),
    );
  }

  Widget _buildTimingItem(ResponsiveHelper responsive, IconData icon, String label, String value, int colorValue, bool hasEdit) {
    Color color = Color(colorValue);
    return Row(
      children: [
        Icon(icon, size: responsive.getIconSize(20), color: color),
        SizedBox(width: responsive.getSpacing(12)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: responsive.getFontSize(12), fontWeight: FontWeight.w600, color: const Color(0xFF1F2937))),
              SizedBox(height: responsive.getSpacing(2)),
              Text(value, style: TextStyle(fontSize: responsive.getFontSize(13), fontWeight: FontWeight.w500, color: const Color(0xFF6B7280))),
            ],
          ),
        ),
        if (hasEdit) Icon(Icons.edit, size: responsive.getIconSize(18), color: const Color(0xFF2563EB)),
      ],
    );
  }

  Widget _buildEditableTimingItem(ResponsiveHelper responsive, IconData icon, String label, String value, int colorValue, VoidCallback onEdit) {
    Color color = Color(colorValue);
    return Row(
      children: [
        Icon(icon, size: responsive.getIconSize(20), color: color),
        SizedBox(width: responsive.getSpacing(12)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: responsive.getFontSize(12), fontWeight: FontWeight.w600, color: const Color(0xFF1F2937))),
              SizedBox(height: responsive.getSpacing(2)),
              Text(value, style: TextStyle(fontSize: responsive.getFontSize(13), fontWeight: FontWeight.w500, color: const Color(0xFF6B7280))),
            ],
          ),
        ),
        GestureDetector(
          onTap: onEdit,
          child: Icon(Icons.edit, size: responsive.getIconSize(18), color: const Color(0xFF2563EB)),
        ),
      ],
    );
  }

  Future<void> _showDeadlinePicker() async {
    if (_formId == null) return;
    
    final currentDeadline = _requirementForm?.deadLine ?? DateTime.now().add(const Duration(days: 15));
    
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: currentDeadline,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (pickedDate != null) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(currentDeadline),
      );

      if (pickedTime != null) {
        final newDeadline = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          pickedTime.hour,
          pickedTime.minute,
        );

        await _updateDeadline(newDeadline);
      }
    }
  }

  Future<void> _updateDeadline(DateTime newDeadline) async {
    if (_formId == null) {
      ToastHelper.showError('Form ID not available');
      return;
    }

    try {
      final response = await RequirementFormService.updateDeadline(
        projectId: widget.project.id,
        formId: _formId!,
        deadLine: newDeadline,
      );

      if (response.success) {
        setState(() {
          _requirementForm = RequirementForm(
            id: _requirementForm!.id,
            projectId: _requirementForm!.projectId,
            status: _requirementForm!.status,
            isEditable: _requirementForm!.isEditable,
            shareToken: _requirementForm!.shareToken,
            startedAt: _requirementForm!.startedAt,
            completedAt: _requirementForm!.completedAt,
            deadLine: newDeadline,
            rooms: _requirementForm!.rooms,
            commonFiles: _requirementForm!.commonFiles,
            clientData: _requirementForm!.clientData,
          );
        });
        ToastHelper.showSuccess('Deadline updated successfully');
      } else {
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      ToastHelper.showError('Error updating deadline: ${e.toString()}');
    }
  }



  // ===================== PREREQUISITES SUMMARY =====================
  Widget _buildPrerequisitesSummary(ResponsiveHelper responsive) {
    return Container(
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
          Text('Prerequisites Completed', style: TextStyle(fontSize: responsive.getFontSize(16), fontWeight: FontWeight.w700, color: const Color(0xFF1F2937))),
          SizedBox(height: responsive.getSpacing(12)),
          ...widget.selectedPrerequisites.map((prereq) {
            return Padding(
              padding: EdgeInsets.symmetric(vertical: responsive.getSpacing(6)),
              child: Row(
                children: [
                  Container(
                    width: responsive.getIconContainerSize(28),
                    height: responsive.getIconContainerSize(28),
                    decoration: BoxDecoration(color: const Color(0xFF10B981), borderRadius: BorderRadius.circular(50)),
                    child: Center(child: Icon(Icons.check, color: Colors.white, size: responsive.getIconSize(16))),
                  ),
                  SizedBox(width: responsive.getSpacing(12)),
                  Text(prereq, style: TextStyle(fontSize: responsive.getFontSize(13), fontWeight: FontWeight.w500, color: const Color(0xFF10B981))),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }




}


