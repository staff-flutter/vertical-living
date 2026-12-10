// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:vertical_living/views/ProjectsDrawer/accounting/view_sales_order_details.dart';
// import '../../../services/accounting/sales_order_service.dart';
// import 'create_sales_order_page.dart';

// class SalesOrderPage extends StatefulWidget {
//   final String organizationId;
//   const SalesOrderPage({super.key, required this.organizationId});

//   @override
//   State<SalesOrderPage> createState() => _SalesOrderPageState();
// }

// class _SalesOrderPageState extends State<SalesOrderPage> {
//   bool _isLoading = false;
//   List<Map<String, dynamic>> _orders = [];

//   // Filters
//   final TextEditingController _searchCtrl = TextEditingController();
//   DateTime? _fromCreatedAt;
//   DateTime? _toCreatedAt;
//   DateTime? _fromOrderDate;
//   DateTime? _toOrderDate;
//   String _sortBy = 'Created Date';
//   String _sortOrder = 'Descending';

//   final List<String> _sortByOptions = ['Created Date','Grand Total','Customer Name', 'Sales Date'];
//   final List<String> _sortOrderOptions = ['Descending', 'Ascending'];

//   @override
//   void initState() {
//     super.initState();
//     _fetchOrders();
//   }

//   Future<void> _fetchOrders() async {
//     setState(() => _isLoading = true);
//     try {
//       final response = await SalesOrderService.getAllOrders(
//         organizationId: widget.organizationId,
//         search: _searchCtrl.text.isEmpty ? null : _searchCtrl.text,
//         sortBy: _sortBy.toLowerCase().replaceAll(' ', ''),
//         sortOrder: _sortOrder.toLowerCase().substring(0, 4), // 'desc' or 'asc'
//         createdFromDate: _fromCreatedAt?.toIso8601String(),
//         createdToDate: _toCreatedAt?.toIso8601String(),
//         fromSalesOrderDate: _fromOrderDate?.toIso8601String(),
//         toSalesOrderDate: _toOrderDate?.toIso8601String(),
//       );

//       if (response.success) {
//         setState(() {
//           _orders = List<Map<String, dynamic>>.from(response.data?['orders'] ?? []);
//         });
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(response.message)));
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   Future<void> _deleteOrder(String id) async {
//     final confirm = await showDialog<bool>(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text("Delete Order"),
//         content: const Text("Are you sure you want to delete this sales order?"),
//         actions: [
//           TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Cancel")),
//           TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Delete", style: TextStyle(color: Colors.red))),
//         ],
//       ),
//     );

//     if (confirm == true) {
//       final res = await SalesOrderService.deleteOrder(id: id);
//       if (res.success) {
//         _fetchOrders();
//         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Order deleted successfully")));
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message)));
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final width = MediaQuery.of(context).size.width;
//     final isDesktop = width > 900;

//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F7FA),
//       appBar: AppBar(
//         title: const Text("Sales Orders"),
//         elevation: 1,
//         backgroundColor: Colors.white,
//         foregroundColor: Colors.black,
//         actions: [
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//             child: ElevatedButton.icon(
//               onPressed: () async {
//                 final res = await Navigator.push(context, MaterialPageRoute(builder: (_) => CreateSalesOrderPage(organizationId: widget.organizationId)));
//                 if (res == true) _fetchOrders();
//               },
//               icon: const Icon(Icons.add, size: 18),
//               label: const Text("Create Sales Order"),
//               style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white),
//             ),
//           )
//         ],
//       ),
//       body: LayoutBuilder(builder: (context, constraints) {
//         if (isDesktop) {
//           return Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Filters Sidebar
//               Container(
//                 width: 300,
//                 color: Colors.white,
//                 child: SingleChildScrollView(child: _buildFilterSection(isCompact: false)),
//               ),
//               const VerticalDivider(width: 1),
//               // Content Grid
//               Expanded(child: _buildOrderGrid()),
//             ],
//           );
//         } else {
//           // Mobile Layout
//           return Column(
//             children: [
//               _buildFilterSection(isCompact: true),
//               Expanded(child: _buildOrderGrid()),
//             ],
//           );
//         }
//       }),
//     );
//   }

//   Widget _buildFilterSection({required bool isCompact}) {
//     final content = Container(
//         constraints: const BoxConstraints(maxHeight: 300),
//         child: SingleChildScrollView(
//             child:Padding(
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           if (!isCompact) ...[
//             const Text("Filters", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//             const SizedBox(height: 16),
//           ],

//           _filterLabel("Search"),
//           TextFormField(
//             controller: _searchCtrl,
//             decoration: _inputDecoration("Customer Name..."),
//           ),
//           const SizedBox(height: 12),

//           _filterLabel("From Created Date"),
//           _datePickerField(_fromCreatedAt, (d) => _fromCreatedAt = d),
//           const SizedBox(height: 8),

//           _filterLabel("To Created Date"),
//           _datePickerField(_toCreatedAt, (d) => _toCreatedAt = d),
//           const SizedBox(height: 12),

//           _filterLabel("From Sales Order Date"),
//           _datePickerField(_fromOrderDate, (d) => _fromOrderDate = d),
//           const SizedBox(height: 8),

//           _filterLabel("To Sales Order Date"),
//           _datePickerField(_toOrderDate, (d) => _toOrderDate = d),
//           const SizedBox(height: 12),

//           _filterLabel("Sort By"),
//           DropdownButtonFormField<String>(
//             value: _sortBy,
//             items: _sortByOptions.map((e) => DropdownMenuItem(value: e, child: Text(_sortBy))).toList(),
//             onChanged: (v) => setState(() => _sortBy = v!),
//             decoration: _inputDecoration(""),
//           ),
//           const SizedBox(height: 12),

//           _filterLabel("Sort Order"),
//           DropdownButtonFormField<String>(
//             value: _sortOrder,
//             items: _sortOrderOptions.map((e) => DropdownMenuItem(value: e, child: Text(_sortOrder))).toList(),
//             onChanged: (v) => setState(() => _sortOrder = v!),
//             decoration: _inputDecoration(""),
//           ),
//           const SizedBox(height: 20),

//           Row(
//             children: [
//               Expanded(
//                 child: OutlinedButton(
//                   onPressed: () {
//                     _searchCtrl.clear();
//                     setState(() {
//                       _fromCreatedAt = null; _toCreatedAt = null;
//                       _fromOrderDate = null; _toOrderDate = null;
//                       _sortBy = 'createdAt'; _sortOrder = 'desc';
//                     });
//                     _fetchOrders();
//                   },
//                   child: const Text("Reset"),
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Expanded(
//                 child: ElevatedButton(
//                   onPressed: _fetchOrders,
//                   style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white),
//                   child: const Text("Apply"),
//                 ),
//               ),
//             ],
//           )
//         ],
//       ),
//     )));

//     if (isCompact) {
//       return ExpansionTile(
//         title: const Text("Filters", style: TextStyle(fontWeight: FontWeight.bold)),
//         children: [content],
//       );
//     }
//     return content;
//   }

//   Widget _buildOrderGrid() {
//     if (_isLoading) return const Center(child: CircularProgressIndicator());
//     if (_orders.isEmpty) return const Center(child: Text("No Sales Orders Found"));

//     final width = MediaQuery.of(context).size.width;
//     // Responsive column count
//     int crossAxisCount = width > 1200 ? 3 : (width > 700 ? 2 : 1);

//     return GridView.builder(
//       padding: const EdgeInsets.all(16),
//       gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//         crossAxisCount: crossAxisCount,
//         childAspectRatio: 1.4,
//         crossAxisSpacing: 16,
//         mainAxisSpacing: 16,
//       ),
//       itemCount: _orders.length,
//       itemBuilder: (context, index) {
//         final order = _orders[index];
//         return Card(
//           elevation: 2,
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//           child: InkWell(
//             onTap: () => _viewDetails(order),
//             borderRadius: BorderRadius.circular(12),
//             child: Padding(
//               padding: const EdgeInsets.all(12),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Row(
//                     children: [
//                       Expanded(
//                         child: Text(
//                             order['customerName'] ?? 'Unknown',
//                             style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
//                             maxLines: 1,
//                             overflow: TextOverflow.ellipsis
//                         ),
//                       ),
//                       Container(
//                         padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
//                         decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(4)),
//                         child: Text("${order['_id'].toString().substring(0, 6)}...", style: TextStyle(fontSize: 9, color: Colors.blue.shade800)),
//                       )
//                     ],
//                   ),
//                   const SizedBox(height: 8),
//                   _infoRow(Icons.calendar_today, "Order", _formatDate(order['salesOrderDate'])),
//                   _infoRow(Icons.local_shipping, "Ship", _formatDate(order['expectedShipmentDate'])),
//                   const SizedBox(height: 8),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             const Text("Total", style: TextStyle(fontSize: 10, color: Colors.grey)),
//                             Text(
//                               "₹${(order['grandTotal'] ?? 0).toStringAsFixed(2)}",
//                               style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.green),
//                             ),
//                           ],
//                         ),
//                       ),
//                       IconButton(
//                         icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
//                         onPressed: () => _deleteOrder(order['_id']),
//                         padding: EdgeInsets.zero,
//                         constraints: const BoxConstraints(),
//                       )
//                     ],
//                   )
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }

//   void _viewDetails(Map<String, dynamic> order) {
//     Navigator.push(context, MaterialPageRoute(builder: (_) => SalesOrderDetailPage(orderId: order['_id'] ?? order['id'])));
//   }

//   Widget _infoRow(IconData icon, String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 4),
//       child: Row(children: [
//         Icon(icon, size: 12, color: Colors.grey),
//         const SizedBox(width: 4),
//         Text("$label: ", style: const TextStyle(color: Colors.grey, fontSize: 11)),
//         Expanded(child: Text(value, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis)),
//       ]),
//     );
//   }

//   Widget _filterLabel(String label) {
//     return Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)));
//   }

//   InputDecoration _inputDecoration(String hint) {
//     return InputDecoration(
//       hintText: hint,
//       isDense: true,
//       contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//       border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Colors.grey.shade300)),
//     );
//   }

//   Widget _datePickerField(DateTime? date, Function(DateTime) onSelect) {
//     return InkWell(
//       onTap: () async {
//         final d = await showDatePicker(context: context, initialDate: date ?? DateTime.now(), firstDate: DateTime(2000), lastDate: DateTime(2100));
//         if (d != null) setState(() => onSelect(d));
//       },
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//         decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade400), borderRadius: BorderRadius.circular(6)),
//         child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
//           Text(date != null ? DateFormat('dd-MM-yyyy').format(date) : "dd-mm-yyyy", style: TextStyle(color: date != null ? Colors.black : Colors.grey)),
//           const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
//         ]),
//       ),
//     );
//   }

//   String _formatDate(String? dateStr) {
//     if (dateStr == null) return '-';
//     try {
//       return DateFormat('dd-MM-yyyy').format(DateTime.parse(dateStr));
//     } catch (e) {
//       return dateStr;
//     }
//   }
// }
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import '../../../services/accounting/sales_order_service.dart';
import 'create_sales_order_page.dart';
import 'view_sales_order_details.dart';

class SalesOrderPage extends StatefulWidget {
  final String organizationId;
  const SalesOrderPage({super.key, required this.organizationId});

  @override
  State<SalesOrderPage> createState() => _SalesOrderPageState();
}

class _SalesOrderPageState extends State<SalesOrderPage> {
  bool _isLoading = false;
  List<Map<String, dynamic>> _orders = [];
  bool _filtersExpanded = false;

  final _searchCtrl = TextEditingController();
  DateTime? _fromCreatedAt;
  DateTime? _toCreatedAt;
  DateTime? _fromOrderDate;
  DateTime? _toOrderDate;
  String _sortBy = 'Created Date';
  String _sortOrder = 'Descending';

  final List<String> _sortByOptions = [
    'Created Date',
    'Grand Total',
    'Customer Name',
    'Sales Date',
  ];
  final List<String> _sortOrderOptions = ['Descending', 'Ascending'];

  int get _activeFilterCount {
    int c = 0;
    if (_searchCtrl.text.trim().isNotEmpty) c++;
    if (_fromCreatedAt != null) c++;
    if (_toCreatedAt != null) c++;
    if (_fromOrderDate != null) c++;
    if (_toOrderDate != null) c++;
    return c;
  }

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchOrders() async {
    setState(() => _isLoading = true);
    try {
      final response = await SalesOrderService.getAllOrders(
        organizationId: widget.organizationId,
        search: _searchCtrl.text.trim().isEmpty
            ? null
            : _searchCtrl.text.trim(),
        sortBy: _sortBy.toLowerCase().replaceAll(' ', ''),
        sortOrder: _sortOrder.toLowerCase().substring(0, 4),
        createdFromDate: _fromCreatedAt?.toIso8601String(),
        createdToDate: _toCreatedAt?.toIso8601String(),
        fromSalesOrderDate: _fromOrderDate?.toIso8601String(),
        toSalesOrderDate: _toOrderDate?.toIso8601String(),
      );
      if (response.success) {
        setState(
          () => _orders = List<Map<String, dynamic>>.from(
            response.data?['orders'] ?? [],
          ),
        );
      } else {
        _showSnack(response.message, isError: true);
      }
    } catch (e) {
      _showSnack('Error: $e', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteOrder(String id) async {
    final confirm = await showDialog<bool>(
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
                  'Delete Order?',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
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
          'This action cannot be undone. Are you sure?',
          style: TextStyle(fontSize: 13, color: AppColors.textSecond),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.textSecond),
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.pop(ctx, true),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.red.shade600,
                borderRadius: BorderRadius.circular(8),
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
    );
    if (confirm != true) return;

    final res = await SalesOrderService.deleteOrder(id: id);
    if (res.success) {
      _fetchOrders();
      _showSnack('Order deleted successfully');
    } else {
      _showSnack(res.message, isError: true);
    }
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

  void _resetFilters() {
    setState(() {
      _searchCtrl.clear();
      _fromCreatedAt = _toCreatedAt = _fromOrderDate = _toOrderDate = null;
      _sortBy = _sortByOptions.first;
      _sortOrder = _sortOrderOptions.first;
    });
    _fetchOrders();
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

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    final isWide = MediaQuery.of(context).size.width >= 700;

    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: AppBar(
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
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sales Orders',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              'Account · Sales Orders',
              style: TextStyle(color: AppColors.textMuted, fontSize: 11),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
            child: GestureDetector(
              onTap: () async {
                final res = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CreateSalesOrderPage(
                      organizationId: widget.organizationId,
                    ),
                  ),
                );
                if (res == true) _fetchOrders();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, color: Colors.white, size: 15),
                    SizedBox(width: 4),
                    Text(
                      'Create Order',
                      style: TextStyle(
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
      ),
      body: isWide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 300,
                  color: AppColors.bgSurface,
                  child: SingleChildScrollView(
                    child: _buildFilterPanel(r, compact: false),
                  ),
                ),
                Container(
                  width: 1,
                  color: AppColors.borderColor.withOpacity(0.15),
                ),
                Expanded(child: _buildOrderList(r)),
              ],
            )
          : Column(
              children: [
                _buildFilterPanel(r, compact: true),
                Expanded(child: _buildOrderList(r)),
              ],
            ),
    );
  }

  // ── Filter Panel ──────────────────────────────────────────────────────────

  Widget _buildFilterPanel(ResponsiveHelper r, {required bool compact}) {
    final body = Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search
          TextField(
            controller: _searchCtrl,
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Customer name...',
              hintStyle: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 13,
              ),
              prefixIcon: const Icon(
                Icons.search,
                color: AppColors.accentBlue,
                size: 18,
              ),
              filled: true,
              fillColor: AppColors.bgItem,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.accentBlue),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 11),
            ),
          ),
          const SizedBox(height: 12),

          // Date chips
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
          const SizedBox(height: 10),

          _filterLabel('Order Date Range', r),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _dateChip('From', _fromOrderDate, () async {
                  final d = await _pickDate(_fromOrderDate);
                  if (d != null) setState(() => _fromOrderDate = d);
                }, r),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _dateChip('To', _toOrderDate, () async {
                  final d = await _pickDate(_toOrderDate);
                  if (d != null) setState(() => _toOrderDate = d);
                }, r),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Sort
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _filterLabel('Sort By', r),
                    const SizedBox(height: 6),
                    _dropdownFilter(
                      _sortByOptions,
                      _sortBy,
                      (v) =>
                          setState(() => _sortBy = v ?? _sortByOptions.first),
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
                    _dropdownFilter(
                      _sortOrderOptions,
                      _sortOrder,
                      (v) => setState(
                        () => _sortOrder = v ?? _sortOrderOptions.first,
                      ),
                      r,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Actions
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: _resetFilters,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      color: AppColors.bgItem,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.borderColor.withOpacity(0.25),
                      ),
                    ),
                    child: const Center(
                      child: Text(
                        'Reset',
                        style: TextStyle(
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
                  onTap: _fetchOrders,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      gradient: AppColors.gradient,
                      borderRadius: BorderRadius.circular(10),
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
              ),
            ],
          ),
        ],
      ),
    );

    if (compact) {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.bgSurface,
          border: Border(
            bottom: BorderSide(color: AppColors.borderColor.withOpacity(0.15)),
          ),
        ),
        child: InkWell(
          onTap: () => setState(() => _filtersExpanded = !_filtersExpanded),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    ShaderMask(
                      shaderCallback: (b) => AppColors.gradient.createShader(b),
                      blendMode: BlendMode.srcIn,
                      child: const Icon(
                        Icons.filter_list,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Filters',
                      style: TextStyle(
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
              if (_filtersExpanded) body,
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Row(
            children: [
              ShaderMask(
                shaderCallback: (b) => AppColors.gradient.createShader(b),
                blendMode: BlendMode.srcIn,
                child: const Icon(
                  Icons.filter_list,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Filters',
                style: TextStyle(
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
    final hasDate = date != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: hasDate ? AppColors.bgItem : AppColors.bgMain,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: hasDate ? AppColors.accentBlue : AppColors.bgItem,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today,
              size: 12,
              color: hasDate ? AppColors.accentBlue : AppColors.textMuted,
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                hasDate ? DateFormat('dd-MM-yyyy').format(date!) : label,
                style: TextStyle(
                  fontSize: r.getFontSize(11),
                  color: hasDate ? AppColors.textPrimary : AppColors.textMuted,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dropdownFilter(
    List<String> items,
    String value,
    ValueChanged<String?> onChanged,
    ResponsiveHelper r,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: AppColors.bgSurface,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: r.getFontSize(12),
          ),
          icon: const Icon(
            Icons.keyboard_arrow_down,
            color: AppColors.accentBlue,
            size: 16,
          ),
          items: items
              .map((s) => DropdownMenuItem(value: s, child: Text(s)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  // ── Order List ────────────────────────────────────────────────────────────

  Widget _buildOrderList(ResponsiveHelper r) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.accentBlue),
      );
    }
    if (_orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 64,
              color: AppColors.textMuted.withOpacity(0.5),
            ),
            const SizedBox(height: 12),
            const Text(
              'No Sales Orders Found',
              style: TextStyle(color: AppColors.textMuted, fontSize: 15),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.accentBlue,
      onRefresh: _fetchOrders,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _orders.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) => _buildOrderCard(_orders[i], i, r),
      ),
    );
  }

  Widget _buildOrderCard(
    Map<String, dynamic> order,
    int i,
    ResponsiveHelper r,
  ) {
    final orderDate = _formatDate(order['salesOrderDate']);
    final shipDate = _formatDate(order['expectedShipmentDate']);
    final createdAt = _formatDate(order['createdAt']);
    final amount = (order['grandTotal'] ?? 0).toDouble();

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              SalesOrderDetailPage(orderId: order['_id'] ?? order['id']),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.bgSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
          boxShadow: [
            BoxShadow(
              color: AppColors.accentBlue.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            // Top
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: AppColors.bgItem,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(
                          color: AppColors.accentBlue,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(
                          Icons.person,
                          color: AppColors.accentBlue,
                          size: 15,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            order['customerName'] ?? 'Unknown',
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (order['salesPerson'] != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.bgItem,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        order['salesPerson'],
                        style: const TextStyle(
                          color: AppColors.accentBlue,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            Container(height: 1, color: AppColors.bgItem),

            // Info row
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              child: Row(
                children: [
                  _infoCol(Icons.calendar_today, 'Order Date', orderDate, r),
                  _infoCol(Icons.local_shipping, 'Shipment', shipDate, r),
                  _infoCol(Icons.access_time, 'Created', createdAt, r),
                ],
              ),
            ),

            Container(height: 1, color: AppColors.bgItem),

            // Bottom
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
              child: Row(
                children: [
                  ShaderMask(
                    shaderCallback: (b) => AppColors.gradient.createShader(b),
                    blendMode: BlendMode.srcIn,
                    child: Text(
                      '₹${amount.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => _deleteOrder(order['_id'] ?? order['id']),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.delete_outline,
                        color: Colors.red.shade500,
                        size: 18,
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
  ) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, size: 11, color: AppColors.textMuted),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 9,
                    color: AppColors.textMuted,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecond,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(dynamic dateStr) {
    if (dateStr == null) return '-';
    try {
      return DateFormat('dd-MM-yyyy').format(DateTime.parse(dateStr));
    } catch (_) {
      return dateStr.toString();
    }
  }
}
