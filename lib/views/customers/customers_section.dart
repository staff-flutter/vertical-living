// import 'package:flutter/material.dart';

// import 'package:vertical_living/models/accounting/customer.dart';
// import 'package:vertical_living/views/customers/add_customer_page.dart';
// import 'package:vertical_living/views/customers/customer_details_page.dart';

// import '../../services/accounting/customers/customer_section_apis.dart';
// import '../../services/core/api_service_auth.dart';

// class CustomersSection extends StatefulWidget {
//   final String organizationId;

//   const CustomersSection({Key? key, required this.organizationId}) : super(key: key);

//   @override
//   _CustomersSectionState createState() => _CustomersSectionState();
// }

// class _CustomersSectionState extends State<CustomersSection> {
//   late Future<Map<String, dynamic>> _customersFuture;
//   final CustomerSectionApiService _customerApi =CustomerSectionApiService();
//   bool _showFilters = false;

//   // Filter variables
//   final _searchController = TextEditingController();
//   DateTime? _fromDate;
//   DateTime? _toDate;
//   String _sortBy = 'createdAt';
//   String _sortOrder = 'desc';

//   @override
//   void initState() {
//     super.initState();
//     _loadCustomers();
//   }

//   void _loadCustomers() {
//     setState(() {
//       final queryParams = {
//         'organizationId': widget.organizationId,
//         'sortBy': _sortBy,
//         'sortOrder': _sortOrder,
//       };

//       if (_searchController.text.isNotEmpty) {
//         queryParams['search'] = _searchController.text;
//       }

//       if (_fromDate != null) {
//         queryParams['fromDate'] = _fromDate!.toIso8601String();
//       }

//       if (_toDate != null) {
//         queryParams['toDate'] = _toDate!.toIso8601String();
//       }

//       _customersFuture = CustomerSectionApiService.getAllCustomers(queryParams)
//         .then((response) {
//           final data = response.data;
//           if (data is List) {
//             return {'data': data};
//           } else if (data is Map<String, dynamic>) {
//             return data;
//           } else {
//             return {'data': []};
//           }
//         });
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Colors.white,
//         elevation: 1,
//         title: const Text('Customer Accounts', style: TextStyle(color: Color(0xFF1F2937), fontWeight: FontWeight.w700)),
//         actions: [
//           IconButton(
//             icon: Icon(_showFilters ? Icons.filter_list_off : Icons.filter_list),
//             onPressed: () => setState(() => _showFilters = !_showFilters),
//           ),
//           IconButton(
//             icon: const Icon(Icons.add),
//             onPressed: () async {
//               final result = await Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (context) => AddCustomerPage(organizationId: widget.organizationId),
//                 ),
//               );
//               if (result == true) {
//                 _loadCustomers();
//               }
//             },
//           ),
//         ],
//       ),
//       body: Column(
//         children: [
//           // Filter toggle button
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.all(16.0),
//             child: ElevatedButton.icon(
//               onPressed: () => setState(() => _showFilters = !_showFilters),
//               icon: Icon(_showFilters ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down),
//               label: Text(_showFilters ? 'Hide Filters' : 'Show Filters'),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFF2563EB),
//                 foregroundColor: Colors.white,
//               ),
//             ),
//           ),
//           // Collapsible filter section
//           if (_showFilters)
//             Container(
//               width: double.infinity,
//               child: _buildFilters(),
//             ),
//           // Customer list
//           Expanded(
//             child: FutureBuilder<Map<String, dynamic>>(
//               future: _customersFuture,
//               builder: (context, snapshot) {
//                     if (snapshot.connectionState == ConnectionState.waiting) {
//                       return const Center(child: CircularProgressIndicator());
//                     } else if (snapshot.hasError) {
//                       return Center(child: Text('Error: ${snapshot.error}'));
//                     } else if (!snapshot.hasData || (snapshot.data!['data'] as List).isEmpty) {
//                       return Center(
//                         child: Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Icon(Icons.people_outline, size: 64, color: Colors.grey.shade400),
//                             const SizedBox(height: 16),
//                             const Text('No Customers Found', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
//                             const SizedBox(height: 8),
//                             const Text('Add your first customer to get started', style: TextStyle(color: Color(0xFF6B7280))),
//                           ],
//                         ),
//                       );
//                     } else {
//                       final customers = (snapshot.data!['data'] as List)
//                           .map((customerData) => Customer.fromJson(customerData))
//                           .toList();
//                       return ListView.builder(
//                         padding: const EdgeInsets.all(16),
//                         itemCount: customers.length,
//                         itemBuilder: (context, index) {
//                           final customer = customers[index];
//                           return Container(
//                             margin: const EdgeInsets.only(bottom: 12),
//                             decoration: BoxDecoration(
//                               color: Colors.white,
//                               borderRadius: BorderRadius.circular(12),
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: Colors.black.withOpacity(0.05),
//                                   blurRadius: 4,
//                                   offset: const Offset(0, 2),
//                                 ),
//                               ],
//                             ),
//                             child: ListTile(
//                               contentPadding: const EdgeInsets.all(16),
//                               leading: CircleAvatar(
//                                 backgroundColor: const Color(0xFF2563EB),
//                                 child: Text(
//                                   customer.firstName.isNotEmpty ? customer.firstName[0].toUpperCase() : 'C',
//                                   style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
//                                 ),
//                               ),
//                               title: Text(
//                                 customer.firstName,
//                                 style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
//                               ),
//                               subtitle: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   const SizedBox(height: 4),
//                                   if (customer.companyName.isNotEmpty)
//                                     Text(
//                                       customer.companyName,
//                                       style: const TextStyle(color: Color(0xFF6B7280), fontSize: 14),
//                                     ),
//                                   if (customer.email.isNotEmpty)
//                                     Text(
//                                       customer.email,
//                                       style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12),
//                                     ),
//                                   if (customer.phone.mobile.isNotEmpty)
//                                     Text(
//                                       customer.phone.mobile,
//                                       style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12),
//                                     ),
//                                 ],
//                               ),
//                               trailing: PopupMenuButton(
//                                 icon: const Icon(Icons.more_vert),
//                                 itemBuilder: (context) => [
//                                   const PopupMenuItem(
//                                     value: 'edit',
//                                     child: Row(
//                                       children: [
//                                         Icon(Icons.edit, size: 16),
//                                         SizedBox(width: 8),
//                                         Text('Edit'),
//                                       ],
//                                     ),
//                                   ),
//                                   const PopupMenuItem(
//                                     value: 'delete',
//                                     child: Row(
//                                       children: [
//                                         Icon(Icons.delete, size: 16, color: Colors.red),
//                                         SizedBox(width: 8),
//                                         Text('Delete', style: TextStyle(color: Colors.red)),
//                                       ],
//                                     ),
//                                   ),
//                                 ],
//                                 onSelected: (value) async {
//                                   if (value == 'edit') {
//                                     final result = await Navigator.push(
//                                       context,
//                                       MaterialPageRoute(
//                                         builder: (context) => CustomerDetailsPage(customerId: customer.id),
//                                       ),
//                                     );
//                                     if (result == true) {
//                                       _loadCustomers();
//                                     }
//                                   } else if (value == 'delete') {
//                                     _showDeleteConfirmation(customer);
//                                   }
//                                 },
//                               ),
//                               onTap: () async {
//                                 final result = await Navigator.push(
//                                   context,
//                                   MaterialPageRoute(
//                                     builder: (context) => CustomerDetailsPage(customerId: customer.id),
//                                   ),
//                                 );
//                                 if (result == true) {
//                                   _loadCustomers();
//                                 }
//                               },
//                             ),
//                           );
//                         },
//                       );
//                     }
//                   },
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   void _showDeleteConfirmation(Customer customer) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Delete Customer'),
//         content: Text('Are you sure you want to delete ${customer.firstName}?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               Navigator.pop(context);
//               await CustomerSectionApiService.deleteCustomer(customer.id);
//               _loadCustomers();
//             },
//             style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//             child: const Text('Delete', style: TextStyle(color: Colors.white)),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildFilters() {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 4,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       padding: const EdgeInsets.all(16.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               const Icon(Icons.filter_list, color: Color(0xFF2563EB)),
//               const SizedBox(width: 8),
//               const Text('Filters', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1F2937))),
//             ],
//           ),
//           const SizedBox(height: 20),

//           // Responsive grid layout
//           LayoutBuilder(
//             builder: (context, constraints) {
//               int crossAxisCount = constraints.maxWidth > 1200 ? 6 : constraints.maxWidth > 800 ? 4 : 2;
//               return GridView.count(
//                 shrinkWrap: true,
//                 physics: const NeverScrollableScrollPhysics(),
//                 crossAxisCount: crossAxisCount,
//                 childAspectRatio: 3,
//                 crossAxisSpacing: 16,
//                 mainAxisSpacing: 16,
//                 children: [
//                   // Search
//                   TextField(
//                     controller: _searchController,
//                     decoration: InputDecoration(
//                       labelText: 'Search customers',
//                       prefixIcon: const Icon(Icons.search),
//                       border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//                       contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//                     ),
//                   ),

//                   // From Date
//                   InkWell(
//                     onTap: () async {
//                       final date = await showDatePicker(
//                         context: context,
//                         initialDate: _fromDate ?? DateTime.now().subtract(const Duration(days: 30)),
//                         firstDate: DateTime(2020),
//                         lastDate: DateTime.now(),
//                       );
//                       if (date != null) {
//                         setState(() => _fromDate = date);
//                       }
//                     },
//                     child: Container(
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         border: Border.all(color: Colors.grey.shade400),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: Row(
//                         children: [
//                           const Icon(Icons.calendar_today, size: 20),
//                           const SizedBox(width: 8),
//                           Expanded(
//                             child: Text(
//                               _fromDate != null ? 'From: ${_fromDate!.day}/${_fromDate!.month}/${_fromDate!.year}' : 'From Date',
//                               style: TextStyle(color: _fromDate != null ? Colors.black : Colors.grey.shade600),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),

//                   // To Date
//                   InkWell(
//                     onTap: () async {
//                       final date = await showDatePicker(
//                         context: context,
//                         initialDate: _toDate ?? DateTime.now(),
//                         firstDate: DateTime(2020),
//                         lastDate: DateTime.now(),
//                       );
//                       if (date != null) {
//                         setState(() => _toDate = date);
//                       }
//                     },
//                     child: Container(
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         border: Border.all(color: Colors.grey.shade400),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: Row(
//                         children: [
//                           const Icon(Icons.calendar_today, size: 20),
//                           const SizedBox(width: 8),
//                           Expanded(
//                             child: Text(
//                               _toDate != null ? 'To: ${_toDate!.day}/${_toDate!.month}/${_toDate!.year}' : 'To Date',
//                               style: TextStyle(color: _toDate != null ? Colors.black : Colors.grey.shade600),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),

//                   // Sort By Dropdown
//                   DropdownButtonFormField<String>(
//                     value: _sortBy,
//                     decoration: InputDecoration(
//                       labelText: 'Sort By',
//                       border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//                       contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//                     ),
//                     items: const [
//                       DropdownMenuItem(value: 'createdAt', child: Text('Created Date')),
//                       DropdownMenuItem(value: 'firstName', child: Text('First Name')),
//                       DropdownMenuItem(value: 'email', child: Text('Email')),
//                       DropdownMenuItem(value: 'companyName', child: Text('Company Name')),
//                     ],
//                     onChanged: (value) => setState(() => _sortBy = value!),
//                     isExpanded: true,
//                   ),

//                   // Sort Order Dropdown
//                   DropdownButtonFormField<String>(
//                     value: _sortOrder,
//                     decoration: InputDecoration(
//                       labelText: 'Sort Order',
//                       border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//                       contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//                     ),
//                     items: const [
//                       DropdownMenuItem(value: 'desc', child: Text('Descending')),
//                       DropdownMenuItem(value: 'asc', child: Text('Ascending')),
//                     ],
//                     onChanged: (value) => setState(() => _sortOrder = value!),
//                     isExpanded: true,
//                   ),
//                 ],
//               );
//             },
//           ),
//           const SizedBox(height: 20),

//           // Action buttons
//           Row(
//             children: [
//               Expanded(
//                 child: ElevatedButton.icon(
//                   onPressed: _applyFilters,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xFF2563EB),
//                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                     padding: const EdgeInsets.symmetric(vertical: 12),
//                   ),
//                   icon: const Icon(Icons.search, color: Colors.white),
//                   label: const Text('Apply Filters', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
//                 ),
//               ),
//               const SizedBox(width: 16),
//               Expanded(
//                 child: OutlinedButton.icon(
//                   onPressed: _clearFilters,
//                   style: OutlinedButton.styleFrom(
//                     side: const BorderSide(color: Color(0xFF6B7280)),
//                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                     padding: const EdgeInsets.symmetric(vertical: 12),
//                   ),
//                   icon: const Icon(Icons.clear, color: Color(0xFF6B7280)),
//                   label: const Text('Clear Filters', style: TextStyle(color: Color(0xFF6B7280), fontWeight: FontWeight.w600)),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   void _applyFilters() {
//     // Apply filters and reload customers
//     _loadCustomers();
//   }

//   void _clearFilters() {
//     setState(() {
//       _searchController.clear();
//       _fromDate = null;
//       _toDate = null;
//       _sortBy = 'createdAt';
//       _sortOrder = 'desc';
//     });
//     _loadCustomers();
//   }
// }
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/models/accounting/customer.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/views/customers/add_customer_page.dart';
import 'package:vertical_living/views/customers/customer_details_page.dart';
import '../../services/accounting/customers/customer_section_apis.dart';

class CustomersSection extends StatefulWidget {
  final String organizationId;
  const CustomersSection({Key? key, required this.organizationId})
    : super(key: key);

  @override
  _CustomersSectionState createState() => _CustomersSectionState();
}

class _CustomersSectionState extends State<CustomersSection> {
  late Future<Map<String, dynamic>> _customersFuture;
  bool _filtersExpanded = false;

  final _searchController = TextEditingController();
  DateTime? _fromDate;
  DateTime? _toDate;
  String _sortBy = 'createdAt';
  String _sortOrder = 'desc';

  final List<String> _sortByOptions = [
    'createdAt',
    'firstName',
    'email',
    'companyName',
  ];
  final List<String> _sortByLabels = [
    'Created Date',
    'First Name',
    'Email',
    'Company Name',
  ];
  final List<String> _sortOrderOptions = ['desc', 'asc'];
  final List<String> _sortOrderLabels = ['Descending', 'Ascending'];

  @override
  void initState() {
    super.initState();
    _loadCustomers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadCustomers() {
    setState(() {
      final params = <String, dynamic>{
        'organizationId': widget.organizationId,
        'sortBy': _sortBy,
        'sortOrder': _sortOrder,
        if (_searchController.text.trim().isNotEmpty)
          'search': _searchController.text.trim(),
        if (_fromDate != null) 'fromDate': _fromDate!.toIso8601String(),
        if (_toDate != null) 'toDate': _toDate!.toIso8601String(),
      };
      _customersFuture = CustomerSectionApiService.getAllCustomers(params).then(
        (response) {
          final data = response.data;
          if (data is List) return {'data': data};
          if (data is Map<String, dynamic>) return data;
          return {'data': []};
        },
      );
    });
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _fromDate = null;
      _toDate = null;
      _sortBy = 'createdAt';
      _sortOrder = 'desc';
    });
    _loadCustomers();
  }

  bool get _hasActiveFilters =>
      _searchController.text.trim().isNotEmpty ||
      _fromDate != null ||
      _toDate != null ||
      _sortBy != 'createdAt' ||
      _sortOrder != 'desc';

  Future<DateTime?> _pickDate(DateTime? initial) => showDatePicker(
    context: context,
    initialDate: initial ?? DateTime.now(),
    firstDate: DateTime(2020),
    lastDate: DateTime.now(),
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
        child: FutureBuilder<Map<String, dynamic>>(
          future: _customersFuture,
          builder: (context, snapshot) {
            final List customers = snapshot.hasData
                ? (snapshot.data!['data'] as List? ?? [])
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
                else if (snapshot.hasError)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _buildEmpty('Failed to load customers'),
                  )
                else if (customers.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _buildEmpty('No customers found'),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((_, i) {
                        final c = Customer.fromJson(customers[i]);
                        return _buildCustomerCard(c, i, r);
                      }, childCount: customers.length),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────

  AppBar _buildAppBar(ResponsiveHelper r) => AppBar(
    backgroundColor: AppColors.bgSurface,
    elevation: 0,
    surfaceTintColor: Colors.transparent,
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
          'Customers',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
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
              'Customer',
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
                  AddCustomerPage(organizationId: widget.organizationId),
            ),
          );
          if (result == true) _loadCustomers();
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
                'Add Customer',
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
                        child: const Text(
                          'Clear All',
                          style: TextStyle(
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
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.bgItem,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.borderColor.withOpacity(0.2),
                      ),
                    ),
                    child: TextField(
                      controller: _searchController,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textPrimary,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Search by name, email, company...',
                        hintStyle: TextStyle(
                          fontSize: 13,
                          color: AppColors.textMuted,
                        ),
                        prefixIcon: Icon(
                          Icons.search,
                          size: 16,
                          color: AppColors.textMuted,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        isDense: true,
                      ),
                      onSubmitted: (_) => _loadCustomers(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _sectionLabel(
                              'From Date',
                              Icons.calendar_month_outlined,
                            ),
                            const SizedBox(height: 6),
                            _dateField(
                              date: _fromDate,
                              onTap: () async {
                                final d = await _pickDate(_fromDate);
                                if (d != null) setState(() => _fromDate = d);
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _sectionLabel(
                              'To Date',
                              Icons.calendar_month_outlined,
                            ),
                            const SizedBox(height: 6),
                            _dateField(
                              date: _toDate,
                              onTap: () async {
                                final d = await _pickDate(_toDate);
                                if (d != null) setState(() => _toDate = d);
                              },
                            ),
                          ],
                        ),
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
                            _sectionLabel('Sort By', Icons.sort),
                            const SizedBox(height: 6),
                            _dropdownField(
                              value: _sortBy,
                              items: _sortByOptions,
                              labels: _sortByLabels,
                              onChanged: (v) =>
                                  setState(() => _sortBy = v ?? 'createdAt'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _sectionLabel('Sort Order', Icons.swap_vert),
                            const SizedBox(height: 6),
                            _dropdownField(
                              value: _sortOrder,
                              items: _sortOrderOptions,
                              labels: _sortOrderLabels,
                              onChanged: (v) =>
                                  setState(() => _sortOrder = v ?? 'desc'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: _loadCustomers,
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

  Widget _dropdownField({
    required String value,
    required List<String> items,
    required List<String> labels,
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
        items: List.generate(
          items.length,
          (i) => DropdownMenuItem(
            value: items[i],
            child: Text(
              labels[i],
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ),
        onChanged: onChanged,
      ),
    ),
  );

  // ── Customer Card ──────────────────────────────────────────────────────────

  Widget _buildCustomerCard(Customer c, int idx, ResponsiveHelper r) {
    final initials = c.firstName.isNotEmpty
        ? c.firstName[0].toUpperCase()
        : 'C';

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
          onTap: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CustomerDetailsPage(customerId: c.id),
              ),
            );
            if (result == true) _loadCustomers();
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      initials,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.firstName,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (c.companyName.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            const Icon(
                              Icons.business_outlined,
                              size: 11,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                c.companyName,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecond,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (c.email.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            const Icon(
                              Icons.email_outlined,
                              size: 11,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                c.email,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textMuted,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (c.phone.mobile.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            const Icon(
                              Icons.phone_outlined,
                              size: 11,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              c.phone.mobile,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),

                // Actions
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                CustomerDetailsPage(customerId: c.id),
                          ),
                        );
                        if (result == true) _loadCustomers();
                      },
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: AppColors.accentBlue.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.edit_outlined,
                          size: 14,
                          color: AppColors.accentBlue,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: () => _confirmDelete(c),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.delete_outline,
                          size: 14,
                          color: Colors.red,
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

  Widget _buildEmpty(String message) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.people_outline, size: 52, color: AppColors.textMuted),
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
          'Tap Add Customer to get started',
          style: TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
      ],
    ),
  );

  Future<void> _confirmDelete(Customer customer) async {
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
                'Delete Customer?',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Are you sure you want to delete ${customer.firstName}?',
                textAlign: TextAlign.center,
                style: const TextStyle(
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
      await CustomerSectionApiService.deleteCustomer(customer.id);
      _loadCustomers();
    }
  }
}
