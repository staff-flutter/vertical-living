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

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../services/accounting/accounts_service.dart';
import '../../../utiils/responsive_helper.dart';
import '../../../utiils/toast_helper.dart';
import 'createVendorPage.dart';
import 'vendorDetailsPage.dart';

class VendorBloc extends Cubit<VendorState> {
  VendorBloc() : super(LoadingVendors());

  void loadVendors(String organizationId, {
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
        fromCreatedAt: fromCreatedAt != null ? DateFormat('yyyy-MM-dd').format(fromCreatedAt) : null,
        toCreatedAt: toCreatedAt != null ? DateFormat('yyyy-MM-dd').format(toCreatedAt) : null,
      );

      if (response.success && response.data != null) {
        final vendorsData = response.data!['vendors'] as List;

        final vendors = vendorsData.map((v) {
          final vendorName = v['name'] ?? (v['firstName'] != null ? '${v['firstName']} ${v['lastName'] ?? ''}' : 'Unknown Vendor');
          return Vendor(
            id: v['_id'] ?? '',
            name: vendorName,
            status: v['status'] ?? 'Active',
            totalAmount: (v['openingBalance'] ?? 0).toDouble(), // Mapped to openingBalance based on response
            dueDate: v['dueDate'] != null ? DateTime.parse(v['dueDate']) : null,
            companyName: v['companyName'] ?? '',
            phone: v['phone'] is Map ? (v['phone']['mobile'] ?? '') : '',
          );
        }).toList();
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
  final String status;
  final double totalAmount;
  final DateTime? dueDate;
  Vendor({
    required this.id,
    required this.name,
    required this.status,
    required this.totalAmount,
    this.dueDate,
    this.companyName = '',
    this.phone = '',
  });
}

class VendorPage extends StatelessWidget {
  final String organizationId;
  const VendorPage({Key? key, required this.organizationId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => VendorBloc()..loadVendors(organizationId),
      child: VendorView(organizationId: organizationId),
    );
  }
}

class VendorView extends StatefulWidget {
  final String organizationId;
  const VendorView({Key? key, required this.organizationId}) : super(key: key);

  @override
  State<VendorView> createState() => _VendorViewState();
}

class _VendorViewState extends State<VendorView> {
  String selectedStatus = 'All';

  final TextEditingController _searchCtrl = TextEditingController();

  DateTime? _fromCreatedAt;
  DateTime? _toCreatedAt;

  final List<String> _sortByOptions = ['Created Date', 'First Name', 'Company Name', 'Email'];
  String _selectedSortBy = 'Created Date';

  final List<String> _sortOrderOptions = ['Descending', 'Ascending'];
  String _selectedSortOrder = 'Descending';

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _navigateToVendorDetails(String vendorId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VendorDetailsPage(vendorId: vendorId),
      ),
    ).then((_) {
      context.read<VendorBloc>().loadVendors(widget.organizationId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Row(
          children: [
            Icon(Icons.store, color: Color(0xFF2563EB)),
            SizedBox(width: 12),
            Text(
              'Vendors',
              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1F2937)),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => CreateVendorPage(organizationId: widget.organizationId))
                ).then((value) {
                  if (value == true) {
                    context.read<VendorBloc>().loadVendors(widget.organizationId);
                  }
                });
              },
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Vendor'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Filters
           _buildFilters(context,true),

            // Content
            Expanded(
              child: BlocBuilder<VendorBloc, VendorState>(
                builder: (context, state) {
                  if (state is LoadingVendors) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is VendorError) {
                    return Center(child: Text(state.message));
                  } else if (state is VendorsLoaded) {
                    if (state.vendors.isEmpty) {
                      return const Center(child: Text("No vendors found."));
                    }
                    return _buildVendorGrid(context, state.vendors);
                  }
                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildFilters(BuildContext ctx, bool compact) {
    final inputDecoration = InputDecoration(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    );

    final filters = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!compact) ...[
          const Text('Filters', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 12),
        ],

        // Search Field
        TextFormField(
          controller: _searchCtrl,
          decoration: inputDecoration.copyWith(hintText: ' vendor name...'),
        ),
        const SizedBox(height: 12),

        // Date Pickers
        _dateFilterRow("From Created", _fromCreatedAt, (d) => setState(() => _fromCreatedAt = d)),
        const SizedBox(height: 8),
        _dateFilterRow("To Created", _toCreatedAt, (d) => setState(() => _toCreatedAt = d)),
        const SizedBox(height: 12),

        // Sort Options
        const Text('Sort By', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: _selectedSortBy,
          items: _sortByOptions.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
          onChanged: (v) => setState(() => _selectedSortBy = v ?? _sortByOptions.first),
          decoration: inputDecoration,
        ),

        const SizedBox(height: 12),

        // Sort Order
        const Text('Sort Order', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: _selectedSortOrder,
          items: _sortOrderOptions.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
          onChanged: (v) => setState(() => _selectedSortOrder = v ?? _sortOrderOptions.first),
          decoration: inputDecoration,
        ),

        const SizedBox(height: 20),

        // Action Buttons
        Row(children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () {
                setState(() {
                  _searchCtrl.clear();
                  _fromCreatedAt = _toCreatedAt  = null;
                  _selectedSortBy = _sortByOptions.first;
                  _selectedSortOrder = _sortOrderOptions.first;
                });
                context.read<VendorBloc>().loadVendors(
                  widget.organizationId,
                  search: null,
                );
              },
              child: const Text('Reset'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                context.read<VendorBloc>().loadVendors(
                  widget.organizationId,
                  search: _searchCtrl.text.isEmpty ? null : _searchCtrl.text,
                  fromCreatedAt: _fromCreatedAt,
                  toCreatedAt: _toCreatedAt,
                  sortBy: _selectedSortBy,
                  sortOrder: _selectedSortOrder,
                );
              },
              child: const Text('Apply'),
            ),
          ),
        ]),
      ],
    );

    if (compact) {
      return ExpansionTile(
        title: const Text('Filters', style: TextStyle(fontWeight: FontWeight.bold)),
        children: [Padding(padding: const EdgeInsets.all(12), child: filters)],
      );
    } else {
      return Padding(padding: const EdgeInsets.all(12), child: filters);
    }
  }
  Future<DateTime?> _pickDate(BuildContext ctx, DateTime? initial) async {
    final d = await showDatePicker(
      context: ctx,
      initialDate: initial ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    return d;
  }
  Widget _dateFilterRow(String label, DateTime? date, Function(DateTime) onSelect) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 4),
        InkWell(
          onTap: () async {
            final d = await _pickDate(context, date);
            if (d != null) onSelect(d);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(6)
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(date != null ? DateFormat('dd-MM-yyyy').format(date) : "dd-mm-yyyy"),
                const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVendorGrid(BuildContext context, List<Vendor> vendors) {
    final width = MediaQuery.of(context).size.width;
    int crossAxisCount = width > 1100 ? 3 : (width > 700 ? 2 : 1);
    double childAspectRatio = width > 1100 ? 1.8 : (width > 700 ? 1.6 : 2.2);

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: childAspectRatio,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: vendors.length,
      itemBuilder: (context, index) {
        final vendor = vendors[index];
        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: InkWell(
            onTap: () => _navigateToVendorDetails(vendor.id),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 16,
                              backgroundColor: Colors.blue.shade50,
                              child: Text(
                                vendor.name.isNotEmpty ? vendor.name[0].toUpperCase() : '?',
                                style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    vendor.name,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  if (vendor.companyName.isNotEmpty)
                                    Text(
                                      vendor.companyName,
                                      style: TextStyle(color: Colors.grey[600], fontSize: 10),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                ],
                              ),
                            ),
                            _buildStatusChip(vendor.status),
                          ],
                        ),
                        const Divider(height: 12),
                        _buildInfoRow(Icons.phone, vendor.phone.isEmpty ? 'N/A' : vendor.phone),
                        const SizedBox(height: 2),
                        _buildInfoRow(Icons.account_balance_wallet, '₹ ${vendor.totalAmount.toStringAsFixed(2)}'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton.icon(
                        onPressed: () => _navigateToVendorDetails(vendor.id),
                        icon: const Icon(Icons.visibility, size: 12),
                        label: const Text("View", style: TextStyle(fontSize: 11)),
                        style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4)),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red, size: 16),
                        onPressed: () => context.read<VendorBloc>().deleteVendor(vendor.id, widget.organizationId),
                        padding: const EdgeInsets.all(4),
                        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 12, color: Colors.grey),
        const SizedBox(width: 6),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 11, color: Colors.black87))),
      ],
    );
  }

  Widget _buildStatusChip(String status) {
    Color color = status.toLowerCase() == 'active' ? Colors.green : Colors.grey;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        status,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}