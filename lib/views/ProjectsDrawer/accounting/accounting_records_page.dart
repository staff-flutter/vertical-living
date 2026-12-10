// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:vertical_living/services/accounting/accounts_service.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'accounting_record_detail_page.dart';

// class AccountingRecordsPage extends StatefulWidget {
//   final String organizationId;
//   const AccountingRecordsPage({Key? key, required this.organizationId})
//     : super(key: key);

//   @override
//   State<AccountingRecordsPage> createState() => _AccountingRecordsPageState();
// }

// class _AccountingRecordsPageState extends State<AccountingRecordsPage> {
//   bool _loading = false;
//   List<Map<String, dynamic>> _records = [];
//   bool _filtersExpanded = false;

//   final _searchCtrl = TextEditingController();
//   DateTime? _fromDate;
//   DateTime? _toDate;
//   String? _selectedSection;
//   String? _selectedStatus;
//   double _minAmount = 0;
//   double _maxAmount = 1000000;
//   static const double _absMin = 0;
//   static const double _absMax = 1000000;

//   int _page = 1;
//   bool _hasMore = true;

//   final List<String> _sectionOptions = [
//     'All Section',
//     'INVOICE',
//     'BILL',
//     'SUB CONTRACT',
//     'PROCUREMENT',
//     'VENDOR PAYMENT',
//   ];
//   final List<String> _statusOptions = [
//     'All Status',
//     'PENDING',
//     'APPROVED',
//     'REJECTED',
//     'PAID',
//   ];

//   int get _activeFilterCount {
//     int c = 0;
//     if (_searchCtrl.text.trim().isNotEmpty) c++;
//     if (_fromDate != null) c++;
//     if (_toDate != null) c++;
//     if (_selectedSection != null && _selectedSection != 'All Section') c++;
//     if (_selectedStatus != null && _selectedStatus != 'All Status') c++;
//     if (_minAmount != _absMin || _maxAmount != _absMax) c++;
//     return c;
//   }

//   @override
//   void initState() {
//     super.initState();
//     _load();
//   }

//   @override
//   void dispose() {
//     _searchCtrl.dispose();
//     super.dispose();
//   }

//   Future<void> _load({bool reset = true}) async {
//     if (reset) {
//       setState(() {
//         _loading = true;
//         _page = 1;
//         _hasMore = true;
//         _records = [];
//       });
//     }

//     try {
//       final response = await AccountsService.getAllRecords(
//         organizationId: widget.organizationId,
//         page: _page,
//         limit: 20,
//         search: _searchCtrl.text.trim().isEmpty
//             ? null
//             : _searchCtrl.text.trim(),
//         status: (_selectedStatus == null || _selectedStatus == 'All Status')
//             ? null
//             : _selectedStatus,
//         type: (_selectedSection == null || _selectedSection == 'All Section')
//             ? null
//             : _selectedSection,
//         minAmount: _minAmount.toInt(),
//         maxAmount: _maxAmount.toInt(),
//       );

//       if (response.success) {
//         final newRecords = List<Map<String, dynamic>>.from(
//           response.data?['records'] ?? [],
//         );
//         final pagination =
//             response.data?['pagination'] as Map<String, dynamic>? ?? {};
//         setState(() {
//           _records = reset ? newRecords : [..._records, ...newRecords];
//           _hasMore = pagination['hasNextPage'] == true;
//           _loading = false;
//         });
//       } else {
//         _showSnack(response.message, isError: true);
//         setState(() => _loading = false);
//       }
//     } catch (e) {
//       _showSnack('Error: $e', isError: true);
//       setState(() => _loading = false);
//     }
//   }

//   void _resetFilters() {
//     setState(() {
//       _searchCtrl.clear();
//       _fromDate = _toDate = null;
//       _selectedSection = null;
//       _selectedStatus = null;
//       _minAmount = _absMin;
//       _maxAmount = _absMax;
//     });
//     _load();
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

//   String _fmtDate(dynamic raw) {
//     if (raw == null) return 'N/A';
//     try {
//       return DateFormat('d-M-yyyy').format(DateTime.parse(raw.toString()));
//     } catch (_) {
//       return raw.toString();
//     }
//   }

//   Color _statusColor(String status) {
//     switch (status.toUpperCase()) {
//       case 'APPROVED':
//       case 'PAID':
//         return Colors.green;
//       case 'REJECTED':
//         return Colors.red;
//       default:
//         return Colors.orange;
//     }
//   }

//   IconData _sectionIcon(String type) {
//     switch (type.toUpperCase()) {
//       case 'INVOICE':
//         return Icons.receipt_outlined;
//       case 'BILL':
//         return Icons.description_outlined;
//       case 'SUB CONTRACT':
//         return Icons.handshake_outlined;
//       case 'PROCUREMENT':
//         return Icons.shopping_cart_outlined;
//       case 'VENDOR PAYMENT':
//         return Icons.payments_outlined;
//       default:
//         return Icons.folder_outlined;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);
//     final isWide = MediaQuery.of(context).size.width >= 700;

//     return Scaffold(
//       backgroundColor: AppColors.bgMain,
//       appBar: _buildAppBar(),
//       body: isWide
//           ? Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Container(
//                   width: 300,
//                   color: AppColors.bgSurface,
//                   child: SingleChildScrollView(
//                     child: _buildFilterPanel(r, compact: false),
//                   ),
//                 ),
//                 Container(
//                   width: 1,
//                   color: AppColors.borderColor.withOpacity(0.15),
//                 ),
//                 Expanded(child: _buildRecordList(r)),
//               ],
//             )
//           : Column(
//               children: [
//                 _buildFilterPanel(r, compact: true),
//                 Expanded(child: _buildRecordList(r)),
//               ],
//             ),
//     );
//   }

//   AppBar _buildAppBar() => AppBar(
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
//     title: const Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Records',
//           style: TextStyle(
//             fontSize: 17,
//             fontWeight: FontWeight.w700,
//             color: AppColors.textPrimary,
//           ),
//         ),
//         Text(
//           'Financial transactions & accounting',
//           style: TextStyle(color: AppColors.textMuted, fontSize: 11),
//         ),
//       ],
//     ),
//   );

//   // ── Filter Panel ───────────────────────────────────────────────────────────

//   Widget _buildFilterPanel(ResponsiveHelper r, {required bool compact}) {
//     final body = Padding(
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Search
//           TextField(
//             controller: _searchCtrl,
//             style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
//             decoration: InputDecoration(
//               hintText: 'Search Record No, Name...',
//               hintStyle: const TextStyle(
//                 color: AppColors.textMuted,
//                 fontSize: 13,
//               ),
//               prefixIcon: const Icon(
//                 Icons.search,
//                 color: AppColors.accentBlue,
//                 size: 18,
//               ),
//               filled: true,
//               fillColor: AppColors.bgItem,
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: BorderSide.none,
//               ),
//               focusedBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: const BorderSide(color: AppColors.accentBlue),
//               ),
//               contentPadding: const EdgeInsets.symmetric(vertical: 11),
//             ),
//           ),
//           const SizedBox(height: 12),

//           // Section
//           _filterLabel('Sections', r),
//           const SizedBox(height: 6),
//           _dropdownFilter(
//             _sectionOptions,
//             _selectedSection ?? 'All Section',
//             (v) => setState(
//               () => _selectedSection = v == 'All Section' ? null : v,
//             ),
//             r,
//           ),
//           const SizedBox(height: 12),

//           // Status
//           _filterLabel('Status', r),
//           const SizedBox(height: 6),
//           _dropdownFilter(
//             _statusOptions,
//             _selectedStatus ?? 'All Status',
//             (v) =>
//                 setState(() => _selectedStatus = v == 'All Status' ? null : v),
//             r,
//           ),
//           const SizedBox(height: 12),

//           // Date Range
//           _filterLabel('Date Range', r),
//           const SizedBox(height: 6),
//           Row(
//             children: [
//               Expanded(
//                 child: _dateChip('From', _fromDate, () async {
//                   final d = await _pickDate(_fromDate);
//                   if (d != null) setState(() => _fromDate = d);
//                 }, r),
//               ),
//               const SizedBox(width: 8),
//               Expanded(
//                 child: _dateChip('To', _toDate, () async {
//                   final d = await _pickDate(_toDate);
//                   if (d != null) setState(() => _toDate = d);
//                 }, r),
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),

//           // Amount Range
//           _filterLabel('Amount Range', r),
//           const SizedBox(height: 8),
//           SliderTheme(
//             data: SliderTheme.of(context).copyWith(
//               activeTrackColor: AppColors.accentBlue,
//               inactiveTrackColor: AppColors.bgItem,
//               thumbColor: AppColors.accentBlue,
//               overlayColor: AppColors.accentBlue.withOpacity(0.1),
//               rangeThumbShape: const RoundRangeSliderThumbShape(
//                 enabledThumbRadius: 8,
//               ),
//             ),
//             child: RangeSlider(
//               values: RangeValues(_minAmount, _maxAmount),
//               min: _absMin,
//               max: _absMax,
//               divisions: 100,
//               onChanged: (v) => setState(() {
//                 _minAmount = v.start;
//                 _maxAmount = v.end;
//               }),
//             ),
//           ),
//           Row(
//             children: [
//               Expanded(child: _amountBox('Min', '₹${_minAmount.toInt()}')),
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 10),
//                 child: Container(
//                   width: 16,
//                   height: 1,
//                   color: AppColors.borderColor.withOpacity(0.4),
//                 ),
//               ),
//               Expanded(child: _amountBox('Max', '₹${_maxAmount.toInt()}')),
//             ],
//           ),
//           const SizedBox(height: 14),

//           // Buttons
//           Row(
//             children: [
//               Expanded(
//                 child: GestureDetector(
//                   onTap: _resetFilters,
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(vertical: 11),
//                     decoration: BoxDecoration(
//                       color: AppColors.bgItem,
//                       borderRadius: BorderRadius.circular(10),
//                       border: Border.all(
//                         color: AppColors.borderColor.withOpacity(0.25),
//                       ),
//                     ),
//                     child: const Center(
//                       child: Text(
//                         'Reset',
//                         style: TextStyle(
//                           fontSize: 13,
//                           fontWeight: FontWeight.w600,
//                           color: AppColors.textSecond,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Expanded(
//                 flex: 2,
//                 child: GestureDetector(
//                   onTap: () => _load(),
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(vertical: 11),
//                     decoration: BoxDecoration(
//                       gradient: AppColors.gradient,
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     child: const Center(
//                       child: Text(
//                         'Apply Filters',
//                         style: TextStyle(
//                           fontSize: 13,
//                           fontWeight: FontWeight.w600,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );

//     if (compact) {
//       return Container(
//         decoration: BoxDecoration(
//           color: AppColors.bgSurface,
//           border: Border(
//             bottom: BorderSide(color: AppColors.borderColor.withOpacity(0.15)),
//           ),
//         ),
//         child: InkWell(
//           onTap: () => setState(() => _filtersExpanded = !_filtersExpanded),
//           child: Column(
//             children: [
//               Padding(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 16,
//                   vertical: 12,
//                 ),
//                 child: Row(
//                   children: [
//                     ShaderMask(
//                       shaderCallback: (b) => AppColors.gradient.createShader(b),
//                       blendMode: BlendMode.srcIn,
//                       child: const Icon(
//                         Icons.filter_list,
//                         color: Colors.white,
//                         size: 18,
//                       ),
//                     ),
//                     const SizedBox(width: 8),
//                     const Text(
//                       'Filters',
//                       style: TextStyle(
//                         color: AppColors.textPrimary,
//                         fontWeight: FontWeight.w700,
//                         fontSize: 14,
//                       ),
//                     ),
//                     if (_activeFilterCount > 0) ...[
//                       const SizedBox(width: 8),
//                       Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 7,
//                           vertical: 2,
//                         ),
//                         decoration: BoxDecoration(
//                           gradient: AppColors.gradient,
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: Text(
//                           '$_activeFilterCount',
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontSize: 11,
//                             fontWeight: FontWeight.w700,
//                           ),
//                         ),
//                       ),
//                     ],
//                     const Spacer(),
//                     if (_activeFilterCount > 0)
//                       GestureDetector(
//                         onTap: _resetFilters,
//                         child: const Text(
//                           'Clear All',
//                           style: TextStyle(
//                             color: AppColors.accentBlue,
//                             fontSize: 12,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       ),
//                     const SizedBox(width: 8),
//                     Icon(
//                       _filtersExpanded ? Icons.expand_less : Icons.expand_more,
//                       color: AppColors.accentBlue,
//                       size: 20,
//                     ),
//                   ],
//                 ),
//               ),
//               if (_filtersExpanded) body,
//             ],
//           ),
//         ),
//       );
//     }

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Padding(
//           padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
//           child: Row(
//             children: [
//               ShaderMask(
//                 shaderCallback: (b) => AppColors.gradient.createShader(b),
//                 blendMode: BlendMode.srcIn,
//                 child: const Icon(
//                   Icons.filter_list,
//                   color: Colors.white,
//                   size: 18,
//                 ),
//               ),
//               const SizedBox(width: 8),
//               const Text(
//                 'Filters',
//                 style: TextStyle(
//                   color: AppColors.textPrimary,
//                   fontWeight: FontWeight.w700,
//                   fontSize: 14,
//                 ),
//               ),
//               if (_activeFilterCount > 0) ...[
//                 const Spacer(),
//                 GestureDetector(
//                   onTap: _resetFilters,
//                   child: const Text(
//                     'Clear All',
//                     style: TextStyle(
//                       color: AppColors.accentBlue,
//                       fontSize: 12,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ),
//               ],
//             ],
//           ),
//         ),
//         body,
//       ],
//     );
//   }

//   Widget _filterLabel(String label, ResponsiveHelper r) => Text(
//     label,
//     style: TextStyle(
//       fontSize: r.getFontSize(11),
//       fontWeight: FontWeight.w600,
//       color: AppColors.textMuted,
//     ),
//   );

//   Widget _dateChip(
//     String label,
//     DateTime? date,
//     VoidCallback onTap,
//     ResponsiveHelper r,
//   ) {
//     final hasDate = date != null;
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
//         decoration: BoxDecoration(
//           color: hasDate ? AppColors.bgItem : AppColors.bgMain,
//           borderRadius: BorderRadius.circular(8),
//           border: Border.all(
//             color: hasDate ? AppColors.accentBlue : AppColors.bgItem,
//           ),
//         ),
//         child: Row(
//           children: [
//             Icon(
//               Icons.calendar_today,
//               size: 12,
//               color: hasDate ? AppColors.accentBlue : AppColors.textMuted,
//             ),
//             const SizedBox(width: 5),
//             Expanded(
//               child: Text(
//                 hasDate ? DateFormat('dd-MM-yy').format(date!) : label,
//                 style: TextStyle(
//                   fontSize: r.getFontSize(11),
//                   color: hasDate ? AppColors.textPrimary : AppColors.textMuted,
//                 ),
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _amountBox(String label, String value) => Container(
//     padding: const EdgeInsets.symmetric(vertical: 8),
//     decoration: BoxDecoration(
//       color: AppColors.bgItem,
//       borderRadius: BorderRadius.circular(8),
//       border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
//     ),
//     child: Column(
//       children: [
//         Text(
//           label,
//           style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
//         ),
//         const SizedBox(height: 2),
//         Text(
//           value,
//           style: const TextStyle(
//             fontSize: 12,
//             fontWeight: FontWeight.w600,
//             color: AppColors.textPrimary,
//           ),
//         ),
//       ],
//     ),
//   );

//   Widget _dropdownFilter(
//     List<String> items,
//     String value,
//     ValueChanged<String?> onChanged,
//     ResponsiveHelper r,
//   ) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10),
//       decoration: BoxDecoration(
//         color: AppColors.bgItem,
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: DropdownButtonHideUnderline(
//         child: DropdownButton<String>(
//           value: value,
//           isExpanded: true,
//           dropdownColor: AppColors.bgSurface,
//           style: TextStyle(
//             color: AppColors.textPrimary,
//             fontSize: r.getFontSize(12),
//           ),
//           icon: const Icon(
//             Icons.keyboard_arrow_down,
//             color: AppColors.accentBlue,
//             size: 16,
//           ),
//           items: items
//               .map((s) => DropdownMenuItem(value: s, child: Text(s)))
//               .toList(),
//           onChanged: onChanged,
//         ),
//       ),
//     );
//   }

//   // ── Record List ────────────────────────────────────────────────────────────

//   Widget _buildRecordList(ResponsiveHelper r) {
//     if (_loading) {
//       return const Center(
//         child: CircularProgressIndicator(color: AppColors.accentBlue),
//       );
//     }
//     if (_records.isEmpty) {
//       return Center(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(
//               Icons.receipt_long_outlined,
//               size: 52,
//               color: AppColors.textMuted.withOpacity(0.5),
//             ),
//             const SizedBox(height: 12),
//             const Text(
//               'No Records Found',
//               style: TextStyle(color: AppColors.textMuted, fontSize: 15),
//             ),
//           ],
//         ),
//       );
//     }

//     return RefreshIndicator(
//       color: AppColors.accentBlue,
//       onRefresh: () => _load(),
//       child: ListView.builder(
//         padding: const EdgeInsets.all(0),
//         itemCount: _records.length + (_hasMore ? 1 : 0),
//         itemBuilder: (_, i) {
//           if (i == _records.length) {
//             return Center(
//               child: Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: GestureDetector(
//                   onTap: () {
//                     _page++;
//                     _load(reset: false);
//                   },
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 24,
//                       vertical: 10,
//                     ),
//                     decoration: BoxDecoration(
//                       gradient: AppColors.gradient,
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                     child: const Text(
//                       'Load More',
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontWeight: FontWeight.w600,
//                         fontSize: 13,
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             );
//           }
//           return _buildRecordRow(_records[i], i, r);
//         },
//       ),
//     );
//   }

//   Widget _buildRecordRow(
//     Map<String, dynamic> record,
//     int i,
//     ResponsiveHelper r,
//   ) {
//     final accNo = record['accountingRecordNo']?.toString() ?? 'N/A';
//     final deptNo = record['departmentRecordNo']?.toString() ?? 'N/A';
//     final payee =
//         record['vendorName'] ??
//         record['customerName'] ??
//         record['payeeName'] ??
//         'Unknown Payee';
//     final type = record['type']?.toString().toUpperCase() ?? '';
//     final date = _fmtDate(record['date'] ?? record['createdAt']);
//     final amount = (record['grandTotal'] ?? record['totalAmount'] ?? 0);
//     final amountVal = double.tryParse(amount.toString()) ?? 0.0;
//     final status = record['status']?.toString().toUpperCase() ?? 'PENDING';
//     final statusColor = _statusColor(status);

//     return GestureDetector(
//       onTap: () => Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => AccountingRecordDetailPage(
//             recordId: record['_id']?.toString() ?? '',
//           ),
//         ),
//       ),
//       child: Container(
//         margin: const EdgeInsets.fromLTRB(16, 0, 16, 0),
//         decoration: BoxDecoration(
//           color: AppColors.bgSurface,
//           border: Border(
//             bottom: BorderSide(color: AppColors.borderColor.withOpacity(0.15)),
//           ),
//         ),
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
//           child: Row(
//             children: [
//               // Index
//               SizedBox(
//                 width: 28,
//                 child: Text(
//                   '${i + 1}',
//                   style: const TextStyle(
//                     fontSize: 12,
//                     color: AppColors.textMuted,
//                     fontWeight: FontWeight.w500,
//                   ),
//                   textAlign: TextAlign.center,
//                 ),
//               ),
//               const SizedBox(width: 8),

//               // Main content
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // Record numbers row
//                     Row(
//                       children: [
//                         _badge(accNo, AppColors.accentBlue),
//                         const SizedBox(width: 6),
//                         _badge(
//                           deptNo == 'N/A' ? 'N/A' : deptNo,
//                           deptNo == 'N/A'
//                               ? AppColors.textMuted
//                               : const Color(0xFF7C3AED),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 6),

//                     // Payee + type
//                     Row(
//                       children: [
//                         Expanded(
//                           child: Text(
//                             payee,
//                             style: const TextStyle(
//                               fontSize: 13,
//                               fontWeight: FontWeight.w700,
//                               color: AppColors.textPrimary,
//                             ),
//                             maxLines: 1,
//                             overflow: TextOverflow.ellipsis,
//                           ),
//                         ),
//                       ],
//                     ),
//                     if (type.isNotEmpty) ...[
//                       const SizedBox(height: 3),
//                       Row(
//                         children: [
//                           Icon(
//                             _sectionIcon(type),
//                             size: 11,
//                             color: AppColors.textMuted,
//                           ),
//                           const SizedBox(width: 4),
//                           Text(
//                             type,
//                             style: const TextStyle(
//                               fontSize: 10,
//                               color: AppColors.textMuted,
//                               fontWeight: FontWeight.w600,
//                               letterSpacing: 0.3,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ],
//                 ),
//               ),

//               const SizedBox(width: 8),

//               // Right: date + amount + status
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.end,
//                 children: [
//                   Text(
//                     date,
//                     style: const TextStyle(
//                       fontSize: 11,
//                       color: AppColors.textMuted,
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     '₹${amountVal == 0 ? '0' : NumberFormat('#,##,###').format(amountVal.toInt())}',
//                     style: const TextStyle(
//                       fontSize: 14,
//                       fontWeight: FontWeight.w800,
//                       color: AppColors.textPrimary,
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 8,
//                       vertical: 3,
//                     ),
//                     decoration: BoxDecoration(
//                       color: statusColor.withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(20),
//                       border: Border.all(color: statusColor.withOpacity(0.4)),
//                     ),
//                     child: Text(
//                       status,
//                       style: TextStyle(
//                         fontSize: 9,
//                         fontWeight: FontWeight.w700,
//                         color: statusColor,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),

//               const SizedBox(width: 8),
//               const Icon(
//                 Icons.chevron_right,
//                 size: 18,
//                 color: AppColors.textMuted,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _badge(String label, Color color) => Container(
//     padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
//     decoration: BoxDecoration(
//       color: color.withOpacity(0.1),
//       borderRadius: BorderRadius.circular(6),
//       border: Border.all(color: color.withOpacity(0.3)),
//     ),
//     child: Text(
//       label,
//       style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color),
//     ),
//   );
// }
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/services/accounting/accounts_service.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'accounting_record_detail_page.dart';

class AccountingRecordsPage extends StatefulWidget {
  final String organizationId;
  const AccountingRecordsPage({Key? key, required this.organizationId})
    : super(key: key);

  @override
  State<AccountingRecordsPage> createState() => _AccountingRecordsPageState();
}

class _AccountingRecordsPageState extends State<AccountingRecordsPage> {
  bool _loading = false;
  List<Map<String, dynamic>> _records = [];
  bool _filtersExpanded = false;

  final _searchCtrl = TextEditingController();
  DateTime? _fromDate;
  DateTime? _toDate;
  String? _selectedSection;
  String? _selectedStatus;
  double _minAmount = 0;
  double _maxAmount = 1000000;
  static const double _absMin = 0;
  static const double _absMax = 1000000;

  int _page = 1;
  bool _hasMore = true;

  final List<String> _sectionOptions = [
    'All Section',
    'INVOICE',
    'BILL',
    'SUB CONTRACT',
    'PROCUREMENT',
    'VENDOR PAYMENT',
  ];
  final List<String> _statusOptions = [
    'All Status',
    'PENDING',
    'APPROVED',
    'REJECTED',
    'PAID',
  ];

  int get _activeFilterCount {
    int c = 0;
    if (_searchCtrl.text.trim().isNotEmpty) c++;
    if (_fromDate != null) c++;
    if (_toDate != null) c++;
    if (_selectedSection != null && _selectedSection != 'All Section') c++;
    if (_selectedStatus != null && _selectedStatus != 'All Status') c++;
    if (_minAmount != _absMin || _maxAmount != _absMax) c++;
    return c;
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load({bool reset = true}) async {
    if (reset) {
      setState(() {
        _loading = true;
        _page = 1;
        _hasMore = true;
        _records = [];
      });
    }

    try {
      final response = await AccountsService.getAllRecords(
        organizationId: widget.organizationId,
        page: _page,
        limit: 20,
        search: _searchCtrl.text.trim().isEmpty
            ? null
            : _searchCtrl.text.trim(),
        status: (_selectedStatus == null || _selectedStatus == 'All Status')
            ? null
            : _selectedStatus,
        type: (_selectedSection == null || _selectedSection == 'All Section')
            ? null
            : _selectedSection,
        minAmount: _minAmount.toInt(),
        maxAmount: _maxAmount.toInt(),
      );

      // ── DEBUG ──────────────────────────────────────────────────
      print('=== RECORDS DEBUG ===');
      print('Success: ${response.success}');
      print('Message: ${response.message}');
      print('Data keys: ${response.data?.keys.toList()}');
      final dbgRecords = response.data?['records'];
      print('Records type: ${dbgRecords.runtimeType}');
      print(
        'Records count: ${dbgRecords is List ? dbgRecords.length : 'not a list'}',
      );
      if (dbgRecords is List && dbgRecords.isNotEmpty) {
        print('First record keys: ${(dbgRecords[0] as Map).keys.toList()}');
        print('First record: ${dbgRecords[0]}');
      }
      print('=====================');
      // ──────────────────────────────────────────────────────────

      if (response.success) {
        final newRecords = List<Map<String, dynamic>>.from(
          response.data?['records'] ?? [],
        );
        final pagination =
            response.data?['pagination'] as Map<String, dynamic>? ?? {};
        setState(() {
          _records = reset ? newRecords : [..._records, ...newRecords];
          _hasMore = pagination['hasNextPage'] == true;
          _loading = false;
        });
      } else {
        _showSnack(response.message, isError: true);
        setState(() => _loading = false);
      }
    } catch (e) {
      _showSnack('Error: $e', isError: true);
      setState(() => _loading = false);
    }
  }

  void _resetFilters() {
    setState(() {
      _searchCtrl.clear();
      _fromDate = _toDate = null;
      _selectedSection = null;
      _selectedStatus = null;
      _minAmount = _absMin;
      _maxAmount = _absMax;
    });
    _load();
  }

  void _showSnack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red.shade600 : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<DateTime?> _pickDate(DateTime? initial) => showDatePicker(
    context: context,
    initialDate: initial ?? DateTime.now(),
    firstDate: DateTime(2020),
    lastDate: DateTime(2100),
    builder: (ctx, child) => Theme(
      data: ThemeData.light().copyWith(
        colorScheme: const ColorScheme.light(primary: AppColors.accentBlue),
      ),
      child: child!,
    ),
  );

  String _fmtDate(dynamic raw) {
    if (raw == null) return 'N/A';
    try {
      return DateFormat('dd MMM yyyy').format(DateTime.parse(raw.toString()));
    } catch (_) {
      return raw.toString();
    }
  }

  Color _statusColor(String status) {
    switch (status.toUpperCase()) {
      case 'APPROVED':
      case 'PAID':
        return Colors.green;
      case 'REJECTED':
        return Colors.red;
      default:
        return AppColors.textMuted;
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildFilterCard()),
            if (_loading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.accentBlue),
                ),
              )
            else if (_records.isEmpty)
              SliverFillRemaining(hasScrollBody: false, child: _buildEmpty())
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((_, i) {
                    if (i == _records.length) {
                      return _hasMore
                          ? Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Center(
                                child: GestureDetector(
                                  onTap: () {
                                    _page++;
                                    _load(reset: false);
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: AppColors.gradient,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Text(
                                      'Load More',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            )
                          : const SizedBox.shrink();
                    }
                    return _buildRecordCard(_records[i], i, r);
                  }, childCount: _records.length + 1),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────

  AppBar _buildAppBar() => AppBar(
    backgroundColor: AppColors.bgSurface,
    elevation: 0,
    surfaceTintColor: Colors.transparent,
    bottom: PreferredSize(
      preferredSize: const Size.fromHeight(1),
      child: Container(
        height: 1,
        color: AppColors.borderColor.withOpacity(0.15),
      ),
    ),
    leading: IconButton(
      icon: const Icon(
        Icons.arrow_back_ios_new,
        color: AppColors.textPrimary,
        size: 18,
      ),
      onPressed: () => Navigator.pop(context),
    ),
    title: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Accounting Records',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Account',
              style: TextStyle(color: AppColors.textMuted, fontSize: 11),
            ),
            Icon(Icons.chevron_right, color: AppColors.textMuted, size: 14),
            Text(
              'Records',
              style: TextStyle(color: AppColors.textMuted, fontSize: 11),
            ),
          ],
        ),
      ],
    ),
  );

  // ── Filter Card ────────────────────────────────────────────────────────────

  Widget _buildFilterCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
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
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => setState(() => _filtersExpanded = !_filtersExpanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      gradient: AppColors.gradient,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(
                      Icons.filter_list,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Filters',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  if (_activeFilterCount > 0) ...[
                    GestureDetector(
                      onTap: _resetFilters,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Clear All ($_activeFilterCount)',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.red,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Icon(
                    _filtersExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.textSecond,
                  ),
                ],
              ),
            ),
          ),
          if (_filtersExpanded) ...[
            const Divider(height: 1, color: Color(0xFFEEEEEE)),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search
                  _sectionLabel('Search', Icons.search),
                  const SizedBox(height: 6),
                  _filterField(
                    controller: _searchCtrl,
                    hint: 'Search Record No, Name...',
                    icon: Icons.search,
                    onSubmit: (_) => _load(),
                  ),
                  const SizedBox(height: 14),

                  // Section
                  _sectionLabel('Section', Icons.category_outlined),
                  const SizedBox(height: 6),
                  _dropdownField(
                    value: _selectedSection ?? 'All Section',
                    items: _sectionOptions,
                    onChanged: (v) => setState(
                      () => _selectedSection = v == 'All Section' ? null : v,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Status
                  _sectionLabel('Status', Icons.info_outline),
                  const SizedBox(height: 6),
                  _dropdownField(
                    value: _selectedStatus ?? 'All Status',
                    items: _statusOptions,
                    onChanged: (v) => setState(
                      () => _selectedStatus = v == 'All Status' ? null : v,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Date range
                  _sectionLabel('Date Range', Icons.calendar_month_outlined),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: _dateTile(
                          label: 'From',
                          date: _fromDate,
                          onTap: () async {
                            final d = await _pickDate(_fromDate);
                            if (d != null) setState(() => _fromDate = d);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _dateTile(
                          label: 'To',
                          date: _toDate,
                          onTap: () async {
                            final d = await _pickDate(_toDate);
                            if (d != null) setState(() => _toDate = d);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Amount range
                  _sectionLabel('Amount Range', Icons.currency_rupee),
                  const SizedBox(height: 8),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: AppColors.accentBlue,
                      inactiveTrackColor: AppColors.bgItem,
                      thumbColor: AppColors.accentBlue,
                      overlayColor: AppColors.accentBlue.withOpacity(0.1),
                      rangeThumbShape: const RoundRangeSliderThumbShape(
                        enabledThumbRadius: 8,
                      ),
                    ),
                    child: RangeSlider(
                      values: RangeValues(_minAmount, _maxAmount),
                      min: _absMin,
                      max: _absMax,
                      divisions: 100,
                      onChanged: (v) => setState(() {
                        _minAmount = v.start;
                        _maxAmount = v.end;
                      }),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _amountBox('Min', '₹${_minAmount.toInt()}'),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Container(
                          width: 16,
                          height: 1,
                          color: AppColors.borderColor.withOpacity(0.4),
                        ),
                      ),
                      Expanded(
                        child: _amountBox('Max', '₹${_maxAmount.toInt()}'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Apply
                  GestureDetector(
                    onTap: _load,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      decoration: BoxDecoration(
                        gradient: AppColors.gradient,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.accentBlue.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          'Apply Filters',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── Record Card ────────────────────────────────────────────────────────────

  Widget _buildRecordCard(
    Map<String, dynamic> record,
    int idx,
    ResponsiveHelper r,
  ) {
    // ── Correct field mapping based on API response ──────────────────────────
    final accNo = record['recordNumber']?.toString() ?? 'N/A';

    final person = record['person'] as Map<String, dynamic>?;
    final payee = person?['name']?.toString() ?? 'Unknown';

    final source = record['sourceDetails'] as Map<String, dynamic>?;
    final deptNo = source?['deptNumber']?.toString() ?? '';
    final date = _fmtDate(source?['deptGeneratedDate'] ?? record['createdAt']);
    final rawAmount = source?['grandTotal'] ?? record['amount'] ?? 0;
    final amount = double.tryParse(rawAmount.toString()) ?? 0.0;

    final type = record['type']?.toString() ?? '';
    final status = record['status']?.toString().toUpperCase() ?? 'PENDING';
    final statusColor = _statusColor(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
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
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  AccountDetailPage(recordId: record['_id']?.toString() ?? ''),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row
                Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppColors.bgItem,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.borderColor.withOpacity(0.3),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '${idx + 1}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecond,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Icon(
                      Icons.person,
                      size: 13,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        payee,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (deptNo.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.bgItem,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.borderColor.withOpacity(0.3),
                          ),
                        ),
                        child: Text(
                          deptNo,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecond,
                          ),
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 10),
                const Divider(height: 1, color: Color(0xFFEEEEEE)),
                const SizedBox(height: 10),

                // Info chips
                Row(
                  children: [
                    _infoChip(Icons.tag_rounded, 'ACC No', accNo),
                    const SizedBox(width: 12),
                    _infoChip(Icons.calendar_today_outlined, 'Date', date),
                    if (type.isNotEmpty) ...[
                      const SizedBox(width: 12),
                      _infoChip(Icons.folder_outlined, 'Type', type),
                    ],
                  ],
                ),

                const SizedBox(height: 10),
                const Divider(height: 1, color: Color(0xFFEEEEEE)),
                const SizedBox(height: 8),

                // Amount + status + view
                Row(
                  children: [
                    Text(
                      '₹${amount.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: statusColor.withOpacity(0.4)),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: statusColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'View Details',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecond,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.chevron_right,
                      size: 16,
                      color: AppColors.textMuted,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Shared helpers ─────────────────────────────────────────────────────────

  Widget _sectionLabel(String label, IconData icon) => Row(
    children: [
      Icon(icon, size: 14, color: AppColors.textSecond),
      const SizedBox(width: 6),
      Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
    ],
  );

  Widget _filterField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required Function(String) onSubmit,
  }) => Container(
    decoration: BoxDecoration(
      color: AppColors.bgItem,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
    ),
    child: TextField(
      controller: controller,
      style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 13, color: AppColors.textMuted),
        prefixIcon: Icon(icon, size: 16, color: AppColors.textMuted),
        border: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        isDense: true,
      ),
      onSubmitted: onSubmit,
    ),
  );

  Widget _dateTile({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
  }) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: date != null
            ? AppColors.accentBlue.withOpacity(0.05)
            : AppColors.bgItem,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: date != null
              ? AppColors.accentBlue.withOpacity(0.4)
              : AppColors.borderColor.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.calendar_today_outlined,
            size: 13,
            color: date != null ? AppColors.accentBlue : AppColors.textMuted,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 9,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  date != null
                      ? DateFormat('dd MMM yy').format(date)
                      : 'Select',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: date != null
                        ? AppColors.textPrimary
                        : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _amountBox(String label, String value) => Container(
    padding: const EdgeInsets.symmetric(vertical: 8),
    decoration: BoxDecoration(
      color: AppColors.bgItem,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
    ),
    child: Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    ),
  );

  Widget _dropdownField({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(
      color: AppColors.bgItem,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: value,
        isExpanded: true,
        dropdownColor: Colors.white,
        style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
        icon: const Icon(
          Icons.keyboard_arrow_down_rounded,
          color: AppColors.textSecond,
          size: 20,
        ),
        items: items
            .map(
              (s) => DropdownMenuItem(
                value: s,
                child: Text(
                  s,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            )
            .toList(),
        onChanged: onChanged,
      ),
    ),
  );

  Widget _infoChip(IconData icon, String label, String value) => Expanded(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 11, color: AppColors.textMuted),
        const SizedBox(width: 4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 9, color: AppColors.textMuted),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecond,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _buildEmpty() => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.receipt_long_outlined,
          size: 52,
          color: AppColors.textMuted,
        ),
        const SizedBox(height: 14),
        const Text(
          'No Records Found',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Try adjusting your filters',
          style: TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
      ],
    ),
  );
}
