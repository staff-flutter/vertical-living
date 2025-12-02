// lib/views/accounting/accounting_page.dart
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/views/ProjectsDrawer/accounting/bills_page.dart';
import 'package:vertical_living/views/ProjectsDrawer/accounting/expenses_account_page.dart';
import 'package:vertical_living/views/ProjectsDrawer/accounting/purchase_orders.dart';
import 'package:vertical_living/views/ProjectsDrawer/accounting/vendor.dart';
import 'package:vertical_living/views/ProjectsDrawer/accounting/vendors_payment.dart';

import '../../../services/accounting/accounts_service.dart';
import '../../../services/core/api_service_auth.dart';
import '../../../utiils/responsive_helper.dart';
import '../../../utiils/toast_helper.dart';
import 'accounting_bottom_sheet.dart';


class AccountingBloc extends Cubit<AccountingState> {
  AccountingBloc() : super(LoadingRecords());

  void add(AccountingEvent event) async {
    if (event is LoadRecords) {
      print('[AccountingBloc] 📨 Received LoadRecords event for org: ${event.organizationId}');
      await _loadRecords(event.organizationId);
    } else if (event is FilterRecords) {
      print('[AccountingBloc] 📨 Received FilterRecords event - org: ${event.organizationId}, search: ${event.searchQuery}, status: ${event.status}, type: ${event.type}');
      if (_allRecords.isEmpty) {
        // If we don't have records yet, load them first
        await _loadRecords(event.organizationId);
      }
      // Then apply filters
      _applyFilters(event);
    }
  }
  
  List<AccountingRecord> _allRecords = []; // Store all records for filtering

  Future<void> _loadRecords(String organizationId) async {
    try {
      print('[AccountingBloc] 🔄 _loadRecords called with organizationId: $organizationId');
      emit(LoadingRecords());

      print('[AccountingBloc] 📡 Calling AccountsService.getAllRecords...');
      final response = await AccountsService.getAllRecords(organizationId: organizationId);
      print('[AccountingBloc] 📡 API Response - success: ${response.success}, statusCode: ${response.statusCode}');
      print('[AccountingBloc] 📡 API Response - message: ${response.message}');
      print('[AccountingBloc] 📡 API Response - data keys: ${response.data?.keys.toList()}');

      if (response.success && response.data != null) {
        final recordsData = response.data!['records'] as List;
        print('[AccountingBloc] 📊 Found ${recordsData.length} records in response');

        _allRecords = recordsData.map((r) {
          final record = AccountingRecord(
            id: r['_id'] ?? '',
            type: r['type'] ?? 'N/A',
            status: r['status'] ?? 'pending',
            amount: (r['amount'] ?? 0).toDouble(),
            date: r['createdAt'] != null ? DateTime.parse(r['createdAt']) : DateTime.now(),
            recordNumber: r['recordNumber'],
            sourceDetails: r['sourceDetails'],
            paymentDetails: r['paymentDetails'],
            person: r['person'],
          );
          print('[AccountingBloc] 📝 Created record: ${record.id} - ${record.type} - ${record.status} - \$${record.amount}');
          return record;
        }).toList();

        print('[AccountingBloc] ✅ Loaded ${_allRecords.length} total records, emitting RecordsLoaded');
        emit(RecordsLoaded(_allRecords));
      } else {
        print('[AccountingBloc] ❌ API call failed: ${response.message}');
        emit(AccountingError(response.message));
      }
    } catch (e) {
      print('[AccountingBloc] 💥 Exception in _loadRecords: $e');
      emit(AccountingError(e.toString()));
    }
  }

  void _applyFilters(FilterRecords event) {
    print('[AccountingBloc] 🎯 Applying filters to ${_allRecords.length} records');
    print('[AccountingBloc] 🎯 Filter criteria - search: "${event.searchQuery}", status: ${event.status}, type: ${event.type}');

    List<AccountingRecord> filteredRecords = List.from(_allRecords);

    // Apply search filter
    if (event.searchQuery != null && event.searchQuery!.isNotEmpty) {
      final query = event.searchQuery!.toLowerCase();
      filteredRecords = filteredRecords.where((record) {
        return record.type.toLowerCase().contains(query) ||
               record.status.toLowerCase().contains(query) ||
               record.amount.toString().contains(query);
      }).toList();
      print('[AccountingBloc] 🎯 After search filter: ${filteredRecords.length} records');
    }

    // Apply status filter
    if (event.status != null && event.status!.isNotEmpty) {
      filteredRecords = filteredRecords.where((record) =>
        record.status.toLowerCase() == event.status!.toLowerCase()
      ).toList();
      print('[AccountingBloc] 🎯 After status filter: ${filteredRecords.length} records');
    }

    // Apply type filter
    if (event.type != null && event.type!.isNotEmpty) {
      filteredRecords = filteredRecords.where((record) =>
        record.type.toLowerCase().contains(event.type!.toLowerCase())
      ).toList();
      print('[AccountingBloc] 🎯 After type filter: ${filteredRecords.length} records');
    }

    print('[AccountingBloc] ✅ Emitting RecordsLoaded with ${filteredRecords.length} filtered records');
    emit(RecordsLoaded(filteredRecords));
  }
}

abstract class AccountingState {}
class LoadingRecords extends AccountingState {}
class RecordsLoaded extends AccountingState {
  final List<AccountingRecord> records;
  RecordsLoaded(this.records);
}
class AccountingError extends AccountingState {
  final String message;
  AccountingError(this.message);
}

abstract class AccountingEvent {}
class LoadRecords extends AccountingEvent {
  final String organizationId;
  LoadRecords(this.organizationId);
}
class FilterRecords extends AccountingEvent {
  final String organizationId;
  final String? searchQuery;
  final String? status;
  final String? type;
  FilterRecords({required this.organizationId, this.searchQuery, this.status, this.type});
}

class AccountingRecord {
  final String id;
  final String type;
  final String status;
  final double amount;
  final DateTime date;
  final String? recordNumber;
  final Map<String, dynamic>? sourceDetails;
  final Map<String, dynamic>? paymentDetails;
  final Map<String, dynamic>? person;
  
  AccountingRecord({
    required this.id, 
    required this.type, 
    required this.status, 
    required this.amount, 
    required this.date,
    this.recordNumber,
    this.sourceDetails,
    this.paymentDetails,
    this.person,
  });
}

class AccountingPage extends StatelessWidget {
  final String organizationId;
  const AccountingPage({Key? key, required this.organizationId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    print('[AccountingPage] 🏗️ Building AccountingPage with organizationId: $organizationId');
    return BlocProvider(
      create: (context) {
        print('[AccountingPage] 🧱 Creating AccountingBloc and dispatching LoadRecords');
        return AccountingBloc()..add(LoadRecords(organizationId));
      },
      child: AccountingView(organizationId: organizationId),
    );
  }
}

class AccountingView extends StatefulWidget {
  final String organizationId;
  const AccountingView({Key? key, required this.organizationId}) : super(key: key);

  @override
  State<AccountingView> createState() => _AccountingViewState();
}

class _AccountingViewState extends State<AccountingView> {
  String selectedStatus = 'All';
  String selectedSourceType = 'All Sources';
  String? selectedProject;
  final TextEditingController _searchController = TextEditingController();
  final List<String> statusOptions = ['All', 'Pending', 'Paid', 'Overdue'];
  final List<String> sourceTypeOptions = ['All Sources', 'Bill Accounts', 'Expense Accounts', 'SubContract Accounts'];
  List<Map<String, dynamic>> projects = [];
  bool _isFiltersExpanded = false;

  @override
  void initState() {
    super.initState();
    print('[AccountingView] 🎬 initState called for organizationId: ${widget.organizationId}');
    _loadProjects();
  }
  
  Future<void> _loadProjects() async {
    try {
      final apiService = ApiService();
      final response = await apiService.getProjects(widget.organizationId);
      
      if (response.success && response.data != null) {
        setState(() {
          projects = response.data!.map((project) => {
            'id': project['_id'] ?? project['id'] ?? '',
            'name': project['projectName'] ?? project['name'] ?? 'Unnamed Project',
          }).toList();
        });
      } else {
        setState(() {
          projects = [];
        });
      }
    } catch (e) {
      setState(() {
        projects = [];
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    print('[AccountingView] 🎯 Applying filters - search: "${_searchController.text}", status: $selectedStatus, sourceType: $selectedSourceType');
    context.read<AccountingBloc>().add(FilterRecords(
      organizationId: widget.organizationId,
      searchQuery: _searchController.text,
      status: selectedStatus == 'All' ? null : selectedStatus,
      type: selectedSourceType == 'All Sources' ? null : selectedSourceType,
    ));
  }

  void _onDropdownChanged(String dropdownType, String? value) {
    setState(() {
      if (dropdownType == 'status') {
        selectedStatus = value ?? 'All';
      } else if (dropdownType == 'sourceType') {
        selectedSourceType = value ?? 'All Sources';
      } else if (dropdownType == 'project') {
        selectedProject = value;
      }
    });
  }

  void _showCreateBottomSheet() async {
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => CreateAccountingBottomSheet()
    );
    
    if (result != null && mounted) {
      _navigateToPage(result);
    }
  }
  
  void _navigateToPage(String option) {
    switch (option) {
      case 'Vendor':
      case 'vendor':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => VendorPage(organizationId: widget.organizationId)),
        );
        break;
      case 'Expense':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ExpenseAccountsPage(organizationId: widget.organizationId)),
        );
        break;
      case 'Bills':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => BillSection(organizationId: widget.organizationId)),
        );
        break;
      case 'Purchase Order':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PurchaseOrders(organizationId: widget.organizationId)),
        );
        break;
      case 'Vendor Payments':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => VendorsPayment(organizationId: widget.organizationId)),
        );
        break;
      default:
        ToastHelper.showInfo('Opening $option form');
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    return Scaffold(
      backgroundColor: Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: Row(
          children: [
            const Icon(Icons.account_balance, color: Color(0xFF2563EB)),
            const SizedBox(width: 12),
            Text(
              'Accounting Department',
              style: TextStyle(
                fontSize: responsive.getFontSize(18),
                fontWeight: FontWeight.w700,
                color: Color(0xFF1F2937),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Color(0xFF2563EB)),
            onPressed: () {
              // Optional: Implement global search toggle if needed
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateBottomSheet,
        backgroundColor:  Color(0xFF2563EB),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: SafeArea(
        child: BlocConsumer<AccountingBloc, AccountingState>(
          listener: (context, state) {
            print('[AccountingView] 🎧 BlocConsumer listener - state type: ${state.runtimeType}');
            if (state is AccountingError) {
              print('[AccountingView] ❌ Error state: ${state.message}');
              ToastHelper.showError(state.message);
            } else if (state is RecordsLoaded) {
              print('[AccountingView] ✅ Records loaded: ${state.records.length} records');
              ToastHelper.showSuccess('Records updated');
            } else if (state is LoadingRecords) {
              print('[AccountingView] ⏳ Loading records...');
            }
          },
          builder: (context, state) {
            if (state is LoadingRecords) {
              return const Center(child: CircularProgressIndicator());
            }
            return SingleChildScrollView(
              padding: EdgeInsets.all(responsive.getSpacing(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Filter Section
                  _buildFilterSection(responsive),
                  const SizedBox(height: 20),
                  // Categories Grid
                  _buildCategoriesGrid(responsive),
                  const SizedBox(height: 20),
                  // Records Table
                  _buildRecordsTable(responsive, state),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFilterSection(ResponsiveHelper responsive) {
    return Container(
      padding: responsive.getCardPadding(),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => setState(() => _isFiltersExpanded = !_isFiltersExpanded),
            child: Row(
              children: [
                Text(
                  'Filters',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(16),
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1F2937),
                  ),
                ),
                Spacer(),
                Icon(
                  _isFiltersExpanded ? Icons.expand_less : Icons.expand_more,
                  color: Color(0xFF2563EB),
                ),
              ],
            ),
          ),
          if (_isFiltersExpanded) ...[
            const SizedBox(height: 16),
            Column(
              children: [
                DropdownButtonFormField<String>(
                  value: selectedStatus,
                  decoration: InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  items: statusOptions
                      .map((s) => DropdownMenuItem(value: s, child: Text(s, style: TextStyle(fontSize: responsive.getFontSize(14)))))
                      .toList(),
                  onChanged: (value) => _onDropdownChanged('status', value),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedSourceType,
                  decoration: InputDecoration(
                    labelText: 'Source Type',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  items: sourceTypeOptions
                      .map((t) => DropdownMenuItem(value: t, child: Text(t, style: TextStyle(fontSize: responsive.getFontSize(14)))))
                      .toList(),
                  onChanged: (value) => _onDropdownChanged('sourceType', value),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedProject,
                  decoration: InputDecoration(
                    labelText: 'Select Project',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  items: [
                    DropdownMenuItem(value: null, child: Text('All Projects', style: TextStyle(fontSize: responsive.getFontSize(14)))),
                    ...projects.map((p) => DropdownMenuItem(
                      value: p['id'],
                      child: Text(p['name'], style: TextStyle(fontSize: responsive.getFontSize(14))),
                    )),
                  ],
                  onChanged: (value) => _onDropdownChanged('project', value),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    labelText: 'Search Records',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  style: TextStyle(fontSize: responsive.getFontSize(14)),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _applyFilters,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF2563EB),
                      padding: EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'Apply Filters',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: responsive.getFontSize(14),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCategoriesGrid(ResponsiveHelper responsive) {
    final categories = [
      {
        'title': 'Sales Transactions',
        'icon': Icons.receipt,
        'color': Colors.green,
        'options': ['Invoice', 'Retail Invoice', 'Sales Order', 'Purchase Order'],
      },
      {
        'title': 'Expense Transactions',
        'icon': Icons.payment,
        'color': Colors.orange,
        'options': ['Expense', 'Bills', 'Vendor Payments'],
      },
      {
        'title': 'Office Records',
        'icon': Icons.folder,
        'color': Colors.blue,
        'options': ['Customer', 'Vendor'],
      },
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 1,
        childAspectRatio: responsive.isSmallScreen ? 2.5 : 3.0,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final cat = categories[index] as Map<String, dynamic>;
        final icon = cat['icon'] as IconData;
        final color = cat['color'] as Color;
        final title = cat['title'] as String;
        final options = cat['options'] as List<String>;
        return Container(
          padding: const EdgeInsets.all(16),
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: color),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: responsive.getFontSize(16),
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: options.map<Widget>((option) => GestureDetector(
                      onTap: () => _navigateToPage(option),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            Icon(Icons.arrow_forward_ios, size: responsive.getIconSize(10), color: Colors.grey),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                option,
                                style: TextStyle(
                                  color: color, 
                                  fontWeight: FontWeight.w500,
                                  fontSize: responsive.getFontSize(12),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )).toList(),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRecordsTable(ResponsiveHelper responsive, AccountingState state) {
    print('[AccountingView] 📊 _buildRecordsTable called with state: ${state.runtimeType}');
    List<AccountingRecord> records = [];
    if (state is RecordsLoaded) {
      records = state.records;
      print('[AccountingView] 📋 RecordsLoaded state with ${records.length} records');
      for (var i = 0; i < records.length; i++) {
        print('[AccountingView] 📄 Record $i: ${records[i].id} - ${records[i].type} - ${records[i].status} - \$${records[i].amount}');
      }
    } else {
      print('[AccountingView] 📋 State is not RecordsLoaded, records will be empty');
    }
    return Container(
      padding: responsive.getCardPadding(),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recent Records (${records.length})',
            style: TextStyle(
              fontSize: responsive.getFontSize(16),
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 16),
          if (records.isEmpty)
            Center(
              child: Padding(
                padding: EdgeInsets.all(responsive.getSpacing(32)),
                child: Column(
                  children: [
                    const Icon(Icons.inbox_outlined, size: 64, color: Colors.grey),
                    Text(
                      'No records found',
                      style: TextStyle(
                        fontSize: responsive.getFontSize(14),
                        color: const Color(0xFF9CA3AF),
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'State: ${state.runtimeType}',
                      style: TextStyle(
                        fontSize: responsive.getFontSize(12),
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Type')),
                  DataColumn(label: Text('Status')),
                  DataColumn(label: Text('Amount')),
                  DataColumn(label: Text('Date')),
                  DataColumn(label: Text('Actions')),
                ],
                rows: records.map((record) => DataRow(
                  cells: [
                    DataCell(Text(record.type)),
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getStatusColor(record.status),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          record.status,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                    DataCell(Text('\$${record.amount.toStringAsFixed(2)}')),
                    DataCell(Text(DateFormat('dd/MM/yyyy').format(record.date))),
                    DataCell(
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () {
                              // Implement edit functionality
                              ToastHelper.showInfo('Edit record');
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              // Implement delete functionality
                              ToastHelper.showInfo('Delete record');
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                )).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pending':
        return Colors.orange;
      case 'Paid':
        return Colors.green;
      case 'Overdue':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
