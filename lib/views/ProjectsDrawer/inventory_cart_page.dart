import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart'; // For PDF opening
import '../../../services/core/api_service_auth.dart';
import '../../services/material_inventory_cart_service.dart'; // For fetching projects list if needed

class InventoryCartPage extends StatefulWidget {
  final String organizationId;
  final String? initialProjectId;

  const InventoryCartPage({
    super.key,
    required this.organizationId,
    this.initialProjectId,
  });

  @override
  State<InventoryCartPage> createState() => _InventoryCartPageState();
}

class _InventoryCartPageState extends State<InventoryCartPage> {
  bool _isLoading = false;

  // Data
  List<Map<String, dynamic>> _projects = [];
  String? _selectedProjectId;
  Map<String, dynamic>? _cartData;
  List<Map<String, dynamic>> _cartItems = [];

  @override
  void initState() {
    super.initState();
    _selectedProjectId = widget.initialProjectId;
    _fetchProjects();
    if (_selectedProjectId != null) {
      _loadCart();
    }
  }

  Future<void> _fetchProjects() async {
    final apiService = ApiService();
    final res = await apiService.getAllProjects(orgId: widget.organizationId);
    if (res.success && res.data != null) {
      setState(() {
        _projects = List<Map<String, dynamic>>.from(res.data!);
        // If no project selected yet, select first
        if (_selectedProjectId == null && _projects.isNotEmpty) {
          _selectedProjectId = _projects.first['_id'] ?? _projects.first['id'];
          _loadCart();
        }
      });
    }
  }

  Future<void> _loadCart() async {
    if (_selectedProjectId == null) return;
    setState(() => _isLoading = true);

    try {
      final res = await MaterialInventoryCartService.getCart(
        organizationId: widget.organizationId,
        projectId: _selectedProjectId!,
      );

      if (res.success) {
        setState(() {
          _cartData = res.data;
          _cartItems = List<Map<String, dynamic>>.from(_cartData?['items'] ?? []);
        });
      } else {
        setState(() {
          _cartData = null;
          _cartItems = [];
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateQty(String itemCode, int newQty) async {
    if (_cartData == null) return;
    String cartId = _cartData!['_id'];

    // Optimistic Update
    setState(() => _isLoading = true);

    if (newQty <= 0) {
      // Remove Item
      final res = await MaterialInventoryCartService.removeItem(cartId: cartId, itemCode: itemCode);
      if (!res.success) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message)));
    } else {
      // Update Qty
      final res = await MaterialInventoryCartService.updateQuantity(cartId: cartId, itemCode: itemCode, quantity: newQty);
      if (!res.success) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message)));
    }

    await _loadCart(); // Refresh to get correct totals
  }

  Future<void> _generatePdf() async {
    if (_cartData == null) return;
    setState(() => _isLoading = true);

    final res = await MaterialInventoryCartService.generatePdf(
        projectId: _selectedProjectId!,
        cartId: _cartData!['_id']
    );

    setState(() => _isLoading = false);

    if (res.success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("PDF Generated Successfully")));
      // Reload cart data after successful PDF generation
      await _loadCart();
      // If response has URL, open it:
      // if (res.data['url'] != null) launchUrl(Uri.parse(res.data['url']));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    double totalAmount = (_cartData?['totalCost'] ?? 0).toDouble();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text("Inventory Cart"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
        actions: [
          // Project Selector in App Bar
          if (_projects.isNotEmpty)
            Container(
              margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.grey.shade300)
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedProjectId,
                  hint: const Text("Select Project"),
                  items: _projects.map((p) => DropdownMenuItem<String>(
    value: p['_id'] ?? p['id'],
    child: Text(p['projectName'] ?? p['name'] ?? 'Unknown', overflow: TextOverflow.ellipsis),
    )).toList(),
                  onChanged: (v) {
                    setState(() => _selectedProjectId = v);
                    _loadCart();
                  },
                ),
              ),
            ),

          if (_cartItems.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _generatePdf,
                icon: const Icon(Icons.picture_as_pdf, size: 16),
                label: const Text("Generate PDF"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981), // Green
                  foregroundColor: Colors.white,
                ),
              ),
            )
        ],
      ),
      body: _isLoading && _cartItems.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : _cartItems.isEmpty
          ? _buildEmptyState()
          : Column(
        children: [
          // Cart Header
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("${_cartItems.length} Cart Items", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text("Total Amount", style: TextStyle(fontSize: 12, color: Colors.grey)),
                    Text("₹${totalAmount.toStringAsFixed(2)}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
                  ],
                )
              ],
            ),
          ),
          const SizedBox(height: 1), // Divider line look

          // Cart Items List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _cartItems.length,
              itemBuilder: (context, index) {
                return _buildCartItem(_cartItems[index]);
              },
            ),
          ),

          // Bottom Bar
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Total Cost", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text("₹${totalAmount.toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Color(0xFF2563EB))),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context, true), // Return true to refresh list
                        style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                        child: const Text("← Continue Shopping"),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _generatePdf,
                        style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2563EB),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16)
                        ),
                        child: const Text("Generate Order PDF"),
                      ),
                    ),
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text("Your Cart is Empty", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black54)),
          const SizedBox(height: 8),
          const Text("Start adding materials to see them here.", style: TextStyle(color: Colors.grey)),
          if (_selectedProjectId != null)
            Text("Project: ${_getProjectName()}", style: const TextStyle(color: Colors.blue, fontSize: 12)),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Go to Inventory"),
          )
        ],
      ),
    );
  }

  Widget _buildCartItem(Map<String, dynamic> item) {
    final spec = item['specification'] ?? {};
    final qty = item['quantity'] ?? 0;
    final cost = (item['singleItemCost'] ?? 0).toDouble();
    final total = cost * qty;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image
                Container(
                  width: 80, height: 80,
                  decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade200),
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.white
                  ),
                  child: spec['image'] != null
                      ? Image.network(spec['image'], fit: BoxFit.contain)
                      : const Icon(Icons.image, color: Colors.grey),
                ),
                const SizedBox(width: 16),
                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(spec['category'] ?? 'Item', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1F2937))),
                      Text("${spec['brand']} | ${spec['itemCode']}", style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      const SizedBox(height: 8),
                      // Chips
                      Wrap(
                        spacing: 6, runSpacing: 6,
                        children: [
                          _chip("Color: ${spec['color']}"),
                          _chip("Type: ${spec['type']}"),
                          _chip("Material: ${spec['materialType']}"),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text("Unit Price:", style: TextStyle(fontSize: 11, color: Colors.grey)),
                      Text("₹${cost.toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Total
                Text("Item Total: ₹${total.toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF2563EB))),

                // Qty Controls
                Container(
                  decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300)
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove, size: 18, color: Colors.red),
                        onPressed: () => _updateQty(spec['itemCode'], qty - 1),
                        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                        padding: EdgeInsets.zero,
                      ),
                      Container(
                        width: 30,
                        alignment: Alignment.center,
                        child: Text("$qty", style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add, size: 18, color: Colors.green),
                        onPressed: () => _updateQty(spec['itemCode'], qty + 1),
                        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                        padding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                ),

                // Delete
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _updateQty(spec['itemCode'], 0), // 0 triggers remove
                  tooltip: "Remove Item",
                )
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _chip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: Colors.grey.shade300)
      ),
      child: Text(label, style: const TextStyle(fontSize: 10, color: Colors.black87)),
    );
  }

  String _getProjectName() {
    final p = _projects.firstWhere((element) => (element['_id'] ?? element['id']) == _selectedProjectId, orElse: () => {});
    return p['projectName'] ?? p['name'] ?? 'Selected Project';
  }
}