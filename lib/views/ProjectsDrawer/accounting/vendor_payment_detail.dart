import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/services/vendor_payment_service.dart';

class VendorPaymentDetail extends StatefulWidget {
  final String paymentId;
  final String organizationId;
  const VendorPaymentDetail({super.key, required this.paymentId, required this.organizationId});

  @override
  State<VendorPaymentDetail> createState() => _VendorPaymentDetailState();
}

class _VendorPaymentDetailState extends State<VendorPaymentDetail> {
  bool _loading = true;
  Map<String, dynamic> _payment = {};

  @override
  void initState() {
    super.initState();
    _loadPayment();
  }

  Future<void> _loadPayment() async {
    setState(() => _loading = true);
    try {
      final resp = await VendorPaymentService.getSingleVendorPayment(id: widget.paymentId);
      if (resp.success) {
        final d = resp.data;
        if (d is Map) {
          _payment = (d?['payment'] is Map) ? Map<String, dynamic>.from(d?['payment']) : Map<String, dynamic>.from(d!);
        } else {
          _payment = {};
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(resp.message ?? 'Failed to load payment')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  String _fmtDate(dynamic d) {
    try {
      if (d == null) return '-';
      final dt = d is DateTime ? d : DateTime.parse(d.toString());
      return DateFormat('dd-MM-yyyy').format(dt);
    } catch (_) {
      return d.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vendor Payment Details'),backgroundColor: Colors.blue[800],),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_payment['vendorName']?.toString() ?? '-', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Wrap(spacing: 12, runSpacing: 6, children: [
                      Chip(label: Text('Payment No: ${_payment['paymentNumber'] ?? '-'}')),
                      Chip(label: Text('Mode: ${_payment['paymentMode'] ?? '-'}')),
                      Chip(label: Text('Total: ₹ ${(_payment['totalAmount'] ?? 0).toStringAsFixed(2)}')),
                      Chip(label: Text('Total Due: ₹ ${(_payment['totalDueAmount'] ?? 0).toStringAsFixed(2)}')),
                      Chip(label: Text('Created: ${_fmtDate(_payment['createdAt'] ?? _payment['paymentDate'])}')),
                    ]),
                    if ((_payment['notes'] ?? '').toString().isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text('Notes', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 6),
                      Text(_payment['notes'].toString()),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Items', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    if ((_payment['items'] as List?)?.isEmpty ?? true)
                      const Text('No items')
                    else
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columns: const [
                            DataColumn(label: Text('S.No')),
                            DataColumn(label: Text('Date')),
                            DataColumn(label: Text('Bill Amount')),
                            DataColumn(label: Text('Amount Due')),
                            DataColumn(label: Text('Payment Made On')),
                          ],
                          rows: List.generate(
                            (_payment['items'] as List).length,
                                (i) {
                              final it = Map<String, dynamic>.from(_payment['items'][i]);
                              return DataRow(cells: [
                                DataCell(Text('${i + 1}')),
                                DataCell(Text(_fmtDate(it['date'] ?? it['createdAt']))),
                                DataCell(Text('₹ ${((it['billAmount'] ?? 0) is num ? (it['billAmount'] as num).toDouble() : 0).toStringAsFixed(2)}')),
                                DataCell(Text('₹ ${((it['amountDue'] ?? 0) is num ? (it['amountDue'] as num).toDouble() : 0).toStringAsFixed(2)}')),
                                DataCell(Text(_fmtDate(it['paymentMadeOn'] ?? it['paidOn']))),
                              ]);
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}