// ...existing code...
import 'package:flutter/material.dart';

import '../../../services/accounting/expense_service.dart';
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

  // Payment methods (image 2)
  final List<String> _paymentMethods = [
    'All Methods',
    'Cash',
    'Bank Transfer',
    'Credit Card',
    'Debit Card',
    'Check',
    'UPI',
    'Other',
  ];
  String _selectedPaymentMethod = 'All Methods';

  // Sort by (image 3)
  final List<String> _sortByOptions = [
    'Created Date',
    'Payment Date',
    'Amount',
    'Vendor Name',
  ];
  String _selectedSortBy = 'Created Date';

  // Sort order
  final List<String> _sortOrderOptions = [
    'Descending',
    'Ascending',
  ];
  String _selectedSortOrder = 'Descending';

  // Example amount range controllers
  final TextEditingController _minController = TextEditingController();
  final TextEditingController _maxController = TextEditingController();

  @override
  void dispose() {
    _minController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  Future<void> _loadExpenses() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await ExpenseService.getAllExpenses(
        organizationId: widget.organizationId,
        search: null, // Add search from filter
        minAmount: double.tryParse(_minController.text),
        maxAmount: double.tryParse(_maxController.text),
        paidThrough: _selectedPaymentMethod == 'All Methods' ? null : _selectedPaymentMethod,
        sortBy: _selectedSortBy,
        sortOrder: _selectedSortOrder.toLowerCase(),
      );

      print('API Response: ${response.success}, Data: ${response.data}');
      if (response.success || response.message.contains('cache') || response.message.contains('successfully')) {
        final expensesList = List<Map<String, dynamic>>.from(response.data?['expenses'] ?? []);
        print('Expenses loaded: ${expensesList.length}');
        setState(() {
          _expenses = expensesList;
          _isLoading = false;
          _error = null;
        });
      } else {
        print('API Error: ${response.message}');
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

  void _applyFilter() {
    _loadExpenses();
  }

  void _showExpenseDetails(Map<String, dynamic> expense) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Expense Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Vendor: ${expense['vendorName'] ?? 'Unknown'}'),
            Text('Amount: ₹${expense['amount'] ?? 0}'),
            Text('Date: ${expense['dateOfPayment'] ?? 'No date'}'),
            Text('Payment Method: ${expense['paidThrough'] ?? 'Unknown'}'),
            if (expense['notes'] != null && expense['notes'].toString().isNotEmpty)
              Text('Notes: ${expense['notes']}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _editExpense(expense);
            },
            child: const Text('Edit'),
          ),
        ],
      ),
    );
  }

  void _editExpense(Map<String, dynamic> expense) {
    final amountCtrl = TextEditingController(text: expense['amount'].toString());
    final notesCtrl = TextEditingController(text: expense['notes'] ?? '');
    String selectedPaymentMethod = expense['paidThrough'] ?? 'Cash';
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Expense'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  prefixText: '₹',
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedPaymentMethod,
                items: ['Cash', 'Bank Transfer', 'Credit Card', 'Debit Card', 'Check', 'UPI', 'Other']
                    .map((method) => DropdownMenuItem(value: method, child: Text(method)))
                    .toList(),
                onChanged: (value) => selectedPaymentMethod = value ?? 'Cash',
                decoration: const InputDecoration(labelText: 'Payment Method'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: notesCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _performUpdate(
                expense['_id'] ?? expense['id'],
                double.tryParse(amountCtrl.text) ?? 0,
                selectedPaymentMethod,
                notesCtrl.text,
              );
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  Future<void> _performUpdate(String expenseId, double amount, String paymentMethod, String notes) async {
    try {
      final response = await ExpenseService.updateExpense(
        id: expenseId,
        amount: amount,
        paidThrough: paymentMethod,
        notes: notes.isEmpty ? null : notes,
      );
      
      if (response.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Expense updated successfully')),
        );
        _loadExpenses();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response.message)),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating expense: $e')),
      );
    }
  }

  void _deleteExpense(Map<String, dynamic> expense) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Expense'),
        content: Text('Are you sure you want to delete this expense for ${expense['vendorName']}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _performDelete(expense['_id'] ?? expense['id']);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _performDelete(String expenseId) async {
    if (expenseId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid expense ID')),
      );
      return;
    }

    try {
      final response = await ExpenseService.deleteExpense(id: expenseId);
      print('Delete Response: Success=${response.success}, Status=${response.statusCode}, Message=${response.message}');
      
      if (response.success || response.statusCode == 200 || response.message.contains('successfully')) {
        setState(() {
          _expenses.removeWhere((expense) => (expense['_id'] ?? expense['id']) == expenseId);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Expense deleted successfully')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response.message)),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting expense: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Accounts'),
        actions: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: ElevatedButton.icon(
              onPressed: () async {
                final result = await Navigator.push(context, MaterialPageRoute(
                  builder: (_) => CreateExpensePage(organizationId: widget.organizationId)
                ));
                if (result == true) {
                  _loadExpenses(); // Refresh list after creating expense
                }
              },
              icon: const Icon(Icons.add),
              label: const Text('Add Expense'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
              ),
            ),
          )
        ],
      ),
      body: Column(
        children: [
          // Filter form section
          Container(
            height: MediaQuery.of(context).size.height * 0.35,
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Filters', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),

                  // Search
                  const Text('Search'),
                  const SizedBox(height: 6),
                  TextFormField(
                    decoration: const InputDecoration(
                      hintText: 'Search by vendor name...',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Date pickers placeholders
                  const Text('From CreatedAt Date'),
                  const SizedBox(height: 6),
                  TextFormField(
                    readOnly: true,
                    decoration: const InputDecoration(
                      hintText: 'dd-mm-yyyy',
                      prefixIcon: Icon(Icons.calendar_today_outlined),
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onTap: () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (d != null) {
                        // set value if needed
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  const Text('To CreatedAt Date'),
                  const SizedBox(height: 6),
                  TextFormField(
                    readOnly: true,
                    decoration: const InputDecoration(
                      hintText: 'dd-mm-yyyy',
                      prefixIcon: Icon(Icons.calendar_today_outlined),
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('From Date of Payment'),
                  const SizedBox(height: 6),
                  TextFormField(
                    readOnly: true,
                    decoration: const InputDecoration(
                      hintText: 'dd-mm-yyyy',
                      prefixIcon: Icon(Icons.calendar_today_outlined),
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('To Date of Payment'),
                  const SizedBox(height: 6),
                  TextFormField(
                    readOnly: true,
                    decoration: const InputDecoration(
                      hintText: 'dd-mm-yyyy',
                      prefixIcon: Icon(Icons.calendar_today_outlined),
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Amount Range
                  const Text('Amount Range'),
                  const SizedBox(height: 8),
                  Row(children: [
                    Expanded(
                      child: TextFormField(
                        controller: _minController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          prefixText: '₹',
                          hintText: 'Min',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: _maxController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          prefixText: '₹',
                          hintText: 'Max',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 12),

                  // Payment Method dropdown (image 2)
                  const Text('Payment Method'),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: _selectedPaymentMethod,
                    items: _paymentMethods
                        .map((m) => DropdownMenuItem(value: m, child: Text(m)))
      .toList(),
                    onChanged: (v) {
                      setState(() {
                        _selectedPaymentMethod = v ?? 'All Methods';
                      });
                      _applyFilter();
                    },
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Sort By dropdown (image 3)
                  const Text('Sort By'),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: _selectedSortBy,
                    items: _sortByOptions
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) {
                      setState(() {
                        _selectedSortBy = v ?? _sortByOptions.first;
                      });
                      _applyFilter();
                    },
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Sort Order dropdown (Ascending / Descending)
                  const Text('Sort Order'),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: _selectedSortOrder,
                    items: _sortOrderOptions
                        .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                        .toList(),
                    onChanged: (v) {
                      setState(() {
                        _selectedSortOrder = v ?? _sortOrderOptions.first;
                      });
                      _applyFilter();
                    },
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),

                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            // reset filters
                            setState(() {
                              _selectedPaymentMethod = 'All Methods';
                              _selectedSortBy = 'Created Date';
                              _selectedSortOrder = 'Descending';
                              _minController.clear();
                              _maxController.clear();
                            });
                            _loadExpenses();
                          },
                          child: const Text('Reset'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _applyFilter,
                          child: const Text('Apply'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),

          const Divider(height: 1),
          
          // Expenses data section
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null && _expenses.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.error, size: 64, color: Colors.red),
                            const SizedBox(height: 12),
                            Text('Error: $_error'),
                            Text('Debug: Expenses count: ${_expenses.length}'),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: _loadExpenses,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    : _expenses.isEmpty
                        ? const Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.receipt_long, size: 64, color: Colors.blueAccent),
                                SizedBox(height: 12),
                                Text('No Expenses Found', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                                SizedBox(height: 6),
                                Text('Looks like there are no expenses yet.\nClick on "Add Expense" to get started.'),
                              ],
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Text('Expenses (${_expenses.length})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                              ),
                              Expanded(
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.vertical,
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    padding: const EdgeInsets.symmetric(horizontal: 16),
                                    child: DataTable(
                                      columnSpacing: 20,
                                      columns: const [
                                        DataColumn(label: Text('S.No')),
                                        DataColumn(label: Text('Invoice')),
                                        DataColumn(label: Text('Vendor Name')),
                                        DataColumn(label: Text('Amount')),
                                        DataColumn(label: Text('Payment Date')),
                                        DataColumn(label: Text('Paid Through')),
                                        DataColumn(label: Text('Created At')),
                                        DataColumn(label: Text('Actions')),
                                      ],
                                      rows: _expenses.asMap().entries.map((entry) {
                                        final index = entry.key;
                                        final expense = entry.value;
                                        return DataRow(
                                          onSelectChanged: (selected) => _showExpenseDetails(expense),
                                          cells: [
                                            DataCell(Text('${index + 1}')),
                                            DataCell(Text(expense['invoiceNumber'] ?? '-')),
                                            DataCell(Text(expense['vendorName'] ?? 'Unknown')),
                                            DataCell(Text('₹${expense['amount'] ?? 0}')),
                                            DataCell(Text(expense['dateOfPayment'] ?? 'No date')),
                                            DataCell(Text(expense['paidThrough'] ?? 'Unknown')),
                                            DataCell(Text(expense['createdAt'] ?? 'No date')),
                                            DataCell(
                                              Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  IconButton(
                                                    icon: const Icon(Icons.edit, size: 16),
                                                    onPressed: () => _editExpense(expense),
                                                  ),
                                                  IconButton(
                                                    icon: const Icon(Icons.delete, size: 16, color: Colors.red),
                                                    onPressed: () => _deleteExpense(expense),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
          ),
        ],
      ),
    );
  }
}
// ...existing code...