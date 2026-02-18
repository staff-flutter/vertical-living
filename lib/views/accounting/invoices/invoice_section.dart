import 'package:flutter/material.dart';
import 'package:vertical_living/services/accounting/invoice/invoice_page_apis.dart';
import 'package:vertical_living/views/accounting/invoices/create_invoice_page.dart';
import 'package:vertical_living/views/accounting/invoices/invoice_details_page.dart';

class InvoiceSection extends StatefulWidget {
  final String organizationId;

  const InvoiceSection({Key? key, required this.organizationId}) : super(key: key);

  @override
  _InvoiceSectionState createState() => _InvoiceSectionState();
}

class _InvoiceSectionState extends State<InvoiceSection> {
  late Future<dynamic> _invoicesFuture;

  @override
  void initState() {
    super.initState();
    _loadInvoices();
  }

  void _loadInvoices() {
    setState(() {
      _invoicesFuture = InvoiceSectionApiService.getAllInvoices({'organizationId': widget.organizationId});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Invoices'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _navigateToCreateInvoice(),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterSection(),
          Expanded(
            child: FutureBuilder<dynamic>(
              future: _invoicesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError || !snapshot.data.success) {
                  return Center(child: Text(snapshot.data?.message ?? 'Failed to load invoices.'));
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
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Search'),
              const TextField(decoration: InputDecoration(hintText: 'Invoice number, customer name...', isDense: true)),
              const SizedBox(height: 8),
              const Text('From CreatedAt Date'),
              const TextField(decoration: InputDecoration(hintText: 'dd-mm-yyyy', isDense: true)),
              const SizedBox(height: 8),
              const Text('To CreatedAt Date'),
              const TextField(decoration: InputDecoration(hintText: 'dd-mm-yyyy', isDense: true)),
              const SizedBox(height: 8),
              const Text('From Invoice Date'),
              const TextField(decoration: InputDecoration(hintText: 'dd-mm-yyyy', isDense: true)),
              const SizedBox(height: 8),
              const Text('To Invoice Date'),
              const TextField(decoration: InputDecoration(hintText: 'dd-mm-yyyy', isDense: true)),
              const SizedBox(height: 8),
              const Text('Sort By'),
              DropdownButtonFormField<String>(
                items: const [DropdownMenuItem(value: 'createdAt', child: Text('Created Date'))],
                onChanged: (value) {},
                decoration: const InputDecoration(isDense: true),
              ),
              const SizedBox(height: 8),
              const Text('Sort Order'),
              DropdownButtonFormField<String>(
                items: const [DropdownMenuItem(value: 'desc', child: Text('Descending'))],
                onChanged: (value) {},
                decoration: const InputDecoration(isDense: true),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNoInvoicesView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.receipt_long, size: 80, color: Colors.grey),
          const SizedBox(height: 20),
          const Text('No invoices yet', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          const Text('Create your first invoice to get started.', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => _navigateToCreateInvoice(),
            icon: const Icon(Icons.add),
            label: const Text('Create Invoice'),
          ),
        ],
      ),
    );
  }

  Widget _buildInvoiceCard(Map<String, dynamic> invoice) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: InkWell(
          onTap: () => _navigateToInvoiceDetails(invoice['_id']),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(invoice['customerName'] ?? 'N/A', style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('#${invoice['invoiceNumber']}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    Text('Due: ${invoice['dueDate']}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('₹${invoice['grandTotal']}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green)),
                  const SizedBox(height: 4),
                  Text(invoice['status'] ?? 'Draft', style: const TextStyle(fontSize: 12, color: Colors.orange)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToCreateInvoice() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => CreateInvoicePage(organizationId: widget.organizationId)),
    );
    if (result == true) {
      _loadInvoices();
    }
  }

  void _navigateToInvoiceDetails(String invoiceId) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => InvoiceDetailsPage(invoiceId: invoiceId)),
    );
    if (result == true) {
      _loadInvoices();
    }
  }
}
