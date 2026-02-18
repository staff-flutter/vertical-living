
import 'package:flutter/material.dart';

import 'package:vertical_living/models/accounting/customer.dart';
import 'package:vertical_living/views/customers/add_customer_page.dart';
import 'package:vertical_living/views/customers/customer_details_page.dart';

import '../../services/accounting/customers/customer_section_apis.dart';
import '../../services/core/api_service_auth.dart';

class CustomersSection extends StatefulWidget {
  final String organizationId;

  const CustomersSection({Key? key, required this.organizationId}) : super(key: key);

  @override
  _CustomersSectionState createState() => _CustomersSectionState();
}

class _CustomersSectionState extends State<CustomersSection> {
  late Future<Map<String, dynamic>> _customersFuture;
  final CustomerSectionApiService _customerApi =CustomerSectionApiService();
  bool _showFilters = false;
  
  // Filter variables
  final _searchController = TextEditingController();
  DateTime? _fromDate;
  DateTime? _toDate;
  String _sortBy = 'createdAt';
  String _sortOrder = 'desc';

  @override
  void initState() {
    super.initState();
    _loadCustomers();
  }

  void _loadCustomers() {
    setState(() {
      final queryParams = {
        'organizationId': widget.organizationId,
        'sortBy': _sortBy,
        'sortOrder': _sortOrder,
      };
      
      if (_searchController.text.isNotEmpty) {
        queryParams['search'] = _searchController.text;
      }
      
      if (_fromDate != null) {
        queryParams['fromDate'] = _fromDate!.toIso8601String();
      }
      
      if (_toDate != null) {
        queryParams['toDate'] = _toDate!.toIso8601String();
      }
      
      _customersFuture = CustomerSectionApiService.getAllCustomers(queryParams)
        .then((response) {
          final data = response.data;
          if (data is List) {
            return {'data': data};
          } else if (data is Map<String, dynamic>) {
            return data;
          } else {
            return {'data': []};
          }
        });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Text('Customer Accounts', style: TextStyle(color: Color(0xFF1F2937), fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            icon: Icon(_showFilters ? Icons.filter_list_off : Icons.filter_list),
            onPressed: () => setState(() => _showFilters = !_showFilters),
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddCustomerPage(organizationId: widget.organizationId),
                ),
              );
              if (result == true) {
                _loadCustomers();
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter toggle button
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton.icon(
              onPressed: () => setState(() => _showFilters = !_showFilters),
              icon: Icon(_showFilters ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down),
              label: Text(_showFilters ? 'Hide Filters' : 'Show Filters'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
              ),
            ),
          ),
          // Collapsible filter section
          if (_showFilters)
            Container(
              width: double.infinity,
              child: _buildFilters(),
            ),
          // Customer list
          Expanded(
            child: FutureBuilder<Map<String, dynamic>>(
              future: _customersFuture,
              builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}'));
                    } else if (!snapshot.hasData || (snapshot.data!['data'] as List).isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.people_outline, size: 64, color: Colors.grey.shade400),
                            const SizedBox(height: 16),
                            const Text('No Customers Found', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 8),
                            const Text('Add your first customer to get started', style: TextStyle(color: Color(0xFF6B7280))),
                          ],
                        ),
                      );
                    } else {
                      final customers = (snapshot.data!['data'] as List)
                          .map((customerData) => Customer.fromJson(customerData))
                          .toList();
                      return ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: customers.length,
                        itemBuilder: (context, index) {
                          final customer = customers[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(16),
                              leading: CircleAvatar(
                                backgroundColor: const Color(0xFF2563EB),
                                child: Text(
                                  customer.firstName.isNotEmpty ? customer.firstName[0].toUpperCase() : 'C',
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                              ),
                              title: Text(
                                customer.firstName,
                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  if (customer.companyName.isNotEmpty)
                                    Text(
                                      customer.companyName,
                                      style: const TextStyle(color: Color(0xFF6B7280), fontSize: 14),
                                    ),
                                  if (customer.email.isNotEmpty)
                                    Text(
                                      customer.email,
                                      style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12),
                                    ),
                                  if (customer.phone.mobile.isNotEmpty)
                                    Text(
                                      customer.phone.mobile,
                                      style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12),
                                    ),
                                ],
                              ),
                              trailing: PopupMenuButton(
                                icon: const Icon(Icons.more_vert),
                                itemBuilder: (context) => [
                                  const PopupMenuItem(
                                    value: 'edit',
                                    child: Row(
                                      children: [
                                        Icon(Icons.edit, size: 16),
                                        SizedBox(width: 8),
                                        Text('Edit'),
                                      ],
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: 'delete',
                                    child: Row(
                                      children: [
                                        Icon(Icons.delete, size: 16, color: Colors.red),
                                        SizedBox(width: 8),
                                        Text('Delete', style: TextStyle(color: Colors.red)),
                                      ],
                                    ),
                                  ),
                                ],
                                onSelected: (value) async {
                                  if (value == 'edit') {
                                    final result = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => CustomerDetailsPage(customerId: customer.id),
                                      ),
                                    );
                                    if (result == true) {
                                      _loadCustomers();
                                    }
                                  } else if (value == 'delete') {
                                    _showDeleteConfirmation(customer);
                                  }
                                },
                              ),
                              onTap: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => CustomerDetailsPage(customerId: customer.id),
                                  ),
                                );
                                if (result == true) {
                                  _loadCustomers();
                                }
                              },
                            ),
                          );
                        },
                      );
                    }
                  },
              ),
            ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(Customer customer) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Customer'),
        content: Text('Are you sure you want to delete ${customer.firstName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await CustomerSectionApiService.deleteCustomer(customer.id);
              _loadCustomers();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.filter_list, color: Color(0xFF2563EB)),
              const SizedBox(width: 8),
              const Text('Filters', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1F2937))),
            ],
          ),
          const SizedBox(height: 20),
          
          // Responsive grid layout
          LayoutBuilder(
            builder: (context, constraints) {
              int crossAxisCount = constraints.maxWidth > 1200 ? 6 : constraints.maxWidth > 800 ? 4 : 2;
              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: crossAxisCount,
                childAspectRatio: 3,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  // Search
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      labelText: 'Search customers',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                  ),
          
                  // From Date
                  InkWell(
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: _fromDate ?? DateTime.now().subtract(const Duration(days: 30)),
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now(),
                      );
                      if (date != null) {
                        setState(() => _fromDate = date);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _fromDate != null ? 'From: ${_fromDate!.day}/${_fromDate!.month}/${_fromDate!.year}' : 'From Date',
                              style: TextStyle(color: _fromDate != null ? Colors.black : Colors.grey.shade600),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  // To Date
                  InkWell(
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: _toDate ?? DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now(),
                      );
                      if (date != null) {
                        setState(() => _toDate = date);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _toDate != null ? 'To: ${_toDate!.day}/${_toDate!.month}/${_toDate!.year}' : 'To Date',
                              style: TextStyle(color: _toDate != null ? Colors.black : Colors.grey.shade600),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          
                  // Sort By Dropdown
                  DropdownButtonFormField<String>(
                    value: _sortBy,
                    decoration: InputDecoration(
                      labelText: 'Sort By',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'createdAt', child: Text('Created Date')),
                      DropdownMenuItem(value: 'firstName', child: Text('First Name')),
                      DropdownMenuItem(value: 'email', child: Text('Email')),
                      DropdownMenuItem(value: 'companyName', child: Text('Company Name')),
                    ],
                    onChanged: (value) => setState(() => _sortBy = value!),
                    isExpanded: true,
                  ),
                  
                  // Sort Order Dropdown
                  DropdownButtonFormField<String>(
                    value: _sortOrder,
                    decoration: InputDecoration(
                      labelText: 'Sort Order',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'desc', child: Text('Descending')),
                      DropdownMenuItem(value: 'asc', child: Text('Ascending')),
                    ],
                    onChanged: (value) => setState(() => _sortOrder = value!),
                    isExpanded: true,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          
          // Action buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _applyFilters,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  icon: const Icon(Icons.search, color: Colors.white),
                  label: const Text('Apply Filters', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _clearFilters,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF6B7280)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  icon: const Icon(Icons.clear, color: Color(0xFF6B7280)),
                  label: const Text('Clear Filters', style: TextStyle(color: Color(0xFF6B7280), fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  void _applyFilters() {
    // Apply filters and reload customers
    _loadCustomers();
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
}
