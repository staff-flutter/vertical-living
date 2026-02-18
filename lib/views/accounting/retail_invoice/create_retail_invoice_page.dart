import 'package:flutter/material.dart';
import 'package:vertical_living/services/accounting/customers/customer_section_apis.dart';
import 'package:vertical_living/services/accounting/retail_invoice/retail_invoice_apis.dart';
import 'package:vertical_living/services/project_service.dart';

class CreateRetailInvoicePage extends StatefulWidget {
  final String organizationId;

  const CreateRetailInvoicePage({Key? key, required this.organizationId}) : super(key: key);

  @override
  _CreateRetailInvoicePageState createState() => _CreateRetailInvoicePageState();
}

class _CreateRetailInvoicePageState extends State<CreateRetailInvoicePage> {
  final _formKey = GlobalKey<FormState>();
  bool _manualCustomer = false;
  String? _selectedCustomerId;
  String? _selectedProjectId;
  final _customerNameController = TextEditingController();
  final _salesPersonController = TextEditingController();
  final _remarksController = TextEditingController();
  final _invoiceDateController = TextEditingController();
  final _dueDateController = TextEditingController();
  final _discountController = TextEditingController(text: '0');
  final _taxController = TextEditingController(text: '0');
  final _customerNotesController = TextEditingController();
  List<Map<String, dynamic>> _items = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Retail Invoice'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(onPressed: _createInvoice, child: const Text('Create Invoice')),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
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
              _buildInvoiceSummary(),
              const SizedBox(height: 20),
              _buildCustomerNotes(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInvoiceDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Invoice Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        _buildCustomerDropdown(),
        CheckboxListTile(
          title: const Text('Enter customer name manually'),
          value: _manualCustomer,
          onChanged: (value) => setState(() => _manualCustomer = value!),
        ),
        if (_manualCustomer) TextFormField(controller: _customerNameController, decoration: const InputDecoration(labelText: 'Customer Name')),
        TextFormField(controller: _salesPersonController, decoration: const InputDecoration(labelText: 'Sales Person')),
        TextFormField(controller: _remarksController, decoration: const InputDecoration(labelText: 'Remarks')),
        TextFormField(controller: _invoiceDateController, decoration: const InputDecoration(labelText: 'Invoice Date')),
        _buildProjectDropdown(),
      ],
    );
  }

  Widget _buildCustomerDropdown() {
    return FutureBuilder<dynamic>(
      future: CustomerSectionApiService.getAllCustomerNames(widget.organizationId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CircularProgressIndicator();
        }
        if (snapshot.hasError || !snapshot.hasData || snapshot.data.data == null) {
          return const Text('Could not load customers.');
        }
        final customers = snapshot.data.data as List<dynamic>;
        final customerItems = customers
            .where((c) => c is Map<String, dynamic> && c['_id'] != null && c['firstName'] != null)
            .map<DropdownMenuItem<String>>((customer) {
          return DropdownMenuItem<String>(
            value: customer['_id'].toString(),
            child: Text(customer['firstName'].toString()),
          );
        }).toList();

        return DropdownButtonFormField<String>(
          value: _selectedCustomerId,
          hint: const Text('Select Customer'),
          onChanged: (value) => setState(() => _selectedCustomerId = value),
          items: customerItems,
        );
      },
    );
  }

  Widget _buildProjectDropdown() {
    return FutureBuilder<Map<String, dynamic>>(
      future: ProjectService.getProjects(organizationId: widget.organizationId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CircularProgressIndicator();
        }
        if (snapshot.hasError || !snapshot.hasData || snapshot.data!['data'] == null) {
          return const Text('Could not load projects.');
        }
        final projects = snapshot.data!['data'] as List<dynamic>;
        final projectItems = projects
            .where((p) => p is Map<String, dynamic> && p['_id'] != null && p['projectName'] != null)
            .map<DropdownMenuItem<String>>((project) {
          return DropdownMenuItem<String>(
            value: project['_id'].toString(),
            child: Text(project['projectName'].toString()),
          );
        }).toList();

        return DropdownButtonFormField<String>(
          value: _selectedProjectId,
          hint: const Text('Select Project'),
          onChanged: (value) => setState(() => _selectedProjectId = value),
          items: projectItems,
        );
      },
    );
  }

  Widget _buildInvoiceItems() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Invoice Items', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ElevatedButton.icon(onPressed: _showAddItemDialog, icon: const Icon(Icons.add), label: const Text('Add Item')),
          ],
        ),
        const SizedBox(height: 10),
        ..._items.asMap().entries.map((entry) {
          int index = entry.key;
          Map<String, dynamic> item = entry.value;
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(item['itemName'], style: const TextStyle(fontWeight: FontWeight.bold)), IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => setState(() => _items.removeAt(index)))],), 
                  const Divider(),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Unit'), Text(item['unit'] ?? 'nos')]),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Quantity'), Text(item['quantity'].toString())]),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Rate'), Text(item['rate'].toString())]),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Total'), Text(item['totalCost'].toString())]),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildDiscountAndTax() {
    return Row(children: [Expanded(child: TextFormField(controller: _discountController, decoration: const InputDecoration(labelText: 'Discount (%)'))), const SizedBox(width: 10), Expanded(child: TextFormField(controller: _taxController, decoration: const InputDecoration(labelText: 'Tax (%)')))],);
  }

  Widget _buildInvoiceSummary() {
    double subtotal = _items.fold(0, (sum, item) => sum + (item['totalCost'] ?? 0));
    double discountPercentage = double.tryParse(_discountController.text) ?? 0;
    double taxPercentage = double.tryParse(_taxController.text) ?? 0;
    double discountAmount = subtotal * (discountPercentage / 100);
    double taxAmount = (subtotal - discountAmount) * (taxPercentage / 100);
    double grandTotal = subtotal - discountAmount + taxAmount;

    return Column(
      children: [
        _buildSummaryRow('Subtotal:', '₹${subtotal.toStringAsFixed(2)}'),
        _buildSummaryRow('Grand Total:', '₹${grandTotal.toStringAsFixed(2)}'),
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(label), Text(value, style: const TextStyle(fontWeight: FontWeight.bold))]),
    );
  }

  Widget _buildCustomerNotes() {
    return TextFormField(controller: _customerNotesController, decoration: const InputDecoration(labelText: 'Customer Notes'), maxLines: 3);
  }

  void _showAddItemDialog() {
    final itemNameController = TextEditingController();
    final quantityController = TextEditingController();
    final rateController = TextEditingController();
    String selectedUnit = 'nos';
    final units = ['nos', 'pcs', 'kg', 'g', 'm', 'sqm', 'ltr', 'bunch'];

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Add Item'),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: itemNameController, decoration: const InputDecoration(labelText: 'Item Name')),
                  DropdownButtonFormField<String>(
                    value: selectedUnit,
                    decoration: const InputDecoration(labelText: 'Unit'),
                    items: units.map((String unit) => DropdownMenuItem<String>(value: unit, child: Text(unit))).toList(),
                    onChanged: (newValue) => setState(() => selectedUnit = newValue!),
                  ),
                  TextField(controller: quantityController, decoration: const InputDecoration(labelText: 'Quantity'), keyboardType: TextInputType.number),
                  TextField(controller: rateController, decoration: const InputDecoration(labelText: 'Rate'), keyboardType: TextInputType.number),
                ],
              );
            },
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _items.add({
                    'itemName': itemNameController.text,
                    'quantity': int.parse(quantityController.text),
                    'rate': double.parse(rateController.text),
                    'unit': selectedUnit,
                    'totalCost': int.parse(quantityController.text) * double.parse(rateController.text),
                  });
                });
                Navigator.pop(dialogContext);
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _createInvoice() async {
    if (_formKey.currentState!.validate()) {
      final invoiceData = {
        'organizationId': widget.organizationId,
        'customerId': _selectedCustomerId,
        'customerName': _manualCustomer ? _customerNameController.text : null,
        'projectId': _selectedProjectId,
        'salesPerson': _salesPersonController.text,
        'subject': _remarksController.text,
        'invoiceDate': _invoiceDateController.text,
        'dueDate': _dueDateController.text,
        'items': _items,
        'discountPercentage': double.tryParse(_discountController.text) ?? 0,
        'taxPercentage': double.tryParse(_taxController.text) ?? 0,
        'customerNotes': _customerNotesController.text,
      };
      final response = await RetailInvoiceSectionApiService.createRetailInvoice(invoiceData);
      if (response.success) {
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to create invoice: ${response.message}')));
      }
    }
  }
}
