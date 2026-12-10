import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../services/accounting/design_bill_service.dart';
import 'create_bill_template.dart';

class BillPdfSection extends StatefulWidget {
  final String organizationId;
  const BillPdfSection({super.key, required this.organizationId});

  @override
  State<BillPdfSection> createState() => _BillPdfSectionState();
}

class _BillPdfSectionState extends State<BillPdfSection> {
  bool _isLoading = false;
  List<Map<String, dynamic>> _bills = [];

  // Filters
  final TextEditingController _searchCtrl = TextEditingController();
  String _sortBy = 'createdAt';
  String _sortOrder = 'desc';
  DateTime? _fromDate;
  DateTime? _toDate;

  // Controls filter visibility
  bool _isFiltersExpanded = false;

  @override
  void initState() {
    super.initState();
    _loadBills();
  }

  Future<void> _loadBills() async {
    setState(() => _isLoading = true);
    try {
      final res = await BillPdfService.getAllBills(
        organizationId: widget.organizationId,
        search: _searchCtrl.text.trim().isEmpty
            ? null
            : _searchCtrl.text.trim(),
        sortBy: _sortBy,
        sortOrder: _sortOrder,
        createdFromDate: _fromDate?.toIso8601String(),
        createdToDate: _toDate?.toIso8601String(),
      );

      if (res.success) {
        setState(() {
          _bills = List<Map<String, dynamic>>.from(res.data?['bills'] ?? []);
        });
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(res.message)));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteBill(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Bill"),
        content: const Text("Are you sure? This action cannot be undone."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      // Show blocking loader for delete
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );

      final res = await BillPdfService.deleteBill(id, widget.organizationId);

      Navigator.pop(context); // Close loader

      if (res.success) {
        _loadBills(); // Reload list
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Bill deleted successfully")),
        );
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(res.message)));
      }
    }
  }

  void _openCreatePage() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            CreateBillPdfPage(organizationId: widget.organizationId),
      ),
    );
    if (result == true) {
      _loadBills();
    }
  }

  void _viewBill(Map<String, dynamic> bill) {
    final pdfUrl = bill['pdfData']?['url'];
    if (pdfUrl != null) {
      launchUrl(Uri.parse(pdfUrl));
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("PDF not generated yet")));
    }
  }

  Future<void> _pickDate(bool isFrom) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isFrom)
          _fromDate = picked;
        else
          _toDate = picked;
      });
      // Optional: Auto reload on date change
      // _loadBills();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text("Bill PDF Templates"),
        backgroundColor: Colors.white,
        elevation: 1,
        foregroundColor: Colors.black,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ElevatedButton.icon(
              onPressed: _openCreatePage,
              icon: const Icon(Icons.add, size: 18),
              label: const Text("Create Bill"),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. COLLAPSIBLE FILTERS SECTION (Matching Image 1 style)
          Container(
            color: Colors.white,
            child: Column(
              children: [
                ListTile(
                  title: const Text(
                    "Filters",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  trailing: Icon(
                    _isFiltersExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.filter_list,
                  ),
                  onTap: () =>
                      setState(() => _isFiltersExpanded = !_isFiltersExpanded),
                ),
                if (_isFiltersExpanded)
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Colors.grey, width: 0.5),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        TextField(
                          controller: _searchCtrl,
                          decoration: InputDecoration(
                            labelText: "Search",
                            hintText: "Customer Name or Bill #",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            prefixIcon: const Icon(Icons.search),
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _pickDate(true),
                                icon: const Icon(
                                  Icons.calendar_today,
                                  size: 16,
                                ),
                                label: Text(
                                  _fromDate == null
                                      ? "From Date"
                                      : DateFormat(
                                          'dd-MM-yyyy',
                                        ).format(_fromDate!),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _pickDate(false),
                                icon: const Icon(
                                  Icons.calendar_today,
                                  size: 16,
                                ),
                                label: Text(
                                  _toDate == null
                                      ? "To Date"
                                      : DateFormat(
                                          'dd-MM-yyyy',
                                        ).format(_toDate!),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: _sortBy,
                                decoration: InputDecoration(
                                  labelText: "Sort By",
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: 'createdAt',
                                    child: Text("Created Date"),
                                  ),
                                  DropdownMenuItem(
                                    value: 'customerName',
                                    child: Text("Customer Name"),
                                  ),
                                ],
                                onChanged: (v) => setState(() => _sortBy = v!),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: _sortOrder,
                                decoration: InputDecoration(
                                  labelText: "Order",
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: 'desc',
                                    child: Text("Newest First"),
                                  ),
                                  DropdownMenuItem(
                                    value: 'asc',
                                    child: Text("Oldest First"),
                                  ),
                                ],
                                onChanged: (v) =>
                                    setState(() => _sortOrder = v!),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: TextButton(
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() {
                                    _fromDate = null;
                                    _toDate = null;
                                    _sortBy = 'createdAt';
                                    _sortOrder = 'desc';
                                  });
                                  _loadBills();
                                },
                                child: const Text("Reset Filters"),
                              ),
                            ),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  _loadBills();
                                  // Optional: Collapse on apply
                                  // setState(() => _isFiltersExpanded = false);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF2563EB),
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text("Apply Filters"),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // 2. LIST RESULTS (Responsive Grid/List)
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _bills.isEmpty
                ? const Center(child: Text("No Bills Found"))
                : LayoutBuilder(
                    builder: (context, constraints) {
                      // Adjust grid count based on width
                      int crossAxisCount = constraints.maxWidth > 900
                          ? 3
                          : (constraints.maxWidth > 600 ? 2 : 1);
                      double ratio = constraints.maxWidth > 900
                          ? 3.0
                          : (constraints.maxWidth > 600 ? 2.5 : 3.5);

                      return GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          childAspectRatio: ratio,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                        ),
                        itemCount: _bills.length,
                        itemBuilder: (context, index) {
                          final bill = _bills[index];
                          return Card(
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: InkWell(
                              onTap: () => _viewBill(bill),
                              borderRadius: BorderRadius.circular(8),
                              child: Row(
                                children: [
                                  // Green indicator strip (Image 2 style)
                                  Container(
                                    width: 6,
                                    decoration: const BoxDecoration(
                                      color: Colors.green,
                                      borderRadius: BorderRadius.only(
                                        topLeft: Radius.circular(8),
                                        bottomLeft: Radius.circular(8),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  // Content
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            bill['customerName'] ??
                                                'Unknown Customer',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 4),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.grey[100],
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              bill['billNumber'] ?? 'NO-ID',
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: Colors.grey[700],
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.calendar_today,
                                                size: 12,
                                                color: Colors.grey,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                _formatDate(bill['createdAt']),
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  // Actions
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      IconButton(
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          color: Colors.red,
                                        ),
                                        onPressed: () =>
                                            _deleteBill(bill['_id']),
                                        tooltip: "Delete",
                                      ),
                                    ],
                                  ),
                                  const SizedBox(width: 8),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String? date) {
    if (date == null) return '-';
    try {
      return DateFormat('dd-MM-yyyy').format(DateTime.parse(date));
    } catch (e) {
      return date;
    }
  }
}
