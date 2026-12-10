// // import 'package:flutter/material.dart';
// // import 'package:file_picker/file_picker.dart';
// // import 'dart:io';

// // import 'package:vertical_living/models/project.dart';
// // import 'package:vertical_living/models/work_event.dart';
// // import 'package:vertical_living/utils/responsive_helper.dart';
// // import 'package:vertical_living/views/common/image_gallery_page.dart';
// // import 'package:vertical_living/widgets/universal_image_gallery.dart';
// // import 'package:vertical_living/services/work/work_report_service.dart';
// // import 'package:vertical_living/services/work/work_schedule_apis.dart';
// // import 'package:vertical_living/utils/toast_helper.dart';
// // import 'package:vertical_living/services/core/api_service_auth.dart';
// // import 'package:vertical_living/services/core/user_service.dart';
// // import 'package:dio/dio.dart';

// // import '../../widgets/image_gallery_viewer.dart';
// // import 'package:google_fonts/google_fonts.dart';

// // class _DS {
// //   static const Color gradStart = Color(0xFF5B89FF);
// //   static const Color gradEnd = Color(0xFFA4B9FF);

// //   static const LinearGradient primaryGradient = LinearGradient(
// //     colors: [gradStart, gradEnd],
// //     begin: Alignment.topCenter,
// //     end: Alignment.bottomCenter,
// //   );

// //   static const Color bg = Color(0xFFF1F5FF);
// //   static const Color card = Colors.white;

// //   static const Color textPrimary = Color(0xFF343D49);
// //   static const Color textSecondary = Color(0xFF64748B);

// //   static BoxShadow get shadow => BoxShadow(
// //     color: gradStart.withOpacity(0.15),
// //     blurRadius: 12,
// //     offset: const Offset(0, 4),
// //   );
// // }

// // /// --------------------
// // /// Main AddEventsPage
// // /// --------------------
// // class AddEventsPage extends StatefulWidget {
// //   final DateTime? selectedDate;
// //   final WorkEvent? editingEvent;
// //   final Project? project;
// //   final String? selectedStaff;

// //   const AddEventsPage({
// //     Key? key,
// //     this.selectedDate,
// //     this.editingEvent,
// //     this.project,
// //     this.selectedStaff,
// //   }) : super(key: key);

// //   @override
// //   State<AddEventsPage> createState() => _AddEventsPageState();
// // }

// // class _AddEventsPageState extends State<AddEventsPage> {
// //   final List<WorkEvent> _schedules = [];
// //   bool _requestSupervisorApproval = false;
// //   final _reviewDateController = TextEditingController();
// //   final _reviewerNameController = TextEditingController();
// //   DateTime _selectedReviewDate = DateTime.now();
// //   String _selectedCarpenter = 'Assign Worker';
// //   String _supervisorName = '';
// //   String _plannedStartDate = 'Loading';
// //   List<File> _designImages = [];
// //   List<File> _siteImages = [];
// //   List<File> _plannedImages = [];
// //   List<File> _actualImages = [];
// //   List<String> _existingDesignImageUrls = [];
// //   List<String> _existingSiteImageUrls = [];

// //   // ── Correction Section state
// //   bool _correctionMode = false;
// //   List<Map<String, dynamic>> _selectedImagesForCorrection = [];
// //   List<Map<String, dynamic>> _workComparions = [];
// //   String? _editingCommentId;
// //   Map<String, String> _tempComments = {};

// //   bool _isLoading = true;
// //   List<Map<String, dynamic>> _workers = [];
// //   Map<String, dynamic> _projectWork = {};
// //   Map<String, dynamic> _projectDetails = {};
// //   String _approvalStatus = 'Pending';

// //   @override
// //   void initState() {
// //     super.initState();
// //     _reviewDateController.text =
// //         '${_selectedReviewDate.day}-${_selectedReviewDate.month}-${_selectedReviewDate.year} ${_selectedReviewDate.hour.toString().padLeft(2, '0')}:${_selectedReviewDate.minute.toString().padLeft(2, '0')}';
// //     if (widget.editingEvent != null) {
// //       _loadAllDailyTasksForSchedule();
// //     }
// //     _loadInitialData();
// //   }

// //   Future<void> _loadAllDailyTasksForSchedule() async {
// //     if (widget.editingEvent?.scheduleId == null) {
// //       _schedules.add(widget.editingEvent!);
// //       return;
// //     }
// //     try {
// //       final response = await WorkScheduleService.getDailySchedule(
// //         widget.project!.id,
// //       );
// //       if (response.success && response.data != null) {
// //         final responseData = response.data! as Map<String, dynamic>;
// //         final scheduleList = responseData['data'] as List? ?? [];
// //         for (var schedule in scheduleList) {
// //           if (schedule['_id'] == widget.editingEvent!.scheduleId) {
// //             final designPlanImages =
// //                 schedule['designPlanImages'] as List? ?? [];
// //             final siteImages = schedule['siteImages'] as List? ?? [];
// //             setState(() {
// //               _existingDesignImageUrls = designPlanImages
// //                   .map((img) => img['url']?.toString() ?? '')
// //                   .where((url) => url.isNotEmpty)
// //                   .toList();
// //               _existingSiteImageUrls = siteImages
// //                   .map((img) => img['url']?.toString() ?? '')
// //                   .where((url) => url.isNotEmpty)
// //                   .toList();
// //               _workComparions = (schedule['workComparison'] as List? ?? [])
// //                   .cast<Map<String, dynamic>>();
// //             });
// //             final dailyTasks = schedule['dailyTasks'] as List? ?? [];
// //             for (var task in dailyTasks) {
// //               final event = WorkEvent(
// //                 id:
// //                     task['_id'] ??
// //                     DateTime.now().millisecondsSinceEpoch.toString(),
// //                 description:
// //                     task['workDescription'] ?? 'Work description not Provided',
// //                 unit: task['room'] ?? 'General',
// //                 materials:
// //                     (task['materialsNeeded'] as List?)?.join(', ') ?? 'N/A',
// //                 startTime: task['startTime'] ?? '09:00',
// //                 endTime: task['endTime'] ?? '17:00',
// //                 manpower: task['manpower']?.toString() ?? '1',
// //                 status: task['status'] ?? 'planned',
// //                 date: task['datePlanned'] ?? DateTime.now().toIso8601String(),
// //                 scheduleId: schedule['_id'],
// //               );
// //               _schedules.add(event);
// //             }
// //             break;
// //           }
// //         }
// //       }
// //     } catch (e) {
// //       _schedules.add(widget.editingEvent!);
// //     }
// //   }

// //   Future<void> _loadInitialData() async {
// //     if (widget.project?.id == null) {
// //       setState(() => _isLoading = false);
// //       return;
// //     }
// //     try {
// //       final currentUserName = await UserService.getCurrentUserName();
// //       if (currentUserName != null && currentUserName.isNotEmpty) {
// //         _supervisorName = currentUserName;
// //         _reviewerNameController.text = currentUserName;
// //       }
// //       final futures = await Future.wait([
// //         WorkScheduleService.getProjectWork(widget.project!.id),
// //         WorkScheduleService.getWorkers(
// //           widget.project!.organizationId ?? widget.project!.id,
// //         ),
// //         WorkScheduleService.getProjectDetails(widget.project!.id),
// //       ]);
// //       final projectWorkResponse = futures[0];
// //       final workersResponse = futures[1];
// //       final projectDetailsResponse = futures[2];
// //       setState(() {
// //         if (projectWorkResponse.success && projectWorkResponse.data != null) {
// //           final responseData =
// //               projectWorkResponse.data! as Map<String, dynamic>;
// //           _projectWork = responseData['data'] ?? responseData;
// //         }
// //         if (workersResponse.success && workersResponse.data != null) {
// //           _workers = workersResponse.data! as List<Map<String, dynamic>>;
// //         } else {
// //           _workers = [
// //             {
// //               'workerName': widget.project?.name ?? 'Project Worker',
// //               '_id': 'default',
// //             },
// //           ];
// //         }
// //         if (projectDetailsResponse.success &&
// //             projectDetailsResponse.data != null) {
// //           final responseData =
// //               projectDetailsResponse.data! as Map<String, dynamic>;
// //           _projectDetails = responseData['data'] ?? responseData;
// //           if (_projectDetails['createdAt'] != null) {
// //             try {
// //               final createdAt = DateTime.parse(_projectDetails['createdAt']);
// //               _plannedStartDate =
// //                   '${createdAt.day}-${createdAt.month}-${createdAt.year}';
// //             } catch (e) {
// //               _plannedStartDate = DateTime.now().toString().split(' ')[0];
// //             }
// //           } else {
// //             _plannedStartDate = DateTime.now().toString().split(' ')[0];
// //           }
// //         } else {
// //           _plannedStartDate = DateTime.now().toString().split(' ')[0];
// //         }
// //         if (_workers.isNotEmpty) {
// //           final firstWorker = _workers.first;
// //           _selectedCarpenter =
// //               firstWorker['workerName'] ??
// //               firstWorker['name'] ??
// //               'Unknown Worker';
// //         } else {
// //           _selectedCarpenter = 'No Workers Available';
// //         }
// //         _isLoading = false;
// //       });
// //     } catch (e) {
// //       setState(() => _isLoading = false);
// //     }
// //   }

// //   @override
// //   void dispose() {
// //     _reviewDateController.dispose();
// //     _reviewerNameController.dispose();
// //     super.dispose();
// //   }

// //   // ── PDF generation — called from AppBar action
// //   Future<void> _generatePdf() async {
// //     if (widget.project?.id == null || widget.project!.id.isEmpty) {
// //       ToastHelper.showError('No project selected for PDF generation');
// //       return;
// //     }
// //     try {
// //       final response = await WorkScheduleService.generatePdf(
// //         projectId: widget.project!.id,
// //         scheduleId: widget.editingEvent?.scheduleId,
// //         data: {},
// //       );
// //       if (response.success) {
// //         ToastHelper.showSuccess('PDF generated successfully!');
// //       } else {
// //         ToastHelper.showError('PDF generation failed: ${response.message}');
// //       }
// //     } catch (e) {
// //       ToastHelper.showError('PDF generation failed: $e');
// //     }
// //   }

// //   Future<void> _saveWorkTask() async {
// //     if (widget.project?.id == null) {
// //       ToastHelper.showError('No project selected');
// //       return;
// //     }
// //     if (_schedules.isEmpty) {
// //       ToastHelper.showError('Please add at least one task');
// //       return;
// //     }
// //     final currentUserId = await UserService.getCurrentUserId();
// //     try {
// //       if (widget.editingEvent != null) {
// //         final dailyTasksData = _schedules.map((s) {
// //           String? correctDate;
// //           if (widget.selectedDate != null)
// //             correctDate = widget.selectedDate!.toIso8601String();
// //           final taskData = s.toJson();
// //           if (s.id.length != 24 ||
// //               !RegExp(r'^[0-9a-fA-F]{24}$').hasMatch(s.id)) {
// //             taskData.remove('_id');
// //           } else {
// //             taskData['_id'] = s.id;
// //           }
// //           if (correctDate != null) {
// //             taskData['datePlanned'] = correctDate;
// //           } else if (taskData['datePlanned'] == null) {
// //             taskData['datePlanned'] = DateTime.now().toIso8601String();
// //           } else {
// //             final existingDate = taskData['datePlanned'].toString();
// //             if (!existingDate.contains('T') || !existingDate.contains('Z')) {
// //               try {
// //                 taskData['datePlanned'] = DateTime.parse(
// //                   existingDate,
// //                 ).toIso8601String();
// //               } catch (e) {
// //                 taskData['datePlanned'] = DateTime.now().toIso8601String();
// //               }
// //             }
// //           }
// //           return taskData;
// //         }).toList();

// //         final projectAssigneeData = {
// //           'projectName': _projectWork['projectName'] ?? 'hall',
// //           'siteAddress': _projectWork['siteAddress'] ?? '',
// //           'designReferenceId':
// //               _projectWork['designReferenceId'] ?? 'hal-work-2',
// //           'carpenterName': null,
// //           'carpenterUIName': _selectedCarpenter,
// //           'supervisorName': _supervisorName.isNotEmpty
// //               ? _supervisorName
// //               : 'kavya',
// //           'plannedStartDate':
// //               widget.selectedDate?.toIso8601String() ??
// //               DateTime.now().toIso8601String(),
// //         };
// //         final supervisorCheckData = {
// //           'reviewerName': _supervisorName.isNotEmpty
// //               ? _supervisorName
// //               : 'kavya',
// //           'reviewerId': currentUserId,
// //           'reviewDateTime': DateTime.now().toIso8601String().replaceAll(
// //             '.000Z',
// //             '',
// //           ),
// //           'status': _approvalStatus.toLowerCase() == 'approved'
// //               ? 'approved'
// //               : _approvalStatus.toLowerCase() == 'changes required'
// //               ? 'needs_changes'
// //               : 'pending',
// //           'remarks': '',
// //           'gatekeeping': 'allow_with_watch',
// //         };

// //         final response = await WorkScheduleService.updateEvent(
// //           projectId: widget.project!.id,
// //           taskId: widget.editingEvent!.scheduleId ?? widget.editingEvent!.id,
// //           projectAssignee: projectAssigneeData,
// //           supervisorCheck: supervisorCheckData,
// //           dailyTasks: dailyTasksData,
// //           siteImages: _siteImages,
// //           designPlanImages: _designImages,
// //         );

// //         if (response.success) {
// //           ToastHelper.showSuccess('Task updated successfully');
// //           if (mounted) Navigator.of(context).pop(true);
// //         } else if (response.statusCode == 404) {
// //           final createResponse = await WorkScheduleService.createDailySchedule(
// //             projectId: widget.project!.id,
// //             projectAssignee: projectAssigneeData,
// //             supervisorCheck: supervisorCheckData,
// //             dailyTasks: dailyTasksData,
// //             siteImages: _siteImages,
// //             designPlanImages: _designImages,
// //           );
// //           if (createResponse.success) {
// //             ToastHelper.showSuccess('Task created successfully (fallback)');
// //             if (mounted) Navigator.of(context).pop(true);
// //           } else {
// //             ToastHelper.showError(
// //               'Failed to create task: ${createResponse.message}',
// //             );
// //           }
// //         } else {
// //           ToastHelper.showError('Failed to update task: ${response.message}');
// //         }
// //       } else {
// //         final dailyTasksData = _schedules.map((s) {
// //           String? correctDate;
// //           if (widget.selectedDate != null)
// //             correctDate = widget.selectedDate!.toIso8601String();
// //           final taskData = s.toJson();
// //           taskData.remove('_id');
// //           if (correctDate != null) {
// //             taskData['datePlanned'] = correctDate;
// //           } else if (taskData['datePlanned'] == null) {
// //             taskData['datePlanned'] = DateTime.now().toIso8601String();
// //           } else {
// //             final existingDate = taskData['datePlanned'].toString();
// //             if (!existingDate.contains('T') || !existingDate.contains('Z')) {
// //               try {
// //                 taskData['datePlanned'] = DateTime.parse(
// //                   existingDate,
// //                 ).toIso8601String();
// //               } catch (e) {
// //                 taskData['datePlanned'] = DateTime.now().toIso8601String();
// //               }
// //             }
// //           }
// //           return taskData;
// //         }).toList();

// //         String? carpenterObjectId;
// //         for (final worker in _workers) {
// //           if (worker['workerName'] == _selectedCarpenter) {
// //             carpenterObjectId = worker['_id'];
// //             break;
// //           }
// //         }

// //         final projectAssigneeData = {
// //           'projectName': _projectWork['projectName'] ?? 'hall',
// //           'siteAddress': _projectWork['siteAddress'] ?? '',
// //           'designReferenceId':
// //               _projectWork['designReferenceId'] ?? 'hal-work-1',
// //           'carpenterName': carpenterObjectId ?? _workers.first['_id'],
// //           'supervisorName': _supervisorName.isNotEmpty
// //               ? _supervisorName
// //               : 'kavya',
// //           'plannedStartDate':
// //               widget.selectedDate?.toIso8601String() ??
// //               DateTime.now().toIso8601String(),
// //         };
// //         final supervisorCheckData = {
// //           'reviewerName': _supervisorName.isNotEmpty
// //               ? _supervisorName
// //               : 'kavya',
// //           'reviewerId': currentUserId,
// //           'reviewDateTime': DateTime.now().toIso8601String(),
// //           'status': _approvalStatus.toLowerCase().replaceAll(' ', '_'),
// //           'remarks': '',
// //           'gatekeeping': _approvalStatus.toLowerCase() == 'pending'
// //               ? 'block'
// //               : 'allow_with_watch',
// //         };

// //         final response = await WorkScheduleService.createDailySchedule(
// //           projectId: widget.project!.id,
// //           projectAssignee: projectAssigneeData,
// //           supervisorCheck: supervisorCheckData,
// //           dailyTasks: dailyTasksData,
// //           siteImages: _siteImages,
// //           designPlanImages: _designImages,
// //         );

// //         if (response.success) {
// //           ToastHelper.showSuccess('Work task saved successfully');
// //           if (mounted) Navigator.of(context).pop(true);
// //         } else {
// //           ToastHelper.showError(
// //             'Failed to save work task: ${response.message}',
// //           );
// //         }
// //       }
// //     } catch (e) {
// //       final errorMessage = e is DioException
// //           ? ApiService.getDetailedErrorMessage(e)
// //           : (e.toString().contains('Exception: ')
// //                 ? e.toString().replaceFirst('Exception: ', '')
// //                 : 'Error saving work task. Please try again.');
// //       ToastHelper.showError(errorMessage);
// //     }
// //   }

// //   Future<void> _deleteTask(WorkEvent task) async {
// //     if (task.scheduleId != null && task.id.length == 24) {
// //       try {
// //         final response = await WorkScheduleService.deleteDailyTask(
// //           task.scheduleId!,
// //           task.id,
// //         );
// //         if (response.success) {
// //           setState(() => _schedules.remove(task));
// //           ToastHelper.showSuccess('Task deleted successfully');
// //         } else {
// //           ToastHelper.showError('Failed to delete task');
// //         }
// //       } catch (e) {
// //         ToastHelper.showError('Error deleting task');
// //       }
// //     } else {
// //       setState(() => _schedules.remove(task));
// //     }
// //   }

// //   Future<void> _showAddScheduleDialog() async {
// //     final newSchedule = await showDialog<WorkEvent>(
// //       context: context,
// //       builder: (context) => const AddScheduleDialog(),
// //     );
// //     if (newSchedule != null) setState(() => _schedules.add(newSchedule));
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     final responsive = ResponsiveHelper(context);

// //     if (_isLoading) {
// //       return Scaffold(
// //         backgroundColor: _DS.bg,
// //         appBar: _buildAppBar(responsive),
// //         body: const Center(child: CircularProgressIndicator()),
// //       );
// //     }

// //     return Scaffold(
// //       backgroundColor: _DS.bg,
// //       appBar: _buildAppBar(responsive),

// //       body: SafeArea(
// //         child: SingleChildScrollView(
// //           padding: responsive.getAdaptivePadding(),
// //           child: Column(
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             children: [
// //               _sectionTitle("Project Info"),
// //               _card(_buildProjectInfoFields(context, responsive)),

// //               SizedBox(height: 20),

// //               _sectionTitle("Daily Work Schedule"),
// //               _card(_buildWorkScheduleSection(context, responsive)),

// //               SizedBox(height: 20),

// //               _sectionTitle("Design Images"),
// //               _card(
// //                 _buildImageUploadArea(
// //                   context,
// //                   responsive,
// //                   'Upload design images',
// //                   true,
// //                 ),
// //               ),

// //               SizedBox(height: 20),

// //               _card(_buildSiteImagesSection(context, responsive)),

// //               SizedBox(height: 20),

// //               _card(_buildCorrectionSection(context, responsive)),

// //               SizedBox(height: 20),

// //               _card(_buildSupervisorApprovalSection(responsive)),

// //               SizedBox(height: 30),

// //               _bottomButtons(responsive),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   PreferredSizeWidget _buildAppBar(ResponsiveHelper responsive) {
// //     return AppBar(
// //       elevation: 0,
// //       backgroundColor: Colors.transparent,
// //       flexibleSpace: Container(
// //         decoration: const BoxDecoration(gradient: _DS.primaryGradient),
// //       ),
// //       title: Text(
// //         'Add Events',
// //         style: GoogleFonts.poppins(
// //           fontWeight: FontWeight.w600,
// //           fontSize: responsive.getFontSize(18),
// //           color: Colors.white,
// //         ),
// //       ),
// //       actions: widget.editingEvent != null
// //           ? [
// //               IconButton(
// //                 onPressed: _generatePdf,
// //                 icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
// //               ),
// //             ]
// //           : null,
// //     );
// //   }

// //   Widget _card(Widget child) {
// //     return Container(
// //       padding: const EdgeInsets.all(16),
// //       decoration: BoxDecoration(
// //         color: _DS.card,
// //         borderRadius: BorderRadius.circular(16),
// //         boxShadow: [_DS.shadow],
// //       ),
// //       child: child,
// //     );
// //   }

// //   Widget _sectionTitle(String title) {
// //     return Padding(
// //       padding: const EdgeInsets.only(bottom: 10),
// //       child: Text(
// //         title,
// //         style: GoogleFonts.poppins(
// //           fontSize: 16,
// //           fontWeight: FontWeight.w600,
// //           color: _DS.textPrimary,
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _primaryButton(String text, VoidCallback onTap) {
// //     return Container(
// //       decoration: BoxDecoration(
// //         gradient: _DS.primaryGradient,
// //         borderRadius: BorderRadius.circular(12),
// //       ),
// //       child: ElevatedButton(
// //         onPressed: onTap,
// //         style: ElevatedButton.styleFrom(
// //           backgroundColor: Colors.transparent,
// //           shadowColor: Colors.transparent,
// //           shape: RoundedRectangleBorder(
// //             borderRadius: BorderRadius.circular(12),
// //           ),
// //         ),
// //         child: Text(
// //           text,
// //           style: GoogleFonts.poppins(
// //             color: Colors.white,
// //             fontWeight: FontWeight.w600,
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _bottomButtons(ResponsiveHelper responsive) {
// //     return Row(
// //       children: [
// //         Expanded(
// //           child: OutlinedButton(
// //             onPressed: () => Navigator.pop(context),
// //             style: OutlinedButton.styleFrom(
// //               side: BorderSide(color: _DS.gradStart),
// //               shape: RoundedRectangleBorder(
// //                 borderRadius: BorderRadius.circular(12),
// //               ),
// //             ),
// //             child: Text(
// //               "Cancel",
// //               style: GoogleFonts.poppins(color: _DS.gradStart),
// //             ),
// //           ),
// //         ),
// //         const SizedBox(width: 12),
// //         Expanded(
// //           child: _primaryButton(
// //             widget.editingEvent != null ? "Update Event" : "Save Event",
// //             () async => await _saveWorkTask(),
// //           ),
// //         ),
// //       ],
// //     );
// //   }
// //   // ============================================================
// //   // SITE IMAGES SECTION
// //   // ============================================================

// //   Widget _buildSiteImagesSection(
// //     BuildContext context,
// //     ResponsiveHelper responsive,
// //   ) {
// //     return Card(
// //       elevation: 2,
// //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
// //       child: Padding(
// //         padding: EdgeInsets.all(responsive.getSpacing(16)),
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             Row(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Expanded(
// //                   child: Text(
// //                     'Site / Actual Images — for Visual Confirmation',
// //                     style: GoogleFonts.poppins(
// //                       fontSize: responsive.getFontSize(16),
// //                       fontWeight: FontWeight.bold,
// //                       color: const Color(0xFF1F2937),
// //                     ),
// //                   ),
// //                 ),
// //                 const SizedBox(width: 8),
// //                 OutlinedButton.icon(
// //                   onPressed: () => _pickImages(false),
// //                   icon: const Icon(Icons.upload, size: 14),
// //                   label: const Text('Upload', style: TextStyle(fontSize: 11)),
// //                   style: OutlinedButton.styleFrom(
// //                     foregroundColor: const Color(0xFF2563EB),
// //                     side: const BorderSide(color: Color(0xFF2563EB)),
// //                     padding: const EdgeInsets.symmetric(
// //                       horizontal: 10,
// //                       vertical: 6,
// //                     ),
// //                     shape: RoundedRectangleBorder(
// //                       borderRadius: BorderRadius.circular(8),
// //                     ),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //             SizedBox(height: responsive.getSpacing(12)),
// //             GestureDetector(
// //               onTap: () => _pickImages(false),
// //               child: Container(
// //                 width: double.infinity,
// //                 padding: EdgeInsets.all(responsive.getSpacing(32)),
// //                 decoration: BoxDecoration(
// //                   border: Border.all(
// //                     color: Colors.grey[300]!,
// //                     style: BorderStyle.solid,
// //                   ),
// //                   borderRadius: BorderRadius.circular(10),
// //                   color: Colors.white,
// //                 ),
// //                 child: Column(
// //                   mainAxisSize: MainAxisSize.min,
// //                   children: [
// //                     Text(
// //                       'Drag & drop site/progress images here or',
// //                       style: GoogleFonts.poppins(
// //                         fontSize: responsive.getFontSize(15),
// //                         fontWeight: FontWeight.w500,
// //                       ),
// //                       textAlign: TextAlign.center,
// //                     ),
// //                     SizedBox(height: responsive.getSpacing(10)),
// //                     OutlinedButton(
// //                       onPressed: () => _pickImages(false),
// //                       style: OutlinedButton.styleFrom(
// //                         foregroundColor: const Color(0xFF1F2937),
// //                         side: BorderSide(color: Colors.grey[400]!),
// //                         shape: RoundedRectangleBorder(
// //                           borderRadius: BorderRadius.circular(8),
// //                         ),
// //                       ),
// //                       child: const Text('Browse'),
// //                     ),
// //                     SizedBox(height: responsive.getSpacing(6)),
// //                     Text(
// //                       'Tip: Upload clear, well-lit photos with unit labels in frame',
// //                       style: GoogleFonts.poppins(
// //                         fontSize: responsive.getFontSize(12),
// //                         color: Colors.grey[500],
// //                       ),
// //                       textAlign: TextAlign.center,
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             ),
// //             if (widget.editingEvent != null) ...[
// //               SizedBox(height: responsive.getSpacing(12)),
// //               Wrap(
// //                 crossAxisAlignment: WrapCrossAlignment.center,
// //                 spacing: 8,
// //                 runSpacing: 4,
// //                 children: [
// //                   Row(
// //                     mainAxisSize: MainAxisSize.min,
// //                     children: [
// //                       Checkbox(
// //                         value: _correctionMode,
// //                         onChanged: (val) {
// //                           setState(() {
// //                             _correctionMode = val ?? false;
// //                             if (!_correctionMode)
// //                               _selectedImagesForCorrection.clear();
// //                           });
// //                         },
// //                         activeColor: const Color(0xFF2563EB),
// //                       ),
// //                       Text(
// //                         'Select images for correction',
// //                         style: GoogleFonts.poppins(
// //                           fontSize: responsive.getFontSize(13),
// //                           fontWeight: FontWeight.w500,
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //                   if (_correctionMode)
// //                     ElevatedButton(
// //                       onPressed: _selectedImagesForCorrection.isEmpty
// //                           ? null
// //                           : () => _handleUploadCorrection(),
// //                       style: ElevatedButton.styleFrom(
// //                         backgroundColor: Colors.green[600],
// //                         padding: const EdgeInsets.symmetric(
// //                           horizontal: 12,
// //                           vertical: 8,
// //                         ),
// //                       ),
// //                       child: Text(
// //                         'Upload Selected',
// //                         style: GoogleFonts.poppins(
// //                           color: Colors.white,
// //                           fontSize: responsive.getFontSize(12),
// //                         ),
// //                       ),
// //                     ),
// //                 ],
// //               ),
// //             ],
// //             if (_siteImages.isNotEmpty ||
// //                 _existingSiteImageUrls.isNotEmpty) ...[
// //               SizedBox(height: responsive.getSpacing(12)),
// //               Wrap(
// //                 spacing: 12,
// //                 runSpacing: 12,
// //                 children: [
// //                   for (int i = 0; i < _existingSiteImageUrls.length; i++)
// //                     _buildSiteImageThumbnail(
// //                       responsive: responsive,
// //                       networkUrl: _existingSiteImageUrls[i],
// //                       index: i,
// //                       isExisting: true,
// //                       imageObject: {'url': _existingSiteImageUrls[i]},
// //                     ),
// //                   for (int i = 0; i < _siteImages.length; i++)
// //                     _buildSiteImageThumbnail(
// //                       responsive: responsive,
// //                       file: _siteImages[i],
// //                       index: i,
// //                       isExisting: false,
// //                       imageObject: {'url': 'file://${_siteImages[i].path}'},
// //                     ),
// //                 ],
// //               ),
// //             ],
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildSiteImageThumbnail({
// //     required ResponsiveHelper responsive,
// //     File? file,
// //     String? networkUrl,
// //     required int index,
// //     required bool isExisting,
// //     required Map<String, dynamic> imageObject,
// //   }) {
// //     final bool isSelected = _selectedImagesForCorrection.contains(imageObject);
// //     return GestureDetector(
// //       onTap: () {
// //         if (_correctionMode) {
// //           setState(() {
// //             if (isSelected) {
// //               _selectedImagesForCorrection.remove(imageObject);
// //             } else {
// //               _selectedImagesForCorrection.add(imageObject);
// //             }
// //           });
// //           return;
// //         }
// //         if (isExisting) {
// //           _viewNetworkImageGallery(_existingSiteImageUrls, index);
// //         } else {
// //           _viewFileImageGallery(_siteImages, index);
// //         }
// //       },
// //       child: SizedBox(
// //         width: 128,
// //         height: 128,
// //         child: Stack(
// //           children: [
// //             ClipRRect(
// //               borderRadius: BorderRadius.circular(10),
// //               child: isExisting
// //                   ? Image.network(
// //                       networkUrl!,
// //                       width: 128,
// //                       height: 128,
// //                       fit: BoxFit.cover,
// //                     )
// //                   : Image.file(
// //                       file!,
// //                       width: 128,
// //                       height: 128,
// //                       fit: BoxFit.cover,
// //                     ),
// //             ),
// //             if (isSelected)
// //               Positioned(
// //                 top: 6,
// //                 right: 6,
// //                 child: Container(
// //                   padding: const EdgeInsets.all(4),
// //                   decoration: const BoxDecoration(
// //                     color: Colors.white,
// //                     shape: BoxShape.circle,
// //                   ),
// //                   child: const Icon(Icons.check, color: Colors.green, size: 16),
// //                 ),
// //               ),
// //             if (!_correctionMode)
// //               Positioned(
// //                 top: 4,
// //                 right: 4,
// //                 child: GestureDetector(
// //                   onTap: () => isExisting
// //                       ? _removeExistingImage(index, false)
// //                       : _removeImage(index, false),
// //                   child: Container(
// //                     padding: const EdgeInsets.all(2),
// //                     decoration: const BoxDecoration(
// //                       color: Colors.red,
// //                       shape: BoxShape.circle,
// //                     ),
// //                     child: const Icon(
// //                       Icons.close,
// //                       size: 14,
// //                       color: Colors.white,
// //                     ),
// //                   ),
// //                 ),
// //               ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   // ============================================================
// //   // CORRECTION SECTION
// //   // ============================================================

// //   Widget _buildCorrectionSection(
// //     BuildContext context,
// //     ResponsiveHelper responsive,
// //   ) {
// //     if (widget.editingEvent == null) return const SizedBox.shrink();
// //     return Card(
// //       elevation: 2,
// //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
// //       child: Padding(
// //         padding: EdgeInsets.all(responsive.getSpacing(16)),
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             Text(
// //               'Correction Section',
// //               style: GoogleFonts.poppins(
// //                 fontSize: responsive.getFontSize(18),
// //                 fontWeight: FontWeight.bold,
// //                 color: const Color(0xFF1E3A8A),
// //               ),
// //             ),
// //             SizedBox(height: responsive.getSpacing(16)),
// //             if (_workComparions.isNotEmpty) ...[
// //               for (int compIdx = 0; compIdx < _workComparions.length; compIdx++)
// //                 _buildComparisonBlock(
// //                   context: context,
// //                   responsive: responsive,
// //                   comp: _workComparions[compIdx],
// //                   compIdx: compIdx,
// //                 ),
// //               Divider(color: Colors.grey[200]),
// //               SizedBox(height: responsive.getSpacing(12)),
// //               _buildSelectImageUploadBlock(
// //                 context: context,
// //                 responsive: responsive,
// //                 stageNumber: _workComparions.length + 1,
// //                 compId: null,
// //               ),
// //             ] else ...[
// //               _buildSelectImageUploadBlock(
// //                 context: context,
// //                 responsive: responsive,
// //                 stageNumber: 1,
// //                 compId: null,
// //               ),
// //             ],
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildComparisonBlock({
// //     required BuildContext context,
// //     required ResponsiveHelper responsive,
// //     required Map<String, dynamic> comp,
// //     required int compIdx,
// //   }) {
// //     final String compId = comp['_id'] ?? '';
// //     final List selectImages = comp['selectImage'] ?? [];
// //     final List correctedImages = comp['correctedImages'] ?? [];
// //     final bool isWide = responsive.screenWidth > 700;
// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         if (isWide)
// //           Row(
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             children: [
// //               Expanded(
// //                 child: _buildSelectImagesColumn(
// //                   responsive: responsive,
// //                   compIdx: compIdx,
// //                   compId: compId,
// //                   selectImages: selectImages,
// //                 ),
// //               ),
// //               SizedBox(width: responsive.getSpacing(24)),
// //               Expanded(
// //                 child: _buildRefactoredImagesColumn(
// //                   responsive: responsive,
// //                   compIdx: compIdx,
// //                   compId: compId,
// //                   correctedImages: correctedImages,
// //                 ),
// //               ),
// //             ],
// //           )
// //         else
// //           Column(
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             children: [
// //               _buildSelectImagesColumn(
// //                 responsive: responsive,
// //                 compIdx: compIdx,
// //                 compId: compId,
// //                 selectImages: selectImages,
// //               ),
// //               SizedBox(height: responsive.getSpacing(20)),
// //               _buildRefactoredImagesColumn(
// //                 responsive: responsive,
// //                 compIdx: compIdx,
// //                 compId: compId,
// //                 correctedImages: correctedImages,
// //               ),
// //             ],
// //           ),
// //         Divider(height: responsive.getSpacing(32), color: Colors.grey[200]),
// //       ],
// //     );
// //   }

// //   Widget _buildSelectImagesColumn({
// //     required ResponsiveHelper responsive,
// //     required int compIdx,
// //     required String compId,
// //     required List selectImages,
// //   }) {
// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         Text(
// //           'Upload Select Images (Stage ${compIdx + 1})',
// //           style: GoogleFonts.poppins(
// //             fontSize: responsive.getFontSize(13),
// //             fontWeight: FontWeight.w600,
// //           ),
// //         ),
// //         SizedBox(height: responsive.getSpacing(6)),
// //         _buildDashedFilePicker(
// //           responsive: responsive,
// //           onTap: () async {
// //             final result = await FilePicker.platform.pickFiles(
// //               type: FileType.image,
// //               allowMultiple: true,
// //             );
// //             if (result != null) {
// //               final files = result.paths.map((p) => File(p!)).toList();
// //               await _handleUploadSelectImgManually(files, compId);
// //             }
// //           },
// //         ),
// //         SizedBox(height: responsive.getSpacing(14)),
// //         Text(
// //           'Stage ${compIdx + 1}: Selected Images for Correction',
// //           style: GoogleFonts.poppins(
// //             fontSize: responsive.getFontSize(14),
// //             fontWeight: FontWeight.bold,
// //             color: const Color(0xFF1F2937),
// //           ),
// //         ),
// //         SizedBox(height: responsive.getSpacing(8)),
// //         if (selectImages.isEmpty)
// //           Text(
// //             'No selected images available for this comparison.',
// //             style: GoogleFonts.poppins(
// //               fontSize: responsive.getFontSize(12),
// //               color: Colors.grey[500],
// //             ),
// //           )
// //         else
// //           Wrap(
// //             spacing: 10,
// //             runSpacing: 10,
// //             children: selectImages.map<Widget>((img) {
// //               final String imgId = img['_id'] ?? '';
// //               final String url =
// //                   img['plannedImage']?['url'] ?? img['url'] ?? '';
// //               final String comment = img['comment'] ?? '';
// //               final bool isEditing = _editingCommentId == imgId;
// //               return SizedBox(
// //                 width: 130,
// //                 child: Column(
// //                   crossAxisAlignment: CrossAxisAlignment.start,
// //                   children: [
// //                     Stack(
// //                       children: [
// //                         ClipRRect(
// //                           borderRadius: const BorderRadius.vertical(
// //                             top: Radius.circular(8),
// //                           ),
// //                           child: Image.network(
// //                             url,
// //                             width: 130,
// //                             height: 110,
// //                             fit: BoxFit.cover,
// //                             errorBuilder: (_, __, ___) => Container(
// //                               width: 130,
// //                               height: 110,
// //                               color: Colors.grey[200],
// //                               child: const Icon(Icons.broken_image),
// //                             ),
// //                           ),
// //                         ),
// //                         Positioned(
// //                           top: 4,
// //                           right: 4,
// //                           child: GestureDetector(
// //                             onTap: () =>
// //                                 _handleDeleteSelectImage(compId, imgId),
// //                             child: Container(
// //                               padding: const EdgeInsets.all(2),
// //                               decoration: const BoxDecoration(
// //                                 color: Colors.red,
// //                                 shape: BoxShape.circle,
// //                               ),
// //                               child: const Icon(
// //                                 Icons.close,
// //                                 size: 14,
// //                                 color: Colors.white,
// //                               ),
// //                             ),
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                     Container(
// //                       width: 130,
// //                       decoration: BoxDecoration(
// //                         color: Colors.grey[50],
// //                         border: Border.all(color: Colors.grey[200]!),
// //                         borderRadius: const BorderRadius.vertical(
// //                           bottom: Radius.circular(8),
// //                         ),
// //                       ),
// //                       child: isEditing
// //                           ? TextField(
// //                               autofocus: true,
// //                               controller: TextEditingController(
// //                                 text: _tempComments[imgId] ?? comment,
// //                               ),
// //                               onChanged: (v) =>
// //                                   setState(() => _tempComments[imgId] = v),
// //                               onSubmitted: (v) => _handleUpdateComment(
// //                                 compId,
// //                                 imgId,
// //                                 _tempComments[imgId] ?? '',
// //                               ),
// //                               onEditingComplete: () => _handleUpdateComment(
// //                                 compId,
// //                                 imgId,
// //                                 _tempComments[imgId] ?? '',
// //                               ),
// //                               decoration: const InputDecoration(
// //                                 contentPadding: EdgeInsets.symmetric(
// //                                   horizontal: 8,
// //                                   vertical: 6,
// //                                 ),
// //                                 border: InputBorder.none,
// //                                 hintText: 'Add a comment',
// //                                 hintStyle: TextStyle(
// //                                   fontSize: 11,
// //                                   color: Colors.grey,
// //                                 ),
// //                               ),
// //                               style: const TextStyle(fontSize: 11),
// //                             )
// //                           : GestureDetector(
// //                               onTap: () => setState(() {
// //                                 _editingCommentId = imgId;
// //                                 _tempComments[imgId] = comment;
// //                               }),
// //                               child: Padding(
// //                                 padding: const EdgeInsets.symmetric(
// //                                   horizontal: 8,
// //                                   vertical: 6,
// //                                 ),
// //                                 child: Row(
// //                                   crossAxisAlignment: CrossAxisAlignment.start,
// //                                   children: [
// //                                     const Icon(
// //                                       Icons.chat_bubble_outline,
// //                                       size: 12,
// //                                       color: Colors.grey,
// //                                     ),
// //                                     const SizedBox(width: 4),
// //                                     Expanded(
// //                                       child: Text(
// //                                         comment.isEmpty
// //                                             ? 'Add a comment'
// //                                             : comment,
// //                                         style: TextStyle(
// //                                           fontSize: 11,
// //                                           fontStyle: comment.isEmpty
// //                                               ? FontStyle.italic
// //                                               : FontStyle.normal,
// //                                           color: comment.isEmpty
// //                                               ? Colors.grey
// //                                               : Colors.black87,
// //                                         ),
// //                                         maxLines: 3,
// //                                         overflow: TextOverflow.ellipsis,
// //                                       ),
// //                                     ),
// //                                   ],
// //                                 ),
// //                               ),
// //                             ),
// //                     ),
// //                   ],
// //                 ),
// //               );
// //             }).toList(),
// //           ),
// //       ],
// //     );
// //   }

// //   Widget _buildRefactoredImagesColumn({
// //     required ResponsiveHelper responsive,
// //     required int compIdx,
// //     required String compId,
// //     required List correctedImages,
// //   }) {
// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         Text(
// //           'Upload Refactored Images (Stage ${compIdx + 1})',
// //           style: TextStyle(
// //             fontSize: responsive.getFontSize(13),
// //             fontWeight: FontWeight.w600,
// //           ),
// //         ),
// //         SizedBox(height: responsive.getSpacing(6)),
// //         _buildDashedFilePicker(
// //           responsive: responsive,
// //           onTap: () async {
// //             final result = await FilePicker.platform.pickFiles(
// //               type: FileType.image,
// //               allowMultiple: true,
// //             );
// //             if (result != null) {
// //               final files = result.paths.map((p) => File(p!)).toList();
// //               await _handleUploadCorrected(files, compId);
// //             }
// //           },
// //         ),
// //         SizedBox(height: responsive.getSpacing(14)),
// //         Text(
// //           'Stage ${compIdx + 1}: Refactored Outputs',
// //           style: TextStyle(
// //             fontSize: responsive.getFontSize(14),
// //             fontWeight: FontWeight.bold,
// //             color: const Color(0xFF1F2937),
// //           ),
// //         ),
// //         SizedBox(height: responsive.getSpacing(8)),
// //         if (correctedImages.isEmpty)
// //           Text(
// //             'No refactored images uploaded yet.',
// //             style: TextStyle(
// //               fontSize: responsive.getFontSize(12),
// //               color: Colors.grey[500],
// //             ),
// //           )
// //         else
// //           Wrap(
// //             spacing: 10,
// //             runSpacing: 10,
// //             children: correctedImages.map<Widget>((img) {
// //               final String imgId = img['_id'] ?? '';
// //               final String url = img['url'] ?? '';
// //               return SizedBox(
// //                 width: 130,
// //                 height: 130,
// //                 child: Stack(
// //                   children: [
// //                     ClipRRect(
// //                       borderRadius: BorderRadius.circular(8),
// //                       child: Image.network(
// //                         url,
// //                         width: 130,
// //                         height: 130,
// //                         fit: BoxFit.cover,
// //                         errorBuilder: (_, __, ___) => Container(
// //                           width: 130,
// //                           height: 130,
// //                           color: Colors.grey[200],
// //                           child: const Icon(Icons.broken_image),
// //                         ),
// //                       ),
// //                     ),
// //                     Positioned(
// //                       top: 4,
// //                       right: 4,
// //                       child: GestureDetector(
// //                         onTap: () => _handleDeleteCorrected(compId, imgId),
// //                         child: Container(
// //                           padding: const EdgeInsets.all(2),
// //                           decoration: const BoxDecoration(
// //                             color: Colors.red,
// //                             shape: BoxShape.circle,
// //                           ),
// //                           child: const Icon(
// //                             Icons.close,
// //                             size: 14,
// //                             color: Colors.white,
// //                           ),
// //                         ),
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               );
// //             }).toList(),
// //           ),
// //       ],
// //     );
// //   }

// //   Widget _buildSelectImageUploadBlock({
// //     required BuildContext context,
// //     required ResponsiveHelper responsive,
// //     required int stageNumber,
// //     required String? compId,
// //   }) {
// //     return SizedBox(
// //       width: responsive.screenWidth > 700
// //           ? (responsive.screenWidth / 2) - 40
// //           : double.infinity,
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Text(
// //             'Upload Select Images (Stage $stageNumber)',
// //             style: TextStyle(
// //               fontSize: responsive.getFontSize(13),
// //               fontWeight: FontWeight.w600,
// //             ),
// //           ),
// //           SizedBox(height: responsive.getSpacing(6)),
// //           _buildDashedFilePicker(
// //             responsive: responsive,
// //             onTap: () async {
// //               final result = await FilePicker.platform.pickFiles(
// //                 type: FileType.image,
// //                 allowMultiple: true,
// //               );
// //               if (result != null) {
// //                 final files = result.paths.map((p) => File(p!)).toList();
// //                 await _handleUploadSelectImgManually(files, compId);
// //               }
// //             },
// //           ),
// //           SizedBox(height: responsive.getSpacing(14)),
// //           Text(
// //             'Stage $stageNumber: Select Outputs',
// //             style: TextStyle(
// //               fontSize: responsive.getFontSize(14),
// //               fontWeight: FontWeight.bold,
// //               color: const Color(0xFF1F2937),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildDashedFilePicker({
// //     required ResponsiveHelper responsive,
// //     required VoidCallback onTap,
// //     String? fileCountLabel,
// //   }) {
// //     return GestureDetector(
// //       onTap: onTap,
// //       child: Container(
// //         width: double.infinity,
// //         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
// //         decoration: BoxDecoration(
// //           color: Colors.white,
// //           borderRadius: BorderRadius.circular(8),
// //           border: Border.all(color: Colors.grey[400]!),
// //         ),
// //         child: Row(
// //           children: [
// //             Icon(Icons.attach_file, size: 16, color: Colors.grey[600]),
// //             const SizedBox(width: 6),
// //             Expanded(
// //               child: Text(
// //                 fileCountLabel ?? 'Choose Files   No file chosen',
// //                 style: TextStyle(
// //                   fontSize: responsive.getFontSize(12),
// //                   color: Colors.grey[600],
// //                 ),
// //                 overflow: TextOverflow.ellipsis,
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   // ============================================================
// //   // API HANDLERS
// //   // ============================================================

// //   Future<void> _handleUploadCorrection() async {
// //     if (_selectedImagesForCorrection.isEmpty) return;
// //     final scheduleId = widget.editingEvent?.scheduleId;
// //     if (scheduleId == null) {
// //       ToastHelper.showError('No schedule ID available');
// //       return;
// //     }
// //     try {
// //       final response = await WorkScheduleService.createCorrection(
// //         scheduleId: scheduleId,
// //         imageData: _selectedImagesForCorrection,
// //       );
// //       if (response.success && response.data != null) {
// //         final updatedComparisons =
// //             (response.data!['workComparison'] as List? ?? [])
// //                 .cast<Map<String, dynamic>>();
// //         setState(() {
// //           _workComparions = updatedComparisons;
// //           _selectedImagesForCorrection.clear();
// //           _correctionMode = false;
// //         });
// //         ToastHelper.showSuccess('Correction uploaded successfully');
// //       } else {
// //         ToastHelper.showError(
// //           response.message ?? 'Failed to upload correction',
// //         );
// //       }
// //     } catch (e) {
// //       ToastHelper.showError('Failed to upload correction');
// //     }
// //   }

// //   Future<void> _handleUploadSelectImgManually(
// //     List<File> files,
// //     String? compId,
// //   ) async {
// //     final scheduleId = widget.editingEvent?.scheduleId;
// //     if (scheduleId == null) {
// //       ToastHelper.showError('No schedule ID available');
// //       return;
// //     }
// //     if (compId == null || compId.isEmpty) {
// //       ToastHelper.showError('No comparison ID — upload a correction first');
// //       return;
// //     }
// //     try {
// //       final response = await WorkScheduleService.uploadSelectImageManually(
// //         scheduleId: scheduleId,
// //         comparisonId: compId,
// //         correctFiles: files,
// //       );
// //       if (response.success && response.data != null) {
// //         final updatedComparisons =
// //             (response.data!['workComparison'] as List? ?? [])
// //                 .cast<Map<String, dynamic>>();
// //         setState(() => _workComparions = updatedComparisons);
// //         ToastHelper.showSuccess('Images uploaded');
// //       } else {
// //         ToastHelper.showError(response.message ?? 'Failed to upload images');
// //       }
// //     } catch (e) {
// //       ToastHelper.showError('Failed to upload images');
// //     }
// //   }

// //   Future<void> _handleUploadCorrected(List<File> files, String compId) async {
// //     final scheduleId = widget.editingEvent?.scheduleId;
// //     if (scheduleId == null) {
// //       ToastHelper.showError('No schedule ID available');
// //       return;
// //     }
// //     try {
// //       final response = await WorkScheduleService.uploadCorrectedImage(
// //         scheduleId: scheduleId,
// //         comparisonId: compId,
// //         files: files,
// //       );
// //       if (response.success && response.data != null) {
// //         final updatedComparisons =
// //             (response.data!['workComparison'] as List? ?? [])
// //                 .cast<Map<String, dynamic>>();
// //         setState(() => _workComparions = updatedComparisons);
// //         ToastHelper.showSuccess('Refactored images uploaded');
// //       } else {
// //         ToastHelper.showError(
// //           response.message ?? 'Failed to upload refactored images',
// //         );
// //       }
// //     } catch (e) {
// //       ToastHelper.showError('Failed to upload refactored images');
// //     }
// //   }

// //   Future<void> _handleDeleteCorrected(String compId, String imageId) async {
// //     final scheduleId = widget.editingEvent?.scheduleId;
// //     if (scheduleId == null) {
// //       ToastHelper.showError('No schedule ID available');
// //       return;
// //     }
// //     try {
// //       final response = await WorkScheduleService.deleteCorrectedImage(
// //         scheduleId: scheduleId,
// //         comparisonId: compId,
// //         imageId: imageId,
// //       );
// //       if (response.success && response.data != null) {
// //         final updatedComparisons =
// //             (response.data!['workComparison'] as List? ?? [])
// //                 .cast<Map<String, dynamic>>();
// //         setState(() => _workComparions = updatedComparisons);
// //         ToastHelper.showSuccess('Image deleted');
// //       } else {
// //         ToastHelper.showError(response.message ?? 'Failed to delete image');
// //       }
// //     } catch (e) {
// //       ToastHelper.showError('Failed to delete image');
// //     }
// //   }

// //   Future<void> _handleDeleteSelectImage(String compId, String selectId) async {
// //     final scheduleId = widget.editingEvent?.scheduleId;
// //     if (scheduleId == null) {
// //       ToastHelper.showError('No schedule ID available');
// //       return;
// //     }
// //     try {
// //       final response = await WorkScheduleService.deleteSelectImage(
// //         scheduleId: scheduleId,
// //         comparisonId: compId,
// //         selectId: selectId,
// //       );
// //       if (response.success && response.data != null) {
// //         final updatedComparisons =
// //             (response.data!['workComparison'] as List? ?? [])
// //                 .cast<Map<String, dynamic>>();
// //         setState(() => _workComparions = updatedComparisons);
// //         ToastHelper.showSuccess('Image deleted');
// //       } else {
// //         ToastHelper.showError(response.message ?? 'Failed to delete image');
// //       }
// //     } catch (e) {
// //       ToastHelper.showError('Failed to delete image');
// //     }
// //   }

// //   Future<void> _handleUpdateComment(
// //     String compId,
// //     String imgId,
// //     String comment,
// //   ) async {
// //     final scheduleId = widget.editingEvent?.scheduleId;
// //     if (scheduleId == null) {
// //       ToastHelper.showError('No schedule ID available');
// //       return;
// //     }
// //     try {
// //       final response = await WorkScheduleService.updateSelectImageComment(
// //         scheduleId: scheduleId,
// //         comparisonId: compId,
// //         selectedImageId: imgId,
// //         comment: comment,
// //       );
// //       if (response.success && response.data != null) {
// //         final updatedComparisons =
// //             (response.data!['workComparison'] as List? ?? [])
// //                 .cast<Map<String, dynamic>>();
// //         setState(() {
// //           _workComparions = updatedComparisons;
// //           _editingCommentId = null;
// //         });
// //         ToastHelper.showSuccess('Comment updated');
// //       } else {
// //         ToastHelper.showError(response.message ?? 'Failed to update comment');
// //       }
// //     } catch (e) {
// //       ToastHelper.showError('Failed to update comment');
// //     }
// //   }

// //   // ============================================================
// //   // REMAINING WIDGET BUILDERS
// //   // ============================================================

// //   Widget _buildSectionHeader(BuildContext context, String title) {
// //     final responsive = ResponsiveHelper(context);
// //     return Padding(
// //       padding: EdgeInsets.only(bottom: responsive.getSpacing(12)),
// //       child: Text(
// //         title,
// //         style: TextStyle(
// //           fontSize: responsive.getFontSize(18),
// //           fontWeight: FontWeight.bold,
// //           color: const Color(0xFF1F2937),
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildProjectInfoFields(
// //     BuildContext context,
// //     ResponsiveHelper responsive,
// //   ) {
// //     final isWide = responsive.screenWidth > 600;
// //     return Card(
// //       elevation: 2,
// //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
// //       child: Padding(
// //         padding: EdgeInsets.all(responsive.getSpacing(16)),
// //         child: isWide
// //             ? Row(
// //                 crossAxisAlignment: CrossAxisAlignment.start,
// //                 children: [
// //                   Expanded(
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         const Text(
// //                           'Project Information',
// //                           style: TextStyle(
// //                             fontSize: 18,
// //                             fontWeight: FontWeight.bold,
// //                           ),
// //                         ),
// //                         const SizedBox(height: 16),
// //                         _buildInfoRow(
// //                           'Project Name',
// //                           _projectWork['projectName'] ?? 'N/A',
// //                           responsive,
// //                         ),
// //                         const SizedBox(height: 8),
// //                         _buildInfoRow(
// //                           'Location',
// //                           _projectWork['siteAddress']?.isNotEmpty == true
// //                               ? _projectWork['siteAddress']
// //                               : '',
// //                           responsive,
// //                         ),
// //                         const SizedBox(height: 8),
// //                         _buildInfoRow(
// //                           'Reference No.',
// //                           _projectWork['designReferenceId'] ?? 'N/A',
// //                           responsive,
// //                         ),
// //                         const SizedBox(height: 16),
// //                         const SizedBox(height: 8),
// //                         _buildInfoRow(
// //                           'Planned Start Date',
// //                           _plannedStartDate,
// //                           responsive,
// //                         ),
// //                       ],
// //                     ),
// //                   ),
// //                   SizedBox(width: responsive.getSpacing(24)),
// //                   Expanded(
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         Text(
// //                           'Assignment Details',
// //                           style: TextStyle(
// //                             fontSize: responsive.getFontSize(14),
// //                             fontWeight: FontWeight.bold,
// //                           ),
// //                         ),
// //                         SizedBox(height: responsive.getSpacing(12)),
// //                         _buildCarpenterDropdown(responsive),
// //                         SizedBox(height: responsive.getSpacing(12)),
// //                         _buildInfoRow(
// //                           'Supervisor Name',
// //                           _supervisorName,
// //                           responsive,
// //                         ),
// //                         SizedBox(height: responsive.getSpacing(12)),
// //                         _buildInfoRow(
// //                           'Planned Start Date',
// //                           _plannedStartDate,
// //                           responsive,
// //                         ),
// //                       ],
// //                     ),
// //                   ),
// //                 ],
// //               )
// //             : Column(
// //                 crossAxisAlignment: CrossAxisAlignment.start,
// //                 children: [
// //                   Text(
// //                     'Project Details',
// //                     style: TextStyle(
// //                       fontSize: responsive.getFontSize(14),
// //                       fontWeight: FontWeight.bold,
// //                     ),
// //                   ),
// //                   SizedBox(height: responsive.getSpacing(12)),
// //                   _buildInfoRow(
// //                     'Project Name',
// //                     _projectWork['projectName'] ?? 'N/A',
// //                     responsive,
// //                   ),
// //                   SizedBox(height: responsive.getSpacing(12)),
// //                   _buildInfoRow(
// //                     'Location',
// //                     _projectWork['siteAddress']?.isNotEmpty == true
// //                         ? _projectWork['siteAddress']
// //                         : '',
// //                     responsive,
// //                   ),
// //                   SizedBox(height: responsive.getSpacing(12)),
// //                   _buildInfoRow(
// //                     'Reference No.',
// //                     _projectWork['designReferenceId'] ?? 'N/A',
// //                     responsive,
// //                   ),
// //                   SizedBox(height: responsive.getSpacing(20)),
// //                   Text(
// //                     'Assignment Details',
// //                     style: TextStyle(
// //                       fontSize: responsive.getFontSize(14),
// //                       fontWeight: FontWeight.bold,
// //                     ),
// //                   ),
// //                   SizedBox(height: responsive.getSpacing(12)),
// //                   _buildCarpenterDropdown(responsive),
// //                   SizedBox(height: responsive.getSpacing(12)),
// //                   _buildInfoRow('Supervisor Name', _supervisorName, responsive),
// //                   SizedBox(height: responsive.getSpacing(12)),
// //                   _buildInfoRow(
// //                     'Planned Start Date',
// //                     _plannedStartDate,
// //                     responsive,
// //                   ),
// //                 ],
// //               ),
// //       ),
// //     );
// //   }

// //   Widget _buildCarpenterDropdown(ResponsiveHelper responsive) {
// //     final workerNames = _workers
// //         .map((w) => w['workerName'] ?? w['name'] ?? 'Unknown Worker')
// //         .toList()
// //         .cast<String>();
// //     if (workerNames.isEmpty) workerNames.add('No Workers Available');
// //     if (!workerNames.contains(_selectedCarpenter))
// //       _selectedCarpenter = workerNames.first;
// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         Text(
// //           'Assign Carpenter',
// //           style: TextStyle(
// //             fontSize: 12,
// //             color: Colors.grey[600],
// //             fontWeight: FontWeight.w500,
// //           ),
// //         ),
// //         const SizedBox(height: 4),
// //         DropdownButtonFormField<String>(
// //           value: _selectedCarpenter,
// //           decoration: InputDecoration(
// //             border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
// //             contentPadding: const EdgeInsets.symmetric(
// //               horizontal: 12,
// //               vertical: 8,
// //             ),
// //           ),
// //           items: workerNames
// //               .map((n) => DropdownMenuItem(value: n, child: Text(n)))
// //               .toList(),
// //           onChanged: (v) => setState(() => _selectedCarpenter = v!),
// //         ),
// //       ],
// //     );
// //   }

// //   Widget _buildInfoRow(
// //     String label,
// //     String value,
// //     ResponsiveHelper responsive,
// //   ) {
// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         Text(
// //           label,
// //           style: TextStyle(
// //             fontSize: responsive.getFontSize(12),
// //             color: Colors.grey[600],
// //             fontWeight: FontWeight.w500,
// //           ),
// //         ),
// //         SizedBox(height: responsive.getSpacing(4)),
// //         Text(
// //           value,
// //           style: TextStyle(
// //             fontSize: responsive.getFontSize(14),
// //             fontWeight: FontWeight.w600,
// //           ),
// //         ),
// //       ],
// //     );
// //   }

// //   Widget _buildWorkScheduleSection(
// //     BuildContext context,
// //     ResponsiveHelper responsive,
// //   ) {
// //     return Card(
// //       elevation: 2,
// //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
// //       child: Padding(
// //         padding: EdgeInsets.all(responsive.getSpacing(16)),
// //         child: Column(
// //           children: [
// //             Row(
// //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //               children: [
// //                 Text(
// //                   'Work Schedules',
// //                   style: TextStyle(
// //                     fontSize: responsive.getFontSize(16),
// //                     fontWeight: FontWeight.bold,
// //                   ),
// //                 ),
// //                 Row(
// //                   children: [
// //                     Container(
// //                       decoration: BoxDecoration(
// //                         gradient: _DS.primaryGradient,
// //                         borderRadius: BorderRadius.circular(12),
// //                       ),
// //                       child: ElevatedButton.icon(
// //                         onPressed: _showAddScheduleDialog,
// //                         icon: const Icon(Icons.add, color: Colors.white),
// //                         label: Text(
// //                           'Add Task',
// //                           style: GoogleFonts.poppins(
// //                             color: Colors.white,
// //                             fontWeight: FontWeight.w600,
// //                             fontSize: 13,
// //                           ),
// //                         ),
// //                         style: ElevatedButton.styleFrom(
// //                           backgroundColor: Colors.transparent, // IMPORTANT
// //                           shadowColor: Colors.transparent, // IMPORTANT
// //                           elevation: 0,
// //                           shape: RoundedRectangleBorder(
// //                             borderRadius: BorderRadius.circular(12),
// //                           ),
// //                           padding: const EdgeInsets.symmetric(
// //                             horizontal: 12,
// //                             vertical: 10,
// //                           ),
// //                         ),
// //                       ),
// //                     ),
// //                     SizedBox(width: responsive.getSpacing(8)),
// //                     OutlinedButton(
// //                       onPressed: () => setState(() => _schedules.clear()),
// //                       style: OutlinedButton.styleFrom(
// //                         side: const BorderSide(color: Colors.red),
// //                       ),
// //                       child: const Text(
// //                         'Clear',
// //                         style: TextStyle(color: Colors.red),
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ],
// //             ),
// //             SizedBox(height: responsive.getSpacing(16)),
// //             if (_schedules.isEmpty)
// //               Container(
// //                 padding: EdgeInsets.all(responsive.getSpacing(32)),
// //                 child: Column(
// //                   children: [
// //                     Icon(
// //                       Icons.schedule,
// //                       size: responsive.getIconSize(48),
// //                       color: Colors.grey,
// //                     ),
// //                     SizedBox(height: responsive.getSpacing(16)),
// //                     Text(
// //                       'No schedules added yet',
// //                       style: TextStyle(
// //                         color: Colors.grey,
// //                         fontSize: responsive.getFontSize(16),
// //                       ),
// //                     ),
// //                     SizedBox(height: responsive.getSpacing(8)),
// //                     Text(
// //                       'Click "Add Task" to create your first work schedule',
// //                       style: TextStyle(
// //                         color: Colors.grey,
// //                         fontSize: responsive.getFontSize(12),
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               )
// //             else
// //               Column(
// //                 children: _schedules
// //                     .map((s) => _buildScheduleCard(s, responsive))
// //                     .toList(),
// //               ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildScheduleCard(WorkEvent schedule, ResponsiveHelper responsive) {
// //     return Container(
// //       margin: EdgeInsets.only(bottom: responsive.getSpacing(12)),
// //       padding: EdgeInsets.all(responsive.getSpacing(16)),
// //       decoration: BoxDecoration(
// //         border: Border.all(color: Colors.grey[300]!),
// //         borderRadius: BorderRadius.circular(8),
// //         color: Colors.white,
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Row(
// //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //             children: [
// //               Expanded(
// //                 child: Text(
// //                   schedule.description,
// //                   style: TextStyle(
// //                     fontWeight: FontWeight.bold,
// //                     fontSize: responsive.getFontSize(14),
// //                   ),
// //                 ),
// //               ),
// //               Row(
// //                 mainAxisSize: MainAxisSize.min,
// //                 children: [
// //                   Container(
// //                     padding: const EdgeInsets.symmetric(
// //                       horizontal: 8,
// //                       vertical: 4,
// //                     ),
// //                     decoration: BoxDecoration(
// //                       color: const Color(0xFF4169E1),
// //                       borderRadius: BorderRadius.circular(12),
// //                     ),
// //                     child: Text(
// //                       schedule.status,
// //                       style: TextStyle(
// //                         color: Colors.white,
// //                         fontSize: responsive.getFontSize(10),
// //                       ),
// //                     ),
// //                   ),
// //                   IconButton(
// //                     onPressed: () => _deleteTask(schedule),
// //                     icon: const Icon(Icons.delete, color: Colors.red),
// //                   ),
// //                 ],
// //               ),
// //             ],
// //           ),
// //           SizedBox(height: responsive.getSpacing(8)),
// //           Text(
// //             'Room: ${schedule.unit}',
// //             style: TextStyle(
// //               fontSize: responsive.getFontSize(12),
// //               color: Colors.grey[600],
// //             ),
// //           ),
// //           Text(
// //             'Time: ${schedule.startTime} - ${schedule.endTime}',
// //             style: TextStyle(
// //               fontSize: responsive.getFontSize(12),
// //               color: Colors.grey[600],
// //             ),
// //           ),
// //           Text(
// //             'Materials: ${schedule.materials}',
// //             style: TextStyle(
// //               fontSize: responsive.getFontSize(12),
// //               color: Colors.grey[600],
// //             ),
// //           ),
// //           Text(
// //             'Manpower: ${schedule.manpower}',
// //             style: TextStyle(
// //               fontSize: responsive.getFontSize(12),
// //               color: Colors.grey[600],
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildImageUploadArea(
// //     BuildContext context,
// //     ResponsiveHelper responsive,
// //     String text,
// //     bool isDesign,
// //   ) {
// //     final List<File> newImages = isDesign ? _designImages : _siteImages;
// //     final List<String> existingImageUrls = isDesign
// //         ? _existingDesignImageUrls
// //         : _existingSiteImageUrls;
// //     final int totalImageCount = newImages.length + existingImageUrls.length;
// //     return Column(
// //       children: [
// //         Container(
// //           height: 120,
// //           decoration: BoxDecoration(
// //             border: Border.all(color: Colors.grey[300]!),
// //             borderRadius: BorderRadius.circular(8),
// //           ),
// //           child: Center(
// //             child: Column(
// //               mainAxisAlignment: MainAxisAlignment.center,
// //               mainAxisSize: MainAxisSize.min,
// //               children: [
// //                 Icon(
// //                   Icons.cloud_upload,
// //                   size: responsive.getIconSize(24),
// //                   color: Colors.grey,
// //                 ),
// //                 SizedBox(height: responsive.getSpacing(4)),
// //                 Flexible(
// //                   child: Text(
// //                     text,
// //                     style: TextStyle(
// //                       color: Colors.grey,
// //                       fontSize: responsive.getFontSize(12),
// //                     ),
// //                     textAlign: TextAlign.center,
// //                     maxLines: 2,
// //                     overflow: TextOverflow.ellipsis,
// //                   ),
// //                 ),
// //                 SizedBox(height: responsive.getSpacing(4)),
// //                 Container(
// //                   decoration: BoxDecoration(
// //                     gradient: _DS.primaryGradient,
// //                     borderRadius: BorderRadius.circular(10),
// //                   ),
// //                   child: ElevatedButton.icon(
// //                     onPressed: () => _pickImages(isDesign),
// //                     icon: const Icon(
// //                       Icons.folder_open,
// //                       size: 16,
// //                       color: Colors.white,
// //                     ),
// //                     label: Text(
// //                       'Browse',
// //                       style: GoogleFonts.poppins(
// //                         fontSize: 12,
// //                         color: Colors.white,
// //                         fontWeight: FontWeight.w500,
// //                       ),
// //                     ),
// //                     style: ElevatedButton.styleFrom(
// //                       backgroundColor: Colors.transparent, // IMPORTANT
// //                       shadowColor: Colors.transparent, // IMPORTANT
// //                       elevation: 0,
// //                       padding: const EdgeInsets.symmetric(
// //                         horizontal: 12,
// //                         vertical: 8,
// //                       ),
// //                       shape: RoundedRectangleBorder(
// //                         borderRadius: BorderRadius.circular(10),
// //                       ),
// //                     ),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ),
// //         if (totalImageCount > 0) ...[
// //           SizedBox(height: responsive.getSpacing(8)),
// //           SizedBox(
// //             height: 80,
// //             child: ListView.builder(
// //               scrollDirection: Axis.horizontal,
// //               itemCount: totalImageCount,
// //               itemBuilder: (context, index) {
// //                 if (index < existingImageUrls.length) {
// //                   return GestureDetector(
// //                     onTap: () =>
// //                         _viewNetworkImageGallery(existingImageUrls, index),
// //                     child: Container(
// //                       margin: const EdgeInsets.only(right: 8),
// //                       width: 80,
// //                       decoration: BoxDecoration(
// //                         borderRadius: BorderRadius.circular(8),
// //                         image: DecorationImage(
// //                           image: NetworkImage(existingImageUrls[index]),
// //                           fit: BoxFit.cover,
// //                         ),
// //                       ),
// //                       child: Stack(
// //                         children: [
// //                           Positioned(
// //                             top: 4,
// //                             right: 4,
// //                             child: GestureDetector(
// //                               onTap: () =>
// //                                   _removeExistingImage(index, isDesign),
// //                               child: Container(
// //                                 padding: const EdgeInsets.all(2),
// //                                 decoration: const BoxDecoration(
// //                                   color: Colors.red,
// //                                   shape: BoxShape.circle,
// //                                 ),
// //                                 child: const Icon(
// //                                   Icons.close,
// //                                   size: 16,
// //                                   color: Colors.white,
// //                                 ),
// //                               ),
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //                   );
// //                 } else {
// //                   final fileIndex = index - existingImageUrls.length;
// //                   return GestureDetector(
// //                     onTap: () => _viewFileImageGallery(newImages, fileIndex),
// //                     child: Container(
// //                       margin: const EdgeInsets.only(right: 8),
// //                       width: 80,
// //                       decoration: BoxDecoration(
// //                         borderRadius: BorderRadius.circular(8),
// //                         image: DecorationImage(
// //                           image: FileImage(newImages[fileIndex]),
// //                           fit: BoxFit.cover,
// //                         ),
// //                       ),
// //                       child: Stack(
// //                         children: [
// //                           Positioned(
// //                             top: 4,
// //                             right: 4,
// //                             child: GestureDetector(
// //                               onTap: () => _removeImage(fileIndex, isDesign),
// //                               child: Container(
// //                                 padding: const EdgeInsets.all(2),
// //                                 decoration: const BoxDecoration(
// //                                   color: Colors.red,
// //                                   shape: BoxShape.circle,
// //                                 ),
// //                                 child: const Icon(
// //                                   Icons.close,
// //                                   size: 16,
// //                                   color: Colors.white,
// //                                 ),
// //                               ),
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //                   );
// //                 }
// //               },
// //             ),
// //           ),
// //         ],
// //       ],
// //     );
// //   }

// //   Future<void> _pickImages(bool isDesign) async {
// //     final result = await FilePicker.platform.pickFiles(
// //       type: FileType.image,
// //       allowMultiple: true,
// //     );
// //     if (result != null) {
// //       setState(() {
// //         final newImages = result.paths.map((path) => File(path!)).toList();
// //         if (isDesign) {
// //           _designImages.addAll(newImages);
// //         } else {
// //           _siteImages.addAll(newImages);
// //         }
// //       });
// //     }
// //   }

// //   void _removeImage(int index, bool isDesign) => setState(() {
// //     if (isDesign) {
// //       _designImages.removeAt(index);
// //     } else {
// //       _siteImages.removeAt(index);
// //     }
// //   });
// //   void _removeExistingImage(int index, bool isDesign) => setState(() {
// //     if (isDesign) {
// //       _existingDesignImageUrls.removeAt(index);
// //     } else {
// //       _existingSiteImageUrls.removeAt(index);
// //     }
// //   });
// //   void _showImageGallery(List<File> images, int initialIndex) =>
// //       showImageGallery(context, images, initialIndex);
// //   void _viewNetworkImageGallery(List<String> imageUrls, int initialIndex) =>
// //       Navigator.push(
// //         context,
// //         MaterialPageRoute(
// //           builder: (context) => ImageGalleryViewer(
// //             imageUrls: imageUrls,
// //             initialIndex: initialIndex,
// //           ),
// //         ),
// //       );
// //   void _viewFileImageGallery(List<File> images, int initialIndex) {
// //     final fileUrls = images.map((file) => 'file://${file.path}').toList();
// //     Navigator.push(
// //       context,
// //       MaterialPageRoute(
// //         builder: (context) =>
// //             ImageGalleryViewer(imageUrls: fileUrls, initialIndex: initialIndex),
// //       ),
// //     );
// //   }

// //   Future<void> _pickPlannedImages() async {
// //     final result = await FilePicker.platform.pickFiles(
// //       type: FileType.image,
// //       allowMultiple: true,
// //     );
// //     if (result != null)
// //       setState(
// //         () => _plannedImages.addAll(result.paths.map((p) => File(p!)).toList()),
// //       );
// //   }

// //   Future<void> _pickActualImages() async {
// //     final result = await FilePicker.platform.pickFiles(
// //       type: FileType.image,
// //       allowMultiple: true,
// //     );
// //     if (result != null)
// //       setState(
// //         () => _actualImages.addAll(result.paths.map((p) => File(p!)).toList()),
// //       );
// //   }

// //   void _resetComparisonImages() => setState(() {
// //     _plannedImages.clear();
// //     _actualImages.clear();
// //   });

// //   Widget _buildSupervisorApprovalSection(ResponsiveHelper responsive) {
// //     const Color accentBlue = Color(0xFF5B8DEF);
// //     const Color softGreen = Color(0xFF77CBB9);
// //     const Color warningOrange = Color(0xFFFFB74D);
// //     const Color cardBackground = Colors.white;
// //     const Color borderColor = Color(0xFFE5E7EB);
// //     const Color textColor = Color(0xFF374151);
// //     final bool isWide = responsive.screenWidth > 700;

// //     return Card(
// //       color: cardBackground,
// //       elevation: 3,
// //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
// //       shadowColor: Colors.grey.withOpacity(0.15),
// //       child: Padding(
// //         padding: EdgeInsets.all(responsive.getSpacing(20)),
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             // ── Planned vs Actual
// //             Container(
// //               padding: EdgeInsets.all(responsive.getSpacing(16)),
// //               decoration: BoxDecoration(
// //                 color: Colors.grey[50],
// //                 borderRadius: BorderRadius.circular(12),
// //                 border: Border.all(color: borderColor),
// //               ),
// //               child: Column(
// //                 crossAxisAlignment: CrossAxisAlignment.start,
// //                 children: [
// //                   Text(
// //                     'Planned vs Actual — Image Comparison',
// //                     style: TextStyle(
// //                       fontSize: responsive.getFontSize(14),
// //                       fontWeight: FontWeight.w600,
// //                       color: textColor,
// //                     ),
// //                   ),
// //                   SizedBox(height: responsive.getSpacing(8)),
// //                   Wrap(
// //                     spacing: 4,
// //                     runSpacing: 4,
// //                     children: [
// //                       _sliderButton(
// //                         'Pick Planned',
// //                         accentBlue,
// //                         _pickPlannedImages,
// //                       ),
// //                       SizedBox(width: responsive.getSpacing(12)),
// //                       _sliderButton(
// //                         'Pick Actual',
// //                         accentBlue,
// //                         _pickActualImages,
// //                       ),
// //                       SizedBox(width: responsive.getSpacing(12)),
// //                       _sliderButton(
// //                         'Reset',
// //                         Colors.grey[600]!,
// //                         _resetComparisonImages,
// //                       ),
// //                     ],
// //                   ),
// //                   SizedBox(height: responsive.getSpacing(16)),
// //                   Container(
// //                     height: 200,
// //                     width: double.infinity,
// //                     decoration: BoxDecoration(
// //                       color: Colors.white,
// //                       borderRadius: BorderRadius.circular(10),
// //                       border: Border.all(color: borderColor),
// //                     ),
// //                     child: Center(
// //                       child: Column(
// //                         mainAxisAlignment: MainAxisAlignment.center,
// //                         children: [
// //                           Icon(
// //                             Icons.image_outlined,
// //                             size: responsive.getIconSize(40),
// //                             color: Colors.grey[400],
// //                           ),
// //                           const SizedBox(height: 8),
// //                           Text(
// //                             'Upload "Planned" and "Actual" images for visual comparison.',
// //                             textAlign: TextAlign.center,
// //                             style: TextStyle(
// //                               fontSize: responsive.getFontSize(13),
// //                               color: Colors.grey[600],
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //                   ),
// //                   if (_plannedImages.isNotEmpty ||
// //                       _actualImages.isNotEmpty) ...[
// //                     SizedBox(height: responsive.getSpacing(16)),
// //                     SizedBox(
// //                       height: 150,
// //                       child: Row(
// //                         children: [
// //                           if (_plannedImages.isNotEmpty)
// //                             Expanded(
// //                               child: Column(
// //                                 children: [
// //                                   const Text(
// //                                     'Planned',
// //                                     style: TextStyle(
// //                                       fontWeight: FontWeight.bold,
// //                                     ),
// //                                   ),
// //                                   const SizedBox(height: 8),
// //                                   Expanded(
// //                                     child: ListView.builder(
// //                                       scrollDirection: Axis.horizontal,
// //                                       itemCount: _plannedImages.length,
// //                                       itemBuilder: (context, index) =>
// //                                           GestureDetector(
// //                                             onTap: () => _showImageGallery(
// //                                               _plannedImages,
// //                                               index,
// //                                             ),
// //                                             child: Container(
// //                                               margin: const EdgeInsets.only(
// //                                                 right: 8,
// //                                               ),
// //                                               width: 100,
// //                                               decoration: BoxDecoration(
// //                                                 borderRadius:
// //                                                     BorderRadius.circular(8),
// //                                                 image: DecorationImage(
// //                                                   image: FileImage(
// //                                                     _plannedImages[index],
// //                                                   ),
// //                                                   fit: BoxFit.cover,
// //                                                 ),
// //                                               ),
// //                                             ),
// //                                           ),
// //                                     ),
// //                                   ),
// //                                 ],
// //                               ),
// //                             ),
// //                           if (_plannedImages.isNotEmpty &&
// //                               _actualImages.isNotEmpty)
// //                             const SizedBox(width: 16),
// //                           if (_actualImages.isNotEmpty)
// //                             Expanded(
// //                               child: Column(
// //                                 children: [
// //                                   const Text(
// //                                     'Actual',
// //                                     style: TextStyle(
// //                                       fontWeight: FontWeight.bold,
// //                                     ),
// //                                   ),
// //                                   const SizedBox(height: 8),
// //                                   Expanded(
// //                                     child: ListView.builder(
// //                                       scrollDirection: Axis.horizontal,
// //                                       itemCount: _actualImages.length,
// //                                       itemBuilder: (context, index) =>
// //                                           GestureDetector(
// //                                             onTap: () => _showImageGallery(
// //                                               _actualImages,
// //                                               index,
// //                                             ),
// //                                             child: Container(
// //                                               margin: const EdgeInsets.only(
// //                                                 right: 8,
// //                                               ),
// //                                               width: 100,
// //                                               decoration: BoxDecoration(
// //                                                 borderRadius:
// //                                                     BorderRadius.circular(8),
// //                                                 image: DecorationImage(
// //                                                   image: FileImage(
// //                                                     _actualImages[index],
// //                                                   ),
// //                                                   fit: BoxFit.cover,
// //                                                 ),
// //                                               ),
// //                                             ),
// //                                           ),
// //                                     ),
// //                                   ),
// //                                 ],
// //                               ),
// //                             ),
// //                         ],
// //                       ),
// //                     ),
// //                   ],
// //                   SizedBox(height: responsive.getSpacing(8)),
// //                   Center(
// //                     child: Text(
// //                       'Tip: Use the slider to visually compare differences.',
// //                       style: TextStyle(
// //                         fontSize: responsive.getFontSize(12),
// //                         color: Colors.grey[500],
// //                         fontStyle: FontStyle.italic,
// //                       ),
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //             SizedBox(height: responsive.getSpacing(20)),

// //             // ── Supervisor Approval heading (after planned vs actual)
// //             Text(
// //               'Supervisor Approval',
// //               style: TextStyle(
// //                 fontSize: responsive.getFontSize(18),
// //                 fontWeight: FontWeight.bold,
// //                 color: textColor,
// //               ),
// //             ),
// //             SizedBox(height: responsive.getSpacing(20)),

// //             Text(
// //               'Reviewer Details',
// //               style: TextStyle(
// //                 fontSize: responsive.getFontSize(16),
// //                 fontWeight: FontWeight.w600,
// //                 color: textColor,
// //               ),
// //             ),
// //             SizedBox(height: responsive.getSpacing(12)),
// //             isWide
// //                 ? Row(
// //                     children: [
// //                       Expanded(
// //                         child: _readonlyInput(
// //                           'Reviewer Name',
// //                           'Name of Reviewer',
// //                           responsive,
// //                         ),
// //                       ),
// //                       SizedBox(width: responsive.getSpacing(16)),
// //                       Expanded(
// //                         child: _buildDateTimeInput(
// //                           'Review Date & Time',
// //                           responsive,
// //                         ),
// //                       ),
// //                     ],
// //                   )
// //                 : Column(
// //                     children: [
// //                       _readonlyInput(
// //                         'Reviewer Name',
// //                         'Name of Reviewer',
// //                         responsive,
// //                       ),
// //                       SizedBox(height: responsive.getSpacing(12)),
// //                       _buildDateTimeInput('Review Date & Time', responsive),
// //                     ],
// //                   ),
// //             SizedBox(height: responsive.getSpacing(24)),

// //             Row(
// //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //               children: [
// //                 Text(
// //                   'Approval Actions',
// //                   style: TextStyle(
// //                     fontSize: responsive.getFontSize(16),
// //                     fontWeight: FontWeight.w600,
// //                     color: textColor,
// //                   ),
// //                 ),
// //                 Container(
// //                   padding: const EdgeInsets.symmetric(
// //                     horizontal: 12,
// //                     vertical: 4,
// //                   ),
// //                   decoration: BoxDecoration(
// //                     color: _getStatusColor(),
// //                     borderRadius: BorderRadius.circular(12),
// //                   ),
// //                   child: Text(
// //                     _approvalStatus,
// //                     style: TextStyle(
// //                       color: Colors.white,
// //                       fontSize: responsive.getFontSize(12),
// //                       fontWeight: FontWeight.bold,
// //                     ),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //             SizedBox(height: responsive.getSpacing(12)),
// //             Row(
// //               children: [
// //                 Expanded(
// //                   child: _approvalButton(
// //                     'Pending',
// //                     Colors.grey[200]!,
// //                     textColor,
// //                     'Pending',
// //                   ),
// //                 ),
// //                 SizedBox(width: responsive.getSpacing(8)),
// //                 Expanded(
// //                   child: _approvalButton(
// //                     'Approve',
// //                     softGreen,
// //                     Colors.white,
// //                     'Approved',
// //                   ),
// //                 ),
// //                 SizedBox(width: responsive.getSpacing(8)),
// //                 Expanded(
// //                   child: _outlineButton(
// //                     'Changes Required',
// //                     warningOrange,
// //                     'Changes Required',
// //                   ),
// //                 ),
// //               ],
// //             ),
// //             SizedBox(height: responsive.getSpacing(24)),

// //             Text(
// //               'Remarks/Observations',
// //               style: TextStyle(
// //                 fontSize: responsive.getFontSize(16),
// //                 fontWeight: FontWeight.w600,
// //                 color: textColor,
// //               ),
// //             ),
// //             SizedBox(height: responsive.getSpacing(12)),
// //             isWide
// //                 ? Row(
// //                     crossAxisAlignment: CrossAxisAlignment.start,
// //                     children: [
// //                       Expanded(child: _remarksField(responsive)),
// //                       SizedBox(width: responsive.getSpacing(16)),
// //                       Expanded(child: _gatekeepingDropdown(responsive)),
// //                     ],
// //                   )
// //                 : Column(
// //                     children: [
// //                       _remarksField(responsive),
// //                       SizedBox(height: responsive.getSpacing(16)),
// //                       _gatekeepingDropdown(responsive),
// //                     ],
// //                   ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _sliderButton(String text, Color color, VoidCallback onPressed) =>
// //       OutlinedButton(
// //         onPressed: onPressed,
// //         style: OutlinedButton.styleFrom(
// //           foregroundColor: color,
// //           side: BorderSide(color: color, width: 1),
// //           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
// //           padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
// //         ),
// //         child: Text(
// //           text,
// //           style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
// //         ),
// //       );

// //   Widget _readonlyInput(
// //     String label,
// //     String value,
// //     ResponsiveHelper responsive, {
// //     IconData? icon,
// //   }) {
// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         Text(
// //           label,
// //           style: TextStyle(
// //             fontWeight: FontWeight.w600,
// //             fontSize: responsive.getFontSize(13),
// //           ),
// //         ),
// //         SizedBox(height: responsive.getSpacing(4)),
// //         TextFormField(
// //           controller: _reviewerNameController,
// //           decoration: InputDecoration(
// //             border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
// //             filled: true,
// //             fillColor: Colors.white,
// //             hintText: value,
// //             suffixIcon: icon != null
// //                 ? Icon(icon, size: 18, color: Colors.grey[600])
// //                 : null,
// //           ),
// //           onChanged: (v) => setState(() => _supervisorName = v),
// //         ),
// //       ],
// //     );
// //   }

// //   Widget _buildDateTimeInput(String label, ResponsiveHelper responsive) {
// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         Text(
// //           label,
// //           style: TextStyle(
// //             fontWeight: FontWeight.w600,
// //             fontSize: responsive.getFontSize(13),
// //           ),
// //         ),
// //         SizedBox(height: responsive.getSpacing(4)),
// //         TextFormField(
// //           controller: _reviewDateController,
// //           readOnly: true,
// //           decoration: InputDecoration(
// //             border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
// //             filled: true,
// //             fillColor: Colors.white,
// //             suffixIcon: Icon(
// //               Icons.calendar_today,
// //               size: 18,
// //               color: Colors.grey[600],
// //             ),
// //           ),
// //           onTap: () async {
// //             final date = await showDatePicker(
// //               context: context,
// //               initialDate: _selectedReviewDate,
// //               firstDate: DateTime(2020),
// //               lastDate: DateTime(2030),
// //             );
// //             if (date != null) {
// //               final time = await showTimePicker(
// //                 context: context,
// //                 initialTime: TimeOfDay.fromDateTime(_selectedReviewDate),
// //               );
// //               if (time != null) {
// //                 setState(() {
// //                   _selectedReviewDate = DateTime(
// //                     date.year,
// //                     date.month,
// //                     date.day,
// //                     time.hour,
// //                     time.minute,
// //                   );
// //                   _reviewDateController.text =
// //                       '${date.day}-${date.month}-${date.year} ${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
// //                 });
// //               }
// //             }
// //           },
// //         ),
// //       ],
// //     );
// //   }

// //   Color _getStatusColor() {
// //     switch (_approvalStatus) {
// //       case 'Approved':
// //         return Colors.green;
// //       case 'Changes Required':
// //         return Colors.orange;
// //       default:
// //         return Colors.grey;
// //     }
// //   }

// //   Widget _approvalButton(
// //     String text,
// //     Color bgColor,
// //     Color textColor,
// //     String status,
// //   ) => ElevatedButton(
// //     onPressed: () => setState(() => _approvalStatus = status),
// //     style: ElevatedButton.styleFrom(
// //       backgroundColor: bgColor,
// //       foregroundColor: textColor,
// //       elevation: 0,
// //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
// //       padding: const EdgeInsets.symmetric(vertical: 12),
// //     ),
// //     child: Text(
// //       text,
// //       style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
// //     ),
// //   );

// //   Widget _outlineButton(String text, Color color, String status) =>
// //       OutlinedButton(
// //         onPressed: () => setState(() => _approvalStatus = status),
// //         style: OutlinedButton.styleFrom(
// //           side: BorderSide(color: color, width: 1.5),
// //           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
// //           padding: const EdgeInsets.symmetric(vertical: 12),
// //         ),
// //         child: Text(
// //           text,
// //           style: TextStyle(
// //             color: color,
// //             fontWeight: FontWeight.bold,
// //             fontSize: 11,
// //           ),
// //         ),
// //       );

// //   Widget _remarksField(ResponsiveHelper responsive) {
// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         Text(
// //           'Remarks / Observations',
// //           style: TextStyle(
// //             fontWeight: FontWeight.w600,
// //             fontSize: responsive.getFontSize(13),
// //           ),
// //         ),
// //         SizedBox(height: responsive.getSpacing(6)),
// //         TextFormField(
// //           maxLines: 4,
// //           decoration: const InputDecoration(
// //             border: OutlineInputBorder(),
// //             filled: true,
// //             fillColor: Colors.white,
// //             hintText: 'Note deviations, rework, or confirmation remarks...',
// //           ),
// //         ),
// //       ],
// //     );
// //   }

// //   Widget _gatekeepingDropdown(ResponsiveHelper responsive) {
// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         Text(
// //           'Gatekeeping (Workflow Interlock)',
// //           style: TextStyle(
// //             fontWeight: FontWeight.w600,
// //             fontSize: responsive.getFontSize(13),
// //           ),
// //         ),
// //         SizedBox(height: responsive.getSpacing(6)),
// //         DropdownButtonFormField<String>(
// //           value: 'BLOCK - Supervisor Watch',
// //           decoration: InputDecoration(
// //             border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
// //             filled: true,
// //             fillColor: Colors.white,
// //           ),
// //           items: const [
// //             DropdownMenuItem(
// //               value: 'BLOCK - Supervisor Watch',
// //               child: Text(
// //                 'BLOCK to start work with Supervisor Watch',
// //                 style: TextStyle(fontSize: 12),
// //               ),
// //             ),
// //             DropdownMenuItem(
// //               value: 'ALLOW - Material Arrival',
// //               child: Text(
// //                 'ALLOW to start work with Supervisor Watch',
// //                 style: TextStyle(fontSize: 12),
// //               ),
// //             ),
// //           ],
// //           onChanged: (_) {},
// //         ),
// //         SizedBox(height: responsive.getSpacing(6)),
// //         Text(
// //           'Prevents workflow progress until supervisor approval is received.',
// //           style: TextStyle(
// //             fontSize: responsive.getFontSize(8),
// //             color: Colors.grey[600],
// //             fontStyle: FontStyle.italic,
// //           ),
// //         ),
// //       ],
// //     );
// //   }
// // }

// // /// --------------------
// // /// AddScheduleDialog
// // /// --------------------
// // class AddScheduleDialog extends StatefulWidget {
// //   const AddScheduleDialog({Key? key}) : super(key: key);
// //   @override
// //   State<AddScheduleDialog> createState() => _AddScheduleDialogState();
// // }

// // class _AddScheduleDialogState extends State<AddScheduleDialog> {
// //   final _formKey = GlobalKey<FormState>();
// //   final _dateController = TextEditingController();
// //   final _unitController = TextEditingController();
// //   final _descriptionController = TextEditingController();
// //   final _materialsController = TextEditingController();
// //   final _manpowerController = TextEditingController();
// //   TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
// //   TimeOfDay _endTime = const TimeOfDay(hour: 17, minute: 0);
// //   String _status = 'planned';
// //   DateTime _selectedDate = DateTime.now();

// //   @override
// //   void initState() {
// //     super.initState();
// //     _dateController.text =
// //         '${_selectedDate.day}-${_selectedDate.month}-${_selectedDate.year}';
// //   }

// //   @override
// //   void dispose() {
// //     _dateController.dispose();
// //     _unitController.dispose();
// //     _descriptionController.dispose();
// //     _materialsController.dispose();
// //     _manpowerController.dispose();
// //     super.dispose();
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     final responsive = ResponsiveHelper(context);
// //     const royalBlue = Color(0xFF4169E1);
// //     return Dialog(
// //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
// //       child: Container(
// //         padding: EdgeInsets.all(responsive.getSpacing(16)),
// //         width: responsive.screenWidth * 0.9,
// //         constraints: BoxConstraints(
// //           maxHeight: MediaQuery.of(context).size.height * 0.8,
// //         ),
// //         child: SingleChildScrollView(
// //           child: Form(
// //             key: _formKey,
// //             child: Column(
// //               mainAxisSize: MainAxisSize.min,
// //               children: [
// //                 Text(
// //                   'Daily Work Schedule',
// //                   style: TextStyle(
// //                     fontSize: responsive.getFontSize(18),
// //                     fontWeight: FontWeight.bold,
// //                   ),
// //                 ),
// //                 SizedBox(height: responsive.getSpacing(16)),
// //                 TextFormField(
// //                   controller: _dateController,
// //                   readOnly: true,
// //                   decoration: const InputDecoration(
// //                     labelText: 'DATE (dd-mm-yyyy)',
// //                     suffixIcon: Icon(Icons.calendar_today),
// //                   ),
// //                   onTap: () async {
// //                     final date = await showDatePicker(
// //                       context: context,
// //                       initialDate: _selectedDate,
// //                       firstDate: DateTime(2020),
// //                       lastDate: DateTime(2030),
// //                     );
// //                     if (date != null)
// //                       setState(() {
// //                         _selectedDate = date;
// //                         _dateController.text =
// //                             '${date.day}-${date.month}-${date.year}';
// //                       });
// //                   },
// //                 ),
// //                 SizedBox(height: responsive.getSpacing(12)),
// //                 TextFormField(
// //                   controller: _unitController,
// //                   decoration: const InputDecoration(labelText: 'ROOM / UNIT'),
// //                   validator: (v) => v!.isEmpty ? 'Required' : null,
// //                 ),
// //                 SizedBox(height: responsive.getSpacing(12)),
// //                 TextFormField(
// //                   controller: _descriptionController,
// //                   decoration: const InputDecoration(
// //                     labelText: 'WORK DESCRIPTION',
// //                   ),
// //                   validator: (v) => v!.isEmpty ? 'Required' : null,
// //                 ),
// //                 SizedBox(height: responsive.getSpacing(12)),
// //                 Row(
// //                   children: [
// //                     Expanded(
// //                       child: TextFormField(
// //                         readOnly: true,
// //                         controller: TextEditingController(
// //                           text: _startTime.format(context),
// //                         ),
// //                         decoration: const InputDecoration(
// //                           labelText: 'START',
// //                           suffixIcon: Icon(Icons.access_time),
// //                         ),
// //                         onTap: () async {
// //                           final t = await showTimePicker(
// //                             context: context,
// //                             initialTime: _startTime,
// //                           );
// //                           if (t != null) setState(() => _startTime = t);
// //                         },
// //                       ),
// //                     ),
// //                     SizedBox(width: responsive.getSpacing(12)),
// //                     Expanded(
// //                       child: TextFormField(
// //                         readOnly: true,
// //                         controller: TextEditingController(
// //                           text: _endTime.format(context),
// //                         ),
// //                         decoration: const InputDecoration(
// //                           labelText: 'END',
// //                           suffixIcon: Icon(Icons.access_time),
// //                         ),
// //                         onTap: () async {
// //                           final t = await showTimePicker(
// //                             context: context,
// //                             initialTime: _endTime,
// //                           );
// //                           if (t != null) setState(() => _endTime = t);
// //                         },
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //                 SizedBox(height: responsive.getSpacing(12)),
// //                 Row(
// //                   children: [
// //                     Expanded(
// //                       child: TextFormField(
// //                         controller: _materialsController,
// //                         decoration: const InputDecoration(
// //                           labelText: 'MATERIALS NEEDED',
// //                         ),
// //                       ),
// //                     ),
// //                     SizedBox(width: responsive.getSpacing(12)),
// //                     Expanded(
// //                       child: TextFormField(
// //                         controller: _manpowerController,
// //                         decoration: const InputDecoration(
// //                           labelText: 'MANPOWER',
// //                         ),
// //                         keyboardType: TextInputType.number,
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //                 SizedBox(height: responsive.getSpacing(16)),
// //                 DropdownButtonFormField<String>(
// //                   value: _status,
// //                   items: const [
// //                     DropdownMenuItem(value: 'planned', child: Text('Planned')),
// //                     DropdownMenuItem(
// //                       value: 'in-progress',
// //                       child: Text('In Progress'),
// //                     ),
// //                     DropdownMenuItem(
// //                       value: 'completed',
// //                       child: Text('Completed'),
// //                     ),
// //                   ],
// //                   onChanged: (v) => setState(() => _status = v!),
// //                   decoration: const InputDecoration(labelText: 'STATUS'),
// //                 ),
// //                 SizedBox(height: responsive.getSpacing(24)),
// //                 Row(
// //                   children: [
// //                     Expanded(
// //                       child: OutlinedButton(
// //                         onPressed: () => Navigator.pop(context),
// //                         child: const Text('Cancel'),
// //                       ),
// //                     ),
// //                     SizedBox(width: responsive.getSpacing(12)),
// //                     Expanded(
// //                       child: ElevatedButton(
// //                         onPressed: () {
// //                           if (_formKey.currentState!.validate()) {
// //                             Navigator.pop(
// //                               context,
// //                               WorkEvent(
// //                                 id: DateTime.now().millisecondsSinceEpoch
// //                                     .toString(),
// //                                 date: _dateController.text,
// //                                 unit: _unitController.text,
// //                                 description: _descriptionController.text,
// //                                 startTime: _startTime.format(context),
// //                                 endTime: _endTime.format(context),
// //                                 materials: _materialsController.text,
// //                                 manpower: _manpowerController.text,
// //                                 status: _status,
// //                               ),
// //                             );
// //                           }
// //                         },
// //                         style: ElevatedButton.styleFrom(
// //                           backgroundColor: royalBlue,
// //                         ),
// //                         child: const Text(
// //                           'Add Task',
// //                           style: TextStyle(color: Colors.white),
// //                         ),
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }
// import 'package:flutter/material.dart';
// import 'package:file_picker/file_picker.dart';
// import 'dart:io';

// import 'package:vertical_living/models/project.dart';
// import 'package:vertical_living/models/work_event.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/views/common/image_gallery_page.dart';
// import 'package:vertical_living/widgets/universal_image_gallery.dart';
// import 'package:vertical_living/services/work/work_report_service.dart';
// import 'package:vertical_living/services/work/work_schedule_apis.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';
// import 'package:vertical_living/services/core/user_service.dart';
// import 'package:dio/dio.dart';

// import '../../widgets/image_gallery_viewer.dart';
// import 'package:google_fonts/google_fonts.dart';

// // ─── Design System ────────────────────────────────────────────────────────────
// class _DS {
//   static const Color gradStart = Color(0xFF5B89FF);
//   static const Color gradEnd = Color(0xFFA4B9FF);

//   static const LinearGradient primaryGradient = LinearGradient(
//     colors: [gradStart, gradEnd],
//     begin: Alignment.topCenter,
//     end: Alignment.bottomCenter,
//   );

//   static const Color bg = Color(0xFFF1F5FF);
//   static const Color card = Colors.white;
//   static const Color textPrimary = Color(0xFF343D49);
//   static const Color textSecondary = Color(0xFF64748B);

//   static BoxShadow get shadow => BoxShadow(
//     color: gradStart.withOpacity(0.15),
//     blurRadius: 12,
//     offset: const Offset(0, 4),
//   );
// }

// /// Reusable gradient button widget used everywhere
// Widget _gradientBtn({
//   required String label,
//   required VoidCallback? onTap,
//   IconData? icon,
//   double height = 44,
//   double? width,
//   double fontSize = 13,
//   EdgeInsets? padding,
// }) {
//   return GestureDetector(
//     onTap: onTap,
//     child: AnimatedOpacity(
//       opacity: onTap == null ? 0.5 : 1.0,
//       duration: const Duration(milliseconds: 150),
//       child: Container(
//         height: height,
//         width: width,
//         padding:
//             padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
//         decoration: BoxDecoration(
//           gradient: onTap == null
//               ? const LinearGradient(
//                   colors: [Color(0xFFCBD5E1), Color(0xFFCBD5E1)],
//                 )
//               : _DS.primaryGradient,
//           borderRadius: BorderRadius.circular(12),
//           boxShadow: onTap == null
//               ? []
//               : [
//                   BoxShadow(
//                     color: _DS.gradStart.withOpacity(0.25),
//                     blurRadius: 8,
//                     offset: const Offset(0, 3),
//                   ),
//                 ],
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             if (icon != null) ...[
//               Icon(icon, color: Colors.white, size: fontSize + 2),
//               const SizedBox(width: 6),
//             ],
//             Text(
//               label,
//               style: GoogleFonts.poppins(
//                 fontSize: fontSize,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.white,
//               ),
//             ),
//           ],
//         ),
//       ),
//     ),
//   );
// }

// /// Outlined variant that uses gradient border + gradient text
// Widget _gradientOutlineBtn({
//   required String label,
//   required VoidCallback? onTap,
//   IconData? icon,
//   double height = 44,
//   double fontSize = 13,
// }) {
//   return GestureDetector(
//     onTap: onTap,
//     child: Container(
//       height: height,
//       padding: const EdgeInsets.symmetric(horizontal: 16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: _DS.gradStart, width: 1.5),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           if (icon != null) ...[
//             ShaderMask(
//               shaderCallback: (b) => _DS.primaryGradient.createShader(b),
//               child: Icon(icon, color: Colors.white, size: fontSize + 2),
//             ),
//             const SizedBox(width: 6),
//           ],
//           ShaderMask(
//             shaderCallback: (b) => _DS.primaryGradient.createShader(b),
//             child: Text(
//               label,
//               style: GoogleFonts.poppins(
//                 fontSize: fontSize,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.white,
//               ),
//             ),
//           ),
//         ],
//       ),
//     ),
//   );
// }

// // ─────────────────────────────────────────────────────────────────────────────

// class AddEventsPage extends StatefulWidget {
//   final DateTime? selectedDate;
//   final WorkEvent? editingEvent;
//   final Project? project;
//   final String? selectedStaff;

//   const AddEventsPage({
//     Key? key,
//     this.selectedDate,
//     this.editingEvent,
//     this.project,
//     this.selectedStaff,
//   }) : super(key: key);

//   @override
//   State<AddEventsPage> createState() => _AddEventsPageState();
// }

// class _AddEventsPageState extends State<AddEventsPage> {
//   final List<WorkEvent> _schedules = [];
//   bool _requestSupervisorApproval = false;
//   final _reviewDateController = TextEditingController();
//   final _reviewerNameController = TextEditingController();
//   DateTime _selectedReviewDate = DateTime.now();
//   String _selectedCarpenter = 'Assign Worker';
//   String _supervisorName = '';
//   String _plannedStartDate = 'Loading';
//   List<File> _designImages = [];
//   List<File> _siteImages = [];
//   List<File> _plannedImages = [];
//   List<File> _actualImages = [];
//   List<String> _existingDesignImageUrls = [];
//   List<String> _existingSiteImageUrls = [];

//   bool _correctionMode = false;
//   List<Map<String, dynamic>> _selectedImagesForCorrection = [];
//   List<Map<String, dynamic>> _workComparions = [];
//   String? _editingCommentId;
//   Map<String, String> _tempComments = {};

//   bool _isLoading = true;
//   List<Map<String, dynamic>> _workers = [];
//   Map<String, dynamic> _projectWork = {};
//   Map<String, dynamic> _projectDetails = {};
//   String _approvalStatus = 'Pending';

//   @override
//   void initState() {
//     super.initState();
//     _reviewDateController.text =
//         '${_selectedReviewDate.day}-${_selectedReviewDate.month}-${_selectedReviewDate.year} '
//         '${_selectedReviewDate.hour.toString().padLeft(2, '0')}:${_selectedReviewDate.minute.toString().padLeft(2, '0')}';
//     if (widget.editingEvent != null) _loadAllDailyTasksForSchedule();
//     _loadInitialData();
//   }

//   Future<void> _loadAllDailyTasksForSchedule() async {
//     if (widget.editingEvent?.scheduleId == null) {
//       _schedules.add(widget.editingEvent!);
//       return;
//     }
//     try {
//       final response = await WorkScheduleService.getDailySchedule(
//         widget.project!.id,
//       );
//       if (response.success && response.data != null) {
//         final responseData = response.data! as Map<String, dynamic>;
//         final scheduleList = responseData['data'] as List? ?? [];
//         for (var schedule in scheduleList) {
//           if (schedule['_id'] == widget.editingEvent!.scheduleId) {
//             final designPlanImages =
//                 schedule['designPlanImages'] as List? ?? [];
//             final siteImages = schedule['siteImages'] as List? ?? [];
//             setState(() {
//               _existingDesignImageUrls = designPlanImages
//                   .map((img) => img['url']?.toString() ?? '')
//                   .where((url) => url.isNotEmpty)
//                   .toList();
//               _existingSiteImageUrls = siteImages
//                   .map((img) => img['url']?.toString() ?? '')
//                   .where((url) => url.isNotEmpty)
//                   .toList();
//               _workComparions = (schedule['workComparison'] as List? ?? [])
//                   .cast<Map<String, dynamic>>();
//             });
//             final dailyTasks = schedule['dailyTasks'] as List? ?? [];
//             for (var task in dailyTasks) {
//               _schedules.add(
//                 WorkEvent(
//                   id:
//                       task['_id'] ??
//                       DateTime.now().millisecondsSinceEpoch.toString(),
//                   description:
//                       task['workDescription'] ??
//                       'Work description not Provided',
//                   unit: task['room'] ?? 'General',
//                   materials:
//                       (task['materialsNeeded'] as List?)?.join(', ') ?? 'N/A',
//                   startTime: task['startTime'] ?? '09:00',
//                   endTime: task['endTime'] ?? '17:00',
//                   manpower: task['manpower']?.toString() ?? '1',
//                   status: task['status'] ?? 'planned',
//                   date: task['datePlanned'] ?? DateTime.now().toIso8601String(),
//                   scheduleId: schedule['_id'],
//                 ),
//               );
//             }
//             break;
//           }
//         }
//       }
//     } catch (e) {
//       _schedules.add(widget.editingEvent!);
//     }
//   }

//   Future<void> _loadInitialData() async {
//     if (widget.project?.id == null) {
//       setState(() => _isLoading = false);
//       return;
//     }
//     try {
//       final currentUserName = await UserService.getCurrentUserName();
//       if (currentUserName != null && currentUserName.isNotEmpty) {
//         _supervisorName = currentUserName;
//         _reviewerNameController.text = currentUserName;
//       }
//       final futures = await Future.wait([
//         WorkScheduleService.getProjectWork(widget.project!.id),
//         WorkScheduleService.getWorkers(
//           widget.project!.organizationId ?? widget.project!.id,
//         ),
//         WorkScheduleService.getProjectDetails(widget.project!.id),
//       ]);
//       setState(() {
//         if (futures[0].success && futures[0].data != null) {
//           final d = futures[0].data! as Map<String, dynamic>;
//           _projectWork = d['data'] ?? d;
//         }
//         if (futures[1].success && futures[1].data != null) {
//           _workers = futures[1].data! as List<Map<String, dynamic>>;
//         } else {
//           _workers = [
//             {
//               'workerName': widget.project?.name ?? 'Project Worker',
//               '_id': 'default',
//             },
//           ];
//         }
//         if (futures[2].success && futures[2].data != null) {
//           final d = futures[2].data! as Map<String, dynamic>;
//           _projectDetails = d['data'] ?? d;
//           if (_projectDetails['createdAt'] != null) {
//             try {
//               final c = DateTime.parse(_projectDetails['createdAt']);
//               _plannedStartDate = '${c.day}-${c.month}-${c.year}';
//             } catch (_) {
//               _plannedStartDate = DateTime.now().toString().split(' ')[0];
//             }
//           } else {
//             _plannedStartDate = DateTime.now().toString().split(' ')[0];
//           }
//         } else {
//           _plannedStartDate = DateTime.now().toString().split(' ')[0];
//         }
//         if (_workers.isNotEmpty) {
//           final fw = _workers.first;
//           _selectedCarpenter =
//               fw['workerName'] ?? fw['name'] ?? 'Unknown Worker';
//         } else {
//           _selectedCarpenter = 'No Workers Available';
//         }
//         _isLoading = false;
//       });
//     } catch (_) {
//       setState(() => _isLoading = false);
//     }
//   }

//   @override
//   void dispose() {
//     _reviewDateController.dispose();
//     _reviewerNameController.dispose();
//     super.dispose();
//   }

//   Future<void> _generatePdf() async {
//     if (widget.project?.id == null || widget.project!.id.isEmpty) {
//       ToastHelper.showError('No project selected for PDF generation');
//       return;
//     }
//     try {
//       final response = await WorkScheduleService.generatePdf(
//         projectId: widget.project!.id,
//         scheduleId: widget.editingEvent?.scheduleId,
//         data: {},
//       );
//       if (response.success) {
//         ToastHelper.showSuccess('PDF generated successfully!');
//       } else {
//         ToastHelper.showError('PDF generation failed: ${response.message}');
//       }
//     } catch (e) {
//       ToastHelper.showError('PDF generation failed: $e');
//     }
//   }

//   Future<void> _saveWorkTask() async {
//     if (widget.project?.id == null) {
//       ToastHelper.showError('No project selected');
//       return;
//     }
//     if (_schedules.isEmpty) {
//       ToastHelper.showError('Please add at least one task');
//       return;
//     }
//     final currentUserId = await UserService.getCurrentUserId();
//     try {
//       if (widget.editingEvent != null) {
//         final dailyTasksData = _schedules.map((s) {
//           String? correctDate;
//           if (widget.selectedDate != null)
//             correctDate = widget.selectedDate!.toIso8601String();
//           final taskData = s.toJson();
//           if (s.id.length != 24 ||
//               !RegExp(r'^[0-9a-fA-F]{24}$').hasMatch(s.id)) {
//             taskData.remove('_id');
//           } else {
//             taskData['_id'] = s.id;
//           }
//           if (correctDate != null) {
//             taskData['datePlanned'] = correctDate;
//           } else if (taskData['datePlanned'] == null) {
//             taskData['datePlanned'] = DateTime.now().toIso8601String();
//           } else {
//             final ed = taskData['datePlanned'].toString();
//             if (!ed.contains('T') || !ed.contains('Z')) {
//               try {
//                 taskData['datePlanned'] = DateTime.parse(ed).toIso8601String();
//               } catch (_) {
//                 taskData['datePlanned'] = DateTime.now().toIso8601String();
//               }
//             }
//           }
//           return taskData;
//         }).toList();

//         final projectAssigneeData = {
//           'projectName': _projectWork['projectName'] ?? 'hall',
//           'siteAddress': _projectWork['siteAddress'] ?? '',
//           'designReferenceId':
//               _projectWork['designReferenceId'] ?? 'hal-work-2',
//           'carpenterName': null,
//           'carpenterUIName': _selectedCarpenter,
//           'supervisorName': _supervisorName.isNotEmpty
//               ? _supervisorName
//               : 'kavya',
//           'plannedStartDate':
//               widget.selectedDate?.toIso8601String() ??
//               DateTime.now().toIso8601String(),
//         };
//         final supervisorCheckData = {
//           'reviewerName': _supervisorName.isNotEmpty
//               ? _supervisorName
//               : 'kavya',
//           'reviewerId': currentUserId,
//           'reviewDateTime': DateTime.now().toIso8601String().replaceAll(
//             '.000Z',
//             '',
//           ),
//           'status': _approvalStatus.toLowerCase() == 'approved'
//               ? 'approved'
//               : _approvalStatus.toLowerCase() == 'changes required'
//               ? 'needs_changes'
//               : 'pending',
//           'remarks': '',
//           'gatekeeping': 'allow_with_watch',
//         };

//         final response = await WorkScheduleService.updateEvent(
//           projectId: widget.project!.id,
//           taskId: widget.editingEvent!.scheduleId ?? widget.editingEvent!.id,
//           projectAssignee: projectAssigneeData,
//           supervisorCheck: supervisorCheckData,
//           dailyTasks: dailyTasksData,
//           siteImages: _siteImages,
//           designPlanImages: _designImages,
//         );

//         if (response.success) {
//           ToastHelper.showSuccess('Task updated successfully');
//           if (mounted) Navigator.of(context).pop(true);
//         } else if (response.statusCode == 404) {
//           final createResponse = await WorkScheduleService.createDailySchedule(
//             projectId: widget.project!.id,
//             projectAssignee: projectAssigneeData,
//             supervisorCheck: supervisorCheckData,
//             dailyTasks: dailyTasksData,
//             siteImages: _siteImages,
//             designPlanImages: _designImages,
//           );
//           if (createResponse.success) {
//             ToastHelper.showSuccess('Task created successfully (fallback)');
//             if (mounted) Navigator.of(context).pop(true);
//           } else {
//             ToastHelper.showError(
//               'Failed to create task: ${createResponse.message}',
//             );
//           }
//         } else {
//           ToastHelper.showError('Failed to update task: ${response.message}');
//         }
//       } else {
//         final dailyTasksData = _schedules.map((s) {
//           String? correctDate;
//           if (widget.selectedDate != null)
//             correctDate = widget.selectedDate!.toIso8601String();
//           final taskData = s.toJson();
//           taskData.remove('_id');
//           if (correctDate != null) {
//             taskData['datePlanned'] = correctDate;
//           } else if (taskData['datePlanned'] == null) {
//             taskData['datePlanned'] = DateTime.now().toIso8601String();
//           } else {
//             final ed = taskData['datePlanned'].toString();
//             if (!ed.contains('T') || !ed.contains('Z')) {
//               try {
//                 taskData['datePlanned'] = DateTime.parse(ed).toIso8601String();
//               } catch (_) {
//                 taskData['datePlanned'] = DateTime.now().toIso8601String();
//               }
//             }
//           }
//           return taskData;
//         }).toList();

//         String? carpenterObjectId;
//         for (final worker in _workers) {
//           if (worker['workerName'] == _selectedCarpenter) {
//             carpenterObjectId = worker['_id'];
//             break;
//           }
//         }

//         final projectAssigneeData = {
//           'projectName': _projectWork['projectName'] ?? 'hall',
//           'siteAddress': _projectWork['siteAddress'] ?? '',
//           'designReferenceId':
//               _projectWork['designReferenceId'] ?? 'hal-work-1',
//           'carpenterName': carpenterObjectId ?? _workers.first['_id'],
//           'supervisorName': _supervisorName.isNotEmpty
//               ? _supervisorName
//               : 'kavya',
//           'plannedStartDate':
//               widget.selectedDate?.toIso8601String() ??
//               DateTime.now().toIso8601String(),
//         };
//         final supervisorCheckData = {
//           'reviewerName': _supervisorName.isNotEmpty
//               ? _supervisorName
//               : 'kavya',
//           'reviewerId': currentUserId,
//           'reviewDateTime': DateTime.now().toIso8601String(),
//           'status': _approvalStatus.toLowerCase().replaceAll(' ', '_'),
//           'remarks': '',
//           'gatekeeping': _approvalStatus.toLowerCase() == 'pending'
//               ? 'block'
//               : 'allow_with_watch',
//         };

//         final response = await WorkScheduleService.createDailySchedule(
//           projectId: widget.project!.id,
//           projectAssignee: projectAssigneeData,
//           supervisorCheck: supervisorCheckData,
//           dailyTasks: dailyTasksData,
//           siteImages: _siteImages,
//           designPlanImages: _designImages,
//         );

//         if (response.success) {
//           ToastHelper.showSuccess('Work task saved successfully');
//           if (mounted) Navigator.of(context).pop(true);
//         } else {
//           ToastHelper.showError(
//             'Failed to save work task: ${response.message}',
//           );
//         }
//       }
//     } catch (e) {
//       final errorMessage = e is DioException
//           ? ApiService.getDetailedErrorMessage(e)
//           : (e.toString().contains('Exception: ')
//                 ? e.toString().replaceFirst('Exception: ', '')
//                 : 'Error saving work task. Please try again.');
//       ToastHelper.showError(errorMessage);
//     }
//   }

//   Future<void> _deleteTask(WorkEvent task) async {
//     if (task.scheduleId != null && task.id.length == 24) {
//       try {
//         final response = await WorkScheduleService.deleteDailyTask(
//           task.scheduleId!,
//           task.id,
//         );
//         if (response.success) {
//           setState(() => _schedules.remove(task));
//           ToastHelper.showSuccess('Task deleted successfully');
//         } else {
//           ToastHelper.showError('Failed to delete task');
//         }
//       } catch (_) {
//         ToastHelper.showError('Error deleting task');
//       }
//     } else {
//       setState(() => _schedules.remove(task));
//     }
//   }

//   Future<void> _showAddScheduleDialog() async {
//     final newSchedule = await showDialog<WorkEvent>(
//       context: context,
//       builder: (context) => const AddScheduleDialog(),
//     );
//     if (newSchedule != null) setState(() => _schedules.add(newSchedule));
//   }

//   // ═══════════════════════════════════════════════════════════════════════════
//   //  BUILD
//   // ═══════════════════════════════════════════════════════════════════════════

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);

//     if (_isLoading) {
//       return Scaffold(
//         backgroundColor: _DS.bg,
//         appBar: _buildAppBar(responsive),
//         body: const Center(
//           child: CircularProgressIndicator(color: _DS.gradStart),
//         ),
//       );
//     }

//     return Scaffold(
//       backgroundColor: _DS.bg,
//       appBar: _buildAppBar(responsive),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: responsive.getAdaptivePadding(),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _sectionTitle('Project Info'),
//               _card(_buildProjectInfoFields(context, responsive)),
//               const SizedBox(height: 20),
//               _sectionTitle('Daily Work Schedule'),
//               _card(_buildWorkScheduleSection(context, responsive)),
//               const SizedBox(height: 20),
//               _sectionTitle('Design Images'),
//               _card(
//                 _buildImageUploadArea(
//                   context,
//                   responsive,
//                   'Upload design images',
//                   true,
//                 ),
//               ),
//               const SizedBox(height: 20),
//               _card(_buildSiteImagesSection(context, responsive)),
//               const SizedBox(height: 20),
//               _card(_buildCorrectionSection(context, responsive)),
//               const SizedBox(height: 20),
//               _card(_buildSupervisorApprovalSection(responsive)),
//               const SizedBox(height: 30),
//               _bottomButtons(responsive),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   // ── AppBar ─────────────────────────────────────────────────────────────────

//   PreferredSizeWidget _buildAppBar(ResponsiveHelper responsive) {
//     return AppBar(
//       elevation: 0,
//       backgroundColor: Colors.transparent,
//       flexibleSpace: Container(
//         decoration: const BoxDecoration(gradient: _DS.primaryGradient),
//       ),
//       title: Text(
//         'Add Events',
//         style: GoogleFonts.poppins(
//           fontWeight: FontWeight.w600,
//           fontSize: responsive.getFontSize(18),
//           color: Colors.white,
//         ),
//       ),
//       actions: widget.editingEvent != null
//           ? [
//               IconButton(
//                 onPressed: _generatePdf,
//                 icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
//               ),
//             ]
//           : null,
//     );
//   }

//   // ── Helpers ────────────────────────────────────────────────────────────────

//   Widget _card(Widget child) => Container(
//     padding: const EdgeInsets.all(16),
//     decoration: BoxDecoration(
//       color: _DS.card,
//       borderRadius: BorderRadius.circular(16),
//       boxShadow: [_DS.shadow],
//     ),
//     child: child,
//   );

//   Widget _sectionTitle(String title) => Padding(
//     padding: const EdgeInsets.only(bottom: 10),
//     child: Text(
//       title,
//       style: GoogleFonts.poppins(
//         fontSize: 16,
//         fontWeight: FontWeight.w600,
//         color: _DS.textPrimary,
//       ),
//     ),
//   );

//   Widget _bottomButtons(ResponsiveHelper responsive) => Row(
//     children: [
//       Expanded(
//         child: _gradientOutlineBtn(
//           label: 'Cancel',
//           onTap: () => Navigator.pop(context),
//           height: 48,
//         ),
//       ),
//       const SizedBox(width: 12),
//       Expanded(
//         child: _gradientBtn(
//           label: widget.editingEvent != null ? 'Update Event' : 'Save Event',
//           onTap: () async => await _saveWorkTask(),
//           height: 48,
//           fontSize: 14,
//         ),
//       ),
//     ],
//   );

//   // ═══════════════════════════════════════════════════════════════════════════
//   //  PROJECT INFO
//   // ═══════════════════════════════════════════════════════════════════════════

//   Widget _buildProjectInfoFields(
//     BuildContext context,
//     ResponsiveHelper responsive,
//   ) {
//     final isWide = responsive.screenWidth > 600;
//     return isWide
//         ? Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Project Information',
//                       style: GoogleFonts.poppins(
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                         color: _DS.textPrimary,
//                       ),
//                     ),
//                     const SizedBox(height: 16),
//                     _buildInfoRow(
//                       'Project Name',
//                       _projectWork['projectName'] ?? 'N/A',
//                       responsive,
//                     ),
//                     const SizedBox(height: 8),
//                     _buildInfoRow(
//                       'Location',
//                       _projectWork['siteAddress']?.isNotEmpty == true
//                           ? _projectWork['siteAddress']
//                           : '',
//                       responsive,
//                     ),
//                     const SizedBox(height: 8),
//                     _buildInfoRow(
//                       'Reference No.',
//                       _projectWork['designReferenceId'] ?? 'N/A',
//                       responsive,
//                     ),
//                     const SizedBox(height: 8),
//                     _buildInfoRow(
//                       'Planned Start Date',
//                       _plannedStartDate,
//                       responsive,
//                     ),
//                   ],
//                 ),
//               ),
//               SizedBox(width: responsive.getSpacing(24)),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Assignment Details',
//                       style: GoogleFonts.poppins(
//                         fontSize: 14,
//                         fontWeight: FontWeight.bold,
//                         color: _DS.textPrimary,
//                       ),
//                     ),
//                     SizedBox(height: responsive.getSpacing(12)),
//                     _buildCarpenterDropdown(responsive),
//                     SizedBox(height: responsive.getSpacing(12)),
//                     _buildInfoRow(
//                       'Supervisor Name',
//                       _supervisorName,
//                       responsive,
//                     ),
//                     SizedBox(height: responsive.getSpacing(12)),
//                     _buildInfoRow(
//                       'Planned Start Date',
//                       _plannedStartDate,
//                       responsive,
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           )
//         : Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 'Project Details',
//                 style: GoogleFonts.poppins(
//                   fontSize: 14,
//                   fontWeight: FontWeight.bold,
//                   color: _DS.textPrimary,
//                 ),
//               ),
//               SizedBox(height: responsive.getSpacing(12)),
//               _buildInfoRow(
//                 'Project Name',
//                 _projectWork['projectName'] ?? 'N/A',
//                 responsive,
//               ),
//               SizedBox(height: responsive.getSpacing(12)),
//               _buildInfoRow(
//                 'Location',
//                 _projectWork['siteAddress']?.isNotEmpty == true
//                     ? _projectWork['siteAddress']
//                     : '',
//                 responsive,
//               ),
//               SizedBox(height: responsive.getSpacing(12)),
//               _buildInfoRow(
//                 'Reference No.',
//                 _projectWork['designReferenceId'] ?? 'N/A',
//                 responsive,
//               ),
//               SizedBox(height: responsive.getSpacing(20)),
//               Text(
//                 'Assignment Details',
//                 style: GoogleFonts.poppins(
//                   fontSize: 14,
//                   fontWeight: FontWeight.bold,
//                   color: _DS.textPrimary,
//                 ),
//               ),
//               SizedBox(height: responsive.getSpacing(12)),
//               _buildCarpenterDropdown(responsive),
//               SizedBox(height: responsive.getSpacing(12)),
//               _buildInfoRow('Supervisor Name', _supervisorName, responsive),
//               SizedBox(height: responsive.getSpacing(12)),
//               _buildInfoRow(
//                 'Planned Start Date',
//                 _plannedStartDate,
//                 responsive,
//               ),
//             ],
//           );
//   }

//   Widget _buildCarpenterDropdown(ResponsiveHelper responsive) {
//     final workerNames = _workers
//         .map((w) => w['workerName'] ?? w['name'] ?? 'Unknown Worker')
//         .toList()
//         .cast<String>();
//     if (workerNames.isEmpty) workerNames.add('No Workers Available');
//     if (!workerNames.contains(_selectedCarpenter))
//       _selectedCarpenter = workerNames.first;
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Assign Carpenter',
//           style: GoogleFonts.poppins(
//             fontSize: 12,
//             color: _DS.textSecondary,
//             fontWeight: FontWeight.w500,
//           ),
//         ),
//         const SizedBox(height: 4),
//         DropdownButtonFormField<String>(
//           value: _selectedCarpenter,
//           decoration: InputDecoration(
//             border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//             contentPadding: const EdgeInsets.symmetric(
//               horizontal: 12,
//               vertical: 8,
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: const BorderSide(color: _DS.gradStart, width: 1.5),
//             ),
//           ),
//           items: workerNames
//               .map((n) => DropdownMenuItem(value: n, child: Text(n)))
//               .toList(),
//           onChanged: (v) => setState(() => _selectedCarpenter = v!),
//         ),
//       ],
//     );
//   }

//   Widget _buildInfoRow(
//     String label,
//     String value,
//     ResponsiveHelper responsive,
//   ) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: GoogleFonts.poppins(
//             fontSize: responsive.getFontSize(12),
//             color: _DS.textSecondary,
//             fontWeight: FontWeight.w500,
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(4)),
//         Text(
//           value,
//           style: GoogleFonts.poppins(
//             fontSize: responsive.getFontSize(14),
//             fontWeight: FontWeight.w600,
//             color: _DS.textPrimary,
//           ),
//         ),
//       ],
//     );
//   }

//   // ═══════════════════════════════════════════════════════════════════════════
//   //  WORK SCHEDULE SECTION
//   // ═══════════════════════════════════════════════════════════════════════════

//   Widget _buildWorkScheduleSection(
//     BuildContext context,
//     ResponsiveHelper responsive,
//   ) {
//     return Column(
//       children: [
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Text(
//               'Work Schedules',
//               style: GoogleFonts.poppins(
//                 fontSize: responsive.getFontSize(16),
//                 fontWeight: FontWeight.bold,
//                 color: _DS.textPrimary,
//               ),
//             ),
//             Row(
//               children: [
//                 _gradientBtn(
//                   label: 'Add Task',
//                   icon: Icons.add,
//                   onTap: _showAddScheduleDialog,
//                   height: 38,
//                   fontSize: 12,
//                 ),
//                 SizedBox(width: responsive.getSpacing(8)),
//                 // Clear — red tinted gradient
//                 GestureDetector(
//                   onTap: () => setState(() => _schedules.clear()),
//                   child: Container(
//                     height: 38,
//                     padding: const EdgeInsets.symmetric(horizontal: 12),
//                     decoration: BoxDecoration(
//                       gradient: const LinearGradient(
//                         colors: [Color(0xFFFF6B6B), Color(0xFFFF9A9A)],
//                         begin: Alignment.topCenter,
//                         end: Alignment.bottomCenter,
//                       ),
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: Center(
//                       child: Text(
//                         'Clear',
//                         style: GoogleFonts.poppins(
//                           fontSize: 12,
//                           fontWeight: FontWeight.w600,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//         SizedBox(height: responsive.getSpacing(16)),
//         if (_schedules.isEmpty)
//           Container(
//             padding: EdgeInsets.all(responsive.getSpacing(32)),
//             child: Column(
//               children: [
//                 Icon(
//                   Icons.schedule,
//                   size: responsive.getIconSize(48),
//                   color: _DS.gradEnd,
//                 ),
//                 SizedBox(height: responsive.getSpacing(16)),
//                 Text(
//                   'No schedules added yet',
//                   style: GoogleFonts.poppins(
//                     color: _DS.textSecondary,
//                     fontSize: responsive.getFontSize(15),
//                   ),
//                 ),
//                 SizedBox(height: responsive.getSpacing(8)),
//                 Text(
//                   'Click "Add Task" to create your first work schedule',
//                   style: GoogleFonts.poppins(
//                     color: _DS.textSecondary,
//                     fontSize: responsive.getFontSize(12),
//                   ),
//                 ),
//               ],
//             ),
//           )
//         else
//           Column(
//             children: _schedules
//                 .map((s) => _buildScheduleCard(s, responsive))
//                 .toList(),
//           ),
//       ],
//     );
//   }

//   Widget _buildScheduleCard(WorkEvent schedule, ResponsiveHelper responsive) {
//     return Container(
//       margin: EdgeInsets.only(bottom: responsive.getSpacing(12)),
//       padding: EdgeInsets.all(responsive.getSpacing(16)),
//       decoration: BoxDecoration(
//         color: const Color(0xFFF8FAFF),
//         border: Border.all(color: _DS.gradStart.withOpacity(0.2)),
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Expanded(
//                 child: Text(
//                   schedule.description,
//                   style: GoogleFonts.poppins(
//                     fontWeight: FontWeight.bold,
//                     fontSize: responsive.getFontSize(14),
//                     color: _DS.textPrimary,
//                   ),
//                 ),
//               ),
//               Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 10,
//                       vertical: 4,
//                     ),
//                     decoration: BoxDecoration(
//                       gradient: _DS.primaryGradient,
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: Text(
//                       schedule.status,
//                       style: GoogleFonts.poppins(
//                         color: Colors.white,
//                         fontSize: responsive.getFontSize(10),
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ),
//                   // Delete icon — red gradient circle
//                   GestureDetector(
//                     onTap: () => _deleteTask(schedule),
//                     child: Container(
//                       margin: const EdgeInsets.only(left: 6),
//                       width: 32,
//                       height: 32,
//                       decoration: BoxDecoration(
//                         gradient: const LinearGradient(
//                           colors: [Color(0xFFFF6B6B), Color(0xFFFF9A9A)],
//                           begin: Alignment.topCenter,
//                           end: Alignment.bottomCenter,
//                         ),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: const Center(
//                         child: Icon(
//                           Icons.delete,
//                           color: Colors.white,
//                           size: 16,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//           SizedBox(height: responsive.getSpacing(8)),
//           Text(
//             'Room: ${schedule.unit}',
//             style: GoogleFonts.poppins(
//               fontSize: responsive.getFontSize(12),
//               color: _DS.textSecondary,
//             ),
//           ),
//           Text(
//             'Time: ${schedule.startTime} - ${schedule.endTime}',
//             style: GoogleFonts.poppins(
//               fontSize: responsive.getFontSize(12),
//               color: _DS.textSecondary,
//             ),
//           ),
//           Text(
//             'Materials: ${schedule.materials}',
//             style: GoogleFonts.poppins(
//               fontSize: responsive.getFontSize(12),
//               color: _DS.textSecondary,
//             ),
//           ),
//           Text(
//             'Manpower: ${schedule.manpower}',
//             style: GoogleFonts.poppins(
//               fontSize: responsive.getFontSize(12),
//               color: _DS.textSecondary,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ═══════════════════════════════════════════════════════════════════════════
//   //  IMAGE UPLOAD AREA (Design images)
//   // ═══════════════════════════════════════════════════════════════════════════

//   Widget _buildImageUploadArea(
//     BuildContext context,
//     ResponsiveHelper responsive,
//     String text,
//     bool isDesign,
//   ) {
//     final List<File> newImages = isDesign ? _designImages : _siteImages;
//     final List<String> existingImageUrls = isDesign
//         ? _existingDesignImageUrls
//         : _existingSiteImageUrls;
//     final int total = newImages.length + existingImageUrls.length;

//     return Column(
//       children: [
//         GestureDetector(
//           onTap: () => _pickImages(isDesign),
//           child: Container(
//             height: 120,
//             decoration: BoxDecoration(
//               color: const Color(0xFFF8FAFF),
//               border: Border.all(color: _DS.gradStart.withOpacity(0.3)),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   ShaderMask(
//                     shaderCallback: (b) => _DS.primaryGradient.createShader(b),
//                     child: Icon(
//                       Icons.cloud_upload,
//                       size: responsive.getIconSize(28),
//                       color: Colors.white,
//                     ),
//                   ),
//                   SizedBox(height: responsive.getSpacing(6)),
//                   Text(
//                     text,
//                     style: GoogleFonts.poppins(
//                       color: _DS.textSecondary,
//                       fontSize: responsive.getFontSize(12),
//                     ),
//                   ),
//                   SizedBox(height: responsive.getSpacing(8)),
//                   _gradientBtn(
//                     label: 'Browse',
//                     icon: Icons.folder_open,
//                     onTap: () => _pickImages(isDesign),
//                     height: 36,
//                     fontSize: 12,
//                     padding: const EdgeInsets.symmetric(horizontal: 14),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//         if (total > 0) ...[
//           SizedBox(height: responsive.getSpacing(8)),
//           SizedBox(
//             height: 80,
//             child: ListView.builder(
//               scrollDirection: Axis.horizontal,
//               itemCount: total,
//               itemBuilder: (context, index) {
//                 if (index < existingImageUrls.length) {
//                   return GestureDetector(
//                     onTap: () =>
//                         _viewNetworkImageGallery(existingImageUrls, index),
//                     child: Container(
//                       margin: const EdgeInsets.only(right: 8),
//                       width: 80,
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(8),
//                         image: DecorationImage(
//                           image: NetworkImage(existingImageUrls[index]),
//                           fit: BoxFit.cover,
//                         ),
//                       ),
//                       child: Stack(
//                         children: [
//                           Positioned(
//                             top: 4,
//                             right: 4,
//                             child: GestureDetector(
//                               onTap: () =>
//                                   _removeExistingImage(index, isDesign),
//                               child: _closeBtn(),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 } else {
//                   final fi = index - existingImageUrls.length;
//                   return GestureDetector(
//                     onTap: () => _viewFileImageGallery(newImages, fi),
//                     child: Container(
//                       margin: const EdgeInsets.only(right: 8),
//                       width: 80,
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(8),
//                         image: DecorationImage(
//                           image: FileImage(newImages[fi]),
//                           fit: BoxFit.cover,
//                         ),
//                       ),
//                       child: Stack(
//                         children: [
//                           Positioned(
//                             top: 4,
//                             right: 4,
//                             child: GestureDetector(
//                               onTap: () => _removeImage(fi, isDesign),
//                               child: _closeBtn(),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 }
//               },
//             ),
//           ),
//         ],
//       ],
//     );
//   }

//   Widget _closeBtn() => Container(
//     padding: const EdgeInsets.all(2),
//     decoration: const BoxDecoration(
//       gradient: LinearGradient(
//         colors: [Color(0xFFFF6B6B), Color(0xFFFF9A9A)],
//         begin: Alignment.topCenter,
//         end: Alignment.bottomCenter,
//       ),
//       shape: BoxShape.circle,
//     ),
//     child: const Icon(Icons.close, size: 14, color: Colors.white),
//   );

//   // ═══════════════════════════════════════════════════════════════════════════
//   //  SITE IMAGES SECTION
//   // ═══════════════════════════════════════════════════════════════════════════

//   Widget _buildSiteImagesSection(
//     BuildContext context,
//     ResponsiveHelper responsive,
//   ) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             Expanded(
//               child: Text(
//                 'Site / Actual Images — for Visual Confirmation',
//                 style: GoogleFonts.poppins(
//                   fontSize: responsive.getFontSize(15),
//                   fontWeight: FontWeight.bold,
//                   color: _DS.textPrimary,
//                 ),
//               ),
//             ),
//             const SizedBox(width: 8),
//             _gradientBtn(
//               label: 'Upload',
//               icon: Icons.upload,
//               onTap: () => _pickImages(false),
//               height: 36,
//               fontSize: 11,
//               padding: const EdgeInsets.symmetric(horizontal: 10),
//             ),
//           ],
//         ),
//         SizedBox(height: responsive.getSpacing(12)),
//         GestureDetector(
//           onTap: () => _pickImages(false),
//           child: Container(
//             width: double.infinity,
//             padding: EdgeInsets.all(responsive.getSpacing(28)),
//             decoration: BoxDecoration(
//               color: const Color(0xFFF8FAFF),
//               border: Border.all(color: _DS.gradStart.withOpacity(0.3)),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 ShaderMask(
//                   shaderCallback: (b) => _DS.primaryGradient.createShader(b),
//                   child: Icon(
//                     Icons.add_photo_alternate,
//                     size: 32,
//                     color: Colors.white,
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 Text(
//                   'Drag & drop site/progress images here or',
//                   style: GoogleFonts.poppins(
//                     fontSize: responsive.getFontSize(13),
//                     color: _DS.textSecondary,
//                   ),
//                   textAlign: TextAlign.center,
//                 ),
//                 SizedBox(height: responsive.getSpacing(10)),
//                 _gradientBtn(
//                   label: 'Browse',
//                   onTap: () => _pickImages(false),
//                   height: 36,
//                   fontSize: 12,
//                   padding: const EdgeInsets.symmetric(horizontal: 16),
//                 ),
//                 SizedBox(height: responsive.getSpacing(6)),
//                 Text(
//                   'Tip: Upload clear, well-lit photos with unit labels in frame',
//                   style: GoogleFonts.poppins(
//                     fontSize: responsive.getFontSize(11),
//                     color: _DS.textSecondary.withOpacity(0.7),
//                   ),
//                   textAlign: TextAlign.center,
//                 ),
//               ],
//             ),
//           ),
//         ),
//         if (widget.editingEvent != null) ...[
//           SizedBox(height: responsive.getSpacing(12)),
//           Row(
//             children: [
//               // Checkbox row
//               Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Transform.scale(
//                     scale: 0.9,
//                     child: Checkbox(
//                       value: _correctionMode,
//                       onChanged: (val) {
//                         setState(() {
//                           _correctionMode = val ?? false;
//                           if (!_correctionMode)
//                             _selectedImagesForCorrection.clear();
//                         });
//                       },
//                       activeColor: _DS.gradStart,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(4),
//                       ),
//                     ),
//                   ),
//                   Text(
//                     'Select images for correction',
//                     style: GoogleFonts.poppins(
//                       fontSize: responsive.getFontSize(13),
//                       fontWeight: FontWeight.w500,
//                       color: _DS.textPrimary,
//                     ),
//                   ),
//                 ],
//               ),
//               if (_correctionMode) ...[
//                 const SizedBox(width: 10),
//                 _gradientBtn(
//                   label: 'Upload Selected',
//                   onTap: _selectedImagesForCorrection.isEmpty
//                       ? null
//                       : () => _handleUploadCorrection(),
//                   height: 36,
//                   fontSize: 12,
//                 ),
//               ],
//             ],
//           ),
//         ],
//         if (_siteImages.isNotEmpty || _existingSiteImageUrls.isNotEmpty) ...[
//           SizedBox(height: responsive.getSpacing(12)),
//           Wrap(
//             spacing: 12,
//             runSpacing: 12,
//             children: [
//               for (int i = 0; i < _existingSiteImageUrls.length; i++)
//                 _buildSiteImageThumbnail(
//                   responsive: responsive,
//                   networkUrl: _existingSiteImageUrls[i],
//                   index: i,
//                   isExisting: true,
//                   imageObject: {'url': _existingSiteImageUrls[i]},
//                 ),
//               for (int i = 0; i < _siteImages.length; i++)
//                 _buildSiteImageThumbnail(
//                   responsive: responsive,
//                   file: _siteImages[i],
//                   index: i,
//                   isExisting: false,
//                   imageObject: {'url': 'file://${_siteImages[i].path}'},
//                 ),
//             ],
//           ),
//         ],
//       ],
//     );
//   }

//   Widget _buildSiteImageThumbnail({
//     required ResponsiveHelper responsive,
//     File? file,
//     String? networkUrl,
//     required int index,
//     required bool isExisting,
//     required Map<String, dynamic> imageObject,
//   }) {
//     final bool isSelected = _selectedImagesForCorrection.contains(imageObject);
//     return GestureDetector(
//       onTap: () {
//         if (_correctionMode) {
//           setState(() {
//             if (isSelected)
//               _selectedImagesForCorrection.remove(imageObject);
//             else
//               _selectedImagesForCorrection.add(imageObject);
//           });
//           return;
//         }
//         if (isExisting)
//           _viewNetworkImageGallery(_existingSiteImageUrls, index);
//         else
//           _viewFileImageGallery(_siteImages, index);
//       },
//       child: SizedBox(
//         width: 128,
//         height: 128,
//         child: Stack(
//           children: [
//             ClipRRect(
//               borderRadius: BorderRadius.circular(10),
//               child: isExisting
//                   ? Image.network(
//                       networkUrl!,
//                       width: 128,
//                       height: 128,
//                       fit: BoxFit.cover,
//                     )
//                   : Image.file(
//                       file!,
//                       width: 128,
//                       height: 128,
//                       fit: BoxFit.cover,
//                     ),
//             ),
//             if (isSelected)
//               Positioned(
//                 top: 6,
//                 right: 6,
//                 child: Container(
//                   padding: const EdgeInsets.all(3),
//                   decoration: BoxDecoration(
//                     gradient: _DS.primaryGradient,
//                     shape: BoxShape.circle,
//                   ),
//                   child: const Icon(Icons.check, color: Colors.white, size: 14),
//                 ),
//               ),
//             if (!_correctionMode)
//               Positioned(
//                 top: 4,
//                 right: 4,
//                 child: GestureDetector(
//                   onTap: () => isExisting
//                       ? _removeExistingImage(index, false)
//                       : _removeImage(index, false),
//                   child: _closeBtn(),
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ═══════════════════════════════════════════════════════════════════════════
//   //  CORRECTION SECTION
//   // ═══════════════════════════════════════════════════════════════════════════

//   Widget _buildCorrectionSection(
//     BuildContext context,
//     ResponsiveHelper responsive,
//   ) {
//     if (widget.editingEvent == null) return const SizedBox.shrink();
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Correction Section',
//           style: GoogleFonts.poppins(
//             fontSize: responsive.getFontSize(17),
//             fontWeight: FontWeight.bold,
//             color: _DS.textPrimary,
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(16)),
//         if (_workComparions.isNotEmpty) ...[
//           for (int i = 0; i < _workComparions.length; i++)
//             _buildComparisonBlock(
//               context: context,
//               responsive: responsive,
//               comp: _workComparions[i],
//               compIdx: i,
//             ),
//           Divider(color: Colors.grey[200]),
//           SizedBox(height: responsive.getSpacing(12)),
//           _buildSelectImageUploadBlock(
//             context: context,
//             responsive: responsive,
//             stageNumber: _workComparions.length + 1,
//             compId: null,
//           ),
//         ] else
//           _buildSelectImageUploadBlock(
//             context: context,
//             responsive: responsive,
//             stageNumber: 1,
//             compId: null,
//           ),
//       ],
//     );
//   }

//   Widget _buildComparisonBlock({
//     required BuildContext context,
//     required ResponsiveHelper responsive,
//     required Map<String, dynamic> comp,
//     required int compIdx,
//   }) {
//     final String compId = comp['_id'] ?? '';
//     final List selectImages = comp['selectImage'] ?? [];
//     final List correctedImages = comp['correctedImages'] ?? [];
//     final bool isWide = responsive.screenWidth > 700;
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         if (isWide)
//           Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Expanded(
//                 child: _buildSelectImagesColumn(
//                   responsive: responsive,
//                   compIdx: compIdx,
//                   compId: compId,
//                   selectImages: selectImages,
//                 ),
//               ),
//               SizedBox(width: responsive.getSpacing(24)),
//               Expanded(
//                 child: _buildRefactoredImagesColumn(
//                   responsive: responsive,
//                   compIdx: compIdx,
//                   compId: compId,
//                   correctedImages: correctedImages,
//                 ),
//               ),
//             ],
//           )
//         else
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _buildSelectImagesColumn(
//                 responsive: responsive,
//                 compIdx: compIdx,
//                 compId: compId,
//                 selectImages: selectImages,
//               ),
//               SizedBox(height: responsive.getSpacing(20)),
//               _buildRefactoredImagesColumn(
//                 responsive: responsive,
//                 compIdx: compIdx,
//                 compId: compId,
//                 correctedImages: correctedImages,
//               ),
//             ],
//           ),
//         Divider(height: responsive.getSpacing(32), color: Colors.grey[200]),
//       ],
//     );
//   }

//   Widget _buildSelectImagesColumn({
//     required ResponsiveHelper responsive,
//     required int compIdx,
//     required String compId,
//     required List selectImages,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Upload Select Images (Stage ${compIdx + 1})',
//           style: GoogleFonts.poppins(
//             fontSize: responsive.getFontSize(13),
//             fontWeight: FontWeight.w600,
//             color: _DS.textPrimary,
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(6)),
//         _buildDashedFilePicker(
//           responsive: responsive,
//           onTap: () async {
//             final result = await FilePicker.platform.pickFiles(
//               type: FileType.image,
//               allowMultiple: true,
//             );
//             if (result != null) {
//               final files = result.paths.map((p) => File(p!)).toList();
//               await _handleUploadSelectImgManually(files, compId);
//             }
//           },
//         ),
//         SizedBox(height: responsive.getSpacing(14)),
//         Text(
//           'Stage ${compIdx + 1}: Selected Images for Correction',
//           style: GoogleFonts.poppins(
//             fontSize: responsive.getFontSize(14),
//             fontWeight: FontWeight.bold,
//             color: _DS.textPrimary,
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(8)),
//         if (selectImages.isEmpty)
//           Text(
//             'No selected images available for this comparison.',
//             style: GoogleFonts.poppins(
//               fontSize: responsive.getFontSize(12),
//               color: _DS.textSecondary,
//             ),
//           )
//         else
//           Wrap(
//             spacing: 10,
//             runSpacing: 10,
//             children: selectImages.map<Widget>((img) {
//               final String imgId = img['_id'] ?? '';
//               final String url =
//                   img['plannedImage']?['url'] ?? img['url'] ?? '';
//               final String comment = img['comment'] ?? '';
//               final bool isEditing = _editingCommentId == imgId;
//               return SizedBox(
//                 width: 130,
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Stack(
//                       children: [
//                         ClipRRect(
//                           borderRadius: const BorderRadius.vertical(
//                             top: Radius.circular(8),
//                           ),
//                           child: Image.network(
//                             url,
//                             width: 130,
//                             height: 110,
//                             fit: BoxFit.cover,
//                             errorBuilder: (_, __, ___) => Container(
//                               width: 130,
//                               height: 110,
//                               color: Colors.grey[200],
//                               child: const Icon(Icons.broken_image),
//                             ),
//                           ),
//                         ),
//                         Positioned(
//                           top: 4,
//                           right: 4,
//                           child: GestureDetector(
//                             onTap: () =>
//                                 _handleDeleteSelectImage(compId, imgId),
//                             child: _closeBtn(),
//                           ),
//                         ),
//                       ],
//                     ),
//                     Container(
//                       width: 130,
//                       decoration: BoxDecoration(
//                         color: Colors.grey[50],
//                         border: Border.all(color: Colors.grey[200]!),
//                         borderRadius: const BorderRadius.vertical(
//                           bottom: Radius.circular(8),
//                         ),
//                       ),
//                       child: isEditing
//                           ? TextField(
//                               autofocus: true,
//                               controller: TextEditingController(
//                                 text: _tempComments[imgId] ?? comment,
//                               ),
//                               onChanged: (v) =>
//                                   setState(() => _tempComments[imgId] = v),
//                               onSubmitted: (v) => _handleUpdateComment(
//                                 compId,
//                                 imgId,
//                                 _tempComments[imgId] ?? '',
//                               ),
//                               decoration: const InputDecoration(
//                                 contentPadding: EdgeInsets.symmetric(
//                                   horizontal: 8,
//                                   vertical: 6,
//                                 ),
//                                 border: InputBorder.none,
//                                 hintText: 'Add a comment',
//                                 hintStyle: TextStyle(
//                                   fontSize: 11,
//                                   color: Colors.grey,
//                                 ),
//                               ),
//                               style: const TextStyle(fontSize: 11),
//                             )
//                           : GestureDetector(
//                               onTap: () => setState(() {
//                                 _editingCommentId = imgId;
//                                 _tempComments[imgId] = comment;
//                               }),
//                               child: Padding(
//                                 padding: const EdgeInsets.symmetric(
//                                   horizontal: 8,
//                                   vertical: 6,
//                                 ),
//                                 child: Row(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     ShaderMask(
//                                       shaderCallback: (b) =>
//                                           _DS.primaryGradient.createShader(b),
//                                       child: const Icon(
//                                         Icons.chat_bubble_outline,
//                                         size: 12,
//                                         color: Colors.white,
//                                       ),
//                                     ),
//                                     const SizedBox(width: 4),
//                                     Expanded(
//                                       child: Text(
//                                         comment.isEmpty
//                                             ? 'Add a comment'
//                                             : comment,
//                                         style: TextStyle(
//                                           fontSize: 11,
//                                           fontStyle: comment.isEmpty
//                                               ? FontStyle.italic
//                                               : FontStyle.normal,
//                                           color: comment.isEmpty
//                                               ? Colors.grey
//                                               : Colors.black87,
//                                         ),
//                                         maxLines: 3,
//                                         overflow: TextOverflow.ellipsis,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                     ),
//                   ],
//                 ),
//               );
//             }).toList(),
//           ),
//       ],
//     );
//   }

//   Widget _buildRefactoredImagesColumn({
//     required ResponsiveHelper responsive,
//     required int compIdx,
//     required String compId,
//     required List correctedImages,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Upload Refactored Images (Stage ${compIdx + 1})',
//           style: GoogleFonts.poppins(
//             fontSize: responsive.getFontSize(13),
//             fontWeight: FontWeight.w600,
//             color: _DS.textPrimary,
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(6)),
//         _buildDashedFilePicker(
//           responsive: responsive,
//           onTap: () async {
//             final result = await FilePicker.platform.pickFiles(
//               type: FileType.image,
//               allowMultiple: true,
//             );
//             if (result != null) {
//               final files = result.paths.map((p) => File(p!)).toList();
//               await _handleUploadCorrected(files, compId);
//             }
//           },
//         ),
//         SizedBox(height: responsive.getSpacing(14)),
//         Text(
//           'Stage ${compIdx + 1}: Refactored Outputs',
//           style: GoogleFonts.poppins(
//             fontSize: responsive.getFontSize(14),
//             fontWeight: FontWeight.bold,
//             color: _DS.textPrimary,
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(8)),
//         if (correctedImages.isEmpty)
//           Text(
//             'No refactored images uploaded yet.',
//             style: GoogleFonts.poppins(
//               fontSize: responsive.getFontSize(12),
//               color: _DS.textSecondary,
//             ),
//           )
//         else
//           Wrap(
//             spacing: 10,
//             runSpacing: 10,
//             children: correctedImages.map<Widget>((img) {
//               final String imgId = img['_id'] ?? '';
//               final String url = img['url'] ?? '';
//               return SizedBox(
//                 width: 130,
//                 height: 130,
//                 child: Stack(
//                   children: [
//                     ClipRRect(
//                       borderRadius: BorderRadius.circular(8),
//                       child: Image.network(
//                         url,
//                         width: 130,
//                         height: 130,
//                         fit: BoxFit.cover,
//                         errorBuilder: (_, __, ___) => Container(
//                           width: 130,
//                           height: 130,
//                           color: Colors.grey[200],
//                           child: const Icon(Icons.broken_image),
//                         ),
//                       ),
//                     ),
//                     Positioned(
//                       top: 4,
//                       right: 4,
//                       child: GestureDetector(
//                         onTap: () => _handleDeleteCorrected(compId, imgId),
//                         child: _closeBtn(),
//                       ),
//                     ),
//                   ],
//                 ),
//               );
//             }).toList(),
//           ),
//       ],
//     );
//   }

//   Widget _buildSelectImageUploadBlock({
//     required BuildContext context,
//     required ResponsiveHelper responsive,
//     required int stageNumber,
//     required String? compId,
//   }) {
//     return SizedBox(
//       width: responsive.screenWidth > 700
//           ? (responsive.screenWidth / 2) - 40
//           : double.infinity,
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Upload Select Images (Stage $stageNumber)',
//             style: GoogleFonts.poppins(
//               fontSize: responsive.getFontSize(13),
//               fontWeight: FontWeight.w600,
//               color: _DS.textPrimary,
//             ),
//           ),
//           SizedBox(height: responsive.getSpacing(6)),
//           _buildDashedFilePicker(
//             responsive: responsive,
//             onTap: () async {
//               final result = await FilePicker.platform.pickFiles(
//                 type: FileType.image,
//                 allowMultiple: true,
//               );
//               if (result != null) {
//                 final files = result.paths.map((p) => File(p!)).toList();
//                 await _handleUploadSelectImgManually(files, compId);
//               }
//             },
//           ),
//           SizedBox(height: responsive.getSpacing(14)),
//           Text(
//             'Stage $stageNumber: Select Outputs',
//             style: GoogleFonts.poppins(
//               fontSize: responsive.getFontSize(14),
//               fontWeight: FontWeight.bold,
//               color: _DS.textPrimary,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildDashedFilePicker({
//     required ResponsiveHelper responsive,
//     required VoidCallback onTap,
//     String? fileCountLabel,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         width: double.infinity,
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//         decoration: BoxDecoration(
//           color: const Color(0xFFF8FAFF),
//           borderRadius: BorderRadius.circular(8),
//           border: Border.all(color: _DS.gradStart.withOpacity(0.3)),
//         ),
//         child: Row(
//           children: [
//             ShaderMask(
//               shaderCallback: (b) => _DS.primaryGradient.createShader(b),
//               child: const Icon(
//                 Icons.attach_file,
//                 size: 16,
//                 color: Colors.white,
//               ),
//             ),
//             const SizedBox(width: 6),
//             Expanded(
//               child: Text(
//                 fileCountLabel ?? 'Choose Files   No file chosen',
//                 style: GoogleFonts.poppins(
//                   fontSize: responsive.getFontSize(12),
//                   color: _DS.textSecondary,
//                 ),
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ═══════════════════════════════════════════════════════════════════════════
//   //  SUPERVISOR APPROVAL SECTION
//   // ═══════════════════════════════════════════════════════════════════════════

//   Widget _buildSupervisorApprovalSection(ResponsiveHelper responsive) {
//     final bool isWide = responsive.screenWidth > 700;

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // ── Planned vs Actual
//         Container(
//           padding: EdgeInsets.all(responsive.getSpacing(16)),
//           decoration: BoxDecoration(
//             color: const Color(0xFFF8FAFF),
//             borderRadius: BorderRadius.circular(12),
//             border: Border.all(color: _DS.gradStart.withOpacity(0.2)),
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 'Planned vs Actual — Image Comparison',
//                 style: GoogleFonts.poppins(
//                   fontSize: responsive.getFontSize(14),
//                   fontWeight: FontWeight.w600,
//                   color: _DS.textPrimary,
//                 ),
//               ),
//               SizedBox(height: responsive.getSpacing(8)),
//               Wrap(
//                 spacing: 8,
//                 runSpacing: 6,
//                 children: [
//                   _gradientBtn(
//                     label: 'Pick Planned',
//                     onTap: _pickPlannedImages,
//                     height: 34,
//                     fontSize: 11,
//                     padding: const EdgeInsets.symmetric(horizontal: 10),
//                   ),
//                   _gradientBtn(
//                     label: 'Pick Actual',
//                     onTap: _pickActualImages,
//                     height: 34,
//                     fontSize: 11,
//                     padding: const EdgeInsets.symmetric(horizontal: 10),
//                   ),
//                   // Reset — subtle grey gradient
//                   GestureDetector(
//                     onTap: _resetComparisonImages,
//                     child: Container(
//                       height: 34,
//                       padding: const EdgeInsets.symmetric(horizontal: 10),
//                       decoration: BoxDecoration(
//                         gradient: const LinearGradient(
//                           colors: [Color(0xFF94A3B8), Color(0xFFCBD5E1)],
//                           begin: Alignment.topCenter,
//                           end: Alignment.bottomCenter,
//                         ),
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                       child: Center(
//                         child: Text(
//                           'Reset',
//                           style: GoogleFonts.poppins(
//                             fontSize: 11,
//                             fontWeight: FontWeight.w600,
//                             color: Colors.white,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               SizedBox(height: responsive.getSpacing(16)),
//               Container(
//                 height: 180,
//                 width: double.infinity,
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(10),
//                   border: Border.all(color: _DS.gradStart.withOpacity(0.15)),
//                 ),
//                 child: Center(
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       ShaderMask(
//                         shaderCallback: (b) =>
//                             _DS.primaryGradient.createShader(b),
//                         child: Icon(
//                           Icons.image_outlined,
//                           size: responsive.getIconSize(36),
//                           color: Colors.white,
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       Text(
//                         'Upload "Planned" and "Actual" images\nfor visual comparison.',
//                         textAlign: TextAlign.center,
//                         style: GoogleFonts.poppins(
//                           fontSize: responsive.getFontSize(12),
//                           color: _DS.textSecondary,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               if (_plannedImages.isNotEmpty || _actualImages.isNotEmpty) ...[
//                 SizedBox(height: responsive.getSpacing(16)),
//                 SizedBox(
//                   height: 150,
//                   child: Row(
//                     children: [
//                       if (_plannedImages.isNotEmpty)
//                         Expanded(
//                           child: Column(
//                             children: [
//                               Text(
//                                 'Planned',
//                                 style: GoogleFonts.poppins(
//                                   fontWeight: FontWeight.bold,
//                                   color: _DS.textPrimary,
//                                 ),
//                               ),
//                               const SizedBox(height: 8),
//                               Expanded(
//                                 child: ListView.builder(
//                                   scrollDirection: Axis.horizontal,
//                                   itemCount: _plannedImages.length,
//                                   itemBuilder: (context, index) =>
//                                       GestureDetector(
//                                         onTap: () => _showImageGallery(
//                                           _plannedImages,
//                                           index,
//                                         ),
//                                         child: Container(
//                                           margin: const EdgeInsets.only(
//                                             right: 8,
//                                           ),
//                                           width: 100,
//                                           decoration: BoxDecoration(
//                                             borderRadius: BorderRadius.circular(
//                                               8,
//                                             ),
//                                             image: DecorationImage(
//                                               image: FileImage(
//                                                 _plannedImages[index],
//                                               ),
//                                               fit: BoxFit.cover,
//                                             ),
//                                           ),
//                                         ),
//                                       ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       if (_plannedImages.isNotEmpty && _actualImages.isNotEmpty)
//                         const SizedBox(width: 16),
//                       if (_actualImages.isNotEmpty)
//                         Expanded(
//                           child: Column(
//                             children: [
//                               Text(
//                                 'Actual',
//                                 style: GoogleFonts.poppins(
//                                   fontWeight: FontWeight.bold,
//                                   color: _DS.textPrimary,
//                                 ),
//                               ),
//                               const SizedBox(height: 8),
//                               Expanded(
//                                 child: ListView.builder(
//                                   scrollDirection: Axis.horizontal,
//                                   itemCount: _actualImages.length,
//                                   itemBuilder: (context, index) =>
//                                       GestureDetector(
//                                         onTap: () => _showImageGallery(
//                                           _actualImages,
//                                           index,
//                                         ),
//                                         child: Container(
//                                           margin: const EdgeInsets.only(
//                                             right: 8,
//                                           ),
//                                           width: 100,
//                                           decoration: BoxDecoration(
//                                             borderRadius: BorderRadius.circular(
//                                               8,
//                                             ),
//                                             image: DecorationImage(
//                                               image: FileImage(
//                                                 _actualImages[index],
//                                               ),
//                                               fit: BoxFit.cover,
//                                             ),
//                                           ),
//                                         ),
//                                       ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                     ],
//                   ),
//                 ),
//               ],
//               SizedBox(height: responsive.getSpacing(8)),
//               Center(
//                 child: Text(
//                   'Tip: Use the slider to visually compare differences.',
//                   style: GoogleFonts.poppins(
//                     fontSize: responsive.getFontSize(11),
//                     color: _DS.textSecondary,
//                     fontStyle: FontStyle.italic,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(20)),

//         // ── Supervisor heading
//         Text(
//           'Supervisor Approval',
//           style: GoogleFonts.poppins(
//             fontSize: responsive.getFontSize(17),
//             fontWeight: FontWeight.bold,
//             color: _DS.textPrimary,
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(16)),

//         Text(
//           'Reviewer Details',
//           style: GoogleFonts.poppins(
//             fontSize: responsive.getFontSize(15),
//             fontWeight: FontWeight.w600,
//             color: _DS.textPrimary,
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(12)),
//         isWide
//             ? Row(
//                 children: [
//                   Expanded(
//                     child: _readonlyInput(
//                       'Reviewer Name',
//                       'Name of Reviewer',
//                       responsive,
//                     ),
//                   ),
//                   SizedBox(width: responsive.getSpacing(16)),
//                   Expanded(
//                     child: _buildDateTimeInput(
//                       'Review Date & Time',
//                       responsive,
//                     ),
//                   ),
//                 ],
//               )
//             : Column(
//                 children: [
//                   _readonlyInput(
//                     'Reviewer Name',
//                     'Name of Reviewer',
//                     responsive,
//                   ),
//                   SizedBox(height: responsive.getSpacing(12)),
//                   _buildDateTimeInput('Review Date & Time', responsive),
//                 ],
//               ),
//         SizedBox(height: responsive.getSpacing(24)),

//         // ── Approval Actions
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Text(
//               'Approval Actions',
//               style: GoogleFonts.poppins(
//                 fontSize: responsive.getFontSize(15),
//                 fontWeight: FontWeight.w600,
//                 color: _DS.textPrimary,
//               ),
//             ),
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//               decoration: BoxDecoration(
//                 gradient: _approvalStatus == 'Approved'
//                     ? const LinearGradient(
//                         colors: [Color(0xFF10B981), Color(0xFF6EE7B7)],
//                       )
//                     : _approvalStatus == 'Changes Required'
//                     ? const LinearGradient(
//                         colors: [Color(0xFFF59E0B), Color(0xFFFDE68A)],
//                       )
//                     : const LinearGradient(
//                         colors: [Color(0xFF94A3B8), Color(0xFFCBD5E1)],
//                       ),
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: Text(
//                 _approvalStatus,
//                 style: GoogleFonts.poppins(
//                   color: Colors.white,
//                   fontSize: responsive.getFontSize(12),
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ),
//           ],
//         ),
//         SizedBox(height: responsive.getSpacing(12)),
//         Row(
//           children: [
//             Expanded(
//               child: _approvalGradientBtn(
//                 label: 'Pending',
//                 status: 'Pending',
//                 gradient: const LinearGradient(
//                   colors: [Color(0xFF94A3B8), Color(0xFFCBD5E1)],
//                   begin: Alignment.topCenter,
//                   end: Alignment.bottomCenter,
//                 ),
//               ),
//             ),
//             SizedBox(width: responsive.getSpacing(8)),
//             Expanded(
//               child: _approvalGradientBtn(
//                 label: 'Approve',
//                 status: 'Approved',
//                 gradient: const LinearGradient(
//                   colors: [Color(0xFF10B981), Color(0xFF6EE7B7)],
//                   begin: Alignment.topCenter,
//                   end: Alignment.bottomCenter,
//                 ),
//               ),
//             ),
//             SizedBox(width: responsive.getSpacing(8)),
//             Expanded(
//               child: _approvalGradientBtn(
//                 label: 'Changes',
//                 status: 'Changes Required',
//                 gradient: const LinearGradient(
//                   colors: [Color(0xFFF59E0B), Color(0xFFFDE68A)],
//                   begin: Alignment.topCenter,
//                   end: Alignment.bottomCenter,
//                 ),
//               ),
//             ),
//           ],
//         ),
//         SizedBox(height: responsive.getSpacing(24)),

//         // ── Remarks
//         Text(
//           'Remarks/Observations',
//           style: GoogleFonts.poppins(
//             fontSize: responsive.getFontSize(15),
//             fontWeight: FontWeight.w600,
//             color: _DS.textPrimary,
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(12)),
//         isWide
//             ? Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Expanded(child: _remarksField(responsive)),
//                   SizedBox(width: responsive.getSpacing(16)),
//                   Expanded(child: _gatekeepingDropdown(responsive)),
//                 ],
//               )
//             : Column(
//                 children: [
//                   _remarksField(responsive),
//                   SizedBox(height: responsive.getSpacing(16)),
//                   _gatekeepingDropdown(responsive),
//                 ],
//               ),
//       ],
//     );
//   }

//   Widget _approvalGradientBtn({
//     required String label,
//     required String status,
//     required LinearGradient gradient,
//   }) {
//     final isActive = _approvalStatus == status;
//     return GestureDetector(
//       onTap: () => setState(() => _approvalStatus = status),
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 180),
//         height: 44,
//         decoration: BoxDecoration(
//           gradient: isActive ? gradient : null,
//           color: isActive ? null : Colors.grey[100],
//           borderRadius: BorderRadius.circular(10),
//           border: isActive ? null : Border.all(color: Colors.grey[300]!),
//           boxShadow: isActive
//               ? [
//                   BoxShadow(
//                     color: gradient.colors.first.withOpacity(0.3),
//                     blurRadius: 8,
//                     offset: const Offset(0, 3),
//                   ),
//                 ]
//               : [],
//         ),
//         child: Center(
//           child: Text(
//             label,
//             style: GoogleFonts.poppins(
//               fontWeight: FontWeight.bold,
//               fontSize: 12,
//               color: isActive ? Colors.white : Colors.grey[600],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _readonlyInput(
//     String label,
//     String hint,
//     ResponsiveHelper responsive,
//   ) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: GoogleFonts.poppins(
//             fontWeight: FontWeight.w600,
//             fontSize: responsive.getFontSize(13),
//             color: _DS.textPrimary,
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(4)),
//         TextFormField(
//           controller: _reviewerNameController,
//           style: GoogleFonts.poppins(color: _DS.textPrimary),
//           decoration: InputDecoration(
//             border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: const BorderSide(color: _DS.gradStart, width: 1.5),
//             ),
//             filled: true,
//             fillColor: Colors.white,
//             hintText: hint,
//           ),
//           onChanged: (v) => setState(() => _supervisorName = v),
//         ),
//       ],
//     );
//   }

//   Widget _buildDateTimeInput(String label, ResponsiveHelper responsive) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: GoogleFonts.poppins(
//             fontWeight: FontWeight.w600,
//             fontSize: responsive.getFontSize(13),
//             color: _DS.textPrimary,
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(4)),
//         TextFormField(
//           controller: _reviewDateController,
//           readOnly: true,
//           style: GoogleFonts.poppins(color: _DS.textPrimary),
//           decoration: InputDecoration(
//             border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: const BorderSide(color: _DS.gradStart, width: 1.5),
//             ),
//             filled: true,
//             fillColor: Colors.white,
//             suffixIcon: ShaderMask(
//               shaderCallback: (b) => _DS.primaryGradient.createShader(b),
//               child: const Icon(
//                 Icons.calendar_today,
//                 size: 18,
//                 color: Colors.white,
//               ),
//             ),
//           ),
//           onTap: () async {
//             final date = await showDatePicker(
//               context: context,
//               initialDate: _selectedReviewDate,
//               firstDate: DateTime(2020),
//               lastDate: DateTime(2030),
//             );
//             if (date != null) {
//               final time = await showTimePicker(
//                 context: context,
//                 initialTime: TimeOfDay.fromDateTime(_selectedReviewDate),
//               );
//               if (time != null) {
//                 setState(() {
//                   _selectedReviewDate = DateTime(
//                     date.year,
//                     date.month,
//                     date.day,
//                     time.hour,
//                     time.minute,
//                   );
//                   _reviewDateController.text =
//                       '${date.day}-${date.month}-${date.year} '
//                       '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
//                 });
//               }
//             }
//           },
//         ),
//       ],
//     );
//   }

//   Widget _remarksField(ResponsiveHelper responsive) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Remarks / Observations',
//           style: GoogleFonts.poppins(
//             fontWeight: FontWeight.w600,
//             fontSize: responsive.getFontSize(13),
//             color: _DS.textPrimary,
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(6)),
//         TextFormField(
//           maxLines: 4,
//           style: GoogleFonts.poppins(color: _DS.textPrimary),
//           decoration: InputDecoration(
//             border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: const BorderSide(color: _DS.gradStart, width: 1.5),
//             ),
//             filled: true,
//             fillColor: Colors.white,
//             hintText: 'Note deviations, rework, or confirmation remarks...',
//             hintStyle: GoogleFonts.poppins(
//               color: _DS.textSecondary,
//               fontSize: 12,
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _gatekeepingDropdown(ResponsiveHelper responsive) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Gatekeeping (Workflow Interlock)',
//           style: GoogleFonts.poppins(
//             fontWeight: FontWeight.w600,
//             fontSize: responsive.getFontSize(13),
//             color: _DS.textPrimary,
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(6)),
//         DropdownButtonFormField<String>(
//           value: 'BLOCK - Supervisor Watch',
//           decoration: InputDecoration(
//             border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: const BorderSide(color: _DS.gradStart, width: 1.5),
//             ),
//             filled: true,
//             fillColor: Colors.white,
//           ),
//           items: const [
//             DropdownMenuItem(
//               value: 'BLOCK - Supervisor Watch',
//               child: Text(
//                 'BLOCK to start work with Supervisor Watch',
//                 style: TextStyle(fontSize: 12),
//               ),
//             ),
//             DropdownMenuItem(
//               value: 'ALLOW - Material Arrival',
//               child: Text(
//                 'ALLOW to start work with Supervisor Watch',
//                 style: TextStyle(fontSize: 12),
//               ),
//             ),
//           ],
//           onChanged: (_) {},
//         ),
//         SizedBox(height: responsive.getSpacing(6)),
//         Text(
//           'Prevents workflow progress until supervisor approval is received.',
//           style: GoogleFonts.poppins(
//             fontSize: responsive.getFontSize(10),
//             color: _DS.textSecondary,
//             fontStyle: FontStyle.italic,
//           ),
//         ),
//       ],
//     );
//   }

//   // ═══════════════════════════════════════════════════════════════════════════
//   //  API HANDLERS (unchanged logic, same as original)
//   // ═══════════════════════════════════════════════════════════════════════════

//   Future<void> _handleUploadCorrection() async {
//     if (_selectedImagesForCorrection.isEmpty) return;
//     final scheduleId = widget.editingEvent?.scheduleId;
//     if (scheduleId == null) {
//       ToastHelper.showError('No schedule ID available');
//       return;
//     }
//     try {
//       final response = await WorkScheduleService.createCorrection(
//         scheduleId: scheduleId,
//         imageData: _selectedImagesForCorrection,
//       );
//       if (response.success && response.data != null) {
//         setState(() {
//           _workComparions = (response.data!['workComparison'] as List? ?? [])
//               .cast<Map<String, dynamic>>();
//           _selectedImagesForCorrection.clear();
//           _correctionMode = false;
//         });
//         ToastHelper.showSuccess('Correction uploaded successfully');
//       } else {
//         ToastHelper.showError(
//           response.message ?? 'Failed to upload correction',
//         );
//       }
//     } catch (_) {
//       ToastHelper.showError('Failed to upload correction');
//     }
//   }

//   Future<void> _handleUploadSelectImgManually(
//     List<File> files,
//     String? compId,
//   ) async {
//     final scheduleId = widget.editingEvent?.scheduleId;
//     if (scheduleId == null) {
//       ToastHelper.showError('No schedule ID available');
//       return;
//     }
//     if (compId == null || compId.isEmpty) {
//       ToastHelper.showError('No comparison ID — upload a correction first');
//       return;
//     }
//     try {
//       final response = await WorkScheduleService.uploadSelectImageManually(
//         scheduleId: scheduleId,
//         comparisonId: compId,
//         correctFiles: files,
//       );
//       if (response.success && response.data != null) {
//         setState(
//           () => _workComparions =
//               (response.data!['workComparison'] as List? ?? [])
//                   .cast<Map<String, dynamic>>(),
//         );
//         ToastHelper.showSuccess('Images uploaded');
//       } else {
//         ToastHelper.showError(response.message ?? 'Failed to upload images');
//       }
//     } catch (_) {
//       ToastHelper.showError('Failed to upload images');
//     }
//   }

//   Future<void> _handleUploadCorrected(List<File> files, String compId) async {
//     final scheduleId = widget.editingEvent?.scheduleId;
//     if (scheduleId == null) {
//       ToastHelper.showError('No schedule ID available');
//       return;
//     }
//     try {
//       final response = await WorkScheduleService.uploadCorrectedImage(
//         scheduleId: scheduleId,
//         comparisonId: compId,
//         files: files,
//       );
//       if (response.success && response.data != null) {
//         setState(
//           () => _workComparions =
//               (response.data!['workComparison'] as List? ?? [])
//                   .cast<Map<String, dynamic>>(),
//         );
//         ToastHelper.showSuccess('Refactored images uploaded');
//       } else {
//         ToastHelper.showError(
//           response.message ?? 'Failed to upload refactored images',
//         );
//       }
//     } catch (_) {
//       ToastHelper.showError('Failed to upload refactored images');
//     }
//   }

//   Future<void> _handleDeleteCorrected(String compId, String imageId) async {
//     final scheduleId = widget.editingEvent?.scheduleId;
//     if (scheduleId == null) {
//       ToastHelper.showError('No schedule ID available');
//       return;
//     }
//     try {
//       final response = await WorkScheduleService.deleteCorrectedImage(
//         scheduleId: scheduleId,
//         comparisonId: compId,
//         imageId: imageId,
//       );
//       if (response.success && response.data != null) {
//         setState(
//           () => _workComparions =
//               (response.data!['workComparison'] as List? ?? [])
//                   .cast<Map<String, dynamic>>(),
//         );
//         ToastHelper.showSuccess('Image deleted');
//       } else {
//         ToastHelper.showError(response.message ?? 'Failed to delete image');
//       }
//     } catch (_) {
//       ToastHelper.showError('Failed to delete image');
//     }
//   }

//   Future<void> _handleDeleteSelectImage(String compId, String selectId) async {
//     final scheduleId = widget.editingEvent?.scheduleId;
//     if (scheduleId == null) {
//       ToastHelper.showError('No schedule ID available');
//       return;
//     }
//     try {
//       final response = await WorkScheduleService.deleteSelectImage(
//         scheduleId: scheduleId,
//         comparisonId: compId,
//         selectId: selectId,
//       );
//       if (response.success && response.data != null) {
//         setState(
//           () => _workComparions =
//               (response.data!['workComparison'] as List? ?? [])
//                   .cast<Map<String, dynamic>>(),
//         );
//         ToastHelper.showSuccess('Image deleted');
//       } else {
//         ToastHelper.showError(response.message ?? 'Failed to delete image');
//       }
//     } catch (_) {
//       ToastHelper.showError('Failed to delete image');
//     }
//   }

//   Future<void> _handleUpdateComment(
//     String compId,
//     String imgId,
//     String comment,
//   ) async {
//     final scheduleId = widget.editingEvent?.scheduleId;
//     if (scheduleId == null) {
//       ToastHelper.showError('No schedule ID available');
//       return;
//     }
//     try {
//       final response = await WorkScheduleService.updateSelectImageComment(
//         scheduleId: scheduleId,
//         comparisonId: compId,
//         selectedImageId: imgId,
//         comment: comment,
//       );
//       if (response.success && response.data != null) {
//         setState(() {
//           _workComparions = (response.data!['workComparison'] as List? ?? [])
//               .cast<Map<String, dynamic>>();
//           _editingCommentId = null;
//         });
//         ToastHelper.showSuccess('Comment updated');
//       } else {
//         ToastHelper.showError(response.message ?? 'Failed to update comment');
//       }
//     } catch (_) {
//       ToastHelper.showError('Failed to update comment');
//     }
//   }

//   // ── Image helpers ──────────────────────────────────────────────────────────

//   Future<void> _pickImages(bool isDesign) async {
//     final result = await FilePicker.platform.pickFiles(
//       type: FileType.image,
//       allowMultiple: true,
//     );
//     if (result != null) {
//       setState(() {
//         final imgs = result.paths.map((p) => File(p!)).toList();
//         if (isDesign)
//           _designImages.addAll(imgs);
//         else
//           _siteImages.addAll(imgs);
//       });
//     }
//   }

//   void _removeImage(int index, bool isDesign) => setState(() {
//     if (isDesign)
//       _designImages.removeAt(index);
//     else
//       _siteImages.removeAt(index);
//   });

//   void _removeExistingImage(int index, bool isDesign) => setState(() {
//     if (isDesign)
//       _existingDesignImageUrls.removeAt(index);
//     else
//       _existingSiteImageUrls.removeAt(index);
//   });

//   void _showImageGallery(List<File> images, int initialIndex) =>
//       showImageGallery(context, images, initialIndex);

//   void _viewNetworkImageGallery(List<String> imageUrls, int initialIndex) =>
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => ImageGalleryViewer(
//             imageUrls: imageUrls,
//             initialIndex: initialIndex,
//           ),
//         ),
//       );

//   void _viewFileImageGallery(List<File> images, int initialIndex) {
//     final fileUrls = images.map((f) => 'file://${f.path}').toList();
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) =>
//             ImageGalleryViewer(imageUrls: fileUrls, initialIndex: initialIndex),
//       ),
//     );
//   }

//   Future<void> _pickPlannedImages() async {
//     final result = await FilePicker.platform.pickFiles(
//       type: FileType.image,
//       allowMultiple: true,
//     );
//     if (result != null)
//       setState(
//         () => _plannedImages.addAll(result.paths.map((p) => File(p!)).toList()),
//       );
//   }

//   Future<void> _pickActualImages() async {
//     final result = await FilePicker.platform.pickFiles(
//       type: FileType.image,
//       allowMultiple: true,
//     );
//     if (result != null)
//       setState(
//         () => _actualImages.addAll(result.paths.map((p) => File(p!)).toList()),
//       );
//   }

//   void _resetComparisonImages() => setState(() {
//     _plannedImages.clear();
//     _actualImages.clear();
//   });
// }

// // ═══════════════════════════════════════════════════════════════════════════════
// //  AddScheduleDialog
// // ═══════════════════════════════════════════════════════════════════════════════

// class AddScheduleDialog extends StatefulWidget {
//   const AddScheduleDialog({Key? key}) : super(key: key);
//   @override
//   State<AddScheduleDialog> createState() => _AddScheduleDialogState();
// }

// class _AddScheduleDialogState extends State<AddScheduleDialog> {
//   final _formKey = GlobalKey<FormState>();
//   final _dateController = TextEditingController();
//   final _unitController = TextEditingController();
//   final _descriptionController = TextEditingController();
//   final _materialsController = TextEditingController();
//   final _manpowerController = TextEditingController();
//   TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
//   TimeOfDay _endTime = const TimeOfDay(hour: 17, minute: 0);
//   String _status = 'planned';
//   DateTime _selectedDate = DateTime.now();

//   @override
//   void initState() {
//     super.initState();
//     _dateController.text =
//         '${_selectedDate.day}-${_selectedDate.month}-${_selectedDate.year}';
//   }

//   @override
//   void dispose() {
//     _dateController.dispose();
//     _unitController.dispose();
//     _descriptionController.dispose();
//     _materialsController.dispose();
//     _manpowerController.dispose();
//     super.dispose();
//   }

//   InputDecoration _inputDeco(String label) => InputDecoration(
//     labelText: label,
//     labelStyle: GoogleFonts.poppins(
//       fontSize: 13,
//       color: const Color(0xFF64748B),
//     ),
//     border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//     focusedBorder: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(8),
//       borderSide: const BorderSide(color: Color(0xFF5B89FF), width: 1.5),
//     ),
//     filled: true,
//     fillColor: Colors.white,
//   );

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);

//     return Dialog(
//       backgroundColor: const Color(0xFFF1F5FF),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//       child: Container(
//         width: responsive.screenWidth * 0.9,
//         constraints: BoxConstraints(
//           maxHeight: MediaQuery.of(context).size.height * 0.85,
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             // ── Gradient header
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//               decoration: const BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [Color(0xFF5B89FF), Color(0xFFA4B9FF)],
//                   begin: Alignment.topCenter,
//                   end: Alignment.bottomCenter,
//                 ),
//                 borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//               ),
//               child: Row(
//                 children: [
//                   const Icon(Icons.schedule, color: Colors.white, size: 20),
//                   const SizedBox(width: 10),
//                   Text(
//                     'Daily Work Schedule',
//                     style: GoogleFonts.poppins(
//                       fontSize: responsive.getFontSize(16),
//                       fontWeight: FontWeight.w600,
//                       color: Colors.white,
//                     ),
//                   ),
//                   const Spacer(),
//                   GestureDetector(
//                     onTap: () => Navigator.pop(context),
//                     child: const Icon(
//                       Icons.close,
//                       color: Colors.white,
//                       size: 20,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             // ── Form body
//             Flexible(
//               child: SingleChildScrollView(
//                 padding: EdgeInsets.all(responsive.getSpacing(16)),
//                 child: Form(
//                   key: _formKey,
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       TextFormField(
//                         controller: _dateController,
//                         readOnly: true,
//                         style: GoogleFonts.poppins(
//                           color: const Color(0xFF343D49),
//                         ),
//                         decoration: _inputDeco('DATE (dd-mm-yyyy)').copyWith(
//                           suffixIcon: const Icon(
//                             Icons.calendar_today,
//                             color: Color(0xFF5B89FF),
//                           ),
//                         ),
//                         onTap: () async {
//                           final date = await showDatePicker(
//                             context: context,
//                             initialDate: _selectedDate,
//                             firstDate: DateTime(2020),
//                             lastDate: DateTime(2030),
//                           );
//                           if (date != null)
//                             setState(() {
//                               _selectedDate = date;
//                               _dateController.text =
//                                   '${date.day}-${date.month}-${date.year}';
//                             });
//                         },
//                       ),
//                       SizedBox(height: responsive.getSpacing(12)),
//                       TextFormField(
//                         controller: _unitController,
//                         style: GoogleFonts.poppins(
//                           color: const Color(0xFF343D49),
//                         ),
//                         decoration: _inputDeco('ROOM / UNIT'),
//                         validator: (v) => v!.isEmpty ? 'Required' : null,
//                       ),
//                       SizedBox(height: responsive.getSpacing(12)),
//                       TextFormField(
//                         controller: _descriptionController,
//                         style: GoogleFonts.poppins(
//                           color: const Color(0xFF343D49),
//                         ),
//                         decoration: _inputDeco('WORK DESCRIPTION'),
//                         validator: (v) => v!.isEmpty ? 'Required' : null,
//                       ),
//                       SizedBox(height: responsive.getSpacing(12)),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: TextFormField(
//                               readOnly: true,
//                               controller: TextEditingController(
//                                 text: _startTime.format(context),
//                               ),
//                               style: GoogleFonts.poppins(
//                                 color: const Color(0xFF343D49),
//                               ),
//                               decoration: _inputDeco('START').copyWith(
//                                 suffixIcon: const Icon(
//                                   Icons.access_time,
//                                   color: Color(0xFF5B89FF),
//                                 ),
//                               ),
//                               onTap: () async {
//                                 final t = await showTimePicker(
//                                   context: context,
//                                   initialTime: _startTime,
//                                 );
//                                 if (t != null) setState(() => _startTime = t);
//                               },
//                             ),
//                           ),
//                           SizedBox(width: responsive.getSpacing(12)),
//                           Expanded(
//                             child: TextFormField(
//                               readOnly: true,
//                               controller: TextEditingController(
//                                 text: _endTime.format(context),
//                               ),
//                               style: GoogleFonts.poppins(
//                                 color: const Color(0xFF343D49),
//                               ),
//                               decoration: _inputDeco('END').copyWith(
//                                 suffixIcon: const Icon(
//                                   Icons.access_time,
//                                   color: Color(0xFF5B89FF),
//                                 ),
//                               ),
//                               onTap: () async {
//                                 final t = await showTimePicker(
//                                   context: context,
//                                   initialTime: _endTime,
//                                 );
//                                 if (t != null) setState(() => _endTime = t);
//                               },
//                             ),
//                           ),
//                         ],
//                       ),
//                       SizedBox(height: responsive.getSpacing(12)),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: TextFormField(
//                               controller: _materialsController,
//                               style: GoogleFonts.poppins(
//                                 color: const Color(0xFF343D49),
//                               ),
//                               decoration: _inputDeco('MATERIALS NEEDED'),
//                             ),
//                           ),
//                           SizedBox(width: responsive.getSpacing(12)),
//                           Expanded(
//                             child: TextFormField(
//                               controller: _manpowerController,
//                               style: GoogleFonts.poppins(
//                                 color: const Color(0xFF343D49),
//                               ),
//                               decoration: _inputDeco('MANPOWER'),
//                               keyboardType: TextInputType.number,
//                             ),
//                           ),
//                         ],
//                       ),
//                       SizedBox(height: responsive.getSpacing(16)),
//                       DropdownButtonFormField<String>(
//                         value: _status,
//                         style: GoogleFonts.poppins(
//                           color: const Color(0xFF343D49),
//                         ),
//                         decoration: _inputDeco('STATUS'),
//                         items: const [
//                           DropdownMenuItem(
//                             value: 'planned',
//                             child: Text('Planned'),
//                           ),
//                           DropdownMenuItem(
//                             value: 'in-progress',
//                             child: Text('In Progress'),
//                           ),
//                           DropdownMenuItem(
//                             value: 'completed',
//                             child: Text('Completed'),
//                           ),
//                         ],
//                         onChanged: (v) => setState(() => _status = v!),
//                       ),
//                       SizedBox(height: responsive.getSpacing(24)),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: _gradientOutlineBtn(
//                               label: 'Cancel',
//                               onTap: () => Navigator.pop(context),
//                               height: 46,
//                             ),
//                           ),
//                           SizedBox(width: responsive.getSpacing(12)),
//                           Expanded(
//                             child: _gradientBtn(
//                               label: 'Add Task',
//                               icon: Icons.add,
//                               onTap: () {
//                                 if (_formKey.currentState!.validate()) {
//                                   Navigator.pop(
//                                     context,
//                                     WorkEvent(
//                                       id: DateTime.now().millisecondsSinceEpoch
//                                           .toString(),
//                                       date: _dateController.text,
//                                       unit: _unitController.text,
//                                       description: _descriptionController.text,
//                                       startTime: _startTime.format(context),
//                                       endTime: _endTime.format(context),
//                                       materials: _materialsController.text,
//                                       manpower: _manpowerController.text,
//                                       status: _status,
//                                     ),
//                                   );
//                                 }
//                               },
//                               height: 46,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:file_picker/file_picker.dart';
// import 'dart:io';

// import 'package:vertical_living/models/project.dart';
// import 'package:vertical_living/models/work_event.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/views/common/image_gallery_page.dart';
// import 'package:vertical_living/widgets/universal_image_gallery.dart';
// import 'package:vertical_living/services/work/work_report_service.dart';
// import 'package:vertical_living/services/work/work_schedule_apis.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';
// import 'package:vertical_living/services/core/user_service.dart';
// import 'package:dio/dio.dart';

// import '../../widgets/image_gallery_viewer.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:vertical_living/theme/app_colors.dart';

// // ── Gradient filled button ────────────────────────────────────────────────────
// Widget _gradientBtn({
//   required String label,
//   required VoidCallback? onTap,
//   IconData? icon,
//   double height = 44,
//   double? width,
//   double fontSize = 13,
//   EdgeInsets? padding,
// }) {
//   return GestureDetector(
//     onTap: onTap,
//     child: AnimatedOpacity(
//       opacity: onTap == null ? 0.5 : 1.0,
//       duration: const Duration(milliseconds: 150),
//       child: Container(
//         height: height,
//         width: width,
//         padding:
//             padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
//         decoration: BoxDecoration(
//           gradient: AppColors.gradient,
//           borderRadius: BorderRadius.circular(12),
//           boxShadow: onTap == null
//               ? []
//               : [
//                   BoxShadow(
//                     color: AppColors.accentBlue.withOpacity(0.25),
//                     blurRadius: 8,
//                     offset: const Offset(0, 3),
//                   ),
//                 ],
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             if (icon != null) ...[
//               Icon(icon, color: Colors.white, size: fontSize + 2),
//               const SizedBox(width: 6),
//             ],
//             Text(
//               label,
//               style: GoogleFonts.poppins(
//                 fontSize: fontSize,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.white,
//               ),
//             ),
//           ],
//         ),
//       ),
//     ),
//   );
// }

// // ── Outlined gradient border button ──────────────────────────────────────────
// Widget _gradientOutlineBtn({
//   required String label,
//   required VoidCallback? onTap,
//   IconData? icon,
//   double height = 44,
//   double fontSize = 13,
// }) {
//   return GestureDetector(
//     onTap: onTap,
//     child: Container(
//       height: height,
//       padding: const EdgeInsets.symmetric(horizontal: 16),
//       decoration: BoxDecoration(
//         color: AppColors.bgSurface,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: AppColors.accentBlue, width: 1.5),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           if (icon != null) ...[
//             ShaderMask(
//               shaderCallback: (b) => AppColors.gradient.createShader(b),
//               child: Icon(icon, color: Colors.white, size: fontSize + 2),
//             ),
//             const SizedBox(width: 6),
//           ],
//           ShaderMask(
//             shaderCallback: (b) => AppColors.gradient.createShader(b),
//             child: Text(
//               label,
//               style: GoogleFonts.poppins(
//                 fontSize: fontSize,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.white,
//               ),
//             ),
//           ),
//         ],
//       ),
//     ),
//   );
// }

// // ── Destructive gradient button (blue-tinted, no red) ────────────────────────
// Widget _destructiveBtn({
//   required String label,
//   required VoidCallback? onTap,
//   IconData? icon,
//   double height = 44,
//   double fontSize = 13,
//   EdgeInsets? padding,
// }) {
//   return GestureDetector(
//     onTap: onTap,
//     child: Container(
//       height: height,
//       padding: padding ?? const EdgeInsets.symmetric(horizontal: 12),
//       decoration: BoxDecoration(
//         gradient: const LinearGradient(
//           colors: [Color(0xFF94A3B8), Color(0xFFB0BEC5)],
//           begin: Alignment.topCenter,
//           end: Alignment.bottomCenter,
//         ),
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           if (icon != null) ...[
//             Icon(icon, color: Colors.white, size: fontSize + 2),
//             const SizedBox(width: 4),
//           ],
//           Text(
//             label,
//             style: GoogleFonts.poppins(
//               fontSize: fontSize,
//               fontWeight: FontWeight.w600,
//               color: Colors.white,
//             ),
//           ),
//         ],
//       ),
//     ),
//   );
// }

// // ─────────────────────────────────────────────────────────────────────────────

// class AddEventsPage extends StatefulWidget {
//   final DateTime? selectedDate;
//   final WorkEvent? editingEvent;
//   final Project? project;
//   final String? selectedStaff;

//   const AddEventsPage({
//     Key? key,
//     this.selectedDate,
//     this.editingEvent,
//     this.project,
//     this.selectedStaff,
//   }) : super(key: key);

//   @override
//   State<AddEventsPage> createState() => _AddEventsPageState();
// }

// class _AddEventsPageState extends State<AddEventsPage> {
//   final List<WorkEvent> _schedules = [];
//   bool _requestSupervisorApproval = false;
//   final _reviewDateController = TextEditingController();
//   final _reviewerNameController = TextEditingController();
//   DateTime _selectedReviewDate = DateTime.now();
//   String _selectedCarpenter = 'Assign Worker';
//   String _supervisorName = '';
//   String _plannedStartDate = 'Loading';
//   List<File> _designImages = [];
//   List<File> _siteImages = [];
//   List<File> _plannedImages = [];
//   List<File> _actualImages = [];
//   List<String> _existingDesignImageUrls = [];
//   List<String> _existingSiteImageUrls = [];

//   bool _correctionMode = false;
//   List<Map<String, dynamic>> _selectedImagesForCorrection = [];
//   List<Map<String, dynamic>> _workComparions = [];
//   String? _editingCommentId;
//   Map<String, String> _tempComments = {};

//   bool _isLoading = true;
//   List<Map<String, dynamic>> _workers = [];
//   Map<String, dynamic> _projectWork = {};
//   Map<String, dynamic> _projectDetails = {};
//   String _approvalStatus = 'Pending';

//   @override
//   void initState() {
//     super.initState();
//     _reviewDateController.text =
//         '${_selectedReviewDate.day}-${_selectedReviewDate.month}-${_selectedReviewDate.year} '
//         '${_selectedReviewDate.hour.toString().padLeft(2, '0')}:${_selectedReviewDate.minute.toString().padLeft(2, '0')}';
//     if (widget.editingEvent != null) _loadAllDailyTasksForSchedule();
//     _loadInitialData();
//   }

//   Future<void> _loadAllDailyTasksForSchedule() async {
//     if (widget.editingEvent?.scheduleId == null) {
//       _schedules.add(widget.editingEvent!);
//       return;
//     }
//     try {
//       final response = await WorkScheduleService.getDailySchedule(
//         widget.project!.id,
//       );
//       if (response.success && response.data != null) {
//         final responseData = response.data! as Map<String, dynamic>;
//         final scheduleList = responseData['data'] as List? ?? [];
//         for (var schedule in scheduleList) {
//           if (schedule['_id'] == widget.editingEvent!.scheduleId) {
//             final designPlanImages =
//                 schedule['designPlanImages'] as List? ?? [];
//             final siteImages = schedule['siteImages'] as List? ?? [];
//             setState(() {
//               _existingDesignImageUrls = designPlanImages
//                   .map((img) => img['url']?.toString() ?? '')
//                   .where((url) => url.isNotEmpty)
//                   .toList();
//               _existingSiteImageUrls = siteImages
//                   .map((img) => img['url']?.toString() ?? '')
//                   .where((url) => url.isNotEmpty)
//                   .toList();
//               _workComparions = (schedule['workComparison'] as List? ?? [])
//                   .cast<Map<String, dynamic>>();
//             });
//             final dailyTasks = schedule['dailyTasks'] as List? ?? [];
//             for (var task in dailyTasks) {
//               _schedules.add(
//                 WorkEvent(
//                   id:
//                       task['_id'] ??
//                       DateTime.now().millisecondsSinceEpoch.toString(),
//                   description:
//                       task['workDescription'] ??
//                       'Work description not Provided',
//                   unit: task['room'] ?? 'General',
//                   materials:
//                       (task['materialsNeeded'] as List?)?.join(', ') ?? 'N/A',
//                   startTime: task['startTime'] ?? '09:00',
//                   endTime: task['endTime'] ?? '17:00',
//                   manpower: task['manpower']?.toString() ?? '1',
//                   status: task['status'] ?? 'planned',
//                   date: task['datePlanned'] ?? DateTime.now().toIso8601String(),
//                   scheduleId: schedule['_id'],
//                 ),
//               );
//             }
//             break;
//           }
//         }
//       }
//     } catch (e) {
//       _schedules.add(widget.editingEvent!);
//     }
//   }

//   Future<void> _loadInitialData() async {
//     if (widget.project?.id == null) {
//       setState(() => _isLoading = false);
//       return;
//     }
//     try {
//       final currentUserName = await UserService.getCurrentUserName();
//       if (currentUserName != null && currentUserName.isNotEmpty) {
//         _supervisorName = currentUserName;
//         _reviewerNameController.text = currentUserName;
//       }
//       final futures = await Future.wait([
//         WorkScheduleService.getProjectWork(widget.project!.id),
//         WorkScheduleService.getWorkers(
//           widget.project!.organizationId ?? widget.project!.id,
//         ),
//         WorkScheduleService.getProjectDetails(widget.project!.id),
//       ]);
//       setState(() {
//         if (futures[0].success && futures[0].data != null) {
//           final d = futures[0].data! as Map<String, dynamic>;
//           _projectWork = d['data'] ?? d;
//         }
//         if (futures[1].success && futures[1].data != null) {
//           _workers = futures[1].data! as List<Map<String, dynamic>>;
//         } else {
//           _workers = [
//             {
//               'workerName': widget.project?.name ?? 'Project Worker',
//               '_id': 'default',
//             },
//           ];
//         }
//         if (futures[2].success && futures[2].data != null) {
//           final d = futures[2].data! as Map<String, dynamic>;
//           _projectDetails = d['data'] ?? d;
//           if (_projectDetails['createdAt'] != null) {
//             try {
//               final c = DateTime.parse(_projectDetails['createdAt']);
//               _plannedStartDate = '${c.day}-${c.month}-${c.year}';
//             } catch (_) {
//               _plannedStartDate = DateTime.now().toString().split(' ')[0];
//             }
//           } else {
//             _plannedStartDate = DateTime.now().toString().split(' ')[0];
//           }
//         } else {
//           _plannedStartDate = DateTime.now().toString().split(' ')[0];
//         }
//         if (_workers.isNotEmpty) {
//           final fw = _workers.first;
//           _selectedCarpenter =
//               fw['workerName'] ?? fw['name'] ?? 'Unknown Worker';
//         } else {
//           _selectedCarpenter = 'No Workers Available';
//         }
//         _isLoading = false;
//       });
//     } catch (_) {
//       setState(() => _isLoading = false);
//     }
//   }

//   @override
//   void dispose() {
//     _reviewDateController.dispose();
//     _reviewerNameController.dispose();
//     super.dispose();
//   }

//   Future<void> _generatePdf() async {
//     if (widget.project?.id == null || widget.project!.id.isEmpty) {
//       ToastHelper.showError('No project selected for PDF generation');
//       return;
//     }
//     try {
//       final response = await WorkScheduleService.generatePdf(
//         projectId: widget.project!.id,
//         scheduleId: widget.editingEvent?.scheduleId,
//         data: {},
//       );
//       if (response.success) {
//         ToastHelper.showSuccess('PDF generated successfully!');
//       } else {
//         ToastHelper.showError('PDF generation failed: ${response.message}');
//       }
//     } catch (e) {
//       ToastHelper.showError('PDF generation failed: $e');
//     }
//   }

//   Future<void> _saveWorkTask() async {
//     if (widget.project?.id == null) {
//       ToastHelper.showError('No project selected');
//       return;
//     }
//     if (_schedules.isEmpty) {
//       ToastHelper.showError('Please add at least one task');
//       return;
//     }
//     final currentUserId = await UserService.getCurrentUserId();
//     try {
//       if (widget.editingEvent != null) {
//         final dailyTasksData = _schedules.map((s) {
//           String? correctDate;
//           if (widget.selectedDate != null)
//             correctDate = widget.selectedDate!.toIso8601String();
//           final taskData = s.toJson();
//           if (s.id.length != 24 ||
//               !RegExp(r'^[0-9a-fA-F]{24}$').hasMatch(s.id)) {
//             taskData.remove('_id');
//           } else {
//             taskData['_id'] = s.id;
//           }
//           if (correctDate != null) {
//             taskData['datePlanned'] = correctDate;
//           } else if (taskData['datePlanned'] == null) {
//             taskData['datePlanned'] = DateTime.now().toIso8601String();
//           } else {
//             final ed = taskData['datePlanned'].toString();
//             if (!ed.contains('T') || !ed.contains('Z')) {
//               try {
//                 taskData['datePlanned'] = DateTime.parse(ed).toIso8601String();
//               } catch (_) {
//                 taskData['datePlanned'] = DateTime.now().toIso8601String();
//               }
//             }
//           }
//           return taskData;
//         }).toList();

//         final projectAssigneeData = {
//           'projectName': _projectWork['projectName'] ?? 'hall',
//           'siteAddress': _projectWork['siteAddress'] ?? '',
//           'designReferenceId':
//               _projectWork['designReferenceId'] ?? 'hal-work-2',
//           'carpenterName': null,
//           'carpenterUIName': _selectedCarpenter,
//           'supervisorName': _supervisorName.isNotEmpty
//               ? _supervisorName
//               : 'kavya',
//           'plannedStartDate':
//               widget.selectedDate?.toIso8601String() ??
//               DateTime.now().toIso8601String(),
//         };
//         final supervisorCheckData = {
//           'reviewerName': _supervisorName.isNotEmpty
//               ? _supervisorName
//               : 'kavya',
//           'reviewerId': currentUserId,
//           'reviewDateTime': DateTime.now().toIso8601String().replaceAll(
//             '.000Z',
//             '',
//           ),
//           'status': _approvalStatus.toLowerCase() == 'approved'
//               ? 'approved'
//               : _approvalStatus.toLowerCase() == 'changes required'
//               ? 'needs_changes'
//               : 'pending',
//           'remarks': '',
//           'gatekeeping': 'allow_with_watch',
//         };

//         final response = await WorkScheduleService.updateEvent(
//           projectId: widget.project!.id,
//           taskId: widget.editingEvent!.scheduleId ?? widget.editingEvent!.id,
//           projectAssignee: projectAssigneeData,
//           supervisorCheck: supervisorCheckData,
//           dailyTasks: dailyTasksData,
//           siteImages: _siteImages,
//           designPlanImages: _designImages,
//         );

//         if (response.success) {
//           ToastHelper.showSuccess('Task updated successfully');
//           if (mounted) Navigator.of(context).pop(true);
//         } else if (response.statusCode == 404) {
//           final createResponse = await WorkScheduleService.createDailySchedule(
//             projectId: widget.project!.id,
//             projectAssignee: projectAssigneeData,
//             supervisorCheck: supervisorCheckData,
//             dailyTasks: dailyTasksData,
//             siteImages: _siteImages,
//             designPlanImages: _designImages,
//           );
//           if (createResponse.success) {
//             ToastHelper.showSuccess('Task created successfully (fallback)');
//             if (mounted) Navigator.of(context).pop(true);
//           } else {
//             ToastHelper.showError(
//               'Failed to create task: ${createResponse.message}',
//             );
//           }
//         } else {
//           ToastHelper.showError('Failed to update task: ${response.message}');
//         }
//       } else {
//         final dailyTasksData = _schedules.map((s) {
//           String? correctDate;
//           if (widget.selectedDate != null)
//             correctDate = widget.selectedDate!.toIso8601String();
//           final taskData = s.toJson();
//           taskData.remove('_id');
//           if (correctDate != null) {
//             taskData['datePlanned'] = correctDate;
//           } else if (taskData['datePlanned'] == null) {
//             taskData['datePlanned'] = DateTime.now().toIso8601String();
//           } else {
//             final ed = taskData['datePlanned'].toString();
//             if (!ed.contains('T') || !ed.contains('Z')) {
//               try {
//                 taskData['datePlanned'] = DateTime.parse(ed).toIso8601String();
//               } catch (_) {
//                 taskData['datePlanned'] = DateTime.now().toIso8601String();
//               }
//             }
//           }
//           return taskData;
//         }).toList();

//         String? carpenterObjectId;
//         for (final worker in _workers) {
//           if (worker['workerName'] == _selectedCarpenter) {
//             carpenterObjectId = worker['_id'];
//             break;
//           }
//         }

//         final projectAssigneeData = {
//           'projectName': _projectWork['projectName'] ?? 'hall',
//           'siteAddress': _projectWork['siteAddress'] ?? '',
//           'designReferenceId':
//               _projectWork['designReferenceId'] ?? 'hal-work-1',
//           'carpenterName': carpenterObjectId ?? _workers.first['_id'],
//           'supervisorName': _supervisorName.isNotEmpty
//               ? _supervisorName
//               : 'kavya',
//           'plannedStartDate':
//               widget.selectedDate?.toIso8601String() ??
//               DateTime.now().toIso8601String(),
//         };
//         final supervisorCheckData = {
//           'reviewerName': _supervisorName.isNotEmpty
//               ? _supervisorName
//               : 'kavya',
//           'reviewerId': currentUserId,
//           'reviewDateTime': DateTime.now().toIso8601String(),
//           'status': _approvalStatus.toLowerCase().replaceAll(' ', '_'),
//           'remarks': '',
//           'gatekeeping': _approvalStatus.toLowerCase() == 'pending'
//               ? 'block'
//               : 'allow_with_watch',
//         };

//         final response = await WorkScheduleService.createDailySchedule(
//           projectId: widget.project!.id,
//           projectAssignee: projectAssigneeData,
//           supervisorCheck: supervisorCheckData,
//           dailyTasks: dailyTasksData,
//           siteImages: _siteImages,
//           designPlanImages: _designImages,
//         );

//         if (response.success) {
//           ToastHelper.showSuccess('Work task saved successfully');
//           if (mounted) Navigator.of(context).pop(true);
//         } else {
//           ToastHelper.showError(
//             'Failed to save work task: ${response.message}',
//           );
//         }
//       }
//     } catch (e) {
//       final errorMessage = e is DioException
//           ? ApiService.getDetailedErrorMessage(e)
//           : (e.toString().contains('Exception: ')
//                 ? e.toString().replaceFirst('Exception: ', '')
//                 : 'Error saving work task. Please try again.');
//       ToastHelper.showError(errorMessage);
//     }
//   }

//   Future<void> _deleteTask(WorkEvent task) async {
//     if (task.scheduleId != null && task.id.length == 24) {
//       try {
//         final response = await WorkScheduleService.deleteDailyTask(
//           task.scheduleId!,
//           task.id,
//         );
//         if (response.success) {
//           setState(() => _schedules.remove(task));
//           ToastHelper.showSuccess('Task deleted successfully');
//         } else {
//           ToastHelper.showError('Failed to delete task');
//         }
//       } catch (_) {
//         ToastHelper.showError('Error deleting task');
//       }
//     } else {
//       setState(() => _schedules.remove(task));
//     }
//   }

//   Future<void> _showAddScheduleDialog() async {
//     final newSchedule = await showDialog<WorkEvent>(
//       context: context,
//       builder: (context) => const AddScheduleDialog(),
//     );
//     if (newSchedule != null) setState(() => _schedules.add(newSchedule));
//   }

//   // ═══════════════════════════════════════════════════════════════════════════
//   //  BUILD
//   // ═══════════════════════════════════════════════════════════════════════════

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);

//     if (_isLoading) {
//       return Scaffold(
//         backgroundColor: AppColors.bgItem,
//         appBar: _buildAppBar(responsive),
//         body: const Center(
//           child: CircularProgressIndicator(color: AppColors.accentBlue),
//         ),
//       );
//     }

//     return Scaffold(
//       backgroundColor: AppColors.bgItem,
//       appBar: _buildAppBar(responsive),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: responsive.getAdaptivePadding(),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _sectionTitle('Project Info'),
//               _card(_buildProjectInfoFields(context, responsive)),
//               const SizedBox(height: 20),
//               _sectionTitle('Daily Work Schedule'),
//               _card(_buildWorkScheduleSection(context, responsive)),
//               const SizedBox(height: 20),
//               _sectionTitle('Design Images'),
//               _card(
//                 _buildImageUploadArea(
//                   context,
//                   responsive,
//                   'Upload design images',
//                   true,
//                 ),
//               ),
//               const SizedBox(height: 20),
//               _sectionTitle('Site Images'),
//               _card(_buildSiteImagesSection(context, responsive)),
//               const SizedBox(height: 20),
//               _card(_buildCorrectionSection(context, responsive)),
//               const SizedBox(height: 20),
//               _sectionTitle('Supervisor Approval'),
//               _card(_buildSupervisorApprovalSection(responsive)),
//               const SizedBox(height: 30),
//               _bottomButtons(responsive),
//               const SizedBox(height: 20),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   // ── AppBar ─────────────────────────────────────────────────────────────────

//   PreferredSizeWidget _buildAppBar(ResponsiveHelper responsive) {
//     return AppBar(
//       elevation: 0,
//       backgroundColor: Colors.transparent,
//       flexibleSpace: Container(
//         decoration: const BoxDecoration(gradient: AppColors.gradient),
//       ),
//       title: Text(
//         'Add Events',
//         style: GoogleFonts.poppins(
//           fontWeight: FontWeight.w600,
//           fontSize: responsive.getFontSize(18),
//           color: Colors.white,
//         ),
//       ),
//       actions: widget.editingEvent != null
//           ? [
//               IconButton(
//                 onPressed: _generatePdf,
//                 icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
//               ),
//             ]
//           : null,
//     );
//   }

//   // ── Helpers ────────────────────────────────────────────────────────────────

//   Widget _card(Widget child) => Container(
//     padding: const EdgeInsets.all(16),
//     decoration: BoxDecoration(
//       color: AppColors.bgSurface,
//       borderRadius: BorderRadius.circular(16),
//       boxShadow: [
//         BoxShadow(
//           color: AppColors.accentBlue.withOpacity(0.08),
//           blurRadius: 12,
//           offset: const Offset(0, 4),
//         ),
//       ],
//     ),
//     child: child,
//   );

//   Widget _sectionTitle(String title) => Padding(
//     padding: const EdgeInsets.only(bottom: 10),
//     child: Text(
//       title,
//       style: GoogleFonts.poppins(
//         fontSize: 15,
//         fontWeight: FontWeight.w600,
//         color: AppColors.textPrimary,
//       ),
//     ),
//   );

//   Widget _bottomButtons(ResponsiveHelper responsive) => Row(
//     children: [
//       Expanded(
//         child: _gradientOutlineBtn(
//           label: 'Cancel',
//           onTap: () => Navigator.pop(context),
//           height: 48,
//         ),
//       ),
//       const SizedBox(width: 12),
//       Expanded(
//         child: _gradientBtn(
//           label: widget.editingEvent != null ? 'Update Event' : 'Save Event',
//           onTap: () async => await _saveWorkTask(),
//           height: 48,
//           fontSize: 14,
//         ),
//       ),
//     ],
//   );

//   // ═══════════════════════════════════════════════════════════════════════════
//   //  PROJECT INFO
//   // ═══════════════════════════════════════════════════════════════════════════

//   Widget _buildProjectInfoFields(
//     BuildContext context,
//     ResponsiveHelper responsive,
//   ) {
//     final isWide = responsive.screenWidth > 600;
//     return isWide
//         ? Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Project Information',
//                       style: GoogleFonts.poppins(
//                         fontSize: 15,
//                         fontWeight: FontWeight.w600,
//                         color: AppColors.textPrimary,
//                       ),
//                     ),
//                     const SizedBox(height: 16),
//                     _buildInfoRow(
//                       'Project Name',
//                       _projectWork['projectName'] ?? 'N/A',
//                       responsive,
//                     ),
//                     const SizedBox(height: 8),
//                     _buildInfoRow(
//                       'Location',
//                       _projectWork['siteAddress']?.isNotEmpty == true
//                           ? _projectWork['siteAddress']
//                           : '',
//                       responsive,
//                     ),
//                     const SizedBox(height: 8),
//                     _buildInfoRow(
//                       'Reference No.',
//                       _projectWork['designReferenceId'] ?? 'N/A',
//                       responsive,
//                     ),
//                     const SizedBox(height: 8),
//                     _buildInfoRow(
//                       'Planned Start Date',
//                       _plannedStartDate,
//                       responsive,
//                     ),
//                   ],
//                 ),
//               ),
//               SizedBox(width: responsive.getSpacing(24)),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Assignment Details',
//                       style: GoogleFonts.poppins(
//                         fontSize: 14,
//                         fontWeight: FontWeight.w600,
//                         color: AppColors.textPrimary,
//                       ),
//                     ),
//                     SizedBox(height: responsive.getSpacing(12)),
//                     _buildCarpenterDropdown(responsive),
//                     SizedBox(height: responsive.getSpacing(12)),
//                     _buildInfoRow(
//                       'Supervisor Name',
//                       _supervisorName,
//                       responsive,
//                     ),
//                     SizedBox(height: responsive.getSpacing(12)),
//                     _buildInfoRow(
//                       'Planned Start Date',
//                       _plannedStartDate,
//                       responsive,
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           )
//         : Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 'Project Details',
//                 style: GoogleFonts.poppins(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.textPrimary,
//                 ),
//               ),
//               SizedBox(height: responsive.getSpacing(12)),
//               _buildInfoRow(
//                 'Project Name',
//                 _projectWork['projectName'] ?? 'N/A',
//                 responsive,
//               ),
//               SizedBox(height: responsive.getSpacing(12)),
//               _buildInfoRow(
//                 'Location',
//                 _projectWork['siteAddress']?.isNotEmpty == true
//                     ? _projectWork['siteAddress']
//                     : '',
//                 responsive,
//               ),
//               SizedBox(height: responsive.getSpacing(12)),
//               _buildInfoRow(
//                 'Reference No.',
//                 _projectWork['designReferenceId'] ?? 'N/A',
//                 responsive,
//               ),
//               SizedBox(height: responsive.getSpacing(20)),
//               Text(
//                 'Assignment Details',
//                 style: GoogleFonts.poppins(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.textPrimary,
//                 ),
//               ),
//               SizedBox(height: responsive.getSpacing(12)),
//               _buildCarpenterDropdown(responsive),
//               SizedBox(height: responsive.getSpacing(12)),
//               _buildInfoRow('Supervisor Name', _supervisorName, responsive),
//               SizedBox(height: responsive.getSpacing(12)),
//               _buildInfoRow(
//                 'Planned Start Date',
//                 _plannedStartDate,
//                 responsive,
//               ),
//             ],
//           );
//   }

//   Widget _buildCarpenterDropdown(ResponsiveHelper responsive) {
//     final workerNames = _workers
//         .map((w) => w['workerName'] ?? w['name'] ?? 'Unknown Worker')
//         .toList()
//         .cast<String>();
//     if (workerNames.isEmpty) workerNames.add('No Workers Available');
//     if (!workerNames.contains(_selectedCarpenter))
//       _selectedCarpenter = workerNames.first;
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Assign Carpenter',
//           style: GoogleFonts.poppins(
//             fontSize: 12,
//             color: AppColors.textSecond,
//             fontWeight: FontWeight.w500,
//           ),
//         ),
//         const SizedBox(height: 4),
//         DropdownButtonFormField<String>(
//           value: _selectedCarpenter,
//           decoration: InputDecoration(
//             border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//             contentPadding: const EdgeInsets.symmetric(
//               horizontal: 12,
//               vertical: 8,
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: const BorderSide(
//                 color: AppColors.accentBlue,
//                 width: 1.5,
//               ),
//             ),
//           ),
//           items: workerNames
//               .map((n) => DropdownMenuItem(value: n, child: Text(n)))
//               .toList(),
//           onChanged: (v) => setState(() => _selectedCarpenter = v!),
//         ),
//       ],
//     );
//   }

//   Widget _buildInfoRow(
//     String label,
//     String value,
//     ResponsiveHelper responsive,
//   ) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: GoogleFonts.poppins(
//             fontSize: responsive.getFontSize(12),
//             color: AppColors.textSecond,
//             fontWeight: FontWeight.w500,
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(4)),
//         Text(
//           value,
//           style: GoogleFonts.poppins(
//             fontSize: responsive.getFontSize(14),
//             fontWeight: FontWeight.w600,
//             color: AppColors.textPrimary,
//           ),
//         ),
//       ],
//     );
//   }

//   // ═══════════════════════════════════════════════════════════════════════════
//   //  WORK SCHEDULE SECTION
//   // ═══════════════════════════════════════════════════════════════════════════

//   Widget _buildWorkScheduleSection(
//     BuildContext context,
//     ResponsiveHelper responsive,
//   ) {
//     return Column(
//       children: [
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Text(
//               'Work Schedules',
//               style: GoogleFonts.poppins(
//                 fontSize: responsive.getFontSize(15),
//                 fontWeight: FontWeight.w600,
//                 color: AppColors.textPrimary,
//               ),
//             ),
//             Row(
//               children: [
//                 _gradientBtn(
//                   label: 'Add Task',
//                   icon: Icons.add,
//                   onTap: _showAddScheduleDialog,
//                   height: 36,
//                   fontSize: 12,
//                   padding: const EdgeInsets.symmetric(horizontal: 12),
//                 ),
//                 const SizedBox(width: 8),
//                 _gradientOutlineBtn(
//                   label: 'Clear',
//                   onTap: () => setState(() => _schedules.clear()),
//                   height: 36,
//                   fontSize: 12,
//                 ),
//               ],
//             ),
//           ],
//         ),
//         SizedBox(height: responsive.getSpacing(16)),
//         if (_schedules.isEmpty)
//           Container(
//             padding: EdgeInsets.all(responsive.getSpacing(32)),
//             child: Column(
//               children: [
//                 ShaderMask(
//                   shaderCallback: (b) => AppColors.gradient.createShader(b),
//                   child: Icon(
//                     Icons.schedule,
//                     size: responsive.getIconSize(48),
//                     color: Colors.white,
//                   ),
//                 ),
//                 SizedBox(height: responsive.getSpacing(16)),
//                 Text(
//                   'No schedules added yet',
//                   style: GoogleFonts.poppins(
//                     color: AppColors.textSecond,
//                     fontSize: responsive.getFontSize(15),
//                   ),
//                 ),
//                 SizedBox(height: responsive.getSpacing(8)),
//                 Text(
//                   'Click "Add Task" to create your first work schedule',
//                   style: GoogleFonts.poppins(
//                     color: AppColors.textMuted,
//                     fontSize: responsive.getFontSize(12),
//                   ),
//                   textAlign: TextAlign.center,
//                 ),
//               ],
//             ),
//           )
//         else
//           Column(
//             children: _schedules
//                 .map((s) => _buildScheduleCard(s, responsive))
//                 .toList(),
//           ),
//       ],
//     );
//   }

//   Widget _buildScheduleCard(WorkEvent schedule, ResponsiveHelper responsive) {
//     return Container(
//       margin: EdgeInsets.only(bottom: responsive.getSpacing(12)),
//       padding: EdgeInsets.all(responsive.getSpacing(14)),
//       decoration: BoxDecoration(
//         color: AppColors.bgItem,
//         border: Border.all(color: AppColors.accentBlue.withOpacity(0.2)),
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Expanded(
//                 child: Text(
//                   schedule.description,
//                   style: GoogleFonts.poppins(
//                     fontWeight: FontWeight.w600,
//                     fontSize: responsive.getFontSize(13),
//                     color: AppColors.textPrimary,
//                   ),
//                 ),
//               ),
//               Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 10,
//                       vertical: 4,
//                     ),
//                     decoration: BoxDecoration(
//                       gradient: AppColors.gradient,
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: Text(
//                       schedule.status,
//                       style: GoogleFonts.poppins(
//                         color: Colors.white,
//                         fontSize: responsive.getFontSize(10),
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 6),
//                   // Delete — uses outline style (no red)
//                   GestureDetector(
//                     onTap: () => _deleteTask(schedule),
//                     child: Container(
//                       width: 32,
//                       height: 32,
//                       decoration: BoxDecoration(
//                         border: Border.all(
//                           color: AppColors.accentBlue.withOpacity(0.4),
//                         ),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: Center(
//                         child: ShaderMask(
//                           shaderCallback: (b) =>
//                               AppColors.gradient.createShader(b),
//                           child: const Icon(
//                             Icons.delete_outline,
//                             color: Colors.white,
//                             size: 16,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//           SizedBox(height: responsive.getSpacing(8)),
//           Text(
//             'Room: ${schedule.unit}',
//             style: GoogleFonts.poppins(
//               fontSize: responsive.getFontSize(12),
//               color: AppColors.textSecond,
//             ),
//           ),
//           Text(
//             'Time: ${schedule.startTime} - ${schedule.endTime}',
//             style: GoogleFonts.poppins(
//               fontSize: responsive.getFontSize(12),
//               color: AppColors.textSecond,
//             ),
//           ),
//           Text(
//             'Materials: ${schedule.materials}',
//             style: GoogleFonts.poppins(
//               fontSize: responsive.getFontSize(12),
//               color: AppColors.textSecond,
//             ),
//           ),
//           Text(
//             'Manpower: ${schedule.manpower}',
//             style: GoogleFonts.poppins(
//               fontSize: responsive.getFontSize(12),
//               color: AppColors.textSecond,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ═══════════════════════════════════════════════════════════════════════════
//   //  IMAGE UPLOAD AREA (Design images)
//   // ═══════════════════════════════════════════════════════════════════════════

//   Widget _buildImageUploadArea(
//     BuildContext context,
//     ResponsiveHelper responsive,
//     String text,
//     bool isDesign,
//   ) {
//     final List<File> newImages = isDesign ? _designImages : _siteImages;
//     final List<String> existingImageUrls = isDesign
//         ? _existingDesignImageUrls
//         : _existingSiteImageUrls;
//     final int total = newImages.length + existingImageUrls.length;

//     return Column(
//       children: [
//         GestureDetector(
//           onTap: () => _pickImages(isDesign),
//           child: Container(
//             height: 120,
//             decoration: BoxDecoration(
//               color: AppColors.bgItem,
//               border: Border.all(color: AppColors.accentBlue.withOpacity(0.3)),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   ShaderMask(
//                     shaderCallback: (b) => AppColors.gradient.createShader(b),
//                     child: Icon(
//                       Icons.cloud_upload,
//                       size: responsive.getIconSize(28),
//                       color: Colors.white,
//                     ),
//                   ),
//                   SizedBox(height: responsive.getSpacing(6)),
//                   Text(
//                     text,
//                     style: GoogleFonts.poppins(
//                       color: AppColors.textSecond,
//                       fontSize: responsive.getFontSize(12),
//                     ),
//                   ),
//                   SizedBox(height: responsive.getSpacing(8)),
//                   _gradientBtn(
//                     label: 'Browse',
//                     icon: Icons.folder_open,
//                     onTap: () => _pickImages(isDesign),
//                     height: 36,
//                     fontSize: 12,
//                     padding: const EdgeInsets.symmetric(horizontal: 14),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//         if (total > 0) ...[
//           SizedBox(height: responsive.getSpacing(8)),
//           SizedBox(
//             height: 80,
//             child: ListView.builder(
//               scrollDirection: Axis.horizontal,
//               itemCount: total,
//               itemBuilder: (context, index) {
//                 if (index < existingImageUrls.length) {
//                   return GestureDetector(
//                     onTap: () =>
//                         _viewNetworkImageGallery(existingImageUrls, index),
//                     child: Container(
//                       margin: const EdgeInsets.only(right: 8),
//                       width: 80,
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(8),
//                         image: DecorationImage(
//                           image: NetworkImage(existingImageUrls[index]),
//                           fit: BoxFit.cover,
//                         ),
//                       ),
//                       child: Stack(
//                         children: [
//                           Positioned(
//                             top: 4,
//                             right: 4,
//                             child: GestureDetector(
//                               onTap: () =>
//                                   _removeExistingImage(index, isDesign),
//                               child: _closeBtn(),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 } else {
//                   final fi = index - existingImageUrls.length;
//                   return GestureDetector(
//                     onTap: () => _viewFileImageGallery(newImages, fi),
//                     child: Container(
//                       margin: const EdgeInsets.only(right: 8),
//                       width: 80,
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(8),
//                         image: DecorationImage(
//                           image: FileImage(newImages[fi]),
//                           fit: BoxFit.cover,
//                         ),
//                       ),
//                       child: Stack(
//                         children: [
//                           Positioned(
//                             top: 4,
//                             right: 4,
//                             child: GestureDetector(
//                               onTap: () => _removeImage(fi, isDesign),
//                               child: _closeBtn(),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 }
//               },
//             ),
//           ),
//         ],
//       ],
//     );
//   }

//   Widget _closeBtn() => Container(
//     padding: const EdgeInsets.all(2),
//     decoration: BoxDecoration(
//       gradient: AppColors.gradient,
//       shape: BoxShape.circle,
//     ),
//     child: const Icon(Icons.close, size: 14, color: Colors.white),
//   );

//   // ═══════════════════════════════════════════════════════════════════════════
//   //  SITE IMAGES SECTION
//   // ═══════════════════════════════════════════════════════════════════════════

//   Widget _buildSiteImagesSection(
//     BuildContext context,
//     ResponsiveHelper responsive,
//   ) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             Expanded(
//               child: Text(
//                 'Site / Actual Images — for Visual Confirmation',
//                 style: GoogleFonts.poppins(
//                   fontSize: responsive.getFontSize(14),
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.textPrimary,
//                 ),
//               ),
//             ),
//             const SizedBox(width: 8),
//             _gradientBtn(
//               label: 'Upload',
//               icon: Icons.upload,
//               onTap: () => _pickImages(false),
//               height: 36,
//               fontSize: 11,
//               padding: const EdgeInsets.symmetric(horizontal: 10),
//             ),
//           ],
//         ),
//         SizedBox(height: responsive.getSpacing(12)),
//         GestureDetector(
//           onTap: () => _pickImages(false),
//           child: Container(
//             width: double.infinity,
//             padding: EdgeInsets.all(responsive.getSpacing(24)),
//             decoration: BoxDecoration(
//               color: AppColors.bgItem,
//               border: Border.all(color: AppColors.accentBlue.withOpacity(0.3)),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 ShaderMask(
//                   shaderCallback: (b) => AppColors.gradient.createShader(b),
//                   child: const Icon(
//                     Icons.add_photo_alternate,
//                     size: 32,
//                     color: Colors.white,
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 Text(
//                   'Drag & drop site/progress images here or',
//                   style: GoogleFonts.poppins(
//                     fontSize: responsive.getFontSize(13),
//                     color: AppColors.textSecond,
//                   ),
//                   textAlign: TextAlign.center,
//                 ),
//                 SizedBox(height: responsive.getSpacing(10)),
//                 _gradientBtn(
//                   label: 'Browse',
//                   onTap: () => _pickImages(false),
//                   height: 36,
//                   fontSize: 12,
//                   padding: const EdgeInsets.symmetric(horizontal: 16),
//                 ),
//                 SizedBox(height: responsive.getSpacing(6)),
//                 Text(
//                   'Tip: Upload clear, well-lit photos with unit labels in frame',
//                   style: GoogleFonts.poppins(
//                     fontSize: responsive.getFontSize(11),
//                     color: AppColors.textMuted,
//                   ),
//                   textAlign: TextAlign.center,
//                 ),
//               ],
//             ),
//           ),
//         ),
//         if (widget.editingEvent != null) ...[
//           SizedBox(height: responsive.getSpacing(12)),
//           Row(
//             children: [
//               Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Transform.scale(
//                     scale: 0.9,
//                     child: Checkbox(
//                       value: _correctionMode,
//                       onChanged: (val) {
//                         setState(() {
//                           _correctionMode = val ?? false;
//                           if (!_correctionMode)
//                             _selectedImagesForCorrection.clear();
//                         });
//                       },
//                       activeColor: AppColors.accentBlue,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(4),
//                       ),
//                     ),
//                   ),
//                   Text(
//                     'Select images for correction',
//                     style: GoogleFonts.poppins(
//                       fontSize: responsive.getFontSize(13),
//                       fontWeight: FontWeight.w500,
//                       color: AppColors.textPrimary,
//                     ),
//                   ),
//                 ],
//               ),
//               if (_correctionMode) ...[
//                 const SizedBox(width: 10),
//                 _gradientBtn(
//                   label: 'Upload Selected',
//                   onTap: _selectedImagesForCorrection.isEmpty
//                       ? null
//                       : () => _handleUploadCorrection(),
//                   height: 36,
//                   fontSize: 12,
//                 ),
//               ],
//             ],
//           ),
//         ],
//         if (_siteImages.isNotEmpty || _existingSiteImageUrls.isNotEmpty) ...[
//           SizedBox(height: responsive.getSpacing(12)),
//           Wrap(
//             spacing: 12,
//             runSpacing: 12,
//             children: [
//               for (int i = 0; i < _existingSiteImageUrls.length; i++)
//                 _buildSiteImageThumbnail(
//                   responsive: responsive,
//                   networkUrl: _existingSiteImageUrls[i],
//                   index: i,
//                   isExisting: true,
//                   imageObject: {'url': _existingSiteImageUrls[i]},
//                 ),
//               for (int i = 0; i < _siteImages.length; i++)
//                 _buildSiteImageThumbnail(
//                   responsive: responsive,
//                   file: _siteImages[i],
//                   index: i,
//                   isExisting: false,
//                   imageObject: {'url': 'file://${_siteImages[i].path}'},
//                 ),
//             ],
//           ),
//         ],
//       ],
//     );
//   }

//   Widget _buildSiteImageThumbnail({
//     required ResponsiveHelper responsive,
//     File? file,
//     String? networkUrl,
//     required int index,
//     required bool isExisting,
//     required Map<String, dynamic> imageObject,
//   }) {
//     final bool isSelected = _selectedImagesForCorrection.contains(imageObject);
//     return GestureDetector(
//       onTap: () {
//         if (_correctionMode) {
//           setState(() {
//             if (isSelected)
//               _selectedImagesForCorrection.remove(imageObject);
//             else
//               _selectedImagesForCorrection.add(imageObject);
//           });
//           return;
//         }
//         if (isExisting)
//           _viewNetworkImageGallery(_existingSiteImageUrls, index);
//         else
//           _viewFileImageGallery(_siteImages, index);
//       },
//       child: SizedBox(
//         width: 128,
//         height: 128,
//         child: Stack(
//           children: [
//             ClipRRect(
//               borderRadius: BorderRadius.circular(10),
//               child: isExisting
//                   ? Image.network(
//                       networkUrl!,
//                       width: 128,
//                       height: 128,
//                       fit: BoxFit.cover,
//                     )
//                   : Image.file(
//                       file!,
//                       width: 128,
//                       height: 128,
//                       fit: BoxFit.cover,
//                     ),
//             ),
//             if (isSelected)
//               Positioned(
//                 top: 6,
//                 right: 6,
//                 child: Container(
//                   padding: const EdgeInsets.all(3),
//                   decoration: BoxDecoration(
//                     gradient: AppColors.gradient,
//                     shape: BoxShape.circle,
//                   ),
//                   child: const Icon(Icons.check, color: Colors.white, size: 14),
//                 ),
//               ),
//             if (!_correctionMode)
//               Positioned(
//                 top: 4,
//                 right: 4,
//                 child: GestureDetector(
//                   onTap: () => isExisting
//                       ? _removeExistingImage(index, false)
//                       : _removeImage(index, false),
//                   child: _closeBtn(),
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ═══════════════════════════════════════════════════════════════════════════
//   //  CORRECTION SECTION
//   // ═══════════════════════════════════════════════════════════════════════════

//   Widget _buildCorrectionSection(
//     BuildContext context,
//     ResponsiveHelper responsive,
//   ) {
//     if (widget.editingEvent == null) return const SizedBox.shrink();
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Correction Section',
//           style: GoogleFonts.poppins(
//             fontSize: responsive.getFontSize(15),
//             fontWeight: FontWeight.w600,
//             color: AppColors.textPrimary,
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(16)),
//         if (_workComparions.isNotEmpty) ...[
//           for (int i = 0; i < _workComparions.length; i++)
//             _buildComparisonBlock(
//               context: context,
//               responsive: responsive,
//               comp: _workComparions[i],
//               compIdx: i,
//             ),
//           Divider(color: AppColors.accentBlue.withOpacity(0.15)),
//           SizedBox(height: responsive.getSpacing(12)),
//           _buildSelectImageUploadBlock(
//             context: context,
//             responsive: responsive,
//             stageNumber: _workComparions.length + 1,
//             compId: null,
//           ),
//         ] else
//           _buildSelectImageUploadBlock(
//             context: context,
//             responsive: responsive,
//             stageNumber: 1,
//             compId: null,
//           ),
//       ],
//     );
//   }

//   Widget _buildComparisonBlock({
//     required BuildContext context,
//     required ResponsiveHelper responsive,
//     required Map<String, dynamic> comp,
//     required int compIdx,
//   }) {
//     final String compId = comp['_id'] ?? '';
//     final List selectImages = comp['selectImage'] ?? [];
//     final List correctedImages = comp['correctedImages'] ?? [];
//     final bool isWide = responsive.screenWidth > 700;
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         if (isWide)
//           Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Expanded(
//                 child: _buildSelectImagesColumn(
//                   responsive: responsive,
//                   compIdx: compIdx,
//                   compId: compId,
//                   selectImages: selectImages,
//                 ),
//               ),
//               SizedBox(width: responsive.getSpacing(24)),
//               Expanded(
//                 child: _buildRefactoredImagesColumn(
//                   responsive: responsive,
//                   compIdx: compIdx,
//                   compId: compId,
//                   correctedImages: correctedImages,
//                 ),
//               ),
//             ],
//           )
//         else
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _buildSelectImagesColumn(
//                 responsive: responsive,
//                 compIdx: compIdx,
//                 compId: compId,
//                 selectImages: selectImages,
//               ),
//               SizedBox(height: responsive.getSpacing(20)),
//               _buildRefactoredImagesColumn(
//                 responsive: responsive,
//                 compIdx: compIdx,
//                 compId: compId,
//                 correctedImages: correctedImages,
//               ),
//             ],
//           ),
//         Divider(
//           height: responsive.getSpacing(32),
//           color: AppColors.accentBlue.withOpacity(0.15),
//         ),
//       ],
//     );
//   }

//   Widget _buildSelectImagesColumn({
//     required ResponsiveHelper responsive,
//     required int compIdx,
//     required String compId,
//     required List selectImages,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Upload Select Images (Stage ${compIdx + 1})',
//           style: GoogleFonts.poppins(
//             fontSize: responsive.getFontSize(13),
//             fontWeight: FontWeight.w600,
//             color: AppColors.textPrimary,
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(6)),
//         _buildDashedFilePicker(
//           responsive: responsive,
//           onTap: () async {
//             final result = await FilePicker.platform.pickFiles(
//               type: FileType.image,
//               allowMultiple: true,
//             );
//             if (result != null) {
//               final files = result.paths.map((p) => File(p!)).toList();
//               await _handleUploadSelectImgManually(files, compId);
//             }
//           },
//         ),
//         SizedBox(height: responsive.getSpacing(14)),
//         Text(
//           'Stage ${compIdx + 1}: Selected Images for Correction',
//           style: GoogleFonts.poppins(
//             fontSize: responsive.getFontSize(13),
//             fontWeight: FontWeight.w600,
//             color: AppColors.textPrimary,
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(8)),
//         if (selectImages.isEmpty)
//           Text(
//             'No selected images available for this comparison.',
//             style: GoogleFonts.poppins(
//               fontSize: responsive.getFontSize(12),
//               color: AppColors.textMuted,
//             ),
//           )
//         else
//           Wrap(
//             spacing: 10,
//             runSpacing: 10,
//             children: selectImages.map<Widget>((img) {
//               final String imgId = img['_id'] ?? '';
//               final String url =
//                   img['plannedImage']?['url'] ?? img['url'] ?? '';
//               final String comment = img['comment'] ?? '';
//               final bool isEditing = _editingCommentId == imgId;
//               return SizedBox(
//                 width: 130,
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Stack(
//                       children: [
//                         ClipRRect(
//                           borderRadius: const BorderRadius.vertical(
//                             top: Radius.circular(8),
//                           ),
//                           child: Image.network(
//                             url,
//                             width: 130,
//                             height: 110,
//                             fit: BoxFit.cover,
//                             errorBuilder: (_, __, ___) => Container(
//                               width: 130,
//                               height: 110,
//                               color: AppColors.bgItem,
//                               child: const Icon(Icons.broken_image),
//                             ),
//                           ),
//                         ),
//                         Positioned(
//                           top: 4,
//                           right: 4,
//                           child: GestureDetector(
//                             onTap: () =>
//                                 _handleDeleteSelectImage(compId, imgId),
//                             child: _closeBtn(),
//                           ),
//                         ),
//                       ],
//                     ),
//                     Container(
//                       width: 130,
//                       decoration: BoxDecoration(
//                         color: AppColors.bgItem,
//                         border: Border.all(
//                           color: AppColors.accentBlue.withOpacity(0.15),
//                         ),
//                         borderRadius: const BorderRadius.vertical(
//                           bottom: Radius.circular(8),
//                         ),
//                       ),
//                       child: isEditing
//                           ? TextField(
//                               autofocus: true,
//                               controller: TextEditingController(
//                                 text: _tempComments[imgId] ?? comment,
//                               ),
//                               onChanged: (v) =>
//                                   setState(() => _tempComments[imgId] = v),
//                               onSubmitted: (v) => _handleUpdateComment(
//                                 compId,
//                                 imgId,
//                                 _tempComments[imgId] ?? '',
//                               ),
//                               decoration: const InputDecoration(
//                                 contentPadding: EdgeInsets.symmetric(
//                                   horizontal: 8,
//                                   vertical: 6,
//                                 ),
//                                 border: InputBorder.none,
//                                 hintText: 'Add a comment',
//                                 hintStyle: TextStyle(
//                                   fontSize: 11,
//                                   color: Colors.grey,
//                                 ),
//                               ),
//                               style: const TextStyle(fontSize: 11),
//                             )
//                           : GestureDetector(
//                               onTap: () => setState(() {
//                                 _editingCommentId = imgId;
//                                 _tempComments[imgId] = comment;
//                               }),
//                               child: Padding(
//                                 padding: const EdgeInsets.symmetric(
//                                   horizontal: 8,
//                                   vertical: 6,
//                                 ),
//                                 child: Row(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     ShaderMask(
//                                       shaderCallback: (b) =>
//                                           AppColors.gradient.createShader(b),
//                                       child: const Icon(
//                                         Icons.chat_bubble_outline,
//                                         size: 12,
//                                         color: Colors.white,
//                                       ),
//                                     ),
//                                     const SizedBox(width: 4),
//                                     Expanded(
//                                       child: Text(
//                                         comment.isEmpty
//                                             ? 'Add a comment'
//                                             : comment,
//                                         style: TextStyle(
//                                           fontSize: 11,
//                                           fontStyle: comment.isEmpty
//                                               ? FontStyle.italic
//                                               : FontStyle.normal,
//                                           color: comment.isEmpty
//                                               ? AppColors.textMuted
//                                               : AppColors.textPrimary,
//                                         ),
//                                         maxLines: 3,
//                                         overflow: TextOverflow.ellipsis,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                     ),
//                   ],
//                 ),
//               );
//             }).toList(),
//           ),
//       ],
//     );
//   }

//   Widget _buildRefactoredImagesColumn({
//     required ResponsiveHelper responsive,
//     required int compIdx,
//     required String compId,
//     required List correctedImages,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Upload Refactored Images (Stage ${compIdx + 1})',
//           style: GoogleFonts.poppins(
//             fontSize: responsive.getFontSize(13),
//             fontWeight: FontWeight.w600,
//             color: AppColors.textPrimary,
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(6)),
//         _buildDashedFilePicker(
//           responsive: responsive,
//           onTap: () async {
//             final result = await FilePicker.platform.pickFiles(
//               type: FileType.image,
//               allowMultiple: true,
//             );
//             if (result != null) {
//               final files = result.paths.map((p) => File(p!)).toList();
//               await _handleUploadCorrected(files, compId);
//             }
//           },
//         ),
//         SizedBox(height: responsive.getSpacing(14)),
//         Text(
//           'Stage ${compIdx + 1}: Refactored Outputs',
//           style: GoogleFonts.poppins(
//             fontSize: responsive.getFontSize(13),
//             fontWeight: FontWeight.w600,
//             color: AppColors.textPrimary,
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(8)),
//         if (correctedImages.isEmpty)
//           Text(
//             'No refactored images uploaded yet.',
//             style: GoogleFonts.poppins(
//               fontSize: responsive.getFontSize(12),
//               color: AppColors.textMuted,
//             ),
//           )
//         else
//           Wrap(
//             spacing: 10,
//             runSpacing: 10,
//             children: correctedImages.map<Widget>((img) {
//               final String imgId = img['_id'] ?? '';
//               final String url = img['url'] ?? '';
//               return SizedBox(
//                 width: 130,
//                 height: 130,
//                 child: Stack(
//                   children: [
//                     ClipRRect(
//                       borderRadius: BorderRadius.circular(8),
//                       child: Image.network(
//                         url,
//                         width: 130,
//                         height: 130,
//                         fit: BoxFit.cover,
//                         errorBuilder: (_, __, ___) => Container(
//                           width: 130,
//                           height: 130,
//                           color: AppColors.bgItem,
//                           child: const Icon(Icons.broken_image),
//                         ),
//                       ),
//                     ),
//                     Positioned(
//                       top: 4,
//                       right: 4,
//                       child: GestureDetector(
//                         onTap: () => _handleDeleteCorrected(compId, imgId),
//                         child: _closeBtn(),
//                       ),
//                     ),
//                   ],
//                 ),
//               );
//             }).toList(),
//           ),
//       ],
//     );
//   }

//   Widget _buildSelectImageUploadBlock({
//     required BuildContext context,
//     required ResponsiveHelper responsive,
//     required int stageNumber,
//     required String? compId,
//   }) {
//     return SizedBox(
//       width: responsive.screenWidth > 700
//           ? (responsive.screenWidth / 2) - 40
//           : double.infinity,
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Upload Select Images (Stage $stageNumber)',
//             style: GoogleFonts.poppins(
//               fontSize: responsive.getFontSize(13),
//               fontWeight: FontWeight.w600,
//               color: AppColors.textPrimary,
//             ),
//           ),
//           SizedBox(height: responsive.getSpacing(6)),
//           _buildDashedFilePicker(
//             responsive: responsive,
//             onTap: () async {
//               final result = await FilePicker.platform.pickFiles(
//                 type: FileType.image,
//                 allowMultiple: true,
//               );
//               if (result != null) {
//                 final files = result.paths.map((p) => File(p!)).toList();
//                 await _handleUploadSelectImgManually(files, compId);
//               }
//             },
//           ),
//           SizedBox(height: responsive.getSpacing(14)),
//           Text(
//             'Stage $stageNumber: Select Outputs',
//             style: GoogleFonts.poppins(
//               fontSize: responsive.getFontSize(13),
//               fontWeight: FontWeight.w600,
//               color: AppColors.textPrimary,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildDashedFilePicker({
//     required ResponsiveHelper responsive,
//     required VoidCallback onTap,
//     String? fileCountLabel,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         width: double.infinity,
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//         decoration: BoxDecoration(
//           color: AppColors.bgItem,
//           borderRadius: BorderRadius.circular(8),
//           border: Border.all(color: AppColors.accentBlue.withOpacity(0.3)),
//         ),
//         child: Row(
//           children: [
//             ShaderMask(
//               shaderCallback: (b) => AppColors.gradient.createShader(b),
//               child: const Icon(
//                 Icons.attach_file,
//                 size: 16,
//                 color: Colors.white,
//               ),
//             ),
//             const SizedBox(width: 6),
//             Expanded(
//               child: Text(
//                 fileCountLabel ?? 'Choose Files   No file chosen',
//                 style: GoogleFonts.poppins(
//                   fontSize: responsive.getFontSize(12),
//                   color: AppColors.textSecond,
//                 ),
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ═══════════════════════════════════════════════════════════════════════════
//   //  SUPERVISOR APPROVAL SECTION
//   // ═══════════════════════════════════════════════════════════════════════════

//   Widget _buildSupervisorApprovalSection(ResponsiveHelper responsive) {
//     final bool isWide = responsive.screenWidth > 700;

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // ── Planned vs Actual ────────────────────────────────────────────
//         Container(
//           padding: EdgeInsets.all(responsive.getSpacing(16)),
//           decoration: BoxDecoration(
//             color: AppColors.bgItem,
//             borderRadius: BorderRadius.circular(12),
//             border: Border.all(color: AppColors.accentBlue.withOpacity(0.2)),
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 'Planned vs Actual — Image Comparison',
//                 style: GoogleFonts.poppins(
//                   fontSize: responsive.getFontSize(14),
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.textPrimary,
//                 ),
//               ),
//               SizedBox(height: responsive.getSpacing(10)),
//               Wrap(
//                 spacing: 8,
//                 runSpacing: 8,
//                 children: [
//                   _gradientBtn(
//                     label: 'Pick Planned',
//                     onTap: _pickPlannedImages,
//                     height: 34,
//                     fontSize: 11,
//                     padding: const EdgeInsets.symmetric(horizontal: 10),
//                   ),
//                   _gradientBtn(
//                     label: 'Pick Actual',
//                     onTap: _pickActualImages,
//                     height: 34,
//                     fontSize: 11,
//                     padding: const EdgeInsets.symmetric(horizontal: 10),
//                   ),
//                   _gradientOutlineBtn(
//                     label: 'Reset',
//                     onTap: _resetComparisonImages,
//                     height: 34,
//                     fontSize: 11,
//                   ),
//                 ],
//               ),
//               SizedBox(height: responsive.getSpacing(16)),
//               Container(
//                 height: 160,
//                 width: double.infinity,
//                 decoration: BoxDecoration(
//                   color: AppColors.bgSurface,
//                   borderRadius: BorderRadius.circular(10),
//                   border: Border.all(
//                     color: AppColors.accentBlue.withOpacity(0.15),
//                   ),
//                 ),
//                 child: Center(
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       ShaderMask(
//                         shaderCallback: (b) =>
//                             AppColors.gradient.createShader(b),
//                         child: Icon(
//                           Icons.image_outlined,
//                           size: responsive.getIconSize(34),
//                           color: Colors.white,
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       Text(
//                         'Upload "Planned" and "Actual" images\nfor visual comparison.',
//                         textAlign: TextAlign.center,
//                         style: GoogleFonts.poppins(
//                           fontSize: responsive.getFontSize(12),
//                           color: AppColors.textSecond,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               if (_plannedImages.isNotEmpty || _actualImages.isNotEmpty) ...[
//                 SizedBox(height: responsive.getSpacing(16)),
//                 SizedBox(
//                   height: 150,
//                   child: Row(
//                     children: [
//                       if (_plannedImages.isNotEmpty)
//                         Expanded(
//                           child: Column(
//                             children: [
//                               Text(
//                                 'Planned',
//                                 style: GoogleFonts.poppins(
//                                   fontWeight: FontWeight.w600,
//                                   color: AppColors.textPrimary,
//                                 ),
//                               ),
//                               const SizedBox(height: 8),
//                               Expanded(
//                                 child: ListView.builder(
//                                   scrollDirection: Axis.horizontal,
//                                   itemCount: _plannedImages.length,
//                                   itemBuilder: (context, index) =>
//                                       GestureDetector(
//                                         onTap: () => _showImageGallery(
//                                           _plannedImages,
//                                           index,
//                                         ),
//                                         child: Container(
//                                           margin: const EdgeInsets.only(
//                                             right: 8,
//                                           ),
//                                           width: 100,
//                                           decoration: BoxDecoration(
//                                             borderRadius: BorderRadius.circular(
//                                               8,
//                                             ),
//                                             image: DecorationImage(
//                                               image: FileImage(
//                                                 _plannedImages[index],
//                                               ),
//                                               fit: BoxFit.cover,
//                                             ),
//                                           ),
//                                         ),
//                                       ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       if (_plannedImages.isNotEmpty && _actualImages.isNotEmpty)
//                         const SizedBox(width: 16),
//                       if (_actualImages.isNotEmpty)
//                         Expanded(
//                           child: Column(
//                             children: [
//                               Text(
//                                 'Actual',
//                                 style: GoogleFonts.poppins(
//                                   fontWeight: FontWeight.w600,
//                                   color: AppColors.textPrimary,
//                                 ),
//                               ),
//                               const SizedBox(height: 8),
//                               Expanded(
//                                 child: ListView.builder(
//                                   scrollDirection: Axis.horizontal,
//                                   itemCount: _actualImages.length,
//                                   itemBuilder: (context, index) =>
//                                       GestureDetector(
//                                         onTap: () => _showImageGallery(
//                                           _actualImages,
//                                           index,
//                                         ),
//                                         child: Container(
//                                           margin: const EdgeInsets.only(
//                                             right: 8,
//                                           ),
//                                           width: 100,
//                                           decoration: BoxDecoration(
//                                             borderRadius: BorderRadius.circular(
//                                               8,
//                                             ),
//                                             image: DecorationImage(
//                                               image: FileImage(
//                                                 _actualImages[index],
//                                               ),
//                                               fit: BoxFit.cover,
//                                             ),
//                                           ),
//                                         ),
//                                       ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                     ],
//                   ),
//                 ),
//               ],
//               SizedBox(height: responsive.getSpacing(8)),
//               Center(
//                 child: Text(
//                   'Tip: Use the slider to visually compare differences.',
//                   style: GoogleFonts.poppins(
//                     fontSize: responsive.getFontSize(11),
//                     color: AppColors.textMuted,
//                     fontStyle: FontStyle.italic,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(20)),

//         // ── Reviewer Details ─────────────────────────────────────────────
//         Text(
//           'Reviewer Details',
//           style: GoogleFonts.poppins(
//             fontSize: responsive.getFontSize(14),
//             fontWeight: FontWeight.w600,
//             color: AppColors.textPrimary,
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(12)),
//         isWide
//             ? Row(
//                 children: [
//                   Expanded(
//                     child: _readonlyInput(
//                       'Reviewer Name',
//                       'Name of Reviewer',
//                       responsive,
//                     ),
//                   ),
//                   SizedBox(width: responsive.getSpacing(16)),
//                   Expanded(
//                     child: _buildDateTimeInput(
//                       'Review Date & Time',
//                       responsive,
//                     ),
//                   ),
//                 ],
//               )
//             : Column(
//                 children: [
//                   _readonlyInput(
//                     'Reviewer Name',
//                     'Name of Reviewer',
//                     responsive,
//                   ),
//                   SizedBox(height: responsive.getSpacing(12)),
//                   _buildDateTimeInput('Review Date & Time', responsive),
//                 ],
//               ),
//         SizedBox(height: responsive.getSpacing(24)),

//         // ── Approval Actions ─────────────────────────────────────────────
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Text(
//               'Approval Actions',
//               style: GoogleFonts.poppins(
//                 fontSize: responsive.getFontSize(14),
//                 fontWeight: FontWeight.w600,
//                 color: AppColors.textPrimary,
//               ),
//             ),
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//               decoration: BoxDecoration(
//                 gradient: _approvalStatus == 'Approved'
//                     ? const LinearGradient(
//                         colors: [Color(0xFF10B981), Color(0xFF6EE7B7)],
//                         begin: Alignment.topCenter,
//                         end: Alignment.bottomCenter,
//                       )
//                     : _approvalStatus == 'Changes Required'
//                     ? AppColors.gradient
//                     : AppColors.gradient,
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: Text(
//                 _approvalStatus,
//                 style: GoogleFonts.poppins(
//                   color: Colors.white,
//                   fontSize: responsive.getFontSize(11),
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//           ],
//         ),
//         SizedBox(height: responsive.getSpacing(12)),
//         Row(
//           children: [
//             Expanded(
//               child: _approvalBtn(
//                 label: 'Pending',
//                 status: 'Pending',
//                 activeGradient: AppColors.gradient,
//               ),
//             ),
//             SizedBox(width: responsive.getSpacing(8)),
//             Expanded(
//               child: _approvalBtn(
//                 label: 'Approve',
//                 status: 'Approved',
//                 activeGradient: const LinearGradient(
//                   colors: [Color(0xFF10B981), Color(0xFF34D399)],
//                   begin: Alignment.topCenter,
//                   end: Alignment.bottomCenter,
//                 ),
//               ),
//             ),
//             SizedBox(width: responsive.getSpacing(8)),
//             Expanded(
//               child: _approvalBtn(
//                 label: 'Changes',
//                 status: 'Changes Required',
//                 activeGradient: AppColors.gradient,
//               ),
//             ),
//           ],
//         ),
//         SizedBox(height: responsive.getSpacing(24)),

//         // ── Remarks ──────────────────────────────────────────────────────
//         Text(
//           'Remarks/Observations',
//           style: GoogleFonts.poppins(
//             fontSize: responsive.getFontSize(14),
//             fontWeight: FontWeight.w600,
//             color: AppColors.textPrimary,
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(12)),
//         isWide
//             ? Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Expanded(child: _remarksField(responsive)),
//                   SizedBox(width: responsive.getSpacing(16)),
//                   Expanded(child: _gatekeepingDropdown(responsive)),
//                 ],
//               )
//             : Column(
//                 children: [
//                   _remarksField(responsive),
//                   SizedBox(height: responsive.getSpacing(16)),
//                   _gatekeepingDropdown(responsive),
//                 ],
//               ),
//       ],
//     );
//   }

//   Widget _approvalBtn({
//     required String label,
//     required String status,
//     required LinearGradient activeGradient,
//   }) {
//     final isActive = _approvalStatus == status;
//     return GestureDetector(
//       onTap: () => setState(() => _approvalStatus = status),
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 180),
//         height: 44,
//         decoration: BoxDecoration(
//           gradient: isActive ? activeGradient : null,
//           color: isActive ? null : AppColors.bgItem,
//           borderRadius: BorderRadius.circular(10),
//           border: Border.all(
//             color: isActive
//                 ? Colors.transparent
//                 : AppColors.accentBlue.withOpacity(0.25),
//           ),
//           boxShadow: isActive
//               ? [
//                   BoxShadow(
//                     color: AppColors.accentBlue.withOpacity(0.25),
//                     blurRadius: 8,
//                     offset: const Offset(0, 3),
//                   ),
//                 ]
//               : [],
//         ),
//         child: Center(
//           child: Text(
//             label,
//             style: GoogleFonts.poppins(
//               fontWeight: FontWeight.w600,
//               fontSize: 12,
//               color: isActive ? Colors.white : AppColors.textSecond,
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _readonlyInput(
//     String label,
//     String hint,
//     ResponsiveHelper responsive,
//   ) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: GoogleFonts.poppins(
//             fontWeight: FontWeight.w600,
//             fontSize: responsive.getFontSize(13),
//             color: AppColors.textPrimary,
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(4)),
//         TextFormField(
//           controller: _reviewerNameController,
//           style: GoogleFonts.poppins(color: AppColors.textPrimary),
//           decoration: InputDecoration(
//             border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: const BorderSide(
//                 color: AppColors.accentBlue,
//                 width: 1.5,
//               ),
//             ),
//             filled: true,
//             fillColor: AppColors.bgSurface,
//             hintText: hint,
//           ),
//           onChanged: (v) => setState(() => _supervisorName = v),
//         ),
//       ],
//     );
//   }

//   Widget _buildDateTimeInput(String label, ResponsiveHelper responsive) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: GoogleFonts.poppins(
//             fontWeight: FontWeight.w600,
//             fontSize: responsive.getFontSize(13),
//             color: AppColors.textPrimary,
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(4)),
//         TextFormField(
//           controller: _reviewDateController,
//           readOnly: true,
//           style: GoogleFonts.poppins(color: AppColors.textPrimary),
//           decoration: InputDecoration(
//             border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: const BorderSide(
//                 color: AppColors.accentBlue,
//                 width: 1.5,
//               ),
//             ),
//             filled: true,
//             fillColor: AppColors.bgSurface,
//             suffixIcon: ShaderMask(
//               shaderCallback: (b) => AppColors.gradient.createShader(b),
//               child: const Icon(
//                 Icons.calendar_today,
//                 size: 18,
//                 color: Colors.white,
//               ),
//             ),
//           ),
//           onTap: () async {
//             final date = await showDatePicker(
//               context: context,
//               initialDate: _selectedReviewDate,
//               firstDate: DateTime(2020),
//               lastDate: DateTime(2030),
//             );
//             if (date != null) {
//               final time = await showTimePicker(
//                 context: context,
//                 initialTime: TimeOfDay.fromDateTime(_selectedReviewDate),
//               );
//               if (time != null) {
//                 setState(() {
//                   _selectedReviewDate = DateTime(
//                     date.year,
//                     date.month,
//                     date.day,
//                     time.hour,
//                     time.minute,
//                   );
//                   _reviewDateController.text =
//                       '${date.day}-${date.month}-${date.year} '
//                       '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
//                 });
//               }
//             }
//           },
//         ),
//       ],
//     );
//   }

//   Widget _remarksField(ResponsiveHelper responsive) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Remarks / Observations',
//           style: GoogleFonts.poppins(
//             fontWeight: FontWeight.w600,
//             fontSize: responsive.getFontSize(13),
//             color: AppColors.textPrimary,
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(6)),
//         TextFormField(
//           maxLines: 4,
//           style: GoogleFonts.poppins(color: AppColors.textPrimary),
//           decoration: InputDecoration(
//             border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: const BorderSide(
//                 color: AppColors.accentBlue,
//                 width: 1.5,
//               ),
//             ),
//             filled: true,
//             fillColor: AppColors.bgSurface,
//             hintText: 'Note deviations, rework, or confirmation remarks...',
//             hintStyle: GoogleFonts.poppins(
//               color: AppColors.textMuted,
//               fontSize: 12,
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _gatekeepingDropdown(ResponsiveHelper responsive) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Gatekeeping (Workflow Interlock)',
//           style: GoogleFonts.poppins(
//             fontWeight: FontWeight.w600,
//             fontSize: responsive.getFontSize(13),
//             color: AppColors.textPrimary,
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(6)),
//         DropdownButtonFormField<String>(
//           value: 'BLOCK - Supervisor Watch',
//           decoration: InputDecoration(
//             border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: const BorderSide(
//                 color: AppColors.accentBlue,
//                 width: 1.5,
//               ),
//             ),
//             filled: true,
//             fillColor: AppColors.bgSurface,
//           ),
//           items: const [
//             DropdownMenuItem(
//               value: 'BLOCK - Supervisor Watch',
//               child: Text(
//                 'BLOCK to start work with Supervisor Watch',
//                 style: TextStyle(fontSize: 12),
//               ),
//             ),
//             DropdownMenuItem(
//               value: 'ALLOW - Material Arrival',
//               child: Text(
//                 'ALLOW to start work with Supervisor Watch',
//                 style: TextStyle(fontSize: 12),
//               ),
//             ),
//           ],
//           onChanged: (_) {},
//         ),
//         SizedBox(height: responsive.getSpacing(6)),
//         Text(
//           'Prevents workflow progress until supervisor approval is received.',
//           style: GoogleFonts.poppins(
//             fontSize: responsive.getFontSize(10),
//             color: AppColors.textMuted,
//             fontStyle: FontStyle.italic,
//           ),
//         ),
//       ],
//     );
//   }

//   // ═══════════════════════════════════════════════════════════════════════════
//   //  API HANDLERS (logic unchanged)
//   // ═══════════════════════════════════════════════════════════════════════════

//   Future<void> _handleUploadCorrection() async {
//     if (_selectedImagesForCorrection.isEmpty) return;
//     final scheduleId = widget.editingEvent?.scheduleId;
//     if (scheduleId == null) {
//       ToastHelper.showError('No schedule ID available');
//       return;
//     }
//     try {
//       final response = await WorkScheduleService.createCorrection(
//         scheduleId: scheduleId,
//         imageData: _selectedImagesForCorrection,
//       );
//       if (response.success && response.data != null) {
//         setState(() {
//           _workComparions = (response.data!['workComparison'] as List? ?? [])
//               .cast<Map<String, dynamic>>();
//           _selectedImagesForCorrection.clear();
//           _correctionMode = false;
//         });
//         ToastHelper.showSuccess('Correction uploaded successfully');
//       } else {
//         ToastHelper.showError(
//           response.message ?? 'Failed to upload correction',
//         );
//       }
//     } catch (_) {
//       ToastHelper.showError('Failed to upload correction');
//     }
//   }

//   Future<void> _handleUploadSelectImgManually(
//     List<File> files,
//     String? compId,
//   ) async {
//     final scheduleId = widget.editingEvent?.scheduleId;
//     if (scheduleId == null) {
//       ToastHelper.showError('No schedule ID available');
//       return;
//     }
//     if (compId == null || compId.isEmpty) {
//       ToastHelper.showError('No comparison ID — upload a correction first');
//       return;
//     }
//     try {
//       final response = await WorkScheduleService.uploadSelectImageManually(
//         scheduleId: scheduleId,
//         comparisonId: compId,
//         correctFiles: files,
//       );
//       if (response.success && response.data != null) {
//         setState(
//           () => _workComparions =
//               (response.data!['workComparison'] as List? ?? [])
//                   .cast<Map<String, dynamic>>(),
//         );
//         ToastHelper.showSuccess('Images uploaded');
//       } else {
//         ToastHelper.showError(response.message ?? 'Failed to upload images');
//       }
//     } catch (_) {
//       ToastHelper.showError('Failed to upload images');
//     }
//   }

//   Future<void> _handleUploadCorrected(List<File> files, String compId) async {
//     final scheduleId = widget.editingEvent?.scheduleId;
//     if (scheduleId == null) {
//       ToastHelper.showError('No schedule ID available');
//       return;
//     }
//     try {
//       final response = await WorkScheduleService.uploadCorrectedImage(
//         scheduleId: scheduleId,
//         comparisonId: compId,
//         files: files,
//       );
//       if (response.success && response.data != null) {
//         setState(
//           () => _workComparions =
//               (response.data!['workComparison'] as List? ?? [])
//                   .cast<Map<String, dynamic>>(),
//         );
//         ToastHelper.showSuccess('Refactored images uploaded');
//       } else {
//         ToastHelper.showError(
//           response.message ?? 'Failed to upload refactored images',
//         );
//       }
//     } catch (_) {
//       ToastHelper.showError('Failed to upload refactored images');
//     }
//   }

//   Future<void> _handleDeleteCorrected(String compId, String imageId) async {
//     final scheduleId = widget.editingEvent?.scheduleId;
//     if (scheduleId == null) {
//       ToastHelper.showError('No schedule ID available');
//       return;
//     }
//     try {
//       final response = await WorkScheduleService.deleteCorrectedImage(
//         scheduleId: scheduleId,
//         comparisonId: compId,
//         imageId: imageId,
//       );
//       if (response.success && response.data != null) {
//         setState(
//           () => _workComparions =
//               (response.data!['workComparison'] as List? ?? [])
//                   .cast<Map<String, dynamic>>(),
//         );
//         ToastHelper.showSuccess('Image deleted');
//       } else {
//         ToastHelper.showError(response.message ?? 'Failed to delete image');
//       }
//     } catch (_) {
//       ToastHelper.showError('Failed to delete image');
//     }
//   }

//   Future<void> _handleDeleteSelectImage(String compId, String selectId) async {
//     final scheduleId = widget.editingEvent?.scheduleId;
//     if (scheduleId == null) {
//       ToastHelper.showError('No schedule ID available');
//       return;
//     }
//     try {
//       final response = await WorkScheduleService.deleteSelectImage(
//         scheduleId: scheduleId,
//         comparisonId: compId,
//         selectId: selectId,
//       );
//       if (response.success && response.data != null) {
//         setState(
//           () => _workComparions =
//               (response.data!['workComparison'] as List? ?? [])
//                   .cast<Map<String, dynamic>>(),
//         );
//         ToastHelper.showSuccess('Image deleted');
//       } else {
//         ToastHelper.showError(response.message ?? 'Failed to delete image');
//       }
//     } catch (_) {
//       ToastHelper.showError('Failed to delete image');
//     }
//   }

//   Future<void> _handleUpdateComment(
//     String compId,
//     String imgId,
//     String comment,
//   ) async {
//     final scheduleId = widget.editingEvent?.scheduleId;
//     if (scheduleId == null) {
//       ToastHelper.showError('No schedule ID available');
//       return;
//     }
//     try {
//       final response = await WorkScheduleService.updateSelectImageComment(
//         scheduleId: scheduleId,
//         comparisonId: compId,
//         selectedImageId: imgId,
//         comment: comment,
//       );
//       if (response.success && response.data != null) {
//         setState(() {
//           _workComparions = (response.data!['workComparison'] as List? ?? [])
//               .cast<Map<String, dynamic>>();
//           _editingCommentId = null;
//         });
//         ToastHelper.showSuccess('Comment updated');
//       } else {
//         ToastHelper.showError(response.message ?? 'Failed to update comment');
//       }
//     } catch (_) {
//       ToastHelper.showError('Failed to update comment');
//     }
//   }

//   // ── Image helpers ──────────────────────────────────────────────────────────

//   Future<void> _pickImages(bool isDesign) async {
//     final result = await FilePicker.platform.pickFiles(
//       type: FileType.image,
//       allowMultiple: true,
//     );
//     if (result != null) {
//       setState(() {
//         final imgs = result.paths.map((p) => File(p!)).toList();
//         if (isDesign)
//           _designImages.addAll(imgs);
//         else
//           _siteImages.addAll(imgs);
//       });
//     }
//   }

//   void _removeImage(int index, bool isDesign) => setState(() {
//     if (isDesign)
//       _designImages.removeAt(index);
//     else
//       _siteImages.removeAt(index);
//   });

//   void _removeExistingImage(int index, bool isDesign) => setState(() {
//     if (isDesign)
//       _existingDesignImageUrls.removeAt(index);
//     else
//       _existingSiteImageUrls.removeAt(index);
//   });

//   void _showImageGallery(List<File> images, int initialIndex) =>
//       showImageGallery(context, images, initialIndex);

//   void _viewNetworkImageGallery(List<String> imageUrls, int initialIndex) =>
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => ImageGalleryViewer(
//             imageUrls: imageUrls,
//             initialIndex: initialIndex,
//           ),
//         ),
//       );

//   void _viewFileImageGallery(List<File> images, int initialIndex) {
//     final fileUrls = images.map((f) => 'file://${f.path}').toList();
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) =>
//             ImageGalleryViewer(imageUrls: fileUrls, initialIndex: initialIndex),
//       ),
//     );
//   }

//   Future<void> _pickPlannedImages() async {
//     final result = await FilePicker.platform.pickFiles(
//       type: FileType.image,
//       allowMultiple: true,
//     );
//     if (result != null)
//       setState(
//         () => _plannedImages.addAll(result.paths.map((p) => File(p!)).toList()),
//       );
//   }

//   Future<void> _pickActualImages() async {
//     final result = await FilePicker.platform.pickFiles(
//       type: FileType.image,
//       allowMultiple: true,
//     );
//     if (result != null)
//       setState(
//         () => _actualImages.addAll(result.paths.map((p) => File(p!)).toList()),
//       );
//   }

//   void _resetComparisonImages() => setState(() {
//     _plannedImages.clear();
//     _actualImages.clear();
//   });
// }

// // ═══════════════════════════════════════════════════════════════════════════════
// //  AddScheduleDialog
// // ═══════════════════════════════════════════════════════════════════════════════

// class AddScheduleDialog extends StatefulWidget {
//   const AddScheduleDialog({Key? key}) : super(key: key);
//   @override
//   State<AddScheduleDialog> createState() => _AddScheduleDialogState();
// }

// class _AddScheduleDialogState extends State<AddScheduleDialog> {
//   final _formKey = GlobalKey<FormState>();
//   final _dateController = TextEditingController();
//   final _unitController = TextEditingController();
//   final _descriptionController = TextEditingController();
//   final _materialsController = TextEditingController();
//   final _manpowerController = TextEditingController();
//   TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
//   TimeOfDay _endTime = const TimeOfDay(hour: 17, minute: 0);
//   String _status = 'planned';
//   DateTime _selectedDate = DateTime.now();

//   @override
//   void initState() {
//     super.initState();
//     _dateController.text =
//         '${_selectedDate.day}-${_selectedDate.month}-${_selectedDate.year}';
//   }

//   @override
//   void dispose() {
//     _dateController.dispose();
//     _unitController.dispose();
//     _descriptionController.dispose();
//     _materialsController.dispose();
//     _manpowerController.dispose();
//     super.dispose();
//   }

//   InputDecoration _inputDeco(String label) => InputDecoration(
//     labelText: label,
//     labelStyle: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecond),
//     border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//     focusedBorder: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(8),
//       borderSide: const BorderSide(color: AppColors.accentBlue, width: 1.5),
//     ),
//     filled: true,
//     fillColor: AppColors.bgSurface,
//   );

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);

//     return Dialog(
//       backgroundColor: AppColors.bgItem,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//       child: Container(
//         width: responsive.screenWidth * 0.9,
//         constraints: BoxConstraints(
//           maxHeight: MediaQuery.of(context).size.height * 0.85,
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             // ── Gradient header ───────────────────────────────────────
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//               decoration: const BoxDecoration(
//                 gradient: AppColors.gradient,
//                 borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//               ),
//               child: Row(
//                 children: [
//                   const Icon(Icons.schedule, color: Colors.white, size: 20),
//                   const SizedBox(width: 10),
//                   Text(
//                     'Daily Work Schedule',
//                     style: GoogleFonts.poppins(
//                       fontSize: responsive.getFontSize(16),
//                       fontWeight: FontWeight.w600,
//                       color: Colors.white,
//                     ),
//                   ),
//                   const Spacer(),
//                   GestureDetector(
//                     onTap: () => Navigator.pop(context),
//                     child: const Icon(
//                       Icons.close,
//                       color: Colors.white,
//                       size: 20,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             // ── Form body ─────────────────────────────────────────────
//             Flexible(
//               child: SingleChildScrollView(
//                 padding: EdgeInsets.all(responsive.getSpacing(16)),
//                 child: Form(
//                   key: _formKey,
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       TextFormField(
//                         controller: _dateController,
//                         readOnly: true,
//                         style: GoogleFonts.poppins(
//                           color: AppColors.textPrimary,
//                         ),
//                         decoration: _inputDeco('DATE (dd-mm-yyyy)').copyWith(
//                           suffixIcon: const Icon(
//                             Icons.calendar_today,
//                             color: AppColors.accentBlue,
//                           ),
//                         ),
//                         onTap: () async {
//                           final date = await showDatePicker(
//                             context: context,
//                             initialDate: _selectedDate,
//                             firstDate: DateTime(2020),
//                             lastDate: DateTime(2030),
//                           );
//                           if (date != null)
//                             setState(() {
//                               _selectedDate = date;
//                               _dateController.text =
//                                   '${date.day}-${date.month}-${date.year}';
//                             });
//                         },
//                       ),
//                       SizedBox(height: responsive.getSpacing(12)),
//                       TextFormField(
//                         controller: _unitController,
//                         style: GoogleFonts.poppins(
//                           color: AppColors.textPrimary,
//                         ),
//                         decoration: _inputDeco('ROOM / UNIT'),
//                         validator: (v) => v!.isEmpty ? 'Required' : null,
//                       ),
//                       SizedBox(height: responsive.getSpacing(12)),
//                       TextFormField(
//                         controller: _descriptionController,
//                         style: GoogleFonts.poppins(
//                           color: AppColors.textPrimary,
//                         ),
//                         decoration: _inputDeco('WORK DESCRIPTION'),
//                         validator: (v) => v!.isEmpty ? 'Required' : null,
//                       ),
//                       SizedBox(height: responsive.getSpacing(12)),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: TextFormField(
//                               readOnly: true,
//                               controller: TextEditingController(
//                                 text: _startTime.format(context),
//                               ),
//                               style: GoogleFonts.poppins(
//                                 color: AppColors.textPrimary,
//                               ),
//                               decoration: _inputDeco('START').copyWith(
//                                 suffixIcon: const Icon(
//                                   Icons.access_time,
//                                   color: AppColors.accentBlue,
//                                 ),
//                               ),
//                               onTap: () async {
//                                 final t = await showTimePicker(
//                                   context: context,
//                                   initialTime: _startTime,
//                                 );
//                                 if (t != null) setState(() => _startTime = t);
//                               },
//                             ),
//                           ),
//                           SizedBox(width: responsive.getSpacing(12)),
//                           Expanded(
//                             child: TextFormField(
//                               readOnly: true,
//                               controller: TextEditingController(
//                                 text: _endTime.format(context),
//                               ),
//                               style: GoogleFonts.poppins(
//                                 color: AppColors.textPrimary,
//                               ),
//                               decoration: _inputDeco('END').copyWith(
//                                 suffixIcon: const Icon(
//                                   Icons.access_time,
//                                   color: AppColors.accentBlue,
//                                 ),
//                               ),
//                               onTap: () async {
//                                 final t = await showTimePicker(
//                                   context: context,
//                                   initialTime: _endTime,
//                                 );
//                                 if (t != null) setState(() => _endTime = t);
//                               },
//                             ),
//                           ),
//                         ],
//                       ),
//                       SizedBox(height: responsive.getSpacing(12)),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: TextFormField(
//                               controller: _materialsController,
//                               style: GoogleFonts.poppins(
//                                 color: AppColors.textPrimary,
//                               ),
//                               decoration: _inputDeco('MATERIALS NEEDED'),
//                             ),
//                           ),
//                           SizedBox(width: responsive.getSpacing(12)),
//                           Expanded(
//                             child: TextFormField(
//                               controller: _manpowerController,
//                               style: GoogleFonts.poppins(
//                                 color: AppColors.textPrimary,
//                               ),
//                               decoration: _inputDeco('MANPOWER'),
//                               keyboardType: TextInputType.number,
//                             ),
//                           ),
//                         ],
//                       ),
//                       SizedBox(height: responsive.getSpacing(16)),
//                       DropdownButtonFormField<String>(
//                         value: _status,
//                         style: GoogleFonts.poppins(
//                           color: AppColors.textPrimary,
//                         ),
//                         decoration: _inputDeco('STATUS'),
//                         items: const [
//                           DropdownMenuItem(
//                             value: 'planned',
//                             child: Text('Planned'),
//                           ),
//                           DropdownMenuItem(
//                             value: 'in-progress',
//                             child: Text('In Progress'),
//                           ),
//                           DropdownMenuItem(
//                             value: 'completed',
//                             child: Text('Completed'),
//                           ),
//                         ],
//                         onChanged: (v) => setState(() => _status = v!),
//                       ),
//                       SizedBox(height: responsive.getSpacing(24)),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: _gradientOutlineBtn(
//                               label: 'Cancel',
//                               onTap: () => Navigator.pop(context),
//                               height: 46,
//                             ),
//                           ),
//                           SizedBox(width: responsive.getSpacing(12)),
//                           Expanded(
//                             child: _gradientBtn(
//                               label: 'Add Task',
//                               icon: Icons.add,
//                               onTap: () {
//                                 if (_formKey.currentState!.validate()) {
//                                   Navigator.pop(
//                                     context,
//                                     WorkEvent(
//                                       id: DateTime.now().millisecondsSinceEpoch
//                                           .toString(),
//                                       date: _dateController.text,
//                                       unit: _unitController.text,
//                                       description: _descriptionController.text,
//                                       startTime: _startTime.format(context),
//                                       endTime: _endTime.format(context),
//                                       materials: _materialsController.text,
//                                       manpower: _manpowerController.text,
//                                       status: _status,
//                                     ),
//                                   );
//                                 }
//                               },
//                               height: 46,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';

import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/work_event.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/views/common/image_gallery_page.dart';
import 'package:vertical_living/widgets/universal_image_gallery.dart';
import 'package:vertical_living/services/work/work_report_service.dart';
import 'package:vertical_living/services/work/work_schedule_apis.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/services/core/user_service.dart';
import 'package:dio/dio.dart';

import '../../widgets/image_gallery_viewer.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vertical_living/theme/app_colors.dart';

// ── Gradient filled button ────────────────────────────────────────────────────
Widget _gradientBtn({
  required String label,
  required VoidCallback? onTap,
  IconData? icon,
  double height = 44,
  double? width,
  double fontSize = 13,
  EdgeInsets? padding,
}) {
  return GestureDetector(
    onTap: onTap,
    child: AnimatedOpacity(
      opacity: onTap == null ? 0.5 : 1.0,
      duration: const Duration(milliseconds: 150),
      child: Container(
        height: height,
        width: width,
        padding:
            padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
        decoration: BoxDecoration(
          gradient: AppColors.gradient,
          borderRadius: BorderRadius.circular(12),
          boxShadow: onTap == null
              ? []
              : [
                  BoxShadow(
                    color: AppColors.accentBlue.withOpacity(0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: Colors.white, size: fontSize + 2),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// ── Outlined gradient border button ──────────────────────────────────────────
Widget _gradientOutlineBtn({
  required String label,
  required VoidCallback? onTap,
  IconData? icon,
  double height = 44,
  double fontSize = 13,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.accentBlue, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            ShaderMask(
              shaderCallback: (b) => AppColors.gradient.createShader(b),
              child: Icon(icon, color: Colors.white, size: fontSize + 2),
            ),
            const SizedBox(width: 6),
          ],
          ShaderMask(
            shaderCallback: (b) => AppColors.gradient.createShader(b),
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────

class AddEventsPage extends StatefulWidget {
  final DateTime? selectedDate;
  final WorkEvent? editingEvent;
  final Project? project;
  final String? selectedStaff;

  const AddEventsPage({
    Key? key,
    this.selectedDate,
    this.editingEvent,
    this.project,
    this.selectedStaff,
  }) : super(key: key);

  @override
  State<AddEventsPage> createState() => _AddEventsPageState();
}

class _AddEventsPageState extends State<AddEventsPage> {
  final List<WorkEvent> _schedules = [];
  bool _requestSupervisorApproval = false;
  final _reviewDateController = TextEditingController();
  final _reviewerNameController = TextEditingController();
  DateTime _selectedReviewDate = DateTime.now();
  String _selectedCarpenter = 'Assign Worker';
  String _supervisorName = '';
  String _plannedStartDate = 'Loading';
  List<File> _designImages = [];
  List<File> _siteImages = [];
  List<File> _plannedImages = [];
  List<File> _actualImages = [];
  List<String> _existingDesignImageUrls = [];
  List<String> _existingSiteImageUrls = [];

  bool _correctionMode = false;
  List<Map<String, dynamic>> _selectedImagesForCorrection = [];
  List<Map<String, dynamic>> _workComparions = [];
  String? _editingCommentId;
  Map<String, String> _tempComments = {};

  bool _isLoading = true;
  List<Map<String, dynamic>> _workers = [];
  Map<String, dynamic> _projectWork = {};
  Map<String, dynamic> _projectDetails = {};
  String _approvalStatus = 'Pending';

  @override
  void initState() {
    super.initState();
    _reviewDateController.text =
        '${_selectedReviewDate.day}-${_selectedReviewDate.month}-${_selectedReviewDate.year} '
        '${_selectedReviewDate.hour.toString().padLeft(2, '0')}:${_selectedReviewDate.minute.toString().padLeft(2, '0')}';
    if (widget.editingEvent != null) _loadAllDailyTasksForSchedule();
    _loadInitialData();
  }

  Future<void> _loadAllDailyTasksForSchedule() async {
    if (widget.editingEvent?.scheduleId == null) {
      _schedules.add(widget.editingEvent!);
      return;
    }
    try {
      final response = await WorkScheduleService.getDailySchedule(
        widget.project!.id,
      );
      if (response.success && response.data != null) {
        final responseData = response.data! as Map<String, dynamic>;
        final scheduleList = responseData['data'] as List? ?? [];
        for (var schedule in scheduleList) {
          if (schedule['_id'] == widget.editingEvent!.scheduleId) {
            final designPlanImages =
                schedule['designPlanImages'] as List? ?? [];
            final siteImages = schedule['siteImages'] as List? ?? [];
            setState(() {
              _existingDesignImageUrls = designPlanImages
                  .map((img) => img['url']?.toString() ?? '')
                  .where((url) => url.isNotEmpty)
                  .toList();
              _existingSiteImageUrls = siteImages
                  .map((img) => img['url']?.toString() ?? '')
                  .where((url) => url.isNotEmpty)
                  .toList();
              _workComparions = (schedule['workComparison'] as List? ?? [])
                  .cast<Map<String, dynamic>>();
            });
            final dailyTasks = schedule['dailyTasks'] as List? ?? [];
            for (var task in dailyTasks) {
              _schedules.add(
                WorkEvent(
                  id:
                      task['_id'] ??
                      DateTime.now().millisecondsSinceEpoch.toString(),
                  description:
                      task['workDescription'] ??
                      'Work description not Provided',
                  unit: task['room'] ?? 'General',
                  materials:
                      (task['materialsNeeded'] as List?)?.join(', ') ?? 'N/A',
                  startTime: task['startTime'] ?? '09:00',
                  endTime: task['endTime'] ?? '17:00',
                  manpower: task['manpower']?.toString() ?? '1',
                  status: task['status'] ?? 'planned',
                  date: task['datePlanned'] ?? DateTime.now().toIso8601String(),
                  scheduleId: schedule['_id'],
                ),
              );
            }
            break;
          }
        }
      }
    } catch (e) {
      _schedules.add(widget.editingEvent!);
    }
  }

  Future<void> _loadInitialData() async {
    if (widget.project?.id == null) {
      setState(() => _isLoading = false);
      return;
    }
    try {
      final currentUserName = await UserService.getCurrentUserName();
      if (currentUserName != null && currentUserName.isNotEmpty) {
        _supervisorName = currentUserName;
        _reviewerNameController.text = currentUserName;
      }
      final futures = await Future.wait([
        WorkScheduleService.getProjectWork(widget.project!.id),
        WorkScheduleService.getWorkers(
          widget.project!.organizationId ?? widget.project!.id,
        ),
        WorkScheduleService.getProjectDetails(widget.project!.id),
      ]);
      setState(() {
        if (futures[0].success && futures[0].data != null) {
          final d = futures[0].data! as Map<String, dynamic>;
          _projectWork = d['data'] ?? d;
        }
        if (futures[1].success && futures[1].data != null) {
          _workers = futures[1].data! as List<Map<String, dynamic>>;
        } else {
          _workers = [
            {
              'workerName': widget.project?.name ?? 'Project Worker',
              '_id': 'default',
            },
          ];
        }
        if (futures[2].success && futures[2].data != null) {
          final d = futures[2].data! as Map<String, dynamic>;
          _projectDetails = d['data'] ?? d;
          if (_projectDetails['createdAt'] != null) {
            try {
              final c = DateTime.parse(_projectDetails['createdAt']);
              _plannedStartDate = '${c.day}-${c.month}-${c.year}';
            } catch (_) {
              _plannedStartDate = DateTime.now().toString().split(' ')[0];
            }
          } else {
            _plannedStartDate = DateTime.now().toString().split(' ')[0];
          }
        } else {
          _plannedStartDate = DateTime.now().toString().split(' ')[0];
        }
        if (_workers.isNotEmpty) {
          final fw = _workers.first;
          _selectedCarpenter =
              fw['workerName'] ?? fw['name'] ?? 'Unknown Worker';
        } else {
          _selectedCarpenter = 'No Workers Available';
        }
        _isLoading = false;
      });
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _reviewDateController.dispose();
    _reviewerNameController.dispose();
    super.dispose();
  }

  Future<void> _generatePdf() async {
    if (widget.project?.id == null || widget.project!.id.isEmpty) {
      ToastHelper.showError('No project selected for PDF generation');
      return;
    }
    try {
      final response = await WorkScheduleService.generatePdf(
        projectId: widget.project!.id,
        scheduleId: widget.editingEvent?.scheduleId,
        data: {},
      );
      if (response.success) {
        ToastHelper.showSuccess('PDF generated successfully!');
      } else {
        ToastHelper.showError('PDF generation failed: ${response.message}');
      }
    } catch (e) {
      ToastHelper.showError('PDF generation failed: $e');
    }
  }

  Future<void> _saveWorkTask() async {
    if (widget.project?.id == null) {
      ToastHelper.showError('No project selected');
      return;
    }
    if (_schedules.isEmpty) {
      ToastHelper.showError('Please add at least one task');
      return;
    }
    final currentUserId = await UserService.getCurrentUserId();
    try {
      if (widget.editingEvent != null) {
        final dailyTasksData = _schedules.map((s) {
          String? correctDate;
          if (widget.selectedDate != null)
            correctDate = widget.selectedDate!.toIso8601String();
          final taskData = s.toJson();
          if (s.id.length != 24 ||
              !RegExp(r'^[0-9a-fA-F]{24}$').hasMatch(s.id)) {
            taskData.remove('_id');
          } else {
            taskData['_id'] = s.id;
          }
          if (correctDate != null) {
            taskData['datePlanned'] = correctDate;
          } else if (taskData['datePlanned'] == null) {
            taskData['datePlanned'] = DateTime.now().toIso8601String();
          } else {
            final ed = taskData['datePlanned'].toString();
            if (!ed.contains('T') || !ed.contains('Z')) {
              try {
                taskData['datePlanned'] = DateTime.parse(ed).toIso8601String();
              } catch (_) {
                taskData['datePlanned'] = DateTime.now().toIso8601String();
              }
            }
          }
          return taskData;
        }).toList();

        final projectAssigneeData = {
          'projectName': _projectWork['projectName'] ?? 'hall',
          'siteAddress': _projectWork['siteAddress'] ?? '',
          'designReferenceId':
              _projectWork['designReferenceId'] ?? 'hal-work-2',
          'carpenterName': null,
          'carpenterUIName': _selectedCarpenter,
          'supervisorName': _supervisorName.isNotEmpty
              ? _supervisorName
              : 'kavya',
          'plannedStartDate':
              widget.selectedDate?.toIso8601String() ??
              DateTime.now().toIso8601String(),
        };
        final supervisorCheckData = {
          'reviewerName': _supervisorName.isNotEmpty
              ? _supervisorName
              : 'kavya',
          'reviewerId': currentUserId,
          'reviewDateTime': DateTime.now().toIso8601String().replaceAll(
            '.000Z',
            '',
          ),
          'status': _approvalStatus.toLowerCase() == 'approved'
              ? 'approved'
              : _approvalStatus.toLowerCase() == 'changes required'
              ? 'needs_changes'
              : 'pending',
          'remarks': '',
          'gatekeeping': 'allow_with_watch',
        };

        final response = await WorkScheduleService.updateEvent(
          projectId: widget.project!.id,
          taskId: widget.editingEvent!.scheduleId ?? widget.editingEvent!.id,
          projectAssignee: projectAssigneeData,
          supervisorCheck: supervisorCheckData,
          dailyTasks: dailyTasksData,
          siteImages: _siteImages,
          designPlanImages: _designImages,
        );

        if (response.success) {
          ToastHelper.showSuccess('Task updated successfully');
          if (mounted) Navigator.of(context).pop(true);
        } else if (response.statusCode == 404) {
          final createResponse = await WorkScheduleService.createDailySchedule(
            projectId: widget.project!.id,
            projectAssignee: projectAssigneeData,
            supervisorCheck: supervisorCheckData,
            dailyTasks: dailyTasksData,
            siteImages: _siteImages,
            designPlanImages: _designImages,
          );
          if (createResponse.success) {
            ToastHelper.showSuccess('Task created successfully (fallback)');
            if (mounted) Navigator.of(context).pop(true);
          } else {
            ToastHelper.showError(
              'Failed to create task: ${createResponse.message}',
            );
          }
        } else {
          ToastHelper.showError('Failed to update task: ${response.message}');
        }
      } else {
        final dailyTasksData = _schedules.map((s) {
          String? correctDate;
          if (widget.selectedDate != null)
            correctDate = widget.selectedDate!.toIso8601String();
          final taskData = s.toJson();
          taskData.remove('_id');
          if (correctDate != null) {
            taskData['datePlanned'] = correctDate;
          } else if (taskData['datePlanned'] == null) {
            taskData['datePlanned'] = DateTime.now().toIso8601String();
          } else {
            final ed = taskData['datePlanned'].toString();
            if (!ed.contains('T') || !ed.contains('Z')) {
              try {
                taskData['datePlanned'] = DateTime.parse(ed).toIso8601String();
              } catch (_) {
                taskData['datePlanned'] = DateTime.now().toIso8601String();
              }
            }
          }
          return taskData;
        }).toList();

        String? carpenterObjectId;
        for (final worker in _workers) {
          if (worker['workerName'] == _selectedCarpenter) {
            carpenterObjectId = worker['_id'];
            break;
          }
        }

        final projectAssigneeData = {
          'projectName': _projectWork['projectName'] ?? 'hall',
          'siteAddress': _projectWork['siteAddress'] ?? '',
          'designReferenceId':
              _projectWork['designReferenceId'] ?? 'hal-work-1',
          'carpenterName': carpenterObjectId ?? _workers.first['_id'],
          'supervisorName': _supervisorName.isNotEmpty
              ? _supervisorName
              : 'kavya',
          'plannedStartDate':
              widget.selectedDate?.toIso8601String() ??
              DateTime.now().toIso8601String(),
        };
        final supervisorCheckData = {
          'reviewerName': _supervisorName.isNotEmpty
              ? _supervisorName
              : 'kavya',
          'reviewerId': currentUserId,
          'reviewDateTime': DateTime.now().toIso8601String(),
          'status': _approvalStatus.toLowerCase().replaceAll(' ', '_'),
          'remarks': '',
          'gatekeeping': _approvalStatus.toLowerCase() == 'pending'
              ? 'block'
              : 'allow_with_watch',
        };

        final response = await WorkScheduleService.createDailySchedule(
          projectId: widget.project!.id,
          projectAssignee: projectAssigneeData,
          supervisorCheck: supervisorCheckData,
          dailyTasks: dailyTasksData,
          siteImages: _siteImages,
          designPlanImages: _designImages,
        );

        if (response.success) {
          ToastHelper.showSuccess('Work task saved successfully');
          if (mounted) Navigator.of(context).pop(true);
        } else {
          ToastHelper.showError(
            'Failed to save work task: ${response.message}',
          );
        }
      }
    } catch (e) {
      final errorMessage = e is DioException
          ? ApiService.getDetailedErrorMessage(e)
          : (e.toString().contains('Exception: ')
                ? e.toString().replaceFirst('Exception: ', '')
                : 'Error saving work task. Please try again.');
      ToastHelper.showError(errorMessage);
    }
  }

  Future<void> _deleteTask(WorkEvent task) async {
    if (task.scheduleId != null && task.id.length == 24) {
      try {
        final response = await WorkScheduleService.deleteDailyTask(
          task.scheduleId!,
          task.id,
        );
        if (response.success) {
          setState(() => _schedules.remove(task));
          ToastHelper.showSuccess('Task deleted successfully');
        } else {
          ToastHelper.showError('Failed to delete task');
        }
      } catch (_) {
        ToastHelper.showError('Error deleting task');
      }
    } else {
      setState(() => _schedules.remove(task));
    }
  }

  Future<void> _showAddScheduleDialog() async {
    final newSchedule = await showDialog<WorkEvent>(
      context: context,
      builder: (context) => const AddScheduleDialog(),
    );
    if (newSchedule != null) setState(() => _schedules.add(newSchedule));
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  BUILD
  // ═══════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.bgItem,
        appBar: _buildAppBar(responsive),
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.accentBlue),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: _buildAppBar(responsive),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: responsive.getAdaptivePadding(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle('Project Info'),
              _card(_buildProjectInfoFields(context, responsive)),
              const SizedBox(height: 20),
              _sectionTitle('Daily Work Schedule'),
              _card(_buildWorkScheduleSection(context, responsive)),
              const SizedBox(height: 20),
              _sectionTitle('Design Images'),
              _card(
                _buildImageUploadArea(
                  context,
                  responsive,
                  'Upload design images',
                  true,
                ),
              ),
              const SizedBox(height: 20),
              _sectionTitle('Site Images'),
              _card(_buildSiteImagesSection(context, responsive)),
              // const SizedBox(height: 20),
              // _card(_buildCorrectionSection(context, responsive)),
              // const SizedBox(height: 20),
              // _sectionTitle('Supervisor Approval'),
              _buildSupervisorApprovalSection(responsive),
              const SizedBox(height: 30),
              _bottomButtons(responsive),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar(ResponsiveHelper responsive) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.transparent,
      flexibleSpace: Container(
        decoration: const BoxDecoration(gradient: AppColors.gradient),
      ),
      title: Text(
        'Add Events',
        style: GoogleFonts.poppins(
          fontWeight: FontWeight.w600,
          fontSize: responsive.getFontSize(18),
          color: Colors.white,
        ),
      ),
      actions: widget.editingEvent != null
          ? [
              IconButton(
                onPressed: _generatePdf,
                icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
              ),
            ]
          : null,
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  Widget _card(Widget child) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.bgSurface,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: AppColors.accentBlue.withOpacity(0.08),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: child,
  );

  Widget _sectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    ),
  );

  Widget _bottomButtons(ResponsiveHelper responsive) => Row(
    children: [
      Expanded(
        child: _gradientOutlineBtn(
          label: 'Cancel',
          onTap: () => Navigator.pop(context),
          height: 48,
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: _gradientBtn(
          label: widget.editingEvent != null ? 'Update Event' : 'Save Event',
          onTap: () async => await _saveWorkTask(),
          height: 48,
          fontSize: 14,
        ),
      ),
    ],
  );

  // ═══════════════════════════════════════════════════════════════════════════
  //  PROJECT INFO
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildProjectInfoFields(
    BuildContext context,
    ResponsiveHelper responsive,
  ) {
    final isWide = responsive.screenWidth > 600;
    return isWide
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Project Information',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildInfoRow(
                      'Project Name',
                      _projectWork['projectName'] ?? 'N/A',
                      responsive,
                    ),
                    const SizedBox(height: 8),
                    _buildInfoRow(
                      'Location',
                      _projectWork['siteAddress']?.isNotEmpty == true
                          ? _projectWork['siteAddress']
                          : '',
                      responsive,
                    ),
                    const SizedBox(height: 8),
                    _buildInfoRow(
                      'Reference No.',
                      _projectWork['designReferenceId'] ?? 'N/A',
                      responsive,
                    ),
                    const SizedBox(height: 8),
                    _buildInfoRow(
                      'Planned Start Date',
                      _plannedStartDate,
                      responsive,
                    ),
                  ],
                ),
              ),
              SizedBox(width: responsive.getSpacing(24)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Assignment Details',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: responsive.getSpacing(12)),
                    _buildCarpenterDropdown(responsive),
                    SizedBox(height: responsive.getSpacing(12)),
                    _buildInfoRow(
                      'Supervisor Name',
                      _supervisorName,
                      responsive,
                    ),
                    SizedBox(height: responsive.getSpacing(12)),
                    _buildInfoRow(
                      'Planned Start Date',
                      _plannedStartDate,
                      responsive,
                    ),
                  ],
                ),
              ),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Project Details',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: responsive.getSpacing(12)),
              _buildInfoRow(
                'Project Name',
                _projectWork['projectName'] ?? 'N/A',
                responsive,
              ),
              SizedBox(height: responsive.getSpacing(12)),
              _buildInfoRow(
                'Location',
                _projectWork['siteAddress']?.isNotEmpty == true
                    ? _projectWork['siteAddress']
                    : '',
                responsive,
              ),
              SizedBox(height: responsive.getSpacing(12)),
              _buildInfoRow(
                'Reference No.',
                _projectWork['designReferenceId'] ?? 'N/A',
                responsive,
              ),
              SizedBox(height: responsive.getSpacing(20)),
              Text(
                'Assignment Details',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: responsive.getSpacing(12)),
              _buildCarpenterDropdown(responsive),
              SizedBox(height: responsive.getSpacing(12)),
              _buildInfoRow('Supervisor Name', _supervisorName, responsive),
              SizedBox(height: responsive.getSpacing(12)),
              _buildInfoRow(
                'Planned Start Date',
                _plannedStartDate,
                responsive,
              ),
            ],
          );
  }

  Widget _buildCarpenterDropdown(ResponsiveHelper responsive) {
    final workerNames = _workers
        .map((w) => w['workerName'] ?? w['name'] ?? 'Unknown Worker')
        .toList()
        .cast<String>();
    if (workerNames.isEmpty) workerNames.add('No Workers Available');
    if (!workerNames.contains(_selectedCarpenter))
      _selectedCarpenter = workerNames.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Assign Carpenter',
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: AppColors.textSecond,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        DropdownButtonFormField<String>(
          value: _selectedCarpenter,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                color: AppColors.accentBlue,
                width: 1.5,
              ),
            ),
          ),
          items: workerNames
              .map((n) => DropdownMenuItem(value: n, child: Text(n)))
              .toList(),
          onChanged: (v) => setState(() => _selectedCarpenter = v!),
        ),
      ],
    );
  }

  Widget _buildInfoRow(
    String label,
    String value,
    ResponsiveHelper responsive,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: responsive.getFontSize(12),
            color: AppColors.textSecond,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: responsive.getSpacing(4)),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: responsive.getFontSize(14),
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  WORK SCHEDULE SECTION
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildWorkScheduleSection(
    BuildContext context,
    ResponsiveHelper responsive,
  ) {
    return Column(
      children: [
        // ── Header: title + buttons — no overflow ────────────────────────
        Row(
          children: [
            Expanded(
              child: Text(
                'Work Schedules',
                style: GoogleFonts.poppins(
                  fontSize: responsive.getFontSize(15),
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            _gradientBtn(
              label: 'Add Task',
              icon: Icons.add,
              onTap: _showAddScheduleDialog,
              height: 36,
              fontSize: 12,
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            const SizedBox(width: 6),
            _gradientOutlineBtn(
              label: 'Clear',
              onTap: () => setState(() => _schedules.clear()),
              height: 36,
              fontSize: 12,
            ),
          ],
        ),
        SizedBox(height: responsive.getSpacing(16)),
        if (_schedules.isEmpty)
          Container(
            padding: EdgeInsets.all(responsive.getSpacing(32)),
            child: Column(
              children: [
                ShaderMask(
                  shaderCallback: (b) => AppColors.gradient.createShader(b),
                  child: Icon(
                    Icons.schedule,
                    size: responsive.getIconSize(48),
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: responsive.getSpacing(16)),
                Text(
                  'No schedules added yet',
                  style: GoogleFonts.poppins(
                    color: AppColors.textSecond,
                    fontSize: responsive.getFontSize(15),
                  ),
                ),
                SizedBox(height: responsive.getSpacing(8)),
                Text(
                  'Click "Add Task" to create your first work schedule',
                  style: GoogleFonts.poppins(
                    color: AppColors.textMuted,
                    fontSize: responsive.getFontSize(12),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        else
          Column(
            children: _schedules
                .map((s) => _buildScheduleCard(s, responsive))
                .toList(),
          ),
      ],
    );
  }

  Widget _buildScheduleCard(WorkEvent schedule, ResponsiveHelper responsive) {
    return Container(
      margin: EdgeInsets.only(bottom: responsive.getSpacing(12)),
      padding: EdgeInsets.all(responsive.getSpacing(14)),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        border: Border.all(color: AppColors.accentBlue.withOpacity(0.2)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  schedule.description,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: responsive.getFontSize(13),
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  schedule.status,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: responsive.getFontSize(10),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () => _deleteTask(schedule),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppColors.accentBlue.withOpacity(0.4),
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: ShaderMask(
                      shaderCallback: (b) => AppColors.gradient.createShader(b),
                      child: const Icon(
                        Icons.delete_outline,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: responsive.getSpacing(8)),
          Text(
            'Room: ${schedule.unit}',
            style: GoogleFonts.poppins(
              fontSize: responsive.getFontSize(12),
              color: AppColors.textSecond,
            ),
          ),
          Text(
            'Time: ${schedule.startTime} - ${schedule.endTime}',
            style: GoogleFonts.poppins(
              fontSize: responsive.getFontSize(12),
              color: AppColors.textSecond,
            ),
          ),
          Text(
            'Materials: ${schedule.materials}',
            style: GoogleFonts.poppins(
              fontSize: responsive.getFontSize(12),
              color: AppColors.textSecond,
            ),
          ),
          Text(
            'Manpower: ${schedule.manpower}',
            style: GoogleFonts.poppins(
              fontSize: responsive.getFontSize(12),
              color: AppColors.textSecond,
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  IMAGE UPLOAD AREA (Design images)
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildImageUploadArea(
    BuildContext context,
    ResponsiveHelper responsive,
    String text,
    bool isDesign,
  ) {
    final List<File> newImages = isDesign ? _designImages : _siteImages;
    final List<String> existingImageUrls = isDesign
        ? _existingDesignImageUrls
        : _existingSiteImageUrls;
    final int total = newImages.length + existingImageUrls.length;

    return Column(
      children: [
        GestureDetector(
          onTap: () => _pickImages(isDesign),
          child: Container(
            height: 120,
            decoration: BoxDecoration(
              color: AppColors.bgItem,
              border: Border.all(color: AppColors.accentBlue.withOpacity(0.3)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ShaderMask(
                    shaderCallback: (b) => AppColors.gradient.createShader(b),
                    child: Icon(
                      Icons.cloud_upload,
                      size: responsive.getIconSize(28),
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: responsive.getSpacing(6)),
                  Text(
                    text,
                    style: GoogleFonts.poppins(
                      color: AppColors.textSecond,
                      fontSize: responsive.getFontSize(12),
                    ),
                  ),
                  SizedBox(height: responsive.getSpacing(8)),
                  _gradientBtn(
                    label: 'Browse',
                    icon: Icons.folder_open,
                    onTap: () => _pickImages(isDesign),
                    height: 36,
                    fontSize: 12,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (total > 0) ...[
          SizedBox(height: responsive.getSpacing(8)),
          SizedBox(
            height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: total,
              itemBuilder: (context, index) {
                if (index < existingImageUrls.length) {
                  return GestureDetector(
                    onTap: () =>
                        _viewNetworkImageGallery(existingImageUrls, index),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      width: 80,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        image: DecorationImage(
                          image: NetworkImage(existingImageUrls[index]),
                          fit: BoxFit.cover,
                        ),
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            top: 4,
                            right: 4,
                            child: GestureDetector(
                              onTap: () =>
                                  _removeExistingImage(index, isDesign),
                              child: _closeBtn(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                } else {
                  final fi = index - existingImageUrls.length;
                  return GestureDetector(
                    onTap: () => _viewFileImageGallery(newImages, fi),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      width: 80,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        image: DecorationImage(
                          image: FileImage(newImages[fi]),
                          fit: BoxFit.cover,
                        ),
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            top: 4,
                            right: 4,
                            child: GestureDetector(
                              onTap: () => _removeImage(fi, isDesign),
                              child: _closeBtn(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _closeBtn() => Container(
    padding: const EdgeInsets.all(2),
    decoration: BoxDecoration(
      gradient: AppColors.gradient,
      shape: BoxShape.circle,
    ),
    child: const Icon(Icons.close, size: 14, color: Colors.white),
  );

  // ═══════════════════════════════════════════════════════════════════════════
  //  SITE IMAGES SECTION
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildSiteImagesSection(
    BuildContext context,
    ResponsiveHelper responsive,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Header: no overflow ──────────────────────────────────────────
        Row(
          children: [
            Expanded(
              child: Text(
                'Site / Actual Images',
                style: GoogleFonts.poppins(
                  fontSize: responsive.getFontSize(14),
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            _gradientBtn(
              label: 'Upload',
              icon: Icons.upload,
              onTap: () => _pickImages(false),
              height: 36,
              fontSize: 11,
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
          ],
        ),
        SizedBox(height: responsive.getSpacing(12)),
        GestureDetector(
          onTap: () => _pickImages(false),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(responsive.getSpacing(24)),
            decoration: BoxDecoration(
              color: AppColors.bgItem,
              border: Border.all(color: AppColors.accentBlue.withOpacity(0.3)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ShaderMask(
                  shaderCallback: (b) => AppColors.gradient.createShader(b),
                  child: const Icon(
                    Icons.add_photo_alternate,
                    size: 32,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Drag & drop site/progress images here or',
                  style: GoogleFonts.poppins(
                    fontSize: responsive.getFontSize(13),
                    color: AppColors.textSecond,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: responsive.getSpacing(10)),
                _gradientBtn(
                  label: 'Browse',
                  onTap: () => _pickImages(false),
                  height: 36,
                  fontSize: 12,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                SizedBox(height: responsive.getSpacing(6)),
                Text(
                  'Tip: Upload clear, well-lit photos with unit labels in frame',
                  style: GoogleFonts.poppins(
                    fontSize: responsive.getFontSize(11),
                    color: AppColors.textMuted,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        if (widget.editingEvent != null) ...[
          SizedBox(height: responsive.getSpacing(12)),
          // ── Correction mode row: no overflow ────────────────────────
          Row(
            children: [
              Transform.scale(
                scale: 0.9,
                child: Checkbox(
                  value: _correctionMode,
                  onChanged: (val) {
                    setState(() {
                      _correctionMode = val ?? false;
                      if (!_correctionMode)
                        _selectedImagesForCorrection.clear();
                    });
                  },
                  activeColor: AppColors.accentBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  'Select for correction',
                  style: GoogleFonts.poppins(
                    fontSize: responsive.getFontSize(13),
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (_correctionMode) ...[
                const SizedBox(width: 8),
                _gradientBtn(
                  label: 'Upload Selected',
                  onTap: _selectedImagesForCorrection.isEmpty
                      ? null
                      : () => _handleUploadCorrection(),
                  height: 36,
                  fontSize: 11,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
              ],
            ],
          ),
        ],
        if (_siteImages.isNotEmpty || _existingSiteImageUrls.isNotEmpty) ...[
          SizedBox(height: responsive.getSpacing(12)),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (int i = 0; i < _existingSiteImageUrls.length; i++)
                _buildSiteImageThumbnail(
                  responsive: responsive,
                  networkUrl: _existingSiteImageUrls[i],
                  index: i,
                  isExisting: true,
                  imageObject: {'url': _existingSiteImageUrls[i]},
                ),
              for (int i = 0; i < _siteImages.length; i++)
                _buildSiteImageThumbnail(
                  responsive: responsive,
                  file: _siteImages[i],
                  index: i,
                  isExisting: false,
                  imageObject: {'url': 'file://${_siteImages[i].path}'},
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildSiteImageThumbnail({
    required ResponsiveHelper responsive,
    File? file,
    String? networkUrl,
    required int index,
    required bool isExisting,
    required Map<String, dynamic> imageObject,
  }) {
    final bool isSelected = _selectedImagesForCorrection.contains(imageObject);
    return GestureDetector(
      onTap: () {
        if (_correctionMode) {
          setState(() {
            if (isSelected)
              _selectedImagesForCorrection.remove(imageObject);
            else
              _selectedImagesForCorrection.add(imageObject);
          });
          return;
        }
        if (isExisting)
          _viewNetworkImageGallery(_existingSiteImageUrls, index);
        else
          _viewFileImageGallery(_siteImages, index);
      },
      child: SizedBox(
        width: 128,
        height: 128,
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: isExisting
                  ? Image.network(
                      networkUrl!,
                      width: 128,
                      height: 128,
                      fit: BoxFit.cover,
                    )
                  : Image.file(
                      file!,
                      width: 128,
                      height: 128,
                      fit: BoxFit.cover,
                    ),
            ),
            if (isSelected)
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 14),
                ),
              ),
            if (!_correctionMode)
              Positioned(
                top: 4,
                right: 4,
                child: GestureDetector(
                  onTap: () => isExisting
                      ? _removeExistingImage(index, false)
                      : _removeImage(index, false),
                  child: _closeBtn(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  CORRECTION SECTION
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildCorrectionSection(
    BuildContext context,
    ResponsiveHelper responsive,
  ) {
    if (widget.editingEvent == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Correction Section',
          style: GoogleFonts.poppins(
            fontSize: responsive.getFontSize(15),
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: responsive.getSpacing(16)),
        if (_workComparions.isNotEmpty) ...[
          for (int i = 0; i < _workComparions.length; i++)
            _buildComparisonBlock(
              context: context,
              responsive: responsive,
              comp: _workComparions[i],
              compIdx: i,
            ),
          Divider(color: AppColors.accentBlue.withOpacity(0.15)),
          SizedBox(height: responsive.getSpacing(12)),
          _buildSelectImageUploadBlock(
            context: context,
            responsive: responsive,
            stageNumber: _workComparions.length + 1,
            compId: null,
          ),
        ] else
          _buildSelectImageUploadBlock(
            context: context,
            responsive: responsive,
            stageNumber: 1,
            compId: null,
          ),
      ],
    );
  }

  Widget _buildComparisonBlock({
    required BuildContext context,
    required ResponsiveHelper responsive,
    required Map<String, dynamic> comp,
    required int compIdx,
  }) {
    final String compId = comp['_id'] ?? '';
    final List selectImages = comp['selectImage'] ?? [];
    final List correctedImages = comp['correctedImages'] ?? [];
    final bool isWide = responsive.screenWidth > 700;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isWide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildSelectImagesColumn(
                  responsive: responsive,
                  compIdx: compIdx,
                  compId: compId,
                  selectImages: selectImages,
                ),
              ),
              SizedBox(width: responsive.getSpacing(24)),
              Expanded(
                child: _buildRefactoredImagesColumn(
                  responsive: responsive,
                  compIdx: compIdx,
                  compId: compId,
                  correctedImages: correctedImages,
                ),
              ),
            ],
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSelectImagesColumn(
                responsive: responsive,
                compIdx: compIdx,
                compId: compId,
                selectImages: selectImages,
              ),
              SizedBox(height: responsive.getSpacing(20)),
              _buildRefactoredImagesColumn(
                responsive: responsive,
                compIdx: compIdx,
                compId: compId,
                correctedImages: correctedImages,
              ),
            ],
          ),
        Divider(
          height: responsive.getSpacing(32),
          color: AppColors.accentBlue.withOpacity(0.15),
        ),
      ],
    );
  }

  Widget _buildSelectImagesColumn({
    required ResponsiveHelper responsive,
    required int compIdx,
    required String compId,
    required List selectImages,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Upload Select Images (Stage ${compIdx + 1})',
          style: GoogleFonts.poppins(
            fontSize: responsive.getFontSize(13),
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: responsive.getSpacing(6)),
        _buildDashedFilePicker(
          responsive: responsive,
          onTap: () async {
            final result = await FilePicker.platform.pickFiles(
              type: FileType.image,
              allowMultiple: true,
            );
            if (result != null) {
              final files = result.paths.map((p) => File(p!)).toList();
              await _handleUploadSelectImgManually(files, compId);
            }
          },
        ),
        SizedBox(height: responsive.getSpacing(14)),
        Text(
          'Stage ${compIdx + 1}: Selected Images for Correction',
          style: GoogleFonts.poppins(
            fontSize: responsive.getFontSize(13),
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: responsive.getSpacing(8)),
        if (selectImages.isEmpty)
          Text(
            'No selected images available for this comparison.',
            style: GoogleFonts.poppins(
              fontSize: responsive.getFontSize(12),
              color: AppColors.textMuted,
            ),
          )
        else
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: selectImages.map<Widget>((img) {
              final String imgId = img['_id'] ?? '';
              final String url =
                  img['plannedImage']?['url'] ?? img['url'] ?? '';
              final String comment = img['comment'] ?? '';
              final bool isEditing = _editingCommentId == imgId;
              return SizedBox(
                width: 130,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(8),
                          ),
                          child: Image.network(
                            url,
                            width: 130,
                            height: 110,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 130,
                              height: 110,
                              color: AppColors.bgItem,
                              child: const Icon(Icons.broken_image),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: () =>
                                _handleDeleteSelectImage(compId, imgId),
                            child: _closeBtn(),
                          ),
                        ),
                      ],
                    ),
                    Container(
                      width: 130,
                      decoration: BoxDecoration(
                        color: AppColors.bgItem,
                        border: Border.all(
                          color: AppColors.accentBlue.withOpacity(0.15),
                        ),
                        borderRadius: const BorderRadius.vertical(
                          bottom: Radius.circular(8),
                        ),
                      ),
                      child: isEditing
                          ? TextField(
                              autofocus: true,
                              controller: TextEditingController(
                                text: _tempComments[imgId] ?? comment,
                              ),
                              onChanged: (v) =>
                                  setState(() => _tempComments[imgId] = v),
                              onSubmitted: (v) => _handleUpdateComment(
                                compId,
                                imgId,
                                _tempComments[imgId] ?? '',
                              ),
                              decoration: const InputDecoration(
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 6,
                                ),
                                border: InputBorder.none,
                                hintText: 'Add a comment',
                                hintStyle: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                ),
                              ),
                              style: const TextStyle(fontSize: 11),
                            )
                          : GestureDetector(
                              onTap: () => setState(() {
                                _editingCommentId = imgId;
                                _tempComments[imgId] = comment;
                              }),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 6,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ShaderMask(
                                      shaderCallback: (b) =>
                                          AppColors.gradient.createShader(b),
                                      child: const Icon(
                                        Icons.chat_bubble_outline,
                                        size: 12,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        comment.isEmpty
                                            ? 'Add a comment'
                                            : comment,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontStyle: comment.isEmpty
                                              ? FontStyle.italic
                                              : FontStyle.normal,
                                          color: comment.isEmpty
                                              ? AppColors.textMuted
                                              : AppColors.textPrimary,
                                        ),
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
      ],
    );
  }

  Widget _buildRefactoredImagesColumn({
    required ResponsiveHelper responsive,
    required int compIdx,
    required String compId,
    required List correctedImages,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Upload Refactored Images (Stage ${compIdx + 1})',
          style: GoogleFonts.poppins(
            fontSize: responsive.getFontSize(13),
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: responsive.getSpacing(6)),
        _buildDashedFilePicker(
          responsive: responsive,
          onTap: () async {
            final result = await FilePicker.platform.pickFiles(
              type: FileType.image,
              allowMultiple: true,
            );
            if (result != null) {
              final files = result.paths.map((p) => File(p!)).toList();
              await _handleUploadCorrected(files, compId);
            }
          },
        ),
        SizedBox(height: responsive.getSpacing(14)),
        Text(
          'Stage ${compIdx + 1}: Refactored Outputs',
          style: GoogleFonts.poppins(
            fontSize: responsive.getFontSize(13),
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: responsive.getSpacing(8)),
        if (correctedImages.isEmpty)
          Text(
            'No refactored images uploaded yet.',
            style: GoogleFonts.poppins(
              fontSize: responsive.getFontSize(12),
              color: AppColors.textMuted,
            ),
          )
        else
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: correctedImages.map<Widget>((img) {
              final String imgId = img['_id'] ?? '';
              final String url = img['url'] ?? '';
              return SizedBox(
                width: 130,
                height: 130,
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        url,
                        width: 130,
                        height: 130,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 130,
                          height: 130,
                          color: AppColors.bgItem,
                          child: const Icon(Icons.broken_image),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () => _handleDeleteCorrected(compId, imgId),
                        child: _closeBtn(),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
      ],
    );
  }

  Widget _buildSelectImageUploadBlock({
    required BuildContext context,
    required ResponsiveHelper responsive,
    required int stageNumber,
    required String? compId,
  }) {
    return SizedBox(
      width: responsive.screenWidth > 700
          ? (responsive.screenWidth / 2) - 40
          : double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Upload Select Images (Stage $stageNumber)',
            style: GoogleFonts.poppins(
              fontSize: responsive.getFontSize(13),
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: responsive.getSpacing(6)),
          _buildDashedFilePicker(
            responsive: responsive,
            onTap: () async {
              final result = await FilePicker.platform.pickFiles(
                type: FileType.image,
                allowMultiple: true,
              );
              if (result != null) {
                final files = result.paths.map((p) => File(p!)).toList();
                await _handleUploadSelectImgManually(files, compId);
              }
            },
          ),
          SizedBox(height: responsive.getSpacing(14)),
          Text(
            'Stage $stageNumber: Select Outputs',
            style: GoogleFonts.poppins(
              fontSize: responsive.getFontSize(13),
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDashedFilePicker({
    required ResponsiveHelper responsive,
    required VoidCallback onTap,
    String? fileCountLabel,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.bgItem,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.accentBlue.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            ShaderMask(
              shaderCallback: (b) => AppColors.gradient.createShader(b),
              child: const Icon(
                Icons.attach_file,
                size: 16,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                fileCountLabel ?? 'Choose Files   No file chosen',
                style: GoogleFonts.poppins(
                  fontSize: responsive.getFontSize(12),
                  color: AppColors.textSecond,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  SUPERVISOR APPROVAL — split into three separate cards
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildSupervisorApprovalSection(ResponsiveHelper responsive) {
    final bool isWide = responsive.screenWidth > 700;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Card 1: Planned vs Actual ────────────────────────────────────
        _card(_buildPlannedVsActualCard(responsive, isWide)),
        const SizedBox(height: 14),
        _sectionTitle('Supervisor Approval'),
        // ── Card 2: Reviewer Details + Approval Actions ──────────────────
        _card(_buildApprovalActionsCard(responsive, isWide)),
        const SizedBox(height: 14),

        // ── Card 3: Remarks + Gatekeeping ────────────────────────────────
        _card(_buildRemarksCard(responsive, isWide)),
      ],
    );
  }

  // ── Card 1 body ────────────────────────────────────────────────────────────
  Widget _buildPlannedVsActualCard(ResponsiveHelper responsive, bool isWide) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(7),
              ),
              child: const Icon(Icons.compare, color: Colors.white, size: 14),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Planned vs Actual — Image Comparison',
                style: GoogleFonts.poppins(
                  fontSize: responsive.getFontSize(13),
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(height: 1, color: AppColors.borderColor.withOpacity(0.1)),
        const SizedBox(height: 12),

        // Buttons row — no overflow
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _gradientBtn(
              label: 'Pick Planned',
              onTap: _pickPlannedImages,
              height: 34,
              fontSize: 11,
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
            _gradientBtn(
              label: 'Pick Actual',
              onTap: _pickActualImages,
              height: 34,
              fontSize: 11,
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
            _gradientOutlineBtn(
              label: 'Reset',
              onTap: _resetComparisonImages,
              height: 34,
              fontSize: 11,
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Preview area
        Container(
          height: 160,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.bgItem,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
          ),
          child: (_plannedImages.isEmpty && _actualImages.isEmpty)
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ShaderMask(
                        shaderCallback: (b) =>
                            AppColors.gradient.createShader(b),
                        child: Icon(
                          Icons.image_outlined,
                          size: responsive.getIconSize(34),
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Upload "Planned" and "Actual" images\nfor visual comparison.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: responsive.getFontSize(12),
                          color: AppColors.textSecond,
                        ),
                      ),
                    ],
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      if (_plannedImages.isNotEmpty)
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Planned',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 11,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Expanded(
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: _plannedImages.length,
                                  itemBuilder: (_, i) => GestureDetector(
                                    onTap: () =>
                                        _showImageGallery(_plannedImages, i),
                                    child: Container(
                                      margin: const EdgeInsets.only(right: 8),
                                      width: 90,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        image: DecorationImage(
                                          image: FileImage(_plannedImages[i]),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (_plannedImages.isNotEmpty && _actualImages.isNotEmpty)
                        const SizedBox(width: 12),
                      if (_actualImages.isNotEmpty)
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Actual',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 11,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Expanded(
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: _actualImages.length,
                                  itemBuilder: (_, i) => GestureDetector(
                                    onTap: () =>
                                        _showImageGallery(_actualImages, i),
                                    child: Container(
                                      margin: const EdgeInsets.only(right: 8),
                                      width: 90,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        image: DecorationImage(
                                          image: FileImage(_actualImages[i]),
                                          fit: BoxFit.cover,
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
        const SizedBox(height: 8),
        Center(
          child: Text(
            'Tip: Use the slider to visually compare differences.',
            style: GoogleFonts.poppins(
              fontSize: responsive.getFontSize(11),
              color: AppColors.textMuted,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
    );
  }

  // ── Card 2 body ────────────────────────────────────────────────────────────
  Widget _buildApprovalActionsCard(ResponsiveHelper responsive, bool isWide) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(7),
              ),
              child: const Icon(
                Icons.how_to_reg_outlined,
                color: Colors.white,
                size: 14,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Reviewer Details & Approval',
                style: GoogleFonts.poppins(
                  fontSize: responsive.getFontSize(13),
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            // Status badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                gradient: _approvalStatus == 'Approved'
                    ? const LinearGradient(
                        colors: [Color(0xFF10B981), Color(0xFF6EE7B7)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      )
                    : AppColors.gradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                _approvalStatus,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: responsive.getFontSize(10),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(height: 1, color: AppColors.borderColor.withOpacity(0.1)),
        const SizedBox(height: 12),

        // Reviewer name + date
        if (isWide)
          Row(
            children: [
              Expanded(
                child: _readonlyInput(
                  'Reviewer Name',
                  'Name of Reviewer',
                  responsive,
                ),
              ),
              SizedBox(width: responsive.getSpacing(16)),
              Expanded(
                child: _buildDateTimeInput('Review Date & Time', responsive),
              ),
            ],
          )
        else
          Column(
            children: [
              _readonlyInput('Reviewer Name', 'Name of Reviewer', responsive),
              SizedBox(height: responsive.getSpacing(12)),
              _buildDateTimeInput('Review Date & Time', responsive),
            ],
          ),
        SizedBox(height: responsive.getSpacing(20)),

        // Approval buttons
        Text(
          'Approval Actions',
          style: GoogleFonts.poppins(
            fontSize: responsive.getFontSize(13),
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: responsive.getSpacing(10)),
        Row(
          children: [
            Expanded(
              child: _approvalBtn(
                label: 'Pending',
                status: 'Pending',
                activeGradient: AppColors.gradient,
              ),
            ),
            SizedBox(width: responsive.getSpacing(8)),
            Expanded(
              child: _approvalBtn(
                label: 'Approve',
                status: 'Approved',
                activeGradient: const LinearGradient(
                  colors: [Color(0xFF10B981), Color(0xFF34D399)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            SizedBox(width: responsive.getSpacing(8)),
            Expanded(
              child: _approvalBtn(
                label: 'Changes',
                status: 'Changes Required',
                activeGradient: AppColors.gradient,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── Card 3 body ────────────────────────────────────────────────────────────
  Widget _buildRemarksCard(ResponsiveHelper responsive, bool isWide) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(7),
              ),
              child: const Icon(
                Icons.rate_review_outlined,
                color: Colors.white,
                size: 14,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Remarks & Gatekeeping',
              style: GoogleFonts.poppins(
                fontSize: responsive.getFontSize(13),
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(height: 1, color: AppColors.borderColor.withOpacity(0.1)),
        const SizedBox(height: 12),

        if (isWide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _remarksField(responsive)),
              SizedBox(width: responsive.getSpacing(16)),
              Expanded(child: _gatekeepingDropdown(responsive)),
            ],
          )
        else
          Column(
            children: [
              _remarksField(responsive),
              SizedBox(height: responsive.getSpacing(16)),
              _gatekeepingDropdown(responsive),
            ],
          ),
      ],
    );
  }

  Widget _approvalBtn({
    required String label,
    required String status,
    required LinearGradient activeGradient,
  }) {
    final isActive = _approvalStatus == status;
    return GestureDetector(
      onTap: () => setState(() => _approvalStatus = status),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 44,
        decoration: BoxDecoration(
          gradient: isActive ? activeGradient : null,
          color: isActive ? null : AppColors.bgItem,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isActive
                ? Colors.transparent
                : AppColors.accentBlue.withOpacity(0.25),
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: AppColors.accentBlue.withOpacity(0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : [],
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 12,
              color: isActive ? Colors.white : AppColors.textSecond,
            ),
          ),
        ),
      ),
    );
  }

  Widget _readonlyInput(
    String label,
    String hint,
    ResponsiveHelper responsive,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: responsive.getFontSize(13),
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: responsive.getSpacing(4)),
        TextFormField(
          controller: _reviewerNameController,
          style: GoogleFonts.poppins(color: AppColors.textPrimary),
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                color: AppColors.accentBlue,
                width: 1.5,
              ),
            ),
            filled: true,
            fillColor: AppColors.bgSurface,
            hintText: hint,
          ),
          onChanged: (v) => setState(() => _supervisorName = v),
        ),
      ],
    );
  }

  Widget _buildDateTimeInput(String label, ResponsiveHelper responsive) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: responsive.getFontSize(13),
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: responsive.getSpacing(4)),
        TextFormField(
          controller: _reviewDateController,
          readOnly: true,
          style: GoogleFonts.poppins(color: AppColors.textPrimary),
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                color: AppColors.accentBlue,
                width: 1.5,
              ),
            ),
            filled: true,
            fillColor: AppColors.bgSurface,
            suffixIcon: ShaderMask(
              shaderCallback: (b) => AppColors.gradient.createShader(b),
              child: const Icon(
                Icons.calendar_today,
                size: 18,
                color: Colors.white,
              ),
            ),
          ),
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: _selectedReviewDate,
              firstDate: DateTime(2020),
              lastDate: DateTime(2030),
            );
            if (date != null) {
              final time = await showTimePicker(
                context: context,
                initialTime: TimeOfDay.fromDateTime(_selectedReviewDate),
              );
              if (time != null) {
                setState(() {
                  _selectedReviewDate = DateTime(
                    date.year,
                    date.month,
                    date.day,
                    time.hour,
                    time.minute,
                  );
                  _reviewDateController.text =
                      '${date.day}-${date.month}-${date.year} '
                      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
                });
              }
            }
          },
        ),
      ],
    );
  }

  Widget _remarksField(ResponsiveHelper responsive) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Remarks / Observations',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: responsive.getFontSize(13),
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: responsive.getSpacing(6)),
        TextFormField(
          maxLines: 4,
          style: GoogleFonts.poppins(color: AppColors.textPrimary),
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                color: AppColors.accentBlue,
                width: 1.5,
              ),
            ),
            filled: true,
            fillColor: AppColors.bgSurface,
            hintText: 'Note deviations, rework, or confirmation remarks...',
            hintStyle: GoogleFonts.poppins(
              color: AppColors.textMuted,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _gatekeepingDropdown(ResponsiveHelper responsive) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Gatekeeping (Workflow Interlock)',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: responsive.getFontSize(13),
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: responsive.getSpacing(6)),
        DropdownButtonFormField<String>(
          value: 'BLOCK - Supervisor Watch',
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                color: AppColors.accentBlue,
                width: 1.5,
              ),
            ),
            filled: true,
            fillColor: AppColors.bgSurface,
          ),
          items: const [
            DropdownMenuItem(
              value: 'BLOCK - Supervisor Watch',
              child: Text(
                'BLOCK to start work with Supervisor Watch',
                style: TextStyle(fontSize: 12),
              ),
            ),
            DropdownMenuItem(
              value: 'ALLOW - Material Arrival',
              child: Text(
                'ALLOW to start work with Supervisor Watch',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ],
          onChanged: (_) {},
        ),
        SizedBox(height: responsive.getSpacing(6)),
        Text(
          'Prevents workflow progress until supervisor approval is received.',
          style: GoogleFonts.poppins(
            fontSize: responsive.getFontSize(10),
            color: AppColors.textMuted,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  API HANDLERS (logic unchanged)
  // ═══════════════════════════════════════════════════════════════════════════

  Future<void> _handleUploadCorrection() async {
    if (_selectedImagesForCorrection.isEmpty) return;
    final scheduleId = widget.editingEvent?.scheduleId;
    if (scheduleId == null) {
      ToastHelper.showError('No schedule ID available');
      return;
    }
    try {
      final response = await WorkScheduleService.createCorrection(
        scheduleId: scheduleId,
        imageData: _selectedImagesForCorrection,
      );
      if (response.success && response.data != null) {
        setState(() {
          _workComparions = (response.data!['workComparison'] as List? ?? [])
              .cast<Map<String, dynamic>>();
          _selectedImagesForCorrection.clear();
          _correctionMode = false;
        });
        ToastHelper.showSuccess('Correction uploaded successfully');
      } else {
        ToastHelper.showError(
          response.message ?? 'Failed to upload correction',
        );
      }
    } catch (_) {
      ToastHelper.showError('Failed to upload correction');
    }
  }

  Future<void> _handleUploadSelectImgManually(
    List<File> files,
    String? compId,
  ) async {
    final scheduleId = widget.editingEvent?.scheduleId;
    if (scheduleId == null) {
      ToastHelper.showError('No schedule ID available');
      return;
    }
    if (compId == null || compId.isEmpty) {
      ToastHelper.showError('No comparison ID — upload a correction first');
      return;
    }
    try {
      final response = await WorkScheduleService.uploadSelectImageManually(
        scheduleId: scheduleId,
        comparisonId: compId,
        correctFiles: files,
      );
      if (response.success && response.data != null) {
        setState(
          () => _workComparions =
              (response.data!['workComparison'] as List? ?? [])
                  .cast<Map<String, dynamic>>(),
        );
        ToastHelper.showSuccess('Images uploaded');
      } else {
        ToastHelper.showError(response.message ?? 'Failed to upload images');
      }
    } catch (_) {
      ToastHelper.showError('Failed to upload images');
    }
  }

  Future<void> _handleUploadCorrected(List<File> files, String compId) async {
    final scheduleId = widget.editingEvent?.scheduleId;
    if (scheduleId == null) {
      ToastHelper.showError('No schedule ID available');
      return;
    }
    try {
      final response = await WorkScheduleService.uploadCorrectedImage(
        scheduleId: scheduleId,
        comparisonId: compId,
        files: files,
      );
      if (response.success && response.data != null) {
        setState(
          () => _workComparions =
              (response.data!['workComparison'] as List? ?? [])
                  .cast<Map<String, dynamic>>(),
        );
        ToastHelper.showSuccess('Refactored images uploaded');
      } else {
        ToastHelper.showError(
          response.message ?? 'Failed to upload refactored images',
        );
      }
    } catch (_) {
      ToastHelper.showError('Failed to upload refactored images');
    }
  }

  Future<void> _handleDeleteCorrected(String compId, String imageId) async {
    final scheduleId = widget.editingEvent?.scheduleId;
    if (scheduleId == null) {
      ToastHelper.showError('No schedule ID available');
      return;
    }
    try {
      final response = await WorkScheduleService.deleteCorrectedImage(
        scheduleId: scheduleId,
        comparisonId: compId,
        imageId: imageId,
      );
      if (response.success && response.data != null) {
        setState(
          () => _workComparions =
              (response.data!['workComparison'] as List? ?? [])
                  .cast<Map<String, dynamic>>(),
        );
        ToastHelper.showSuccess('Image deleted');
      } else {
        ToastHelper.showError(response.message ?? 'Failed to delete image');
      }
    } catch (_) {
      ToastHelper.showError('Failed to delete image');
    }
  }

  Future<void> _handleDeleteSelectImage(String compId, String selectId) async {
    final scheduleId = widget.editingEvent?.scheduleId;
    if (scheduleId == null) {
      ToastHelper.showError('No schedule ID available');
      return;
    }
    try {
      final response = await WorkScheduleService.deleteSelectImage(
        scheduleId: scheduleId,
        comparisonId: compId,
        selectId: selectId,
      );
      if (response.success && response.data != null) {
        setState(
          () => _workComparions =
              (response.data!['workComparison'] as List? ?? [])
                  .cast<Map<String, dynamic>>(),
        );
        ToastHelper.showSuccess('Image deleted');
      } else {
        ToastHelper.showError(response.message ?? 'Failed to delete image');
      }
    } catch (_) {
      ToastHelper.showError('Failed to delete image');
    }
  }

  Future<void> _handleUpdateComment(
    String compId,
    String imgId,
    String comment,
  ) async {
    final scheduleId = widget.editingEvent?.scheduleId;
    if (scheduleId == null) {
      ToastHelper.showError('No schedule ID available');
      return;
    }
    try {
      final response = await WorkScheduleService.updateSelectImageComment(
        scheduleId: scheduleId,
        comparisonId: compId,
        selectedImageId: imgId,
        comment: comment,
      );
      if (response.success && response.data != null) {
        setState(() {
          _workComparions = (response.data!['workComparison'] as List? ?? [])
              .cast<Map<String, dynamic>>();
          _editingCommentId = null;
        });
        ToastHelper.showSuccess('Comment updated');
      } else {
        ToastHelper.showError(response.message ?? 'Failed to update comment');
      }
    } catch (_) {
      ToastHelper.showError('Failed to update comment');
    }
  }

  // ── Image helpers ──────────────────────────────────────────────────────────

  Future<void> _pickImages(bool isDesign) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: true,
    );
    if (result != null) {
      setState(() {
        final imgs = result.paths.map((p) => File(p!)).toList();
        if (isDesign)
          _designImages.addAll(imgs);
        else
          _siteImages.addAll(imgs);
      });
    }
  }

  void _removeImage(int index, bool isDesign) => setState(() {
    if (isDesign)
      _designImages.removeAt(index);
    else
      _siteImages.removeAt(index);
  });

  void _removeExistingImage(int index, bool isDesign) => setState(() {
    if (isDesign)
      _existingDesignImageUrls.removeAt(index);
    else
      _existingSiteImageUrls.removeAt(index);
  });

  void _showImageGallery(List<File> images, int initialIndex) =>
      showImageGallery(context, images, initialIndex);

  void _viewNetworkImageGallery(List<String> imageUrls, int initialIndex) =>
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ImageGalleryViewer(
            imageUrls: imageUrls,
            initialIndex: initialIndex,
          ),
        ),
      );

  void _viewFileImageGallery(List<File> images, int initialIndex) {
    final fileUrls = images.map((f) => 'file://${f.path}').toList();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ImageGalleryViewer(imageUrls: fileUrls, initialIndex: initialIndex),
      ),
    );
  }

  Future<void> _pickPlannedImages() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: true,
    );
    if (result != null)
      setState(
        () => _plannedImages.addAll(result.paths.map((p) => File(p!)).toList()),
      );
  }

  Future<void> _pickActualImages() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: true,
    );
    if (result != null)
      setState(
        () => _actualImages.addAll(result.paths.map((p) => File(p!)).toList()),
      );
  }

  void _resetComparisonImages() => setState(() {
    _plannedImages.clear();
    _actualImages.clear();
  });
}

// ═══════════════════════════════════════════════════════════════════════════════
//  AddScheduleDialog
// ═══════════════════════════════════════════════════════════════════════════════

class AddScheduleDialog extends StatefulWidget {
  const AddScheduleDialog({Key? key}) : super(key: key);
  @override
  State<AddScheduleDialog> createState() => _AddScheduleDialogState();
}

class _AddScheduleDialogState extends State<AddScheduleDialog> {
  final _formKey = GlobalKey<FormState>();
  final _dateController = TextEditingController();
  final _unitController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _materialsController = TextEditingController();
  final _manpowerController = TextEditingController();
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 17, minute: 0);
  String _status = 'planned';
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _dateController.text =
        '${_selectedDate.day}-${_selectedDate.month}-${_selectedDate.year}';
  }

  @override
  void dispose() {
    _dateController.dispose();
    _unitController.dispose();
    _descriptionController.dispose();
    _materialsController.dispose();
    _manpowerController.dispose();
    super.dispose();
  }

  InputDecoration _inputDeco(String label) => InputDecoration(
    labelText: label,
    labelStyle: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecond),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.accentBlue, width: 1.5),
    ),
    filled: true,
    fillColor: AppColors.bgSurface,
  );

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Dialog(
      backgroundColor: AppColors.bgItem,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: responsive.screenWidth * 0.9,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Gradient header ───────────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: const BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.schedule, color: Colors.white, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Daily Work Schedule',
                      style: GoogleFonts.poppins(
                        fontSize: responsive.getFontSize(16),
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
            // ── Form body ─────────────────────────────────────────────
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(responsive.getSpacing(16)),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: _dateController,
                        readOnly: true,
                        style: GoogleFonts.poppins(
                          color: AppColors.textPrimary,
                        ),
                        decoration: _inputDeco('DATE (dd-mm-yyyy)').copyWith(
                          suffixIcon: const Icon(
                            Icons.calendar_today,
                            color: AppColors.accentBlue,
                          ),
                        ),
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: _selectedDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2030),
                          );
                          if (date != null)
                            setState(() {
                              _selectedDate = date;
                              _dateController.text =
                                  '${date.day}-${date.month}-${date.year}';
                            });
                        },
                      ),
                      SizedBox(height: responsive.getSpacing(12)),
                      TextFormField(
                        controller: _unitController,
                        style: GoogleFonts.poppins(
                          color: AppColors.textPrimary,
                        ),
                        decoration: _inputDeco('ROOM / UNIT'),
                        validator: (v) => v!.isEmpty ? 'Required' : null,
                      ),
                      SizedBox(height: responsive.getSpacing(12)),
                      TextFormField(
                        controller: _descriptionController,
                        style: GoogleFonts.poppins(
                          color: AppColors.textPrimary,
                        ),
                        decoration: _inputDeco('WORK DESCRIPTION'),
                        validator: (v) => v!.isEmpty ? 'Required' : null,
                      ),
                      SizedBox(height: responsive.getSpacing(12)),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              readOnly: true,
                              controller: TextEditingController(
                                text: _startTime.format(context),
                              ),
                              style: GoogleFonts.poppins(
                                color: AppColors.textPrimary,
                              ),
                              decoration: _inputDeco('START').copyWith(
                                suffixIcon: const Icon(
                                  Icons.access_time,
                                  color: AppColors.accentBlue,
                                ),
                              ),
                              onTap: () async {
                                final t = await showTimePicker(
                                  context: context,
                                  initialTime: _startTime,
                                );
                                if (t != null) setState(() => _startTime = t);
                              },
                            ),
                          ),
                          SizedBox(width: responsive.getSpacing(12)),
                          Expanded(
                            child: TextFormField(
                              readOnly: true,
                              controller: TextEditingController(
                                text: _endTime.format(context),
                              ),
                              style: GoogleFonts.poppins(
                                color: AppColors.textPrimary,
                              ),
                              decoration: _inputDeco('END').copyWith(
                                suffixIcon: const Icon(
                                  Icons.access_time,
                                  color: AppColors.accentBlue,
                                ),
                              ),
                              onTap: () async {
                                final t = await showTimePicker(
                                  context: context,
                                  initialTime: _endTime,
                                );
                                if (t != null) setState(() => _endTime = t);
                              },
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: responsive.getSpacing(12)),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _materialsController,
                              style: GoogleFonts.poppins(
                                color: AppColors.textPrimary,
                              ),
                              decoration: _inputDeco('MATERIALS NEEDED'),
                            ),
                          ),
                          SizedBox(width: responsive.getSpacing(12)),
                          Expanded(
                            child: TextFormField(
                              controller: _manpowerController,
                              style: GoogleFonts.poppins(
                                color: AppColors.textPrimary,
                              ),
                              decoration: _inputDeco('MANPOWER'),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: responsive.getSpacing(16)),
                      DropdownButtonFormField<String>(
                        value: _status,
                        style: GoogleFonts.poppins(
                          color: AppColors.textPrimary,
                        ),
                        decoration: _inputDeco('STATUS'),
                        items: const [
                          DropdownMenuItem(
                            value: 'planned',
                            child: Text('Planned'),
                          ),
                          DropdownMenuItem(
                            value: 'in-progress',
                            child: Text('In Progress'),
                          ),
                          DropdownMenuItem(
                            value: 'completed',
                            child: Text('Completed'),
                          ),
                        ],
                        onChanged: (v) => setState(() => _status = v!),
                      ),
                      SizedBox(height: responsive.getSpacing(24)),
                      Row(
                        children: [
                          Expanded(
                            child: _gradientOutlineBtn(
                              label: 'Cancel',
                              onTap: () => Navigator.pop(context),
                              height: 46,
                            ),
                          ),
                          SizedBox(width: responsive.getSpacing(12)),
                          Expanded(
                            child: _gradientBtn(
                              label: 'Add Task',
                              icon: Icons.add,
                              onTap: () {
                                if (_formKey.currentState!.validate()) {
                                  Navigator.pop(
                                    context,
                                    WorkEvent(
                                      id: DateTime.now().millisecondsSinceEpoch
                                          .toString(),
                                      date: _dateController.text,
                                      unit: _unitController.text,
                                      description: _descriptionController.text,
                                      startTime: _startTime.format(context),
                                      endTime: _endTime.format(context),
                                      materials: _materialsController.text,
                                      manpower: _manpowerController.text,
                                      status: _status,
                                    ),
                                  );
                                }
                              },
                              height: 46,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
