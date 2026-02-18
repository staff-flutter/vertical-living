// ...existing code...
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/views/ProjectsDrawer/accounting/createVendorPayment.dart';
import 'package:vertical_living/views/ProjectsDrawer/accounting/create_order.dart';
import 'package:vertical_living/views/ProjectsDrawer/accounting/vendor_payment_detail.dart';

import '../../../services/payment/vendor_payment_service.dart';

class VendorsPayment extends StatefulWidget {
  // final String userRole;
  final String organizationId;
  const VendorsPayment({super.key, required this.organizationId});

  @override
  State<VendorsPayment> createState() => _VendorsPaymentState();
}

class _VendorsPaymentState extends State<VendorsPayment> {
  bool _loading = false;
  List<Map<String, dynamic>> _payments = []; // replace with real model
  final TextEditingController _searchCtrl = TextEditingController();

  DateTime? _fromCreatedAt;
  DateTime? _toCreatedAt;
  DateTime? _fromPurchaseDate;
  DateTime? _toPaymentDate;
  DateTime? _fromPaymentDate;

  final List<String> _sortByOptions = ['Created Date', 'Purchase Date', 'Vendor Name', 'Total Amount'];
  String _selectedSortBy = 'Created Date';

  final List<String> _sortOrderOptions = ['Descending', 'Ascending'];
  String _selectedSortOrder = 'Descending';

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() => _loading = true);
    try {
      final response = await VendorPaymentService.getAllVendorPayments(
        organizationId: widget.organizationId,
        search: _searchCtrl.text.trim().isNotEmpty ? _searchCtrl.text.trim() : null,
        sortBy: _selectedSortBy.toLowerCase().replaceAll(' ', ''),
        sortOrder: _selectedSortOrder.toLowerCase(),
      );

      if (response.success) {
        setState(() {
          _payments = List<Map<String, dynamic>>.from(response.data?['payments'] ?? []);
          _loading = false;
        });
      } else {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load payments: ${response.message}')),
        );
      }
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading payments: $e')),
      );
    }
  }

  Future<void> _deletePayment(String id, int index) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Payment'),
        content: const Text('Are you sure you want to delete this payment?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    showDialog(context: context, barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator()));
    try {
      final resp = await VendorPaymentService.deleteVendorPayment(id: id);
      Navigator.of(context).pop();
      if (resp.success == true) {
        setState(() => _payments.removeAt(index));
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Payment deleted')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(resp.message?.toString() ?? 'Failed to delete')));
      }
    } catch (e) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }}

  Future<DateTime?> _pickDate(BuildContext ctx, DateTime? initial) async {
    final d = await showDatePicker(
      context: ctx,
      initialDate: initial ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    return d;
  }

  Widget _buildFilters(BuildContext ctx, bool compact) {
    final dateText = (DateTime? d) => d == null ? 'dd-mm-yyyy' : DateFormat('dd-MM-yyyy').format(d);
    final inputDecoration = InputDecoration(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    );

    final filters = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 8.0),
          child: Text('Filters', style: TextStyle(fontWeight: FontWeight.w700)),
        ),
        TextFormField(
          controller: _searchCtrl,
          decoration: inputDecoration.copyWith(hintText: 'Purchase Order number, vendor name...'),
        ),
        const SizedBox(height: 12),
        Text('From CreatedAt Date', style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 6),
        InkWell(
          onTap: () async {
            final d = await _pickDate(ctx, _fromCreatedAt);
            if (d != null) setState(() => _fromCreatedAt = d);
          },
          child: InputDecorator(decoration: inputDecoration, child: Text(dateText(_fromCreatedAt))),
        ),
        const SizedBox(height: 8),
        Text('To CreatedAt Date', style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 6),
        InkWell(
          onTap: () async {
            final d = await _pickDate(ctx, _toCreatedAt);
            if (d != null) setState(() => _toCreatedAt = d);
          },
          child: InputDecorator(decoration: inputDecoration, child: Text(dateText(_toCreatedAt))),
        ),
        const SizedBox(height: 8),
        Text('Payment Date', style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 6),
        InkWell(
          onTap: () async {
            final d = await _pickDate(ctx, _fromPurchaseDate);
            if (d != null) setState(() => _fromPurchaseDate = d);
          },
          child: InputDecorator(decoration: inputDecoration, child: Text(dateText(_fromPurchaseDate))),
        ),
        const SizedBox(height: 8),

        const SizedBox(height: 12),
        const Text('Sort By', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: _selectedSortBy,
          items: _sortByOptions.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
          onChanged: (v) => setState(() => _selectedSortBy = v ?? _sortByOptions.first),
          decoration: inputDecoration,
        ),
        const SizedBox(height: 12),
        const Text('Sort Order', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: _selectedSortOrder,
          items: _sortOrderOptions.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
          onChanged: (v) => setState(() => _selectedSortOrder = v ?? _sortOrderOptions.first),
          decoration: inputDecoration,
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () {
                setState(() {
                  _searchCtrl.clear();
                  _fromCreatedAt = _toCreatedAt = _toPaymentDate = _fromPaymentDate = null;
                  _selectedSortBy = _sortByOptions.first;
                  _selectedSortOrder = _sortOrderOptions.first;
                });
                _loadOrders();
              },
              child: const Text('Reset'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ElevatedButton(
              onPressed: () => _loadOrders(),
              child: const Text('Apply'),
            ),
          ),
        ]),
      ],
    );

    if (compact) {
      return ExpansionTile(
        title: const Text('Filters'),
        children: [Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), child: filters)],
      );
    } else {
      return Padding(padding: const EdgeInsets.all(12), child: filters);
    }
  }

  Widget _buildContent() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_payments.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: const [
          Icon(Icons.inventory_2_outlined, size: 64, color: Colors.blueAccent),
          SizedBox(height: 12),
          Text('No Payments Found', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          SizedBox(height: 6),
          Text('Looks like there are no purchase yet.\nClick on Create Order to get started.'),
        ]),
      );
    }

    return RefreshIndicator(
        onRefresh: _loadOrders,
        child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SingleChildScrollView(
                child: DataTable(
                    columns: const [
                      DataColumn(label: Text('S.No')),
                      DataColumn(label: Text('Vendor Name')),
                      DataColumn(label: Text('Payment Order No')),
                      DataColumn(label: Text('Payment Mode')),
                      DataColumn(label: Text('Created At')),
                      DataColumn(label: Text('Total Amount')),
                      DataColumn(label: Text('No. of Items')),
                      DataColumn(label: Text('Action')),
                    ],
                    rows: List.generate(
                        _payments.length,
                            (i) {
                          final p = _payments[i];
                          final createdDate = p['createdAt'] != null ? DateFormat('dd-MM-yyyy').format(DateTime.parse(p['createdAt'])) : '-';
                          return DataRow(
                              onSelectChanged: (_) => _openPaymentDetails(p['_id'] ?? p['id'] ?? ''),
                              cells: [
                            DataCell(Text('${i + 1}')),
                            DataCell(Text(p['vendorName']?.toString() ?? '-')),
                            DataCell(Text(p['paymentNumber']?.toString() ?? '-')),
                            DataCell(Text(p['paymentMode']?.toString() ?? '-')),
                            DataCell(Text(createdDate)),
                            DataCell(Text('₹ ${(p['totalAmount'] ?? 0).toStringAsFixed(2)}')),
                            DataCell(Text((p['items'] as List?)?.length.toString() ?? '0')),
                            DataCell(
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red, size: 18),
                                onPressed: () => _deletePayment(p['_id'] ?? p['id'] ?? '', i),
                                tooltip: 'Delete',
                              ),
                            ),
                          ]);

                            },
                    ),
                ),
            ),
        ),
    );
  }

  void _openPaymentDetails(String id) {
    if (id.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid payment id')));
      return;
    }
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => VendorPaymentDetail(paymentId: id, organizationId: widget.organizationId),
    ));
  }

  void _onCreateOrder() async {
    // TODO: navigate to CreateOrder page. After create, refresh.
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => CreateVendorPayment(organizationId: widget.organizationId)),
    );
    if (created == true) {
      Navigator.of(context).pop();
      await _loadOrders();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order created')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 700;
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Create Vendor Payments'),
          backgroundColor: Colors.blue[800],
          elevation: 0,
          actions: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: TextButton.icon(
                onPressed: _onCreateOrder,
                icon: const Icon(Icons.add, color: Colors.white),
                label: const Text('Create Order', style: TextStyle(color: Colors.white)),
                style: TextButton.styleFrom(backgroundColor: Colors.blue, padding: const EdgeInsets.symmetric(horizontal: 12)),
              ),
            ),
          ],
        ),
        body: LayoutBuilder(builder: (context, constraints) {
          if (isWide) {
            // two-column layout for wider devices
            return Row(
              children: [
                Container(width: 320, color: Colors.white, child: SingleChildScrollView(child: _buildFilters(context, false))),
                const VerticalDivider(width: 1),
                Expanded(child: RefreshIndicator(onRefresh: _loadOrders, child: _buildContent())),
              ],
            );
          } else {
            // mobile layout: filters collapsible above content
            return RefreshIndicator(
              onRefresh: _loadOrders,
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  _buildFilters(context, true),
                  const SizedBox(height: 8),
                  SizedBox(height: MediaQuery.of(context).size.height * 0.02),
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.7,
                    child: _buildContent(),
                  )
                ],
              ),
            );
          }
        }),
      ),
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }
}

