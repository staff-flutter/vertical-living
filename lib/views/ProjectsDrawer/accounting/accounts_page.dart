import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/views/ProjectsDrawer/accounting/bills_page.dart';
import 'package:vertical_living/views/ProjectsDrawer/accounting/design_bill_page.dart';
import 'package:vertical_living/views/ProjectsDrawer/accounting/expenses_account_page.dart';
import 'package:vertical_living/views/ProjectsDrawer/accounting/purchase_orders.dart';
import 'package:vertical_living/views/ProjectsDrawer/accounting/sales_order_page.dart';
import 'package:vertical_living/views/ProjectsDrawer/accounting/vendor.dart';
import 'package:vertical_living/views/ProjectsDrawer/accounting/vendors_payment.dart';
import 'package:vertical_living/views/accounting/invoices/invoice_section.dart';
import 'package:vertical_living/views/customers/customers_section.dart';
import 'package:vertical_living/views/ProjectsDrawer/accounting/createsBillPage.dart';
import 'package:vertical_living/views/accounting/retail_invoice/retail_invoice_section.dart';
import '../../../services/accounting/bills_service.dart';
import '../../../utils/responsive_helper.dart';
import '../../../utils/toast_helper.dart';
import 'account_detail_page.dart';

// ═══════════════════════════════════════════════════════════════════════════
// BILLS CUBIT
// ═══════════════════════════════════════════════════════════════════════════

class BillsState {}

class BillsLoading extends BillsState {}

class BillsLoaded extends BillsState {
  final List<Map<String, dynamic>> bills;
  final Map<String, dynamic> pagination;
  BillsLoaded(this.bills, this.pagination);
}

class BillsError extends BillsState {
  final String message;
  BillsError(this.message);
}

class BillsCubit extends Cubit<BillsState> {
  BillsCubit() : super(BillsLoading());

  Future<void> fetchBills({
    required String organizationId,
    String? vendorId,
    int page = 1,
    int limit = 20,
    String? search,
    String? billFromDate,
    String? billToDate,
    String? createdFromDate,
    String? createdToDate,
    double? minAmount,
    double? maxAmount,
    String? sortBy,
    String? sortOrder,
  }) async {
    try {
      emit(BillsLoading());
      final response = await BillsService.getAllBills(
        organizationId: organizationId,
        vendorId: vendorId,
        page: page,
        limit: limit,
        search: search,
        billFromDate: billFromDate,
        billToDate: billToDate,
        createdFromDate: createdFromDate,
        createdToDate: createdToDate,
        sortBy: sortBy,
        sortOrder: sortOrder,
      );
      if (response.success && response.data != null) {
        final bills = List<Map<String, dynamic>>.from(
          response.data!['bills'] ?? [],
        );
        final pagination =
            response.data!['pagination'] as Map<String, dynamic>? ?? {};
        emit(BillsLoaded(bills, pagination));
      } else {
        emit(BillsError(response.message));
      }
    } catch (e) {
      emit(BillsError(e.toString()));
    }
  }

  Future<void> deleteBill(String id) async {
    try {
      final response = await BillsService.deleteBill(id: id);
      if (!response.success) emit(BillsError(response.message));
    } catch (e) {
      emit(BillsError(e.toString()));
    }
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// MAIN PAGE
// ═══════════════════════════════════════════════════════════════════════════

class AccountingPage extends StatelessWidget {
  final String organizationId;
  const AccountingPage({Key? key, required this.organizationId})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BillsCubit(),
      child: _AccountingView(organizationId: organizationId),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// VIEW
// ═══════════════════════════════════════════════════════════════════════════

class _AccountingView extends StatefulWidget {
  final String organizationId;
  const _AccountingView({required this.organizationId});

  @override
  State<_AccountingView> createState() => _AccountingViewState();
}

class _AccountingViewState extends State<_AccountingView> {
  // Filter state
  final _searchCtrl = TextEditingController();
  DateTime? _fromCreatedAt;
  DateTime? _toCreatedAt;
  DateTime? _fromBillDate;
  DateTime? _toBillDate;
  bool _filtersExpanded = false;

  // Amount range
  double _minAmount = 0;
  double _maxAmount = 1000000;
  final double _absoluteMin = 0;
  final double _absoluteMax = 1000000;

  // Sort
  final List<String> _sortByOptions = [
    'Created Date',
    'Bill Date',
    'Due Date',
    'Grand Total',
    'Vendor Name',
  ];
  String _selectedSortBy = 'Created Date';

  final List<String> _sortOrderOptions = ['Descending', 'Ascending'];
  String _selectedSortOrder = 'Descending';

  // Pagination
  int _currentPage = 1;
  int _totalPages = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BillsCubit>().fetchBills(
        organizationId: widget.organizationId,
      );
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  bool get _hasActiveFilters =>
      _searchCtrl.text.trim().isNotEmpty ||
      _fromCreatedAt != null ||
      _toCreatedAt != null ||
      _fromBillDate != null ||
      _toBillDate != null ||
      _minAmount != _absoluteMin ||
      _maxAmount != _absoluteMax ||
      _selectedSortBy != _sortByOptions.first ||
      _selectedSortOrder != _sortOrderOptions.first;

  int get _activeFilterCount {
    int c = 0;
    if (_searchCtrl.text.trim().isNotEmpty) c++;
    if (_fromCreatedAt != null) c++;
    if (_toCreatedAt != null) c++;
    if (_fromBillDate != null) c++;
    if (_toBillDate != null) c++;
    if (_minAmount != _absoluteMin || _maxAmount != _absoluteMax) c++;
    return c;
  }

  void _applyFilters() {
    _currentPage = 1;
    context.read<BillsCubit>().fetchBills(
      organizationId: widget.organizationId,
      search: _searchCtrl.text.trim().isEmpty ? null : _searchCtrl.text.trim(),
      createdFromDate: _fromCreatedAt != null
          ? DateFormat('yyyy-MM-dd').format(_fromCreatedAt!)
          : null,
      createdToDate: _toCreatedAt != null
          ? DateFormat('yyyy-MM-dd').format(_toCreatedAt!)
          : null,
      billFromDate: _fromBillDate != null
          ? DateFormat('yyyy-MM-dd').format(_fromBillDate!)
          : null,
      billToDate: _toBillDate != null
          ? DateFormat('yyyy-MM-dd').format(_toBillDate!)
          : null,
      minAmount: _minAmount,
      maxAmount: _maxAmount,
      sortBy: _selectedSortBy.toLowerCase().replaceAll(' ', ''),
      sortOrder: _selectedSortOrder.toLowerCase(),
      page: _currentPage,
    );
  }

  void _clearFilters() {
    setState(() {
      _searchCtrl.clear();
      _fromCreatedAt = _toCreatedAt = _fromBillDate = _toBillDate = null;
      _minAmount = _absoluteMin;
      _maxAmount = _absoluteMax;
      _selectedSortBy = _sortByOptions.first;
      _selectedSortOrder = _sortOrderOptions.first;
    });
    _applyFilters();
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

  void _showMenuSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _MenuBottomSheet(
        onNavigate: (option) {
          Navigator.pop(context);
          _navigate(option);
        },
      ),
    );
  }

  void _navigate(String option) {
    switch (option) {
      case 'Vendor':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => VendorPage(organizationId: widget.organizationId),
          ),
        );
        break;
      case 'Expense':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                ExpenseAccountsPage(organizationId: widget.organizationId),
          ),
        );
        break;
      case 'Purchase Order':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                PurchaseOrders(organizationId: widget.organizationId),
          ),
        );
        break;
      case 'Vendor Payments':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                VendorsPayment(organizationId: widget.organizationId),
          ),
        );
        break;
      case 'Customer':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                CustomersSection(organizationId: widget.organizationId),
          ),
        );
        break;
      case 'Invoice':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                InvoiceSection(organizationId: widget.organizationId),
          ),
        );
        break;
      case 'Retail Invoice':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                RetailInvoiceSection(organizationId: widget.organizationId),
          ),
        );
        break;
      // case 'Design Bills':
      //   Navigator.push(
      //     context,
      //     MaterialPageRoute(
      //       builder: (_) =>
      //           DesignBillsPage(organizationId: widget.organizationId),
      //     ),
      //   );
      //   break;
      case 'Sales Order':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                SalesOrderPage(organizationId: widget.organizationId),
          ),
        );
        break;
      default:
        ToastHelper.showInfo('$option coming soon');
    }
  }

  // ── BUILD ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: _buildAppBar(r),
      body: SafeArea(
        child: BlocConsumer<BillsCubit, BillsState>(
          listener: (ctx, state) {
            if (state is BillsError) ToastHelper.showError(state.message);
            if (state is BillsLoaded) {
              setState(() {
                _currentPage = state.pagination['page'] ?? 1;
                _totalPages = state.pagination['totalPages'] ?? 1;
              });
            }
          },
          builder: (ctx, state) {
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _buildFilterCard(r)),
                if (state is BillsLoading)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.accentBlue,
                      ),
                    ),
                  )
                else if (state is BillsLoaded && state.bills.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _emptyBills(),
                  )
                else if (state is BillsLoaded)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((_, i) {
                        if (i < state.bills.length)
                          return _buildBillCard(state.bills[i], i, r);
                        return _buildPaginationRow(state.pagination, r);
                      }, childCount: state.bills.length + 1),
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
    bottom: PreferredSize(
      preferredSize: const Size.fromHeight(1),
      child: Container(
        height: 1,
        color: AppColors.borderColor.withOpacity(0.15),
      ),
    ),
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
        Text(
          'Bill Accounts',
          style: TextStyle(
            fontSize: r.getFontSize(17),
            fontWeight: FontWeight.w500,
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
              'Bill',
              style: TextStyle(color: AppColors.textMuted, fontSize: 11),
            ),
          ],
        ),
      ],
    ),
    actions: [
      // Menu
      GestureDetector(
        onTap: _showMenuSheet,
        child: Container(
          margin: const EdgeInsets.only(right: 6, top: 10, bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.borderColor.withOpacity(0.3)),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.menu_rounded, color: AppColors.accentBlue, size: 15),
              SizedBox(width: 4),
              Text(
                'Menu',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
      // Create Bill
      GestureDetector(
        onTap: () async {
          final res = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  CreateBillPage(organizationId: widget.organizationId),
            ),
          );
          if (res == true) _applyFilters();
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
                'Create Bill',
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

  // ── Filter Card ─────────────────────────────────────────────────────────────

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
          // Header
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
                        child: Text(
                          'Clear All${_activeFilterCount > 0 ? ' ($_activeFilterCount)' : ''}',
                          style: const TextStyle(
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
                  _sectionLabel('Search', Icons.search),
                  const SizedBox(height: 6),
                  _filterField(
                    controller: _searchCtrl,
                    hint: 'Bill number, vendor name...',
                    icon: Icons.search,
                    onSubmit: (_) => _applyFilters(),
                  ),
                  const SizedBox(height: 14),

                  // From CreatedAt Date
                  _sectionLabel(
                    'From CreatedAt Date',
                    Icons.calendar_month_outlined,
                  ),
                  const SizedBox(height: 6),
                  _dateField(
                    date: _fromCreatedAt,
                    onTap: () async {
                      final d = await _pickDate(_fromCreatedAt);
                      if (d != null) setState(() => _fromCreatedAt = d);
                    },
                  ),
                  const SizedBox(height: 12),

                  // To CreatedAt Date
                  _sectionLabel(
                    'To CreatedAt Date',
                    Icons.calendar_month_outlined,
                  ),
                  const SizedBox(height: 6),
                  _dateField(
                    date: _toCreatedAt,
                    onTap: () async {
                      final d = await _pickDate(_toCreatedAt);
                      if (d != null) setState(() => _toCreatedAt = d);
                    },
                  ),
                  const SizedBox(height: 12),

                  // From Bill Date
                  _sectionLabel(
                    'From Bill Date',
                    Icons.calendar_month_outlined,
                  ),
                  const SizedBox(height: 6),
                  _dateField(
                    date: _fromBillDate,
                    onTap: () async {
                      final d = await _pickDate(_fromBillDate);
                      if (d != null) setState(() => _fromBillDate = d);
                    },
                  ),
                  const SizedBox(height: 12),

                  // To Bill Date
                  _sectionLabel('To Bill Date', Icons.calendar_month_outlined),
                  const SizedBox(height: 6),
                  _dateField(
                    date: _toBillDate,
                    onTap: () async {
                      final d = await _pickDate(_toBillDate);
                      if (d != null) setState(() => _toBillDate = d);
                    },
                  ),
                  const SizedBox(height: 16),

                  // Amount Range
                  _sectionLabel('Amount Range', Icons.currency_rupee),
                  const SizedBox(height: 10),
                  // Slider
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: AppColors.accentBlue,
                      inactiveTrackColor: AppColors.bgItem,
                      thumbColor: AppColors.accentBlue,
                      overlayColor: AppColors.accentBlue.withOpacity(0.1),
                      rangeThumbShape: const RoundRangeSliderThumbShape(
                        enabledThumbRadius: 8,
                      ),
                      rangeTrackShape: const RoundedRectRangeSliderTrackShape(),
                    ),
                    child: RangeSlider(
                      values: RangeValues(_minAmount, _maxAmount),
                      min: _absoluteMin,
                      max: _absoluteMax,
                      divisions: 100,
                      onChanged: (v) => setState(() {
                        _minAmount = v.start;
                        _maxAmount = v.end;
                      }),
                    ),
                  ),
                  // Min / Max labels
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.bgItem,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.borderColor.withOpacity(0.2),
                            ),
                          ),
                          child: Column(
                            children: [
                              const Text(
                                'Min',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '₹${_minAmount.toInt()}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Container(
                          width: 16,
                          height: 1,
                          color: AppColors.borderColor.withOpacity(0.4),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.bgItem,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.borderColor.withOpacity(0.2),
                            ),
                          ),
                          child: Column(
                            children: [
                              const Text(
                                'Max',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '₹${_maxAmount.toInt()}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Sort By
                  _sectionLabel('Sort By', Icons.sort),
                  const SizedBox(height: 6),
                  _dropdownField(
                    value: _selectedSortBy,
                    items: _sortByOptions,
                    onChanged: (v) => setState(
                      () => _selectedSortBy = v ?? _sortByOptions.first,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Sort Order
                  _sectionLabel('Sort Order', Icons.swap_vert),
                  const SizedBox(height: 6),
                  _dropdownField(
                    value: _selectedSortOrder,
                    items: _sortOrderOptions,
                    onChanged: (v) => setState(
                      () => _selectedSortOrder = v ?? _sortOrderOptions.first,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Apply button
                  GestureDetector(
                    onTap: _applyFilters,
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

  Widget _sectionLabel(String label, IconData icon) {
    return Row(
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
  }

  Widget _filterField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required Function(String) onSubmit,
  }) => Container(
    decoration: BoxDecoration(
      color: AppColors.bgItem,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
    ),
    child: TextField(
      controller: controller,
      style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 13, color: AppColors.textMuted),
        prefixIcon: Icon(icon, size: 16, color: AppColors.textMuted),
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

  Widget _dateField({required DateTime? date, required VoidCallback onTap}) {
    return GestureDetector(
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
              date != null
                  ? DateFormat('dd-MM-yyyy').format(date)
                  : 'dd-mm-yyyy',
              style: TextStyle(
                fontSize: 13,
                color: date != null
                    ? AppColors.textPrimary
                    : AppColors.textMuted,
              ),
            ),
            Icon(
              Icons.calendar_today_outlined,
              size: 16,
              color: AppColors.textSecond,
            ),
          ],
        ),
      ),
    );
  }

  Widget _dropdownField({
    required String value,
    required List<String> items,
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
        items: items
            .map(
              (s) => DropdownMenuItem(
                value: s,
                child: Text(
                  s,
                  style: const TextStyle(
                    fontSize: 13,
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

  // ── Bill Card ──────────────────────────────────────────────────────────────

  Widget _buildBillCard(
    Map<String, dynamic> bill,
    int idx,
    ResponsiveHelper r,
  ) {
    final billDate = bill['billDate'] != null
        ? DateFormat('dd MMM yyyy').format(DateTime.parse(bill['billDate']))
        : '—';
    final createdAt = bill['createdAt'] != null
        ? DateFormat('dd MMM yyyy').format(DateTime.parse(bill['createdAt']))
        : '—';
    final amount = (bill['grandTotal'] ?? bill['totalAmount'] ?? 0).toDouble();
    final itemCount = (bill['items'] as List?)?.length ?? 0;
    final billNumber = bill['billNumber']?.toString() ?? '';
    final vendor = bill['vendorName'] ?? 'Unknown Vendor';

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
          onTap: () =>
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BillDetailsPage(billId: bill['_id'] ?? ''),
                ),
              ).then((res) {
                if (res == true) _applyFilters();
              }),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row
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
                          '${idx + 1}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.accentBlue,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Icon(
                      Icons.person,
                      size: 13,
                      color: AppColors.accentBlue,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        vendor,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (billNumber.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accentBlue.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          billNumber,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.accentBlue,
                          ),
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 10),
                const Divider(height: 1, color: Color(0xFFEEEEEE)),
                const SizedBox(height: 10),

                // Info chips
                Row(
                  children: [
                    _infoChip(
                      Icons.calendar_today_outlined,
                      'Bill Date',
                      billDate,
                    ),
                    const SizedBox(width: 12),
                    _infoChip(Icons.access_time_outlined, 'Created', createdAt),
                    const SizedBox(width: 12),
                    _infoChip(Icons.list_alt_outlined, 'Items', '$itemCount'),
                  ],
                ),

                const SizedBox(height: 10),
                const Divider(height: 1, color: Color(0xFFEEEEEE)),
                const SizedBox(height: 8),

                // Amount + delete
                Row(
                  children: [
                    ShaderMask(
                      shaderCallback: (b) => AppColors.gradient.createShader(b),
                      child: Text(
                        '₹${amount.toStringAsFixed(2)}',
                        style: const TextStyle(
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
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () =>
                          _confirmDelete(bill['_id']?.toString() ?? ''),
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
                style: const TextStyle(fontSize: 9, color: AppColors.textMuted),
              ),
              Text(
                value,
                style: const TextStyle(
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

  Widget _emptyBills() => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ShaderMask(
          shaderCallback: (b) => AppColors.gradient.createShader(b),
          child: const Icon(
            Icons.receipt_long_outlined,
            size: 52,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'No Bills Found',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Tap Create Bill to add one',
          style: TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
      ],
    ),
  );

  Widget _buildPaginationRow(
    Map<String, dynamic> pagination,
    ResponsiveHelper r,
  ) {
    final cur = pagination['page'] ?? 1;
    final total = pagination['totalPages'] ?? 1;
    if (total <= 1) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _pageBtn(Icons.chevron_left_rounded, cur > 1, () {
            context.read<BillsCubit>().fetchBills(
              organizationId: widget.organizationId,
              page: cur - 1,
            );
          }),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text(
              '$cur / $total',
              style: const TextStyle(fontSize: 13, color: AppColors.textSecond),
            ),
          ),
          _pageBtn(Icons.chevron_right_rounded, cur < total, () {
            context.read<BillsCubit>().fetchBills(
              organizationId: widget.organizationId,
              page: cur + 1,
            );
          }),
        ],
      ),
    );
  }

  Widget _pageBtn(IconData icon, bool enabled, VoidCallback onTap) =>
      GestureDetector(
        onTap: enabled ? onTap : null,
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: enabled ? AppColors.bgCard : AppColors.bgItem,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
          ),
          child: Icon(
            icon,
            size: 18,
            color: enabled ? AppColors.accentBlue : AppColors.textMuted,
          ),
        ),
      );

  Future<void> _confirmDelete(String id) async {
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
                'Delete Bill?',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Are you sure you want to delete this bill?',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.textSecond),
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
      await context.read<BillsCubit>().deleteBill(id);
      _applyFilters();
    }
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// MENU BOTTOM SHEET
// ═══════════════════════════════════════════════════════════════════════════

class _MenuBottomSheet extends StatelessWidget {
  final Function(String) onNavigate;
  const _MenuBottomSheet({required this.onNavigate});

  static const _sections = [
    {
      'title': 'Sales Transactions',
      'items': [
        {'label': 'Invoice', 'icon': Icons.description_outlined},
        {'label': 'Retail Invoice', 'icon': Icons.store_outlined},
        {'label': 'Sales Order', 'icon': Icons.shopping_cart_outlined},
        {'label': 'Purchase Order', 'icon': Icons.inventory_outlined},
      ],
    },
    {
      'title': 'Expense Transactions',
      'items': [
        {'label': 'Expense', 'icon': Icons.money_off_outlined},
        {'label': 'Design Bills', 'icon': Icons.design_services_outlined},
        {'label': 'Vendor Payments', 'icon': Icons.credit_card_outlined},
      ],
    },
    {
      'title': 'Office Records',
      'items': [
        {'label': 'Customer', 'icon': Icons.people_outline},
        {'label': 'Vendor', 'icon': Icons.person_outline},
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 16, 0),
            child: Column(
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.borderColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        gradient: AppColors.gradient,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Icon(
                        Icons.grid_view_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'Accounts',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: AppColors.bgCard,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.borderColor.withOpacity(0.2),
                          ),
                        ),
                        child: const Icon(
                          Icons.close,
                          size: 15,
                          color: AppColors.textSecond,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(height: 1, color: Color(0xFFEEEEEE)),
              ],
            ),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _sections.map((section) {
                final title = section['title'] as String;
                final items = section['items'] as List<Map<String, dynamic>>;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        title.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textMuted,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                    GridView.count(
                      crossAxisCount: 3,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 1.1,
                      children: items.map((item) {
                        return GestureDetector(
                          onTap: () => onNavigate(item['label'] as String),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.borderColor.withOpacity(0.15),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.03),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: AppColors.accentBlue.withOpacity(
                                      0.08,
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    item['icon'] as IconData,
                                    color: AppColors.accentBlue,
                                    size: 18,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  item['label'] as String,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
