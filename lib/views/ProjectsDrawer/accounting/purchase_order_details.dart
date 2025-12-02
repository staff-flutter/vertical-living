import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../services/procurement/purchase_order_service.dart';



class PurchaseOrderDetailsPage extends StatefulWidget {
  final String orderId;
  const PurchaseOrderDetailsPage({super.key, required this.orderId});

  @override
  State<PurchaseOrderDetailsPage> createState() => _PurchaseOrderDetailsPageState();
}

class _PurchaseOrderDetailsPageState extends State<PurchaseOrderDetailsPage> {
  Map<String, dynamic>? _orderData;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadOrderDetails();
  }

  Future<void> _loadOrderDetails() async {
    try {
      final response = await PurchaseOrderService.getSinglePurchase(id: widget.orderId);
      if (response.success) {
        setState(() {
          _orderData = response.data;
          _loading = false;
        });
      } else {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load order: ${response.message}')),
        );
      }
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'N/A';
    try {
      final dateTime = DateTime.parse(date.toString());
      return DateFormat('dd-MM-yyyy').format(dateTime);
    } catch (e) {
      return 'N/A';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Order Details')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_orderData == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Order Details')),
        body: const Center(child: Text('Order not found')),
      );
    }

    final order = _orderData!;
    final items = List<Map<String, dynamic>>.from(order['items'] ?? []);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Purchase Order Details'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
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
                  Row(
                    children: [
                      Expanded(
                        child: _buildDetailField('Vendor', order['vendorName']?.toString() ?? 'N/A'),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildDetailField('Order ID', order['_id']?.toString() ?? 'N/A'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildDetailField('Purchase Date', _formatDate(order['purchaseDate'])),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildDetailField('Delivery Date', _formatDate(order['deliveryDate'])),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Items section
            const Row(
              children: [
                Icon(Icons.list, size: 18, color: Colors.blue),
                SizedBox(width: 8),
                Text('Items', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              ],
            ),
            const SizedBox(height: 12),

            // Items table
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('#')),
                  DataColumn(label: Text('Item Name')),
                  DataColumn(label: Text('Quantity')),
                  DataColumn(label: Text('Rate')),
                  DataColumn(label: Text('Total')),
                ],
                rows: List.generate(
                  items.length,
                  (i) => DataRow(cells: [
                    DataCell(Text('${i + 1}')),
                    DataCell(Text(items[i]['itemName']?.toString() ?? 'N/A')),
                    DataCell(Text(items[i]['quantity']?.toString() ?? '0')),
                    DataCell(Text('₹${items[i]['rate']?.toString() ?? '0'}')),
                    DataCell(Text('₹${((items[i]['quantity'] ?? 0) * (items[i]['rate'] ?? 0)).toStringAsFixed(2)}')),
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
                  const Text('Total Amount:', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(width: 12),
                  Text('₹${order['totalAmount']?.toString() ?? '0'}', style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.blue)),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Additional Information section
            if (order['notes'] != null && order['notes'].toString().isNotEmpty)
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
                    _buildDetailField('Notes', order['notes']?.toString() ?? ''),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(4),
            color: Colors.grey.shade50,
          ),
          child: Text(value, style: const TextStyle(fontSize: 13)),
        ),
      ],
    );
  }
}