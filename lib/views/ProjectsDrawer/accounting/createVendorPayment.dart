// ...existing code...
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../services/accounting/accounts_service.dart';
import '../../../services/payment/vendor_payment_service.dart';


class CreateVendorPayment extends StatefulWidget {
  final String organizationId;
  const CreateVendorPayment({super.key, required this.organizationId});

  @override
  State<CreateVendorPayment> createState() => _CreateVendorPaymentState();
}

class _CreateVendorPaymentState extends State<CreateVendorPayment> {
  final _formKey = GlobalKey<FormState>();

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
  // Purchase Details
  String? _vendorId;
  String _vendorName = '';
  bool _manualVendor = false;
  final _manualVendorCtrl = TextEditingController();
  List<Map<String, dynamic>> _vendors = [];
  bool _loadingVendors = true;
  DateTime __paymentdate = DateTime.now();


  // Items list
  final List<Map<String, dynamic>> _items = [
    {'date': DateTime.now(), 'billAmount': 0.0, 'amountDue': 0.0, 'paymentMadeOn': DateTime.now()}
  ];

  final _notesCtrl = TextEditingController();

  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _loadVendors();
  }

  Future<void> _loadVendors() async {
    try {
      final response = await AccountsService.getAllVendorNames(
        organizationId: widget.organizationId,
      );

      if (response.success) {
        setState(() {
          _vendors = response.data ?? [];
          _loadingVendors = false;
        });
      } else {
        setState(() => _loadingVendors = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load vendors: ${response.message}')),
        );
      }
    } catch (e) {
      setState(() => _loadingVendors = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading vendors: $e')),
      );
    }
  }

  @override
  void dispose() {
    _manualVendorCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(bool is_paymentdate) async {
    final d = await showDatePicker(
      context: context,
      initialDate: is_paymentdate ? __paymentdate : DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d != null) {
      setState(() {
        if (is_paymentdate) __paymentdate = d;

      });
    }
  }

  void _addItem() {
    setState(() => _items.add({'date': DateTime.now(), 'billAmount': 0.0, 'amountDue': 0.0, 'paymentMadeOn': DateTime.now()}));
  }

  void _removeItem(int index) {
    setState(() => _items.removeAt(index));
  }

  double _calculateSubtotal() {
    return _items.fold(0, (sum, item) => sum + (item['billAmount'] ?? 0.0) + (item['amountDue'] ?? 0.0));
  }

  Future<void> _createOrder() async {
    if (_formKey.currentState?.validate() != true) return;
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add at least one item')));
      return;
    }

    setState(() => _submitting = true);

    final vendor = _manualVendor ? _manualVendorCtrl.text.trim() : _vendorName;
    final subtotal = _calculateSubtotal();

    // Validate required fields
    if (vendor.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select or enter a vendor')));
      setState(() => _submitting = false);
      return;
    }

    if (!_manualVendor && (_vendorId == null || _vendorId!.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a vendor from the dropdown')));
      setState(() => _submitting = false);
      return;
    }

    if (_selectedPaymentMethod == 'All Methods' || _selectedPaymentMethod.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a payment method')));
      setState(() => _submitting = false);
      return;
    }

    if (_items.any((item) => (item['billAmount'] ?? 0.0) <= 0)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter valid bill amounts')));
      setState(() => _submitting = false);
      return;
    }

    // Convert items to API format
    final apiItems = _items.map((item) => {
      'date': DateFormat('yyyy-MM-dd').format(item['date'] ?? DateTime.now()),
      'billAmount': item['billAmount'] ?? 0.0,
      'amountDue': item['amountDue'] ?? 0.0,
      'paymentMadeOn': DateFormat('yyyy-MM-dd').format(item['paymentMadeOn'] ?? DateTime.now()),
    }).toList();



    try {
      final resp = await VendorPaymentService.createVendorPayment(
        vendorId: _vendorId ?? '',
        organizationId: widget.organizationId,
        vendorName: vendor,
        paymentDate: __paymentdate,
        paymentMode: _selectedPaymentMethod,
        paidThrough: _selectedPaymentMethod,
        items: apiItems,
        totalAmount: subtotal,
        totalDueAmount: 0.0,
        notes: _notesCtrl.text.trim().isNotEmpty ? _notesCtrl.text.trim() : null,
      );
      if (resp.success) {
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vendor payment created successfully')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(resp.message)));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final _paymentdateLabel = DateFormat('dd-MM-yyyy').format(__paymentdate);

    final subtotal = _calculateSubtotal();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.of(context).pop()),
        title: const Text('Create Order'),
        backgroundColor: Colors.blue[800],
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Purchase Details section
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.folder, size: 18, color: Colors.blue),
                        SizedBox(width: 8),
                        Text('Purchase Details', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Vendor row
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Vendor', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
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
                                value: _vendorName.isEmpty ? null : _vendorName,
                                items: [
                                  const DropdownMenuItem(value: '', child: Text('Select Vendor')),
                                  ..._vendors.map<DropdownMenuItem<String>>((vendor) {
                                    final vendorName = vendor['vendorName']?.toString() ??
                                        vendor['name']?.toString() ??
                                        vendor['companyName']?.toString() ??
                                        'Unknown Vendor';
                                    return DropdownMenuItem<String>(
                                      value: vendorName,
                                      child: Text(vendorName),
                                    );
                                  }).toList(),
                                ],
                                onChanged: _manualVendor ? null : (v) => setState(() {
                                  _vendorName = v ?? '';
                                  if (v != null && v.isNotEmpty) {
                                    final selectedVendor = _vendors.firstWhere(
                                          (vendor) => (vendor['vendorName']?.toString() ??
                                          vendor['name']?.toString() ??
                                          vendor['companyName']?.toString()) == v,
                                      orElse: () => {},
                                    );
                                    _vendorId = selectedVendor['_id'];
                                  } else {
                                    _vendorId = null;
                                  }
                                  _manualVendor = false;
                                  _manualVendorCtrl.clear();
                                }),
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
                                  Checkbox(
                                    value: _manualVendor,
                                    onChanged: (v) => setState(() {
                                      _manualVendor = v ?? false;
                                      if (!_manualVendor) _manualVendorCtrl.clear();
                                    }),
                                  ),
                                  const Text('Enter name manually', style: TextStyle(fontSize: 11)),
                                ],
                              ),
                              const SizedBox(height: 4),
                              TextFormField(
                                controller: _manualVendorCtrl,
                                enabled: _manualVendor,
                                decoration: InputDecoration(
                                  hintText: 'Enter Vendor name',
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Dates row
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Purchase Date', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                              const SizedBox(height: 6),
                              InkWell(
                                onTap: () => _pickDate(true),
                                child: InputDecorator(
                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                                    isDense: true,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(_paymentdateLabel, style: const TextStyle(fontSize: 13)),
                                      const Icon(Icons.calendar_today_outlined, size: 18),
                                    ],
                                  ),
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
                              const Text('Payment Mode', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                              const SizedBox(height: 6),
                              Text('Payment Mode', style: Theme.of(context).textTheme.bodySmall),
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
                                  if (v == 'All Methods') {
                                    _selectedPaymentMethod = '';
                                  }
                                },
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Items section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.list, size: 18, color: Colors.blue),
                      SizedBox(width: 8),
                      Text('Items *', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: _addItem,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add Item'),
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Items table
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('S.No')),
                    DataColumn(label: Text('Date *')),
                    DataColumn(label: Text('Bill Amount *')),
                    DataColumn(label: Text('Amount Due')),
                    DataColumn(label: Text('Payment Made On *')),
                    DataColumn(label: Text('Action')),
                  ],
                  rows: List.generate(
                    _items.length,
                        (i) => DataRow(cells: [
                      DataCell(Text('${i + 1}')),
                      DataCell(
                        SizedBox(
                          width: 120,
                          child: InkWell(
                            onTap: () async {
                              final d = await showDatePicker(
                                context: context,
                                initialDate: _items[i]['date'] ?? DateTime.now(),
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2100),
                              );
                              if (d != null) setState(() => _items[i]['date'] = d);
                            },
                            child: InputDecorator(
                              decoration: InputDecoration(
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                              ),
                              child: Text(DateFormat('dd-MM-yyyy').format(_items[i]['date'] ?? DateTime.now())),
                            ),
                          ),
                        ),
                      ),
                      DataCell(
                        SizedBox(
                          width: 100,
                          child: TextFormField(
                            initialValue: _items[i]['billAmount'].toString(),
                            keyboardType: TextInputType.number,
                            onChanged: (v) => setState(() => _items[i]['billAmount'] = double.tryParse(v) ?? 0.0),
                            decoration: InputDecoration(
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                            ),
                          ),
                        ),
                      ),
                      DataCell(
                        SizedBox(
                          width: 100,
                          child: TextFormField(
                            initialValue: _items[i]['amountDue'].toString(),
                            keyboardType: TextInputType.number,
                            onChanged: (v) => setState(() => _items[i]['amountDue'] = double.tryParse(v) ?? 0.0),
                            decoration: InputDecoration(
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                            ),
                          ),
                        ),
                      ),
                      DataCell(
                        SizedBox(
                          width: 120,
                          child: InkWell(
                            onTap: () async {
                              final d = await showDatePicker(
                                context: context,
                                initialDate: _items[i]['paymentMadeOn'] ?? DateTime.now(),
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2100),
                              );
                              if (d != null) setState(() => _items[i]['paymentMadeOn'] = d);
                            },
                            child: InputDecorator(
                              decoration: InputDecoration(
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                              ),
                              child: Text(DateFormat('dd-MM-yyyy').format(_items[i]['paymentMadeOn'] ?? DateTime.now())),
                            ),
                          ),
                        ),
                      ),
                      DataCell(
                        IconButton(
                          icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                          onPressed: _items.length > 1 ? () => _removeItem(i) : null,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ),
                    ]),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const Text('Subtotal:', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(width: 12),
                    Text('₹ ${subtotal.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.blue)),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Additional Information section
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.info, size: 18, color: Colors.blue),
                        SizedBox(width: 8),
                        Text('Additional Information', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text('Notes', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _notesCtrl,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'Add any notes for the Vendor...',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _submitting ? null : () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _submitting ? null : _createOrder,
                      style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
                      child: _submitting
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Text('Create Payment'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
