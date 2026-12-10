// // import 'package:flutter/material.dart';
// // import 'package:vertical_living/services/accounting/invoice/invoice_page_apis.dart';
// // import 'package:vertical_living/views/accounting/invoices/create_invoice_page.dart';
// // import 'package:vertical_living/views/accounting/invoices/invoice_details_page.dart';

// // class InvoiceSection extends StatefulWidget {
// //   final String organizationId;

// //   const InvoiceSection({Key? key, required this.organizationId}) : super(key: key);

// //   @override
// //   _InvoiceSectionState createState() => _InvoiceSectionState();
// // }

// // class _InvoiceSectionState extends State<InvoiceSection> {
// //   late Future<dynamic> _invoicesFuture;

// //   @override
// //   void initState() {
// //     super.initState();
// //     _loadInvoices();
// //   }

// //   void _loadInvoices() {
// //     setState(() {
// //       _invoicesFuture = InvoiceSectionApiService.getAllInvoices({'organizationId': widget.organizationId});
// //     });
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(
// //         title: const Text('Invoices'),
// //         actions: [
// //           IconButton(
// //             icon: const Icon(Icons.add),
// //             onPressed: () => _navigateToCreateInvoice(),
// //           ),
// //         ],
// //       ),
// //       body: Column(
// //         children: [
// //           _buildFilterSection(),
// //           Expanded(
// //             child: FutureBuilder<dynamic>(
// //               future: _invoicesFuture,
// //               builder: (context, snapshot) {
// //                 if (snapshot.connectionState == ConnectionState.waiting) {
// //                   return const Center(child: CircularProgressIndicator());
// //                 } else if (snapshot.hasError || !snapshot.data.success) {
// //                   return Center(child: Text(snapshot.data?.message ?? 'Failed to load invoices.'));
// //                 } else if (snapshot.data.data.isEmpty) {
// //                   return _buildNoInvoicesView();
// //                 } else {
// //                   final invoices = snapshot.data.data;
// //                   return ListView.builder(
// //                     itemCount: invoices.length,
// //                     itemBuilder: (context, index) {
// //                       final invoice = invoices[index];
// //                       return _buildInvoiceCard(invoice);
// //                     },
// //                   );
// //                 }
// //               },
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildFilterSection() {
// //     return Card(
// //       margin: const EdgeInsets.all(8.0),
// //       child: ExpansionTile(
// //         title: const Text('Filters', style: TextStyle(fontWeight: FontWeight.bold)),
// //         children: [_buildFilters()],
// //       ),
// //     );
// //   }

// //   Widget _buildFilters() {
// //     return Container(
// //       constraints: const BoxConstraints(maxHeight: 300),
// //       child: SingleChildScrollView(
// //         child: Padding(
// //           padding: const EdgeInsets.all(8.0),
// //           child: Column(
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             mainAxisSize: MainAxisSize.min,
// //             children: [
// //               const Text('Search'),
// //               const TextField(decoration: InputDecoration(hintText: 'Invoice number, customer name...', isDense: true)),
// //               const SizedBox(height: 8),
// //               const Text('From CreatedAt Date'),
// //               const TextField(decoration: InputDecoration(hintText: 'dd-mm-yyyy', isDense: true)),
// //               const SizedBox(height: 8),
// //               const Text('To CreatedAt Date'),
// //               const TextField(decoration: InputDecoration(hintText: 'dd-mm-yyyy', isDense: true)),
// //               const SizedBox(height: 8),
// //               const Text('From Invoice Date'),
// //               const TextField(decoration: InputDecoration(hintText: 'dd-mm-yyyy', isDense: true)),
// //               const SizedBox(height: 8),
// //               const Text('To Invoice Date'),
// //               const TextField(decoration: InputDecoration(hintText: 'dd-mm-yyyy', isDense: true)),
// //               const SizedBox(height: 8),
// //               const Text('Sort By'),
// //               DropdownButtonFormField<String>(
// //                 items: const [DropdownMenuItem(value: 'createdAt', child: Text('Created Date'))],
// //                 onChanged: (value) {},
// //                 decoration: const InputDecoration(isDense: true),
// //               ),
// //               const SizedBox(height: 8),
// //               const Text('Sort Order'),
// //               DropdownButtonFormField<String>(
// //                 items: const [DropdownMenuItem(value: 'desc', child: Text('Descending'))],
// //                 onChanged: (value) {},
// //                 decoration: const InputDecoration(isDense: true),
// //               ),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildNoInvoicesView() {
// //     return Center(
// //       child: Column(
// //         mainAxisAlignment: MainAxisAlignment.center,
// //         children: [
// //           const Icon(Icons.receipt_long, size: 80, color: Colors.grey),
// //           const SizedBox(height: 20),
// //           const Text('No invoices yet', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
// //           const SizedBox(height: 10),
// //           const Text('Create your first invoice to get started.', style: TextStyle(color: Colors.grey)),
// //           const SizedBox(height: 20),
// //           ElevatedButton.icon(
// //             onPressed: () => _navigateToCreateInvoice(),
// //             icon: const Icon(Icons.add),
// //             label: const Text('Create Invoice'),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildInvoiceCard(Map<String, dynamic> invoice) {
// //     return Card(
// //       margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
// //       child: Padding(
// //         padding: const EdgeInsets.all(12.0),
// //         child: InkWell(
// //           onTap: () => _navigateToInvoiceDetails(invoice['_id']),
// //           child: Row(
// //             children: [
// //               Expanded(
// //                 child: Column(
// //                   crossAxisAlignment: CrossAxisAlignment.start,
// //                   mainAxisSize: MainAxisSize.min,
// //                   children: [
// //                     Text(invoice['customerName'] ?? 'N/A', style: const TextStyle(fontWeight: FontWeight.bold)),
// //                     const SizedBox(height: 4),
// //                     Text('#${invoice['invoiceNumber']}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
// //                     Text('Due: ${invoice['dueDate']}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
// //                   ],
// //                 ),
// //               ),
// //               Column(
// //                 crossAxisAlignment: CrossAxisAlignment.end,
// //                 mainAxisSize: MainAxisSize.min,
// //                 children: [
// //                   Text('₹${invoice['grandTotal']}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green)),
// //                   const SizedBox(height: 4),
// //                   Text(invoice['status'] ?? 'Draft', style: const TextStyle(fontSize: 12, color: Colors.orange)),
// //                 ],
// //               ),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   void _navigateToCreateInvoice() async {
// //     final result = await Navigator.push(
// //       context,
// //       MaterialPageRoute(builder: (context) => CreateInvoicePage(organizationId: widget.organizationId)),
// //     );
// //     if (result == true) {
// //       _loadInvoices();
// //     }
// //   }

// //   void _navigateToInvoiceDetails(String invoiceId) async {
// //     final result = await Navigator.push(
// //       context,
// //       MaterialPageRoute(builder: (context) => InvoiceDetailsPage(invoiceId: invoiceId)),
// //     );
// //     if (result == true) {
// //       _loadInvoices();
// //     }
// //   }
// // }
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:vertical_living/services/accounting/invoice/invoice_page_apis.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/views/accounting/invoices/create_invoice_page.dart';
// import 'package:vertical_living/views/accounting/invoices/invoice_details_page.dart';

// class InvoiceSection extends StatefulWidget {
//   final String organizationId;
//   const InvoiceSection({Key? key, required this.organizationId})
//     : super(key: key);

//   @override
//   _InvoiceSectionState createState() => _InvoiceSectionState();
// }

// class _InvoiceSectionState extends State<InvoiceSection> {
//   late Future<dynamic> _invoicesFuture;

//   // Filter state
//   final _searchCtrl = TextEditingController();
//   DateTime? _fromCreatedAt;
//   DateTime? _toCreatedAt;
//   DateTime? _fromInvoiceDate;
//   DateTime? _toInvoiceDate;
//   bool _filtersExpanded = false;

//   double _minAmount = 0;
//   double _maxAmount = 1000000;
//   final double _absoluteMin = 0;
//   final double _absoluteMax = 1000000;

//   final List<String> _sortByOptions = [
//     'Created Date',
//     'Invoice Date',
//     'Due Date',
//     'Grand Total',
//     'Customer Name',
//   ];
//   String _selectedSortBy = 'Created Date';

//   final List<String> _sortOrderOptions = ['Descending', 'Ascending'];
//   String _selectedSortOrder = 'Descending';

//   @override
//   void initState() {
//     super.initState();
//     _loadInvoices();
//   }

//   @override
//   void dispose() {
//     _searchCtrl.dispose();
//     super.dispose();
//   }

//   void _loadInvoices() {
//     final params = {
//       'organizationId': widget.organizationId,
//       if (_searchCtrl.text.trim().isNotEmpty) 'search': _searchCtrl.text.trim(),
//       if (_fromCreatedAt != null)
//         'createdFromDate': DateFormat('yyyy-MM-dd').format(_fromCreatedAt!),
//       if (_toCreatedAt != null)
//         'createdToDate': DateFormat('yyyy-MM-dd').format(_toCreatedAt!),
//       if (_fromInvoiceDate != null)
//         'invoiceFromDate': DateFormat('yyyy-MM-dd').format(_fromInvoiceDate!),
//       if (_toInvoiceDate != null)
//         'invoiceToDate': DateFormat('yyyy-MM-dd').format(_toInvoiceDate!),
//       if (_minAmount != _absoluteMin) 'minAmount': _minAmount,
//       if (_maxAmount != _absoluteMax) 'maxAmount': _maxAmount,
//       'sortBy': _selectedSortBy.toLowerCase().replaceAll(' ', ''),
//       'sortOrder': _selectedSortOrder.toLowerCase(),
//     };

//     print('=== INVOICE PARAMS ===');
//     print(params);

//     setState(() {
//       _invoicesFuture = InvoiceSectionApiService.getAllInvoices(params).then((
//         res,
//       ) {
//         print('=== INVOICE RESPONSE ===');
//         print('Success: ${res.success}');
//         print('Message: ${res.message}');
//         print('Data type: ${res.data.runtimeType}');
//         print('Data: ${res.data}');
//         return res;
//       });
//     });
//   }

//   void _clearFilters() {
//     setState(() {
//       _searchCtrl.clear();
//       _fromCreatedAt = _toCreatedAt = _fromInvoiceDate = _toInvoiceDate = null;
//       _minAmount = _absoluteMin;
//       _maxAmount = _absoluteMax;
//       _selectedSortBy = _sortByOptions.first;
//       _selectedSortOrder = _sortOrderOptions.first;
//     });
//     _loadInvoices();
//   }

//   bool get _hasActiveFilters =>
//       _searchCtrl.text.trim().isNotEmpty ||
//       _fromCreatedAt != null ||
//       _toCreatedAt != null ||
//       _fromInvoiceDate != null ||
//       _toInvoiceDate != null ||
//       _minAmount != _absoluteMin ||
//       _maxAmount != _absoluteMax ||
//       _selectedSortBy != _sortByOptions.first ||
//       _selectedSortOrder != _sortOrderOptions.first;

//   int get _activeFilterCount {
//     int c = 0;
//     if (_searchCtrl.text.trim().isNotEmpty) c++;
//     if (_fromCreatedAt != null) c++;
//     if (_toCreatedAt != null) c++;
//     if (_fromInvoiceDate != null) c++;
//     if (_toInvoiceDate != null) c++;
//     if (_minAmount != _absoluteMin || _maxAmount != _absoluteMax) c++;
//     return c;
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

//   // ── BUILD ──────────────────────────────────────────────────────────────────

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);
//     return Scaffold(
//       backgroundColor: AppColors.bgItem,
//       appBar: _buildAppBar(r),
//       body: SafeArea(
//         child: FutureBuilder<dynamic>(
//           future: _invoicesFuture,
//           builder: (context, snapshot) {
//             return CustomScrollView(
//               slivers: [
//                 SliverToBoxAdapter(child: _buildFilterCard(r)),
//                 if (snapshot.connectionState == ConnectionState.waiting)
//                   const SliverFillRemaining(
//                     hasScrollBody: false,
//                     child: Center(
//                       child: CircularProgressIndicator(
//                         color: AppColors.accentBlue,
//                       ),
//                     ),
//                   )
//                 else if (snapshot.hasError ||
//                     snapshot.data == null ||
//                     !snapshot.data.success)
//                   SliverFillRemaining(
//                     hasScrollBody: false,
//                     child: _buildEmpty(
//                       snapshot.data?.message ?? 'Failed to load invoices',
//                     ),
//                   )
//                 else if (snapshot.data.data == null ||
//                     (snapshot.data.data as List).isEmpty)
//                   SliverFillRemaining(
//                     hasScrollBody: false,
//                     child: _buildEmpty('No invoices found'),
//                   )
//                 else
//                   SliverPadding(
//                     padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
//                     sliver: SliverList(
//                       delegate: SliverChildBuilderDelegate((_, i) {
//                         final invoices = snapshot.data.data as List;
//                         if (i < invoices.length) {
//                           return _buildInvoiceCard(
//                             invoices[i] as Map<String, dynamic>,
//                             i,
//                             r,
//                           );
//                         }
//                         return null;
//                       }, childCount: (snapshot.data.data as List).length),
//                     ),
//                   ),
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
//     bottom: PreferredSize(
//       preferredSize: const Size.fromHeight(1),
//       child: Container(
//         height: 1,
//         color: AppColors.borderColor.withOpacity(0.15),
//       ),
//     ),
//     titleSpacing: 0,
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
//           'Invoice Accounts',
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
//               'Invoice',
//               style: TextStyle(color: AppColors.textMuted, fontSize: 11),
//             ),
//           ],
//         ),
//       ],
//     ),
//     actions: [
//       GestureDetector(
//         onTap: () async {
//           final result = await Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (_) =>
//                   CreateInvoicePage(organizationId: widget.organizationId),
//             ),
//           );
//           if (result == true) _loadInvoices();
//         },
//         child: Container(
//           margin: const EdgeInsets.only(right: 14, top: 10, bottom: 10),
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
//                 'Create Invoice',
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
//     ],
//   );

//   // ── Filter Card ────────────────────────────────────────────────────────────

//   Widget _buildFilterCard(ResponsiveHelper r) {
//     return Container(
//       margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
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
//         children: [
//           // Header
//           InkWell(
//             borderRadius: BorderRadius.circular(16),
//             onTap: () => setState(() => _filtersExpanded = !_filtersExpanded),
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
//               child: Row(
//                 children: [
//                   Container(
//                     width: 32,
//                     height: 32,
//                     decoration: BoxDecoration(
//                       gradient: AppColors.gradient,
//                       borderRadius: BorderRadius.circular(9),
//                     ),
//                     child: const Icon(
//                       Icons.filter_list,
//                       color: Colors.white,
//                       size: 16,
//                     ),
//                   ),
//                   const SizedBox(width: 10),
//                   const Text(
//                     'Filters',
//                     style: TextStyle(
//                       fontSize: 14,
//                       fontWeight: FontWeight.w600,
//                       color: AppColors.textPrimary,
//                     ),
//                   ),
//                   const Spacer(),
//                   if (_hasActiveFilters) ...[
//                     GestureDetector(
//                       onTap: _clearFilters,
//                       child: Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 10,
//                           vertical: 4,
//                         ),
//                         decoration: BoxDecoration(
//                           color: Colors.red.withOpacity(0.08),
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: Text(
//                           'Clear All${_activeFilterCount > 0 ? ' ($_activeFilterCount)' : ''}',
//                           style: const TextStyle(
//                             fontSize: 11,
//                             color: Colors.red,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 8),
//                   ],
//                   Icon(
//                     _filtersExpanded
//                         ? Icons.keyboard_arrow_up_rounded
//                         : Icons.keyboard_arrow_down_rounded,
//                     color: AppColors.textSecond,
//                   ),
//                 ],
//               ),
//             ),
//           ),

//           if (_filtersExpanded) ...[
//             const Divider(height: 1, color: Color(0xFFEEEEEE)),
//             Padding(
//               padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // Search
//                   _sectionLabel('Search', Icons.search),
//                   const SizedBox(height: 6),
//                   _filterField(
//                     controller: _searchCtrl,
//                     hint: 'Invoice number, customer name...',
//                     icon: Icons.search,
//                     onSubmit: (_) => _loadInvoices(),
//                   ),
//                   const SizedBox(height: 14),

//                   // From CreatedAt
//                   _sectionLabel(
//                     'From CreatedAt Date',
//                     Icons.calendar_month_outlined,
//                   ),
//                   const SizedBox(height: 6),
//                   _dateField(
//                     date: _fromCreatedAt,
//                     onTap: () async {
//                       final d = await _pickDate(_fromCreatedAt);
//                       if (d != null) setState(() => _fromCreatedAt = d);
//                     },
//                   ),
//                   const SizedBox(height: 12),

//                   // To CreatedAt
//                   _sectionLabel(
//                     'To CreatedAt Date',
//                     Icons.calendar_month_outlined,
//                   ),
//                   const SizedBox(height: 6),
//                   _dateField(
//                     date: _toCreatedAt,
//                     onTap: () async {
//                       final d = await _pickDate(_toCreatedAt);
//                       if (d != null) setState(() => _toCreatedAt = d);
//                     },
//                   ),
//                   const SizedBox(height: 12),

//                   // From Invoice Date
//                   _sectionLabel(
//                     'From Invoice Date',
//                     Icons.calendar_month_outlined,
//                   ),
//                   const SizedBox(height: 6),
//                   _dateField(
//                     date: _fromInvoiceDate,
//                     onTap: () async {
//                       final d = await _pickDate(_fromInvoiceDate);
//                       if (d != null) setState(() => _fromInvoiceDate = d);
//                     },
//                   ),
//                   const SizedBox(height: 12),

//                   // To Invoice Date
//                   _sectionLabel(
//                     'To Invoice Date',
//                     Icons.calendar_month_outlined,
//                   ),
//                   const SizedBox(height: 6),
//                   _dateField(
//                     date: _toInvoiceDate,
//                     onTap: () async {
//                       final d = await _pickDate(_toInvoiceDate);
//                       if (d != null) setState(() => _toInvoiceDate = d);
//                     },
//                   ),
//                   const SizedBox(height: 16),

//                   // Amount Range
//                   _sectionLabel('Amount Range', Icons.currency_rupee),
//                   const SizedBox(height: 10),
//                   SliderTheme(
//                     data: SliderTheme.of(context).copyWith(
//                       activeTrackColor: AppColors.accentBlue,
//                       inactiveTrackColor: AppColors.bgItem,
//                       thumbColor: AppColors.accentBlue,
//                       overlayColor: AppColors.accentBlue.withOpacity(0.1),
//                       rangeThumbShape: const RoundRangeSliderThumbShape(
//                         enabledThumbRadius: 8,
//                       ),
//                       rangeTrackShape: const RoundedRectRangeSliderTrackShape(),
//                     ),
//                     child: RangeSlider(
//                       values: RangeValues(_minAmount, _maxAmount),
//                       min: _absoluteMin,
//                       max: _absoluteMax,
//                       divisions: 100,
//                       onChanged: (v) => setState(() {
//                         _minAmount = v.start;
//                         _maxAmount = v.end;
//                       }),
//                     ),
//                   ),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: _amountBox('Min', '₹${_minAmount.toInt()}'),
//                       ),
//                       Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 10),
//                         child: Container(
//                           width: 16,
//                           height: 1,
//                           color: AppColors.borderColor.withOpacity(0.4),
//                         ),
//                       ),
//                       Expanded(
//                         child: _amountBox('Max', '₹${_maxAmount.toInt()}'),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 16),

//                   // Sort By
//                   _sectionLabel('Sort By', Icons.sort),
//                   const SizedBox(height: 6),
//                   _dropdownField(
//                     value: _selectedSortBy,
//                     items: _sortByOptions,
//                     onChanged: (v) => setState(
//                       () => _selectedSortBy = v ?? _sortByOptions.first,
//                     ),
//                   ),
//                   const SizedBox(height: 12),

//                   // Sort Order
//                   _sectionLabel('Sort Order', Icons.swap_vert),
//                   const SizedBox(height: 6),
//                   _dropdownField(
//                     value: _selectedSortOrder,
//                     items: _sortOrderOptions,
//                     onChanged: (v) => setState(
//                       () => _selectedSortOrder = v ?? _sortOrderOptions.first,
//                     ),
//                   ),
//                   const SizedBox(height: 16),

//                   // Apply
//                   GestureDetector(
//                     onTap: _loadInvoices,
//                     child: Container(
//                       width: double.infinity,
//                       padding: const EdgeInsets.symmetric(vertical: 13),
//                       decoration: BoxDecoration(
//                         gradient: AppColors.gradient,
//                         borderRadius: BorderRadius.circular(12),
//                         boxShadow: [
//                           BoxShadow(
//                             color: AppColors.accentBlue.withOpacity(0.3),
//                             blurRadius: 8,
//                             offset: const Offset(0, 3),
//                           ),
//                         ],
//                       ),
//                       child: const Center(
//                         child: Text(
//                           'Apply Filters',
//                           style: TextStyle(
//                             fontSize: 13,
//                             fontWeight: FontWeight.w600,
//                             color: Colors.white,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ],
//       ),
//     );
//   }

//   // ── Filter helpers ─────────────────────────────────────────────────────────

//   Widget _sectionLabel(String label, IconData icon) => Row(
//     children: [
//       Icon(icon, size: 14, color: AppColors.textSecond),
//       const SizedBox(width: 6),
//       Text(
//         label,
//         style: const TextStyle(
//           fontSize: 13,
//           fontWeight: FontWeight.w600,
//           color: AppColors.textPrimary,
//         ),
//       ),
//     ],
//   );

//   Widget _filterField({
//     required TextEditingController controller,
//     required String hint,
//     required IconData icon,
//     required Function(String) onSubmit,
//   }) => Container(
//     decoration: BoxDecoration(
//       color: AppColors.bgItem,
//       borderRadius: BorderRadius.circular(10),
//       border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
//     ),
//     child: TextField(
//       controller: controller,
//       style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
//       decoration: InputDecoration(
//         hintText: hint,
//         hintStyle: const TextStyle(fontSize: 13, color: AppColors.textMuted),
//         prefixIcon: Icon(icon, size: 16, color: AppColors.textMuted),
//         border: InputBorder.none,
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 12,
//           vertical: 12,
//         ),
//         isDense: true,
//       ),
//       onSubmitted: onSubmit,
//     ),
//   );

//   Widget _dateField({
//     required DateTime? date,
//     required VoidCallback onTap,
//   }) => GestureDetector(
//     onTap: onTap,
//     child: Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//       decoration: BoxDecoration(
//         color: AppColors.bgItem,
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(
//             date != null ? DateFormat('dd-MM-yyyy').format(date) : 'dd-mm-yyyy',
//             style: TextStyle(
//               fontSize: 13,
//               color: date != null ? AppColors.textPrimary : AppColors.textMuted,
//             ),
//           ),
//           const Icon(
//             Icons.calendar_today_outlined,
//             size: 16,
//             color: AppColors.textSecond,
//           ),
//         ],
//       ),
//     ),
//   );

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

//   Widget _dropdownField({
//     required String value,
//     required List<String> items,
//     required ValueChanged<String?> onChanged,
//   }) => Container(
//     padding: const EdgeInsets.symmetric(horizontal: 12),
//     decoration: BoxDecoration(
//       color: AppColors.bgItem,
//       borderRadius: BorderRadius.circular(10),
//       border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
//     ),
//     child: DropdownButtonHideUnderline(
//       child: DropdownButton<String>(
//         value: value,
//         isExpanded: true,
//         dropdownColor: Colors.white,
//         style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
//         icon: const Icon(
//           Icons.keyboard_arrow_down_rounded,
//           color: AppColors.textSecond,
//           size: 20,
//         ),
//         items: items
//             .map(
//               (s) => DropdownMenuItem(
//                 value: s,
//                 child: Text(
//                   s,
//                   style: const TextStyle(
//                     fontSize: 13,
//                     color: AppColors.textPrimary,
//                   ),
//                 ),
//               ),
//             )
//             .toList(),
//         onChanged: onChanged,
//       ),
//     ),
//   );

//   // ── Invoice Card ───────────────────────────────────────────────────────────

//   Widget _buildInvoiceCard(
//     Map<String, dynamic> invoice,
//     int idx,
//     ResponsiveHelper r,
//   ) {
//     final invoiceDate = invoice['invoiceDate'] != null
//         ? DateFormat(
//             'dd MMM yyyy',
//           ).format(DateTime.parse(invoice['invoiceDate']))
//         : '—';
//     final createdAt = invoice['createdAt'] != null
//         ? DateFormat('dd MMM yyyy').format(DateTime.parse(invoice['createdAt']))
//         : '—';
//     final amount = (invoice['grandTotal'] ?? invoice['totalAmount'] ?? 0)
//         .toDouble();
//     final itemCount = (invoice['items'] as List?)?.length ?? 0;
//     final invoiceNumber = invoice['invoiceNumber']?.toString() ?? '';
//     final customer = invoice['customerName'] ?? 'Unknown Customer';

//     return Container(
//       margin: const EdgeInsets.only(bottom: 10),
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
//       child: Material(
//         color: Colors.transparent,
//         borderRadius: BorderRadius.circular(16),
//         child: InkWell(
//           borderRadius: BorderRadius.circular(16),
//           onTap: () =>
//               _navigateToInvoiceDetails(invoice['_id']?.toString() ?? ''),
//           child: Padding(
//             padding: const EdgeInsets.all(14),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Top row
//                 Row(
//                   children: [
//                     Container(
//                       width: 28,
//                       height: 28,
//                       decoration: BoxDecoration(
//                         color: AppColors.accentBlue.withOpacity(0.08),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: Center(
//                         child: Text(
//                           '${idx + 1}',
//                           style: const TextStyle(
//                             fontSize: 11,
//                             fontWeight: FontWeight.w700,
//                             color: AppColors.accentBlue,
//                           ),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     const Icon(
//                       Icons.person,
//                       size: 13,
//                       color: AppColors.accentBlue,
//                     ),
//                     const SizedBox(width: 4),
//                     Expanded(
//                       child: Text(
//                         customer,
//                         style: const TextStyle(
//                           fontSize: 14,
//                           fontWeight: FontWeight.w700,
//                           color: AppColors.textPrimary,
//                         ),
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                     ),
//                     if (invoiceNumber.isNotEmpty)
//                       Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 8,
//                           vertical: 4,
//                         ),
//                         decoration: BoxDecoration(
//                           color: AppColors.accentBlue.withOpacity(0.08),
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: Text(
//                           invoiceNumber,
//                           style: const TextStyle(
//                             fontSize: 10,
//                             fontWeight: FontWeight.w700,
//                             color: AppColors.accentBlue,
//                           ),
//                         ),
//                       ),
//                   ],
//                 ),

//                 const SizedBox(height: 10),
//                 const Divider(height: 1, color: Color(0xFFEEEEEE)),
//                 const SizedBox(height: 10),

//                 // Info chips
//                 Row(
//                   children: [
//                     _infoChip(
//                       Icons.calendar_today_outlined,
//                       'Invoice Date',
//                       invoiceDate,
//                     ),
//                     const SizedBox(width: 12),
//                     _infoChip(Icons.access_time_outlined, 'Created', createdAt),
//                     const SizedBox(width: 12),
//                     _infoChip(Icons.list_alt_outlined, 'Items', '$itemCount'),
//                   ],
//                 ),

//                 const SizedBox(height: 10),
//                 const Divider(height: 1, color: Color(0xFFEEEEEE)),
//                 const SizedBox(height: 8),

//                 // Amount + view
//                 Row(
//                   children: [
//                     Text(
//                       '₹${amount.toStringAsFixed(2)}',
//                       style: const TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.w800,
//                         color: AppColors.textPrimary,
//                       ),
//                     ),
//                     const Spacer(),
//                     const Text(
//                       'View Details',
//                       style: TextStyle(
//                         fontSize: 12,
//                         fontWeight: FontWeight.w600,
//                         color: AppColors.textSecond,
//                       ),
//                     ),

//                     const SizedBox(width: 10),
//                     GestureDetector(
//                       onTap: () =>
//                           _confirmDelete(invoice['_id']?.toString() ?? ''),
//                       child: Container(
//                         width: 30,
//                         height: 30,
//                         decoration: BoxDecoration(
//                           color: Colors.red.withOpacity(0.1),
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: const Icon(
//                           Icons.delete_outline,
//                           color: Colors.red,
//                           size: 15,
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

//   Widget _infoChip(IconData icon, String label, String value) => Expanded(
//     child: Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Icon(icon, size: 11, color: AppColors.textMuted),
//         const SizedBox(width: 4),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 label,
//                 style: const TextStyle(fontSize: 9, color: AppColors.textMuted),
//               ),
//               Text(
//                 value,
//                 style: const TextStyle(
//                   fontSize: 11,
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.textSecond,
//                 ),
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ],
//           ),
//         ),
//       ],
//     ),
//   );

//   Widget _buildEmpty(String message) => Center(
//     child: Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         ShaderMask(
//           shaderCallback: (b) => AppColors.gradient.createShader(b),
//           child: const Icon(
//             Icons.receipt_long_outlined,
//             size: 52,
//             color: Colors.white,
//           ),
//         ),
//         const SizedBox(height: 14),
//         Text(
//           message,
//           style: const TextStyle(
//             fontSize: 15,
//             fontWeight: FontWeight.w600,
//             color: AppColors.textPrimary,
//           ),
//         ),
//         const SizedBox(height: 6),
//         const Text(
//           'Tap Create Invoice to add one',
//           style: TextStyle(fontSize: 12, color: AppColors.textMuted),
//         ),
//       ],
//     ),
//   );

//   // ── Navigation ─────────────────────────────────────────────────────────────

//   void _navigateToInvoiceDetails(String invoiceId) async {
//     final result = await Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => InvoiceDetailsPage(invoiceId: invoiceId),
//       ),
//     );
//     if (result == true) _loadInvoices();
//   }

//   Future<void> _confirmDelete(String id) async {
//     if (id.isEmpty) return;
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
//                 'Delete Invoice?',
//                 style: TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.textPrimary,
//                 ),
//               ),
//               const SizedBox(height: 8),
//               const Text(
//                 'Are you sure you want to delete this invoice?',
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
//       // Call your delete API here if available
//       // await InvoiceSectionApiService.deleteInvoice(id);
//       _loadInvoices();
//     }
//   }
// }

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/services/accounting/invoice/invoice_page_apis.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/views/accounting/invoices/create_invoice_page.dart';
import 'package:vertical_living/views/accounting/invoices/invoice_details_page.dart';

class InvoiceSection extends StatefulWidget {
  final String organizationId;
  const InvoiceSection({Key? key, required this.organizationId})
    : super(key: key);

  @override
  _InvoiceSectionState createState() => _InvoiceSectionState();
}

class _InvoiceSectionState extends State<InvoiceSection> {
  late Future<dynamic> _invoicesFuture;

  final _searchCtrl = TextEditingController();
  DateTime? _fromCreatedAt;
  DateTime? _toCreatedAt;
  DateTime? _fromInvoiceDate;
  DateTime? _toInvoiceDate;
  bool _filtersExpanded = false;

  double _minAmount = 0;
  double _maxAmount = 1000000;
  final double _absoluteMin = 0;
  final double _absoluteMax = 1000000;

  final List<String> _sortByOptions = [
    'Created Date',
    'Invoice Date',
    'Due Date',
    'Grand Total',
    'Customer Name',
  ];
  String _selectedSortBy = 'Created Date';

  final List<String> _sortOrderOptions = ['Descending', 'Ascending'];
  String _selectedSortOrder = 'Descending';

  @override
  void initState() {
    super.initState();
    _loadInvoices();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _loadInvoices() {
    final params = <String, dynamic>{
      'organizationId': widget.organizationId,
      'limit': 9999, // ← ADD THIS
      'page': 1, // ← ADD THIS
      if (_searchCtrl.text.trim().isNotEmpty) 'search': _searchCtrl.text.trim(),
      if (_fromCreatedAt != null)
        'createdFromDate': DateFormat('yyyy-MM-dd').format(_fromCreatedAt!),
      if (_toCreatedAt != null)
        'createdToDate': DateFormat('yyyy-MM-dd').format(_toCreatedAt!),
      if (_fromInvoiceDate != null)
        'invoiceFromDate': DateFormat('yyyy-MM-dd').format(_fromInvoiceDate!),
      if (_toInvoiceDate != null)
        'invoiceToDate': DateFormat('yyyy-MM-dd').format(_toInvoiceDate!),
      if (_minAmount != _absoluteMin)
        'minAmount': _minAmount.toInt().toString(),
      if (_maxAmount != _absoluteMax)
        'maxAmount': _maxAmount.toInt().toString(),
      'sortBy': _selectedSortBy.toLowerCase().replaceAll(' ', ''),
      'sortOrder': _selectedSortOrder.toLowerCase(),
    };

    setState(() {
      _invoicesFuture = InvoiceSectionApiService.getAllInvoices(params).then((
        res,
      ) {
        if (res.data is List) {
          (res.data as List).sort((a, b) {
            final aDate =
                DateTime.tryParse(a['createdAt'] ?? '') ?? DateTime(2000);
            final bDate =
                DateTime.tryParse(b['createdAt'] ?? '') ?? DateTime(2000);
            return bDate.compareTo(aDate);
          });
        }
        // Debug — remove after confirming
        debugPrint('Invoice count: ${(res.data as List?)?.length}');
        debugPrint('Success: ${res.success}, Message: ${res.message}');
        return res;
      });
    });
  }

  void _clearFilters() {
    setState(() {
      _searchCtrl.clear();
      _fromCreatedAt = _toCreatedAt = _fromInvoiceDate = _toInvoiceDate = null;
      _minAmount = _absoluteMin;
      _maxAmount = _absoluteMax;
      _selectedSortBy = _sortByOptions.first;
      _selectedSortOrder = _sortOrderOptions.first;
    });
    _loadInvoices();
  }

  bool get _hasActiveFilters =>
      _searchCtrl.text.trim().isNotEmpty ||
      _fromCreatedAt != null ||
      _toCreatedAt != null ||
      _fromInvoiceDate != null ||
      _toInvoiceDate != null ||
      _minAmount != _absoluteMin ||
      _maxAmount != _absoluteMax ||
      _selectedSortBy != _sortByOptions.first ||
      _selectedSortOrder != _sortOrderOptions.first;

  int get _activeFilterCount {
    int c = 0;
    if (_searchCtrl.text.trim().isNotEmpty) c++;
    if (_fromCreatedAt != null) c++;
    if (_toCreatedAt != null) c++;
    if (_fromInvoiceDate != null) c++;
    if (_toInvoiceDate != null) c++;
    if (_minAmount != _absoluteMin || _maxAmount != _absoluteMax) c++;
    return c;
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

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: _buildAppBar(r),
      body: SafeArea(
        child: FutureBuilder<dynamic>(
          future: _invoicesFuture,
          builder: (context, snapshot) {
            final response = snapshot.data;
            final List<dynamic> invoices = (response?.data is List)
                ? response.data as List<dynamic>
                : [];

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _buildFilterCard(r)),
                if (snapshot.connectionState == ConnectionState.waiting)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.accentBlue,
                      ),
                    ),
                  )
                else if (snapshot.hasError ||
                    response == null ||
                    response.success != true)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _buildEmpty(
                      response?.message ?? 'Failed to load invoices',
                    ),
                  )
                else if (invoices.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _buildEmpty('No invoices found'),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (_, i) => _buildInvoiceCard(
                          invoices[i] as Map<String, dynamic>,
                          i,
                          r,
                        ),
                        childCount: invoices.length,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  AppBar _buildAppBar(ResponsiveHelper r) => AppBar(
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
    titleSpacing: 0,
    leading: IconButton(
      icon: const Icon(
        Icons.arrow_back_ios_new,
        color: AppColors.textPrimary,
        size: 18,
      ),
      onPressed: () => Navigator.pop(context),
    ),
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Invoice Accounts',
          style: TextStyle(
            fontSize: r.getFontSize(17),
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Text(
              'Account',
              style: TextStyle(color: AppColors.textMuted, fontSize: 11),
            ),
            Icon(Icons.chevron_right, color: AppColors.textMuted, size: 14),
            Text(
              'Invoice',
              style: TextStyle(color: AppColors.textMuted, fontSize: 11),
            ),
          ],
        ),
      ],
    ),
    actions: [
      GestureDetector(
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  CreateInvoicePage(organizationId: widget.organizationId),
            ),
          );
          if (result == true) _loadInvoices();
        },
        child: Container(
          margin: const EdgeInsets.only(right: 14, top: 10, bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            gradient: AppColors.gradient,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: AppColors.accentBlue.withOpacity(0.3),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.add, color: Colors.white, size: 15),
              SizedBox(width: 4),
              Text(
                'Create Invoice',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _buildFilterCard(ResponsiveHelper r) {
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
                  if (_hasActiveFilters) ...[
                    GestureDetector(
                      onTap: _clearFilters,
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
                          'Clear All${_activeFilterCount > 0 ? ' ($_activeFilterCount)' : ''}',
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
                  _sectionLabel('Search', Icons.search),
                  const SizedBox(height: 6),
                  _filterField(
                    controller: _searchCtrl,
                    hint: 'Invoice number, customer name...',
                    icon: Icons.search,
                    onSubmit: (_) => _loadInvoices(),
                  ),
                  const SizedBox(height: 14),
                  _sectionLabel(
                    'From CreatedAt Date',
                    Icons.calendar_month_outlined,
                  ),
                  const SizedBox(height: 6),
                  _dateField(
                    date: _fromCreatedAt,
                    onTap: () async {
                      final d = await _pickDate(_fromCreatedAt);
                      if (d != null) setState(() => _fromCreatedAt = d);
                    },
                  ),
                  const SizedBox(height: 12),
                  _sectionLabel(
                    'To CreatedAt Date',
                    Icons.calendar_month_outlined,
                  ),
                  const SizedBox(height: 6),
                  _dateField(
                    date: _toCreatedAt,
                    onTap: () async {
                      final d = await _pickDate(_toCreatedAt);
                      if (d != null) setState(() => _toCreatedAt = d);
                    },
                  ),
                  const SizedBox(height: 12),
                  _sectionLabel(
                    'From Invoice Date',
                    Icons.calendar_month_outlined,
                  ),
                  const SizedBox(height: 6),
                  _dateField(
                    date: _fromInvoiceDate,
                    onTap: () async {
                      final d = await _pickDate(_fromInvoiceDate);
                      if (d != null) setState(() => _fromInvoiceDate = d);
                    },
                  ),
                  const SizedBox(height: 12),
                  _sectionLabel(
                    'To Invoice Date',
                    Icons.calendar_month_outlined,
                  ),
                  const SizedBox(height: 6),
                  _dateField(
                    date: _toInvoiceDate,
                    onTap: () async {
                      final d = await _pickDate(_toInvoiceDate);
                      if (d != null) setState(() => _toInvoiceDate = d);
                    },
                  ),
                  const SizedBox(height: 16),
                  _sectionLabel('Amount Range', Icons.currency_rupee),
                  const SizedBox(height: 10),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: AppColors.accentBlue,
                      inactiveTrackColor: AppColors.bgItem,
                      thumbColor: AppColors.accentBlue,
                      overlayColor: AppColors.accentBlue.withOpacity(0.1),
                      rangeThumbShape: const RoundRangeSliderThumbShape(
                        enabledThumbRadius: 8,
                      ),
                      rangeTrackShape: const RoundedRectRangeSliderTrackShape(),
                    ),
                    child: RangeSlider(
                      values: RangeValues(_minAmount, _maxAmount),
                      min: _absoluteMin,
                      max: _absoluteMax,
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
                  _sectionLabel('Sort By', Icons.sort),
                  const SizedBox(height: 6),
                  _dropdownField(
                    value: _selectedSortBy,
                    items: _sortByOptions,
                    onChanged: (v) => setState(
                      () => _selectedSortBy = v ?? _sortByOptions.first,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _sectionLabel('Sort Order', Icons.swap_vert),
                  const SizedBox(height: 6),
                  _dropdownField(
                    value: _selectedSortOrder,
                    items: _sortOrderOptions,
                    onChanged: (v) => setState(
                      () => _selectedSortOrder = v ?? _sortOrderOptions.first,
                    ),
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: _loadInvoices,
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

  Widget _dateField({
    required DateTime? date,
    required VoidCallback onTap,
  }) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            date != null ? DateFormat('dd-MM-yyyy').format(date) : 'dd-mm-yyyy',
            style: TextStyle(
              fontSize: 13,
              color: date != null ? AppColors.textPrimary : AppColors.textMuted,
            ),
          ),
          const Icon(
            Icons.calendar_today_outlined,
            size: 16,
            color: AppColors.textSecond,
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

  Widget _buildInvoiceCard(
    Map<String, dynamic> invoice,
    int idx,
    ResponsiveHelper r,
  ) {
    final invoiceDate = invoice['invoiceDate'] != null
        ? DateFormat(
            'dd MMM yyyy',
          ).format(DateTime.parse(invoice['invoiceDate']))
        : '—';
    final createdAt = invoice['createdAt'] != null
        ? DateFormat('dd MMM yyyy').format(DateTime.parse(invoice['createdAt']))
        : '—';
    final amount = (invoice['grandTotal'] ?? invoice['totalAmount'] ?? 0)
        .toDouble();
    final itemCount = (invoice['items'] as List?)?.length ?? 0;
    final invoiceNumber = invoice['invoiceNumber']?.toString() ?? '';
    final customer = invoice['customerName'] ?? 'Unknown Customer';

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
          onTap: () =>
              _navigateToInvoiceDetails(invoice['_id']?.toString() ?? ''),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                        customer,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (invoiceNumber.isNotEmpty)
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
                          invoiceNumber,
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
                Row(
                  children: [
                    _infoChip(
                      Icons.calendar_today_outlined,
                      'Invoice Date',
                      invoiceDate,
                    ),
                    const SizedBox(width: 12),
                    _infoChip(Icons.access_time_outlined, 'Created', createdAt),
                    const SizedBox(width: 12),
                    _infoChip(Icons.list_alt_outlined, 'Items', '$itemCount'),
                  ],
                ),
                const SizedBox(height: 10),
                const Divider(height: 1, color: Color(0xFFEEEEEE)),
                const SizedBox(height: 8),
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
                    const Text(
                      'View Details',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecond,
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () =>
                          _confirmDelete(invoice['_id']?.toString() ?? ''),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                          size: 15,
                        ),
                      ),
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

  Widget _buildEmpty(String message) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.receipt_long_outlined,
          size: 52,
          color: AppColors.textMuted,
        ),
        const SizedBox(height: 14),
        Text(
          message,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Tap Create Invoice to add one',
          style: TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
      ],
    ),
  );

  void _navigateToInvoiceDetails(String invoiceId) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => InvoiceDetailsPage(invoiceId: invoiceId),
      ),
    );
    if (result == true) _loadInvoices();
  }

  Future<void> _confirmDelete(String id) async {
    if (id.isEmpty) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                  size: 26,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Delete Invoice?',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Are you sure you want to delete this invoice?',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.textSecond),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: BorderSide(
                          color: AppColors.borderColor.withOpacity(0.3),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          color: AppColors.textSecond,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Delete',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (ok == true) {
      _loadInvoices();
    }
  }
}
