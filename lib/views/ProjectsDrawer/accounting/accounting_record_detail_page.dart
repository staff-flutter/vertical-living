// // import 'package:flutter/material.dart';
// // import 'package:intl/intl.dart';
// // import 'package:vertical_living/services/accounting/accounts_service.dart';
// // import 'package:vertical_living/theme/app_colors.dart';
// // import 'package:vertical_living/utils/responsive_helper.dart';

// // class AccountingRecordDetailPage extends StatefulWidget {
// //   final String recordId;
// //   const AccountingRecordDetailPage({Key? key, required this.recordId})
// //     : super(key: key);

// //   @override
// //   State<AccountingRecordDetailPage> createState() =>
// //       _AccountingRecordDetailPageState();
// // }

// // class _AccountingRecordDetailPageState
// //     extends State<AccountingRecordDetailPage> {
// //   bool _loading = true;
// //   Map<String, dynamic>? _record;

// //   @override
// //   void initState() {
// //     super.initState();
// //     _load();
// //   }

// //   Future<void> _load() async {
// //     setState(() => _loading = true);
// //     try {
// //       final res = await AccountsService.getSingleRecord(id: widget.recordId);
// //       if (res.success) {
// //         setState(() {
// //           _record = res.data;
// //           _loading = false;
// //         });
// //       } else {
// //         setState(() => _loading = false);
// //         _showSnack(res.message, isError: true);
// //       }
// //     } catch (e) {
// //       setState(() => _loading = false);
// //       _showSnack('Error: $e', isError: true);
// //     }
// //   }

// //   void _showSnack(String msg, {bool isError = false}) {
// //     if (!mounted) return;
// //     ScaffoldMessenger.of(context).showSnackBar(
// //       SnackBar(
// //         content: Text(msg),
// //         backgroundColor: isError ? Colors.red.shade600 : Colors.green.shade600,
// //         behavior: SnackBarBehavior.floating,
// //         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
// //       ),
// //     );
// //   }

// //   String _fmtDate(dynamic raw) {
// //     if (raw == null) return 'N/A';
// //     try {
// //       return DateFormat('d-M-yyyy').format(DateTime.parse(raw.toString()));
// //     } catch (_) {
// //       return raw.toString();
// //     }
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     final r = ResponsiveHelper(context);

// //     if (_loading) {
// //       return const Scaffold(
// //         backgroundColor: AppColors.bgMain,
// //         body: Center(
// //           child: CircularProgressIndicator(color: AppColors.accentBlue),
// //         ),
// //       );
// //     }

// //     if (_record == null) {
// //       return Scaffold(
// //         backgroundColor: AppColors.bgMain,
// //         appBar: _buildAppBar(r, null),
// //         body: const Center(
// //           child: Text(
// //             'Record not found',
// //             style: TextStyle(color: AppColors.textMuted),
// //           ),
// //         ),
// //       );
// //     }

// //     final rec = _record!;
// //     final items = (rec['items'] as List?) ?? [];
// //     final type = rec['type']?.toString().toUpperCase() ?? '';
// //     final accNo = rec['accountingRecordNo']?.toString() ?? 'N/A';
// //     final deptNo = rec['departmentRecordNo']?.toString() ?? 'N/A';
// //     final payee =
// //         rec['vendorName'] ??
// //         rec['customerName'] ??
// //         rec['payeeName'] ??
// //         'Unknown Payee';
// //     final payeeType = rec['vendorName'] != null ? 'Vendor' : 'Customer';
// //     final date = _fmtDate(
// //       rec['date'] ?? rec['invoiceDate'] ?? rec['createdAt'],
// //     );
// //     final createdAt = _fmtDate(rec['createdAt']);
// //     final grandTotal =
// //         double.tryParse(
// //           (rec['grandTotal'] ?? rec['totalAmount'] ?? 0).toString(),
// //         ) ??
// //         0.0;

// //     return Scaffold(
// //       backgroundColor: AppColors.bgMain,
// //       appBar: _buildAppBar(r, rec),
// //       body: SafeArea(
// //         child: SingleChildScrollView(
// //           padding: EdgeInsets.all(r.getSpacing(16)),
// //           child: Column(
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             children: [
// //               // Header Info Cards Row
// //               _buildTopCards(
// //                 rec,
// //                 payee,
// //                 payeeType,
// //                 accNo,
// //                 deptNo,
// //                 type,
// //                 date,
// //                 grandTotal,
// //                 r,
// //               ),
// //               const SizedBox(height: 14),

// //               // Items
// //               _buildItemsCard(items, r),
// //               const SizedBox(height: 24),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   AppBar _buildAppBar(ResponsiveHelper r, Map<String, dynamic>? rec) => AppBar(
// //     backgroundColor: AppColors.bgSurface,
// //     elevation: 0,
// //     surfaceTintColor: Colors.transparent,
// //     bottom: PreferredSize(
// //       preferredSize: const Size.fromHeight(1),
// //       child: Container(
// //         height: 1,
// //         color: AppColors.borderColor.withOpacity(0.15),
// //       ),
// //     ),
// //     leading: IconButton(
// //       icon: const Icon(
// //         Icons.arrow_back_ios_new,
// //         color: AppColors.textPrimary,
// //         size: 18,
// //       ),
// //       onPressed: () => Navigator.pop(context),
// //     ),
// //     title: rec == null
// //         ? const Text(
// //             'Record Detail',
// //             style: TextStyle(
// //               fontSize: 17,
// //               fontWeight: FontWeight.w700,
// //               color: AppColors.textPrimary,
// //             ),
// //           )
// //         : Column(
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             mainAxisSize: MainAxisSize.min,
// //             children: [
// //               Text(
// //                 rec['accountingRecordNo']?.toString() ?? 'Record',
// //                 style: const TextStyle(
// //                   fontSize: 17,
// //                   fontWeight: FontWeight.w700,
// //                   color: AppColors.textPrimary,
// //                 ),
// //                 maxLines: 1,
// //                 overflow: TextOverflow.ellipsis,
// //               ),
// //               Row(
// //                 mainAxisSize: MainAxisSize.min,
// //                 children: [
// //                   Text(
// //                     'Created on ${_fmtDate(rec['createdAt'])} via ',
// //                     style: const TextStyle(
// //                       color: AppColors.textMuted,
// //                       fontSize: 11,
// //                     ),
// //                   ),
// //                   Text(
// //                     rec['type']?.toString() ?? '',
// //                     style: const TextStyle(
// //                       color: AppColors.accentBlue,
// //                       fontSize: 11,
// //                       fontWeight: FontWeight.w600,
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ],
// //           ),
// //     actions: [
// //       Padding(
// //         padding: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
// //         child: Row(
// //           children: [
// //             const Text(
// //               'Audit Bill',
// //               style: TextStyle(
// //                 fontSize: 12,
// //                 color: AppColors.textSecond,
// //                 fontWeight: FontWeight.w600,
// //               ),
// //             ),
// //             const SizedBox(width: 6),
// //             Transform.scale(
// //               scale: 0.8,
// //               child: Switch(
// //                 value: rec?['auditBill'] == true,
// //                 onChanged: (v) {},
// //                 activeColor: AppColors.accentBlue,
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     ],
// //   );

// //   Widget _buildTopCards(
// //     Map<String, dynamic> rec,
// //     String payee,
// //     String payeeType,
// //     String accNo,
// //     String deptNo,
// //     String type,
// //     String date,
// //     double grandTotal,
// //     ResponsiveHelper r,
// //   ) {
// //     return LayoutBuilder(
// //       builder: (ctx, constraints) {
// //         if (constraints.maxWidth > 600) {
// //           return Row(
// //             crossAxisAlignment: CrossAxisAlignment.stretch,
// //             children: [
// //               Expanded(child: _payerCard(payee, payeeType, r)),
// //               const SizedBox(width: 10),
// //               Expanded(child: _invoiceInfoCard(deptNo, type, date, r)),
// //               const SizedBox(width: 10),
// //               _grandTotalCard(grandTotal, r),
// //             ],
// //           );
// //         }
// //         return Column(
// //           children: [
// //             Row(
// //               children: [
// //                 Expanded(child: _payerCard(payee, payeeType, r)),
// //                 const SizedBox(width: 10),
// //                 Expanded(child: _invoiceInfoCard(deptNo, type, date, r)),
// //               ],
// //             ),
// //             const SizedBox(height: 10),
// //             _grandTotalCard(grandTotal, r, fullWidth: true),
// //           ],
// //         );
// //       },
// //     );
// //   }

// //   Widget _payerCard(String payee, String payeeType, ResponsiveHelper r) {
// //     return Container(
// //       padding: const EdgeInsets.all(16),
// //       decoration: BoxDecoration(
// //         color: AppColors.bgSurface,
// //         borderRadius: BorderRadius.circular(14),
// //         border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
// //         boxShadow: [
// //           BoxShadow(
// //             color: AppColors.accentBlue.withOpacity(0.05),
// //             blurRadius: 8,
// //             offset: const Offset(0, 2),
// //           ),
// //         ],
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Row(
// //             children: [
// //               const Text(
// //                 'PAYER DETAILS',
// //                 style: TextStyle(
// //                   fontSize: 10,
// //                   fontWeight: FontWeight.w700,
// //                   color: AppColors.textMuted,
// //                   letterSpacing: 0.5,
// //                 ),
// //               ),
// //               const Spacer(),
// //               Container(
// //                 width: 28,
// //                 height: 28,
// //                 decoration: BoxDecoration(
// //                   color: AppColors.accentBlue.withOpacity(0.1),
// //                   shape: BoxShape.circle,
// //                 ),
// //                 child: const Icon(
// //                   Icons.person_outline,
// //                   size: 16,
// //                   color: AppColors.accentBlue,
// //                 ),
// //               ),
// //             ],
// //           ),
// //           const SizedBox(height: 10),
// //           Text(
// //             payee,
// //             style: const TextStyle(
// //               fontSize: 15,
// //               fontWeight: FontWeight.w800,
// //               color: AppColors.textPrimary,
// //             ),
// //             maxLines: 2,
// //             overflow: TextOverflow.ellipsis,
// //           ),
// //           const SizedBox(height: 4),
// //           Text(
// //             payeeType,
// //             style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _invoiceInfoCard(
// //     String deptNo,
// //     String type,
// //     String date,
// //     ResponsiveHelper r,
// //   ) {
// //     return Container(
// //       padding: const EdgeInsets.all(16),
// //       decoration: BoxDecoration(
// //         color: AppColors.bgSurface,
// //         borderRadius: BorderRadius.circular(14),
// //         border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
// //         boxShadow: [
// //           BoxShadow(
// //             color: AppColors.accentBlue.withOpacity(0.05),
// //             blurRadius: 8,
// //             offset: const Offset(0, 2),
// //           ),
// //         ],
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Row(
// //             children: [
// //               Text(
// //                 type.isEmpty ? 'INFO' : '$type INFO',
// //                 style: const TextStyle(
// //                   fontSize: 10,
// //                   fontWeight: FontWeight.w700,
// //                   color: AppColors.textMuted,
// //                   letterSpacing: 0.5,
// //                 ),
// //               ),
// //               const Spacer(),
// //               Container(
// //                 width: 28,
// //                 height: 28,
// //                 decoration: BoxDecoration(
// //                   color: const Color(0xFF7C3AED).withOpacity(0.1),
// //                   shape: BoxShape.circle,
// //                 ),
// //                 child: const Icon(
// //                   Icons.description_outlined,
// //                   size: 16,
// //                   color: Color(0xFF7C3AED),
// //                 ),
// //               ),
// //             ],
// //           ),
// //           const SizedBox(height: 10),
// //           Text(
// //             deptNo,
// //             style: const TextStyle(
// //               fontSize: 15,
// //               fontWeight: FontWeight.w800,
// //               color: AppColors.textPrimary,
// //             ),
// //             maxLines: 1,
// //             overflow: TextOverflow.ellipsis,
// //           ),
// //           const SizedBox(height: 4),
// //           Text(
// //             'Date: $date',
// //             style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _grandTotalCard(
// //     double grandTotal,
// //     ResponsiveHelper r, {
// //     bool fullWidth = false,
// //   }) {
// //     return Container(
// //       width: fullWidth ? double.infinity : null,
// //       padding: const EdgeInsets.all(16),
// //       decoration: BoxDecoration(
// //         color: AppColors.bgSurface,
// //         borderRadius: BorderRadius.circular(14),
// //         border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
// //         boxShadow: [
// //           BoxShadow(
// //             color: AppColors.accentBlue.withOpacity(0.05),
// //             blurRadius: 8,
// //             offset: const Offset(0, 2),
// //           ),
// //         ],
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.end,
// //         mainAxisAlignment: MainAxisAlignment.center,
// //         children: [
// //           const Text(
// //             'GRAND TOTAL',
// //             style: TextStyle(
// //               fontSize: 10,
// //               fontWeight: FontWeight.w700,
// //               color: AppColors.accentBlue,
// //               letterSpacing: 0.5,
// //             ),
// //           ),
// //           const SizedBox(height: 8),
// //           ShaderMask(
// //             shaderCallback: (b) => AppColors.gradient.createShader(b),
// //             blendMode: BlendMode.srcIn,
// //             child: Text(
// //               '₹${NumberFormat('#,##,###').format(grandTotal.toInt())}',
// //               style: const TextStyle(
// //                 fontSize: 28,
// //                 fontWeight: FontWeight.w900,
// //                 color: Colors.white,
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildItemsCard(List items, ResponsiveHelper r) {
// //     return Container(
// //       decoration: BoxDecoration(
// //         color: AppColors.bgSurface,
// //         borderRadius: BorderRadius.circular(14),
// //         border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
// //         boxShadow: [
// //           BoxShadow(
// //             color: AppColors.accentBlue.withOpacity(0.05),
// //             blurRadius: 8,
// //             offset: const Offset(0, 2),
// //           ),
// //         ],
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           // Header
// //           Container(
// //             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
// //             decoration: BoxDecoration(
// //               color: AppColors.bgItem,
// //               borderRadius: const BorderRadius.only(
// //                 topLeft: Radius.circular(14),
// //                 topRight: Radius.circular(14),
// //               ),
// //             ),
// //             child: Row(
// //               children: [
// //                 ShaderMask(
// //                   shaderCallback: (b) => AppColors.gradient.createShader(b),
// //                   blendMode: BlendMode.srcIn,
// //                   child: const Icon(
// //                     Icons.list_alt_rounded,
// //                     color: Colors.white,
// //                     size: 17,
// //                   ),
// //                 ),
// //                 const SizedBox(width: 8),
// //                 Text(
// //                   'Invoice Items',
// //                   style: TextStyle(
// //                     fontSize: r.getFontSize(14),
// //                     fontWeight: FontWeight.w700,
// //                     color: AppColors.textPrimary,
// //                   ),
// //                 ),
// //                 const Spacer(),
// //                 Container(
// //                   padding: const EdgeInsets.symmetric(
// //                     horizontal: 10,
// //                     vertical: 4,
// //                   ),
// //                   decoration: BoxDecoration(
// //                     color: AppColors.accentBlue.withOpacity(0.1),
// //                     borderRadius: BorderRadius.circular(20),
// //                   ),
// //                   child: Text(
// //                     '${items.length} Item${items.length == 1 ? '' : 's'}',
// //                     style: const TextStyle(
// //                       fontSize: 11,
// //                       fontWeight: FontWeight.w600,
// //                       color: AppColors.accentBlue,
// //                     ),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),

// //           // Table header
// //           if (items.isNotEmpty)
// //             Container(
// //               padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
// //               decoration: BoxDecoration(
// //                 color: AppColors.bgMain,
// //                 border: Border(
// //                   bottom: BorderSide(
// //                     color: AppColors.borderColor.withOpacity(0.2),
// //                   ),
// //                 ),
// //               ),
// //               child: Row(
// //                 children: [
// //                   _thText('S.NO', 40, r),
// //                   _thText('ITEM NAME', null, r, flex: 3),
// //                   _thText('UNIT', 50, r),
// //                   _thText('QTY', 45, r, align: TextAlign.center),
// //                   _thText('RATE', 60, r, align: TextAlign.right),
// //                   _thText('TOTAL COST', 80, r, align: TextAlign.right),
// //                 ],
// //               ),
// //             ),

// //           // Items
// //           if (items.isEmpty)
// //             Container(
// //               padding: const EdgeInsets.symmetric(vertical: 32),
// //               child: const Center(
// //                 child: Column(
// //                   children: [
// //                     Icon(
// //                       Icons.inbox_outlined,
// //                       size: 36,
// //                       color: AppColors.textMuted,
// //                     ),
// //                     SizedBox(height: 8),
// //                     Text(
// //                       'No items',
// //                       style: TextStyle(color: AppColors.textMuted),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             )
// //           else
// //             ...List.generate(items.length, (i) {
// //               final item = items[i] as Map<String, dynamic>;
// //               final totalCost =
// //                   double.tryParse((item['totalCost'] ?? 0).toString()) ?? 0.0;
// //               return Container(
// //                 padding: const EdgeInsets.symmetric(
// //                   horizontal: 14,
// //                   vertical: 12,
// //                 ),
// //                 decoration: BoxDecoration(
// //                   border: Border(
// //                     bottom: BorderSide(
// //                       color: i < items.length - 1
// //                           ? AppColors.borderColor.withOpacity(0.1)
// //                           : Colors.transparent,
// //                     ),
// //                   ),
// //                 ),
// //                 child: Row(
// //                   children: [
// //                     SizedBox(
// //                       width: 40,
// //                       child: Text(
// //                         '${i + 1}',
// //                         style: TextStyle(
// //                           fontSize: r.getFontSize(12),
// //                           color: AppColors.textMuted,
// //                         ),
// //                       ),
// //                     ),
// //                     Expanded(
// //                       flex: 3,
// //                       child: Text(
// //                         item['itemName']?.toString() ?? '—',
// //                         style: TextStyle(
// //                           fontSize: r.getFontSize(13),
// //                           color: AppColors.textPrimary,
// //                           fontWeight: FontWeight.w500,
// //                         ),
// //                       ),
// //                     ),
// //                     SizedBox(
// //                       width: 50,
// //                       child: Text(
// //                         item['unit']?.toString().toUpperCase() ?? '—',
// //                         style: TextStyle(
// //                           fontSize: r.getFontSize(11),
// //                           color: AppColors.textMuted,
// //                         ),
// //                       ),
// //                     ),
// //                     SizedBox(
// //                       width: 45,
// //                       child: Text(
// //                         '${item['quantity'] ?? 0}',
// //                         textAlign: TextAlign.center,
// //                         style: TextStyle(
// //                           fontSize: r.getFontSize(12),
// //                           color: AppColors.textPrimary,
// //                         ),
// //                       ),
// //                     ),
// //                     SizedBox(
// //                       width: 60,
// //                       child: Text(
// //                         '${item['rate'] ?? 0}',
// //                         textAlign: TextAlign.right,
// //                         style: TextStyle(
// //                           fontSize: r.getFontSize(12),
// //                           color: AppColors.textSecond,
// //                         ),
// //                       ),
// //                     ),
// //                     SizedBox(
// //                       width: 80,
// //                       child: Text(
// //                         '₹${totalCost.toStringAsFixed(0)}',
// //                         textAlign: TextAlign.right,
// //                         style: TextStyle(
// //                           fontSize: r.getFontSize(13),
// //                           fontWeight: FontWeight.w700,
// //                           color: AppColors.accentBlue,
// //                         ),
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               );
// //             }),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _thText(
// //     String label,
// //     double? width,
// //     ResponsiveHelper r, {
// //     int? flex,
// //     TextAlign align = TextAlign.left,
// //   }) {
// //     final text = Text(
// //       label,
// //       textAlign: align,
// //       style: TextStyle(
// //         fontSize: r.getFontSize(10),
// //         fontWeight: FontWeight.w700,
// //         color: AppColors.textSecond,
// //         letterSpacing: 0.3,
// //       ),
// //     );
// //     if (flex != null) return Expanded(flex: flex, child: text);
// //     return SizedBox(width: width, child: text);
// //   }
// // }
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:vertical_living/services/accounting/accounts_service.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';

// class AccountingRecordDetailPage extends StatefulWidget {
//   final String recordId;
//   const AccountingRecordDetailPage({Key? key, required this.recordId})
//     : super(key: key);

//   @override
//   State<AccountingRecordDetailPage> createState() =>
//       _AccountingRecordDetailPageState();
// }

// class _AccountingRecordDetailPageState
//     extends State<AccountingRecordDetailPage> {
//   bool _loading = true;
//   Map<String, dynamic>? _record;

//   @override
//   void initState() {
//     super.initState();
//     _load();
//   }

//   Future<void> _load() async {
//     setState(() => _loading = true);
//     try {
//       final res = await AccountsService.getSingleRecord(id: widget.recordId);

//       // ── DEBUG ──────────────────────────────────────────────────────────────
//       print('=== RECORD DETAIL DEBUG ===');
//       print('Success: ${res.success}');
//       print('Message: ${res.message}');
//       print('Data type: ${res.data?.runtimeType}');
//       print('Data keys: ${res.data?.keys.toList()}');

//       if (res.data != null) {
//         final d = res.data!;

//         // Top-level scalars
//         print('--- Top-level fields ---');
//         print('recordNumber: ${d['recordNumber']}');
//         print('accountingRecordNo: ${d['accountingRecordNo']}');
//         print('departmentRecordNo: ${d['departmentRecordNo']}');
//         print('type: ${d['type']}');
//         print('amount: ${d['amount']}');
//         print('grandTotal: ${d['grandTotal']}');
//         print('totalAmount: ${d['totalAmount']}');
//         print('status: ${d['status']}');
//         print('createdAt: ${d['createdAt']}');
//         print('date: ${d['date']}');
//         print('invoiceDate: ${d['invoiceDate']}');

//         // person
//         print('--- person ---');
//         print('person: ${d['person']}');

//         // sourceDetails
//         print('--- sourceDetails ---');
//         final src = d['sourceDetails'];
//         print('sourceDetails type: ${src?.runtimeType}');
//         if (src is Map) {
//           print('sourceDetails keys: ${src.keys.toList()}');
//           print('sourceDetails: $src');
//         }

//         // items
//         print('--- items ---');
//         final items = d['items'];
//         print('items type: ${items?.runtimeType}');
//         if (items is List) {
//           print('items count: ${items.length}');
//           if (items.isNotEmpty) {
//             print('first item keys: ${(items[0] as Map).keys.toList()}');
//             print('first item: ${items[0]}');
//           }
//         }

//         // sourceDetails.items
//         if (src is Map && src['items'] != null) {
//           print('--- sourceDetails.items ---');
//           final srcItems = src['items'];
//           print('srcItems type: ${srcItems?.runtimeType}');
//           if (srcItems is List) {
//             print('srcItems count: ${srcItems.length}');
//             if (srcItems.isNotEmpty) {
//               print('first srcItem: ${srcItems[0]}');
//             }
//           }
//         }

//         // orderMaterialDetails
//         print('--- orderMaterialDetails ---');
//         print('orderMaterialDetails: ${d['orderMaterialDetails']}');

//         // procurementDetails
//         print('--- procurementDetails ---');
//         print('procurementDetails: ${d['procurementDetails']}');

//         // paymentDetails
//         print('--- paymentDetails ---');
//         print('paymentDetails: ${d['paymentDetails']}');

//         // logisticsDetails
//         print('--- logisticsDetails ---');
//         print('logisticsDetails: ${d['logisticsDetails']}');

//         // materialArrivalDetails
//         print('--- materialArrivalDetails ---');
//         print('materialArrivalDetails: ${d['materialArrivalDetails']}');

//         // finalPaymentDetails
//         print('--- finalPaymentDetails ---');
//         print('finalPaymentDetails: ${d['finalPaymentDetails']}');
//       }
//       print('===========================');
//       // ──────────────────────────────────────────────────────────────────────

//       if (res.success) {
//         setState(() {
//           _record = res.data;
//           _loading = false;
//         });
//       } else {
//         setState(() => _loading = false);
//         _showSnack(res.message, isError: true);
//       }
//     } catch (e) {
//       setState(() => _loading = false);
//       _showSnack('Error: $e', isError: true);
//     }
//   }

//   void _showSnack(String msg, {bool isError = false}) {
//     if (!mounted) return;
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(msg),
//         backgroundColor: isError ? Colors.red.shade600 : Colors.green.shade600,
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//       ),
//     );
//   }

//   String _fmtDate(dynamic raw) {
//     if (raw == null) return 'N/A';
//     try {
//       return DateFormat('d-M-yyyy').format(DateTime.parse(raw.toString()));
//     } catch (_) {
//       return raw.toString();
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);

//     if (_loading) {
//       return const Scaffold(
//         backgroundColor: AppColors.bgMain,
//         body: Center(
//           child: CircularProgressIndicator(color: AppColors.accentBlue),
//         ),
//       );
//     }

//     if (_record == null) {
//       return Scaffold(
//         backgroundColor: AppColors.bgMain,
//         appBar: _buildAppBar(r, null),
//         body: const Center(
//           child: Text(
//             'Record not found',
//             style: TextStyle(color: AppColors.textMuted),
//           ),
//         ),
//       );
//     }

//     final rec = _record!;

//     // ── Field mapping using confirmed debug keys ───────────────────────────
//     final person = rec['person'] as Map<String, dynamic>?;
//     final source = rec['sourceDetails'] as Map<String, dynamic>?;

//     final accNo =
//         rec['recordNumber']?.toString() ??
//         rec['accountingRecordNo']?.toString() ??
//         'N/A';
//     final deptNo =
//         source?['deptNumber']?.toString() ??
//         rec['departmentRecordNo']?.toString() ??
//         'N/A';
//     final payee =
//         person?['name']?.toString() ??
//         rec['vendorName']?.toString() ??
//         rec['customerName']?.toString() ??
//         'Unknown Payee';
//     final payeeType = (rec['vendorName'] != null) ? 'Vendor' : 'Customer';
//     final type = rec['type']?.toString() ?? '';

//     final date = _fmtDate(
//       source?['deptGeneratedDate'] ??
//           rec['date'] ??
//           rec['invoiceDate'] ??
//           rec['createdAt'],
//     );
//     final dueDate = _fmtDate(source?['deptDueDate']);

//     final rawAmount =
//         source?['grandTotal'] ?? rec['grandTotal'] ?? rec['amount'] ?? 0;
//     final grandTotal = double.tryParse(rawAmount.toString()) ?? 0.0;

//     // Items: try source first, then top-level
//     final List items =
//         (source?['items'] as List?) ?? (rec['items'] as List?) ?? [];

//     return Scaffold(
//       backgroundColor: AppColors.bgMain,
//       appBar: _buildAppBar(r, rec),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: EdgeInsets.all(r.getSpacing(16)),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _buildTopCards(
//                 rec,
//                 payee,
//                 payeeType,
//                 accNo,
//                 deptNo,
//                 type,
//                 date,
//                 dueDate,
//                 grandTotal,
//                 r,
//               ),
//               const SizedBox(height: 14),
//               _buildItemsCard(items, r),
//               const SizedBox(height: 24),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   // ── AppBar ─────────────────────────────────────────────────────────────────

//   AppBar _buildAppBar(ResponsiveHelper r, Map<String, dynamic>? rec) => AppBar(
//     backgroundColor: AppColors.bgSurface,
//     elevation: 0,
//     surfaceTintColor: Colors.transparent,
//     bottom: PreferredSize(
//       preferredSize: const Size.fromHeight(1),
//       child: Container(
//         height: 1,
//         color: AppColors.borderColor.withOpacity(0.15),
//       ),
//     ),
//     leading: IconButton(
//       icon: const Icon(
//         Icons.arrow_back_ios_new,
//         color: AppColors.textPrimary,
//         size: 18,
//       ),
//       onPressed: () => Navigator.pop(context),
//     ),
//     title: rec == null
//         ? const Text(
//             'Record Detail',
//             style: TextStyle(
//               fontSize: 17,
//               fontWeight: FontWeight.w700,
//               color: AppColors.textPrimary,
//             ),
//           )
//         : Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Text(
//                 rec['recordNumber']?.toString() ??
//                     rec['accountingRecordNo']?.toString() ??
//                     'Record',
//                 style: const TextStyle(
//                   fontSize: 17,
//                   fontWeight: FontWeight.w700,
//                   color: AppColors.textPrimary,
//                 ),
//                 maxLines: 1,
//                 overflow: TextOverflow.ellipsis,
//               ),
//               Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Text(
//                     'Created on ${_fmtDate(rec['createdAt'])} via ',
//                     style: const TextStyle(
//                       color: AppColors.textMuted,
//                       fontSize: 11,
//                     ),
//                   ),
//                   Text(
//                     rec['type']?.toString() ?? '',
//                     style: const TextStyle(
//                       color: AppColors.textSecond,
//                       fontSize: 11,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//     actions: [
//       Padding(
//         padding: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
//         child: Row(
//           children: [
//             const Text(
//               'Audit Bill',
//               style: TextStyle(
//                 fontSize: 12,
//                 color: AppColors.textSecond,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//             const SizedBox(width: 6),
//             Transform.scale(
//               scale: 0.8,
//               child: Switch(
//                 value: rec?['auditBill'] == true,
//                 onChanged: (v) {},
//                 activeColor: AppColors.accentBlue,
//               ),
//             ),
//           ],
//         ),
//       ),
//     ],
//   );

//   // ── Top Cards ──────────────────────────────────────────────────────────────

//   Widget _buildTopCards(
//     Map<String, dynamic> rec,
//     String payee,
//     String payeeType,
//     String accNo,
//     String deptNo,
//     String type,
//     String date,
//     String dueDate,
//     double grandTotal,
//     ResponsiveHelper r,
//   ) {
//     return LayoutBuilder(
//       builder: (ctx, constraints) {
//         if (constraints.maxWidth > 600) {
//           return Row(
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: [
//               Expanded(child: _payerCard(payee, payeeType, accNo, r)),
//               const SizedBox(width: 10),
//               Expanded(child: _invoiceInfoCard(deptNo, type, date, dueDate, r)),
//               const SizedBox(width: 10),
//               _grandTotalCard(grandTotal, r),
//             ],
//           );
//         }
//         return Column(
//           children: [
//             Row(
//               children: [
//                 Expanded(child: _payerCard(payee, payeeType, accNo, r)),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: _invoiceInfoCard(deptNo, type, date, dueDate, r),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 10),
//             _grandTotalCard(grandTotal, r, fullWidth: true),
//           ],
//         );
//       },
//     );
//   }

//   Widget _payerCard(
//     String payee,
//     String payeeType,
//     String accNo,
//     ResponsiveHelper r,
//   ) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: _cardDeco(),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               const Text(
//                 'PAYER DETAILS',
//                 style: TextStyle(
//                   fontSize: 10,
//                   fontWeight: FontWeight.w700,
//                   color: AppColors.textMuted,
//                   letterSpacing: 0.5,
//                 ),
//               ),
//               const Spacer(),
//               Container(
//                 width: 28,
//                 height: 28,
//                 decoration: BoxDecoration(
//                   color: AppColors.bgItem,
//                   shape: BoxShape.circle,
//                 ),
//                 child: const Icon(
//                   Icons.person_outline,
//                   size: 16,
//                   color: AppColors.textSecond,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 10),
//           Text(
//             payee,
//             style: const TextStyle(
//               fontSize: 15,
//               fontWeight: FontWeight.w800,
//               color: AppColors.textPrimary,
//             ),
//             maxLines: 2,
//             overflow: TextOverflow.ellipsis,
//           ),
//           const SizedBox(height: 4),
//           Text(
//             payeeType,
//             style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
//           ),
//           if (accNo != 'N/A') ...[
//             const SizedBox(height: 6),
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
//               decoration: BoxDecoration(
//                 color: AppColors.bgItem,
//                 borderRadius: BorderRadius.circular(20),
//                 border: Border.all(
//                   color: AppColors.borderColor.withOpacity(0.3),
//                 ),
//               ),
//               child: Text(
//                 accNo,
//                 style: const TextStyle(
//                   fontSize: 10,
//                   fontWeight: FontWeight.w700,
//                   color: AppColors.textSecond,
//                 ),
//               ),
//             ),
//           ],
//         ],
//       ),
//     );
//   }

//   Widget _invoiceInfoCard(
//     String deptNo,
//     String type,
//     String date,
//     String dueDate,
//     ResponsiveHelper r,
//   ) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: _cardDeco(),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Text(
//                 type.isEmpty ? 'INFO' : '${type.toUpperCase()} INFO',
//                 style: const TextStyle(
//                   fontSize: 10,
//                   fontWeight: FontWeight.w700,
//                   color: AppColors.textMuted,
//                   letterSpacing: 0.5,
//                 ),
//               ),
//               const Spacer(),
//               Container(
//                 width: 28,
//                 height: 28,
//                 decoration: BoxDecoration(
//                   color: AppColors.bgItem,
//                   shape: BoxShape.circle,
//                 ),
//                 child: const Icon(
//                   Icons.description_outlined,
//                   size: 16,
//                   color: AppColors.textSecond,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 10),
//           Text(
//             deptNo,
//             style: const TextStyle(
//               fontSize: 15,
//               fontWeight: FontWeight.w800,
//               color: AppColors.textPrimary,
//             ),
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//           ),
//           const SizedBox(height: 4),
//           Text(
//             'Date: $date',
//             style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
//           ),
//           if (dueDate != 'N/A') ...[
//             const SizedBox(height: 2),
//             Text(
//               'Due: $dueDate',
//               style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
//             ),
//           ],
//         ],
//       ),
//     );
//   }

//   Widget _grandTotalCard(
//     double grandTotal,
//     ResponsiveHelper r, {
//     bool fullWidth = false,
//   }) {
//     return Container(
//       width: fullWidth ? double.infinity : null,
//       padding: const EdgeInsets.all(16),
//       decoration: _cardDeco(),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.end,
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           const Text(
//             'GRAND TOTAL',
//             style: TextStyle(
//               fontSize: 10,
//               fontWeight: FontWeight.w700,
//               color: AppColors.textMuted,
//               letterSpacing: 0.5,
//             ),
//           ),
//           const SizedBox(height: 8),
//           ShaderMask(
//             shaderCallback: (b) => AppColors.gradient.createShader(b),
//             blendMode: BlendMode.srcIn,
//             child: Text(
//               '₹${NumberFormat('#,##,###').format(grandTotal.toInt())}',
//               style: const TextStyle(
//                 fontSize: 28,
//                 fontWeight: FontWeight.w900,
//                 color: Colors.white,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── Items Card ─────────────────────────────────────────────────────────────

//   Widget _buildItemsCard(List items, ResponsiveHelper r) {
//     return Container(
//       decoration: _cardDeco(),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Header
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
//             decoration: BoxDecoration(
//               color: AppColors.bgItem,
//               borderRadius: const BorderRadius.only(
//                 topLeft: Radius.circular(14),
//                 topRight: Radius.circular(14),
//               ),
//             ),
//             child: Row(
//               children: [
//                 const Icon(
//                   Icons.list_alt_rounded,
//                   color: AppColors.textSecond,
//                   size: 17,
//                 ),
//                 const SizedBox(width: 8),
//                 Text(
//                   'Invoice Items',
//                   style: TextStyle(
//                     fontSize: r.getFontSize(14),
//                     fontWeight: FontWeight.w700,
//                     color: AppColors.textPrimary,
//                   ),
//                 ),
//                 const Spacer(),
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 10,
//                     vertical: 4,
//                   ),
//                   decoration: BoxDecoration(
//                     color: AppColors.accentBlue.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: Text(
//                     '${items.length} Item${items.length == 1 ? '' : 's'}',
//                     style: const TextStyle(
//                       fontSize: 11,
//                       fontWeight: FontWeight.w600,
//                       color: AppColors.accentBlue,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // Table header
//           if (items.isNotEmpty)
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
//               decoration: BoxDecoration(
//                 color: AppColors.bgMain,
//                 border: Border(
//                   bottom: BorderSide(
//                     color: AppColors.borderColor.withOpacity(0.2),
//                   ),
//                 ),
//               ),
//               child: Row(
//                 children: [
//                   _thText('S.NO', 40, r),
//                   _thText('ITEM NAME', null, r, flex: 3),
//                   _thText('UNIT', 50, r),
//                   _thText('QTY', 45, r, align: TextAlign.center),
//                   _thText('RATE', 60, r, align: TextAlign.right),
//                   _thText('TOTAL', 80, r, align: TextAlign.right),
//                 ],
//               ),
//             ),

//           // Rows
//           if (items.isEmpty)
//             Container(
//               padding: const EdgeInsets.symmetric(vertical: 32),
//               child: const Center(
//                 child: Column(
//                   children: [
//                     Icon(
//                       Icons.inbox_outlined,
//                       size: 36,
//                       color: AppColors.textMuted,
//                     ),
//                     SizedBox(height: 8),
//                     Text(
//                       'No items',
//                       style: TextStyle(color: AppColors.textMuted),
//                     ),
//                   ],
//                 ),
//               ),
//             )
//           else
//             ...List.generate(items.length, (i) {
//               final item = items[i] as Map<String, dynamic>;
//               final totalCost =
//                   double.tryParse((item['totalCost'] ?? 0).toString()) ?? 0.0;
//               return Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 14,
//                   vertical: 12,
//                 ),
//                 decoration: BoxDecoration(
//                   border: Border(
//                     bottom: BorderSide(
//                       color: i < items.length - 1
//                           ? AppColors.borderColor.withOpacity(0.1)
//                           : Colors.transparent,
//                     ),
//                   ),
//                 ),
//                 child: Row(
//                   children: [
//                     SizedBox(
//                       width: 40,
//                       child: Text(
//                         '${i + 1}',
//                         style: TextStyle(
//                           fontSize: r.getFontSize(12),
//                           color: AppColors.textMuted,
//                         ),
//                       ),
//                     ),
//                     Expanded(
//                       flex: 3,
//                       child: Text(
//                         item['itemName']?.toString() ?? '—',
//                         style: TextStyle(
//                           fontSize: r.getFontSize(13),
//                           color: AppColors.textPrimary,
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                     ),
//                     SizedBox(
//                       width: 50,
//                       child: Text(
//                         item['unit']?.toString().toUpperCase() ?? '—',
//                         style: TextStyle(
//                           fontSize: r.getFontSize(11),
//                           color: AppColors.textMuted,
//                         ),
//                       ),
//                     ),
//                     SizedBox(
//                       width: 45,
//                       child: Text(
//                         '${item['quantity'] ?? 0}',
//                         textAlign: TextAlign.center,
//                         style: TextStyle(
//                           fontSize: r.getFontSize(12),
//                           color: AppColors.textPrimary,
//                         ),
//                       ),
//                     ),
//                     SizedBox(
//                       width: 60,
//                       child: Text(
//                         '${item['rate'] ?? 0}',
//                         textAlign: TextAlign.right,
//                         style: TextStyle(
//                           fontSize: r.getFontSize(12),
//                           color: AppColors.textSecond,
//                         ),
//                       ),
//                     ),
//                     SizedBox(
//                       width: 80,
//                       child: Text(
//                         '₹${totalCost.toStringAsFixed(0)}',
//                         textAlign: TextAlign.right,
//                         style: TextStyle(
//                           fontSize: r.getFontSize(13),
//                           fontWeight: FontWeight.w700,
//                           color: AppColors.textPrimary,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               );
//             }),
//         ],
//       ),
//     );
//   }

//   // ── Shared Helpers ─────────────────────────────────────────────────────────

//   BoxDecoration _cardDeco() => BoxDecoration(
//     color: AppColors.bgSurface,
//     borderRadius: BorderRadius.circular(14),
//     border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
//     boxShadow: [
//       BoxShadow(
//         color: AppColors.accentBlue.withOpacity(0.05),
//         blurRadius: 8,
//         offset: const Offset(0, 2),
//       ),
//     ],
//   );

//   Widget _thText(
//     String label,
//     double? width,
//     ResponsiveHelper r, {
//     int? flex,
//     TextAlign align = TextAlign.left,
//   }) {
//     final text = Text(
//       label,
//       textAlign: align,
//       style: TextStyle(
//         fontSize: r.getFontSize(10),
//         fontWeight: FontWeight.w700,
//         color: AppColors.textSecond,
//         letterSpacing: 0.3,
//       ),
//     );
//     if (flex != null) return Expanded(flex: flex, child: text);
//     return SizedBox(width: width, child: text);
//   }
// }
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/services/accounting/accounts_service.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';

class AccountDetailPage extends StatefulWidget {
  final String recordId;
  const AccountDetailPage({Key? key, required this.recordId}) : super(key: key);

  @override
  State<AccountDetailPage> createState() => _AccountDetailPageState();
}

class _AccountDetailPageState extends State<AccountDetailPage> {
  bool _loading = true;
  Map<String, dynamic>? _record;
  bool _auditEnabled = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await AccountsService.getSingleRecord(id: widget.recordId);
      if (res.success) {
        setState(() {
          _record = res.data;
          // Restore audit state from data if available
          _auditEnabled = res.data?['auditBill'] == true;
          _loading = false;
        });
      } else {
        setState(() => _loading = false);
        _snack(res.message, isError: true);
      }
    } catch (e) {
      setState(() => _loading = false);
      _snack('Error: $e', isError: true);
    }
  }

  void _snack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontFamily: 'Poppins')),
        backgroundColor: isError ? Colors.red.shade600 : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  String _fmtDate(dynamic raw) {
    if (raw == null) return 'N/A';
    try {
      return DateFormat('d-M-yyyy').format(DateTime.parse(raw.toString()));
    } catch (_) {
      return raw.toString();
    }
  }

  // ══════════════════════════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);

    if (_loading) {
      return const Scaffold(
        backgroundColor: AppColors.bgItem,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.accentBlue),
        ),
      );
    }

    if (_record == null) {
      return Scaffold(
        backgroundColor: AppColors.bgItem,
        appBar: _buildAppBar(r, null),
        body: const Center(
          child: Text(
            'Record not found',
            style: TextStyle(fontFamily: 'Poppins', color: AppColors.textMuted),
          ),
        ),
      );
    }

    final rec = _record!;
    final person = rec['person'] as Map<String, dynamic>?;
    final source = rec['sourceDetails'] as Map<String, dynamic>?;

    final accNo =
        rec['recordNumber']?.toString() ??
        rec['accountingRecordNo']?.toString() ??
        'N/A';
    final deptNo =
        source?['deptNumber']?.toString() ??
        rec['departmentRecordNo']?.toString() ??
        'N/A';
    final payee =
        person?['name']?.toString() ??
        rec['vendorName']?.toString() ??
        rec['customerName']?.toString() ??
        'Unknown Payee';
    final payeeType = (rec['vendorName'] != null) ? 'Vendor' : 'Customer';
    final type = rec['type']?.toString() ?? '';
    final date = _fmtDate(
      source?['deptGeneratedDate'] ??
          rec['date'] ??
          rec['invoiceDate'] ??
          rec['createdAt'],
    );
    final dueDate = _fmtDate(source?['deptDueDate']);
    final rawAmount =
        source?['grandTotal'] ?? rec['grandTotal'] ?? rec['amount'] ?? 0;
    final grandTotal = double.tryParse(rawAmount.toString()) ?? 0.0;
    final List items =
        (source?['items'] as List?) ?? (rec['items'] as List?) ?? [];
    final status = rec['status']?.toString() ?? 'pending';

    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: _buildAppBar(r, rec),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(r.getSpacing(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Top info cards row ───────────────────────────
              _buildTopCards(
                payee,
                payeeType,
                accNo,
                deptNo,
                type,
                date,
                dueDate,
                grandTotal,
                r,
              ),
              const SizedBox(height: 14),

              // ── Items table ──────────────────────────────────
              _buildItemsCard(items, r),
              const SizedBox(height: 14),

              // ── Audit Ledger — only when toggled on ──────────
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.15),
                      end: Offset.zero,
                    ).animate(anim),
                    child: child,
                  ),
                ),
                child: _auditEnabled
                    ? _buildAuditLedger(
                        accNo: accNo,
                        deptNo: deptNo,
                        type: type,
                        date: date,
                        grandTotal: grandTotal,
                        status: status,
                        r: r,
                      )
                    : const SizedBox.shrink(),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────

  AppBar _buildAppBar(ResponsiveHelper r, Map<String, dynamic>? rec) => AppBar(
    backgroundColor: AppColors.bgItem,
    elevation: 0,
    titleSpacing: 0,
    leading: IconButton(
      icon: const Icon(
        Icons.arrow_back_ios_new,
        color: AppColors.textPrimary,
        size: 18,
      ),
      onPressed: () => Navigator.pop(context),
    ),
    title: rec == null
        ? const Text(
            'Record Detail',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                rec['recordNumber']?.toString() ??
                    rec['accountingRecordNo']?.toString() ??
                    'Record',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Created on ${_fmtDate(rec['createdAt'])} via ',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      color: AppColors.textMuted,
                      fontSize: 11,
                    ),
                  ),
                  ShaderMask(
                    shaderCallback: (b) => AppColors.gradient.createShader(b),
                    child: Text(
                      rec['type']?.toString() ?? '',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
    actions: [
      // Audit Bill toggle
      Padding(
        padding: const EdgeInsets.only(right: 14, top: 8, bottom: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.receipt_long_outlined,
              size: 15,
              color: AppColors.textSecond,
            ),
            const SizedBox(width: 5),
            const Text(
              'Audit Bill',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                color: AppColors.textSecond,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 6),
            Transform.scale(
              scale: 0.82,
              child: Switch(
                value: _auditEnabled,
                onChanged: (v) => setState(() => _auditEnabled = v),
                activeColor: AppColors.accentBlue,
                activeTrackColor: AppColors.accentBlue.withOpacity(0.3),
                inactiveThumbColor: AppColors.textMuted,
                inactiveTrackColor: AppColors.borderColor.withOpacity(0.3),
              ),
            ),
          ],
        ),
      ),
    ],
  );

  // ── Top Cards ──────────────────────────────────────────────────────────────

  Widget _buildTopCards(
    String payee,
    String payeeType,
    String accNo,
    String deptNo,
    String type,
    String date,
    String dueDate,
    double grandTotal,
    ResponsiveHelper r,
  ) {
    return Column(
      children: [
        Row(
          children: [
            // Payer
            Expanded(child: _payerCard(payee, payeeType, accNo, r)),
            const SizedBox(width: 10),
            // Invoice info
            Expanded(child: _invoiceInfoCard(deptNo, type, date, dueDate, r)),
          ],
        ),
        const SizedBox(height: 10),
        // Grand total — full width
        _grandTotalCard(grandTotal, r),
      ],
    );
  }

  Widget _payerCard(
    String payee,
    String payeeType,
    String accNo,
    ResponsiveHelper r,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDeco(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'PAYER DETAILS',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                  letterSpacing: 0.5,
                ),
              ),
              const Spacer(),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.bgItem,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_outline,
                  size: 16,
                  color: AppColors.textSecond,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            payee,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            payeeType,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              color: AppColors.textMuted,
            ),
          ),
          if (accNo != 'N/A') ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.bgItem,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.borderColor.withOpacity(0.3),
                ),
              ),
              child: Text(
                accNo,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecond,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _invoiceInfoCard(
    String deptNo,
    String type,
    String date,
    String dueDate,
    ResponsiveHelper r,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDeco(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                type.isEmpty ? 'INFO' : '${type.toUpperCase()} INFO',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                  letterSpacing: 0.5,
                ),
              ),
              const Spacer(),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.bgItem,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.description_outlined,
                  size: 16,
                  color: AppColors.textSecond,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            deptNo,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            'Date: $date',
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              color: AppColors.textMuted,
            ),
          ),
          if (dueDate != 'N/A') ...[
            const SizedBox(height: 2),
            Text(
              'Due: $dueDate',
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _grandTotalCard(double grandTotal, ResponsiveHelper r) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        gradient: AppColors.gradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentBlue.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'GRAND TOTAL',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Colors.white70,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Invoice Value',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: Colors.white60,
                ),
              ),
            ],
          ),
          Text(
            '₹${NumberFormat('#,##,###').format(grandTotal.toInt())}',
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 30,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  // ── Items Card ─────────────────────────────────────────────────────────────

  Widget _buildItemsCard(List items, ResponsiveHelper r) {
    return Container(
      decoration: _cardDeco(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.bgItem,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(14),
                topRight: Radius.circular(14),
              ),
            ),
            child: Row(
              children: [
                ShaderMask(
                  shaderCallback: (b) => AppColors.gradient.createShader(b),
                  blendMode: BlendMode.srcIn,
                  child: const Icon(
                    Icons.list_alt_rounded,
                    color: Colors.white,
                    size: 17,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Invoice Items',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(14),
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accentBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${items.length} Item${items.length == 1 ? '' : 's'}',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accentBlue,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Table header
          if (items.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                border: Border(
                  bottom: BorderSide(
                    color: AppColors.borderColor.withOpacity(0.2),
                  ),
                ),
              ),
              child: Row(
                children: [
                  _th('S.NO', w: 36, r: r),
                  _th('ITEM NAME', flex: 3, r: r),
                  _th('UNIT', w: 48, r: r),
                  _th('QTY', w: 44, r: r, align: TextAlign.center),
                  _th('RATE', w: 56, r: r, align: TextAlign.right),
                  _th('TOTAL COST', w: 82, r: r, align: TextAlign.right),
                ],
              ),
            ),

          // Empty state
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Column(
                  children: [
                    ShaderMask(
                      shaderCallback: (b) => AppColors.gradient.createShader(b),
                      child: const Icon(
                        Icons.inbox_outlined,
                        size: 36,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'No items',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...List.generate(items.length, (i) {
              final item = items[i] as Map<String, dynamic>;
              final totalCost =
                  double.tryParse((item['totalCost'] ?? 0).toString()) ?? 0.0;
              final isLast = i == items.length - 1;
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 13,
                ),
                decoration: BoxDecoration(
                  color: i.isOdd
                      ? AppColors.bgItem.withOpacity(0.4)
                      : Colors.white,
                  border: Border(
                    bottom: BorderSide(
                      color: isLast
                          ? Colors.transparent
                          : AppColors.borderColor.withOpacity(0.1),
                    ),
                  ),
                  borderRadius: isLast
                      ? const BorderRadius.only(
                          bottomLeft: Radius.circular(14),
                          bottomRight: Radius.circular(14),
                        )
                      : BorderRadius.zero,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 36,
                      child: Text(
                        '${i + 1}',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(12),
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        item['itemName']?.toString() ?? '—',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(13),
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 48,
                      child: Text(
                        item['unit']?.toString().toUpperCase() ?? '—',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(11),
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 44,
                      child: Text(
                        '${item['quantity'] ?? 0}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(12),
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 56,
                      child: Text(
                        '${item['rate'] ?? 0}',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(12),
                          color: AppColors.textSecond,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 82,
                      child: ShaderMask(
                        shaderCallback: (b) =>
                            AppColors.gradient.createShader(b),
                        blendMode: BlendMode.srcIn,
                        child: Text(
                          '₹${totalCost.toStringAsFixed(0)}',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: r.getFontSize(13),
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  // ── Audit Ledger Card ──────────────────────────────────────────────────────

  Widget _buildAuditLedger({
    required String accNo,
    required String deptNo,
    required String type,
    required String date,
    required double grandTotal,
    required String status,
    required ResponsiveHelper r,
  }) {
    final statusColor = _statusColor(status);

    return Container(
      key: const ValueKey('audit_ledger'),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.accentBlue.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentBlue.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ──────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: BoxDecoration(
              gradient: AppColors.gradient,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.receipt_long_outlined,
                  color: Colors.white,
                  size: 18,
                ),
                const SizedBox(width: 10),
                const Text(
                  'AUDIT LEDGER',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 1.0,
                  ),
                ),
                const Spacer(),
                // Record number badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    accNo,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Status badge ───────────────────────────
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: statusColor.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: statusColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'STATUS: ${status.toUpperCase()}',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: statusColor,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),
                const Divider(height: 1, color: Color(0xFFEEEEEE)),
                const SizedBox(height: 16),

                // ── Source info ────────────────────────────
                Row(
                  children: [
                    const Icon(
                      Icons.description_outlined,
                      size: 13,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'SOURCE: ${type.toUpperCase()}',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textMuted,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  deptNo,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(15),
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),

                // ── Date + Grand Total row ─────────────────
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.bgItem,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.borderColor.withOpacity(0.15),
                    ),
                  ),
                  child: Row(
                    children: [
                      // Date
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'DATE',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textMuted,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              date,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: r.getFontSize(13),
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 36,
                        color: AppColors.borderColor.withOpacity(0.3),
                      ),
                      const SizedBox(width: 14),
                      // Grand Total
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            'GRAND TOTAL',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textMuted,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          ShaderMask(
                            shaderCallback: (b) =>
                                AppColors.gradient.createShader(b),
                            child: Text(
                              '₹${NumberFormat('#,##,###').format(grandTotal.toInt())}',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: r.getFontSize(15),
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

                const SizedBox(height: 12),
                const Divider(height: 1, color: Color(0xFFEEEEEE)),
                const SizedBox(height: 12),

                // ── Total Value footer ─────────────────────
                Row(
                  children: [
                    const Icon(
                      Icons.account_balance_outlined,
                      size: 14,
                      color: AppColors.textSecond,
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'TOTAL VALUE',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecond,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const Spacer(),
                    ShaderMask(
                      shaderCallback: (b) => AppColors.gradient.createShader(b),
                      child: Text(
                        '₹${NumberFormat('#,##,###').format(grandTotal.toInt())}',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(16),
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
        ],
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return const Color(0xFF10B981);
      case 'overdue':
        return Colors.red;
      case 'pending':
      default:
        return const Color(0xFFF59E0B);
    }
  }

  BoxDecoration _cardDeco() => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(14),
    border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.04),
        blurRadius: 8,
        offset: const Offset(0, 2),
      ),
    ],
  );

  Widget _th(
    String label, {
    double? w,
    int? flex,
    TextAlign align = TextAlign.left,
    required ResponsiveHelper r,
  }) {
    final t = Text(
      label,
      textAlign: align,
      style: TextStyle(
        fontFamily: 'Poppins',
        fontSize: r.getFontSize(10),
        fontWeight: FontWeight.w700,
        color: AppColors.textSecond,
        letterSpacing: 0.3,
      ),
    );
    if (flex != null) return Expanded(flex: flex, child: t);
    return SizedBox(width: w, child: t);
  }
}
