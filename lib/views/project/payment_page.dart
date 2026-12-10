// import 'dart:ui';
// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:intl/intl.dart';
// import 'package:vertical_living/views/project/modular_units_page.dart';
// import 'package:vertical_living/views/project/order_material.dart';
// import 'package:vertical_living/views/schedule/schedule_page.dart';
// import 'package:vertical_living/views/project/technical_consultation_page.dart';
// import 'package:vertical_living/views/project/transaction_page.dart';
// import 'package:vertical_living/services/payment/payment_apis.dart';
// import 'package:vertical_living/widgets/back_button_widget.dart';
// import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
// import 'package:vertical_living/widgets/stage_timings_card.dart';
// import 'package:vertical_living/widgets/staff_assignment_widget.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/user_role.dart';

// import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
// import 'package:vertical_living/models/project.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/utils/stage_completion_helper.dart';
// import 'package:vertical_living/services/staff/staff assignment service.dart';
// import 'package:vertical_living/widgets/stage_completion_status.dart';
// import 'package:vertical_living/widgets/stage_guideline_widget.dart';

// import '../client/client_quotes_page.dart';
// import '../client/consent_form.dart';

// class PaymentPage extends StatefulWidget {
//   final Project project;
//   final Organization organization;
//   final UserRole userRole;
//   final DateTime? initialStartedOn;
//   final DateTime? initialDeadline;
//   final VoidCallback? onShare;
//   final VoidCallback? onMarkComplete;
//   final VoidCallback? onResetStage;
//   final VoidCallback? onGoToConsent;

//   const PaymentPage({
//     Key? key,
//     required this.project,
//     required this.organization,
//     required this.userRole,
//     this.initialStartedOn,
//     this.initialDeadline,
//     this.onShare,
//     this.onMarkComplete,
//     this.onResetStage,
//     this.onGoToConsent,
//   }) : super(key: key);

//   @override
//   State<PaymentPage> createState() => _PaymentPageState();
// }

// class _PaymentPageState extends State<PaymentPage> {
//   late DateTime _startedOn;
//   late DateTime _deadline;
//   String _remaining = '';
//   Timer? _ticker;
//   bool _showStageTimings = false;
//   Map<String, dynamic>? paymentData;
//   bool loading = true;
//   String? error;
//   String? _stageId;

//   String? _assignedStaffId;
//   String? _assignedStaffName;
//   Map<String, dynamic>? _stageInfo;
//   bool _loadingStageInfo = true;
//   bool _submittingComplete = false;

//   @override
//   void initState() {
//     super.initState();
//     _startedOn = widget.initialStartedOn ?? DateTime.now();
//     _deadline =
//         widget.initialDeadline ?? DateTime.now().add(const Duration(days: 15));
//     _computeRemaining();
//     _ticker = Timer.periodic(
//       const Duration(seconds: 1),
//       (_) => _computeRemaining(),
//     );
//     _loadStageInfo();
//     _loadAssignedStaff();
//     _fetchPaymentDetails();
//   }

//   Future<void> _loadStageInfo() async {
//     setState(() => _loadingStageInfo = true);
//     try {
//       final data = await PaymentConfirmationService.getPaymentConfirmation(
//         widget.project.id,
//       );
//       if (mounted) {
//         setState(() {
//           _stageInfo = data;
//           _loadingStageInfo = false;
//         });
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() => _loadingStageInfo = false);
//       }
//     }
//   }

//   Future<void> _fetchPaymentDetails() async {
//     setState(() {
//       loading = true;
//       error = null;
//     });

//     try {
//       final data = await PaymentConfirmationService.getPaymentConfirmation(
//         widget.project.id,
//       );
//       final timer = data['timer'] as Map<String, dynamic>?;

//       setState(() {
//         paymentData = data;
//         _stageId = data['_id'];
//         if (timer != null) {
//           if (timer['startedAt'] != null) {
//             _startedOn = DateTime.parse(timer['startedAt']);
//           }
//           if (timer['deadLine'] != null) {
//             _deadline = DateTime.parse(timer['deadLine']);
//           }
//         }
//         loading = false;
//       });
//     } catch (e) {
//       String errorMessage = 'Failed to load payment data';

//       if (e.toString().contains('previous stage is not completed')) {
//         errorMessage =
//             'Technical Consultation stage is not completed yet. Please complete it first.';
//       } else if (e.toString().contains('Cannot proceed')) {
//         errorMessage =
//             'Cannot access payment stage. Complete Technical Consultation stage first.';
//       }

//       setState(() {
//         error = errorMessage;
//         loading = false;
//       });
//     }
//   }

//   Future<void> _loadAssignedStaff() async {
//     try {
//       final service = StaffAssignmentService();
//       final assignment = await service.getStageAssignment(
//         projectId: widget.project.id,
//         stageName: 'PaymentConfirmationModel',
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

//   @override
//   void dispose() {
//     _ticker?.cancel();
//     super.dispose();
//   }

//   void _computeRemaining() {
//     final diff = _deadline.difference(DateTime.now());
//     if (!mounted) return;
//     if (diff.isNegative) {
//       setState(() => _remaining = 'Overdue');
//       return;
//     }
//     final d = diff.inDays;
//     final h = diff.inHours % 24;
//     final m = diff.inMinutes % 60;
//     final s = diff.inSeconds % 60;
//     setState(() => _remaining = '${d}d ${h}h ${m}m ${s}s');
//   }

//   Future<void> _pickDateTime({
//     required DateTime initial,
//     required void Function(DateTime) onPicked,
//   }) async {
//     final date = await showDatePicker(
//       context: context,
//       initialDate: initial,
//       firstDate: DateTime(2020),
//       lastDate: DateTime(2035),
//     );
//     if (date == null) return;

//     final time = await showTimePicker(
//       context: context,
//       initialTime: TimeOfDay.fromDateTime(initial),
//     );
//     if (time == null) return;

//     final dt = DateTime(
//       date.year,
//       date.month,
//       date.day,
//       time.hour,
//       time.minute,
//     );
//     onPicked(dt);
//     _computeRemaining();
//   }

//   Future<void> _editDeadline() async {
//     if (_stageId == null) {
//       ToastHelper.showError(
//         'Payment stage ID not available. Please refresh the page.',
//       );
//       return;
//     }

//     final now = DateTime.now();
//     DateTime selectedDateTime = _deadline.isBefore(now) ? now : _deadline;

//     showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text('Edit Deadline'),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Text('Current Deadline: ${_deadline.toString().substring(0, 16)}'),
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
//                 final response =
//                     await PaymentConfirmationService.updateDeadline(
//                       widget.project.id,
//                       _stageId!,
//                       selectedDateTime.toIso8601String(),
//                     );

//                 ToastHelper.showSuccess('Deadline updated successfully');
//                 await _fetchPaymentDetails();
//               } catch (e) {
//                 String errorMessage = 'Failed to update deadline';

//                 if (e.toString().contains('already completed')) {
//                   errorMessage =
//                       'Cannot update: Stage is already completed. Please reset the stage first.';
//                 } else if (e.toString().contains('bad syntax')) {
//                   errorMessage = 'Invalid date format. Please try again.';
//                 } else if (e.toString().contains('Cannot update')) {
//                   errorMessage = e
//                       .toString()
//                       .replaceAll(RegExp(r'^.*message: '), '')
//                       .replaceAll(RegExp(r'[{}]'), '');
//                 }

//                 ToastHelper.showError(errorMessage);
//               }
//             },
//             child: const Text('Update Deadline'),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _markComplete() async {
//     if (_submittingComplete) return;

//     setState(() => _submittingComplete = true);

//     try {
//       final response = await PaymentConfirmationService.markCompleted(
//         projectId: widget.project.id,
//       );
//       if (response.success) {
//         ToastHelper.showSuccess('Payment stage marked as complete');
//         context.read<ProjectStageBloc>().add(
//           CompleteStage(widget.project.id, 6),
//         );
//         await _loadStageInfo();
//         await _fetchPaymentDetails();

//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (context) => OrderMaterialPage(
//               project: widget.project,
//               organization: widget.organization,
//               userRole: widget.userRole,
//               paymentCompleted: true,
//             ),
//           ),
//         );
//       } else {
//         ToastHelper.showError(response.message);
//       }
//     } catch (e) {
//       String errorMessage = 'Failed to mark as complete';

//       if (e.toString().contains('already completed')) {
//         errorMessage = 'Stage is already completed';
//       } else if (e.toString().contains('Cannot update')) {
//         errorMessage = e
//             .toString()
//             .replaceAll(RegExp(r'^.*message: '), '')
//             .replaceAll(RegExp(r'[{}]'), '');
//       }

//       ToastHelper.showError(errorMessage);
//     } finally {
//       setState(() => _submittingComplete = false);
//     }
//   }

//   Widget _buildStageTimings(ResponsiveHelper responsive) {
//     final timer = paymentData?['timer'] as Map<String, dynamic>?;
//     final startedAtStr = timer?['startedAt'] as String?;
//     final deadLineStr = timer?['deadLine'] as String?;
//     final completedAtStr = timer?['completedAt'] as String?;

//     final now = DateTime.now();
//     final startedAt = startedAtStr != null
//         ? DateTime.parse(startedAtStr)
//         : null;
//     final completedAt = completedAtStr != null
//         ? DateTime.parse(completedAtStr)
//         : null;
//     final deadline = deadLineStr != null
//         ? DateTime.parse(deadLineStr)
//         : now.add(const Duration(days: 15));

//     final remaining = deadline.difference(now);
//     final remainingText = remaining.isNegative
//         ? 'Overdue'
//         : '${remaining.inDays}d ${remaining.inHours % 24}h ${remaining.inMinutes % 60}m';

//     String fmt(DateTime dt) => DateFormat('dd MMM yyyy, hh:mm a').format(dt);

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
//           _stageRow(
//             responsive,
//             Icons.play_circle,
//             'Started On',
//             startedAt != null ? fmt(startedAt) : 'Not Started',
//             0xFF3B82F6,
//           ),
//           SizedBox(height: responsive.getSpacing(12)),
//           _stageRow(
//             responsive,
//             Icons.check_circle,
//             'Completed On',
//             completedAt != null ? fmt(completedAt) : 'In Progress',
//             0xFF10B981,
//           ),
//           SizedBox(height: responsive.getSpacing(12)),
//           _stageRow(
//             responsive,
//             Icons.calendar_today,
//             'Deadline',
//             fmt(deadline),
//             0xFFA855F7,
//             onEdit: _editDeadline,
//           ),
//           SizedBox(height: responsive.getSpacing(12)),
//           _stageRow(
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

//   Widget _stageRow(
//     ResponsiveHelper responsive,
//     IconData icon,
//     String label,
//     String value,
//     int color, {
//     VoidCallback? onEdit,
//   }) {
//     return Row(
//       children: [
//         Icon(icon, size: responsive.getIconSize(20), color: Color(color)),
//         SizedBox(width: responsive.getSpacing(12)),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 label,
//                 style: TextStyle(
//                   fontSize: responsive.getFontSize(12),
//                   fontWeight: FontWeight.w600,
//                   color: const Color(0xFF1F2937),
//                 ),
//               ),
//               SizedBox(height: responsive.getSpacing(2)),
//               Text(
//                 value,
//                 style: TextStyle(
//                   fontSize: responsive.getFontSize(13),
//                   fontWeight: FontWeight.w500,
//                   color: const Color(0xFF6B7280),
//                 ),
//               ),
//             ],
//           ),
//         ),
//         if (onEdit != null)
//           IconButton(
//             tooltip: 'Edit',
//             icon: Icon(
//               Icons.edit,
//               size: responsive.getIconSize(18),
//               color: const Color(0xFF2563EB),
//             ),
//             onPressed: onEdit,
//           ),
//       ],
//     );
//   }

//   void _goToConsent(BuildContext context) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => ClientConsentPage(
//           project: widget.project,
//           userRole: widget.userRole,
//         ),
//       ),
//     );
//   }

//   void _goToSchedule(BuildContext context) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => ScheduleApprovalPage(
//           project: widget.project,
//           userRole: widget.userRole,
//         ),
//       ),
//     );
//   }

//   void _goToPaymentTxn(BuildContext context) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => PaymentTransactionPage(
//           project: widget.project,
//           userRole: widget.userRole,
//         ),
//       ),
//     );
//   }

//   void _gotoClientQuotesPage(BuildContext context) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => ClientQuotesPage(
//           project: widget.project,
//           userRole: widget.userRole,
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);

//     return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
//       builder: (context, state) {
//         bool canAccess = false;
//         bool isCompleted = false;

//         if (state is ProjectStageLoaded) {
//           canAccess = state.stageState.orderingMaterialCompleted;
//           isCompleted = state.stageState.materialArrivalCompleted;
//         }
//         return Scaffold(
//           backgroundColor: const Color(0xFFF5F7FA),
//           drawer: ProjectDetailPageDrawer(
//             project: widget.project,
//             organization: widget.organization,
//             userRole: widget.userRole,
//           ),
//           bottomNavigationBar: Padding(
//             padding: const EdgeInsets.all(16),
//             child: ElevatedButton(
//               onPressed: _submittingComplete ? null : _markComplete,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFF10B981),
//                 padding: const EdgeInsets.symmetric(vertical: 16),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//               ),
//               child: Text(
//                 _submittingComplete ? "Loading..." : "Mark as Complete",
//                 style: const TextStyle(
//                   color: Colors.white,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//           ),
//           appBar: AppBar(
//             backgroundColor: Colors.white,
//             elevation: 1,

//             // ✅ LEFT MENU (no back button)
//             leading: Builder(
//               builder: (context) => IconButton(
//                 icon: const Icon(Icons.menu, color: Colors.black),
//                 onPressed: () => Scaffold.of(context).openDrawer(),
//               ),
//             ),

//             title: Text(
//               'Payment Confirmation',
//               style: TextStyle(
//                 fontWeight: FontWeight.bold,
//                 fontSize: responsive.getFontSize(18),
//                 color: Colors.black,
//               ),
//             ),

//             // ✅ GUIDELINES BUTTON (RIGHT)
//             actions: [
//               Padding(
//                 padding: const EdgeInsets.only(right: 12),
//                 child: InkWell(
//                   onTap: _showGuidelinesDialog,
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
//           body: SafeArea(
//             child: loading
//                 ? const Center(child: CircularProgressIndicator())
//                 : error != null
//                 ? RefreshIndicator(
//                     onRefresh: _fetchPaymentDetails,
//                     child: SingleChildScrollView(
//                       physics: const AlwaysScrollableScrollPhysics(),
//                       child: Container(
//                         height: MediaQuery.of(context).size.height - 200,
//                         child: _buildErrorBox(responsive),
//                       ),
//                     ),
//                   )
//                 : RefreshIndicator(
//                     onRefresh: _fetchPaymentDetails,
//                     child: SingleChildScrollView(
//                       physics: const AlwaysScrollableScrollPhysics(),
//                       padding: EdgeInsets.all(responsive.getSpacing(12)),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           // ================= STAGE TIMINGS DROPDOWN =================
//                           GestureDetector(
//                             onTap: () {
//                               setState(() {
//                                 _showStageTimings = !_showStageTimings;
//                               });
//                             },
//                             child: Container(
//                               padding: EdgeInsets.all(16),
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
//                           SizedBox(height: responsive.getSpacing(12)),
//                           // Staff Member
//                           StaffAssignmentWidget(
//                             project: widget.project,
//                             organization: widget.organization,
//                             userRole: widget.userRole,
//                             stageName: 'PaymentConfirmationModel',
//                             assignedStaffId: _assignedStaffId,
//                             assignedStaffName: _assignedStaffName,
//                             onStaffAssigned: (staffId, staffName) {
//                               setState(() {
//                                 _assignedStaffId = staffId;
//                                 _assignedStaffName = staffName;
//                               });
//                             },
//                           ),
//                           SizedBox(height: responsive.getSpacing(12)),

//                           // Total Payment Amount
//                           _AmountCard(paymentData: paymentData),
//                           SizedBox(height: responsive.getSpacing(12)),

//                           // Stage Timings

//                           // Consent Form card
//                           // _ConsentFormCard(onGo: widget.onGoToConsent ?? () {}),
//                           _PaymentFeatureCards(
//                             onConsent: () => _goToConsent(context),
//                             onScheduleApproval: () => _goToSchedule(context),
//                             onPaymentTransaction: () =>
//                                 _goToPaymentTxn(context),
//                             onClientQuotes: () =>
//                                 _gotoClientQuotesPage(context),
//                           ),
//                           SizedBox(height: responsive.getSpacing(12)),

//                           // Schedule Approval header section (empty body, as per screenshot)
//                           // _SectionHeader(title: 'Schedule Approval'),
//                           SizedBox(height: responsive.getSpacing(28)),
//                         ],
//                       ),
//                     ),
//                   ),
//           ),
//         );
//       },
//     );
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
//             stageName: 'technicalconsultantpaymentconfirmation',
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

//   Widget _buildErrorBox(ResponsiveHelper r) {
//     return Center(
//       child: Container(
//         margin: EdgeInsets.all(r.getSpacing(16)),
//         padding: EdgeInsets.all(r.getSpacing(16)),
//         decoration: BoxDecoration(
//           color: const Color(0xFFFEE2E2),
//           borderRadius: BorderRadius.circular(8),
//           border: Border.all(color: const Color(0xFFFCA5A5)),
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(
//               Icons.warning,
//               color: const Color(0xFFDC2626),
//               size: r.getIconSize(24),
//             ),
//             SizedBox(width: r.getSpacing(12)),
//             Expanded(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'Error',
//                     style: TextStyle(
//                       fontSize: r.getFontSize(14),
//                       fontWeight: FontWeight.w600,
//                       color: const Color(0xFFDC2626),
//                     ),
//                   ),
//                   SizedBox(height: r.getSpacing(4)),
//                   Text(
//                     error ?? 'An error occurred',
//                     style: TextStyle(
//                       fontSize: r.getFontSize(12),
//                       color: const Color(0xFFA5161D),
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

// class _AmountCard extends StatelessWidget {
//   final Map<String, dynamic>? paymentData;

//   const _AmountCard({this.paymentData});

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);
//     final amount = paymentData?['totalAmount'] ?? 0;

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
//       padding: EdgeInsets.all(r.getSpacing(16)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Icon(
//                 Icons.account_balance_wallet,
//                 color: const Color(0xFF2563EB),
//                 size: r.getIconSize(24),
//               ),
//               SizedBox(width: r.getSpacing(12)),
//               Text(
//                 'Total Payment Amount',
//                 style: TextStyle(
//                   fontSize: r.getFontSize(16),
//                   fontWeight: FontWeight.w700,
//                   color: const Color(0xFF1F2937),
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: r.getSpacing(16)),
//           Text(
//             '₹ ${amount.toString()}',
//             style: TextStyle(
//               fontSize: r.getFontSize(32),
//               fontWeight: FontWeight.w800,
//               color: const Color(0xFF059669),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _PaymentFeatureCards extends StatelessWidget {
//   final VoidCallback onConsent;
//   final VoidCallback onScheduleApproval;
//   final VoidCallback onPaymentTransaction;
//   final VoidCallback onClientQuotes;

//   const _PaymentFeatureCards({
//     Key? key,
//     required this.onConsent,
//     required this.onScheduleApproval,
//     required this.onPaymentTransaction,
//     required this.onClientQuotes,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);
//     return Column(
//       children: [
//         _FeatureCard(
//           icon: Icons.description,
//           iconBg: const Color(0xFFF3F4F6),
//           title: 'Consent Form',
//           subtitle: 'Review and accept client consent agreements.',
//           cta: 'Go to Consent Form',
//           onTap: onConsent,
//         ),
//         SizedBox(height: r.getSpacing(10)),
//         _FeatureCard(
//           icon: Icons.date_range_rounded,
//           iconBg: const Color(0xFFEFF6FF),
//           title: 'Schedule Approval',
//           subtitle: 'Manage milestone approvals from client & MD.',
//           cta: 'Go to Schedule Approval',
//           onTap: onScheduleApproval,
//         ),
//         SizedBox(height: r.getSpacing(10)),
//         _FeatureCard(
//           icon: Icons.credit_card,
//           iconBg: const Color(0xFFF0FDFA),
//           title: 'Payment Transaction',
//           subtitle: 'Track actual payment gateway transactions.',
//           cta: 'Go to Payment Transaction',
//           onTap: onPaymentTransaction,
//         ),
//         SizedBox(height: r.getSpacing(10)),
//         _FeatureCard(
//           icon: Icons.article_outlined,
//           iconBg: const Color(0xFFF3F4F6),
//           title: 'Client Quotes',
//           subtitle: 'Get the Quotation that is approved by client',
//           cta: 'Go to Client Quotes',
//           onTap: onClientQuotes,
//         ),
//       ],
//     );
//   }
// }

// class _FeatureCard extends StatelessWidget {
//   final IconData icon;
//   final Color iconBg;
//   final String title;
//   final String subtitle;
//   final String cta;
//   final VoidCallback onTap;

//   const _FeatureCard({
//     Key? key,
//     required this.icon,
//     required this.iconBg,
//     required this.title,
//     required this.subtitle,
//     required this.cta,
//     required this.onTap,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         border: Border.all(color: const Color(0xFFE5E7EB)),
//         borderRadius: BorderRadius.circular(12),
//       ),
//       padding: EdgeInsets.all(r.getSpacing(12)),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             padding: EdgeInsets.all(r.getSpacing(10)),
//             decoration: BoxDecoration(
//               color: iconBg,
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: Icon(
//               icon,
//               color: const Color(0xFF2563EB),
//               size: r.getIconSize(22),
//             ),
//           ),
//           SizedBox(width: r.getSpacing(12)),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   title,
//                   style: TextStyle(
//                     fontSize: r.getFontSize(14),
//                     fontWeight: FontWeight.w800,
//                     color: const Color(0xFF1F2937),
//                   ),
//                 ),
//                 SizedBox(height: r.getSpacing(6)),
//                 Text(
//                   subtitle,
//                   style: TextStyle(
//                     fontSize: r.getFontSize(12),
//                     color: const Color(0xFF6B7280),
//                     height: 1.3,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           SizedBox(width: r.getSpacing(12)),
//           SizedBox(
//             height: 34,
//             child: ElevatedButton(
//               onPressed: onTap,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFF2563EB),
//                 elevation: 0,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(6),
//                 ),
//                 padding: EdgeInsets.symmetric(horizontal: r.getSpacing(12)),
//               ),
//               child: Text(
//                 cta,
//                 style: TextStyle(
//                   fontSize: r.getFontSize(11.5),
//                   fontWeight: FontWeight.w700,
//                   color: Colors.white,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _SectionHeader extends StatelessWidget {
//   final String title;
//   const _SectionHeader({Key? key, required this.title}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);
//     return Row(
//       children: [
//         Container(
//           width: 42,
//           height: 42,
//           decoration: BoxDecoration(
//             color: const Color(0xFFEFF6FF),
//             borderRadius: BorderRadius.circular(10),
//           ),
//           child: Icon(
//             Icons.grid_view_rounded,
//             color: const Color(0xFF2563EB),
//             size: r.getIconSize(22),
//           ),
//         ),
//         SizedBox(width: r.getSpacing(12)),
//         Text(
//           title,
//           style: TextStyle(
//             fontSize: r.getFontSize(16),
//             fontWeight: FontWeight.w800,
//             color: const Color(0xFF1F2937),
//           ),
//         ),
//       ],
//     );
//   }
// }
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/views/project/modular_units_page.dart';
import 'package:vertical_living/views/project/order_material.dart';
import 'package:vertical_living/views/project/technical_consultation_page.dart';
import 'package:vertical_living/views/project/transaction_page.dart';
import 'package:vertical_living/services/payment/payment_apis.dart';
import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
import 'package:vertical_living/widgets/staff_assignment_widget.dart';
import 'package:vertical_living/widgets/stage_guideline_widget.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/services/staff/staff assignment service.dart';
import '../client/client_quotes_page.dart';
import '../client/consent_form.dart';
import 'package:vertical_living/views/schedule/schedule_page.dart';

// ─── UI tokens (mirrors SampleDesignFilesPage) ────────────────────────────────
const _gradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF5B89FF), Color(0xFFA4B9FF)],
);
const _accentBlue = Color(0xFF5B89FF);
const _textPrimary = Color(0xFF343D49);
const _textSecond = Color(0xFF64748B);
const _textMuted = Color(0xFF94A3B8);
const _bgCard = Color(0xFFF8FAFF);
const _bgItem = Color(0xFFF1F5FF);
const _borderColor = Color(0xFF5B89FF);
// ─────────────────────────────────────────────────────────────────────────────

class PaymentPage extends StatefulWidget {
  final Project project;
  final Organization organization;
  final UserRole userRole;
  final DateTime? initialStartedOn;
  final DateTime? initialDeadline;
  final VoidCallback? onShare;
  final VoidCallback? onMarkComplete;
  final VoidCallback? onResetStage;
  final VoidCallback? onGoToConsent;

  const PaymentPage({
    Key? key,
    required this.project,
    required this.organization,
    required this.userRole,
    this.initialStartedOn,
    this.initialDeadline,
    this.onShare,
    this.onMarkComplete,
    this.onResetStage,
    this.onGoToConsent,
  }) : super(key: key);

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  late DateTime _startedOn;
  late DateTime _deadline;
  Timer? _ticker;

  Map<String, dynamic>? paymentData;
  bool loading = true;
  String? error;
  String? _stageId;

  String? _assignedStaffId;
  String? _assignedStaffName;
  Map<String, dynamic>? _stageInfo;
  bool _loadingStageInfo = true;
  bool _submittingComplete = false;
  bool completedBeforeDeadline = false;

  @override
  void initState() {
    super.initState();
    _startedOn = widget.initialStartedOn ?? DateTime.now();
    _deadline =
        widget.initialDeadline ?? DateTime.now().add(const Duration(days: 15));
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    _loadStageInfo();
    _loadAssignedStaff();
    _fetchPaymentDetails();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  // ── Loaders ───────────────────────────────────────────────────────────────

  Future<void> _loadStageInfo() async {
    setState(() => _loadingStageInfo = true);
    try {
      final data = await PaymentConfirmationService.getPaymentConfirmation(
        widget.project.id,
      );
      if (mounted) {
        setState(() {
          _stageInfo = data;
          _loadingStageInfo = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingStageInfo = false);
    }
  }

  Future<void> _fetchPaymentDetails() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final data = await PaymentConfirmationService.getPaymentConfirmation(
        widget.project.id,
      );
      final timer = data['timer'] as Map<String, dynamic>?;

      final deadline = timer?['deadLine'] != null
          ? DateTime.tryParse(timer!['deadLine'])
          : null;
      final completedAt = timer?['completedAt'] != null
          ? DateTime.tryParse(timer!['completedAt'])
          : null;

      setState(() {
        paymentData = data;
        _stageInfo = data;
        _stageId = data['_id'];
        if (timer != null) {
          if (timer['startedAt'] != null) {
            _startedOn = DateTime.parse(timer['startedAt']);
          }
          if (timer['deadLine'] != null) {
            _deadline = DateTime.parse(timer['deadLine']);
          }
        }
        if (deadline != null && completedAt != null) {
          completedBeforeDeadline = completedAt.isBefore(deadline);
        }

        final assignedTo = data['assignedTo'] as Map<String, dynamic>?;
        if (assignedTo != null) {
          _assignedStaffId = assignedTo['_id']?.toString();
          _assignedStaffName = assignedTo['staffName']?.toString();
        }
        loading = false;
      });
    } catch (e) {
      String msg = 'Failed to load payment data';
      if (e.toString().contains('previous stage is not completed')) {
        msg =
            'Technical Consultation stage is not completed yet. Please complete it first.';
      } else if (e.toString().contains('Cannot proceed')) {
        msg =
            'Cannot access payment stage. Complete Technical Consultation stage first.';
      }
      setState(() {
        error = msg;
        loading = false;
      });
    }
  }

  Future<void> _loadAssignedStaff() async {
    try {
      final service = StaffAssignmentService();
      final assignment = await service.getStageAssignment(
        projectId: widget.project.id,
        stageName: 'PaymentConfirmationModel',
      );
      if (assignment != null && mounted) {
        setState(() {
          _assignedStaffId = assignment['staffId'];
          _assignedStaffName = assignment['staffName'];
        });
      }
    } catch (_) {}
  }

  // ── Edit deadline ─────────────────────────────────────────────────────────

  Future<void> _editDeadline() async {
    if (_stageId == null) {
      ToastHelper.showError('Stage ID not available. Please refresh.');
      return;
    }

    final timer = _stageInfo?['timer'] as Map<String, dynamic>?;
    final currentDeadline = timer?['deadLine'] != null
        ? DateTime.parse(timer!['deadLine'])
        : DateTime.now().add(const Duration(days: 15));
    final now = DateTime.now();
    DateTime sel = currentDeadline.isBefore(now) ? now : currentDeadline;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        titlePadding: EdgeInsets.zero,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            gradient: _gradient,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Edit Deadline',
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
        content: StatefulBuilder(
          builder: (context, ss) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _bgItem,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Current: ${DateFormat('dd MMM yyyy, hh:mm a').format(currentDeadline)}',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    color: _textSecond,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Selected: ${DateFormat('dd MMM yyyy, hh:mm a').format(sel)}',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  color: _textPrimary,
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
                    gradient: _gradient,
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
              style: TextStyle(fontFamily: 'Poppins', color: _textSecond),
            ),
          ),
          GestureDetector(
            onTap: () async {
              Navigator.pop(ctx);
              try {
                await PaymentConfirmationService.updateDeadline(
                  widget.project.id,
                  _stageId!,
                  sel.toIso8601String(),
                );
                ToastHelper.showSuccess('Deadline updated');
                await _fetchPaymentDetails();
              } catch (e) {
                String msg = 'Failed to update deadline';
                if (e.toString().contains('already completed')) {
                  msg = 'Cannot update: Stage is already completed.';
                }
                ToastHelper.showError(msg);
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: const BoxDecoration(
                gradient: _gradient,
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

  // ── Mark complete ─────────────────────────────────────────────────────────

  Future<void> _markComplete() async {
    if (_submittingComplete) return;
    setState(() => _submittingComplete = true);
    try {
      final response = await PaymentConfirmationService.markCompleted(
        projectId: widget.project.id,
      );
      if (response.success) {
        ToastHelper.showSuccess('Payment stage marked as complete');

        // Fire bloc event but don't await it
        context.read<ProjectStageBloc>().add(
          CompleteStage(widget.project.id, 6),
        );

        // Navigate immediately without waiting for bloc
        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => OrderMaterialPage(
                project: widget.project,
                organization: widget.organization,
                userRole: widget.userRole,
                paymentCompleted: true,
              ),
            ),
          );
        }
      } else {
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      ToastHelper.showError('Failed to mark as complete: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _submittingComplete = false);
    }
  }
  // ── Guidelines ────────────────────────────────────────────────────────────

  void _showGuidelinesDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Stage Guidelines',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w500,
            fontSize: 16,
            color: _textPrimary,
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: StageGuidelineWidget(
            organizationId: widget.organization.id,
            stageName: 'technicalconsultantpaymentconfirmation',
            onGuidelinesUpdated: () {},
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Close',
              style: TextStyle(fontFamily: 'Poppins', color: _textSecond),
            ),
          ),
        ],
      ),
    );
  }

  // ── Navigation helpers ────────────────────────────────────────────────────

  void _goToConsent() => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) =>
          ClientConsentPage(project: widget.project, userRole: widget.userRole),
    ),
  );

  void _goToSchedule() => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => ScheduleApprovalPage(
        project: widget.project,
        userRole: widget.userRole,
      ),
    ),
  );

  void _goToPaymentTxn() => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => PaymentTransactionPage(
        project: widget.project,
        userRole: widget.userRole,
      ),
    ),
  );

  void _goToClientQuotes() => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) =>
          ClientQuotesPage(project: widget.project, userRole: widget.userRole),
    ),
  );

  // ═══════════════════════════════════════════════════════════════════════════
  //  BUILD
  // ═══════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
      builder: (context, state) {
        bool isCompleted = false;
        if (state is ProjectStageLoaded) {
          isCompleted = state.stageState.materialArrivalCompleted;
        }

        return Scaffold(
          backgroundColor: _bgItem,

          // ── AppBar ──────────────────────────────────────────────────────
          appBar: AppBar(
            backgroundColor: _bgItem,
            elevation: 0,
            leading: Builder(
              builder: (ctx) => IconButton(
                icon: const Icon(Icons.menu, color: _textSecond),
                onPressed: () => Scaffold.of(ctx).openDrawer(),
              ),
            ),
            titleSpacing: 0,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Payment Confirmation',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: responsive.getFontSize(17),
                    fontWeight: FontWeight.w500,
                    color: _textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        gradient: _gradient,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    ShaderMask(
                      shaderCallback: (b) => _gradient.createShader(b),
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
                  onTap: _showGuidelinesDialog,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _bgItem,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _borderColor.withOpacity(0.25),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        ShaderMask(
                          shaderCallback: (b) => _gradient.createShader(b),
                          child: const Icon(
                            Icons.lightbulb_outline,
                            size: 15,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 5),
                        ShaderMask(
                          shaderCallback: (b) => _gradient.createShader(b),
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

          // ── Bottom bar — Mark as Complete ───────────────────────────────
          bottomNavigationBar: Padding(
            padding: const EdgeInsets.all(16),
            child: GestureDetector(
              onTap: _submittingComplete ? null : _markComplete,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: isCompleted
                      ? const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xFF3D6ADB),
                            Color(0xFF7A96E8),
                            Color(0xFF8FA8F0),
                          ],
                          stops: [0.0, 0.5, 1.0],
                        )
                      : const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xFF5887FF),
                            Color(0xFFA0B6FF),
                            Color(0xFFA4B9FF),
                          ],
                          stops: [0.0, 0.5, 1.0],
                        ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF5887FF).withOpacity(0.30),
                      blurRadius: 18,
                      spreadRadius: 1,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Center(
                  child: _submittingComplete
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              isCompleted ? Icons.check_circle : Icons.done,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              isCompleted ? 'Completed' : 'Mark as Complete',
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
            ),
          ),

          // ── Body ─────────────────────────────────────────────────────────
          body: SafeArea(
            child: loading
                ? const Center(
                    child: CircularProgressIndicator(color: _accentBlue),
                  )
                : error != null
                ? RefreshIndicator(
                    color: _accentBlue,
                    onRefresh: _fetchPaymentDetails,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: SizedBox(
                        height: MediaQuery.of(context).size.height - 200,
                        child: _buildErrorBox(responsive),
                      ),
                    ),
                  )
                : RefreshIndicator(
                    color: _accentBlue,
                    onRefresh: () async {
                      await Future.wait([
                        _loadStageInfo(),
                        _fetchPaymentDetails(),
                      ]);
                    },
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.all(responsive.getSpacing(16)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Stage Progress Card
                          _buildStageProgressCard(responsive),
                          SizedBox(height: responsive.getSpacing(16)),

                          // Staff
                          StaffAssignmentWidget(
                            project: widget.project,
                            organization: widget.organization,
                            userRole: widget.userRole,
                            stageName: 'PaymentConfirmationModel',
                            assignedStaffId: _assignedStaffId,
                            assignedStaffName: _assignedStaffName,
                            onStaffAssigned: (id, name) {
                              setState(() {
                                _assignedStaffId = id;
                                _assignedStaffName = name;
                              });
                            },
                          ),
                          SizedBox(height: responsive.getSpacing(16)),

                          // Total Amount card
                          _buildAmountCard(responsive),
                          SizedBox(height: responsive.getSpacing(16)),

                          // Feature cards section
                          _buildFeatureCardsSection(responsive),

                          const SizedBox(height: 80),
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
  //  STAGE PROGRESS CARD  (mirrors SampleDesignFilesPage)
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

    String fmt(DateTime? d) =>
        d == null ? 'Not set' : DateFormat('dd MMM yyyy').format(d);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF5B89FF), Color(0xFFA2B8FF), Color(0xFFA4B9FF)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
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

          // Progress line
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

          // Labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _stageLabel('Started', fmt(startedAt), r),
              _stageLabel('Completed', fmt(completedAt), r),
              _stageLabel('Deadline', fmt(deadline), r),
            ],
          ),

          const SizedBox(height: 14),

          // Info boxes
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

  DateTime _parseSafe(String s) {
    final p = DateTime.parse(s);
    if (!s.endsWith('Z') && !s.contains('+')) return p;
    return p.toLocal();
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

  String _calcDays(DateTime? start, DateTime? end) {
    if (start == null) return '0 days';
    return '${(end ?? DateTime.now()).difference(start).inDays} days';
  }

  // ── Total Amount Card ─────────────────────────────────────────────────────

  Widget _buildAmountCard(ResponsiveHelper r) {
    final amount = paymentData?['totalAmount'] ?? 0;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: _gradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Icon(
                Icons.account_balance_wallet,
                color: Colors.white,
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
                  'Total Payment Amount',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(13),
                    fontWeight: FontWeight.w600,
                    color: _textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                ShaderMask(
                  shaderCallback: (b) => _gradient.createShader(b),
                  child: Text(
                    '₹ ${amount.toString()}',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(22),
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Feature Cards Section ─────────────────────────────────────────────────

  Widget _buildFeatureCardsSection(ResponsiveHelper r) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(r.getSpacing(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: _gradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Center(
                  child: Icon(
                    Icons.grid_view_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Quick Actions',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(14),
                  fontWeight: FontWeight.w600,
                  color: _textPrimary,
                ),
              ),
            ],
          ),

          SizedBox(height: r.getSpacing(14)),

          // Cards
          _buildFeatureCard(
            r,
            icon: Icons.description_outlined,
            title: 'Consent Form',
            subtitle: 'Review and accept client consent agreements.',
            onTap: _goToConsent,
          ),
          SizedBox(height: r.getSpacing(10)),
          _buildFeatureCard(
            r,
            icon: Icons.date_range_rounded,
            title: 'Schedule Approval',
            subtitle: 'Manage milestone approvals from client & MD.',
            onTap: _goToSchedule,
          ),
          SizedBox(height: r.getSpacing(10)),
          _buildFeatureCard(
            r,
            icon: Icons.credit_card_outlined,
            title: 'Payment Transaction',
            subtitle: 'Track actual payment gateway transactions.',
            onTap: _goToPaymentTxn,
          ),
          SizedBox(height: r.getSpacing(10)),
          _buildFeatureCard(
            r,
            icon: Icons.article_outlined,
            title: 'Client Quotes',
            subtitle: 'Get the quotation approved by the client.',
            onTap: _goToClientQuotes,
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard(
    ResponsiveHelper r, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _bgItem,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _borderColor.withOpacity(0.15)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: _gradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Icon(icon, color: Colors.white, size: r.getIconSize(18)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(13),
                      fontWeight: FontWeight.w600,
                      color: _textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(11),
                      color: _textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 14, color: _textMuted),
          ],
        ),
      ),
    );
  }

  // ── Error box ─────────────────────────────────────────────────────────────

  Widget _buildErrorBox(ResponsiveHelper r) {
    return Center(
      child: Container(
        margin: EdgeInsets.all(r.getSpacing(16)),
        padding: EdgeInsets.all(r.getSpacing(16)),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF0F0),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFFFCDD2)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: const Color(0xFFDC2626),
              size: r.getIconSize(24),
            ),
            SizedBox(width: r.getSpacing(12)),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Unable to Load',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(14),
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFDC2626),
                    ),
                  ),
                  SizedBox(height: r.getSpacing(4)),
                  Text(
                    error ?? 'An error occurred',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(12),
                      color: _textSecond,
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
