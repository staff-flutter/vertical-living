import 'package:flutter/material.dart';
import 'package:vertical_living/services/accounting/customers/customer_section_apis.dart';
import 'package:vertical_living/services/accounting/invoice/invoice_page_apis.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

class CreateInvoicePage extends StatefulWidget {
  final String organizationId;

  const CreateInvoicePage({Key? key, required this.organizationId}) : super(key: key);

  @override
  _CreateInvoicePageState createState() => _CreateInvoicePageState();
}

class _CreateInvoicePageState extends State<CreateInvoicePage> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedCustomerId;
  String? _selectedProjectId;
  final _invoiceDateController = TextEditingController();
  final _dueDateController = TextEditingController();
  final _remarksController = TextEditingController();
  final _customerNotesController = TextEditingController();
  final _manualCustomerNameController = TextEditingController();
  final _discountController = TextEditingController(text: '0');
  final _taxPercentageController = TextEditingController(text: '18');
  List<Map<String, dynamic>> _items = [];
  bool _useManualCustomerName = false;
  String _selectedCustomerName = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Invoice'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: _createInvoice,
            child: const Text('Create Invoice'),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: EdgeInsets.all(constraints.maxWidth > 600 ? 24.0 : 16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInvoiceDetails(),
                    const SizedBox(height: 20),
                    _buildInvoiceItems(),
                    const SizedBox(height: 20),
                    _buildDiscountAndTax(),
                    const SizedBox(height: 20),
                    _buildCustomerNotes(),
                    SizedBox(height: MediaQuery.of(context).viewInsets.bottom + 20),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildInvoiceDetails() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Invoice Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            FutureBuilder<dynamic>(
              future: CustomerSectionApiService.getAllCustomerNames(widget.organizationId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const CircularProgressIndicator();
                }
                if (snapshot.hasError || !snapshot.hasData || !snapshot.data.success) {
                  return const Text('Failed to load customers');
                }
                final customers = snapshot.data.data as List? ?? [];
                final customerItems = [
                  const DropdownMenuItem<String>(
                    value: '',
                    child: Text('Select Customer'),
                  ),
                  ...customers.map<DropdownMenuItem<String>>((customer) {
                    return DropdownMenuItem<String>(
                      value: customer['_id'] ?? '',
                      child: Text(customer['customerName'] ?? 'Unknown'),
                    );
                  }),
                ];
                
                return DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Customer',
                    border: OutlineInputBorder(),
                  ),
                  value: _selectedCustomerId ?? '',
                  onChanged: (value) {
                    setState(() {
                      if (value == '') {
                        _selectedCustomerId = null;
                        _selectedCustomerName = '';
                        _selectedProjectId = null;
                      } else {
                        _selectedCustomerId = value;
                        final customer = customers.firstWhere((c) => c['_id'] == value, orElse: () => {});
                        _selectedCustomerName = customer['customerName'] ?? '';
                        _selectedProjectId = null;
                      }
                    });
                  },
                  items: customerItems,
                );
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Checkbox(
                  value: _useManualCustomerName,
                  onChanged: (value) => setState(() => _useManualCustomerName = value ?? false),
                ),
                const Text('Use manual customer name'),
              ],
            ),
            if (_useManualCustomerName)
              TextFormField(
                controller: _manualCustomerNameController,
                decoration: const InputDecoration(
                  labelText: 'Customer Name',
                  border: OutlineInputBorder(),
                ),
              )
            else if (_selectedCustomerName.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    const Text('Customer: ', style: TextStyle(fontWeight: FontWeight.w500)),
                    Text(_selectedCustomerName),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            // Project Dropdown
            FutureBuilder<dynamic>(
              future: _selectedCustomerId != null ? _getProjects() : null,
              builder: (context, snapshot) {
                if (_selectedCustomerId == null) {
                  return const SizedBox.shrink();
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const CircularProgressIndicator();
                }
                if (snapshot.hasError || !snapshot.hasData) {
                  return const Text('No projects available');
                }
                final projects = snapshot.data as List? ?? [];
                final projectItems = [
                  const DropdownMenuItem<String>(
                    value: '',
                    child: Text('Select Project (Optional)'),
                  ),
                  ...projects.map<DropdownMenuItem<String>>((project) {
                    return DropdownMenuItem<String>(
                      value: project['_id'] ?? '',
                      child: Text(project['projectName'] ?? 'Unknown Project'),
                    );
                  }),
                ];
                
                return DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Project',
                    border: OutlineInputBorder(),
                  ),
                  value: _selectedProjectId ?? '',
                  onChanged: (value) {
                    setState(() {
                      _selectedProjectId = value == '' ? null : value;
                    });
                  },
                  items: projectItems,
                );
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _remarksController,
              decoration: const InputDecoration(
                labelText: 'Remarks',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _invoiceDateController,
                    decoration: const InputDecoration(
                      labelText: 'Invoice Date',
                      border: OutlineInputBorder(),
                    ),
                    readOnly: true,
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                      );
                      if (date != null) {
                        _invoiceDateController.text = '${date.day}/${date.month}/${date.year}';
                      }
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _dueDateController,
                    decoration: const InputDecoration(
                      labelText: 'Due Date',
                      border: OutlineInputBorder(),
                    ),
                    readOnly: true,
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now().add(const Duration(days: 30)),
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2030),
                      );
                      if (date != null) {
                        _dueDateController.text = '${date.day}/${date.month}/${date.year}';
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInvoiceItems() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Invoice Items', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ElevatedButton.icon(
                  onPressed: () => _showAddItemDialog(),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Item'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_items.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Text('No items added yet', style: TextStyle(color: Colors.grey)),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _items.length,
                itemBuilder: (context, index) {
                  final item = _items[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(item['itemName'] ?? ''),
                      subtitle: Text('${item['quantity']} ${item['unit']} x ₹${item['rate']} = ₹${item['totalCost']}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () => _showAddItemDialog(editIndex: index),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => setState(() => _items.removeAt(index)),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiscountAndTax() {
    double subtotal = _items.fold(0, (sum, item) => sum + (item['totalCost'] ?? 0));
    double discount = double.tryParse(_discountController.text) ?? 0;
    double taxPercentage = double.tryParse(_taxPercentageController.text) ?? 0;
    double taxAmount = subtotal * (taxPercentage / 100);
    double grandTotal = subtotal - discount + taxAmount;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildSummaryRow('Subtotal:', '₹${subtotal.toStringAsFixed(2)}'),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Discount:', style: TextStyle(fontSize: 14)),
                  SizedBox(
                    width: 150,
                    child: TextFormField(
                      controller: _discountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        prefixText: '₹',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) => setState(() {}),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Tax (%):', style: TextStyle(fontSize: 14)),
                  SizedBox(
                    width: 150,
                    child: TextFormField(
                      controller: _taxPercentageController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        suffixText: '%',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) => setState(() {}),
                    ),
                  ),
                ],
              ),
            ),
            _buildSummaryRow('Tax Amount:', '₹${taxAmount.toStringAsFixed(2)}'),
            const Divider(thickness: 2),
            _buildSummaryRow('Grand Total:', '₹${grandTotal.toStringAsFixed(2)}', isTotal: true),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? Colors.green.shade700 : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerNotes() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Customer Notes', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextFormField(
              controller: _customerNotesController,
              decoration: const InputDecoration(
                labelText: 'Additional notes for customer',
                border: OutlineInputBorder(),
                hintText: 'Enter any additional information...',
              ),
              maxLines: 4,
            ),
          ],
        ),
      ),
    );
  }
  List<Map<String, dynamic>> projects = [];
  String? selectedProjectId;
  final ApiService apiService = ApiService();
  Future<List> _getProjects() async {
    final res = await apiService.getAllProjects(orgId: widget.organizationId);
    if (res.success && res.data != null) {
      projects = List<Map<String, dynamic>>.from(res.data!);
      if (projects.isNotEmpty) {
        // default to first project id
        selectedProjectId = projects.first['id']?.toString() ??
            projects.first['_id']?.toString();
      } else {
        selectedProjectId = null;
      }
    } else {
      projects = [];
      selectedProjectId = null;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.message ?? "Failed to load projects")),
      );
    }
    return projects;
  }

  void _showAddItemDialog({int? editIndex}) {
    final isEditing = editIndex != null;
    final existingItem = isEditing ? _items[editIndex] : null;
    
    final itemNameController = TextEditingController(text: existingItem?['itemName'] ?? '');
    final quantityController = TextEditingController(text: existingItem?['quantity']?.toString() ?? '');
    final rateController = TextEditingController(text: existingItem?['rate']?.toString() ?? '');
    final unitController = TextEditingController(text: existingItem?['unit'] ?? 'nos');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(isEditing ? 'Edit Item' : 'Add Item'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: itemNameController,
                  decoration: const InputDecoration(
                    labelText: 'Item Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: unitController,
                  decoration: const InputDecoration(
                    labelText: 'Unit',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: quantityController,
                  decoration: const InputDecoration(
                    labelText: 'Quantity',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: rateController,
                  decoration: const InputDecoration(
                    labelText: 'Rate',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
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
              onPressed: () {
                if (itemNameController.text.isNotEmpty &&
                    quantityController.text.isNotEmpty &&
                    rateController.text.isNotEmpty) {
                  final quantity = double.tryParse(quantityController.text) ?? 0;
                  final rate = double.tryParse(rateController.text) ?? 0;
                  final item = {
                    'itemName': itemNameController.text,
                    'quantity': quantity,
                    'rate': rate,
                    'unit': unitController.text,
                    'totalCost': quantity * rate,
                  };
                  
                  setState(() {
                    if (isEditing) {
                      _items[editIndex] = item;
                    } else {
                      _items.add(item);
                      }
                  });
                  Navigator.pop(context);
                }
              },
              child: Text(isEditing ? 'Update' : 'Add'),
            ),
          ],
        );
      },
    );
  }

  void _createInvoice() async {
    if (_formKey.currentState!.validate()) {
      if (_items.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please add at least one item')),
        );
        return;
      }

      final customerName = _useManualCustomerName 
          ? _manualCustomerNameController.text 
          : _selectedCustomerName;
      
      final subtotal = _items.fold(0.0, (sum, item) => sum + (item['totalCost'] ?? 0));
      final discount = double.tryParse(_discountController.text) ?? 0;
      final taxPercentage = double.tryParse(_taxPercentageController.text) ?? 0;
      final taxAmount = subtotal * (taxPercentage / 100);

      final invoiceData = {
        'organizationId': widget.organizationId,
        'customerId': _useManualCustomerName ? null : (_selectedCustomerId == '' ? null : _selectedCustomerId),
        'customerName': customerName,
        'projectId': _selectedProjectId == '' ? null : _selectedProjectId,
        'invoiceDate': _invoiceDateController.text,
        'dueDate': _dueDateController.text,
        'subject': _remarksController.text,
        'items': _items,
        'subTotal': subtotal,
        'discount': discount,
        'taxPercentage': taxPercentage,
        'taxAmount': taxAmount,
        'grandTotal': subtotal - discount + taxAmount,
        'customerNotes': _customerNotesController.text,
        'useManualCustomerName': _useManualCustomerName,
      };

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('Creating invoice...'),
            ],
          ),
        ),
      );

      try {
        final response = await InvoiceSectionApiService.createInvoice(invoiceData);
        Navigator.pop(context); // Close loading dialog
        
        if (response.success) {
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Invoice created successfully')),
          );
        } else {
          throw Exception(response.message);
        }
      } catch (e) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create invoice: $e')),
        );
      }
    }
  }
}