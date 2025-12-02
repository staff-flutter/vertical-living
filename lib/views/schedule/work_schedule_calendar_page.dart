import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:file_picker/file_picker.dart';
import 'package:vertical_living/models/organization.dart';
import 'dart:io';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/work_event.dart';
import 'package:vertical_living/services/work/work_schedule_apis.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vertical_living/widgets/daily_task_image_widget.dart';
import '../../bloc/project_stage/project_stage_bloc.dart';
import '../../bloc/project_stage/project_stage_event.dart';
import '../../bloc/project_stage/project_stage_state.dart';

import '../events/add_events_page.dart';
import '../reports/createReport.dart';
import '../reports/reports_list_page.dart';

final Color kPrimaryColor = const Color(0xFF4527A0);
final Color kSecondaryColor = const Color(0xFF4CAF50);
final Color kDeleteColor = Colors.red;
final Color kBackgroundColor = const Color(0xFFF5F5F5);

class WorkScheduleCalendarPage extends StatefulWidget {
  final Project? project;
  final String? selectedStaff;
  final Organization organization;
  const WorkScheduleCalendarPage({Key? key, this.project, this.selectedStaff, required this.organization}) : super(key: key);

  @override
  State<WorkScheduleCalendarPage> createState() => _WorkScheduleCalendarPageState();
}

class _WorkScheduleCalendarPageState extends State<WorkScheduleCalendarPage> {
  late final ValueNotifier<List<WorkEvent>> _selectedEvents;
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.utc(2025, 11, 10);
  DateTime? _selectedDay;
  List<Map<String, dynamic>> _taskImages = [];
  bool _isUploading = false;
  late ValueNotifier<List<Map<String, dynamic>>> _taskImagesNotifier;
  late ValueNotifier<bool> _isUploadingNotifier;
  bool _isLoadingSchedule = false;
  Map<String, dynamic> _dailyScheduleData = {};
  Map<String, dynamic>? _stageTimer;
  String? _stageFormId;

  final Map<DateTime, List<WorkEvent>> _events = <DateTime, List<WorkEvent>>{};

  @override
  void initState() {
    super.initState();
    print('=== WorkScheduleCalendarPage initState ===');
    print('Project staffList: ${widget.project?.staffList}');
    print('Selected staff: ${widget.selectedStaff}');
    print('==========================================');
    _selectedDay = DateTime.utc(2025, 11, 10);
    _selectedEvents = ValueNotifier(_getEventsForDay(_selectedDay!));
    _taskImagesNotifier = ValueNotifier(_taskImages);
    _isUploadingNotifier = ValueNotifier(_isUploading);
    _loadWorkTaskMain();
    _loadDailySchedule();
    _loadWorkScheduleByDate();
    // _loadStageTimer();
  }

  Future<void> _loadWorkTaskMain() async {
    if (widget.project?.id == null) return;

    try {
      final response = await WorkScheduleService.getWorkTaskMain(
          widget.project!.id);
      if (response.success && response.data != null) {
        print('Work task main data loaded: ${response.data}');
        // Process the stage information as needed
      }
    } catch (e) {
      print('Error loading work task main: $e');
    }
  }

  Future<void> _loadDailySchedule() async {
    print('\n📅 === LOAD DAILY SCHEDULE DEBUG ===');
    print('Project ID: ${widget.project?.id}');

    if (widget.project?.id == null) {
      print('❌ No project ID, returning');
      return;
    }

    setState(() => _isLoadingSchedule = true);
    try {
      print('Calling getDailySchedule API...');
      final response = await WorkScheduleService.getDailySchedule(
          widget.project!.id);

      print('API Response:');
      print('  Success: ${response.success}');
      print('  Status Code: ${response.statusCode}');
      print('  Message: ${response.message}');
      print('  Data: ${response.data}');

      if (response.success && response.data != null) {
        final responseData = response.data! as Map<String, dynamic>;
        print('Raw response data: $responseData');

        setState(() {
          // Handle the API response structure properly
          if (responseData.containsKey('data') &&
              responseData['data'] is List) {
            _dailyScheduleData = responseData;
            print(
                'Set _dailyScheduleData with data array: $_dailyScheduleData');
            _processScheduleData();
          } else
          if (responseData.containsKey('ok') && responseData['ok'] == true) {
            // API returned success but no data
            print('API returned success but no data, trying fallback...');
            _loadWorkScheduleAsFallback();
          } else {
            // Unexpected structure, set as is and try to process
            _dailyScheduleData = responseData;
            print(
                'Set _dailyScheduleData (unexpected structure): $_dailyScheduleData');
            _processScheduleData();
          }
        });
      } else {
        print('❌ API call failed or no data');
        print('Response success: ${response.success}');
        print('Response data: ${response.data}');
        // Try fallback API
        _loadWorkScheduleAsFallback();
      }
    } catch (e) {
      print('❌ Error loading daily schedule: $e');
    } finally {
      setState(() => _isLoadingSchedule = false);
    }
    print('=== END LOAD DAILY SCHEDULE DEBUG ===\n');
  }

  Future<void> _loadWorkScheduleAsFallback() async {
    try {
      print('📞 Calling getWorkSchedule as fallback...');
      final response = await WorkScheduleService.getWorkSchedule(
          widget.project!.id);

      print('Fallback API Response:');
      print('  Success: ${response.success}');
      print('  Status Code: ${response.statusCode}');
      print('  Message: ${response.message}');
      print('  Data: ${response.data}');

      if (response.success && response.data != null) {
        setState(() {
          _dailyScheduleData = response.data! as Map<String, dynamic>;
          _processScheduleData();
        });
      } else {
        print('Fallback API also failed - no schedule data available');
        setState(() {
          _dailyScheduleData = {};
        });
      }
    } catch (e) {
      print('❌ Error in fallback API: $e');
      setState(() {
        _dailyScheduleData = {};
      });
    }
  }

  Future<void> _loadWorkScheduleByDate() async {
    if (widget.project?.id == null) return;

    try {
      final dateStr = '${_selectedDay!.year}-${_selectedDay!
          .month
          .toString()
          .padLeft(2, '0')}-${_selectedDay!.day.toString().padLeft(2, '0')}';
      final response = await WorkScheduleService.getWorkScheduleByDate(
          widget.project!.id, dateStr);
      if (response.success && response.data != null) {
        _processWorkScheduleByDate(response.data!);
      }
    } catch (e) {
      print('Error loading work schedule by date: $e');
    }
  }

  void _processWorkScheduleByDate(Map<String, dynamic> data) {
    final schedules = data['data'] as List? ?? [];
    for (var schedule in schedules) {
      final dateStr = schedule['date'];
      if (dateStr != null) {
        try {
          final date = DateTime.parse(dateStr);
          final normalizedDate = _normalizeDate(date);

          final event = WorkEvent(
            id: schedule['_id'] ?? DateTime
                .now()
                .millisecondsSinceEpoch
                .toString(),
            description: schedule['unit'],
            unit: schedule['unit'] ?? 'N/A',
            materials: schedule['materials'] ?? 'N/A',
            startTime: schedule['startTime'] ?? '09:00',
            endTime: schedule['endTime'] ?? '17:00',
            manpower: schedule['manpower']?.toString() ?? '1',
            status: schedule['status'] ?? 'planned',
            date: dateStr,
          );

          if (_events[normalizedDate] == null) {
            _events[normalizedDate] = [];
          }
          _events[normalizedDate]!.add(event);
        } catch (e) {
          print('Error parsing date: $dateStr - $e');
        }
      }
    }
    setState(() {});
  }

  void _processScheduleData() {
    print('\n📋 === PROCESS SCHEDULE DATA DEBUG ===');
    print('Daily Schedule Data: $_dailyScheduleData');
    print('Daily Schedule Data type: ${_dailyScheduleData.runtimeType}');

    // Clear existing events
    _events.clear();

    // Check if _dailyScheduleData is empty
    if (_dailyScheduleData.isEmpty) {
      print('❌ _dailyScheduleData is completely empty, returning');
      return;
    }

    // The API returns either:
    // 1. { "ok": true, "data": [...] } - with data array
    // 2. {} - empty object when no data

    List<dynamic> scheduleList = [];

    if (_dailyScheduleData.containsKey('data') &&
        _dailyScheduleData['data'] is List) {
      scheduleList = _dailyScheduleData['data'] as List;
      print('📄 Found data array with ${scheduleList.length} items');
    } else if (_dailyScheduleData.containsKey('ok') &&
        _dailyScheduleData['ok'] == true) {
      print(
          'ℹ️ API returned ok:true but no data array - might be empty result');
      return;
    } else {
      print('❌ Unexpected data structure: $_dailyScheduleData');
      return;
    }

    if (scheduleList.isEmpty) {
      print('ℹ️ Schedule list is empty - no events to process');
      return;
    }

    print('Processing ${scheduleList.length} schedule items...');

    for (int i = 0; i < scheduleList.length; i++) {
      final schedule = scheduleList[i];
      print('\nProcessing Schedule $i: $schedule');

      final dailyTasks = schedule['dailyTasks'] as List? ?? [];
      final createdAt = schedule['createdAt'];

      print('Daily Tasks Count: ${dailyTasks.length}');
      print('CreatedAt: $createdAt');

      for (int j = 0; j < dailyTasks.length; j++) {
        final task = dailyTasks[j];
        print('\n  Processing Task $j: $task');

        // Use datePlanned if available, otherwise use createdAt as fallback
        final datePlanned = task['datePlanned'] ?? createdAt;
        print('  DatePlanned: $datePlanned');

        if (datePlanned != null) {
          try {
            final date = DateTime.parse(datePlanned);
            final normalizedDate = _normalizeDate(date);
            final workDescription = task['workDescription'] ??
                'Work description not Provided';

            print('  Parsed Date: $date');
            print('  Normalized Date: $normalizedDate');
            print('  Work Description: $workDescription');

            final event = WorkEvent(
              id: task['_id'] ?? DateTime
                  .now()
                  .millisecondsSinceEpoch
                  .toString(),
              description: workDescription.isNotEmpty
                  ? workDescription
                  : 'Work description not Provided',
              unit: task['room']?.isNotEmpty == true ? task['room'] : 'General',
              materials: (task['materialsNeeded'] as List?)?.join(', ') ??
                  'N/A',
              startTime: task['startTime']?.isNotEmpty == true
                  ? task['startTime']
                  : '09:00',
              endTime: task['endTime']?.isNotEmpty == true
                  ? task['endTime']
                  : '17:00',
              manpower: task['manpower']?.toString() ?? '1',
              status: task['status'] ?? 'planned',
              date: datePlanned,
              scheduleId: schedule['_id'], // Store the main schedule ID
            );

            print('  Created Event: ${event.description} on ${event.date}');

            if (_events[normalizedDate] == null) {
              _events[normalizedDate] = [];
            }
            _events[normalizedDate]!.add(event);

            print(
                '  Added to events. Total events for $normalizedDate: ${_events[normalizedDate]!
                    .length}');
          } catch (e) {
            print('  ❌ Error parsing date: $datePlanned - $e');
          }
        } else {
          print('  ⚠️ No datePlanned or createdAt for task');
        }
      }
    }

    print('\nTotal events in calendar: ${_events.length}');
    _events.forEach((date, events) {
      print('  $date: ${events.length} events');
    });

    _selectedEvents.value = _getEventsForDay(_selectedDay!);
    print('Selected events for $_selectedDay: ${_selectedEvents.value.length}');
    print('=== END PROCESS SCHEDULE DATA DEBUG ===\n');
  }

  @override
  void dispose() {
    _selectedEvents.dispose();
    _taskImagesNotifier.dispose();
    _isUploadingNotifier.dispose();
    super.dispose();
  }

  DateTime _normalizeDate(DateTime day) =>
      DateTime.utc(day.year, day.month, day.day);

  List<WorkEvent> _getEventsForDay(DateTime day) {
    return _events[_normalizeDate(day)] ?? [];
  }

  void _onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    final normalized = _normalizeDate(selectedDay);
    if (!isSameDay(_selectedDay, normalized)) {
      setState(() {
        _selectedDay = normalized;
        _focusedDay = focusedDay;
      });
      _selectedEvents.value = _getEventsForDay(_selectedDay!);
      final events = _selectedEvents.value;
      if (events.length == 1) {
        _showTaskDetails(events.first);
      } else if (events.isEmpty) {
        _showNoTaskDialog(selectedDay);
      }
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'planned':
        return kPrimaryColor;
      case 'in-progress':
        return Colors.orange;
      case 'done':
        return kSecondaryColor;
      default:
        return Colors.grey;
    }
  }

  void _showNoTaskDialog(DateTime date) {
    showDialog(
      context: context,
      builder: (ctx) =>
          AlertDialog(
            title: Icon(Icons.calendar_month, color: kPrimaryColor, size: 40),
            content: Text('No tasks for ${date.day}/${date.month}/${date.year}',
                textAlign: TextAlign.center),
            actions: [
              Center(child: TextButton(onPressed: () => Navigator.pop(ctx),
                  child: Text('OK', style: TextStyle(
                      color: kPrimaryColor, fontWeight: FontWeight.bold))))
            ],
          ),
    );
  }

  void _showTaskDetails(WorkEvent event) async {
    print('🔍 Loading existing images for task: ${event.id}');

    // Load existing images for this task
    try {
      final response = await WorkScheduleService.getDailySchedule(
          widget.project!.id);
      if (response.success && response.data != null) {
        final scheduleData = response.data!['data'] as List?;
        if (scheduleData != null) {
          for (var schedule in scheduleData) {
            final dailyTasks = schedule['dailyTasks'] as List? ?? [];
            for (var task in dailyTasks) {
              if (task['_id'] == event.id) {
                final uploadedImages = task['uploadedImages'] as List? ?? [];
                List<String> allImageUrls = [];

                // Extract images from uploadedImages structure
                for (var dateGroup in uploadedImages) {
                  final uploads = dateGroup['uploads'] as List? ?? [];
                  for (var upload in uploads) {
                    if (upload['url'] != null) {
                      allImageUrls.add(upload['url'].toString());
                    }
                  }
                }

                print('🖼️ Found existing images for task: $allImageUrls');
                _taskImagesNotifier.value =
                    allImageUrls.map((url) => {'url': url}).toList();
                break;
              }
            }
          }
        }
      }
    } catch (e) {
      print('❌ Error loading existing images: $e');
    }

    showDialog(
      context: context,
      builder: (ctx) =>
          TaskDetailsDialogWithNotifiers(
            event: event,
            onDelete: () => _deleteTask(event),
            onEdit: () => _editTask(event),
            onCreateReport: () => _createReport(event),
            taskImagesNotifier: _taskImagesNotifier,
            isUploadingNotifier: _isUploadingNotifier,
            projectId: widget.project?.id,
          ),
    );
  }

  void _deleteTask(WorkEvent event) async {
    if (event.scheduleId != null && event.id.isNotEmpty) {
      try {
        final response = await WorkScheduleService.deleteDailyTask(
            event.scheduleId!, event.id);
        if (response.success) {
          setState(() {
            final key = _normalizeDate(event.parsedDate);
            _events[key]?.removeWhere((e) => e.id == event.id);
            if (_events[key]?.isEmpty == true) _events.remove(key);
          });
          _selectedEvents.value = _getEventsForDay(_selectedDay!);
          ToastHelper.showSuccess('Task deleted successfully');
        } else {
          ToastHelper.showError(response.message);
        }
      } catch (e) {
        ToastHelper.showError('Error deleting task');
      }
    } else {
      setState(() {
        final key = _normalizeDate(event.parsedDate);
        _events[key]?.removeWhere((e) => e.id == event.id);
        if (_events[key]?.isEmpty == true) _events.remove(key);
      });
      _selectedEvents.value = _getEventsForDay(_selectedDay!);
    }
    Navigator.pop(context);
  }

  void _editTask(WorkEvent event) async {
    Navigator.pop(context);

    if (widget.project?.id == null) {
      ToastHelper.showError('Project ID is missing');
      return;
    }

    String updateId = event.scheduleId ?? event.id;


    try {
      print('\n📊 === EDIT TASK - CALLING getProjectWork API ===');
      print('Project ID: ${widget.project!.id}');

      final response = await WorkScheduleService.getProjectWork(
          widget.project!.id);

      print('API Response:');
      print('  Success: ${response.success}');
      print('  Data: ${response.data}');
      print('=== END getProjectWork API CALL ===\n');

      if (response.success) {
        _showAddEventDialog(editingEvent: event);
      } else {
        ToastHelper.showError('Failed to load project work data');
      }
    } catch (e) {
      print('Error calling getProjectWork API: $e');
      ToastHelper.showError('Error loading project data: $e');
    }
  }

  void _createReport(WorkEvent event) {
    final taskImages = _taskImagesNotifier.value.map((
        img) => img['url'] as String).toList();
    print('📸 CreateReport - Task Images Debug:');
    print('📸 _taskImagesNotifier.value: ${_taskImagesNotifier.value}');
    print('📸 Extracted task images: $taskImages');
    print('📸 Task images count: ${taskImages.length}');

    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) =>
            CreateWorkReportPage(
              projectId: widget.project?.id,
              organizationId: widget.organization.id,
              taskImages: taskImages,
            ),
      ),
    );
  }

  Future<void> _pickImages() async {
    final picker = ImagePicker();
    final List<XFile> images = await picker.pickMultiImage();

    if (images.isNotEmpty) {
      for (XFile xfile in images) {
        _taskImages.add({
          'url': xfile.path, // Use local file path
          'originalName': xfile.name,
        });
      }
      _taskImagesNotifier.value = List.from(_taskImages);
    }
  }

  void _showAddEventDialog({WorkEvent? editingEvent}) async {
    print('=== Navigating to AddEventsPage ===');
    print('Editing Event: $editingEvent');
    print('Editing Event ID: ${editingEvent?.id}');
    print('Editing Event ScheduleID: ${editingEvent?.scheduleId}');
    print('Passing project staffList: ${widget.project?.staffList}');
    print('Passing selected staff: ${widget.selectedStaff}');
    print('===================================');

    final result = await Navigator.push<dynamic>(
      context,
      MaterialPageRoute(
        builder: (ctx) =>
            AddEventsPage(
              selectedDate: _selectedDay,
              editingEvent: editingEvent,
              project: widget.project,
              selectedStaff: widget.selectedStaff,
            ),
      ),
    );

    print('\n🔄 === ADD EVENT DIALOG RESULT DEBUG ===');
    print('Result: $result');
    print('Result type: ${result.runtimeType}');

    // Check if result is true (success) or a WorkEvent
    if (result == true || result is WorkEvent) {
      print('Event added, reloading data from API...');
      // Reload data from API to get the latest events
      await _loadDailySchedule();
      setState(() {});
      print('Data reloaded and UI updated');
    } else {
      print('No result returned from AddEventsPage or operation cancelled');
    }
    print('=== END ADD EVENT DIALOG RESULT DEBUG ===\n');
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    return BlocProvider(
      create: (context) => ProjectStageBloc()..add(LoadProjectStage(widget.project?.id ?? '')),
      child: Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        backgroundColor: kPrimaryColor,
        elevation: 0,
        leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context)),
        title: Text('Work Schedule Calendar', style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: responsive.getFontSize(18),
            color: Colors.white)),
        actions: [
          TextButton(onPressed: () => _showAddEventDialog(),
              child: const Text('+ Add Events', style: TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold))),
          TextButton(
            onPressed: () {
              final projectId = widget.project;
              print('=== Navigating to Reports List ===');
              print('Project ID: $projectId');
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (ctx) => ReportsListPage(projectId: projectId!.id),
                ),
              );
            },
            child: const Text(
                'Report Lists', style: TextStyle(color: Colors.white)),
          ),
          BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
            builder: (context, state) {
              if (state is ProjectStageLoaded && !state.stageState.workScheduleCompleted) {
                return TextButton(
                  onPressed: () {
                    context.read<ProjectStageBloc>().add(
                      CompleteStage(widget.project?.id ?? '', 4), // Stage 4 = Work Schedule
                    );
                  },
                  child: const Text('Complete', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          SizedBox(width: responsive.getSpacing(8)),
        ],
      ),
      body: BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
        builder: (context, stageState) {
          if (stageState is ProjectStageLoading || _isLoadingSchedule) {
            return const Center(child: CircularProgressIndicator());
          }
          return Column(
        children: [
          // _buildStageTimingsCard(responsive),
          SizedBox(height: responsive.getSpacing(8)),
          Container(
            color: Colors.white,
            child: TableCalendar<WorkEvent>(
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2030, 12, 31),
              focusedDay: _focusedDay,
              calendarFormat: _calendarFormat,
              eventLoader: _getEventsForDay,
              startingDayOfWeek: StartingDayOfWeek.sunday,
              headerStyle: HeaderStyle(formatButtonVisible: false,
                  titleCentered: true,
                  titleTextStyle: TextStyle(fontWeight: FontWeight.bold,
                      fontSize: responsive.getFontSize(16),
                      color: Colors.black)),
              calendarStyle: CalendarStyle(
                outsideDaysVisible: true,
                markerDecoration: BoxDecoration(
                    color: kPrimaryColor, shape: BoxShape.circle),
                markersMaxCount: 3,
                markerSize: 6.0,
                selectedDecoration: BoxDecoration(
                    color: kPrimaryColor.withOpacity(0.5),
                    shape: BoxShape.circle),
                todayDecoration: BoxDecoration(
                    color: kPrimaryColor.withOpacity(0.1),
                    shape: BoxShape.circle),
              ),
              calendarBuilders: CalendarBuilders(
                defaultBuilder: (ctx, day, focused) {
                  final events = _getEventsForDay(day);
                  final isInMonth = day.month == focused.month;
                  return _buildCalendarCell(
                      day, events, isInMonth, responsive, false);
                },
                selectedBuilder: (ctx, day, focused) {
                  final events = _getEventsForDay(day);
                  return _buildCalendarCell(
                      day, events, true, responsive, true);
                },
                outsideBuilder: (ctx, day, _) =>
                    _buildCalendarCell(
                        day, [], false, responsive, false, isOutside: true),
              ),
              onDaySelected: _onDaySelected,
              onFormatChanged: (format) =>
                  setState(() => _calendarFormat = format),
              onPageChanged: (focused) => _focusedDay = focused,
              selectedDayPredicate: (day) =>
                  isSameDay(_selectedDay, _normalizeDate(day)),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ValueListenableBuilder<List<WorkEvent>>(
              valueListenable: _selectedEvents,
              builder: (ctx, value, _) {
                if (value.isEmpty) return const Center(
                    child: Text('Select a day or add an event.'));
                return ListView.builder(
                  itemCount: value.length,
                  itemBuilder: (ctx, index) =>
                      Container(
                        margin: EdgeInsets.symmetric(
                            horizontal: responsive.getSpacing(12),
                            vertical: responsive.getSpacing(4)),
                        decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(12),
                            color: Colors.white),
                        child: ListTile(
                          onTap: () => _showTaskDetails(value[index]),
                          title: Text(
                              value[index].description, style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: responsive.getFontSize(14))),
                          subtitle: Text('${value[index].unit} | ${value[index]
                              .startTime} - ${value[index]
                              .endTime} | Manpower: ${value[index].manpower}',
                              style: TextStyle(
                                  fontSize: responsive.getFontSize(12),
                                  color: Colors.grey.shade600)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _getStatusColor(value[index].status),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  value[index].status,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              SizedBox(width: responsive.getSpacing(8)),
                              IconButton(
                                icon: Icon(Icons.picture_as_pdf,
                                    size: responsive.getIconSize(20),
                                    color: Colors.blue),
                                tooltip: 'Generate PDF',
                                onPressed: () async {
                                  try {
                                    print(
                                        '\n📄 === GENERATE PDF FROM CALENDAR ===');
                                    print('Project ID: ${widget.project?.id}');
                                    print('Schedule ID: ${value[index]
                                        .scheduleId}');
                                    print('Event ID: ${value[index].id}');

                                    if (widget.project?.id == null) {
                                      ToastHelper.showError(
                                          'No project selected');
                                      return;
                                    }

                                    final result = await WorkScheduleService
                                        .generatePdf(
                                      projectId: widget.project!.id,
                                      scheduleId: value[index].scheduleId,
                                      data: {},
                                    );

                                    print('PDF API Response: success=${result
                                        .success}, message=${result.message}');

                                    if (result.success) {
                                      ToastHelper.showSuccess(
                                          'PDF generated successfully!');
                                    } else {
                                      ToastHelper.showError(
                                          'PDF generation failed: ${result
                                              .message}');
                                    }
                                  } catch (e) {
                                    print('PDF generation error: $e');
                                    ToastHelper.showError(
                                        'PDF generation failed: $e');
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                );
              },
            ),
          ),
        ],
          );
        },
      ),
      ),
    );
  }

  Widget _buildCalendarCell(DateTime day, List<WorkEvent> events,
      bool isInMonth, ResponsiveHelper responsive, bool isSelected,
      {bool isOutside = false}) {
    final color = isOutside ? Colors.grey.shade400 : (isInMonth
        ? Colors.black
        : Colors.grey);
    final bgColor = isSelected ? kPrimaryColor.withOpacity(0.1) : null;
    final border = isSelected ? Border.all(color: kPrimaryColor) : null;
    return Container(
      margin: const EdgeInsets.all(1),
      decoration: BoxDecoration(color: bgColor,
          borderRadius: BorderRadius.circular(4),
          border: border),
      child: Stack(
        children: [
          Center(
            child: Text(
              '${day.day}',
              style: TextStyle(
                  fontSize: responsive.getFontSize(12),
                  color: color,
                  fontWeight: FontWeight.w600
              ),
            ),
          ),
          if (events.isNotEmpty)
            Positioned(
              bottom: 2,
              right: 2,
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: kPrimaryColor,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }


}

class TaskDetailsDialogWithNotifiers extends StatelessWidget {
  final WorkEvent event;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final VoidCallback onCreateReport;
  final ValueNotifier<List<Map<String, dynamic>>> taskImagesNotifier;
  final ValueNotifier<bool> isUploadingNotifier;
  final String? projectId;

  const TaskDetailsDialogWithNotifiers({
    Key? key,
    required this.event,
    required this.onDelete,
    required this.onEdit,
    required this.onCreateReport,
    required this.taskImagesNotifier,
    required this.isUploadingNotifier,
    this.projectId,
  }) : super(key: key);

  // Show a big image when tapped
  void _showFullImage(BuildContext context, String imagePath) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            Center(
                child: Image.file(
                  File(imagePath),
                  fit: BoxFit.contain,
                )),
            Positioned(
              top: 40,
              right: 20,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Navigator.pop(ctx),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Future<void> _handlePickImages(BuildContext context) async {
  //   final picker = ImagePicker();
  //   final images = await picker.pickMultiImage();
  //   if (images.isEmpty) return;
  //
  //   isUploadingNotifier.value = true;
  //   // Use event.scheduleId, event.taskId, and event.date in your upload call
  //   final res = await WorkScheduleService.uploadDailyImage(
  //     scheduleId: event.scheduleId!,
  //     taskId: event.id,
  //     date: event.parsedDate.toIso8601String(),
  //     files: images.map((x) => File(x.path)).toList(),
  //   );
  //   isUploadingNotifier.value = false;
  //
  //   if (res.success) {
  //     // Refetch for this schedule/task; update notifier with just this task's images
  //     final refresh = await WorkScheduleService.getDailySchedule(event.scheduleId!);
  //     if (refresh.success && refresh.data != null) {
  //       final allTasks = refresh.data?['tasks'] as List? ?? [];
  //       final updatedTask = allTasks.cast<Map>().firstWhere(
  //               (e) => e['taskId']?.toString() == event.id,
  //           orElse: () => <String, dynamic>{});
  //       final images = List<Map<String, dynamic>>.from(updatedTask['images'] ?? []);
  //       taskImagesNotifier.value = images;
  //     }
  //     ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text('Images uploaded!')));
  //   } else {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text('Upload failed: ${res.message}')));
  //   }
  // }
  Future<void> _handlePickImages(BuildContext context) async {
    final picker = ImagePicker();
    final images = await picker.pickMultiImage();
    if (images.isEmpty) return;

    print('📤 Uploading images for scheduleId=${event.scheduleId}, taskId=${event.id}, date=${event.parsedDate.toIso8601String()}');
    print('Picked image paths: ${images.map((x) => x.path).toList()}');

    isUploadingNotifier.value = true;

    final res = await WorkScheduleService.uploadDailyImage(
      scheduleId: event.scheduleId!,
      taskId: event.id, // The task for which dialog is open
      date: event.parsedDate.toIso8601String(),
      files: images.map((x) => File(x.path)).toList(),
    );

    isUploadingNotifier.value = false;

    print('📥 uploadDailyImage response: success=${res.success}, message=${res.message}');

    if (res.success) {
      final refresh = await WorkScheduleService.getDailySchedule(event.scheduleId!);
      print('🔄 getDailySchedule response: success=${refresh.success}, data=${refresh.data}');

      if (refresh.success && refresh.data != null) {
        final allTasks = refresh.data?['tasks'] as List? ?? [];
        print('🔍 Total tasks from getDailySchedule: ${allTasks.length}');

        final updatedTask = allTasks.cast<Map>().firstWhere(
              (e) => e['taskId']?.toString() == event.id,
          orElse: () => <String, dynamic>{},
        );
        print('🔍 Filtering for taskId=${event.id} found: $updatedTask');

        final images = List<Map<String, dynamic>>.from(updatedTask['images'] ?? []);
        taskImagesNotifier.value = images;
        print('🖼️ Updated images for task: $images');
      }
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Images uploaded!'))
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed: ${res.message}'))
      );
    }
  }


  Widget _buildDetailRow(String label, dynamic value, ResponsiveHelper responsive) {
    return Padding(
      padding: EdgeInsets.only(bottom: responsive.getSpacing(8)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: responsive.getWidth(90), child: Text(label, style: TextStyle(fontSize: responsive.getFontSize(13), fontWeight: FontWeight.w600, color: const Color(0xFF6B7280)))),
          Expanded(child: Text(value?.toString() ?? '-', style: TextStyle(fontSize: responsive.getFontSize(13), color: const Color(0xFF1F2937)), maxLines: 2, overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    return SafeArea(
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.8),
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(responsive.getSpacing(20)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Tasks for ${event.parsedDate.day}/${event.parsedDate.month}/${event.parsedDate.year}', style: TextStyle(fontSize: responsive.getFontSize(16), fontWeight: FontWeight.w700, color: const Color(0xFF1F2937))),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: Colors.blue, borderRadius: BorderRadius.circular(12)),
                        child: Text(event.status, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                      ),
                    ],
                  ),
                  SizedBox(height: responsive.getSpacing(16)),
                  _buildDetailRow('Room/Unit', event.unit, responsive),
                  _buildDetailRow('Materials', event.materials, responsive),
                  _buildDetailRow('Time', '${event.startTime} - ${event.endTime}', responsive),
                  _buildDetailRow('Manpower', event.manpower, responsive),
                  SizedBox(height: responsive.getSpacing(20)),
                  DailyTaskImageWidget(
                    scheduleId: event.scheduleId ?? '',
                    taskId: event.id,
                    projectId: projectId ?? '',
                    date: event.parsedDate.toIso8601String(),
                    initialImages: taskImagesNotifier.value.map((img) => img['url'] as String).toList(),
                    onImagesUpdated: (images) {
                      print('📸 TaskDetailsDialog - onImagesUpdated called:');
                      print('📸 Received images: $images');
                      final imageData = images.map((url) => {'url': url}).toList();
                      print('📸 Converted to imageData: $imageData');
                      taskImagesNotifier.value = imageData;
                      print('📸 Updated taskImagesNotifier.value: ${taskImagesNotifier.value}');
                    },
                  ),
                  SizedBox(height: responsive.getSpacing(20)),
                  Row(
                    children: [
                      Expanded(child: ElevatedButton(onPressed: onDelete, style: ElevatedButton.styleFrom(backgroundColor: Colors.red, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))), child: const Text('Delete', style: TextStyle(color: Colors.white)))),
                      SizedBox(width: responsive.getSpacing(4)),
                      Expanded(child: ElevatedButton(onPressed: onEdit, style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))), child: const Text('Edit', style: TextStyle(color: Colors.white)))),
                      SizedBox(width: responsive.getSpacing(4)),
                      Expanded(child: ElevatedButton(onPressed: onCreateReport, style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))), child: const Text('Report', style: TextStyle(color: Colors.white)))),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

//
//
// class TaskDetailsDialog extends StatelessWidget {
//   final WorkEvent event;
//   final VoidCallback onDelete;
//   final VoidCallback onEdit;
//   final VoidCallback onCreateReport;
//   final VoidCallback onPickImages;
//   final List<Map<String, dynamic>> taskImages;
//   final bool isUploading;
//
//   const TaskDetailsDialog({
//     Key? key,
//     required this.event,
//     required this.onDelete,
//     required this.onEdit,
//     required this.onCreateReport,
//     required this.onPickImages,
//     required this.taskImages,
//     required this.isUploading,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);
//     return SafeArea(
//       child: Dialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//         child: Container(
//           constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.8),
//           child: SingleChildScrollView(
//             child: Padding(
//               padding: EdgeInsets.all(responsive.getSpacing(20)),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text('Tasks for ${event.parsedDate.day}/${event.parsedDate.month}/${event.parsedDate.year}', style: TextStyle(fontSize: responsive.getFontSize(16), fontWeight: FontWeight.w700, color: const Color(0xFF1F2937))),
//                 Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: kPrimaryColor, borderRadius: BorderRadius.circular(12)), child: Text(event.status, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white))),
//               ],
//             ),
//             SizedBox(height: responsive.getSpacing(16)),
//             _buildDetailRow('Room/Unit', event.unit, responsive),
//             _buildDetailRow('Materials', event.materials, responsive),
//             _buildDetailRow('Time', '${event.startTime} - ${event.endTime}', responsive),
//             _buildDetailRow('Manpower', event.manpower, responsive),
//             SizedBox(height: responsive.getSpacing(20)),
//             Text('Task Images', style: TextStyle(fontWeight: FontWeight.bold, fontSize: responsive.getFontSize(14))),
//             SizedBox(height: responsive.getSpacing(4)),
//             if (isUploading)
//               const CircularProgressIndicator()
//             else
//               ElevatedButton.icon(
//                 onPressed: onPickImages,
//                 icon: const Icon(Icons.upload, color: Colors.white),
//                 label: const Text('Upload Images', style: TextStyle(color: Colors.white)),
//                 style: ElevatedButton.styleFrom(backgroundColor: kSecondaryColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
//               ),
//             SizedBox(height: responsive.getSpacing(8)),
//             if (taskImages.isEmpty && !isUploading)
//               const Text('No images uploaded for this task', style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey))
//             else if (taskImages.isNotEmpty) ...[
//               Text('${taskImages.length} images uploaded', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
//               SizedBox(height: responsive.getSpacing(8)),
//               Container(
//                 height: 100,
//                 child: ListView.builder(
//                   scrollDirection: Axis.horizontal,
//                   itemCount: taskImages.length,
//                   itemBuilder: (context, index) => Container(
//                     margin: EdgeInsets.only(right: 8),
//                     width: 80,
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.circular(8),
//                       image: DecorationImage(
//                         image: NetworkImage(taskImages[index]['url']),
//                         fit: BoxFit.cover,
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//             SizedBox(height: responsive.getSpacing(20)),
//             Row(
//               children: [
//                 Expanded(child: ElevatedButton(onPressed: onDelete, style: ElevatedButton.styleFrom(backgroundColor: kDeleteColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))), child: const Text('Delete Task', style: TextStyle(color: Colors.white)))),
//                 SizedBox(width: responsive.getSpacing(8)),
//                 Expanded(child: ElevatedButton(onPressed: onEdit, style: ElevatedButton.styleFrom(backgroundColor: kPrimaryColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))), child: const Text('Edit Task', style: TextStyle(color: Colors.white)))),
//                 SizedBox(width: responsive.getSpacing(8)),
//                 Expanded(child: ElevatedButton(onPressed: onCreateReport, style: ElevatedButton.styleFrom(backgroundColor: kSecondaryColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))), child: const Text('Create Report', style: TextStyle(color: Colors.white)))),
//               ],
//             ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildDetailRow(String label, String value, ResponsiveHelper responsive) {
//     return Padding(
//       padding: EdgeInsets.only(bottom: responsive.getSpacing(8)),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(width: responsive.getWidth(90), child: Text('$label:', style: TextStyle(fontSize: responsive.getFontSize(13), fontWeight: FontWeight.w600, color: const Color(0xFF6B7280)))),
//           Expanded(child: Text(value, style: TextStyle(fontSize: responsive.getFontSize(13), color: const Color(0xFF1F2937)))),
//         ],
//       ),
//     );
//   }
// }
