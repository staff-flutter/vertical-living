import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../services/accounting/bills_service.dart';
import 'createsBillPage.dart';

class BillSection extends StatefulWidget {
  final String organizationId;
  const BillSection({super.key, required this.organizationId});

  @override
  State<BillSection> createState() => _BillSectionState();
}

class _BillSectionState extends State<BillSection> {
  bool _loading = false;
  List<Map<String, dynamic>> _bills = [];
  final TextEditingController _searchCtrl = TextEditingController();

  DateTime? _fromCreatedAt;
  DateTime? _toCreatedAt;
  DateTime? _fromBillDate;
  DateTime? _toBillDate;

  final List<String> _sortByOptions = ['Created Date', 'Bill Date', 'Vendor', 'Amount'];
  String _selectedSortBy = 'Created Date';

  final List<String> _sortOrderOptions = ['Descending', 'Ascending'];
  String _selectedSortOrder = 'Descending';

  @override
  void initState() {
    super.initState();
    _loadBills();
  }

  Future<void> _loadBills() async {
    setState(() => _loading = true);
    try {
      final response = await BillsService.getAllBills(
        organizationId: widget.organizationId,
        search: _searchCtrl.text.trim().isNotEmpty ? _searchCtrl.text.trim() : null,
        sortBy: _selectedSortBy.toLowerCase().replaceAll(' ', ''),
        sortOrder: _selectedSortOrder.toLowerCase(),
      );
      if (response.success) {
        final billsData = response.data?['bills'] ?? [];
        setState(() {
          _bills = List<Map<String, dynamic>>.from(billsData);
          _loading = false;
        });
      } else {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to load bills: ${response.message}')));
      }
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error loading bills: $e')));
    }
  }

  Future<void> _openBillDetails(String id) async {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BillDetailsPage(billId: id),
      ),
    );
  }

  Future<void> _deleteBill(String id, int index) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Bill'),
        content: const Text('Are you sure you want to delete this bill?'),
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
      final resp = await BillsService.deleteBill(id: id);
      Navigator.of(context).pop();
      if (resp.success) {
        setState(() => _bills.removeAt(index));
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bill deleted')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(resp.message)));
      }
    } catch (e) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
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
          decoration: inputDecoration.copyWith(hintText: 'Bill number, vendor name...'),
        ),
        const SizedBox(height: 12),
        Text('From Created Date', style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 6),
        InkWell(
          onTap: () async {
            final d = await _pickDate(ctx, _fromCreatedAt);
            if (d != null) setState(() => _fromCreatedAt = d);
          },
          child: InputDecorator(decoration: inputDecoration, child: Text(dateText(_fromCreatedAt))),
        ),
        const SizedBox(height: 8),
        Text('To Created Date', style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 6),
        InkWell(
          onTap: () async {
            final d = await _pickDate(ctx, _toCreatedAt);
            if (d != null) setState(() => _toCreatedAt = d);
          },
          child: InputDecorator(decoration: inputDecoration, child: Text(dateText(_toCreatedAt))),
        ),
        const SizedBox(height: 8),
        Text('From Bill Date', style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 6),
        InkWell(
          onTap: () async {
            final d = await _pickDate(ctx, _fromBillDate);
            if (d != null) setState(() => _fromBillDate = d);
          },
          child: InputDecorator(decoration: inputDecoration, child: Text(dateText(_fromBillDate))),
        ),
        const SizedBox(height: 8),
        Text('To Bill Date', style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 6),
        InkWell(
          onTap: () async {
            final d = await _pickDate(ctx, _toBillDate);
            if (d != null) setState(() => _toBillDate = d);
          },
          child: InputDecorator(decoration: inputDecoration, child: Text(dateText(_toBillDate))),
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
                  _fromCreatedAt = _toCreatedAt = _fromBillDate = _toBillDate = null;
                  _selectedSortBy = _sortByOptions.first;
                  _selectedSortOrder = _sortOrderOptions.first;
                });
                _loadBills();
              },
              child: const Text('Reset'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ElevatedButton(
              onPressed: () => _loadBills(),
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

    if (_bills.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: const [
          Icon(Icons.receipt_long, size: 64, color: Colors.blueAccent),
          SizedBox(height: 12),
          Text('No Bills Found', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          SizedBox(height: 6),
          Text('Click on Create Bill to get started.'),
        ]),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadBills,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SingleChildScrollView(
          child: DataTable(

            columns: const [
              DataColumn(label: Text('S.No')),
              DataColumn(label: Text('Vendor Name')),
              DataColumn(label: Text('Bill Date')),
              DataColumn(label: Text('Bill Number')),
              DataColumn(label: Text('Created At')),
              DataColumn(label: Text('Grand Total')),
              DataColumn(label: Text('Items')),
              DataColumn(label: Text('Action')),
            ],
            rows: List.generate(
              _bills.length,
              (i) {
                final b = _bills[i];
                final createdDate = b['createdAt'] != null ? DateFormat('dd-MM-yyyy').format(DateTime.parse(b['createdAt'])) : '-';
                final billDate = b['billDate'] != null ? DateFormat('dd-MM-yyyy').format(DateTime.parse(b['billDate'])) : '-';
                return DataRow(
                  onSelectChanged: (_) =>  _openBillDetails(b['_id'] ?? b['id'] ?? ''),
                  cells: [
                    DataCell(Text('${i + 1}')),
                    DataCell(
                      Text(
                          b['vendorName']?.toString() ?? '-',
                          style: const TextStyle(color: Colors.blue, decoration: TextDecoration.underline),

                      ),
                    ),
                    DataCell(Text(billDate)),
                    DataCell(Text(b['billNumber']?.toString() ?? '-')),
                    DataCell(Text(createdDate)),
                    DataCell(Text('₹ ${(b['grandTotal'] ?? b['totalAmount'] ?? 0).toStringAsFixed(2)}')),
                    DataCell(Text((b['items'] as List?)?.length.toString() ?? '0')),
                    DataCell(
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red, size: 18),
                        onPressed: () => _deleteBill(b['_id'] ?? b['id'] ?? '', i),
                        tooltip: 'Delete',
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _onCreateBill() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => CreateBillPage(organizationId: widget.organizationId)),
    );
    if (created == true) {
      await _loadBills();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bill created')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 700;
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Bills'),
          elevation: 0,
          actions: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: TextButton.icon(
                onPressed: _onCreateBill,
                icon: const Icon(Icons.add, color: Colors.white),
                label: const Text('Create Bill', style: TextStyle(color: Colors.white)),
                style: TextButton.styleFrom(backgroundColor: Colors.blue, padding: const EdgeInsets.symmetric(horizontal: 12)),
              ),
            ),
          ],
        ),
        body: LayoutBuilder(builder: (context, constraints) {
          if (isWide) {
            return Row(
              children: [
                Container(width: 320, color: Colors.white, child: SingleChildScrollView(child: _buildFilters(context, false))),
                const VerticalDivider(width: 1),
                Expanded(child: RefreshIndicator(onRefresh: _loadBills, child: _buildContent())),
              ],
            );
          } else {
            return RefreshIndicator(
              onRefresh: _loadBills,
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

class BillDetailsPage extends StatefulWidget {
  final String billId;
  const BillDetailsPage({super.key, required this.billId});

  @override
  State<BillDetailsPage> createState() => _BillDetailsPageState();
}

class _BillDetailsPageState extends State<BillDetailsPage> {
  bool _loading = true;
  Map<String, dynamic>? _bill;

  @override
  void initState() {
    super.initState();
    _loadBillDetails();
  }

  Future<void> _loadBillDetails() async {
    try {
      final response = await BillsService.getSingleBill(id: widget.billId);
      if (response.success) {
        setState(() {
          _bill = response.data;
          _loading = false;
        });
      } else {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(response.message)));
      }
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Bill Details'),
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _bill == null
              ? const Center(child: Text('Bill not found'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Bill Information', style: Theme.of(context).textTheme.headlineSmall),
                              const SizedBox(height: 16),
                              _buildDetailRow('Vendor Name', _bill!['vendorName']?.toString() ?? '-'),
                              _buildDetailRow('Bill Number', _bill!['billNumber']?.toString() ?? '-'),
                              _buildDetailRow('Bill Date', _bill!['billDate'] != null ? DateFormat('dd-MM-yyyy').format(DateTime.parse(_bill!['billDate'])) : '-'),
                              _buildDetailRow('Due Date', _bill!['dueDate'] != null ? DateFormat('dd-MM-yyyy').format(DateTime.parse(_bill!['dueDate'])) : '-'),
                              _buildDetailRow('Subject', _bill!['subject']?.toString() ?? '-'),
                              _buildDetailRow('Grand Total', '₹ ${(_bill!['grandTotal'] ?? _bill!['totalAmount'] ?? 0).toStringAsFixed(2)}'),
                              _buildDetailRow('Notes', _bill!['notes']?.toString() ?? '-'),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (_bill!['items'] != null && (_bill!['items'] as List).isNotEmpty)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Items', style: Theme.of(context).textTheme.headlineSmall),
                                const SizedBox(height: 16),
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: DataTable(
                                    columns: const [
                                      DataColumn(label: Text('S.No')),
                                      DataColumn(label: Text('Item Name')),
                                      DataColumn(label: Text('Quantity')),
                                      DataColumn(label: Text('Rate')),
                                      DataColumn(label: Text('Total')),
                                    ],
                                    rows: List.generate(
                                      (_bill!['items'] as List).length,
                                      (i) {
                                        final item = (_bill!['items'] as List)[i];
                                        final qty = item['quantity'] ?? 0;
                                        final rate = item['rate'] ?? 0.0;
                                        final total = qty * rate;
                                        return DataRow(cells: [
                                          DataCell(Text('${i + 1}')),
                                          DataCell(Text(item['itemName']?.toString() ?? '-')),
                                          DataCell(Text(qty.toString())),
                                          DataCell(Text('₹ ${rate.toStringAsFixed(2)}')),
                                          DataCell(Text('₹ ${total.toStringAsFixed(2)}')),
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

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          ),
          const Text(': '),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}