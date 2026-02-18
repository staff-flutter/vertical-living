import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/views/ProjectsDrawer/accounting/view_sales_order_details.dart';
import '../../../services/accounting/sales_order_service.dart';
import 'create_sales_order_page.dart';

class SalesOrderPage extends StatefulWidget {
  final String organizationId;
  const SalesOrderPage({super.key, required this.organizationId});

  @override
  State<SalesOrderPage> createState() => _SalesOrderPageState();
}

class _SalesOrderPageState extends State<SalesOrderPage> {
  bool _isLoading = false;
  List<Map<String, dynamic>> _orders = [];

  // Filters
  final TextEditingController _searchCtrl = TextEditingController();
  DateTime? _fromCreatedAt;
  DateTime? _toCreatedAt;
  DateTime? _fromOrderDate;
  DateTime? _toOrderDate;
  String _sortBy = 'Created Date';
  String _sortOrder = 'Descending';

  final List<String> _sortByOptions = ['Created Date','Grand Total','Customer Name', 'Sales Date'];
  final List<String> _sortOrderOptions = ['Descending', 'Ascending'];

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    setState(() => _isLoading = true);
    try {
      final response = await SalesOrderService.getAllOrders(
        organizationId: widget.organizationId,
        search: _searchCtrl.text.isEmpty ? null : _searchCtrl.text,
        sortBy: _sortBy.toLowerCase().replaceAll(' ', ''),
        sortOrder: _sortOrder.toLowerCase().substring(0, 4), // 'desc' or 'asc'
        createdFromDate: _fromCreatedAt?.toIso8601String(),
        createdToDate: _toCreatedAt?.toIso8601String(),
        fromSalesOrderDate: _fromOrderDate?.toIso8601String(),
        toSalesOrderDate: _toOrderDate?.toIso8601String(),
      );

      if (response.success) {
        setState(() {
          _orders = List<Map<String, dynamic>>.from(response.data?['orders'] ?? []);
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(response.message)));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteOrder(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Order"),
        content: const Text("Are you sure you want to delete this sales order?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Cancel")),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Delete", style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true) {
      final res = await SalesOrderService.deleteOrder(id: id);
      if (res.success) {
        _fetchOrders();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Order deleted successfully")));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width > 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text("Sales Orders"),
        elevation: 1,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ElevatedButton.icon(
              onPressed: () async {
                final res = await Navigator.push(context, MaterialPageRoute(builder: (_) => CreateSalesOrderPage(organizationId: widget.organizationId)));
                if (res == true) _fetchOrders();
              },
              icon: const Icon(Icons.add, size: 18),
              label: const Text("Create Sales Order"),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white),
            ),
          )
        ],
      ),
      body: LayoutBuilder(builder: (context, constraints) {
        if (isDesktop) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Filters Sidebar
              Container(
                width: 300,
                color: Colors.white,
                child: SingleChildScrollView(child: _buildFilterSection(isCompact: false)),
              ),
              const VerticalDivider(width: 1),
              // Content Grid
              Expanded(child: _buildOrderGrid()),
            ],
          );
        } else {
          // Mobile Layout
          return Column(
            children: [
              _buildFilterSection(isCompact: true),
              Expanded(child: _buildOrderGrid()),
            ],
          );
        }
      }),
    );
  }

  Widget _buildFilterSection({required bool isCompact}) {
    final content = Container(
        constraints: const BoxConstraints(maxHeight: 300),
        child: SingleChildScrollView(
            child:Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isCompact) ...[
            const Text("Filters", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
          ],

          _filterLabel("Search"),
          TextFormField(
            controller: _searchCtrl,
            decoration: _inputDecoration("Customer Name..."),
          ),
          const SizedBox(height: 12),

          _filterLabel("From Created Date"),
          _datePickerField(_fromCreatedAt, (d) => _fromCreatedAt = d),
          const SizedBox(height: 8),

          _filterLabel("To Created Date"),
          _datePickerField(_toCreatedAt, (d) => _toCreatedAt = d),
          const SizedBox(height: 12),

          _filterLabel("From Sales Order Date"),
          _datePickerField(_fromOrderDate, (d) => _fromOrderDate = d),
          const SizedBox(height: 8),

          _filterLabel("To Sales Order Date"),
          _datePickerField(_toOrderDate, (d) => _toOrderDate = d),
          const SizedBox(height: 12),

          _filterLabel("Sort By"),
          DropdownButtonFormField<String>(
            value: _sortBy,
            items: _sortByOptions.map((e) => DropdownMenuItem(value: e, child: Text(_sortBy))).toList(),
            onChanged: (v) => setState(() => _sortBy = v!),
            decoration: _inputDecoration(""),
          ),
          const SizedBox(height: 12),

          _filterLabel("Sort Order"),
          DropdownButtonFormField<String>(
            value: _sortOrder,
            items: _sortOrderOptions.map((e) => DropdownMenuItem(value: e, child: Text(_sortOrder))).toList(),
            onChanged: (v) => setState(() => _sortOrder = v!),
            decoration: _inputDecoration(""),
          ),
          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    _searchCtrl.clear();
                    setState(() {
                      _fromCreatedAt = null; _toCreatedAt = null;
                      _fromOrderDate = null; _toOrderDate = null;
                      _sortBy = 'createdAt'; _sortOrder = 'desc';
                    });
                    _fetchOrders();
                  },
                  child: const Text("Reset"),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: _fetchOrders,
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white),
                  child: const Text("Apply"),
                ),
              ),
            ],
          )
        ],
      ),
    )));

    if (isCompact) {
      return ExpansionTile(
        title: const Text("Filters", style: TextStyle(fontWeight: FontWeight.bold)),
        children: [content],
      );
    }
    return content;
  }

  Widget _buildOrderGrid() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_orders.isEmpty) return const Center(child: Text("No Sales Orders Found"));

    final width = MediaQuery.of(context).size.width;
    // Responsive column count
    int crossAxisCount = width > 1200 ? 3 : (width > 700 ? 2 : 1);

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: 1.4,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: _orders.length,
      itemBuilder: (context, index) {
        final order = _orders[index];
        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: InkWell(
            onTap: () => _viewDetails(order),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                            order['customerName'] ?? 'Unknown',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(4)),
                        child: Text("${order['_id'].toString().substring(0, 6)}...", style: TextStyle(fontSize: 9, color: Colors.blue.shade800)),
                      )
                    ],
                  ),
                  const SizedBox(height: 8),
                  _infoRow(Icons.calendar_today, "Order", _formatDate(order['salesOrderDate'])),
                  _infoRow(Icons.local_shipping, "Ship", _formatDate(order['expectedShipmentDate'])),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Total", style: TextStyle(fontSize: 10, color: Colors.grey)),
                            Text(
                              "₹${(order['grandTotal'] ?? 0).toStringAsFixed(2)}",
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.green),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                        onPressed: () => _deleteOrder(order['_id']),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      )
                    ],
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _viewDetails(Map<String, dynamic> order) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => SalesOrderDetailPage(orderId: order['_id'] ?? order['id'])));
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(children: [
        Icon(icon, size: 12, color: Colors.grey),
        const SizedBox(width: 4),
        Text("$label: ", style: const TextStyle(color: Colors.grey, fontSize: 11)),
        Expanded(child: Text(value, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis)),
      ]),
    );
  }

  Widget _filterLabel(String label) {
    return Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)));
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Colors.grey.shade300)),
    );
  }

  Widget _datePickerField(DateTime? date, Function(DateTime) onSelect) {
    return InkWell(
      onTap: () async {
        final d = await showDatePicker(context: context, initialDate: date ?? DateTime.now(), firstDate: DateTime(2000), lastDate: DateTime(2100));
        if (d != null) setState(() => onSelect(d));
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade400), borderRadius: BorderRadius.circular(6)),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(date != null ? DateFormat('dd-MM-yyyy').format(date) : "dd-mm-yyyy", style: TextStyle(color: date != null ? Colors.black : Colors.grey)),
          const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
        ]),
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