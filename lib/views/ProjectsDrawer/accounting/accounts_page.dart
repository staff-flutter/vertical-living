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

import '../../../services/accounts_service.dart';
import '../../../utiils/responsive_helper.dart';
import '../../../utiils/toast_helper.dart';
import 'accounting_bottom_sheet.dart';


class AccountingBloc extends Cubit<AccountingState> {
  AccountingBloc() : super(LoadingRecords());

  void add(AccountingEvent event) async {
    if (event is LoadRecords) {
      await _loadRecords(event.organizationId);
    } else if (event is FilterRecords) {
      await _loadRecords(event.organizationId);
    }
  }
  
  Future<void> _loadRecords(String organizationId) async {
    try {
      emit(LoadingRecords());
      final response = await AccountsService.getAllVendors(organizationId: organizationId);
      
      if (response.success && response.data != null) {
        final recordsData = response.data!['vendors'] as List;
        final records = recordsData.map((r) => AccountingRecord(
          id: r['_id'] ?? '',
          type: 'Vendor',
          status: r['status'] ?? 'Active',
          amount: (r['totalAmount'] ?? 0).toDouble(),
          date: r['createdAt'] != null ? DateTime.parse(r['createdAt']) : DateTime.now(),
        )).toList();
        emit(RecordsLoaded(records));
      } else {
        emit(AccountingError(response.message));
      }
    } catch (e) {
      emit(AccountingError(e.toString()));
    }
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
  AccountingRecord({required this.id, required this.type, required this.status, required this.amount, required this.date});
}

class AccountingPage extends StatelessWidget {
  final String organizationId;
  const AccountingPage({Key? key, required this.organizationId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AccountingBloc()..add(LoadRecords(organizationId)),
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
  String selectedType = 'All';
  final TextEditingController _searchController = TextEditingController();
  final List<String> statusOptions = ['All', 'Pending', 'Paid', 'Overdue'];
  final List<String> typeOptions = ['All', 'Sales', 'Expense', 'Office'];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onFilterChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onFilterChanged() {
    context.read<AccountingBloc>().add(FilterRecords(
      organizationId: widget.organizationId,
      searchQuery: _searchController.text,
      status: selectedStatus == 'All' ? null : selectedStatus,
      type: selectedType == 'All' ? null : selectedType,
    ));
  }

  void _onDropdownChanged(String dropdownType, String? value) {
    setState(() {
      if (dropdownType == 'status') {
        selectedStatus = value ?? 'All';
      } else {
        selectedType = value ?? 'All';
      }
    });
    _onFilterChanged();
  }

  void _showCreateBottomSheet() async {
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) =>  CreateAccountingBottomSheet()
    );
    
    if (result == 'vendor' && mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => VendorPage(organizationId: widget.organizationId)),
      );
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
            if (state is AccountingError) {
              ToastHelper.showError(state.message);
            } else if (state is RecordsLoaded) {
              ToastHelper.showSuccess('Records updated');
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
          Text(
            'Filters',
            style: TextStyle(
              fontSize: responsive.getFontSize(16),
              fontWeight: FontWeight.w700,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: selectedStatus,
                  decoration: InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  items: statusOptions
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (value) => _onDropdownChanged('status', value),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: selectedType,
                  decoration: InputDecoration(
                    labelText: 'Type',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  items: typeOptions
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (value) => _onDropdownChanged('type', value),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              labelText: 'Search Records',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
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
        crossAxisCount: responsive.isSmallScreen ? 1 : 3,
        childAspectRatio: 2,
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
              ...options.map<Widget>((option) => GestureDetector(
                onTap: () {
                  if (option == 'Vendor') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => VendorPage(organizationId: widget.organizationId)),
                    );
                  }
                  else if(option == 'Expense'){
                    Navigator.push(context, MaterialPageRoute(builder:(_)=> ExpenseAccountsPage(organizationId: widget.organizationId)));
                  }
                  else if(option == 'Bills'){
                    Navigator.push(context, MaterialPageRoute(builder: (_)=>BillSection(organizationId: widget.organizationId)));
                  }
                  else if(option == 'Purchase Order'){
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => PurchaseOrders(
                            organizationId: widget.organizationId,

                          )
                      ),
                    );
                  }
                  else if(option == 'Vendor Payments'){
                      Navigator.push(context, MaterialPageRoute(builder: (_)=>VendorsPayment(organizationId: widget.organizationId)));
                  }
                  else {
                    ToastHelper.showInfo('Opening $option form');
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.arrow_forward_ios, size: 12, color: Colors.grey),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          option,
                          style: TextStyle(color: color, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
              )),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRecordsTable(ResponsiveHelper responsive, AccountingState state) {
    List<AccountingRecord> records = [];
    if (state is RecordsLoaded) {
      records = state.records;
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
