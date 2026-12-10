// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'bill_templates_page.dart';
// import 'create_bill_page.dart';
// // import your BillPdf service here:
// // import 'package:vertical_living/services/accounting/bill_pdf_service.dart';

// class DesignBillsPage extends StatefulWidget {
//   final String organizationId;
//   const DesignBillsPage({Key? key, required this.organizationId})
//     : super(key: key);

//   @override
//   State<DesignBillsPage> createState() => _DesignBillsPageState();
// }

// class _DesignBillsPageState extends State<DesignBillsPage> {
//   late Future<List<Map<String, dynamic>>> _billsFuture;
//   bool _filtersExpanded = false;

//   final _searchCtrl = TextEditingController();
//   final _projectIdCtrl = TextEditingController();
//   DateTime? _fromDate;
//   DateTime? _toDate;
//   String _sortBy = 'createdAt';
//   String _sortOrder = 'desc';

//   int _page = 1;
//   bool _hasMore = true;
//   final List<Map<String, dynamic>> _bills = [];

//   @override
//   void initState() {
//     super.initState();
//     _loadBills();
//   }

//   @override
//   void dispose() {
//     _searchCtrl.dispose();
//     _projectIdCtrl.dispose();
//     super.dispose();
//   }

//   void _loadBills() {
//     setState(() {
//       _billsFuture = _fetchBills();
//     });
//   }

//   Future<List<Map<String, dynamic>>> _fetchBills() async {
//     // Replace with actual API call:
//     // final res = await BillPdfService.getAllBills(
//     //   organizationId: widget.organizationId,
//     //   page: _page,
//     //   limit: 20,
//     //   search: _searchCtrl.text.trim().isEmpty ? null : _searchCtrl.text.trim(),
//     //   sortBy: _sortBy,
//     //   sortOrder: _sortOrder,
//     //   createdFromDate: _fromDate != null ? DateFormat('yyyy-MM-dd').format(_fromDate!) : null,
//     //   createdToDate: _toDate != null ? DateFormat('yyyy-MM-dd').format(_toDate!) : null,
//     // );
//     // if (res.success) return List<Map<String,dynamic>>.from(res.data!['bills'] ?? []);
//     return [];
//   }

//   void _clearFilters() {
//     setState(() {
//       _searchCtrl.clear();
//       _projectIdCtrl.clear();
//       _fromDate = null;
//       _toDate = null;
//       _sortBy = 'createdAt';
//       _sortOrder = 'desc';
//       _page = 1;
//     });
//     _loadBills();
//   }

//   bool get _hasActiveFilters =>
//       _searchCtrl.text.trim().isNotEmpty ||
//       _projectIdCtrl.text.trim().isNotEmpty ||
//       _fromDate != null ||
//       _toDate != null ||
//       _sortBy != 'createdAt' ||
//       _sortOrder != 'desc';

//   Future<DateTime?> _pickDate(DateTime? initial) => showDatePicker(
//     context: context,
//     initialDate: initial ?? DateTime.now(),
//     firstDate: DateTime(2020),
//     lastDate: DateTime(2100),
//     builder: (ctx, child) => Theme(
//       data: ThemeData.light().copyWith(
//         colorScheme: const ColorScheme.light(primary: AppColors.accentBlue),
//       ),
//       child: child!,
//     ),
//   );

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);
//     return Scaffold(
//       backgroundColor: AppColors.bgItem,
//       appBar: _buildAppBar(r),
//       body: SafeArea(
//         child: FutureBuilder<List<Map<String, dynamic>>>(
//           future: _billsFuture,
//           builder: (context, snapshot) {
//             final bills = snapshot.data ?? [];
//             return Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // ── Left: Filters ──────────────────────────────────────────
//                 _buildFiltersPanel(r),
//                 // ── Right: Bill list ───────────────────────────────────────
//                 Expanded(
//                   child: snapshot.connectionState == ConnectionState.waiting
//                       ? const Center(
//                           child: CircularProgressIndicator(
//                             color: AppColors.accentBlue,
//                           ),
//                         )
//                       : bills.isEmpty
//                       ? _buildEmpty(r)
//                       : _buildBillList(bills, r),
//                 ),
//               ],
//             );
//           },
//         ),
//       ),
//     );
//   }

//   // ── AppBar ─────────────────────────────────────────────────────────────────

//   AppBar _buildAppBar(ResponsiveHelper r) => AppBar(
//     backgroundColor: AppColors.bgSurface,
//     elevation: 0,
//     surfaceTintColor: Colors.transparent,
//     titleSpacing: 0,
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
//     title: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         const Text(
//           'Bill Designs',
//           style: TextStyle(
//             fontSize: 17,
//             fontWeight: FontWeight.w700,
//             color: AppColors.textPrimary,
//           ),
//           maxLines: 1,
//           overflow: TextOverflow.ellipsis,
//         ),
//         Row(
//           mainAxisSize: MainAxisSize.min,
//           children: const [
//             Text(
//               'Account',
//               style: TextStyle(color: AppColors.textMuted, fontSize: 11),
//             ),
//             Icon(Icons.chevron_right, color: AppColors.textMuted, size: 14),
//             Text(
//               'Design Bill',
//               style: TextStyle(color: AppColors.textMuted, fontSize: 11),
//             ),
//           ],
//         ),
//       ],
//     ),
//     actions: [
//       // Create Bill
//       GestureDetector(
//         onTap: () async {
//           final result = await Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (_) =>
//                   CreateBillPage(organizationId: widget.organizationId),
//             ),
//           );
//           if (result == true) _loadBills();
//         },
//         child: Container(
//           margin: const EdgeInsets.only(right: 8, top: 10, bottom: 10),
//           padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//           decoration: BoxDecoration(
//             gradient: AppColors.gradient,
//             borderRadius: BorderRadius.circular(8),
//             boxShadow: [
//               BoxShadow(
//                 color: AppColors.accentBlue.withOpacity(0.3),
//                 blurRadius: 6,
//                 offset: const Offset(0, 2),
//               ),
//             ],
//           ),
//           child: const Row(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Icon(Icons.add, color: Colors.white, size: 15),
//               SizedBox(width: 4),
//               Text(
//                 'Create Bill',
//                 style: TextStyle(
//                   fontSize: 12,
//                   fontWeight: FontWeight.w600,
//                   color: Colors.white,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//       // Bill Template
//       GestureDetector(
//         onTap: () {
//           Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (_) =>
//                   BillTemplatesPage(organizationId: widget.organizationId),
//             ),
//           );
//         },
//         child: Container(
//           margin: const EdgeInsets.only(right: 14, top: 10, bottom: 10),
//           padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//           decoration: BoxDecoration(
//             color: AppColors.bgCard,
//             borderRadius: BorderRadius.circular(8),
//             border: Border.all(color: AppColors.borderColor.withOpacity(0.3)),
//           ),
//           child: const Row(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Icon(
//                 Icons.description_outlined,
//                 color: AppColors.textSecond,
//                 size: 15,
//               ),
//               SizedBox(width: 4),
//               Text(
//                 'Bill Template',
//                 style: TextStyle(
//                   fontSize: 12,
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.textPrimary,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     ],
//   );

//   // ── Filters Panel ──────────────────────────────────────────────────────────

//   Widget _buildFiltersPanel(ResponsiveHelper r) {
//     return Container(
//       width: 220,
//       color: AppColors.bgSurface,
//       child: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Header
//             Row(
//               children: [
//                 Container(
//                   width: 28,
//                   height: 28,
//                   decoration: BoxDecoration(
//                     gradient: AppColors.gradient,
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: const Icon(
//                     Icons.filter_list,
//                     color: Colors.white,
//                     size: 15,
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 const Text(
//                   'Filters',
//                   style: TextStyle(
//                     fontSize: 14,
//                     fontWeight: FontWeight.w700,
//                     color: AppColors.textPrimary,
//                   ),
//                 ),
//                 const Spacer(),
//                 if (_hasActiveFilters)
//                   GestureDetector(
//                     onTap: _clearFilters,
//                     child: const Text(
//                       'Clear',
//                       style: TextStyle(
//                         fontSize: 11,
//                         color: Colors.red,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ),
//               ],
//             ),
//             const SizedBox(height: 16),
//             const Divider(height: 1, color: Color(0xFFEEEEEE)),
//             const SizedBox(height: 16),

//             // Search
//             _filterLabel('SEARCH'),
//             const SizedBox(height: 6),
//             _searchField(_searchCtrl, 'Customer or Bill #...'),
//             const SizedBox(height: 14),

//             // Project ID
//             _filterLabel('PROJECT ID'),
//             const SizedBox(height: 6),
//             _searchField(_projectIdCtrl, 'Filter by Project ID'),
//             const SizedBox(height: 14),

//             // Date Range
//             _filterLabel('DATE RANGE'),
//             const SizedBox(height: 6),
//             _datePickerField(
//               date: _fromDate,
//               hint: 'From date',
//               onTap: () async {
//                 final d = await _pickDate(_fromDate);
//                 if (d != null) setState(() => _fromDate = d);
//               },
//             ),
//             const SizedBox(height: 8),
//             _datePickerField(
//               date: _toDate,
//               hint: 'To date',
//               onTap: () async {
//                 final d = await _pickDate(_toDate);
//                 if (d != null) setState(() => _toDate = d);
//               },
//             ),
//             const SizedBox(height: 14),

//             // Sort By
//             _filterLabel('SORT BY'),
//             const SizedBox(height: 6),
//             _filterDropdown(
//               value: _sortBy,
//               items: const ['createdAt', 'customerName'],
//               labels: const ['Created', 'Customer'],
//               onChanged: (v) => setState(() => _sortBy = v!),
//             ),
//             const SizedBox(height: 8),
//             _filterDropdown(
//               value: _sortOrder,
//               items: const ['desc', 'asc'],
//               labels: const ['Newest', 'Oldest'],
//               onChanged: (v) => setState(() => _sortOrder = v!),
//             ),
//             const SizedBox(height: 20),

//             // Apply
//             GestureDetector(
//               onTap: () {
//                 setState(() => _page = 1);
//                 _loadBills();
//               },
//               child: Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.symmetric(vertical: 11),
//                 decoration: BoxDecoration(
//                   gradient: AppColors.gradient,
//                   borderRadius: BorderRadius.circular(10),
//                   boxShadow: [
//                     BoxShadow(
//                       color: AppColors.accentBlue.withOpacity(0.3),
//                       blurRadius: 6,
//                       offset: const Offset(0, 2),
//                     ),
//                   ],
//                 ),
//                 child: const Center(
//                   child: Text(
//                     'Apply',
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontSize: 13,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _filterLabel(String label) => Text(
//     label,
//     style: const TextStyle(
//       fontSize: 10,
//       fontWeight: FontWeight.w700,
//       color: AppColors.textMuted,
//       letterSpacing: 0.6,
//     ),
//   );

//   Widget _searchField(TextEditingController ctrl, String hint) => Container(
//     decoration: BoxDecoration(
//       color: AppColors.bgCard,
//       borderRadius: BorderRadius.circular(8),
//       border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
//     ),
//     child: TextField(
//       controller: ctrl,
//       style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
//       decoration: InputDecoration(
//         hintText: hint,
//         hintStyle: const TextStyle(fontSize: 12, color: AppColors.textMuted),
//         prefixIcon: const Icon(
//           Icons.search,
//           size: 14,
//           color: AppColors.textMuted,
//         ),
//         border: InputBorder.none,
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 10,
//           vertical: 10,
//         ),
//         isDense: true,
//       ),
//       onSubmitted: (_) => _loadBills(),
//     ),
//   );

//   Widget _datePickerField({
//     required DateTime? date,
//     required String hint,
//     required VoidCallback onTap,
//   }) => GestureDetector(
//     onTap: onTap,
//     child: Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
//       decoration: BoxDecoration(
//         color: AppColors.bgCard,
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
//       ),
//       child: Row(
//         children: [
//           const Icon(
//             Icons.calendar_today_outlined,
//             size: 13,
//             color: AppColors.textMuted,
//           ),
//           const SizedBox(width: 6),
//           Flexible(
//             child: Text(
//               date != null ? DateFormat('dd-MM-yyyy').format(date) : hint,
//               style: TextStyle(
//                 fontSize: 12,
//                 color: date != null
//                     ? AppColors.textPrimary
//                     : AppColors.textMuted,
//               ),
//               overflow: TextOverflow.ellipsis,
//             ),
//           ),
//         ],
//       ),
//     ),
//   );

//   Widget _filterDropdown({
//     required String value,
//     required List<String> items,
//     required List<String> labels,
//     required ValueChanged<String?> onChanged,
//   }) => Container(
//     padding: const EdgeInsets.symmetric(horizontal: 10),
//     decoration: BoxDecoration(
//       color: AppColors.bgCard,
//       borderRadius: BorderRadius.circular(8),
//       border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
//     ),
//     child: DropdownButtonHideUnderline(
//       child: DropdownButton<String>(
//         value: value,
//         isExpanded: true,
//         dropdownColor: Colors.white,
//         style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
//         icon: const Icon(
//           Icons.keyboard_arrow_down_rounded,
//           color: AppColors.textSecond,
//           size: 18,
//         ),
//         items: List.generate(
//           items.length,
//           (i) => DropdownMenuItem(
//             value: items[i],
//             child: Text(
//               labels[i],
//               style: const TextStyle(
//                 fontSize: 12,
//                 color: AppColors.textPrimary,
//               ),
//             ),
//           ),
//         ),
//         onChanged: onChanged,
//       ),
//     ),
//   );

//   // ── Bill List ──────────────────────────────────────────────────────────────

//   Widget _buildBillList(List<Map<String, dynamic>> bills, ResponsiveHelper r) {
//     return ListView.builder(
//       padding: const EdgeInsets.all(16),
//       itemCount: bills.length + 1,
//       itemBuilder: (_, i) {
//         if (i == bills.length) {
//           return Padding(
//             padding: const EdgeInsets.symmetric(vertical: 20),
//             child: Center(
//               child: Text(
//                 'End of list',
//                 style: TextStyle(
//                   fontSize: r.getFontSize(12),
//                   color: AppColors.textMuted,
//                 ),
//               ),
//             ),
//           );
//         }
//         return _buildBillCard(bills[i], i, r);
//       },
//     );
//   }

//   Widget _buildBillCard(
//     Map<String, dynamic> bill,
//     int idx,
//     ResponsiveHelper r,
//   ) {
//     final customer = bill['customerName'] ?? '—';
//     final billNumber = bill['billNumber']?.toString() ?? '';
//     final createdAt = bill['createdAt'] != null
//         ? DateFormat('dd-MM-yyyy').format(DateTime.parse(bill['createdAt']))
//         : '—';

//     return Container(
//       margin: const EdgeInsets.only(bottom: 10),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(14),
//         border: Border(left: BorderSide(color: AppColors.accentBlue, width: 4)),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Material(
//         color: Colors.transparent,
//         borderRadius: BorderRadius.circular(14),
//         child: InkWell(
//           borderRadius: BorderRadius.circular(14),
//           onTap: () {
//             // Navigate to bill detail or view
//           },
//           child: Padding(
//             padding: const EdgeInsets.all(14),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   customer,
//                   style: const TextStyle(
//                     fontSize: 15,
//                     fontWeight: FontWeight.w700,
//                     color: AppColors.textPrimary,
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 if (billNumber.isNotEmpty)
//                   Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 8,
//                       vertical: 3,
//                     ),
//                     decoration: BoxDecoration(
//                       color: AppColors.bgItem,
//                       borderRadius: BorderRadius.circular(20),
//                       border: Border.all(
//                         color: AppColors.borderColor.withOpacity(0.3),
//                       ),
//                     ),
//                     child: Text(
//                       billNumber,
//                       style: const TextStyle(
//                         fontSize: 10,
//                         fontWeight: FontWeight.w700,
//                         color: AppColors.textSecond,
//                       ),
//                     ),
//                   ),
//                 const SizedBox(height: 8),
//                 Row(
//                   children: [
//                     const Icon(
//                       Icons.calendar_today_outlined,
//                       size: 12,
//                       color: AppColors.textMuted,
//                     ),
//                     const SizedBox(width: 4),
//                     Text(
//                       createdAt,
//                       style: const TextStyle(
//                         fontSize: 11,
//                         color: AppColors.textMuted,
//                       ),
//                     ),
//                     const Spacer(),
//                     GestureDetector(
//                       onTap: () => _confirmDelete(bill),
//                       child: Container(
//                         width: 28,
//                         height: 28,
//                         decoration: BoxDecoration(
//                           color: Colors.red.withOpacity(0.08),
//                           borderRadius: BorderRadius.circular(7),
//                         ),
//                         child: const Icon(
//                           Icons.delete_outline,
//                           color: Colors.red,
//                           size: 14,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildEmpty(ResponsiveHelper r) => Center(
//     child: Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         const Icon(
//           Icons.receipt_long_outlined,
//           size: 52,
//           color: AppColors.textMuted,
//         ),
//         const SizedBox(height: 14),
//         Text(
//           'No bills found',
//           style: TextStyle(
//             fontSize: r.getFontSize(15),
//             fontWeight: FontWeight.w600,
//             color: AppColors.textPrimary,
//           ),
//         ),
//         const SizedBox(height: 6),
//         Text(
//           'Tap Create Bill to add one',
//           style: TextStyle(
//             fontSize: r.getFontSize(12),
//             color: AppColors.textMuted,
//           ),
//         ),
//       ],
//     ),
//   );

//   Future<void> _confirmDelete(Map<String, dynamic> bill) async {
//     final ok = await showDialog<bool>(
//       context: context,
//       builder: (ctx) => Dialog(
//         backgroundColor: Colors.transparent,
//         insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
//         child: Container(
//           decoration: BoxDecoration(
//             color: AppColors.bgCard,
//             borderRadius: BorderRadius.circular(20),
//           ),
//           padding: const EdgeInsets.all(24),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Container(
//                 width: 50,
//                 height: 50,
//                 decoration: BoxDecoration(
//                   color: Colors.red.withOpacity(0.1),
//                   shape: BoxShape.circle,
//                 ),
//                 child: const Icon(
//                   Icons.delete_outline,
//                   color: Colors.red,
//                   size: 26,
//                 ),
//               ),
//               const SizedBox(height: 14),
//               const Text(
//                 'Delete Bill?',
//                 style: TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.textPrimary,
//                 ),
//               ),
//               const SizedBox(height: 8),
//               const Text(
//                 'This action cannot be undone.',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(fontSize: 13, color: AppColors.textSecond),
//               ),
//               const SizedBox(height: 24),
//               Row(
//                 children: [
//                   Expanded(
//                     child: OutlinedButton(
//                       onPressed: () => Navigator.pop(ctx, false),
//                       style: OutlinedButton.styleFrom(
//                         padding: const EdgeInsets.symmetric(vertical: 13),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         side: BorderSide(
//                           color: AppColors.borderColor.withOpacity(0.3),
//                         ),
//                       ),
//                       child: const Text(
//                         'Cancel',
//                         style: TextStyle(
//                           color: AppColors.textSecond,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: ElevatedButton(
//                       onPressed: () => Navigator.pop(ctx, true),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.red,
//                         elevation: 0,
//                         padding: const EdgeInsets.symmetric(vertical: 13),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                       ),
//                       child: const Text(
//                         'Delete',
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//     if (ok == true) {
//       // await BillPdfService.deleteBill(bill['_id'], widget.organizationId);
//       _loadBills();
//     }
//   }
// }
