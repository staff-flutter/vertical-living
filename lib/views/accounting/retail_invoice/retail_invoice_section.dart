import 'package:flutter/material.dart';
import 'package:vertical_living/services/accounting/retail_invoice/retail_invoice_apis.dart';
import 'package:vertical_living/views/accounting/retail_invoice/create_retail_invoice_page.dart';
import 'package:vertical_living/views/accounting/retail_invoice/retail_invoice_details_page.dart';

class RetailInvoiceSection extends StatefulWidget {
  final String organizationId;

  const RetailInvoiceSection({Key? key, required this.organizationId}) : super(key: key);

  @override
  _RetailInvoiceSectionState createState() => _RetailInvoiceSectionState();
}

class _RetailInvoiceSectionState extends State<RetailInvoiceSection> {
  late Future<dynamic> _retailInvoicesFuture;

  @override
  void initState() {
    super.initState();
    _loadRetailInvoices();
  }

  void _loadRetailInvoices() {
    setState(() {
      _retailInvoicesFuture = RetailInvoiceSectionApiService.getAllRetailInvoices({'organizationId': widget.organizationId});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Retail Invoices'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _navigateToCreateRetailInvoice(),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildFilterSection(),
            Expanded(
              child: FutureBuilder<dynamic>(
                future: _retailInvoicesFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError || !snapshot.data.success) {
                    return Center(child: Text(snapshot.data?.message ?? 'Failed to load retail invoices.'));
                  } else if (snapshot.data.data.isEmpty) {
                    return _buildNoInvoicesView();
                  } else {
                    final invoices = snapshot.data.data;
                    return ListView.builder(
                      itemCount: invoices.length,
                      itemBuilder: (context, index) {
                        final invoice = invoices[index];
                        return _buildInvoiceCard(invoice);
                      },
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterSection() {
    return Card(
      margin: const EdgeInsets.all(8.0),
      child: ExpansionTile(
        title: const Text('Filters', style: TextStyle(fontWeight: FontWeight.bold)),
        children: [_buildFilters()],
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
        constraints: const BoxConstraints(maxHeight: 300),
        child: SingleChildScrollView(
            child:
      Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
           const TextField(decoration: InputDecoration(labelText: 'Search by Invoice Number, Customer Name')),
          const SizedBox(height: 10),
          const TextField(decoration: InputDecoration(labelText: 'From CreatedAt Date')),
          const SizedBox(height: 10),
          const TextField(decoration: InputDecoration(labelText: 'To CreatedAt Date')),
          const SizedBox(height: 10),
           const TextField(decoration: InputDecoration(labelText: 'From Invoice Date')),
          const SizedBox(height: 10),
          const TextField(decoration: InputDecoration(labelText: 'To Invoice Date')),
          const SizedBox(height: 10),
          const Text('Amount Range'),
          RangeSlider(values: const RangeValues(0, 1000000), min: 0, max: 1000000, onChanged: (values) {}),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            decoration: const InputDecoration(labelText: 'Sort By'),
            value: 'createdAt',
            items: const [DropdownMenuItem(value: 'createdAt', child: Text('Created Date'))],
            onChanged: (value) {},
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            decoration: const InputDecoration(labelText: 'Sort Order'),
            value: 'desc',
            items: const [DropdownMenuItem(value: 'desc', child: Text('Descending'))],
            onChanged: (value) {},
          ),
        ],
      ),
    )));
  }

  Widget _buildNoInvoicesView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.receipt_long, size: 80, color: Colors.grey),
          const SizedBox(height: 20),
          const Text('No retail invoices yet', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          const Text('Create your first retail invoice to get started.', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => _navigateToCreateRetailInvoice(),
            icon: const Icon(Icons.add),
            label: const Text('Create Retail Invoice'),
          ),
        ],
      ),
    );
  }

  Widget _buildInvoiceCard(Map<String, dynamic> invoice) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: ListTile(
        onTap: () => _navigateToRetailInvoiceDetails(invoice['_id']),
        title: Text(invoice['customerName'] ?? 'N/A', style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('#${invoice['invoiceNumber']}'),
            Text('Created: ${invoice['createdAt']}'),
            Text('Items: ${invoice['items'].length}'),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('₹${invoice['grandTotal']}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green)),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () async {
                await RetailInvoiceSectionApiService.deleteRetailInvoice(invoice['_id']);
                _loadRetailInvoices();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToCreateRetailInvoice() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => CreateRetailInvoicePage(organizationId: widget.organizationId)),
    );
    if (result == true) {
      _loadRetailInvoices();
    }
  }

  void _navigateToRetailInvoiceDetails(String invoiceId) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => RetailInvoiceDetailsPage(invoiceId: invoiceId)),
    );
    if (result == true) {
      _loadRetailInvoices();
    }
  }
}
