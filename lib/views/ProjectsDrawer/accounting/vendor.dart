// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:intl/intl.dart';
// import '../../../services/accounting/accounts_service.dart';
// import '../../../utiils/responsive_helper.dart';
// import '../../../utiils/toast_helper.dart';
// import 'createVendorPage.dart';
// import 'vendorDetailsPage.dart';
//
// class VendorBloc extends Cubit<VendorState> {
//   VendorBloc() : super(LoadingVendors());
//
//   void loadVendors(String organizationId, {String? search}) async {
//     try {
//       emit(LoadingVendors());
//       final response = await AccountsService.getAllVendors(
//         organizationId: organizationId,
//         search: search,
//       );
//
//       if (response.success && response.data != null) {
//         final vendorsData = response.data!['vendors'] as List;
//
//         final vendors = vendorsData.map((v) {
//
//           final vendorName = v['name'] ?? (v['firstName'] != null ? '${v['firstName']} ${v['lastName'] ?? ''}' : 'Unknown Vendor');
//
//           return Vendor(
//             id: v['_id'] ?? '',
//             name: vendorName,
//             status: v['status'] ?? 'Active',
//             totalAmount: (v['totalAmount'] ?? 0).toDouble(),
//             dueDate: v['dueDate'] != null ? DateTime.parse(v['dueDate']) : null,
//           );
//         }).toList();
//         emit(VendorsLoaded(vendors));
//       } else {
//         emit(VendorError(response.message));
//       }
//     } catch (e) {
//
//       emit(VendorError(e.toString()));
//     }
//   }
//
//   void deleteVendor(String vendorId, String organizationId) async {
//     try {
//       final response = await AccountsService.deleteVendor(id: vendorId);
//       if (response.success) {
//         loadVendors(organizationId);
//       } else {
//         emit(VendorError(response.message));
//       }
//     } catch (e) {
//       emit(VendorError(e.toString()));
//     }
//   }
// }
//
// abstract class VendorState {}
// class LoadingVendors extends VendorState {}
// class VendorsLoaded extends VendorState {
//   final List<Vendor> vendors;
//   VendorsLoaded(this.vendors);
// }
// class VendorError extends VendorState {
//   final String message;
//   VendorError(this.message);
// }
//
// class Vendor {
//   final String id;
//   final String name;
//   final String status;
//   final double totalAmount;
//   final DateTime? dueDate;
//   Vendor({required this.id, required this.name, required this.status, required this.totalAmount, this.dueDate});
// }
//
// class VendorPage extends StatelessWidget {
//   final String organizationId;
//   const VendorPage({Key? key, required this.organizationId}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (context) => VendorBloc()..loadVendors(organizationId),
//       child: VendorView(organizationId: organizationId),
//     );
//   }
// }
//
// class VendorView extends StatefulWidget {
//   final String organizationId;
//   const VendorView({Key? key, required this.organizationId}) : super(key: key);
//
//   @override
//   State<VendorView> createState() => _VendorViewState();
// }
//
// class _VendorViewState extends State<VendorView> {
//   String selectedStatus = 'All';
//   DateTimeRange? dateRange;
//   final TextEditingController _searchController = TextEditingController();
//   final List<String> statusOptions = ['All', 'Active', 'Inactive', 'Pending'];
//
//   @override
//   void initState() {
//     super.initState();
//     _searchController.addListener(_onFilterChanged);
//   }
//
//   @override
//   void dispose() {
//     _searchController.dispose();
//     super.dispose();
//   }
//
//   void _onFilterChanged() {
//     context.read<VendorBloc>().loadVendors(
//       widget.organizationId,
//       search: _searchController.text.isEmpty ? null : _searchController.text,
//     );
//   }
//
//   void _onStatusChanged(String? value) {
//     setState(() {
//       selectedStatus = value ?? 'All';
//     });
//     _onFilterChanged();
//   }
//
//   void _showDateRangePicker() async {
//     final picked = await showDateRangePicker(
//       context: context,
//       firstDate: DateTime(2020),
//       lastDate: DateTime(2030),
//       initialDateRange: dateRange,
//     );
//     if (picked != null) {
//       setState(() {
//         dateRange = picked;
//       });
//       _onFilterChanged();
//     }
//   }
//
//   void _deleteVendor(String vendorId) {
//     context.read<VendorBloc>().deleteVendor(vendorId, widget.organizationId);
//   }
//
//   void _navigateToVendorDetails(String vendorId) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => VendorDetailsPage(vendorId: vendorId),
//       ),
//     ).then((_) {
//       // Refresh vendor list after returning from details page
//       context.read<VendorBloc>().loadVendors(widget.organizationId);
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);
//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F7FA),
//       appBar: AppBar(
//         backgroundColor: Colors.white,
//         elevation: 1,
//         title: Row(
//           children: [
//             const Icon(Icons.business, color: Color(0xFF2563EB)),
//             const SizedBox(width: 12),
//             Text(
//               'Vendors',
//               style: TextStyle(
//                 fontSize: responsive.getFontSize(18),
//                 fontWeight: FontWeight.w700,
//                 color: const Color(0xFF1F2937),
//               ),
//             ),
//           ],
//         ),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.add, color: Color(0xFF2563EB)),
//             onPressed: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(builder: (context) => CreateVendorPage(organizationId: widget.organizationId))
//               ).then((value) {
//                 if (value == true) {
//                   context.read<VendorBloc>().loadVendors(widget.organizationId);
//                 }
//               });
//             },
//           ),
//         ],
//       ),
//       body: SafeArea(
//         child: BlocConsumer<VendorBloc, VendorState>(
//           listener: (context, state) {
//             if (state is VendorError) {
//               ToastHelper.showError(state.message);
//             }
//           },
//           builder: (context, state) {
//             if (state is LoadingVendors) {
//               return const Center(child: CircularProgressIndicator());
//             }
//             return SingleChildScrollView(
//               padding: EdgeInsets.all(responsive.getSpacing(16)),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   _buildFilterSection(responsive),
//                   const SizedBox(height: 20),
//                   _buildVendorsTable(responsive, state),
//                 ],
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }
//
//   Widget _buildFilterSection(ResponsiveHelper responsive) {
//     return Container(
//       padding: responsive.getCardPadding(),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 4,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Filter Vendors',
//             style: TextStyle(
//               fontSize: responsive.getFontSize(16),
//               fontWeight: FontWeight.w700,
//               color: const Color(0xFF1F2937),
//             ),
//           ),
//           const SizedBox(height: 16),
//           TextField(
//             controller: _searchController,
//             decoration: InputDecoration(
//               labelText: 'Search Vendors',
//               prefixIcon: const Icon(Icons.search),
//               border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//             ),
//           ),
//           const SizedBox(height: 16),
//           DropdownButtonFormField<String>(
//             value: selectedStatus,
//             decoration: InputDecoration(
//               labelText: 'Status',
//               border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//             ),
//             items: statusOptions.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
//             onChanged: _onStatusChanged,
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildVendorsTable(ResponsiveHelper responsive, VendorState state) {
//     List<Vendor> vendors = [];
//     if (state is VendorsLoaded) {
//       vendors = state.vendors;
//     }
//     return Container(
//       padding: responsive.getCardPadding(),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 4,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Vendors (${vendors.length})',
//             style: TextStyle(
//               fontSize: responsive.getFontSize(16),
//               fontWeight: FontWeight.w700,
//               color: const Color(0xFF1F2937),
//             ),
//           ),
//           const SizedBox(height: 16),
//           if (vendors.isEmpty)
//             Center(
//               child: Padding(
//                 padding: EdgeInsets.all(responsive.getSpacing(32)),
//                 child: Column(
//                   children: [
//                     const Icon(Icons.inbox_outlined, size: 64, color: Colors.grey),
//                     Text('No vendors found', style: TextStyle(fontSize: responsive.getFontSize(14), color: const Color(0xFF9CA3AF))),
//                   ],
//                 ),
//               ),
//             )
//           else
//             SingleChildScrollView(
//               scrollDirection: Axis.horizontal,
//               child: DataTable(
//                 columns: const [
//                   DataColumn(label: Text('Vendor Name')),
//                   DataColumn(label: Text('Status')),
//                   DataColumn(label: Text('Total Amount')),
//                   DataColumn(label: Text('Due Date')),
//                   DataColumn(label: Text('Actions')),
//                 ],
//                 rows: vendors.map((vendor) => DataRow(cells: [
//                   DataCell(
//                     GestureDetector(
//                       onTap: () => _navigateToVendorDetails(vendor.id),
//                       child: Text(
//                         vendor.name,
//                         style: const TextStyle(
//                           color: Color(0xFF2563EB),
//                           decoration: TextDecoration.underline,
//                         ),
//                       ),
//                     ),
//                   ),
//                   DataCell(Text(vendor.status)),
//                   DataCell(Text('\$${vendor.totalAmount.toStringAsFixed(2)}')),
//                   DataCell(Text(vendor.dueDate != null ? DateFormat('dd/MM/yyyy').format(vendor.dueDate!) : '')),
//                   DataCell(Row(
//                     children: [
//                       IconButton(
//                         icon: const Icon(Icons.visibility, color: Color(0xFF2563EB)),
//                         onPressed: () => _navigateToVendorDetails(vendor.id)
//                       ),
//                       IconButton(
//                         icon: const Icon(Icons.delete, color: Colors.red),
//                         onPressed: () => _deleteVendor(vendor.id)
//                       ),
//                     ],
//                   )),
//                 ])).toList(),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:intl/intl.dart';
// import '../../../services/accounting/accounts_service.dart';
// import '../../../utiils/responsive_helper.dart';
// import '../../../utiils/toast_helper.dart';
// import 'createVendorPage.dart';
// import 'vendorDetailsPage.dart';

// class VendorBloc extends Cubit<VendorState> {
//   VendorBloc() : super(LoadingVendors());

//   void loadVendors(String organizationId, {
//     String? search,
//     DateTime? fromCreatedAt,
//     DateTime? toCreatedAt,
//     String? sortBy,
//     String? sortOrder,
//   }) async {
//     try {
//       emit(LoadingVendors());
//       final response = await AccountsService.getAllVendors(
//         organizationId: organizationId,
//         search: search,
//         sortBy: sortBy?.toLowerCase().replaceAll(' ', ''),
//         sortOrder: sortOrder?.toLowerCase(),
//         fromCreatedAt: fromCreatedAt != null ? DateFormat('yyyy-MM-dd').format(fromCreatedAt) : null,
//         toCreatedAt: toCreatedAt != null ? DateFormat('yyyy-MM-dd').format(toCreatedAt) : null,
//       );

//       if (response.success && response.data != null) {
//         final vendorsData = response.data!['vendors'] as List;

//         final vendors = vendorsData.map((v) {
//           final vendorName = v['name'] ?? (v['firstName'] != null ? '${v['firstName']} ${v['lastName'] ?? ''}' : 'Unknown Vendor');
//           return Vendor(
//             id: v['_id'] ?? '',
//             name: vendorName,
//             status: v['status'] ?? 'Active',
//             totalAmount: (v['openingBalance'] ?? 0).toDouble(), // Mapped to openingBalance based on response
//             dueDate: v['dueDate'] != null ? DateTime.parse(v['dueDate']) : null,
//             companyName: v['companyName'] ?? '',
//             phone: v['phone'] is Map ? (v['phone']['mobile'] ?? '') : '',
//           );
//         }).toList();
//         emit(VendorsLoaded(vendors));
//       } else {
//         emit(VendorError(response.message));
//       }
//     } catch (e) {
//       emit(VendorError(e.toString()));
//     }
//   }

//   void deleteVendor(String vendorId, String organizationId) async {
//     try {
//       final response = await AccountsService.deleteVendor(id: vendorId);
//       if (response.success) {
//         loadVendors(organizationId);
//         ToastHelper.showSuccess('Vendor deleted successfully');
//       } else {
//         ToastHelper.showError(response.message);
//       }
//     } catch (e) {
//       ToastHelper.showError(e.toString());
//     }
//   }
// }

// abstract class VendorState {}
// class LoadingVendors extends VendorState {}
// class VendorsLoaded extends VendorState {
//   final List<Vendor> vendors;
//   VendorsLoaded(this.vendors);
// }
// class VendorError extends VendorState {
//   final String message;
//   VendorError(this.message);
// }

// class Vendor {
//   final String id;
//   final String name;
//   final String companyName;
//   final String phone;
//   final String status;
//   final double totalAmount;
//   final DateTime? dueDate;
//   Vendor({
//     required this.id,
//     required this.name,
//     required this.status,
//     required this.totalAmount,
//     this.dueDate,
//     this.companyName = '',
//     this.phone = '',
//   });
// }

// class VendorPage extends StatelessWidget {
//   final String organizationId;
//   const VendorPage({Key? key, required this.organizationId}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (context) => VendorBloc()..loadVendors(organizationId),
//       child: VendorView(organizationId: organizationId),
//     );
//   }
// }

// class VendorView extends StatefulWidget {
//   final String organizationId;
//   const VendorView({Key? key, required this.organizationId}) : super(key: key);

//   @override
//   State<VendorView> createState() => _VendorViewState();
// }

// class _VendorViewState extends State<VendorView> {
//   String selectedStatus = 'All';

//   final TextEditingController _searchCtrl = TextEditingController();

//   DateTime? _fromCreatedAt;
//   DateTime? _toCreatedAt;

//   final List<String> _sortByOptions = ['Created Date', 'First Name', 'Company Name', 'Email'];
//   String _selectedSortBy = 'Created Date';

//   final List<String> _sortOrderOptions = ['Descending', 'Ascending'];
//   String _selectedSortOrder = 'Descending';

//   @override
//   void initState() {
//     super.initState();
//   }

//   @override
//   void dispose() {
//     _searchCtrl.dispose();
//     super.dispose();
//   }

//   void _navigateToVendorDetails(String vendorId) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => VendorDetailsPage(vendorId: vendorId),
//       ),
//     ).then((_) {
//       context.read<VendorBloc>().loadVendors(widget.organizationId);
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F7FA),
//       appBar: AppBar(
//         backgroundColor: Colors.white,
//         elevation: 0.5,
//         title: const Row(
//           children: [
//             Icon(Icons.store, color: Color(0xFF2563EB)),
//             SizedBox(width: 12),
//             Text(
//               'Vendors',
//               style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1F2937)),
//             ),
//           ],
//         ),
//         actions: [
//           Padding(
//             padding: const EdgeInsets.only(right: 16.0),
//             child: ElevatedButton.icon(
//               onPressed: () {
//                 Navigator.push(
//                     context,
//                     MaterialPageRoute(builder: (context) => CreateVendorPage(organizationId: widget.organizationId))
//                 ).then((value) {
//                   if (value == true) {
//                     context.read<VendorBloc>().loadVendors(widget.organizationId);
//                   }
//                 });
//               },
//               icon: const Icon(Icons.add, size: 18),
//               label: const Text('Add Vendor'),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFF2563EB),
//                 foregroundColor: Colors.white,
//               ),
//             ),
//           ),
//         ],
//       ),
//       body: SafeArea(
//         child: Column(
//           children: [
//             // Filters
//            _buildFilters(context,true),

//             // Content
//             Expanded(
//               child: BlocBuilder<VendorBloc, VendorState>(
//                 builder: (context, state) {
//                   if (state is LoadingVendors) {
//                     return const Center(child: CircularProgressIndicator());
//                   } else if (state is VendorError) {
//                     return Center(child: Text(state.message));
//                   } else if (state is VendorsLoaded) {
//                     if (state.vendors.isEmpty) {
//                       return const Center(child: Text("No vendors found."));
//                     }
//                     return _buildVendorGrid(context, state.vendors);
//                   }
//                   return const SizedBox();
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//   Widget _buildFilters(BuildContext ctx, bool compact) {
//     final inputDecoration = InputDecoration(
//       border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
//       isDense: true,
//       contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//     );

//     final filters = Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         if (!compact) ...[
//           const Text('Filters', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
//           const SizedBox(height: 12),
//         ],

//         // Search Field
//         TextFormField(
//           controller: _searchCtrl,
//           decoration: inputDecoration.copyWith(hintText: ' vendor name...'),
//         ),
//         const SizedBox(height: 12),

//         // Date Pickers
//         _dateFilterRow("From Created", _fromCreatedAt, (d) => setState(() => _fromCreatedAt = d)),
//         const SizedBox(height: 8),
//         _dateFilterRow("To Created", _toCreatedAt, (d) => setState(() => _toCreatedAt = d)),
//         const SizedBox(height: 12),

//         // Sort Options
//         const Text('Sort By', style: TextStyle(fontWeight: FontWeight.w600)),
//         const SizedBox(height: 6),
//         DropdownButtonFormField<String>(
//           value: _selectedSortBy,
//           items: _sortByOptions.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
//           onChanged: (v) => setState(() => _selectedSortBy = v ?? _sortByOptions.first),
//           decoration: inputDecoration,
//         ),

//         const SizedBox(height: 12),

//         // Sort Order
//         const Text('Sort Order', style: TextStyle(fontWeight: FontWeight.w600)),
//         const SizedBox(height: 6),
//         DropdownButtonFormField<String>(
//           value: _selectedSortOrder,
//           items: _sortOrderOptions.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
//           onChanged: (v) => setState(() => _selectedSortOrder = v ?? _sortOrderOptions.first),
//           decoration: inputDecoration,
//         ),

//         const SizedBox(height: 20),

//         // Action Buttons
//         Row(children: [
//           Expanded(
//             child: OutlinedButton(
//               onPressed: () {
//                 setState(() {
//                   _searchCtrl.clear();
//                   _fromCreatedAt = _toCreatedAt  = null;
//                   _selectedSortBy = _sortByOptions.first;
//                   _selectedSortOrder = _sortOrderOptions.first;
//                 });
//                 context.read<VendorBloc>().loadVendors(
//                   widget.organizationId,
//                   search: null,
//                 );
//               },
//               child: const Text('Reset'),
//             ),
//           ),
//           const SizedBox(width: 8),
//           Expanded(
//             child: ElevatedButton(
//               onPressed: () {
//                 context.read<VendorBloc>().loadVendors(
//                   widget.organizationId,
//                   search: _searchCtrl.text.isEmpty ? null : _searchCtrl.text,
//                   fromCreatedAt: _fromCreatedAt,
//                   toCreatedAt: _toCreatedAt,
//                   sortBy: _selectedSortBy,
//                   sortOrder: _selectedSortOrder,
//                 );
//               },
//               child: const Text('Apply'),
//             ),
//           ),
//         ]),
//       ],
//     );

//     if (compact) {
//       return ExpansionTile(
//         title: const Text('Filters', style: TextStyle(fontWeight: FontWeight.bold)),
//         children: [Padding(padding: const EdgeInsets.all(12), child: filters)],
//       );
//     } else {
//       return Padding(padding: const EdgeInsets.all(12), child: filters);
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
//   Widget _dateFilterRow(String label, DateTime? date, Function(DateTime) onSelect) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
//         const SizedBox(height: 4),
//         InkWell(
//           onTap: () async {
//             final d = await _pickDate(context, date);
//             if (d != null) onSelect(d);
//           },
//           child: Container(
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//             decoration: BoxDecoration(
//                 border: Border.all(color: Colors.grey.shade400),
//                 borderRadius: BorderRadius.circular(6)
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(date != null ? DateFormat('dd-MM-yyyy').format(date) : "dd-mm-yyyy"),
//                 const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildVendorGrid(BuildContext context, List<Vendor> vendors) {
//     final width = MediaQuery.of(context).size.width;
//     int crossAxisCount = width > 1100 ? 3 : (width > 700 ? 2 : 1);
//     double childAspectRatio = width > 1100 ? 1.8 : (width > 700 ? 1.6 : 2.2);

//     return GridView.builder(
//       padding: const EdgeInsets.all(16),
//       gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//         crossAxisCount: crossAxisCount,
//         childAspectRatio: childAspectRatio,
//         crossAxisSpacing: 16,
//         mainAxisSpacing: 16,
//       ),
//       itemCount: vendors.length,
//       itemBuilder: (context, index) {
//         final vendor = vendors[index];
//         return Card(
//           elevation: 2,
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//           child: InkWell(
//             onTap: () => _navigateToVendorDetails(vendor.id),
//             borderRadius: BorderRadius.circular(12),
//             child: Padding(
//               padding: const EdgeInsets.all(16),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Flexible(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Row(
//                           children: [
//                             CircleAvatar(
//                               radius: 16,
//                               backgroundColor: Colors.blue.shade50,
//                               child: Text(
//                                 vendor.name.isNotEmpty ? vendor.name[0].toUpperCase() : '?',
//                                 style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 12),
//                               ),
//                             ),
//                             const SizedBox(width: 8),
//                             Expanded(
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 mainAxisSize: MainAxisSize.min,
//                                 children: [
//                                   Text(
//                                     vendor.name,
//                                     style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
//                                     maxLines: 1,
//                                     overflow: TextOverflow.ellipsis,
//                                   ),
//                                   if (vendor.companyName.isNotEmpty)
//                                     Text(
//                                       vendor.companyName,
//                                       style: TextStyle(color: Colors.grey[600], fontSize: 10),
//                                       maxLines: 1,
//                                       overflow: TextOverflow.ellipsis,
//                                     ),
//                                 ],
//                               ),
//                             ),
//                             _buildStatusChip(vendor.status),
//                           ],
//                         ),
//                         const Divider(height: 12),
//                         _buildInfoRow(Icons.phone, vendor.phone.isEmpty ? 'N/A' : vendor.phone),
//                         const SizedBox(height: 2),
//                         _buildInfoRow(Icons.account_balance_wallet, '₹ ${vendor.totalAmount.toStringAsFixed(2)}'),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.end,
//                     children: [
//                       TextButton.icon(
//                         onPressed: () => _navigateToVendorDetails(vendor.id),
//                         icon: const Icon(Icons.visibility, size: 12),
//                         label: const Text("View", style: TextStyle(fontSize: 11)),
//                         style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4)),
//                       ),
//                       IconButton(
//                         icon: const Icon(Icons.delete_outline, color: Colors.red, size: 16),
//                         onPressed: () => context.read<VendorBloc>().deleteVendor(vendor.id, widget.organizationId),
//                         padding: const EdgeInsets.all(4),
//                         constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
//                       ),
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

//   Widget _buildInfoRow(IconData icon, String text) {
//     return Row(
//       children: [
//         Icon(icon, size: 12, color: Colors.grey),
//         const SizedBox(width: 6),
//         Expanded(child: Text(text, style: const TextStyle(fontSize: 11, color: Colors.black87))),
//       ],
//     );
//   }

//   Widget _buildStatusChip(String status) {
//     Color color = status.toLowerCase() == 'active' ? Colors.green : Colors.grey;
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: color.withOpacity(0.5)),
//       ),
//       child: Text(
//         status,
//         style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
//       ),
//     );
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:intl/intl.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import '../../../services/accounting/accounts_service.dart';
// import '../../../utils/toast_helper.dart';
// import 'createVendorPage.dart';
// import 'vendorDetailsPage.dart';

// // ── Bloc ───────────────────────────────────────────────────────────────────

// class VendorBloc extends Cubit<VendorState> {
//   VendorBloc() : super(LoadingVendors());

//   void loadVendors(
//     String organizationId, {
//     String? search,
//     DateTime? fromCreatedAt,
//     DateTime? toCreatedAt,
//     String? sortBy,
//     String? sortOrder,
//   }) async {
//     try {
//       emit(LoadingVendors());
//       final response = await AccountsService.getAllVendors(
//         organizationId: organizationId,
//         search: search,
//         sortBy: sortBy?.toLowerCase().replaceAll(' ', ''),
//         sortOrder: sortOrder?.toLowerCase(),
//         fromCreatedAt: fromCreatedAt != null
//             ? DateFormat('yyyy-MM-dd').format(fromCreatedAt)
//             : null,
//         toCreatedAt: toCreatedAt != null
//             ? DateFormat('yyyy-MM-dd').format(toCreatedAt)
//             : null,
//       );

//       if (response.success && response.data != null) {
//         final vendorsData = response.data!['vendors'] as List;
//         final vendors = vendorsData.map((v) {
//           final vendorName =
//               v['vendorName'] ??
//               v['name'] ??
//               (v['firstName'] != null
//                   ? '${v['firstName']} ${v['lastName'] ?? ''}'
//                   : 'Unknown Vendor');
//           return Vendor(
//             id: v['_id'] ?? '',
//             name: vendorName,
//             status: v['status'] ?? 'Active',
//             totalAmount: (v['openingBalance'] ?? 0).toDouble(),
//             companyName: v['companyName'] ?? '',
//             phone: v['phone'] is Map ? (v['phone']['mobile'] ?? '') : '',
//           );
//         }).toList();
//         emit(VendorsLoaded(vendors));
//       } else {
//         emit(VendorError(response.message));
//       }
//     } catch (e) {
//       emit(VendorError(e.toString()));
//     }
//   }

//   void deleteVendor(String vendorId, String organizationId) async {
//     try {
//       final response = await AccountsService.deleteVendor(id: vendorId);
//       if (response.success) {
//         loadVendors(organizationId);
//         ToastHelper.showSuccess('Vendor deleted successfully');
//       } else {
//         ToastHelper.showError(response.message);
//       }
//     } catch (e) {
//       ToastHelper.showError(e.toString());
//     }
//   }
// }

// abstract class VendorState {}

// class LoadingVendors extends VendorState {}

// class VendorsLoaded extends VendorState {
//   final List<Vendor> vendors;
//   VendorsLoaded(this.vendors);
// }

// class VendorError extends VendorState {
//   final String message;
//   VendorError(this.message);
// }

// class Vendor {
//   final String id;
//   final String name;
//   final String companyName;
//   final String phone;
//   final String status;
//   final double totalAmount;
//   Vendor({
//     required this.id,
//     required this.name,
//     required this.status,
//     required this.totalAmount,
//     this.companyName = '',
//     this.phone = '',
//   });
// }

// // ── Page ───────────────────────────────────────────────────────────────────

// class VendorPage extends StatelessWidget {
//   final String organizationId;
//   const VendorPage({Key? key, required this.organizationId}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (_) => VendorBloc()..loadVendors(organizationId),
//       child: VendorView(organizationId: organizationId),
//     );
//   }
// }

// // ── View ───────────────────────────────────────────────────────────────────

// class VendorView extends StatefulWidget {
//   final String organizationId;
//   const VendorView({Key? key, required this.organizationId}) : super(key: key);

//   @override
//   State<VendorView> createState() => _VendorViewState();
// }

// class _VendorViewState extends State<VendorView> {
//   bool _filtersExpanded = false;
//   final _searchCtrl = TextEditingController();
//   DateTime? _fromCreatedAt;
//   DateTime? _toCreatedAt;

//   final List<String> _sortByOptions = [
//     'Created Date',
//     'First Name',
//     'Company Name',
//     'Email',
//   ];
//   String _selectedSortBy = 'Created Date';

//   final List<String> _sortOrderOptions = ['Descending', 'Ascending'];
//   String _selectedSortOrder = 'Descending';

//   int get _activeFilterCount {
//     int c = 0;
//     if (_searchCtrl.text.trim().isNotEmpty) c++;
//     if (_fromCreatedAt != null) c++;
//     if (_toCreatedAt != null) c++;
//     return c;
//   }

//   @override
//   void dispose() {
//     _searchCtrl.dispose();
//     super.dispose();
//   }

//   void _applyFilters() {
//     context.read<VendorBloc>().loadVendors(
//       widget.organizationId,
//       search: _searchCtrl.text.trim().isEmpty ? null : _searchCtrl.text.trim(),
//       fromCreatedAt: _fromCreatedAt,
//       toCreatedAt: _toCreatedAt,
//       sortBy: _selectedSortBy,
//       sortOrder: _selectedSortOrder,
//     );
//   }

//   void _resetFilters() {
//     setState(() {
//       _searchCtrl.clear();
//       _fromCreatedAt = _toCreatedAt = null;
//       _selectedSortBy = _sortByOptions.first;
//       _selectedSortOrder = _sortOrderOptions.first;
//     });
//     context.read<VendorBloc>().loadVendors(widget.organizationId);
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

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);
//     final isWide = MediaQuery.of(context).size.width >= 700;

//     return Scaffold(
//       backgroundColor: AppColors.bgMain,
//       appBar: _buildAppBar(r),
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
//                 Expanded(
//                   child: BlocBuilder<VendorBloc, VendorState>(
//                     builder: (ctx, state) => _buildContent(ctx, state, r),
//                   ),
//                 ),
//               ],
//             )
//           : Column(
//               children: [
//                 _buildFilterPanel(r, compact: true),
//                 Expanded(
//                   child: BlocBuilder<VendorBloc, VendorState>(
//                     builder: (ctx, state) => _buildContent(ctx, state, r),
//                   ),
//                 ),
//               ],
//             ),
//     );
//   }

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
//           'Vendors',
//           style: TextStyle(
//             fontSize: 17,
//             fontWeight: FontWeight.w700,
//             color: AppColors.textPrimary,
//           ),
//         ),
//         Text(
//           'Account · Vendors',
//           style: TextStyle(color: AppColors.textMuted, fontSize: 11),
//         ),
//       ],
//     ),
//     actions: [
//       Padding(
//         padding: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
//         child: GestureDetector(
//           onTap: () async {
//             final result = await Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (_) =>
//                     CreateVendorPage(organizationId: widget.organizationId),
//               ),
//             );
//             if (result == true) {
//               context.read<VendorBloc>().loadVendors(widget.organizationId);
//             }
//           },
//           child: Container(
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
//             decoration: BoxDecoration(
//               gradient: AppColors.gradient,
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: const Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Icon(Icons.add, color: Colors.white, size: 15),
//                 SizedBox(width: 4),
//                 Text(
//                   'Add Vendor',
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 12,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     ],
//   );

//   // ── Filter Panel ───────────────────────────────────────────────────────────

//   Widget _buildFilterPanel(ResponsiveHelper r, {required bool compact}) {
//     final body = Padding(
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           TextField(
//             controller: _searchCtrl,
//             style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
//             decoration: InputDecoration(
//               hintText: 'Search vendor name...',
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

//           _filterLabel('Created Date Range', r),
//           const SizedBox(height: 6),
//           Row(
//             children: [
//               Expanded(
//                 child: _dateChip('From', _fromCreatedAt, () async {
//                   final d = await _pickDate(_fromCreatedAt);
//                   if (d != null) setState(() => _fromCreatedAt = d);
//                 }, r),
//               ),
//               const SizedBox(width: 8),
//               Expanded(
//                 child: _dateChip('To', _toCreatedAt, () async {
//                   final d = await _pickDate(_toCreatedAt);
//                   if (d != null) setState(() => _toCreatedAt = d);
//                 }, r),
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),

//           Row(
//             children: [
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _filterLabel('Sort By', r),
//                     const SizedBox(height: 6),
//                     _dropdownFilter(
//                       _sortByOptions,
//                       _selectedSortBy,
//                       (v) => setState(
//                         () => _selectedSortBy = v ?? _sortByOptions.first,
//                       ),
//                       r,
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _filterLabel('Order', r),
//                     const SizedBox(height: 6),
//                     _dropdownFilter(
//                       _sortOrderOptions,
//                       _selectedSortOrder,
//                       (v) => setState(
//                         () => _selectedSortOrder = v ?? _sortOrderOptions.first,
//                       ),
//                       r,
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 14),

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
//                   onTap: _applyFilters,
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
//                 hasDate ? DateFormat('dd-MM-yyyy').format(date!) : label,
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

//   // ── Content ────────────────────────────────────────────────────────────────

//   Widget _buildContent(
//     BuildContext ctx,
//     VendorState state,
//     ResponsiveHelper r,
//   ) {
//     if (state is LoadingVendors) {
//       return const Center(
//         child: CircularProgressIndicator(color: AppColors.accentBlue),
//       );
//     }
//     if (state is VendorError) {
//       return Center(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             const Icon(
//               Icons.error_outline,
//               size: 48,
//               color: AppColors.textMuted,
//             ),
//             const SizedBox(height: 12),
//             Text(
//               state.message,
//               style: const TextStyle(color: AppColors.textMuted),
//             ),
//           ],
//         ),
//       );
//     }
//     if (state is VendorsLoaded) {
//       if (state.vendors.isEmpty) {
//         return Center(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               const Icon(
//                 Icons.store_outlined,
//                 size: 52,
//                 color: AppColors.textMuted,
//               ),
//               const SizedBox(height: 14),
//               const Text(
//                 'No Vendors Found',
//                 style: TextStyle(
//                   fontSize: 15,
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.textPrimary,
//                 ),
//               ),
//               const SizedBox(height: 6),
//               const Text(
//                 'Tap Add Vendor to get started',
//                 style: TextStyle(fontSize: 12, color: AppColors.textMuted),
//               ),
//             ],
//           ),
//         );
//       }
//       return RefreshIndicator(
//         color: AppColors.accentBlue,
//         onRefresh: () async =>
//             ctx.read<VendorBloc>().loadVendors(widget.organizationId),
//         child: ListView.separated(
//           padding: const EdgeInsets.all(16),
//           itemCount: state.vendors.length,
//           separatorBuilder: (_, __) => const SizedBox(height: 10),
//           itemBuilder: (_, i) => _buildVendorCard(ctx, state.vendors[i], i, r),
//         ),
//       );
//     }
//     return const SizedBox();
//   }

//   Widget _buildVendorCard(
//     BuildContext ctx,
//     Vendor vendor,
//     int i,
//     ResponsiveHelper r,
//   ) {
//     return GestureDetector(
//       onTap: () => Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => VendorDetailsPage(vendorId: vendor.id),
//         ),
//       ).then((_) => ctx.read<VendorBloc>().loadVendors(widget.organizationId)),
//       child: Container(
//         decoration: BoxDecoration(
//           color: AppColors.bgSurface,
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
//           boxShadow: [
//             BoxShadow(
//               color: AppColors.accentBlue.withOpacity(0.05),
//               blurRadius: 8,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: Column(
//           children: [
//             // Top
//             Padding(
//               padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
//               child: Row(
//                 children: [
//                   Container(
//                     width: 38,
//                     height: 38,
//                     decoration: BoxDecoration(
//                       color: AppColors.accentBlue.withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     child: Center(
//                       child: Text(
//                         vendor.name.isNotEmpty
//                             ? vendor.name[0].toUpperCase()
//                             : '?',
//                         style: const TextStyle(
//                           color: AppColors.accentBlue,
//                           fontWeight: FontWeight.w800,
//                           fontSize: 16,
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 10),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           vendor.name,
//                           style: const TextStyle(
//                             fontWeight: FontWeight.w700,
//                             fontSize: 14,
//                             color: AppColors.textPrimary,
//                           ),
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                         if (vendor.companyName.isNotEmpty)
//                           Text(
//                             vendor.companyName,
//                             style: const TextStyle(
//                               color: AppColors.textMuted,
//                               fontSize: 11,
//                             ),
//                             maxLines: 1,
//                             overflow: TextOverflow.ellipsis,
//                           ),
//                       ],
//                     ),
//                   ),
//                   _statusChip(vendor.status),
//                 ],
//               ),
//             ),
//             Container(height: 1, color: AppColors.bgItem),

//             // Info
//             Padding(
//               padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
//               child: Row(
//                 children: [
//                   _infoCol(
//                     Icons.phone_outlined,
//                     'Phone',
//                     vendor.phone.isEmpty ? 'N/A' : vendor.phone,
//                     r,
//                   ),
//                   _infoCol(
//                     Icons.account_balance_wallet_outlined,
//                     'Opening Bal',
//                     '₹${vendor.totalAmount.toStringAsFixed(2)}',
//                     r,
//                   ),
//                 ],
//               ),
//             ),
//             Container(height: 1, color: AppColors.bgItem),

//             // Actions
//             Padding(
//               padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
//               child: Row(
//                 children: [
//                   const Text(
//                     'View Details',
//                     style: TextStyle(
//                       fontSize: 12,
//                       fontWeight: FontWeight.w600,
//                       color: AppColors.textSecond,
//                     ),
//                   ),
//                   const Spacer(),
//                   GestureDetector(
//                     onTap: () => _confirmDelete(ctx, vendor),
//                     child: Container(
//                       width: 30,
//                       height: 30,
//                       decoration: BoxDecoration(
//                         color: Colors.red.withOpacity(0.1),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: const Icon(
//                         Icons.delete_outline,
//                         color: Colors.red,
//                         size: 15,
//                       ),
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

//   Widget _statusChip(String status) {
//     final isActive = status.toLowerCase() == 'active';
//     final color = isActive ? Colors.green : Colors.grey;
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(color: color.withOpacity(0.4)),
//       ),
//       child: Text(
//         status,
//         style: TextStyle(
//           fontSize: 10,
//           color: color,
//           fontWeight: FontWeight.w600,
//         ),
//       ),
//     );
//   }

//   Widget _infoCol(
//     IconData icon,
//     String label,
//     String value,
//     ResponsiveHelper r,
//   ) {
//     return Expanded(
//       child: Row(
//         children: [
//           Icon(icon, size: 11, color: AppColors.textMuted),
//           const SizedBox(width: 4),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   label,
//                   style: const TextStyle(
//                     fontSize: 9,
//                     color: AppColors.textMuted,
//                   ),
//                 ),
//                 Text(
//                   value,
//                   style: const TextStyle(
//                     fontSize: 11,
//                     color: AppColors.textSecond,
//                     fontWeight: FontWeight.w600,
//                   ),
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _confirmDelete(BuildContext ctx, Vendor vendor) async {
//     final ok = await showDialog<bool>(
//       context: context,
//       builder: (dlgCtx) => Dialog(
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
//                 'Delete Vendor?',
//                 style: TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.textPrimary,
//                 ),
//               ),
//               const SizedBox(height: 8),
//               const Text(
//                 'Are you sure you want to delete this vendor?',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(fontSize: 13, color: AppColors.textSecond),
//               ),
//               const SizedBox(height: 24),
//               Row(
//                 children: [
//                   Expanded(
//                     child: OutlinedButton(
//                       onPressed: () => Navigator.pop(dlgCtx, false),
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
//                       onPressed: () => Navigator.pop(dlgCtx, true),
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
//       ctx.read<VendorBloc>().deleteVendor(vendor.id, widget.organizationId);
//     }
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import '../../../services/accounting/accounts_service.dart';
import '../../../utils/toast_helper.dart';
import 'createVendorPage.dart';
import 'vendorDetailsPage.dart';

// ── Bloc ───────────────────────────────────────────────────────────────────

class VendorBloc extends Cubit<VendorState> {
  VendorBloc() : super(LoadingVendors());

  void loadVendors(
    String organizationId, {
    String? search,
    DateTime? fromCreatedAt,
    DateTime? toCreatedAt,
    String? sortBy,
    String? sortOrder,
  }) async {
    try {
      emit(LoadingVendors());
      final response = await AccountsService.getAllVendors(
        organizationId: organizationId,
        search: search,
        sortBy: sortBy?.toLowerCase().replaceAll(' ', ''),
        sortOrder: sortOrder?.toLowerCase(),
        fromCreatedAt: fromCreatedAt != null
            ? DateFormat('yyyy-MM-dd').format(fromCreatedAt)
            : null,
        toCreatedAt: toCreatedAt != null
            ? DateFormat('yyyy-MM-dd').format(toCreatedAt)
            : null,
      );

      if (response.success && response.data != null) {
        final rawList = response.data!['vendors'];
        final vendorsData = rawList is List ? rawList : [];

        final vendors = <Vendor>[];
        for (final raw in vendorsData) {
          try {
            final v = raw is Map ? raw : <String, dynamic>{};

            String vendorName = '';
            for (final key in ['vendorName', 'name']) {
              final val = v[key];
              if (val != null && val.toString().trim().isNotEmpty) {
                vendorName = val.toString().trim();
                break;
              }
            }
            if (vendorName.isEmpty) {
              final first = (v['firstName'] ?? '').toString().trim();
              final last = (v['lastName'] ?? '').toString().trim();
              vendorName = [first, last].where((s) => s.isNotEmpty).join(' ');
            }
            if (vendorName.isEmpty) vendorName = 'Unknown Vendor';

            String phone = '';
            final rawPhone = v['phone'];
            if (rawPhone is Map) {
              phone = (rawPhone['mobile'] ?? rawPhone['work'] ?? '').toString();
            } else if (rawPhone != null) {
              final s = rawPhone.toString();
              if (!s.startsWith('{')) phone = s;
            }
            if (phone.isEmpty) {
              phone = (v['contactNo'] ?? v['mobile'] ?? '').toString();
            }

            vendors.add(
              Vendor(
                id: (v['_id'] ?? '').toString(),
                name: vendorName,
                companyName: (v['companyName'] ?? '').toString(),
                phone: phone,
                createdAt: (v['createdAt'] ?? '').toString(),
              ),
            );
          } catch (_) {
            // skip malformed vendor entry
          }
        }

        emit(VendorsLoaded(vendors));
      } else {
        emit(VendorError(response.message));
      }
    } catch (e) {
      emit(VendorError(e.toString()));
    }
  }

  void deleteVendor(String vendorId, String organizationId) async {
    try {
      final response = await AccountsService.deleteVendor(id: vendorId);
      if (response.success) {
        loadVendors(organizationId);
        ToastHelper.showSuccess('Vendor deleted successfully');
      } else {
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      ToastHelper.showError(e.toString());
    }
  }
}

abstract class VendorState {}

class LoadingVendors extends VendorState {}

class VendorsLoaded extends VendorState {
  final List<Vendor> vendors;
  VendorsLoaded(this.vendors);
}

class VendorError extends VendorState {
  final String message;
  VendorError(this.message);
}

class Vendor {
  final String id;
  final String name;
  final String companyName;
  final String phone;
  final String createdAt;

  Vendor({
    required this.id,
    required this.name,
    this.companyName = '',
    this.phone = '',
    this.createdAt = '',
  });
}

// ── Page ───────────────────────────────────────────────────────────────────

class VendorPage extends StatelessWidget {
  final String organizationId;
  const VendorPage({Key? key, required this.organizationId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => VendorBloc()..loadVendors(organizationId),
      child: VendorView(organizationId: organizationId),
    );
  }
}

// ── View ───────────────────────────────────────────────────────────────────

class VendorView extends StatefulWidget {
  final String organizationId;
  const VendorView({Key? key, required this.organizationId}) : super(key: key);

  @override
  State<VendorView> createState() => _VendorViewState();
}

class _VendorViewState extends State<VendorView> {
  bool _filtersExpanded = false;
  final _searchCtrl = TextEditingController();
  DateTime? _fromCreatedAt;
  DateTime? _toCreatedAt;

  final List<String> _sortByOptions = [
    'Created Date',
    'First Name',
    'Company Name',
    'Email',
  ];
  String _selectedSortBy = 'Created Date';

  final List<String> _sortOrderOptions = ['Descending', 'Ascending'];
  String _selectedSortOrder = 'Descending';

  int get _activeFilterCount {
    int c = 0;
    if (_searchCtrl.text.trim().isNotEmpty) c++;
    if (_fromCreatedAt != null) c++;
    if (_toCreatedAt != null) c++;
    return c;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _applyFilters() {
    context.read<VendorBloc>().loadVendors(
      widget.organizationId,
      search: _searchCtrl.text.trim().isEmpty ? null : _searchCtrl.text.trim(),
      fromCreatedAt: _fromCreatedAt,
      toCreatedAt: _toCreatedAt,
      sortBy: _selectedSortBy,
      sortOrder: _selectedSortOrder,
    );
  }

  void _resetFilters() {
    setState(() {
      _searchCtrl.clear();
      _fromCreatedAt = _toCreatedAt = null;
      _selectedSortBy = _sortByOptions.first;
      _selectedSortOrder = _sortOrderOptions.first;
    });
    context.read<VendorBloc>().loadVendors(widget.organizationId);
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

  String _formatCreatedAt(String raw) {
    if (raw.isEmpty) return 'N/A';
    try {
      final dt = DateTime.parse(raw).toLocal();
      return DateFormat('dd MMM yyyy').format(dt);
    } catch (_) {
      return 'N/A';
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    final isWide = MediaQuery.of(context).size.width >= 700;

    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: _buildAppBar(r),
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
                Expanded(
                  child: BlocBuilder<VendorBloc, VendorState>(
                    builder: (ctx, state) => _buildContent(ctx, state, r),
                  ),
                ),
              ],
            )
          : Column(
              children: [
                _buildFilterPanel(r, compact: true),
                Expanded(
                  child: BlocBuilder<VendorBloc, VendorState>(
                    builder: (ctx, state) => _buildContent(ctx, state, r),
                  ),
                ),
              ],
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
          'Vendors',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          'Account · Vendors',
          style: TextStyle(color: AppColors.textMuted, fontSize: 11),
        ),
      ],
    ),
    actions: [
      Padding(
        padding: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
        child: GestureDetector(
          onTap: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    CreateVendorPage(organizationId: widget.organizationId),
              ),
            );
            if (result == true) {
              context.read<VendorBloc>().loadVendors(widget.organizationId);
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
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
                  'Add Vendor',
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
  );

  // ── Filter Panel ───────────────────────────────────────────────────────────

  Widget _buildFilterPanel(ResponsiveHelper r, {required bool compact}) {
    final body = Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _searchCtrl,
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Search vendor name...',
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
                    _dropdownFilter(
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
                  onTap: _applyFilters,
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

  // ── Content ────────────────────────────────────────────────────────────────

  Widget _buildContent(
    BuildContext ctx,
    VendorState state,
    ResponsiveHelper r,
  ) {
    if (state is LoadingVendors) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.accentBlue),
      );
    }
    if (state is VendorError) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 48,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: 12),
            Text(
              state.message,
              style: const TextStyle(color: AppColors.textMuted),
            ),
          ],
        ),
      );
    }
    if (state is VendorsLoaded) {
      if (state.vendors.isEmpty) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.store_outlined,
                size: 52,
                color: AppColors.textMuted,
              ),
              const SizedBox(height: 14),
              const Text(
                'No Vendors Found',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Tap Add Vendor to get started',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ],
          ),
        );
      }
      return RefreshIndicator(
        color: AppColors.accentBlue,
        onRefresh: () async =>
            ctx.read<VendorBloc>().loadVendors(widget.organizationId),
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: state.vendors.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (_, i) => _buildVendorCard(ctx, state.vendors[i], i, r),
        ),
      );
    }
    return const SizedBox();
  }

  Widget _buildVendorCard(
    BuildContext ctx,
    Vendor vendor,
    int i,
    ResponsiveHelper r,
  ) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VendorDetailsPage(vendorId: vendor.id),
        ),
      ).then((_) => ctx.read<VendorBloc>().loadVendors(widget.organizationId)),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.bgSurface,
          borderRadius: BorderRadius.circular(16),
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
            // Top — name + company (no status chip)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.accentBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        vendor.name.isNotEmpty
                            ? vendor.name[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          color: AppColors.accentBlue,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          vendor.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (vendor.companyName.isNotEmpty)
                          Text(
                            vendor.companyName,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 11,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(height: 1, color: AppColors.bgItem),

            // Info row — phone + created date
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              child: Row(
                children: [
                  _infoCol(
                    Icons.phone_outlined,
                    'Phone',
                    vendor.phone.isEmpty ? 'N/A' : vendor.phone,
                    r,
                  ),
                  _infoCol(
                    Icons.calendar_today_outlined,
                    'Created',
                    _formatCreatedAt(vendor.createdAt),
                    r,
                  ),
                ],
              ),
            ),
            Container(height: 1, color: AppColors.bgItem),

            // Actions
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
              child: Row(
                children: [
                  const Text(
                    'View Details',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecond,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => _confirmDelete(ctx, vendor),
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

  Future<void> _confirmDelete(BuildContext ctx, Vendor vendor) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dlgCtx) => Dialog(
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
                'Delete Vendor?',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Are you sure you want to delete this vendor?',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.textSecond),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(dlgCtx, false),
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
                      onPressed: () => Navigator.pop(dlgCtx, true),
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
      ctx.read<VendorBloc>().deleteVendor(vendor.id, widget.organizationId);
    }
  }
}
