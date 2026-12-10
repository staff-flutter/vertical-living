// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:intl/intl.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/utils/error_helper.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/project.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/models/requirement_form.dart';
// import 'package:vertical_living/models/room_item.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
// import 'package:vertical_living/bloc/organization/organization_bloc.dart';
// import 'package:vertical_living/bloc/organization/organization_event.dart';
// import 'package:vertical_living/bloc/organization/organization_state.dart';
// import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';
// import 'package:vertical_living/services/stage/stage_reset_service.dart';
// import 'package:vertical_living/widgets/back_button_widget.dart';
// import 'prerequisites_page.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';

// import 'package:vertical_living/services/client_requirements_service.dart';

// import 'package:vertical_living/widgets/generate_form_link_widget.dart';
// import 'package:vertical_living/widgets/room_management_widget.dart';
// import 'package:vertical_living/widgets/file_upload_widget.dart';
// import 'package:vertical_living/widgets/client_data_widget.dart';
// import 'package:vertical_living/widgets/staff_assignment_widget.dart';
// import 'package:vertical_living/utils/stage_completion_helper.dart';
// import 'package:vertical_living/widgets/project_progress_bar.dart';
// import 'package:vertical_living/widgets/stage_timing_widget.dart';
// import 'package:vertical_living/widgets/stage_completion_status.dart';
// import 'package:vertical_living/utils/safe_area_wrapper.dart';
// import 'package:vertical_living/widgets/stage_guideline_widget.dart';

// import 'site_measurement_page.dart';

// class ClientRequirementPage extends StatefulWidget {
//   final Project project;
//   final Organization organization;
//   final UserRole userRole;

//   const ClientRequirementPage({
//     Key? key,
//     required this.project,
//     required this.organization,
//     required this.userRole,
//   }) : super(key: key);

//   @override
//   State<ClientRequirementPage> createState() => _ClientRequirementPageState();
// }

// class _ClientRequirementPageState extends State<ClientRequirementPage> {
//   // ── Theme ─────────────────────────────────────────────────────────────────
//   static const _gradient = LinearGradient(
//     begin: Alignment.topCenter,
//     end: Alignment.bottomCenter,
//     colors: [Color(0xFF5B89FF), Color(0xFFA4B9FF)],
//   );
//   static const _accentBlue = Color(0xFF5B89FF);
//   static const _textPrimary = Color(0xFF343D49);
//   static const _textSecond = Color(0xFF64748B);
//   static const _textMuted = Color(0xFF94A3B8);
//   static const _bgCard = Color(0xFFF8FAFF);
//   static const _bgItem = Color(0xFFF1F5FF);
//   static const _borderColor = Color(0xFF5B89FF);

//   DateTime parseSafe(String dateStr) {
//     DateTime parsed = DateTime.parse(dateStr);
//     if (!dateStr.endsWith('Z') && !dateStr.contains('+')) return parsed;
//     return parsed.toLocal();
//   }

//   RequirementForm? _requirementForm;
//   bool _isLoading = true;
//   String? _formId;
//   String? _shareToken;
//   List<ProjectRoom> _rooms = [];
//   List<String> _uploadedImages = [];
//   Map<String, dynamic> _timers = {};
//   bool _timersLoading = false;
//   String? _assignedStaffName;
//   String? _assignedStaffId;
//   Map<String, dynamic>? _requirementData;
//   late ClientRequirementsService _clientService;
//   Timer? _pollingTimer;
//   bool _isPolling = false;
//   bool _linkGenerated = false;

//   @override
//   void initState() {
//     super.initState();
//     _clientService = ClientRequirementsService(ApiService.dio);
//     context.read<ProjectStageBloc>().add(
//       LoadProjectStage(widget.project.id, forceRefresh: true),
//     );
//     _loadRequirementForm();
//     _startPolling();
//   }

//   @override
//   void dispose() {
//     _stopPolling();
//     super.dispose();
//   }

//   void _startPolling() {
//     final interval = _linkGenerated
//         ? const Duration(seconds: 30)
//         : const Duration(seconds: 60);
//     _pollingTimer = Timer.periodic(interval, (timer) {
//       if (mounted && !_isPolling && ModalRoute.of(context)?.isCurrent == true) {
//         _checkForUpdates();
//       }
//     });
//   }

//   void _onLinkGenerated() {
//     setState(() => _linkGenerated = true);
//     _stopPolling();
//     _startPolling();
//   }

//   void _stopPolling() {
//     _pollingTimer?.cancel();
//     _pollingTimer = null;
//   }

//   Future<void> _checkForUpdates() async {
//     if (_isPolling || !mounted || !ModalRoute.of(context)!.isCurrent) return;
//     _isPolling = true;
//     try {
//       final data = await _clientService.getRequirementForm(widget.project.id);
//       if (data != null && mounted && ModalRoute.of(context)!.isCurrent) {
//         final newData = data is Map<String, dynamic> ? data : {};
//         if (newData.containsKey('data') &&
//             newData['data'] is Map<String, dynamic>) {
//           final actualData = newData['data'] as Map<String, dynamic>;
//           final currentClientData = _requirementData?['clientData'];
//           final newClientData = actualData['clientData'];
//           if (newClientData != null && newClientData != currentClientData) {
//             if (mounted && ModalRoute.of(context)!.isCurrent) {
//               setState(() => _requirementData = actualData);
//               ToastHelper.showSuccess('Form updated by client!');
//             }
//           }
//         }
//       }
//     } catch (_) {
//     } finally {
//       _isPolling = false;
//     }
//   }

//   Future<void> _loadRequirementForm() async {
//     try {
//       final data = await _clientService.getRequirementForm(widget.project.id);
//       if (data == null || data.isEmpty) {
//         if (mounted)
//           setState(() {
//             _isLoading = false;
//             _requirementData = {};
//           });
//         return;
//       }
//       Map<String, dynamic> actualData = data is Map<String, dynamic>
//           ? data
//           : {};
//       if (actualData.containsKey('data') &&
//           actualData['data'] is Map<String, dynamic>) {
//         actualData = actualData['data'] as Map<String, dynamic>;
//       }
//       String? formId =
//           actualData['_id'] ?? actualData['id'] ?? actualData['formId'];
//       if (mounted) {
//         setState(() {
//           _requirementData = actualData;
//           _formId = formId;
//           _shareToken = actualData['shareToken'];
//           _isLoading = false;
//           final assignedTo = actualData['assignedTo'];
//           if (assignedTo is Map<String, dynamic>) {
//             _assignedStaffId = assignedTo['_id'] as String?;
//             _assignedStaffName = assignedTo['staffName'] as String?;
//           } else {
//             _assignedStaffId = null;
//             _assignedStaffName = null;
//           }
//         });
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//           _requirementData = {};
//         });
//         ToastHelper.showError('Failed to load client requirements data: $e');
//       }
//     }
//   }

//   bool _submittingComplete = false;

//   Future<void> _onMarkComplete() async {
//     if (_submittingComplete) return;
//     setState(() => _submittingComplete = true);
//     try {
//       await _clientService.markFormCompleted(
//         projectId: widget.project.id,
//         formId: _formId ?? '',
//       );
//       ToastHelper.showSuccess(
//         'Client Requirements stage completed successfully',
//       );
//       await _loadRequirementForm();
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => SiteMeasurementPage(
//             project: widget.project,
//             organization: widget.organization,
//             userRole: widget.userRole,
//           ),
//         ),
//       );
//     } catch (e) {
//       final s = e.toString().toLowerCase();
//       if (s.contains('already completed') ||
//           s.contains('stage already completed')) {
//         ToastHelper.showSuccess('Stage already completed successfully');
//         await _loadRequirementForm();
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (_) => SiteMeasurementPage(
//               project: widget.project,
//               organization: widget.organization,
//               userRole: widget.userRole,
//             ),
//           ),
//         );
//       } else {
//         ToastHelper.showError(
//           ErrorHelper.getClientRequirementsError(e.toString(), null),
//         );
//       }
//     } finally {
//       setState(() => _submittingComplete = false);
//     }
//   }

//   void _updateClientData(ClientData clientData) {
//     Future.delayed(const Duration(milliseconds: 500), () {
//       if (mounted) _loadRequirementForm();
//     });
//   }

//   void _updateCommonFiles(List<UploadedFile> files) {
//     if (mounted) setState(() {});
//   }

//   void _updateRooms(List<ProjectRoom> rooms) {
//     setState(() => _rooms = rooms);
//     Future.delayed(const Duration(milliseconds: 500), () {
//       if (mounted) _loadRequirementForm();
//     });
//   }

//   // ── Build ─────────────────────────────────────────────────────────────────
//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);

//     return BlocConsumer<ProjectStageBloc, ProjectStageBlocState>(
//       listener: (context, state) {
//         if (state is ProjectStageLoaded && mounted) _loadRequirementForm();
//       },
//       builder: (context, state) {
//         bool canAccess = true;
//         bool isClientReqCompleted = false;
//         if (state is ProjectStageLoaded) {
//           final s = state.stageState;
//           isClientReqCompleted = s.clientRequirementsCompleted;
//         }

//         return Scaffold(
//           backgroundColor: const Color(0xFFF1F5FF),

//           // ── AppBar ──────────────────────────────────────────────────────
//           appBar: AppBar(
//             backgroundColor: const Color(0xFFF1F5FF),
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
//                   "Client Requirement",
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: responsive.getFontSize(17),
//                     fontWeight: FontWeight.w500, // was w600 bold
//                     color: _textPrimary,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 Row(
//                   children: [
//                     // Small gradient dot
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
//                       shaderCallback: (bounds) =>
//                           _gradient.createShader(bounds),
//                       child: Text(
//                         "Stage Completed",
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: responsive.getFontSize(11),
//                           color: Colors.white, // masked by gradient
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
//                 // Guidelines pill — gradient border + gradient text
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

//           // ── Drawer ──────────────────────────────────────────────────────
//           drawer: ProjectDetailPageDrawer(
//             project: widget.project,
//             organization: widget.organization,
//             userRole: widget.userRole,
//           ),

//           // ── Bottom button ────────────────────────────────────────────────
//           bottomNavigationBar: Padding(
//             padding: const EdgeInsets.all(16),
//             child: BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
//               builder: (context, state) {
//                 bool isCompleted = false;
//                 if (state is ProjectStageLoaded) {
//                   isCompleted = state.stageState.clientRequirementsCompleted;
//                 }
//                 return GestureDetector(
//                   onTap: _onMarkComplete,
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

//           // ── Body ─────────────────────────────────────────────────────────
//           body: SafeArea(
//             child: _isLoading
//                 ? Center(
//                     child: CircularProgressIndicator(
//                       valueColor: const AlwaysStoppedAnimation<Color>(
//                         _accentBlue,
//                       ),
//                       strokeWidth: 2.5,
//                     ),
//                   )
//                 : RefreshIndicator(
//                     color: _accentBlue,
//                     onRefresh: _loadRequirementForm,
//                     child: SingleChildScrollView(
//                       physics: const AlwaysScrollableScrollPhysics(),
//                       padding: EdgeInsets.all(responsive.getSpacing(16)),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           if (!canAccess)
//                             _buildErrorBox(responsive)
//                           else if (_requirementData != null) ...[
//                             _buildStageTimingsCard(responsive),
//                             SizedBox(height: responsive.getSpacing(16)),

//                             // Staff
//                             StaffAssignmentWidget(
//                               project: widget.project,
//                               organization: widget.organization,
//                               userRole: widget.userRole,
//                               stageName: 'RequirementFormModel',
//                               assignedStaffId: _assignedStaffId,
//                               assignedStaffName: _assignedStaffName,
//                               onStaffAssigned: (id, name) {
//                                 setState(() {
//                                   _assignedStaffId = id;
//                                   _assignedStaffName = name;
//                                 });
//                               },
//                             ),
//                             SizedBox(height: responsive.getSpacing(16)),

//                             // Client info card
//                             _buildClientInfoCard(responsive),
//                             SizedBox(height: responsive.getSpacing(16)),

//                             // Files
//                             if (_formId != null)
//                               FileUploadWidget(
//                                 projectId: widget.project.id,
//                                 formId: _formId!,
//                                 initialFiles:
//                                     ((_requirementData!['uploads'] as List?) ??
//                                             [])
//                                         .whereType<Map>()
//                                         .map(
//                                           (f) => UploadedFile.fromMap(
//                                             Map<String, dynamic>.from(f),
//                                           ),
//                                         )
//                                         .toList(),
//                                 onFilesUpdated: _updateCommonFiles,
//                                 title: 'Common File Uploads',
//                                 onPdfTap: (url, _) => _openPdf(url),
//                               ),
//                             SizedBox(height: responsive.getSpacing(16)),

//                             // Rooms
//                             RoomManagementWidget(
//                               projectId: widget.project.id,
//                               rooms: List<Map<String, dynamic>>.from(
//                                 _requirementData!['rooms'] ?? [],
//                               ).map((r) => ProjectRoom.fromJson(r)).toList(),
//                               onRoomsUpdated: _updateRooms,
//                             ),
//                             SizedBox(height: responsive.getSpacing(32)),

//                             // Form link
//                             GenerateFormLinkWidget(
//                               projectId: widget.project.id,
//                               onLinkGenerated: _onLinkGenerated,
//                             ),
//                             SizedBox(height: responsive.getSpacing(80)),
//                           ] else
//                             Center(
//                               child: Text(
//                                 'No requirement form data available',
//                                 style: TextStyle(
//                                   fontFamily: 'Poppins',
//                                   fontSize: responsive.getFontSize(14),
//                                   color: _textMuted,
//                                   fontWeight: FontWeight.w400,
//                                 ),
//                               ),
//                             ),
//                         ],
//                       ),
//                     ),
//                   ),
//           ),
//         );
//       },
//     );
//   }

//   // ── Client info card ──────────────────────────────────────────────────────
//   Widget _buildClientInfoCard(ResponsiveHelper responsive) {
//     final hasClientData = _requirementData?['clientData'] != null;
//     return GestureDetector(
//       onTap: _showClientInfoDialog,
//       child: Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(18),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.04),
//               blurRadius: 8,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: Row(
//           children: [
//             // Gradient icon box
//             Container(
//               width: 40,
//               height: 40,
//               decoration: BoxDecoration(
//                 gradient: _gradient,
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: const Center(
//                 child: Icon(
//                   Icons.person_outline,
//                   color: Colors.white,
//                   size: 20,
//                 ),
//               ),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Text(
//                 "Client Information",
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: responsive.getFontSize(15),
//                   fontWeight: FontWeight.w500,
//                   color: hasClientData ? _textPrimary : _textSecond,
//                 ),
//               ),
//             ),
//             Icon(Icons.arrow_forward_ios, size: 14, color: _textMuted),
//           ],
//         ),
//       ),
//     );
//   }

//   // ── Error box ─────────────────────────────────────────────────────────────
//   Widget _buildErrorBox(ResponsiveHelper responsive) {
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
//                   'Error Occurred',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: responsive.getFontSize(13),
//                     fontWeight: FontWeight.w500,
//                     color: const Color(0xFFEF4444),
//                   ),
//                 ),
//                 SizedBox(height: responsive.getSpacing(3)),
//                 Text(
//                   'Complete prerequisites first',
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

//   // ── Stage timings card (gradient — unchanged logic) ───────────────────────
//   bool completedBeforeDeadline = false;

//   Widget _buildStageTimingsCard(ResponsiveHelper r) {
//     final timer = _requirementData?['timer'] as Map<String, dynamic>?;
//     final startedAt = timer?['startedAt'] != null
//         ? parseSafe(timer!['startedAt'])
//         : null;
//     final deadline = timer?['deadLine'] != null
//         ? parseSafe(timer!['deadLine'])
//         : null;
//     final completedAt = timer?['completedAt'] != null
//         ? parseSafe(timer!['completedAt'])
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
//           /// HEADER WITH EDIT DEADLINE (replaced here)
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

//               /// 🔥 EDIT DEADLINE IN PLACE OF COMPLETED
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

//           /// PROGRESS LINE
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

//           /// LABELS
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               _stageLabel("Started", fmt(startedAt), r),
//               _stageLabel("Completed", fmt(completedAt), r),
//               _stageLabel("Deadline", fmt(deadline), r),
//             ],
//           ),

//           const SizedBox(height: 14),

//           /// INFO BOXES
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

//   // ── Client info dialog ────────────────────────────────────────────────────
//   void _showClientInfoDialog() {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: _bgCard,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (_) => DraggableScrollableSheet(
//         expand: false,
//         initialChildSize: 0.8,
//         minChildSize: 0.5,
//         maxChildSize: 0.95,
//         builder: (_, controller) => Container(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             children: [
//               // Drag handle
//               Container(
//                 width: 36,
//                 height: 4,
//                 margin: const EdgeInsets.only(bottom: 12),
//                 decoration: BoxDecoration(
//                   gradient: _gradient,
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//               ),
//               Expanded(
//                 child: SingleChildScrollView(
//                   controller: controller,
//                   child: ClientDataWidget(
//                     projectId: widget.project.id,
//                     organizationId: widget.organization.id,
//                     token: _shareToken,
//                     initialData: _requirementData!['clientData'] != null
//                         ? ClientData.fromMap(
//                             Map<String, dynamic>.from(
//                               _requirementData!['clientData'],
//                             ),
//                           )
//                         : null,
//                     onDataUpdated: _updateClientData,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   // ── Edit deadline dialog ──────────────────────────────────────────────────
//   Future<void> _editDeadline() async {
//     if (_formId == null) return;
//     final now = DateTime.now();
//     final currentDeadline = _requirementData?['timer']?['deadLine'] != null
//         ? parseSafe(_requirementData!['timer']['deadLine'])
//         : now.add(const Duration(days: 15));
//     DateTime selectedDateTime = currentDeadline.isBefore(now)
//         ? now
//         : currentDeadline;

//     showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         backgroundColor: _bgCard,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         title: const Text(
//           'Edit Deadline',
//           style: TextStyle(
//             fontFamily: 'Poppins',
//             fontWeight: FontWeight.w500,
//             fontSize: 16,
//             color: _textPrimary,
//           ),
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               width: double.infinity,
//               padding: const EdgeInsets.all(10),
//               decoration: BoxDecoration(
//                 color: const Color(0xFFF1F5FF),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: Text(
//                 'Current: ${currentDeadline.toString().substring(0, 16)}',
//                 style: const TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 13,
//                   color: _textSecond,
//                   fontWeight: FontWeight.w400,
//                 ),
//               ),
//             ),
//             const SizedBox(height: 14),
//             StatefulBuilder(
//               builder: (context, ss) => Column(
//                 children: [
//                   Container(
//                     width: double.infinity,
//                     padding: const EdgeInsets.all(10),
//                     decoration: BoxDecoration(
//                       color: _bgCard,
//                       borderRadius: BorderRadius.circular(10),
//                       border: Border.all(color: _borderColor.withOpacity(0.2)),
//                     ),
//                     child: Text(
//                       'Selected: ${selectedDateTime.toString().substring(0, 16)}',
//                       style: const TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: 13,
//                         color: _textPrimary,
//                         fontWeight: FontWeight.w400,
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 12),
//                   GestureDetector(
//                     onTap: () async {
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
//                           ss(() {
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
//                     child: Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 14,
//                         vertical: 10,
//                       ),
//                       decoration: BoxDecoration(
//                         gradient: _gradient,
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                       child: Row(
//                         mainAxisSize: MainAxisSize.min,
//                         children: const [
//                           Icon(
//                             Icons.calendar_today,
//                             size: 15,
//                             color: Colors.white,
//                           ),
//                           SizedBox(width: 8),
//                           Text(
//                             'Select Date & Time',
//                             style: TextStyle(
//                               fontFamily: 'Poppins',
//                               color: Colors.white,
//                               fontWeight: FontWeight.w500,
//                               fontSize: 13,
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
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx),
//             child: const Text(
//               'Cancel',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 color: _textSecond,
//                 fontWeight: FontWeight.w400,
//               ),
//             ),
//           ),
//           GestureDetector(
//             onTap: () async {
//               Navigator.pop(ctx);
//               await _updateDeadline(selectedDateTime);
//             },
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               decoration: BoxDecoration(
//                 gradient: _gradient,
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: const Text(
//                 'Update Deadline',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   color: Colors.white,
//                   fontWeight: FontWeight.w500,
//                   fontSize: 13,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _updateDeadline(DateTime newDeadline) async {
//     if (_formId == null) return;
//     try {
//       await _clientService.updateDeadline(
//         projectId: widget.project.id,
//         formId: _formId!,
//         deadline: newDeadline,
//       );
//       ToastHelper.showSuccess('Deadline updated successfully');
//       await Future.delayed(const Duration(milliseconds: 500));
//       await _loadRequirementForm();
//     } catch (e) {
//       ToastHelper.showError(
//         ErrorHelper.getClientRequirementsError(e.toString(), null),
//       );
//     }
//   }

//   // ── Guidelines dialog ─────────────────────────────────────────────────────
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
//             stageName: 'clientrequirement',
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
//                 color: _textSecond,
//                 fontWeight: FontWeight.w400,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── PDF ───────────────────────────────────────────────────────────────────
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
//       ToastHelper.showError('Failed to open PDF: $e');
//     }
//   }

//   // ── Unused helpers kept for compatibility ─────────────────────────────────
//   Widget _glassCard({required Widget child}) => Container(
//     padding: const EdgeInsets.all(16),
//     decoration: BoxDecoration(
//       color: Colors.white,
//       borderRadius: BorderRadius.circular(16),
//       boxShadow: [
//         BoxShadow(
//           color: Colors.black.withOpacity(0.04),
//           blurRadius: 16,
//           offset: const Offset(0, 8),
//         ),
//       ],
//     ),
//     child: child,
//   );
// }
// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:intl/intl.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/utils/error_helper.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/project.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/models/requirement_form.dart';
// import 'package:vertical_living/models/room_item.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
// import 'package:vertical_living/bloc/organization/organization_bloc.dart';
// import 'package:vertical_living/bloc/organization/organization_event.dart';
// import 'package:vertical_living/bloc/organization/organization_state.dart';
// import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';
// import 'package:vertical_living/services/stage/stage_reset_service.dart';
// import 'package:vertical_living/widgets/back_button_widget.dart';
// import 'prerequisites_page.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';

// import 'package:vertical_living/services/client_requirements_service.dart';

// import 'package:vertical_living/widgets/generate_form_link_widget.dart';
// import 'package:vertical_living/widgets/room_management_widget.dart';
// import 'package:vertical_living/widgets/file_upload_widget.dart';
// import 'package:vertical_living/widgets/client_data_widget.dart';
// import 'package:vertical_living/widgets/staff_assignment_widget.dart';
// import 'package:vertical_living/utils/stage_completion_helper.dart';
// import 'package:vertical_living/widgets/project_progress_bar.dart';
// import 'package:vertical_living/widgets/stage_timing_widget.dart';
// import 'package:vertical_living/widgets/stage_completion_status.dart';
// import 'package:vertical_living/utils/safe_area_wrapper.dart';
// import 'package:vertical_living/widgets/stage_guideline_widget.dart';
// import 'package:vertical_living/theme/app_colors.dart'; // ✅ global theme

// import 'site_measurement_page.dart';

// class ClientRequirementPage extends StatefulWidget {
//   final Project project;
//   final Organization organization;
//   final UserRole userRole;

//   const ClientRequirementPage({
//     Key? key,
//     required this.project,
//     required this.organization,
//     required this.userRole,
//   }) : super(key: key);

//   @override
//   State<ClientRequirementPage> createState() => _ClientRequirementPageState();
// }

// class _ClientRequirementPageState extends State<ClientRequirementPage> {
//   DateTime parseSafe(String dateStr) {
//     DateTime parsed = DateTime.parse(dateStr);
//     if (!dateStr.endsWith('Z') && !dateStr.contains('+')) return parsed;
//     return parsed.toLocal();
//   }

//   RequirementForm? _requirementForm;
//   bool _isLoading = true;
//   String? _formId;
//   String? _shareToken;
//   List<ProjectRoom> _rooms = [];
//   List<String> _uploadedImages = [];
//   Map<String, dynamic> _timers = {};
//   bool _timersLoading = false;
//   String? _assignedStaffName;
//   String? _assignedStaffId;
//   Map<String, dynamic>? _requirementData;
//   late ClientRequirementsService _clientService;
//   Timer? _pollingTimer;
//   bool _isPolling = false;
//   bool _linkGenerated = false;

//   @override
//   void initState() {
//     super.initState();
//     _clientService = ClientRequirementsService(ApiService.dio);
//     context.read<ProjectStageBloc>().add(
//       LoadProjectStage(widget.project.id, forceRefresh: true),
//     );
//     _loadRequirementForm();
//     _startPolling();
//   }

//   @override
//   void dispose() {
//     _stopPolling();
//     super.dispose();
//   }

//   void _startPolling() {
//     final interval = _linkGenerated
//         ? const Duration(seconds: 30)
//         : const Duration(seconds: 60);
//     _pollingTimer = Timer.periodic(interval, (timer) {
//       if (mounted && !_isPolling && ModalRoute.of(context)?.isCurrent == true) {
//         _checkForUpdates();
//       }
//     });
//   }

//   void _onLinkGenerated() {
//     setState(() => _linkGenerated = true);
//     _stopPolling();
//     _startPolling();
//   }

//   void _stopPolling() {
//     _pollingTimer?.cancel();
//     _pollingTimer = null;
//   }

//   Future<void> _checkForUpdates() async {
//     if (_isPolling || !mounted || !ModalRoute.of(context)!.isCurrent) return;
//     _isPolling = true;
//     try {
//       final data = await _clientService.getRequirementForm(widget.project.id);
//       if (data != null && mounted && ModalRoute.of(context)!.isCurrent) {
//         final newData = data is Map<String, dynamic> ? data : {};
//         if (newData.containsKey('data') &&
//             newData['data'] is Map<String, dynamic>) {
//           final actualData = newData['data'] as Map<String, dynamic>;
//           final currentClientData = _requirementData?['clientData'];
//           final newClientData = actualData['clientData'];
//           if (newClientData != null && newClientData != currentClientData) {
//             if (mounted && ModalRoute.of(context)!.isCurrent) {
//               setState(() => _requirementData = actualData);
//               ToastHelper.showSuccess('Form updated by client!');
//             }
//           }
//         }
//       }
//     } catch (_) {
//     } finally {
//       _isPolling = false;
//     }
//   }

//   Future<void> _loadRequirementForm() async {
//     try {
//       final data = await _clientService.getRequirementForm(widget.project.id);
//       if (data == null || data.isEmpty) {
//         if (mounted)
//           setState(() {
//             _isLoading = false;
//             _requirementData = {};
//           });
//         return;
//       }
//       Map<String, dynamic> actualData = data is Map<String, dynamic>
//           ? data
//           : {};
//       if (actualData.containsKey('data') &&
//           actualData['data'] is Map<String, dynamic>) {
//         actualData = actualData['data'] as Map<String, dynamic>;
//       }
//       String? formId =
//           actualData['_id'] ?? actualData['id'] ?? actualData['formId'];
//       if (mounted) {
//         setState(() {
//           _requirementData = actualData;
//           _formId = formId;
//           _shareToken = actualData['shareToken'];
//           _isLoading = false;
//           final assignedTo = actualData['assignedTo'];
//           if (assignedTo is Map<String, dynamic>) {
//             _assignedStaffId = assignedTo['_id'] as String?;
//             _assignedStaffName = assignedTo['staffName'] as String?;
//           } else {
//             _assignedStaffId = null;
//             _assignedStaffName = null;
//           }
//         });
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//           _requirementData = {};
//         });
//         ToastHelper.showError('Failed to load client requirements data: $e');
//       }
//     }
//   }

//   bool _submittingComplete = false;

//   Future<void> _onMarkComplete() async {
//     if (_submittingComplete) return;
//     setState(() => _submittingComplete = true);
//     try {
//       await _clientService.markFormCompleted(
//         projectId: widget.project.id,
//         formId: _formId ?? '',
//       );
//       ToastHelper.showSuccess(
//         'Client Requirements stage completed successfully',
//       );
//       await _loadRequirementForm();
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => SiteMeasurementPage(
//             project: widget.project,
//             organization: widget.organization,
//             userRole: widget.userRole,
//           ),
//         ),
//       );
//     } catch (e) {
//       final s = e.toString().toLowerCase();
//       if (s.contains('already completed') ||
//           s.contains('stage already completed')) {
//         ToastHelper.showSuccess('Stage already completed successfully');
//         await _loadRequirementForm();
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (_) => SiteMeasurementPage(
//               project: widget.project,
//               organization: widget.organization,
//               userRole: widget.userRole,
//             ),
//           ),
//         );
//       } else {
//         ToastHelper.showError(
//           ErrorHelper.getClientRequirementsError(e.toString(), null),
//         );
//       }
//     } finally {
//       setState(() => _submittingComplete = false);
//     }
//   }

//   void _updateClientData(ClientData clientData) {
//     Future.delayed(const Duration(milliseconds: 500), () {
//       if (mounted) _loadRequirementForm();
//     });
//   }

//   void _updateCommonFiles(List<UploadedFile> files) {
//     if (mounted) setState(() {});
//   }

//   void _updateRooms(List<ProjectRoom> rooms) {
//     setState(() => _rooms = rooms);
//     Future.delayed(const Duration(milliseconds: 500), () {
//       if (mounted) _loadRequirementForm();
//     });
//   }

//   // ── Build ─────────────────────────────────────────────────────────────────
//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);

//     return BlocConsumer<ProjectStageBloc, ProjectStageBlocState>(
//       listener: (context, state) {
//         if (state is ProjectStageLoaded && mounted) _loadRequirementForm();
//       },
//       builder: (context, state) {
//         bool canAccess = true;
//         bool isClientReqCompleted = false;
//         if (state is ProjectStageLoaded) {
//           final s = state.stageState;
//           isClientReqCompleted = s.clientRequirementsCompleted;
//         }

//         return Scaffold(
//           backgroundColor: AppColors.bgItem,

//           // ── AppBar ──────────────────────────────────────────────────────
//           appBar: AppBar(
//             backgroundColor: AppColors.bgItem,
//             elevation: 0,
//             leading: Builder(
//               builder: (ctx) => IconButton(
//                 icon: Icon(Icons.menu, color: AppColors.textSecond),
//                 onPressed: () => Scaffold.of(ctx).openDrawer(),
//               ),
//             ),
//             titleSpacing: 0,
//             title: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   "Client Requirement",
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
//                       shaderCallback: (bounds) =>
//                           AppColors.gradient.createShader(bounds),
//                       child: Text(
//                         "Stage Completed",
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

//           // ── Drawer ──────────────────────────────────────────────────────
//           drawer: ProjectDetailPageDrawer(
//             project: widget.project,
//             organization: widget.organization,
//             userRole: widget.userRole,
//           ),

//           // ── Bottom button ────────────────────────────────────────────────
//           bottomNavigationBar: Padding(
//             padding: const EdgeInsets.all(16),
//             child: BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
//               builder: (context, state) {
//                 bool isCompleted = false;
//                 if (state is ProjectStageLoaded) {
//                   isCompleted = state.stageState.clientRequirementsCompleted;
//                 }
//                 return GestureDetector(
//                   onTap: _onMarkComplete,
//                   child: AnimatedContainer(
//                     duration: const Duration(milliseconds: 200),
//                     height: 56,
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.circular(16),
//                       gradient: isCompleted
//                           ? AppColors.gradientCompleted
//                           : AppColors.gradient,
//                       boxShadow: [
//                         BoxShadow(
//                           color: AppColors.accentBlue.withOpacity(0.30),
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

//           // ── Body ─────────────────────────────────────────────────────────
//           body: SafeArea(
//             child: _isLoading
//                 ? const Center(
//                     child: CircularProgressIndicator(
//                       valueColor: AlwaysStoppedAnimation<Color>(
//                         AppColors.accentBlue,
//                       ),
//                       strokeWidth: 2.5,
//                     ),
//                   )
//                 : RefreshIndicator(
//                     color: AppColors.accentBlue,
//                     onRefresh: _loadRequirementForm,
//                     child: SingleChildScrollView(
//                       physics: const AlwaysScrollableScrollPhysics(),
//                       padding: EdgeInsets.all(responsive.getSpacing(16)),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           if (!canAccess)
//                             _buildErrorBox(responsive)
//                           else if (_requirementData != null) ...[
//                             _buildStageTimingsCard(responsive),
//                             SizedBox(height: responsive.getSpacing(16)),

//                             StaffAssignmentWidget(
//                               project: widget.project,
//                               organization: widget.organization,
//                               userRole: widget.userRole,
//                               stageName: 'RequirementFormModel',
//                               assignedStaffId: _assignedStaffId,
//                               assignedStaffName: _assignedStaffName,
//                               onStaffAssigned: (id, name) {
//                                 setState(() {
//                                   _assignedStaffId = id;
//                                   _assignedStaffName = name;
//                                 });
//                               },
//                             ),
//                             SizedBox(height: responsive.getSpacing(16)),

//                             _buildClientInfoCard(responsive),
//                             SizedBox(height: responsive.getSpacing(16)),

//                             if (_formId != null)
//                               FileUploadWidget(
//                                 projectId: widget.project.id,
//                                 formId: _formId!,
//                                 initialFiles:
//                                     ((_requirementData!['uploads'] as List?) ??
//                                             [])
//                                         .whereType<Map>()
//                                         .map(
//                                           (f) => UploadedFile.fromMap(
//                                             Map<String, dynamic>.from(f),
//                                           ),
//                                         )
//                                         .toList(),
//                                 onFilesUpdated: _updateCommonFiles,
//                                 title: 'Common File Uploads',
//                                 onPdfTap: (url, _) => _openPdf(url),
//                               ),
//                             SizedBox(height: responsive.getSpacing(16)),

//                             RoomManagementWidget(
//                               projectId: widget.project.id,
//                               rooms: List<Map<String, dynamic>>.from(
//                                 _requirementData!['rooms'] ?? [],
//                               ).map((r) => ProjectRoom.fromJson(r)).toList(),
//                               onRoomsUpdated: _updateRooms,
//                             ),
//                             SizedBox(height: responsive.getSpacing(32)),

//                             GenerateFormLinkWidget(
//                               projectId: widget.project.id,
//                               onLinkGenerated: _onLinkGenerated,
//                             ),
//                             SizedBox(height: responsive.getSpacing(80)),
//                           ] else
//                             Center(
//                               child: Text(
//                                 'No requirement form data available',
//                                 style: TextStyle(
//                                   fontFamily: 'Poppins',
//                                   fontSize: responsive.getFontSize(14),
//                                   color: AppColors.textMuted,
//                                   fontWeight: FontWeight.w400,
//                                 ),
//                               ),
//                             ),
//                         ],
//                       ),
//                     ),
//                   ),
//           ),
//         );
//       },
//     );
//   }

//   // ── Client info card ──────────────────────────────────────────────────────
//   Widget _buildClientInfoCard(ResponsiveHelper responsive) {
//     final hasClientData = _requirementData?['clientData'] != null;
//     return GestureDetector(
//       onTap: _showClientInfoDialog,
//       child: Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: AppColors.bgSurface,
//           borderRadius: BorderRadius.circular(18),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.04),
//               blurRadius: 8,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: Row(
//           children: [
//             Container(
//               width: 40,
//               height: 40,
//               decoration: BoxDecoration(
//                 gradient: AppColors.gradient,
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: const Center(
//                 child: Icon(
//                   Icons.person_outline,
//                   color: Colors.white,
//                   size: 20,
//                 ),
//               ),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Text(
//                 "Client Information",
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: responsive.getFontSize(15),
//                   fontWeight: FontWeight.w500,
//                   color: hasClientData
//                       ? AppColors.textPrimary
//                       : AppColors.textSecond,
//                 ),
//               ),
//             ),
//             Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textMuted),
//           ],
//         ),
//       ),
//     );
//   }

//   // ── Error box ─────────────────────────────────────────────────────────────
//   Widget _buildErrorBox(ResponsiveHelper responsive) {
//     return Container(
//       padding: EdgeInsets.all(responsive.getSpacing(16)),
//       decoration: BoxDecoration(
//         color: AppColors.bgItem,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: AppColors.borderColor.withOpacity(0.3)),
//       ),
//       child: Row(
//         children: [
//           Icon(
//             Icons.warning_amber_rounded,
//             color: AppColors.accentBlue,
//             size: 22,
//           ),
//           SizedBox(width: responsive.getSpacing(12)),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'Error Occurred',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: responsive.getFontSize(13),
//                     fontWeight: FontWeight.w500,
//                     color: AppColors.accentBlue,
//                   ),
//                 ),
//                 SizedBox(height: responsive.getSpacing(3)),
//                 Text(
//                   'Complete prerequisites first',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: responsive.getFontSize(12),
//                     color: AppColors.textSecond,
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

//   // ── Stage timings card ────────────────────────────────────────────────────
//   bool completedBeforeDeadline = false;

//   Widget _buildStageTimingsCard(ResponsiveHelper r) {
//     final timer = _requirementData?['timer'] as Map<String, dynamic>?;
//     final startedAt = timer?['startedAt'] != null
//         ? parseSafe(timer!['startedAt'])
//         : null;
//     final deadline = timer?['deadLine'] != null
//         ? parseSafe(timer!['deadLine'])
//         : null;
//     final completedAt = timer?['completedAt'] != null
//         ? parseSafe(timer!['completedAt'])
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
//               _stageLabel("Started", fmt(startedAt), r),
//               _stageLabel("Completed", fmt(completedAt), r),
//               _stageLabel("Deadline", fmt(deadline), r),
//             ],
//           ),

//           const SizedBox(height: 14),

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
//               color: AppColors.accentBlue,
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

//   // ── Client info dialog ────────────────────────────────────────────────────
//   void _showClientInfoDialog() {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: AppColors.bgCard,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (_) => DraggableScrollableSheet(
//         expand: false,
//         initialChildSize: 0.8,
//         minChildSize: 0.5,
//         maxChildSize: 0.95,
//         builder: (_, controller) => Container(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             children: [
//               Container(
//                 width: 36,
//                 height: 4,
//                 margin: const EdgeInsets.only(bottom: 12),
//                 decoration: BoxDecoration(
//                   gradient: AppColors.gradient,
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//               ),
//               Expanded(
//                 child: SingleChildScrollView(
//                   controller: controller,
//                   child: ClientDataWidget(
//                     projectId: widget.project.id,
//                     organizationId: widget.organization.id,
//                     token: _shareToken,
//                     initialData: _requirementData!['clientData'] != null
//                         ? ClientData.fromMap(
//                             Map<String, dynamic>.from(
//                               _requirementData!['clientData'],
//                             ),
//                           )
//                         : null,
//                     onDataUpdated: _updateClientData,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   // ── Edit deadline dialog ──────────────────────────────────────────────────
//   Future<void> _editDeadline() async {
//     if (_formId == null) return;
//     final now = DateTime.now();
//     final currentDeadline = _requirementData?['timer']?['deadLine'] != null
//         ? parseSafe(_requirementData!['timer']['deadLine'])
//         : now.add(const Duration(days: 15));
//     DateTime selectedDateTime = currentDeadline.isBefore(now)
//         ? now
//         : currentDeadline;

//     showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         backgroundColor: AppColors.bgCard,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         title: const Text(
//           'Edit Deadline',
//           style: TextStyle(
//             fontFamily: 'Poppins',
//             fontWeight: FontWeight.w500,
//             fontSize: 16,
//             color: AppColors.textPrimary,
//           ),
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               width: double.infinity,
//               padding: const EdgeInsets.all(10),
//               decoration: BoxDecoration(
//                 color: AppColors.bgItem,
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: const Text(
//                 'Current: ...',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 13,
//                   color: AppColors.textSecond,
//                   fontWeight: FontWeight.w400,
//                 ),
//               ),
//             ),
//             const SizedBox(height: 14),
//             StatefulBuilder(
//               builder: (context, ss) => Column(
//                 children: [
//                   Container(
//                     width: double.infinity,
//                     padding: const EdgeInsets.all(10),
//                     decoration: BoxDecoration(
//                       color: AppColors.bgCard,
//                       borderRadius: BorderRadius.circular(10),
//                       border: Border.all(
//                         color: AppColors.borderColor.withOpacity(0.2),
//                       ),
//                     ),
//                     child: Text(
//                       'Selected: ${selectedDateTime.toString().substring(0, 16)}',
//                       style: const TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: 13,
//                         color: AppColors.textPrimary,
//                         fontWeight: FontWeight.w400,
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 12),
//                   GestureDetector(
//                     onTap: () async {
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
//                           ss(() {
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
//                     child: Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 14,
//                         vertical: 10,
//                       ),
//                       decoration: BoxDecoration(
//                         gradient: AppColors.gradient,
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                       child: Row(
//                         mainAxisSize: MainAxisSize.min,
//                         children: const [
//                           Icon(
//                             Icons.calendar_today,
//                             size: 15,
//                             color: Colors.white,
//                           ),
//                           SizedBox(width: 8),
//                           Text(
//                             'Select Date & Time',
//                             style: TextStyle(
//                               fontFamily: 'Poppins',
//                               color: Colors.white,
//                               fontWeight: FontWeight.w500,
//                               fontSize: 13,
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
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx),
//             child: const Text(
//               'Cancel',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 color: AppColors.textSecond,
//                 fontWeight: FontWeight.w400,
//               ),
//             ),
//           ),
//           GestureDetector(
//             onTap: () async {
//               Navigator.pop(ctx);
//               await _updateDeadline(selectedDateTime);
//             },
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               decoration: BoxDecoration(
//                 gradient: AppColors.gradient,
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: const Text(
//                 'Update Deadline',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   color: Colors.white,
//                   fontWeight: FontWeight.w500,
//                   fontSize: 13,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _updateDeadline(DateTime newDeadline) async {
//     if (_formId == null) return;
//     try {
//       await _clientService.updateDeadline(
//         projectId: widget.project.id,
//         formId: _formId!,
//         deadline: newDeadline,
//       );
//       ToastHelper.showSuccess('Deadline updated successfully');
//       await Future.delayed(const Duration(milliseconds: 500));
//       await _loadRequirementForm();
//     } catch (e) {
//       ToastHelper.showError(
//         ErrorHelper.getClientRequirementsError(e.toString(), null),
//       );
//     }
//   }

//   // ── Guidelines dialog ─────────────────────────────────────────────────────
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
//             stageName: 'clientrequirement',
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
//                 fontWeight: FontWeight.w400,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── PDF ───────────────────────────────────────────────────────────────────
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
//       ToastHelper.showError('Failed to open PDF: $e');
//     }
//   }

//   // ── Unused helpers kept for compatibility ─────────────────────────────────
//   Widget _glassCard({required Widget child}) => Container(
//     padding: const EdgeInsets.all(16),
//     decoration: BoxDecoration(
//       color: AppColors.bgSurface,
//       borderRadius: BorderRadius.circular(16),
//       boxShadow: [
//         BoxShadow(
//           color: Colors.black.withOpacity(0.04),
//           blurRadius: 16,
//           offset: const Offset(0, 8),
//         ),
//       ],
//     ),
//     child: child,
//   );
// }
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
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
import 'package:vertical_living/widgets/stage_guideline_widget.dart';
import 'package:vertical_living/theme/app_colors.dart';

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
  DateTime parseSafe(String dateStr) {
    DateTime parsed = DateTime.parse(dateStr);
    if (!dateStr.endsWith('Z') && !dateStr.contains('+')) return parsed;
    return parsed.toLocal();
  }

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
  Timer? _pollingTimer;
  bool _isPolling = false;
  bool _linkGenerated = false;

  @override
  void initState() {
    super.initState();
    _clientService = ClientRequirementsService(ApiService.dio);
    context.read<ProjectStageBloc>().add(
      LoadProjectStage(widget.project.id, forceRefresh: true),
    );
    _loadRequirementForm();
    _startPolling();
  }

  @override
  void dispose() {
    _stopPolling();
    super.dispose();
  }

  void _startPolling() {
    final interval = _linkGenerated
        ? const Duration(seconds: 30)
        : const Duration(seconds: 60);
    _pollingTimer = Timer.periodic(interval, (timer) {
      if (mounted && !_isPolling && ModalRoute.of(context)?.isCurrent == true) {
        _checkForUpdates();
      }
    });
  }

  void _onLinkGenerated() {
    setState(() => _linkGenerated = true);
    _stopPolling();
    _startPolling();
  }

  void _stopPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  Future<void> _checkForUpdates() async {
    if (_isPolling || !mounted || !ModalRoute.of(context)!.isCurrent) return;
    _isPolling = true;
    try {
      final data = await _clientService.getRequirementForm(widget.project.id);
      if (data != null && mounted && ModalRoute.of(context)!.isCurrent) {
        final newData = data is Map<String, dynamic> ? data : {};
        if (newData.containsKey('data') &&
            newData['data'] is Map<String, dynamic>) {
          final actualData = newData['data'] as Map<String, dynamic>;
          final currentClientData = _requirementData?['clientData'];
          final newClientData = actualData['clientData'];
          if (newClientData != null && newClientData != currentClientData) {
            if (mounted && ModalRoute.of(context)!.isCurrent) {
              setState(() => _requirementData = actualData);
              ToastHelper.showSuccess('Form updated by client!');
            }
          }
        }
      }
    } catch (_) {
    } finally {
      _isPolling = false;
    }
  }

  Future<void> _loadRequirementForm() async {
    try {
      final data = await _clientService.getRequirementForm(widget.project.id);
      if (data == null || data.isEmpty) {
        if (mounted)
          setState(() {
            _isLoading = false;
            _requirementData = {};
          });
        return;
      }
      Map<String, dynamic> actualData = data is Map<String, dynamic>
          ? data
          : {};
      if (actualData.containsKey('data') &&
          actualData['data'] is Map<String, dynamic>) {
        actualData = actualData['data'] as Map<String, dynamic>;
      }
      String? formId =
          actualData['_id'] ?? actualData['id'] ?? actualData['formId'];
      if (mounted) {
        setState(() {
          _requirementData = actualData;
          _formId = formId;
          _shareToken = actualData['shareToken'];
          _isLoading = false;
          final assignedTo = actualData['assignedTo'];
          if (assignedTo is Map<String, dynamic>) {
            _assignedStaffId = assignedTo['_id'] as String?;
            _assignedStaffName = assignedTo['staffName'] as String?;
          } else {
            _assignedStaffId = null;
            _assignedStaffName = null;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _requirementData = {};
        });
        ToastHelper.showError('Failed to load client requirements data: $e');
      }
    }
  }

  bool _submittingComplete = false;

  Future<void> _onMarkComplete() async {
    if (_submittingComplete) return;
    setState(() => _submittingComplete = true);
    try {
      await _clientService.markFormCompleted(
        projectId: widget.project.id,
        formId: _formId ?? '',
      );
      ToastHelper.showSuccess(
        'Client Requirements stage completed successfully',
      );
      await _loadRequirementForm();
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SiteMeasurementPage(
            project: widget.project,
            organization: widget.organization,
            userRole: widget.userRole,
          ),
        ),
      );
    } catch (e) {
      final s = e.toString().toLowerCase();
      if (s.contains('already completed') ||
          s.contains('stage already completed')) {
        ToastHelper.showSuccess('Stage already completed successfully');
        await _loadRequirementForm();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SiteMeasurementPage(
              project: widget.project,
              organization: widget.organization,
              userRole: widget.userRole,
            ),
          ),
        );
      } else {
        ToastHelper.showError(
          ErrorHelper.getClientRequirementsError(e.toString(), null),
        );
      }
    } finally {
      setState(() => _submittingComplete = false);
    }
  }

  void _updateClientData(ClientData clientData) {
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _loadRequirementForm();
    });
  }

  void _updateCommonFiles(List<UploadedFile> files) {
    if (mounted) setState(() {});
  }

  void _updateRooms(List<ProjectRoom> rooms) {
    setState(() => _rooms = rooms);
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _loadRequirementForm();
    });
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return BlocConsumer<ProjectStageBloc, ProjectStageBlocState>(
      listener: (context, state) {
        if (state is ProjectStageLoaded && mounted) _loadRequirementForm();
      },
      builder: (context, state) {
        bool canAccess = true;
        bool isClientReqCompleted = false;
        if (state is ProjectStageLoaded) {
          final s = state.stageState;
          isClientReqCompleted = s.clientRequirementsCompleted;
        }

        return Scaffold(
          backgroundColor: AppColors.bgItem,

          // ── AppBar ──────────────────────────────────────────────────────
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
                  "Client Requirement",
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
                      shaderCallback: (bounds) =>
                          AppColors.gradient.createShader(bounds),
                      child: const Text(
                        "Stage Completed",
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12, // uniform: subtitle/chip scale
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
                          child: const Text(
                            "Guidelines",
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13, // uniform: tab/label scale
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

          // ── Drawer ──────────────────────────────────────────────────────
          drawer: ProjectDetailPageDrawer(
            project: widget.project,
            organization: widget.organization,
            userRole: widget.userRole,
          ),

          // ── Bottom button ────────────────────────────────────────────────
          bottomNavigationBar: Padding(
            padding: const EdgeInsets.all(16),
            child: BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
              builder: (context, state) {
                bool isCompleted = false;
                if (state is ProjectStageLoaded) {
                  isCompleted = state.stageState.clientRequirementsCompleted;
                }
                return GestureDetector(
                  onTap: _onMarkComplete,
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
                              fontSize: 14, // uniform: button text
                              fontWeight: FontWeight.w600,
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

          // ── Body ─────────────────────────────────────────────────────────
          body: SafeArea(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.accentBlue,
                      ),
                      strokeWidth: 2.5,
                    ),
                  )
                : RefreshIndicator(
                    color: AppColors.accentBlue,
                    onRefresh: _loadRequirementForm,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (!canAccess)
                            _buildErrorBox()
                          else if (_requirementData != null) ...[
                            _buildStageTimingsCard(),
                            const SizedBox(height: 16),

                            StaffAssignmentWidget(
                              project: widget.project,
                              organization: widget.organization,
                              userRole: widget.userRole,
                              stageName: 'RequirementFormModel',
                              assignedStaffId: _assignedStaffId,
                              assignedStaffName: _assignedStaffName,
                              onStaffAssigned: (id, name) {
                                setState(() {
                                  _assignedStaffId = id;
                                  _assignedStaffName = name;
                                });
                              },
                            ),
                            const SizedBox(height: 16),

                            _buildClientInfoCard(),
                            const SizedBox(height: 16),

                            if (_formId != null)
                              FileUploadWidget(
                                projectId: widget.project.id,
                                formId: _formId!,
                                initialFiles:
                                    ((_requirementData!['uploads'] as List?) ??
                                            [])
                                        .whereType<Map>()
                                        .map(
                                          (f) => UploadedFile.fromMap(
                                            Map<String, dynamic>.from(f),
                                          ),
                                        )
                                        .toList(),
                                onFilesUpdated: _updateCommonFiles,
                                title: 'Common File Uploads',
                                onPdfTap: (url, _) => _openPdf(url),
                              ),
                            const SizedBox(height: 16),

                            RoomManagementWidget(
                              projectId: widget.project.id,
                              rooms: List<Map<String, dynamic>>.from(
                                _requirementData!['rooms'] ?? [],
                              ).map((r) => ProjectRoom.fromJson(r)).toList(),
                              onRoomsUpdated: _updateRooms,
                            ),
                            const SizedBox(height: 32),

                            GenerateFormLinkWidget(
                              projectId: widget.project.id,
                              onLinkGenerated: _onLinkGenerated,
                            ),
                            const SizedBox(height: 80),
                          ] else
                            Center(
                              child: Text(
                                'No requirement form data available',
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 13, // uniform: body text
                                  color: AppColors.textMuted,
                                  fontWeight: FontWeight.w400,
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

  // ── Client info card ──────────────────────────────────────────────────────
  Widget _buildClientInfoCard() {
    final hasClientData = _requirementData?['clientData'] != null;
    return GestureDetector(
      onTap: _showClientInfoDialog,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.bgSurface,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Center(
                child: Icon(
                  Icons.person_outline,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                "Client Information",
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14, // uniform: card title scale
                  fontWeight: FontWeight.w600,
                  color: hasClientData
                      ? AppColors.textPrimary
                      : AppColors.textSecond,
                ),
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 14,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }

  // ── Error box ─────────────────────────────────────────────────────────────
  Widget _buildErrorBox() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: AppColors.accentBlue,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Error Occurred',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13, // uniform: label text
                    fontWeight: FontWeight.w500,
                    color: AppColors.accentBlue,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Complete prerequisites first',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12, // uniform: muted/secondary text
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

  // ── Stage timings card ────────────────────────────────────────────────────
  bool completedBeforeDeadline = false;

  Widget _buildStageTimingsCard() {
    final timer = _requirementData?['timer'] as Map<String, dynamic>?;
    final startedAt = timer?['startedAt'] != null
        ? parseSafe(timer!['startedAt'])
        : null;
    final deadline = timer?['deadLine'] != null
        ? parseSafe(timer!['deadLine'])
        : null;
    final completedAt = timer?['completedAt'] != null
        ? parseSafe(timer!['completedAt'])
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
                  const Text(
                    "Stage Progress",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins',
                      fontSize: 14, // uniform: card title scale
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
                    children: const [
                      Icon(
                        Icons.edit_calendar_outlined,
                        size: 13,
                        color: Colors.white,
                      ),
                      SizedBox(width: 5),
                      Text(
                        "Edit",
                        style: TextStyle(
                          color: Colors.white,
                          fontFamily: 'Poppins',
                          fontSize: 12, // uniform: secondary/muted text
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
              _circle(step >= 1),
              _line(step >= 2),
              _circle(step >= 2),
              _line(step >= 3),
              _circle(step >= 3),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _stageLabel("Started", fmt(startedAt)),
              _stageLabel("Completed", fmt(completedAt)),
              _stageLabel("Deadline", fmt(deadline)),
            ],
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: _infoBox(
                  "Days taken",
                  _calculateDays(startedAt, completedAt),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _infoBox(
                  "Status",
                  completedBeforeDeadline ? "Early" : "Delayed",
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _circle(bool active) {
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(active ? 1.0 : 0.28),
      ),
      child: active
          ? const Icon(Icons.check, size: 14, color: AppColors.accentBlue)
          : null,
    );
  }

  Widget _line(bool active) => Expanded(
    child: Container(
      height: 2,
      color: Colors.white.withOpacity(active ? 0.80 : 0.30),
    ),
  );

  Widget _stageLabel(String title, String date) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontFamily: 'Poppins',
            fontSize: 12, // uniform: muted/secondary text
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          date,
          style: TextStyle(
            color: Colors.white.withOpacity(0.75),
            fontFamily: 'Poppins',
            fontSize: 11, // smallest allowed: date sub-label
          ),
        ),
      ],
    );
  }

  Widget _infoBox(String title, String value) {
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
              fontSize: 12, // uniform: secondary/muted text
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
              fontSize: 14, // uniform: card title scale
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

  // ── Client info dialog ────────────────────────────────────────────────────
  void _showClientInfoDialog() {
    Navigator.push(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => _ClientInfoPage(
          projectId: widget.project.id,
          organizationId: widget.organization.id,
          token: _shareToken,
          initialData: _requirementData!['clientData'] != null
              ? ClientData.fromMap(
                  Map<String, dynamic>.from(_requirementData!['clientData']),
                )
              : null,
          onDataUpdated: _updateClientData,
        ),
      ),
    );
  }

  // ── Edit deadline dialog ──────────────────────────────────────────────────
  Future<void> _editDeadline() async {
    if (_formId == null) return;
    final now = DateTime.now();
    final currentDeadline = _requirementData?['timer']?['deadLine'] != null
        ? parseSafe(_requirementData!['timer']['deadLine'])
        : now.add(const Duration(days: 15));
    DateTime selectedDateTime = currentDeadline.isBefore(now)
        ? now
        : currentDeadline;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Edit Deadline',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
            fontSize: 15, // uniform: dialog title = page title scale
            color: AppColors.textPrimary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.bgItem,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Current: ...',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13, // uniform: body/label text
                  color: AppColors.textSecond,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            const SizedBox(height: 14),
            StatefulBuilder(
              builder: (context, ss) => Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.bgCard,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.borderColor.withOpacity(0.2),
                      ),
                    ),
                    child: Text(
                      'Selected: ${selectedDateTime.toString().substring(0, 16)}',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13, // uniform: body text
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () async {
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
                        if (time != null) {
                          ss(() {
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
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppColors.gradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(
                            Icons.calendar_today,
                            size: 15,
                            color: Colors.white,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Select Date & Time',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                              fontSize: 13, // uniform: label text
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
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textSecond,
                fontWeight: FontWeight.w400,
                fontSize: 13, // uniform: label text
              ),
            ),
          ),
          GestureDetector(
            onTap: () async {
              Navigator.pop(ctx);
              await _updateDeadline(selectedDateTime);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Update Deadline',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13, // uniform: label text
                ),
              ),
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
      await Future.delayed(const Duration(milliseconds: 500));
      await _loadRequirementForm();
    } catch (e) {
      ToastHelper.showError(
        ErrorHelper.getClientRequirementsError(e.toString(), null),
      );
    }
  }

  // ── Guidelines dialog ─────────────────────────────────────────────────────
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
            fontWeight: FontWeight.w600,
            fontSize: 15, // uniform: dialog title = page title scale
            color: AppColors.textPrimary,
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: StageGuidelineWidget(
            organizationId: widget.organization.id,
            stageName: 'clientrequirement',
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
                fontWeight: FontWeight.w400,
                fontSize: 13, // uniform: label text
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── PDF ───────────────────────────────────────────────────────────────────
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
      ToastHelper.showError('Failed to open PDF: $e');
    }
  }

  // ── Unused helpers kept for compatibility ─────────────────────────────────
  Widget _glassCard({required Widget child}) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.bgSurface,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 16,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    child: child,
  );
}

class _ClientInfoPage extends StatelessWidget {
  final String projectId;
  final String organizationId;
  final String? token;
  final ClientData? initialData;
  final Function(ClientData) onDataUpdated;

  const _ClientInfoPage({
    required this.projectId,
    required this.organizationId,
    this.token,
    this.initialData,
    required this.onDataUpdated,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: AppBar(
        backgroundColor: AppColors.bgItem,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppColors.textSecond),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: const Text(
          'Client Information',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      // KEY: this lets the scaffold resize when keyboard opens
      // instead of the insets API fighting with the keyboard
      resizeToAvoidBottomInset: true,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ClientDataWidget(
          projectId: projectId,
          organizationId: organizationId,
          token: token,
          initialData: initialData,
          onDataUpdated: (data) {
            onDataUpdated(data);
            Navigator.pop(context);
          },
        ),
      ),
    );
  }
}
