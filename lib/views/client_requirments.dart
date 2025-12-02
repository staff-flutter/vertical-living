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
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/services/stage/stage_reset_service.dart';
import 'package:vertical_living/widgets/back_button_widget.dart';
import 'prerequisites_page.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';

import 'package:vertical_living/services/client_requirements_service.dart';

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
    print('🔵 [ClientRequirements] initState called');
    print('🔵 [ClientRequirements] widget.project.id: ${widget.project.id}');

    _clientService = ClientRequirementsService(ApiService.dio);
    print('✅ [ClientRequirements] ClientRequirementsService initialized');

    print('🟡 [ClientRequirements] Dispatching LoadProjectStage event...');
    context.read<ProjectStageBloc>().add(LoadProjectStage(widget.project.id, forceRefresh: true));
    print('✅ [ClientRequirements] LoadProjectStage event dispatched');

    print('🟡 [ClientRequirements] Calling _loadRequirementForm...');
    _loadRequirementForm();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    print('🔄 [ClientRequirements] didChangeDependencies called');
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

      if (data == null || data.isEmpty) {
        print('🔴 [ClientRequirements] API returned null or empty data');
        if (mounted) {
          setState(() => {
            _isLoading = false,
            _requirementData = {}, // ✅ Set empty data to allow page to render
          });
          // ✅ Don't show error toast, just log it
          print('⚠️ [ClientRequirements] No requirement form found, but allowing page to render');
        }
        return;
      }

      print('🟡 [ClientRequirements] Processing form data...');

      // Handle nested API response structure
      Map<String, dynamic> actualData = data;
      if (data.containsKey('data') && data['data'] is Map<String, dynamic>) {
        actualData = data['data'] as Map<String, dynamic>;
        print('🟡 [ClientRequirements] Found nested data structure, using data field');
      }

      // Check if actualData contains the _id field
      print('🟡 [ClientRequirements] Checking for _id field...');
      print('🟡 [ClientRequirements] actualData["_id"]: ${actualData["_id"]}');
      print('🟡 [ClientRequirements] actualData["_id"] type: ${actualData["_id"]?.runtimeType}');

      // Check for different possible ID field names
      String? formId;
      if (actualData.containsKey('_id') && actualData['_id'] != null) {
        formId = actualData['_id'] as String?;
        print('✅ [ClientRequirements] Found _id field: $formId');
      } else if (actualData.containsKey('id') && actualData['id'] != null) {
        formId = actualData['id'] as String?;
        print('✅ [ClientRequirements] Found id field: $formId');
      } else if (actualData.containsKey('formId') && actualData['formId'] != null) {
        formId = actualData['formId'] as String?;
        print('✅ [ClientRequirements] Found formId field: $formId');
      } else {
        print('🔴 [ClientRequirements] No ID field found in response');
        print('🔴 [ClientRequirements] Available keys: ${actualData.keys}');
      }

      if (mounted) {
        print('🟡 [ClientRequirements] Setting state...');
        setState(() {
          _requirementData = actualData;
          _formId = formId;
          _shareToken = actualData['shareToken'];
          _isLoading = false;

          print('✅ [ClientRequirements] State set:');
          print('✅ [ClientRequirements] _formId: $_formId');
          print('✅ [ClientRequirements] _shareToken: $_shareToken');

          // Load assigned staff information
          final assignedTo = actualData['assignedTo'] as Map<String, dynamic>?;
          if (assignedTo != null) {
            _assignedStaffId = assignedTo['_id'] as String?;
            _assignedStaffName = assignedTo['staffName'] as String?;
            print('✅ [ClientRequirements] Assigned staff: $_assignedStaffName ($_assignedStaffId)');
          } else {
            _assignedStaffId = null;
            _assignedStaffName = null;
            print('⚠️ [ClientRequirements] No assigned staff');
          }
        });
        print('✅ [ClientRequirements] State update completed');
      } else {
        print('⚠️ [ClientRequirements] Widget not mounted, skipping state update');
      }
    } catch (e, stackTrace) {
      print('🔴 [ClientRequirements] Error in _loadRequirementForm');
      print('🔴 [ClientRequirements] Error: $e');

      if (mounted) {
        setState(() => {
          _isLoading = false,
          _requirementData = {}, // ✅ Set empty data to allow page to render
        });
        // ✅ Don't show error toast, just log it - page should still be accessible
        print('⚠️ [ClientRequirements] Form loading failed, but allowing page to render');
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
    if (_submittingComplete) return;
    
    // ✅ Allow button to work even if _formId is null - let API handle it

    setState(() => _submittingComplete = true);

    try {
      // ✅ Always call API and handle whatever it returns
      final result = await _clientService.markFormCompleted(
        projectId: widget.project.id,
        formId: _formId ?? '', // ✅ Let API handle null/empty formId
      );
      
      // ✅ Only proceed if API call was successful - let API response determine state
      ToastHelper.showSuccess('Client Requirements stage marked as completed');
      await _loadRequirementForm();
      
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
    } catch (e) {
      // ✅ Show exact API error message
      ToastHelper.showError(e.toString());
    } finally {
      setState(() => _submittingComplete = false);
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

    return BlocConsumer<ProjectStageBloc, ProjectStageBlocState>(
      listener: (context, state) {
        print('🔄 [ClientRequirements] Bloc state changed: ${state.runtimeType}');
        // Refresh requirement data when bloc state changes
        if (state is ProjectStageLoaded && mounted) {
          print('🔄 [ClientRequirements] Refreshing requirement data after bloc state change');
          _loadRequirementForm();
        }
      },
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

  // Removed duplicate _buildContent method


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
              final completedAt = _requirementData?['timer']?['completedAt'] != null 
                  ? DateTime.parse(_requirementData!['timer']['completedAt']) 
                  : null;
              final isStageCompleted = completedAt != null ;

              return SizedBox(
                width: double.infinity,
                height: responsive.getButtonHeight(),
                child: ElevatedButton.icon(
                  onPressed: !canAccess
                      ? null
                      : _submittingComplete || isStageCompleted || _isLoading || _formId == null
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
                        : _isLoading
                            ? 'Loading...'
                            : _formId == null
                                ? 'Form Not Ready'
                        : _isLoading
                            ? 'Loading...'
                            : _formId == null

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
    final timer = _requirementData?['timer'] as Map<String, dynamic>?;
    final startedAtStr = timer?['startedAt'] as String?;
    final deadLineStr = timer?['deadLine'] as String?;
    final completedAtStr = timer?['completedAt'] as String?;

    final now = DateTime.now();
    final startedAt = startedAtStr != null ? DateTime.parse(startedAtStr) : null;
    final completedAt = completedAtStr != null ? DateTime.parse(completedAtStr) : null;
    final deadline = deadLineStr != null ? DateTime.parse(deadLineStr) : now.add(const Duration(days: 15));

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
    final currentDeadline = _requirementData?['timer']?['deadLine'] != null 
        ? DateTime.parse(_requirementData!['timer']['deadLine']) 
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


