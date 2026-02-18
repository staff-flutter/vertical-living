import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../services/accounting/sales_order_service.dart';

class SalesOrderDetailPage extends StatefulWidget {
  final String orderId;
  const SalesOrderDetailPage({super.key, required this.orderId});

  @override
  State<SalesOrderDetailPage> createState() => _SalesOrderDetailPageState();
}

class _SalesOrderDetailPageState extends State<SalesOrderDetailPage> {
  bool _isLoading = true;
  Map<String, dynamic>? _order;

  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  Future<void> _fetchDetails() async {
    final res = await SalesOrderService.getSingleOrder(id: widget.orderId);
    if (mounted) {
      setState(() {
        _isLoading = false;
        if (res.success) {
          _order = res.data;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_order == null) return const Scaffold(body: Center(child: Text("Order Not Found")));

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(title: const Text("View Sales Order"), backgroundColor: Colors.white, foregroundColor: Colors.black, elevation: 1),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildInfoCard(),
            const SizedBox(height: 16),
            _buildItemsCard(),
            const SizedBox(height: 16),
            _buildSummaryCard(),
            const SizedBox(height: 16),
            _buildAdditionalCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Sales Order Details", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue)),
            const SizedBox(height: 16),
            _readOnlyField("Customer", _order!['customerName'] ?? '-'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _readOnlyField("Sales Person", _order!['salesPerson'] ?? '-')),
                const SizedBox(width: 16),
                Expanded(child: _readOnlyField("Remarks", _order!['subject'] ?? '-')),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _readOnlyField("Sales Order Date", _formatDate(_order!['salesOrderDate']))),
                const SizedBox(width: 16),
                Expanded(child: _readOnlyField("Expected Shipment Date", _formatDate(_order!['expectedShipmentDate']))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsCard() {
    final items = _order!['items'] as List? ?? [];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Order Items", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue)),
            const SizedBox(height: 16),
            if (items.isEmpty)
              const Center(child: Padding(padding: EdgeInsets.all(20), child: Text("No items")))
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: MaterialStateProperty.all(Colors.grey.shade50),
                  columns: const [
                    DataColumn(label: Text("#")),
                    DataColumn(label: Text("Item Name")),
                    DataColumn(label: Text("Qty")),
                    DataColumn(label: Text("Rate")),
                    DataColumn(label: Text("Total")),
                  ],
                  rows: List.generate(items.length, (index) {
                    final item = items[index];
                    return DataRow(cells: [
                      DataCell(Text("${index + 1}")),
                      DataCell(Text(item['itemName'] ?? '-')),
                      DataCell(Text("${item['quantity'] ?? 0}")),
                      DataCell(Text("₹${item['rate'] ?? 0}")),
                      DataCell(Text("₹${(item['totalCost'] ?? 0).toStringAsFixed(2)}")),
                    ]);
                  }),
                ),
              ),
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Order Summary", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
            const SizedBox(height: 12),
            _summaryRow("Total Amount", "₹${(_order!['totalAmount'] ?? 0).toStringAsFixed(2)}"),
            _summaryRow("Discount (${_order!['discountPercentage'] ?? 0}%)", "-₹${(_order!['discountAmount'] ?? 0).toStringAsFixed(2)}"),
            _summaryRow("Tax (${_order!['taxPercentage'] ?? 0}%)", "₹${(_order!['taxAmount'] ?? 0).toStringAsFixed(2)}"),
            const Divider(),
            _summaryRow("Grand Total", "₹${(_order!['grandTotal'] ?? 0).toStringAsFixed(2)}", isBold: true),
          ],
        ),
      ),
    );
  }

  Widget _buildAdditionalCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Additional Information", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
            const SizedBox(height: 8),
            _readOnlyField("Notes", _order!['customerNotes'] ?? 'No notes available', isMultiLine: true),
          ],
        ),
      ),
    );
  }

  Widget _readOnlyField(String label, String value, {bool isMultiLine = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey)),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(value, style: const TextStyle(fontSize: 14)),
        ),
      ],
    );
  }

  Widget _summaryRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(value, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return '-';
    try {
      return DateFormat('dd-MM-yyyy').format(DateTime.parse(dateStr));
    } catch (e) {
      return dateStr;
    }
  }
}