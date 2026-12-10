// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:intl/intl.dart';
// import 'package:vertical_living/views/events/add_events_page.dart';
// import 'package:vertical_living/views/project/sample_design_file_page.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/project.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
// import 'package:vertical_living/services/work/work_schedule_apis.dart';
// import 'package:vertical_living/widgets/back_button_widget.dart';
// import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
// import 'package:vertical_living/widgets/project_progress_bar.dart';
// import 'package:vertical_living/utils/stage_completion_helper.dart';
// import 'package:vertical_living/utils/stage_status_helper.dart';
// import 'package:vertical_living/widgets/staff_assignment_widget.dart';
// import 'package:vertical_living/widgets/stage_completion_button.dart';
// import 'package:vertical_living/widgets/stage_error_box.dart';
// import '../../services/project/requirement_form_service.dart';
// import '../../services/staff/staff assignment service.dart';
// import '../project/technical_consultation_page.dart';
// import 'work_schedule_calendar_page.dart';
// import '../reports/reports_list_page.dart';
// import 'package:vertical_living/widgets/stage_guideline_widget.dart';

// class WorkScheduleOverviewPage extends StatefulWidget {
//   final Project project;
//   final Organization organization;
//   final UserRole userRole;
//   final bool sampleDesignCompleted;

//   const WorkScheduleOverviewPage({
//     Key? key,
//     required this.project,
//     required this.organization,
//     required this.userRole,
//     this.sampleDesignCompleted = false,
//   }) : super(key: key);

//   @override
//   State<WorkScheduleOverviewPage> createState() =>
//       _WorkScheduleOverviewPageState();
// }

// class _WorkScheduleOverviewPageState extends State<WorkScheduleOverviewPage> {
//   String? _selectedStaff;
//   String? _assignedStaffId;
//   String? _assignedStaffName;
//   Map<String, dynamic>? _stageTimer;
//   String? _stageId;
//   Map<String, dynamic>? _stageInfo;
//   bool _loadingStageInfo = true;
//   bool _showStageTimings = false;
//   bool isStageCompleted = false;

//   @override
//   void initState() {
//     super.initState();

//     context.read<ProjectStageBloc>().add(LoadProjectStage(widget.project.id));
//     _loadStageInfo();
//     _loadAssignedStaff();
//     _loadStageTimer();
//   }

//   Future<void> _loadStageInfo() async {
//     setState(() => _loadingStageInfo = true);
//     try {
//       final response = await WorkScheduleService.getWorkTaskMain(
//         widget.project.id,
//       );
//       if (mounted && response.success && response.data != null) {
//         setState(() {
//           _stageInfo = response.data;
//           _loadingStageInfo = false;
//         });
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() => _loadingStageInfo = false);
//       }
//     }
//   }

//   Future<void> _loadAssignedStaff() async {
//     try {
//       final service = StaffAssignmentService();
//       final assignment = await service.getStageAssignment(
//         projectId: widget.project.id,
//         stageName: 'WorkMainStageScheduleModel',
//       );
//       if (assignment != null && mounted) {
//         setState(() {
//           _assignedStaffId = assignment['staffId'];
//           _assignedStaffName = assignment['staffName'];
//         });
//       }
//     } catch (e) {
//       // Handle error silently
//     }
//   }

//   void _showStaffSelectionDialog() {
//     final staffList = widget.project.staffList ?? [];

//     if (staffList.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('No staff available in organization')),
//       );
//       return;
//     }

//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Select Staff Member'),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: staffList
//               .map(
//                 (staff) => ListTile(
//                   title: Text(staff),
//                   onTap: () {
//                     setState(() => _selectedStaff = staff);
//                     Navigator.pop(context);
//                   },
//                 ),
//               )
//               .toList(),
//         ),
//       ),
//     );
//   }

//   Widget _buildActionButtons(ResponsiveHelper responsive, bool canAccess) {
//     return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
//       builder: (context, state) {
//         bool isCompleted = false;
//         if (state is ProjectStageLoaded) {
//           isCompleted = state.stageState.workScheduleCompleted;
//         }

//         final completedAt = _stageInfo?['completedAt'] != null
//             ? DateTime.parse(_stageInfo!['completedAt'])
//             : null;
//         final isStageCompleted = completedAt != null || isCompleted;

//         return Column(
//           children: [
//             Row(
//               children: [
//                 Expanded(
//                   child: SizedBox(
//                     height: responsive.getButtonHeight(),
//                     child: ElevatedButton.icon(
//                       onPressed: !canAccess
//                           ? null
//                           : _loadingStageInfo
//                           ? null
//                           : () async {
//                               final res =
//                                   await WorkScheduleService.updateCompletionStatus(
//                                     widget.project.id,
//                                   );
//                               if (res.success) {
//                                 ToastHelper.showSuccess(
//                                   'Work Schedule marked as complete',
//                                 );
//                                 context.read<ProjectStageBloc>().add(
//                                   CompleteStage(widget.project.id, 4),
//                                 );
//                                 await _loadStageInfo();
//                                 Navigator.push(
//                                   context,
//                                   MaterialPageRoute(
//                                     builder: (context) =>
//                                         TechnicalConsultationPage(
//                                           project: widget.project,
//                                           organization: widget.organization,
//                                           userRole: widget.userRole,
//                                         ),
//                                   ),
//                                 );
//                               } else {
//                                 ToastHelper.showError(
//                                   'Failed to mark complete: ${res.message}',
//                                 );
//                               }
//                             },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: isStageCompleted
//                             ? const Color(0xFF059669)
//                             : !canAccess
//                             ? const Color(0xFFD1D5DB)
//                             : const Color(0xFF10B981),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         elevation: 0,
//                       ),
//                       icon: _loadingStageInfo
//                           ? SizedBox(
//                               width: responsive.getIconSize(18),
//                               height: responsive.getIconSize(18),
//                               child: const CircularProgressIndicator(
//                                 strokeWidth: 2,
//                                 color: Colors.white,
//                               ),
//                             )
//                           : Icon(
//                               isStageCompleted
//                                   ? Icons.check_circle
//                                   : Icons.check_circle_outline,
//                               size: responsive.getIconSize(20),
//                             ),
//                       label: Text(
//                         _loadingStageInfo
//                             ? 'Loading...'
//                             : isStageCompleted
//                             ? 'Completed'
//                             : 'Mark Complete',
//                         style: TextStyle(
//                           fontSize: responsive.getFontSize(14),
//                           fontWeight: FontWeight.w600,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//                 SizedBox(width: responsive.getSpacing(12)),
//                 Expanded(
//                   child: SizedBox(
//                     height: responsive.getButtonHeight(),
//                     child: ElevatedButton.icon(
//                       onPressed: canAccess
//                           ? () {
//                               context.read<ProjectStageBloc>().add(
//                                 ResetStage(widget.project.id, 4),
//                               );
//                               ToastHelper.showSuccess(
//                                 'Work Schedule stage reset',
//                               );
//                             }
//                           : null,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: canAccess
//                             ? const Color(0xFFDC2626)
//                             : const Color(0xFFD1D5DB),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         elevation: 0,
//                       ),
//                       icon: Icon(
//                         Icons.restart_alt,
//                         size: responsive.getIconSize(20),
//                       ),
//                       label: Text(
//                         'Reset Stage',
//                         style: TextStyle(
//                           fontSize: responsive.getFontSize(14),
//                           fontWeight: FontWeight.w600,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             SizedBox(height: responsive.getSpacing(12)),
//             Row(
//               children: [
//                 Expanded(
//                   child: SizedBox(
//                     height: responsive.getButtonHeight(),
//                     child: ElevatedButton.icon(
//                       onPressed: canAccess
//                           ? () => ToastHelper.showSuccess('Will Update Soon...')
//                           : null,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: canAccess
//                             ? const Color(0xFF10B981)
//                             : const Color(0xFFD1D5DB),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         elevation: 0,
//                       ),
//                       icon: Icon(Icons.share, size: responsive.getIconSize(20)),
//                       label: Text(
//                         'Share Doc',
//                         style: TextStyle(
//                           fontSize: responsive.getFontSize(14),
//                           fontWeight: FontWeight.w600,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//                 SizedBox(width: responsive.getSpacing(12)),
//                 Expanded(
//                   child: SizedBox(
//                     height: responsive.getButtonHeight(),
//                     child: ElevatedButton.icon(
//                       onPressed: canAccess
//                           ? () => _showGuidelinesDialog()
//                           : null,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: canAccess
//                             ? const Color(0xFF7C3AED)
//                             : const Color(0xFFD1D5DB),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         elevation: 0,
//                       ),
//                       icon: Icon(
//                         Icons.help_outline,
//                         size: responsive.getIconSize(20),
//                       ),
//                       label: Text(
//                         'Guidelines',
//                         style: TextStyle(
//                           fontSize: responsive.getFontSize(14),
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
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);

//     return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
//       builder: (context, state) {
//         bool canAccess = false;

//         if (state is ProjectStageLoaded) {
//           // Always use bloc state as it's the most current
//           canAccess = state.stageState.sampleDesignCompleted;
//         } else {
//           // If no bloc state yet, use the parameter as fallback
//           canAccess = widget.sampleDesignCompleted;
//         }

//         // Additional check: if stage info shows status as completed, allow access
//         if (!canAccess && _stageInfo != null) {
//           final status = _stageInfo!['status'] as String?;
//           canAccess = status == 'completed';
//         }

//         return Scaffold(
//           backgroundColor: const Color(0xFFF5F7FA),

//           // ================= APP BAR =================
//           appBar: AppBar(
//             backgroundColor: Colors.white,
//             elevation: 1,

//             leading: Builder(
//               builder: (context) => IconButton(
//                 icon: const Icon(Icons.menu, color: Colors.black),
//                 onPressed: () => Scaffold.of(context).openDrawer(),
//               ),
//             ),

//             title: Row(
//               children: [
//                 const Icon(Icons.schedule, color: Color(0xFF2563EB)),
//                 const SizedBox(width: 10),
//                 Text(
//                   'Work Schedule',
//                   style: TextStyle(
//                     fontSize: responsive.getFontSize(18),
//                     fontWeight: FontWeight.w700,
//                     color: const Color(0xFF1F2937),
//                   ),
//                 ),
//               ],
//             ),

//             actions: [
//               Padding(
//                 padding: const EdgeInsets.only(right: 12),
//                 child: InkWell(
//                   onTap: canAccess ? _showGuidelinesDialog : null,
//                   borderRadius: BorderRadius.circular(20),
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 10,
//                       vertical: 6,
//                     ),
//                     decoration: BoxDecoration(
//                       color: const Color(0xFFEEF2FF),
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                     child: Row(
//                       children: const [
//                         Icon(
//                           Icons.lightbulb_outline,
//                           size: 16,
//                           color: Color(0xFF2563EB),
//                         ),
//                         SizedBox(width: 4),
//                         Text(
//                           "Guidelines",
//                           style: TextStyle(
//                             fontSize: 12,
//                             fontWeight: FontWeight.w600,
//                             color: Color(0xFF2563EB),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),

//           drawer: ProjectDetailPageDrawer(
//             project: widget.project,
//             organization: widget.organization,
//             userRole: widget.userRole,
//           ),

//           // ================= BODY =================
//           body: SafeArea(
//             child: RefreshIndicator(
//               onRefresh: () async {
//                 await _loadStageInfo();
//                 await _loadStageTimer();
//               },
//               child: SingleChildScrollView(
//                 physics: const AlwaysScrollableScrollPhysics(),
//                 padding: EdgeInsets.all(responsive.getSpacing(16)),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // ❌ REMOVED TOP ACTION BUTTON

//                     // ================= STAFF =================
//                     StaffAssignmentWidget(
//                       project: widget.project,
//                       organization: widget.organization,
//                       userRole: widget.userRole,
//                       stageName: 'WorkMainStageScheduleModel',
//                       assignedStaffId: _assignedStaffId,
//                       assignedStaffName: _assignedStaffName,
//                       onStaffAssigned: (staffId, staffName) {
//                         setState(() {
//                           _assignedStaffId = staffId;
//                           _assignedStaffName = staffName;
//                         });
//                       },
//                     ),

//                     SizedBox(height: responsive.getSpacing(20)),

//                     // ================= CONTENT =================
//                     if (!canAccess)
//                       _buildSampleDesignErrorBox(responsive)
//                     else
//                       Column(
//                         children: [
//                           // ================= STAGE TIMINGS =================
//                           GestureDetector(
//                             onTap: () {
//                               setState(() {
//                                 _showStageTimings = !_showStageTimings;
//                               });
//                             },
//                             child: Container(
//                               padding: const EdgeInsets.all(16),
//                               decoration: BoxDecoration(
//                                 color: Colors.white,
//                                 borderRadius: BorderRadius.circular(12),
//                                 border: Border.all(
//                                   color: const Color(0xFFE5E7EB),
//                                 ),
//                               ),
//                               child: Row(
//                                 children: [
//                                   const Icon(
//                                     Icons.schedule,
//                                     color: Color(0xFF2563EB),
//                                   ),
//                                   const SizedBox(width: 12),
//                                   const Expanded(
//                                     child: Text(
//                                       "Stage Timings",
//                                       style: TextStyle(
//                                         fontWeight: FontWeight.w600,
//                                         color: Color(0xFF1F2937),
//                                       ),
//                                     ),
//                                   ),
//                                   Icon(
//                                     _showStageTimings
//                                         ? Icons.keyboard_arrow_up
//                                         : Icons.keyboard_arrow_down,
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),

//                           AnimatedCrossFade(
//                             duration: const Duration(milliseconds: 300),
//                             crossFadeState: _showStageTimings
//                                 ? CrossFadeState.showSecond
//                                 : CrossFadeState.showFirst,
//                             firstChild: const SizedBox(),
//                             secondChild: _buildStageTimings(responsive),
//                           ),

//                           SizedBox(height: responsive.getSpacing(16)),
//                           SizedBox(height: responsive.getSpacing(16)),

//                           // ================= DAILY TASK =================
//                           _buildWorkScheduleCalendar(responsive),
//                           SizedBox(
//                             height: responsive.getSpacing(80),
//                           ), // spacing for bottom button
//                         ],
//                       ),
//                   ],
//                 ),
//               ),
//             ),
//           ),

//           // ================= BOTTOM COMPLETE BUTTON =================
//           bottomNavigationBar: Padding(
//             padding: const EdgeInsets.all(16),
//             child: BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
//               builder: (context, state) {
//                 bool isCompleted = false;

//                 if (state is ProjectStageLoaded) {
//                   isCompleted = state.stageState.workScheduleCompleted;
//                 }

//                 return ElevatedButton.icon(
//                   onPressed:
//                       (!canAccess || _loadingStageInfo || isStageCompleted)
//                       ? null
//                       : () async {
//                           try {
//                             setState(() {
//                               _loadingStageInfo = true;
//                             });

//                             final res =
//                                 await WorkScheduleService.updateCompletionStatus(
//                                   widget.project.id,
//                                 );

//                             if (res.success || res.statusCode == 400) {
//                               // ✅ Update bloc
//                               context.read<ProjectStageBloc>().add(
//                                 CompleteStage(widget.project.id, 4),
//                               );

//                               // ✅ Success message
//                               ToastHelper.showSuccess(
//                                 'Work Schedule marked as complete',
//                               );

//                               // 🔥 NAVIGATE (IMPORTANT CHANGE)
//                               Navigator.pushReplacement(
//                                 context,
//                                 MaterialPageRoute(
//                                   builder: (context) =>
//                                       TechnicalConsultationPage(
//                                         project: widget.project,
//                                         organization: widget.organization,
//                                         userRole: widget.userRole,
//                                       ),
//                                 ),
//                               );
//                             } else {
//                               ToastHelper.showError(
//                                 'Failed to mark complete: ${res.message}',
//                               );
//                             }
//                           } catch (e) {
//                             ToastHelper.showError('Something went wrong');
//                           } finally {
//                             if (mounted) {
//                               setState(() {
//                                 _loadingStageInfo = false;
//                               });
//                             }
//                           }
//                         },

//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: isStageCompleted
//                         ? const Color(0xFF059669)
//                         : !canAccess
//                         ? const Color(0xFFD1D5DB)
//                         : const Color(0xFF10B981),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     elevation: 0,
//                   ),

//                   icon: _loadingStageInfo
//                       ? SizedBox(
//                           width: responsive.getIconSize(18),
//                           height: responsive.getIconSize(18),
//                           child: const CircularProgressIndicator(
//                             strokeWidth: 2,
//                             color: Colors.white,
//                           ),
//                         )
//                       : Icon(
//                           isStageCompleted
//                               ? Icons.check_circle
//                               : Icons.check_circle_outline,
//                           size: responsive.getIconSize(20),
//                         ),

//                   label: Text(
//                     _loadingStageInfo
//                         ? 'Loading...'
//                         : isStageCompleted
//                         ? 'Completed'
//                         : 'Mark Complete',
//                     style: TextStyle(
//                       fontSize: responsive.getFontSize(14),
//                       fontWeight: FontWeight.w600,
//                       color: Colors.white,
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildErrorBox(ResponsiveHelper responsive) {
//     return StageErrorBox(
//       title: 'An Error Occurred',
//       message: 'Please complete Sample Design first',
//     );
//   }

//   Widget _buildWorkScheduleCalendar(ResponsiveHelper responsive) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: const Color(0xFFE5E7EB)),
//       ),
//       padding: EdgeInsets.all(responsive.getSpacing(16)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // 🔥 HEADER (only this opens calendar)
//           GestureDetector(
//             onTap: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (context) => WorkScheduleCalendarPage(
//                     project: widget.project,
//                     selectedStaff: _selectedStaff,
//                     organization: widget.organization,
//                   ),
//                 ),
//               );
//             },
//             child: Row(
//               children: [
//                 const Icon(Icons.calendar_month, color: Color(0xFF2563EB)),
//                 const SizedBox(width: 10),
//                 const Expanded(
//                   child: Text(
//                     "Daily Task Schedule",
//                     style: TextStyle(fontWeight: FontWeight.bold),
//                   ),
//                 ),
//                 const Icon(Icons.arrow_forward_ios, size: 14),
//               ],
//             ),
//           ),

//           SizedBox(height: responsive.getSpacing(16)),

//           // 🔥 ONLY TWO FEATURES
//           Row(
//             children: [
//               Expanded(
//                 child: GestureDetector(
//                   onTap: () async {
//                     await Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (_) => AddEventsPage(
//                           selectedDate: DateTime.now(),
//                           project: widget.project,
//                           selectedStaff: _selectedStaff,
//                         ),
//                       ),
//                     );
//                   },
//                   child: _buildFeature(
//                     // ✅ IMPORTANT
//                     responsive,
//                     Icons.event,
//                     'Add Events',
//                     const Color(0xFF2563EB),
//                   ),
//                 ),
//               ),
//               SizedBox(width: responsive.getSpacing(16)),
//               Expanded(
//                 child: GestureDetector(
//                   onTap: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (ctx) =>
//                             ReportsListPage(projectId: widget.project.id),
//                       ),
//                     );
//                   },
//                   child: _buildFeature(
//                     responsive,
//                     Icons.assignment,
//                     'Report Lists',
//                     const Color(0xFFF59E0B),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildDailyTaskPlanner(ResponsiveHelper responsive) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: const Color(0xFFE5E7EB)),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 4,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       padding: EdgeInsets.all(responsive.getSpacing(16)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Icon(
//                 Icons.today,
//                 color: const Color(0xFF10B981),
//                 size: responsive.getIconSize(24),
//               ),
//               SizedBox(width: responsive.getSpacing(12)),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Daily Task Management',
//                       style: TextStyle(
//                         fontSize: responsive.getFontSize(16),
//                         fontWeight: FontWeight.w700,
//                         color: const Color(0xFF1F2937),
//                       ),
//                     ),
//                     SizedBox(height: responsive.getSpacing(4)),
//                     Text(
//                       'Access daily task planners by clicking on calendar dates. Track task progress and manage work assignments.',
//                       style: TextStyle(
//                         fontSize: responsive.getFontSize(12),
//                         color: const Color(0xFF6B7280),
//                         height: 1.4,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: responsive.getSpacing(16)),
//           Row(
//             children: [
//               Expanded(
//                 child: _buildFeature(
//                   responsive,
//                   Icons.task_alt,
//                   'Task Tracking',
//                   const Color(0xFF10B981),
//                 ),
//               ),
//               SizedBox(width: responsive.getSpacing(16)),
//               Expanded(
//                 child: _buildFeature(
//                   responsive,
//                   Icons.trending_up,
//                   'Progress Reports',
//                   const Color(0xFF2563EB),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildFeature(
//     ResponsiveHelper responsive,
//     IconData icon,
//     String label,
//     Color color,
//   ) {
//     return Row(
//       children: [
//         Container(
//           width: responsive.getIconContainerSize(24),
//           height: responsive.getIconContainerSize(24),
//           decoration: BoxDecoration(
//             color: color.withOpacity(0.1),
//             borderRadius: BorderRadius.circular(4),
//           ),
//           child: Center(
//             child: Icon(icon, color: color, size: responsive.getIconSize(14)),
//           ),
//         ),
//         SizedBox(width: responsive.getSpacing(8)),
//         Text(
//           label,
//           style: TextStyle(
//             fontSize: responsive.getFontSize(12),
//             fontWeight: FontWeight.w500,
//             color: color,
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildStageTimings(ResponsiveHelper responsive) {
//     final stageTimer = _stageInfo?['timer'] as Map<String, dynamic>?;
//     final deadline = stageTimer != null && stageTimer['deadLine'] != null
//         ? DateTime.parse(stageTimer['deadLine'])
//         : DateTime.now().add(const Duration(days: 15));
//     final remaining = deadline.difference(DateTime.now());
//     final remainingText = remaining.isNegative
//         ? 'Overdue'
//         : '${remaining.inDays}d ${remaining.inHours % 24}h ${remaining.inMinutes % 60}m';

//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: const Color(0xFF2563EB), width: 2),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 4,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       padding: EdgeInsets.all(responsive.getSpacing(16)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Icon(
//                 Icons.schedule,
//                 color: const Color(0xFF2563EB),
//                 size: responsive.getIconSize(24),
//               ),
//               SizedBox(width: responsive.getSpacing(12)),
//               Text(
//                 'Stage Timings',
//                 style: TextStyle(
//                   fontSize: responsive.getFontSize(16),
//                   fontWeight: FontWeight.w700,
//                   color: const Color(0xFF1F2937),
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: responsive.getSpacing(16)),
//           _buildTimingItem(
//             responsive,
//             Icons.play_circle,
//             'Started On',
//             stageTimer?['startedAt'] != null
//                 ? DateFormat(
//                     'dd MMM yyyy, hh:mm a',
//                   ).format(DateTime.parse(stageTimer!['startedAt']))
//                 : 'Not Started',
//             0xFF3B82F6,
//           ),
//           SizedBox(height: responsive.getSpacing(12)),
//           _buildTimingItem(
//             responsive,
//             Icons.check_circle,
//             'Completed On',
//             stageTimer?['completedAt'] != null
//                 ? DateFormat(
//                     'dd MMM yyyy, hh:mm a',
//                   ).format(DateTime.parse(stageTimer!['completedAt']))
//                 : 'In Progress',
//             0xFF10B981,
//           ),
//           SizedBox(height: responsive.getSpacing(12)),
//           _buildTimingItem(
//             responsive,
//             Icons.calendar_today,
//             'Deadline',
//             DateFormat('dd MMM yyyy, hh:mm a').format(deadline),
//             0xFFA855F7,
//           ),
//           SizedBox(height: responsive.getSpacing(12)),
//           _buildTimingItem(
//             responsive,
//             Icons.access_time,
//             'Remaining',
//             remainingText,
//             0xFFF59E0B,
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildTimingItem(
//     ResponsiveHelper responsive,
//     IconData icon,
//     String label,
//     String value,
//     int colorValue, {
//     bool showEdit = false,
//   }) {
//     Color color = Color(colorValue);

//     return Row(
//       children: [
//         Icon(icon, size: responsive.getIconSize(20), color: color),
//         SizedBox(width: responsive.getSpacing(8)),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 children: [
//                   Text(
//                     label,
//                     style: TextStyle(
//                       fontSize: responsive.getFontSize(12),
//                       fontWeight: FontWeight.w600,
//                       color: const Color(0xFF1F2937),
//                     ),
//                   ),
//                   if (showEdit) ...[
//                     SizedBox(width: responsive.getSpacing(8)),
//                     GestureDetector(
//                       onTap: _editWorkScheduleDeadline,
//                       child: Icon(
//                         Icons.edit,
//                         size: responsive.getIconSize(14),
//                         color: const Color(0xFF2563EB),
//                       ),
//                     ),
//                   ],
//                 ],
//               ),
//               SizedBox(height: responsive.getSpacing(2)),
//               Text(
//                 value,
//                 style: TextStyle(
//                   fontSize: responsive.getFontSize(11),
//                   fontWeight: FontWeight.w500,
//                   color: const Color(0xFF6B7280),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   Future<void> _editWorkScheduleDeadline() async {
//     final stageId = _stageId ?? _stageTimer?['_id'];

//     if (stageId == null) {
//       ToastHelper.showError(
//         'Work schedule stage ID not available. Please refresh the page.',
//       );
//       return;
//     }

//     final currentDeadline =
//         _stageTimer != null && _stageTimer!['deadLine'] != null
//         ? DateTime.parse(_stageTimer!['deadLine'])
//         : DateTime.now().add(const Duration(days: 30));

//     final now = DateTime.now();
//     DateTime selectedDateTime = currentDeadline.isBefore(now)
//         ? now
//         : currentDeadline;

//     showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text('Edit Deadline'),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Text(
//               'Current Deadline: ${currentDeadline.toString().substring(0, 16)}',
//             ),
//             const SizedBox(height: 16),
//             StatefulBuilder(
//               builder: (context, setState) => Column(
//                 children: [
//                   Text(
//                     'Selected: ${selectedDateTime.toString().substring(0, 16)}',
//                   ),
//                   const SizedBox(height: 8),
//                   ElevatedButton(
//                     onPressed: () async {
//                       final date = await showDatePicker(
//                         context: context,
//                         initialDate: selectedDateTime.isBefore(now)
//                             ? now
//                             : selectedDateTime,
//                         firstDate: now,
//                         lastDate: now.add(const Duration(days: 365)),
//                       );
//                       if (date != null) {
//                         final time = await showTimePicker(
//                           context: context,
//                           initialTime: TimeOfDay.fromDateTime(selectedDateTime),
//                         );
//                         if (time != null) {
//                           setState(() {
//                             selectedDateTime = DateTime(
//                               date.year,
//                               date.month,
//                               date.day,
//                               time.hour,
//                               time.minute,
//                             );
//                           });
//                         }
//                       }
//                     },
//                     child: const Text('Select Date & Time'),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               Navigator.pop(ctx);
//               try {
//                 // Use work schedule deadline update endpoint (similar to site measurement)
//                 final response =
//                     await WorkScheduleService.updateWorkTaskDeadline(
//                       projectId: widget.project.id,
//                       formId: stageId,
//                       deadLine: selectedDateTime,
//                     );

//                 if (response.success) {
//                   ToastHelper.showSuccess('Deadline updated successfully');
//                   await Future.delayed(Duration(milliseconds: 500));
//                   await _loadStageTimer();
//                   setState(() {});
//                 } else {
//                   ToastHelper.showError(response.message);
//                 }
//               } catch (e) {
//                 ToastHelper.showError('Failed to update deadline');
//               }
//             },
//             child: const Text('Update Deadline'),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _loadStageTimer() async {
//     try {
//       // Try multiple work schedule endpoints to find the stage ID

//       final workTaskMainResponse = await WorkScheduleService.getWorkTaskMain(
//         widget.project.id,
//       );

//       if (workTaskMainResponse.success && workTaskMainResponse.data != null) {
//         final stageId = workTaskMainResponse.data?['_id'] as String?;
//         final timerData =
//             workTaskMainResponse.data?['timer'] as Map<String, dynamic>?;

//         if (mounted && stageId != null) {
//           setState(() {
//             _stageTimer = timerData;
//             _stageId = stageId;
//           });

//           return;
//         }
//       }

//       final workScheduleResponse = await WorkScheduleService.getWorkSchedule(
//         widget.project.id,
//       );

//       if (workScheduleResponse.success && workScheduleResponse.data != null) {
//         final stageId = workScheduleResponse.data?['_id'] as String?;
//         final timerData =
//             workScheduleResponse.data?['timer'] as Map<String, dynamic>?;

//         if (mounted && stageId != null) {
//           setState(() {
//             _stageTimer = timerData;
//             _stageId = stageId;
//           });

//           return;
//         }
//       }

//       final dailyScheduleResponse = await WorkScheduleService.getDailySchedule(
//         widget.project.id,
//       );

//       if (dailyScheduleResponse.success && dailyScheduleResponse.data != null) {
//         final stageId = dailyScheduleResponse.data?['_id'] as String?;
//         final timerData =
//             dailyScheduleResponse.data?['timer'] as Map<String, dynamic>?;

//         if (mounted && stageId != null) {
//           setState(() {
//             _stageTimer = timerData;
//             _stageId = stageId;
//           });

//           return;
//         }
//       }

//       // Fallback to requirement form approach

//       final response = await RequirementFormService.getRequirementForm(
//         projectId: widget.project.id,
//       );

//       if (response.success && response.data != null) {
//         final timerData = response.data!['timer'] as Map<String, dynamic>?;
//         final formId = response.data!['_id'] as String?;

//         if (mounted) {
//           setState(() {
//             _stageTimer = timerData;
//             _stageId = formId;
//           });
//         }
//       }
//     } catch (e, stackTrace) {}
//   }

//   void _showGuidelinesDialog() {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Stage Guidelines'),
//         content: SizedBox(
//           width: double.maxFinite,
//           child: StageGuidelineWidget(
//             organizationId: widget.organization.id,
//             stageName: 'workschedule',
//             onGuidelinesUpdated: () {
//               // No need to reload requirement form for guidelines
//             },
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Close'),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSampleDesignErrorBox(ResponsiveHelper responsive) {
//     return Center(
//       child: Container(
//         margin: EdgeInsets.all(responsive.getSpacing(16)),
//         padding: EdgeInsets.all(responsive.getSpacing(20)),
//         decoration: BoxDecoration(
//           color: const Color(0xFFFEE2E2),
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: const Color(0xFFFCA5A5)),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.red.withOpacity(0.1),
//               blurRadius: 8,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(
//               Icons.design_services_outlined,
//               color: const Color(0xFFDC2626),
//               size: responsive.getIconSize(32),
//             ),
//             SizedBox(width: responsive.getSpacing(16)),
//             Expanded(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'Sample Design Not Completed',
//                     style: TextStyle(
//                       fontSize: responsive.getFontSize(16),
//                       fontWeight: FontWeight.w700,
//                       color: const Color(0xFFDC2626),
//                     ),
//                   ),
//                   SizedBox(height: responsive.getSpacing(8)),
//                   Text(
//                     'Sample design must be completed before starting work schedule.',
//                     style: TextStyle(
//                       fontSize: responsive.getFontSize(14),
//                       color: const Color(0xFF991B1B),
//                       height: 1.4,
//                     ),
//                   ),
//                   SizedBox(height: responsive.getSpacing(12)),
//                   SizedBox(
//                     width: double.infinity,
//                     height: responsive.getButtonHeight(),
//                     child: ElevatedButton.icon(
//                       onPressed: () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (context) => SampleDesignFilesPage(
//                               project: widget.project,
//                               organization: widget.organization,
//                               userRole: widget.userRole,
//                             ),
//                           ),
//                         );
//                       },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: const Color(0xFF3B82F6),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                       ),
//                       icon: Icon(
//                         Icons.arrow_back,
//                         size: responsive.getIconSize(18),
//                       ),
//                       label: Text(
//                         'Back to Sample Design',
//                         style: TextStyle(
//                           fontSize: responsive.getFontSize(14),
//                           fontWeight: FontWeight.w600,
//                           color: Colors.white,
//                         ),
//                       ),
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
// }
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:intl/intl.dart';
// import 'package:vertical_living/views/events/add_events_page.dart';
// import 'package:vertical_living/views/project/sample_design_file_page.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/project.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
// import 'package:vertical_living/services/work/work_schedule_apis.dart';
// import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
// import 'package:vertical_living/widgets/staff_assignment_widget.dart';
// import 'package:vertical_living/widgets/stage_guideline_widget.dart';
// import '../../services/project/requirement_form_service.dart';
// import '../../services/staff/staff assignment service.dart';
// import '../project/technical_consultation_page.dart';
// import 'work_schedule_calendar_page.dart';
// import '../reports/reports_list_page.dart';

// // ─── UI tokens (matches sample_design_file_page.dart) ────────────────────────
// const _gradient = LinearGradient(
//   begin: Alignment.topCenter,
//   end: Alignment.bottomCenter,
//   colors: [Color(0xFF5B89FF), Color(0xFFA4B9FF)],
// );
// const _accentBlue = Color(0xFF5B89FF);
// const _textPrimary = Color(0xFF343D49);
// const _textSecond = Color(0xFF64748B);
// const _textMuted = Color(0xFF94A3B8);
// const _bgCard = Color(0xFFF8FAFF);
// const _bgItem = Color(0xFFF1F5FF);
// const _borderColor = Color(0xFF5B89FF);
// // ─────────────────────────────────────────────────────────────────────────────

// class WorkScheduleOverviewPage extends StatefulWidget {
//   final Project project;
//   final Organization organization;
//   final UserRole userRole;
//   final bool sampleDesignCompleted;

//   const WorkScheduleOverviewPage({
//     Key? key,
//     required this.project,
//     required this.organization,
//     required this.userRole,
//     this.sampleDesignCompleted = false,
//   }) : super(key: key);

//   @override
//   State<WorkScheduleOverviewPage> createState() =>
//       _WorkScheduleOverviewPageState();
// }

// class _WorkScheduleOverviewPageState extends State<WorkScheduleOverviewPage> {
//   String? _selectedStaff;
//   String? _assignedStaffId;
//   String? _assignedStaffName;
//   Map<String, dynamic>? _stageTimer;
//   String? _stageId;
//   Map<String, dynamic>? _stageInfo;
//   bool _loadingStageInfo = true;
//   bool completedBeforeDeadline = false;

//   @override
//   void initState() {
//     super.initState();
//     context.read<ProjectStageBloc>().add(LoadProjectStage(widget.project.id));
//     _loadStageInfo();
//     _loadAssignedStaff();
//     _loadStageTimer();
//   }

//   // ── Loaders ───────────────────────────────────────────────────────────────

//   Future<void> _loadStageInfo() async {
//     setState(() => _loadingStageInfo = true);
//     try {
//       final response = await WorkScheduleService.getWorkTaskMain(
//         widget.project.id,
//       );
//       if (mounted && response.success && response.data != null) {
//         final data = Map<String, dynamic>.from(response.data as Map);
//         final timer = data['timer'] as Map<String, dynamic>?;
//         final deadline = timer?['deadLine'] != null
//             ? DateTime.tryParse(timer!['deadLine'])
//             : null;
//         final completedAt = timer?['completedAt'] != null
//             ? DateTime.tryParse(timer!['completedAt'])
//             : null;
//         setState(() {
//           _stageInfo = data;
//           if (deadline != null && completedAt != null) {
//             completedBeforeDeadline = completedAt.isBefore(deadline);
//           }
//           _loadingStageInfo = false;
//         });
//       } else {
//         if (mounted) setState(() => _loadingStageInfo = false);
//       }
//     } catch (_) {
//       if (mounted) setState(() => _loadingStageInfo = false);
//     }
//   }

//   Future<void> _loadAssignedStaff() async {
//     try {
//       final service = StaffAssignmentService();
//       final assignment = await service.getStageAssignment(
//         projectId: widget.project.id,
//         stageName: 'WorkMainStageScheduleModel',
//       );
//       if (assignment != null && mounted) {
//         setState(() {
//           _assignedStaffId = assignment['staffId'];
//           _assignedStaffName = assignment['staffName'];
//         });
//       }
//     } catch (_) {}
//   }

//   Future<void> _loadStageTimer() async {
//     try {
//       final res = await WorkScheduleService.getWorkTaskMain(widget.project.id);
//       if (res.success && res.data != null) {
//         final stageId = res.data?['_id'] as String?;
//         final timerData = res.data?['timer'] as Map<String, dynamic>?;
//         if (mounted && stageId != null) {
//           setState(() {
//             _stageTimer = timerData;
//             _stageId = stageId;
//           });
//           return;
//         }
//       }
//       final fallback = await RequirementFormService.getRequirementForm(
//         projectId: widget.project.id,
//       );
//       if (fallback.success && fallback.data != null && mounted) {
//         setState(() {
//           _stageTimer = fallback.data!['timer'] as Map<String, dynamic>?;
//           _stageId = fallback.data!['_id'] as String?;
//         });
//       }
//     } catch (_) {}
//   }

//   // ── Helpers ───────────────────────────────────────────────────────────────

//   DateTime _parseSafe(String s) {
//     final p = DateTime.parse(s);
//     return (!s.endsWith('Z') && !s.contains('+')) ? p : p.toLocal();
//   }

//   String _fmt(DateTime? d) =>
//       d == null ? 'Not set' : DateFormat('dd MMM yyyy').format(d);

//   String _calcDays(DateTime? start, DateTime? end) {
//     if (start == null) return '0 days';
//     return '${(end ?? DateTime.now()).difference(start).inDays} days';
//   }

//   // ── Guidelines ────────────────────────────────────────────────────────────

//   void _showGuidelinesDialog() {
//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         backgroundColor: _bgCard,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         title: const Text(
//           'Stage Guidelines',
//           style: TextStyle(
//             fontFamily: 'Poppins',
//             fontWeight: FontWeight.w500,
//             fontSize: 16,
//             color: _textPrimary,
//           ),
//         ),
//         content: SizedBox(
//           width: double.maxFinite,
//           child: StageGuidelineWidget(
//             organizationId: widget.organization.id,
//             stageName: 'workschedule',
//             onGuidelinesUpdated: () {},
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text(
//               'Close',
//               style: TextStyle(fontFamily: 'Poppins', color: _textSecond),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── Edit deadline ─────────────────────────────────────────────────────────

//   Future<void> _editDeadline() async {
//     final stageId = _stageId ?? _stageTimer?['_id'];
//     if (stageId == null) {
//       ToastHelper.showError('Stage ID not available. Please refresh.');
//       return;
//     }
//     final stageTimer = _stageInfo?['timer'] as Map<String, dynamic>?;
//     final currentDeadline = stageTimer?['deadLine'] != null
//         ? DateTime.parse(stageTimer!['deadLine'])
//         : DateTime.now().add(const Duration(days: 15));
//     final now = DateTime.now();
//     DateTime sel = currentDeadline.isBefore(now) ? now : currentDeadline;

//     showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         backgroundColor: _bgCard,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         title: const Text(
//           'Edit Deadline',
//           style: TextStyle(fontFamily: 'Poppins', color: _textPrimary),
//         ),
//         content: StatefulBuilder(
//           builder: (context, ss) => Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: _bgItem,
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: Text(
//                   'Current: ${DateFormat('dd MMM yyyy, hh:mm a').format(currentDeadline)}',
//                   style: const TextStyle(
//                     fontFamily: 'Poppins',
//                     color: _textSecond,
//                     fontSize: 12,
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 12),
//               Text(
//                 'Selected: ${DateFormat('dd MMM yyyy, hh:mm a').format(sel)}',
//                 style: const TextStyle(
//                   fontFamily: 'Poppins',
//                   color: _textPrimary,
//                   fontSize: 13,
//                 ),
//               ),
//               const SizedBox(height: 10),
//               GestureDetector(
//                 onTap: () async {
//                   final date = await showDatePicker(
//                     context: context,
//                     initialDate: sel.isBefore(now) ? now : sel,
//                     firstDate: now,
//                     lastDate: now.add(const Duration(days: 365)),
//                   );
//                   if (date != null) {
//                     final time = await showTimePicker(
//                       context: context,
//                       initialTime: TimeOfDay.fromDateTime(sel),
//                     );
//                     if (time != null) {
//                       ss(
//                         () => sel = DateTime(
//                           date.year,
//                           date.month,
//                           date.day,
//                           time.hour,
//                           time.minute,
//                         ),
//                       );
//                     }
//                   }
//                 },
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 14,
//                     vertical: 10,
//                   ),
//                   decoration: const BoxDecoration(
//                     gradient: _gradient,
//                     borderRadius: BorderRadius.all(Radius.circular(10)),
//                   ),
//                   child: const Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Icon(
//                         Icons.edit_calendar_outlined,
//                         color: Colors.white,
//                         size: 16,
//                       ),
//                       SizedBox(width: 6),
//                       Text(
//                         'Select Date & Time',
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           color: Colors.white,
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx),
//             child: const Text(
//               'Cancel',
//               style: TextStyle(fontFamily: 'Poppins', color: _textSecond),
//             ),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               Navigator.pop(ctx);
//               final response = await WorkScheduleService.updateWorkTaskDeadline(
//                 projectId: widget.project.id,
//                 formId: stageId,
//                 deadLine: sel,
//               );
//               if (response.success) {
//                 ToastHelper.showSuccess('Deadline updated successfully');
//                 await _loadStageTimer();
//                 await _loadStageInfo();
//               } else {
//                 ToastHelper.showError(response.message);
//               }
//             },
//             style: ElevatedButton.styleFrom(backgroundColor: _accentBlue),
//             child: const Text(
//               'Update',
//               style: TextStyle(fontFamily: 'Poppins', color: Colors.white),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ═══════════════════════════════════════════════════════════════════════════
//   //  BUILD
//   // ═══════════════════════════════════════════════════════════════════════════

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);

//     return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
//       builder: (context, state) {
//         bool canAccess = false;
//         bool isCompleted = false;

//         if (state is ProjectStageLoaded) {
//           canAccess = state.stageState.sampleDesignCompleted;
//           isCompleted = state.stageState.workScheduleCompleted;
//         } else {
//           canAccess = widget.sampleDesignCompleted;
//         }

//         if (!canAccess && _stageInfo != null) {
//           canAccess = (_stageInfo!['status'] as String?) == 'completed';
//         }

//         final completedAt = _stageInfo?['completedAt'] != null
//             ? DateTime.parse(_stageInfo!['completedAt'])
//             : null;
//         final isStageCompleted = completedAt != null || isCompleted;

//         return Scaffold(
//           backgroundColor: _bgItem,

//           // ── AppBar ────────────────────────────────────────────────────────
//           appBar: AppBar(
//             backgroundColor: _bgItem,
//             elevation: 0,
//             leading: Builder(
//               builder: (ctx) => IconButton(
//                 icon: const Icon(Icons.menu, color: _textSecond),
//                 onPressed: () => Scaffold.of(ctx).openDrawer(),
//               ),
//             ),
//             titleSpacing: 0,
//             title: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'Work Schedule',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: responsive.getFontSize(17),
//                     fontWeight: FontWeight.w500,
//                     color: _textPrimary,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 Row(
//                   children: [
//                     Container(
//                       width: 6,
//                       height: 6,
//                       decoration: const BoxDecoration(
//                         gradient: _gradient,
//                         shape: BoxShape.circle,
//                       ),
//                     ),
//                     const SizedBox(width: 6),
//                     ShaderMask(
//                       shaderCallback: (b) => _gradient.createShader(b),
//                       child: Text(
//                         'Stage Active',
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: responsive.getFontSize(11),
//                           color: Colors.white,
//                           fontWeight: FontWeight.w400,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//             actions: [
//               Padding(
//                 padding: const EdgeInsets.only(right: 12),
//                 child: GestureDetector(
//                   onTap: canAccess ? _showGuidelinesDialog : null,
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 12,
//                       vertical: 6,
//                     ),
//                     decoration: BoxDecoration(
//                       color: _bgItem,
//                       borderRadius: BorderRadius.circular(20),
//                       border: Border.all(
//                         color: _borderColor.withOpacity(0.25),
//                         width: 1,
//                       ),
//                     ),
//                     child: Row(
//                       children: [
//                         ShaderMask(
//                           shaderCallback: (b) => _gradient.createShader(b),
//                           child: const Icon(
//                             Icons.lightbulb_outline,
//                             size: 15,
//                             color: Colors.white,
//                           ),
//                         ),
//                         const SizedBox(width: 5),
//                         ShaderMask(
//                           shaderCallback: (b) => _gradient.createShader(b),
//                           child: Text(
//                             'Guidelines',
//                             style: TextStyle(
//                               fontFamily: 'Poppins',
//                               fontSize: responsive.getFontSize(12),
//                               fontWeight: FontWeight.w500,
//                               color: Colors.white,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),

//           drawer: ProjectDetailPageDrawer(
//             project: widget.project,
//             organization: widget.organization,
//             userRole: widget.userRole,
//           ),

//           // ── Mark Complete bottom button ────────────────────────────────────
//           bottomNavigationBar: Padding(
//             padding: const EdgeInsets.all(16),
//             child: GestureDetector(
//               onTap: (!canAccess || _loadingStageInfo || isStageCompleted)
//                   ? null
//                   : () async {
//                       try {
//                         setState(() => _loadingStageInfo = true);
//                         final res =
//                             await WorkScheduleService.updateCompletionStatus(
//                               widget.project.id,
//                             );
//                         if (res.success || res.statusCode == 400) {
//                           context.read<ProjectStageBloc>().add(
//                             CompleteStage(widget.project.id, 4),
//                           );
//                           ToastHelper.showSuccess(
//                             'Work Schedule marked as complete',
//                           );
//                           Navigator.pushReplacement(
//                             context,
//                             MaterialPageRoute(
//                               builder: (_) => TechnicalConsultationPage(
//                                 project: widget.project,
//                                 organization: widget.organization,
//                                 userRole: widget.userRole,
//                               ),
//                             ),
//                           );
//                         } else {
//                           ToastHelper.showError(
//                             'Failed to mark complete: ${res.message}',
//                           );
//                         }
//                       } catch (_) {
//                         ToastHelper.showError('Something went wrong');
//                       } finally {
//                         if (mounted) setState(() => _loadingStageInfo = false);
//                       }
//                     },
//               child: AnimatedContainer(
//                 duration: const Duration(milliseconds: 200),
//                 height: 52,
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(14),
//                   gradient: isStageCompleted
//                       ? const LinearGradient(
//                           begin: Alignment.topCenter,
//                           end: Alignment.bottomCenter,
//                           colors: [Color(0xFF3D6ADB), Color(0xFF8FA8F0)],
//                         )
//                       : !canAccess
//                       ? const LinearGradient(
//                           colors: [Color(0xFFD1D5DB), Color(0xFFD1D5DB)],
//                         )
//                       : const LinearGradient(
//                           begin: Alignment.topCenter,
//                           end: Alignment.bottomCenter,
//                           colors: [Color(0xFF5887FF), Color(0xFFA4B9FF)],
//                         ),
//                   boxShadow: (canAccess && !isStageCompleted)
//                       ? [
//                           BoxShadow(
//                             color: const Color(0xFF5887FF).withOpacity(0.30),
//                             blurRadius: 18,
//                             spreadRadius: 1,
//                             offset: const Offset(0, 8),
//                           ),
//                         ]
//                       : [],
//                 ),
//                 child: Center(
//                   child: _loadingStageInfo
//                       ? const SizedBox(
//                           width: 20,
//                           height: 20,
//                           child: CircularProgressIndicator(
//                             strokeWidth: 2,
//                             color: Colors.white,
//                           ),
//                         )
//                       : Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Icon(
//                               isStageCompleted
//                                   ? Icons.check_circle
//                                   : Icons.check_circle_outline,
//                               color: Colors.white,
//                               size: 18,
//                             ),
//                             const SizedBox(width: 8),
//                             Text(
//                               isStageCompleted
//                                   ? 'Completed'
//                                   : 'Mark as Complete',
//                               style: const TextStyle(
//                                 fontFamily: 'Poppins',
//                                 fontWeight: FontWeight.w500,
//                                 color: Colors.white,
//                                 fontSize: 14,
//                               ),
//                             ),
//                           ],
//                         ),
//                 ),
//               ),
//             ),
//           ),

//           // ── Body ──────────────────────────────────────────────────────────
//           body: SafeArea(
//             child: RefreshIndicator(
//               color: _accentBlue,
//               onRefresh: () async {
//                 await _loadStageInfo();
//                 await _loadStageTimer();
//               },
//               child: SingleChildScrollView(
//                 physics: const AlwaysScrollableScrollPhysics(),
//                 padding: EdgeInsets.all(responsive.getSpacing(16)),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     if (!canAccess)
//                       _buildSampleDesignErrorBox(responsive)
//                     else ...[
//                       // 1. Stage Progress Card
//                       _buildStageProgressCard(responsive),
//                       SizedBox(height: responsive.getSpacing(16)),

//                       // 2. Staff Assignment
//                       StaffAssignmentWidget(
//                         project: widget.project,
//                         organization: widget.organization,
//                         userRole: widget.userRole,
//                         stageName: 'WorkMainStageScheduleModel',
//                         assignedStaffId: _assignedStaffId,
//                         assignedStaffName: _assignedStaffName,
//                         onStaffAssigned: (staffId, staffName) {
//                           setState(() {
//                             _assignedStaffId = staffId;
//                             _assignedStaffName = staffName;
//                           });
//                         },
//                       ),
//                       SizedBox(height: responsive.getSpacing(16)),

//                       // 3. Inline nav tiles — Calendar / Add Event / Report Lists
//                       _buildInlineNavTiles(responsive, canAccess),

//                       const SizedBox(height: 80),
//                     ],
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }

//   // ═══════════════════════════════════════════════════════════════════════════
//   //  INLINE NAV TILES  (in body, below staff widget)
//   // ═══════════════════════════════════════════════════════════════════════════

//   Widget _buildInlineNavTiles(ResponsiveHelper responsive, bool canAccess) {
//     final tiles = [
//       _NavTile(
//         icon: Icons.calendar_month,
//         label: 'Calendar',
//         subtitle: 'View daily task schedule',
//         color: _accentBlue,
//         onTap: canAccess
//             ? () => Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (_) => WorkScheduleCalendarPage(
//                     project: widget.project,
//                     selectedStaff: _selectedStaff,
//                     organization: widget.organization,
//                   ),
//                 ),
//               )
//             : null,
//       ),
//       _NavTile(
//         icon: Icons.event_note,
//         label: 'Add Event',
//         subtitle: 'Create a new event entry',
//         color: const Color(0xFF7C3AED),
//         onTap: canAccess
//             ? () async {
//                 await Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (_) => AddEventsPage(
//                       selectedDate: DateTime.now(),
//                       project: widget.project,
//                       selectedStaff: _selectedStaff,
//                     ),
//                   ),
//                 );
//               }
//             : null,
//       ),
//       _NavTile(
//         icon: Icons.assignment,
//         label: 'Report Lists',
//         subtitle: 'View all submitted reports',
//         color: const Color(0xFFF59E0B),
//         onTap: canAccess
//             ? () => Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (_) => ReportsListPage(projectId: widget.project.id),
//                 ),
//               )
//             : null,
//       ),
//     ];

//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         children: List.generate(tiles.length, (i) {
//           final t = tiles[i];
//           final isLast = i == tiles.length - 1;
//           return Column(
//             children: [
//               InkWell(
//                 onTap: t.onTap,
//                 borderRadius: BorderRadius.vertical(
//                   top: i == 0 ? const Radius.circular(16) : Radius.zero,
//                   bottom: isLast ? const Radius.circular(16) : Radius.zero,
//                 ),
//                 child: Padding(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 16,
//                     vertical: 14,
//                   ),
//                   child: Row(
//                     children: [
//                       // Colored icon box
//                       Container(
//                         width: 42,
//                         height: 42,
//                         decoration: BoxDecoration(
//                           color: t.color.withOpacity(0.10),
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         child: Center(
//                           child: Icon(t.icon, color: t.color, size: 20),
//                         ),
//                       ),
//                       const SizedBox(width: 14),
//                       // Text
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               t.label,
//                               style: TextStyle(
//                                 fontFamily: 'Poppins',
//                                 fontSize: responsive.getFontSize(13),
//                                 fontWeight: FontWeight.w600,
//                                 color: canAccess ? _textPrimary : _textMuted,
//                               ),
//                             ),
//                             const SizedBox(height: 2),
//                             Text(
//                               t.subtitle,
//                               style: TextStyle(
//                                 fontFamily: 'Poppins',
//                                 fontSize: responsive.getFontSize(11),
//                                 color: _textMuted,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       // Arrow
//                       Icon(
//                         Icons.arrow_forward_ios,
//                         size: 13,
//                         color: canAccess
//                             ? t.color.withOpacity(0.7)
//                             : _textMuted,
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               if (!isLast)
//                 Divider(
//                   height: 1,
//                   thickness: 1,
//                   indent: 72,
//                   endIndent: 16,
//                   color: const Color(0xFFE5E7EB),
//                 ),
//             ],
//           );
//         }),
//       ),
//     );
//   }

//   // ═══════════════════════════════════════════════════════════════════════════
//   //  STAGE PROGRESS CARD
//   // ═══════════════════════════════════════════════════════════════════════════

//   Widget _buildStageProgressCard(ResponsiveHelper r) {
//     final timer = _stageInfo?['timer'] as Map<String, dynamic>?;
//     final startedAt = timer?['startedAt'] != null
//         ? _parseSafe(timer!['startedAt'])
//         : null;
//     final deadline = timer?['deadLine'] != null
//         ? _parseSafe(timer!['deadLine'])
//         : null;
//     final completedAt = timer?['completedAt'] != null
//         ? _parseSafe(timer!['completedAt'])
//         : null;

//     int step = 0;
//     if (startedAt != null) step = 1;
//     if (deadline != null) step = 2;
//     if (completedAt != null) step = 3;

//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(16),
//         gradient: const LinearGradient(
//           begin: Alignment.topCenter,
//           end: Alignment.bottomCenter,
//           colors: [Color(0xFF5B89FF), Color(0xFFA2B8FF), Color(0xFFA4B9FF)],
//         ),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Row(
//                 children: [
//                   const Icon(Icons.access_time, color: Colors.white, size: 17),
//                   const SizedBox(width: 6),
//                   Text(
//                     'Stage Progress',
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontWeight: FontWeight.w500,
//                       fontFamily: 'Poppins',
//                       fontSize: r.getFontSize(13),
//                     ),
//                   ),
//                 ],
//               ),
//               GestureDetector(
//                 onTap: _editDeadline,
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 10,
//                     vertical: 4,
//                   ),
//                   decoration: BoxDecoration(
//                     color: Colors.white.withOpacity(0.20),
//                     borderRadius: BorderRadius.circular(20),
//                     border: Border.all(color: Colors.white.withOpacity(0.28)),
//                   ),
//                   child: Row(
//                     children: [
//                       const Icon(
//                         Icons.edit_calendar_outlined,
//                         size: 13,
//                         color: Colors.white,
//                       ),
//                       const SizedBox(width: 5),
//                       Text(
//                         'Edit',
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontFamily: 'Poppins',
//                           fontSize: r.getFontSize(11),
//                           fontWeight: FontWeight.w400,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 14),
//           Row(
//             children: [
//               _circle(step >= 1, r),
//               _line(step >= 2),
//               _circle(step >= 2, r),
//               _line(step >= 3),
//               _circle(step >= 3, r),
//             ],
//           ),
//           const SizedBox(height: 10),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               _stageLabel('Started', _fmt(startedAt), r),
//               _stageLabel('Completed', _fmt(completedAt), r),
//               _stageLabel('Deadline', _fmt(deadline), r),
//             ],
//           ),
//           const SizedBox(height: 14),
//           Row(
//             children: [
//               Expanded(
//                 child: _infoBox(
//                   'Days taken',
//                   _calcDays(startedAt, completedAt),
//                   r,
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Expanded(
//                 child: _infoBox(
//                   'Status',
//                   completedBeforeDeadline ? 'Early' : 'Delayed',
//                   r,
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _circle(bool active, ResponsiveHelper r) => Container(
//     width: r.getSpacing(26),
//     height: r.getSpacing(26),
//     decoration: BoxDecoration(
//       shape: BoxShape.circle,
//       color: Colors.white.withOpacity(active ? 1.0 : 0.28),
//     ),
//     child: active
//         ? Icon(
//             Icons.check,
//             size: r.getIconSize(14),
//             color: const Color(0xFF5E84D8),
//           )
//         : null,
//   );

//   Widget _line(bool active) => Expanded(
//     child: Container(
//       height: 2,
//       color: Colors.white.withOpacity(active ? 0.80 : 0.30),
//     ),
//   );

//   Widget _stageLabel(String title, String date, ResponsiveHelper r) => Column(
//     children: [
//       Text(
//         title,
//         style: TextStyle(
//           color: Colors.white,
//           fontFamily: 'Poppins',
//           fontSize: r.getFontSize(11),
//           fontWeight: FontWeight.w400,
//         ),
//       ),
//       SizedBox(height: r.getSpacing(4)),
//       Text(
//         date,
//         style: TextStyle(
//           color: Colors.white.withOpacity(0.75),
//           fontFamily: 'Poppins',
//           fontSize: r.getFontSize(10),
//         ),
//       ),
//     ],
//   );

//   Widget _infoBox(String title, String value, ResponsiveHelper r) => Container(
//     padding: const EdgeInsets.all(12),
//     decoration: BoxDecoration(
//       color: Colors.white.withOpacity(0.16),
//       borderRadius: BorderRadius.circular(14),
//       border: Border.all(color: Colors.white.withOpacity(0.20)),
//     ),
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           title,
//           style: TextStyle(
//             color: Colors.white.withOpacity(0.80),
//             fontFamily: 'Poppins',
//             fontSize: r.getFontSize(11),
//             fontWeight: FontWeight.w400,
//           ),
//         ),
//         const SizedBox(height: 4),
//         Text(
//           value,
//           style: TextStyle(
//             color: Colors.white,
//             fontFamily: 'Poppins',
//             fontWeight: FontWeight.w500,
//             fontSize: r.getFontSize(14),
//           ),
//         ),
//       ],
//     ),
//   );

//   // ── Access error ──────────────────────────────────────────────────────────

//   Widget _buildSampleDesignErrorBox(ResponsiveHelper responsive) {
//     return Center(
//       child: Container(
//         margin: EdgeInsets.all(responsive.getSpacing(16)),
//         padding: EdgeInsets.all(responsive.getSpacing(20)),
//         decoration: BoxDecoration(
//           color: const Color(0xFFFEE2E2),
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: const Color(0xFFFCA5A5)),
//         ),
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Icon(
//               Icons.design_services_outlined,
//               color: const Color(0xFFDC2626),
//               size: responsive.getIconSize(32),
//             ),
//             SizedBox(width: responsive.getSpacing(16)),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'Sample Design Not Completed',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: responsive.getFontSize(15),
//                       fontWeight: FontWeight.w700,
//                       color: const Color(0xFFDC2626),
//                     ),
//                   ),
//                   SizedBox(height: responsive.getSpacing(6)),
//                   Text(
//                     'Sample design must be completed before starting work schedule.',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: responsive.getFontSize(13),
//                       color: const Color(0xFF991B1B),
//                       height: 1.4,
//                     ),
//                   ),
//                   SizedBox(height: responsive.getSpacing(12)),
//                   GestureDetector(
//                     onTap: () => Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (_) => SampleDesignFilesPage(
//                           project: widget.project,
//                           organization: widget.organization,
//                           userRole: widget.userRole,
//                         ),
//                       ),
//                     ),
//                     child: Container(
//                       width: double.infinity,
//                       height: responsive.getButtonHeight(),
//                       decoration: BoxDecoration(
//                         gradient: _gradient,
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Icon(
//                             Icons.arrow_back,
//                             size: responsive.getIconSize(18),
//                             color: Colors.white,
//                           ),
//                           const SizedBox(width: 8),
//                           Text(
//                             'Back to Sample Design',
//                             style: TextStyle(
//                               fontFamily: 'Poppins',
//                               fontSize: responsive.getFontSize(13),
//                               fontWeight: FontWeight.w600,
//                               color: Colors.white,
//                             ),
//                           ),
//                         ],
//                       ),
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
// }

// // ── Data class for nav tiles ──────────────────────────────────────────────────
// class _NavTile {
//   final IconData icon;
//   final String label;
//   final String subtitle;
//   final Color color;
//   final VoidCallback? onTap;

//   const _NavTile({
//     required this.icon,
//     required this.label,
//     required this.subtitle,
//     required this.color,
//     this.onTap,
//   });
// }
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:intl/intl.dart';
// import 'package:vertical_living/views/events/add_events_page.dart';
// import 'package:vertical_living/views/project/sample_design_file_page.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/project.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
// import 'package:vertical_living/services/work/work_schedule_apis.dart';
// import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
// import 'package:vertical_living/widgets/staff_assignment_widget.dart';
// import 'package:vertical_living/widgets/stage_guideline_widget.dart';
// import '../../services/project/requirement_form_service.dart';
// import '../../services/staff/staff assignment service.dart';
// import '../project/technical_consultation_page.dart';
// import 'work_schedule_calendar_page.dart';
// import '../reports/reports_list_page.dart';
// import 'package:vertical_living/theme/app_colors.dart';

// class WorkScheduleOverviewPage extends StatefulWidget {
//   final Project project;
//   final Organization organization;
//   final UserRole userRole;
//   final bool sampleDesignCompleted;

//   const WorkScheduleOverviewPage({
//     Key? key,
//     required this.project,
//     required this.organization,
//     required this.userRole,
//     this.sampleDesignCompleted = false,
//   }) : super(key: key);

//   @override
//   State<WorkScheduleOverviewPage> createState() =>
//       _WorkScheduleOverviewPageState();
// }

// class _WorkScheduleOverviewPageState extends State<WorkScheduleOverviewPage> {
//   String? _selectedStaff;
//   String? _assignedStaffId;
//   String? _assignedStaffName;
//   Map<String, dynamic>? _stageTimer;
//   String? _stageId;
//   Map<String, dynamic>? _stageInfo;
//   bool _loadingStageInfo = true;
//   bool completedBeforeDeadline = false;

//   @override
//   void initState() {
//     super.initState();
//     context.read<ProjectStageBloc>().add(LoadProjectStage(widget.project.id));
//     _loadStageInfo();
//     _loadAssignedStaff();
//     _loadStageTimer();
//   }

//   // ── Loaders ───────────────────────────────────────────────────────────────

//   Future<void> _loadStageInfo() async {
//     setState(() => _loadingStageInfo = true);
//     try {
//       final response = await WorkScheduleService.getWorkTaskMain(
//         widget.project.id,
//       );
//       if (mounted && response.success && response.data != null) {
//         final data = Map<String, dynamic>.from(response.data as Map);
//         final timer = data['timer'] as Map<String, dynamic>?;
//         final deadline = timer?['deadLine'] != null
//             ? DateTime.tryParse(timer!['deadLine'])
//             : null;
//         final completedAt = timer?['completedAt'] != null
//             ? DateTime.tryParse(timer!['completedAt'])
//             : null;
//         setState(() {
//           _stageInfo = data;
//           if (deadline != null && completedAt != null) {
//             completedBeforeDeadline = completedAt.isBefore(deadline);
//           }
//           _loadingStageInfo = false;
//         });
//       } else {
//         if (mounted) setState(() => _loadingStageInfo = false);
//       }
//     } catch (_) {
//       if (mounted) setState(() => _loadingStageInfo = false);
//     }
//   }

//   Future<void> _loadAssignedStaff() async {
//     try {
//       final service = StaffAssignmentService();
//       final assignment = await service.getStageAssignment(
//         projectId: widget.project.id,
//         stageName: 'WorkMainStageScheduleModel',
//       );
//       if (assignment != null && mounted) {
//         setState(() {
//           _assignedStaffId = assignment['staffId'];
//           _assignedStaffName = assignment['staffName'];
//         });
//       }
//     } catch (_) {}
//   }

//   Future<void> _loadStageTimer() async {
//     try {
//       final res = await WorkScheduleService.getWorkTaskMain(widget.project.id);
//       if (res.success && res.data != null) {
//         final stageId = res.data?['_id'] as String?;
//         final timerData = res.data?['timer'] as Map<String, dynamic>?;
//         if (mounted && stageId != null) {
//           setState(() {
//             _stageTimer = timerData;
//             _stageId = stageId;
//           });
//           return;
//         }
//       }
//       final fallback = await RequirementFormService.getRequirementForm(
//         projectId: widget.project.id,
//       );
//       if (fallback.success && fallback.data != null && mounted) {
//         setState(() {
//           _stageTimer = fallback.data!['timer'] as Map<String, dynamic>?;
//           _stageId = fallback.data!['_id'] as String?;
//         });
//       }
//     } catch (_) {}
//   }

//   // ── Helpers ───────────────────────────────────────────────────────────────

//   DateTime _parseSafe(String s) {
//     final p = DateTime.parse(s);
//     return (!s.endsWith('Z') && !s.contains('+')) ? p : p.toLocal();
//   }

//   String _fmt(DateTime? d) =>
//       d == null ? 'Not set' : DateFormat('dd MMM yyyy').format(d);

//   String _calcDays(DateTime? start, DateTime? end) {
//     if (start == null) return '0 days';
//     return '${(end ?? DateTime.now()).difference(start).inDays} days';
//   }

//   // ── Guidelines ────────────────────────────────────────────────────────────

//   void _showGuidelinesDialog() {
//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         backgroundColor: AppColors.bgCard,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         title: const Text(
//           'Stage Guidelines',
//           style: TextStyle(
//             fontFamily: 'Poppins',
//             fontWeight: FontWeight.w500,
//             fontSize: 16,
//             color: AppColors.textPrimary,
//           ),
//         ),
//         content: SizedBox(
//           width: double.maxFinite,
//           child: StageGuidelineWidget(
//             organizationId: widget.organization.id,
//             stageName: 'workschedule',
//             onGuidelinesUpdated: () {},
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text(
//               'Close',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 color: AppColors.textSecond,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── Edit deadline ─────────────────────────────────────────────────────────

//   Future<void> _editDeadline() async {
//     final stageId = _stageId ?? _stageTimer?['_id'];
//     if (stageId == null) {
//       ToastHelper.showError('Stage ID not available. Please refresh.');
//       return;
//     }
//     final stageTimer = _stageInfo?['timer'] as Map<String, dynamic>?;
//     final currentDeadline = stageTimer?['deadLine'] != null
//         ? DateTime.parse(stageTimer!['deadLine'])
//         : DateTime.now().add(const Duration(days: 15));
//     final now = DateTime.now();
//     DateTime sel = currentDeadline.isBefore(now) ? now : currentDeadline;

//     showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         backgroundColor: AppColors.bgCard,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         title: const Text(
//           'Edit Deadline',
//           style: TextStyle(fontFamily: 'Poppins', color: AppColors.textPrimary),
//         ),
//         content: StatefulBuilder(
//           builder: (context, ss) => Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: AppColors.bgItem,
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: Text(
//                   'Current: ${DateFormat('dd MMM yyyy, hh:mm a').format(currentDeadline)}',
//                   style: const TextStyle(
//                     fontFamily: 'Poppins',
//                     color: AppColors.textSecond,
//                     fontSize: 12,
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 12),
//               Text(
//                 'Selected: ${DateFormat('dd MMM yyyy, hh:mm a').format(sel)}',
//                 style: const TextStyle(
//                   fontFamily: 'Poppins',
//                   color: AppColors.textPrimary,
//                   fontSize: 13,
//                 ),
//               ),
//               const SizedBox(height: 10),
//               GestureDetector(
//                 onTap: () async {
//                   final date = await showDatePicker(
//                     context: context,
//                     initialDate: sel.isBefore(now) ? now : sel,
//                     firstDate: now,
//                     lastDate: now.add(const Duration(days: 365)),
//                   );
//                   if (date != null) {
//                     final time = await showTimePicker(
//                       context: context,
//                       initialTime: TimeOfDay.fromDateTime(sel),
//                     );
//                     if (time != null) {
//                       ss(
//                         () => sel = DateTime(
//                           date.year,
//                           date.month,
//                           date.day,
//                           time.hour,
//                           time.minute,
//                         ),
//                       );
//                     }
//                   }
//                 },
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 14,
//                     vertical: 10,
//                   ),
//                   decoration: const BoxDecoration(
//                     gradient: AppColors.gradient,
//                     borderRadius: BorderRadius.all(Radius.circular(10)),
//                   ),
//                   child: const Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Icon(
//                         Icons.edit_calendar_outlined,
//                         color: Colors.white,
//                         size: 16,
//                       ),
//                       SizedBox(width: 6),
//                       Text(
//                         'Select Date & Time',
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           color: Colors.white,
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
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
//           ElevatedButton(
//             onPressed: () async {
//               Navigator.pop(ctx);
//               final response = await WorkScheduleService.updateWorkTaskDeadline(
//                 projectId: widget.project.id,
//                 formId: stageId,
//                 deadLine: sel,
//               );
//               if (response.success) {
//                 ToastHelper.showSuccess('Deadline updated successfully');
//                 await _loadStageTimer();
//                 await _loadStageInfo();
//               } else {
//                 ToastHelper.showError(response.message);
//               }
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: AppColors.accentBlue,
//             ),
//             child: const Text(
//               'Update',
//               style: TextStyle(fontFamily: 'Poppins', color: Colors.white),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ═══════════════════════════════════════════════════════════════════════════
//   //  BUILD
//   // ═══════════════════════════════════════════════════════════════════════════

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);

//     return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
//       builder: (context, state) {
//         bool canAccess = false;
//         bool isCompleted = false;

//         if (state is ProjectStageLoaded) {
//           canAccess = state.stageState.sampleDesignCompleted;
//           isCompleted = state.stageState.workScheduleCompleted;
//         } else {
//           canAccess = widget.sampleDesignCompleted;
//         }

//         if (!canAccess && _stageInfo != null) {
//           canAccess = (_stageInfo!['status'] as String?) == 'completed';
//         }

//         final completedAt = _stageInfo?['completedAt'] != null
//             ? DateTime.parse(_stageInfo!['completedAt'])
//             : null;
//         final isStageCompleted = completedAt != null || isCompleted;

//         return Scaffold(
//           backgroundColor: AppColors.bgItem,

//           // ── AppBar ────────────────────────────────────────────────────────
//           appBar: AppBar(
//             backgroundColor: AppColors.bgItem,
//             elevation: 0,
//             leading: Builder(
//               builder: (ctx) => IconButton(
//                 icon: const Icon(Icons.menu, color: AppColors.textSecond),
//                 onPressed: () => Scaffold.of(ctx).openDrawer(),
//               ),
//             ),
//             titleSpacing: 0,
//             title: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'Work Schedule',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: responsive.getFontSize(17),
//                     fontWeight: FontWeight.w500,
//                     color: AppColors.textPrimary,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 Row(
//                   children: [
//                     Container(
//                       width: 6,
//                       height: 6,
//                       decoration: const BoxDecoration(
//                         gradient: AppColors.gradient,
//                         shape: BoxShape.circle,
//                       ),
//                     ),
//                     const SizedBox(width: 6),
//                     ShaderMask(
//                       shaderCallback: (b) => AppColors.gradient.createShader(b),
//                       child: Text(
//                         'Stage Active',
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: responsive.getFontSize(11),
//                           color: Colors.white,
//                           fontWeight: FontWeight.w400,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//             actions: [
//               Padding(
//                 padding: const EdgeInsets.only(right: 12),
//                 child: GestureDetector(
//                   onTap: canAccess ? _showGuidelinesDialog : null,
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 12,
//                       vertical: 6,
//                     ),
//                     decoration: BoxDecoration(
//                       color: AppColors.bgItem,
//                       borderRadius: BorderRadius.circular(20),
//                       border: Border.all(
//                         color: AppColors.borderColor.withOpacity(0.25),
//                         width: 1,
//                       ),
//                     ),
//                     child: Row(
//                       children: [
//                         ShaderMask(
//                           shaderCallback: (b) =>
//                               AppColors.gradient.createShader(b),
//                           child: const Icon(
//                             Icons.lightbulb_outline,
//                             size: 15,
//                             color: Colors.white,
//                           ),
//                         ),
//                         const SizedBox(width: 5),
//                         ShaderMask(
//                           shaderCallback: (b) =>
//                               AppColors.gradient.createShader(b),
//                           child: Text(
//                             'Guidelines',
//                             style: TextStyle(
//                               fontFamily: 'Poppins',
//                               fontSize: responsive.getFontSize(12),
//                               fontWeight: FontWeight.w500,
//                               color: Colors.white,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),

//           drawer: ProjectDetailPageDrawer(
//             project: widget.project,
//             organization: widget.organization,
//             userRole: widget.userRole,
//           ),

//           // ── Mark Complete bottom button ────────────────────────────────────
//           bottomNavigationBar: Padding(
//             padding: const EdgeInsets.all(16),
//             child: GestureDetector(
//               onTap: (!canAccess || _loadingStageInfo || isStageCompleted)
//                   ? null
//                   : () async {
//                       try {
//                         setState(() => _loadingStageInfo = true);
//                         final res =
//                             await WorkScheduleService.updateCompletionStatus(
//                               widget.project.id,
//                             );
//                         if (res.success || res.statusCode == 400) {
//                           context.read<ProjectStageBloc>().add(
//                             CompleteStage(widget.project.id, 4),
//                           );
//                           ToastHelper.showSuccess(
//                             'Work Schedule marked as complete',
//                           );
//                           Navigator.pushReplacement(
//                             context,
//                             MaterialPageRoute(
//                               builder: (_) => TechnicalConsultationPage(
//                                 project: widget.project,
//                                 organization: widget.organization,
//                                 userRole: widget.userRole,
//                               ),
//                             ),
//                           );
//                         } else {
//                           ToastHelper.showError(
//                             'Failed to mark complete: ${res.message}',
//                           );
//                         }
//                       } catch (_) {
//                         ToastHelper.showError('Something went wrong');
//                       } finally {
//                         if (mounted) setState(() => _loadingStageInfo = false);
//                       }
//                     },
//               child: AnimatedContainer(
//                 duration: const Duration(milliseconds: 200),
//                 height: 52,
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(14),
//                   gradient: isStageCompleted
//                       ? AppColors.gradientCompleted
//                       : !canAccess
//                       ? const LinearGradient(
//                           colors: [Color(0xFFD1D5DB), Color(0xFFD1D5DB)],
//                         )
//                       : AppColors.gradient,
//                   boxShadow: (canAccess && !isStageCompleted)
//                       ? [
//                           BoxShadow(
//                             color: AppColors.accentBlue.withOpacity(0.30),
//                             blurRadius: 18,
//                             spreadRadius: 1,
//                             offset: const Offset(0, 8),
//                           ),
//                         ]
//                       : [],
//                 ),
//                 child: Center(
//                   child: _loadingStageInfo
//                       ? const SizedBox(
//                           width: 20,
//                           height: 20,
//                           child: CircularProgressIndicator(
//                             strokeWidth: 2,
//                             color: Colors.white,
//                           ),
//                         )
//                       : Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Icon(
//                               isStageCompleted
//                                   ? Icons.check_circle
//                                   : Icons.check_circle_outline,
//                               color: Colors.white,
//                               size: 18,
//                             ),
//                             const SizedBox(width: 8),
//                             Text(
//                               isStageCompleted
//                                   ? 'Completed'
//                                   : 'Mark as Complete',
//                               style: const TextStyle(
//                                 fontFamily: 'Poppins',
//                                 fontWeight: FontWeight.w500,
//                                 color: Colors.white,
//                                 fontSize: 14,
//                               ),
//                             ),
//                           ],
//                         ),
//                 ),
//               ),
//             ),
//           ),

//           // ── Body ──────────────────────────────────────────────────────────
//           body: SafeArea(
//             child: RefreshIndicator(
//               color: AppColors.accentBlue,
//               onRefresh: () async {
//                 await _loadStageInfo();
//                 await _loadStageTimer();
//               },
//               child: SingleChildScrollView(
//                 physics: const AlwaysScrollableScrollPhysics(),
//                 padding: EdgeInsets.all(responsive.getSpacing(16)),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     if (!canAccess)
//                       _buildSampleDesignErrorBox(responsive)
//                     else ...[
//                       // 1. Stage Progress Card
//                       _buildStageProgressCard(responsive),
//                       SizedBox(height: responsive.getSpacing(16)),

//                       // 2. Staff Assignment
//                       StaffAssignmentWidget(
//                         project: widget.project,
//                         organization: widget.organization,
//                         userRole: widget.userRole,
//                         stageName: 'WorkMainStageScheduleModel',
//                         assignedStaffId: _assignedStaffId,
//                         assignedStaffName: _assignedStaffName,
//                         onStaffAssigned: (staffId, staffName) {
//                           setState(() {
//                             _assignedStaffId = staffId;
//                             _assignedStaffName = staffName;
//                           });
//                         },
//                       ),
//                       SizedBox(height: responsive.getSpacing(16)),

//                       // 3. Inline nav tiles — Calendar / Add Event / Report Lists
//                       _buildInlineNavTiles(responsive, canAccess),

//                       const SizedBox(height: 80),
//                     ],
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }

//   // ═══════════════════════════════════════════════════════════════════════════
//   //  INLINE NAV TILES
//   // ═══════════════════════════════════════════════════════════════════════════

//   Widget _buildInlineNavTiles(ResponsiveHelper responsive, bool canAccess) {
//     final tiles = [
//       _NavTile(
//         icon: Icons.calendar_month,
//         label: 'Calendar',
//         subtitle: 'View daily task schedule',
//         color: AppColors.accentBlue,
//         onTap: canAccess
//             ? () => Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (_) => WorkScheduleCalendarPage(
//                     project: widget.project,
//                     selectedStaff: _selectedStaff,
//                     organization: widget.organization,
//                   ),
//                 ),
//               )
//             : null,
//       ),
//       _NavTile(
//         icon: Icons.event_note,
//         label: 'Add Event',
//         subtitle: 'Create a new event entry',
//         color: const Color(0xFF7C3AED),
//         onTap: canAccess
//             ? () async {
//                 await Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (_) => AddEventsPage(
//                       selectedDate: DateTime.now(),
//                       project: widget.project,
//                       selectedStaff: _selectedStaff,
//                     ),
//                   ),
//                 );
//               }
//             : null,
//       ),
//       _NavTile(
//         icon: Icons.assignment,
//         label: 'Report Lists',
//         subtitle: 'View all submitted reports',
//         color: const Color(0xFFF59E0B),
//         onTap: canAccess
//             ? () => Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (_) => ReportsListPage(projectId: widget.project.id),
//                 ),
//               )
//             : null,
//       ),
//     ];

//     return Container(
//       decoration: BoxDecoration(
//         color: AppColors.bgSurface,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         children: List.generate(tiles.length, (i) {
//           final t = tiles[i];
//           final isLast = i == tiles.length - 1;
//           return Column(
//             children: [
//               InkWell(
//                 onTap: t.onTap,
//                 borderRadius: BorderRadius.vertical(
//                   top: i == 0 ? const Radius.circular(16) : Radius.zero,
//                   bottom: isLast ? const Radius.circular(16) : Radius.zero,
//                 ),
//                 child: Padding(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 16,
//                     vertical: 14,
//                   ),
//                   child: Row(
//                     children: [
//                       // Colored icon box
//                       Container(
//                         width: 42,
//                         height: 42,
//                         decoration: BoxDecoration(
//                           color: t.color.withOpacity(0.10),
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         child: Center(
//                           child: Icon(t.icon, color: t.color, size: 20),
//                         ),
//                       ),
//                       const SizedBox(width: 14),
//                       // Text
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               t.label,
//                               style: TextStyle(
//                                 fontFamily: 'Poppins',
//                                 fontSize: responsive.getFontSize(13),
//                                 fontWeight: FontWeight.w600,
//                                 color: canAccess
//                                     ? AppColors.textPrimary
//                                     : AppColors.textMuted,
//                               ),
//                             ),
//                             const SizedBox(height: 2),
//                             Text(
//                               t.subtitle,
//                               style: TextStyle(
//                                 fontFamily: 'Poppins',
//                                 fontSize: responsive.getFontSize(11),
//                                 color: AppColors.textMuted,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       // Arrow
//                       Icon(
//                         Icons.arrow_forward_ios,
//                         size: 13,
//                         color: canAccess
//                             ? t.color.withOpacity(0.7)
//                             : AppColors.textMuted,
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               if (!isLast)
//                 Divider(
//                   height: 1,
//                   thickness: 1,
//                   indent: 72,
//                   endIndent: 16,
//                   color: const Color(0xFFE5E7EB),
//                 ),
//             ],
//           );
//         }),
//       ),
//     );
//   }

//   // ═══════════════════════════════════════════════════════════════════════════
//   //  STAGE PROGRESS CARD
//   // ═══════════════════════════════════════════════════════════════════════════

//   Widget _buildStageProgressCard(ResponsiveHelper r) {
//     final timer = _stageInfo?['timer'] as Map<String, dynamic>?;
//     final startedAt = timer?['startedAt'] != null
//         ? _parseSafe(timer!['startedAt'])
//         : null;
//     final deadline = timer?['deadLine'] != null
//         ? _parseSafe(timer!['deadLine'])
//         : null;
//     final completedAt = timer?['completedAt'] != null
//         ? _parseSafe(timer!['completedAt'])
//         : null;

//     int step = 0;
//     if (startedAt != null) step = 1;
//     if (deadline != null) step = 2;
//     if (completedAt != null) step = 3;

//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: const BoxDecoration(
//         borderRadius: BorderRadius.all(Radius.circular(16)),
//         gradient: AppColors.gradientExtended,
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Row(
//                 children: [
//                   const Icon(Icons.access_time, color: Colors.white, size: 17),
//                   const SizedBox(width: 6),
//                   Text(
//                     'Stage Progress',
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontWeight: FontWeight.w500,
//                       fontFamily: 'Poppins',
//                       fontSize: r.getFontSize(13),
//                     ),
//                   ),
//                 ],
//               ),
//               GestureDetector(
//                 onTap: _editDeadline,
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 10,
//                     vertical: 4,
//                   ),
//                   decoration: BoxDecoration(
//                     color: Colors.white.withOpacity(0.20),
//                     borderRadius: BorderRadius.circular(20),
//                     border: Border.all(color: Colors.white.withOpacity(0.28)),
//                   ),
//                   child: Row(
//                     children: [
//                       const Icon(
//                         Icons.edit_calendar_outlined,
//                         size: 13,
//                         color: Colors.white,
//                       ),
//                       const SizedBox(width: 5),
//                       Text(
//                         'Edit',
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontFamily: 'Poppins',
//                           fontSize: r.getFontSize(11),
//                           fontWeight: FontWeight.w400,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 14),
//           Row(
//             children: [
//               _circle(step >= 1, r),
//               _line(step >= 2),
//               _circle(step >= 2, r),
//               _line(step >= 3),
//               _circle(step >= 3, r),
//             ],
//           ),
//           const SizedBox(height: 10),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               _stageLabel('Started', _fmt(startedAt), r),
//               _stageLabel('Completed', _fmt(completedAt), r),
//               _stageLabel('Deadline', _fmt(deadline), r),
//             ],
//           ),
//           const SizedBox(height: 14),
//           Row(
//             children: [
//               Expanded(
//                 child: _infoBox(
//                   'Days taken',
//                   _calcDays(startedAt, completedAt),
//                   r,
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Expanded(
//                 child: _infoBox(
//                   'Status',
//                   completedBeforeDeadline ? 'Early' : 'Delayed',
//                   r,
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _circle(bool active, ResponsiveHelper r) => Container(
//     width: r.getSpacing(26),
//     height: r.getSpacing(26),
//     decoration: BoxDecoration(
//       shape: BoxShape.circle,
//       color: Colors.white.withOpacity(active ? 1.0 : 0.28),
//     ),
//     child: active
//         ? Icon(
//             Icons.check,
//             size: r.getIconSize(14),
//             color: const Color(0xFF5E84D8),
//           )
//         : null,
//   );

//   Widget _line(bool active) => Expanded(
//     child: Container(
//       height: 2,
//       color: Colors.white.withOpacity(active ? 0.80 : 0.30),
//     ),
//   );

//   Widget _stageLabel(String title, String date, ResponsiveHelper r) => Column(
//     children: [
//       Text(
//         title,
//         style: TextStyle(
//           color: Colors.white,
//           fontFamily: 'Poppins',
//           fontSize: r.getFontSize(11),
//           fontWeight: FontWeight.w400,
//         ),
//       ),
//       SizedBox(height: r.getSpacing(4)),
//       Text(
//         date,
//         style: TextStyle(
//           color: Colors.white.withOpacity(0.75),
//           fontFamily: 'Poppins',
//           fontSize: r.getFontSize(10),
//         ),
//       ),
//     ],
//   );

//   Widget _infoBox(String title, String value, ResponsiveHelper r) => Container(
//     padding: const EdgeInsets.all(12),
//     decoration: BoxDecoration(
//       color: Colors.white.withOpacity(0.16),
//       borderRadius: BorderRadius.circular(14),
//       border: Border.all(color: Colors.white.withOpacity(0.20)),
//     ),
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           title,
//           style: TextStyle(
//             color: Colors.white.withOpacity(0.80),
//             fontFamily: 'Poppins',
//             fontSize: r.getFontSize(11),
//             fontWeight: FontWeight.w400,
//           ),
//         ),
//         const SizedBox(height: 4),
//         Text(
//           value,
//           style: TextStyle(
//             color: Colors.white,
//             fontFamily: 'Poppins',
//             fontWeight: FontWeight.w500,
//             fontSize: r.getFontSize(14),
//           ),
//         ),
//       ],
//     ),
//   );

//   // ── Access error ──────────────────────────────────────────────────────────

//   Widget _buildSampleDesignErrorBox(ResponsiveHelper responsive) {
//     return Center(
//       child: Container(
//         margin: EdgeInsets.all(responsive.getSpacing(16)),
//         padding: EdgeInsets.all(responsive.getSpacing(20)),
//         decoration: BoxDecoration(
//           color: const Color(0xFFFEE2E2),
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: const Color(0xFFFCA5A5)),
//         ),
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Icon(
//               Icons.design_services_outlined,
//               color: const Color(0xFFDC2626),
//               size: responsive.getIconSize(32),
//             ),
//             SizedBox(width: responsive.getSpacing(16)),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'Sample Design Not Completed',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: responsive.getFontSize(15),
//                       fontWeight: FontWeight.w700,
//                       color: const Color(0xFFDC2626),
//                     ),
//                   ),
//                   SizedBox(height: responsive.getSpacing(6)),
//                   Text(
//                     'Sample design must be completed before starting work schedule.',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: responsive.getFontSize(13),
//                       color: const Color(0xFF991B1B),
//                       height: 1.4,
//                     ),
//                   ),
//                   SizedBox(height: responsive.getSpacing(12)),
//                   GestureDetector(
//                     onTap: () => Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (_) => SampleDesignFilesPage(
//                           project: widget.project,
//                           organization: widget.organization,
//                           userRole: widget.userRole,
//                         ),
//                       ),
//                     ),
//                     child: Container(
//                       width: double.infinity,
//                       height: responsive.getButtonHeight(),
//                       decoration: BoxDecoration(
//                         gradient: AppColors.gradient,
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Icon(
//                             Icons.arrow_back,
//                             size: responsive.getIconSize(18),
//                             color: Colors.white,
//                           ),
//                           const SizedBox(width: 8),
//                           Text(
//                             'Back to Sample Design',
//                             style: TextStyle(
//                               fontFamily: 'Poppins',
//                               fontSize: responsive.getFontSize(13),
//                               fontWeight: FontWeight.w600,
//                               color: Colors.white,
//                             ),
//                           ),
//                         ],
//                       ),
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
// }

// // ── Data class for nav tiles ──────────────────────────────────────────────────
// class _NavTile {
//   final IconData icon;
//   final String label;
//   final String subtitle;
//   final Color color;
//   final VoidCallback? onTap;

//   const _NavTile({
//     required this.icon,
//     required this.label,
//     required this.subtitle,
//     required this.color,
//     this.onTap,
//   });
// }
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/views/events/add_events_page.dart';
import 'package:vertical_living/views/project/sample_design_file_page.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
import 'package:vertical_living/services/work/work_schedule_apis.dart';
import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
import 'package:vertical_living/widgets/staff_assignment_widget.dart';
import 'package:vertical_living/widgets/stage_guideline_widget.dart';
import '../../services/project/requirement_form_service.dart';
import '../../services/staff/staff assignment service.dart';
import '../project/technical_consultation_page.dart';
import 'work_schedule_calendar_page.dart';
import '../reports/reports_list_page.dart';
import 'package:vertical_living/theme/app_colors.dart';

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
  State<WorkScheduleOverviewPage> createState() =>
      _WorkScheduleOverviewPageState();
}

class _WorkScheduleOverviewPageState extends State<WorkScheduleOverviewPage> {
  String? _selectedStaff;
  String? _assignedStaffId;
  String? _assignedStaffName;
  Map<String, dynamic>? _stageTimer;
  String? _stageId;
  Map<String, dynamic>? _stageInfo;
  bool _loadingStageInfo = true;
  bool completedBeforeDeadline = false;

  @override
  void initState() {
    super.initState();
    context.read<ProjectStageBloc>().add(LoadProjectStage(widget.project.id));
    _loadStageInfo();
    _loadAssignedStaff();
    _loadStageTimer();
  }

  // ── Loaders ───────────────────────────────────────────────────────────────

  Future<void> _loadStageInfo() async {
    setState(() => _loadingStageInfo = true);
    try {
      final response = await WorkScheduleService.getWorkTaskMain(
        widget.project.id,
      );
      if (mounted && response.success && response.data != null) {
        final data = Map<String, dynamic>.from(response.data as Map);
        final timer = data['timer'] as Map<String, dynamic>?;
        final deadline = timer?['deadLine'] != null
            ? DateTime.tryParse(timer!['deadLine'])
            : null;
        final completedAt = timer?['completedAt'] != null
            ? DateTime.tryParse(timer!['completedAt'])
            : null;
        setState(() {
          _stageInfo = data;
          if (deadline != null && completedAt != null) {
            completedBeforeDeadline = completedAt.isBefore(deadline);
          }
          _loadingStageInfo = false;
        });
      } else {
        if (mounted) setState(() => _loadingStageInfo = false);
      }
    } catch (_) {
      if (mounted) setState(() => _loadingStageInfo = false);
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
    } catch (_) {}
  }

  Future<void> _loadStageTimer() async {
    try {
      final res = await WorkScheduleService.getWorkTaskMain(widget.project.id);
      if (res.success && res.data != null) {
        final stageId = res.data?['_id'] as String?;
        final timerData = res.data?['timer'] as Map<String, dynamic>?;
        if (mounted && stageId != null) {
          setState(() {
            _stageTimer = timerData;
            _stageId = stageId;
          });
          return;
        }
      }
      final fallback = await RequirementFormService.getRequirementForm(
        projectId: widget.project.id,
      );
      if (fallback.success && fallback.data != null && mounted) {
        setState(() {
          _stageTimer = fallback.data!['timer'] as Map<String, dynamic>?;
          _stageId = fallback.data!['_id'] as String?;
        });
      }
    } catch (_) {}
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  DateTime _parseSafe(String s) {
    final p = DateTime.parse(s);
    return (!s.endsWith('Z') && !s.contains('+')) ? p : p.toLocal();
  }

  String _fmt(DateTime? d) =>
      d == null ? 'Not set' : DateFormat('dd MMM yyyy').format(d);

  String _calcDays(DateTime? start, DateTime? end) {
    if (start == null) return '0 days';
    return '${(end ?? DateTime.now()).difference(start).inDays} days';
  }

  // ── Guidelines ────────────────────────────────────────────────────────────

  void _showGuidelinesDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Stage Guidelines',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w500,
            fontSize: 16,
            color: AppColors.textPrimary,
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: StageGuidelineWidget(
            organizationId: widget.organization.id,
            stageName: 'workschedule',
            onGuidelinesUpdated: () {},
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Close',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textSecond,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Edit deadline ─────────────────────────────────────────────────────────

  Future<void> _editDeadline() async {
    final stageId = _stageId ?? _stageTimer?['_id'];
    if (stageId == null) {
      ToastHelper.showError('Stage ID not available. Please refresh.');
      return;
    }
    final stageTimer = _stageInfo?['timer'] as Map<String, dynamic>?;
    final currentDeadline = stageTimer?['deadLine'] != null
        ? DateTime.parse(stageTimer!['deadLine'])
        : DateTime.now().add(const Duration(days: 15));
    final now = DateTime.now();
    DateTime sel = currentDeadline.isBefore(now) ? now : currentDeadline;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Edit Deadline',
          style: TextStyle(fontFamily: 'Poppins', color: AppColors.textPrimary),
        ),
        content: StatefulBuilder(
          builder: (context, ss) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.bgItem,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Current: ${DateFormat('dd MMM yyyy, hh:mm a').format(currentDeadline)}',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    color: AppColors.textSecond,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Selected: ${DateFormat('dd MMM yyyy, hh:mm a').format(sel)}',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.textPrimary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: sel.isBefore(now) ? now : sel,
                    firstDate: now,
                    lastDate: now.add(const Duration(days: 365)),
                  );
                  if (date != null) {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(sel),
                    );
                    if (time != null) {
                      ss(
                        () => sel = DateTime(
                          date.year,
                          date.month,
                          date.day,
                          time.hour,
                          time.minute,
                        ),
                      );
                    }
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: const BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.edit_calendar_outlined,
                        color: Colors.white,
                        size: 16,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Select Date & Time',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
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
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final response = await WorkScheduleService.updateWorkTaskDeadline(
                projectId: widget.project.id,
                formId: stageId,
                deadLine: sel,
              );
              if (response.success) {
                ToastHelper.showSuccess('Deadline updated successfully');
                await _loadStageTimer();
                await _loadStageInfo();
              } else {
                ToastHelper.showError(response.message);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentBlue,
            ),
            child: const Text(
              'Update',
              style: TextStyle(fontFamily: 'Poppins', color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  BUILD
  // ═══════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
      builder: (context, state) {
        bool canAccess = false;
        bool isCompleted = false;

        if (state is ProjectStageLoaded) {
          canAccess = state.stageState.sampleDesignCompleted;
          isCompleted = state.stageState.workScheduleCompleted;
        } else {
          canAccess = widget.sampleDesignCompleted;
        }

        if (!canAccess && _stageInfo != null) {
          canAccess = (_stageInfo!['status'] as String?) == 'completed';
        }

        final completedAt = _stageInfo?['completedAt'] != null
            ? DateTime.parse(_stageInfo!['completedAt'])
            : null;
        final isStageCompleted = completedAt != null || isCompleted;

        return Scaffold(
          backgroundColor: AppColors.bgItem,

          // ── AppBar ────────────────────────────────────────────────────────
          appBar: AppBar(
            backgroundColor: AppColors.bgItem,
            elevation: 0,
            leading: Builder(
              builder: (ctx) => IconButton(
                icon: const Icon(Icons.menu, color: AppColors.textSecond),
                onPressed: () => Scaffold.of(ctx).openDrawer(),
              ),
            ),
            titleSpacing: 0,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Work Schedule',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: responsive.getFontSize(17),
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        gradient: AppColors.gradient,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    ShaderMask(
                      shaderCallback: (b) => AppColors.gradient.createShader(b),
                      child: Text(
                        'Stage Active',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: responsive.getFontSize(11),
                          color: Colors.white,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: GestureDetector(
                  onTap: canAccess ? _showGuidelinesDialog : null,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.bgItem,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.borderColor.withOpacity(0.25),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        ShaderMask(
                          shaderCallback: (b) =>
                              AppColors.gradient.createShader(b),
                          child: const Icon(
                            Icons.lightbulb_outline,
                            size: 15,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 5),
                        ShaderMask(
                          shaderCallback: (b) =>
                              AppColors.gradient.createShader(b),
                          child: Text(
                            'Guidelines',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: responsive.getFontSize(12),
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          drawer: ProjectDetailPageDrawer(
            project: widget.project,
            organization: widget.organization,
            userRole: widget.userRole,
          ),

          // ── Mark Complete bottom button ────────────────────────────────────
          bottomNavigationBar: Padding(
            padding: const EdgeInsets.all(16),
            child: GestureDetector(
              onTap: (!canAccess || _loadingStageInfo || isStageCompleted)
                  ? null
                  : () async {
                      try {
                        setState(() => _loadingStageInfo = true);
                        final res =
                            await WorkScheduleService.updateCompletionStatus(
                              widget.project.id,
                            );
                        if (res.success || res.statusCode == 400) {
                          context.read<ProjectStageBloc>().add(
                            CompleteStage(widget.project.id, 4),
                          );
                          ToastHelper.showSuccess(
                            'Work Schedule marked as complete',
                          );
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => TechnicalConsultationPage(
                                project: widget.project,
                                organization: widget.organization,
                                userRole: widget.userRole,
                              ),
                            ),
                          );
                        } else {
                          ToastHelper.showError(
                            'Failed to mark complete: ${res.message}',
                          );
                        }
                      } catch (_) {
                        ToastHelper.showError('Something went wrong');
                      } finally {
                        if (mounted) setState(() => _loadingStageInfo = false);
                      }
                    },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 52,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: isStageCompleted
                      ? AppColors.gradientCompleted
                      : !canAccess
                      ? const LinearGradient(
                          colors: [Color(0xFFD1D5DB), Color(0xFFD1D5DB)],
                        )
                      : AppColors.gradient,
                  boxShadow: (canAccess && !isStageCompleted)
                      ? [
                          BoxShadow(
                            color: AppColors.accentBlue.withOpacity(0.30),
                            blurRadius: 18,
                            spreadRadius: 1,
                            offset: const Offset(0, 8),
                          ),
                        ]
                      : [],
                ),
                child: Center(
                  child: _loadingStageInfo
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              isStageCompleted
                                  ? Icons.check_circle
                                  : Icons.check_circle_outline,
                              color: Colors.white,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              isStageCompleted
                                  ? 'Completed'
                                  : 'Mark as Complete',
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),

          // ── Body ──────────────────────────────────────────────────────────
          body: SafeArea(
            child: RefreshIndicator(
              color: AppColors.accentBlue,
              onRefresh: () async {
                await _loadStageInfo();
                await _loadStageTimer();
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(responsive.getSpacing(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!canAccess)
                      _buildSampleDesignErrorBox(responsive)
                    else ...[
                      _buildStageProgressCard(responsive),
                      SizedBox(height: responsive.getSpacing(16)),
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
                      SizedBox(height: responsive.getSpacing(16)),
                      _buildInlineNavTiles(responsive, canAccess),
                      const SizedBox(height: 80),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  INLINE NAV TILES
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildInlineNavTiles(ResponsiveHelper responsive, bool canAccess) {
    final tiles = [
      _NavTile(
        icon: Icons.calendar_month,
        label: 'Calendar',
        subtitle: 'View daily task schedule',
        onTap: canAccess
            ? () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => WorkScheduleCalendarPage(
                    project: widget.project,
                    selectedStaff: _selectedStaff,
                    organization: widget.organization,
                  ),
                ),
              )
            : null,
      ),
      _NavTile(
        icon: Icons.event_note,
        label: 'Add Event',
        subtitle: 'Create a new event entry',
        onTap: canAccess
            ? () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddEventsPage(
                      selectedDate: DateTime.now(),
                      project: widget.project,
                      selectedStaff: _selectedStaff,
                    ),
                  ),
                );
              }
            : null,
      ),
      _NavTile(
        icon: Icons.assignment,
        label: 'Report Lists',
        subtitle: 'View all submitted reports',
        onTap: canAccess
            ? () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ReportsListPage(projectId: widget.project.id),
                ),
              )
            : null,
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.12)),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentBlue.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: List.generate(tiles.length, (i) {
          final t = tiles[i];
          final isLast = i == tiles.length - 1;
          return Column(
            children: [
              InkWell(
                onTap: t.onTap,
                borderRadius: BorderRadius.vertical(
                  top: i == 0 ? const Radius.circular(16) : Radius.zero,
                  bottom: isLast ? const Radius.circular(16) : Radius.zero,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppColors.accentBlue.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Icon(
                            t.icon,
                            color: canAccess
                                ? AppColors.accentBlue
                                : AppColors.textMuted,
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.label,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: responsive.getFontSize(13),
                                fontWeight: FontWeight.w600,
                                color: canAccess
                                    ? AppColors.textPrimary
                                    : AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              t.subtitle,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: responsive.getFontSize(11),
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 13,
                        color: canAccess
                            ? AppColors.accentBlue.withOpacity(0.6)
                            : AppColors.textMuted,
                      ),
                    ],
                  ),
                ),
              ),
              if (!isLast)
                Divider(
                  height: 1,
                  thickness: 1,
                  indent: 72,
                  endIndent: 16,
                  color: AppColors.borderColor.withOpacity(0.12),
                ),
            ],
          );
        }),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  STAGE PROGRESS CARD
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildStageProgressCard(ResponsiveHelper r) {
    final timer = _stageInfo?['timer'] as Map<String, dynamic>?;
    final startedAt = timer?['startedAt'] != null
        ? _parseSafe(timer!['startedAt'])
        : null;
    final deadline = timer?['deadLine'] != null
        ? _parseSafe(timer!['deadLine'])
        : null;
    final completedAt = timer?['completedAt'] != null
        ? _parseSafe(timer!['completedAt'])
        : null;

    int step = 0;
    if (startedAt != null) step = 1;
    if (deadline != null) step = 2;
    if (completedAt != null) step = 3;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        gradient: AppColors.gradientExtended,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.access_time, color: Colors.white, size: 17),
                  const SizedBox(width: 6),
                  Text(
                    'Stage Progress',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(13),
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: _editDeadline,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.20),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.28)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.edit_calendar_outlined,
                        size: 13,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Edit',
                        style: TextStyle(
                          color: Colors.white,
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(11),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _circle(step >= 1, r),
              _line(step >= 2),
              _circle(step >= 2, r),
              _line(step >= 3),
              _circle(step >= 3, r),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _stageLabel('Started', _fmt(startedAt), r),
              _stageLabel('Completed', _fmt(completedAt), r),
              _stageLabel('Deadline', _fmt(deadline), r),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _infoBox(
                  'Days taken',
                  _calcDays(startedAt, completedAt),
                  r,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _infoBox(
                  'Status',
                  completedBeforeDeadline ? 'Early' : 'Delayed',
                  r,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _circle(bool active, ResponsiveHelper r) => Container(
    width: r.getSpacing(26),
    height: r.getSpacing(26),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withOpacity(active ? 1.0 : 0.28),
    ),
    child: active
        ? Icon(
            Icons.check,
            size: r.getIconSize(14),
            color: const Color(0xFF5E84D8),
          )
        : null,
  );

  Widget _line(bool active) => Expanded(
    child: Container(
      height: 2,
      color: Colors.white.withOpacity(active ? 0.80 : 0.30),
    ),
  );

  Widget _stageLabel(String title, String date, ResponsiveHelper r) => Column(
    children: [
      Text(
        title,
        style: TextStyle(
          color: Colors.white,
          fontFamily: 'Poppins',
          fontSize: r.getFontSize(11),
          fontWeight: FontWeight.w400,
        ),
      ),
      SizedBox(height: r.getSpacing(4)),
      Text(
        date,
        style: TextStyle(
          color: Colors.white.withOpacity(0.75),
          fontFamily: 'Poppins',
          fontSize: r.getFontSize(10),
        ),
      ),
    ],
  );

  Widget _infoBox(String title, String value, ResponsiveHelper r) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.16),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: Colors.white.withOpacity(0.20)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Colors.white.withOpacity(0.80),
            fontFamily: 'Poppins',
            fontSize: r.getFontSize(11),
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w500,
            fontSize: r.getFontSize(14),
          ),
        ),
      ],
    ),
  );

  // ── Access error ──────────────────────────────────────────────────────────

  Widget _buildSampleDesignErrorBox(ResponsiveHelper responsive) {
    return Center(
      child: Container(
        margin: EdgeInsets.all(responsive.getSpacing(16)),
        padding: EdgeInsets.all(responsive.getSpacing(20)),
        decoration: BoxDecoration(
          color: const Color(0xFFFEE2E2),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFFCA5A5)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.design_services_outlined,
              color: const Color(0xFFDC2626),
              size: responsive.getIconSize(32),
            ),
            SizedBox(width: responsive.getSpacing(16)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sample Design Not Completed',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: responsive.getFontSize(15),
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFDC2626),
                    ),
                  ),
                  SizedBox(height: responsive.getSpacing(6)),
                  Text(
                    'Sample design must be completed before starting work schedule.',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: responsive.getFontSize(13),
                      color: const Color(0xFF991B1B),
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: responsive.getSpacing(12)),
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SampleDesignFilesPage(
                          project: widget.project,
                          organization: widget.organization,
                          userRole: widget.userRole,
                        ),
                      ),
                    ),
                    child: Container(
                      width: double.infinity,
                      height: responsive.getButtonHeight(),
                      decoration: BoxDecoration(
                        gradient: AppColors.gradient,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.arrow_back,
                            size: responsive.getIconSize(18),
                            color: Colors.white,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Back to Sample Design',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: responsive.getFontSize(13),
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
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

// ── Data class for nav tiles ──────────────────────────────────────────────────
class _NavTile {
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback? onTap;

  const _NavTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    this.onTap,
  });
}
