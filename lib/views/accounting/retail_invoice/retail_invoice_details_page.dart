import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vertical_living/services/accounting/customers/customer_section_apis.dart';
import 'package:vertical_living/services/accounting/retail_invoice/retail_invoice_apis.dart';
import 'package:vertical_living/services/project_service.dart';

class RetailInvoiceDetailsPage extends StatefulWidget {
  final String invoiceId;

  const RetailInvoiceDetailsPage({Key? key, required this.invoiceId}) : super(key: key);

  @override
  _RetailInvoiceDetailsPageState createState() => _RetailInvoiceDetailsPageState();
}

class _RetailInvoiceDetailsPageState extends State<RetailInvoiceDetailsPage> {
  late Future<Map<String, dynamic>> _pageDataFuture;
  bool _isEditing = false;

  Map<String, dynamic>? _invoiceData;
  List<dynamic>? _customers;
  List<dynamic>? _projects;
  List<Map<String, dynamic>> _items = [];
  Map<String, dynamic>? _pdf;

  // Controllers for editing
  String? _selectedCustomerId;
  String? _selectedProjectId;
  final _discountController = TextEditingController();
  final _taxController = TextEditingController();
  final _customerNotesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _pageDataFuture = _fetchPageData();
  }

  Future<Map<String, dynamic>> _fetchPageData() async {
    final invoiceResponse = await RetailInvoiceSectionApiService.getSingleRetailInvoice(widget.invoiceId);
    if (!invoiceResponse.success) {
      throw Exception('Failed to load invoice');
    }
    final invoiceData = invoiceResponse.data;
    final organizationId = invoiceData['organizationId'];

    if (organizationId == null) {
      throw Exception('Organization ID is missing');
    }

    // Fetch customers and projects in parallel
    final customersFuture = CustomerSectionApiService.getAllCustomerNames(organizationId);
    final projectsFuture = ProjectService.getProjects(organizationId: organizationId);

    final responses = await Future.wait([customersFuture, projectsFuture]);

    final customerResponse = responses[0] as dynamic;
    final projectResponse = responses[1] as Map<String, dynamic>;

    return {
      'invoice': invoiceData,
      'customers': customerResponse.success ? customerResponse.data : [],
      'projects': projectResponse['ok'] == true ? projectResponse['data'] : [],
    };
  }

  void _initializeData(Map<String, dynamic> data) {
    _invoiceData = data['invoice'];
    _customers = data['customers'];
    _projects = data['projects'];

    if (_invoiceData != null) {
      _selectedCustomerId = _invoiceData!['customerId'];
      _selectedProjectId = _invoiceData!['projectId'];
      _discountController.text = (_invoiceData!['discountPercentage'] ?? 0).toString();
      _taxController.text = (_invoiceData!['taxPercentage'] ?? 0).toString();
      _customerNotesController.text = _invoiceData!['customerNotes'] ?? '';

      final itemsData = _invoiceData!['items'];
      _items = (itemsData is List) ? List<Map<String, dynamic>>.from(itemsData) : [];
      
      _pdf = _invoiceData!['pdfData'];
    }
  }

  @override
  void dispose() {
    _discountController.dispose();
    _taxController.dispose();
    _customerNotesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Retail Invoice Details' : 'Retail Invoice Details'),
        actions: [
          if (_isEditing)
            TextButton(
              onPressed: () {
                setState(() {
                  _isEditing = false;
                  // Reset changes
                  _initializeData({
                    'invoice': _invoiceData,
                    'customers': _customers,
                    'projects': _projects
                  });
                });
              },
              child: const Text('Cancel'),
            ),
          IconButton(
            icon: Icon(_isEditing ? Icons.save : Icons.edit),
            onPressed: () {
              if (_isEditing) {
                _updateInvoice();
              } else {
                setState(() => _isEditing = true);
              }
            },
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _pageDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData) {
            return const Center(child: Text('Failed to load invoice data.'));
          } else {
            if (_invoiceData == null) {
              _initializeData(snapshot.data!);
            }
            return _buildInvoiceForm();
          }
        },
      ),
    );
  }

  Widget _buildInvoiceForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          _buildRetailInvoiceDetails(),
          const SizedBox(height: 16),
          _buildInvoiceItems(),
          const SizedBox(height: 16),
          _buildSummary(),
          const SizedBox(height: 16),
          _buildCustomerNotes(),
          const SizedBox(height: 16),
          _buildPdfSection(),
        ],
      ),
    );
  }

  Widget _buildRetailInvoiceDetails() {
    String projectName = 'N/A';
    if (_selectedProjectId != null && _projects != null) {
      final project = _projects!.firstWhere((p) => p['_id'] == _selectedProjectId, orElse: () => null);
      if (project != null) {
        projectName = project['projectName'] ?? 'N/A';
      }
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Invoice Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _isEditing
                ? _buildCustomerDropdown()
                : _buildDetailRow('Customer:', _invoiceData!['customerName'] ?? 'N/A'),
            const SizedBox(height: 12),
            _isEditing
                ? _buildProjectDropdown()
                : _buildDetailRow('Project:', projectName),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerDropdown() {
      final List<DropdownMenuItem<String>> menuItems = (_customers ?? [])
          .where((c) => c is Map<String, dynamic> && c['_id'] != null && c['firstName'] != null)
          .map<DropdownMenuItem<String>>((c) => DropdownMenuItem<String>(
                value: c['_id'],
                child: Text(c['firstName']),
              )).toList();

      if (_selectedCustomerId != null && !menuItems.any((item) => item.value == _selectedCustomerId)) {
        menuItems.insert(0, DropdownMenuItem<String>(
            value: _selectedCustomerId,
            child: Text(_invoiceData!['customerName'] ?? 'Unknown Customer'),
          ),
        );
      }

      return DropdownButtonFormField<String>(
        value: _selectedCustomerId,
        hint: const Text('Select Customer'),
        onChanged: (value) => setState(() => _selectedCustomerId = value),
        items: menuItems,
      );
  }

  Widget _buildProjectDropdown() {
      final List<DropdownMenuItem<String>> menuItems = (_projects ?? [])
          .where((p) => p is Map<String, dynamic> && p['_id'] != null && p['projectName'] != null)
          .map<DropdownMenuItem<String>>((p) => DropdownMenuItem<String>(
                value: p['_id'],
                child: Text(p['projectName']),
              )).toList();
      
      if (_selectedProjectId != null && !menuItems.any((item) => item.value == _selectedProjectId)) {
        String currentProjectName = 'Unknown Project';
        // Try to find the name from the full project list if it exists
        final currentProject = _projects?.firstWhere((p) => p['_id'] == _selectedProjectId, orElse: () => null);
        if(currentProject != null) {
          currentProjectName = currentProject['projectName'];
        }

        menuItems.insert(0, DropdownMenuItem<String>(
            value: _selectedProjectId,
            child: Text(currentProjectName),
          ),
        );
      }

      return DropdownButtonFormField<String>(
        value: _selectedProjectId,
        hint: const Text('Select Project'),
        onChanged: (value) => setState(() => _selectedProjectId = value),
        items: menuItems,
      );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 80, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500))),
        Expanded(child: Text(value)),
      ],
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
                if (_isEditing)
                  ElevatedButton.icon(
                    onPressed: _showAddItemDialog,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Item'),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            ..._items.asMap().entries.map((entry) {
              int index = entry.key;
              Map<String, dynamic> item = entry.value;
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(item['itemName'], style: const TextStyle(fontWeight: FontWeight.bold)),
                          ),
                          if (_isEditing)
                            IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => setState(() => _items.removeAt(index)))
                        ],
                      ),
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
        ),
      ),
    );
  }

  Widget _buildSummary() {
    double subtotal = _items.fold(0, (sum, item) => sum + (item['totalCost'] ?? 0));
    double discountPercentage = double.tryParse(_discountController.text) ?? 0;
    double taxPercentage = double.tryParse(_taxController.text) ?? 0;
    double discountAmount = subtotal * (discountPercentage / 100);
    double taxAmount = (subtotal - discountAmount) * (taxPercentage / 100);
    double grandTotal = subtotal - discountAmount + taxAmount;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildSummaryRow('Subtotal:', '₹${subtotal.toStringAsFixed(2)}'),
            _isEditing
                ? _buildEditableSummaryRow('Discount (%)', _discountController)
                : _buildSummaryRow('Discount:', '-₹${discountAmount.toStringAsFixed(2)}'),
            _isEditing
                ? _buildEditableSummaryRow('Tax (%)', _taxController)
                : _buildSummaryRow('Tax:', '₹${taxAmount.toStringAsFixed(2)}'),
            const Divider(thickness: 2),
            _buildSummaryRow('Grand Total:', '₹${grandTotal.toStringAsFixed(2)}', isTotal: true),
          ],
        ),
      ),
    );
  }

  Widget _buildEditableSummaryRow(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Text(label),
        const Spacer(),
        SizedBox(
            width: 100,
            child: TextFormField(
                controller: controller,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(border: OutlineInputBorder())))
      ]),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(fontWeight: isTotal ? FontWeight.bold : FontWeight.normal)),
            Text(value, style: TextStyle(fontWeight: isTotal ? FontWeight.bold : FontWeight.normal))
          ]),
    );
  }

  Widget _buildCustomerNotes() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             ListTile(
              leading: Icon(Icons.note_alt_outlined, color: Theme.of(context).primaryColor),
              title: const Text('Customer Notes', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: _isEditing
                  ? TextFormField(
                      controller: _customerNotesController,
                      maxLines: 3,
                      decoration:
                          const InputDecoration(
                            border: OutlineInputBorder(),
                            hintText: 'Add notes for the customer...'
                            ))
                  : Text(_invoiceData!['customerNotes']?.isNotEmpty == true
                        ? _invoiceData!['customerNotes']
                        : 'No notes provided.'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPdfSection() {
    if (_pdf == null || _pdf!['url'] == null) {
      return const SizedBox.shrink();
    }

    final pdfName = _pdf!['originalName'] ?? 'invoice.pdf';
    final pdfUrl = _pdf!['url'];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Invoice PDF', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
              title: Text(pdfName),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_red_eye),
                    tooltip: 'View PDF',
                    onPressed: () async {
                      final url = Uri.parse(pdfUrl);
                      if (await canLaunchUrl(url)) {
                        await launchUrl(url, mode: LaunchMode.externalApplication);
                      }
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.download),
                    tooltip: 'Download PDF',
                    onPressed: () async {
                      final url = Uri.parse(pdfUrl);
                      if (await canLaunchUrl(url)) {
                        await launchUrl(url, mode: LaunchMode.externalApplication);
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddItemDialog() {
    final itemNameController = TextEditingController();
    final quantityController = TextEditingController();
    final rateController = TextEditingController();
    String selectedUnit = 'nos';
    final units = ['nos', 'pcs', 'kg', 'g', 'm', 'sqm', 'ltr', 'bunch'];

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Item'),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                      controller: itemNameController,
                      decoration: const InputDecoration(labelText: 'Item Name')),
                  DropdownButtonFormField<String>(
                    value: selectedUnit,
                    decoration: const InputDecoration(labelText: 'Unit'),
                    items: units.map((String unit) {
                      return DropdownMenuItem<String>(
                        value: unit,
                        child: Text(unit),
                      );
                    }).toList(),
                    onChanged: (newValue) {
                      setState(() {
                        selectedUnit = newValue!;
                      });
                    },
                  ),
                  TextField(
                      controller: quantityController,
                      decoration: const InputDecoration(labelText: 'Quantity'),
                      keyboardType: TextInputType.number),
                  TextField(
                      controller: rateController,
                      decoration: const InputDecoration(labelText: 'Rate'),
                      keyboardType: TextInputType.number),
                ],
              );
            },
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _items.add({
                    'itemName': itemNameController.text,
                    'quantity': int.parse(quantityController.text),
                    'rate': double.parse(rateController.text),
                    'unit': selectedUnit,
                    'totalCost': int.parse(quantityController.text) *
                        double.parse(rateController.text),
                  });
                  });
                Navigator.pop(context);
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _updateInvoice() async {
    final invoiceData = {
      'customerId': _selectedCustomerId,
      'projectId': _selectedProjectId,
      'discountPercentage': double.tryParse(_discountController.text) ?? 0,
      'taxPercentage': double.tryParse(_taxController.text) ?? 0,
      'customerNotes': _customerNotesController.text,
      'items': _items,
    };

    final response = await RetailInvoiceSectionApiService.updateRetailInvoice(widget.invoiceId, invoiceData);
    if (response.success) {
      setState(() {
        _isEditing = false;
        // Reset data to trigger reload
        _invoiceData = null;
        _pageDataFuture = _fetchPageData();
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update invoice: ${response.message}')),
      );
    }
  }
}
