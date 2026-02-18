import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../services/accounting/expense_service.dart';
import '../../../utils/responsive_helper.dart'; // Assuming you have this helper
import '../../../utils/toast_helper.dart';      // Assuming you have this helper
import 'create_expenses_page.dart';

class ExpenseAccountsPage extends StatefulWidget {
  final String organizationId;
  const ExpenseAccountsPage({super.key, required this.organizationId});

  @override
  State<ExpenseAccountsPage> createState() => _ExpenseAccountsPageState();
}

class _ExpenseAccountsPageState extends State<ExpenseAccountsPage> {
  List<Map<String, dynamic>> _expenses = [];
  bool _isLoading = true;
  String? _error;

  // Filters
  final TextEditingController _searchController = TextEditingController();
  final List<String> _paymentMethods = [
    'All Methods', 'Cash', 'Bank Transfer', 'Credit Card', 'Debit Card', 'Check', 'UPI', 'Other'
  ];
  String _selectedPaymentMethod = 'All Methods';

  // Sort
  final List<String> _sortByOptions = ['Created Date', 'Payment Date', 'Amount', 'Vendor Name'];
  String _selectedSortBy = 'Created Date';
  final List<String> _sortOrderOptions = ['Descending', 'Ascending'];
  String _selectedSortOrder = 'Descending';

  // Amount Range
  final TextEditingController _minController = TextEditingController();
  final TextEditingController _maxController = TextEditingController();

  bool _isFilterExpanded = false;

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  @override
  void dispose() {
    _minController.dispose();
    _maxController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadExpenses() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await ExpenseService.getAllExpenses(
        organizationId: widget.organizationId,
        search: _searchController.text.isEmpty ? null : _searchController.text,
        minAmount: double.tryParse(_minController.text),
        maxAmount: double.tryParse(_maxController.text),
        paidThrough: _selectedPaymentMethod == 'All Methods' ? null : _selectedPaymentMethod,
        sortBy: _selectedSortBy,
        sortOrder: _selectedSortOrder.toLowerCase(),
      );

      if (response.success) {
        setState(() {
          _expenses = List<Map<String, dynamic>>.from(response.data?['expenses'] ?? []);
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = response.message;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  // --- ACTIONS ---

  void _showExpenseDetail(String expenseId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ExpenseDetailSheet(
        expenseId: expenseId,
        onUpdate: _loadExpenses, // Refresh list on update/sync
      ),
    );
  }

  void _confirmDelete(Map<String, dynamic> expense) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Expense'),
        content: Text('Are you sure you want to delete this expense for ${expense['vendorName']}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(context);
              try {
                final response = await ExpenseService.deleteExpense(id: expense['_id'] ?? expense['id']);
                if (response.success) {
                  ToastHelper.showSuccess('Expense deleted successfully');
                  _loadExpenses();
                } else {
                  ToastHelper.showError(response.message);
                }
              } catch (e) {
                ToastHelper.showError('Error: $e');
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Basic responsive breakpoints
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width > 900;
    final isTablet = width > 600 && width <= 900;

    int crossAxisCount = isDesktop ? 3 : (isTablet ? 2 : 1);
    double aspectRatio = isDesktop ? 2.2 : (isTablet ? 2.0 : 2.8); // Increased aspect ratio for more height

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Expense Accounts', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
            child: ElevatedButton.icon(
              onPressed: () async {
                final result = await Navigator.push(context, MaterialPageRoute(
                    builder: (_) => CreateExpensePage(organizationId: widget.organizationId)
                ));
                if (result == true) _loadExpenses();
              },
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Expense'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          )
        ],
      ),
      body: Column(
        children: [
          // Collapsible Filter Section
          Container(
            color: Colors.white,
            child: Column(
              children: [
                ListTile(
                  title: const Text("Filters & Search", style: TextStyle(fontWeight: FontWeight.w600)),
                  trailing: Icon(_isFilterExpanded ? Icons.expand_less : Icons.expand_more),
                  onTap: () => setState(() => _isFilterExpanded = !_isFilterExpanded),
                ),
                if (_isFilterExpanded)
                  Container(
                    padding: const EdgeInsets.all(16),
                    height: 300, // Fixed height for scrollable filter area
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            controller: _searchController,
                            decoration: const InputDecoration(
                              labelText: 'Search Vendor',
                              prefixIcon: Icon(Icons.search),
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  value: _selectedPaymentMethod,
                                  isExpanded: true,
                                  items: _paymentMethods.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                                  onChanged: (v) => setState(() => _selectedPaymentMethod = v!),
                                  decoration: const InputDecoration(labelText: 'Payment Method', border: OutlineInputBorder()),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  value: _selectedSortBy,
                                  isExpanded: true,
                                  items: _sortByOptions.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                                  onChanged: (v) => setState(() => _selectedSortBy = v!),
                                  decoration: const InputDecoration(labelText: 'Sort By', border: OutlineInputBorder()),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(child: TextField(
                                controller: _minController, keyboardType: TextInputType.number,
                                decoration: const InputDecoration(labelText: 'Min Amount', prefixText: '₹ ', border: OutlineInputBorder()),
                              )),
                              const SizedBox(width: 12),
                              Expanded(child: TextField(
                                controller: _maxController, keyboardType: TextInputType.number,
                                decoration: const InputDecoration(labelText: 'Max Amount', prefixText: '₹ ', border: OutlineInputBorder()),
                              )),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    _minController.clear();
                                    _maxController.clear();
                                    setState(() {
                                      _selectedPaymentMethod = 'All Methods';
                                      _selectedSortBy = 'Created Date';
                                    });
                                    _loadExpenses();
                                  },
                                  child: const Text("Reset"),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: _loadExpenses,
                                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white),
                                  child: const Text("Apply Filters"),
                                ),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Content Area
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                ? Center(child: Text("Error: $_error"))
                : _expenses.isEmpty
                ? const Center(child: Text("No expenses found."))
                : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                childAspectRatio: aspectRatio,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: _expenses.length,
              itemBuilder: (context, index) {
                return _buildExpenseCard(_expenses[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseCard(Map<String, dynamic> expense) {
    // Extracting data safely
    final vendorName = expense['vendorName'] ?? 'Unknown Vendor';
    final amount = double.tryParse(expense['amount'].toString()) ?? 0.0;
    final expenseDate = expense['dateOfPayment'] ?? expense['createdAt'] ?? '';
    final formattedDate = expenseDate.toString().split('T')[0];
    final payMethod = expense['paidThrough'] ?? 'N/A';
    final isSynced = expense['isSyncWithPaymentsSection'] == true;
    final expenseNumber = expense['expenseNumber'] ?? expense['invoiceNumber'] ?? 'EXP-#';

    return GestureDetector(
      onTap: () => _showExpenseDetail(expense['_id'] ?? expense['id']),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2)),
          ],
          border: Border.all(color: Colors.grey.shade200),
        ),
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          vendorName,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1F2937)),
                          maxLines: 1, overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        expenseNumber,
                        style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "₹${NumberFormat('#,##,###').format(amount)}",
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: Color(0xFF2563EB)),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 11, color: Colors.grey),
                      const SizedBox(width: 3),
                      Expanded(child: Text(formattedDate, style: const TextStyle(fontSize: 11, color: Colors.grey))),
                    ],
                  ),
                  const SizedBox(height: 1),
                  Row(
                    children: [
                      const Icon(Icons.payment, size: 11, color: Colors.grey),
                      const SizedBox(width: 3),
                      Expanded(child: Text(payMethod, style: const TextStyle(fontSize: 11, color: Colors.grey))),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: isSynced ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Text(
                    isSynced ? "Synced" : "Pending",
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: isSynced ? Colors.green : Colors.orange,
                    ),
                  ),
                ),
                SizedBox(
                  width: 24,
                  height: 24,
                  child: IconButton(
                    icon: const Icon(Icons.delete_outline, size: 14, color: Colors.red),
                    onPressed: () => _confirmDelete(expense),
                    padding: EdgeInsets.zero,
                  ),
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}

// ===================== DETAIL SHEET (THE FORM UI) =====================

class ExpenseDetailSheet extends StatefulWidget {
  final String expenseId;
  final VoidCallback onUpdate;

  const ExpenseDetailSheet({super.key, required this.expenseId, required this.onUpdate});

  @override
  State<ExpenseDetailSheet> createState() => _ExpenseDetailSheetState();
}

class _ExpenseDetailSheetState extends State<ExpenseDetailSheet> {
  bool _isLoading = true;
  bool _isSaving = false;
  bool _isEditing = false;
  Map<String, dynamic>? _data;
  String? _error;

  // Form Controllers
  final TextEditingController _amountCtrl = TextEditingController();
  final TextEditingController _notesCtrl = TextEditingController();
  final TextEditingController _vendorNameCtrl = TextEditingController(); // For manual entry
  String? _selectedVendorId; // If vendor is from dropdown
  String _selectedPaymentMethod = 'Cash';
  DateTime? _expenseDate;
  DateTime? _dueDate;

  // Dummy Vendor List (Replace with actual API call if needed)
  final List<Map<String, String>> _dummyVendors = [
    {'id': 'v1', 'name': 'woring'},
    {'id': 'v2', 'name': 'Vendor B'},
  ];

  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  Future<void> _fetchDetails() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final response = await ExpenseService.getSingleExpense(id: widget.expenseId);
      if (response.success && response.data != null) {

        setState(() {
          _data = response.data;
          _error = null;
          });
        _populateFields();
      } else {
        setState(() {
          _error = response.message ?? 'Failed to load expense details';
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Network error: ${e.toString()}';
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _populateFields() {
    if (_data == null) return;
    _amountCtrl.text = (_data!['amount'] ?? 0).toString();
    _notesCtrl.text = _data!['notes'] ?? '';
    _vendorNameCtrl.text = _data!['vendorName'] ?? '';
    _selectedVendorId = _data!['vendorId'] is Map ? _data!['vendorId']['_id'] : _data!['vendorId'];

    // Dates
    if (_data!['expenseDate'] != null) _expenseDate = DateTime.parse(_data!['expenseDate']);
    if (_data!['dueDate'] != null) _dueDate = DateTime.parse(_data!['dueDate']);

    // PayThrough - handle empty string
    final payThrough = _data!['payThrough'] ?? _data!['paidThrough'] ?? '';
    _selectedPaymentMethod = payThrough.isEmpty ? 'Cash' : payThrough;
  }

  Future<void> _syncToPayments() async {
    setState(() => _isSaving = true);
    try {
      final response = await ExpenseService.syncToPayments(expenseId: widget.expenseId);
      if (response.success) {
        ToastHelper.showSuccess("Expense synced to payments successfully");
        _fetchDetails(); // Reload to update button state
        widget.onUpdate();
      } else {
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      ToastHelper.showError("Failed to sync: $e");
    } finally {
      setState(() => _isSaving = false);
    }
  }

  Future<void> _updateExpense() async {
    setState(() => _isSaving = true);
    try {
      final response = await ExpenseService.updateExpense(
        id: widget.expenseId,
        amount: double.tryParse(_amountCtrl.text),
        notes: _notesCtrl.text,
        vendorName: _vendorNameCtrl.text,
        vendorId: _selectedVendorId,
        paidThrough: _selectedPaymentMethod,
        expenseDate: _expenseDate?.toIso8601String(),
        dueDate: _dueDate?.toIso8601String(),
      );

      if (response.success) {
        ToastHelper.showSuccess("Expense updated successfully");
        setState(() => _isEditing = false);
        _fetchDetails(); // Reload
        widget.onUpdate();
      } else {
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      ToastHelper.showError("Update failed: $e");
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Responsive adjustments for the sheet
    final isLargeScreen = MediaQuery.of(context).size.width > 600;

    return Container(
      margin: isLargeScreen
          ? EdgeInsets.symmetric(horizontal: MediaQuery.of(context).size.width * 0.15, vertical: 40)
          : EdgeInsets.only(top: 40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: isLargeScreen ? BorderRadius.circular(16) : const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Failed to load expense details',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Close'),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: _fetchDetails,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            )
          : Column(
        children: [
          // HEADER
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back),
                          onPressed: () => Navigator.pop(context),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          "Expense Details",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    if (_data != null)
                      Text(
                        "Expense: ${_data!['expenseNumber'] ?? _data!['invoiceNumber'] ?? 'N/A'}",
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                  ],
                ),
                Column(
                  children: [
                    // Sync Button - always show, enabled/disabled based on sync status
                    ElevatedButton(
                      onPressed: (_data != null && _data!['isSyncWithPaymentsSection'] == true) || _isSaving ? null : _syncToPayments,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: (_data != null && _data!['isSyncWithPaymentsSection'] == true) ? Colors.grey : const Color(0xFF6366F1),
                        foregroundColor: Colors.white,
                        elevation: 0,
                      ),
                      child: _isSaving
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : Text((_data != null && _data!['isSyncWithPaymentsSection'] == true) ? "Already Synced" : "Send to Payments Section"),
                    ),
                    const SizedBox(width: 8),
                    // Edit/Save Button
                    if (!_isEditing)
                      OutlinedButton.icon(
                        onPressed: () => setState(() => _isEditing = true),
                        icon: const Icon(Icons.edit, size: 16),
                        label: const Text("Edit Expense"),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF2563EB),
                          side: const BorderSide(color: Color(0xFF2563EB)),
                        ),
                      )
                    else
                      Row(
                        children: [
                          TextButton(
                            onPressed: () {
                              setState(() => _isEditing = false);
                              _populateFields(); // Reset fields
                            },
                            child: const Text("Cancel"),
                          ),
                          ElevatedButton(
                            onPressed: _isSaving ? null : _updateExpense,
                            child: const Text("Save"),
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // FORM BODY
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Vendor
                  _buildLabel("Vendor"),
                  if (_isEditing)
                    TextFormField(
                      controller: _vendorNameCtrl,
                      decoration: _inputDecoration("Enter Vendor Name"),
                    )
                  else
                    _buildReadBox(_data!['vendorName'] ?? 'N/A'),
                  const SizedBox(height: 16),

                  // Project (Read-only as per screenshot data, or add editing if needed)
                  _buildLabel("Project"),
                  _buildReadBox(_data!['projectId'] is String ? "Project ID: ${_data!['projectId']}" : "Project Linked"),
                  const SizedBox(height: 16),

                  // Amount
                  _buildLabel("Amount *", isRequired: true),
                  if (_isEditing)
                    TextFormField(
                      controller: _amountCtrl,
                      keyboardType: TextInputType.number,
                      decoration: _inputDecoration("0.00", prefix: "₹ "),
                    )
                  else
                    _buildReadBox("₹ ${_data!['amount']}"),
                  const SizedBox(height: 16),

                  // Dates
                  _buildLabel("Expense Date"),
                  if (_isEditing)
                    _buildDatePicker(_expenseDate, (d) => setState(() => _expenseDate = d))
                  else
                    _buildReadBox(_formatDate(_data!['expenseDate'])),
                  const SizedBox(height: 16),

                  _buildLabel("Due Date"),
                  if (_isEditing)
                    _buildDatePicker(_dueDate, (d) => setState(() => _dueDate = d))
                  else
                    _buildReadBox(_formatDate(_data!['dueDate'])),
                  const SizedBox(height: 16),

                  // Paid Through
                  _buildLabel("Paid Through"),
                  if (_isEditing)
                    DropdownButtonFormField<String>(
                      value: ['Cash', 'Credit Card', 'Debit Card', 'UPI', 'Bank Transfer', 'Check', 'Other'].contains(_selectedPaymentMethod) ? _selectedPaymentMethod : 'Cash',
                      items: ['Cash', 'Credit Card', 'Debit Card', 'UPI', 'Bank Transfer', 'Check', 'Other']
                          .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedPaymentMethod = v!),
                      decoration: _inputDecoration("Select Method"),
                    )
                  else
                    _buildReadBox(_data!['payThrough'] ?? _data!['paidThrough'] ?? 'N/A'),
                  const SizedBox(height: 16),

                  // Notes
                  _buildLabel("Notes"),
                  if (_isEditing)
                    TextFormField(
                      controller: _notesCtrl,
                      maxLines: 4,
                      decoration: _inputDecoration("Enter notes..."),
                    )
                  else
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(_data!['notes'] ?? '', style: const TextStyle(fontSize: 14)),
                    ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- UI HELPERS ---

  Widget _buildLabel(String text, {bool isRequired = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: RichText(
        text: TextSpan(
          text: text,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.black87),
          children: [
            if (isRequired) const TextSpan(text: " *", style: TextStyle(color: Colors.red)),
          ],
        ),
      ),
    );
  }

  Widget _buildReadBox(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(text, style: const TextStyle(color: Colors.black87, fontSize: 14)),
    );
  }

  InputDecoration _inputDecoration(String hint, {String? prefix}) {
    return InputDecoration(
      hintText: hint,
      prefixText: prefix,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: Colors.grey)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide(color: Colors.grey.shade300)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: Colors.blue)),
    );
  }

  Widget _buildDatePicker(DateTime? date, Function(DateTime) onSelect) {
    return InkWell(
      onTap: () async {
        final d = await showDatePicker(
          context: context,
          initialDate: date ?? DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        if (d != null) onSelect(d);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          children: [
            Text(
              date != null ? DateFormat('dd-MM-yyyy').format(date) : "Select Date",
              style: const TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return 'N/A';
    try {
      return DateFormat('dd-MM-yyyy').format(DateTime.parse(dateStr));
    } catch (e) {
      return dateStr;
    }
  }
}