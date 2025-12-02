import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/utils/error_helper.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/models/requirement_form.dart';
import 'package:vertical_living/models/room_item.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
import 'package:vertical_living/bloc/organization/organization_bloc.dart';
import 'package:vertical_living/bloc/organization/organization_event.dart';
import 'package:vertical_living/bloc/organization/organization_state.dart';
import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
import 'package:vertical_living/widgets/back_button_widget.dart';
import 'prerequisites_page.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/services/project/requirement_form_service.dart';
import 'package:vertical_living/services/project/client_requirements_service.dart';
import 'package:vertical_living/services/stage/stage_reset_service.dart';
import 'package:vertical_living/services/staff/staff_tasks_service.dart';
import 'package:vertical_living/widgets/generate_form_link_widget.dart';
import 'package:vertical_living/widgets/room_management_widget.dart';
import 'package:vertical_living/widgets/file_upload_widget.dart';
import 'package:vertical_living/widgets/client_data_widget.dart';
import 'package:vertical_living/widgets/staff_assignment_widget.dart';
import 'package:vertical_living/utils/stage_completion_helper.dart';
import 'package:vertical_living/widgets/project_progress_bar.dart';
import 'package:vertical_living/widgets/stage_timing_widget.dart';
import 'package:vertical_living/widgets/stage_completion_status.dart';
import 'package:vertical_living/utils/safe_area_wrapper.dart';
// import '../widgets/image_upload_gallery.dart';

import 'site_measurement_page.dart';

class ClientRequirementPage extends StatefulWidget {
  final Project project;
  final Organization organization;
  final UserRole userRole;


  const ClientRequirementPage({
    Key? key,
    required this.project,
    required this.organization,
    required this.userRole,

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
  Map<String, dynamic>? _requirementData;
  late ClientRequirementsService _clientService;

  @override
  void initState() {
    super.initState();
    _clientService = ClientRequirementsService(ApiService.dio);
    context.read<ProjectStageBloc>().add(LoadProjectStage(widget.project.id));
    _loadRequirementForm();
  }

  Future<void> _loadRequirementForm() async {
    print('🔵 [ClientRequirements] _loadRequirementForm called');
    print('🔵 [ClientRequirements] projectId: ${widget.project.id}');
    
    try {
      print('🟡 [ClientRequirements] Calling getRequirementForm API...');
      final data = await _clientService.getRequirementForm(widget.project.id);
      print('✅ [ClientRequirements] getRequirementForm API returned');
      print('✅ [ClientRequirements] Raw data type: ${data.runtimeType}');
      print('✅ [ClientRequirements] Raw data: $data');
      
      if (mounted) {
        print('🟡 [ClientRequirements] Processing form data...');
        
        // Safe data extraction with type checking
        final formData = data['data'];
        print('🟡 [ClientRequirements] formData type: ${formData.runtimeType}');
        print('🟡 [ClientRequirements] formData: $formData');
        
        if (formData is Map<String, dynamic>) {
          print('🟡 [ClientRequirements] Found nested data structure, using data field');
          print('🟡 [ClientRequirements] Checking for _id field...');
          print('🟡 [ClientRequirements] formData["_id"]: ${formData['_id']}');
          print('🟡 [ClientRequirements] formData["_id"] type: ${formData['_id'].runtimeType}');
          
          final formId = formData['_id'];
          final shareToken = formData['shareToken'];
          final assignedTo = formData['assignedTo'];
          
          print('✅ [ClientRequirements] Found _id field: $formId');
          print('🟡 [ClientRequirements] Setting state...');
          
          setState(() {
            _requirementData = data;
            _formId = formId is String ? formId : null;
            _shareToken = shareToken is String ? shareToken : null;
            
            // Safe assignedTo handling
            if (assignedTo is Map<String, dynamic>) {
              _assignedStaffId = assignedTo['_id'] is String ? assignedTo['_id'] : null;
              _assignedStaffName = assignedTo['staffName'] is String ? assignedTo['staffName'] : null;
            } else if (assignedTo is String) {
              _assignedStaffId = assignedTo;
              _assignedStaffName = null;
            } else {
              _assignedStaffId = null;
              _assignedStaffName = null;
            }
            
            _isLoading = false;
          });
          
          print('✅ [ClientRequirements] State set:');
          print('✅ [ClientRequirements] _formId: $_formId');
          print('✅ [ClientRequirements] _shareToken: $_shareToken');
        } else {
          print('⚠️ [ClientRequirements] formData is not a Map, setting defaults');
          setState(() {
            _requirementData = data;
            _formId = null;
            _shareToken = null;
            _assignedStaffId = null;
            _assignedStaffName = null;
            _isLoading = false;
          });
        }
      }
    } catch (e, stackTrace) {
      print('🔴 [ClientRequirements] Error in _loadRequirementForm');
      print('🔴 [ClientRequirements] Error: $e');
      print('🔴 [ClientRequirements] Stack trace: $stackTrace');
      print('! [ClientRequirements] Form loading failed, but allowing page to render');
      
      if (mounted) {
        setState(() {
          _isLoading = false;
          _requirementData = null;
          _formId = null;
          _shareToken = null;
          _assignedStaffId = null;
          _assignedStaffName = null;
        });
        // Don't show error toast to avoid disrupting user experience
        // ToastHelper.showError('Failed to load requirement form');
      }
    }
    
    print('✅ [ClientRequirements] _loadRequirementForm finished');
    print('✅ [ClientRequirements] Final _formId: $_formId');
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
    print('🔵 [ClientRequirements] _onMarkComplete called');
    print('🔵 [ClientRequirements] _submittingComplete: $_submittingComplete');
    print('🔵 [ClientRequirements] _formId: $_formId');
    print('🔵 [ClientRequirements] projectId: ${widget.project.id}');
    
    if (_submittingComplete || _formId == null) {
      print('🔴 [ClientRequirements] Early return - _submittingComplete: $_submittingComplete, _formId: $_formId');
      return;
    }
    
    setState(() => _submittingComplete = true);
    print('🟢 [ClientRequirements] Set _submittingComplete to true');

    try {
      print('🟡 [ClientRequirements] Calling markFormCompleted API...');
      print('🟡 [ClientRequirements] projectId: ${widget.project.id}');
      print('🟡 [ClientRequirements] formId: $_formId');
      
      final result = await _clientService.markFormCompleted(
        projectId: widget.project.id,
        formId: _formId!,
      );
      
      print('✅ [ClientRequirements] markFormCompleted API returned: $result');
      
      print('🟡 [ClientRequirements] Dispatching CompleteStage event to bloc...');
      print('🟡 [ClientRequirements] projectId: ${widget.project.id}, stage: 1');
      context.read<ProjectStageBloc>().add(CompleteStage(widget.project.id, 1));
      print('✅ [ClientRequirements] CompleteStage event dispatched');
      
      print('🟡 [ClientRequirements] Showing success toast...');
      ToastHelper.showSuccess('Client Requirements stage marked as completed');
      print('✅ [ClientRequirements] Success toast shown');
      
      print('🟡 [ClientRequirements] Reloading requirement form...');
      await _loadRequirementForm();
      print('✅ [ClientRequirements] Requirement form reloaded');
      
      print('🟡 [ClientRequirements] Navigating to SiteMeasurementPage...');
      // Navigate to next stage
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => SiteMeasurementPage(
            project: widget.project,
            organization: widget.organization,
            userRole: widget.userRole,
          ),
        ),
      );
      print('✅ [ClientRequirements] Navigation completed');
    } catch (e, stackTrace) {
      print('🔴 [ClientRequirements] ERROR in _onMarkComplete: $e');
      print('🔴 [ClientRequirements] Stack trace: $stackTrace');
      ToastHelper.showError('Failed to complete stage: ${e.toString()}');
    } finally {
      print('🟡 [ClientRequirements] Setting _submittingComplete to false');
      setState(() => _submittingComplete = false);
      print('✅ [ClientRequirements] _onMarkComplete finished');
    }
  }

  void _updateClientData(ClientData clientData) {
    setState(() {
      // Just trigger a UI refresh - the actual data is managed by the widget
    });
  }

  void _updateCommonFiles(List<UploadedFile> files) {
    if (mounted) {
      setState(() {
        // Just trigger a UI refresh - the actual data is managed by the widget
      });
    }
  }

  void _updateRooms(List<ProjectRoom> rooms) {
    setState(() {
      _rooms = rooms;
      // Just trigger a UI refresh - the actual data is managed by the widget
    });
  }


  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    
    return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
      builder: (context, state) {
        bool canAccess = true;
        bool isClientReqCompleted = false;

        if (state is ProjectStageLoaded) {
          final s = state.stageState;
          // canAccess = s.prerequisitesCompleted;        // gate access
          isClientReqCompleted = s.clientRequirementsCompleted;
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
                    else if (_requirementData != null) ...[

                      _buildStageTimingsCard(responsive),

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
                        initialData: null, // Will be loaded from _requirementData
                        onDataUpdated: (clientData) => _updateClientData(clientData),
                      ),
                      SizedBox(height: responsive.getSpacing(20)),
                      if (_formId != null)
                        FileUploadWidget(
                          projectId: widget.project.id,
                          formId: _formId!,
                          initialFiles: [], // Will be loaded from _requirementData
                          onFilesUpdated: (files) => _updateCommonFiles(files),
                          title: 'Common File Uploads',
                        ),
                      SizedBox(height: responsive.getSpacing(20)),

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
              final formData = _requirementData?['data'];
              final timer = (formData is Map<String, dynamic>) ? formData['timer'] : null;
              final completedAtStr = (timer is Map<String, dynamic>) ? timer['completedAt'] as String? : null;
              final completedAt = completedAtStr != null 
                  ? DateTime.parse(completedAtStr) 
                  : null;
              final isStageCompleted = completedAt != null;
              
              print('🔍 [ClientRequirements] Button state debug:');
              print('🔍 [ClientRequirements] isCompleted (from bloc): $isCompleted');
              print('🔍 [ClientRequirements] completedAt (from API): $completedAt');
              print('🔍 [ClientRequirements] isStageCompleted (local): $isStageCompleted');

              return SizedBox(
                width: double.infinity,
                height: responsive.getButtonHeight(),
                child: ElevatedButton.icon(
                  onPressed: !canAccess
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

  Future<void> _updateDeadline(DateTime newDeadline) async {
    if (_formId == null) return;

    try {
      await _clientService.updateDeadline(
        projectId: widget.project.id,
        formId: _formId!,
        deadline: newDeadline,
      );
      ToastHelper.showSuccess('Deadline updated successfully');
      await _loadRequirementForm();
    } catch (e) {
      ToastHelper.showError('Failed to update deadline');
    }
  }

  Widget _buildStageTimingsCard(ResponsiveHelper r) {
    final formData = _requirementData?['data'];
    final timer = (formData is Map<String, dynamic>) ? formData['timer'] : null;
    final startedAtStr = (timer is Map<String, dynamic>) ? timer['startedAt'] as String? : null;
    final deadLineStr = (timer is Map<String, dynamic>) ? timer['deadLine'] as String? : null;
    final completedAtStr = (timer is Map<String, dynamic>) ? timer['completedAt'] as String? : null;
    
    print('---------building stage data-----------');
    print('timer: $timer');
    print('startedAtStr: $startedAtStr');
    print('deadLineStr: $deadLineStr');
    print('completedAtStr: $completedAtStr');

    final now = DateTime.now();
    final startedAt = startedAtStr != null ? DateTime.parse(startedAtStr) : null;
    final completedAt = completedAtStr != null ? DateTime.parse(completedAtStr) : null;
    final deadline = deadLineStr != null ? DateTime.parse(deadLineStr) : now.add(const Duration(days: 15));
    
    print('startedAt parsed: $startedAt');
    print('completedAt parsed: $completedAt');
    print('deadline parsed: $deadline');

    final remaining = deadline.difference(now);
    final remainingText = remaining.isNegative
        ? 'Overdue'
        : '${remaining.inDays}d ${remaining.inHours % 24}h ${remaining.inMinutes % 60}m';

    String fmt(DateTime dt) => DateFormat('dd MMM yyyy, hh:mm a').format(dt);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2563EB), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          )
        ],
      ),
      padding: EdgeInsets.all(r.getSpacing(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.schedule, color: const Color(0xFF2563EB), size: r.getIconSize(24)),
              SizedBox(width: r.getSpacing(12)),
              Text('Stage Timings', style: TextStyle(
                fontSize: r.getFontSize(16),
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1F2937),
              )),
            ],
          ),
          SizedBox(height: r.getSpacing(16)),
          _stageRow(r, Icons.play_circle, 'Started On', startedAt != null ? fmt(startedAt) : 'Not Started', 0xFF3B82F6),
          SizedBox(height: r.getSpacing(12)),
          _stageRow(r, Icons.check_circle, 'Completed On', completedAt != null ? fmt(completedAt) : 'Not Available', 0xFF10B981),
          SizedBox(height: r.getSpacing(12)),
          _stageRow(r, Icons.calendar_today, 'Deadline', fmt(deadline), 0xFFA855F7, onEdit: _editDeadline),
          SizedBox(height: r.getSpacing(12)),
          _stageRow(r, Icons.access_time, 'Remaining', remainingText, 0xFFF59E0B),
        ],
      ),
    );
  }

  Widget _stageRow(ResponsiveHelper r, IconData icon, String label, String value, int color, {VoidCallback? onEdit}) {
    return Row(
      children: [
        Icon(icon, size: r.getIconSize(20), color: Color(color)),
        SizedBox(width: r.getSpacing(12)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(
                fontSize: r.getFontSize(12),
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1F2937),
              )),
              SizedBox(height: r.getSpacing(2)),
              Text(value, style: TextStyle(
                fontSize: r.getFontSize(13),
                fontWeight: FontWeight.w500,
                color: const Color(0xFF6B7280),
              )),
            ],
          ),
        ),
        if (onEdit != null)
          IconButton(
            tooltip: 'Edit',
            icon: Icon(Icons.edit, size: r.getIconSize(18), color: const Color(0xFF2563EB)),
            onPressed: onEdit,
          ),
      ],
    );
  }

  Future<void> _editDeadline() async {
    if (_formId == null) return;

    final now = DateTime.now();
    final formData = _requirementData?['data'];
    final timer = (formData is Map<String, dynamic>) ? formData['timer'] : null;
    final deadLineStr = (timer is Map<String, dynamic>) ? timer['deadLine'] as String? : null;
    final currentDeadline = deadLineStr != null 
        ? DateTime.parse(deadLineStr) 
        : now.add(const Duration(days: 15));
    DateTime selectedDateTime = currentDeadline.isBefore(now) ? now : currentDeadline;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Deadline'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Current Deadline: ${currentDeadline.toString().substring(0, 16)}'),
            const SizedBox(height: 16),
            StatefulBuilder(
              builder: (context, setState) => Column(
                children: [
                  Text('Selected: ${selectedDateTime.toString().substring(0, 16)}'),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: selectedDateTime.isBefore(now) ? now : selectedDateTime,
                        firstDate: now,
                        lastDate: now.add(const Duration(days: 365)),
                      );
                      if (date != null) {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.fromDateTime(selectedDateTime),
                        );
                        if (time != null) {
                          setState(() {
                            selectedDateTime = DateTime(
                              date.year,
                              date.month,
                              date.day,
                              time.hour,
                              time.minute,
                            );
                          });
                        }
                      }
                    },
                    child: const Text('Select Date & Time'),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await _updateDeadline(selectedDateTime);
            },
            child: const Text('Update Deadline'),
          ),
        ],
      ),
    );
  }



  // ===================== PREREQUISITES SUMMARY =====================

}


