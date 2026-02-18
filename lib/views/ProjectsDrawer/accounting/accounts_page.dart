// lib/views/accounting/accounting_page.dart
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/views/ProjectsDrawer/accounting/bill_pdf_template_page.dart';
import 'package:vertical_living/views/ProjectsDrawer/accounting/bills_page.dart';
import 'package:vertical_living/views/ProjectsDrawer/accounting/expenses_account_page.dart';
import 'package:vertical_living/views/ProjectsDrawer/accounting/purchase_orders.dart';
import 'package:vertical_living/views/ProjectsDrawer/accounting/sales_order_page.dart';
import 'package:vertical_living/views/ProjectsDrawer/accounting/vendor.dart';
import 'package:vertical_living/views/ProjectsDrawer/accounting/vendors_payment.dart';
import 'package:vertical_living/views/accounting/invoices/invoice_section.dart';
import 'package:vertical_living/views/customers/customers_section.dart';

import '../../../services/accounting/accounts_service.dart';
import '../../../services/core/api_service_auth.dart';
import '../../../utils/responsive_helper.dart';
import '../../../utils/toast_helper.dart';
import '../../accounting/retail_invoice/retail_invoice_section.dart';
import 'account_detail_page.dart';
import 'accounting_bottom_sheet.dart';

// ==================== BLOC SECTION ====================

class AccountingBloc extends Cubit<AccountingState> {
  AccountingBloc() : super(LoadingRecords());

  // Main event handler
  void add(AccountingEvent event) async {
    if (event is LoadRecords) {
      await _fetchFromApi(
        organizationId: event.organizationId,
        page: 1,
        limit: 20,
        minAmount: 0,
        maxAmount: 1000000,
      );
    } else if (event is FilterRecords) {
      await _fetchFromApi(
        organizationId: event.organizationId,
        search: event.searchQuery,
        status: event.status,
        type: event.type,
        page: event.page,
        limit: event.limit,
        minAmount: event.minAmount,
        maxAmount: event.maxAmount,
      );
    }
  }

  // Helper to fetch data from API
  Future<void> _fetchFromApi({
    required String organizationId,
    String? search,
    String? status,
    String? type,
    int page = 1,
    int limit = 20,
    int minAmount = 0,
    int maxAmount = 1000000,
  }) async {
    try {
      emit(LoadingRecords());

      // Call API with the specific payload structure requested
      final response = await AccountsService.getAllRecords(
        organizationId: organizationId,
        search: search,
        status: (status == 'All' || status == '') ? null : status,
        type: (type == 'All Sources' || type == '') ? null : type,
        page: page,
        limit: limit,
        minAmount: minAmount,
        maxAmount: maxAmount,
      );

      if (response.success && response.data != null) {
        final recordsData = response.data!['records'] as List;

        final records = recordsData.map((r) {
          return AccountingRecord(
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
        }).toList();

        emit(RecordsLoaded(records));
      } else {
        emit(AccountingError(response.message));
      }
    } catch (e) {
      emit(AccountingError(e.toString()));
    }
  }
}

// ==================== STATES & EVENTS ====================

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
  final int page;
  final int limit;
  final int minAmount;
  final int maxAmount;

  FilterRecords({
    required this.organizationId,
    this.searchQuery,
    this.status,
    this.type,
    this.page = 1,
    this.limit = 20,
    this.minAmount = 0,
    this.maxAmount = 1000000,
  });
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

// ==================== UI SECTION ====================

class AccountingPage extends StatelessWidget {
  final String organizationId;
  const AccountingPage({Key? key, required this.organizationId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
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
        setState(() { projects = []; });
      }
    } catch (e) {
      setState(() { projects = []; });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    // Dispatch event with the specific default payload values requested
    context.read<AccountingBloc>().add(FilterRecords(
      organizationId: widget.organizationId,
      searchQuery: _searchController.text.trim().isEmpty ? null : _searchController.text.trim(),
      status: selectedStatus,
      type: selectedSourceType,
      // Payload specific requirements:
      page: 1,
      limit: 20,
      minAmount: 0,
      maxAmount: 1000000,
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
        Navigator.push(context, MaterialPageRoute(builder: (_) => VendorPage(organizationId: widget.organizationId)));
        break;
      case 'Expense':
        Navigator.push(context, MaterialPageRoute(builder: (_) => ExpenseAccountsPage(organizationId: widget.organizationId)));
        break;
      case 'Bills':
        Navigator.push(context, MaterialPageRoute(builder: (_) => BillSection(organizationId: widget.organizationId)));
        break;
      case 'Purchase Order':
        Navigator.push(context, MaterialPageRoute(builder: (_) => PurchaseOrders(organizationId: widget.organizationId)));
        break;
      case 'Vendor Payments':
        Navigator.push(context, MaterialPageRoute(builder: (_) => VendorsPayment(organizationId: widget.organizationId)));
        break;
      case 'Customer':
        Navigator.push(context, MaterialPageRoute(builder: (_) => CustomersSection(organizationId: widget.organizationId)));
        break;
      case 'Invoice':
        Navigator.push(context, MaterialPageRoute(builder: (_) => InvoiceSection(organizationId: widget.organizationId)));
        break;
      case 'Retail Invoice':
        Navigator.push(context, MaterialPageRoute(builder: (_) => RetailInvoiceSection(organizationId: widget.organizationId)));
        break;
      case 'Sales Order':
        Navigator.push(context, MaterialPageRoute(builder: (_) => SalesOrderPage(organizationId: widget.organizationId)));
        break;
      case 'Design Bills':
        ToastHelper.showInfo('This $option will UPDATED soon...');
        // Navigator.push(context, MaterialPageRoute(builder: (_) => BillPdfSection(organizationId: widget.organizationId)));
        break;
      default:
        ToastHelper.showInfo('Opening $option form');
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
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
                color: const Color(0xFF1F2937),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateBottomSheet,
        backgroundColor: const Color(0xFF2563EB),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: SafeArea(
        child: BlocConsumer<AccountingBloc, AccountingState>(
          listener: (context, state) {
            if (state is AccountingError) {
              ToastHelper.showError(state.message);
            } else if (state is RecordsLoaded) {
              // Optional toast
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
                    color: const Color(0xFF1F2937),
                  ),
                ),
                const Spacer(),
                Icon(
                  _isFiltersExpanded ? Icons.expand_less : Icons.expand_more,
                  color: const Color(0xFF2563EB),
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
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  style: TextStyle(fontSize: responsive.getFontSize(14)),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _applyFilters,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      padding: const EdgeInsets.symmetric(vertical: 12),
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
        'options': ['Expense', 'Bills', 'Design Bills', 'Vendor Payments'],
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
                        color: const Color(0xFF1F2937),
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
            _buildRecordsCards(responsive, records),
        ],
      ),
    );
  }

  Widget _buildRecordsCards(ResponsiveHelper responsive, List<AccountingRecord> records) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: records.length,
      itemBuilder: (context, index) {
        final record = records[index];
        return InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AccountDetailPage(recordId: record.id),
              ),
            );
          },
          child: Card(
            elevation: 2,
            margin: EdgeInsets.only(bottom: responsive.getSpacing(12)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: EdgeInsets.all(responsive.getSpacing(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Type: ${record.type}',
                          style: TextStyle(
                            fontSize: responsive.getFontSize(16),
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1F2937),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getStatusColor(record.status),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          record.status,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: responsive.getFontSize(12),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: responsive.getSpacing(12)),
                  Text(
                    'Vendor/Customer: ${record.person?['name'] ?? 'Unknown'}',
                    style: TextStyle(
                      fontSize: responsive.getFontSize(14),
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF6B7280),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: responsive.getSpacing(12)),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Amount',
                              style: TextStyle(
                                fontSize: responsive.getFontSize(12),
                                color: const Color(0xFF6B7280),
                              ),
                            ),
                            Text(
                              '₹${record.amount.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: responsive.getFontSize(14),
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF1F2937),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Date',
                              style: TextStyle(
                                fontSize: responsive.getFontSize(12),
                                color: const Color(0xFF6B7280),
                              ),
                            ),
                            Text(
                              DateFormat('dd/MM/yyyy').format(record.date),
                              style: TextStyle(
                                fontSize: responsive.getFontSize(14),
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF1F2937),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: responsive.getSpacing(8)),
                  if (record.recordNumber != null)
                    Text(
                      'Acc.Rec No : ${record.recordNumber}',
                      style: TextStyle(
                        fontSize: responsive.getFontSize(12),
                        color: const Color(0xFF6B7280),
                      ),
                    ),

                  if (record.sourceDetails?['deptNumber'] != null) ...[
                    SizedBox(height: responsive.getSpacing(8)),
                    Text(
                      'Dept.Rec No: ${record.sourceDetails!['deptNumber']}',
                      style: TextStyle(
                        fontSize: responsive.getFontSize(12),
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                  ],

                  SizedBox(height: responsive.getSpacing(12)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AccountDetailPage(recordId: record.id),
                            ),
                          );
                        },
                        icon: const Icon(Icons.remove_red_eye, color: Color(0xFF2563EB)),
                        iconSize: responsive.getIconSize(20),
                        tooltip: "View Details",
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'paid':
        return Colors.green;
      case 'overdue':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}