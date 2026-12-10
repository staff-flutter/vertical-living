// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:intl/intl.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:vertical_living/views/project/sample_design_file_page.dart';
// import 'package:vertical_living/widgets/add_site_details_dialog.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/project.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
// import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
// import 'package:vertical_living/widgets/back_button_widget.dart';
// import 'client_requirments.dart';
// import 'package:vertical_living/widgets/site_measurements_display.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';
// import 'package:vertical_living/utils/stage_completion_helper.dart';
// import 'package:vertical_living/widgets/project_progress_bar.dart';
// import 'package:vertical_living/widgets/stage_timing_widget.dart';
// import 'package:vertical_living/services/project/requirement_form_service.dart';
// import 'package:vertical_living/services/site_measurement_service.dart';
// import 'package:vertical_living/utils/reset_helper.dart';
// import 'package:vertical_living/utils/error_helper.dart';
// import 'package:vertical_living/widgets/staff_assignment_widget.dart';
// import 'package:vertical_living/widgets/stage_completion_button.dart';
// import 'package:vertical_living/widgets/stage_error_box.dart';
// import 'package:vertical_living/widgets/reset_stage_button.dart';
// import 'package:vertical_living/widgets/stage_timings_widget.dart';
// import 'package:vertical_living/widgets/stage_guideline_widget.dart';

// import 'package:vertical_living/models/room_item.dart';
// import 'package:vertical_living/widgets/file_upload_widget.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
// import 'dart:io';
// import 'dart:async';
// import 'package:file_picker/file_picker.dart';
// import 'package:vertical_living/services/work/work_schedule_apis.dart';
// import 'package:vertical_living/widgets/image_gallery_viewer.dart';

// // ─── UI tokens ───────────────────────────────────────────────────────────────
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

// class SiteMeasurementPage extends StatefulWidget {
//   final Project project;
//   final Organization organization;
//   final UserRole userRole;
//   final bool prerequisitesCompleted;

//   const SiteMeasurementPage({
//     Key? key,
//     required this.project,
//     required this.organization,
//     required this.userRole,
//     this.prerequisitesCompleted = false,
//   }) : super(key: key);

//   @override
//   State<SiteMeasurementPage> createState() => _SiteMeasurementPageState();
// }

// class _SiteMeasurementPageState extends State<SiteMeasurementPage> {
//   Map<String, dynamic>? _siteMeasurements;
//   List<ProjectRoom> _rooms = [];
//   List<UploadedFile> _commonFiles = [];
//   String? _formId;
//   Map<String, dynamic>? _siteTimer;
//   DateTime? _siteCompletedAt;
//   String? _assignedStaffId;
//   String? _assignedStaffName;
//   Map<String, dynamic>? _stageInfo;
//   bool _loadingStageInfo = true;

//   // used by _buildStageTimingsCard (same as reference)
//   bool completedBeforeDeadline = false;

//   @override
//   void initState() {
//     super.initState();
//     context.read<ProjectStageBloc>().add(LoadProjectStage(widget.project.id));
//     _loadStageInfo();
//     _loadAllData();
//   }

//   Future<void> _loadStageInfo() async {
//     setState(() => _loadingStageInfo = true);
//     try {
//       final response = await SiteMeasurementService.getSiteMeasurements(
//         projectId: widget.project.id,
//       );
//       if (mounted && response.success && response.data != null) {
//         setState(() {
//           _stageInfo = response.data;
//           _loadingStageInfo = false;
//         });
//       }
//     } catch (e) {
//       if (mounted) setState(() => _loadingStageInfo = false);
//     }
//   }

//   Future<void> _loadAllData() async {
//     await Future.wait([
//       _loadSiteMeasurement(),
//       _loadRooms(),
//       _loadCommonFiles(),
//       _loadTimerData(),
//     ]);
//   }

//   Future<void> _openPdf(String url) async {
//     try {
//       final uri = Uri.parse(url);
//       if (await canLaunchUrl(uri)) {
//         final launched = await launchUrl(
//           uri,
//           mode: LaunchMode.externalApplication,
//         );
//         if (launched) {
//           ToastHelper.showSuccess('PDF opened');
//         } else {
//           ToastHelper.showError('Failed to open PDF');
//         }
//       } else {
//         ToastHelper.showError('Cannot open PDF - no app available');
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to open PDF: ${e.toString()}');
//     }
//   }

//   Future<void> _loadSiteMeasurement() async {
//     try {
//       final response = await SiteMeasurementService.getSiteMeasurements(
//         projectId: widget.project.id,
//       );
//       if (mounted) {
//         setState(() {
//           if (response.success &&
//               response.data != null &&
//               response.data!.isNotEmpty) {
//             _siteMeasurements = response.data;
//             final completedAtStr = response.data!['completedAt'] as String?;
//             _siteCompletedAt = completedAtStr != null
//                 ? DateTime.tryParse(completedAtStr)
//                 : null;
//             final assignedTo =
//                 response.data!['assignedTo'] as Map<String, dynamic>?;
//             if (assignedTo != null) {
//               _assignedStaffId = assignedTo['_id'] as String?;
//               _assignedStaffName = assignedTo['staffName'] as String?;
//             }
//           } else {
//             _siteMeasurements = null;
//             _siteCompletedAt = null;
//             _assignedStaffId = null;
//             _assignedStaffName = null;
//           }
//         });
//       }
//     } catch (e) {
//       if (mounted)
//         setState(() {
//           _siteMeasurements = null;
//           _siteCompletedAt = null;
//         });
//     }
//   }

//   Future<void> _loadTimerData() async {
//     try {
//       final response = await RequirementFormService.getRequirementForm(
//         projectId: widget.project.id,
//       );
//       if (mounted && response.success && response.data != null) {
//         setState(
//           () => _siteTimer = response.data!['timer'] as Map<String, dynamic>?,
//         );
//       }
//     } catch (_) {}
//   }

//   Future<void> _loadRooms() async {
//     try {
//       final siteResponse = await SiteMeasurementService.getSiteMeasurements(
//         projectId: widget.project.id,
//       );
//       List<ProjectRoom> rooms = [];
//       String? formId;

//       if (siteResponse.success && siteResponse.data != null) {
//         final roomsData = siteResponse.data!['rooms'];
//         if (roomsData is List && roomsData.isNotEmpty) {
//           for (var roomData in roomsData) {
//             try {
//               if (roomData is Map)
//                 rooms.add(
//                   ProjectRoom.fromMap(Map<String, dynamic>.from(roomData)),
//                 );
//             } catch (_) {}
//           }
//         }
//       }

//       final reqResponse = await RequirementFormService.getRequirementForm(
//         projectId: widget.project.id,
//       );
//       if (reqResponse.success && reqResponse.data != null) {
//         final reqRooms = reqResponse.data!['rooms'] as List?;
//         if (reqRooms != null && reqRooms.isNotEmpty) {
//           if (rooms.isEmpty) {
//             for (var roomData in reqRooms) {
//               try {
//                 if (roomData is Map) {
//                   final roomName = roomData['roomName'] ?? 'Unknown Room';
//                   await SiteMeasurementService.createRoom(
//                     projectId: widget.project.id,
//                     name: roomName,
//                     length: 0.0,
//                     breadth: 0.0,
//                     height: 0.0,
//                   );
//                 }
//               } catch (_) {}
//             }
//             await Future.delayed(const Duration(milliseconds: 1000));
//             final retryResponse =
//                 await SiteMeasurementService.getSiteMeasurements(
//                   projectId: widget.project.id,
//                 );
//             if (retryResponse.success && retryResponse.data != null) {
//               final roomsData = retryResponse.data!['rooms'];
//               if (roomsData is List) {
//                 rooms.clear();
//                 for (var roomData in roomsData) {
//                   try {
//                     if (roomData is Map)
//                       rooms.add(
//                         ProjectRoom.fromMap(
//                           Map<String, dynamic>.from(roomData),
//                         ),
//                       );
//                   } catch (_) {}
//                 }
//               }
//             }
//           }
//         }
//       }

//       if (siteResponse.success && siteResponse.data != null) {
//         formId = siteResponse.data!['_id'] as String?;
//       }
//       if (mounted)
//         setState(() {
//           _rooms = rooms;
//           _formId = formId;
//         });
//     } catch (_) {}
//   }

//   Future<void> _loadCommonFiles() async {
//     try {
//       final response = await SiteMeasurementService.getSiteMeasurements(
//         projectId: widget.project.id,
//       );
//       if (response.success && response.data != null) {
//         final commonFiles = ((response.data!['uploads'] as List?) ?? [])
//             .whereType<Map>()
//             .map((f) => UploadedFile.fromMap(Map<String, dynamic>.from(f)))
//             .toList();
//         if (mounted) setState(() => _commonFiles = commonFiles);
//       }
//     } catch (_) {}
//   }

//   Future<void> _refreshAllData() async {
//     await Future.wait([
//       _loadSiteMeasurement(),
//       _loadRooms(),
//       _loadCommonFiles(),
//     ]);
//   }

//   void _onMarkComplete() {
//     context.read<ProjectStageBloc>().add(CompleteStage(widget.project.id, 2));
//   }

//   Widget _buildActionButtons(ResponsiveHelper responsive, bool canAccess) {
//     return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
//       builder: (context, state) {
//         bool isCompleted = false;
//         if (state is ProjectStageLoaded)
//           isCompleted = state.stageState.siteMeasurementCompleted;

//         final completedAt = _stageInfo?['completedAt'] != null
//             ? DateTime.parse(_stageInfo!['completedAt'])
//             : null;
//         final isStageCompleted = completedAt != null;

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
//                               if (isStageCompleted) {
//                                 Navigator.push(
//                                   context,
//                                   MaterialPageRoute(
//                                     builder: (_) => SampleDesignFilesPage(
//                                       project: widget.project,
//                                       organization: widget.organization,
//                                       userRole: widget.userRole,
//                                       siteMeasurementCompleted: true,
//                                     ),
//                                   ),
//                                 );
//                               } else {
//                                 final response =
//                                     await SiteMeasurementService.completeSiteMeasurement(
//                                       projectId: widget.project.id,
//                                     );
//                                 if (response.success) {
//                                   context.read<ProjectStageBloc>().add(
//                                     CompleteStage(widget.project.id, 2),
//                                   );
//                                   await _loadStageInfo();
//                                   ToastHelper.showSuccess(
//                                     'Site Measurement marked as complete',
//                                   );
//                                   Navigator.push(
//                                     context,
//                                     MaterialPageRoute(
//                                       builder: (_) => SampleDesignFilesPage(
//                                         project: widget.project,
//                                         organization: widget.organization,
//                                         userRole: widget.userRole,
//                                         siteMeasurementCompleted: true,
//                                       ),
//                                     ),
//                                   );
//                                 } else {
//                                   ToastHelper.showError(response.message);
//                                 }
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
//                           ? () async {
//                               final success =
//                                   await ResetHelper.resetWithConfirmation(
//                                     context,
//                                     widget.project.id,
//                                     2,
//                                     'Site Measurement',
//                                   );
//                               if (success) {
//                                 context.read<ProjectStageBloc>().add(
//                                   ResetStage(widget.project.id, 2),
//                                 );
//                                 setState(() {
//                                   _siteMeasurements = null;
//                                   _commonFiles = [];
//                                   _rooms = [];
//                                 });
//                                 await _loadAllData();
//                               }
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
//                       onPressed: canAccess ? _showGuidelinesDialog : null,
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

//   // ══════════════════════════════════════════════════════════════════════════
//   //  BUILD
//   // ══════════════════════════════════════════════════════════════════════════
//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);

//     return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
//       builder: (context, state) {
//         bool canAccess = true;

//         return Scaffold(
//           backgroundColor: _bgItem,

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
//                   'Site Measurement',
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
//                         "Stage Active",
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
//                             "Guidelines",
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

//           bottomNavigationBar: Padding(
//             padding: const EdgeInsets.all(16),
//             child: BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
//               builder: (context, state) {
//                 bool isCompleted = false;
//                 if (state is ProjectStageLoaded)
//                   isCompleted = state.stageState.siteMeasurementCompleted;

//                 return GestureDetector(
//                   onTap: () async {
//                     final response =
//                         await SiteMeasurementService.completeSiteMeasurement(
//                           projectId: widget.project.id,
//                         );
//                     if (response.success) {
//                       context.read<ProjectStageBloc>().add(
//                         CompleteStage(widget.project.id, 2),
//                       );
//                       await _loadStageInfo();
//                       ToastHelper.showSuccess(
//                         'Site Measurement marked as complete',
//                       );
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                           builder: (_) => SampleDesignFilesPage(
//                             project: widget.project,
//                             organization: widget.organization,
//                             userRole: widget.userRole,
//                             siteMeasurementCompleted: true,
//                           ),
//                         ),
//                       );
//                     } else {
//                       ToastHelper.showError(response.message);
//                     }
//                   },
//                   child: AnimatedContainer(
//                     duration: const Duration(milliseconds: 200),
//                     height: 56,
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.circular(16),
//                       gradient: isCompleted
//                           ? const LinearGradient(
//                               begin: Alignment.topCenter,
//                               end: Alignment.bottomCenter,
//                               colors: [
//                                 Color(0xFF3D6ADB),
//                                 Color(0xFF7A96E8),
//                                 Color(0xFF8FA8F0),
//                               ],
//                               stops: [0.0, 0.5, 1.0],
//                             )
//                           : const LinearGradient(
//                               begin: Alignment.topCenter,
//                               end: Alignment.bottomCenter,
//                               colors: [
//                                 Color(0xFF5887FF),
//                                 Color(0xFFA0B6FF),
//                                 Color(0xFFA4B9FF),
//                               ],
//                               stops: [0.0, 0.5, 1.0],
//                             ),
//                       boxShadow: [
//                         BoxShadow(
//                           color: const Color(0xFF5887FF).withOpacity(0.30),
//                           blurRadius: 18,
//                           spreadRadius: 1,
//                           offset: const Offset(0, 8),
//                         ),
//                       ],
//                     ),
//                     child: Center(
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Icon(
//                             isCompleted ? Icons.check_circle : Icons.done,
//                             color: Colors.white,
//                           ),
//                           const SizedBox(width: 8),
//                           Text(
//                             isCompleted ? "Completed" : "Mark as Complete",
//                             style: const TextStyle(
//                               fontFamily: 'Poppins',
//                               fontWeight: FontWeight.w500,
//                               color: Colors.white,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),

//           body: SafeArea(
//             child: RefreshIndicator(
//               color: _accentBlue,
//               onRefresh: _loadAllData,
//               child: SingleChildScrollView(
//                 physics: const AlwaysScrollableScrollPhysics(),
//                 padding: EdgeInsets.all(responsive.getSpacing(16)),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     if (!canAccess)
//                       _buildErrorBox(
//                         responsive,
//                         'Previous stages not completed',
//                         'Please complete prerequisites first',
//                       )
//                     else ...[
//                       // ── Stage Timings — always visible, exact card from reference ──
//                       _buildStageTimingsCard(responsive),

//                       SizedBox(height: responsive.getSpacing(16)),

//                       _buildStaffMember(responsive),

//                       SizedBox(height: responsive.getSpacing(16)),

//                       FileUploadWidget(
//                         projectId: widget.project.id,
//                         formId: _formId,
//                         sectionName: 'site_measurement',
//                         initialFiles: _commonFiles,
//                         onFilesUpdated: (files) =>
//                             setState(() => _commonFiles = files),
//                         onPdfTap: (url, fileName) => _openPdf(url),
//                         title: 'Site Measurement Files',
//                       ),

//                       SizedBox(height: responsive.getSpacing(16)),

//                       Container(
//                         key: ValueKey(
//                           'site_details_${_siteMeasurements?.hashCode ?? 'null'}',
//                         ),
//                         child: _buildSiteDetailsSection(responsive),
//                       ),

//                       SizedBox(height: responsive.getSpacing(16)),

//                       _buildRoomMeasurementsSection(responsive),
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

//   // ══════════════════════════════════════════════════════════════════════════
//   //  STAGE TIMINGS CARD — exact copy from doc5 reference
//   // ══════════════════════════════════════════════════════════════════════════
//   Widget _buildStageTimingsCard(ResponsiveHelper r) {
//     final timer = _siteTimer as Map<String, dynamic>?;

//     final startedAt = timer?['startedAt'] != null
//         ? _parseSafe(timer!['startedAt'])
//         : null;
//     final deadline = timer?['deadLine'] != null
//         ? _parseSafe(timer!['deadLine'])
//         : null;
//     final completedAt = timer?['completedAt'] != null
//         ? _parseSafe(timer!['completedAt'])
//         : null;

//     if (completedAt != null && deadline != null) {
//       completedBeforeDeadline = completedAt.isBefore(deadline);
//     }

//     int step = 0;
//     if (startedAt != null) step = 1;
//     if (deadline != null) step = 2;
//     if (completedAt != null) step = 3;

//     String fmt(DateTime? d) =>
//         d == null ? "Not set" : DateFormat('dd MMM yyyy').format(d);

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
//           // Header
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Row(
//                 children: [
//                   const Icon(Icons.access_time, color: Colors.white, size: 17),
//                   const SizedBox(width: 6),
//                   Text(
//                     "Stage Progress",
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
//                         "Edit",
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

//           // Progress line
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

//           // Labels
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               _stageLabel("Started", fmt(startedAt), r),
//               _stageLabel("Completed", fmt(completedAt), r),
//               _stageLabel("Deadline", fmt(deadline), r),
//             ],
//           ),

//           const SizedBox(height: 14),

//           // Info boxes
//           Row(
//             children: [
//               Expanded(
//                 child: _infoBox(
//                   "Days taken",
//                   _calculateDays(startedAt, completedAt),
//                   r,
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Expanded(
//                 child: _infoBox(
//                   "Status",
//                   completedBeforeDeadline ? "Early" : "Delayed",
//                   r,
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   DateTime _parseSafe(String dateStr) {
//     final parsed = DateTime.parse(dateStr);
//     if (!dateStr.endsWith('Z') && !dateStr.contains('+')) return parsed;
//     return parsed.toLocal();
//   }

//   Widget _circle(bool active, ResponsiveHelper r) {
//     return Container(
//       width: r.getSpacing(26),
//       height: r.getSpacing(26),
//       decoration: BoxDecoration(
//         shape: BoxShape.circle,
//         color: Colors.white.withOpacity(active ? 1.0 : 0.28),
//       ),
//       child: active
//           ? Icon(
//               Icons.check,
//               size: r.getIconSize(14),
//               color: const Color(0xFF5E84D8),
//             )
//           : null,
//     );
//   }

//   Widget _line(bool active) => Expanded(
//     child: Container(
//       height: 2,
//       color: Colors.white.withOpacity(active ? 0.80 : 0.30),
//     ),
//   );

//   Widget _stageLabel(String title, String date, ResponsiveHelper r) {
//     return Column(
//       children: [
//         Text(
//           title,
//           style: TextStyle(
//             color: Colors.white,
//             fontFamily: 'Poppins',
//             fontSize: r.getFontSize(11),
//             fontWeight: FontWeight.w400,
//           ),
//         ),
//         SizedBox(height: r.getSpacing(4)),
//         Text(
//           date,
//           style: TextStyle(
//             color: Colors.white.withOpacity(0.75),
//             fontFamily: 'Poppins',
//             fontSize: r.getFontSize(10),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _infoBox(String title, String value, ResponsiveHelper r) {
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.16),
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: Colors.white.withOpacity(0.20)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             title,
//             style: TextStyle(
//               color: Colors.white.withOpacity(0.80),
//               fontFamily: 'Poppins',
//               fontSize: r.getFontSize(11),
//               fontWeight: FontWeight.w400,
//             ),
//           ),
//           const SizedBox(height: 4),
//           Text(
//             value,
//             style: TextStyle(
//               color: Colors.white,
//               fontFamily: 'Poppins',
//               fontWeight: FontWeight.w500,
//               fontSize: r.getFontSize(14),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   String _calculateDays(DateTime? startedAt, DateTime? completedAt) {
//     if (startedAt == null) return "0 days";
//     final end = completedAt ?? DateTime.now();
//     return "${end.difference(startedAt).inDays} days";
//   }

//   // ── Error box ─────────────────────────────────────────────────────────────
//   Widget _buildErrorBox(
//     ResponsiveHelper responsive,
//     String title,
//     String message,
//   ) {
//     return Container(
//       padding: EdgeInsets.all(responsive.getSpacing(16)),
//       decoration: BoxDecoration(
//         color: const Color(0xFFFEE2E2),
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: const Color(0xFFEF4444).withOpacity(0.3)),
//       ),
//       child: Row(
//         children: [
//           const Icon(
//             Icons.warning_amber_rounded,
//             color: Color(0xFFEF4444),
//             size: 22,
//           ),
//           SizedBox(width: responsive.getSpacing(12)),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   title,
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: responsive.getFontSize(13),
//                     fontWeight: FontWeight.w500,
//                     color: const Color(0xFFEF4444),
//                   ),
//                 ),
//                 SizedBox(height: responsive.getSpacing(3)),
//                 Text(
//                   message,
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: responsive.getFontSize(12),
//                     color: _textSecond,
//                     fontWeight: FontWeight.w400,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── Staff ─────────────────────────────────────────────────────────────────
//   Widget _buildStaffMember(ResponsiveHelper responsive) {
//     return StaffAssignmentWidget(
//       project: widget.project,
//       organization: widget.organization,
//       userRole: widget.userRole,
//       stageName: 'SiteMeasurementModel',
//       assignedStaffId: _assignedStaffId,
//       assignedStaffName: _assignedStaffName,
//       onStaffAssigned: (staffId, staffName) {
//         setState(() {
//           _assignedStaffId = staffId;
//           _assignedStaffName = staffName;
//         });
//       },
//     );
//   }

//   // ── Site Details section ──────────────────────────────────────────────────
//   Widget _buildSiteDetailsSection(ResponsiveHelper responsive) {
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
//       padding: EdgeInsets.all(responsive.getSpacing(16)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 'Site Details',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: responsive.getFontSize(15),
//                   fontWeight: FontWeight.w600,
//                   color: _textPrimary,
//                 ),
//               ),
//               GestureDetector(
//                 onTap: _openAddSiteDetailsDialog,
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 12,
//                     vertical: 7,
//                   ),
//                   decoration: BoxDecoration(
//                     gradient: _gradient,
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   child: Row(
//                     children: [
//                       const Icon(Icons.add, color: Colors.white, size: 16),
//                       const SizedBox(width: 4),
//                       Text(
//                         'Add Details',
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: responsive.getFontSize(13),
//                           fontWeight: FontWeight.w500,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: responsive.getSpacing(14)),
//           if (_siteMeasurements == null)
//             Container(
//               width: double.infinity,
//               padding: EdgeInsets.symmetric(
//                 vertical: responsive.getSpacing(28),
//               ),
//               decoration: BoxDecoration(
//                 color: _bgItem,
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: Center(
//                 child: Text(
//                   'No site details added yet.',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: responsive.getFontSize(13),
//                     color: _textMuted,
//                   ),
//                 ),
//               ),
//             )
//           else
//             GestureDetector(
//               onTap: _showSiteMeasurementsPopup,
//               child: Container(
//                 padding: const EdgeInsets.all(14),
//                 decoration: BoxDecoration(
//                   color: _bgItem,
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(color: _borderColor.withOpacity(0.18)),
//                 ),
//                 child: Row(
//                   children: [
//                     Container(
//                       width: 36,
//                       height: 36,
//                       decoration: BoxDecoration(
//                         gradient: _gradient,
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                       child: const Center(
//                         child: Icon(
//                           Icons.straighten,
//                           color: Colors.white,
//                           size: 18,
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: Text(
//                         'Site Measurements',
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: responsive.getFontSize(14),
//                           fontWeight: FontWeight.w500,
//                           color: _textPrimary,
//                         ),
//                       ),
//                     ),
//                     const Icon(
//                       Icons.arrow_forward_ios,
//                       size: 14,
//                       color: _textMuted,
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   // ── Room Measurements section ─────────────────────────────────────────────
//   Widget _buildRoomMeasurementsSection(ResponsiveHelper responsive) {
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
//       padding: EdgeInsets.all(responsive.getSpacing(16)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Container(
//                 width: 36,
//                 height: 36,
//                 decoration: BoxDecoration(
//                   gradient: _gradient,
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: const Center(
//                   child: Icon(
//                     Icons.meeting_room,
//                     color: Colors.white,
//                     size: 18,
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: Text(
//                   'Room Measurements',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: responsive.getFontSize(14),
//                     fontWeight: FontWeight.w600,
//                     color: _textPrimary,
//                   ),
//                 ),
//               ),
//               GestureDetector(
//                 onTap: _showAddRoomDialog,
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 10,
//                     vertical: 6,
//                   ),
//                   decoration: BoxDecoration(
//                     gradient: _gradient,
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Row(
//                     children: [
//                       const Icon(Icons.add, color: Colors.white, size: 14),
//                       const SizedBox(width: 4),
//                       Text(
//                         'Add',
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: responsive.getFontSize(12),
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
//           SizedBox(height: responsive.getSpacing(14)),
//           if (_rooms.isEmpty)
//             Container(
//               width: double.infinity,
//               padding: EdgeInsets.symmetric(
//                 vertical: responsive.getSpacing(28),
//               ),
//               decoration: BoxDecoration(
//                 color: _bgItem,
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: Center(
//                 child: Text(
//                   'No rooms added yet. Click "Add" to create one.',
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: responsive.getFontSize(13),
//                     color: _textMuted,
//                   ),
//                 ),
//               ),
//             )
//           else
//             ..._rooms.map((room) => _buildRoomCard(room, responsive)).toList(),
//         ],
//       ),
//     );
//   }

//   // ── Room card — ExpansionTile with dividers removed ───────────────────────
//   Widget _buildRoomCard(ProjectRoom room, ResponsiveHelper responsive) {
//     return Container(
//       margin: EdgeInsets.only(bottom: responsive.getSpacing(12)),
//       decoration: BoxDecoration(
//         color: _bgItem,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: _borderColor.withOpacity(0.15)),
//       ),
//       child: Theme(
//         // Remove the top/bottom divider lines that ExpansionTile adds by default
//         data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
//         child: ExpansionTile(
//           tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//           childrenPadding: EdgeInsets.zero,
//           leading: Container(
//             width: responsive.getIconContainerSize(40),
//             height: responsive.getIconContainerSize(40),
//             decoration: BoxDecoration(
//               gradient: _gradient,
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: Center(
//               child: Icon(
//                 Icons.door_sliding,
//                 color: Colors.white,
//                 size: responsive.getIconSize(20),
//               ),
//             ),
//           ),
//           title: Text(
//             room.roomName,
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: responsive.getFontSize(13),
//               fontWeight: FontWeight.w600,
//               color: _textPrimary,
//             ),
//           ),
//           subtitle: Text(
//             '${room.files.length} files',
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: responsive.getFontSize(11),
//               color: _textSecond,
//             ),
//           ),
//           trailing: Row(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               GestureDetector(
//                 onTap: () => _showEditRoomDialog(room),
//                 child: Padding(
//                   padding: EdgeInsets.all(responsive.getSpacing(6)),
//                   child: ShaderMask(
//                     shaderCallback: (b) => _gradient.createShader(b),
//                     child: Icon(
//                       Icons.edit,
//                       color: Colors.white,
//                       size: responsive.getIconSize(16),
//                     ),
//                   ),
//                 ),
//               ),
//               GestureDetector(
//                 onTap: () => _deleteRoom(room),
//                 child: Padding(
//                   padding: EdgeInsets.all(responsive.getSpacing(6)),
//                   child: Icon(
//                     Icons.delete,
//                     color: const Color(0xFFEF4444),
//                     size: responsive.getIconSize(16),
//                   ),
//                 ),
//               ),
//               Icon(
//                 Icons.expand_more,
//                 size: responsive.getIconSize(16),
//                 color: _textSecond,
//               ),
//             ],
//           ),
//           children: [
//             Padding(
//               padding: EdgeInsets.fromLTRB(
//                 responsive.getSpacing(12),
//                 0,
//                 responsive.getSpacing(12),
//                 responsive.getSpacing(14),
//               ),
//               child: Column(
//                 children: [
//                   _buildRoomFileUpload(room, responsive),
//                   SizedBox(height: responsive.getSpacing(10)),
//                   _buildSiteDimensionsSection(room, responsive),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildSiteDimensionsSection(
//     ProjectRoom room,
//     ResponsiveHelper responsive,
//   ) {
//     final area = (room.length ?? 0) * (room.breadth ?? 0);
//     return Container(
//       padding: EdgeInsets.all(responsive.getSpacing(12)),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(color: _borderColor.withOpacity(0.12)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               ShaderMask(
//                 shaderCallback: (b) => _gradient.createShader(b),
//                 child: const Icon(
//                   Icons.straighten,
//                   color: Colors.white,
//                   size: 20,
//                 ),
//               ),
//               SizedBox(width: responsive.getSpacing(8)),
//               Text(
//                 'Room Dimensions',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: responsive.getFontSize(13),
//                   fontWeight: FontWeight.w600,
//                   color: _textPrimary,
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: responsive.getSpacing(8)),
//           Row(
//             children: [
//               Expanded(
//                 child: _buildDimensionField(
//                   'Length',
//                   '${room.length ?? 0} ft',
//                   responsive,
//                 ),
//               ),
//               SizedBox(width: responsive.getSpacing(8)),
//               Expanded(
//                 child: _buildDimensionField(
//                   'Breadth',
//                   '${room.breadth ?? 0} ft',
//                   responsive,
//                 ),
//               ),
//               SizedBox(width: responsive.getSpacing(8)),
//               Expanded(
//                 child: _buildDimensionField(
//                   'Height',
//                   '${room.height ?? 0} ft',
//                   responsive,
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: responsive.getSpacing(8)),
//           Container(
//             padding: EdgeInsets.all(responsive.getSpacing(8)),
//             decoration: BoxDecoration(
//               color: _bgItem,
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Text(
//               'Calculated Area: ${area.toStringAsFixed(2)} sq ft',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: responsive.getFontSize(12),
//                 fontWeight: FontWeight.w600,
//                 color: _accentBlue,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildDimensionField(
//     String label,
//     String value,
//     ResponsiveHelper responsive,
//   ) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: responsive.getFontSize(11),
//             fontWeight: FontWeight.w500,
//             color: _textSecond,
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(4)),
//         Container(
//           padding: EdgeInsets.symmetric(
//             horizontal: responsive.getSpacing(8),
//             vertical: responsive.getSpacing(6),
//           ),
//           decoration: BoxDecoration(
//             color: _bgItem,
//             borderRadius: BorderRadius.circular(6),
//             border: Border.all(color: _borderColor.withOpacity(0.15)),
//           ),
//           child: Text(
//             value,
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: responsive.getFontSize(12),
//               color: _textPrimary,
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildRoomFileUpload(ProjectRoom room, ResponsiveHelper responsive) {
//     final imageFiles = room.files
//         .where((f) => f.fileType.toLowerCase().contains('image'))
//         .toList();
//     final imageUrls = imageFiles.map((f) => f.fileUrl).toList();

//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(color: _borderColor.withOpacity(0.12)),
//       ),
//       padding: EdgeInsets.all(responsive.getSpacing(12)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               ShaderMask(
//                 shaderCallback: (b) => _gradient.createShader(b),
//                 child: const Icon(
//                   Icons.upload_file,
//                   color: Colors.white,
//                   size: 20,
//                 ),
//               ),
//               SizedBox(width: responsive.getSpacing(8)),
//               Expanded(
//                 child: Text(
//                   '${room.roomName} Files (${room.files.length})',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: responsive.getFontSize(13),
//                     fontWeight: FontWeight.w600,
//                     color: _textPrimary,
//                   ),
//                 ),
//               ),
//               GestureDetector(
//                 onTap: () => _uploadRoomImage(room.id),
//                 child: Container(
//                   padding: const EdgeInsets.all(6),
//                   decoration: BoxDecoration(
//                     gradient: _gradient,
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: const Icon(
//                     Icons.add_photo_alternate,
//                     color: Colors.white,
//                     size: 18,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: responsive.getSpacing(8)),
//           if (imageUrls.isNotEmpty) ...[
//             Text(
//               'Images (${imageUrls.length})',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: responsive.getFontSize(11),
//                 fontWeight: FontWeight.w500,
//                 color: _textSecond,
//               ),
//             ),
//             SizedBox(height: responsive.getSpacing(8)),
//             SizedBox(
//               height: 100,
//               child: ListView.builder(
//                 scrollDirection: Axis.horizontal,
//                 itemCount: imageUrls.length,
//                 itemBuilder: (context, index) => _ImageTile(
//                   imageUrl: imageUrls[index],
//                   onTap: () => _viewImages(imageUrls, index),
//                   onDownload: () => _downloadImage(imageUrls[index]),
//                   onDelete: () => _deleteRoomFile(room, imageFiles[index]),
//                 ),
//               ),
//             ),
//             SizedBox(height: responsive.getSpacing(8)),
//           ],
//           if (room.files.isEmpty)
//             Text(
//               'No files available',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: responsive.getFontSize(12),
//                 color: _textMuted,
//               ),
//             )
//           else if (room.files.length > imageFiles.length)
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'Other Files (${room.files.length - imageFiles.length})',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: responsive.getFontSize(11),
//                     fontWeight: FontWeight.w500,
//                     color: _textSecond,
//                   ),
//                 ),
//                 SizedBox(height: responsive.getSpacing(4)),
//                 ...room.files
//                     .where((f) => !f.fileType.toLowerCase().contains('image'))
//                     .map(
//                       (file) => Container(
//                         margin: EdgeInsets.only(
//                           bottom: responsive.getSpacing(4),
//                         ),
//                         padding: EdgeInsets.all(responsive.getSpacing(8)),
//                         decoration: BoxDecoration(
//                           color: _bgItem,
//                           borderRadius: BorderRadius.circular(6),
//                         ),
//                         child: Row(
//                           children: [
//                             const Icon(
//                               Icons.attach_file,
//                               size: 16,
//                               color: _accentBlue,
//                             ),
//                             SizedBox(width: responsive.getSpacing(8)),
//                             Expanded(
//                               child: Text(
//                                 file.fileName,
//                                 style: TextStyle(
//                                   fontFamily: 'Poppins',
//                                   fontSize: responsive.getFontSize(12),
//                                   color: _textPrimary,
//                                 ),
//                                 overflow: TextOverflow.ellipsis,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     )
//                     .toList(),
//               ],
//             ),
//         ],
//       ),
//     );
//   }

//   // ── All dialogs — logic untouched ─────────────────────────────────────────
//   void _editSiteDetailsDialog() {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (ctx) => AddSiteDetailsDialog(
//         projectId: widget.project.id,
//         initialData: _siteMeasurements,
//         onSaved: (siteMeasurements) {
//           setState(() => _siteMeasurements = siteMeasurements);
//           ToastHelper.showSuccess('Site details updated!');
//         },
//       ),
//     );
//   }

//   void _confirmDeleteSiteDetails() {
//     showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text('Delete Site Details'),
//         content: const Text(
//           'Are you sure you want to delete the saved site measurements?',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx),
//             child: const Text('Cancel'),
//           ),
//           TextButton(
//             onPressed: () {
//               Navigator.pop(ctx);
//               setState(() => _siteMeasurements = null);
//               ToastHelper.showSuccess('Site details deleted');
//             },
//             child: const Text('Delete', style: TextStyle(color: Colors.red)),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showSiteMeasurementsPopup() {
//     showDialog(
//       context: context,
//       builder: (ctx) => Dialog(
//         backgroundColor: _bgCard,
//         insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 80),
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         child: ConstrainedBox(
//           constraints: const BoxConstraints(maxHeight: 450),
//           child: Padding(
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     const Text(
//                       "Site Measurements",
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         fontWeight: FontWeight.w600,
//                         fontSize: 15,
//                         color: _textPrimary,
//                       ),
//                     ),
//                     GestureDetector(
//                       onTap: () => Navigator.pop(context),
//                       child: Container(
//                         padding: const EdgeInsets.all(6),
//                         decoration: BoxDecoration(
//                           color: _bgItem,
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                         child: const Icon(
//                           Icons.close,
//                           size: 16,
//                           color: _textSecond,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 10),
//                 Expanded(
//                   child: SingleChildScrollView(
//                     child: Container(
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(14),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black.withOpacity(0.04),
//                             blurRadius: 10,
//                             offset: const Offset(0, 4),
//                           ),
//                         ],
//                       ),
//                       child: SiteMeasurementsDisplay(
//                         siteMeasurements: _siteMeasurements!,
//                         onEdit: _editSiteDetailsDialog,
//                         onDelete: _confirmDeleteSiteDetails,
//                         showActions: true,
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

//   void _openAddSiteDetailsDialog() {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (ctx) => AddSiteDetailsDialog(
//         projectId: widget.project.id,
//         onSaved: (siteMeasurements) {
//           setState(() => _siteMeasurements = siteMeasurements);
//           ToastHelper.showSuccess('Site details saved!');
//         },
//       ),
//     );
//   }

//   void _showAddRoomDialog() {
//     String? selectedRoomType;
//     final List<String> roomTypes = [
//       'Living Room',
//       'Bedroom',
//       'Kitchen',
//       'Dining Room',
//       'Balcony',
//       'Foyer Area',
//       'Terrace',
//       'Study Room',
//       'Car Parking',
//       'Garden',
//       'Storage Room',
//       'Entertainment Room',
//       'Home Gym',
//     ];
//     final lengthController = TextEditingController();
//     final breadthController = TextEditingController();
//     final heightController = TextEditingController();
//     List<File> selectedImages = [];
//     bool isCreating = false;

//     showDialog(
//       context: context,
//       builder: (ctx) => StatefulBuilder(
//         builder: (context, setState) => AlertDialog(
//           backgroundColor: _bgCard,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16),
//           ),
//           titlePadding: EdgeInsets.zero,
//           title: Container(
//             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//             decoration: const BoxDecoration(
//               gradient: LinearGradient(
//                 colors: [Color(0xFF5B89FF), Color(0xFFA4B9FF)],
//               ),
//               borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text(
//                   'Add Room',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontWeight: FontWeight.w600,
//                     color: Colors.white,
//                   ),
//                 ),
//                 GestureDetector(
//                   onTap: () => Navigator.pop(ctx),
//                   child: const Icon(Icons.close, color: Colors.white, size: 18),
//                 ),
//               ],
//             ),
//           ),
//           content: SizedBox(
//             width: 400,
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 DropdownButtonFormField<String>(
//                   value: selectedRoomType,
//                   dropdownColor: Colors.white,
//                   decoration: InputDecoration(
//                     labelText: 'Select Room Type',
//                     labelStyle: const TextStyle(
//                       fontFamily: 'Poppins',
//                       color: _textSecond,
//                     ),
//                     filled: true,
//                     fillColor: _bgItem,
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(12),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                   items: roomTypes
//                       .map(
//                         (type) => DropdownMenuItem(
//                           value: type,
//                           child: Text(
//                             type,
//                             style: const TextStyle(
//                               fontFamily: 'Poppins',
//                               color: _textPrimary,
//                             ),
//                           ),
//                         ),
//                       )
//                       .toList(),
//                   onChanged: (value) =>
//                       setState(() => selectedRoomType = value),
//                 ),
//                 const SizedBox(height: 12),
//                 _dialogField(lengthController, 'Length (ft)', responsive: null),
//                 const SizedBox(height: 10),
//                 _dialogField(
//                   breadthController,
//                   'Breadth (ft)',
//                   responsive: null,
//                 ),
//                 const SizedBox(height: 10),
//                 _dialogField(heightController, 'Height (ft)', responsive: null),
//                 const SizedBox(height: 12),
//                 Row(
//                   children: [
//                     GestureDetector(
//                       onTap: () async {
//                         final result = await FilePicker.platform.pickFiles(
//                           type: FileType.image,
//                           allowMultiple: true,
//                         );
//                         if (result != null)
//                           setState(
//                             () => selectedImages.addAll(
//                               result.paths.map((p) => File(p!)).toList(),
//                             ),
//                           );
//                       },
//                       child: Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 12,
//                           vertical: 8,
//                         ),
//                         decoration: const BoxDecoration(
//                           gradient: LinearGradient(
//                             colors: [Color(0xFF5B89FF), Color(0xFFA4B9FF)],
//                           ),
//                           borderRadius: BorderRadius.all(Radius.circular(10)),
//                         ),
//                         child: const Row(
//                           children: [
//                             Icon(
//                               Icons.add_photo_alternate,
//                               color: Colors.white,
//                               size: 16,
//                             ),
//                             SizedBox(width: 6),
//                             Text(
//                               'Add Images',
//                               style: TextStyle(
//                                 fontFamily: 'Poppins',
//                                 color: Colors.white,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 8),
//                     Text(
//                       '${selectedImages.length} selected',
//                       style: const TextStyle(
//                         fontFamily: 'Poppins',
//                         color: _textSecond,
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(ctx),
//               child: const Text(
//                 'Cancel',
//                 style: TextStyle(fontFamily: 'Poppins', color: _textSecond),
//               ),
//             ),
//             GestureDetector(
//               onTap: isCreating || selectedRoomType == null
//                   ? null
//                   : () async {
//                       setState(() => isCreating = true);
//                       Navigator.pop(ctx);
//                       await _createRoomWithImages(
//                         selectedRoomType!,
//                         double.tryParse(lengthController.text) ?? 0,
//                         double.tryParse(breadthController.text) ?? 0,
//                         double.tryParse(heightController.text) ?? 0,
//                         selectedImages,
//                       );
//                     },
//               child: Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 16,
//                   vertical: 8,
//                 ),
//                 decoration: BoxDecoration(
//                   gradient: isCreating || selectedRoomType == null
//                       ? null
//                       : const LinearGradient(
//                           colors: [Color(0xFF5B89FF), Color(0xFFA4B9FF)],
//                         ),
//                   color: isCreating || selectedRoomType == null
//                       ? const Color(0xFFD1D5DB)
//                       : null,
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: const Text(
//                   'Add',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     color: Colors.white,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _dialogField(
//     TextEditingController ctrl,
//     String label, {
//     ResponsiveHelper? responsive,
//   }) {
//     return TextField(
//       controller: ctrl,
//       decoration: InputDecoration(
//         labelText: label,
//         labelStyle: const TextStyle(fontFamily: 'Poppins', color: _textSecond),
//         filled: true,
//         fillColor: _bgItem,
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: BorderSide.none,
//         ),
//       ),
//       keyboardType: TextInputType.number,
//     );
//   }

//   void _showEditRoomDialog(ProjectRoom room) {
//     final nameController = TextEditingController(text: room.roomName);
//     final lengthController = TextEditingController(
//       text: room.length?.toString() ?? '',
//     );
//     final breadthController = TextEditingController(
//       text: room.breadth?.toString() ?? '',
//     );
//     final heightController = TextEditingController(
//       text: room.height?.toString() ?? '',
//     );

//     showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         backgroundColor: _bgCard,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         titlePadding: EdgeInsets.zero,
//         title: Container(
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               colors: [Color(0xFF5B89FF), Color(0xFFA4B9FF)],
//             ),
//             borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//           ),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               const Text(
//                 'Edit Room',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontWeight: FontWeight.w600,
//                   color: Colors.white,
//                 ),
//               ),
//               GestureDetector(
//                 onTap: () => Navigator.pop(ctx),
//                 child: const Icon(Icons.close, color: Colors.white, size: 18),
//               ),
//             ],
//           ),
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             _dialogField(nameController, 'Room Name'),
//             const SizedBox(height: 10),
//             _dialogField(lengthController, 'Length (ft)'),
//             const SizedBox(height: 10),
//             _dialogField(breadthController, 'Breadth (ft)'),
//             const SizedBox(height: 10),
//             _dialogField(heightController, 'Height (ft)'),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx),
//             child: const Text(
//               'Cancel',
//               style: TextStyle(fontFamily: 'Poppins', color: _textSecond),
//             ),
//           ),
//           GestureDetector(
//             onTap: () async {
//               if (nameController.text.isNotEmpty) {
//                 Navigator.pop(ctx);
//                 await _updateRoom(
//                   room.id,
//                   nameController.text,
//                   double.tryParse(lengthController.text) ?? 0,
//                   double.tryParse(breadthController.text) ?? 0,
//                   double.tryParse(heightController.text) ?? 0,
//                 );
//               }
//             },
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               decoration: const BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [Color(0xFF5B89FF), Color(0xFFA4B9FF)],
//                 ),
//                 borderRadius: BorderRadius.all(Radius.circular(10)),
//               ),
//               child: const Text(
//                 'Update',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   color: Colors.white,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _createRoomWithImages(
//     String name,
//     double length,
//     double breadth,
//     double height,
//     List<File> images,
//   ) async {
//     try {
//       final response = await SiteMeasurementService.createRoom(
//         projectId: widget.project.id,
//         name: name,
//         length: length,
//         breadth: breadth,
//         height: height,
//       );
//       if (response.success) {
//         await _loadAllData();
//         if (images.isNotEmpty) {
//           final newRoom = _rooms.firstWhere(
//             (room) => room.roomName == name,
//             orElse: () => _rooms.last,
//           );
//           for (final image in images)
//             await SiteMeasurementService.uploadRoomFiles(
//               projectId: widget.project.id,
//               roomId: newRoom.id,
//               files: [image],
//             );
//           await _loadAllData();
//         }
//         ToastHelper.showSuccess('Room created successfully');
//       } else {
//         ToastHelper.showError(
//           ErrorHelper.getSiteMeasurementError(
//             response.message,
//             response.statusCode,
//           ),
//         );
//       }
//     } catch (e) {
//       ToastHelper.showError(
//         ErrorHelper.getSiteMeasurementError(e.toString(), null),
//       );
//     }
//   }

//   Future<void> _updateRoom(
//     String roomId,
//     String name,
//     double length,
//     double breadth,
//     double height,
//   ) async {
//     try {
//       final response = await SiteMeasurementService.updateRoomMeasurement(
//         projectId: widget.project.id,
//         roomId: roomId,
//         name: name,
//         length: length,
//         breadth: breadth,
//         height: height,
//       );
//       if (response.success) {
//         await _loadAllData();
//         ToastHelper.showSuccess('Room updated successfully');
//       } else {
//         ToastHelper.showError(
//           ErrorHelper.getSiteMeasurementError(
//             response.message,
//             response.statusCode,
//           ),
//         );
//       }
//     } catch (e) {
//       ToastHelper.showError(
//         ErrorHelper.getSiteMeasurementError(e.toString(), null),
//       );
//     }
//   }

//   Future<void> _deleteRoom(ProjectRoom room) async {
//     showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text('Delete Room'),
//         content: Text('Are you sure you want to delete "${room.roomName}"?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               Navigator.pop(ctx);
//               try {
//                 final response = await SiteMeasurementService.deleteRoom(
//                   projectId: widget.project.id,
//                   roomId: room.id,
//                 );
//                 if (response.success) {
//                   await _loadAllData();
//                   ToastHelper.showSuccess('Room deleted successfully');
//                 } else {
//                   ToastHelper.showError(
//                     ErrorHelper.getSiteMeasurementError(
//                       response.message,
//                       response.statusCode,
//                     ),
//                   );
//                 }
//               } catch (e) {
//                 ToastHelper.showError(
//                   ErrorHelper.getSiteMeasurementError(e.toString(), null),
//                 );
//               }
//             },
//             style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//             child: const Text('Delete'),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showImageCategoryDialog(ProjectRoom room, UploadedFile file) {
//     final categoryController = TextEditingController(
//       text: file.fileName.split('.').first,
//     );
//     showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text('Update Image Category'),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Text('File: ${file.fileName}'),
//             const SizedBox(height: 16),
//             TextField(
//               controller: categoryController,
//               decoration: const InputDecoration(
//                 labelText: 'Category Name',
//                 hintText: 'e.g., kitchen-1, bedroom-2',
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
//               if (categoryController.text.isNotEmpty) {
//                 Navigator.pop(ctx);
//                 await _updateImageCategory(room, file, categoryController.text);
//               }
//             },
//             child: const Text('Update'),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _updateImageCategory(
//     ProjectRoom room,
//     UploadedFile file,
//     String categoryName,
//   ) async {
//     try {
//       final response = await SiteMeasurementService.updateImageCategory(
//         projectId: widget.project.id,
//         roomId: room.id,
//         uploadId: file.id,
//         categoryName: categoryName,
//       );
//       if (response.success) {
//         await _loadRooms();
//         ToastHelper.showSuccess('Image category updated successfully');
//       } else
//         ToastHelper.showError(
//           ErrorHelper.getSiteMeasurementError(
//             response.message,
//             response.statusCode,
//           ),
//         );
//     } catch (e) {
//       ToastHelper.showError(
//         ErrorHelper.getSiteMeasurementError(e.toString(), null),
//       );
//     }
//   }

//   Future<void> _uploadRoomImage(String roomId) async {
//     final result = await FilePicker.platform.pickFiles(
//       type: FileType.image,
//       allowMultiple: true,
//     );
//     if (result != null) {
//       for (final path in result.paths) {
//         if (path != null) {
//           final response = await SiteMeasurementService.uploadRoomFiles(
//             projectId: widget.project.id,
//             roomId: roomId,
//             files: [File(path)],
//           );
//           if (response.success)
//             ToastHelper.showSuccess('Image uploaded successfully');
//           else
//             ToastHelper.showError(
//               'Failed to upload image: ${response.message}',
//             );
//         }
//       }
//       await _loadAllData();
//     }
//   }

//   Future<void> _downloadImage(String imageUrl) async {
//     try {
//       final uri = Uri.parse(imageUrl);
//       final key = uri.path.startsWith('/') ? uri.path.substring(1) : uri.path;
//       final response = await WorkScheduleService.getDownloadUrl(key);
//       if (response.success) {
//         if (response.data?['url'] != null)
//           ToastHelper.showSuccess('Download started');
//         else
//           ToastHelper.showError('No download URL available');
//       } else {
//         ToastHelper.showError(response.message);
//       }
//     } catch (_) {
//       ToastHelper.showError('Download failed');
//     }
//   }

//   void _viewImages(List<String> imageUrls, int initialIndex) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => ImageGalleryViewer(
//           imageUrls: imageUrls,
//           initialIndex: initialIndex,
//         ),
//       ),
//     );
//   }

//   Future<void> _deleteRoomFile(ProjectRoom room, UploadedFile file) async {
//     try {
//       final response = await SiteMeasurementService.deleteRoomFile(
//         projectId: widget.project.id,
//         roomId: room.id,
//         uploadId: file.id,
//       );
//       if (response.success) {
//         await _loadAllData();
//         ToastHelper.showSuccess('File deleted successfully');
//       } else
//         ToastHelper.showError(response.message);
//     } catch (_) {
//       ToastHelper.showError('Failed to delete file');
//     }
//   }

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
//             stageName: 'sitemeasurement',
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

//   Future<void> _editDeadline() async {
//     final stageId = _formId ?? _siteMeasurements?['_id'];
//     if (stageId == null) {
//       ToastHelper.showError(
//         'Site measurement ID not available. Please refresh the page and try again.',
//       );
//       return;
//     }

//     final currentDeadline =
//         _siteTimer != null && _siteTimer!['deadLine'] != null
//         ? DateTime.parse(_siteTimer!['deadLine'])
//         : DateTime.now().add(const Duration(days: 15));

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
//                         if (time != null)
//                           setState(
//                             () => selectedDateTime = DateTime(
//                               date.year,
//                               date.month,
//                               date.day,
//                               time.hour,
//                               time.minute,
//                             ),
//                           );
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
//                 final response =
//                     await SiteMeasurementService.updateSiteMeasurementDeadline(
//                       projectId: widget.project.id,
//                       formId: stageId,
//                       deadLine: selectedDateTime,
//                     );
//                 if (response.success) {
//                   ToastHelper.showSuccess('Deadline updated successfully');
//                   await _loadStageInfo();
//                   await _loadTimerData();
//                 } else
//                   ToastHelper.showError(
//                     ErrorHelper.getSiteMeasurementError(response.message, null),
//                   );
//               } catch (e) {
//                 ToastHelper.showError(
//                   ErrorHelper.getSiteMeasurementError(e.toString(), null),
//                 );
//               }
//             },
//             child: const Text('Update Deadline'),
//           ),
//         ],
//       ),
//     );
//   }

//   void _addRoomDimensions(ProjectRoom room) {
//     ToastHelper.showInfo('Room dimensions feature coming soon');
//   }
// }

// // ── _ImageTile ────────────────────────────────────────────────────────────────
// class _ImageTile extends StatefulWidget {
//   final String imageUrl;
//   final VoidCallback onTap;
//   final VoidCallback onDownload;
//   final VoidCallback onDelete;

//   const _ImageTile({
//     required this.imageUrl,
//     required this.onTap,
//     required this.onDownload,
//     required this.onDelete,
//   });

//   @override
//   State<_ImageTile> createState() => _ImageTileState();
// }

// class _ImageTileState extends State<_ImageTile> {
//   bool _isHovered = false;

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.only(right: 8),
//       child: MouseRegion(
//         onEnter: (_) => setState(() => _isHovered = true),
//         onExit: (_) => setState(() => _isHovered = false),
//         child: Stack(
//           children: [
//             GestureDetector(
//               onTap: widget.onTap,
//               child: ClipRRect(
//                 borderRadius: BorderRadius.circular(8),
//                 child: Image.network(
//                   widget.imageUrl,
//                   width: 100,
//                   height: 100,
//                   fit: BoxFit.cover,
//                   loadingBuilder: (_, child, progress) => progress == null
//                       ? child
//                       : Container(
//                           width: 100,
//                           height: 100,
//                           color: Colors.grey[200],
//                           child: const Center(
//                             child: CircularProgressIndicator(),
//                           ),
//                         ),
//                   errorBuilder: (_, __, ___) => Container(
//                     width: 100,
//                     height: 100,
//                     color: Colors.grey[200],
//                     child: const Icon(Icons.error),
//                   ),
//                 ),
//               ),
//             ),
//             Positioned(
//               top: 4,
//               right: 4,
//               child: Container(
//                 decoration: BoxDecoration(
//                   color: _isHovered
//                       ? Colors.black.withOpacity(0.7)
//                       : Colors.black.withOpacity(0.3),
//                   borderRadius: BorderRadius.circular(4),
//                 ),
//                 child: Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     GestureDetector(
//                       onTap: widget.onDownload,
//                       child: Container(
//                         padding: const EdgeInsets.all(4),
//                         decoration: BoxDecoration(
//                           color: Colors.blue.withOpacity(0.9),
//                           borderRadius: BorderRadius.circular(4),
//                         ),
//                         child: const Icon(
//                           Icons.download,
//                           color: Colors.white,
//                           size: 16,
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 4),
//                     GestureDetector(
//                       onTap: widget.onDelete,
//                       child: Container(
//                         padding: const EdgeInsets.all(4),
//                         decoration: BoxDecoration(
//                           color: Colors.red.withOpacity(0.9),
//                           borderRadius: BorderRadius.circular(4),
//                         ),
//                         child: const Icon(
//                           Icons.delete,
//                           color: Colors.white,
//                           size: 16,
//                         ),
//                       ),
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
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vertical_living/views/project/sample_design_file_page.dart';
import 'package:vertical_living/widgets/add_site_details_dialog.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
import 'package:vertical_living/widgets/back_button_widget.dart';
import 'client_requirments.dart';
import 'package:vertical_living/widgets/site_measurements_display.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/utils/stage_completion_helper.dart';
import 'package:vertical_living/widgets/project_progress_bar.dart';
import 'package:vertical_living/widgets/stage_timing_widget.dart';
import 'package:vertical_living/services/project/requirement_form_service.dart';
import 'package:vertical_living/services/site_measurement_service.dart';
import 'package:vertical_living/utils/reset_helper.dart';
import 'package:vertical_living/utils/error_helper.dart';
import 'package:vertical_living/widgets/staff_assignment_widget.dart';
import 'package:vertical_living/widgets/stage_completion_button.dart';
import 'package:vertical_living/widgets/stage_error_box.dart';
import 'package:vertical_living/widgets/reset_stage_button.dart';
import 'package:vertical_living/widgets/stage_timings_widget.dart';
import 'package:vertical_living/widgets/stage_guideline_widget.dart';
import 'package:vertical_living/models/room_item.dart';
import 'package:vertical_living/widgets/file_upload_widget.dart';
import 'dart:io';
import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:vertical_living/services/work/work_schedule_apis.dart';
import 'package:vertical_living/widgets/image_gallery_viewer.dart';
import 'package:vertical_living/theme/app_colors.dart'; // ✅ global theme

class SiteMeasurementPage extends StatefulWidget {
  final Project project;
  final Organization organization;
  final UserRole userRole;
  final bool prerequisitesCompleted;

  const SiteMeasurementPage({
    Key? key,
    required this.project,
    required this.organization,
    required this.userRole,
    this.prerequisitesCompleted = false,
  }) : super(key: key);

  @override
  State<SiteMeasurementPage> createState() => _SiteMeasurementPageState();
}

class _SiteMeasurementPageState extends State<SiteMeasurementPage> {
  Map<String, dynamic>? _siteMeasurements;
  List<ProjectRoom> _rooms = [];
  List<UploadedFile> _commonFiles = [];
  String? _formId;
  Map<String, dynamic>? _siteTimer;
  DateTime? _siteCompletedAt;
  String? _assignedStaffId;
  String? _assignedStaffName;
  Map<String, dynamic>? _stageInfo;
  bool _loadingStageInfo = true;

  bool completedBeforeDeadline = false;

  @override
  void initState() {
    super.initState();
    context.read<ProjectStageBloc>().add(LoadProjectStage(widget.project.id));
    _loadStageInfo();
    _loadAllData();
  }

  Future<void> _loadStageInfo() async {
    setState(() => _loadingStageInfo = true);
    try {
      final response = await SiteMeasurementService.getSiteMeasurements(
        projectId: widget.project.id,
      );
      if (mounted && response.success && response.data != null) {
        setState(() {
          _stageInfo = response.data;
          _loadingStageInfo = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loadingStageInfo = false);
    }
  }

  Future<void> _loadAllData() async {
    await Future.wait([
      _loadSiteMeasurement(),
      _loadRooms(),
      _loadCommonFiles(),
      _loadTimerData(),
    ]);
  }

  Future<void> _openPdf(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        final launched = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
        if (launched) {
          ToastHelper.showSuccess('PDF opened');
        } else {
          ToastHelper.showError('Failed to open PDF');
        }
      } else {
        ToastHelper.showError('Cannot open PDF - no app available');
      }
    } catch (e) {
      ToastHelper.showError('Failed to open PDF: ${e.toString()}');
    }
  }

  Future<void> _loadSiteMeasurement() async {
    try {
      final response = await SiteMeasurementService.getSiteMeasurements(
        projectId: widget.project.id,
      );
      if (mounted) {
        setState(() {
          if (response.success &&
              response.data != null &&
              response.data!.isNotEmpty) {
            _siteMeasurements = response.data;
            final completedAtStr = response.data!['completedAt'] as String?;
            _siteCompletedAt = completedAtStr != null
                ? DateTime.tryParse(completedAtStr)
                : null;
            final assignedTo =
                response.data!['assignedTo'] as Map<String, dynamic>?;
            if (assignedTo != null) {
              _assignedStaffId = assignedTo['_id'] as String?;
              _assignedStaffName = assignedTo['staffName'] as String?;
            }
          } else {
            _siteMeasurements = null;
            _siteCompletedAt = null;
            _assignedStaffId = null;
            _assignedStaffName = null;
          }
        });
      }
    } catch (e) {
      if (mounted)
        setState(() {
          _siteMeasurements = null;
          _siteCompletedAt = null;
        });
    }
  }

  Future<void> _loadTimerData() async {
    try {
      final response = await RequirementFormService.getRequirementForm(
        projectId: widget.project.id,
      );
      if (mounted && response.success && response.data != null) {
        setState(
          () => _siteTimer = response.data!['timer'] as Map<String, dynamic>?,
        );
      }
    } catch (_) {}
  }

  Future<void> _loadRooms() async {
    try {
      final siteResponse = await SiteMeasurementService.getSiteMeasurements(
        projectId: widget.project.id,
      );
      List<ProjectRoom> rooms = [];
      String? formId;

      if (siteResponse.success && siteResponse.data != null) {
        final roomsData = siteResponse.data!['rooms'];
        if (roomsData is List && roomsData.isNotEmpty) {
          for (var roomData in roomsData) {
            try {
              if (roomData is Map)
                rooms.add(
                  ProjectRoom.fromMap(Map<String, dynamic>.from(roomData)),
                );
            } catch (_) {}
          }
        }
      }

      final reqResponse = await RequirementFormService.getRequirementForm(
        projectId: widget.project.id,
      );
      if (reqResponse.success && reqResponse.data != null) {
        final reqRooms = reqResponse.data!['rooms'] as List?;
        if (reqRooms != null && reqRooms.isNotEmpty) {
          if (rooms.isEmpty) {
            for (var roomData in reqRooms) {
              try {
                if (roomData is Map) {
                  final roomName = roomData['roomName'] ?? 'Unknown Room';
                  await SiteMeasurementService.createRoom(
                    projectId: widget.project.id,
                    name: roomName,
                    length: 0.0,
                    breadth: 0.0,
                    height: 0.0,
                  );
                }
              } catch (_) {}
            }
            await Future.delayed(const Duration(milliseconds: 1000));
            final retryResponse =
                await SiteMeasurementService.getSiteMeasurements(
                  projectId: widget.project.id,
                );
            if (retryResponse.success && retryResponse.data != null) {
              final roomsData = retryResponse.data!['rooms'];
              if (roomsData is List) {
                rooms.clear();
                for (var roomData in roomsData) {
                  try {
                    if (roomData is Map)
                      rooms.add(
                        ProjectRoom.fromMap(
                          Map<String, dynamic>.from(roomData),
                        ),
                      );
                  } catch (_) {}
                }
              }
            }
          }
        }
      }

      if (siteResponse.success && siteResponse.data != null) {
        formId = siteResponse.data!['_id'] as String?;
      }
      if (mounted)
        setState(() {
          _rooms = rooms;
          _formId = formId;
        });
    } catch (_) {}
  }

  Future<void> _loadCommonFiles() async {
    try {
      final response = await SiteMeasurementService.getSiteMeasurements(
        projectId: widget.project.id,
      );
      if (response.success && response.data != null) {
        final commonFiles = ((response.data!['uploads'] as List?) ?? [])
            .whereType<Map>()
            .map((f) => UploadedFile.fromMap(Map<String, dynamic>.from(f)))
            .toList();
        if (mounted) setState(() => _commonFiles = commonFiles);
      }
    } catch (_) {}
  }

  Future<void> _refreshAllData() async {
    await Future.wait([
      _loadSiteMeasurement(),
      _loadRooms(),
      _loadCommonFiles(),
    ]);
  }

  void _onMarkComplete() {
    context.read<ProjectStageBloc>().add(CompleteStage(widget.project.id, 2));
  }

  Widget _buildActionButtons(ResponsiveHelper responsive, bool canAccess) {
    return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
      builder: (context, state) {
        bool isCompleted = false;
        if (state is ProjectStageLoaded)
          isCompleted = state.stageState.siteMeasurementCompleted;

        final completedAt = _stageInfo?['completedAt'] != null
            ? DateTime.parse(_stageInfo!['completedAt'])
            : null;
        final isStageCompleted = completedAt != null;

        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: responsive.getButtonHeight(),
                    child: ElevatedButton.icon(
                      onPressed: !canAccess
                          ? null
                          : _loadingStageInfo
                          ? null
                          : () async {
                              if (isStageCompleted) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => SampleDesignFilesPage(
                                      project: widget.project,
                                      organization: widget.organization,
                                      userRole: widget.userRole,
                                      siteMeasurementCompleted: true,
                                    ),
                                  ),
                                );
                              } else {
                                final response =
                                    await SiteMeasurementService.completeSiteMeasurement(
                                      projectId: widget.project.id,
                                    );
                                if (response.success) {
                                  context.read<ProjectStageBloc>().add(
                                    CompleteStage(widget.project.id, 2),
                                  );
                                  await _loadStageInfo();
                                  ToastHelper.showSuccess(
                                    'Site Measurement marked as complete',
                                  );
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => SampleDesignFilesPage(
                                        project: widget.project,
                                        organization: widget.organization,
                                        userRole: widget.userRole,
                                        siteMeasurementCompleted: true,
                                      ),
                                    ),
                                  );
                                } else {
                                  ToastHelper.showError(response.message);
                                }
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isStageCompleted
                            ? AppColors.accentBlue
                            : !canAccess
                            ? AppColors.textMuted
                            : AppColors.accentBlue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      icon: _loadingStageInfo
                          ? SizedBox(
                              width: responsive.getIconSize(18),
                              height: responsive.getIconSize(18),
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Icon(
                              isStageCompleted
                                  ? Icons.check_circle
                                  : Icons.check_circle_outline,
                              size: responsive.getIconSize(20),
                            ),
                      label: Text(
                        _loadingStageInfo
                            ? 'Loading...'
                            : isStageCompleted
                            ? 'Completed'
                            : 'Mark Complete',
                        style: TextStyle(
                          fontSize: responsive.getFontSize(14),
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: responsive.getSpacing(12)),
                Expanded(
                  child: SizedBox(
                    height: responsive.getButtonHeight(),
                    child: ElevatedButton.icon(
                      onPressed: canAccess
                          ? () async {
                              final success =
                                  await ResetHelper.resetWithConfirmation(
                                    context,
                                    widget.project.id,
                                    2,
                                    'Site Measurement',
                                  );
                              if (success) {
                                context.read<ProjectStageBloc>().add(
                                  ResetStage(widget.project.id, 2),
                                );
                                setState(() {
                                  _siteMeasurements = null;
                                  _commonFiles = [];
                                  _rooms = [];
                                });
                                await _loadAllData();
                              }
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: canAccess
                            ? AppColors.accentBlue
                            : AppColors.textMuted,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      icon: Icon(
                        Icons.restart_alt,
                        size: responsive.getIconSize(20),
                      ),
                      label: Text(
                        'Reset Stage',
                        style: TextStyle(
                          fontSize: responsive.getFontSize(14),
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: responsive.getSpacing(12)),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: responsive.getButtonHeight(),
                    child: ElevatedButton.icon(
                      onPressed: canAccess
                          ? () => ToastHelper.showSuccess('Will Update Soon...')
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: canAccess
                            ? AppColors.accentBlue
                            : AppColors.textMuted,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      icon: Icon(Icons.share, size: responsive.getIconSize(20)),
                      label: Text(
                        'Share Doc',
                        style: TextStyle(
                          fontSize: responsive.getFontSize(14),
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: responsive.getSpacing(12)),
                Expanded(
                  child: SizedBox(
                    height: responsive.getButtonHeight(),
                    child: ElevatedButton.icon(
                      onPressed: canAccess ? _showGuidelinesDialog : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: canAccess
                            ? AppColors.accentBlue
                            : AppColors.textMuted,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      icon: Icon(
                        Icons.help_outline,
                        size: responsive.getIconSize(20),
                      ),
                      label: Text(
                        'Guidelines',
                        style: TextStyle(
                          fontSize: responsive.getFontSize(14),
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
        );
      },
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  BUILD
  // ══════════════════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
      builder: (context, state) {
        bool canAccess = true;

        return Scaffold(
          backgroundColor: AppColors.bgItem,

          appBar: AppBar(
            backgroundColor: AppColors.bgItem,
            elevation: 0,
            leading: Builder(
              builder: (ctx) => IconButton(
                icon: Icon(Icons.menu, color: AppColors.textSecond),
                onPressed: () => Scaffold.of(ctx).openDrawer(),
              ),
            ),
            titleSpacing: 0,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Site Measurement',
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
                        "Stage Active",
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
                            "Guidelines",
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

          bottomNavigationBar: Padding(
            padding: const EdgeInsets.all(16),
            child: BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
              builder: (context, state) {
                bool isCompleted = false;
                if (state is ProjectStageLoaded)
                  isCompleted = state.stageState.siteMeasurementCompleted;

                return GestureDetector(
                  onTap: () async {
                    final response =
                        await SiteMeasurementService.completeSiteMeasurement(
                          projectId: widget.project.id,
                        );
                    if (response.success) {
                      context.read<ProjectStageBloc>().add(
                        CompleteStage(widget.project.id, 2),
                      );
                      await _loadStageInfo();
                      ToastHelper.showSuccess(
                        'Site Measurement marked as complete',
                      );
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SampleDesignFilesPage(
                            project: widget.project,
                            organization: widget.organization,
                            userRole: widget.userRole,
                            siteMeasurementCompleted: true,
                          ),
                        ),
                      );
                    } else {
                      ToastHelper.showError(response.message);
                    }
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 56,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: isCompleted
                          ? AppColors.gradientCompleted
                          : AppColors.gradient,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accentBlue.withOpacity(0.30),
                          blurRadius: 18,
                          spreadRadius: 1,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isCompleted ? Icons.check_circle : Icons.done,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isCompleted ? "Completed" : "Mark as Complete",
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          body: SafeArea(
            child: RefreshIndicator(
              color: AppColors.accentBlue,
              onRefresh: _loadAllData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(responsive.getSpacing(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!canAccess)
                      _buildErrorBox(
                        responsive,
                        'Previous stages not completed',
                        'Please complete prerequisites first',
                      )
                    else ...[
                      _buildStageTimingsCard(responsive),
                      SizedBox(height: responsive.getSpacing(16)),
                      _buildStaffMember(responsive),
                      SizedBox(height: responsive.getSpacing(16)),
                      FileUploadWidget(
                        projectId: widget.project.id,
                        formId: _formId,
                        sectionName: 'site_measurement',
                        initialFiles: _commonFiles,
                        onFilesUpdated: (files) =>
                            setState(() => _commonFiles = files),
                        onPdfTap: (url, fileName) => _openPdf(url),
                        title: 'Site Measurement Files',
                      ),
                      SizedBox(height: responsive.getSpacing(16)),
                      Container(
                        key: ValueKey(
                          'site_details_${_siteMeasurements?.hashCode ?? 'null'}',
                        ),
                        child: _buildSiteDetailsSection(responsive),
                      ),
                      SizedBox(height: responsive.getSpacing(16)),
                      _buildRoomMeasurementsSection(responsive),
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

  // ── Stage Timings Card ────────────────────────────────────────────────────
  Widget _buildStageTimingsCard(ResponsiveHelper r) {
    final timer = _siteTimer as Map<String, dynamic>?;

    final startedAt = timer?['startedAt'] != null
        ? _parseSafe(timer!['startedAt'])
        : null;
    final deadline = timer?['deadLine'] != null
        ? _parseSafe(timer!['deadLine'])
        : null;
    final completedAt = timer?['completedAt'] != null
        ? _parseSafe(timer!['completedAt'])
        : null;

    if (completedAt != null && deadline != null) {
      completedBeforeDeadline = completedAt.isBefore(deadline);
    }

    int step = 0;
    if (startedAt != null) step = 1;
    if (deadline != null) step = 2;
    if (completedAt != null) step = 3;

    String fmt(DateTime? d) =>
        d == null ? "Not set" : DateFormat('dd MMM yyyy').format(d);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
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
                    "Stage Progress",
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
                        "Edit",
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
              _stageLabel("Started", fmt(startedAt), r),
              _stageLabel("Completed", fmt(completedAt), r),
              _stageLabel("Deadline", fmt(deadline), r),
            ],
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: _infoBox(
                  "Days taken",
                  _calculateDays(startedAt, completedAt),
                  r,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _infoBox(
                  "Status",
                  completedBeforeDeadline ? "Early" : "Delayed",
                  r,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  DateTime _parseSafe(String dateStr) {
    final parsed = DateTime.parse(dateStr);
    if (!dateStr.endsWith('Z') && !dateStr.contains('+')) return parsed;
    return parsed.toLocal();
  }

  Widget _circle(bool active, ResponsiveHelper r) {
    return Container(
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
              color: AppColors.accentBlue,
            )
          : null,
    );
  }

  Widget _line(bool active) => Expanded(
    child: Container(
      height: 2,
      color: Colors.white.withOpacity(active ? 0.80 : 0.30),
    ),
  );

  Widget _stageLabel(String title, String date, ResponsiveHelper r) {
    return Column(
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
  }

  Widget _infoBox(String title, String value, ResponsiveHelper r) {
    return Container(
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
  }

  String _calculateDays(DateTime? startedAt, DateTime? completedAt) {
    if (startedAt == null) return "0 days";
    final end = completedAt ?? DateTime.now();
    return "${end.difference(startedAt).inDays} days";
  }

  // ── Error box ─────────────────────────────────────────────────────────────
  Widget _buildErrorBox(
    ResponsiveHelper responsive,
    String title,
    String message,
  ) {
    return Container(
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: AppColors.accentBlue,
            size: 22,
          ),
          SizedBox(width: responsive.getSpacing(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: responsive.getFontSize(13),
                    fontWeight: FontWeight.w500,
                    color: AppColors.accentBlue,
                  ),
                ),
                SizedBox(height: responsive.getSpacing(3)),
                Text(
                  message,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: responsive.getFontSize(12),
                    color: AppColors.textSecond,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Staff ─────────────────────────────────────────────────────────────────
  Widget _buildStaffMember(ResponsiveHelper responsive) {
    return StaffAssignmentWidget(
      project: widget.project,
      organization: widget.organization,
      userRole: widget.userRole,
      stageName: 'SiteMeasurementModel',
      assignedStaffId: _assignedStaffId,
      assignedStaffName: _assignedStaffName,
      onStaffAssigned: (staffId, staffName) {
        setState(() {
          _assignedStaffId = staffId;
          _assignedStaffName = staffName;
        });
      },
    );
  }

  // ── Site Details section ──────────────────────────────────────────────────
  Widget _buildSiteDetailsSection(ResponsiveHelper responsive) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Site Details',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: responsive.getFontSize(15),
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              GestureDetector(
                onTap: _openAddSiteDetailsDialog,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.add, color: Colors.white, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        'Add Details',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: responsive.getFontSize(13),
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: responsive.getSpacing(14)),
          if (_siteMeasurements == null)
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                vertical: responsive.getSpacing(28),
              ),
              decoration: BoxDecoration(
                color: AppColors.bgItem,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  'No site details added yet.',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: responsive.getFontSize(13),
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            )
          else
            GestureDetector(
              onTap: _showSiteMeasurementsPopup,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.bgItem,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.borderColor.withOpacity(0.18),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        gradient: AppColors.gradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.straighten,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Site Measurements',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: responsive.getFontSize(14),
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 14,
                      color: AppColors.textMuted,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ── Room Measurements section ─────────────────────────────────────────────
  Widget _buildRoomMeasurementsSection(ResponsiveHelper responsive) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Center(
                  child: Icon(
                    Icons.meeting_room,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Room Measurements',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: responsive.getFontSize(14),
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              GestureDetector(
                onTap: _showAddRoomDialog,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.add, color: Colors.white, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        'Add',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: responsive.getFontSize(12),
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
          SizedBox(height: responsive.getSpacing(14)),
          if (_rooms.isEmpty)
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                vertical: responsive.getSpacing(28),
              ),
              decoration: BoxDecoration(
                color: AppColors.bgItem,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  'No rooms added yet. Click "Add" to create one.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: responsive.getFontSize(13),
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            )
          else
            ..._rooms.map((room) => _buildRoomCard(room, responsive)).toList(),
        ],
      ),
    );
  }

  // ── Room card ─────────────────────────────────────────────────────────────
  Widget _buildRoomCard(ProjectRoom room, ResponsiveHelper responsive) {
    return Container(
      margin: EdgeInsets.only(bottom: responsive.getSpacing(12)),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.15)),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          childrenPadding: EdgeInsets.zero,
          leading: Container(
            width: responsive.getIconContainerSize(40),
            height: responsive.getIconContainerSize(40),
            decoration: BoxDecoration(
              gradient: AppColors.gradient,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Icon(
                Icons.door_sliding,
                color: Colors.white,
                size: responsive.getIconSize(20),
              ),
            ),
          ),
          title: Text(
            room.roomName,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: responsive.getFontSize(13),
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          subtitle: Text(
            '${room.files.length} files',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: responsive.getFontSize(11),
              color: AppColors.textSecond,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () => _showEditRoomDialog(room),
                child: Padding(
                  padding: EdgeInsets.all(responsive.getSpacing(6)),
                  child: ShaderMask(
                    shaderCallback: (b) => AppColors.gradient.createShader(b),
                    child: Icon(
                      Icons.edit,
                      color: Colors.white,
                      size: responsive.getIconSize(16),
                    ),
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => _deleteRoom(room),
                child: Padding(
                  padding: EdgeInsets.all(responsive.getSpacing(6)),
                  child: Icon(
                    Icons.delete,
                    color: AppColors.accentBlue,
                    size: responsive.getIconSize(16),
                  ),
                ),
              ),
              Icon(
                Icons.expand_more,
                size: responsive.getIconSize(16),
                color: AppColors.textSecond,
              ),
            ],
          ),
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                responsive.getSpacing(12),
                0,
                responsive.getSpacing(12),
                responsive.getSpacing(14),
              ),
              child: Column(
                children: [
                  _buildRoomFileUpload(room, responsive),
                  SizedBox(height: responsive.getSpacing(10)),
                  _buildSiteDimensionsSection(room, responsive),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSiteDimensionsSection(
    ProjectRoom room,
    ResponsiveHelper responsive,
  ) {
    final area = (room.length ?? 0) * (room.breadth ?? 0);
    return Container(
      padding: EdgeInsets.all(responsive.getSpacing(12)),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ShaderMask(
                shaderCallback: (b) => AppColors.gradient.createShader(b),
                child: const Icon(
                  Icons.straighten,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              SizedBox(width: responsive.getSpacing(8)),
              Text(
                'Room Dimensions',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: responsive.getFontSize(13),
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: responsive.getSpacing(8)),
          Row(
            children: [
              Expanded(
                child: _buildDimensionField(
                  'Length',
                  '${room.length ?? 0} ft',
                  responsive,
                ),
              ),
              SizedBox(width: responsive.getSpacing(8)),
              Expanded(
                child: _buildDimensionField(
                  'Breadth',
                  '${room.breadth ?? 0} ft',
                  responsive,
                ),
              ),
              SizedBox(width: responsive.getSpacing(8)),
              Expanded(
                child: _buildDimensionField(
                  'Height',
                  '${room.height ?? 0} ft',
                  responsive,
                ),
              ),
            ],
          ),
          SizedBox(height: responsive.getSpacing(8)),
          Container(
            padding: EdgeInsets.all(responsive.getSpacing(8)),
            decoration: BoxDecoration(
              color: AppColors.bgItem,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Calculated Area: ${area.toStringAsFixed(2)} sq ft',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: responsive.getFontSize(12),
                fontWeight: FontWeight.w600,
                color: AppColors.accentBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDimensionField(
    String label,
    String value,
    ResponsiveHelper responsive,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: responsive.getFontSize(11),
            fontWeight: FontWeight.w500,
            color: AppColors.textSecond,
          ),
        ),
        SizedBox(height: responsive.getSpacing(4)),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: responsive.getSpacing(8),
            vertical: responsive.getSpacing(6),
          ),
          decoration: BoxDecoration(
            color: AppColors.bgItem,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppColors.borderColor.withOpacity(0.15)),
          ),
          child: Text(
            value,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: responsive.getFontSize(12),
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRoomFileUpload(ProjectRoom room, ResponsiveHelper responsive) {
    final imageFiles = room.files
        .where((f) => f.fileType.toLowerCase().contains('image'))
        .toList();
    final imageUrls = imageFiles.map((f) => f.fileUrl).toList();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.12)),
      ),
      padding: EdgeInsets.all(responsive.getSpacing(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ShaderMask(
                shaderCallback: (b) => AppColors.gradient.createShader(b),
                child: const Icon(
                  Icons.upload_file,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              SizedBox(width: responsive.getSpacing(8)),
              Expanded(
                child: Text(
                  '${room.roomName} Files (${room.files.length})',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: responsive.getFontSize(13),
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => _uploadRoomImage(room.id),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.add_photo_alternate,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: responsive.getSpacing(8)),
          if (imageUrls.isNotEmpty) ...[
            Text(
              'Images (${imageUrls.length})',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: responsive.getFontSize(11),
                fontWeight: FontWeight.w500,
                color: AppColors.textSecond,
              ),
            ),
            SizedBox(height: responsive.getSpacing(8)),
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: imageUrls.length,
                itemBuilder: (context, index) => _ImageTile(
                  imageUrl: imageUrls[index],
                  onTap: () => _viewImages(imageUrls, index),
                  onDownload: () => _downloadImage(imageUrls[index]),
                  onDelete: () => _deleteRoomFile(room, imageFiles[index]),
                ),
              ),
            ),
            SizedBox(height: responsive.getSpacing(8)),
          ],
          if (room.files.isEmpty)
            Text(
              'No files available',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: responsive.getFontSize(12),
                color: AppColors.textMuted,
              ),
            )
          else if (room.files.length > imageFiles.length)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Other Files (${room.files.length - imageFiles.length})',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: responsive.getFontSize(11),
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecond,
                  ),
                ),
                SizedBox(height: responsive.getSpacing(4)),
                ...room.files
                    .where((f) => !f.fileType.toLowerCase().contains('image'))
                    .map(
                      (file) => Container(
                        margin: EdgeInsets.only(
                          bottom: responsive.getSpacing(4),
                        ),
                        padding: EdgeInsets.all(responsive.getSpacing(8)),
                        decoration: BoxDecoration(
                          color: AppColors.bgItem,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.attach_file,
                              size: 16,
                              color: AppColors.accentBlue,
                            ),
                            SizedBox(width: responsive.getSpacing(8)),
                            Expanded(
                              child: Text(
                                file.fileName,
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: responsive.getFontSize(12),
                                  color: AppColors.textPrimary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ],
            ),
        ],
      ),
    );
  }

  // ── Dialogs ───────────────────────────────────────────────────────────────
  void _editSiteDetailsDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AddSiteDetailsDialog(
        projectId: widget.project.id,
        initialData: _siteMeasurements,
        onSaved: (siteMeasurements) {
          setState(() => _siteMeasurements = siteMeasurements);
          ToastHelper.showSuccess('Site details updated!');
        },
      ),
    );
  }

  void _confirmDeleteSiteDetails() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Site Details'),
        content: const Text(
          'Are you sure you want to delete the saved site measurements?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() => _siteMeasurements = null);
              ToastHelper.showSuccess('Site details deleted');
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showSiteMeasurementsPopup() {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.bgCard,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 80),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 450),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Site Measurements",
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.bgItem,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.close,
                          size: 16,
                          color: AppColors.textSecond,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: SingleChildScrollView(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.bgSurface,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: SiteMeasurementsDisplay(
                        siteMeasurements: _siteMeasurements!,
                        onEdit: _editSiteDetailsDialog,
                        onDelete: _confirmDeleteSiteDetails,
                        showActions: true,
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

  void _openAddSiteDetailsDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AddSiteDetailsDialog(
        projectId: widget.project.id,
        onSaved: (siteMeasurements) {
          setState(() => _siteMeasurements = siteMeasurements);
          ToastHelper.showSuccess('Site details saved!');
        },
      ),
    );
  }

  void _showAddRoomDialog() {
    String? selectedRoomType;
    final List<String> roomTypes = [
      'Living Room',
      'Bedroom',
      'Kitchen',
      'Dining Room',
      'Balcony',
      'Foyer Area',
      'Terrace',
      'Study Room',
      'Car Parking',
      'Garden',
      'Storage Room',
      'Entertainment Room',
      'Home Gym',
    ];
    final lengthController = TextEditingController();
    final breadthController = TextEditingController();
    final heightController = TextEditingController();
    List<File> selectedImages = [];
    bool isCreating = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: AppColors.bgCard,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          titlePadding: EdgeInsets.zero,
          title: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              gradient: AppColors.gradient,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Add Room',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(ctx),
                  child: const Icon(Icons.close, color: Colors.white, size: 18),
                ),
              ],
            ),
          ),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedRoomType,
                  dropdownColor: AppColors.bgSurface,
                  decoration: InputDecoration(
                    labelText: 'Select Room Type',
                    labelStyle: const TextStyle(
                      fontFamily: 'Poppins',
                      color: AppColors.textSecond,
                    ),
                    filled: true,
                    fillColor: AppColors.bgItem,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: roomTypes
                      .map(
                        (type) => DropdownMenuItem(
                          value: type,
                          child: Text(
                            type,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) =>
                      setState(() => selectedRoomType = value),
                ),
                const SizedBox(height: 12),
                _dialogField(lengthController, 'Length (ft)', responsive: null),
                const SizedBox(height: 10),
                _dialogField(
                  breadthController,
                  'Breadth (ft)',
                  responsive: null,
                ),
                const SizedBox(height: 10),
                _dialogField(heightController, 'Height (ft)', responsive: null),
                const SizedBox(height: 12),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () async {
                        final result = await FilePicker.platform.pickFiles(
                          type: FileType.image,
                          allowMultiple: true,
                        );
                        if (result != null)
                          setState(
                            () => selectedImages.addAll(
                              result.paths.map((p) => File(p!)).toList(),
                            ),
                          );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: const BoxDecoration(
                          gradient: AppColors.gradient,
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.add_photo_alternate,
                              color: Colors.white,
                              size: 16,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Add Images',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${selectedImages.length} selected',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        color: AppColors.textSecond,
                      ),
                    ),
                  ],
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
            GestureDetector(
              onTap: isCreating || selectedRoomType == null
                  ? null
                  : () async {
                      setState(() => isCreating = true);
                      Navigator.pop(ctx);
                      await _createRoomWithImages(
                        selectedRoomType!,
                        double.tryParse(lengthController.text) ?? 0,
                        double.tryParse(breadthController.text) ?? 0,
                        double.tryParse(heightController.text) ?? 0,
                        selectedImages,
                      );
                    },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  gradient: isCreating || selectedRoomType == null
                      ? null
                      : AppColors.gradient,
                  color: isCreating || selectedRoomType == null
                      ? AppColors.textMuted
                      : null,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Add',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dialogField(
    TextEditingController ctrl,
    String label, {
    ResponsiveHelper? responsive,
  }) {
    return TextField(
      controller: ctrl,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          fontFamily: 'Poppins',
          color: AppColors.textSecond,
        ),
        filled: true,
        fillColor: AppColors.bgItem,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      keyboardType: TextInputType.number,
    );
  }

  void _showEditRoomDialog(ProjectRoom room) {
    final nameController = TextEditingController(text: room.roomName);
    final lengthController = TextEditingController(
      text: room.length?.toString() ?? '',
    );
    final breadthController = TextEditingController(
      text: room.breadth?.toString() ?? '',
    );
    final heightController = TextEditingController(
      text: room.height?.toString() ?? '',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        titlePadding: EdgeInsets.zero,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            gradient: AppColors.gradient,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Edit Room',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(ctx),
                child: const Icon(Icons.close, color: Colors.white, size: 18),
              ),
            ],
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _dialogField(nameController, 'Room Name'),
            const SizedBox(height: 10),
            _dialogField(lengthController, 'Length (ft)'),
            const SizedBox(height: 10),
            _dialogField(breadthController, 'Breadth (ft)'),
            const SizedBox(height: 10),
            _dialogField(heightController, 'Height (ft)'),
          ],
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
          GestureDetector(
            onTap: () async {
              if (nameController.text.isNotEmpty) {
                Navigator.pop(ctx);
                await _updateRoom(
                  room.id,
                  nameController.text,
                  double.tryParse(lengthController.text) ?? 0,
                  double.tryParse(breadthController.text) ?? 0,
                  double.tryParse(heightController.text) ?? 0,
                );
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: const BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
              child: const Text(
                'Update',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _createRoomWithImages(
    String name,
    double length,
    double breadth,
    double height,
    List<File> images,
  ) async {
    try {
      final response = await SiteMeasurementService.createRoom(
        projectId: widget.project.id,
        name: name,
        length: length,
        breadth: breadth,
        height: height,
      );
      if (response.success) {
        await _loadAllData();
        if (images.isNotEmpty) {
          final newRoom = _rooms.firstWhere(
            (room) => room.roomName == name,
            orElse: () => _rooms.last,
          );
          for (final image in images)
            await SiteMeasurementService.uploadRoomFiles(
              projectId: widget.project.id,
              roomId: newRoom.id,
              files: [image],
            );
          await _loadAllData();
        }
        ToastHelper.showSuccess('Room created successfully');
      } else {
        ToastHelper.showError(
          ErrorHelper.getSiteMeasurementError(
            response.message,
            response.statusCode,
          ),
        );
      }
    } catch (e) {
      ToastHelper.showError(
        ErrorHelper.getSiteMeasurementError(e.toString(), null),
      );
    }
  }

  Future<void> _updateRoom(
    String roomId,
    String name,
    double length,
    double breadth,
    double height,
  ) async {
    try {
      final response = await SiteMeasurementService.updateRoomMeasurement(
        projectId: widget.project.id,
        roomId: roomId,
        name: name,
        length: length,
        breadth: breadth,
        height: height,
      );
      if (response.success) {
        await _loadAllData();
        ToastHelper.showSuccess('Room updated successfully');
      } else {
        ToastHelper.showError(
          ErrorHelper.getSiteMeasurementError(
            response.message,
            response.statusCode,
          ),
        );
      }
    } catch (e) {
      ToastHelper.showError(
        ErrorHelper.getSiteMeasurementError(e.toString(), null),
      );
    }
  }

  Future<void> _deleteRoom(ProjectRoom room) async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Room'),
        content: Text('Are you sure you want to delete "${room.roomName}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                final response = await SiteMeasurementService.deleteRoom(
                  projectId: widget.project.id,
                  roomId: room.id,
                );
                if (response.success) {
                  await _loadAllData();
                  ToastHelper.showSuccess('Room deleted successfully');
                } else {
                  ToastHelper.showError(
                    ErrorHelper.getSiteMeasurementError(
                      response.message,
                      response.statusCode,
                    ),
                  );
                }
              } catch (e) {
                ToastHelper.showError(
                  ErrorHelper.getSiteMeasurementError(e.toString(), null),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentBlue,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showImageCategoryDialog(ProjectRoom room, UploadedFile file) {
    final categoryController = TextEditingController(
      text: file.fileName.split('.').first,
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Update Image Category'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('File: ${file.fileName}'),
            const SizedBox(height: 16),
            TextField(
              controller: categoryController,
              decoration: const InputDecoration(
                labelText: 'Category Name',
                hintText: 'e.g., kitchen-1, bedroom-2',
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
              if (categoryController.text.isNotEmpty) {
                Navigator.pop(ctx);
                await _updateImageCategory(room, file, categoryController.text);
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  Future<void> _updateImageCategory(
    ProjectRoom room,
    UploadedFile file,
    String categoryName,
  ) async {
    try {
      final response = await SiteMeasurementService.updateImageCategory(
        projectId: widget.project.id,
        roomId: room.id,
        uploadId: file.id,
        categoryName: categoryName,
      );
      if (response.success) {
        await _loadRooms();
        ToastHelper.showSuccess('Image category updated successfully');
      } else
        ToastHelper.showError(
          ErrorHelper.getSiteMeasurementError(
            response.message,
            response.statusCode,
          ),
        );
    } catch (e) {
      ToastHelper.showError(
        ErrorHelper.getSiteMeasurementError(e.toString(), null),
      );
    }
  }

  Future<void> _uploadRoomImage(String roomId) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: true,
    );
    if (result != null) {
      for (final path in result.paths) {
        if (path != null) {
          final response = await SiteMeasurementService.uploadRoomFiles(
            projectId: widget.project.id,
            roomId: roomId,
            files: [File(path)],
          );
          if (response.success)
            ToastHelper.showSuccess('Image uploaded successfully');
          else
            ToastHelper.showError(
              'Failed to upload image: ${response.message}',
            );
        }
      }
      await _loadAllData();
    }
  }

  Future<void> _downloadImage(String imageUrl) async {
    try {
      final uri = Uri.parse(imageUrl);
      final key = uri.path.startsWith('/') ? uri.path.substring(1) : uri.path;
      final response = await WorkScheduleService.getDownloadUrl(key);
      if (response.success) {
        if (response.data?['url'] != null)
          ToastHelper.showSuccess('Download started');
        else
          ToastHelper.showError('No download URL available');
      } else {
        ToastHelper.showError(response.message);
      }
    } catch (_) {
      ToastHelper.showError('Download failed');
    }
  }

  void _viewImages(List<String> imageUrls, int initialIndex) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ImageGalleryViewer(
          imageUrls: imageUrls,
          initialIndex: initialIndex,
        ),
      ),
    );
  }

  Future<void> _deleteRoomFile(ProjectRoom room, UploadedFile file) async {
    try {
      final response = await SiteMeasurementService.deleteRoomFile(
        projectId: widget.project.id,
        roomId: room.id,
        uploadId: file.id,
      );
      if (response.success) {
        await _loadAllData();
        ToastHelper.showSuccess('File deleted successfully');
      } else
        ToastHelper.showError(response.message);
    } catch (_) {
      ToastHelper.showError('Failed to delete file');
    }
  }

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
            stageName: 'sitemeasurement',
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

  Future<void> _editDeadline() async {
    final stageId = _formId ?? _siteMeasurements?['_id'];
    if (stageId == null) {
      ToastHelper.showError(
        'Site measurement ID not available. Please refresh the page and try again.',
      );
      return;
    }

    final currentDeadline =
        _siteTimer != null && _siteTimer!['deadLine'] != null
        ? DateTime.parse(_siteTimer!['deadLine'])
        : DateTime.now().add(const Duration(days: 15));

    final now = DateTime.now();
    DateTime selectedDateTime = currentDeadline.isBefore(now)
        ? now
        : currentDeadline;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Deadline'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Current Deadline: ${currentDeadline.toString().substring(0, 16)}',
            ),
            const SizedBox(height: 16),
            StatefulBuilder(
              builder: (context, setState) => Column(
                children: [
                  Text(
                    'Selected: ${selectedDateTime.toString().substring(0, 16)}',
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: selectedDateTime.isBefore(now)
                            ? now
                            : selectedDateTime,
                        firstDate: now,
                        lastDate: now.add(const Duration(days: 365)),
                      );
                      if (date != null) {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.fromDateTime(selectedDateTime),
                        );
                        if (time != null)
                          setState(
                            () => selectedDateTime = DateTime(
                              date.year,
                              date.month,
                              date.day,
                              time.hour,
                              time.minute,
                            ),
                          );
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
                final response =
                    await SiteMeasurementService.updateSiteMeasurementDeadline(
                      projectId: widget.project.id,
                      formId: stageId,
                      deadLine: selectedDateTime,
                    );
                if (response.success) {
                  ToastHelper.showSuccess('Deadline updated successfully');
                  await _loadStageInfo();
                  await _loadTimerData();
                } else
                  ToastHelper.showError(
                    ErrorHelper.getSiteMeasurementError(response.message, null),
                  );
              } catch (e) {
                ToastHelper.showError(
                  ErrorHelper.getSiteMeasurementError(e.toString(), null),
                );
              }
            },
            child: const Text('Update Deadline'),
          ),
        ],
      ),
    );
  }

  void _addRoomDimensions(ProjectRoom room) {
    ToastHelper.showInfo('Room dimensions feature coming soon');
  }
}

// ── _ImageTile ────────────────────────────────────────────────────────────────
class _ImageTile extends StatefulWidget {
  final String imageUrl;
  final VoidCallback onTap;
  final VoidCallback onDownload;
  final VoidCallback onDelete;

  const _ImageTile({
    required this.imageUrl,
    required this.onTap,
    required this.onDownload,
    required this.onDelete,
  });

  @override
  State<_ImageTile> createState() => _ImageTileState();
}

class _ImageTileState extends State<_ImageTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: Stack(
          children: [
            GestureDetector(
              onTap: widget.onTap,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  widget.imageUrl,
                  width: 100,
                  height: 100,
                  fit: BoxFit.cover,
                  loadingBuilder: (_, child, progress) => progress == null
                      ? child
                      : Container(
                          width: 100,
                          height: 100,
                          color: AppColors.bgItem,
                          child: const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.accentBlue,
                            ),
                          ),
                        ),
                  errorBuilder: (_, __, ___) => Container(
                    width: 100,
                    height: 100,
                    color: AppColors.bgItem,
                    child: const Icon(Icons.error, color: AppColors.accentBlue),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: Container(
                decoration: BoxDecoration(
                  color: _isHovered
                      ? Colors.black.withOpacity(0.7)
                      : Colors.black.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: widget.onDownload,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          gradient: AppColors.gradient,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Icon(
                          Icons.download,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: widget.onDelete,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.accentBlue.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Icon(
                          Icons.delete,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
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
