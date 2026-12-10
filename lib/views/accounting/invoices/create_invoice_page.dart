import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/services/accounting/customers/customer_section_apis.dart';
import 'package:vertical_living/services/accounting/invoice/invoice_page_apis.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';

class CreateInvoicePage extends StatefulWidget {
  final String organizationId;
  const CreateInvoicePage({Key? key, required this.organizationId})
    : super(key: key);

  @override
  _CreateInvoicePageState createState() => _CreateInvoicePageState();
}

class _CreateInvoicePageState extends State<CreateInvoicePage> {
  final _formKey = GlobalKey<FormState>();

  // Customer
  String? _selectedCustomerId;
  String _selectedCustomerName = '';
  bool _useManualCustomerName = false;
  final _manualCustomerNameCtrl = TextEditingController();

  // Fields
  final _salesPersonCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();
  final _customerNotesCtrl = TextEditingController();
  final _termsAndConditionsCtrl = TextEditingController();
  final _accountsReceivableCtrl = TextEditingController();
  final _discountCtrl = TextEditingController(text: '0');
  final _taxCtrl = TextEditingController(text: '0');

  DateTime _invoiceDate = DateTime.now();
  DateTime _dueDate = DateTime.now().add(const Duration(days: 10));

  String? _selectedProjectId;

  List<Map<String, dynamic>> _items = [];
  List<Map<String, dynamic>> _customers = [];
  List<Map<String, dynamic>> _projects = [];

  bool _loadingCustomers = true;
  bool _loadingProjects = false;
  bool _submitting = false;

  static const List<String> _unitOptions = [
    'nos',
    'pieces',
    'litre',
    'dozens',
    'kg',
    'mm',
    'cm',
    'meter',
    'feet',
    'inch',
    'sqft',
    'sqmm',
    'packet',
    'roll',
    'sheet',
    'set',
    'coil',
    'pair',
    'gram',
  ];

  // ── Computed ───────────────────────────────────────────────────────────────
  double get _subtotal =>
      _items.fold(0.0, (s, i) => s + (i['totalCost'] as num).toDouble());
  double get _discountPercent => double.tryParse(_discountCtrl.text) ?? 0;
  double get _taxPercent => double.tryParse(_taxCtrl.text) ?? 0;
  double get _discountAmount => _subtotal * _discountPercent / 100;
  double get _taxAmount => (_subtotal - _discountAmount) * _taxPercent / 100;
  double get _grandTotal => _subtotal - _discountAmount + _taxAmount;

  @override
  void initState() {
    super.initState();
    _loadCustomers();
    _loadProjects();
  }

  @override
  void dispose() {
    _manualCustomerNameCtrl.dispose();
    _salesPersonCtrl.dispose();
    _remarksCtrl.dispose();
    _customerNotesCtrl.dispose();
    _termsAndConditionsCtrl.dispose();
    _accountsReceivableCtrl.dispose();
    _discountCtrl.dispose();
    _taxCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadCustomers() async {
    try {
      final response = await CustomerSectionApiService.getAllCustomerNames(
        widget.organizationId,
      );
      if (mounted) {
        setState(() {
          _customers = response.success
              ? List<Map<String, dynamic>>.from(response.data ?? [])
              : [];
          _loadingCustomers = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loadingCustomers = false);
    }
  }

  Future<void> _loadProjects() async {
    setState(() => _loadingProjects = true);
    try {
      final response = await ApiService().getProjects(widget.organizationId);
      if (mounted) {
        setState(() {
          _projects = response.success && response.data != null
              ? response.data!
                    .map<Map<String, dynamic>>(
                      (p) => {
                        '_id': p['_id']?.toString() ?? '',
                        'projectName':
                            p['projectName']?.toString() ??
                            p['name']?.toString() ??
                            'Unnamed',
                      },
                    )
                    .toList()
              : [];
          _loadingProjects = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loadingProjects = false);
    }
  }

  Future<void> _pickDate(bool isInvoiceDate) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isInvoiceDate ? _invoiceDate : _dueDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (ctx, child) => Theme(
        data: ThemeData.light().copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.accentBlue),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => isInvoiceDate ? _invoiceDate = picked : _dueDate = picked);
    }
  }

  Future<void> _createInvoice() async {
    if (_submitting) return;
    if (_formKey.currentState?.validate() != true) return;
    if (_items.isEmpty) {
      _showSnack('Please add at least one item');
      return;
    }
    final customerName = _useManualCustomerName
        ? _manualCustomerNameCtrl.text.trim()
        : _selectedCustomerName;
    if (customerName.isEmpty) {
      _showSnack('Please select or enter a customer name');
      return;
    }

    setState(() => _submitting = true);
    try {
      final invoiceData = {
        'organizationId': widget.organizationId,
        if (!_useManualCustomerName && _selectedCustomerId != null)
          'customerId': _selectedCustomerId,
        'customerName': customerName,
        if (_selectedProjectId != null) 'projectId': _selectedProjectId,
        if (_accountsReceivableCtrl.text.trim().isNotEmpty)
          'accountsReceivable': _accountsReceivableCtrl.text.trim(),
        if (_salesPersonCtrl.text.trim().isNotEmpty)
          'salesPerson': _salesPersonCtrl.text.trim(),
        if (_remarksCtrl.text.trim().isNotEmpty)
          'subject': _remarksCtrl.text.trim(),
        'invoiceDate': DateFormat('yyyy-MM-dd').format(_invoiceDate),
        'dueDate': DateFormat('yyyy-MM-dd').format(_dueDate),
        'items': _items
            .map(
              (i) => {
                'itemName': i['itemName'],
                'quantity': i['quantity'],
                'rate': i['rate'],
                'unit': i['unit'],
                'totalCost': i['totalCost'],
              },
            )
            .toList(),
        if (_discountPercent > 0) 'discountPercentage': _discountPercent,
        if (_taxPercent > 0) 'taxPercentage': _taxPercent,
        if (_customerNotesCtrl.text.trim().isNotEmpty)
          'customerNotes': _customerNotesCtrl.text.trim(),
        if (_termsAndConditionsCtrl.text.trim().isNotEmpty)
          'termsAndConditions': _termsAndConditionsCtrl.text.trim(),
      };

      final response = await InvoiceSectionApiService.createInvoice(
        invoiceData,
      );

      if (response.success) {
        if (mounted) Navigator.of(context).pop(true);
      } else {
        _showSnack(response.message);
      }
    } catch (e) {
      _showSnack('Error: $e');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.textSecond,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(r.getSpacing(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInvoiceDetailsSection(r),
                const SizedBox(height: 14),
                _buildItemsSection(r),
                const SizedBox(height: 14),
                _buildDiscountTaxSection(r),
                const SizedBox(height: 14),
                _buildSummarySection(r),
                const SizedBox(height: 14),
                _buildCustomerNotesSection(r),
                const SizedBox(height: 14),
                _buildTermsSection(r),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar() => AppBar(
    backgroundColor: AppColors.bgSurface,
    elevation: 0,
    surfaceTintColor: Colors.transparent,
    bottom: PreferredSize(
      preferredSize: const Size.fromHeight(1),
      child: Container(
        height: 1,
        color: AppColors.borderColor.withOpacity(0.2),
      ),
    ),
    leading: IconButton(
      icon: const Icon(
        Icons.arrow_back_ios_new_rounded,
        color: AppColors.textPrimary,
        size: 18,
      ),
      onPressed: () => Navigator.of(context).pop(false),
    ),
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Create Invoice',
          style: TextStyle(
            fontSize: ResponsiveHelper(context).getFontSize(17),
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          'Fill in details',
          style: TextStyle(color: AppColors.textMuted, fontSize: 11),
        ),
      ],
    ),
    actions: [
      Padding(
        padding: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: _submitting ? null : AppColors.gradient,
            color: _submitting ? AppColors.bgItem : null,
            borderRadius: BorderRadius.circular(8),
          ),
          child: ElevatedButton(
            onPressed: _submitting ? null : _createInvoice,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: _submitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Text(
                    'Create Invoice',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
        child: ElevatedButton(
          onPressed: () => Navigator.of(context).pop(false),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.bgItem,
            shadowColor: Colors.transparent,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text(
            'Cancel',
            style: TextStyle(
              color: AppColors.textSecond,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    ],
  );

  // ── Invoice Details ────────────────────────────────────────────────────────

  Widget _buildInvoiceDetailsSection(ResponsiveHelper r) {
    return _card(
      r: r,
      icon: Icons.description_outlined,
      title: 'Invoice Details',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Customer dropdown + Manual toggle
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Customer', r),
                    const SizedBox(height: 6),
                    _loadingCustomers
                        ? const LinearProgressIndicator(
                            color: AppColors.accentBlue,
                            backgroundColor: AppColors.bgItem,
                          )
                        : _styledDropdown(
                            enabled: !_useManualCustomerName,
                            child: DropdownButton<String>(
                              value: _selectedCustomerId ?? '',
                              isExpanded: true,
                              dropdownColor: AppColors.bgSurface,
                              style: TextStyle(
                                fontSize: r.getFontSize(13),
                                color: AppColors.textPrimary,
                              ),
                              icon: Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: _useManualCustomerName
                                    ? AppColors.textMuted
                                    : AppColors.accentBlue,
                                size: 20,
                              ),
                              onChanged: _useManualCustomerName
                                  ? null
                                  : (v) => setState(() {
                                      _selectedCustomerId =
                                          (v == null || v.isEmpty) ? null : v;
                                      if (v == null || v.isEmpty) {
                                        _selectedCustomerName = '';
                                      } else {
                                        final found = _customers.firstWhere(
                                          (c) => c['_id'] == v,
                                          orElse: () => {},
                                        );
                                        _selectedCustomerName =
                                            found['customerName'] ?? '';
                                      }
                                    }),
                              items: [
                                DropdownMenuItem(
                                  value: '',
                                  child: Text(
                                    'Select Customer',
                                    style: TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: r.getFontSize(13),
                                    ),
                                  ),
                                ),
                                ..._customers.map(
                                  (c) => DropdownMenuItem(
                                    value: c['_id']?.toString() ?? '',
                                    child: Text(
                                      c['customerName'] ?? 'Unknown',
                                      style: TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: r.getFontSize(13),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SizedBox(
                          width: 18,
                          height: 18,
                          child: Checkbox(
                            value: _useManualCustomerName,
                            activeColor: AppColors.accentBlue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                            onChanged: (v) => setState(() {
                              _useManualCustomerName = v ?? false;
                              if (_useManualCustomerName) {
                                _selectedCustomerId = null;
                                _selectedCustomerName = '';
                              } else {
                                _manualCustomerNameCtrl.clear();
                              }
                            }),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Manual Entry',
                          style: TextStyle(
                            fontSize: r.getFontSize(12),
                            color: AppColors.textSecond,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _manualCustomerNameCtrl,
                      enabled: _useManualCustomerName,
                      style: TextStyle(
                        fontSize: r.getFontSize(13),
                        color: AppColors.textPrimary,
                      ),
                      decoration: _inputDec('Enter customer name', r),
                      validator: (s) {
                        if (_useManualCustomerName &&
                            (s == null || s.trim().isEmpty))
                          return 'Enter customer name';
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Sales Person + Accounts Receivable
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Sales Person', r),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _salesPersonCtrl,
                      style: TextStyle(
                        fontSize: r.getFontSize(13),
                        color: AppColors.textPrimary,
                      ),
                      decoration: _inputDec('Sales person name', r),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Accounts Receivable', r),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _accountsReceivableCtrl,
                      style: TextStyle(
                        fontSize: r.getFontSize(13),
                        color: AppColors.textPrimary,
                      ),
                      decoration: _inputDec('e.g. Accounts Receivable', r),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Remarks
          _fieldLabel('Remarks / Subject', r),
          const SizedBox(height: 6),
          TextFormField(
            controller: _remarksCtrl,
            style: TextStyle(
              fontSize: r.getFontSize(13),
              color: AppColors.textPrimary,
            ),
            decoration: _inputDec('Add remarks or subject', r),
          ),
          const SizedBox(height: 12),

          // Invoice Date + Due Date
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Invoice Date', r),
                    const SizedBox(height: 6),
                    _datePickerWidget(
                      label: 'Invoice Date',
                      date: _invoiceDate,
                      onTap: () => _pickDate(true),
                      r: r,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Due Date', r),
                    const SizedBox(height: 6),
                    _datePickerWidget(
                      label: 'Due Date',
                      date: _dueDate,
                      onTap: () => _pickDate(false),
                      r: r,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Project only (Terms removed)
          _fieldLabel('Project (Optional)', r),
          const SizedBox(height: 6),
          _loadingProjects
              ? const LinearProgressIndicator(
                  color: AppColors.accentBlue,
                  backgroundColor: AppColors.bgItem,
                )
              : _styledDropdown(
                  child: DropdownButton<String>(
                    value: _selectedProjectId,
                    isExpanded: true,
                    dropdownColor: AppColors.bgSurface,
                    hint: Text(
                      'Select Project',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: r.getFontSize(13),
                      ),
                    ),
                    style: TextStyle(
                      fontSize: r.getFontSize(13),
                      color: AppColors.textPrimary,
                    ),
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.accentBlue,
                      size: 20,
                    ),
                    items: [
                      DropdownMenuItem<String>(
                        value: null,
                        child: Text(
                          'Select Project',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: r.getFontSize(13),
                          ),
                        ),
                      ),
                      ..._projects.map(
                        (p) => DropdownMenuItem<String>(
                          value: p['_id']?.toString() ?? '',
                          child: Text(
                            p['projectName']?.toString() ?? 'Unknown',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: r.getFontSize(13),
                            ),
                          ),
                        ),
                      ),
                    ],
                    onChanged: (v) => setState(() => _selectedProjectId = v),
                  ),
                ),
        ],
      ),
    );
  }

  // ── Items ──────────────────────────────────────────────────────────────────

  Widget _buildItemsSection(ResponsiveHelper r) {
    return _card(
      r: r,
      icon: Icons.list_alt_rounded,
      title: 'Invoice Items *',
      trailing: GestureDetector(
        onTap: _addItem,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            gradient: AppColors.gradient,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.add, size: 14, color: Colors.white),
              const SizedBox(width: 4),
              Text(
                'Add Item',
                style: TextStyle(
                  fontSize: r.getFontSize(12),
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
      child: _items.isEmpty
          ? Container(
              padding: const EdgeInsets.symmetric(vertical: 28),
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.borderColor.withOpacity(0.2),
                ),
              ),
              child: Center(
                child: Column(
                  children: [
                    const Icon(
                      Icons.inbox_outlined,
                      size: 36,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No items added yet.\nTap "Add Item" to get started.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: r.getFontSize(12),
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                ...List.generate(_items.length, (i) => _itemCard(i, r)),
                // Subtotal bar
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Subtotal',
                        style: TextStyle(
                          fontSize: r.getFontSize(13),
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withOpacity(0.85),
                        ),
                      ),
                      Text(
                        '₹${_subtotal.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: r.getFontSize(15),
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  void _addItem() => setState(
    () => _items.add({
      'itemName': '',
      'quantity': 1.0,
      'rate': 0.0,
      'totalCost': 0.0,
      'unit': 'nos',
    }),
  );

  void _removeItem(int i) => setState(() => _items.removeAt(i));

  void _updateTotal(int index) {
    setState(() {
      final qty = (_items[index]['quantity'] as num).toDouble();
      final rate = (_items[index]['rate'] as num).toDouble();
      _items[index]['totalCost'] = qty * rate;
    });
  }

  /// Each item is now a self-contained card with labeled rows — no cramping.
  Widget _itemCard(int index, ResponsiveHelper r) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Card header: Item # + delete ──────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.bgItem,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Item ${index + 1}',
                  style: TextStyle(
                    fontSize: r.getFontSize(13),
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => _removeItem(index),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      size: 16,
                      color: Colors.redAccent,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Fields ────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Item Name (full width)
                _fieldLabel('Item Name', r),
                const SizedBox(height: 6),
                TextFormField(
                  initialValue: _items[index]['itemName'],
                  style: TextStyle(
                    fontSize: r.getFontSize(13),
                    color: AppColors.textPrimary,
                  ),
                  decoration: _inputDec('Enter item name', r),
                  onChanged: (v) => _items[index]['itemName'] = v,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 10),

                // Unit (full width dropdown)
                _fieldLabel('Unit', r),
                const SizedBox(height: 6),
                _styledDropdown(
                  child: DropdownButton<String>(
                    value: _items[index]['unit'] ?? 'nos',
                    isExpanded: true,
                    dropdownColor: AppColors.bgSurface,
                    style: TextStyle(
                      fontSize: r.getFontSize(13),
                      color: AppColors.textPrimary,
                    ),
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.accentBlue,
                      size: 20,
                    ),
                    items: _unitOptions
                        .map(
                          (u) => DropdownMenuItem(
                            value: u,
                            child: Text(
                              u,
                              style: TextStyle(
                                fontSize: r.getFontSize(13),
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => _items[index]['unit'] = v),
                  ),
                ),
                const SizedBox(height: 10),

                // Quantity + Rate side by side (each half-width, clearly labeled)
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _fieldLabel('Quantity', r),
                          const SizedBox(height: 6),
                          TextFormField(
                            initialValue: _items[index]['quantity'].toString(),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            style: TextStyle(
                              fontSize: r.getFontSize(14),
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                            decoration: _inputDecWithPrefix('Qty', r),
                            onChanged: (v) {
                              _items[index]['quantity'] =
                                  double.tryParse(v) ?? 0;
                              _updateTotal(index);
                            },
                            validator: (v) {
                              final n = double.tryParse(v ?? '');
                              return (n == null || n <= 0) ? 'Required' : null;
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _fieldLabel('Rate (₹)', r),
                          const SizedBox(height: 6),
                          TextFormField(
                            initialValue: _items[index]['rate'].toString(),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            style: TextStyle(
                              fontSize: r.getFontSize(14),
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                            decoration: _inputDecWithPrefix('₹', r),
                            onChanged: (v) {
                              _items[index]['rate'] = double.tryParse(v) ?? 0;
                              _updateTotal(index);
                            },
                            validator: (v) {
                              final n = double.tryParse(v ?? '');
                              return (n == null || n < 0) ? 'Required' : null;
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Total Cost (read-only, highlighted)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accentBlue.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.accentBlue.withOpacity(0.2),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Cost',
                        style: TextStyle(
                          fontSize: r.getFontSize(12),
                          color: AppColors.textSecond,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '₹${(_items[index]['totalCost'] as num).toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: r.getFontSize(15),
                          fontWeight: FontWeight.w800,
                          color: AppColors.accentBlue,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Discount & Tax ─────────────────────────────────────────────────────────

  Widget _buildDiscountTaxSection(ResponsiveHelper r) => _card(
    r: r,
    icon: Icons.percent_rounded,
    title: 'Discount & Tax',
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _fieldLabel('Discount (%)', r),
              const SizedBox(height: 6),
              TextFormField(
                controller: _discountCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: TextStyle(
                  fontSize: r.getFontSize(13),
                  color: AppColors.textPrimary,
                ),
                decoration: _inputDec('0', r),
                onChanged: (_) => setState(() {}),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _fieldLabel('Tax (%)', r),
              const SizedBox(height: 6),
              TextFormField(
                controller: _taxCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: TextStyle(
                  fontSize: r.getFontSize(13),
                  color: AppColors.textPrimary,
                ),
                decoration: _inputDec('0', r),
                onChanged: (_) => setState(() {}),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  // ── Summary ────────────────────────────────────────────────────────────────

  Widget _buildSummarySection(ResponsiveHelper r) {
    return Container(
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
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            decoration: BoxDecoration(
              color: AppColors.bgItem,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(14),
                topRight: Radius.circular(14),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.summarize_outlined,
                  color: AppColors.textSecond,
                  size: 17,
                ),
                const SizedBox(width: 8),
                Text(
                  'Invoice Summary',
                  style: TextStyle(
                    fontSize: r.getFontSize(14),
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _sumRow('Subtotal:', '₹${_subtotal.toStringAsFixed(2)}', r),
                if (_discountPercent > 0)
                  _sumRow(
                    'Discount (${_discountPercent.toStringAsFixed(1)}%):',
                    '-₹${_discountAmount.toStringAsFixed(2)}',
                    r,
                    valueColor: Colors.green,
                  ),
                if (_taxPercent > 0)
                  _sumRow(
                    'Tax (${_taxPercent.toStringAsFixed(1)}%):',
                    '₹${_taxAmount.toStringAsFixed(2)}',
                    r,
                  ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Grand Total:',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: r.getFontSize(15),
                        ),
                      ),
                      Text(
                        '₹${_grandTotal.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: r.getFontSize(18),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sumRow(
    String label,
    String value,
    ResponsiveHelper r, {
    Color? valueColor,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: r.getFontSize(13),
            color: AppColors.textSecond,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: r.getFontSize(13),
            fontWeight: FontWeight.w600,
            color: valueColor ?? AppColors.textPrimary,
          ),
        ),
      ],
    ),
  );

  // ── Customer Notes ─────────────────────────────────────────────────────────

  Widget _buildCustomerNotesSection(ResponsiveHelper r) => _card(
    r: r,
    icon: Icons.sticky_note_2_outlined,
    title: 'Customer Notes',
    child: TextFormField(
      controller: _customerNotesCtrl,
      style: TextStyle(
        fontSize: r.getFontSize(13),
        color: AppColors.textPrimary,
      ),
      decoration: _inputDec('Add any notes for the customer...', r),
      maxLines: 4,
      minLines: 2,
    ),
  );

  // ── Terms & Conditions ─────────────────────────────────────────────────────

  Widget _buildTermsSection(ResponsiveHelper r) => _card(
    r: r,
    icon: Icons.gavel_outlined,
    title: 'Terms & Conditions',
    child: TextFormField(
      controller: _termsAndConditionsCtrl,
      style: TextStyle(
        fontSize: r.getFontSize(13),
        color: AppColors.textPrimary,
      ),
      decoration: _inputDec('Enter terms and conditions...', r),
      maxLines: 4,
      minLines: 2,
    ),
  );

  // ── Shared helpers ─────────────────────────────────────────────────────────

  Widget _datePickerWidget({
    required String label,
    required DateTime date,
    required VoidCallback onTap,
    required ResponsiveHelper r,
  }) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.event_rounded,
            size: 16,
            color: AppColors.accentBlue,
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: r.getFontSize(10),
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                DateFormat('dd-MM-yyyy').format(date),
                style: TextStyle(
                  fontSize: r.getFontSize(13),
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _styledDropdown({required Widget child, bool enabled = true}) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: enabled ? AppColors.bgCard : AppColors.bgItem,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
        ),
        child: DropdownButtonHideUnderline(child: child),
      );

  Widget _fieldLabel(String label, ResponsiveHelper r) => Text(
    label,
    style: TextStyle(
      fontSize: r.getFontSize(12),
      fontWeight: FontWeight.w600,
      color: AppColors.textMuted,
    ),
  );

  Widget _card({
    required ResponsiveHelper r,
    required IconData icon,
    required String title,
    required Widget child,
    Widget? trailing,
  }) => Container(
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.bgItem,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(14),
              topRight: Radius.circular(14),
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.textSecond, size: 17),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: r.getFontSize(14),
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              if (trailing != null) ...[const Spacer(), trailing],
            ],
          ),
        ),
        Padding(padding: const EdgeInsets.all(14), child: child),
      ],
    ),
  );

  InputDecoration _inputDec(String hint, ResponsiveHelper r) => InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(
      fontSize: r.getFontSize(13),
      color: AppColors.textMuted,
    ),
    filled: true,
    fillColor: AppColors.bgCard,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.accentBlue, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Colors.redAccent, width: 1),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
    ),
    errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 10),
  );

  /// Input decoration with a prefix label (for Qty / Rate fields)
  InputDecoration _inputDecWithPrefix(String prefix, ResponsiveHelper r) =>
      InputDecoration(
        prefixText: '$prefix  ',
        prefixStyle: TextStyle(
          fontSize: r.getFontSize(13),
          color: AppColors.textMuted,
          fontWeight: FontWeight.w500,
        ),
        hintText: '0',
        hintStyle: TextStyle(
          fontSize: r.getFontSize(13),
          color: AppColors.textMuted,
        ),
        filled: true,
        fillColor: AppColors.bgCard,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.accentBlue, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
        ),
        errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 10),
      );
}
