import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../services/accounting/customers/customer_section_apis.dart';
import '../../../services/accounting/sales_order_service.dart';
import '../../../services/accounting/bills_service.dart';

class CreateSalesOrderPage extends StatefulWidget {
  final String organizationId;
  const CreateSalesOrderPage({super.key, required this.organizationId});

  @override
  State<CreateSalesOrderPage> createState() => _CreateSalesOrderPageState();
}

class _CreateSalesOrderPageState extends State<CreateSalesOrderPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;
  bool _loadingCustomers = false;

  // Fields
  final _customerCtrl = TextEditingController();
  final _salesPersonCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  bool _manualCustomer = true;
  String? _selectedCustomerId;
  List<Map<String, dynamic>> _customers = [];
  DateTime _salesDate = DateTime.now();
  DateTime _shipmentDate = DateTime.now().add(const Duration(days: 7));

  // Items
  List<Map<String, dynamic>> _items = [];

  // Taxes
  double _discountPercent = 0;
  double _taxPercent = 0;

  @override
  void initState() {
    super.initState();
    _loadCustomers();

  }

  void _loadCustomers() async {
    setState(() => _loadingCustomers = true);
    
    final queryParams = {
      'organizationId': widget.organizationId,
    };

    final response = await CustomerSectionApiService.getAllCustomerNames(widget.organizationId);
    
    setState(() {
      _loadingCustomers = false;
      if (response.success && response.data != null) {
        _customers = List<Map<String, dynamic>>.from(response.data!);
        } else {
        _customers = [];
      }
    });
  }
  void _addItem() {
    showDialog(
      context: context,
      builder: (context) => _AddItemDialog(
        onAdd: (item) {
          setState(() => _items.add(item));
        },
      ),
    );
  }

  void _removeItem(int index) {
    setState(() {
      _items.removeAt(index);
    });
  }

  double _calculateSubtotal() {
    return _items.fold(0.0, (sum, item) => sum + (item['total'] ?? 0.0));
  }

  double _calculateGrandTotal() {
    double sub = _calculateSubtotal();
    double discount = (sub * _discountPercent) / 100;
    double taxable = sub - discount;
    double tax = (taxable * _taxPercent) / 100;
    return taxable + tax;
  }

  Future<void> _createOrder() async {
    if (!_formKey.currentState!.validate()) return;
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please add at least one item")));
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final res = await SalesOrderService.createOrder(
        organizationId: widget.organizationId,
        customerName: _customerCtrl.text,
        salesPerson: _salesPersonCtrl.text.isEmpty ? null : _salesPersonCtrl.text,
        salesOrderDate: _salesDate.toIso8601String(),
        expectedShipmentDate: _shipmentDate.toIso8601String(),
        items: _items,
        discountPercentage: _discountPercent,
        taxPercentage: _taxPercent,
        customerNotes: _notesCtrl.text.isEmpty ? null : _notesCtrl.text,
        subject: _remarksCtrl.text.isEmpty ? null : _remarksCtrl.text, // Mapping remarks to subject
      );

      if (res.success) {
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message)));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(title: const Text("Create Order"), elevation: 1, backgroundColor: Colors.white, foregroundColor: Colors.black),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildDetailsCard(),
              const SizedBox(height: 16),
              _buildItemsCard(),
              const SizedBox(height: 16),
              _buildTaxCard(),
              const SizedBox(height: 16),
              _buildSummaryCard(),
              const SizedBox(height: 16),
              _buildNotesCard(),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _isSubmitting ? null : _createOrder,
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white),
                    child: _isSubmitting ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text("Create Order"),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Sales Order Details", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label("Customer"),
                       _loadingCustomers
                          ? const CircularProgressIndicator()
                          : DropdownButtonFormField<String>(
                              value: _selectedCustomerId,
                              decoration: _inputDecoration("Select customer"),
                              items: _customers.map((c) => DropdownMenuItem<String>(
                                value: c['_id'] as String?,
                                child: Text(c['customerName'] ?? c['name'] ?? 'Unknown'),
                              )).toList(),
                              onChanged: (v) {
                                setState(() {
                                  _selectedCustomerId = v;
                                  final customer = _customers.firstWhere((c) => c['_id'] == v);
                                  _customerCtrl.text = customer['customerName'] ?? customer['name'] ?? '';
                                });
                              },
                              validator: (v) => v == null ? "Required" : null,
                            ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => setState(() => _manualCustomer = !_manualCustomer),
                  child: Text(_manualCustomer ? "Select from list" : "Manual entry"),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label("Sales Person"),
                    TextFormField(controller: _salesPersonCtrl, decoration: _inputDecoration("Enter sales person name")),
                  ],
                )),
                const SizedBox(width: 16),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label("Remarks"),
                    TextFormField(controller: _remarksCtrl, decoration: _inputDecoration("Enter Remarks")),
                  ],
                )),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _datePicker("Sales Order Date", _salesDate, (d) => _salesDate = d)),
                const SizedBox(width: 16),
                Expanded(child: _datePicker("Expected Shipment Date", _shipmentDate, (d) => _shipmentDate = d)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Order Items *", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue)),
                ElevatedButton.icon(
                  onPressed: _addItem,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text("Add Item"),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white),
                )
              ],
            ),
            const SizedBox(height: 16),
            if (_items.isEmpty)
              const Padding(padding: EdgeInsets.all(20), child: Center(child: Text("No items added yet.")))
            else
              ...List.generate(_items.length, (index) {
                final item = _items[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade200), borderRadius: BorderRadius.circular(8)),
                  child: Row(
                    children: [
                      Text("${index + 1}."),
                      const SizedBox(width: 8),
                      Expanded(flex: 3, child: TextFormField(
                        initialValue: item['itemName'],
                        decoration: _inputDecoration("Item Name"),
                        onChanged: (v) => item['itemName'] = v,
                      )),
                      const SizedBox(width: 8),
                      Expanded(flex: 1, child: TextFormField(
                        initialValue: item['quantity'].toString(),
                        keyboardType: TextInputType.number,
                        decoration: _inputDecoration("Qty"),
                        onChanged: (v) {
                          setState(() {
                            item['quantity'] = double.tryParse(v) ?? 0;
                            item['total'] = (item['quantity'] * item['rate']);
                          });
                        },
                      )),
                      const SizedBox(width: 8),
                      Expanded(flex: 1, child: TextFormField(
                        initialValue: item['rate'].toString(),
                        keyboardType: TextInputType.number,
                        decoration: _inputDecoration("Rate"),
                        onChanged: (v) {
                          setState(() {
                            item['rate'] = double.tryParse(v) ?? 0;
                            item['total'] = (item['quantity'] * item['rate']);
                          });
                        },
                      )),
                      const SizedBox(width: 8),
                      Text("₹${(item['total'] ?? 0).toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold)),
                      IconButton(onPressed: () => _removeItem(index), icon: const Icon(Icons.delete, color: Colors.grey, size: 20))
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildTaxCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Discount & Tax", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label("Discount Percentage (%)"),
                    TextFormField(
                      initialValue: "0",
                      keyboardType: TextInputType.number,
                      decoration: _inputDecoration("0"),
                      onChanged: (v) => setState(() => _discountPercent = double.tryParse(v) ?? 0),
                    ),
                  ],
                )),
                const SizedBox(width: 16),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label("Tax Percentage (%)"),
                    TextFormField(
                      initialValue: "0",
                      keyboardType: TextInputType.number,
                      decoration: _inputDecoration("0"),
                      onChanged: (v) => setState(() => _taxPercent = double.tryParse(v) ?? 0),
                    ),
                  ],
                )),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Card(
      color: Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text("Subtotal:"),
              Text("₹${_calculateSubtotal().toStringAsFixed(2)}"),
            ]),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text("Grand Total:", style: TextStyle(fontWeight: FontWeight.bold)),
              Text("₹${_calculateGrandTotal().toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue, fontSize: 16)),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Additional Information", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 3,
              decoration: _inputDecoration("Add any notes for the customer..."),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)));

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      isDense: true,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide(color: Colors.grey.shade300)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    );
  }

  Widget _datePicker(String label, DateTime date, Function(DateTime) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),
        InkWell(
          onTap: () async {
            final d = await showDatePicker(context: context, initialDate: date, firstDate: DateTime(2000), lastDate: DateTime(2100));
            if (d != null) setState(() => onChanged(d));
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(4)),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(DateFormat('dd-MM-yyyy').format(date)),
              const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
            ]),
          ),
        ),
      ],
    );
  }
}

class _AddItemDialog extends StatefulWidget {
  final Function(Map<String, dynamic>) onAdd;
  const _AddItemDialog({required this.onAdd});

  @override
  State<_AddItemDialog> createState() => _AddItemDialogState();
}

class _AddItemDialogState extends State<_AddItemDialog> {
  final _itemNameCtrl = TextEditingController();
  final _quantityCtrl = TextEditingController(text: '1');
  final _rateCtrl = TextEditingController(text: '0');
  final _formKey = GlobalKey<FormState>();

  double get _total => (double.tryParse(_quantityCtrl.text) ?? 0) * (double.tryParse(_rateCtrl.text) ?? 0);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Item'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _itemNameCtrl,
              decoration: const InputDecoration(labelText: 'Item Name *', border: OutlineInputBorder()),
              validator: (v) => v?.isEmpty == true ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _quantityCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Quantity', border: OutlineInputBorder()),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _rateCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Rate', border: OutlineInputBorder()),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text('Total: ₹${_total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              widget.onAdd({
                'itemName': _itemNameCtrl.text,
                'quantity': double.tryParse(_quantityCtrl.text) ?? 1,
                'rate': double.tryParse(_rateCtrl.text) ?? 0,
                'total': _total,
              });
              Navigator.pop(context);
            }
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}