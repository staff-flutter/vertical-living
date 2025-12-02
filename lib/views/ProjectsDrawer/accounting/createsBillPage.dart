// ...existing code...
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../services/accounting/accounts_service.dart';
import '../../../services/accounting/bills_service.dart';


class CreateBillPage extends StatefulWidget {
  final String organizationId;
  const CreateBillPage({super.key, required this.organizationId});

  @override
  State<CreateBillPage> createState() => _CreateBillPageState();
}

class _CreateBillPageState extends State<CreateBillPage> {
  final _formKey = GlobalKey<FormState>();

  // Basic fields
  String _vendorName = '';
  String? _vendorId;
  bool _manualVendor = false;
  bool _allowManualVendor = false;
  String _selectedVendorValue = 'Select Vendor';
  final _manualVendorCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();
  DateTime _billDate = DateTime.now();
  DateTime _dueDate = DateTime.now().add(const Duration(days: 10));

  // Items list
  List<Map<String, dynamic>> _items = [];
  List<Map<String, dynamic>> _vendors = [];
  String? _selectedVendorId;

  final _discountCtrl = TextEditingController(text: '0');
  final _taxCtrl = TextEditingController(text: '0');
  bool _loadingVendors = true;
  bool _submitting = false;
  @override
  void initState() {
    super.initState();
    _loadVendors();
  }

  @override
  void dispose() {
    _remarksCtrl.dispose();
    _discountCtrl.dispose();
    _taxCtrl.dispose();
    _manualVendorCtrl.dispose();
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

  void _addItem() {
    setState(() {
      _items.add({
        'itemName': '',
        'quantity': 1.0,
        'rate': 0.0,
        'total': 0.0,
      });
    });
  }

  void _removeItem(int index) {
    setState(() {
      _items.removeAt(index);
    });
  }

  void _updateItemTotal(int index) {
    setState(() {
      final qty = _items[index]['quantity'] ?? 0.0;
      final rate = _items[index]['rate'] ?? 0.0;
      _items[index]['total'] = qty * rate;
    });
  }

  Future<void> _pickDate(BuildContext ctx, bool isBillDate) async {
    final d = await showDatePicker(
      context: ctx,
      initialDate: isBillDate ? _billDate : _dueDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => isBillDate ? _billDate = d : _dueDate = d);
  }

  Future<void> _createBill() async {
    if (_formKey.currentState?.validate() != true) return;
    
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one item')),
      );
      return;
    }
    
    setState(() => _submitting = true);

    final subtotal = _items.fold<double>(0, (sum, item) => sum + (item['total'] ?? 0.0));
    final discountPercent = double.tryParse(_discountCtrl.text) ?? 0;
    final taxPercent = double.tryParse(_taxCtrl.text) ?? 0;
    final afterDiscount = subtotal - (subtotal * discountPercent / 100);
    final tax = afterDiscount * taxPercent / 100;
    final grandTotal = afterDiscount + tax;

    try {
      final resp = await BillsService.createBill(
        organizationId: widget.organizationId,
        vendorId: _vendorId,
        vendorName: _vendorName,
        accountsPayable: 'Accounts Payable',
        billDate: DateFormat('yyyy-MM-dd').format(_billDate),
        dueDate: DateFormat('yyyy-MM-dd').format(_dueDate),
        items: _items,
        totalAmount: grandTotal,
        discountPercentage: discountPercent,
        taxPercentage: taxPercent,
        notes: _remarksCtrl.text.trim().isEmpty ? null : _remarksCtrl.text.trim(),
      );
      
      if (resp.success) {
        Navigator.of(context).pop(true);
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
    final billDateLabel = DateFormat('dd-MM-yyyy').format(_billDate);
    final dueDateLabel = DateFormat('dd-MM-yyyy').format(_dueDate);
    return Scaffold(
      appBar: AppBar(title: const Text('Create Bill')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Form(
              key: _formKey,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                // Bill details (top row)
                Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Vendor'),
                      _loadingVendors
                          ? const LinearProgressIndicator()
                          : DropdownButtonFormField<String>(
                              value: _selectedVendorValue,
                              items: [
                                const DropdownMenuItem(value: 'Select Vendor', child: Text('Select Vendor')),
                                ..._vendors.map((vendor) => DropdownMenuItem(
                                      value: '${vendor['_id']} - ${vendor['name']}',
                                      child: Text(vendor['name'] ?? 'Unknown'),
                                    )),
                              ],
                              onChanged: _allowManualVendor ? null : (value) {
                                setState(() {
                                  _selectedVendorValue = value ?? 'Select Vendor';
                                  if (value == 'Select Vendor') {
                                    _selectedVendorId = null;
                                    _vendorId = null;
                                    _vendorName = '';
                                  } else {
                                    final vendorId = value?.split(' - ').first;
                                    final selectedVendor = _vendors.firstWhere(
                                      (v) => v['_id'] == vendorId,
                                      orElse: () => {},
                                    );
                                    _selectedVendorId = selectedVendor['_id'];
                                    _vendorId = selectedVendor['_id'];
                                    _vendorName = selectedVendor['name'] ?? '';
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
                    ]),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Checkbox(value: _allowManualVendor, onChanged: (v) => setState(() => _allowManualVendor = v ?? false)),
                        const Text('Enter name manually'),
                      ]),
                      TextFormField(
                        controller: _manualVendorCtrl,
                        enabled: _allowManualVendor,
                        decoration: const InputDecoration(hintText: 'Enter Vendor name'),
                        onChanged: (v) => _vendorName = v,
                        validator: (s) {
                          if (_allowManualVendor && (s == null || s.trim().isEmpty)) return 'Enter vendor name';
                          return null;
                        },
                      ),
                    ]),
                  ),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: TextFormField(decoration: const InputDecoration(hintText: 'Remarks'), controller: _remarksCtrl)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: InkWell(
                      onTap: () => _pickDate(context, true),
                      child: InputDecorator(
                        decoration: const InputDecoration(labelText: 'Bill Date'),
                        child: Text(billDateLabel),
                      ),
                    ),
                  ),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => _pickDate(context, false),
                      child: InputDecorator(
                        decoration: const InputDecoration(labelText: 'Due Date'),
                        child: Text(dueDateLabel),
                      ),
                    ),
                  ),
                ]),
                const SizedBox(height: 12),

                // Items section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Items *', style: TextStyle(fontWeight: FontWeight.bold)),
                    ElevatedButton.icon(
                      onPressed: _addItem,
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Add Item'),
                      style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_items.isNotEmpty)
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        // Header
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(8),
                              topRight: Radius.circular(8),
                            ),
                          ),
                          child: const Row(
                            children: [
                              Expanded(flex: 3, child: Text('Item Name', style: TextStyle(fontWeight: FontWeight.bold))),
                              SizedBox(width: 8),
                              Expanded(flex: 1, child: Text('Quantity', style: TextStyle(fontWeight: FontWeight.bold))),
                              SizedBox(width: 8),
                              Expanded(flex: 1, child: Text('Rate', style: TextStyle(fontWeight: FontWeight.bold))),
                              SizedBox(width: 8),
                              Expanded(flex: 1, child: Text('Total', style: TextStyle(fontWeight: FontWeight.bold))),
                              SizedBox(width: 8),
                              SizedBox(width: 40, child: Text('Action', style: TextStyle(fontWeight: FontWeight.bold))),
                            ],
                          ),
                        ),
                        // Items
                        ...List.generate(_items.length, (index) {
                          return Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: index < _items.length - 1 ? Colors.grey.shade300 : Colors.transparent,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: TextFormField(
                                    initialValue: _items[index]['itemName'],
                                    decoration: const InputDecoration(
                                      hintText: 'Enter item name',
                                      border: OutlineInputBorder(),
                                      isDense: true,
                                    ),
                                    onChanged: (value) {
                                      _items[index]['itemName'] = value;
                                    },
                                    validator: (value) {
                                      if (value == null || value.trim().isEmpty) {
                                        return 'Required';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 1,
                                  child: TextFormField(
                                    initialValue: _items[index]['quantity'].toString(),
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      border: OutlineInputBorder(),
                                      isDense: true,
                                    ),
                                    onChanged: (value) {
                                      _items[index]['quantity'] = double.tryParse(value) ?? 0.0;
                                      _updateItemTotal(index);
                                    },
                                    validator: (value) {
                                      if (value == null || double.tryParse(value) == null || double.parse(value) <= 0) {
                                        return 'Required';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 1,
                                  child: TextFormField(
                                    initialValue: _items[index]['rate'].toString(),
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      border: OutlineInputBorder(),
                                      isDense: true,
                                    ),
                                    onChanged: (value) {
                                      _items[index]['rate'] = double.tryParse(value) ?? 0.0;
                                      _updateItemTotal(index);
                                    },
                                    validator: (value) {
                                      if (value == null || double.tryParse(value) == null || double.parse(value) <= 0) {
                                        return 'Required';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 1,
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade50,
                                      border: Border.all(color: Colors.grey.shade300),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      '₹${_items[index]['total'].toStringAsFixed(2)}',
                                      style: const TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                SizedBox(
                                  width: 40,
                                  child: IconButton(
                                    onPressed: () => _removeItem(index),
                                    icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                if (_items.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Center(
                      child: Text(
                        'No items added. Click "Add Item" to get started.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  ),
                const SizedBox(height: 12),

                // Discount & Tax
                Row(children: [
                  Expanded(child: TextFormField(controller: _discountCtrl, decoration: const InputDecoration(labelText: 'Discount %'))),
                  const SizedBox(width: 8),
                  Expanded(child: TextFormField(controller: _taxCtrl, decoration: const InputDecoration(labelText: 'Tax %'))),
                ]),
                const SizedBox(height: 12),

                // Summary (computed locally)
                const Text('Bill Summary'),
                const SizedBox(height: 6),
                Card(
                  color: Colors.blue.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Builder(builder: (_) {
                      final subtotal = _items.fold<double>(0, (sum, item) => sum + (item['total'] ?? 0.0));
                      final discountPercent = double.tryParse(_discountCtrl.text) ?? 0;
                      final taxPercent = double.tryParse(_taxCtrl.text) ?? 0;
                      final afterDiscount = subtotal - (subtotal * discountPercent / 100);
                      final tax = afterDiscount * taxPercent / 100;
                      final grandTotal = afterDiscount + tax;
                      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Subtotal:'), Text('₹ ${subtotal.toStringAsFixed(2)}')]),
                        const SizedBox(height: 6),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Grand Total:'), Text('₹ ${grandTotal.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold))]),
                      ]);
                    }),
                  ),
                ),
                const SizedBox(height: 12),

                // Notes
                const Text('Additional Information'),
                const SizedBox(height: 6),
                TextFormField(controller: TextEditingController(), minLines: 2, maxLines: 4, decoration: const InputDecoration(hintText: 'Add any notes for the Vendor...')),

                const SizedBox(height: 16),
                Row(children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _submitting ? null : () => Navigator.of(context).pop(false),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _submitting ? null : _createBill,
                      child: _submitting ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text('Create Bill'),
                    ),
                  ),
                ]),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
// ...existing code...