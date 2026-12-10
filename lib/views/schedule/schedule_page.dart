// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/models/project.dart';
// import 'package:vertical_living/models/user_role.dart';

// import '../../services/payment/payment_apis.dart';

// class ScheduleApprovalPage extends StatefulWidget {
//   final Project? project;
//   final UserRole? userRole;

//   const ScheduleApprovalPage({Key? key, this.project, this.userRole}) : super(key: key);

//   @override
//   State<ScheduleApprovalPage> createState() => _ScheduleApprovalPageState();
// }

// class _ScheduleApprovalPageState extends State<ScheduleApprovalPage> {
//   Map<String, dynamic>? _scheduleData;
//   bool _loading = false;
//   final _clientNotesController = TextEditingController();
//   final _mdNotesController = TextEditingController();

//   @override
//   void initState() {
//     super.initState();
//     _checkAuthAndLoadData();
//   }

//   @override
//   void dispose() {
//     _clientNotesController.dispose();
//     _mdNotesController.dispose();
//     super.dispose();
//   }

//   void _checkAuthAndLoadData() {
//     if (!_isAuthenticated()) {
//       ToastHelper.showError('Access denied. Please login.');
//       Navigator.pop(context);
//       return;
//     }
//     _loadScheduleData();
//   }

//   bool _isAuthenticated() {
//     return widget.userRole != null && widget.project != null;
//   }

//   bool _canAccessSchedule() {
//     if (widget.userRole == null) return false;
//     return widget.userRole == UserRole.owner ||
//            widget.userRole == UserRole.cto ||
//            widget.userRole == UserRole.staff ||
//            widget.userRole == UserRole.client;
//   }

//   bool _canUpdateDueDate() {
//     if (widget.userRole == null) return false;
//     return widget.userRole == UserRole.owner ||
//            widget.userRole == UserRole.cto ||
//            widget.userRole == UserRole.staff;
//   }

//   bool _canUpdateClientApproval() {
//     if (widget.userRole == null) return false;
//     return widget.userRole == UserRole.owner || widget.userRole == UserRole.client;
//   }

//   bool _canUpdateMdApproval() {
//     if (widget.userRole == null) return false;
//     return widget.userRole == UserRole.owner ||
//            widget.userRole == UserRole.cto ||
//            widget.userRole == UserRole.staff;
//   }

//   Future<void> _loadScheduleData() async {
//     if (!_canAccessSchedule()) {
//       ToastHelper.showError('You do not have permission to view this page');
//       return;
//     }

//     setState(() => _loading = true);
//     try {
//       final data = await PaymentConfirmationService.getPaymentSchedule(widget.project!.id);
//       setState(() {
//         _scheduleData = data;
//         _clientNotesController.text = data['clientNotes'] ?? '';
//         _mdNotesController.text = data['mdNotes'] ?? '';
//         _loading = false;
//       });
//     } catch (e) {
//       setState(() => _loading = false);
//       ToastHelper.showError('Failed to load schedule data');
//     }
//   }

//   Future<void> _updateDueDate() async {

//     if (!_canUpdateDueDate()) {
//       ToastHelper.showError('You do not have permission to update due date');
//       return;
//     }

//     final selectedDate = await showDatePicker(
//       context: context,
//       initialDate: DateTime.now(),
//       firstDate: DateTime.now(),
//       lastDate: DateTime.now().add(const Duration(days: 365)),
//     );

//     if (selectedDate != null) {

//       setState(() => _loading = true);
//       try {
//         await PaymentConfirmationService.updateDueDate(
//           widget.project!.id,
//           selectedDate.toIso8601String()
//         );

//         ToastHelper.showSuccess('Due date updated successfully');
//         await _loadScheduleData();
//       } catch (e) {

//         setState(() => _loading = false);
//         String errorMessage = 'Failed to update due date';
//         if (e.toString().contains('permission')) {
//           errorMessage = 'You do not have permission to update due date';
//         } else if (e.toString().contains('not found')) {
//           errorMessage = 'Schedule not found';
//         }
//         ToastHelper.showError(errorMessage);
//       }
//     }
//   }

//   Future<void> _updateClientApproval(String status) async {
//     if (!_canUpdateClientApproval()) {
//       ToastHelper.showError('You do not have permission to update client approval');
//       return;
//     }

//     setState(() => _loading = true);
//     try {
//       await PaymentConfirmationService.updateClientApprovalStatus(widget.project!.id, status);
//       ToastHelper.showSuccess('Client approval status updated');
//       await _loadScheduleData();
//     } catch (e) {
//       setState(() => _loading = false);
//       ToastHelper.showError('Failed to update client approval status');
//     }
//   }

//   Future<void> _updateClientNotes() async {
//     if (!_canUpdateClientApproval()) {
//       ToastHelper.showError('You do not have permission to update client notes');
//       return;
//     }

//     setState(() => _loading = true);
//     try {
//       await PaymentConfirmationService.updateClientNotes(
//         widget.project!.id,
//         _clientNotesController.text
//       );
//       ToastHelper.showSuccess('Client notes updated successfully');
//       await _loadScheduleData();
//     } catch (e) {
//       setState(() => _loading = false);
//       ToastHelper.showError('Failed to update client notes');
//     }
//   }

//   Future<void> _updateMdApproval(String status) async {
//     if (!_canUpdateMdApproval()) {
//       ToastHelper.showError('You do not have permission to update MD approval');
//       return;
//     }

//     if (_mdNotesController.text.trim().isEmpty) {
//       ToastHelper.showError('Notes are required for MD approval');
//       return;
//     }

//     setState(() => _loading = true);
//     try {
//       await PaymentConfirmationService.updateMdApprovalStatus(widget.project!.id, status);
//       await PaymentConfirmationService.updateMdNotes(widget.project!.id, _mdNotesController.text);
//       ToastHelper.showSuccess('MD approval status updated');
//       await _loadScheduleData();
//     } catch (e) {
//       setState(() => _loading = false);
//       ToastHelper.showError('Failed to update MD approval status');
//     }
//   }

//   Future<void> _updateMdNotes() async {
//     if (!_canUpdateMdApproval()) {
//       ToastHelper.showError('You do not have permission to update MD notes');
//       return;
//     }

//     if (_mdNotesController.text.trim().isEmpty) {
//       ToastHelper.showError('Notes are required');
//       return;
//     }

//     setState(() => _loading = true);
//     try {
//       await PaymentConfirmationService.updateMdNotes(widget.project!.id, _mdNotesController.text);
//       ToastHelper.showSuccess('MD notes updated successfully');
//       await _loadScheduleData();
//     } catch (e) {
//       setState(() => _loading = false);
//       ToastHelper.showError('Failed to update MD notes');
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);

//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F7FA),
//       appBar: AppBar(
//         backgroundColor: Colors.white,
//         elevation: 1,
//         title: Text(
//           'Schedule Approval',
//           style: TextStyle(
//             fontSize: r.getFontSize(18),
//             fontWeight: FontWeight.w700,
//             color: const Color(0xFF1F2937),
//           ),
//         ),
//         actions: [
//           IconButton(
//             onPressed: _loadScheduleData,
//             icon: Icon(Icons.refresh, color: const Color(0xFF2563EB)),
//             tooltip: 'Refresh',
//           ),
//         ],
//       ),
//       body: _loading
//           ? const Center(child: CircularProgressIndicator())
//           : SingleChildScrollView(
//               padding: EdgeInsets.all(r.getSpacing(16)),
//               child: Column(
//                 children: [
//                   _buildDueDateSection(r),
//                   SizedBox(height: r.getSpacing(16)),
//                   _buildClientApprovalSection(r),
//                   SizedBox(height: r.getSpacing(16)),
//                   _buildMdApprovalSection(r),
//                 ],
//               ),
//             ),
//     );
//   }

//   Widget _buildDueDateSection(ResponsiveHelper r) {
//     final dueDate = _scheduleData?['dueDate'];

//     return Card(
//       child: Padding(
//         padding: EdgeInsets.all(r.getSpacing(16)),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   'Payment Due Date',
//                   style: TextStyle(
//                     fontSize: r.getFontSize(16),
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//                 if (_canUpdateDueDate())
//                   IconButton(
//                     onPressed: _updateDueDate,
//                     icon: Icon(Icons.edit, size: r.getIconSize(20)),
//                     tooltip: 'Edit Due Date',
//                   ),
//               ],
//             ),
//             SizedBox(height: r.getSpacing(8)),
//             Text(
//               dueDate != null
//                 ? DateFormat('dd MMM yyyy').format(DateTime.parse(dueDate))
//                 : 'Not set',
//               style: TextStyle(fontSize: r.getFontSize(14)),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildClientApprovalSection(ResponsiveHelper r) {
//     final status = _scheduleData?['clientApprovalStatus'] ?? 'pending';
//     final approvedAt = _scheduleData?['clientApprovedAt'];

//     return Card(
//       child: Padding(
//         padding: EdgeInsets.all(r.getSpacing(16)),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'Client Approval',
//               style: TextStyle(
//                 fontSize: r.getFontSize(16),
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//             SizedBox(height: r.getSpacing(12)),
//             Row(
//               children: [
//                 Text('Status: ', style: TextStyle(fontSize: r.getFontSize(14))),
//                 if (_canUpdateClientApproval()) ...[
//                   _buildStatusChip(r, 'pending', status == 'pending', () => _updateClientApproval('pending')),
//                   SizedBox(width: r.getSpacing(8)),
//                   _buildStatusChip(r, 'approved', status == 'approved', () => _updateClientApproval('approved')),
//                   SizedBox(width: r.getSpacing(8)),
//                   _buildStatusChip(r, 'rejected', status == 'rejected', () => _updateClientApproval('rejected')),
//                 ] else ...[
//                   Text(status, style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w600)),
//                 ],
//               ],
//             ),
//             if (approvedAt != null) ...[
//               SizedBox(height: r.getSpacing(8)),
//               Text(
//                 'Approved on: ${DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.parse(approvedAt))}',
//                 style: TextStyle(fontSize: r.getFontSize(12), color: Colors.grey[600]),
//               ),
//             ],
//             SizedBox(height: r.getSpacing(12)),
//             TextField(
//               controller: _clientNotesController,
//               decoration: const InputDecoration(
//                 labelText: 'Client Notes',
//                 border: OutlineInputBorder(),
//               ),
//               maxLines: 3,
//               enabled: _canUpdateClientApproval(),
//             ),
//             if (_canUpdateClientApproval()) ...[
//               SizedBox(height: r.getSpacing(8)),
//               ElevatedButton(
//                 onPressed: _updateClientNotes,
//                 child: const Text('Save Notes'),
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildMdApprovalSection(ResponsiveHelper r) {
//     final status = _scheduleData?['mdApprovalStatus'] ?? 'pending';
//     final approvedAt = _scheduleData?['mdApprovedAt'];

//     return Card(
//       child: Padding(
//         padding: EdgeInsets.all(r.getSpacing(16)),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'MD Approval',
//               style: TextStyle(
//                 fontSize: r.getFontSize(16),
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//             SizedBox(height: r.getSpacing(12)),
//             Row(
//               children: [
//                 Text('Status: ', style: TextStyle(fontSize: r.getFontSize(14))),
//                 if (_canUpdateMdApproval()) ...[
//                   _buildStatusChip(r, 'pending', status == 'pending', () => _updateMdApproval('pending')),
//                   SizedBox(width: r.getSpacing(8)),
//                   _buildStatusChip(r, 'approved', status == 'approved', () => _updateMdApproval('approved')),
//                   SizedBox(width: r.getSpacing(8)),
//                   _buildStatusChip(r, 'rejected', status == 'rejected', () => _updateMdApproval('rejected')),
//                 ] else ...[
//                   Text(status, style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w600)),
//                 ],
//               ],
//             ),
//             if (approvedAt != null) ...[
//               SizedBox(height: r.getSpacing(8)),
//               Text(
//                 'Approved on: ${DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.parse(approvedAt))}',
//                 style: TextStyle(fontSize: r.getFontSize(12), color: Colors.grey[600]),
//               ),
//             ],
//             SizedBox(height: r.getSpacing(12)),
//             TextField(
//               controller: _mdNotesController,
//               decoration: const InputDecoration(
//                 labelText: 'MD Notes',
//                 border: OutlineInputBorder(),
//               ),
//               maxLines: 3,
//               enabled: _canUpdateMdApproval(),
//             ),
//             if (_canUpdateMdApproval()) ...[
//               SizedBox(height: r.getSpacing(8)),
//               ElevatedButton(
//                 onPressed: _updateMdNotes,
//                 child: const Text('Save Details'),
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildStatusChip(ResponsiveHelper r, String label, bool isSelected, VoidCallback onTap) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: EdgeInsets.symmetric(
//           horizontal: r.getSpacing(12),
//           vertical: r.getSpacing(6),
//         ),
//         decoration: BoxDecoration(
//           color: isSelected ? const Color(0xFF2563EB) : Colors.grey[200],
//           borderRadius: BorderRadius.circular(16),
//         ),
//         child: Text(
//           label,
//           style: TextStyle(
//             fontSize: r.getFontSize(12),
//             color: isSelected ? Colors.white : Colors.black87,
//             fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
//           ),
//         ),
//       ),
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/models/project.dart';
// import 'package:vertical_living/models/user_role.dart';

// import '../../services/payment/payment_apis.dart';

// // ─── UI tokens (mirrors SampleDesignFilesPage) ────────────────────────────────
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

// class ScheduleApprovalPage extends StatefulWidget {
//   final Project? project;
//   final UserRole? userRole;

//   const ScheduleApprovalPage({Key? key, this.project, this.userRole})
//     : super(key: key);

//   @override
//   State<ScheduleApprovalPage> createState() => _ScheduleApprovalPageState();
// }

// class _ScheduleApprovalPageState extends State<ScheduleApprovalPage> {
//   Map<String, dynamic>? _scheduleData;
//   bool _loading = false;
//   final _clientNotesController = TextEditingController();
//   final _mdNotesController = TextEditingController();

//   @override
//   void initState() {
//     super.initState();
//     _checkAuthAndLoadData();
//   }

//   @override
//   void dispose() {
//     _clientNotesController.dispose();
//     _mdNotesController.dispose();
//     super.dispose();
//   }

//   // ── Auth & permissions ────────────────────────────────────────────────────

//   void _checkAuthAndLoadData() {
//     if (!_isAuthenticated()) {
//       ToastHelper.showError('Access denied. Please login.');
//       Navigator.pop(context);
//       return;
//     }
//     _loadScheduleData();
//   }

//   bool _isAuthenticated() => widget.userRole != null && widget.project != null;

//   bool _canAccessSchedule() {
//     if (widget.userRole == null) return false;
//     return widget.userRole == UserRole.owner ||
//         widget.userRole == UserRole.cto ||
//         widget.userRole == UserRole.staff ||
//         widget.userRole == UserRole.client;
//   }

//   bool _canUpdateDueDate() {
//     if (widget.userRole == null) return false;
//     return widget.userRole == UserRole.owner ||
//         widget.userRole == UserRole.cto ||
//         widget.userRole == UserRole.staff;
//   }

//   bool _canUpdateClientApproval() {
//     if (widget.userRole == null) return false;
//     return widget.userRole == UserRole.owner ||
//         widget.userRole == UserRole.client;
//   }

//   bool _canUpdateMdApproval() {
//     if (widget.userRole == null) return false;
//     return widget.userRole == UserRole.owner ||
//         widget.userRole == UserRole.cto ||
//         widget.userRole == UserRole.staff;
//   }

//   // ── Loaders ───────────────────────────────────────────────────────────────

//   Future<void> _loadScheduleData() async {
//     if (!_canAccessSchedule()) {
//       ToastHelper.showError('You do not have permission to view this page');
//       return;
//     }
//     setState(() => _loading = true);
//     try {
//       final data = await PaymentConfirmationService.getPaymentSchedule(
//         widget.project!.id,
//       );
//       setState(() {
//         _scheduleData = data;
//         _clientNotesController.text = data['clientNotes'] ?? '';
//         _mdNotesController.text = data['mdNotes'] ?? '';
//         _loading = false;
//       });
//     } catch (_) {
//       setState(() => _loading = false);
//       ToastHelper.showError('Failed to load schedule data');
//     }
//   }

//   // ── Actions ───────────────────────────────────────────────────────────────

//   Future<void> _updateDueDate() async {
//     if (!_canUpdateDueDate()) {
//       ToastHelper.showError('You do not have permission to update due date');
//       return;
//     }
//     final selected = await showDatePicker(
//       context: context,
//       initialDate: DateTime.now(),
//       firstDate: DateTime.now(),
//       lastDate: DateTime.now().add(const Duration(days: 365)),
//     );
//     if (selected == null) return;
//     setState(() => _loading = true);
//     try {
//       await PaymentConfirmationService.updateDueDate(
//         widget.project!.id,
//         selected.toIso8601String(),
//       );
//       ToastHelper.showSuccess('Due date updated successfully');
//       await _loadScheduleData();
//     } catch (e) {
//       setState(() => _loading = false);
//       String msg = 'Failed to update due date';
//       if (e.toString().contains('permission')) msg = 'Permission denied';
//       if (e.toString().contains('not found')) msg = 'Schedule not found';
//       ToastHelper.showError(msg);
//     }
//   }

//   Future<void> _updateClientApproval(String status) async {
//     if (!_canUpdateClientApproval()) {
//       ToastHelper.showError('Permission denied');
//       return;
//     }
//     setState(() => _loading = true);
//     try {
//       await PaymentConfirmationService.updateClientApprovalStatus(
//         widget.project!.id,
//         status,
//       );
//       ToastHelper.showSuccess('Client approval status updated');
//       await _loadScheduleData();
//     } catch (_) {
//       setState(() => _loading = false);
//       ToastHelper.showError('Failed to update client approval status');
//     }
//   }

//   Future<void> _updateClientNotes() async {
//     if (!_canUpdateClientApproval()) {
//       ToastHelper.showError('Permission denied');
//       return;
//     }
//     setState(() => _loading = true);
//     try {
//       await PaymentConfirmationService.updateClientNotes(
//         widget.project!.id,
//         _clientNotesController.text,
//       );
//       ToastHelper.showSuccess('Client notes updated');
//       await _loadScheduleData();
//     } catch (_) {
//       setState(() => _loading = false);
//       ToastHelper.showError('Failed to update client notes');
//     }
//   }

//   Future<void> _updateMdApproval(String status) async {
//     if (!_canUpdateMdApproval()) {
//       ToastHelper.showError('Permission denied');
//       return;
//     }

//     // ✅ NO notes validation here — just update status freely
//     setState(() {
//       _scheduleData?['mdApprovalStatus'] = status;
//       _loading = true;
//     });

//     try {
//       await PaymentConfirmationService.updateMdApprovalStatus(
//         widget.project!.id,
//         status,
//       );
//       ToastHelper.showSuccess('MD approval status updated');
//     } catch (e) {
//       print(e);
//       await _loadScheduleData();
//       ToastHelper.showError('Failed to update MD approval status');
//     } finally {
//       setState(() => _loading = false);
//     }
//   }

//   Future<void> _updateMdNotes() async {
//     if (!_canUpdateMdApproval()) {
//       ToastHelper.showError('Permission denied');
//       return;
//     }
//     if (_mdNotesController.text.trim().isEmpty) {
//       ToastHelper.showError('Notes are required');
//       return;
//     }
//     setState(() => _loading = true);
//     try {
//       await PaymentConfirmationService.updateMdNotes(
//         widget.project!.id,
//         _mdNotesController.text,
//       );
//       ToastHelper.showSuccess('MD notes updated');
//       await _loadScheduleData();
//     } catch (_) {
//       setState(() => _loading = false);
//       ToastHelper.showError('Failed to update MD notes');
//     }
//   }

//   // ═══════════════════════════════════════════════════════════════════════════
//   //  BUILD
//   // ═══════════════════════════════════════════════════════════════════════════

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);

//     return Scaffold(
//       backgroundColor: _bgItem,

//       // ── AppBar ─────────────────────────────────────────────────────────────
//       appBar: AppBar(
//         backgroundColor: _bgItem,
//         elevation: 0,
//         titleSpacing: 0,
//         leading: IconButton(
//           icon: const Icon(
//             Icons.arrow_back_ios_new,
//             color: _textSecond,
//             size: 18,
//           ),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'Schedule Approval',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: r.getFontSize(17),
//                 fontWeight: FontWeight.w500,
//                 color: _textPrimary,
//               ),
//             ),
//             const SizedBox(height: 2),
//             Row(
//               children: [
//                 Container(
//                   width: 6,
//                   height: 6,
//                   decoration: const BoxDecoration(
//                     gradient: _gradient,
//                     shape: BoxShape.circle,
//                   ),
//                 ),
//                 const SizedBox(width: 6),
//                 ShaderMask(
//                   shaderCallback: (b) => _gradient.createShader(b),
//                   child: Text(
//                     'Payment Stage',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: r.getFontSize(11),
//                       color: Colors.white,
//                       fontWeight: FontWeight.w400,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//         actions: [
//           Padding(
//             padding: const EdgeInsets.only(right: 12),
//             child: GestureDetector(
//               onTap: _loadScheduleData,
//               child: Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 10,
//                   vertical: 6,
//                 ),
//                 decoration: BoxDecoration(
//                   color: _bgItem,
//                   borderRadius: BorderRadius.circular(20),
//                   border: Border.all(color: _borderColor.withOpacity(0.25)),
//                 ),
//                 child: ShaderMask(
//                   shaderCallback: (b) => _gradient.createShader(b),
//                   child: const Icon(
//                     Icons.refresh,
//                     size: 18,
//                     color: Colors.white,
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),

//       // ── Body ───────────────────────────────────────────────────────────────
//       body: _loading
//           ? const Center(child: CircularProgressIndicator(color: _accentBlue))
//           : RefreshIndicator(
//               color: _accentBlue,
//               onRefresh: _loadScheduleData,
//               child: SingleChildScrollView(
//                 physics: const AlwaysScrollableScrollPhysics(),
//                 padding: EdgeInsets.all(r.getSpacing(16)),
//                 child: Column(
//                   children: [
//                     _buildDueDateCard(r),
//                     SizedBox(height: r.getSpacing(16)),
//                     _buildApprovalCard(
//                       r,
//                       title: 'Client Approval',
//                       icon: Icons.person_outline,
//                       status:
//                           _scheduleData?['clientApprovalStatus'] ?? 'pending',
//                       approvedAt: _scheduleData?['clientApprovedAt'],
//                       canUpdate: _canUpdateClientApproval(),
//                       notesController: _clientNotesController,
//                       onStatusTap: _updateClientApproval,
//                       onSaveNotes: _updateClientNotes,
//                     ),
//                     SizedBox(height: r.getSpacing(16)),
//                     _buildApprovalCard(
//                       r,
//                       title: 'MD Approval',
//                       icon: Icons.admin_panel_settings_outlined,
//                       status: _scheduleData?['mdApprovalStatus'] ?? 'pending',
//                       approvedAt: _scheduleData?['mdApprovedAt'],
//                       canUpdate: _canUpdateMdApproval(),
//                       notesController: _mdNotesController,
//                       onStatusTap: _updateMdApproval,
//                       onSaveNotes: _updateMdNotes,
//                       notesRequired: true,
//                     ),
//                     const SizedBox(height: 32),
//                   ],
//                 ),
//               ),
//             ),
//     );
//   }

//   // ── Due Date Card ─────────────────────────────────────────────────────────

//   Widget _buildDueDateCard(ResponsiveHelper r) {
//     final dueDate = _scheduleData?['dueDate'];
//     final formatted = dueDate != null
//         ? DateFormat('dd MMM yyyy').format(DateTime.parse(dueDate))
//         : 'Not set';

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
//       padding: EdgeInsets.all(r.getSpacing(16)),
//       child: Row(
//         children: [
//           Container(
//             width: 44,
//             height: 44,
//             decoration: BoxDecoration(
//               gradient: _gradient,
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: const Center(
//               child: Icon(
//                 Icons.calendar_today_outlined,
//                 color: Colors.white,
//                 size: 20,
//               ),
//             ),
//           ),
//           const SizedBox(width: 14),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'Payment Due Date',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: r.getFontSize(13),
//                     fontWeight: FontWeight.w600,
//                     color: _textPrimary,
//                   ),
//                 ),
//                 const SizedBox(height: 3),
//                 Text(
//                   formatted,
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: r.getFontSize(12),
//                     color: _textSecond,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           if (_canUpdateDueDate())
//             GestureDetector(
//               onTap: _updateDueDate,
//               child: Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 10,
//                   vertical: 6,
//                 ),
//                 decoration: BoxDecoration(
//                   gradient: _gradient,
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Row(
//                   children: [
//                     const Icon(
//                       Icons.edit_calendar_outlined,
//                       size: 13,
//                       color: Colors.white,
//                     ),
//                     const SizedBox(width: 5),
//                     Text(
//                       'Edit',
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: r.getFontSize(11),
//                         color: Colors.white,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   // ── Approval Card (shared for Client & MD) ────────────────────────────────

//   Widget _buildApprovalCard(
//     ResponsiveHelper r, {
//     required String title,
//     required IconData icon,
//     required String status,
//     required String? approvedAt,
//     required bool canUpdate,
//     required TextEditingController notesController,
//     required Future<void> Function(String) onStatusTap,
//     required Future<void> Function() onSaveNotes,
//     bool notesRequired = false,
//   }) {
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
//       padding: EdgeInsets.all(r.getSpacing(16)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // ── Header ────────────────────────────────────────────────────
//           Row(
//             children: [
//               Container(
//                 width: 36,
//                 height: 36,
//                 decoration: BoxDecoration(
//                   gradient: _gradient,
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: Center(child: Icon(icon, color: Colors.white, size: 18)),
//               ),
//               const SizedBox(width: 10),
//               Text(
//                 title,
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: r.getFontSize(14),
//                   fontWeight: FontWeight.w600,
//                   color: _textPrimary,
//                 ),
//               ),
//             ],
//           ),

//           SizedBox(height: r.getSpacing(14)),

//           // ── Current status badge ──────────────────────────────────────
//           _buildStatusBadge(r, status, approvedAt),

//           SizedBox(height: r.getSpacing(14)),

//           // ── Status chips ──────────────────────────────────────────────
//           if (canUpdate) ...[
//             Text(
//               'Update Status',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: r.getFontSize(12),
//                 fontWeight: FontWeight.w500,
//                 color: _textSecond,
//               ),
//             ),
//             SizedBox(height: r.getSpacing(8)),
//             Row(
//               children: [
//                 _statusChip(
//                   r,
//                   'pending',
//                   status == 'pending',
//                   () => onStatusTap('pending'),
//                 ),
//                 SizedBox(width: r.getSpacing(8)),
//                 _statusChip(
//                   r,
//                   'approved',
//                   status == 'approved',
//                   () => onStatusTap('approved'),
//                 ),
//                 SizedBox(width: r.getSpacing(8)),
//                 _statusChip(
//                   r,
//                   'rejected',
//                   status == 'rejected',
//                   () => onStatusTap('rejected'),
//                 ),
//               ],
//             ),
//             SizedBox(height: r.getSpacing(14)),
//           ],

//           // ── Divider ───────────────────────────────────────────────────
//           Container(height: 1, color: _borderColor.withOpacity(0.10)),

//           SizedBox(height: r.getSpacing(14)),

//           // ── Notes field ───────────────────────────────────────────────
//           Text(
//             notesRequired ? 'Notes (required)' : 'Notes',
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: r.getFontSize(12),
//               fontWeight: FontWeight.w500,
//               color: _textSecond,
//             ),
//           ),
//           SizedBox(height: r.getSpacing(8)),
//           TextField(
//             controller: notesController,
//             enabled: canUpdate,
//             maxLines: 3,
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: r.getFontSize(12),
//               color: _textPrimary,
//             ),
//             decoration: InputDecoration(
//               hintText: 'Add notes here…',
//               hintStyle: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: r.getFontSize(12),
//                 color: _textMuted,
//               ),
//               filled: true,
//               fillColor: canUpdate ? _bgItem : const Color(0xFFF8F9FB),
//               contentPadding: const EdgeInsets.all(12),
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: BorderSide.none,
//               ),
//               enabledBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: BorderSide(color: _borderColor.withOpacity(0.20)),
//               ),
//               focusedBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: BorderSide(color: _accentBlue.withOpacity(0.5)),
//               ),
//               disabledBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: BorderSide(color: _borderColor.withOpacity(0.10)),
//               ),
//             ),
//           ),

//           if (canUpdate) ...[
//             SizedBox(height: r.getSpacing(12)),
//             GestureDetector(
//               onTap: onSaveNotes,
//               child: Container(
//                 width: double.infinity,
//                 height: 44,
//                 decoration: BoxDecoration(
//                   gradient: _gradient,
//                   borderRadius: BorderRadius.circular(12),
//                   boxShadow: [
//                     BoxShadow(
//                       color: _accentBlue.withOpacity(0.25),
//                       blurRadius: 10,
//                       offset: const Offset(0, 4),
//                     ),
//                   ],
//                 ),
//                 child: Center(
//                   child: Text(
//                     'Save Notes',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: r.getFontSize(13),
//                       fontWeight: FontWeight.w600,
//                       color: Colors.white,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ],
//       ),
//     );
//   }

//   // ── Status badge ──────────────────────────────────────────────────────────

//   Widget _buildStatusBadge(
//     ResponsiveHelper r,
//     String status,
//     String? approvedAt,
//   ) {
//     Color bg;
//     Color fg;
//     IconData ic;

//     switch (status) {
//       case 'approved':
//         bg = const Color(0xFFECFDF5);
//         fg = const Color(0xFF10B981);
//         ic = Icons.check_circle_outline;
//         break;
//       case 'rejected':
//         bg = const Color(0xFFFFF0F0);
//         fg = const Color(0xFFEF4444);
//         ic = Icons.cancel_outlined;
//         break;
//       default:
//         bg = const Color(0xFFFFF7ED);
//         fg = const Color(0xFFF97316);
//         ic = Icons.hourglass_top_rounded;
//     }

//     return Container(
//       width: double.infinity,
//       padding: EdgeInsets.symmetric(
//         horizontal: r.getSpacing(12),
//         vertical: r.getSpacing(10),
//       ),
//       decoration: BoxDecoration(
//         color: bg,
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(color: fg.withOpacity(0.30)),
//       ),
//       child: Row(
//         children: [
//           Icon(ic, color: fg, size: 18),
//           const SizedBox(width: 8),
//           Text(
//             status[0].toUpperCase() + status.substring(1),
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: r.getFontSize(13),
//               fontWeight: FontWeight.w600,
//               color: fg,
//             ),
//           ),
//           if (approvedAt != null) ...[
//             const SizedBox(width: 6),
//             Expanded(
//               child: Text(
//                 '· ${DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.parse(approvedAt))}',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: r.getFontSize(10),
//                   color: fg.withOpacity(0.75),
//                 ),
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ),
//           ],
//         ],
//       ),
//     );
//   }

//   // ── Status chip ───────────────────────────────────────────────────────────

//   Widget _statusChip(
//     ResponsiveHelper r,
//     String label,
//     bool isSelected,
//     VoidCallback onTap,
//   ) {
//     Color chipColor;
//     switch (label) {
//       case 'approved':
//         chipColor = const Color(0xFF10B981);
//         break;
//       case 'rejected':
//         chipColor = const Color(0xFFEF4444);
//         break;
//       default:
//         chipColor = const Color(0xFFF97316);
//     }

//     return GestureDetector(
//       onTap: onTap,
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 150),
//         padding: EdgeInsets.symmetric(
//           horizontal: r.getSpacing(14),
//           vertical: r.getSpacing(7),
//         ),
//         decoration: BoxDecoration(
//           color: isSelected ? chipColor : _bgItem,
//           borderRadius: BorderRadius.circular(20),
//           border: Border.all(
//             color: isSelected ? chipColor : _borderColor.withOpacity(0.20),
//           ),
//         ),
//         child: Text(
//           label[0].toUpperCase() + label.substring(1),
//           style: TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: r.getFontSize(11),
//             fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
//             color: isSelected ? Colors.white : _textSecond,
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/theme/app_colors.dart';

import '../../services/payment/payment_apis.dart';

class ScheduleApprovalPage extends StatefulWidget {
  final Project? project;
  final UserRole? userRole;

  const ScheduleApprovalPage({Key? key, this.project, this.userRole})
    : super(key: key);

  @override
  State<ScheduleApprovalPage> createState() => _ScheduleApprovalPageState();
}

class _ScheduleApprovalPageState extends State<ScheduleApprovalPage> {
  Map<String, dynamic>? _scheduleData;
  bool _loading = false;
  final _clientNotesController = TextEditingController();
  final _mdNotesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _checkAuthAndLoadData();
  }

  @override
  void dispose() {
    _clientNotesController.dispose();
    _mdNotesController.dispose();
    super.dispose();
  }

  // ── Auth & permissions ────────────────────────────────────────────────────

  void _checkAuthAndLoadData() {
    if (!_isAuthenticated()) {
      ToastHelper.showError('Access denied. Please login.');
      Navigator.pop(context);
      return;
    }
    _loadScheduleData();
  }

  bool _isAuthenticated() => widget.userRole != null && widget.project != null;

  bool _canAccessSchedule() {
    if (widget.userRole == null) return false;
    return widget.userRole == UserRole.owner ||
        widget.userRole == UserRole.cto ||
        widget.userRole == UserRole.staff ||
        widget.userRole == UserRole.client;
  }

  bool _canUpdateDueDate() {
    if (widget.userRole == null) return false;
    return widget.userRole == UserRole.owner ||
        widget.userRole == UserRole.cto ||
        widget.userRole == UserRole.staff;
  }

  bool _canUpdateClientApproval() {
    if (widget.userRole == null) return false;
    return widget.userRole == UserRole.owner ||
        widget.userRole == UserRole.client;
  }

  bool _canUpdateMdApproval() {
    if (widget.userRole == null) return false;
    return widget.userRole == UserRole.owner ||
        widget.userRole == UserRole.cto ||
        widget.userRole == UserRole.staff;
  }

  // ── Loaders ───────────────────────────────────────────────────────────────

  Future<void> _loadScheduleData() async {
    if (!_canAccessSchedule()) {
      ToastHelper.showError('You do not have permission to view this page');
      return;
    }
    setState(() => _loading = true);
    try {
      final data = await PaymentConfirmationService.getPaymentSchedule(
        widget.project!.id,
      );
      setState(() {
        _scheduleData = data;
        _clientNotesController.text = data['clientNotes'] ?? '';
        _mdNotesController.text = data['mdNotes'] ?? '';
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
      ToastHelper.showError('Failed to load schedule data');
    }
  }

  // ── Actions ───────────────────────────────────────────────────────────────

  Future<void> _updateDueDate() async {
    if (!_canUpdateDueDate()) {
      ToastHelper.showError('You do not have permission to update due date');
      return;
    }
    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (selected == null) return;
    setState(() => _loading = true);
    try {
      await PaymentConfirmationService.updateDueDate(
        widget.project!.id,
        selected.toIso8601String(),
      );
      ToastHelper.showSuccess('Due date updated successfully');
      await _loadScheduleData();
    } catch (e) {
      setState(() => _loading = false);
      String msg = 'Failed to update due date';
      if (e.toString().contains('permission')) msg = 'Permission denied';
      if (e.toString().contains('not found')) msg = 'Schedule not found';
      ToastHelper.showError(msg);
    }
  }

  Future<void> _updateClientApproval(String status) async {
    if (!_canUpdateClientApproval()) {
      ToastHelper.showError('Permission denied');
      return;
    }
    setState(() => _loading = true);
    try {
      await PaymentConfirmationService.updateClientApprovalStatus(
        widget.project!.id,
        status,
      );
      ToastHelper.showSuccess('Client approval status updated');
      await _loadScheduleData();
    } catch (_) {
      setState(() => _loading = false);
      ToastHelper.showError('Failed to update client approval status');
    }
  }

  Future<void> _updateClientNotes() async {
    if (!_canUpdateClientApproval()) {
      ToastHelper.showError('Permission denied');
      return;
    }
    setState(() => _loading = true);
    try {
      await PaymentConfirmationService.updateClientNotes(
        widget.project!.id,
        _clientNotesController.text,
      );
      ToastHelper.showSuccess('Client notes updated');
      await _loadScheduleData();
    } catch (_) {
      setState(() => _loading = false);
      ToastHelper.showError('Failed to update client notes');
    }
  }

  Future<void> _updateMdApproval(String status) async {
    if (!_canUpdateMdApproval()) {
      ToastHelper.showError('Permission denied');
      return;
    }

    // ✅ NO notes validation here — just update status freely
    setState(() {
      _scheduleData?['mdApprovalStatus'] = status;
      _loading = true;
    });

    try {
      await PaymentConfirmationService.updateMdApprovalStatus(
        widget.project!.id,
        status,
      );
      ToastHelper.showSuccess('MD approval status updated');
    } catch (e) {
      print(e);
      await _loadScheduleData();
      ToastHelper.showError('Failed to update MD approval status');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _updateMdNotes() async {
    if (!_canUpdateMdApproval()) {
      ToastHelper.showError('Permission denied');
      return;
    }
    if (_mdNotesController.text.trim().isEmpty) {
      ToastHelper.showError('Notes are required');
      return;
    }
    setState(() => _loading = true);
    try {
      await PaymentConfirmationService.updateMdNotes(
        widget.project!.id,
        _mdNotesController.text,
      );
      ToastHelper.showSuccess('MD notes updated');
      await _loadScheduleData();
    } catch (_) {
      setState(() => _loading = false);
      ToastHelper.showError('Failed to update MD notes');
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  BUILD
  // ═══════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);

    return Scaffold(
      backgroundColor: AppColors.bgItem,

      // ── AppBar ─────────────────────────────────────────────────────────────
      appBar: AppBar(
        backgroundColor: AppColors.bgItem,
        elevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: AppColors.textSecond,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Schedule Approval',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(17),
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
                    'Payment Stage',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(11),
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
              onTap: _loadScheduleData,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.bgItem,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.borderColor.withOpacity(0.25),
                  ),
                ),
                child: ShaderMask(
                  shaderCallback: (b) => AppColors.gradient.createShader(b),
                  child: const Icon(
                    Icons.refresh,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),

      // ── Body ───────────────────────────────────────────────────────────────
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.accentBlue),
            )
          : RefreshIndicator(
              color: AppColors.accentBlue,
              onRefresh: _loadScheduleData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(r.getSpacing(16)),
                child: Column(
                  children: [
                    _buildDueDateCard(r),
                    SizedBox(height: r.getSpacing(16)),
                    _buildApprovalCard(
                      r,
                      title: 'Client Approval',
                      icon: Icons.person_outline,
                      status:
                          _scheduleData?['clientApprovalStatus'] ?? 'pending',
                      approvedAt: _scheduleData?['clientApprovedAt'],
                      canUpdate: _canUpdateClientApproval(),
                      notesController: _clientNotesController,
                      onStatusTap: _updateClientApproval,
                      onSaveNotes: _updateClientNotes,
                    ),
                    SizedBox(height: r.getSpacing(16)),
                    _buildApprovalCard(
                      r,
                      title: 'MD Approval',
                      icon: Icons.admin_panel_settings_outlined,
                      status: _scheduleData?['mdApprovalStatus'] ?? 'pending',
                      approvedAt: _scheduleData?['mdApprovedAt'],
                      canUpdate: _canUpdateMdApproval(),
                      notesController: _mdNotesController,
                      onStatusTap: _updateMdApproval,
                      onSaveNotes: _updateMdNotes,
                      notesRequired: true,
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
    );
  }

  // ── Due Date Card ─────────────────────────────────────────────────────────

  Widget _buildDueDateCard(ResponsiveHelper r) {
    final dueDate = _scheduleData?['dueDate'];
    final formatted = dueDate != null
        ? DateFormat('dd MMM yyyy').format(DateTime.parse(dueDate))
        : 'Not set';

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
      padding: EdgeInsets.all(r.getSpacing(16)),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: AppColors.gradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Icon(
                Icons.calendar_today_outlined,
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
                  'Payment Due Date',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(13),
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  formatted,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(12),
                    color: AppColors.textSecond,
                  ),
                ),
              ],
            ),
          ),
          if (_canUpdateDueDate())
            GestureDetector(
              onTap: _updateDueDate,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(20),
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
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(11),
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
    );
  }

  // ── Approval Card (shared for Client & MD) ────────────────────────────────

  Widget _buildApprovalCard(
    ResponsiveHelper r, {
    required String title,
    required IconData icon,
    required String status,
    required String? approvedAt,
    required bool canUpdate,
    required TextEditingController notesController,
    required Future<void> Function(String) onStatusTap,
    required Future<void> Function() onSaveNotes,
    bool notesRequired = false,
  }) {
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
      padding: EdgeInsets.all(r.getSpacing(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ────────────────────────────────────────────────────
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(child: Icon(icon, color: Colors.white, size: 18)),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(14),
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),

          SizedBox(height: r.getSpacing(14)),

          // ── Current status badge ──────────────────────────────────────
          _buildStatusBadge(r, status, approvedAt),

          SizedBox(height: r.getSpacing(14)),

          // ── Status chips ──────────────────────────────────────────────
          if (canUpdate) ...[
            Text(
              'Update Status',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(12),
                fontWeight: FontWeight.w500,
                color: AppColors.textSecond,
              ),
            ),
            SizedBox(height: r.getSpacing(8)),
            Row(
              children: [
                _statusChip(
                  r,
                  'pending',
                  status == 'pending',
                  () => onStatusTap('pending'),
                ),
                SizedBox(width: r.getSpacing(8)),
                _statusChip(
                  r,
                  'approved',
                  status == 'approved',
                  () => onStatusTap('approved'),
                ),
                SizedBox(width: r.getSpacing(8)),
                _statusChip(
                  r,
                  'rejected',
                  status == 'rejected',
                  () => onStatusTap('rejected'),
                ),
              ],
            ),
            SizedBox(height: r.getSpacing(14)),
          ],

          // ── Divider ───────────────────────────────────────────────────
          Container(height: 1, color: AppColors.borderColor.withOpacity(0.10)),

          SizedBox(height: r.getSpacing(14)),

          // ── Notes field ───────────────────────────────────────────────
          Text(
            notesRequired ? 'Notes (required)' : 'Notes',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(12),
              fontWeight: FontWeight.w500,
              color: AppColors.textSecond,
            ),
          ),
          SizedBox(height: r.getSpacing(8)),
          TextField(
            controller: notesController,
            enabled: canUpdate,
            maxLines: 3,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(12),
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'Add notes here…',
              hintStyle: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(12),
                color: AppColors.textMuted,
              ),
              filled: true,
              fillColor: canUpdate ? AppColors.bgItem : const Color(0xFFF8F9FB),
              contentPadding: const EdgeInsets.all(12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: AppColors.borderColor.withOpacity(0.20),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: AppColors.accentBlue.withOpacity(0.5),
                ),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: AppColors.borderColor.withOpacity(0.10),
                ),
              ),
            ),
          ),

          if (canUpdate) ...[
            SizedBox(height: r.getSpacing(12)),
            GestureDetector(
              onTap: onSaveNotes,
              child: Container(
                width: double.infinity,
                height: 44,
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accentBlue.withOpacity(0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    'Save Notes',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(13),
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── Status badge ──────────────────────────────────────────────────────────

  Widget _buildStatusBadge(
    ResponsiveHelper r,
    String status,
    String? approvedAt,
  ) {
    Color bg;
    Color fg;
    IconData ic;

    switch (status) {
      case 'approved':
        bg = const Color(0xFFECFDF5);
        fg = const Color(0xFF10B981);
        ic = Icons.check_circle_outline;
        break;
      case 'rejected':
        bg = const Color(0xFFFFF0F0);
        fg = const Color(0xFFEF4444);
        ic = Icons.cancel_outlined;
        break;
      default:
        bg = const Color(0xFFFFF7ED);
        fg = const Color(0xFFF97316);
        ic = Icons.hourglass_top_rounded;
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: r.getSpacing(12),
        vertical: r.getSpacing(10),
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: fg.withOpacity(0.30)),
      ),
      child: Row(
        children: [
          Icon(ic, color: fg, size: 18),
          const SizedBox(width: 8),
          Text(
            status[0].toUpperCase() + status.substring(1),
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(13),
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
          if (approvedAt != null) ...[
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                '· ${DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.parse(approvedAt))}',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(10),
                  color: fg.withOpacity(0.75),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── Status chip ───────────────────────────────────────────────────────────

  Widget _statusChip(
    ResponsiveHelper r,
    String label,
    bool isSelected,
    VoidCallback onTap,
  ) {
    Color chipColor;
    switch (label) {
      case 'approved':
        chipColor = const Color(0xFF10B981);
        break;
      case 'rejected':
        chipColor = const Color(0xFFEF4444);
        break;
      default:
        chipColor = const Color(0xFFF97316);
    }

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.symmetric(
          horizontal: r.getSpacing(14),
          vertical: r.getSpacing(7),
        ),
        decoration: BoxDecoration(
          color: isSelected ? chipColor : AppColors.bgItem,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? chipColor
                : AppColors.borderColor.withOpacity(0.20),
          ),
        ),
        child: Text(
          label[0].toUpperCase() + label.substring(1),
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: r.getFontSize(11),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected ? Colors.white : AppColors.textSecond,
          ),
        ),
      ),
    );
  }
}
