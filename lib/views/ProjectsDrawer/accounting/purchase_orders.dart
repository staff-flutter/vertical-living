// // // import 'package:flutter/material.dart';
// // // import 'package:intl/intl.dart';
// // // import 'package:vertical_living/models/organization.dart';
// // // import 'package:vertical_living/views/ProjectsDrawer/accounting/create_order.dart';
// // // import '../../../services/procurement/purchase_order_service.dart';
// // // import 'purchase_order_details.dart';

// // // class PurchaseOrders extends StatefulWidget {
// // //   // final String userRole;
// // //   final String organizationId;
// // //   const PurchaseOrders({super.key, required this.organizationId});

// // //   @override
// // //   State<PurchaseOrders> createState() => _PurchaseOrdersState();
// // // }

// // // class _PurchaseOrdersState extends State<PurchaseOrders> {
// // //   bool _loading = false;
// // //   List<Map<String, dynamic>> _orders = []; // replace with real model
// // //   final TextEditingController _searchCtrl = TextEditingController();

// // //   DateTime? _fromCreatedAt;
// // //   DateTime? _toCreatedAt;
// // //   DateTime? _fromPurchaseDate;
// // //   DateTime? _toPurchaseDate;

// // //   final List<String> _sortByOptions = ['Created Date', 'Purchase Date','Vendor Name', 'Delivery Date', 'Total Amount'];
// // //   String _selectedSortBy = 'Created Date';

// // //   final List<String> _sortOrderOptions = ['Descending', 'Ascending'];
// // //   String _selectedSortOrder = 'Descending';

// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     _loadOrders();
// // //   }

// // //   Future<void> _loadOrders() async {
// // //     setState(() => _loading = true);

// // //     try {
// // //       final response = await PurchaseOrderService.getAllPurchases(
// // //         organizationId: widget.organizationId,
// // //         search: _searchCtrl.text.trim().isNotEmpty ? _searchCtrl.text.trim() : null,
// // //         sortBy: _selectedSortBy.toLowerCase().replaceAll(' ', ''),
// // //         sortOrder: _selectedSortOrder.toLowerCase(),
// // //       );

// // //       if (response.success) {
// // //         setState(() {
// // //           _orders = List<Map<String, dynamic>>.from(response.data?['purchases'] ?? []);
// // //           _loading = false;
// // //         });
// // //       } else {
// // //         setState(() => _loading = false);
// // //         ScaffoldMessenger.of(context).showSnackBar(
// // //           SnackBar(content: Text('Failed to load orders: ${response.message}')),
// // //         );
// // //       }
// // //     } catch (e) {
// // //       setState(() => _loading = false);
// // //       ScaffoldMessenger.of(context).showSnackBar(
// // //         SnackBar(content: Text('Error loading orders: $e')),
// // //       );
// // //     }
// // //   }

// // //   Future<DateTime?> _pickDate(BuildContext ctx, DateTime? initial) async {
// // //     final d = await showDatePicker(
// // //       context: ctx,
// // //       initialDate: initial ?? DateTime.now(),
// // //       firstDate: DateTime(2000),
// // //       lastDate: DateTime(2100),
// // //     );
// // //     return d;
// // //   }

// // //   Widget _buildFilters(BuildContext ctx, bool compact) {
// // //     final dateText = (DateTime? d) => d == null ? 'dd-mm-yyyy' : DateFormat('dd-MM-yyyy').format(d);
// // //     final inputDecoration = InputDecoration(
// // //       border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
// // //       isDense: true,
// // //       contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
// // //     );

// // //     final filters = Container(
// // //         constraints: const BoxConstraints(maxHeight: 300),
// // //         child: SingleChildScrollView(
// // //             child:Column(
// // //       crossAxisAlignment: CrossAxisAlignment.start,
// // //       children: [
// // //         const Padding(
// // //           padding: EdgeInsets.only(bottom: 8.0),
// // //           child: Text('Filters', style: TextStyle(fontWeight: FontWeight.w700)),
// // //         ),
// // //         TextFormField(
// // //           controller: _searchCtrl,
// // //           decoration: inputDecoration.copyWith(hintText: 'Purchase Order number, vendor name...'),
// // //         ),
// // //         const SizedBox(height: 12),
// // //         Text('From CreatedAt Date', style: Theme.of(context).textTheme.bodySmall),
// // //         const SizedBox(height: 6),
// // //         InkWell(
// // //           onTap: () async {
// // //             final d = await _pickDate(ctx, _fromCreatedAt);
// // //             if (d != null) setState(() => _fromCreatedAt = d);
// // //           },
// // //           child: InputDecorator(decoration: inputDecoration, child: Text(dateText(_fromCreatedAt))),
// // //         ),
// // //         const SizedBox(height: 8),
// // //         Text('To CreatedAt Date', style: Theme.of(context).textTheme.bodySmall),
// // //         const SizedBox(height: 6),
// // //         InkWell(
// // //           onTap: () async {
// // //             final d = await _pickDate(ctx, _toCreatedAt);
// // //             if (d != null) setState(() => _toCreatedAt = d);
// // //           },
// // //           child: InputDecorator(decoration: inputDecoration, child: Text(dateText(_toCreatedAt))),
// // //         ),
// // //         const SizedBox(height: 8),
// // //         Text('From Purchase Date', style: Theme.of(context).textTheme.bodySmall),
// // //         const SizedBox(height: 6),
// // //         InkWell(
// // //           onTap: () async {
// // //             final d = await _pickDate(ctx, _fromPurchaseDate);
// // //             if (d != null) setState(() => _fromPurchaseDate = d);
// // //           },
// // //           child: InputDecorator(decoration: inputDecoration, child: Text(dateText(_fromPurchaseDate))),
// // //         ),
// // //         const SizedBox(height: 8),
// // //         Text('To Purchase Date', style: Theme.of(context).textTheme.bodySmall),
// // //         const SizedBox(height: 6),
// // //         InkWell(
// // //           onTap: () async {
// // //             final d = await _pickDate(ctx, _toPurchaseDate);
// // //             if (d != null) setState(() => _toPurchaseDate = d);
// // //           },
// // //           child: InputDecorator(decoration: inputDecoration, child: Text(dateText(_toPurchaseDate))),
// // //         ),
// // //         const SizedBox(height: 12),
// // //         const Text('Sort By', style: TextStyle(fontWeight: FontWeight.w600)),
// // //         const SizedBox(height: 6),
// // //         DropdownButtonFormField<String>(
// // //           value: _selectedSortBy,
// // //           items: _sortByOptions.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
// // //           onChanged: (v) => setState(() => _selectedSortBy = v ?? _sortByOptions.first),
// // //           decoration: inputDecoration,
// // //         ),
// // //         const SizedBox(height: 12),
// // //         const Text('Sort Order', style: TextStyle(fontWeight: FontWeight.w600)),
// // //         const SizedBox(height: 6),
// // //         DropdownButtonFormField<String>(
// // //           value: _selectedSortOrder,
// // //           items: _sortOrderOptions.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
// // //           onChanged: (v) => setState(() => _selectedSortOrder = v ?? _sortOrderOptions.first),
// // //           decoration: inputDecoration,
// // //         ),
// // //         const SizedBox(height: 12),
// // //         Row(children: [
// // //           Expanded(
// // //             child: OutlinedButton(
// // //               onPressed: () {
// // //                 setState(() {
// // //                   _searchCtrl.clear();
// // //                   _fromCreatedAt = _toCreatedAt = _fromPurchaseDate = _toPurchaseDate = null;
// // //                   _selectedSortBy = _sortByOptions.first;
// // //                   _selectedSortOrder = _sortOrderOptions.first;
// // //                 });
// // //                 _loadOrders();
// // //               },
// // //               child: const Text('Reset'),
// // //             ),
// // //           ),
// // //           const SizedBox(width: 8),
// // //           Expanded(
// // //             child: ElevatedButton(
// // //               onPressed: () => _loadOrders(),
// // //               child: const Text('Apply'),
// // //             ),
// // //           ),
// // //         ]),
// // //       ],
// // //     )));

// // //     if (compact) {
// // //       return ExpansionTile(
// // //         title: const Text('Filters'),
// // //         children: [Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), child: filters)],
// // //       );
// // //     } else {
// // //       return Padding(padding: const EdgeInsets.all(12), child: filters);
// // //     }
// // //   }

// // //   Widget _buildContent() {
// // //     if (_loading) {
// // //       return const Center(child: CircularProgressIndicator());
// // //     }

// // //     if (_orders.isEmpty) {
// // //       return Center(
// // //         child: Column(mainAxisSize: MainAxisSize.min, children: const [
// // //           Icon(Icons.inventory_2_outlined, size: 64, color: Colors.blueAccent),
// // //           SizedBox(height: 12),
// // //           Text('No Purchases Found', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
// // //           SizedBox(height: 6),
// // //           Text('Looks like there are no purchase yet.\nClick on Create Order to get started.'),
// // //         ]),
// // //       );
// // //     }

// // //     final width = MediaQuery.of(context).size.width;
// // //     // Responsive: 1 col mobile, 2 cols tablet, 3 cols desktop
// // //     int crossAxisCount = width > 1100 ? 3 : (width > 700 ? 2 : 1);
// // //     double aspectRatio = width > 1100 ? 2.0 : (width > 700 ? 1.8 : 2.2);

// // //     return GridView.builder(
// // //       padding: const EdgeInsets.all(16),
// // //       gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
// // //         crossAxisCount: crossAxisCount,
// // //         childAspectRatio: aspectRatio,
// // //         crossAxisSpacing: 16,
// // //         mainAxisSpacing: 16,
// // //       ),
// // //       itemCount: _orders.length,
// // //       itemBuilder: (context, index) {
// // //         final order = _orders[index];
// // //         final orderId = order['_id']?.toString().substring(0, 8).toUpperCase() ?? 'N/A';
// // //         final vendorName = order['vendorName']?.toString() ?? 'Unknown Vendor';
// // //         final purchaseDate = _formatDate(order['purchaseDate']);
// // //         final deliveryDate = _formatDate(order['deliveryDate']);
// // //         final amount = double.tryParse(order['totalAmount']?.toString() ?? '0') ?? 0.0;
// // //         final status = order['status']?.toString() ?? 'Pending';

// // //         return Card(
// // //           elevation: 3,
// // //           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
// // //           child: InkWell(
// // //             onTap: () {
// // //               Navigator.push(
// // //                 context,
// // //                 MaterialPageRoute(
// // //                   builder: (context) => PurchaseOrderDetailsPage(
// // //                     orderId: order['_id']?.toString() ?? '',
// // //                   ),
// // //                 ),
// // //               );
// // //             },
// // //             borderRadius: BorderRadius.circular(12),
// // //             child: Padding(
// // //               padding: const EdgeInsets.all(16),
// // //               child: Column(
// // //                 crossAxisAlignment: CrossAxisAlignment.start,
// // //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
// // //                 children: [
// // //                   // Header: ID and Status
// // //                   Row(
// // //                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
// // //                     children: [
// // //                       Container(
// // //                         padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
// // //                         decoration: BoxDecoration(
// // //                           color: Colors.blue.withOpacity(0.1),
// // //                           borderRadius: BorderRadius.circular(4),
// // //                         ),
// // //                         child: Text(
// // //                           "#$orderId",
// // //                           style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
// // //                         ),
// // //                       ),
// // //                       _buildStatusChip(status),
// // //                     ],
// // //                   ),

// // //                   // Vendor Name
// // //                   Text(
// // //                     vendorName,
// // //                     style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
// // //                     maxLines: 1,
// // //                     overflow: TextOverflow.ellipsis,
// // //                   ),

// // //                   // Dates
// // //                   Column(
// // //                     children: [
// // //                       _rowInfo(Icons.calendar_today, "Purchase", purchaseDate),
// // //                       const SizedBox(height: 4),
// // //                       _rowInfo(Icons.local_shipping_outlined, "Delivery", deliveryDate),
// // //                     ],
// // //                   ),

// // //                   const Divider(),

// // //                   // Amount
// // //                   Row(
// // //                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
// // //                     children: [
// // //                       const Text("Total Amount", style: TextStyle(color: Colors.grey, fontSize: 12)),
// // //                       Text(
// // //                         "₹${amount.toStringAsFixed(2)}",
// // //                         style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.green),
// // //                       ),
// // //                     ],
// // //                   )
// // //                 ],
// // //               ),
// // //             ),
// // //           ),
// // //         );
// // //       },
// // //     );
// // //   }

// // //   Widget _rowInfo(IconData icon, String label, String value) {
// // //     return Row(
// // //       children: [
// // //         Icon(icon, size: 14, color: Colors.grey),
// // //         const SizedBox(width: 4),
// // //         Text("$label: ", style: const TextStyle(fontSize: 12, color: Colors.grey)),
// // //         Expanded(child: Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis)),
// // //       ],
// // //     );
// // //   }

// // //   Widget _buildStatusChip(String status) {
// // //     Color color;
// // //     switch (status.toLowerCase()) {
// // //       case 'received': color = Colors.green; break;
// // //       case 'cancelled': color = Colors.red; break;
// // //       default: color = Colors.orange; break;
// // //     }

// // //     return Container(
// // //       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
// // //       decoration: BoxDecoration(
// // //         border: Border.all(color: color),
// // //         borderRadius: BorderRadius.circular(12),
// // //       ),
// // //       child: Text(
// // //         status,
// // //         style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600),
// // //       ),
// // //     );
// // //   }

// // //   void _onCreateOrder() async {
// // //     final created = await Navigator.of(context).push<bool>(
// // //       MaterialPageRoute(builder: (_) => CreateOrderPage(organizationId: widget.organizationId)),
// // //     );
// // //     if (created == true) {
// // //       await _loadOrders();
// // //     }
// // //   }

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     final isWide = MediaQuery.of(context).size.width >= 700;
// // //     return SafeArea(
// // //       child: Scaffold(
// // //         appBar: AppBar(
// // //           title: const Text('Purchase Orders'),
// // //           elevation: 0,
// // //           actions: [
// // //             Padding(
// // //               padding: const EdgeInsets.symmetric(horizontal: 8.0),
// // //               child: TextButton.icon(
// // //                 onPressed: _onCreateOrder,
// // //                 icon: const Icon(Icons.add, color: Colors.white),
// // //                 label: const Text('Create Order', style: TextStyle(color: Colors.white)),
// // //                 style: TextButton.styleFrom(backgroundColor: Colors.blue, padding: const EdgeInsets.symmetric(horizontal: 12)),
// // //               ),
// // //             ),
// // //           ],
// // //         ),
// // //         body: LayoutBuilder(builder: (context, constraints) {
// // //           if (isWide) {
// // //             // two-column layout for wider devices
// // //             return Row(
// // //               children: [
// // //                 Container(width: 320, color: Colors.white, child: SingleChildScrollView(child: _buildFilters(context, false))),
// // //                 const VerticalDivider(width: 1),
// // //                 Expanded(child: RefreshIndicator(onRefresh: _loadOrders, child: _buildContent())),
// // //               ],
// // //             );
// // //           } else {
// // //             // mobile layout: filters collapsible above content
// // //             return RefreshIndicator(
// // //               onRefresh: _loadOrders,
// // //               child: Column(
// // //                 children: [
// // //                   _buildFilters(context, true),
// // //                   Expanded(child: _buildContent()),
// // //                 ],
// // //               ),
// // //             );
// // //           }
// // //         }),
// // //         floatingActionButton: FloatingActionButton(
// // //           onPressed: _onCreateOrder,
// // //           child: const Icon(Icons.add),
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   String _formatDate(dynamic date) {
// // //     if (date == null) return 'N/A';
// // //     try {
// // //       final dateTime = DateTime.parse(date.toString());
// // //       return DateFormat('dd-MM-yyyy').format(dateTime);
// // //     } catch (e) {
// // //       return 'N/A';
// // //     }
// // //   }

// // //   @override
// // //   void dispose() {
// // //     _searchCtrl.dispose();
// // //     super.dispose();
// // //   }
// // // }
// // import 'package:flutter/material.dart';
// // import 'package:intl/intl.dart';
// // import 'package:vertical_living/theme/app_colors.dart';
// // import 'package:vertical_living/utils/responsive_helper.dart';
// // import '../../../services/procurement/purchase_order_service.dart';
// // import 'package:vertical_living/views/ProjectsDrawer/accounting/create_order.dart';
// // import 'purchase_order_details.dart';

// // class PurchaseOrders extends StatefulWidget {
// //   final String organizationId;
// //   const PurchaseOrders({super.key, required this.organizationId});

// //   @override
// //   State<PurchaseOrders> createState() => _PurchaseOrdersState();
// // }

// // class _PurchaseOrdersState extends State<PurchaseOrders> {
// //   bool _loading = false;
// //   List<Map<String, dynamic>> _orders = [];
// //   bool _filtersExpanded = false;

// //   final _searchCtrl = TextEditingController();
// //   DateTime? _fromCreatedAt;
// //   DateTime? _toCreatedAt;
// //   DateTime? _fromPurchaseDate;
// //   DateTime? _toPurchaseDate;

// //   final List<String> _sortByOptions = [
// //     'Created Date',
// //     'Purchase Date',
// //     'Vendor Name',
// //     'Delivery Date',
// //     'Total Amount',
// //   ];
// //   String _selectedSortBy = 'Created Date';

// //   final List<String> _sortOrderOptions = ['Descending', 'Ascending'];
// //   String _selectedSortOrder = 'Descending';

// //   int get _activeFilterCount {
// //     int c = 0;
// //     if (_searchCtrl.text.trim().isNotEmpty) c++;
// //     if (_fromCreatedAt != null) c++;
// //     if (_toCreatedAt != null) c++;
// //     if (_fromPurchaseDate != null) c++;
// //     if (_toPurchaseDate != null) c++;
// //     return c;
// //   }

// //   @override
// //   void initState() {
// //     super.initState();
// //     _loadOrders();
// //   }

// //   @override
// //   void dispose() {
// //     _searchCtrl.dispose();
// //     super.dispose();
// //   }

// //   Future<void> _loadOrders() async {
// //     setState(() => _loading = true);
// //     try {
// //       final response = await PurchaseOrderService.getAllPurchases(
// //         organizationId: widget.organizationId,
// //         search: _searchCtrl.text.trim().isNotEmpty
// //             ? _searchCtrl.text.trim()
// //             : null,
// //         sortBy: _selectedSortBy.toLowerCase().replaceAll(' ', ''),
// //         sortOrder: _selectedSortOrder.toLowerCase(),
// //       );
// //       if (response.success) {
// //         setState(() {
// //           _orders = List<Map<String, dynamic>>.from(
// //             response.data?['purchases'] ?? [],
// //           );
// //         });
// //       } else {
// //         _showSnack(response.message, isError: true);
// //       }
// //     } catch (e) {
// //       _showSnack('Error: $e', isError: true);
// //     } finally {
// //       if (mounted) setState(() => _loading = false);
// //     }
// //   }

// //   void _resetFilters() {
// //     setState(() {
// //       _searchCtrl.clear();
// //       _fromCreatedAt = _toCreatedAt = _fromPurchaseDate = _toPurchaseDate =
// //           null;
// //       _selectedSortBy = _sortByOptions.first;
// //       _selectedSortOrder = _sortOrderOptions.first;
// //     });
// //     _loadOrders();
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

// //   Future<DateTime?> _pickDate(DateTime? initial) => showDatePicker(
// //     context: context,
// //     initialDate: initial ?? DateTime.now(),
// //     firstDate: DateTime(2000),
// //     lastDate: DateTime(2100),
// //     builder: (ctx, child) => Theme(
// //       data: ThemeData.light().copyWith(
// //         colorScheme: const ColorScheme.light(primary: AppColors.accentBlue),
// //       ),
// //       child: child!,
// //     ),
// //   );

// //   void _onCreateOrder() async {
// //     final created = await Navigator.of(context).push<bool>(
// //       MaterialPageRoute(
// //         builder: (_) => CreateOrderPage(organizationId: widget.organizationId),
// //       ),
// //     );
// //     if (created == true) _loadOrders();
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     final r = ResponsiveHelper(context);
// //     final isWide = MediaQuery.of(context).size.width >= 700;

// //     return Scaffold(
// //       backgroundColor: AppColors.bgMain,
// //       appBar: _buildAppBar(),
// //       body: isWide
// //           ? Row(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Container(
// //                   width: 300,
// //                   color: AppColors.bgSurface,
// //                   child: SingleChildScrollView(
// //                     child: _buildFilterPanel(r, compact: false),
// //                   ),
// //                 ),
// //                 Container(
// //                   width: 1,
// //                   color: AppColors.borderColor.withOpacity(0.15),
// //                 ),
// //                 Expanded(child: _buildOrderList(r)),
// //               ],
// //             )
// //           : Column(
// //               children: [
// //                 _buildFilterPanel(r, compact: true),
// //                 Expanded(child: _buildOrderList(r)),
// //               ],
// //             ),
// //     );
// //   }

// //   AppBar _buildAppBar() => AppBar(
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
// //     title: const Column(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         Text(
// //           'Purchase Orders',
// //           style: TextStyle(
// //             fontSize: 17,
// //             fontWeight: FontWeight.w700,
// //             color: AppColors.textPrimary,
// //           ),
// //         ),
// //         Text(
// //           'Account · Purchase Orders',
// //           style: TextStyle(color: AppColors.textMuted, fontSize: 11),
// //         ),
// //       ],
// //     ),
// //     actions: [
// //       Padding(
// //         padding: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
// //         child: GestureDetector(
// //           onTap: _onCreateOrder,
// //           child: Container(
// //             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
// //             decoration: BoxDecoration(
// //               gradient: AppColors.gradient,
// //               borderRadius: BorderRadius.circular(8),
// //             ),
// //             child: const Row(
// //               mainAxisSize: MainAxisSize.min,
// //               children: [
// //                 Icon(Icons.add, color: Colors.white, size: 15),
// //                 SizedBox(width: 4),
// //                 Text(
// //                   'Create Order',
// //                   style: TextStyle(
// //                     color: Colors.white,
// //                     fontSize: 12,
// //                     fontWeight: FontWeight.w600,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ),
// //       ),
// //     ],
// //   );

// //   Widget _buildFilterPanel(ResponsiveHelper r, {required bool compact}) {
// //     final body = Padding(
// //       padding: const EdgeInsets.all(16),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           TextField(
// //             controller: _searchCtrl,
// //             style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
// //             decoration: InputDecoration(
// //               hintText: 'Order number, vendor name...',
// //               hintStyle: const TextStyle(
// //                 color: AppColors.textMuted,
// //                 fontSize: 13,
// //               ),
// //               prefixIcon: const Icon(
// //                 Icons.search,
// //                 color: AppColors.accentBlue,
// //                 size: 18,
// //               ),
// //               filled: true,
// //               fillColor: AppColors.bgItem,
// //               border: OutlineInputBorder(
// //                 borderRadius: BorderRadius.circular(10),
// //                 borderSide: BorderSide.none,
// //               ),
// //               focusedBorder: OutlineInputBorder(
// //                 borderRadius: BorderRadius.circular(10),
// //                 borderSide: const BorderSide(color: AppColors.accentBlue),
// //               ),
// //               contentPadding: const EdgeInsets.symmetric(vertical: 11),
// //             ),
// //           ),
// //           const SizedBox(height: 12),

// //           _filterLabel('Created Date Range', r),
// //           const SizedBox(height: 6),
// //           Row(
// //             children: [
// //               Expanded(
// //                 child: _dateChip('From', _fromCreatedAt, () async {
// //                   final d = await _pickDate(_fromCreatedAt);
// //                   if (d != null) setState(() => _fromCreatedAt = d);
// //                 }, r),
// //               ),
// //               const SizedBox(width: 8),
// //               Expanded(
// //                 child: _dateChip('To', _toCreatedAt, () async {
// //                   final d = await _pickDate(_toCreatedAt);
// //                   if (d != null) setState(() => _toCreatedAt = d);
// //                 }, r),
// //               ),
// //             ],
// //           ),
// //           const SizedBox(height: 10),

// //           _filterLabel('Purchase Date Range', r),
// //           const SizedBox(height: 6),
// //           Row(
// //             children: [
// //               Expanded(
// //                 child: _dateChip('From', _fromPurchaseDate, () async {
// //                   final d = await _pickDate(_fromPurchaseDate);
// //                   if (d != null) setState(() => _fromPurchaseDate = d);
// //                 }, r),
// //               ),
// //               const SizedBox(width: 8),
// //               Expanded(
// //                 child: _dateChip('To', _toPurchaseDate, () async {
// //                   final d = await _pickDate(_toPurchaseDate);
// //                   if (d != null) setState(() => _toPurchaseDate = d);
// //                 }, r),
// //               ),
// //             ],
// //           ),
// //           const SizedBox(height: 12),

// //           Row(
// //             children: [
// //               Expanded(
// //                 child: Column(
// //                   crossAxisAlignment: CrossAxisAlignment.start,
// //                   children: [
// //                     _filterLabel('Sort By', r),
// //                     const SizedBox(height: 6),
// //                     _dropdownFilter(
// //                       _sortByOptions,
// //                       _selectedSortBy,
// //                       (v) => setState(
// //                         () => _selectedSortBy = v ?? _sortByOptions.first,
// //                       ),
// //                       r,
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //               const SizedBox(width: 8),
// //               Expanded(
// //                 child: Column(
// //                   crossAxisAlignment: CrossAxisAlignment.start,
// //                   children: [
// //                     _filterLabel('Order', r),
// //                     const SizedBox(height: 6),
// //                     _dropdownFilter(
// //                       _sortOrderOptions,
// //                       _selectedSortOrder,
// //                       (v) => setState(
// //                         () => _selectedSortOrder = v ?? _sortOrderOptions.first,
// //                       ),
// //                       r,
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             ],
// //           ),
// //           const SizedBox(height: 14),

// //           Row(
// //             children: [
// //               Expanded(
// //                 child: GestureDetector(
// //                   onTap: _resetFilters,
// //                   child: Container(
// //                     padding: const EdgeInsets.symmetric(vertical: 11),
// //                     decoration: BoxDecoration(
// //                       color: AppColors.bgItem,
// //                       borderRadius: BorderRadius.circular(10),
// //                       border: Border.all(
// //                         color: AppColors.borderColor.withOpacity(0.25),
// //                       ),
// //                     ),
// //                     child: const Center(
// //                       child: Text(
// //                         'Reset',
// //                         style: TextStyle(
// //                           fontSize: 13,
// //                           fontWeight: FontWeight.w600,
// //                           color: AppColors.textSecond,
// //                         ),
// //                       ),
// //                     ),
// //                   ),
// //                 ),
// //               ),
// //               const SizedBox(width: 8),
// //               Expanded(
// //                 flex: 2,
// //                 child: GestureDetector(
// //                   onTap: _loadOrders,
// //                   child: Container(
// //                     padding: const EdgeInsets.symmetric(vertical: 11),
// //                     decoration: BoxDecoration(
// //                       gradient: AppColors.gradient,
// //                       borderRadius: BorderRadius.circular(10),
// //                     ),
// //                     child: const Center(
// //                       child: Text(
// //                         'Apply Filters',
// //                         style: TextStyle(
// //                           fontSize: 13,
// //                           fontWeight: FontWeight.w600,
// //                           color: Colors.white,
// //                         ),
// //                       ),
// //                     ),
// //                   ),
// //                 ),
// //               ),
// //             ],
// //           ),
// //         ],
// //       ),
// //     );

// //     if (compact) {
// //       return Container(
// //         decoration: BoxDecoration(
// //           color: AppColors.bgSurface,
// //           border: Border(
// //             bottom: BorderSide(color: AppColors.borderColor.withOpacity(0.15)),
// //           ),
// //         ),
// //         child: InkWell(
// //           onTap: () => setState(() => _filtersExpanded = !_filtersExpanded),
// //           child: Column(
// //             children: [
// //               Padding(
// //                 padding: const EdgeInsets.symmetric(
// //                   horizontal: 16,
// //                   vertical: 12,
// //                 ),
// //                 child: Row(
// //                   children: [
// //                     ShaderMask(
// //                       shaderCallback: (b) => AppColors.gradient.createShader(b),
// //                       blendMode: BlendMode.srcIn,
// //                       child: const Icon(
// //                         Icons.filter_list,
// //                         color: Colors.white,
// //                         size: 18,
// //                       ),
// //                     ),
// //                     const SizedBox(width: 8),
// //                     const Text(
// //                       'Filters',
// //                       style: TextStyle(
// //                         color: AppColors.textPrimary,
// //                         fontWeight: FontWeight.w700,
// //                         fontSize: 14,
// //                       ),
// //                     ),
// //                     if (_activeFilterCount > 0) ...[
// //                       const SizedBox(width: 8),
// //                       Container(
// //                         padding: const EdgeInsets.symmetric(
// //                           horizontal: 7,
// //                           vertical: 2,
// //                         ),
// //                         decoration: BoxDecoration(
// //                           gradient: AppColors.gradient,
// //                           borderRadius: BorderRadius.circular(20),
// //                         ),
// //                         child: Text(
// //                           '$_activeFilterCount',
// //                           style: const TextStyle(
// //                             color: Colors.white,
// //                             fontSize: 11,
// //                             fontWeight: FontWeight.w700,
// //                           ),
// //                         ),
// //                       ),
// //                     ],
// //                     const Spacer(),
// //                     if (_activeFilterCount > 0)
// //                       GestureDetector(
// //                         onTap: _resetFilters,
// //                         child: const Text(
// //                           'Clear All',
// //                           style: TextStyle(
// //                             color: AppColors.accentBlue,
// //                             fontSize: 12,
// //                             fontWeight: FontWeight.w600,
// //                           ),
// //                         ),
// //                       ),
// //                     const SizedBox(width: 8),
// //                     Icon(
// //                       _filtersExpanded ? Icons.expand_less : Icons.expand_more,
// //                       color: AppColors.accentBlue,
// //                       size: 20,
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //               if (_filtersExpanded) body,
// //             ],
// //           ),
// //         ),
// //       );
// //     }

// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         Padding(
// //           padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
// //           child: Row(
// //             children: [
// //               ShaderMask(
// //                 shaderCallback: (b) => AppColors.gradient.createShader(b),
// //                 blendMode: BlendMode.srcIn,
// //                 child: const Icon(
// //                   Icons.filter_list,
// //                   color: Colors.white,
// //                   size: 18,
// //                 ),
// //               ),
// //               const SizedBox(width: 8),
// //               const Text(
// //                 'Filters',
// //                 style: TextStyle(
// //                   color: AppColors.textPrimary,
// //                   fontWeight: FontWeight.w700,
// //                   fontSize: 14,
// //                 ),
// //               ),
// //               if (_activeFilterCount > 0) ...[
// //                 const Spacer(),
// //                 GestureDetector(
// //                   onTap: _resetFilters,
// //                   child: const Text(
// //                     'Clear All',
// //                     style: TextStyle(
// //                       color: AppColors.accentBlue,
// //                       fontSize: 12,
// //                       fontWeight: FontWeight.w600,
// //                     ),
// //                   ),
// //                 ),
// //               ],
// //             ],
// //           ),
// //         ),
// //         body,
// //       ],
// //     );
// //   }

// //   Widget _filterLabel(String label, ResponsiveHelper r) => Text(
// //     label,
// //     style: TextStyle(
// //       fontSize: r.getFontSize(11),
// //       fontWeight: FontWeight.w600,
// //       color: AppColors.textMuted,
// //     ),
// //   );

// //   Widget _dateChip(
// //     String label,
// //     DateTime? date,
// //     VoidCallback onTap,
// //     ResponsiveHelper r,
// //   ) {
// //     final hasDate = date != null;
// //     return GestureDetector(
// //       onTap: onTap,
// //       child: Container(
// //         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
// //         decoration: BoxDecoration(
// //           color: hasDate ? AppColors.bgItem : AppColors.bgMain,
// //           borderRadius: BorderRadius.circular(8),
// //           border: Border.all(
// //             color: hasDate ? AppColors.accentBlue : AppColors.bgItem,
// //           ),
// //         ),
// //         child: Row(
// //           children: [
// //             Icon(
// //               Icons.calendar_today,
// //               size: 12,
// //               color: hasDate ? AppColors.accentBlue : AppColors.textMuted,
// //             ),
// //             const SizedBox(width: 5),
// //             Expanded(
// //               child: Text(
// //                 hasDate ? DateFormat('dd-MM-yyyy').format(date!) : label,
// //                 style: TextStyle(
// //                   fontSize: r.getFontSize(11),
// //                   color: hasDate ? AppColors.textPrimary : AppColors.textMuted,
// //                 ),
// //                 overflow: TextOverflow.ellipsis,
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _dropdownFilter(
// //     List<String> items,
// //     String value,
// //     ValueChanged<String?> onChanged,
// //     ResponsiveHelper r,
// //   ) {
// //     return Container(
// //       padding: const EdgeInsets.symmetric(horizontal: 10),
// //       decoration: BoxDecoration(
// //         color: AppColors.bgItem,
// //         borderRadius: BorderRadius.circular(8),
// //       ),
// //       child: DropdownButtonHideUnderline(
// //         child: DropdownButton<String>(
// //           value: value,
// //           isExpanded: true,
// //           dropdownColor: AppColors.bgSurface,
// //           style: TextStyle(
// //             color: AppColors.textPrimary,
// //             fontSize: r.getFontSize(12),
// //           ),
// //           icon: const Icon(
// //             Icons.keyboard_arrow_down,
// //             color: AppColors.accentBlue,
// //             size: 16,
// //           ),
// //           items: items
// //               .map((s) => DropdownMenuItem(value: s, child: Text(s)))
// //               .toList(),
// //           onChanged: onChanged,
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildOrderList(ResponsiveHelper r) {
// //     if (_loading) {
// //       return const Center(
// //         child: CircularProgressIndicator(color: AppColors.accentBlue),
// //       );
// //     }
// //     if (_orders.isEmpty) {
// //       return Center(
// //         child: Column(
// //           mainAxisSize: MainAxisSize.min,
// //           children: [
// //             Icon(
// //               Icons.inventory_2_outlined,
// //               size: 52,
// //               color: AppColors.textMuted.withOpacity(0.5),
// //             ),
// //             const SizedBox(height: 12),
// //             const Text(
// //               'No Purchase Orders Found',
// //               style: TextStyle(color: AppColors.textMuted, fontSize: 15),
// //             ),
// //           ],
// //         ),
// //       );
// //     }

// //     return RefreshIndicator(
// //       color: AppColors.accentBlue,
// //       onRefresh: _loadOrders,
// //       child: ListView.separated(
// //         padding: const EdgeInsets.all(16),
// //         itemCount: _orders.length,
// //         separatorBuilder: (_, __) => const SizedBox(height: 10),
// //         itemBuilder: (_, i) => _buildOrderCard(_orders[i], i, r),
// //       ),
// //     );
// //   }

// //   Widget _buildOrderCard(
// //     Map<String, dynamic> order,
// //     int i,
// //     ResponsiveHelper r,
// //   ) {
// //     final orderId =
// //         order['_id']
// //             ?.toString()
// //             .substring(
// //               0,
// //               order['_id'].toString().length >= 8
// //                   ? 8
// //                   : order['_id'].toString().length,
// //             )
// //             .toUpperCase() ??
// //         'N/A';
// //     final vendorName = order['vendorName']?.toString() ?? 'Unknown Vendor';
// //     final purchaseDate = _formatDate(order['purchaseDate']);
// //     final deliveryDate = _formatDate(order['deliveryDate']);
// //     final amount =
// //         double.tryParse(order['totalAmount']?.toString() ?? '0') ?? 0.0;
// //     final status = order['status']?.toString() ?? 'Pending';

// //     return GestureDetector(
// //       onTap: () => Navigator.push(
// //         context,
// //         MaterialPageRoute(
// //           builder: (_) =>
// //               PurchaseOrderDetailsPage(orderId: order['_id']?.toString() ?? ''),
// //         ),
// //       ),
// //       child: Container(
// //         decoration: BoxDecoration(
// //           color: AppColors.bgSurface,
// //           borderRadius: BorderRadius.circular(14),
// //           border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
// //           boxShadow: [
// //             BoxShadow(
// //               color: AppColors.accentBlue.withOpacity(0.05),
// //               blurRadius: 8,
// //               offset: const Offset(0, 2),
// //             ),
// //           ],
// //         ),
// //         child: Column(
// //           children: [
// //             // Top
// //             Padding(
// //               padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
// //               child: Row(
// //                 children: [
// //                   Container(
// //                     width: 28,
// //                     height: 28,
// //                     decoration: BoxDecoration(
// //                       color: AppColors.bgItem,
// //                       borderRadius: BorderRadius.circular(8),
// //                     ),
// //                     child: Center(
// //                       child: Text(
// //                         '${i + 1}',
// //                         style: const TextStyle(
// //                           color: AppColors.accentBlue,
// //                           fontSize: 11,
// //                           fontWeight: FontWeight.w700,
// //                         ),
// //                       ),
// //                     ),
// //                   ),
// //                   const SizedBox(width: 10),
// //                   Expanded(
// //                     child: Row(
// //                       children: [
// //                         const Icon(
// //                           Icons.store_outlined,
// //                           color: AppColors.accentBlue,
// //                           size: 14,
// //                         ),
// //                         const SizedBox(width: 5),
// //                         Expanded(
// //                           child: Text(
// //                             vendorName,
// //                             style: const TextStyle(
// //                               color: AppColors.textPrimary,
// //                               fontWeight: FontWeight.w700,
// //                               fontSize: 14,
// //                             ),
// //                             overflow: TextOverflow.ellipsis,
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                   ),
// //                   _statusChip(status),
// //                 ],
// //               ),
// //             ),
// //             Container(height: 1, color: AppColors.bgItem),

// //             // Info
// //             Padding(
// //               padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
// //               child: Row(
// //                 children: [
// //                   _infoCol(Icons.tag_rounded, 'Order ID', '#$orderId', r),
// //                   _infoCol(
// //                     Icons.calendar_today_outlined,
// //                     'Purchase',
// //                     purchaseDate,
// //                     r,
// //                   ),
// //                   _infoCol(
// //                     Icons.local_shipping_outlined,
// //                     'Delivery',
// //                     deliveryDate,
// //                     r,
// //                   ),
// //                 ],
// //               ),
// //             ),
// //             Container(height: 1, color: AppColors.bgItem),

// //             // Amount
// //             Padding(
// //               padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
// //               child: Row(
// //                 children: [
// //                   Text(
// //                     '₹${amount.toStringAsFixed(2)}',
// //                     style: const TextStyle(
// //                       fontSize: 16,
// //                       fontWeight: FontWeight.w800,
// //                       color: AppColors.textPrimary,
// //                     ),
// //                   ),
// //                   const Spacer(),
// //                   const Text(
// //                     'View Details',
// //                     style: TextStyle(
// //                       fontSize: 12,
// //                       fontWeight: FontWeight.w600,
// //                       color: AppColors.textSecond,
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _statusChip(String status) {
// //     Color color;
// //     switch (status.toLowerCase()) {
// //       case 'received':
// //         color = Colors.green;
// //         break;
// //       case 'cancelled':
// //         color = Colors.red;
// //         break;
// //       default:
// //         color = Colors.orange;
// //     }
// //     return Container(
// //       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
// //       decoration: BoxDecoration(
// //         color: color.withOpacity(0.1),
// //         borderRadius: BorderRadius.circular(20),
// //         border: Border.all(color: color.withOpacity(0.4)),
// //       ),
// //       child: Text(
// //         status,
// //         style: TextStyle(
// //           fontSize: 10,
// //           color: color,
// //           fontWeight: FontWeight.w600,
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _infoCol(
// //     IconData icon,
// //     String label,
// //     String value,
// //     ResponsiveHelper r,
// //   ) {
// //     return Expanded(
// //       child: Row(
// //         children: [
// //           Icon(icon, size: 11, color: AppColors.textMuted),
// //           const SizedBox(width: 4),
// //           Expanded(
// //             child: Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Text(
// //                   label,
// //                   style: const TextStyle(
// //                     fontSize: 9,
// //                     color: AppColors.textMuted,
// //                   ),
// //                 ),
// //                 Text(
// //                   value,
// //                   style: const TextStyle(
// //                     fontSize: 11,
// //                     color: AppColors.textSecond,
// //                     fontWeight: FontWeight.w600,
// //                   ),
// //                   overflow: TextOverflow.ellipsis,
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   String _formatDate(dynamic date) {
// //     if (date == null) return 'N/A';
// //     try {
// //       return DateFormat('dd-MM-yyyy').format(DateTime.parse(date.toString()));
// //     } catch (_) {
// //       return 'N/A';
// //     }
// //   }
// // }
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import '../../../services/procurement/purchase_order_service.dart';
// import 'package:vertical_living/views/ProjectsDrawer/accounting/create_order.dart';
// import 'purchase_order_details.dart';

// class PurchaseOrders extends StatefulWidget {
//   final String organizationId;
//   const PurchaseOrders({super.key, required this.organizationId});

//   @override
//   State<PurchaseOrders> createState() => _PurchaseOrdersState();
// }

// class _PurchaseOrdersState extends State<PurchaseOrders> {
//   bool _loading = false;
//   List<Map<String, dynamic>> _orders = [];
//   bool _filtersExpanded = false;

//   final _searchCtrl = TextEditingController();
//   DateTime? _fromCreatedAt;
//   DateTime? _toCreatedAt;
//   DateTime? _fromPurchaseDate;
//   DateTime? _toPurchaseDate;

//   final List<String> _sortByOptions = [
//     'Created Date',
//     'Purchase Date',
//     'Vendor Name',
//     'Delivery Date',
//     'Total Amount',
//   ];
//   String _selectedSortBy = 'Created Date';

//   final List<String> _sortOrderOptions = ['Descending', 'Ascending'];
//   String _selectedSortOrder = 'Descending';

//   bool get _hasActiveFilters =>
//       _searchCtrl.text.trim().isNotEmpty ||
//       _fromCreatedAt != null ||
//       _toCreatedAt != null ||
//       _fromPurchaseDate != null ||
//       _toPurchaseDate != null ||
//       _selectedSortBy != _sortByOptions.first ||
//       _selectedSortOrder != _sortOrderOptions.first;

//   @override
//   void initState() {
//     super.initState();
//     _loadOrders();
//   }

//   @override
//   void dispose() {
//     _searchCtrl.dispose();
//     super.dispose();
//   }

//   // ── EXACT SAME LOGIC AS ORIGINAL ──────────────────────────────────────────

//   Future<void> _loadOrders() async {
//     setState(() => _loading = true);
//     try {
//       final response = await PurchaseOrderService.getAllPurchases(
//         organizationId: widget.organizationId,
//         search: _searchCtrl.text.trim().isNotEmpty
//             ? _searchCtrl.text.trim()
//             : null,
//         sortBy: _selectedSortBy.toLowerCase().replaceAll(' ', ''),
//         sortOrder: _selectedSortOrder.toLowerCase(),
//       );
//       if (response.success) {
//         setState(() {
//           _orders = List<Map<String, dynamic>>.from(
//             response.data?['purchases'] ?? [],
//           );
//         });
//       } else {
//         _snack(response.message, isError: true);
//       }
//     } catch (e) {
//       _snack('Error: $e', isError: true);
//     } finally {
//       if (mounted) setState(() => _loading = false);
//     }
//   }

//   Future<void> _deleteOrder(String id) async {
//     try {
//       final response = await PurchaseOrderService.deletePurchase(id: id);
//       if (response.success) {
//         _snack('Purchase order deleted successfully');
//         _loadOrders();
//       } else {
//         _snack(response.message, isError: true);
//       }
//     } catch (e) {
//       _snack('Error: $e', isError: true);
//     }
//   }

//   void _resetFilters() {
//     setState(() {
//       _searchCtrl.clear();
//       _fromCreatedAt = _toCreatedAt = _fromPurchaseDate = _toPurchaseDate =
//           null;
//       _selectedSortBy = _sortByOptions.first;
//       _selectedSortOrder = _sortOrderOptions.first;
//     });
//     _loadOrders();
//   }

//   void _snack(String msg, {bool isError = false}) {
//     if (!mounted) return;
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(msg, style: const TextStyle(fontFamily: 'Poppins')),
//         backgroundColor: isError ? Colors.red.shade600 : Colors.green.shade600,
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//       ),
//     );
//   }

//   Future<DateTime?> _pickDate(DateTime? initial) => showDatePicker(
//     context: context,
//     initialDate: initial ?? DateTime.now(),
//     firstDate: DateTime(2000),
//     lastDate: DateTime(2100),
//     builder: (ctx, child) => Theme(
//       data: ThemeData.light().copyWith(
//         colorScheme: const ColorScheme.light(primary: AppColors.accentBlue),
//       ),
//       child: child!,
//     ),
//   );

//   void _onCreateOrder() async {
//     final created = await Navigator.of(context).push<bool>(
//       MaterialPageRoute(
//         builder: (_) => CreateOrderPage(organizationId: widget.organizationId),
//       ),
//     );
//     if (created == true) _loadOrders();
//   }

//   // ══════════════════════════════════════════════════════════════════════════
//   // BUILD
//   // ══════════════════════════════════════════════════════════════════════════

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);
//     return Scaffold(
//       backgroundColor: AppColors.bgItem,
//       appBar: _buildAppBar(),
//       body: SafeArea(
//         child: CustomScrollView(
//           slivers: [
//             SliverToBoxAdapter(child: _buildFilterCard(r)),
//             if (_loading)
//               const SliverFillRemaining(
//                 hasScrollBody: false,
//                 child: Center(
//                   child: CircularProgressIndicator(color: AppColors.accentBlue),
//                 ),
//               )
//             else if (_orders.isEmpty)
//               SliverFillRemaining(hasScrollBody: false, child: _buildEmpty())
//             else
//               SliverPadding(
//                 padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
//                 sliver: SliverList(
//                   delegate: SliverChildBuilderDelegate(
//                     (_, i) => _buildOrderCard(_orders[i], i, r),
//                     childCount: _orders.length,
//                   ),
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ── AppBar ─────────────────────────────────────────────────────────────────

//   AppBar _buildAppBar() => AppBar(
//     backgroundColor: AppColors.bgItem,
//     elevation: 0,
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
//           'Purchase Orders',
//           style: TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: 17,
//             fontWeight: FontWeight.w700,
//             color: AppColors.textPrimary,
//           ),
//           maxLines: 1,
//           overflow: TextOverflow.ellipsis,
//         ),
//         Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               width: 6,
//               height: 6,
//               decoration: const BoxDecoration(
//                 gradient: AppColors.gradient,
//                 shape: BoxShape.circle,
//               ),
//             ),
//             const SizedBox(width: 5),
//             ShaderMask(
//               shaderCallback: (b) => AppColors.gradient.createShader(b),
//               child: const Text(
//                 'Account › Purchase Orders',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 10,
//                   color: Colors.white,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ],
//     ),
//     actions: [
//       GestureDetector(
//         onTap: _onCreateOrder,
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
//                 'Create Order',
//                 style: TextStyle(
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
//                       fontFamily: 'Poppins',
//                       fontSize: 14,
//                       fontWeight: FontWeight.w600,
//                       color: AppColors.textPrimary,
//                     ),
//                   ),
//                   const Spacer(),
//                   if (_hasActiveFilters) ...[
//                     GestureDetector(
//                       onTap: _resetFilters,
//                       child: Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 10,
//                           vertical: 4,
//                         ),
//                         decoration: BoxDecoration(
//                           color: Colors.red.withOpacity(0.08),
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: const Text(
//                           'Clear All',
//                           style: TextStyle(
//                             fontFamily: 'Poppins',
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
//                   _filterField(
//                     controller: _searchCtrl,
//                     hint: 'Order number, vendor name...',
//                     onSubmit: (_) => _loadOrders(),
//                   ),
//                   const SizedBox(height: 12),

//                   // Created date range
//                   _filterLabel('Created Date Range'),
//                   const SizedBox(height: 6),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: _dateTile(
//                           label: 'From',
//                           date: _fromCreatedAt,
//                           onTap: () async {
//                             final d = await _pickDate(_fromCreatedAt);
//                             if (d != null) setState(() => _fromCreatedAt = d);
//                           },
//                         ),
//                       ),
//                       const SizedBox(width: 10),
//                       Expanded(
//                         child: _dateTile(
//                           label: 'To',
//                           date: _toCreatedAt,
//                           onTap: () async {
//                             final d = await _pickDate(_toCreatedAt);
//                             if (d != null) setState(() => _toCreatedAt = d);
//                           },
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 12),

//                   // Purchase date range
//                   _filterLabel('Purchase Date Range'),
//                   const SizedBox(height: 6),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: _dateTile(
//                           label: 'From',
//                           date: _fromPurchaseDate,
//                           onTap: () async {
//                             final d = await _pickDate(_fromPurchaseDate);
//                             if (d != null)
//                               setState(() => _fromPurchaseDate = d);
//                           },
//                         ),
//                       ),
//                       const SizedBox(width: 10),
//                       Expanded(
//                         child: _dateTile(
//                           label: 'To',
//                           date: _toPurchaseDate,
//                           onTap: () async {
//                             final d = await _pickDate(_toPurchaseDate);
//                             if (d != null) setState(() => _toPurchaseDate = d);
//                           },
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 12),

//                   // Sort
//                   Row(
//                     children: [
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             _filterLabel('Sort By'),
//                             const SizedBox(height: 6),
//                             _dropdownField(
//                               value: _selectedSortBy,
//                               items: _sortByOptions,
//                               onChanged: (v) => setState(
//                                 () =>
//                                     _selectedSortBy = v ?? _sortByOptions.first,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       const SizedBox(width: 10),
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             _filterLabel('Order'),
//                             const SizedBox(height: 6),
//                             _dropdownField(
//                               value: _selectedSortOrder,
//                               items: _sortOrderOptions,
//                               onChanged: (v) => setState(
//                                 () => _selectedSortOrder =
//                                     v ?? _sortOrderOptions.first,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 14),

//                   // Buttons
//                   Row(
//                     children: [
//                       Expanded(
//                         child: GestureDetector(
//                           onTap: _resetFilters,
//                           child: Container(
//                             padding: const EdgeInsets.symmetric(vertical: 12),
//                             decoration: BoxDecoration(
//                               color: AppColors.bgItem,
//                               borderRadius: BorderRadius.circular(12),
//                               border: Border.all(
//                                 color: AppColors.borderColor.withOpacity(0.25),
//                               ),
//                             ),
//                             child: const Center(
//                               child: Text(
//                                 'Reset',
//                                 style: TextStyle(
//                                   fontFamily: 'Poppins',
//                                   fontSize: 13,
//                                   fontWeight: FontWeight.w600,
//                                   color: AppColors.textSecond,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 10),
//                       Expanded(
//                         flex: 2,
//                         child: GestureDetector(
//                           onTap: _loadOrders,
//                           child: Container(
//                             padding: const EdgeInsets.symmetric(vertical: 12),
//                             decoration: BoxDecoration(
//                               gradient: AppColors.gradient,
//                               borderRadius: BorderRadius.circular(12),
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: AppColors.accentBlue.withOpacity(0.3),
//                                   blurRadius: 8,
//                                   offset: const Offset(0, 3),
//                                 ),
//                               ],
//                             ),
//                             child: const Center(
//                               child: Text(
//                                 'Apply Filters',
//                                 style: TextStyle(
//                                   fontFamily: 'Poppins',
//                                   fontSize: 13,
//                                   fontWeight: FontWeight.w600,
//                                   color: Colors.white,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ],
//       ),
//     );
//   }

//   // ── Order Card ─────────────────────────────────────────────────────────────

//   Widget _buildOrderCard(
//     Map<String, dynamic> order,
//     int i,
//     ResponsiveHelper r,
//   ) {
//     final orderId = order['_id']?.toString() ?? '';
//     final shortId = orderId.length >= 8
//         ? '#${orderId.substring(0, 8).toUpperCase()}'
//         : '#$orderId';
//     final vendorName = order['vendorName']?.toString() ?? 'Unknown Vendor';
//     final purchaseDate = _fmtDate(order['purchaseDate']);
//     final deliveryDate = _fmtDate(order['deliveryDate']);
//     final amount =
//         double.tryParse(order['totalAmount']?.toString() ?? '0') ?? 0.0;
//     final status = order['status']?.toString() ?? 'Pending';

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
//           onTap: () => Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (_) => PurchaseOrderDetailsPage(orderId: orderId),
//             ),
//           ),
//           child: Padding(
//             padding: const EdgeInsets.all(14),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Row 1: index + vendor + status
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
//                           '${i + 1}',
//                           style: const TextStyle(
//                             fontFamily: 'Poppins',
//                             fontSize: 11,
//                             fontWeight: FontWeight.w700,
//                             color: AppColors.accentBlue,
//                           ),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     const Icon(
//                       Icons.store_outlined,
//                       size: 13,
//                       color: AppColors.accentBlue,
//                     ),
//                     const SizedBox(width: 4),
//                     Expanded(
//                       child: Text(
//                         vendorName,
//                         style: const TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: 14,
//                           fontWeight: FontWeight.w700,
//                           color: AppColors.textPrimary,
//                         ),
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                     ),
//                     _statusChip(status),
//                   ],
//                 ),

//                 const SizedBox(height: 10),
//                 const Divider(height: 1, color: Color(0xFFEEEEEE)),
//                 const SizedBox(height: 10),

//                 // Row 2: info chips
//                 Row(
//                   children: [
//                     _infoChip(Icons.tag_rounded, 'Order ID', shortId),
//                     _infoChip(
//                       Icons.calendar_today_outlined,
//                       'Purchase',
//                       purchaseDate,
//                     ),
//                     _infoChip(
//                       Icons.local_shipping_outlined,
//                       'Delivery',
//                       deliveryDate,
//                     ),
//                   ],
//                 ),

//                 const SizedBox(height: 10),
//                 const Divider(height: 1, color: Color(0xFFEEEEEE)),
//                 const SizedBox(height: 8),

//                 // Row 3: amount + view + delete
//                 Row(
//                   children: [
//                     ShaderMask(
//                       shaderCallback: (b) => AppColors.gradient.createShader(b),
//                       child: Text(
//                         '₹${amount.toStringAsFixed(2)}',
//                         style: const TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: 16,
//                           fontWeight: FontWeight.w800,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ),
//                     const Spacer(),
//                     ShaderMask(
//                       shaderCallback: (b) => AppColors.gradient.createShader(b),
//                       child: const Text(
//                         'View Details',
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: 12,
//                           fontWeight: FontWeight.w600,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     GestureDetector(
//                       onTap: () => _confirmDelete(orderId),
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

//   // ── Delete Confirm ─────────────────────────────────────────────────────────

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
//                 'Delete Purchase Order?',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 16,
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.textPrimary,
//                 ),
//               ),
//               const SizedBox(height: 8),
//               const Text(
//                 'Are you sure you want to delete this purchase order? This cannot be undone.',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 13,
//                   color: AppColors.textSecond,
//                 ),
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
//                           fontFamily: 'Poppins',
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
//                           fontFamily: 'Poppins',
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
//     if (ok == true) await _deleteOrder(id);
//   }

//   // ── Empty state ────────────────────────────────────────────────────────────

//   Widget _buildEmpty() => Center(
//     child: Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         ShaderMask(
//           shaderCallback: (b) => AppColors.gradient.createShader(b),
//           child: const Icon(
//             Icons.inventory_2_outlined,
//             size: 52,
//             color: Colors.white,
//           ),
//         ),
//         const SizedBox(height: 14),
//         const Text(
//           'No Purchase Orders Found',
//           style: TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: 15,
//             fontWeight: FontWeight.w600,
//             color: AppColors.textPrimary,
//           ),
//         ),
//         const SizedBox(height: 6),
//         const Text(
//           'Tap Create Order to get started',
//           style: TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: 12,
//             color: AppColors.textMuted,
//           ),
//         ),
//       ],
//     ),
//   );

//   // ── Shared widgets ─────────────────────────────────────────────────────────

//   Widget _statusChip(String status) {
//     Color color;
//     switch (status.toLowerCase()) {
//       case 'received':
//         color = const Color(0xFF10B981);
//         break;
//       case 'cancelled':
//         color = Colors.red;
//         break;
//       default:
//         color = const Color(0xFFF59E0B);
//     }
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(color: color.withOpacity(0.3)),
//       ),
//       child: Text(
//         status,
//         style: TextStyle(
//           fontFamily: 'Poppins',
//           fontSize: 10,
//           color: color,
//           fontWeight: FontWeight.w600,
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
//                 style: const TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 9,
//                   color: AppColors.textMuted,
//                 ),
//               ),
//               Text(
//                 value,
//                 style: const TextStyle(
//                   fontFamily: 'Poppins',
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

//   Widget _filterLabel(String text) => Text(
//     text,
//     style: const TextStyle(
//       fontFamily: 'Poppins',
//       fontSize: 12,
//       fontWeight: FontWeight.w600,
//       color: AppColors.textSecond,
//     ),
//   );

//   Widget _filterField({
//     required TextEditingController controller,
//     required String hint,
//     required Function(String) onSubmit,
//   }) => Container(
//     decoration: BoxDecoration(
//       color: AppColors.bgItem,
//       borderRadius: BorderRadius.circular(10),
//       border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
//     ),
//     child: TextField(
//       controller: controller,
//       style: const TextStyle(
//         fontFamily: 'Poppins',
//         fontSize: 13,
//         color: AppColors.textPrimary,
//       ),
//       decoration: InputDecoration(
//         hintText: hint,
//         hintStyle: const TextStyle(
//           fontFamily: 'Poppins',
//           fontSize: 13,
//           color: AppColors.textMuted,
//         ),
//         prefixIcon: const Icon(
//           Icons.search,
//           size: 16,
//           color: AppColors.textMuted,
//         ),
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

//   Widget _dateTile({
//     required String label,
//     required DateTime? date,
//     required VoidCallback onTap,
//   }) => GestureDetector(
//     onTap: onTap,
//     child: Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
//       decoration: BoxDecoration(
//         color: date != null
//             ? AppColors.accentBlue.withOpacity(0.05)
//             : AppColors.bgItem,
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(
//           color: date != null
//               ? AppColors.accentBlue.withOpacity(0.4)
//               : AppColors.borderColor.withOpacity(0.2),
//         ),
//       ),
//       child: Row(
//         children: [
//           Icon(
//             Icons.calendar_today_outlined,
//             size: 13,
//             color: date != null ? AppColors.accentBlue : AppColors.textMuted,
//           ),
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
//                     color: AppColors.textMuted,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//                 Text(
//                   date != null
//                       ? DateFormat('dd MMM yy').format(date)
//                       : 'Select',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: 11,
//                     fontWeight: FontWeight.w600,
//                     color: date != null
//                         ? AppColors.textPrimary
//                         : AppColors.textMuted,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     ),
//   );

//   Widget _dropdownField({
//     required String value,
//     required List<String> items,
//     required ValueChanged<String?> onChanged,
//   }) => Container(
//     padding: const EdgeInsets.symmetric(horizontal: 10),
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
//         style: const TextStyle(
//           fontFamily: 'Poppins',
//           fontSize: 12,
//           color: AppColors.textPrimary,
//         ),
//         icon: const Icon(
//           Icons.keyboard_arrow_down_rounded,
//           color: AppColors.accentBlue,
//           size: 16,
//         ),
//         items: items
//             .map(
//               (s) => DropdownMenuItem(
//                 value: s,
//                 child: Text(
//                   s,
//                   style: const TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: 12,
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

//   String _fmtDate(dynamic date) {
//     if (date == null) return '—';
//     try {
//       return DateFormat('dd MMM yyyy').format(DateTime.parse(date.toString()));
//     } catch (_) {
//       return '—';
//     }
//   }
// }
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import '../../../services/procurement/purchase_order_service.dart';
import 'package:vertical_living/views/ProjectsDrawer/accounting/create_order.dart';
import 'purchase_order_details.dart';

class PurchaseOrders extends StatefulWidget {
  final String organizationId;
  const PurchaseOrders({super.key, required this.organizationId});

  @override
  State<PurchaseOrders> createState() => _PurchaseOrdersState();
}

class _PurchaseOrdersState extends State<PurchaseOrders> {
  bool _loading = false;
  List<Map<String, dynamic>> _orders = [];
  bool _filtersExpanded = false;

  final _searchCtrl = TextEditingController();
  DateTime? _fromCreatedAt;
  DateTime? _toCreatedAt;
  DateTime? _fromPurchaseDate;
  DateTime? _toPurchaseDate;

  final List<String> _sortByOptions = [
    'Created Date',
    'Purchase Date',
    'Vendor Name',
    'Delivery Date',
    'Total Amount',
  ];
  String _selectedSortBy = 'Created Date';

  final List<String> _sortOrderOptions = ['Descending', 'Ascending'];
  String _selectedSortOrder = 'Descending';

  bool get _hasActiveFilters =>
      _searchCtrl.text.trim().isNotEmpty ||
      _fromCreatedAt != null ||
      _toCreatedAt != null ||
      _fromPurchaseDate != null ||
      _toPurchaseDate != null ||
      _selectedSortBy != _sortByOptions.first ||
      _selectedSortOrder != _sortOrderOptions.first;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // ── EXACT SAME LOGIC AS ORIGINAL ──────────────────────────────────────────

  Future<void> _loadOrders() async {
    setState(() => _loading = true);
    try {
      final response = await PurchaseOrderService.getAllPurchases(
        organizationId: widget.organizationId,
        search: _searchCtrl.text.trim().isNotEmpty
            ? _searchCtrl.text.trim()
            : null,
        sortBy: _selectedSortBy.toLowerCase().replaceAll(' ', ''),
        sortOrder: _selectedSortOrder.toLowerCase(),
      );
      if (response.success) {
        setState(() {
          _orders = List<Map<String, dynamic>>.from(
            response.data?['purchases'] ?? [],
          );
        });
      } else {
        _snack(response.message, isError: true);
      }
    } catch (e) {
      _snack('Error: $e', isError: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _deleteOrder(String id) async {
    try {
      final response = await PurchaseOrderService.deletePurchase(id: id);
      if (response.success) {
        _snack('Purchase order deleted successfully');
        _loadOrders();
      } else {
        _snack(response.message, isError: true);
      }
    } catch (e) {
      _snack('Error: $e', isError: true);
    }
  }

  void _resetFilters() {
    setState(() {
      _searchCtrl.clear();
      _fromCreatedAt = _toCreatedAt = _fromPurchaseDate = _toPurchaseDate =
          null;
      _selectedSortBy = _sortByOptions.first;
      _selectedSortOrder = _sortOrderOptions.first;
    });
    _loadOrders();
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

  void _onCreateOrder() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => CreateOrderPage(organizationId: widget.organizationId),
      ),
    );
    if (created == true) _loadOrders();
  }

  // ══════════════════════════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildFilterCard(r)),
            if (_loading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.accentBlue),
                ),
              )
            else if (_orders.isEmpty)
              SliverFillRemaining(hasScrollBody: false, child: _buildEmpty())
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => _buildOrderCard(_orders[i], i, r),
                    childCount: _orders.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────

  AppBar _buildAppBar() => AppBar(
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
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Purchase Orders',
          style: TextStyle(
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
                'Account › Purchase Orders',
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
      GestureDetector(
        onTap: _onCreateOrder,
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
                'Create Order',
                style: TextStyle(
                  fontFamily: 'Poppins',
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

  // ── Filter Card ────────────────────────────────────────────────────────────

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
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  if (_hasActiveFilters) ...[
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
                        child: const Text(
                          'Clear All',
                          style: TextStyle(
                            fontFamily: 'Poppins',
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
                  _filterField(
                    controller: _searchCtrl,
                    hint: 'Order number, vendor name...',
                    onSubmit: (_) => _loadOrders(),
                  ),
                  const SizedBox(height: 12),

                  // Created date range
                  _filterLabel('Created Date Range'),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: _dateTile(
                          label: 'From',
                          date: _fromCreatedAt,
                          onTap: () async {
                            final d = await _pickDate(_fromCreatedAt);
                            if (d != null) setState(() => _fromCreatedAt = d);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _dateTile(
                          label: 'To',
                          date: _toCreatedAt,
                          onTap: () async {
                            final d = await _pickDate(_toCreatedAt);
                            if (d != null) setState(() => _toCreatedAt = d);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Purchase date range
                  _filterLabel('Purchase Date Range'),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: _dateTile(
                          label: 'From',
                          date: _fromPurchaseDate,
                          onTap: () async {
                            final d = await _pickDate(_fromPurchaseDate);
                            if (d != null)
                              setState(() => _fromPurchaseDate = d);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _dateTile(
                          label: 'To',
                          date: _toPurchaseDate,
                          onTap: () async {
                            final d = await _pickDate(_toPurchaseDate);
                            if (d != null) setState(() => _toPurchaseDate = d);
                          },
                        ),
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
                            _filterLabel('Sort By'),
                            const SizedBox(height: 6),
                            _dropdownField(
                              value: _selectedSortBy,
                              items: _sortByOptions,
                              onChanged: (v) => setState(
                                () =>
                                    _selectedSortBy = v ?? _sortByOptions.first,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _filterLabel('Order'),
                            const SizedBox(height: 6),
                            _dropdownField(
                              value: _selectedSortOrder,
                              items: _sortOrderOptions,
                              onChanged: (v) => setState(
                                () => _selectedSortOrder =
                                    v ?? _sortOrderOptions.first,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Buttons
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: _resetFilters,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: AppColors.bgItem,
                              borderRadius: BorderRadius.circular(12),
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
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: GestureDetector(
                          onTap: _loadOrders,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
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
            ),
          ],
        ],
      ),
    );
  }

  // ── Order Card ─────────────────────────────────────────────────────────────

  Widget _buildOrderCard(
    Map<String, dynamic> order,
    int i,
    ResponsiveHelper r,
  ) {
    final orderId = order['_id']?.toString() ?? '';
    final shortId = orderId.length >= 8
        ? '#${orderId.substring(0, 8).toUpperCase()}'
        : '#$orderId';
    final vendorName = order['vendorName']?.toString() ?? 'Unknown Vendor';
    final purchaseDate = _fmtDate(order['purchaseDate']);
    final deliveryDate = _fmtDate(order['deliveryDate']);
    final amount =
        double.tryParse(order['totalAmount']?.toString() ?? '0') ?? 0.0;
    final status = order['status']?.toString() ?? '';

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
              builder: (_) => PurchaseOrderDetailsPage(orderId: orderId),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Row 1: index + vendor + status
                Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppColors.accentBlue.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.accentBlue,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Icon(
                      Icons.store_outlined,
                      size: 13,
                      color: AppColors.accentBlue,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        vendorName,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (status.isNotEmpty) _statusChip(status),
                  ],
                ),

                const SizedBox(height: 10),
                const Divider(height: 1, color: Color(0xFFEEEEEE)),
                const SizedBox(height: 10),

                // Row 2: info chips
                Row(
                  children: [
                    _infoChip(Icons.tag_rounded, 'Order ID', shortId),
                    _infoChip(
                      Icons.calendar_today_outlined,
                      'Purchase',
                      purchaseDate,
                    ),
                    _infoChip(
                      Icons.local_shipping_outlined,
                      'Delivery',
                      deliveryDate,
                    ),
                  ],
                ),

                const SizedBox(height: 10),
                const Divider(height: 1, color: Color(0xFFEEEEEE)),
                const SizedBox(height: 8),

                // Row 3: amount + view + delete
                Row(
                  children: [
                    ShaderMask(
                      shaderCallback: (b) => AppColors.gradient.createShader(b),
                      child: Text(
                        '₹${amount.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const Spacer(),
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
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () => _confirmDelete(orderId),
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

  // ── Delete Confirm ─────────────────────────────────────────────────────────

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
                'Delete Purchase Order?',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Are you sure you want to delete this purchase order? This cannot be undone.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: AppColors.textSecond,
                ),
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
                          fontFamily: 'Poppins',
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
                          fontFamily: 'Poppins',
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
    if (ok == true) await _deleteOrder(id);
  }

  // ── Empty state ────────────────────────────────────────────────────────────

  Widget _buildEmpty() => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ShaderMask(
          shaderCallback: (b) => AppColors.gradient.createShader(b),
          child: const Icon(
            Icons.inventory_2_outlined,
            size: 52,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'No Purchase Orders Found',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Tap Create Order to get started',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            color: AppColors.textMuted,
          ),
        ),
      ],
    ),
  );

  // ── Shared widgets ─────────────────────────────────────────────────────────

  Widget _statusChip(String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'received':
        color = const Color(0xFF10B981);
        break;
      case 'cancelled':
        color = Colors.red;
        break;
      case 'ordered':
      case 'processing':
        color = AppColors.accentBlue;
        break;
      default:
        color = AppColors.textMuted;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 10,
          color: color,
          fontWeight: FontWeight.w600,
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
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 9,
                  color: AppColors.textMuted,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontFamily: 'Poppins',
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

  Widget _filterLabel(String text) => Text(
    text,
    style: const TextStyle(
      fontFamily: 'Poppins',
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: AppColors.textSecond,
    ),
  );

  Widget _filterField({
    required TextEditingController controller,
    required String hint,
    required Function(String) onSubmit,
  }) => Container(
    decoration: BoxDecoration(
      color: AppColors.bgItem,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
    ),
    child: TextField(
      controller: controller,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 13,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 13,
          color: AppColors.textMuted,
        ),
        prefixIcon: const Icon(
          Icons.search,
          size: 16,
          color: AppColors.textMuted,
        ),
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
                    fontFamily: 'Poppins',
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
                    fontFamily: 'Poppins',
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

  Widget _dropdownField({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10),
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
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 12,
          color: AppColors.textPrimary,
        ),
        icon: const Icon(
          Icons.keyboard_arrow_down_rounded,
          color: AppColors.accentBlue,
          size: 16,
        ),
        items: items
            .map(
              (s) => DropdownMenuItem(
                value: s,
                child: Text(
                  s,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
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

  String _fmtDate(dynamic date) {
    if (date == null) return '—';
    try {
      return DateFormat('dd MMM yyyy').format(DateTime.parse(date.toString()));
    } catch (_) {
      return '—';
    }
  }
}
