import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';

import '../../../services/accounting/expense_service.dart';

class ExpenseDetailsPage extends StatefulWidget {
  final String expenseId;
  final VoidCallback? onUpdate;

  const ExpenseDetailsPage({super.key, required this.expenseId, this.onUpdate});

  @override
  State<ExpenseDetailsPage> createState() => _ExpenseDetailsPageState();
}

class _ExpenseDetailsPageState extends State<ExpenseDetailsPage> {
  // ── State ──────────────────────────────────────────────────────────────────
  bool _loading = true;
  bool _editing = false;
  bool _saving = false;
  Map<String, dynamic>? _data;

  // ── Controllers ────────────────────────────────────────────────────────────
  final _amountCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _vendorNameCtrl = TextEditingController();

  // ── Edit state ─────────────────────────────────────────────────────────────
  String? _selectedVendorId;
  String _selectedPaymentMethod = 'Cash';
  DateTime? _expenseDate;
  DateTime? _dueDate;

  static const List<String> _paymentMethods = [
    'Cash',
    'Bank Transfer',
    'Credit Card',
    'Debit Card',
    'Check',
    'UPI',
    'Other',
  ];

  // ── Lifecycle ──────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _notesCtrl.dispose();
    _vendorNameCtrl.dispose();
    super.dispose();
  }

  // ── Data ───────────────────────────────────────────────────────────────────
  Future<void> _fetchDetails() async {
    setState(() => _loading = true);
    try {
      final response = await ExpenseService.getSingleExpense(
        id: widget.expenseId,
      );
      if (response.success && response.data != null) {
        _data = response.data;
        _populateFields();
      } else {
        _showSnack(response.message ?? 'Failed to load', isError: true);
      }
    } catch (e) {
      _showSnack('Error: $e', isError: true);
    } finally {
      setState(() => _loading = false);
    }
  }

  void _populateFields() {
    if (_data == null) return;
    _amountCtrl.text = (_data!['amount'] ?? 0).toString();
    _notesCtrl.text = _data!['notes'] ?? '';
    _vendorNameCtrl.text = _data!['vendorName'] ?? '';
    _selectedVendorId = _data!['vendorId'] is Map
        ? _data!['vendorId']['_id']
        : _data!['vendorId'];

    final rawDate = _data!['dateOfPayment'] ?? _data!['expenseDate'];
    if (rawDate != null) {
      try {
        _expenseDate = DateTime.parse(rawDate);
      } catch (_) {}
    }
    if (_data!['dueDate'] != null) {
      try {
        _dueDate = DateTime.parse(_data!['dueDate']);
      } catch (_) {}
    }

    final payThrough = _data!['paidThrough'] ?? _data!['payThrough'] ?? '';
    _selectedPaymentMethod = _paymentMethods.contains(payThrough)
        ? payThrough
        : 'Cash';
  }

  // ── Actions ────────────────────────────────────────────────────────────────
  Future<void> _syncToPayments() async {
    setState(() => _saving = true);
    try {
      final response = await ExpenseService.syncToPayments(
        expenseId: widget.expenseId,
      );
      if (response.success) {
        ToastHelper.showSuccess('Synced to Payments');
        await _fetchDetails();
        widget.onUpdate?.call();
      } else {
        _showSnack(response.message, isError: true);
      }
    } catch (e) {
      _showSnack('Sync failed: $e', isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _saveExpense() async {
    setState(() => _saving = true);
    try {
      final amount = double.tryParse(_amountCtrl.text.trim()) ?? 0;
      if (amount <= 0) {
        _showSnack('Amount must be greater than 0', isError: true);
        return;
      }

      final response = await ExpenseService.updateExpense(
        id: widget.expenseId,
        amount: amount,
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        vendorName: _vendorNameCtrl.text.trim(),
        vendorId: _selectedVendorId,
        paidThrough: _selectedPaymentMethod,
        expenseDate: _expenseDate?.toIso8601String(),
        dueDate: _dueDate?.toIso8601String(),
      );

      if (response.success) {
        ToastHelper.showSuccess('Expense updated successfully');
        setState(() => _editing = false);
        await _fetchDetails();
        widget.onUpdate?.call();
      } else {
        _showSnack(response.message, isError: true);
      }
    } catch (e) {
      _showSnack('Update failed: $e', isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red.shade600 : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<void> _pickDate(bool isExpenseDate) async {
    final initial = isExpenseDate
        ? (_expenseDate ?? DateTime.now())
        : (_dueDate ?? DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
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
      setState(() => isExpenseDate ? _expenseDate = picked : _dueDate = picked);
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: _buildAppBar(r),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.accentBlue),
            )
          : _data == null
          ? _buildErrorState(r)
          : SingleChildScrollView(
              padding: EdgeInsets.all(r.getSpacing(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildExpenseInfoCard(r),
                  const SizedBox(height: 14),
                  _buildAmountCard(r),
                  const SizedBox(height: 14),
                  _buildPaymentCard(r),
                  const SizedBox(height: 14),
                  _buildNotesCard(r),
                  const SizedBox(height: 24),
                ],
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
    leading: IconButton(
      icon: const Icon(
        Icons.arrow_back_ios_new_rounded,
        color: AppColors.textPrimary,
        size: 18,
      ),
      onPressed: () => Navigator.pop(context, true),
    ),
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Expense Details',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          _data?['expenseNumber'] ?? _data?['invoiceNumber'] ?? 'View expense',
          style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
        ),
      ],
    ),
    actions: [
      if (_data != null) ...[
        // Sync button
        Padding(
          padding: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: _data!['isSyncWithPaymentsSection'] == true
                  ? null
                  : AppColors.gradient,
              color: _data!['isSyncWithPaymentsSection'] == true
                  ? AppColors.bgItem
                  : null,
              borderRadius: BorderRadius.circular(8),
            ),
            child: ElevatedButton(
              onPressed:
                  (_data!['isSyncWithPaymentsSection'] == true || _saving)
                  ? null
                  : _syncToPayments,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                _data!['isSyncWithPaymentsSection'] == true
                    ? 'Synced'
                    : 'Send To Payments',
                style: TextStyle(
                  color: _data!['isSyncWithPaymentsSection'] == true
                      ? AppColors.textMuted
                      : Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),

        // Edit / Save button
        Padding(
          padding: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: _saving ? null : AppColors.gradient,
              color: _saving ? AppColors.bgItem : null,
              borderRadius: BorderRadius.circular(8),
            ),
            child: ElevatedButton.icon(
              onPressed: _saving
                  ? null
                  : () {
                      if (_editing) {
                        _saveExpense();
                      } else {
                        setState(() => _editing = true);
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: _saving
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Icon(
                      _editing ? Icons.save_rounded : Icons.edit_rounded,
                      size: 14,
                      color: _saving ? AppColors.textMuted : Colors.white,
                    ),
              label: Text(
                _editing ? 'Save' : 'Edit',
                style: TextStyle(
                  color: _saving ? AppColors.textMuted : Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),

        // Cancel edit
        if (_editing)
          Padding(
            padding: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
            child: ElevatedButton(
              onPressed: () => setState(() {
                _editing = false;
                _populateFields();
              }),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.bgItem,
                shadowColor: Colors.transparent,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: AppColors.textSecond,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    ],
  );

  // ── Error state ────────────────────────────────────────────────────────────
  Widget _buildErrorState(ResponsiveHelper r) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 56, color: Colors.redAccent),
          const SizedBox(height: 16),
          const Text(
            'Failed to load expense',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: _fetchDetails,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Retry',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  // ── Section: Expense Info ──────────────────────────────────────────────────
  Widget _buildExpenseInfoCard(ResponsiveHelper r) {
    final synced = _data!['isSyncWithPaymentsSection'] == true;
    return _card(
      r: r,
      icon: Icons.store_outlined,
      title: 'Vendor & Expense Info',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Vendor Name', r),
                    const SizedBox(height: 6),
                    _editing
                        ? TextFormField(
                            controller: _vendorNameCtrl,
                            style: TextStyle(
                              fontSize: r.getFontSize(13),
                              color: AppColors.textPrimary,
                            ),
                            decoration: _inputDec('Vendor name', r),
                          )
                        : _readonlyChip(
                            _data!['vendorName'] ?? '-',
                            r,
                            icon: Icons.person_outline,
                          ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Expense Number', r),
                    const SizedBox(height: 6),
                    _readonlyChip(
                      _data!['expenseNumber'] ?? _data!['invoiceNumber'] ?? '-',
                      r,
                      icon: Icons.tag_rounded,
                      accentColor: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              // Sync status chip
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: synced
                      ? AppColors.accentBlue.withOpacity(0.1)
                      : Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: synced
                        ? AppColors.accentBlue.withOpacity(0.3)
                        : Colors.orange.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      synced
                          ? Icons.check_circle_rounded
                          : Icons.pending_outlined,
                      size: 13,
                      color: synced ? AppColors.accentBlue : Colors.orange,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      synced ? 'Synced to Payments' : 'Not Synced',
                      style: TextStyle(
                        fontSize: r.getFontSize(12),
                        fontWeight: FontWeight.w600,
                        color: synced ? AppColors.accentBlue : Colors.orange,
                      ),
                    ),
                  ],
                ),
              ),

              // Send to Payments button
              if (!synced)
                GestureDetector(
                  onTap: _saving ? null : _syncToPayments,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      gradient: AppColors.gradient,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: _saving
                        ? const SizedBox(
                            width: 12,
                            height: 12,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            'Send to Payments',
                            style: TextStyle(
                              fontSize: r.getFontSize(12),
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),

              // Project Linked chip
              if (_data!['projectId'] != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.bgItem,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.borderColor.withOpacity(0.2),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.folder_outlined,
                        size: 13,
                        color: AppColors.textMuted,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Project Linked',
                        style: TextStyle(
                          fontSize: r.getFontSize(12),
                          color: AppColors.textSecond,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Section: Amount ────────────────────────────────────────────────────────
  Widget _buildAmountCard(ResponsiveHelper r) => _card(
    r: r,
    icon: Icons.currency_rupee_rounded,
    title: 'Expense Amount',
    child: _editing
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _fieldLabel('Amount *', r),
              const SizedBox(height: 6),
              TextFormField(
                controller: _amountCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: TextStyle(
                  fontSize: r.getFontSize(15),
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  prefixText: '₹  ',
                  prefixStyle: TextStyle(
                    fontSize: r.getFontSize(15),
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMuted,
                  ),
                  hintText: '0.00',
                  filled: true,
                  fillColor: AppColors.bgCard,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: AppColors.borderColor.withOpacity(0.2),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: AppColors.borderColor.withOpacity(0.2),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: AppColors.accentBlue,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ],
          )
        : Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              gradient: AppColors.gradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.currency_rupee_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  NumberFormat(
                    '#,##,###.##',
                  ).format(double.tryParse(_data!['amount'].toString()) ?? 0),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: r.getFontSize(22),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
  );

  // ── Section: Payment details ───────────────────────────────────────────────
  Widget _buildPaymentCard(ResponsiveHelper r) => _card(
    r: r,
    icon: Icons.payment_outlined,
    title: 'Payment Details',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel('Payment Date', r),
                  const SizedBox(height: 6),
                  _editing
                      ? GestureDetector(
                          onTap: () => _pickDate(true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 13,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.bgCard,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppColors.borderColor.withOpacity(0.2),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.event_rounded,
                                  size: 16,
                                  color: AppColors.accentBlue,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _expenseDate != null
                                      ? DateFormat(
                                          'dd-MM-yyyy',
                                        ).format(_expenseDate!)
                                      : 'Select Date',
                                  style: TextStyle(
                                    fontSize: r.getFontSize(13),
                                    fontWeight: FontWeight.w600,
                                    color: _expenseDate != null
                                        ? AppColors.textPrimary
                                        : AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : _dateChip(
                          'Payment Date',
                          _formatDate(
                            _data!['dateOfPayment'] ?? _data!['expenseDate'],
                          ),
                          r,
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
                  _editing
                      ? GestureDetector(
                          onTap: () => _pickDate(false),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 13,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.bgCard,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppColors.borderColor.withOpacity(0.2),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.event_rounded,
                                  size: 16,
                                  color: AppColors.accentBlue,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _dueDate != null
                                      ? DateFormat(
                                          'dd-MM-yyyy',
                                        ).format(_dueDate!)
                                      : 'Select Date',
                                  style: TextStyle(
                                    fontSize: r.getFontSize(13),
                                    fontWeight: FontWeight.w600,
                                    color: _dueDate != null
                                        ? AppColors.textPrimary
                                        : AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : _dateChip(
                          'Due Date',
                          _formatDate(_data!['dueDate']),
                          r,
                        ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        _fieldLabel('Paid Through', r),
        const SizedBox(height: 6),
        _editing
            ? _styledDropdown(
                child: DropdownButton<String>(
                  value: _selectedPaymentMethod,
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
                  items: _paymentMethods
                      .map(
                        (m) => DropdownMenuItem(
                          value: m,
                          child: Text(
                            m,
                            style: TextStyle(fontSize: r.getFontSize(13)),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _selectedPaymentMethod = v!),
                ),
              )
            : _readonlyChip(
                _data!['paidThrough'] ?? _data!['payThrough'] ?? '-',
                r,
                icon: Icons.payment_outlined,
              ),
      ],
    ),
  );

  // ── Section: Notes ─────────────────────────────────────────────────────────
  Widget _buildNotesCard(ResponsiveHelper r) => _card(
    r: r,
    icon: Icons.sticky_note_2_outlined,
    title: 'Notes',
    child: _editing
        ? TextFormField(
            controller: _notesCtrl,
            maxLines: 4,
            minLines: 2,
            style: TextStyle(
              fontSize: r.getFontSize(13),
              color: AppColors.textPrimary,
            ),
            decoration: _inputDec('Add notes...', r),
          )
        : Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
            ),
            child: Text(
              _data!['notes']?.isNotEmpty == true
                  ? _data!['notes']
                  : 'No notes added.',
              style: TextStyle(
                fontSize: r.getFontSize(13),
                color: _data!['notes']?.isNotEmpty == true
                    ? AppColors.textPrimary
                    : AppColors.textMuted,
              ),
            ),
          ),
  );

  // ── Shared helpers ─────────────────────────────────────────────────────────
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
              ShaderMask(
                shaderCallback: (b) => AppColors.gradient.createShader(b),
                blendMode: BlendMode.srcIn,
                child: Icon(icon, color: Colors.white, size: 17),
              ),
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

  Widget _fieldLabel(String label, ResponsiveHelper r) => Text(
    label,
    style: TextStyle(
      fontSize: r.getFontSize(12),
      fontWeight: FontWeight.w600,
      color: AppColors.textMuted,
    ),
  );

  Widget _readonlyChip(
    String value,
    ResponsiveHelper r, {
    IconData? icon,
    bool accentColor = false,
  }) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
    decoration: BoxDecoration(
      color: accentColor
          ? AppColors.accentBlue.withOpacity(0.06)
          : AppColors.bgItem,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(
        color: accentColor
            ? AppColors.accentBlue.withOpacity(0.2)
            : AppColors.borderColor.withOpacity(0.2),
      ),
    ),
    child: Row(
      children: [
        if (icon != null) ...[
          Icon(
            icon,
            size: 14,
            color: accentColor ? AppColors.accentBlue : AppColors.textMuted,
          ),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: r.getFontSize(13),
              fontWeight: accentColor ? FontWeight.w700 : FontWeight.w500,
              color: accentColor ? AppColors.accentBlue : AppColors.textSecond,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    ),
  );

  Widget _dateChip(String label, String value, ResponsiveHelper r) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
    decoration: BoxDecoration(
      color: AppColors.bgItem,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
    ),
    child: Row(
      children: [
        const Icon(Icons.event_rounded, size: 16, color: AppColors.accentBlue),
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
              value,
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
  );

  Widget _styledDropdown({required Widget child}) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(
      color: AppColors.bgCard,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
    ),
    child: DropdownButtonHideUnderline(child: child),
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
    errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 10),
  );

  String _formatDate(dynamic dateStr) {
    if (dateStr == null) return '-';
    try {
      return DateFormat(
        'dd-MM-yyyy',
      ).format(DateTime.parse(dateStr.toString()));
    } catch (_) {
      return dateStr.toString().split('T').first;
    }
  }
}
