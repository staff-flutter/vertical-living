// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:table_calendar/table_calendar.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'dart:io';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/models/project.dart';
// import 'package:vertical_living/models/work_event.dart';
// import 'package:vertical_living/services/work/work_schedule_apis.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:vertical_living/widgets/daily_task_image_widget.dart';
// import '../../bloc/project_stage/project_stage_bloc.dart';
// import '../../bloc/project_stage/project_stage_event.dart';
// import '../../bloc/project_stage/project_stage_state.dart';
// import 'package:http/http.dart' as http;
// import '../events/add_events_page.dart';
// import '../reports/createReport.dart';
// import '../reports/reports_list_page.dart';
// import 'dart:io';
// import 'package:vertical_living/views/pdf_view_page.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:flutter/foundation.dart';
// import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

// final Color kPrimaryColor = const Color(0xFF4527A0);
// final Color kSecondaryColor = const Color(0xFF4CAF50);
// final Color kDeleteColor = Colors.red;
// final Color kBackgroundColor = const Color(0xFFF5F5F5);

// class WorkScheduleCalendarPage extends StatefulWidget {
//   final Project? project;
//   final String? selectedStaff;
//   final Organization organization;
//   const WorkScheduleCalendarPage({
//     Key? key,
//     this.project,
//     this.selectedStaff,
//     required this.organization,
//   }) : super(key: key);

//   @override
//   State<WorkScheduleCalendarPage> createState() =>
//       _WorkScheduleCalendarPageState();
// }

// class _WorkScheduleCalendarPageState extends State<WorkScheduleCalendarPage> {
//   late final ValueNotifier<List<WorkEvent>> _selectedEvents;
//   CalendarFormat _calendarFormat = CalendarFormat.month;
//   DateTime _focusedDay = DateTime.now();
//   DateTime? _selectedDay;
//   List<Map<String, dynamic>> _taskImages = [];
//   bool _isUploading = false;
//   late ValueNotifier<List<Map<String, dynamic>>> _taskImagesNotifier;
//   late ValueNotifier<bool> _isUploadingNotifier;
//   bool _isLoadingSchedule = false;
//   Map<String, dynamic> _dailyScheduleData = {};
//   Map<String, dynamic>? _stageTimer;
//   String? _stageFormId;

//   final Map<DateTime, List<WorkEvent>> _events = <DateTime, List<WorkEvent>>{};

//   @override
//   void initState() {
//     super.initState();

//     final today = DateTime.now();

//     _focusedDay = today; // 🔥 add this
//     _selectedDay = today;
//     _selectedEvents = ValueNotifier(_getEventsForDay(_selectedDay!));
//     _taskImagesNotifier = ValueNotifier(_taskImages);
//     _isUploadingNotifier = ValueNotifier(_isUploading);
//     _loadWorkTaskMain();
//     _loadDailySchedule();
//     _loadWorkScheduleByDate();
//     // _loadStageTimer();
//   }

//   Future<void> _loadWorkTaskMain() async {
//     if (widget.project?.id == null) return;

//     try {
//       final response = await WorkScheduleService.getWorkTaskMain(
//         widget.project!.id,
//       );
//       if (response.success && response.data != null) {
//         // Process the stage information as needed
//       }
//     } catch (e) {}
//   }

//   Future<void> _loadDailySchedule() async {
//     if (widget.project?.id == null) {
//       return;
//     }

//     if (mounted) setState(() => _isLoadingSchedule = true);
//     try {
//       final response = await WorkScheduleService.getDailySchedule(
//         widget.project!.id,
//       );

//       if (response.success && response.data != null) {
//         final responseData = response.data! as Map<String, dynamic>;

//         if (mounted) {
//           setState(() {
//             // Handle the API response structure properly
//             if (responseData.containsKey('data') &&
//                 responseData['data'] is List) {
//               _dailyScheduleData = responseData;

//               _processScheduleData();
//             } else if (responseData.containsKey('ok') &&
//                 responseData['ok'] == true) {
//               // API returned success but no data

//               _loadWorkScheduleAsFallback();
//             } else {
//               // Unexpected structure, set as is and try to process
//               _dailyScheduleData = responseData;

//               _processScheduleData();
//             }
//           });
//         }
//       } else {
//         // Try fallback API
//         _loadWorkScheduleAsFallback();
//       }
//     } catch (e) {
//     } finally {
//       if (mounted) setState(() => _isLoadingSchedule = false);
//     }
//   }

//   Future<void> _loadWorkScheduleAsFallback() async {
//     try {
//       final response = await WorkScheduleService.getWorkSchedule(
//         widget.project!.id,
//       );

//       if (response.success && response.data != null) {
//         if (mounted) {
//           setState(() {
//             _dailyScheduleData = response.data! as Map<String, dynamic>;
//             _processScheduleData();
//           });
//         }
//       } else {
//         if (mounted) {
//           setState(() {
//             _dailyScheduleData = {};
//           });
//         }
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() {
//           _dailyScheduleData = {};
//         });
//       }
//     }
//   }

//   Future<void> _loadWorkScheduleByDate() async {
//     if (widget.project?.id == null) return;

//     try {
//       final dateStr =
//           '${_selectedDay!.year}-${_selectedDay!.month.toString().padLeft(2, '0')}-${_selectedDay!.day.toString().padLeft(2, '0')}';
//       final response = await WorkScheduleService.getWorkScheduleByDate(
//         widget.project!.id,
//         dateStr,
//       );
//       if (response.success && response.data != null) {
//         _processWorkScheduleByDate(response.data!);
//       }
//     } catch (e) {}
//   }

//   void _processWorkScheduleByDate(Map<String, dynamic> data) {
//     final schedules = data['data'] as List? ?? [];
//     for (var schedule in schedules) {
//       final dateStr = schedule['date'];
//       if (dateStr != null) {
//         try {
//           final date = DateTime.parse(dateStr);
//           final normalizedDate = _normalizeDate(date);

//           final event = WorkEvent(
//             id:
//                 schedule['_id'] ??
//                 DateTime.now().millisecondsSinceEpoch.toString(),
//             description: schedule['unit'],
//             unit: schedule['unit'] ?? 'N/A',
//             materials: schedule['materials'] ?? 'N/A',
//             startTime: schedule['startTime'] ?? '09:00',
//             endTime: schedule['endTime'] ?? '17:00',
//             manpower: schedule['manpower']?.toString() ?? '1',
//             status: schedule['status'] ?? 'planned',
//             date: dateStr,
//           );

//           if (_events[normalizedDate] == null) {
//             _events[normalizedDate] = [];
//           }
//           _events[normalizedDate]!.add(event);
//         } catch (e) {}
//       }
//     }
//     if (mounted) setState(() {});
//   }

//   void _processScheduleData() {
//     // Clear existing events
//     _events.clear();

//     // Check if _dailyScheduleData is empty
//     if (_dailyScheduleData.isEmpty) {
//       return;
//     }

//     // The API returns either:
//     // 1. { "ok": true, "data": [...] } - with data array
//     // 2. {} - empty object when no data

//     List<dynamic> scheduleList = [];

//     if (_dailyScheduleData.containsKey('data') &&
//         _dailyScheduleData['data'] is List) {
//       scheduleList = _dailyScheduleData['data'] as List;
//     } else if (_dailyScheduleData.containsKey('ok') &&
//         _dailyScheduleData['ok'] == true) {
//       return;
//     } else {
//       return;
//     }

//     if (scheduleList.isEmpty) {
//       return;
//     }

//     for (int i = 0; i < scheduleList.length; i++) {
//       final schedule = scheduleList[i];

//       final dailyTasks = schedule['dailyTasks'] as List? ?? [];
//       final createdAt = schedule['createdAt'];

//       for (int j = 0; j < dailyTasks.length; j++) {
//         final task = dailyTasks[j];

//         // Use datePlanned if available, otherwise use createdAt as fallback
//         final datePlanned = task['datePlanned'] ?? createdAt;

//         if (datePlanned != null) {
//           try {
//             final date = DateTime.parse(datePlanned);
//             final normalizedDate = _normalizeDate(date);
//             final workDescription =
//                 task['workDescription'] ?? 'Work description not Provided';

//             // Extract uploaded images
//             final uploadedImages = task['uploadedImages'] as List? ?? [];
//             List<String> allImageUrls = [];
//             for (var dateGroup in uploadedImages) {
//               final uploads = dateGroup['uploads'] as List? ?? [];
//               for (var upload in uploads) {
//                 if (upload['url'] != null) {
//                   allImageUrls.add(upload['url'].toString());
//                 }
//               }
//             }

//             final event = WorkEvent(
//               id:
//                   task['_id'] ??
//                   DateTime.now().millisecondsSinceEpoch.toString(),
//               description: workDescription.isNotEmpty
//                   ? workDescription
//                   : 'Work description not Provided',
//               unit: task['room']?.isNotEmpty == true ? task['room'] : 'General',
//               materials:
//                   (task['materialsNeeded'] as List?)?.join(', ') ?? 'N/A',
//               startTime: task['startTime']?.isNotEmpty == true
//                   ? task['startTime']
//                   : '09:00',
//               endTime: task['endTime']?.isNotEmpty == true
//                   ? task['endTime']
//                   : '17:00',
//               manpower: task['manpower']?.toString() ?? '1',
//               status: task['status'] ?? 'planned',
//               date: datePlanned,
//               scheduleId: schedule['_id'], // Store the main schedule ID
//               uploadedImages: allImageUrls,
//             );

//             if (_events[normalizedDate] == null) {
//               _events[normalizedDate] = [];
//             }
//             _events[normalizedDate]!.add(event);
//           } catch (e) {}
//         } else {}
//       }
//     }

//     _events.forEach((date, events) {});

//     _selectedEvents.value = _getEventsForDay(_selectedDay!);
//   }

//   @override
//   void dispose() {
//     _selectedEvents.dispose();
//     _taskImagesNotifier.dispose();
//     _isUploadingNotifier.dispose();
//     super.dispose();
//   }

//   DateTime _normalizeDate(DateTime day) =>
//       DateTime.utc(day.year, day.month, day.day);

//   List<WorkEvent> _getEventsForDay(DateTime day) {
//     return _events[_normalizeDate(day)] ?? [];
//   }

//   void _onDaySelected(DateTime selectedDay, DateTime focusedDay) {
//     final normalized = _normalizeDate(selectedDay);
//     if (!isSameDay(_selectedDay, normalized)) {
//       if (mounted) {
//         setState(() {
//           _selectedDay = normalized;
//           _focusedDay = focusedDay;
//         });
//       }
//       _selectedEvents.value = _getEventsForDay(_selectedDay!);
//       final events = _selectedEvents.value;
//       if (events.length == 1) {
//         _showTaskDetails(events.first);
//       } else if (events.isEmpty) {
//         _showNoTaskDialog(selectedDay);
//       }
//     }
//   }

//   Color _getStatusColor(String status) {
//     switch (status.toLowerCase()) {
//       case 'planned':
//         return kPrimaryColor;
//       case 'in-progress':
//         return Colors.orange;
//       case 'done':
//         return kSecondaryColor;
//       default:
//         return Colors.grey;
//     }
//   }

//   void _showNoTaskDialog(DateTime date) {
//     showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: Icon(Icons.calendar_month, color: kPrimaryColor, size: 40),
//         content: Text(
//           'No tasks for ${date.day}/${date.month}/${date.year}',
//           textAlign: TextAlign.center,
//         ),
//         actions: [
//           Center(
//             child: TextButton(
//               onPressed: () => Navigator.pop(ctx),
//               child: Text(
//                 'OK',
//                 style: TextStyle(
//                   color: kPrimaryColor,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showTaskDetails(WorkEvent event) async {
//     // Load existing images for this task
//     try {
//       final response = await WorkScheduleService.getDailySchedule(
//         widget.project!.id,
//       );
//       if (response.success && response.data != null) {
//         final scheduleData = response.data!['data'] as List?;
//         if (scheduleData != null) {
//           for (var schedule in scheduleData) {
//             final dailyTasks = schedule['dailyTasks'] as List? ?? [];
//             for (var task in dailyTasks) {
//               if (task['_id'] == event.id) {
//                 final uploadedImages = task['uploadedImages'] as List? ?? [];
//                 List<String> allImageUrls = [];

//                 // Extract images from uploadedImages structure
//                 for (var dateGroup in uploadedImages) {
//                   final uploads = dateGroup['uploads'] as List? ?? [];
//                   for (var upload in uploads) {
//                     if (upload['url'] != null) {
//                       allImageUrls.add(upload['url'].toString());
//                     }
//                   }
//                 }

//                 _taskImagesNotifier.value = allImageUrls
//                     .map((url) => {'url': url})
//                     .toList();
//                 break;
//               }
//             }
//           }
//         }
//       }
//     } catch (e) {}

//     showDialog(
//       context: context,
//       builder: (ctx) => TaskDetailsDialogWithNotifiers(
//         event: event,
//         onDelete: () => _deleteTask(event),
//         onEdit: () => _editTask(event),
//         onCreateReport: () => _createReport(event),
//         taskImagesNotifier: _taskImagesNotifier,
//         isUploadingNotifier: _isUploadingNotifier,
//         projectId: widget.project?.id,
//       ),
//     );
//   }

//   void _deleteTask(WorkEvent event) async {
//     if (event.scheduleId != null && event.id.isNotEmpty) {
//       try {
//         final response = await WorkScheduleService.deleteDailyTask(
//           event.scheduleId!,
//           event.id,
//         );
//         if (response.success) {
//           if (mounted) {
//             setState(() {
//               final key = _normalizeDate(event.parsedDate);
//               _events[key]?.removeWhere((e) => e.id == event.id);
//               if (_events[key]?.isEmpty == true) _events.remove(key);
//             });
//           }
//           _selectedEvents.value = _getEventsForDay(_selectedDay!);
//           ToastHelper.showSuccess('Task deleted successfully');
//         } else {
//           ToastHelper.showError(response.message);
//         }
//       } catch (e) {
//         ToastHelper.showError('Error deleting task');
//       }
//     } else {
//       if (mounted) {
//         setState(() {
//           final key = _normalizeDate(event.parsedDate);
//           _events[key]?.removeWhere((e) => e.id == event.id);
//           if (_events[key]?.isEmpty == true) _events.remove(key);
//         });
//       }
//       _selectedEvents.value = _getEventsForDay(_selectedDay!);
//     }
//     Navigator.pop(context);
//   }

//   void _editTask(WorkEvent event) async {
//     Navigator.pop(context);

//     if (widget.project?.id == null) {
//       ToastHelper.showError('Project ID is missing');
//       return;
//     }

//     String updateId = event.scheduleId ?? event.id;

//     try {
//       final response = await WorkScheduleService.getProjectWork(
//         widget.project!.id,
//       );

//       if (response.success) {
//         _showAddEventDialog(editingEvent: event);
//       } else {
//         ToastHelper.showError('Failed to load project work data');
//       }
//     } catch (e) {
//       ToastHelper.showError('Error loading project data: $e');
//     }
//   }

//   void _createReport(WorkEvent event) {
//     // Use images from event if available, otherwise from notifier
//     final taskImages =
//         event.uploadedImages ??
//         _taskImagesNotifier.value
//             .map((img) => img['url'] as String)
//             .where((url) => url.isNotEmpty)
//             .toList();

//     Navigator.pop(context);
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (ctx) => CreateWorkReportPage(
//           projectId: widget.project?.id,
//           organizationId: widget.organization.id,
//           taskImages: taskImages,
//         ),
//       ),
//     );
//   }

//   Future<void> _pickImages() async {
//     final picker = ImagePicker();
//     final List<XFile> images = await picker.pickMultiImage();

//     if (images.isNotEmpty) {
//       for (XFile xfile in images) {
//         _taskImages.add({
//           'url': xfile.path, // Use local file path
//           'originalName': xfile.name,
//         });
//       }
//       _taskImagesNotifier.value = List.from(_taskImages);
//     }
//   }

//   void _showAddEventDialog({WorkEvent? editingEvent}) async {
//     final result = await Navigator.push<dynamic>(
//       context,
//       MaterialPageRoute(
//         builder: (ctx) => AddEventsPage(
//           selectedDate: _selectedDay,
//           editingEvent: editingEvent,
//           project: widget.project,
//           selectedStaff: widget.selectedStaff,
//         ),
//       ),
//     );

//     // Check if result is true (success) or a WorkEvent
//     if (result == true || result is WorkEvent) {
//       // Reload data from API to get the latest events
//       await _loadDailySchedule();
//       if (mounted) setState(() {});
//     } else {}
//   }

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);
//     return BlocProvider(
//       create: (context) =>
//           ProjectStageBloc()..add(LoadProjectStage(widget.project?.id ?? '')),
//       child: Scaffold(
//         backgroundColor: kBackgroundColor,
//         floatingActionButton: FloatingActionButton(
//           backgroundColor: kPrimaryColor,
//           onPressed: () => _showAddEventDialog(),
//           child: const Icon(Icons.add, color: Colors.white),
//         ),
//         appBar: AppBar(
//           backgroundColor: kPrimaryColor,
//           elevation: 0,
//           leading: IconButton(
//             icon: const Icon(Icons.arrow_back, color: Colors.white),
//             onPressed: () => Navigator.pop(context),
//           ),
//           title: Text(
//             'Work Schedule',
//             style: TextStyle(
//               fontWeight: FontWeight.bold,
//               fontSize: responsive.getFontSize(18),
//               color: Colors.white,
//             ),
//           ),
//         ),
//         body: BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
//           builder: (context, stageState) {
//             if (stageState is ProjectStageLoading || _isLoadingSchedule) {
//               return const Center(child: CircularProgressIndicator());
//             }
//             return Column(
//               children: [
//                 // _buildStageTimingsCard(responsive),
//                 SizedBox(height: responsive.getSpacing(8)),
//                 Container(
//                   color: Colors.white,
//                   child: TableCalendar<WorkEvent>(
//                     firstDay: DateTime.utc(2020, 1, 1),
//                     lastDay: DateTime.utc(2030, 12, 31),
//                     focusedDay: _focusedDay,
//                     calendarFormat: _calendarFormat,
//                     eventLoader: _getEventsForDay,
//                     startingDayOfWeek: StartingDayOfWeek.sunday,
//                     rowHeight: 48,

//                     // ✅ CLEAN HEADER
//                     headerStyle: HeaderStyle(
//                       formatButtonVisible: false,
//                       titleCentered: true,
//                       titleTextStyle: TextStyle(
//                         fontWeight: FontWeight.bold,
//                         fontSize: responsive.getFontSize(16),
//                         color: Colors.black,
//                       ),
//                       leftChevronIcon: Icon(
//                         Icons.chevron_left,
//                         color: Colors.deepPurple,
//                       ),
//                       rightChevronIcon: Icon(
//                         Icons.chevron_right,
//                         color: Colors.deepPurple,
//                       ),
//                     ),

//                     // 🔥 IMPORTANT: REMOVE DOT SYSTEM
//                     calendarStyle: CalendarStyle(
//                       outsideDaysVisible: true,

//                       // ❌ REMOVE these (dot duplication issue)
//                       // markerDecoration
//                       // markersMaxCount
//                       // markerSize

//                       // ✅ NEW CLEAN STYLE
//                       selectedDecoration: BoxDecoration(
//                         color: Colors.deepPurple.withOpacity(0.15),
//                         borderRadius: BorderRadius.circular(12),
//                       ),

//                       todayDecoration: BoxDecoration(
//                         color: Colors.deepPurple.withOpacity(0.08),
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                     ),

//                     // 🔥 CUSTOM UI (MAIN DESIGN)
//                     calendarBuilders: CalendarBuilders(
//                       markerBuilder: (context, day, events) {
//                         return const SizedBox(); // removes default dots
//                       },
//                       defaultBuilder: (ctx, day, focused) {
//                         final events = _getEventsForDay(day);
//                         final isInMonth = day.month == focused.month;
//                         return _buildCalendarCell(
//                           day,
//                           events,
//                           isInMonth,
//                           responsive,
//                           false,
//                         );
//                       },
//                       selectedBuilder: (ctx, day, focused) {
//                         final events = _getEventsForDay(day);
//                         return _buildCalendarCell(
//                           day,
//                           events,
//                           true,
//                           responsive,
//                           true,
//                         );
//                       },
//                       outsideBuilder: (ctx, day, _) => _buildCalendarCell(
//                         day,
//                         [],
//                         false,
//                         responsive,
//                         false,
//                         isOutside: true,
//                       ),
//                     ),

//                     onDaySelected: _onDaySelected,
//                     onFormatChanged: (format) {
//                       if (mounted) setState(() => _calendarFormat = format);
//                     },
//                     onPageChanged: (focused) => _focusedDay = focused,

//                     selectedDayPredicate: (day) =>
//                         isSameDay(_selectedDay, _normalizeDate(day)),
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 Expanded(
//                   child: ValueListenableBuilder<List<WorkEvent>>(
//                     valueListenable: _selectedEvents,
//                     builder: (ctx, value, _) {
//                       if (value.isEmpty)
//                         return const Center(
//                           child: Text('Select a day or add an event.'),
//                         );
//                       return ListView.builder(
//                         itemCount: value.length,
//                         itemBuilder: (ctx, index) => Container(
//                           margin: EdgeInsets.symmetric(
//                             horizontal: responsive.getSpacing(12),
//                             vertical: responsive.getSpacing(4),
//                           ),
//                           decoration: BoxDecoration(
//                             border: Border.all(color: Colors.grey.shade300),
//                             borderRadius: BorderRadius.circular(12),
//                             color: Colors.white,
//                           ),
//                           child: ListTile(
//                             onTap: () => _showTaskDetails(value[index]),
//                             title: Text(
//                               value[index].description,
//                               style: TextStyle(
//                                 fontWeight: FontWeight.w600,
//                                 fontSize: responsive.getFontSize(14),
//                               ),
//                             ),
//                             subtitle: Text(
//                               '${value[index].unit} | ${value[index].startTime} - ${value[index].endTime} | Manpower: ${value[index].manpower}',
//                               style: TextStyle(
//                                 fontSize: responsive.getFontSize(12),
//                                 color: Colors.grey.shade600,
//                               ),
//                             ),
//                             trailing: Row(
//                               mainAxisSize: MainAxisSize.min,
//                               children: [
//                                 Container(
//                                   padding: const EdgeInsets.symmetric(
//                                     horizontal: 8,
//                                     vertical: 4,
//                                   ),
//                                   decoration: BoxDecoration(
//                                     color: _getStatusColor(value[index].status),
//                                     borderRadius: BorderRadius.circular(12),
//                                   ),
//                                   child: Text(
//                                     value[index].status,
//                                     style: const TextStyle(
//                                       color: Colors.white,
//                                       fontSize: 10,
//                                       fontWeight: FontWeight.w600,
//                                     ),
//                                   ),
//                                 ),
//                                 SizedBox(width: responsive.getSpacing(8)),
//                                 IconButton(
//                                   icon: Icon(
//                                     Icons.picture_as_pdf,
//                                     size: responsive.getIconSize(20),
//                                     color: Colors.blue,
//                                   ),
//                                   tooltip: 'Generate PDF',
//                                   onPressed: () async {
//                                     try {
//                                       if (widget.project?.id == null) {
//                                         ToastHelper.showError(
//                                           'No project selected',
//                                         );
//                                         return;
//                                       }

//                                       final result =
//                                           await WorkScheduleService.generatePdf(
//                                             projectId: widget.project!.id,
//                                             scheduleId: value[index].scheduleId,
//                                             data: {},
//                                           );

//                                       if (result.success &&
//                                           result.data != null) {
//                                         final pdfUrl =
//                                             result.data?['downloadUrl'];

//                                         if (pdfUrl == null) {
//                                           ToastHelper.showError(
//                                             'PDF URL not found',
//                                           );
//                                           return;
//                                         }

//                                         Navigator.push(
//                                           context,
//                                           MaterialPageRoute(
//                                             builder: (context) =>
//                                                 PdfViewPage(url: pdfUrl),
//                                           ),
//                                         );
//                                       } else {
//                                         ToastHelper.showError(
//                                           'PDF generation failed',
//                                         );
//                                       }
//                                     } catch (e) {
//                                       ToastHelper.showError('Error: $e');
//                                     }
//                                   },
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       );
//                     },
//                   ),
//                 ),
//               ],
//             );
//           },
//         ),
//       ),
//     );
//   }

//   Widget _buildCalendarCell(
//     DateTime day,
//     List<WorkEvent> events,
//     bool isInMonth,
//     ResponsiveHelper responsive,
//     bool isSelected, {
//     bool isOutside = false,
//   }) {
//     final isToday = isSameDay(day, DateTime.now());

//     return Center(
//       child: Container(
//         width: 36,
//         height: 36, // 🔥 fixed size (THIS FIXES YOUR UI)
//         decoration: BoxDecoration(
//           color: isSelected
//               ? kPrimaryColor
//               : isToday
//               ? kPrimaryColor.withOpacity(0.1)
//               : Colors.transparent,
//           borderRadius: BorderRadius.circular(10),
//         ),
//         child: Stack(
//           alignment: Alignment.center,
//           children: [
//             Text(
//               '${day.day}',
//               style: TextStyle(
//                 fontWeight: FontWeight.w600,
//                 color: isSelected
//                     ? Colors.white
//                     : isOutside
//                     ? Colors.grey
//                     : Colors.black,
//               ),
//             ),

//             // 🔥 CLEAN SINGLE DOT (perfect positioning)
//             if (events.isNotEmpty)
//               Positioned(
//                 bottom: 4,
//                 child: Container(
//                   width: 5,
//                   height: 5,
//                   decoration: BoxDecoration(
//                     color: isSelected ? Colors.white : kPrimaryColor,
//                     shape: BoxShape.circle,
//                   ),
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class TaskDetailsDialogWithNotifiers extends StatelessWidget {
//   final WorkEvent event;
//   final VoidCallback onDelete;
//   final VoidCallback onEdit;
//   final VoidCallback onCreateReport;
//   final ValueNotifier<List<Map<String, dynamic>>> taskImagesNotifier;
//   final ValueNotifier<bool> isUploadingNotifier;
//   final String? projectId;

//   const TaskDetailsDialogWithNotifiers({
//     Key? key,
//     required this.event,
//     required this.onDelete,
//     required this.onEdit,
//     required this.onCreateReport,
//     required this.taskImagesNotifier,
//     required this.isUploadingNotifier,
//     this.projectId,
//   }) : super(key: key);

//   // Show a big image when tapped
//   void _showFullImage(BuildContext context, String imagePath) {
//     showDialog(
//       context: context,
//       builder: (ctx) => Dialog(
//         backgroundColor: Colors.black,
//         child: Stack(
//           children: [
//             Center(child: Image.file(File(imagePath), fit: BoxFit.contain)),
//             Positioned(
//               top: 40,
//               right: 20,
//               child: IconButton(
//                 icon: const Icon(Icons.close, color: Colors.white, size: 30),
//                 onPressed: () => Navigator.pop(ctx),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // Future<void> _handlePickImages(BuildContext context) async {
//   //   final picker = ImagePicker();
//   //   final images = await picker.pickMultiImage();
//   //   if (images.isEmpty) return;
//   //
//   //   isUploadingNotifier.value = true;
//   //   // Use event.scheduleId, event.taskId, and event.date in your upload call
//   //   final res = await WorkScheduleService.uploadDailyImage(
//   //     scheduleId: event.scheduleId!,
//   //     taskId: event.id,
//   //     date: event.parsedDate.toIso8601String(),
//   //     files: images.map((x) => File(x.path)).toList(),
//   //   );
//   //   isUploadingNotifier.value = false;
//   //
//   //   if (res.success) {
//   //     // Refetch for this schedule/task; update notifier with just this task's images
//   //     final refresh = await WorkScheduleService.getDailySchedule(event.scheduleId!);
//   //     if (refresh.success && refresh.data != null) {
//   //       final allTasks = refresh.data?['tasks'] as List? ?? [];
//   //       final updatedTask = allTasks.cast<Map>().firstWhere(
//   //               (e) => e['taskId']?.toString() == event.id,
//   //           orElse: () => <String, dynamic>{});
//   //       final images = List<Map<String, dynamic>>.from(updatedTask['images'] ?? []);
//   //       taskImagesNotifier.value = images;
//   //     }
//   //     ScaffoldMessenger.of(context).showSnackBar(
//   //         SnackBar(content: Text('Images uploaded!')));
//   //   } else {
//   //     ScaffoldMessenger.of(context).showSnackBar(
//   //         SnackBar(content: Text('Upload failed: ${res.message}')));
//   //   }
//   // }
//   Future<void> _handlePickImages(BuildContext context) async {
//     final picker = ImagePicker();
//     final images = await picker.pickMultiImage();
//     if (images.isEmpty) return;

//     isUploadingNotifier.value = true;

//     final res = await WorkScheduleService.uploadDailyImage(
//       scheduleId: event.scheduleId!,
//       taskId: event.id, // The task for which dialog is open
//       date: event.parsedDate.toIso8601String(),
//       files: images.map((x) => File(x.path)).toList(),
//     );

//     isUploadingNotifier.value = false;

//     if (res.success) {
//       final refresh = await WorkScheduleService.getDailySchedule(
//         event.scheduleId!,
//       );

//       if (refresh.success && refresh.data != null) {
//         final allTasks = refresh.data?['tasks'] as List? ?? [];

//         final updatedTask = allTasks.cast<Map>().firstWhere(
//           (e) => e['taskId']?.toString() == event.id,
//           orElse: () => <String, dynamic>{},
//         );

//         final images = List<Map<String, dynamic>>.from(
//           updatedTask['images'] ?? [],
//         );
//         taskImagesNotifier.value = images;
//       }
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text('Images uploaded!')));
//     } else {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('Upload failed: ${res.message}')));
//     }
//   }

//   Widget _buildDetailRow(
//     String label,
//     dynamic value,
//     ResponsiveHelper responsive,
//   ) {
//     return Padding(
//       padding: EdgeInsets.only(bottom: responsive.getSpacing(8)),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             width: responsive.getWidth(90),
//             child: Text(
//               label,
//               style: TextStyle(
//                 fontSize: responsive.getFontSize(13),
//                 fontWeight: FontWeight.w600,
//                 color: const Color(0xFF6B7280),
//               ),
//             ),
//           ),
//           Expanded(
//             child: Text(
//               value?.toString() ?? '-',
//               style: TextStyle(
//                 fontSize: responsive.getFontSize(13),
//                 color: const Color(0xFF1F2937),
//               ),
//               maxLines: 2,
//               overflow: TextOverflow.ellipsis,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);
//     return SafeArea(
//       child: Dialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//         child: Container(
//           constraints: BoxConstraints(
//             maxHeight: MediaQuery.of(context).size.height * 0.8,
//           ),
//           child: SingleChildScrollView(
//             child: Padding(
//               padding: EdgeInsets.all(responsive.getSpacing(20)),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         'Tasks for ${event.parsedDate.day}/${event.parsedDate.month}/${event.parsedDate.year}',
//                         style: TextStyle(
//                           fontSize: responsive.getFontSize(16),
//                           fontWeight: FontWeight.w700,
//                           color: const Color(0xFF1F2937),
//                         ),
//                       ),
//                       Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 8,
//                           vertical: 4,
//                         ),
//                         decoration: BoxDecoration(
//                           color: Colors.blue,
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         child: Text(
//                           event.status,
//                           style: const TextStyle(
//                             fontSize: 12,
//                             fontWeight: FontWeight.w600,
//                             color: Colors.white,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: responsive.getSpacing(16)),
//                   _buildDetailRow('Room/Unit', event.unit, responsive),
//                   _buildDetailRow('Materials', event.materials, responsive),
//                   _buildDetailRow(
//                     'Time',
//                     '${event.startTime} - ${event.endTime}',
//                     responsive,
//                   ),
//                   _buildDetailRow('Manpower', event.manpower, responsive),
//                   SizedBox(height: responsive.getSpacing(20)),
//                   DailyTaskImageWidget(
//                     scheduleId: event.scheduleId ?? '',
//                     taskId: event.id,
//                     projectId: projectId ?? '',
//                     date: event.parsedDate.toIso8601String(),
//                     initialImages: taskImagesNotifier.value
//                         .map((img) => img['url'] as String)
//                         .toList(),
//                     onImagesUpdated: (images) {
//                       final imageData = images
//                           .map((url) => {'url': url})
//                           .toList();
//                       taskImagesNotifier.value = imageData;
//                     },
//                   ),
//                   SizedBox(height: responsive.getSpacing(20)),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: ElevatedButton(
//                           onPressed: onDelete,
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: Colors.red,
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                           ),
//                           child: const Text(
//                             'Delete',
//                             style: TextStyle(color: Colors.white),
//                           ),
//                         ),
//                       ),
//                       SizedBox(width: responsive.getSpacing(4)),
//                       Expanded(
//                         child: ElevatedButton(
//                           onPressed: onEdit,
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: Colors.blue,
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                           ),
//                           child: const Text(
//                             'Edit',
//                             style: TextStyle(color: Colors.white),
//                           ),
//                         ),
//                       ),
//                       SizedBox(width: responsive.getSpacing(4)),
//                       Expanded(
//                         child: ElevatedButton(
//                           onPressed: onCreateReport,
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: Colors.teal,
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                           ),
//                           child: const Text(
//                             'Report',
//                             style: TextStyle(color: Colors.white),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:table_calendar/table_calendar.dart';
// import 'dart:io';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/project.dart';
// import 'package:vertical_living/models/work_event.dart';
// import 'package:vertical_living/services/work/work_schedule_apis.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:vertical_living/widgets/daily_task_image_widget.dart';
// import '../../bloc/project_stage/project_stage_bloc.dart';
// import '../../bloc/project_stage/project_stage_event.dart';
// import '../../bloc/project_stage/project_stage_state.dart';
// import '../events/add_events_page.dart';
// import '../reports/createReport.dart';
// import 'package:vertical_living/views/pdf_view_page.dart';
// import 'package:flutter/foundation.dart';
// import 'package:google_fonts/google_fonts.dart';

// // ══════════════════════════════════════════════════════════════════════════════
// //  Design System  —  matches vertical_living gradient theme (Image 2)
// //  Blue #6B8EF5  →  Violet #9B6DFF
// // ══════════════════════════════════════════════════════════════════════════════
// class _DS {
//   // Gradient (MATCHED)
//   static const Color gradStart = Color(0xFF5B89FF);
//   static const Color gradEnd = Color(0xFFA4B9FF);

//   static const LinearGradient primaryGradient = LinearGradient(
//     colors: [gradStart, gradEnd],
//     begin: Alignment.topCenter,
//     end: Alignment.bottomCenter,
//   );

//   // Soft background (MATCHED)
//   static const LinearGradient softGradient = LinearGradient(
//     colors: [Color(0xFFF1F5FF), Color(0xFFF8FAFF)],
//     begin: Alignment.topLeft,
//     end: Alignment.bottomRight,
//   );

//   // Status
//   static const Color statusPlanned = Color(0xFF5B89FF);
//   static const Color statusInProgress = Color(0xFFF59E0B);
//   static const Color statusDone = Color(0xFF10B981);
//   static const Color statusDelayed = Color(0xFFEF4444);

//   // Backgrounds
//   static const Color bg = Color(0xFFF1F5FF);
//   static const Color surface = Colors.white;

//   // Text (MATCHED)
//   static const Color textPrimary = Color(0xFF343D49);
//   static const Color textSecondary = Color(0xFF64748B);
//   static const Color textMuted = Color(0xFF94A3B8);

//   // Shadows
//   static BoxShadow get gradShadow => BoxShadow(
//     color: gradStart.withOpacity(0.25),
//     blurRadius: 18,
//     offset: const Offset(0, 6),
//   );

//   static BoxShadow get cardShadow => BoxShadow(
//     color: Colors.black.withOpacity(0.05),
//     blurRadius: 12,
//     offset: const Offset(0, 3),
//   );

//   static const BorderRadius card = BorderRadius.all(Radius.circular(16));
//   static const BorderRadius btn = BorderRadius.all(Radius.circular(12));
// }

// // ─── Tiny helpers ─────────────────────────────────────────────────────────────
// Color _sc(String s) {
//   switch (s.toLowerCase()) {
//     case 'planned':
//       return _DS.statusPlanned;
//     case 'in-progress':
//       return _DS.statusInProgress;
//     case 'done':
//       return _DS.statusDone;
//     case 'delayed':
//       return _DS.statusDelayed;
//     default:
//       return _DS.textSecondary;
//   }
// }

// TextStyle _h(double sz, {Color? c}) => GoogleFonts.poppins(
//   fontSize: sz,
//   fontWeight: FontWeight.w600,
//   color: c ?? _DS.textPrimary,
// );

// TextStyle _b(double sz, {Color? c, FontWeight? w}) => GoogleFonts.poppins(
//   fontSize: sz,
//   fontWeight: w ?? FontWeight.w400,
//   color: c ?? _DS.textSecondary,
// );

// String _mn(int m) => const [
//   '',
//   'January',
//   'February',
//   'March',
//   'April',
//   'May',
//   'June',
//   'July',
//   'August',
//   'September',
//   'October',
//   'November',
//   'December',
// ][m];

// String _ms(int m) => const [
//   '',
//   'Jan',
//   'Feb',
//   'Mar',
//   'Apr',
//   'May',
//   'Jun',
//   'Jul',
//   'Aug',
//   'Sep',
//   'Oct',
//   'Nov',
//   'Dec',
// ][m];

// String _dn(int d) => const [
//   '',
//   'Monday',
//   'Tuesday',
//   'Wednesday',
//   'Thursday',
//   'Friday',
//   'Saturday',
//   'Sunday',
// ][d];

// String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

// // ══════════════════════════════════════════════════════════════════════════════
// //  Page
// // ══════════════════════════════════════════════════════════════════════════════
// class WorkScheduleCalendarPage extends StatefulWidget {
//   final Project? project;
//   final String? selectedStaff;
//   final Organization organization;

//   const WorkScheduleCalendarPage({
//     Key? key,
//     this.project,
//     this.selectedStaff,
//     required this.organization,
//   }) : super(key: key);

//   @override
//   State<WorkScheduleCalendarPage> createState() =>
//       _WorkScheduleCalendarPageState();
// }

// class _WorkScheduleCalendarPageState extends State<WorkScheduleCalendarPage> {
//   late final ValueNotifier<List<WorkEvent>> _selectedEvents;
//   CalendarFormat _calendarFormat = CalendarFormat.month;
//   DateTime _focusedDay = DateTime.now();
//   DateTime? _selectedDay;

//   List<Map<String, dynamic>> _taskImages = [];
//   late ValueNotifier<List<Map<String, dynamic>>> _taskImagesNotifier;
//   late ValueNotifier<bool> _isUploadingNotifier;

//   bool _isLoadingSchedule = false;
//   Map<String, dynamic> _dailyScheduleData = {};
//   final Map<DateTime, List<WorkEvent>> _events = {};

//   // ── Lifecycle ───────────────────────────────────────────────────────────────
//   @override
//   void initState() {
//     super.initState();
//     final today = DateTime.now();
//     _focusedDay = today;
//     _selectedDay = today;
//     _selectedEvents = ValueNotifier(_getEventsForDay(today));
//     _taskImagesNotifier = ValueNotifier(_taskImages);
//     _isUploadingNotifier = ValueNotifier(false);
//     _loadWorkTaskMain();
//     _loadDailySchedule();
//     _loadWorkScheduleByDate();
//   }

//   @override
//   void dispose() {
//     _selectedEvents.dispose();
//     _taskImagesNotifier.dispose();
//     _isUploadingNotifier.dispose();
//     super.dispose();
//   }

//   // ── Data loading (logic unchanged from original) ────────────────────────────
//   Future<void> _loadWorkTaskMain() async {
//     if (widget.project?.id == null) return;
//     try {
//       await WorkScheduleService.getWorkTaskMain(widget.project!.id);
//     } catch (_) {}
//   }

//   Future<void> _loadDailySchedule() async {
//     if (widget.project?.id == null) return;
//     if (mounted) setState(() => _isLoadingSchedule = true);
//     try {
//       final r = await WorkScheduleService.getDailySchedule(widget.project!.id);
//       if (r.success && r.data != null) {
//         final rd = r.data! as Map<String, dynamic>;
//         if (mounted)
//           setState(() {
//             if (rd['data'] is List) {
//               _dailyScheduleData = rd;
//               _processScheduleData();
//             } else if (rd['ok'] == true) {
//               _loadWorkScheduleAsFallback();
//             } else {
//               _dailyScheduleData = rd;
//               _processScheduleData();
//             }
//           });
//       } else {
//         _loadWorkScheduleAsFallback();
//       }
//     } catch (_) {
//     } finally {
//       if (mounted) setState(() => _isLoadingSchedule = false);
//     }
//   }

//   Future<void> _loadWorkScheduleAsFallback() async {
//     try {
//       final r = await WorkScheduleService.getWorkSchedule(widget.project!.id);
//       if (mounted)
//         setState(() {
//           _dailyScheduleData = (r.success && r.data != null) ? r.data! : {};
//           if (_dailyScheduleData.isNotEmpty) _processScheduleData();
//         });
//     } catch (_) {
//       if (mounted) setState(() => _dailyScheduleData = {});
//     }
//   }

//   Future<void> _loadWorkScheduleByDate() async {
//     if (widget.project?.id == null) return;
//     try {
//       final ds =
//           '${_selectedDay!.year}-${_selectedDay!.month.toString().padLeft(2, '0')}-${_selectedDay!.day.toString().padLeft(2, '0')}';
//       final r = await WorkScheduleService.getWorkScheduleByDate(
//         widget.project!.id,
//         ds,
//       );
//       if (r.success && r.data != null) _processWorkScheduleByDate(r.data!);
//     } catch (_) {}
//   }

//   void _processWorkScheduleByDate(Map<String, dynamic> data) {
//     for (var s in (data['data'] as List? ?? [])) {
//       final ds = s['date'];
//       if (ds == null) continue;
//       try {
//         final d = _norm(DateTime.parse(ds));
//         (_events[d] ??= []).add(
//           WorkEvent(
//             id: s['_id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
//             description: s['unit'],
//             unit: s['unit'] ?? 'N/A',
//             materials: s['materials'] ?? 'N/A',
//             startTime: s['startTime'] ?? '09:00',
//             endTime: s['endTime'] ?? '17:00',
//             manpower: s['manpower']?.toString() ?? '1',
//             status: s['status'] ?? 'planned',
//             date: ds,
//           ),
//         );
//       } catch (_) {}
//     }
//     if (mounted) setState(() {});
//   }

//   void _processScheduleData() {
//     _events.clear();
//     if (_dailyScheduleData.isEmpty) return;
//     final list = _dailyScheduleData['data'] is List
//         ? _dailyScheduleData['data'] as List
//         : [];
//     for (final schedule in list) {
//       final tasks = schedule['dailyTasks'] as List? ?? [];
//       final createdAt = schedule['createdAt'];
//       for (final task in tasks) {
//         final dp = task['datePlanned'] ?? createdAt;
//         if (dp == null) continue;
//         try {
//           final nd = _norm(DateTime.parse(dp));
//           final desc =
//               task['workDescription'] ?? 'Work description not Provided';
//           final imgs = <String>[];
//           for (var dg in (task['uploadedImages'] as List? ?? []))
//             for (var up in (dg['uploads'] as List? ?? []))
//               if (up['url'] != null) imgs.add(up['url'].toString());

//           (_events[nd] ??= []).add(
//             WorkEvent(
//               id:
//                   task['_id'] ??
//                   DateTime.now().millisecondsSinceEpoch.toString(),
//               description: desc.isNotEmpty
//                   ? desc
//                   : 'Work description not Provided',
//               unit: task['room']?.isNotEmpty == true ? task['room'] : 'General',
//               materials:
//                   (task['materialsNeeded'] as List?)?.join(', ') ?? 'N/A',
//               startTime: task['startTime']?.isNotEmpty == true
//                   ? task['startTime']
//                   : '09:00',
//               endTime: task['endTime']?.isNotEmpty == true
//                   ? task['endTime']
//                   : '17:00',
//               manpower: task['manpower']?.toString() ?? '1',
//               status: task['status'] ?? 'planned',
//               date: dp,
//               scheduleId: schedule['_id'],
//               uploadedImages: imgs,
//             ),
//           );
//         } catch (_) {}
//       }
//     }
//     _selectedEvents.value = _getEventsForDay(_selectedDay!);
//   }

//   // ── Utils ───────────────────────────────────────────────────────────────────
//   DateTime _norm(DateTime d) => DateTime.utc(d.year, d.month, d.day);
//   List<WorkEvent> _getEventsForDay(DateTime d) => _events[_norm(d)] ?? [];

//   void _onDaySelected(DateTime sel, DateTime foc) {
//     final n = _norm(sel);
//     if (!isSameDay(_selectedDay, n)) {
//       if (mounted)
//         setState(() {
//           _selectedDay = n;
//           _focusedDay = foc;
//         });
//       _selectedEvents.value = _getEventsForDay(n);
//       final evs = _selectedEvents.value;
//       if (evs.length == 1)
//         _showTaskDetails(evs.first);
//       else if (evs.isEmpty)
//         _showNoTaskDialog(sel);
//     }
//   }

//   // ── Dialogs ─────────────────────────────────────────────────────────────────
//   void _showNoTaskDialog(DateTime date) {
//     showDialog(
//       context: context,
//       builder: (ctx) => Dialog(
//         shape: RoundedRectangleBorder(borderRadius: _DS.card),
//         backgroundColor: _DS.surface,
//         child: Padding(
//           padding: const EdgeInsets.all(28),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Container(
//                 width: 64,
//                 height: 64,
//                 decoration: BoxDecoration(
//                   gradient: _DS.softGradient,
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: const Icon(
//                   Icons.calendar_today_rounded,
//                   color: _DS.gradEnd,
//                   size: 28,
//                 ),
//               ),
//               const SizedBox(height: 16),
//               Text('No Tasks', style: _h(17)),
//               const SizedBox(height: 4),
//               Text(
//                 '${date.day} ${_ms(date.month)} ${date.year}',
//                 style: _b(13),
//               ),
//               const SizedBox(height: 24),
//               SizedBox(
//                 width: double.infinity,
//                 child: DecoratedBox(
//                   decoration: BoxDecoration(
//                     gradient: _DS.primaryGradient,
//                     borderRadius: _DS.btn,
//                     boxShadow: [_DS.gradShadow],
//                   ),
//                   child: ElevatedButton(
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.transparent,
//                       shadowColor: Colors.transparent,
//                       shape: RoundedRectangleBorder(borderRadius: _DS.btn),
//                       padding: const EdgeInsets.symmetric(vertical: 14),
//                     ),
//                     onPressed: () => Navigator.pop(ctx),
//                     child: Text(
//                       'OK',
//                       style: _b(14, c: Colors.white, w: FontWeight.w700),
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   void _showTaskDetails(WorkEvent event) async {
//     try {
//       final r = await WorkScheduleService.getDailySchedule(widget.project!.id);
//       if (r.success && r.data != null) {
//         for (var schedule in (r.data!['data'] as List? ?? []))
//           for (var task in (schedule['dailyTasks'] as List? ?? []))
//             if (task['_id'] == event.id) {
//               final urls = <String>[];
//               for (var dg in (task['uploadedImages'] as List? ?? []))
//                 for (var up in (dg['uploads'] as List? ?? []))
//                   if (up['url'] != null) urls.add(up['url'].toString());
//               _taskImagesNotifier.value = urls.map((u) => {'url': u}).toList();
//               break;
//             }
//       }
//     } catch (_) {}

//     showDialog(
//       context: context,
//       builder: (ctx) => TaskDetailsDialogWithNotifiers(
//         event: event,
//         onDelete: () => _deleteTask(event),
//         onEdit: () => _editTask(event),
//         onCreateReport: () => _createReport(event),
//         taskImagesNotifier: _taskImagesNotifier,
//         isUploadingNotifier: _isUploadingNotifier,
//         projectId: widget.project?.id,
//       ),
//     );
//   }

//   void _deleteTask(WorkEvent event) async {
//     if (event.scheduleId != null && event.id.isNotEmpty) {
//       try {
//         final r = await WorkScheduleService.deleteDailyTask(
//           event.scheduleId!,
//           event.id,
//         );
//         if (r.success) {
//           if (mounted)
//             setState(() {
//               final k = _norm(event.parsedDate);
//               _events[k]?.removeWhere((e) => e.id == event.id);
//               if (_events[k]?.isEmpty == true) _events.remove(k);
//             });
//           _selectedEvents.value = _getEventsForDay(_selectedDay!);
//           ToastHelper.showSuccess('Task deleted successfully');
//         } else {
//           ToastHelper.showError(r.message);
//         }
//       } catch (_) {
//         ToastHelper.showError('Error deleting task');
//       }
//     } else {
//       if (mounted)
//         setState(() {
//           final k = _norm(event.parsedDate);
//           _events[k]?.removeWhere((e) => e.id == event.id);
//           if (_events[k]?.isEmpty == true) _events.remove(k);
//         });
//       _selectedEvents.value = _getEventsForDay(_selectedDay!);
//     }
//     Navigator.pop(context);
//   }

//   void _editTask(WorkEvent event) async {
//     Navigator.pop(context);
//     if (widget.project?.id == null) {
//       ToastHelper.showError('Project ID is missing');
//       return;
//     }
//     try {
//       final r = await WorkScheduleService.getProjectWork(widget.project!.id);
//       if (r.success)
//         _showAddEventDialog(editingEvent: event);
//       else
//         ToastHelper.showError('Failed to load project work data');
//     } catch (e) {
//       ToastHelper.showError('Error: $e');
//     }
//   }

//   void _createReport(WorkEvent event) {
//     final imgs =
//         event.uploadedImages ??
//         _taskImagesNotifier.value
//             .map((m) => m['url'] as String)
//             .where((u) => u.isNotEmpty)
//             .toList();
//     Navigator.pop(context);
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => CreateWorkReportPage(
//           projectId: widget.project?.id,
//           organizationId: widget.organization.id,
//           taskImages: imgs,
//         ),
//       ),
//     );
//   }

//   void _showAddEventDialog({WorkEvent? editingEvent}) async {
//     final result = await Navigator.push<dynamic>(
//       context,
//       MaterialPageRoute(
//         builder: (_) => AddEventsPage(
//           selectedDate: _selectedDay,
//           editingEvent: editingEvent,
//           project: widget.project,
//           selectedStaff: widget.selectedStaff,
//         ),
//       ),
//     );
//     if (result == true || result is WorkEvent) {
//       await _loadDailySchedule();
//       if (mounted) setState(() {});
//     }
//   }

//   // ── Build ────────────────────────────────────────────────────────────────────
//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (_) =>
//           ProjectStageBloc()..add(LoadProjectStage(widget.project?.id ?? '')),
//       child: Scaffold(
//         backgroundColor: _DS.bg,

//         // ── Gradient AppBar ──────────────────────────────────────────────
//         appBar: PreferredSize(
//           preferredSize: const Size.fromHeight(64),
//           child: Container(
//             decoration: const BoxDecoration(gradient: _DS.primaryGradient),
//             child: SafeArea(
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 8),
//                 child: Row(
//                   children: [
//                     // Back button
//                     GestureDetector(
//                       onTap: () => Navigator.pop(context),
//                       child: Container(
//                         width: 38,
//                         height: 38,
//                         decoration: BoxDecoration(
//                           color: Colors.white.withOpacity(0.18),
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                         child: const Icon(
//                           Icons.arrow_back_ios_new_rounded,
//                           color: Colors.white,
//                           size: 16,
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     // Title
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Text('Work Schedule', style: _h(16, c: Colors.white)),
//                           Text(
//                             'Schedule for current month',
//                             style: _b(11, c: Colors.white70),
//                           ),
//                         ],
//                       ),
//                     ),
//                     // Boards / Calendar pills
//                     const SizedBox(width: 4),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),

//         // ── Gradient FAB ─────────────────────────────────────────────────
//         floatingActionButton: Container(
//           decoration: BoxDecoration(
//             gradient: _DS.primaryGradient,
//             borderRadius: BorderRadius.circular(16),
//             boxShadow: [_DS.gradShadow],
//           ),
//           child: FloatingActionButton.extended(
//             backgroundColor: Colors.transparent,
//             elevation: 0,
//             onPressed: () => _showAddEventDialog(),
//             icon: const Icon(Icons.add_rounded, color: Colors.white, size: 20),
//             label: Text(
//               'Add New',
//               style: _b(13, c: Colors.white, w: FontWeight.w600),
//             ),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(16),
//             ),
//           ),
//         ),

//         body: BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
//           builder: (context, state) {
//             if (state is ProjectStageLoading || _isLoadingSchedule) {
//               return const Center(
//                 child: CircularProgressIndicator(color: _DS.gradEnd),
//               );
//             }
//             return Column(
//               children: [
//                 // ── Gradient band that bleeds from AppBar + floating card
//                 Stack(
//                   clipBehavior: Clip.none,
//                   children: [
//                     Container(
//                       height: 20,
//                       decoration: const BoxDecoration(
//                         gradient: _DS.primaryGradient,
//                       ),
//                     ),
//                     Positioned(
//                       top: 6,
//                       left: 12,
//                       right: 12,
//                       child: Container(
//                         decoration: BoxDecoration(
//                           color: _DS.surface,
//                           borderRadius: _DS.card,
//                           boxShadow: [_DS.cardShadow],
//                         ),
//                         child: _buildCalendar(),
//                       ),
//                     ),
//                     const SizedBox(height: 380), // approx card height
//                   ],
//                 ),

//                 const SizedBox(height: 14),

//                 // ── Legend + task count ────────────────────────────────
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 16),
//                   child: Row(
//                     children: [
//                       _Dot(color: _DS.statusPlanned, label: 'Planned'),
//                       const SizedBox(width: 14),
//                       _Dot(color: _DS.statusInProgress, label: 'In Progress'),
//                       const SizedBox(width: 14),
//                       _Dot(color: _DS.statusDone, label: 'Done'),
//                       const Spacer(),
//                       ValueListenableBuilder<List<WorkEvent>>(
//                         valueListenable: _selectedEvents,
//                         builder: (_, evs, __) => evs.isEmpty
//                             ? const SizedBox()
//                             : Container(
//                                 padding: const EdgeInsets.symmetric(
//                                   horizontal: 10,
//                                   vertical: 3,
//                                 ),
//                                 decoration: BoxDecoration(
//                                   gradient: _DS.primaryGradient,
//                                   borderRadius: BorderRadius.circular(20),
//                                 ),
//                                 child: Text(
//                                   '${evs.length} task${evs.length > 1 ? 's' : ''}',
//                                   style: _b(
//                                     10,
//                                     c: Colors.white,
//                                     w: FontWeight.w700,
//                                   ),
//                                 ),
//                               ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 6),

//                 // ── Selected day label ─────────────────────────────────
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 16),
//                   child: Align(
//                     alignment: Alignment.centerLeft,
//                     child: Text(
//                       _selectedDay != null
//                           ? '${_dn(_selectedDay!.weekday)}, '
//                                 '${_selectedDay!.day} '
//                                 '${_ms(_selectedDay!.month)}'
//                           : 'Tasks',
//                       style: _h(14),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 8),

//                 // ── Task list ──────────────────────────────────────────
//                 Expanded(
//                   child: ValueListenableBuilder<List<WorkEvent>>(
//                     valueListenable: _selectedEvents,
//                     builder: (_, evs, __) {
//                       if (evs.isEmpty) {
//                         return Center(
//                           child: Column(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               Container(
//                                 width: 72,
//                                 height: 72,
//                                 decoration: BoxDecoration(
//                                   gradient: _DS.softGradient,
//                                   borderRadius: BorderRadius.circular(22),
//                                 ),
//                                 child: const Icon(
//                                   Icons.event_available_rounded,
//                                   color: _DS.gradEnd,
//                                   size: 34,
//                                 ),
//                               ),
//                               const SizedBox(height: 12),
//                               Text('No tasks for this day', style: _h(14)),
//                               const SizedBox(height: 4),
//                               Text(
//                                 'Tap + Add New to create one',
//                                 style: _b(12),
//                               ),
//                             ],
//                           ),
//                         );
//                       }
//                       return ListView.separated(
//                         padding: const EdgeInsets.fromLTRB(12, 0, 12, 90),
//                         itemCount: evs.length,
//                         separatorBuilder: (_, __) => const SizedBox(height: 8),
//                         itemBuilder: (_, i) => _TaskCard(
//                           event: evs[i],
//                           onTap: () => _showTaskDetails(evs[i]),
//                           onPdf: () => _generatePdf(evs[i]),
//                         ),
//                       );
//                     },
//                   ),
//                 ),
//               ],
//             );
//           },
//         ),
//       ),
//     );
//   }

//   // ── Calendar widget ──────────────────────────────────────────────────────────
//   Widget _buildCalendar() => TableCalendar<WorkEvent>(
//     firstDay: DateTime.utc(2020, 1, 1),
//     lastDay: DateTime.utc(2030, 12, 31),
//     focusedDay: _focusedDay,
//     calendarFormat: _calendarFormat,
//     eventLoader: _getEventsForDay,
//     startingDayOfWeek: StartingDayOfWeek.sunday,
//     rowHeight: 44,
//     daysOfWeekHeight: 30,

//     headerStyle: HeaderStyle(
//       formatButtonVisible: false,
//       titleCentered: false,
//       headerPadding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
//       titleTextFormatter: (date, _) => '${_mn(date.month)} ${date.year}',
//       titleTextStyle: GoogleFonts.plusJakartaSans(
//         fontSize: 15,
//         fontWeight: FontWeight.w700,
//         color: _DS.textPrimary,
//       ),
//       leftChevronIcon: Container(
//         padding: const EdgeInsets.all(6),
//         decoration: BoxDecoration(
//           gradient: _DS.softGradient,
//           borderRadius: BorderRadius.circular(8),
//         ),
//         child: const Icon(
//           Icons.chevron_left_rounded,
//           color: _DS.gradEnd,
//           size: 18,
//         ),
//       ),
//       rightChevronIcon: Container(
//         padding: const EdgeInsets.all(6),
//         decoration: BoxDecoration(
//           gradient: _DS.softGradient,
//           borderRadius: BorderRadius.circular(8),
//         ),
//         child: const Icon(
//           Icons.chevron_right_rounded,
//           color: _DS.gradEnd,
//           size: 18,
//         ),
//       ),
//     ),

//     daysOfWeekStyle: DaysOfWeekStyle(
//       weekdayStyle: GoogleFonts.plusJakartaSans(
//         fontSize: 11,
//         fontWeight: FontWeight.w600,
//         color: _DS.textSecondary,
//       ),
//       weekendStyle: GoogleFonts.plusJakartaSans(
//         fontSize: 11,
//         fontWeight: FontWeight.w600,
//         color: _DS.textMuted,
//       ),
//     ),

//     calendarStyle: const CalendarStyle(
//       outsideDaysVisible: true,
//       selectedDecoration: BoxDecoration(),
//       todayDecoration: BoxDecoration(),
//     ),

//     calendarBuilders: CalendarBuilders(
//       markerBuilder: (_, __, ___) => const SizedBox(),
//       defaultBuilder: (_, day, focused) => _CalCell(
//         day: day,
//         events: _getEventsForDay(day),
//         isSelected: false,
//         isOutside: false,
//       ),
//       selectedBuilder: (_, day, __) => _CalCell(
//         day: day,
//         events: _getEventsForDay(day),
//         isSelected: true,
//         isOutside: false,
//       ),
//       todayBuilder: (_, day, __) => _CalCell(
//         day: day,
//         events: _getEventsForDay(day),
//         isSelected: isSameDay(_selectedDay, day),
//         isOutside: false,
//         isToday: true,
//       ),
//       outsideBuilder: (_, day, __) =>
//           _CalCell(day: day, events: [], isSelected: false, isOutside: true),
//     ),

//     onDaySelected: _onDaySelected,
//     onFormatChanged: (f) =>
//         mounted ? setState(() => _calendarFormat = f) : null,
//     onPageChanged: (f) => _focusedDay = f,
//     selectedDayPredicate: (d) => isSameDay(_selectedDay, _norm(d)),
//   );

//   Future<void> _generatePdf(WorkEvent event) async {
//     try {
//       if (widget.project?.id == null) {
//         ToastHelper.showError('No project selected');
//         return;
//       }
//       final result = await WorkScheduleService.generatePdf(
//         projectId: widget.project!.id,
//         scheduleId: event.scheduleId,
//         data: {},
//       );
//       if (result.success && result.data != null) {
//         final pdfUrl = result.data?['downloadUrl'];
//         if (pdfUrl == null) {
//           ToastHelper.showError('PDF URL not found');
//           return;
//         }
//         Navigator.push(
//           context,
//           MaterialPageRoute(builder: (_) => PdfViewPage(url: pdfUrl)),
//         );
//       } else {
//         ToastHelper.showError('PDF generation failed');
//       }
//     } catch (e) {
//       ToastHelper.showError('Error: $e');
//     }
//   }
// }

// // ══════════════════════════════════════════════════════════════════════════════
// //  Calendar Cell
// // ══════════════════════════════════════════════════════════════════════════════
// class _CalCell extends StatelessWidget {
//   final DateTime day;
//   final List<WorkEvent> events;
//   final bool isSelected, isOutside, isToday;

//   const _CalCell({
//     required this.day,
//     required this.events,
//     required this.isSelected,
//     required this.isOutside,
//     this.isToday = false,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final hasEvs = events.isNotEmpty;
//     final dotColor = hasEvs ? _sc(events.first.status) : null;

//     return Center(
//       child: Container(
//         width: 34,
//         height: 34,
//         decoration: isSelected
//             ? BoxDecoration(
//                 gradient: _DS.primaryGradient,
//                 borderRadius: BorderRadius.circular(10),
//                 boxShadow: [
//                   BoxShadow(
//                     color: _DS.gradEnd.withOpacity(0.38),
//                     blurRadius: 8,
//                     offset: const Offset(0, 3),
//                   ),
//                 ],
//               )
//             : isToday
//             ? BoxDecoration(
//                 gradient: _DS.softGradient,
//                 borderRadius: BorderRadius.circular(10),
//               )
//             : null,
//         child: Stack(
//           alignment: Alignment.center,
//           children: [
//             Text(
//               '${day.day}',
//               style: GoogleFonts.plusJakartaSans(
//                 fontSize: 13,
//                 fontWeight: (isSelected || isToday)
//                     ? FontWeight.w700
//                     : FontWeight.w500,
//                 color: isSelected
//                     ? Colors.white
//                     : isOutside
//                     ? _DS.textMuted
//                     : isToday
//                     ? _DS.gradEnd
//                     : _DS.textPrimary,
//               ),
//             ),
//             if (hasEvs)
//               Positioned(
//                 bottom: 3,
//                 child: Container(
//                   width: 5,
//                   height: 5,
//                   decoration: BoxDecoration(
//                     color: isSelected ? Colors.white70 : dotColor,
//                     shape: BoxShape.circle,
//                   ),
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // ══════════════════════════════════════════════════════════════════════════════
// //  Task Card
// // ══════════════════════════════════════════════════════════════════════════════
// class _TaskCard extends StatelessWidget {
//   final WorkEvent event;
//   final VoidCallback onTap;
//   final VoidCallback onPdf;

//   const _TaskCard({
//     required this.event,
//     required this.onTap,
//     required this.onPdf,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final color = _sc(event.status);
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         decoration: BoxDecoration(
//           color: _DS.surface,
//           borderRadius: _DS.card,
//           boxShadow: [_DS.cardShadow],
//         ),
//         child: ClipRRect(
//           borderRadius: _DS.card,
//           child: IntrinsicHeight(
//             child: Row(
//               crossAxisAlignment: CrossAxisAlignment.stretch,
//               children: [
//                 // Gradient left stripe
//                 Container(
//                   width: 4,
//                   decoration: const BoxDecoration(
//                     gradient: _DS.primaryGradient,
//                   ),
//                 ),
//                 Expanded(
//                   child: Padding(
//                     padding: const EdgeInsets.fromLTRB(14, 13, 10, 13),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Row(
//                           children: [
//                             Expanded(
//                               child: Text(
//                                 event.description,
//                                 style: _h(13),
//                                 maxLines: 1,
//                                 overflow: TextOverflow.ellipsis,
//                               ),
//                             ),
//                             const SizedBox(width: 8),
//                             Container(
//                               padding: const EdgeInsets.symmetric(
//                                 horizontal: 9,
//                                 vertical: 3,
//                               ),
//                               decoration: BoxDecoration(
//                                 color: color.withOpacity(0.12),
//                                 borderRadius: BorderRadius.circular(20),
//                               ),
//                               child: Text(
//                                 _cap(event.status),
//                                 style: _b(10, c: color, w: FontWeight.w700),
//                               ),
//                             ),
//                           ],
//                         ),
//                         const SizedBox(height: 7),
//                         Row(
//                           children: [
//                             _Meta(Icons.meeting_room_outlined, event.unit),
//                             const SizedBox(width: 10),
//                             _Meta(
//                               Icons.schedule_rounded,
//                               '${event.startTime}–${event.endTime}',
//                             ),
//                             const SizedBox(width: 10),
//                             _Meta(Icons.people_alt_outlined, event.manpower),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//                 // PDF icon
//                 Center(
//                   child: GestureDetector(
//                     onTap: onPdf,
//                     child: Container(
//                       margin: const EdgeInsets.only(right: 12),
//                       padding: const EdgeInsets.all(8),
//                       decoration: BoxDecoration(
//                         gradient: _DS.softGradient,
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                       child: const Icon(
//                         Icons.picture_as_pdf_rounded,
//                         color: _DS.gradEnd,
//                         size: 18,
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// // ── Small helpers ──────────────────────────────────────────────────────────────
// class _Meta extends StatelessWidget {
//   final IconData icon;
//   final String label;
//   const _Meta(this.icon, this.label);
//   @override
//   Widget build(BuildContext context) => Row(
//     mainAxisSize: MainAxisSize.min,
//     children: [
//       Icon(icon, size: 12, color: _DS.textSecondary),
//       const SizedBox(width: 3),
//       Text(label, style: _b(11), maxLines: 1, overflow: TextOverflow.ellipsis),
//     ],
//   );
// }

// class _Dot extends StatelessWidget {
//   final Color color;
//   final String label;
//   const _Dot({required this.color, required this.label});
//   @override
//   Widget build(BuildContext context) => Row(
//     mainAxisSize: MainAxisSize.min,
//     children: [
//       Container(
//         width: 10,
//         height: 10,
//         decoration: BoxDecoration(
//           color: color,
//           borderRadius: BorderRadius.circular(3),
//         ),
//       ),
//       const SizedBox(width: 5),
//       Text(label, style: _b(11)),
//     ],
//   );
// }

// class _ToggleBtn extends StatelessWidget {
//   final IconData icon;
//   final String label;
//   final bool active;
//   final VoidCallback onTap;
//   const _ToggleBtn({
//     required this.icon,
//     required this.label,
//     required this.active,
//     required this.onTap,
//   });
//   @override
//   Widget build(BuildContext context) => GestureDetector(
//     onTap: onTap,
//     child: Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//       decoration: BoxDecoration(
//         color: active ? Colors.white.withOpacity(0.25) : Colors.transparent,
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Row(
//         children: [
//           Icon(icon, size: 13, color: Colors.white),
//           const SizedBox(width: 4),
//           Text(
//             label,
//             style: _b(12, c: Colors.white, w: FontWeight.w600),
//           ),
//         ],
//       ),
//     ),
//   );
// }

// // ══════════════════════════════════════════════════════════════════════════════
// //  Task Details Dialog
// // ══════════════════════════════════════════════════════════════════════════════
// class TaskDetailsDialogWithNotifiers extends StatelessWidget {
//   final WorkEvent event;
//   final VoidCallback onDelete, onEdit, onCreateReport;
//   final ValueNotifier<List<Map<String, dynamic>>> taskImagesNotifier;
//   final ValueNotifier<bool> isUploadingNotifier;
//   final String? projectId;

//   const TaskDetailsDialogWithNotifiers({
//     Key? key,
//     required this.event,
//     required this.onDelete,
//     required this.onEdit,
//     required this.onCreateReport,
//     required this.taskImagesNotifier,
//     required this.isUploadingNotifier,
//     this.projectId,
//   }) : super(key: key);

//   Future<void> _pickImages(BuildContext context) async {
//     final picker = ImagePicker();
//     final imgs = await picker.pickMultiImage();
//     if (imgs.isEmpty) return;

//     isUploadingNotifier.value = true;
//     final res = await WorkScheduleService.uploadDailyImage(
//       scheduleId: event.scheduleId!,
//       taskId: event.id,
//       date: event.parsedDate.toIso8601String(),
//       files: imgs.map((x) => File(x.path)).toList(),
//     );
//     isUploadingNotifier.value = false;

//     if (res.success) {
//       final r = await WorkScheduleService.getDailySchedule(event.scheduleId!);
//       if (r.success && r.data != null) {
//         final t = (r.data?['tasks'] as List? ?? []).cast<Map>().firstWhere(
//           (e) => e['taskId']?.toString() == event.id,
//           orElse: () => <String, dynamic>{},
//         );
//         taskImagesNotifier.value = List<Map<String, dynamic>>.from(
//           t['images'] ?? [],
//         );
//       }
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text('Images uploaded!')));
//     } else {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('Upload failed: ${res.message}')));
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Dialog(
//       shape: RoundedRectangleBorder(borderRadius: _DS.card),
//       backgroundColor: _DS.surface,
//       insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
//       child: Container(
//         constraints: BoxConstraints(
//           maxHeight: MediaQuery.of(context).size.height * 0.82,
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             // ── Gradient header ────────────────────────────────────────
//             Container(
//               padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
//               decoration: const BoxDecoration(
//                 gradient: _DS.primaryGradient,
//                 borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//               ),
//               child: Row(
//                 children: [
//                   Container(
//                     width: 42,
//                     height: 42,
//                     decoration: BoxDecoration(
//                       color: Colors.white.withOpacity(0.20),
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: const Icon(
//                       Icons.task_alt_rounded,
//                       color: Colors.white,
//                       size: 22,
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           '${event.parsedDate.day} ${_ms(event.parsedDate.month)} ${event.parsedDate.year}',
//                           style: _h(15, c: Colors.white),
//                         ),
//                         const SizedBox(height: 3),
//                         Container(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 8,
//                             vertical: 2,
//                           ),
//                           decoration: BoxDecoration(
//                             color: Colors.white.withOpacity(0.22),
//                             borderRadius: BorderRadius.circular(20),
//                           ),
//                           child: Text(
//                             _cap(event.status),
//                             style: _b(10, c: Colors.white, w: FontWeight.w700),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   GestureDetector(
//                     onTap: () => Navigator.pop(context),
//                     child: Container(
//                       padding: const EdgeInsets.all(6),
//                       decoration: BoxDecoration(
//                         color: Colors.white.withOpacity(0.18),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: const Icon(
//                         Icons.close_rounded,
//                         color: Colors.white,
//                         size: 18,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),

//             // ── Scrollable body ────────────────────────────────────────
//             Flexible(
//               child: SingleChildScrollView(
//                 padding: const EdgeInsets.all(18),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // 2×2 info grid with soft gradient tiles
//                     GridView.count(
//                       crossAxisCount: 2,
//                       shrinkWrap: true,
//                       physics: const NeverScrollableScrollPhysics(),
//                       crossAxisSpacing: 10,
//                       mainAxisSpacing: 10,
//                       childAspectRatio: 2.4,
//                       children: [
//                         _InfoTile(
//                           Icons.meeting_room_outlined,
//                           'Room/Unit',
//                           event.unit,
//                         ),
//                         _InfoTile(
//                           Icons.inventory_2_outlined,
//                           'Materials',
//                           event.materials,
//                         ),
//                         _InfoTile(
//                           Icons.schedule_rounded,
//                           'Time',
//                           '${event.startTime} – ${event.endTime}',
//                         ),
//                         _InfoTile(
//                           Icons.people_alt_outlined,
//                           'Manpower',
//                           event.manpower,
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 18),

//                     DailyTaskImageWidget(
//                       scheduleId: event.scheduleId ?? '',
//                       taskId: event.id,
//                       projectId: projectId ?? '',
//                       date: event.parsedDate.toIso8601String(),
//                       initialImages: taskImagesNotifier.value
//                           .map((m) => m['url'] as String)
//                           .toList(),
//                       onImagesUpdated: (imgs) => taskImagesNotifier.value = imgs
//                           .map((u) => {'url': u})
//                           .toList(),
//                     ),
//                     const SizedBox(height: 18),

//                     // Action buttons
//                     Row(
//                       children: [
//                         _DlgBtn(
//                           label: 'Delete',
//                           icon: Icons.delete_outline_rounded,
//                           color: const Color(0xFFEF4444),
//                           onTap: onDelete,
//                         ),
//                         const SizedBox(width: 8),
//                         _DlgBtn(
//                           label: 'Edit',
//                           icon: Icons.edit_outlined,
//                           color: _DS.gradStart,
//                           onTap: onEdit,
//                         ),
//                         const SizedBox(width: 8),
//                         _DlgBtn(
//                           label: 'Report',
//                           icon: Icons.description_outlined,
//                           color: const Color(0xFF10B981),
//                           onTap: onCreateReport,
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
// }

// class _InfoTile extends StatelessWidget {
//   final IconData icon;
//   final String label, value;
//   const _InfoTile(this.icon, this.label, this.value);
//   @override
//   Widget build(BuildContext context) => Container(
//     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//     decoration: BoxDecoration(
//       gradient: _DS.softGradient,
//       borderRadius: BorderRadius.circular(12),
//     ),
//     child: Row(
//       children: [
//         Icon(icon, size: 15, color: _DS.gradEnd),
//         const SizedBox(width: 8),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Text(label, style: _b(9, c: _DS.textSecondary)),
//               const SizedBox(height: 1),
//               Text(
//                 value,
//                 style: _b(12, c: _DS.textPrimary, w: FontWeight.w600),
//                 maxLines: 1,
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ],
//           ),
//         ),
//       ],
//     ),
//   );
// }

// class _DlgBtn extends StatelessWidget {
//   final String label;
//   final IconData icon;
//   final Color color;
//   final VoidCallback onTap;
//   const _DlgBtn({
//     required this.label,
//     required this.icon,
//     required this.color,
//     required this.onTap,
//   });
//   @override
//   Widget build(BuildContext context) => Expanded(
//     child: GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.symmetric(vertical: 12),
//         decoration: BoxDecoration(
//           color: color.withOpacity(0.10),
//           borderRadius: BorderRadius.circular(10),
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(icon, size: 18, color: color),
//             const SizedBox(height: 4),
//             Text(
//               label,
//               style: _b(11, c: color, w: FontWeight.w700),
//             ),
//           ],
//         ),
//       ),
//     ),
//   );
// }
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:table_calendar/table_calendar.dart';
import 'dart:io';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/models/organization.dart';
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
import 'package:vertical_living/views/pdf_view_page.dart';
import 'package:flutter/foundation.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vertical_living/theme/app_colors.dart';

// ── Tiny helpers ──────────────────────────────────────────────────────────────
Color _sc(String s) {
  switch (s.toLowerCase()) {
    case 'planned':
      return const Color(0xFF5B89FF);
    case 'in-progress':
      return const Color(0xFFF59E0B);
    case 'done':
      return const Color(0xFF10B981);
    case 'delayed':
      return const Color(0xFFEF4444);
    default:
      return AppColors.textSecond;
  }
}

TextStyle _h(double sz, {Color? c}) => GoogleFonts.poppins(
  fontSize: sz,
  fontWeight: FontWeight.w600,
  color: c ?? AppColors.textPrimary,
);

TextStyle _b(double sz, {Color? c, FontWeight? w}) => GoogleFonts.poppins(
  fontSize: sz,
  fontWeight: w ?? FontWeight.w400,
  color: c ?? AppColors.textSecond,
);

String _mn(int m) => const [
  '',
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
][m];

String _ms(int m) => const [
  '',
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
][m];

String _dn(int d) => const [
  '',
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
][d];

String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

// ══════════════════════════════════════════════════════════════════════════════
//  Page
// ══════════════════════════════════════════════════════════════════════════════
class WorkScheduleCalendarPage extends StatefulWidget {
  final Project? project;
  final String? selectedStaff;
  final Organization organization;

  const WorkScheduleCalendarPage({
    Key? key,
    this.project,
    this.selectedStaff,
    required this.organization,
  }) : super(key: key);

  @override
  State<WorkScheduleCalendarPage> createState() =>
      _WorkScheduleCalendarPageState();
}

class _WorkScheduleCalendarPageState extends State<WorkScheduleCalendarPage> {
  late final ValueNotifier<List<WorkEvent>> _selectedEvents;
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  List<Map<String, dynamic>> _taskImages = [];
  late ValueNotifier<List<Map<String, dynamic>>> _taskImagesNotifier;
  late ValueNotifier<bool> _isUploadingNotifier;

  bool _isLoadingSchedule = false;
  Map<String, dynamic> _dailyScheduleData = {};
  final Map<DateTime, List<WorkEvent>> _events = {};

  // ── Lifecycle ───────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    final today = DateTime.now();
    _focusedDay = today;
    _selectedDay = today;
    _selectedEvents = ValueNotifier(_getEventsForDay(today));
    _taskImagesNotifier = ValueNotifier(_taskImages);
    _isUploadingNotifier = ValueNotifier(false);
    _loadWorkTaskMain();
    _loadDailySchedule();
    _loadWorkScheduleByDate();
  }

  @override
  void dispose() {
    _selectedEvents.dispose();
    _taskImagesNotifier.dispose();
    _isUploadingNotifier.dispose();
    super.dispose();
  }

  // ── Data loading ────────────────────────────────────────────────────────────
  Future<void> _loadWorkTaskMain() async {
    if (widget.project?.id == null) return;
    try {
      await WorkScheduleService.getWorkTaskMain(widget.project!.id);
    } catch (_) {}
  }

  Future<void> _loadDailySchedule() async {
    if (widget.project?.id == null) return;
    if (mounted) setState(() => _isLoadingSchedule = true);
    try {
      final r = await WorkScheduleService.getDailySchedule(widget.project!.id);
      if (r.success && r.data != null) {
        final rd = r.data! as Map<String, dynamic>;
        if (mounted)
          setState(() {
            if (rd['data'] is List) {
              _dailyScheduleData = rd;
              _processScheduleData();
            } else if (rd['ok'] == true) {
              _loadWorkScheduleAsFallback();
            } else {
              _dailyScheduleData = rd;
              _processScheduleData();
            }
          });
      } else {
        _loadWorkScheduleAsFallback();
      }
    } catch (_) {
    } finally {
      if (mounted) setState(() => _isLoadingSchedule = false);
    }
  }

  Future<void> _loadWorkScheduleAsFallback() async {
    try {
      final r = await WorkScheduleService.getWorkSchedule(widget.project!.id);
      if (mounted)
        setState(() {
          _dailyScheduleData = (r.success && r.data != null) ? r.data! : {};
          if (_dailyScheduleData.isNotEmpty) _processScheduleData();
        });
    } catch (_) {
      if (mounted) setState(() => _dailyScheduleData = {});
    }
  }

  Future<void> _loadWorkScheduleByDate() async {
    if (widget.project?.id == null) return;
    try {
      final ds =
          '${_selectedDay!.year}-${_selectedDay!.month.toString().padLeft(2, '0')}-${_selectedDay!.day.toString().padLeft(2, '0')}';
      final r = await WorkScheduleService.getWorkScheduleByDate(
        widget.project!.id,
        ds,
      );
      if (r.success && r.data != null) _processWorkScheduleByDate(r.data!);
    } catch (_) {}
  }

  void _processWorkScheduleByDate(Map<String, dynamic> data) {
    for (var s in (data['data'] as List? ?? [])) {
      final ds = s['date'];
      if (ds == null) continue;
      try {
        final d = _norm(DateTime.parse(ds));
        (_events[d] ??= []).add(
          WorkEvent(
            id: s['_id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
            description: s['unit'],
            unit: s['unit'] ?? 'N/A',
            materials: s['materials'] ?? 'N/A',
            startTime: s['startTime'] ?? '09:00',
            endTime: s['endTime'] ?? '17:00',
            manpower: s['manpower']?.toString() ?? '1',
            status: s['status'] ?? 'planned',
            date: ds,
          ),
        );
      } catch (_) {}
    }
    if (mounted) setState(() {});
  }

  void _processScheduleData() {
    _events.clear();
    if (_dailyScheduleData.isEmpty) return;
    final list = _dailyScheduleData['data'] is List
        ? _dailyScheduleData['data'] as List
        : [];
    for (final schedule in list) {
      final tasks = schedule['dailyTasks'] as List? ?? [];
      final createdAt = schedule['createdAt'];
      for (final task in tasks) {
        final dp = task['datePlanned'] ?? createdAt;
        if (dp == null) continue;
        try {
          final nd = _norm(DateTime.parse(dp));
          final desc =
              task['workDescription'] ?? 'Work description not Provided';
          final imgs = <String>[];
          for (var dg in (task['uploadedImages'] as List? ?? []))
            for (var up in (dg['uploads'] as List? ?? []))
              if (up['url'] != null) imgs.add(up['url'].toString());

          (_events[nd] ??= []).add(
            WorkEvent(
              id:
                  task['_id'] ??
                  DateTime.now().millisecondsSinceEpoch.toString(),
              description: desc.isNotEmpty
                  ? desc
                  : 'Work description not Provided',
              unit: task['room']?.isNotEmpty == true ? task['room'] : 'General',
              materials:
                  (task['materialsNeeded'] as List?)?.join(', ') ?? 'N/A',
              startTime: task['startTime']?.isNotEmpty == true
                  ? task['startTime']
                  : '09:00',
              endTime: task['endTime']?.isNotEmpty == true
                  ? task['endTime']
                  : '17:00',
              manpower: task['manpower']?.toString() ?? '1',
              status: task['status'] ?? 'planned',
              date: dp,
              scheduleId: schedule['_id'],
              uploadedImages: imgs,
            ),
          );
        } catch (_) {}
      }
    }
    _selectedEvents.value = _getEventsForDay(_selectedDay!);
  }

  // ── Utils ───────────────────────────────────────────────────────────────────
  DateTime _norm(DateTime d) => DateTime.utc(d.year, d.month, d.day);
  List<WorkEvent> _getEventsForDay(DateTime d) => _events[_norm(d)] ?? [];

  void _onDaySelected(DateTime sel, DateTime foc) {
    final n = _norm(sel);
    if (!isSameDay(_selectedDay, n)) {
      if (mounted)
        setState(() {
          _selectedDay = n;
          _focusedDay = foc;
        });
      _selectedEvents.value = _getEventsForDay(n);
      final evs = _selectedEvents.value;
      if (evs.length == 1)
        _showTaskDetails(evs.first);
      else if (evs.isEmpty)
        _showNoTaskDialog(sel);
    }
  }

  // ── Dialogs ─────────────────────────────────────────────────────────────────
  void _showNoTaskDialog(DateTime date) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        backgroundColor: AppColors.bgSurface,
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.bgItem, AppColors.bgCard],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.calendar_today_rounded,
                  color: AppColors.accentBlue,
                  size: 28,
                ),
              ),
              const SizedBox(height: 16),
              Text('No Tasks', style: _h(17)),
              const SizedBox(height: 4),
              Text(
                '${date.day} ${_ms(date.month)} ${date.year}',
                style: _b(13),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: const BorderRadius.all(Radius.circular(12)),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accentBlue.withOpacity(0.25),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(
                      'OK',
                      style: _b(14, c: Colors.white, w: FontWeight.w700),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTaskDetails(WorkEvent event) async {
    try {
      final r = await WorkScheduleService.getDailySchedule(widget.project!.id);
      if (r.success && r.data != null) {
        for (var schedule in (r.data!['data'] as List? ?? []))
          for (var task in (schedule['dailyTasks'] as List? ?? []))
            if (task['_id'] == event.id) {
              final urls = <String>[];
              for (var dg in (task['uploadedImages'] as List? ?? []))
                for (var up in (dg['uploads'] as List? ?? []))
                  if (up['url'] != null) urls.add(up['url'].toString());
              _taskImagesNotifier.value = urls.map((u) => {'url': u}).toList();
              break;
            }
      }
    } catch (_) {}

    showDialog(
      context: context,
      builder: (ctx) => TaskDetailsDialogWithNotifiers(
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
        final r = await WorkScheduleService.deleteDailyTask(
          event.scheduleId!,
          event.id,
        );
        if (r.success) {
          if (mounted)
            setState(() {
              final k = _norm(event.parsedDate);
              _events[k]?.removeWhere((e) => e.id == event.id);
              if (_events[k]?.isEmpty == true) _events.remove(k);
            });
          _selectedEvents.value = _getEventsForDay(_selectedDay!);
          ToastHelper.showSuccess('Task deleted successfully');
        } else {
          ToastHelper.showError(r.message);
        }
      } catch (_) {
        ToastHelper.showError('Error deleting task');
      }
    } else {
      if (mounted)
        setState(() {
          final k = _norm(event.parsedDate);
          _events[k]?.removeWhere((e) => e.id == event.id);
          if (_events[k]?.isEmpty == true) _events.remove(k);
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
    try {
      final r = await WorkScheduleService.getProjectWork(widget.project!.id);
      if (r.success)
        _showAddEventDialog(editingEvent: event);
      else
        ToastHelper.showError('Failed to load project work data');
    } catch (e) {
      ToastHelper.showError('Error: $e');
    }
  }

  void _createReport(WorkEvent event) {
    final imgs =
        event.uploadedImages ??
        _taskImagesNotifier.value
            .map((m) => m['url'] as String)
            .where((u) => u.isNotEmpty)
            .toList();
    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreateWorkReportPage(
          projectId: widget.project?.id,
          organizationId: widget.organization.id,
          taskImages: imgs,
        ),
      ),
    );
  }

  void _showAddEventDialog({WorkEvent? editingEvent}) async {
    final result = await Navigator.push<dynamic>(
      context,
      MaterialPageRoute(
        builder: (_) => AddEventsPage(
          selectedDate: _selectedDay,
          editingEvent: editingEvent,
          project: widget.project,
          selectedStaff: widget.selectedStaff,
        ),
      ),
    );
    if (result == true || result is WorkEvent) {
      await _loadDailySchedule();
      if (mounted) setState(() {});
    }
  }

  // ── Build ────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ProjectStageBloc()..add(LoadProjectStage(widget.project?.id ?? '')),
      child: Scaffold(
        backgroundColor: AppColors.bgItem,

        // ── Gradient AppBar ──────────────────────────────────────────────
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Container(
            decoration: const BoxDecoration(gradient: AppColors.gradient),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    // Back button
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Title
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Work Schedule', style: _h(16, c: Colors.white)),
                          Text(
                            'Schedule for current month',
                            style: _b(11, c: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                ),
              ),
            ),
          ),
        ),

        // ── Gradient FAB ─────────────────────────────────────────────────
        floatingActionButton: Container(
          decoration: BoxDecoration(
            gradient: AppColors.gradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.accentBlue.withOpacity(0.25),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: FloatingActionButton.extended(
            backgroundColor: Colors.transparent,
            elevation: 0,
            onPressed: () => _showAddEventDialog(),
            icon: const Icon(Icons.add_rounded, color: Colors.white, size: 20),
            label: Text(
              'Add New',
              style: _b(13, c: Colors.white, w: FontWeight.w600),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),

        body: BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
          builder: (context, state) {
            if (state is ProjectStageLoading || _isLoadingSchedule) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.accentBlue),
              );
            }
            return Column(
              children: [
                // ── Gradient band that bleeds from AppBar + floating card
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      height: 20,
                      decoration: const BoxDecoration(
                        gradient: AppColors.gradient,
                      ),
                    ),
                    Positioned(
                      top: 6,
                      left: 12,
                      right: 12,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.bgSurface,
                          borderRadius: const BorderRadius.all(
                            Radius.circular(16),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 12,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: _buildCalendar(),
                      ),
                    ),
                    const SizedBox(height: 380),
                  ],
                ),

                const SizedBox(height: 14),

                // ── Legend + task count ────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      _Dot(color: const Color(0xFF5B89FF), label: 'Planned'),
                      const SizedBox(width: 14),
                      _Dot(
                        color: const Color(0xFFF59E0B),
                        label: 'In Progress',
                      ),
                      const SizedBox(width: 14),
                      _Dot(color: const Color(0xFF10B981), label: 'Done'),
                      const Spacer(),
                      ValueListenableBuilder<List<WorkEvent>>(
                        valueListenable: _selectedEvents,
                        builder: (_, evs, __) => evs.isEmpty
                            ? const SizedBox()
                            : Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  gradient: AppColors.gradient,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${evs.length} task${evs.length > 1 ? 's' : ''}',
                                  style: _b(
                                    10,
                                    c: Colors.white,
                                    w: FontWeight.w700,
                                  ),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),

                // ── Selected day label ─────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _selectedDay != null
                          ? '${_dn(_selectedDay!.weekday)}, '
                                '${_selectedDay!.day} '
                                '${_ms(_selectedDay!.month)}'
                          : 'Tasks',
                      style: _h(14),
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // ── Task list ──────────────────────────────────────────
                Expanded(
                  child: ValueListenableBuilder<List<WorkEvent>>(
                    valueListenable: _selectedEvents,
                    builder: (_, evs, __) {
                      if (evs.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      AppColors.bgItem,
                                      AppColors.bgCard,
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(22),
                                ),
                                child: const Icon(
                                  Icons.event_available_rounded,
                                  color: AppColors.accentBlue,
                                  size: 34,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text('No tasks for this day', style: _h(14)),
                              const SizedBox(height: 4),
                              Text(
                                'Tap + Add New to create one',
                                style: _b(12),
                              ),
                            ],
                          ),
                        );
                      }
                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 90),
                        itemCount: evs.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, i) => _TaskCard(
                          event: evs[i],
                          onTap: () => _showTaskDetails(evs[i]),
                          onPdf: () => _generatePdf(evs[i]),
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

  // ── Calendar widget ──────────────────────────────────────────────────────────
  Widget _buildCalendar() => TableCalendar<WorkEvent>(
    firstDay: DateTime.utc(2020, 1, 1),
    lastDay: DateTime.utc(2030, 12, 31),
    focusedDay: _focusedDay,
    calendarFormat: _calendarFormat,
    eventLoader: _getEventsForDay,
    startingDayOfWeek: StartingDayOfWeek.sunday,
    rowHeight: 44,
    daysOfWeekHeight: 30,

    headerStyle: HeaderStyle(
      formatButtonVisible: false,
      titleCentered: false,
      headerPadding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      titleTextFormatter: (date, _) => '${_mn(date.month)} ${date.year}',
      titleTextStyle: GoogleFonts.poppins(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
      leftChevronIcon: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.bgItem, AppColors.bgCard],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(
          Icons.chevron_left_rounded,
          color: AppColors.accentBlue,
          size: 18,
        ),
      ),
      rightChevronIcon: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.bgItem, AppColors.bgCard],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(
          Icons.chevron_right_rounded,
          color: AppColors.accentBlue,
          size: 18,
        ),
      ),
    ),

    daysOfWeekStyle: DaysOfWeekStyle(
      weekdayStyle: GoogleFonts.poppins(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecond,
      ),
      weekendStyle: GoogleFonts.poppins(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: AppColors.textMuted,
      ),
    ),

    calendarStyle: const CalendarStyle(
      outsideDaysVisible: true,
      selectedDecoration: BoxDecoration(),
      todayDecoration: BoxDecoration(),
    ),

    calendarBuilders: CalendarBuilders(
      markerBuilder: (_, __, ___) => const SizedBox(),
      defaultBuilder: (_, day, focused) => _CalCell(
        day: day,
        events: _getEventsForDay(day),
        isSelected: false,
        isOutside: false,
      ),
      selectedBuilder: (_, day, __) => _CalCell(
        day: day,
        events: _getEventsForDay(day),
        isSelected: true,
        isOutside: false,
      ),
      todayBuilder: (_, day, __) => _CalCell(
        day: day,
        events: _getEventsForDay(day),
        isSelected: isSameDay(_selectedDay, day),
        isOutside: false,
        isToday: true,
      ),
      outsideBuilder: (_, day, __) =>
          _CalCell(day: day, events: [], isSelected: false, isOutside: true),
    ),

    onDaySelected: _onDaySelected,
    onFormatChanged: (f) =>
        mounted ? setState(() => _calendarFormat = f) : null,
    onPageChanged: (f) => _focusedDay = f,
    selectedDayPredicate: (d) => isSameDay(_selectedDay, _norm(d)),
  );

  Future<void> _generatePdf(WorkEvent event) async {
    try {
      if (widget.project?.id == null) {
        ToastHelper.showError('No project selected');
        return;
      }
      final result = await WorkScheduleService.generatePdf(
        projectId: widget.project!.id,
        scheduleId: event.scheduleId,
        data: {},
      );
      if (result.success && result.data != null) {
        final pdfUrl = result.data?['downloadUrl'];
        if (pdfUrl == null) {
          ToastHelper.showError('PDF URL not found');
          return;
        }
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PdfViewPage(url: pdfUrl)),
        );
      } else {
        ToastHelper.showError('PDF generation failed');
      }
    } catch (e) {
      ToastHelper.showError('Error: $e');
    }
  }
}

// ══════════════════════════════════════════════════════════════════════════════
//  Calendar Cell
// ══════════════════════════════════════════════════════════════════════════════
class _CalCell extends StatelessWidget {
  final DateTime day;
  final List<WorkEvent> events;
  final bool isSelected, isOutside, isToday;

  const _CalCell({
    required this.day,
    required this.events,
    required this.isSelected,
    required this.isOutside,
    this.isToday = false,
  });

  @override
  Widget build(BuildContext context) {
    final hasEvs = events.isNotEmpty;
    final dotColor = hasEvs ? _sc(events.first.status) : null;

    return Center(
      child: Container(
        width: 34,
        height: 34,
        decoration: isSelected
            ? BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accentBlue.withOpacity(0.38),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              )
            : isToday
            ? BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.bgItem, AppColors.bgCard],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(10),
              )
            : null,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              '${day.day}',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: (isSelected || isToday)
                    ? FontWeight.w700
                    : FontWeight.w500,
                color: isSelected
                    ? Colors.white
                    : isOutside
                    ? AppColors.textMuted
                    : isToday
                    ? AppColors.accentBlue
                    : AppColors.textPrimary,
              ),
            ),
            if (hasEvs)
              Positioned(
                bottom: 3,
                child: Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.white70 : dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
//  Task Card
// ══════════════════════════════════════════════════════════════════════════════
class _TaskCard extends StatelessWidget {
  final WorkEvent event;
  final VoidCallback onTap;
  final VoidCallback onPdf;

  const _TaskCard({
    required this.event,
    required this.onTap,
    required this.onPdf,
  });

  @override
  Widget build(BuildContext context) {
    final color = _sc(event.status);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.bgSurface,
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Gradient left stripe
                Container(
                  width: 4,
                  decoration: const BoxDecoration(gradient: AppColors.gradient),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 13, 10, 13),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                event.description,
                                style: _h(13),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                _cap(event.status),
                                style: _b(10, c: color, w: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 7),
                        Row(
                          children: [
                            _Meta(Icons.meeting_room_outlined, event.unit),
                            const SizedBox(width: 10),
                            _Meta(
                              Icons.schedule_rounded,
                              '${event.startTime}–${event.endTime}',
                            ),
                            const SizedBox(width: 10),
                            _Meta(Icons.people_alt_outlined, event.manpower),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                // PDF icon
                Center(
                  child: GestureDetector(
                    onTap: onPdf,
                    child: Container(
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.bgItem, AppColors.bgCard],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.picture_as_pdf_rounded,
                        color: AppColors.accentBlue,
                        size: 18,
                      ),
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
}

// ── Small helpers ──────────────────────────────────────────────────────────────
class _Meta extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Meta(this.icon, this.label);
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 12, color: AppColors.textSecond),
      const SizedBox(width: 3),
      Text(label, style: _b(11), maxLines: 1, overflow: TextOverflow.ellipsis),
    ],
  );
}

class _Dot extends StatelessWidget {
  final Color color;
  final String label;
  const _Dot({required this.color, required this.label});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      const SizedBox(width: 5),
      Text(label, style: _b(11)),
    ],
  );
}

class _ToggleBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _ToggleBtn({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: active ? Colors.white.withOpacity(0.25) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, size: 13, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            label,
            style: _b(12, c: Colors.white, w: FontWeight.w600),
          ),
        ],
      ),
    ),
  );
}

// ══════════════════════════════════════════════════════════════════════════════
//  Task Details Dialog
// ══════════════════════════════════════════════════════════════════════════════
class TaskDetailsDialogWithNotifiers extends StatelessWidget {
  final WorkEvent event;
  final VoidCallback onDelete, onEdit, onCreateReport;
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

  Future<void> _pickImages(BuildContext context) async {
    final picker = ImagePicker();
    final imgs = await picker.pickMultiImage();
    if (imgs.isEmpty) return;

    isUploadingNotifier.value = true;
    final res = await WorkScheduleService.uploadDailyImage(
      scheduleId: event.scheduleId!,
      taskId: event.id,
      date: event.parsedDate.toIso8601String(),
      files: imgs.map((x) => File(x.path)).toList(),
    );
    isUploadingNotifier.value = false;

    if (res.success) {
      final r = await WorkScheduleService.getDailySchedule(event.scheduleId!);
      if (r.success && r.data != null) {
        final t = (r.data?['tasks'] as List? ?? []).cast<Map>().firstWhere(
          (e) => e['taskId']?.toString() == event.id,
          orElse: () => <String, dynamic>{},
        );
        taskImagesNotifier.value = List<Map<String, dynamic>>.from(
          t['images'] ?? [],
        );
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Images uploaded!')));
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Upload failed: ${res.message}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      backgroundColor: AppColors.bgSurface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.82,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Gradient header ────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
              decoration: const BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.20),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.task_alt_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${event.parsedDate.day} ${_ms(event.parsedDate.month)} ${event.parsedDate.year}',
                          style: _h(15, c: Colors.white),
                        ),
                        const SizedBox(height: 3),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.22),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _cap(event.status),
                            style: _b(10, c: Colors.white, w: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Scrollable body ────────────────────────────────────────
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 2×2 info grid
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 2.4,
                      children: [
                        _InfoTile(
                          Icons.meeting_room_outlined,
                          'Room/Unit',
                          event.unit,
                        ),
                        _InfoTile(
                          Icons.inventory_2_outlined,
                          'Materials',
                          event.materials,
                        ),
                        _InfoTile(
                          Icons.schedule_rounded,
                          'Time',
                          '${event.startTime} – ${event.endTime}',
                        ),
                        _InfoTile(
                          Icons.people_alt_outlined,
                          'Manpower',
                          event.manpower,
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    DailyTaskImageWidget(
                      scheduleId: event.scheduleId ?? '',
                      taskId: event.id,
                      projectId: projectId ?? '',
                      date: event.parsedDate.toIso8601String(),
                      initialImages: taskImagesNotifier.value
                          .map((m) => m['url'] as String)
                          .toList(),
                      onImagesUpdated: (imgs) => taskImagesNotifier.value = imgs
                          .map((u) => {'url': u})
                          .toList(),
                    ),
                    const SizedBox(height: 18),

                    // Action buttons
                    Row(
                      children: [
                        _DlgBtn(
                          label: 'Delete',
                          icon: Icons.delete_outline_rounded,
                          color: const Color(0xFFEF4444),
                          onTap: onDelete,
                        ),
                        const SizedBox(width: 8),
                        _DlgBtn(
                          label: 'Edit',
                          icon: Icons.edit_outlined,
                          color: AppColors.accentBlue,
                          onTap: onEdit,
                        ),
                        const SizedBox(width: 8),
                        _DlgBtn(
                          label: 'Report',
                          icon: Icons.description_outlined,
                          color: const Color(0xFF10B981),
                          onTap: onCreateReport,
                        ),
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
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _InfoTile(this.icon, this.label, this.value);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [AppColors.bgItem, AppColors.bgCard],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        Icon(icon, size: 15, color: AppColors.accentBlue),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(label, style: _b(9, c: AppColors.textSecond)),
              const SizedBox(height: 1),
              Text(
                value,
                style: _b(12, c: AppColors.textPrimary, w: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _DlgBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _DlgBtn({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.10),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              style: _b(11, c: color, w: FontWeight.w700),
            ),
          ],
        ),
      ),
    ),
  );
}
