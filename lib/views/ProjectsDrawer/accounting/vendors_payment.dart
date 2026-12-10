// // ...existing code...
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/views/ProjectsDrawer/accounting/createVendorPayment.dart';
// import 'package:vertical_living/views/ProjectsDrawer/accounting/create_order.dart';
// import 'package:vertical_living/views/ProjectsDrawer/accounting/vendor_payment_detail.dart';

// import '../../../services/payment/vendor_payment_service.dart';

// class VendorsPayment extends StatefulWidget {
//   // final String userRole;
//   final String organizationId;
//   const VendorsPayment({super.key, required this.organizationId});

//   @override
//   State<VendorsPayment> createState() => _VendorsPaymentState();
// }

// class _VendorsPaymentState extends State<VendorsPayment> {
//   bool _loading = false;
//   List<Map<String, dynamic>> _payments = []; // replace with real model
//   final TextEditingController _searchCtrl = TextEditingController();

//   DateTime? _fromCreatedAt;
//   DateTime? _toCreatedAt;
//   DateTime? _fromPurchaseDate;
//   DateTime? _toPaymentDate;
//   DateTime? _fromPaymentDate;

//   final List<String> _sortByOptions = [
//     'Created Date',
//     'Purchase Date',
//     'Vendor Name',
//     'Total Amount',
//   ];
//   String _selectedSortBy = 'Created Date';

//   final List<String> _sortOrderOptions = ['Descending', 'Ascending'];
//   String _selectedSortOrder = 'Descending';

//   @override
//   void initState() {
//     super.initState();
//     _loadOrders();
//   }

//   Future<void> _loadOrders() async {
//     setState(() => _loading = true);
//     try {
//       final response = await VendorPaymentService.getAllVendorPayments(
//         organizationId: widget.organizationId,
//         search: _searchCtrl.text.trim().isNotEmpty
//             ? _searchCtrl.text.trim()
//             : null,
//         sortBy: _selectedSortBy.toLowerCase().replaceAll(' ', ''),
//         sortOrder: _selectedSortOrder.toLowerCase(),
//       );

//       if (response.success) {
//         setState(() {
//           _payments = List<Map<String, dynamic>>.from(
//             response.data?['payments'] ?? [],
//           );
//           _loading = false;
//         });
//       } else {
//         setState(() => _loading = false);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Failed to load payments: ${response.message}'),
//           ),
//         );
//       }
//     } catch (e) {
//       setState(() => _loading = false);
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('Error loading payments: $e')));
//     }
//   }

//   Future<void> _deletePayment(String id, int index) async {
//     final confirmed = await showDialog<bool>(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text('Delete Payment'),
//         content: const Text('Are you sure you want to delete this payment?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(ctx).pop(false),
//             child: const Text('Cancel'),
//           ),
//           TextButton(
//             onPressed: () => Navigator.of(ctx).pop(true),
//             child: const Text('Delete', style: TextStyle(color: Colors.red)),
//           ),
//         ],
//       ),
//     );
//     if (confirmed != true) return;

//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (_) => const Center(child: CircularProgressIndicator()),
//     );
//     try {
//       final resp = await VendorPaymentService.deleteVendorPayment(id: id);
//       Navigator.of(context).pop();
//       if (resp.success == true) {
//         setState(() => _payments.removeAt(index));
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(const SnackBar(content: Text('Payment deleted')));
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(resp.message?.toString() ?? 'Failed to delete'),
//           ),
//         );
//       }
//     } catch (e) {
//       Navigator.of(context).pop();
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('Error: $e')));
//     }
//   }

//   Future<DateTime?> _pickDate(BuildContext ctx, DateTime? initial) async {
//     final d = await showDatePicker(
//       context: ctx,
//       initialDate: initial ?? DateTime.now(),
//       firstDate: DateTime(2000),
//       lastDate: DateTime(2100),
//     );
//     return d;
//   }

//   Widget _buildFilters(BuildContext ctx, bool compact) {
//     final dateText = (DateTime? d) =>
//         d == null ? 'dd-mm-yyyy' : DateFormat('dd-MM-yyyy').format(d);
//     final inputDecoration = InputDecoration(
//       border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
//       isDense: true,
//       contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//     );

//     final filters = Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Padding(
//           padding: EdgeInsets.only(bottom: 8.0),
//           child: Text('Filters', style: TextStyle(fontWeight: FontWeight.w700)),
//         ),
//         TextFormField(
//           controller: _searchCtrl,
//           decoration: inputDecoration.copyWith(
//             hintText: 'Purchase Order number, vendor name...',
//           ),
//         ),
//         const SizedBox(height: 12),
//         Text(
//           'From CreatedAt Date',
//           style: Theme.of(context).textTheme.bodySmall,
//         ),
//         const SizedBox(height: 6),
//         InkWell(
//           onTap: () async {
//             final d = await _pickDate(ctx, _fromCreatedAt);
//             if (d != null) setState(() => _fromCreatedAt = d);
//           },
//           child: InputDecorator(
//             decoration: inputDecoration,
//             child: Text(dateText(_fromCreatedAt)),
//           ),
//         ),
//         const SizedBox(height: 8),
//         Text('To CreatedAt Date', style: Theme.of(context).textTheme.bodySmall),
//         const SizedBox(height: 6),
//         InkWell(
//           onTap: () async {
//             final d = await _pickDate(ctx, _toCreatedAt);
//             if (d != null) setState(() => _toCreatedAt = d);
//           },
//           child: InputDecorator(
//             decoration: inputDecoration,
//             child: Text(dateText(_toCreatedAt)),
//           ),
//         ),
//         const SizedBox(height: 8),
//         Text('Payment Date', style: Theme.of(context).textTheme.bodySmall),
//         const SizedBox(height: 6),
//         InkWell(
//           onTap: () async {
//             final d = await _pickDate(ctx, _fromPurchaseDate);
//             if (d != null) setState(() => _fromPurchaseDate = d);
//           },
//           child: InputDecorator(
//             decoration: inputDecoration,
//             child: Text(dateText(_fromPurchaseDate)),
//           ),
//         ),
//         const SizedBox(height: 8),

//         const SizedBox(height: 12),
//         const Text('Sort By', style: TextStyle(fontWeight: FontWeight.w600)),
//         const SizedBox(height: 6),
//         DropdownButtonFormField<String>(
//           value: _selectedSortBy,
//           items: _sortByOptions
//               .map((s) => DropdownMenuItem(value: s, child: Text(s)))
//               .toList(),
//           onChanged: (v) =>
//               setState(() => _selectedSortBy = v ?? _sortByOptions.first),
//           decoration: inputDecoration,
//         ),
//         const SizedBox(height: 12),
//         const Text('Sort Order', style: TextStyle(fontWeight: FontWeight.w600)),
//         const SizedBox(height: 6),
//         DropdownButtonFormField<String>(
//           value: _selectedSortOrder,
//           items: _sortOrderOptions
//               .map((s) => DropdownMenuItem(value: s, child: Text(s)))
//               .toList(),
//           onChanged: (v) =>
//               setState(() => _selectedSortOrder = v ?? _sortOrderOptions.first),
//           decoration: inputDecoration,
//         ),
//         const SizedBox(height: 12),
//         Row(
//           children: [
//             Expanded(
//               child: OutlinedButton(
//                 onPressed: () {
//                   setState(() {
//                     _searchCtrl.clear();
//                     _fromCreatedAt = _toCreatedAt = _toPaymentDate =
//                         _fromPaymentDate = null;
//                     _selectedSortBy = _sortByOptions.first;
//                     _selectedSortOrder = _sortOrderOptions.first;
//                   });
//                   _loadOrders();
//                 },
//                 child: const Text('Reset'),
//               ),
//             ),
//             const SizedBox(width: 8),
//             Expanded(
//               child: ElevatedButton(
//                 onPressed: () => _loadOrders(),
//                 child: const Text('Apply'),
//               ),
//             ),
//           ],
//         ),
//       ],
//     );

//     if (compact) {
//       return ExpansionTile(
//         title: const Text('Filters'),
//         children: [
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//             child: filters,
//           ),
//         ],
//       );
//     } else {
//       return Padding(padding: const EdgeInsets.all(12), child: filters);
//     }
//   }

//   Widget _buildContent() {
//     if (_loading) {
//       return const Center(child: CircularProgressIndicator());
//     }

//     if (_payments.isEmpty) {
//       return Center(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: const [
//             Icon(
//               Icons.inventory_2_outlined,
//               size: 64,
//               color: Colors.blueAccent,
//             ),
//             SizedBox(height: 12),
//             Text(
//               'No Payments Found',
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
//             ),
//             SizedBox(height: 6),
//             Text(
//               'Looks like there are no purchase yet.\nClick on Create Order to get started.',
//             ),
//           ],
//         ),
//       );
//     }

//     return RefreshIndicator(
//       onRefresh: _loadOrders,
//       child: SingleChildScrollView(
//         scrollDirection: Axis.horizontal,
//         child: SingleChildScrollView(
//           child: DataTable(
//             columns: const [
//               DataColumn(label: Text('S.No')),
//               DataColumn(label: Text('Vendor Name')),
//               DataColumn(label: Text('Payment Order No')),
//               DataColumn(label: Text('Payment Mode')),
//               DataColumn(label: Text('Created At')),
//               DataColumn(label: Text('Total Amount')),
//               DataColumn(label: Text('No. of Items')),
//               DataColumn(label: Text('Action')),
//             ],
//             rows: List.generate(_payments.length, (i) {
//               final p = _payments[i];
//               final createdDate = p['createdAt'] != null
//                   ? DateFormat(
//                       'dd-MM-yyyy',
//                     ).format(DateTime.parse(p['createdAt']))
//                   : '-';
//               return DataRow(
//                 onSelectChanged: (_) =>
//                     _openPaymentDetails(p['_id'] ?? p['id'] ?? ''),
//                 cells: [
//                   DataCell(Text('${i + 1}')),
//                   DataCell(Text(p['vendorName']?.toString() ?? '-')),
//                   DataCell(Text(p['paymentNumber']?.toString() ?? '-')),
//                   DataCell(Text(p['paymentMode']?.toString() ?? '-')),
//                   DataCell(Text(createdDate)),
//                   DataCell(
//                     Text('₹ ${(p['totalAmount'] ?? 0).toStringAsFixed(2)}'),
//                   ),
//                   DataCell(
//                     Text((p['items'] as List?)?.length.toString() ?? '0'),
//                   ),
//                   DataCell(
//                     IconButton(
//                       icon: const Icon(
//                         Icons.delete,
//                         color: Colors.red,
//                         size: 18,
//                       ),
//                       onPressed: () =>
//                           _deletePayment(p['_id'] ?? p['id'] ?? '', i),
//                       tooltip: 'Delete',
//                     ),
//                   ),
//                 ],
//               );
//             }),
//           ),
//         ),
//       ),
//     );
//   }

//   void _openPaymentDetails(String id) {
//     if (id.isEmpty) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text('Invalid payment id')));
//       return;
//     }
//     Navigator.of(context).push(
//       MaterialPageRoute(
//         builder: (_) => VendorPaymentDetail(
//           paymentId: id,
//           organizationId: widget.organizationId,
//         ),
//       ),
//     );
//   }

//   void _onCreateOrder() async {
//     // TODO: navigate to CreateOrder page. After create, refresh.
//     final created = await Navigator.of(context).push<bool>(
//       MaterialPageRoute(
//         builder: (_) =>
//             CreateVendorPayment(organizationId: widget.organizationId),
//       ),
//     );
//     if (created == true) {
//       Navigator.of(context).pop();
//       await _loadOrders();
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text('Order created')));
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isWide = MediaQuery.of(context).size.width >= 700;
//     return SafeArea(
//       child: Scaffold(
//         appBar: AppBar(
//           title: const Text('Create Vendor Payments'),
//           backgroundColor: Colors.blue[800],
//           elevation: 0,
//           actions: [
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 8.0),
//               child: TextButton.icon(
//                 onPressed: _onCreateOrder,
//                 icon: const Icon(Icons.add, color: Colors.white),
//                 label: const Text(
//                   'Create Order',
//                   style: TextStyle(color: Colors.white),
//                 ),
//                 style: TextButton.styleFrom(
//                   backgroundColor: Colors.blue,
//                   padding: const EdgeInsets.symmetric(horizontal: 12),
//                 ),
//               ),
//             ),
//           ],
//         ),
//         body: LayoutBuilder(
//           builder: (context, constraints) {
//             if (isWide) {
//               // two-column layout for wider devices
//               return Row(
//                 children: [
//                   Container(
//                     width: 320,
//                     color: Colors.white,
//                     child: SingleChildScrollView(
//                       child: _buildFilters(context, false),
//                     ),
//                   ),
//                   const VerticalDivider(width: 1),
//                   Expanded(
//                     child: RefreshIndicator(
//                       onRefresh: _loadOrders,
//                       child: _buildContent(),
//                     ),
//                   ),
//                 ],
//               );
//             } else {
//               // mobile layout: filters collapsible above content
//               return RefreshIndicator(
//                 onRefresh: _loadOrders,
//                 child: ListView(
//                   padding: const EdgeInsets.all(12),
//                   children: [
//                     _buildFilters(context, true),
//                     const SizedBox(height: 8),
//                     SizedBox(height: MediaQuery.of(context).size.height * 0.02),
//                     SizedBox(
//                       height: MediaQuery.of(context).size.height * 0.7,
//                       child: _buildContent(),
//                     ),
//                   ],
//                 ),
//               );
//             }
//           },
//         ),
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     _searchCtrl.dispose();
//     super.dispose();
//   }
// }
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/views/ProjectsDrawer/accounting/createVendorPayment.dart';
import 'package:vertical_living/views/ProjectsDrawer/accounting/vendor_payment_detail.dart';
import '../../../services/payment/vendor_payment_service.dart';

class VendorsPayment extends StatefulWidget {
  final String organizationId;
  const VendorsPayment({super.key, required this.organizationId});

  @override
  State<VendorsPayment> createState() => _VendorsPaymentState();
}

class _VendorsPaymentState extends State<VendorsPayment> {
  bool _loading = false;
  List<Map<String, dynamic>> _payments = [];
  bool _filtersExpanded = false;

  final _searchCtrl = TextEditingController();
  DateTime? _fromCreatedAt;
  DateTime? _toCreatedAt;
  DateTime? _fromPaymentDate;
  DateTime? _toPaymentDate;

  final _sortByOptions = const [
    'Created Date',
    'Purchase Date',
    'Vendor Name',
    'Total Amount',
  ];
  final _sortOrderOptions = const ['Descending', 'Ascending'];
  String _selectedSortBy = 'Created Date';
  String _selectedSortOrder = 'Descending';

  int get _activeFilterCount {
    int c = 0;
    if (_searchCtrl.text.trim().isNotEmpty) c++;
    if (_fromCreatedAt != null) c++;
    if (_toCreatedAt != null) c++;
    if (_fromPaymentDate != null) c++;
    if (_toPaymentDate != null) c++;
    return c;
  }

  @override
  void initState() {
    super.initState();
    _loadPayments();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadPayments() async {
    setState(() => _loading = true);
    try {
      final response = await VendorPaymentService.getAllVendorPayments(
        organizationId: widget.organizationId,
        search: _searchCtrl.text.trim().isNotEmpty
            ? _searchCtrl.text.trim()
            : null,
        sortBy: _selectedSortBy.toLowerCase().replaceAll(' ', ''),
        sortOrder: _selectedSortOrder.toLowerCase(),
        createdFromDate: _fromCreatedAt != null
            ? DateFormat('yyyy-MM-dd').format(_fromCreatedAt!)
            : null,
        createdToDate: _toCreatedAt != null
            ? DateFormat('yyyy-MM-dd').format(_toCreatedAt!)
            : null,
        paymentFromDate: _fromPaymentDate != null
            ? DateFormat('yyyy-MM-dd').format(_fromPaymentDate!)
            : null,
        paymentToDate: _toPaymentDate != null
            ? DateFormat('yyyy-MM-dd').format(_toPaymentDate!)
            : null,
      );
      if (mounted) {
        setState(() {
          _payments = response.success
              ? List<Map<String, dynamic>>.from(
                  response.data?['payments'] ?? [],
                )
              : [];
          _loading = false;
        });
        if (!response.success) _snack(response.message, isError: true);
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
      _snack('Error: $e', isError: true);
    }
  }

  void _resetFilters() {
    setState(() {
      _searchCtrl.clear();
      _fromCreatedAt = _toCreatedAt = _fromPaymentDate = _toPaymentDate = null;
      _selectedSortBy = _sortByOptions.first;
      _selectedSortOrder = _sortOrderOptions.first;
    });
    _loadPayments();
  }

  Future<DateTime?> _pickDate(DateTime? initial) => showDatePicker(
    context: context,
    initialDate: initial ?? DateTime.now(),
    firstDate: DateTime(2000),
    lastDate: DateTime(2100),
    builder: (ctx, child) => Theme(
      data: ThemeData.light().copyWith(
        colorScheme: const ColorScheme.light(primary: AppColors.accentBlue),
      ),
      child: child!,
    ),
  );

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

  Future<void> _deletePayment(String id, int index) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dlgCtx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.08),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.red.withOpacity(0.2)),
                ),
                child: const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                  size: 26,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Delete Payment?',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'This action cannot be undone.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(dlgCtx, false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        decoration: BoxDecoration(
                          color: AppColors.bgCard,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.borderColor.withOpacity(0.3),
                          ),
                        ),
                        child: const Center(
                          child: Text(
                            'Cancel',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              color: AppColors.textSecond,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(dlgCtx, true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.red.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Text(
                            'Delete',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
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
    if (ok != true) return;
    try {
      final resp = await VendorPaymentService.deleteVendorPayment(id: id);
      if (resp.success) {
        setState(() => _payments.removeAt(index));
        _snack('Payment deleted successfully');
      } else {
        _snack(resp.message, isError: true);
      }
    } catch (e) {
      _snack('Error: $e', isError: true);
    }
  }

  // ══════════════════════════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    final isWide = MediaQuery.of(context).size.width >= 700;

    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: _buildAppBar(r),
      body: isWide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 300,
                  child: Container(
                    color: Colors.white,
                    child: SingleChildScrollView(
                      child: _buildFilterPanel(r, compact: false),
                    ),
                  ),
                ),
                Container(
                  width: 1,
                  color: AppColors.borderColor.withOpacity(0.15),
                ),
                Expanded(child: _buildContent(r)),
              ],
            )
          : Column(
              children: [
                _buildFilterPanel(r, compact: true),
                Expanded(child: _buildContent(r)),
              ],
            ),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────

  AppBar _buildAppBar(ResponsiveHelper r) => AppBar(
    backgroundColor: AppColors.bgItem,
    elevation: 0,
    titleSpacing: 0,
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
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Vendor Payments',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                gradient: AppColors.gradient,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
            ShaderMask(
              shaderCallback: (b) => AppColors.gradient.createShader(b),
              child: const Text(
                'Account · Payments',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 10,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ],
    ),
    actions: [
      Padding(
        padding: const EdgeInsets.only(right: 14, top: 10, bottom: 10),
        child: GestureDetector(
          onTap: () async {
            final created = await Navigator.push<bool>(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    CreateVendorPayment(organizationId: widget.organizationId),
              ),
            );
            if (created == true) _loadPayments();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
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
                Icon(Icons.add, color: Colors.white, size: 14),
                SizedBox(width: 4),
                Text(
                  'Create',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );

  // ── Filter Panel ───────────────────────────────────────────────────────────

  Widget _buildFilterPanel(ResponsiveHelper r, {required bool compact}) {
    final body = Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search
          TextField(
            controller: _searchCtrl,
            style: const TextStyle(
              fontFamily: 'Poppins',
              color: AppColors.textPrimary,
              fontSize: 13,
            ),
            decoration: InputDecoration(
              hintText: 'Search vendor, payment no...',
              hintStyle: const TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textMuted,
                fontSize: 13,
              ),
              prefixIcon: const Icon(
                Icons.search,
                color: AppColors.accentBlue,
                size: 18,
              ),
              filled: true,
              fillColor: AppColors.bgCard,
              contentPadding: const EdgeInsets.symmetric(vertical: 11),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: AppColors.borderColor.withOpacity(0.2),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: AppColors.borderColor.withOpacity(0.2),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: AppColors.accentBlue,
                  width: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          _filterLabel('Created Date Range', r),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _dateChip('From', _fromCreatedAt, () async {
                  final d = await _pickDate(_fromCreatedAt);
                  if (d != null) setState(() => _fromCreatedAt = d);
                }, r),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _dateChip('To', _toCreatedAt, () async {
                  final d = await _pickDate(_toCreatedAt);
                  if (d != null) setState(() => _toCreatedAt = d);
                }, r),
              ),
            ],
          ),
          const SizedBox(height: 12),

          _filterLabel('Payment Date Range', r),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _dateChip('From', _fromPaymentDate, () async {
                  final d = await _pickDate(_fromPaymentDate);
                  if (d != null) setState(() => _fromPaymentDate = d);
                }, r),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _dateChip('To', _toPaymentDate, () async {
                  final d = await _pickDate(_toPaymentDate);
                  if (d != null) setState(() => _toPaymentDate = d);
                }, r),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _filterLabel('Sort By', r),
                    const SizedBox(height: 6),
                    _filterDropdown(
                      _sortByOptions,
                      _selectedSortBy,
                      (v) => setState(
                        () => _selectedSortBy = v ?? _sortByOptions.first,
                      ),
                      r,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _filterLabel('Order', r),
                    const SizedBox(height: 6),
                    _filterDropdown(
                      _sortOrderOptions,
                      _selectedSortOrder,
                      (v) => setState(
                        () => _selectedSortOrder = v ?? _sortOrderOptions.first,
                      ),
                      r,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: _resetFilters,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      color: AppColors.bgCard,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.borderColor.withOpacity(0.25),
                      ),
                    ),
                    child: const Center(
                      child: Text(
                        'Reset',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecond,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: GestureDetector(
                  onTap: _loadPayments,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      gradient: AppColors.gradient,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accentBlue.withOpacity(0.25),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Text(
                        'Apply Filters',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (compact) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            GestureDetector(
              onTap: () => setState(() => _filtersExpanded = !_filtersExpanded),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        gradient: AppColors.gradient,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: const Icon(
                        Icons.filter_list,
                        color: Colors.white,
                        size: 15,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'Filters',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    if (_activeFilterCount > 0) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          gradient: AppColors.gradient,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '$_activeFilterCount',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                    const Spacer(),
                    if (_activeFilterCount > 0)
                      GestureDetector(
                        onTap: _resetFilters,
                        child: const Text(
                          'Clear All',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            color: AppColors.accentBlue,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    const SizedBox(width: 8),
                    Icon(
                      _filtersExpanded ? Icons.expand_less : Icons.expand_more,
                      color: AppColors.accentBlue,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
            if (_filtersExpanded) ...[
              Divider(height: 1, color: AppColors.borderColor.withOpacity(0.2)),
              body,
            ],
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: const Icon(
                  Icons.filter_list,
                  color: Colors.white,
                  size: 15,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'Filters',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              if (_activeFilterCount > 0) ...[
                const Spacer(),
                GestureDetector(
                  onTap: _resetFilters,
                  child: const Text(
                    'Clear All',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: AppColors.accentBlue,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        body,
      ],
    );
  }

  Widget _filterLabel(String label, ResponsiveHelper r) => Text(
    label,
    style: TextStyle(
      fontFamily: 'Poppins',
      fontSize: r.getFontSize(11),
      fontWeight: FontWeight.w600,
      color: AppColors.textMuted,
    ),
  );

  Widget _dateChip(
    String label,
    DateTime? date,
    VoidCallback onTap,
    ResponsiveHelper r,
  ) {
    final has = date != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: has
              ? AppColors.accentBlue.withOpacity(0.08)
              : AppColors.bgCard,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: has
                ? AppColors.accentBlue.withOpacity(0.4)
                : AppColors.borderColor.withOpacity(0.2),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 12,
              color: has ? AppColors.accentBlue : AppColors.textMuted,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                has ? DateFormat('dd MMM yy').format(date!) : label,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(11),
                  fontWeight: has ? FontWeight.w600 : FontWeight.normal,
                  color: has ? AppColors.textPrimary : AppColors.textMuted,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterDropdown(
    List<String> items,
    String value,
    ValueChanged<String?> onChanged,
    ResponsiveHelper r,
  ) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10),
    decoration: BoxDecoration(
      color: AppColors.bgCard,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: value,
        isExpanded: true,
        dropdownColor: Colors.white,
        style: TextStyle(
          fontFamily: 'Poppins',
          color: AppColors.textPrimary,
          fontSize: r.getFontSize(12),
        ),
        icon: const Icon(
          Icons.keyboard_arrow_down_rounded,
          color: AppColors.accentBlue,
          size: 18,
        ),
        items: items
            .map((s) => DropdownMenuItem(value: s, child: Text(s)))
            .toList(),
        onChanged: onChanged,
      ),
    ),
  );

  // ── Content ────────────────────────────────────────────────────────────────

  Widget _buildContent(ResponsiveHelper r) {
    if (_loading)
      return const Center(
        child: CircularProgressIndicator(color: AppColors.accentBlue),
      );

    if (_payments.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.accentBlue.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.receipt_long_outlined,
                size: 34,
                color: AppColors.accentBlue,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'No Payments Found',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Tap Create to add a new vendor payment',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.accentBlue,
      onRefresh: _loadPayments,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _payments.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) => _buildPaymentCard(_payments[i], i, r),
      ),
    );
  }

  Widget _buildPaymentCard(
    Map<String, dynamic> p,
    int index,
    ResponsiveHelper r,
  ) {
    final createdAt = p['createdAt'] != null
        ? DateFormat(
            'dd MMM yyyy',
          ).format(DateTime.parse(p['createdAt'].toString()))
        : 'N/A';
    final amount = (p['totalAmount'] ?? 0);
    final amountStr =
        '₹${(amount is num ? amount.toDouble() : 0.0).toStringAsFixed(2)}';
    final itemCount = (p['items'] as List?)?.length ?? 0;
    final id = (p['_id'] ?? p['id'] ?? '').toString();

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VendorPaymentDetail(
            paymentId: id,
            organizationId: widget.organizationId,
          ),
        ),
      ).then((_) => _loadPayments()),
      child: Container(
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
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: const BoxDecoration(
                color: AppColors.bgItem,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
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
                    child: const Icon(
                      Icons.receipt_long_outlined,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          (p['vendorName'] ?? 'Unknown Vendor').toString(),
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          (p['paymentNumber'] ?? '-').toString(),
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            color: AppColors.textMuted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    color: AppColors.textMuted,
                    size: 18,
                  ),
                ],
              ),
            ),

            // Info row
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              child: Row(
                children: [
                  _infoCol(
                    Icons.payment_outlined,
                    'Mode',
                    (p['paymentMode'] ?? '-').toString(),
                    r,
                  ),
                  Container(
                    width: 1,
                    height: 28,
                    color: AppColors.borderColor.withOpacity(0.3),
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  _infoCol(Icons.currency_rupee, 'Amount', amountStr, r),
                  Container(
                    width: 1,
                    height: 28,
                    color: AppColors.borderColor.withOpacity(0.3),
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  _infoCol(
                    Icons.inventory_2_outlined,
                    'Items',
                    '$itemCount',
                    r,
                  ),
                  Container(
                    width: 1,
                    height: 28,
                    color: AppColors.borderColor.withOpacity(0.3),
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  _infoCol(
                    Icons.calendar_today_outlined,
                    'Created',
                    createdAt,
                    r,
                  ),
                ],
              ),
            ),

            // Footer
            Container(
              decoration: const BoxDecoration(
                color: AppColors.bgItem,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
              child: Row(
                children: [
                  ShaderMask(
                    shaderCallback: (b) => AppColors.gradient.createShader(b),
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
                  const Spacer(),
                  GestureDetector(
                    onTap: () => _deletePayment(id, index),
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.withOpacity(0.2)),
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
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCol(
    IconData icon,
    String label,
    String value,
    ResponsiveHelper r,
  ) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 10, color: AppColors.textMuted),
            const SizedBox(width: 3),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 9,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 11,
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
      ],
    ),
  );
}
