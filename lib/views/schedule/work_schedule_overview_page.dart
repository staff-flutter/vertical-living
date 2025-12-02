import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/views/sample_design_file_page.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
import 'package:vertical_living/services/work/work_schedule_apis.dart';
import 'package:vertical_living/widgets/back_button_widget.dart';
import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
import 'package:vertical_living/widgets/project_progress_bar.dart';
import 'package:vertical_living/utils/stage_completion_helper.dart';
import 'package:vertical_living/utils/stage_status_helper.dart';
import 'package:vertical_living/widgets/staff_assignment_widget.dart';
import 'package:vertical_living/widgets/stage_completion_button.dart';
import 'package:vertical_living/widgets/stage_error_box.dart';
import '../../services/project/requirement_form_service.dart';
import '../../services/staff/staff assignment service.dart';
import '../project/technical_consultation_page.dart';
import 'work_schedule_calendar_page.dart';

class WorkScheduleOverviewPage extends StatefulWidget {
  final Project project;
  final Organization organization;
  final UserRole userRole;
  final bool sampleDesignCompleted;

  const WorkScheduleOverviewPage({
    Key? key,
    required this.project,
    required this.organization,
    required this.userRole,
    this.sampleDesignCompleted = false,
  }) : super(key: key);

  @override
  State<WorkScheduleOverviewPage> createState() => _WorkScheduleOverviewPageState();
}

class _WorkScheduleOverviewPageState extends State<WorkScheduleOverviewPage> {
  String? _selectedStaff;
  String? _assignedStaffId;
  String? _assignedStaffName;
  Map<String, dynamic>? _stageTimer;
  String? _stageId;
  Map<String, dynamic>? _stageInfo;
  bool _loadingStageInfo = true;

  @override
  void initState() {
    super.initState();
    print('=== WorkScheduleOverviewPage initState ===');
    print('Organization staff: ${widget.organization.staff}');
    print('Project staffList: ${widget.project.staffList}');
    print('==========================================');
    context.read<ProjectStageBloc>().add(LoadProjectStage(widget.project.id));
    _loadStageInfo();
    _loadAssignedStaff();
    _loadStageTimer();
  }

  Future<void> _loadStageInfo() async {
    setState(() => _loadingStageInfo = true);
    try {
      final response = await WorkScheduleService.getWorkTaskMain(widget.project.id);
      if (mounted && response.success && response.data != null) {
        setState(() {
          _stageInfo = response.data;
          _loadingStageInfo = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingStageInfo = false);
      }
    }
  }

  Future<void> _loadAssignedStaff() async {
    try {
      final service = StaffAssignmentService();
      final assignment = await service.getStageAssignment(
        projectId: widget.project.id,
        stageName: 'WorkMainStageScheduleModel',
      );
      if (assignment != null && mounted) {
        setState(() {
          _assignedStaffId = assignment['staffId'];
          _assignedStaffName = assignment['staffName'];
        });
      }
    } catch (e) {
      // Handle error silently
    }
  }

  void _showStaffSelectionDialog() {
    final staffList = widget.project.staffList ?? [];
    print('=== Staff Selection Dialog ===');
    print('Available staff: $staffList');
    print('Staff count: ${staffList.length}');
    print('==============================');
    if (staffList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No staff available in organization')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Staff Member'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: staffList.map((staff) => ListTile(
            title: Text(staff),
            onTap: () {
              setState(() => _selectedStaff = staff);
              Navigator.pop(context);
            },
          )).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
      builder: (context, state) {
        bool canAccess = false;
        
        if (state is ProjectStageLoaded) {
          // Use parameter first, then fall back to bloc state
          canAccess = widget.sampleDesignCompleted || state.stageState.sampleDesignCompleted;
        } else {
          // If no bloc state yet, use the parameter
          canAccess = widget.sampleDesignCompleted;
        }

        print('[WorkSchedule] Parameter sampleDesignCompleted: ${widget.sampleDesignCompleted}');
        print('[WorkSchedule] BLoC state access: $canAccess');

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
                  builder: (context) => SampleDesignFilesPage(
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
            Icon(Icons.schedule, color: const Color(0xFF2563EB), size: responsive.getIconSize(24)),
            SizedBox(width: responsive.getSpacing(12)),
            Text(
              'Work Schedule Overview',
              style: TextStyle(fontSize: responsive.getFontSize(18), fontWeight: FontWeight.w700, color: const Color(0xFF1F2937)),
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
        child: SingleChildScrollView(
          padding: EdgeInsets.all(responsive.getSpacing(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Mark Complete Button
              () {
                final completedAt = _stageInfo?['completedAt'];
                final isStageCompleted = completedAt != null;

                return StageCompletionButton(
                  isCompleted: isStageCompleted,
                  isLoading: _loadingStageInfo,
                  canAccess: canAccess,
                  onPressed: () async {
                    final res = await WorkScheduleService.updateCompletionStatus(widget.project.id);
                    if (res.success) {
                      ToastHelper.showSuccess('Work Schedule marked as complete');
                      context.read<ProjectStageBloc>().add(CompleteStage(widget.project.id, 4));
                      await _loadStageInfo();
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TechnicalConsultationPage(
                            project: widget.project,
                            organization: widget.organization,
                            userRole: widget.userRole,
                          ),
                        ),
                      );
                    } else {
                      ToastHelper.showError('Failed to mark complete: ${res.message}');
                    }
                  },
                );
              }(),
              SizedBox(height: responsive.getSpacing(16)),

              // Staff Member
              StaffAssignmentWidget(
                project: widget.project,
                organization: widget.organization,
                userRole: widget.userRole,
                stageName: 'WorkMainStageScheduleModel',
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

              // Error or Content
              if (!canAccess)
                _buildSampleDesignErrorBox(responsive)
              else
                Column(
                  children: [
                    _buildStageTimingsCard(responsive),
                    SizedBox(height: responsive.getSpacing(16)),
                    _buildWorkScheduleCalendar(responsive),
                    SizedBox(height: responsive.getSpacing(16)),
                    // _buildDailyTaskPlanner(responsive),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
      },
    );
  }



  Widget _buildErrorBox(ResponsiveHelper responsive) {
    return StageErrorBox(
      title: 'An Error Occurred',
      message: 'Please complete Sample Design first',
    );
  }

  Widget _buildWorkScheduleCalendar(ResponsiveHelper responsive) {
    return GestureDetector(
      onTap: () {
        if (widget.project != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => WorkScheduleCalendarPage(
                project: widget.project,
                selectedStaff: _selectedStaff, organization: widget.organization,
              ),
            ),
          );
        }
      },
      child: Container(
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
            Row(
              children: [
                Icon(Icons.calendar_month, color: const Color(0xFF2563EB), size: responsive.getIconSize(24)),
                SizedBox(width: responsive.getSpacing(12)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Daily Task Management',
                        style: TextStyle(fontSize: responsive.getFontSize(16), fontWeight: FontWeight.w700, color: const Color(0xFF1F2937)),
                      ),
                      SizedBox(height: responsive.getSpacing(4)),
                      Text(
                        'View and manage work schedules in a calendar format. Add events, track progress, and plan daily tasks.',
                        style: TextStyle(fontSize: responsive.getFontSize(12), color: const Color(0xFF6B7280), height: 1.4),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios, color: const Color(0xFF9CA3AF), size: responsive.getIconSize(16)),
              ],
            ),
            SizedBox(height: responsive.getSpacing(16)),
            Row(
              children: [
                Expanded(child: _buildFeature(responsive, Icons.event, 'Add Events', const Color(0xFF2563EB))),
                SizedBox(width: responsive.getSpacing(16)),
                Expanded(child: _buildFeature(responsive, Icons.view_module, 'Calendar View', const Color(0xFF10B981))),
              ],
            ),
            SizedBox(height: responsive.getSpacing(8)),
            Row(
              children: [
                Expanded(child: _buildFeature(responsive, Icons.assignment, 'Work Reports', const Color(0xFFF59E0B))),
                SizedBox(width: responsive.getSpacing(16)),
                Expanded(child: _buildFeature(responsive, Icons.schedule, 'Time Tracking', const Color(0xFFA855F7))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDailyTaskPlanner(ResponsiveHelper responsive) {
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
          Row(
            children: [
              Icon(Icons.today, color: const Color(0xFF10B981), size: responsive.getIconSize(24)),
              SizedBox(width: responsive.getSpacing(12)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily Task Management',
                      style: TextStyle(fontSize: responsive.getFontSize(16), fontWeight: FontWeight.w700, color: const Color(0xFF1F2937)),
                    ),
                    SizedBox(height: responsive.getSpacing(4)),
                    Text(
                      'Access daily task planners by clicking on calendar dates. Track task progress and manage work assignments.',
                      style: TextStyle(fontSize: responsive.getFontSize(12), color: const Color(0xFF6B7280), height: 1.4),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: responsive.getSpacing(16)),
          Row(
            children: [
              Expanded(child: _buildFeature(responsive, Icons.task_alt, 'Task Tracking', const Color(0xFF10B981))),
              SizedBox(width: responsive.getSpacing(16)),
              Expanded(child: _buildFeature(responsive, Icons.trending_up, 'Progress Reports', const Color(0xFF2563EB))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeature(ResponsiveHelper responsive, IconData icon, String label, Color color) {
    return Row(
      children: [
        Container(
          width: responsive.getIconContainerSize(24),
          height: responsive.getIconContainerSize(24),
          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
          child: Center(child: Icon(icon, color: color, size: responsive.getIconSize(14))),
        ),
        SizedBox(width: responsive.getSpacing(8)),
        Text(label, style: TextStyle(fontSize: responsive.getFontSize(12), fontWeight: FontWeight.w500, color: color)),
      ],
    );
  }

  Widget _buildStageTimingsCard(ResponsiveHelper responsive) {
    final deadline = _stageTimer != null && _stageTimer!['deadLine'] != null 
        ? DateTime.parse(_stageTimer!['deadLine']) 
        : DateTime.now().add(const Duration(days: 30));
    final remaining = deadline.difference(DateTime.now());
    final remainingText = remaining.isNegative ? 'Overdue' : '${remaining.inDays}d ${remaining.inHours % 24}h';
    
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
              Expanded(
                child: Text('Work Schedule Stage Timings', style: TextStyle(fontSize: responsive.getFontSize(16), fontWeight: FontWeight.w700, color: const Color(0xFF1F2937))),
              ),
              GestureDetector(
                onTap: () {
                  print('🔄 Manual refresh triggered');
                  _loadStageTimer();
                },
                child: Icon(Icons.refresh, color: const Color(0xFF2563EB), size: responsive.getIconSize(20)),
              ),
            ],
          ),
          SizedBox(height: responsive.getSpacing(16)),
          Row(
            children: [
              Expanded(
                child: _buildTimingItem(responsive, Icons.play_circle, 'Started', 
                  _stageTimer?['startedAt'] != null ? DateFormat('dd MMM, hh:mm a').format(DateTime.parse(_stageTimer!['startedAt'])) : 'Not Started', 0xFF3B82F6),
              ),
              SizedBox(width: responsive.getSpacing(12)),
              Expanded(
                child: _buildTimingItem(responsive, Icons.calendar_today, 'Deadline', 
                  DateFormat('dd MMM, hh:mm a').format(deadline), 0xFFA855F7, showEdit: true),
              ),
            ],
          ),
          SizedBox(height: responsive.getSpacing(12)),
          _buildTimingItem(responsive, Icons.access_time, 'Time Remaining', remainingText, remaining.isNegative ? 0xFFDC2626 : 0xFFF59E0B),
        ],
      ),
    );
  }

  Widget _buildTimingItem(ResponsiveHelper responsive, IconData icon, String label, String value, int colorValue, {bool showEdit = false}) {
    Color color = Color(colorValue);
    
    return Row(
      children: [
        Icon(icon, size: responsive.getIconSize(20), color: color),
        SizedBox(width: responsive.getSpacing(8)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(label, style: TextStyle(fontSize: responsive.getFontSize(12), fontWeight: FontWeight.w600, color: const Color(0xFF1F2937))),
                  if (showEdit) ...[
                    SizedBox(width: responsive.getSpacing(8)),
                    GestureDetector(
                      onTap: _editWorkScheduleDeadline,
                      child: Icon(Icons.edit, size: responsive.getIconSize(14), color: const Color(0xFF2563EB)),
                    ),
                  ],
                ],
              ),
              SizedBox(height: responsive.getSpacing(2)),
              Text(value, style: TextStyle(fontSize: responsive.getFontSize(11), fontWeight: FontWeight.w500, color: const Color(0xFF6B7280))),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _editWorkScheduleDeadline() async {
    print('🔍 Debug work schedule deadline edit:');
    print('  Project ID: ${widget.project.id}');
    print('  _stageTimer: $_stageTimer');
    print('  _stageId: $_stageId');
    
    final stageId = _stageId ?? _stageTimer?['_id'];
    print('  Final stageId: $stageId');
    
    if (stageId == null) {
      ToastHelper.showError('Work schedule stage ID not available. Please refresh the page.');
      return;
    }

    final currentDeadline = _stageTimer != null && _stageTimer!['deadLine'] != null 
        ? DateTime.parse(_stageTimer!['deadLine']) 
        : DateTime.now().add(const Duration(days: 30));

    final now = DateTime.now();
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
              try {
                print('📅 Making API call with:');
                print('  Project ID: ${widget.project.id}');
                print('  Stage ID: $stageId');
                print('  New Deadline: $selectedDateTime');
                
                // Use work schedule deadline update endpoint (similar to site measurement)
                final response = await WorkScheduleService.updateWorkTaskDeadline(
                  projectId: widget.project.id,
                  formId: stageId,
                  deadLine: selectedDateTime,
                );

                if (response.success) {
                  ToastHelper.showSuccess('Deadline updated successfully');
                  await Future.delayed(Duration(milliseconds: 500));
                  await _loadStageTimer();
                  setState(() {});
                } else {
                  ToastHelper.showError(response.message);
                }
              } catch (e) {
                ToastHelper.showError('Failed to update deadline');
              }
            },
            child: const Text('Update Deadline'),
          ),
        ],
      ),
    );
  }

  Future<void> _loadStageTimer() async {
    print('🚀 Starting _loadStageTimer...');
    print('📋 Project ID: ${widget.project.id}');
    
    try {
      // Try multiple work schedule endpoints to find the stage ID
      print('🔍 Trying getWorkTaskMain...');
      final workTaskMainResponse = await WorkScheduleService.getWorkTaskMain(widget.project.id);
      print('📋 WorkTaskMain Response: ${workTaskMainResponse.data}');
      
      if (workTaskMainResponse.success && workTaskMainResponse.data != null) {
        final stageId = workTaskMainResponse.data?['_id'] as String?;
        final timerData = workTaskMainResponse.data?['timer'] as Map<String, dynamic>?;
        
        print('📋 WorkTaskMain Stage ID: $stageId');
        print('📋 WorkTaskMain Timer: $timerData');
        
        if (mounted && stageId != null) {
          setState(() {
            _stageTimer = timerData;
            _stageId = stageId;
          });
          
          print('✅ Updated _stageTimer: $_stageTimer');
          print('✅ Updated _stageId: $_stageId');
          return;
        }
      }
      
      print('🔍 Trying getWorkSchedule...');
      final workScheduleResponse = await WorkScheduleService.getWorkSchedule(widget.project.id);
      print('📋 Work Schedule Response: ${workScheduleResponse.data}');
      
      if (workScheduleResponse.success && workScheduleResponse.data != null) {
        final stageId = workScheduleResponse.data?['_id'] as String?;
        final timerData = workScheduleResponse.data?['timer'] as Map<String, dynamic>?;
        
        print('📋 Work Schedule Stage ID: $stageId');
        print('📋 Work Schedule Timer: $timerData');
        
        if (mounted && stageId != null) {
          setState(() {
            _stageTimer = timerData;
            _stageId = stageId;
          });
          
          print('✅ Updated _stageTimer: $_stageTimer');
          print('✅ Updated _stageId: $_stageId');
          return;
        }
      }
      
      print('🔍 Trying getDailySchedule...');
      final dailyScheduleResponse = await WorkScheduleService.getDailySchedule(widget.project.id);
      print('📋 Daily Schedule Response: ${dailyScheduleResponse.data}');
      
      if (dailyScheduleResponse.success && dailyScheduleResponse.data != null) {
        final stageId = dailyScheduleResponse.data?['_id'] as String?;
        final timerData = dailyScheduleResponse.data?['timer'] as Map<String, dynamic>?;
        
        print('📋 Daily Schedule Stage ID: $stageId');
        print('📋 Daily Schedule Timer: $timerData');
        
        if (mounted && stageId != null) {
          setState(() {
            _stageTimer = timerData;
            _stageId = stageId;
          });
          
          print('✅ Updated _stageTimer: $_stageTimer');
          print('✅ Updated _stageId: $_stageId');
          return;
        }
      }
      
      // Fallback to requirement form approach
      print('🔄 Falling back to requirement form approach...');
      final response = await RequirementFormService.getRequirementForm(projectId: widget.project.id);
      print('🔄 Timer data response: ${response.data}');
      
      if (response.success && response.data != null) {
        final timerData = response.data!['timer'] as Map<String, dynamic>?;
        final formId = response.data!['_id'] as String?;
        
        print('📋 Fallback Timer data: $timerData');
        print('📋 Fallback Form ID: $formId');
        
        if (mounted) {
          setState(() {
            _stageTimer = timerData;
            _stageId = formId;
          });
          
          print('✅ Updated _stageTimer: $_stageTimer');
          print('✅ Updated _stageId: $_stageId');
        }
      }
    } catch (e, stackTrace) {
      print('💥 Error loading stage timer: $e');
      print('📍 Stack trace: $stackTrace');
    }
  }

  Widget _buildSampleDesignErrorBox(ResponsiveHelper responsive) {
    return Center(
      child: Container(
        margin: EdgeInsets.all(responsive.getSpacing(16)),
        padding: EdgeInsets.all(responsive.getSpacing(20)),
        decoration: BoxDecoration(
          color: const Color(0xFFFEE2E2),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFFCA5A5)),
          boxShadow: [
            BoxShadow(
              color: Colors.red.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.design_services_outlined,
              color: const Color(0xFFDC2626),
              size: responsive.getIconSize(32),
            ),
            SizedBox(width: responsive.getSpacing(16)),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sample Design Not Completed',
                    style: TextStyle(
                      fontSize: responsive.getFontSize(16),
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFDC2626),
                    ),
                  ),
                  SizedBox(height: responsive.getSpacing(8)),
                  Text(
                    'Sample design must be completed before starting work schedule.',
                    style: TextStyle(
                      fontSize: responsive.getFontSize(14),
                      color: const Color(0xFF991B1B),
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: responsive.getSpacing(12)),
                  SizedBox(
                    width: double.infinity,
                    height: responsive.getButtonHeight(),
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SampleDesignFilesPage(
                              project: widget.project,
                              organization: widget.organization,
                              userRole: widget.userRole,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3B82F6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: Icon(Icons.arrow_back, size: responsive.getIconSize(18)),
                      label: Text(
                        'Back to Sample Design',
                        style: TextStyle(
                          fontSize: responsive.getFontSize(14),
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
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
    );
  }
}
