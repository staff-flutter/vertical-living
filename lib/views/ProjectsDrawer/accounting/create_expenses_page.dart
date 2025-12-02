// ...existing code...
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../services/accounting/accounts_service.dart';
import '../../../services/accounting/expense_service.dart';



class CreateExpensePage extends StatefulWidget {
  final String organizationId;
  const CreateExpensePage({super.key, required this.organizationId});

  @override
  State<CreateExpensePage> createState() => _CreateExpensePageState();
}

class _CreateExpensePageState extends State<CreateExpensePage> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController(text: '0');
  final _manualVendorCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  List<Map<String, dynamic>> _vendors = [];
  String? _selectedVendorId;
  String _selectedVendorValue = 'Select Vendor';
  bool _allowManualVendor = false;
  bool _loadingVendors = true;

  final List<String> _paymentMethods = [
    'Select payment method',
    'Cash',
    'Bank Transfer',
    'Credit Card',
    'Debit Card',
    'Check',
    'UPI',
    'Other'
  ];
  String _selectedPaymentMethod = 'Select payment method';

  DateTime _paymentDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadVendors();
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _manualVendorCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadVendors() async {
    print('🚀 Starting to load vendors...');
    print('🏢 Organization ID: ${widget.organizationId}');
    
    try {
      print('📞 Calling AccountsService.getAllVendorNames...');
      final response = await AccountsService.getAllVendorNames(
        organizationId: widget.organizationId,
      );
      
      print('📬 API Response received:');
      print('  - Success: ${response.success}');
      print('  - Status Code: ${response.statusCode}');
      print('  - Message: ${response.message}');
      print('  - Data: ${response.data}');
      print('  - Data type: ${response.data.runtimeType}');
      
      if (response.success) {
        final vendorList = response.data ?? [];
        print('📋 Vendor count: ${vendorList.length}');
        if (vendorList.isNotEmpty) {
          print('📋 First vendor: ${vendorList.first}');
        }
        
        setState(() {
          _vendors = vendorList;
          _loadingVendors = false;
        });
        print('✅ Vendors loaded successfully');
      } else {
        print('❌ API call failed: ${response.message}');
        setState(() {
          _loadingVendors = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load vendors: ${response.message}')),
        );
      }
    } catch (e, stackTrace) {
      print('💥 Exception in _loadVendors: $e');
      print('💥 Stack trace: $stackTrace');
      setState(() {
        _loadingVendors = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading vendors: $e')),
      );
    }
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _paymentDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => _paymentDate = d);
  }

  void _submit() async {
    if (_formKey.currentState?.validate() != true) return;

    final vendor = _allowManualVendor 
        ? _manualVendorCtrl.text.trim() 
        : _selectedVendorValue == 'Select Vendor' 
            ? '' 
            : _selectedVendorValue.split('_').skip(1).join('_');
    final amount = double.tryParse(_amountCtrl.text.replaceAll(',', '').replaceAll('₹', '').trim()) ?? 0;
    final paymentMethod = _selectedPaymentMethod;
    final notes = _notesCtrl.text.trim();

    if (vendor.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vendor is required')));
      return;
    }

    if (paymentMethod == 'Select payment method') {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Payment method is required')));
      return;
    }

    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Amount must be greater than 0')));
      return;
    }

    // Prepare date string (ISO) or adjust to API expected format
    final dateStr = DateFormat('yyyy-MM-dd').format(_paymentDate);

    // show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      print('🚀 Creating expense with data:');
      print('  - Organization ID: ${widget.organizationId}');
      print('  - Vendor ID: $_selectedVendorId');
      print('  - Vendor Name: $vendor');
      print('  - Date: $dateStr');
      print('  - Amount: $amount');
      print('  - Payment Method: $paymentMethod');
      print('  - Notes: $notes');
      
      final response = await ExpenseService.createExpense(
        organizationId: widget.organizationId,
        vendorId: _selectedVendorId,
        vendorName: vendor,
        dateOfPayment: dateStr,
        amount: amount,
        paidThrough: paymentMethod,
        notes: notes.isEmpty ? null : notes,
      );

      print('📬 Create Expense API Response:');
      print('  - Success: ${response.success}');
      print('  - Status Code: ${response.statusCode}');
      print('  - Message: ${response.message}');
      print('  - Data: ${response.data}');

      Navigator.of(context).pop(); // hide loading

      if (response.success || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Expense created successfully')));
        Navigator.of(context).pop(true); // Return true to indicate success
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(response.message)));
      }
    } catch (e) {
      Navigator.of(context).pop(); // hide loading
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

// ...existing code...

  @override
  Widget build(BuildContext context) {
    final dateLabel = DateFormat('dd-MM-yyyy').format(_paymentDate);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.of(context).maybePop()),
        title: const Text('Create New Expense'),
        actions: [
          TextButton.icon(
            onPressed: () {}, // edit mode handler
            icon: const Icon(Icons.edit, color: Colors.white),
            label: const Text('Edit Expense', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  // Vendor dropdown
                  Align(alignment: Alignment.centerLeft, child: Text('Vendor', style: Theme.of(context).textTheme.bodyLarge)),
                  const SizedBox(height: 6),
                  _loadingVendors
                      ? const LinearProgressIndicator()
                      : _vendors.isEmpty
                          ? Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text('No vendors found'),
                            )
                          : DropdownButtonFormField<String>(
                              value: _selectedVendorValue,
                              items: [
                                const DropdownMenuItem<String>(value: 'Select Vendor', child: Text('Select Vendor')),
                                ..._vendors.map<DropdownMenuItem<String>>((vendor) {
                                  final vendorName = vendor['vendorName']?.toString() ?? 
                                                   vendor['name']?.toString() ?? 
                                                   vendor['companyName']?.toString() ?? 
                                                   'Unknown Vendor';
                                  final uniqueValue = '${vendor['_id']}_$vendorName';
                                  return DropdownMenuItem<String>(
                                    value: uniqueValue,
                                    child: Text(vendorName),
                                  );
                                }).toList(),
                              ],
                          onChanged: _allowManualVendor ? null : (value) {
                            setState(() {
                              _selectedVendorValue = value ?? 'Select Vendor';
                              if (value == 'Select Vendor') {
                                _selectedVendorId = null;
                              } else {
                                final vendorId = value?.split('_').first;
                                final selectedVendor = _vendors.firstWhere(
                                  (v) => v['_id'] == vendorId,
                                  orElse: () => {},
                                );
                                _selectedVendorId = selectedVendor['_id'];
                              }
                            });
                          },
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          ),
                          validator: (v) {
                            if (!_allowManualVendor && (v == null || v == 'Select Vendor')) {
                              return 'Please select a vendor or enable manual entry';
                            }
                            return null;
                          },
                        ),
                  const SizedBox(height: 8),

                  // Manual vendor toggle + input
                  Row(children: [
                    Checkbox(value: _allowManualVendor, onChanged: (val) => setState(() => _allowManualVendor = val ?? false)),
                    const SizedBox(width: 6),
                    const Expanded(child: Text('Click the check box to enter the name manually, if not available from the drop down')),
                  ]),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _manualVendorCtrl,
                    enabled: _allowManualVendor,
                    decoration: const InputDecoration(
                      hintText: 'Enter customer name',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    validator: (s) {
                      if (_allowManualVendor && (s == null || s.trim().isEmpty)) return 'Enter vendor name';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Amount
                  Align(alignment: Alignment.centerLeft, child: Row(children: const [Text('Amount *'), SizedBox(width: 6)])),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _amountCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(prefixText: '₹ ', border: OutlineInputBorder(), isDense: true),
                    validator: (s) {
                      final v = double.tryParse((s ?? '').replaceAll(',', ''));
                      if (v == null || v <= 0) return 'Enter a valid amount';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Date of Payment
                  Align(alignment: Alignment.centerLeft, child: const Text('Date of Payment')),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: _pickDate,
                    child: InputDecorator(
                      decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [Text(dateLabel), const Icon(Icons.calendar_today_outlined, size: 18)],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Paid Through (Payment method)
                  Align(alignment: Alignment.centerLeft, child: const Text('Paid Through')),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: _selectedPaymentMethod,
                    items: _paymentMethods.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                    onChanged: (v) => setState(() => _selectedPaymentMethod = v ?? _paymentMethods.first),
                    decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                    validator: (v) {
                      if (v == null || v == 'Select payment method') return 'Select payment method';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Notes
                  Align(alignment: Alignment.centerLeft, child: const Text('Notes')),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _notesCtrl,
                    maxLines: 4,
                    decoration: const InputDecoration(hintText: 'Add any additional notes...', border: OutlineInputBorder()),
                  ),

                  const SizedBox(height: 18),
                  const Divider(),
                  const SizedBox(height: 12),

                  // Buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _submit,
                          style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                          child: const Text('Create Expense'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                          child: const Text('Cancel'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
// ...existing code...