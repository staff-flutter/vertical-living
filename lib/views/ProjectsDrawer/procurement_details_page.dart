// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:url_launcher/url_launcher.dart';

// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/theme/app_colors.dart';

// import '../../services/procurement/procurement_apis.dart';

// class ProcurementDetailPage extends StatefulWidget {
//   final String procurementId;
//   final Organization organization;
//   final UserRole userRole;

//   const ProcurementDetailPage({
//     Key? key,
//     required this.procurementId,
//     required this.organization,
//     required this.userRole,
//   }) : super(key: key);

//   @override
//   State<ProcurementDetailPage> createState() => _ProcurementDetailPageState();
// }

// class _ProcurementDetailPageState extends State<ProcurementDetailPage> {
//   Map<String, dynamic>? _data;
//   bool _loading = true;
//   bool _saving = false;

//   bool get _canManage =>
//       widget.userRole == UserRole.owner ||
//       widget.userRole == UserRole.staff ||
//       widget.userRole == UserRole.cto;

//   @override
//   void initState() {
//     super.initState();
//     _fetchDetail();
//   }

//   Future<void> _fetchDetail() async {
//     setState(() => _loading = true);
//     final res = await ProcurementApiService.getSingleProcurement(
//       widget.procurementId,
//     );
//     if (!mounted) return;
//     if (res.success && res.data != null) {
//       setState(() {
//         _data = Map<String, dynamic>.from(res.data!['data'] ?? res.data!);
//         _loading = false;
//       });
//     } else {
//       setState(() => _loading = false);
//       ToastHelper.showError(res.message ?? 'Failed to load procurement');
//     }
//   }

//   num get _totalCost => (_data?['totalCost'] ?? 0) as num;
//   List get _pdfs => (_data?['procurementPdfs'] as List?) ?? [];

//   // ── ACTIONS ───────────────────────────────────────────────────────────────

//   Future<void> _syncToAccounts() async {
//     if (!_canManage || _data == null) return;
//     setState(() => _saving = true);
//     final res = await ProcurementApiService.syncToAccounting(
//       organizationId: widget.organization.id,
//       projectId: _data!['projectId']?.toString() ?? '',
//       totalCost: _totalCost,
//       upiId: null,
//     );
//     if (!mounted) return;
//     setState(() => _saving = false);
//     if (res.success) {
//       final txn = res.data?['transactionNumber'] ?? '';
//       ToastHelper.showSuccess('Sent to Accounts: $txn');
//       await _fetchDetail();
//       Navigator.pop(context, true);
//     } else {
//       ToastHelper.showError(res.message ?? 'Failed to sync to accounts');
//     }
//   }

//   Future<void> _syncToLogistics() async {
//     if (!_canManage) return;
//     setState(() => _saving = true);
//     final res = await ProcurementApiService.syncToLogistics(
//       widget.procurementId,
//     );
//     if (!mounted) return;
//     setState(() => _saving = false);
//     if (res.success) {
//       ToastHelper.showSuccess('Details sent to Logistics Dept successfully');
//       await _fetchDetail();
//       Navigator.pop(context, true);
//     } else {
//       ToastHelper.showError(res.message ?? 'Failed to sync to logistics');
//     }
//   }

//   Future<void> _editShopDetails() async {
//     if (!_canManage || _data == null) return;

//     final shopNameCtrl = TextEditingController();
//     final contactCtrl = TextEditingController();
//     final phoneCtrl = TextEditingController();
//     final addressCtrl = TextEditingController();
//     final upiCtrl = TextEditingController();

//     final result = await _showFormDialog(
//       title: 'Edit Shop Details',
//       icon: Icons.storefront_outlined,
//       fields: [
//         _dialogField(shopNameCtrl, 'Shop Name', Icons.store_outlined),
//         _dialogField(contactCtrl, 'Contact Person', Icons.person_outline),
//         _dialogField(
//           phoneCtrl,
//           'Phone Number',
//           Icons.phone_outlined,
//           type: TextInputType.phone,
//         ),
//         _dialogField(upiCtrl, 'UPI Id', Icons.payment_outlined),
//         _dialogField(
//           addressCtrl,
//           'Address',
//           Icons.location_on_outlined,
//           maxLines: 2,
//         ),
//       ],
//     );

//     if (result == true) {
//       setState(() => _saving = true);
//       final body = <String, dynamic>{};
//       if (shopNameCtrl.text.isNotEmpty) body['shopName'] = shopNameCtrl.text;
//       if (contactCtrl.text.isNotEmpty) body['contactPerson'] = contactCtrl.text;
//       if (phoneCtrl.text.isNotEmpty) body['phoneNumber'] = phoneCtrl.text;
//       if (upiCtrl.text.isNotEmpty) body['upiId'] = upiCtrl.text;
//       if (addressCtrl.text.isNotEmpty) body['address'] = addressCtrl.text;
//       final res = await ProcurementApiService.updateShop(
//         procurementId: widget.procurementId,
//         body: body,
//       );
//       if (!mounted) return;
//       setState(() => _saving = false);
//       if (res.success) {
//         ToastHelper.showSuccess('Shop details updated');
//         _fetchDetail();
//       } else {
//         ToastHelper.showError(res.message ?? 'Failed to update shop');
//       }
//     }
//   }

//   Future<void> _editDeliveryDetails() async {
//     if (!_canManage || _data == null) return;

//     final siteNameCtrl = TextEditingController();
//     final supervisorCtrl = TextEditingController();
//     final phoneCtrl = TextEditingController();
//     final addressCtrl = TextEditingController();

//     final result = await _showFormDialog(
//       title: 'Edit Delivery Location',
//       icon: Icons.local_shipping_outlined,
//       fields: [
//         _dialogField(siteNameCtrl, 'Site Name', Icons.place_outlined),
//         _dialogField(supervisorCtrl, 'Supervisor', Icons.person_outline),
//         _dialogField(
//           phoneCtrl,
//           'Phone Number',
//           Icons.phone_outlined,
//           type: TextInputType.phone,
//         ),
//         _dialogField(
//           addressCtrl,
//           'Address',
//           Icons.location_on_outlined,
//           maxLines: 2,
//         ),
//       ],
//     );

//     if (result == true) {
//       setState(() => _saving = true);
//       final body = <String, dynamic>{};
//       if (siteNameCtrl.text.isNotEmpty) body['siteName'] = siteNameCtrl.text;
//       if (supervisorCtrl.text.isNotEmpty)
//         body['siteSupervisor'] = supervisorCtrl.text;
//       if (phoneCtrl.text.isNotEmpty) body['phoneNumber'] = phoneCtrl.text;
//       if (addressCtrl.text.isNotEmpty) body['address'] = addressCtrl.text;
//       final res = await ProcurementApiService.updateDelivery(
//         procurementId: widget.procurementId,
//         body: body,
//       );
//       if (!mounted) return;
//       setState(() => _saving = false);
//       if (res.success) {
//         ToastHelper.showSuccess('Delivery location updated');
//         _fetchDetail();
//       } else {
//         ToastHelper.showError(res.message ?? 'Failed to update delivery');
//       }
//     }
//   }

//   Future<void> _editTotalCost() async {
//     if (!_canManage || _data == null) return;
//     final costCtrl = TextEditingController(text: _totalCost.toString());

//     final result = await _showFormDialog(
//       title: 'Update Total Cost',
//       icon: Icons.currency_rupee_rounded,
//       fields: [
//         _dialogField(
//           costCtrl,
//           'Total Cost (₹)',
//           Icons.currency_rupee_rounded,
//           type: const TextInputType.numberWithOptions(decimal: true),
//         ),
//       ],
//     );

//     if (result == true) {
//       final value = num.tryParse(costCtrl.text.trim()) ?? 0;
//       setState(() => _saving = true);
//       final res = await ProcurementApiService.updateTotalCost(
//         procurementId: widget.procurementId,
//         totalCost: value,
//       );
//       if (!mounted) return;
//       setState(() => _saving = false);
//       if (res.success) {
//         ToastHelper.showSuccess('Total cost updated');
//         _fetchDetail();
//       } else {
//         ToastHelper.showError(res.message ?? 'Failed to update total cost');
//       }
//     }
//   }

//   Future<void> _generatePdf() async {
//     if (!_canManage) return;
//     setState(() => _saving = true);
//     final res = await ProcurementApiService.generatePdf(widget.procurementId);
//     if (!mounted) return;
//     setState(() => _saving = false);
//     if (res.success) {
//       ToastHelper.showSuccess('PDF generated');
//       _fetchDetail();
//     } else {
//       ToastHelper.showError(res.message ?? 'Failed to generate PDF');
//     }
//   }

//   Future<void> _deletePdf(String pdfId) async {
//     final ok = await showDialog<bool>(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         backgroundColor: AppColors.bgCard,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         titlePadding: EdgeInsets.zero,
//         title: Container(
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//           decoration: const BoxDecoration(
//             gradient: AppColors.gradient,
//             borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//           ),
//           child: Row(
//             children: [
//               const Expanded(
//                 child: Text(
//                   'Delete PDF',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontWeight: FontWeight.w600,
//                     fontSize: 15,
//                     color: Colors.white,
//                   ),
//                 ),
//               ),
//               GestureDetector(
//                 onTap: () => Navigator.pop(ctx, false),
//                 child: const Icon(Icons.close, color: Colors.white, size: 18),
//               ),
//             ],
//           ),
//         ),
//         content: const Text(
//           'Are you sure you want to delete this PDF?',
//           style: TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: 13,
//             color: AppColors.textSecond,
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx, false),
//             child: const Text(
//               'Cancel',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 color: AppColors.textSecond,
//               ),
//             ),
//           ),
//           GestureDetector(
//             onTap: () => Navigator.pop(ctx, true),
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               decoration: BoxDecoration(
//                 color: const Color(0xFFEF4444),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: const Text(
//                 'Delete',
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
//     if (ok != true) return;

//     setState(() => _saving = true);
//     final res = await ProcurementApiService.deletePdf(
//       procurementId: widget.procurementId,
//       pdfId: pdfId,
//     );
//     if (!mounted) return;
//     setState(() => _saving = false);
//     if (res.success) {
//       ToastHelper.showSuccess('PDF deleted');
//       _fetchDetail();
//     } else {
//       ToastHelper.showError(res.message ?? 'Failed to delete PDF');
//       _fetchDetail();
//     }
//   }

//   // ── SHARED DIALOG BUILDER ─────────────────────────────────────────────────

//   Future<bool?> _showFormDialog({
//     required String title,
//     required IconData icon,
//     required List<Widget> fields,
//   }) {
//     return showDialog<bool>(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         backgroundColor: AppColors.bgCard,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         titlePadding: EdgeInsets.zero,
//         title: Container(
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//           decoration: const BoxDecoration(
//             gradient: AppColors.gradient,
//             borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//           ),
//           child: Row(
//             children: [
//               Icon(icon, color: Colors.white, size: 18),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: Text(
//                   title,
//                   style: const TextStyle(
//                     fontFamily: 'Poppins',
//                     fontWeight: FontWeight.w600,
//                     fontSize: 15,
//                     color: Colors.white,
//                   ),
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ),
//               GestureDetector(
//                 onTap: () => Navigator.pop(ctx, false),
//                 child: const Icon(Icons.close, color: Colors.white, size: 18),
//               ),
//             ],
//           ),
//         ),
//         content: SingleChildScrollView(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: fields
//                 .map(
//                   (f) => Padding(
//                     padding: const EdgeInsets.only(bottom: 12),
//                     child: f,
//                   ),
//                 )
//                 .toList(),
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx, false),
//             child: const Text(
//               'Cancel',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 color: AppColors.textSecond,
//               ),
//             ),
//           ),
//           GestureDetector(
//             onTap: () => Navigator.pop(ctx, true),
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               decoration: const BoxDecoration(
//                 gradient: AppColors.gradient,
//                 borderRadius: BorderRadius.all(Radius.circular(10)),
//               ),
//               child: const Text(
//                 'Save',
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

//   Widget _dialogField(
//     TextEditingController ctrl,
//     String label,
//     IconData icon, {
//     TextInputType type = TextInputType.text,
//     int maxLines = 1,
//   }) {
//     return TextField(
//       controller: ctrl,
//       keyboardType: type,
//       maxLines: maxLines,
//       style: const TextStyle(
//         fontFamily: 'Poppins',
//         fontSize: 13,
//         color: AppColors.textPrimary,
//       ),
//       decoration: InputDecoration(
//         labelText: label,
//         labelStyle: const TextStyle(
//           fontFamily: 'Poppins',
//           fontSize: 13,
//           color: AppColors.textMuted,
//         ),
//         prefixIcon: Icon(icon, size: 18, color: AppColors.accentBlue),
//         filled: true,
//         fillColor: AppColors.bgItem,
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 14,
//           vertical: 12,
//         ),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: BorderSide.none,
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: const BorderSide(
//             color: AppColors.borderColor,
//             width: 1.5,
//           ),
//         ),
//       ),
//     );
//   }

//   // ── BUILD ─────────────────────────────────────────────────────────────────

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);

//     return Scaffold(
//       backgroundColor: AppColors.bgItem,
//       body: SafeArea(
//         child: CustomScrollView(
//           slivers: [
//             // ── HEADER ──
//             SliverToBoxAdapter(child: _buildHeader(context, r)),

//             if (_loading)
//               const SliverFillRemaining(
//                 child: Center(
//                   child: CircularProgressIndicator(color: AppColors.accentBlue),
//                 ),
//               )
//             else if (_data == null)
//               const SliverFillRemaining(
//                 child: Center(
//                   child: Text(
//                     'No data',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       color: AppColors.textSecond,
//                     ),
//                   ),
//                 ),
//               )
//             else
//               SliverPadding(
//                 padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
//                 sliver: SliverList(
//                   delegate: SliverChildListDelegate([
//                     _buildShopCard(r),
//                     const SizedBox(height: 12),
//                     _buildDeliveryCard(r),
//                     const SizedBox(height: 12),
//                     _buildItemsCard(r),
//                     const SizedBox(height: 12),
//                     _buildPdfSection(r),
//                   ]),
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ── HEADER ────────────────────────────────────────────────────────────────

//   Widget _buildHeader(BuildContext context, ResponsiveHelper r) {
//     final refId = _data != null
//         ? (_data!['refPdfId']?.toString().split('-pdf').first ?? '')
//         : '';

//     return Container(
//       decoration: const BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [Color(0xFF4B75F0), Color(0xFF6B9BFF), Color(0xFFA8C0FF)],
//         ),
//         borderRadius: BorderRadius.only(
//           bottomLeft: Radius.circular(28),
//           bottomRight: Radius.circular(28),
//         ),
//       ),
//       child: Stack(
//         clipBehavior: Clip.hardEdge,
//         children: [
//           Positioned(
//             right: -40,
//             top: -40,
//             child: Container(
//               width: 160,
//               height: 160,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 border: Border.all(
//                   color: Colors.white.withOpacity(0.1),
//                   width: 1,
//                 ),
//               ),
//             ),
//           ),
//           Positioned(
//             right: 20,
//             top: 20,
//             child: Container(
//               width: 90,
//               height: 90,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 border: Border.all(
//                   color: Colors.white.withOpacity(0.07),
//                   width: 1,
//                 ),
//               ),
//             ),
//           ),
//           SafeArea(
//             bottom: false,
//             child: Padding(
//               padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   // Nav row
//                   Row(
//                     children: [
//                       GestureDetector(
//                         onTap: () => Navigator.pop(context, false),
//                         child: Container(
//                           width: 40,
//                           height: 40,
//                           decoration: BoxDecoration(
//                             color: Colors.white.withOpacity(0.18),
//                             borderRadius: BorderRadius.circular(12),
//                             border: Border.all(
//                               color: Colors.white.withOpacity(0.25),
//                             ),
//                           ),
//                           child: const Icon(
//                             Icons.arrow_back_ios_new_rounded,
//                             color: Colors.white,
//                             size: 16,
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: Text(
//                           refId.isEmpty ? 'Procurement' : 'Ref: $refId',
//                           style: const TextStyle(
//                             fontFamily: 'Poppins',
//                             fontSize: 18,
//                             fontWeight: FontWeight.w700,
//                             color: Colors.white,
//                             letterSpacing: -0.3,
//                           ),
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                       ),
//                     ],
//                   ),

//                   // Action buttons — only if canManage
//                   if (_canManage) ...[
//                     const SizedBox(height: 14),
//                     SingleChildScrollView(
//                       scrollDirection: Axis.horizontal,
//                       child: Row(
//                         children: [
//                           _headerActionBtn(
//                             label: 'Send to Accounts',
//                             icon: Icons.account_balance_outlined,
//                             onTap: _saving ? null : _syncToAccounts,
//                           ),
//                           const SizedBox(width: 8),
//                           _headerActionBtn(
//                             label: 'Send to Logistics',
//                             icon: Icons.local_shipping_outlined,
//                             onTap: _saving ? null : _syncToLogistics,
//                             isSecondary: true,
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _headerActionBtn({
//     required String label,
//     required IconData icon,
//     VoidCallback? onTap,
//     bool isSecondary = false,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Opacity(
//         opacity: onTap == null ? 0.55 : 1.0,
//         child: Container(
//           padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
//           decoration: BoxDecoration(
//             color: isSecondary
//                 ? const Color(0xFF10B981).withOpacity(0.2)
//                 : Colors.white.withOpacity(0.2),
//             borderRadius: BorderRadius.circular(99),
//             border: Border.all(
//               color: isSecondary
//                   ? const Color(0xFF10B981).withOpacity(0.4)
//                   : Colors.white.withOpacity(0.35),
//             ),
//           ),
//           child: Row(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Icon(icon, color: Colors.white, size: 14),
//               const SizedBox(width: 6),
//               Text(
//                 label,
//                 style: const TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 12,
//                   fontWeight: FontWeight.w600,
//                   color: Colors.white,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   // ── SECTION SHELL ─────────────────────────────────────────────────────────

//   Widget _sectionCard({
//     required IconData icon,
//     required String title,
//     required List<Widget> children,
//     VoidCallback? onEdit,
//   }) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(18),
//         border: Border.all(color: const Color(0xFFE0E7FF), width: 0.5),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.accentBlue.withOpacity(0.06),
//             blurRadius: 12,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           // Title bar
//           Padding(
//             padding: const EdgeInsets.fromLTRB(16, 14, 12, 0),
//             child: Row(
//               children: [
//                 Container(
//                   width: 32,
//                   height: 32,
//                   decoration: BoxDecoration(
//                     gradient: const LinearGradient(
//                       colors: [Color(0xFF4B75F0), Color(0xFFA8C0FF)],
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                     ),
//                     borderRadius: BorderRadius.circular(9),
//                   ),
//                   child: Icon(icon, color: Colors.white, size: 16),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: Text(
//                     title,
//                     style: const TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: 14,
//                       fontWeight: FontWeight.w700,
//                       color: AppColors.textPrimary,
//                     ),
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ),
//                 if (onEdit != null && _canManage)
//                   GestureDetector(
//                     onTap: onEdit,
//                     child: Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 10,
//                         vertical: 5,
//                       ),
//                       decoration: BoxDecoration(
//                         color: AppColors.bgItem,
//                         borderRadius: BorderRadius.circular(8),
//                         border: Border.all(color: const Color(0xFFE0E7FF)),
//                       ),
//                       child: const Row(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           Icon(
//                             Icons.edit_outlined,
//                             size: 12,
//                             color: AppColors.accentBlue,
//                           ),
//                           SizedBox(width: 4),
//                           Text(
//                             'Edit',
//                             style: TextStyle(
//                               fontFamily: 'Poppins',
//                               fontSize: 11,
//                               fontWeight: FontWeight.w600,
//                               color: AppColors.accentBlue,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 10),
//           const Divider(height: 1, color: Color(0xFFEEF2FF)),
//           const SizedBox(height: 10),
//           Padding(
//             padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisSize: MainAxisSize.min,
//               children: children,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── SECTION CARDS ─────────────────────────────────────────────────────────

//   Widget _buildShopCard(ResponsiveHelper r) {
//     final shop = _data?['shopDetails'] ?? {};
//     return _sectionCard(
//       icon: Icons.storefront_outlined,
//       title: 'Shop Details',
//       onEdit: _editShopDetails,
//       children: [
//         _infoRow('Shop Name', shop['shopName'] ?? '-'),
//         _infoRow('Contact Person', shop['contactPerson'] ?? '-'),
//         _infoRow('Phone', shop['phoneNumber'] ?? '-'),
//         _infoRow('UPI Id', shop['upiId'] ?? '-'),
//         _infoRow('Address', shop['address'] ?? '-'),
//       ],
//     );
//   }

//   Widget _buildDeliveryCard(ResponsiveHelper r) {
//     final dl = _data?['deliveryLocationDetails'] ?? {};
//     return _sectionCard(
//       icon: Icons.local_shipping_outlined,
//       title: 'Delivery Location',
//       onEdit: _editDeliveryDetails,
//       children: [
//         _infoRow('Site Name', dl['siteName'] ?? '-'),
//         _infoRow('Supervisor', dl['siteSupervisor'] ?? '-'),
//         _infoRow('Phone', dl['phoneNumber'] ?? '-'),
//         _infoRow('Address', dl['address'] ?? '-'),
//       ],
//     );
//   }

//   Widget _buildItemsCard(ResponsiveHelper r) {
//     final items = (_data?['selectedUnits'] as List?) ?? [];
//     return _sectionCard(
//       icon: Icons.list_alt_outlined,
//       title: 'Items List',
//       onEdit: _editTotalCost,
//       children: [
//         // Total cost row
//         Container(
//           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
//           decoration: BoxDecoration(
//             color: const Color(0xFFECFDF5),
//             borderRadius: BorderRadius.circular(10),
//             border: Border.all(color: const Color(0xFFCCFBEF)),
//           ),
//           child: Row(
//             children: [
//               const Icon(
//                 Icons.currency_rupee_rounded,
//                 size: 15,
//                 color: Color(0xFF10B981),
//               ),
//               const SizedBox(width: 6),
//               const Text(
//                 'Total Cost',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 12,
//                   fontWeight: FontWeight.w600,
//                   color: Color(0xFF10B981),
//                 ),
//               ),
//               const Spacer(),
//               Text(
//                 '₹ $_totalCost',
//                 style: const TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 14,
//                   fontWeight: FontWeight.w800,
//                   color: Color(0xFF10B981),
//                 ),
//               ),
//             ],
//           ),
//         ),
//         const SizedBox(height: 12),

//         if (items.isEmpty)
//           const Center(
//             child: Text(
//               'No items added',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 13,
//                 color: AppColors.textMuted,
//               ),
//             ),
//           )
//         else
//           // Horizontal scroll prevents DataTable overflow
//           SingleChildScrollView(
//             scrollDirection: Axis.horizontal,
//             child: DataTable(
//               headingRowColor: MaterialStateProperty.all(AppColors.bgItem),
//               dataRowColor: MaterialStateProperty.all(Colors.white),
//               columnSpacing: 24,
//               headingTextStyle: const TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 11,
//                 fontWeight: FontWeight.w700,
//                 color: AppColors.textMuted,
//               ),
//               dataTextStyle: const TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 12,
//                 color: AppColors.textPrimary,
//               ),
//               border: TableBorder.all(
//                 color: const Color(0xFFEEF2FF),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               columns: const [
//                 DataColumn(label: Text('Item Name')),
//                 DataColumn(label: Text('Quantity')),
//                 DataColumn(label: Text('Unit')),
//               ],
//               rows: items.map<DataRow>((i) {
//                 return DataRow(
//                   cells: [
//                     DataCell(Text(i['subItemName']?.toString() ?? '')),
//                     DataCell(Text('${i['quantity'] ?? 0}')),
//                     DataCell(Text(i['unit']?.toString() ?? '')),
//                   ],
//                 );
//               }).toList(),
//             ),
//           ),
//       ],
//     );
//   }

//   Widget _buildPdfSection(ResponsiveHelper r) {
//     return _sectionCard(
//       icon: Icons.picture_as_pdf_outlined,
//       title: 'Export Procurement Material',
//       children: [
//         if (_canManage)
//           GestureDetector(
//             onTap: _saving ? null : _generatePdf,
//             child: Opacity(
//               opacity: _saving ? 0.55 : 1.0,
//               child: Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 16,
//                   vertical: 10,
//                 ),
//                 decoration: const BoxDecoration(
//                   gradient: AppColors.gradient,
//                   borderRadius: BorderRadius.all(Radius.circular(10)),
//                 ),
//                 child: const Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Icon(
//                       Icons.picture_as_pdf_outlined,
//                       color: Colors.white,
//                       size: 16,
//                     ),
//                     SizedBox(width: 8),
//                     Text(
//                       'Generate PDF',
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         color: Colors.white,
//                         fontWeight: FontWeight.w600,
//                         fontSize: 13,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),

//         const SizedBox(height: 12),

//         if (_pdfs.isEmpty)
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.symmetric(vertical: 28),
//             decoration: BoxDecoration(
//               color: AppColors.bgItem,
//               borderRadius: BorderRadius.circular(12),
//               border: Border.all(color: const Color(0xFFE0E7FF)),
//             ),
//             child: const Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Icon(
//                   Icons.insert_drive_file_outlined,
//                   size: 36,
//                   color: AppColors.textMuted,
//                 ),
//                 SizedBox(height: 8),
//                 Text(
//                   'No PDF generated yet',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: 13,
//                     fontWeight: FontWeight.w500,
//                     color: AppColors.textSecond,
//                   ),
//                 ),
//               ],
//             ),
//           )
//         else
//           Column(
//             mainAxisSize: MainAxisSize.min,
//             children: _pdfs.map<Widget>((pdf) {
//               final name = pdf['pdfName']?.toString() ?? 'Procurement PDF';
//               final url = pdf['url']?.toString() ?? '';
//               final id = pdf['_id']?.toString() ?? '';

//               return Container(
//                 margin: const EdgeInsets.only(bottom: 10),
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 12,
//                   vertical: 10,
//                 ),
//                 decoration: BoxDecoration(
//                   color: AppColors.bgItem,
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(color: const Color(0xFFE0E7FF)),
//                 ),
//                 child: Row(
//                   children: [
//                     Container(
//                       width: 36,
//                       height: 36,
//                       decoration: BoxDecoration(
//                         color: const Color(0xFFFEF2F2),
//                         borderRadius: BorderRadius.circular(9),
//                       ),
//                       child: const Icon(
//                         Icons.picture_as_pdf,
//                         color: Color(0xFFEF4444),
//                         size: 18,
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     Expanded(
//                       child: Text(
//                         name,
//                         maxLines: 2,
//                         overflow: TextOverflow.ellipsis,
//                         style: const TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: 12,
//                           fontWeight: FontWeight.w600,
//                           color: AppColors.textPrimary,
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 6),
//                     // Open
//                     _pdfIconBtn(
//                       icon: Icons.open_in_new_rounded,
//                       color: AppColors.accentBlue,
//                       bgColor: const Color(0xFFEEF3FF),
//                       onTap: url.isEmpty ? null : () => _openPdf(url),
//                     ),
//                     const SizedBox(width: 6),
//                     // Download
//                     _pdfIconBtn(
//                       icon: Icons.download_rounded,
//                       color: const Color(0xFF10B981),
//                       bgColor: const Color(0xFFECFDF5),
//                       onTap: url.isEmpty ? null : () => _downloadPdf(url),
//                     ),
//                     if (_canManage) ...[
//                       const SizedBox(width: 6),
//                       _pdfIconBtn(
//                         icon: Icons.delete_outline_rounded,
//                         color: const Color(0xFFEF4444),
//                         bgColor: const Color(0xFFFEF2F2),
//                         onTap: () => _deletePdf(id),
//                       ),
//                     ],
//                   ],
//                 ),
//               );
//             }).toList(),
//           ),
//       ],
//     );
//   }

//   Widget _pdfIconBtn({
//     required IconData icon,
//     required Color color,
//     required Color bgColor,
//     VoidCallback? onTap,
//   }) => GestureDetector(
//     onTap: onTap,
//     child: Container(
//       width: 32,
//       height: 32,
//       decoration: BoxDecoration(
//         color: bgColor,
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Icon(icon, size: 16, color: color),
//     ),
//   );

//   // ── INFO ROW ──────────────────────────────────────────────────────────────

//   Widget _infoRow(String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 8),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             width: 120,
//             child: Text(
//               label,
//               style: const TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 11,
//                 fontWeight: FontWeight.w700,
//                 color: AppColors.textMuted,
//               ),
//             ),
//           ),
//           const SizedBox(width: 8),
//           Expanded(
//             child: Text(
//               value.isEmpty ? '-' : value,
//               style: const TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 12,
//                 color: AppColors.textPrimary,
//               ),
//               // No maxLines — addresses etc. should wrap naturally
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── PDF HELPERS ───────────────────────────────────────────────────────────

//   Future<void> _openPdf(String url) async {
//     try {
//       await launchUrl(Uri.parse(url));
//     } catch (_) {
//       ToastHelper.showError('Cannot open PDF');
//     }
//   }

//   Future<void> _downloadPdf(String url) async {
//     try {
//       await launchUrl(Uri.parse(url));
//       ToastHelper.showSuccess('Opening PDF');
//     } catch (_) {
//       ToastHelper.showError('Cannot download PDF');
//     }
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:url_launcher/url_launcher.dart';

// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/theme/app_colors.dart';

// import '../../services/procurement/procurement_apis.dart';

// class ProcurementDetailPage extends StatefulWidget {
//   final String procurementId;
//   final Organization organization;
//   final UserRole userRole;

//   const ProcurementDetailPage({
//     Key? key,
//     required this.procurementId,
//     required this.organization,
//     required this.userRole,
//   }) : super(key: key);

//   @override
//   State<ProcurementDetailPage> createState() => _ProcurementDetailPageState();
// }

// class _ProcurementDetailPageState extends State<ProcurementDetailPage> {
//   Map<String, dynamic>? _data;
//   bool _loading = true;
//   bool _saving = false;

//   bool get _canManage =>
//       widget.userRole == UserRole.owner ||
//       widget.userRole == UserRole.staff ||
//       widget.userRole == UserRole.cto;

//   @override
//   void initState() {
//     super.initState();
//     _fetchDetail();
//   }

//   Future<void> _fetchDetail() async {
//     setState(() => _loading = true);
//     final res = await ProcurementApiService.getSingleProcurement(
//       widget.procurementId,
//     );
//     if (!mounted) return;
//     if (res.success && res.data != null) {
//       print("DETAIL RESPONSE:");
//       print(res.data);

//       setState(() {
//         _data = Map<String, dynamic>.from(res.data!);

//         _loading = false;
//       });
//     } else {
//       setState(() => _loading = false);
//       ToastHelper.showError(res.message ?? 'Failed to load procurement');
//     }
//   }

//   num get _totalCost => (_data?['totalCost'] ?? 0) as num;
//   List get _pdfs => (_data?['procurementPdfs'] as List?) ?? [];

//   // ── ACTIONS ────────────────────────────────────────────────────────────────

//   Future<void> _syncToAccounts() async {
//     if (!_canManage || _data == null) return;
//     setState(() => _saving = true);
//     final res = await ProcurementApiService.syncToAccounting(
//       organizationId: widget.organization.id,
//       projectId:
//           _data!['projectId']?['_id']?.toString() ??
//           _data!['projectId']?.toString() ??
//           '',
//       totalCost: _totalCost,
//       upiId: null,
//     );
//     if (!mounted) return;
//     setState(() => _saving = false);
//     if (res.success) {
//       final txn = res.data?['transactionNumber'] ?? '';
//       ToastHelper.showSuccess('Sent to Accounts: $txn');
//       await _fetchDetail();
//       Navigator.pop(context, true);
//     } else {
//       ToastHelper.showError(res.message ?? 'Failed to sync to accounts');
//     }
//   }

//   Future<void> _syncToLogistics() async {
//     if (!_canManage) return;
//     setState(() => _saving = true);
//     final res = await ProcurementApiService.syncToLogistics(
//       widget.procurementId,
//     );
//     if (!mounted) return;
//     setState(() => _saving = false);
//     if (res.success) {
//       ToastHelper.showSuccess('Details sent to Logistics Dept successfully');
//       await _fetchDetail();
//       Navigator.pop(context, true);
//     } else {
//       ToastHelper.showError(res.message ?? 'Failed to sync to logistics');
//     }
//   }

//   Future<void> _editShopDetails() async {
//     if (!_canManage || _data == null) return;
//     final shopNameCtrl = TextEditingController();
//     final contactCtrl = TextEditingController();
//     final phoneCtrl = TextEditingController();
//     final addressCtrl = TextEditingController();
//     final upiCtrl = TextEditingController();

//     final result = await _showFormDialog(
//       title: 'Edit Shop Details',
//       icon: Icons.storefront_outlined,
//       fields: [
//         _dialogField(shopNameCtrl, 'Shop Name', Icons.store_outlined),
//         _dialogField(contactCtrl, 'Contact Person', Icons.person_outline),
//         _dialogField(
//           phoneCtrl,
//           'Phone Number',
//           Icons.phone_outlined,
//           type: TextInputType.phone,
//         ),
//         _dialogField(upiCtrl, 'UPI Id', Icons.payment_outlined),
//         _dialogField(
//           addressCtrl,
//           'Address',
//           Icons.location_on_outlined,
//           maxLines: 2,
//         ),
//       ],
//     );
//     if (result == true) {
//       setState(() => _saving = true);
//       final body = <String, dynamic>{};
//       if (shopNameCtrl.text.isNotEmpty) body['shopName'] = shopNameCtrl.text;
//       if (contactCtrl.text.isNotEmpty) body['contactPerson'] = contactCtrl.text;
//       if (phoneCtrl.text.isNotEmpty) body['phoneNumber'] = phoneCtrl.text;
//       if (upiCtrl.text.isNotEmpty) body['upiId'] = upiCtrl.text;
//       if (addressCtrl.text.isNotEmpty) body['address'] = addressCtrl.text;
//       final res = await ProcurementApiService.updateShop(
//         procurementId: widget.procurementId,
//         body: body,
//       );
//       if (!mounted) return;
//       setState(() => _saving = false);
//       if (res.success) {
//         ToastHelper.showSuccess('Shop details updated');
//         _fetchDetail();
//       } else {
//         ToastHelper.showError(res.message ?? 'Failed to update shop');
//       }
//     }
//   }

//   Future<void> _editDeliveryDetails() async {
//     if (!_canManage || _data == null) return;
//     final siteNameCtrl = TextEditingController();
//     final supervisorCtrl = TextEditingController();
//     final phoneCtrl = TextEditingController();
//     final addressCtrl = TextEditingController();

//     final result = await _showFormDialog(
//       title: 'Edit Delivery Location',
//       icon: Icons.local_shipping_outlined,
//       fields: [
//         _dialogField(siteNameCtrl, 'Site Name', Icons.place_outlined),
//         _dialogField(supervisorCtrl, 'Supervisor', Icons.person_outline),
//         _dialogField(
//           phoneCtrl,
//           'Phone Number',
//           Icons.phone_outlined,
//           type: TextInputType.phone,
//         ),
//         _dialogField(
//           addressCtrl,
//           'Address',
//           Icons.location_on_outlined,
//           maxLines: 2,
//         ),
//       ],
//     );
//     if (result == true) {
//       setState(() => _saving = true);
//       final body = <String, dynamic>{};
//       if (siteNameCtrl.text.isNotEmpty) body['siteName'] = siteNameCtrl.text;
//       if (supervisorCtrl.text.isNotEmpty)
//         body['siteSupervisor'] = supervisorCtrl.text;
//       if (phoneCtrl.text.isNotEmpty) body['phoneNumber'] = phoneCtrl.text;
//       if (addressCtrl.text.isNotEmpty) body['address'] = addressCtrl.text;
//       final res = await ProcurementApiService.updateDelivery(
//         procurementId: widget.procurementId,
//         body: body,
//       );
//       if (!mounted) return;
//       setState(() => _saving = false);
//       if (res.success) {
//         ToastHelper.showSuccess('Delivery location updated');
//         _fetchDetail();
//       } else {
//         ToastHelper.showError(res.message ?? 'Failed to update delivery');
//       }
//     }
//   }

//   Future<void> _editTotalCost() async {
//     if (!_canManage || _data == null) return;
//     final costCtrl = TextEditingController(text: _totalCost.toString());
//     final result = await _showFormDialog(
//       title: 'Update Total Cost',
//       icon: Icons.currency_rupee_rounded,
//       fields: [
//         _dialogField(
//           costCtrl,
//           'Total Cost (₹)',
//           Icons.currency_rupee_rounded,
//           type: const TextInputType.numberWithOptions(decimal: true),
//         ),
//       ],
//     );
//     if (result == true) {
//       final value = num.tryParse(costCtrl.text.trim()) ?? 0;
//       setState(() => _saving = true);
//       final res = await ProcurementApiService.updateTotalCost(
//         procurementId: widget.procurementId,
//         totalCost: value,
//       );
//       if (!mounted) return;
//       setState(() => _saving = false);
//       if (res.success) {
//         ToastHelper.showSuccess('Total cost updated');
//         _fetchDetail();
//       } else {
//         ToastHelper.showError(res.message ?? 'Failed to update total cost');
//       }
//     }
//   }

//   Future<void> _generatePdf() async {
//     if (!_canManage) return;
//     setState(() => _saving = true);
//     final res = await ProcurementApiService.generatePdf(widget.procurementId);
//     if (!mounted) return;
//     setState(() => _saving = false);
//     if (res.success) {
//       ToastHelper.showSuccess('PDF generated');
//       _fetchDetail();
//     } else {
//       ToastHelper.showError(res.message ?? 'Failed to generate PDF');
//     }
//   }

//   Future<void> _deletePdf(String pdfId) async {
//     final ok = await showDialog<bool>(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         backgroundColor: AppColors.bgCard,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         titlePadding: EdgeInsets.zero,
//         title: Container(
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//           decoration: const BoxDecoration(
//             gradient: AppColors.gradient,
//             borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//           ),
//           child: Row(
//             children: [
//               const Expanded(
//                 child: Text(
//                   'Delete PDF',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontWeight: FontWeight.w600,
//                     fontSize: 15,
//                     color: Colors.white,
//                   ),
//                 ),
//               ),
//               GestureDetector(
//                 onTap: () => Navigator.pop(ctx, false),
//                 child: const Icon(Icons.close, color: Colors.white, size: 18),
//               ),
//             ],
//           ),
//         ),
//         content: const Text(
//           'Are you sure you want to delete this PDF?',
//           style: TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: 13,
//             color: AppColors.textSecond,
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx, false),
//             child: const Text(
//               'Cancel',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 color: AppColors.textSecond,
//               ),
//             ),
//           ),
//           GestureDetector(
//             onTap: () => Navigator.pop(ctx, true),
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               decoration: BoxDecoration(
//                 color: const Color(0xFFEF4444),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: const Text(
//                 'Delete',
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
//     if (ok != true) return;
//     setState(() => _saving = true);
//     final res = await ProcurementApiService.deletePdf(
//       procurementId: widget.procurementId,
//       pdfId: pdfId,
//     );
//     if (!mounted) return;
//     setState(() => _saving = false);
//     if (res.success) {
//       ToastHelper.showSuccess('PDF deleted');
//       _fetchDetail();
//     } else {
//       ToastHelper.showError(res.message ?? 'Failed to delete PDF');
//       _fetchDetail();
//     }
//   }

//   // ── SHARED DIALOG BUILDER ──────────────────────────────────────────────────

//   Future<bool?> _showFormDialog({
//     required String title,
//     required IconData icon,
//     required List<Widget> fields,
//   }) {
//     return showDialog<bool>(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         backgroundColor: AppColors.bgCard,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         titlePadding: EdgeInsets.zero,
//         title: Container(
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//           decoration: const BoxDecoration(
//             gradient: AppColors.gradient,
//             borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//           ),
//           child: Row(
//             children: [
//               Icon(icon, color: Colors.white, size: 18),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: Text(
//                   title,
//                   style: const TextStyle(
//                     fontFamily: 'Poppins',
//                     fontWeight: FontWeight.w600,
//                     fontSize: 15,
//                     color: Colors.white,
//                   ),
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ),
//               GestureDetector(
//                 onTap: () => Navigator.pop(ctx, false),
//                 child: const Icon(Icons.close, color: Colors.white, size: 18),
//               ),
//             ],
//           ),
//         ),
//         content: SingleChildScrollView(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: fields
//                 .map(
//                   (f) => Padding(
//                     padding: const EdgeInsets.only(bottom: 12),
//                     child: f,
//                   ),
//                 )
//                 .toList(),
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx, false),
//             child: const Text(
//               'Cancel',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 color: AppColors.textSecond,
//               ),
//             ),
//           ),
//           GestureDetector(
//             onTap: () => Navigator.pop(ctx, true),
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               decoration: const BoxDecoration(
//                 gradient: AppColors.gradient,
//                 borderRadius: BorderRadius.all(Radius.circular(10)),
//               ),
//               child: const Text(
//                 'Save',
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

//   Widget _dialogField(
//     TextEditingController ctrl,
//     String label,
//     IconData icon, {
//     TextInputType type = TextInputType.text,
//     int maxLines = 1,
//   }) {
//     return TextField(
//       controller: ctrl,
//       keyboardType: type,
//       maxLines: maxLines,
//       style: const TextStyle(
//         fontFamily: 'Poppins',
//         fontSize: 13,
//         color: AppColors.textPrimary,
//       ),
//       decoration: InputDecoration(
//         labelText: label,
//         labelStyle: const TextStyle(
//           fontFamily: 'Poppins',
//           fontSize: 13,
//           color: AppColors.textMuted,
//         ),
//         prefixIcon: Icon(icon, size: 18, color: AppColors.accentBlue),
//         filled: true,
//         fillColor: AppColors.bgItem,
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 14,
//           vertical: 12,
//         ),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: BorderSide.none,
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: const BorderSide(
//             color: AppColors.borderColor,
//             width: 1.5,
//           ),
//         ),
//       ),
//     );
//   }

//   // ── BUILD ──────────────────────────────────────────────────────────────────

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);
//     final procNo = _data?['procurementNumber']?.toString() ?? '';
//     final isSynced = _data?['isSyncWithPaymentsSection'] == true;
//     final isConfirmedRate = _data?['isConfirmedRate'] == true;

//     return Scaffold(
//       backgroundColor: AppColors.bgItem,
//       appBar: _buildAppBar(procNo, isSynced, isConfirmedRate),
//       body: _loading
//           ? const Center(
//               child: CircularProgressIndicator(color: AppColors.accentBlue),
//             )
//           : _data == null
//           ? const Center(
//               child: Text(
//                 'No data',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   color: AppColors.textSecond,
//                 ),
//               ),
//             )
//           : SingleChildScrollView(
//               padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // Status + meta summary card
//                   _buildSummaryCard(r),
//                   const SizedBox(height: 12),
//                   // Action buttons
//                   if (_canManage) _buildActionButtons(),
//                   if (_canManage) const SizedBox(height: 12),
//                   _buildShopCard(r),
//                   const SizedBox(height: 12),
//                   _buildDeliveryCard(r),
//                   const SizedBox(height: 12),
//                   _buildItemsCard(r),
//                   const SizedBox(height: 12),
//                   _buildPdfSection(r),
//                 ],
//               ),
//             ),
//     );
//   }

//   // ── APP BAR ────────────────────────────────────────────────────────────────

//   PreferredSizeWidget _buildAppBar(
//     String procNo,
//     bool isSynced,
//     bool isConfirmedRate,
//   ) {
//     return AppBar(
//       backgroundColor: Colors.white,
//       elevation: 0,
//       leading: IconButton(
//         icon: const Icon(Icons.arrow_back, color: AppColors.textSecond),
//         onPressed: () => Navigator.pop(context, false),
//       ),
//       titleSpacing: 0,
//       title: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             procNo.isEmpty ? 'Procurement' : procNo,
//             style: const TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: 16,
//               fontWeight: FontWeight.w700,
//               color: AppColors.textPrimary,
//             ),
//           ),
//           ShaderMask(
//             shaderCallback: (b) => AppColors.gradient.createShader(b),
//             child: const Text(
//               'Procurement details',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 10,
//                 color: Colors.white,
//                 fontWeight: FontWeight.w400,
//               ),
//             ),
//           ),
//         ],
//       ),
//       actions: [
//         if (isSynced)
//           Container(
//             margin: const EdgeInsets.only(right: 4),
//             padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//             decoration: BoxDecoration(
//               color: const Color(0xFFF3F0FF),
//               borderRadius: BorderRadius.circular(8),
//               border: Border.all(color: const Color(0xFFD4BBFF)),
//             ),
//             child: const Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Icon(
//                   Icons.account_balance_outlined,
//                   size: 11,
//                   color: Color(0xFF7C3AED),
//                 ),
//                 SizedBox(width: 4),
//                 Text(
//                   'IN PAYMENT',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: 9,
//                     fontWeight: FontWeight.w700,
//                     color: Color(0xFF7C3AED),
//                     letterSpacing: 0.3,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         if (isConfirmedRate)
//           Container(
//             margin: const EdgeInsets.only(right: 12),
//             child: const Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Icon(
//                   Icons.check_circle_rounded,
//                   size: 13,
//                   color: Color(0xFF10B981),
//                 ),
//                 SizedBox(width: 4),
//                 Text(
//                   'Rates Added',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: 11,
//                     fontWeight: FontWeight.w600,
//                     color: Color(0xFF10B981),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//       ],
//       bottom: PreferredSize(
//         preferredSize: const Size.fromHeight(1),
//         child: Container(
//           height: 1,
//           color: AppColors.borderColor.withOpacity(0.12),
//         ),
//       ),
//     );
//   }

//   // ── SUMMARY CARD ───────────────────────────────────────────────────────────

//   Widget _buildSummaryCard(ResponsiveHelper r) {
//     final project = _data?['projectId'];

//     final projectName = project is Map<String, dynamic>
//         ? (project['projectName'] ?? '').toString()
//         : project?.toString() ?? '';
//     final shopName = (_data?['shopDetails']?['shopName'] ?? '').toString();
//     final contactPerson = (_data?['shopDetails']?['contactPerson'] ?? '')
//         .toString();
//     final fromDeptName = (_data?['fromDeptName'] ?? '').toString();
//     final fromDeptNumber = (_data?['fromDeptNumber'] ?? '').toString();
//     final siteName = (_data?['deliveryLocationDetails']?['siteName'] ?? '')
//         .toString();
//     final createdAt = _data?['createdAt']?.toString() ?? '';
//     final itemCount = (_data?['selectedUnits'] as List?)?.length ?? 0;

//     String formattedDate = '';
//     try {
//       final dt = DateTime.parse(createdAt).toLocal();
//       formattedDate = '${dt.day}-${dt.month}-${dt.year}';
//     } catch (_) {}

//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: AppColors.borderColor.withOpacity(0.12)),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.accentBlue.withOpacity(0.06),
//             blurRadius: 12,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Header
//           Row(
//             children: [
//               Container(
//                 width: 32,
//                 height: 32,
//                 decoration: BoxDecoration(
//                   gradient: AppColors.gradient,
//                   borderRadius: BorderRadius.circular(9),
//                 ),
//                 child: const Icon(
//                   Icons.shopping_cart_outlined,
//                   color: Colors.white,
//                   size: 16,
//                 ),
//               ),
//               const SizedBox(width: 10),
//               const Text(
//                 'Overview',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 14,
//                   fontWeight: FontWeight.w700,
//                   color: AppColors.textPrimary,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           Container(height: 1, color: AppColors.borderColor.withOpacity(0.1)),
//           const SizedBox(height: 12),

//           // Grid of meta info
//           r.isMobile
//               ? Column(
//                   children: [
//                     _summaryRow(Icons.folder_outlined, 'Project', projectName),
//                     const SizedBox(height: 8),
//                     _summaryRow(Icons.storefront_outlined, 'Shop', shopName),
//                     const SizedBox(height: 8),
//                     _summaryRow(Icons.person_outline, 'Contact', contactPerson),
//                     const SizedBox(height: 8),
//                     _summaryRow(
//                       Icons.share_outlined,
//                       'From Dept',
//                       fromDeptName.isEmpty ? '-' : 'From $fromDeptName',
//                     ),
//                     const SizedBox(height: 8),
//                     _summaryRow(Icons.tag_outlined, 'Dept Ref', fromDeptNumber),
//                     const SizedBox(height: 8),
//                     _summaryRow(
//                       Icons.location_on_outlined,
//                       'Delivery Site',
//                       siteName,
//                     ),
//                     const SizedBox(height: 8),
//                     _summaryRow(
//                       Icons.calendar_today_outlined,
//                       'Created',
//                       formattedDate,
//                     ),
//                   ],
//                 )
//               : Wrap(
//                   spacing: 24,
//                   runSpacing: 10,
//                   children: [
//                     _summaryRow(Icons.folder_outlined, 'Project', projectName),
//                     _summaryRow(Icons.storefront_outlined, 'Shop', shopName),
//                     _summaryRow(Icons.person_outline, 'Contact', contactPerson),
//                     _summaryRow(
//                       Icons.share_outlined,
//                       'From Dept',
//                       fromDeptName.isEmpty ? '-' : 'From $fromDeptName',
//                     ),
//                     _summaryRow(Icons.tag_outlined, 'Dept Ref', fromDeptNumber),
//                     _summaryRow(Icons.location_on_outlined, 'Site', siteName),
//                     _summaryRow(
//                       Icons.calendar_today_outlined,
//                       'Created',
//                       formattedDate,
//                     ),
//                   ],
//                 ),

//           const SizedBox(height: 12),
//           Container(height: 1, color: AppColors.borderColor.withOpacity(0.1)),
//           const SizedBox(height: 12),

//           // Items + Total row
//           Row(
//             children: [
//               _statChip(
//                 Icons.inventory_2_outlined,
//                 '$itemCount Items',
//                 AppColors.bgItem,
//                 AppColors.textSecond,
//                 borderColor: AppColors.borderColor.withOpacity(0.2),
//               ),
//               const SizedBox(width: 10),
//               _statChip(
//                 Icons.currency_rupee_rounded,
//                 '₹ $_totalCost',
//                 const Color(0xFFECFDF5),
//                 const Color(0xFF10B981),
//                 borderColor: const Color(0xFFCCFBEF),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _summaryRow(IconData icon, String label, String value) {
//     return SizedBox(
//       width: 160,
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Icon(icon, size: 13, color: AppColors.accentBlue),
//           const SizedBox(width: 6),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   label,
//                   style: const TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: 9,
//                     fontWeight: FontWeight.w700,
//                     color: AppColors.textMuted,
//                     letterSpacing: 0.3,
//                   ),
//                 ),
//                 Text(
//                   value.isEmpty ? '-' : value,
//                   style: const TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: 12,
//                     fontWeight: FontWeight.w600,
//                     color: AppColors.textPrimary,
//                   ),
//                   maxLines: 2,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _statChip(
//     IconData icon,
//     String label,
//     Color bg,
//     Color fg, {
//     required Color borderColor,
//   }) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
//       decoration: BoxDecoration(
//         color: bg,
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(color: borderColor),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(icon, size: 13, color: fg),
//           const SizedBox(width: 5),
//           Text(
//             label,
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: 12,
//               fontWeight: FontWeight.w700,
//               color: fg,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── ACTION BUTTONS ─────────────────────────────────────────────────────────

//   Widget _buildActionButtons() {
//     return Row(
//       children: [
//         Expanded(
//           child: GestureDetector(
//             onTap: _saving ? null : _syncToAccounts,
//             child: Opacity(
//               opacity: _saving ? 0.55 : 1.0,
//               child: Container(
//                 padding: const EdgeInsets.symmetric(vertical: 12),
//                 decoration: const BoxDecoration(
//                   gradient: AppColors.gradient,
//                   borderRadius: BorderRadius.all(Radius.circular(12)),
//                 ),
//                 child: const Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(
//                       Icons.account_balance_outlined,
//                       color: Colors.white,
//                       size: 15,
//                     ),
//                     SizedBox(width: 7),
//                     Text(
//                       'Send to Accounts',
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: 12,
//                         fontWeight: FontWeight.w600,
//                         color: Colors.white,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//         const SizedBox(width: 10),
//         Expanded(
//           child: GestureDetector(
//             onTap: _saving ? null : _syncToLogistics,
//             child: Opacity(
//               opacity: _saving ? 0.55 : 1.0,
//               child: Container(
//                 padding: const EdgeInsets.symmetric(vertical: 12),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF10B981).withOpacity(0.12),
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(
//                     color: const Color(0xFF10B981).withOpacity(0.3),
//                   ),
//                 ),
//                 child: const Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(
//                       Icons.local_shipping_outlined,
//                       color: Color(0xFF10B981),
//                       size: 15,
//                     ),
//                     SizedBox(width: 7),
//                     Text(
//                       'Send to Logistics',
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: 12,
//                         fontWeight: FontWeight.w600,
//                         color: Color(0xFF10B981),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   // ── SECTION SHELL ──────────────────────────────────────────────────────────

//   Widget _sectionCard({
//     required IconData icon,
//     required String title,
//     required List<Widget> children,
//     VoidCallback? onEdit,
//   }) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: AppColors.borderColor.withOpacity(0.12)),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.accentBlue.withOpacity(0.06),
//             blurRadius: 12,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Padding(
//             padding: const EdgeInsets.fromLTRB(16, 14, 12, 0),
//             child: Row(
//               children: [
//                 Container(
//                   width: 30,
//                   height: 30,
//                   decoration: BoxDecoration(
//                     gradient: AppColors.gradient,
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Icon(icon, color: Colors.white, size: 15),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: Text(
//                     title,
//                     style: const TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: 13,
//                       fontWeight: FontWeight.w600,
//                       color: AppColors.textPrimary,
//                     ),
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ),
//                 if (onEdit != null && _canManage)
//                   GestureDetector(
//                     onTap: onEdit,
//                     child: Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 10,
//                         vertical: 5,
//                       ),
//                       decoration: BoxDecoration(
//                         color: AppColors.bgItem,
//                         borderRadius: BorderRadius.circular(8),
//                         border: Border.all(color: const Color(0xFFE0E7FF)),
//                       ),
//                       child: const Row(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           Icon(
//                             Icons.edit_outlined,
//                             size: 12,
//                             color: AppColors.accentBlue,
//                           ),
//                           SizedBox(width: 4),
//                           Text(
//                             'Edit',
//                             style: TextStyle(
//                               fontFamily: 'Poppins',
//                               fontSize: 11,
//                               fontWeight: FontWeight.w600,
//                               color: AppColors.accentBlue,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 10),
//           Container(height: 1, color: AppColors.borderColor.withOpacity(0.1)),
//           const SizedBox(height: 10),
//           Padding(
//             padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisSize: MainAxisSize.min,
//               children: children,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── SECTION CARDS ──────────────────────────────────────────────────────────

//   Widget _buildShopCard(ResponsiveHelper r) {
//     final shop = _data?['shopDetails'] ?? {};
//     return _sectionCard(
//       icon: Icons.storefront_outlined,
//       title: 'Shop Details',
//       onEdit: _editShopDetails,
//       children: [
//         _infoRow('Shop Name', shop['shopName'] ?? '-'),
//         _infoRow('Contact Person', shop['contactPerson'] ?? '-'),
//         _infoRow('Phone', shop['phoneNumber'] ?? '-'),
//         _infoRow('UPI Id', shop['upiId'] ?? '-'),
//         _infoRow('Address', shop['address'] ?? '-'),
//       ],
//     );
//   }

//   Widget _buildDeliveryCard(ResponsiveHelper r) {
//     final dl = _data?['deliveryLocationDetails'] ?? {};
//     return _sectionCard(
//       icon: Icons.local_shipping_outlined,
//       title: 'Delivery Location',
//       onEdit: _editDeliveryDetails,
//       children: [
//         _infoRow('Site Name', dl['siteName'] ?? '-'),
//         _infoRow('Supervisor', dl['siteSupervisor'] ?? '-'),
//         _infoRow('Phone', dl['phoneNumber'] ?? '-'),
//         _infoRow('Address', dl['address'] ?? '-'),
//       ],
//     );
//   }

//   Widget _buildItemsCard(ResponsiveHelper r) {
//     final items = (_data?['selectedUnits'] as List?) ?? [];
//     return _sectionCard(
//       icon: Icons.list_alt_outlined,
//       title: 'Items List',
//       onEdit: _editTotalCost,
//       children: [
//         // Total cost chip
//         Container(
//           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
//           decoration: BoxDecoration(
//             color: const Color(0xFFECFDF5),
//             borderRadius: BorderRadius.circular(10),
//             border: Border.all(color: const Color(0xFFCCFBEF)),
//           ),
//           child: Row(
//             children: [
//               const Icon(
//                 Icons.currency_rupee_rounded,
//                 size: 15,
//                 color: Color(0xFF10B981),
//               ),
//               const SizedBox(width: 6),
//               const Text(
//                 'Total Cost',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 12,
//                   fontWeight: FontWeight.w600,
//                   color: Color(0xFF10B981),
//                 ),
//               ),
//               const Spacer(),
//               Text(
//                 '₹ $_totalCost',
//                 style: const TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 14,
//                   fontWeight: FontWeight.w800,
//                   color: Color(0xFF10B981),
//                 ),
//               ),
//             ],
//           ),
//         ),
//         const SizedBox(height: 12),

//         if (items.isEmpty)
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.symmetric(vertical: 24),
//             decoration: BoxDecoration(
//               color: AppColors.bgItem,
//               borderRadius: BorderRadius.circular(10),
//               border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
//             ),
//             child: const Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Icon(
//                   Icons.inbox_outlined,
//                   size: 30,
//                   color: AppColors.textMuted,
//                 ),
//                 SizedBox(height: 6),
//                 Text(
//                   'No items added',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: 13,
//                     color: AppColors.textMuted,
//                   ),
//                 ),
//               ],
//             ),
//           )
//         else
//           SingleChildScrollView(
//             scrollDirection: Axis.horizontal,
//             child: DataTable(
//               headingRowColor: MaterialStateProperty.all(AppColors.bgItem),
//               dataRowColor: MaterialStateProperty.all(Colors.white),
//               columnSpacing: 24,
//               headingTextStyle: const TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 11,
//                 fontWeight: FontWeight.w700,
//                 color: AppColors.textMuted,
//               ),
//               dataTextStyle: const TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 12,
//                 color: AppColors.textPrimary,
//               ),
//               border: TableBorder.all(
//                 color: const Color(0xFFEEF2FF),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               columns: const [
//                 DataColumn(label: Text('Item Name')),
//                 DataColumn(label: Text('Ref')),
//                 DataColumn(label: Text('Qty')),
//                 DataColumn(label: Text('Unit')),
//                 DataColumn(label: Text('Rate')),
//                 DataColumn(label: Text('Total')),
//               ],
//               rows: items.map<DataRow>((i) {
//                 return DataRow(
//                   cells: [
//                     DataCell(Text(i['subItemName']?.toString() ?? '')),
//                     DataCell(Text(i['refId']?.toString() ?? '')),
//                     DataCell(Text('${i['quantity'] ?? 0}')),
//                     DataCell(Text(i['unit']?.toString() ?? '')),
//                     DataCell(Text('₹ ${i['rate'] ?? 0}')),
//                     DataCell(
//                       Text(
//                         '₹ ${i['totalCost'] ?? 0}',
//                         style: const TextStyle(
//                           fontWeight: FontWeight.w700,
//                           color: Color(0xFF10B981),
//                         ),
//                       ),
//                     ),
//                   ],
//                 );
//               }).toList(),
//             ),
//           ),
//       ],
//     );
//   }

//   Widget _buildPdfSection(ResponsiveHelper r) {
//     return _sectionCard(
//       icon: Icons.picture_as_pdf_outlined,
//       title: 'Export Procurement Material',
//       children: [
//         if (_canManage)
//           GestureDetector(
//             onTap: _saving ? null : _generatePdf,
//             child: Opacity(
//               opacity: _saving ? 0.55 : 1.0,
//               child: Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 16,
//                   vertical: 10,
//                 ),
//                 decoration: const BoxDecoration(
//                   gradient: AppColors.gradient,
//                   borderRadius: BorderRadius.all(Radius.circular(10)),
//                 ),
//                 child: const Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Icon(
//                       Icons.picture_as_pdf_outlined,
//                       color: Colors.white,
//                       size: 16,
//                     ),
//                     SizedBox(width: 8),
//                     Text(
//                       'Generate PDF',
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         color: Colors.white,
//                         fontWeight: FontWeight.w600,
//                         fontSize: 13,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),

//         const SizedBox(height: 12),

//         if (_pdfs.isEmpty)
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.symmetric(vertical: 28),
//             decoration: BoxDecoration(
//               color: AppColors.bgItem,
//               borderRadius: BorderRadius.circular(12),
//               border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
//             ),
//             child: const Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Icon(
//                   Icons.insert_drive_file_outlined,
//                   size: 36,
//                   color: AppColors.textMuted,
//                 ),
//                 SizedBox(height: 8),
//                 Text(
//                   'No PDF generated yet',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: 13,
//                     fontWeight: FontWeight.w500,
//                     color: AppColors.textSecond,
//                   ),
//                 ),
//               ],
//             ),
//           )
//         else
//           Column(
//             mainAxisSize: MainAxisSize.min,
//             children: _pdfs.map<Widget>((pdf) {
//               final name = pdf['pdfName']?.toString() ?? 'Procurement PDF';
//               final url = pdf['url']?.toString() ?? '';
//               final id = pdf['_id']?.toString() ?? '';

//               return Container(
//                 margin: const EdgeInsets.only(bottom: 10),
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 12,
//                   vertical: 10,
//                 ),
//                 decoration: BoxDecoration(
//                   color: AppColors.bgItem,
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(
//                     color: AppColors.borderColor.withOpacity(0.2),
//                   ),
//                 ),
//                 child: Row(
//                   children: [
//                     Container(
//                       width: 36,
//                       height: 36,
//                       decoration: BoxDecoration(
//                         color: const Color(0xFFFEF2F2),
//                         borderRadius: BorderRadius.circular(9),
//                       ),
//                       child: const Icon(
//                         Icons.picture_as_pdf,
//                         color: Color(0xFFEF4444),
//                         size: 18,
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     Expanded(
//                       child: Text(
//                         name,
//                         maxLines: 2,
//                         overflow: TextOverflow.ellipsis,
//                         style: const TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: 12,
//                           fontWeight: FontWeight.w600,
//                           color: AppColors.textPrimary,
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 6),
//                     _pdfIconBtn(
//                       icon: Icons.open_in_new_rounded,
//                       color: AppColors.accentBlue,
//                       bgColor: const Color(0xFFEEF3FF),
//                       onTap: url.isEmpty ? null : () => _openPdf(url),
//                     ),
//                     const SizedBox(width: 6),
//                     _pdfIconBtn(
//                       icon: Icons.download_rounded,
//                       color: const Color(0xFF10B981),
//                       bgColor: const Color(0xFFECFDF5),
//                       onTap: url.isEmpty ? null : () => _downloadPdf(url),
//                     ),
//                     if (_canManage) ...[
//                       const SizedBox(width: 6),
//                       _pdfIconBtn(
//                         icon: Icons.delete_outline_rounded,
//                         color: const Color(0xFFEF4444),
//                         bgColor: const Color(0xFFFEF2F2),
//                         onTap: () => _deletePdf(id),
//                       ),
//                     ],
//                   ],
//                 ),
//               );
//             }).toList(),
//           ),
//       ],
//     );
//   }

//   Widget _pdfIconBtn({
//     required IconData icon,
//     required Color color,
//     required Color bgColor,
//     VoidCallback? onTap,
//   }) => GestureDetector(
//     onTap: onTap,
//     child: Container(
//       width: 32,
//       height: 32,
//       decoration: BoxDecoration(
//         color: bgColor,
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Icon(icon, size: 16, color: color),
//     ),
//   );

//   // ── INFO ROW ───────────────────────────────────────────────────────────────

//   Widget _infoRow(String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 8),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             width: 110,
//             child: Text(
//               label,
//               style: const TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 11,
//                 fontWeight: FontWeight.w700,
//                 color: AppColors.textMuted,
//               ),
//             ),
//           ),
//           const SizedBox(width: 8),
//           Expanded(
//             child: Text(
//               value.isEmpty ? '-' : value,
//               style: const TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 12,
//                 color: AppColors.textPrimary,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── PDF HELPERS ────────────────────────────────────────────────────────────

//   Future<void> _openPdf(String url) async {
//     try {
//       await launchUrl(Uri.parse(url));
//     } catch (_) {
//       ToastHelper.showError('Cannot open PDF');
//     }
//   }

//   Future<void> _downloadPdf(String url) async {
//     try {
//       await launchUrl(Uri.parse(url));
//       ToastHelper.showSuccess('Opening PDF');
//     } catch (_) {
//       ToastHelper.showError('Cannot download PDF');
//     }
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/theme/app_colors.dart';

import '../../services/procurement/procurement_apis.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SHOP RATE QUOTATION PAGE  (3rd page)
// ═══════════════════════════════════════════════════════════════════════════════

class ShopRateQuotationPage extends StatelessWidget {
  final Map<String, dynamic> quote;
  final bool canManage;
  final bool isSynced;
  final VoidCallback? onSelectShop;

  const ShopRateQuotationPage({
    Key? key,
    required this.quote,
    required this.canManage,
    required this.isSynced,
    this.onSelectShop,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final shop = quote['shopId'] is Map<String, dynamic>
        ? quote['shopId'] as Map<String, dynamic>
        : <String, dynamic>{};

    final shopName = (shop['companyName']?.toString().trim().isNotEmpty == true)
        ? shop['companyName'].toString()
        : (shop['shopDisplayName']?.toString().trim().isNotEmpty == true)
        ? shop['shopDisplayName'].toString()
        : 'N/A';

    final contactPerson = '${shop['firstName'] ?? ''} ${shop['lastName'] ?? ''}'
        .trim();
    final phone = shop['phone'] is Map<String, dynamic>
        ? (shop['phone']['mobile']?.toString() ??
              shop['phone']['work']?.toString() ??
              '')
        : '';
    final address =
        (shop['shopFullAddress']?.toString().trim().isNotEmpty == true)
        ? shop['shopFullAddress'].toString()
        : 'N/A';

    final items = (quote['selectedUnits'] as List?) ?? [];
    final totalCost = items.fold<num>(
      0,
      (sum, i) => sum + ((i['totalCost'] ?? 0) as num),
    );
    final generatedLink = quote['generatedLink']?.toString() ?? '';

    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textSecond),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Shop Rate Quotation',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            ShaderMask(
              shaderCallback: (b) => AppColors.gradient.createShader(b),
              child: const Text(
                'DETAILED PRICE BREAKDOWN FROM VENDOR',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 9,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.4,
                ),
              ),
            ),
          ],
        ),
        actions: [
          if (canManage && !isSynced)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: GestureDetector(
                onTap: onSelectShop,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: const BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  child: const Text(
                    'SELECT THIS SHOP',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ),
            ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: AppColors.borderColor.withOpacity(0.12),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Shop Details Card ──────────────────────────────────────────
            _buildCard(
              icon: Icons.storefront_outlined,
              title: 'Shop Details',
              child: Wrap(
                spacing: 24,
                runSpacing: 12,
                children: [
                  _shopDetailCol('SHOP NAME', shopName),
                  _shopDetailCol(
                    'CONTACT PERSON',
                    contactPerson.isEmpty ? 'N/A' : contactPerson,
                  ),
                  _shopDetailCol('PHONE NUMBER', phone.isEmpty ? 'N/A' : phone),
                  _shopDetailCol('ADDRESS', address),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ── Items List Card ────────────────────────────────────────────
            _buildCard(
              icon: Icons.list_alt_outlined,
              title: 'Items List',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (items.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      decoration: BoxDecoration(
                        color: AppColors.bgItem,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Column(
                        children: [
                          Icon(
                            Icons.inbox_outlined,
                            size: 30,
                            color: AppColors.textMuted,
                          ),
                          SizedBox(height: 6),
                          Text(
                            'No items',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: MaterialStateProperty.all(
                          AppColors.bgItem,
                        ),
                        dataRowColor: MaterialStateProperty.all(Colors.white),
                        columnSpacing: 24,
                        headingTextStyle: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textMuted,
                        ),
                        dataTextStyle: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12,
                          color: AppColors.textPrimary,
                        ),
                        border: TableBorder.all(
                          color: const Color(0xFFEEF2FF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        columns: const [
                          DataColumn(label: Text('S.No')),
                          DataColumn(label: Text('Item Name')),
                          DataColumn(label: Text('Quantity')),
                          DataColumn(label: Text('Unit')),
                          DataColumn(label: Text('Rate')),
                          DataColumn(label: Text('Total')),
                        ],
                        rows: items.asMap().entries.map<DataRow>((entry) {
                          final idx = entry.key;
                          final i = entry.value;
                          return DataRow(
                            cells: [
                              DataCell(Text('${idx + 1}')),
                              DataCell(
                                Text(
                                  i['subItemName']?.toString() ?? '',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              DataCell(Text('${i['quantity'] ?? 0}')),
                              DataCell(Text(i['unit']?.toString() ?? '')),
                              DataCell(Text('₹${i['rate'] ?? 0}')),
                              DataCell(
                                Text(
                                  '₹${i['totalCost'] ?? 0}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF10B981),
                                  ),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),

                  const SizedBox(height: 14),

                  // Total cost row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      const Text(
                        'TOTAL COST:',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textMuted,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(width: 10),
                      ShaderMask(
                        shaderCallback: (b) =>
                            AppColors.gradient.createShader(b),
                        child: Text(
                          '₹${totalCost.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ── Share Link Card ────────────────────────────────────────────
            if (generatedLink.isNotEmpty) ...[
              const SizedBox(height: 12),
              _buildCard(
                icon: Icons.link_outlined,
                title: 'Share Quote Link',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.bgItem,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.borderColor.withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              generatedLink,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 11,
                                color: AppColors.textSecond,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _linkActionBtn(
                          label: 'Copy',
                          icon: Icons.copy_rounded,
                          color: AppColors.accentBlue,
                          bgColor: const Color(0xFFEEF3FF),
                          onTap: () {
                            Clipboard.setData(
                              ClipboardData(text: generatedLink),
                            );
                            ToastHelper.showSuccess('Link copied');
                          },
                        ),
                        const SizedBox(width: 10),
                        _linkActionBtn(
                          label: 'Open',
                          icon: Icons.open_in_new_rounded,
                          color: const Color(0xFF10B981),
                          bgColor: const Color(0xFFECFDF5),
                          onTap: () async {
                            try {
                              await launchUrl(Uri.parse(generatedLink));
                            } catch (_) {
                              ToastHelper.showError('Cannot open link');
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCard({
    required IconData icon,
    required String title,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.12)),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentBlue.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: Colors.white, size: 15),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(height: 1, color: AppColors.borderColor.withOpacity(0.1)),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: child,
          ),
        ],
      ),
    );
  }

  Widget _shopDetailCol(String label, String value) {
    return SizedBox(
      width: 150,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: AppColors.textMuted,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _linkActionBtn({
    required String label,
    required IconData icon,
    required Color color,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// PROCUREMENT DETAIL PAGE  (2nd page – main)
// ═══════════════════════════════════════════════════════════════════════════════

class ProcurementDetailPage extends StatefulWidget {
  final String procurementId;
  final Organization organization;
  final UserRole userRole;

  const ProcurementDetailPage({
    Key? key,
    required this.procurementId,
    required this.organization,
    required this.userRole,
  }) : super(key: key);

  @override
  State<ProcurementDetailPage> createState() => _ProcurementDetailPageState();
}

class _ProcurementDetailPageState extends State<ProcurementDetailPage> {
  Map<String, dynamic>? _data;
  bool _loading = true;
  bool _saving = false;

  bool get _canManage =>
      widget.userRole == UserRole.owner ||
      widget.userRole == UserRole.staff ||
      widget.userRole == UserRole.cto;

  @override
  void initState() {
    super.initState();
    _fetchDetail();
  }

  Future<void> _fetchDetail() async {
    setState(() => _loading = true);
    final res = await ProcurementApiService.getSingleProcurement(
      widget.procurementId,
    );
    if (!mounted) return;
    if (res.success && res.data != null) {
      setState(() {
        _data = Map<String, dynamic>.from(res.data!);
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
      ToastHelper.showError(res.message ?? 'Failed to load procurement');
    }
  }

  num get _totalCost => (_data?['totalCost'] ?? 0) as num;
  List get _pdfs => (_data?['procurementPdfs'] as List?) ?? [];
  List get _shopQuotes => (_data?['shopQuotes'] as List?) ?? [];
  bool get _isSynced => _data?['isSyncWithPaymentsSection'] == true;

  // ── ACTIONS ────────────────────────────────────────────────────────────────

  Future<void> _syncToPayments() async {
    if (!_canManage || _data == null || _isSynced) return;
    setState(() => _saving = true);
    final res = await ProcurementApiService.syncToAccounting(
      organizationId: widget.organization.id,
      projectId: _data!['projectId'] is Map<String, dynamic>
          ? (_data!['projectId']['_id']?.toString() ?? '')
          : (_data!['projectId']?.toString() ?? ''),
      totalCost: _totalCost,
      upiId: null,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (res.success) {
      final txn = res.data?['transactionNumber'] ?? '';
      ToastHelper.showSuccess('Sent to Payments: $txn');
      await _fetchDetail();
      Navigator.pop(context, true);
    } else {
      ToastHelper.showError(res.message ?? 'Failed to sync to payments');
    }
  }

  Future<void> _editShopDetails() async {
    if (!_canManage || _data == null) return;
    final shopNameCtrl = TextEditingController();
    final contactCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final upiCtrl = TextEditingController();

    final result = await _showFormDialog(
      title: 'Edit Shop Details',
      icon: Icons.storefront_outlined,
      fields: [
        _dialogField(shopNameCtrl, 'Shop Name', Icons.store_outlined),
        _dialogField(contactCtrl, 'Contact Person', Icons.person_outline),
        _dialogField(
          phoneCtrl,
          'Phone Number',
          Icons.phone_outlined,
          type: TextInputType.phone,
        ),
        _dialogField(upiCtrl, 'UPI Id', Icons.payment_outlined),
        _dialogField(
          addressCtrl,
          'Address',
          Icons.location_on_outlined,
          maxLines: 2,
        ),
      ],
    );
    if (result == true) {
      setState(() => _saving = true);
      final body = <String, dynamic>{};
      if (shopNameCtrl.text.isNotEmpty) body['shopName'] = shopNameCtrl.text;
      if (contactCtrl.text.isNotEmpty) body['contactPerson'] = contactCtrl.text;
      if (phoneCtrl.text.isNotEmpty) body['phoneNumber'] = phoneCtrl.text;
      if (upiCtrl.text.isNotEmpty) body['upiId'] = upiCtrl.text;
      if (addressCtrl.text.isNotEmpty) body['address'] = addressCtrl.text;
      final res = await ProcurementApiService.updateShop(
        procurementId: widget.procurementId,
        body: body,
      );
      if (!mounted) return;
      setState(() => _saving = false);
      if (res.success) {
        ToastHelper.showSuccess('Shop details updated');
        _fetchDetail();
      } else {
        ToastHelper.showError(res.message ?? 'Failed to update shop');
      }
    }
  }

  Future<void> _editDeliveryDetails() async {
    if (!_canManage || _data == null) return;
    final siteNameCtrl = TextEditingController();
    final supervisorCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final addressCtrl = TextEditingController();

    final result = await _showFormDialog(
      title: 'Edit Delivery Location',
      icon: Icons.local_shipping_outlined,
      fields: [
        _dialogField(siteNameCtrl, 'Site Name', Icons.place_outlined),
        _dialogField(supervisorCtrl, 'Supervisor', Icons.person_outline),
        _dialogField(
          phoneCtrl,
          'Phone Number',
          Icons.phone_outlined,
          type: TextInputType.phone,
        ),
        _dialogField(
          addressCtrl,
          'Address',
          Icons.location_on_outlined,
          maxLines: 2,
        ),
      ],
    );
    if (result == true) {
      setState(() => _saving = true);
      final body = <String, dynamic>{};
      if (siteNameCtrl.text.isNotEmpty) body['siteName'] = siteNameCtrl.text;
      if (supervisorCtrl.text.isNotEmpty)
        body['siteSupervisor'] = supervisorCtrl.text;
      if (phoneCtrl.text.isNotEmpty) body['phoneNumber'] = phoneCtrl.text;
      if (addressCtrl.text.isNotEmpty) body['address'] = addressCtrl.text;
      final res = await ProcurementApiService.updateDelivery(
        procurementId: widget.procurementId,
        body: body,
      );
      if (!mounted) return;
      setState(() => _saving = false);
      if (res.success) {
        ToastHelper.showSuccess('Delivery location updated');
        _fetchDetail();
      } else {
        ToastHelper.showError(res.message ?? 'Failed to update delivery');
      }
    }
  }

  Future<void> _editTotalCost() async {
    if (!_canManage || _data == null) return;
    final costCtrl = TextEditingController(text: _totalCost.toString());
    final result = await _showFormDialog(
      title: 'Update Total Cost',
      icon: Icons.currency_rupee_rounded,
      fields: [
        _dialogField(
          costCtrl,
          'Total Cost (₹)',
          Icons.currency_rupee_rounded,
          type: const TextInputType.numberWithOptions(decimal: true),
        ),
      ],
    );
    if (result == true) {
      final value = num.tryParse(costCtrl.text.trim()) ?? 0;
      setState(() => _saving = true);
      final res = await ProcurementApiService.updateTotalCost(
        procurementId: widget.procurementId,
        totalCost: value,
      );
      if (!mounted) return;
      setState(() => _saving = false);
      if (res.success) {
        ToastHelper.showSuccess('Total cost updated');
        _fetchDetail();
      } else {
        ToastHelper.showError(res.message ?? 'Failed to update total cost');
      }
    }
  }

  Future<void> _generatePdf() async {
    if (!_canManage) return;
    setState(() => _saving = true);
    final res = await ProcurementApiService.generatePdf(widget.procurementId);
    if (!mounted) return;
    setState(() => _saving = false);
    if (res.success) {
      ToastHelper.showSuccess('PDF generated');
      _fetchDetail();
    } else {
      ToastHelper.showError(res.message ?? 'Failed to generate PDF');
    }
  }

  Future<void> _deletePdf(String pdfId) async {
    final ok = await showDialog<bool>(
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
            children: [
              const Expanded(
                child: Text(
                  'Delete PDF',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: Colors.white,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(ctx, false),
                child: const Icon(Icons.close, color: Colors.white, size: 18),
              ),
            ],
          ),
        ),
        content: const Text(
          'Are you sure you want to delete this PDF?',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            color: AppColors.textSecond,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textSecond,
              ),
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.pop(ctx, true),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Delete',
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
    if (ok != true) return;
    setState(() => _saving = true);
    final res = await ProcurementApiService.deletePdf(
      procurementId: widget.procurementId,
      pdfId: pdfId,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (res.success) {
      ToastHelper.showSuccess('PDF deleted');
      _fetchDetail();
    } else {
      ToastHelper.showError(res.message ?? 'Failed to delete PDF');
      _fetchDetail();
    }
  }

  // Navigate to ShopRateQuotationPage
  void _openQuoteDetail(Map<String, dynamic> quote) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ShopRateQuotationPage(
          quote: quote,
          canManage: _canManage,
          isSynced: _isSynced,
          onSelectShop: () {
            // Handle select shop – pop and refresh if needed
            Navigator.pop(context);
            ToastHelper.showSuccess('Shop selected');
            _fetchDetail();
          },
        ),
      ),
    );
  }

  // ── SHARED DIALOG BUILDER ──────────────────────────────────────────────────

  Future<bool?> _showFormDialog({
    required String title,
    required IconData icon,
    required List<Widget> fields,
  }) {
    return showDialog<bool>(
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
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(ctx, false),
                child: const Icon(Icons.close, color: Colors.white, size: 18),
              ),
            ],
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: fields
                .map(
                  (f) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: f,
                  ),
                )
                .toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textSecond,
              ),
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.pop(ctx, true),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: const BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
              child: const Text(
                'Save',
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

  Widget _dialogField(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    TextInputType type = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextField(
      controller: ctrl,
      keyboardType: type,
      maxLines: maxLines,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 13,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 13,
          color: AppColors.textMuted,
        ),
        prefixIcon: Icon(icon, size: 18, color: AppColors.accentBlue),
        filled: true,
        fillColor: AppColors.bgItem,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.borderColor,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  // ── BUILD ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    final procNo = _data?['procurementNumber']?.toString() ?? '';
    final isConfirmedRate = _data?['isConfirmedRate'] == true;

    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: _buildAppBar(procNo, _isSynced, isConfirmedRate),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.accentBlue),
            )
          : _data == null
          ? const Center(
              child: Text(
                'No data',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.textSecond,
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSummaryCard(r),
                  const SizedBox(height: 12),
                  // ── Send to Payment button ──────────────────────────
                  if (_canManage) _buildPaymentButton(),
                  if (_canManage) const SizedBox(height: 12),
                  _buildShopCard(r),
                  const SizedBox(height: 12),
                  _buildDeliveryCard(r),
                  const SizedBox(height: 12),
                  _buildItemsCard(r),
                  const SizedBox(height: 12),
                  // ── Vendor Quotes Received ──────────────────────────
                  if (_shopQuotes.isNotEmpty) ...[
                    _buildVendorQuotesSection(r),
                    const SizedBox(height: 12),
                  ],
                  _buildPdfSection(r),
                ],
              ),
            ),
    );
  }

  // ── APP BAR ────────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar(
    String procNo,
    bool isSynced,
    bool isConfirmedRate,
  ) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: AppColors.textSecond),
        onPressed: () => Navigator.pop(context, false),
      ),
      titleSpacing: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            procNo.isEmpty ? 'Procurement' : procNo,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          ShaderMask(
            shaderCallback: (b) => AppColors.gradient.createShader(b),
            child: const Text(
              'Procurement details',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 10,
                color: Colors.white,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
      actions: [
        if (isSynced)
          Container(
            margin: const EdgeInsets.only(right: 4),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F0FF),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFD4BBFF)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.account_balance_outlined,
                  size: 11,
                  color: Color(0xFF7C3AED),
                ),
                SizedBox(width: 4),
                Text(
                  'IN PAYMENT',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF7C3AED),
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
        if (isConfirmedRate)
          Container(
            margin: const EdgeInsets.only(right: 12),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  size: 13,
                  color: Color(0xFF10B981),
                ),
                SizedBox(width: 4),
                Text(
                  'Rates Added',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF10B981),
                  ),
                ),
              ],
            ),
          ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(
          height: 1,
          color: AppColors.borderColor.withOpacity(0.12),
        ),
      ),
    );
  }

  // ── SEND TO PAYMENT BUTTON ─────────────────────────────────────────────────

  Widget _buildPaymentButton() {
    final done = _isSynced;
    return GestureDetector(
      onTap: (_saving || done) ? null : _syncToPayments,
      child: Opacity(
        opacity: (_saving || done) ? 0.6 : 1.0,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            gradient: done ? null : AppColors.gradient,
            color: done ? const Color(0xFFECFDF5) : null,
            borderRadius: BorderRadius.circular(12),
            border: done ? Border.all(color: const Color(0xFFCCFBEF)) : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                done
                    ? Icons.check_circle_rounded
                    : Icons.account_balance_wallet_outlined,
                color: done ? const Color(0xFF10B981) : Colors.white,
                size: 16,
              ),
              const SizedBox(width: 8),
              Text(
                done ? 'Already Sent to Payments' : 'Send to Payments',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: done ? const Color(0xFF10B981) : Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── SUMMARY CARD ───────────────────────────────────────────────────────────

  Widget _buildSummaryCard(ResponsiveHelper r) {
    final project = _data?['projectId'];
    final projectName = project is Map<String, dynamic>
        ? (project['projectName'] ?? '').toString()
        : project?.toString() ?? '';
    final shopName = (_data?['shopDetails']?['shopName'] ?? '').toString();
    final contactPerson = (_data?['shopDetails']?['contactPerson'] ?? '')
        .toString();
    final fromDeptName = (_data?['fromDeptName'] ?? '').toString();
    final fromDeptNumber = (_data?['fromDeptNumber'] ?? '').toString();
    final siteName = (_data?['deliveryLocationDetails']?['siteName'] ?? '')
        .toString();
    final createdAt = _data?['createdAt']?.toString() ?? '';
    final itemCount = (_data?['selectedUnits'] as List?)?.length ?? 0;

    String formattedDate = '';
    try {
      final dt = DateTime.parse(createdAt).toLocal();
      formattedDate = '${dt.day}-${dt.month}-${dt.year}';
    } catch (_) {}

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.12)),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentBlue.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.shopping_cart_outlined,
                  color: Colors.white,
                  size: 16,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'Overview',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(height: 1, color: AppColors.borderColor.withOpacity(0.1)),
          const SizedBox(height: 12),
          r.isMobile
              ? Column(
                  children: [
                    _summaryRow(Icons.folder_outlined, 'Project', projectName),
                    const SizedBox(height: 8),
                    _summaryRow(Icons.storefront_outlined, 'Shop', shopName),
                    const SizedBox(height: 8),
                    _summaryRow(Icons.person_outline, 'Contact', contactPerson),
                    const SizedBox(height: 8),
                    _summaryRow(
                      Icons.share_outlined,
                      'From Dept',
                      fromDeptName.isEmpty ? '-' : 'From $fromDeptName',
                    ),
                    const SizedBox(height: 8),
                    _summaryRow(Icons.tag_outlined, 'Dept Ref', fromDeptNumber),
                    const SizedBox(height: 8),
                    _summaryRow(
                      Icons.location_on_outlined,
                      'Delivery Site',
                      siteName,
                    ),
                    const SizedBox(height: 8),
                    _summaryRow(
                      Icons.calendar_today_outlined,
                      'Created',
                      formattedDate,
                    ),
                  ],
                )
              : Wrap(
                  spacing: 24,
                  runSpacing: 10,
                  children: [
                    _summaryRow(Icons.folder_outlined, 'Project', projectName),
                    _summaryRow(Icons.storefront_outlined, 'Shop', shopName),
                    _summaryRow(Icons.person_outline, 'Contact', contactPerson),
                    _summaryRow(
                      Icons.share_outlined,
                      'From Dept',
                      fromDeptName.isEmpty ? '-' : 'From $fromDeptName',
                    ),
                    _summaryRow(Icons.tag_outlined, 'Dept Ref', fromDeptNumber),
                    _summaryRow(Icons.location_on_outlined, 'Site', siteName),
                    _summaryRow(
                      Icons.calendar_today_outlined,
                      'Created',
                      formattedDate,
                    ),
                  ],
                ),
          const SizedBox(height: 12),
          Container(height: 1, color: AppColors.borderColor.withOpacity(0.1)),
          const SizedBox(height: 12),
          Row(
            children: [
              _statChip(
                Icons.inventory_2_outlined,
                '$itemCount Items',
                AppColors.bgItem,
                AppColors.textSecond,
                borderColor: AppColors.borderColor.withOpacity(0.2),
              ),
              const SizedBox(width: 10),
              _statChip(
                Icons.currency_rupee_rounded,
                '₹ $_totalCost',
                const Color(0xFFECFDF5),
                const Color(0xFF10B981),
                borderColor: const Color(0xFFCCFBEF),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(IconData icon, String label, String value) {
    return SizedBox(
      width: 160,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 13, color: AppColors.accentBlue),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMuted,
                    letterSpacing: 0.3,
                  ),
                ),
                Text(
                  value.isEmpty ? '-' : value,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statChip(
    IconData icon,
    String label,
    Color bg,
    Color fg, {
    required Color borderColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  // ── SECTION SHELL ──────────────────────────────────────────────────────────

  Widget _sectionCard({
    required IconData icon,
    required String title,
    required List<Widget> children,
    VoidCallback? onEdit,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.12)),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentBlue.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 0),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: Colors.white, size: 15),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (onEdit != null && _canManage)
                  GestureDetector(
                    onTap: onEdit,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.bgItem,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE0E7FF)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.edit_outlined,
                            size: 12,
                            color: AppColors.accentBlue,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Edit',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.accentBlue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(height: 1, color: AppColors.borderColor.withOpacity(0.1)),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  // ── SECTION CARDS ──────────────────────────────────────────────────────────

  Widget _buildShopCard(ResponsiveHelper r) {
    final shop = _data?['shopDetails'] ?? {};
    return _sectionCard(
      icon: Icons.storefront_outlined,
      title: 'Shop Details',
      onEdit: _editShopDetails,
      children: [
        _infoRow('Shop Name', shop['shopName'] ?? '-'),
        _infoRow('Contact Person', shop['contactPerson'] ?? '-'),
        _infoRow('Phone', shop['phoneNumber'] ?? '-'),
        _infoRow('UPI Id', shop['upiId'] ?? '-'),
        _infoRow('Address', shop['address'] ?? '-'),
      ],
    );
  }

  Widget _buildDeliveryCard(ResponsiveHelper r) {
    final dl = _data?['deliveryLocationDetails'] ?? {};
    return _sectionCard(
      icon: Icons.local_shipping_outlined,
      title: 'Delivery Location',
      onEdit: _editDeliveryDetails,
      children: [
        _infoRow('Site Name', dl['siteName'] ?? '-'),
        _infoRow('Supervisor', dl['siteSupervisor'] ?? '-'),
        _infoRow('Phone', dl['phoneNumber'] ?? '-'),
        _infoRow('Address', dl['address'] ?? '-'),
      ],
    );
  }

  Widget _buildItemsCard(ResponsiveHelper r) {
    final items = (_data?['selectedUnits'] as List?) ?? [];
    return _sectionCard(
      icon: Icons.list_alt_outlined,
      title: 'Items List',
      onEdit: _editTotalCost,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: const Color(0xFFECFDF5),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFCCFBEF)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.currency_rupee_rounded,
                size: 15,
                color: Color(0xFF10B981),
              ),
              const SizedBox(width: 6),
              const Text(
                'Total Cost',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF10B981),
                ),
              ),
              const Spacer(),
              Text(
                '₹ $_totalCost',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF10B981),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (items.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 24),
            decoration: BoxDecoration(
              color: AppColors.bgItem,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
            ),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.inbox_outlined,
                  size: 30,
                  color: AppColors.textMuted,
                ),
                SizedBox(height: 6),
                Text(
                  'No items added',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          )
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: MaterialStateProperty.all(AppColors.bgItem),
              dataRowColor: MaterialStateProperty.all(Colors.white),
              columnSpacing: 24,
              headingTextStyle: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted,
              ),
              dataTextStyle: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                color: AppColors.textPrimary,
              ),
              border: TableBorder.all(
                color: const Color(0xFFEEF2FF),
                borderRadius: BorderRadius.circular(10),
              ),
              columns: const [
                DataColumn(label: Text('Item Name')),
                DataColumn(label: Text('Ref')),
                DataColumn(label: Text('Qty')),
                DataColumn(label: Text('Unit')),
                DataColumn(label: Text('Rate')),
                DataColumn(label: Text('Total')),
              ],
              rows: items.map<DataRow>((i) {
                return DataRow(
                  cells: [
                    DataCell(Text(i['subItemName']?.toString() ?? '')),
                    DataCell(Text(i['refId']?.toString() ?? '')),
                    DataCell(Text('${i['quantity'] ?? 0}')),
                    DataCell(Text(i['unit']?.toString() ?? '')),
                    DataCell(Text('₹ ${i['rate'] ?? 0}')),
                    DataCell(
                      Text(
                        '₹ ${i['totalCost'] ?? 0}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF10B981),
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  // ── VENDOR QUOTES RECEIVED ─────────────────────────────────────────────────

  Widget _buildVendorQuotesSection(ResponsiveHelper r) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.12)),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentBlue.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.receipt_long_outlined,
                    color: Colors.white,
                    size: 15,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Vendor Quotes Received',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${_shopQuotes.length}',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(height: 1, color: AppColors.borderColor.withOpacity(0.1)),
          const SizedBox(height: 10),

          // Quote cards
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: _shopQuotes.asMap().entries.map((entry) {
                final idx = entry.key;
                final quote = entry.value as Map<String, dynamic>;
                return _buildVendorQuoteCard(idx, quote);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVendorQuoteCard(int idx, Map<String, dynamic> quote) {
    final items = (quote['selectedUnits'] as List?) ?? [];
    final totalCost = items.fold<num>(
      0,
      (sum, i) => sum + ((i['totalCost'] ?? 0) as num),
    );
    final itemCount = items.length;

    // Derive vendor label from shopId
    final shop = quote['shopId'] is Map<String, dynamic>
        ? quote['shopId'] as Map<String, dynamic>
        : <String, dynamic>{};
    final vendorName =
        (shop['companyName']?.toString().trim().isNotEmpty == true)
        ? shop['companyName'].toString()
        : (shop['firstName']?.toString().trim().isNotEmpty == true)
        ? '${shop['firstName']} ${shop['lastName'] ?? ''}'.trim()
        : 'Vendor ${idx + 1}';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Vendor name + SELECT SHOP button
          Row(
            children: [
              Expanded(
                child: Text(
                  vendorName,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              // SELECT SHOP button (only if canManage and not synced)
              if (_canManage && !_isSynced)
                GestureDetector(
                  onTap: () {
                    // Navigate to detail where they can SELECT THIS SHOP
                    _openQuoteDetail(quote);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: const BoxDecoration(
                      gradient: AppColors.gradient,
                      borderRadius: BorderRadius.all(Radius.circular(20)),
                    ),
                    child: const Text(
                      'SELECT SHOP',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 10),
          Container(height: 1, color: AppColors.borderColor.withOpacity(0.15)),
          const SizedBox(height: 10),

          // Total price + items count + View Details
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total Quoted Price:',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    ShaderMask(
                      shaderCallback: (b) => AppColors.gradient.createShader(b),
                      child: Text(
                        '₹${totalCost.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$itemCount ${itemCount == 1 ? 'Item' : 'Items'} quoted',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  GestureDetector(
                    onTap: () => _openQuoteDetail(quote),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ShaderMask(
                          shaderCallback: (b) =>
                              AppColors.gradient.createShader(b),
                          child: const Text(
                            'View Details',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        ShaderMask(
                          shaderCallback: (b) =>
                              AppColors.gradient.createShader(b),
                          child: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 14,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── PDF SECTION ────────────────────────────────────────────────────────────

  Widget _buildPdfSection(ResponsiveHelper r) {
    return _sectionCard(
      icon: Icons.picture_as_pdf_outlined,
      title: 'Export Procurement Material',
      children: [
        if (_canManage)
          GestureDetector(
            onTap: _saving ? null : _generatePdf,
            child: Opacity(
              opacity: _saving ? 0.55 : 1.0,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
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
                      Icons.picture_as_pdf_outlined,
                      color: Colors.white,
                      size: 16,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Generate PDF',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 12),
        if (_pdfs.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 28),
            decoration: BoxDecoration(
              color: AppColors.bgItem,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
            ),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.insert_drive_file_outlined,
                  size: 36,
                  color: AppColors.textMuted,
                ),
                SizedBox(height: 8),
                Text(
                  'No PDF generated yet',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecond,
                  ),
                ),
              ],
            ),
          )
        else
          Column(
            mainAxisSize: MainAxisSize.min,
            children: _pdfs.map<Widget>((pdf) {
              final name = pdf['pdfName']?.toString() ?? 'Procurement PDF';
              final url = pdf['url']?.toString() ?? '';
              final id = pdf['_id']?.toString() ?? '';
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.bgItem,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.borderColor.withOpacity(0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Icon(
                        Icons.picture_as_pdf,
                        color: Color(0xFFEF4444),
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    _pdfIconBtn(
                      icon: Icons.open_in_new_rounded,
                      color: AppColors.accentBlue,
                      bgColor: const Color(0xFFEEF3FF),
                      onTap: url.isEmpty ? null : () => _openPdf(url),
                    ),
                    const SizedBox(width: 6),
                    _pdfIconBtn(
                      icon: Icons.download_rounded,
                      color: const Color(0xFF10B981),
                      bgColor: const Color(0xFFECFDF5),
                      onTap: url.isEmpty ? null : () => _downloadPdf(url),
                    ),
                    if (_canManage) ...[
                      const SizedBox(width: 6),
                      _pdfIconBtn(
                        icon: Icons.delete_outline_rounded,
                        color: const Color(0xFFEF4444),
                        bgColor: const Color(0xFFFEF2F2),
                        onTap: () => _deletePdf(id),
                      ),
                    ],
                  ],
                ),
              );
            }).toList(),
          ),
      ],
    );
  }

  Widget _pdfIconBtn({
    required IconData icon,
    required Color color,
    required Color bgColor,
    VoidCallback? onTap,
  }) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, size: 16, color: color),
    ),
  );

  // ── INFO ROW ───────────────────────────────────────────────────────────────

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── PDF HELPERS ────────────────────────────────────────────────────────────

  Future<void> _openPdf(String url) async {
    try {
      await launchUrl(Uri.parse(url));
    } catch (_) {
      ToastHelper.showError('Cannot open PDF');
    }
  }

  Future<void> _downloadPdf(String url) async {
    try {
      await launchUrl(Uri.parse(url));
      ToastHelper.showSuccess('Opening PDF');
    } catch (_) {
      ToastHelper.showError('Cannot download PDF');
    }
  }
}
