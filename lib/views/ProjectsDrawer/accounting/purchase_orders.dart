// ...existing code...
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/views/ProjectsDrawer/accounting/create_order.dart';
import '../../../services/procurement/purchase_order_service.dart';
import 'purchase_order_details.dart';

class PurchaseOrders extends StatefulWidget {
  // final String userRole;
  final String organizationId;
  const PurchaseOrders({super.key, required this.organizationId});

  @override
  State<PurchaseOrders> createState() => _PurchaseOrdersState();
}

class _PurchaseOrdersState extends State<PurchaseOrders> {
  bool _loading = false;
  List<Map<String, dynamic>> _orders = []; // replace with real model
  final TextEditingController _searchCtrl = TextEditingController();

  DateTime? _fromCreatedAt;
  DateTime? _toCreatedAt;
  DateTime? _fromPurchaseDate;
  DateTime? _toPurchaseDate;

  final List<String> _sortByOptions = ['Created Date', 'Purchase Date', 'Vendor', 'Amount'];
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
      final response = await PurchaseOrderService.getAllPurchases(
        organizationId: widget.organizationId,
        search: _searchCtrl.text.trim().isNotEmpty ? _searchCtrl.text.trim() : null,
        sortBy: _selectedSortBy.toLowerCase().replaceAll(' ', ''),
        sortOrder: _selectedSortOrder.toLowerCase(),
      );
      
      if (response.success) {
        setState(() {
          _orders = List<Map<String, dynamic>>.from(response.data?['purchases'] ?? []);
          _loading = false;
        });
      } else {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load orders: ${response.message}')),
        );
      }
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading orders: $e')),
      );
    }
  }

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
        Text('From Purchase Date', style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 6),
        InkWell(
          onTap: () async {
            final d = await _pickDate(ctx, _fromPurchaseDate);
            if (d != null) setState(() => _fromPurchaseDate = d);
          },
          child: InputDecorator(decoration: inputDecoration, child: Text(dateText(_fromPurchaseDate))),
        ),
        const SizedBox(height: 8),
        Text('To Purchase Date', style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 6),
        InkWell(
          onTap: () async {
            final d = await _pickDate(ctx, _toPurchaseDate);
            if (d != null) setState(() => _toPurchaseDate = d);
          },
          child: InputDecorator(decoration: inputDecoration, child: Text(dateText(_toPurchaseDate))),
        ),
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
                  _fromCreatedAt = _toCreatedAt = _fromPurchaseDate = _toPurchaseDate = null;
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

    if (_orders.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: const [
          Icon(Icons.inventory_2_outlined, size: 64, color: Colors.blueAccent),
          SizedBox(height: 12),
          Text('No Purchases Found', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          SizedBox(height: 6),
          Text('Looks like there are no purchase yet.\nClick on Create Order to get started.'),
        ]),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SingleChildScrollView(
        child: DataTable(
          columns: const [
            DataColumn(label: Text('Order ID')),
            DataColumn(label: Text('Vendor')),
            DataColumn(label: Text('Purchase Date')),
            DataColumn(label: Text('Delivery Date')),
            DataColumn(label: Text('Total Amount')),
            DataColumn(label: Text('Status')),
          ],
          rows: _orders.map((order) {
            return DataRow(
              cells: [
                DataCell(Text(order['_id']?.toString().substring(0, 8) ?? 'N/A')),
                DataCell(Text(order['vendorName']?.toString() ?? 'N/A')),
                DataCell(Text(_formatDate(order['purchaseDate']))),
                DataCell(Text(_formatDate(order['deliveryDate']))),
                DataCell(Text('₹${order['totalAmount']?.toString() ?? '0'}')),
                DataCell(Text(order['status']?.toString() ?? 'Pending')),
              ],
              onSelectChanged: (selected) {
                if (selected == true) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PurchaseOrderDetailsPage(
                        orderId: order['_id']?.toString() ?? '',
                      ),
                    ),
                  );
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _onCreateOrder() async {
    // TODO: navigate to CreateOrder page. After create, refresh.
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => CreateOrderPage(organizationId: widget.organizationId)),
    );
    if (created == true) {
      await _loadOrders();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 700;
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Purchase Orders'),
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
        floatingActionButton: FloatingActionButton(
          onPressed: _onCreateOrder,
          child: const Icon(Icons.add),
        ),
      ),
    );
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
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }
}
