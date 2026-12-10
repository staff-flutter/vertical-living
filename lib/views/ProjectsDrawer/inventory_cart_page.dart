// import 'package:flutter/material.dart';
// import 'package:url_launcher/url_launcher.dart'; // For PDF opening
// import '../../../services/core/api_service_auth.dart';
// import '../../services/material_inventory_cart_service.dart'; // For fetching projects list if needed

// class InventoryCartPage extends StatefulWidget {
//   final String organizationId;
//   final String? initialProjectId;

//   const InventoryCartPage({
//     super.key,
//     required this.organizationId,
//     this.initialProjectId,
//   });

//   @override
//   State<InventoryCartPage> createState() => _InventoryCartPageState();
// }

// class _InventoryCartPageState extends State<InventoryCartPage> {
//   bool _isLoading = false;

//   // Data
//   List<Map<String, dynamic>> _projects = [];
//   String? _selectedProjectId;
//   Map<String, dynamic>? _cartData;
//   List<Map<String, dynamic>> _cartItems = [];

//   @override
//   void initState() {
//     super.initState();
//     _selectedProjectId = widget.initialProjectId;
//     _fetchProjects();
//     if (_selectedProjectId != null) {
//       _loadCart();
//     }
//   }

//   Future<void> _fetchProjects() async {
//     final apiService = ApiService();
//     final res = await apiService.getAllProjects(orgId: widget.organizationId);
//     if (res.success && res.data != null) {
//       setState(() {
//         _projects = List<Map<String, dynamic>>.from(res.data!);
//         // If no project selected yet, select first
//         if (_selectedProjectId == null && _projects.isNotEmpty) {
//           _selectedProjectId = _projects.first['_id'] ?? _projects.first['id'];
//           _loadCart();
//         }
//       });
//     }
//   }

//   Future<void> _loadCart() async {
//     if (_selectedProjectId == null) return;
//     setState(() => _isLoading = true);

//     try {
//       final res = await MaterialInventoryCartService.getCart(
//         organizationId: widget.organizationId,
//         projectId: _selectedProjectId!,
//       );

//       if (res.success) {
//         setState(() {
//           _cartData = res.data;
//           _cartItems = List<Map<String, dynamic>>.from(_cartData?['items'] ?? []);
//         });
//       } else {
//         setState(() {
//           _cartData = null;
//           _cartItems = [];
//         });
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   Future<void> _updateQty(String itemCode, int newQty) async {
//     if (_cartData == null) return;
//     String cartId = _cartData!['_id'];

//     // Optimistic Update
//     setState(() => _isLoading = true);

//     if (newQty <= 0) {
//       // Remove Item
//       final res = await MaterialInventoryCartService.removeItem(cartId: cartId, itemCode: itemCode);
//       if (!res.success) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message)));
//     } else {
//       // Update Qty
//       final res = await MaterialInventoryCartService.updateQuantity(cartId: cartId, itemCode: itemCode, quantity: newQty);
//       if (!res.success) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message)));
//     }

//     await _loadCart(); // Refresh to get correct totals
//   }

//   Future<void> _generatePdf() async {
//     if (_cartData == null) return;
//     setState(() => _isLoading = true);

//     final res = await MaterialInventoryCartService.generatePdf(
//         projectId: _selectedProjectId!,
//         cartId: _cartData!['_id']
//     );

//     setState(() => _isLoading = false);

//     if (res.success) {
//       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("PDF Generated Successfully")));
//       // Reload cart data after successful PDF generation
//       await _loadCart();
//       // If response has URL, open it:
//       // if (res.data['url'] != null) launchUrl(Uri.parse(res.data['url']));
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message)));
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     double totalAmount = (_cartData?['totalCost'] ?? 0).toDouble();

//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F7FA),
//       appBar: AppBar(
//         title: const Text("Inventory Cart"),
//         backgroundColor: Colors.white,
//         foregroundColor: Colors.black,
//         elevation: 1,
//         actions: [
//           // Project Selector in App Bar
//           if (_projects.isNotEmpty)
//             Container(
//               margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
//               padding: const EdgeInsets.symmetric(horizontal: 12),
//               decoration: BoxDecoration(
//                   color: Colors.grey.shade100,
//                   borderRadius: BorderRadius.circular(4),
//                   border: Border.all(color: Colors.grey.shade300)
//               ),
//               child: DropdownButtonHideUnderline(
//                 child: DropdownButton<String>(
//                   value: _selectedProjectId,
//                   hint: const Text("Select Project"),
//                   items: _projects.map((p) => DropdownMenuItem<String>(
//     value: p['_id'] ?? p['id'],
//     child: Text(p['projectName'] ?? p['name'] ?? 'Unknown', overflow: TextOverflow.ellipsis),
//     )).toList(),
//                   onChanged: (v) {
//                     setState(() => _selectedProjectId = v);
//                     _loadCart();
//                   },
//                 ),
//               ),
//             ),

//           if (_cartItems.isNotEmpty)
//             Padding(
//               padding: const EdgeInsets.only(right: 16),
//               child: ElevatedButton.icon(
//                 onPressed: _isLoading ? null : _generatePdf,
//                 icon: const Icon(Icons.picture_as_pdf, size: 16),
//                 label: const Text("Generate PDF"),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color(0xFF10B981), // Green
//                   foregroundColor: Colors.white,
//                 ),
//               ),
//             )
//         ],
//       ),
//       body: _isLoading && _cartItems.isEmpty
//           ? const Center(child: CircularProgressIndicator())
//           : _cartItems.isEmpty
//           ? _buildEmptyState()
//           : Column(
//         children: [
//           // Cart Header
//           Container(
//             padding: const EdgeInsets.all(16),
//             color: Colors.white,
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text("${_cartItems.length} Cart Items", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.end,
//                   children: [
//                     const Text("Total Amount", style: TextStyle(fontSize: 12, color: Colors.grey)),
//                     Text("₹${totalAmount.toStringAsFixed(2)}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
//                   ],
//                 )
//               ],
//             ),
//           ),
//           const SizedBox(height: 1), // Divider line look

//           // Cart Items List
//           Expanded(
//             child: ListView.builder(
//               padding: const EdgeInsets.all(16),
//               itemCount: _cartItems.length,
//               itemBuilder: (context, index) {
//                 return _buildCartItem(_cartItems[index]);
//               },
//             ),
//           ),

//           // Bottom Bar
//           Container(
//             padding: const EdgeInsets.all(16),
//             color: Colors.white,
//             child: Column(
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     const Text("Total Cost", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//                     Text("₹${totalAmount.toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Color(0xFF2563EB))),
//                   ],
//                 ),
//                 const SizedBox(height: 16),
//                 Row(
//                   children: [
//                     Expanded(
//                       child: OutlinedButton(
//                         onPressed: () => Navigator.pop(context, true), // Return true to refresh list
//                         style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
//                         child: const Text("← Continue Shopping"),
//                       ),
//                     ),
//                     const SizedBox(width: 16),
//                     Expanded(
//                       child: ElevatedButton(
//                         onPressed: _isLoading ? null : _generatePdf,
//                         style: ElevatedButton.styleFrom(
//                             backgroundColor: const Color(0xFF2563EB),
//                             foregroundColor: Colors.white,
//                             padding: const EdgeInsets.symmetric(vertical: 16)
//                         ),
//                         child: const Text("Generate Order PDF"),
//                       ),
//                     ),
//                   ],
//                 )
//               ],
//             ),
//           )
//         ],
//       ),
//     );
//   }

//   Widget _buildEmptyState() {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey.shade300),
//           const SizedBox(height: 16),
//           const Text("Your Cart is Empty", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black54)),
//           const SizedBox(height: 8),
//           const Text("Start adding materials to see them here.", style: TextStyle(color: Colors.grey)),
//           if (_selectedProjectId != null)
//             Text("Project: ${_getProjectName()}", style: const TextStyle(color: Colors.blue, fontSize: 12)),
//           const SizedBox(height: 24),
//           ElevatedButton(
//             onPressed: () => Navigator.pop(context, true),
//             child: const Text("Go to Inventory"),
//           )
//         ],
//       ),
//     );
//   }

//   Widget _buildCartItem(Map<String, dynamic> item) {
//     final spec = item['specification'] ?? {};
//     final qty = item['quantity'] ?? 0;
//     final cost = (item['singleItemCost'] ?? 0).toDouble();
//     final total = cost * qty;

//     return Card(
//       margin: const EdgeInsets.only(bottom: 16),
//       elevation: 2,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(12),
//         child: Column(
//           children: [
//             Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Image
//                 Container(
//                   width: 80, height: 80,
//                   decoration: BoxDecoration(
//                       border: Border.all(color: Colors.grey.shade200),
//                       borderRadius: BorderRadius.circular(8),
//                       color: Colors.white
//                   ),
//                   child: spec['image'] != null
//                       ? Image.network(spec['image'], fit: BoxFit.contain)
//                       : const Icon(Icons.image, color: Colors.grey),
//                 ),
//                 const SizedBox(width: 16),
//                 // Details
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(spec['category'] ?? 'Item', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1F2937))),
//                       Text("${spec['brand']} | ${spec['itemCode']}", style: const TextStyle(fontSize: 12, color: Colors.grey)),
//                       const SizedBox(height: 8),
//                       // Chips
//                       Wrap(
//                         spacing: 6, runSpacing: 6,
//                         children: [
//                           _chip("Color: ${spec['color']}"),
//                           _chip("Type: ${spec['type']}"),
//                           _chip("Material: ${spec['materialType']}"),
//                         ],
//                       ),
//                       const SizedBox(height: 8),
//                       const Text("Unit Price:", style: TextStyle(fontSize: 11, color: Colors.grey)),
//                       Text("₹${cost.toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//             const Divider(),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 // Total
//                 Text("Item Total: ₹${total.toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF2563EB))),

//                 // Qty Controls
//                 Container(
//                   decoration: BoxDecoration(
//                       color: Colors.grey.shade100,
//                       borderRadius: BorderRadius.circular(8),
//                       border: Border.all(color: Colors.grey.shade300)
//                   ),
//                   child: Row(
//                     children: [
//                       IconButton(
//                         icon: const Icon(Icons.remove, size: 18, color: Colors.red),
//                         onPressed: () => _updateQty(spec['itemCode'], qty - 1),
//                         constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
//                         padding: EdgeInsets.zero,
//                       ),
//                       Container(
//                         width: 30,
//                         alignment: Alignment.center,
//                         child: Text("$qty", style: const TextStyle(fontWeight: FontWeight.bold)),
//                       ),
//                       IconButton(
//                         icon: const Icon(Icons.add, size: 18, color: Colors.green),
//                         onPressed: () => _updateQty(spec['itemCode'], qty + 1),
//                         constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
//                         padding: EdgeInsets.zero,
//                       ),
//                     ],
//                   ),
//                 ),

//                 // Delete
//                 IconButton(
//                   icon: const Icon(Icons.delete, color: Colors.red),
//                   onPressed: () => _updateQty(spec['itemCode'], 0), // 0 triggers remove
//                   tooltip: "Remove Item",
//                 )
//               ],
//             )
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _chip(String label) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
//       decoration: BoxDecoration(
//           color: Colors.grey.shade100,
//           borderRadius: BorderRadius.circular(4),
//           border: Border.all(color: Colors.grey.shade300)
//       ),
//       child: Text(label, style: const TextStyle(fontSize: 10, color: Colors.black87)),
//     );
//   }

//   String _getProjectName() {
//     final p = _projects.firstWhere((element) => (element['_id'] ?? element['id']) == _selectedProjectId, orElse: () => {});
//     return p['projectName'] ?? p['name'] ?? 'Selected Project';
//   }
// }
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../services/core/api_service_auth.dart';
import '../../services/material_inventory_cart_service.dart';
import 'package:vertical_living/theme/app_colors.dart';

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

  List<Map<String, dynamic>> _projects = [];
  String? _selectedProjectId;
  Map<String, dynamic>? _cartData;
  List<Map<String, dynamic>> _cartItems = [];

  @override
  void initState() {
    super.initState();
    _selectedProjectId = widget.initialProjectId;
    _fetchProjects();
    if (_selectedProjectId != null) _loadCart();
  }

  Future<void> _fetchProjects() async {
    final res = await ApiService().getAllProjects(orgId: widget.organizationId);
    if (res.success && res.data != null) {
      setState(() {
        _projects = List<Map<String, dynamic>>.from(res.data!);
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
      setState(() {
        if (res.success) {
          _cartData = res.data;
          _cartItems = List<Map<String, dynamic>>.from(
            _cartData?['items'] ?? [],
          );
        } else {
          _cartData = null;
          _cartItems = [];
        }
      });
    } catch (e) {
      _showError('Error loading cart: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateQty(String itemCode, int newQty) async {
    if (_cartData == null) return;
    final cartId = _cartData!['_id'] as String;
    setState(() => _isLoading = true);
    if (newQty <= 0) {
      final res = await MaterialInventoryCartService.removeItem(
        cartId: cartId,
        itemCode: itemCode,
      );
      if (!res.success) _showError(res.message);
    } else {
      final res = await MaterialInventoryCartService.updateQuantity(
        cartId: cartId,
        itemCode: itemCode,
        quantity: newQty,
      );
      if (!res.success) _showError(res.message);
    }
    await _loadCart();
  }

  Future<void> _generatePdf() async {
    if (_cartData == null) return;
    setState(() => _isLoading = true);

    final res = await MaterialInventoryCartService.generatePdf(
      projectId: _selectedProjectId!,
      cartId: _cartData!['_id'] as String,
    );

    setState(() => _isLoading = false);

    if (res.success) {
      // Try to open the PDF URL
      final url =
          res.data?['url'] ?? res.data?['pdfUrl'] ?? res.data?['fileUrl'];
      if (url != null && url.toString().isNotEmpty) {
        final uri = Uri.tryParse(url.toString());
        if (uri != null) {
          if (await canLaunchUrl(uri)) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          } else {
            _showError('Could not open PDF. URL: $url');
          }
        } else {
          _showError('Invalid PDF URL returned from server.');
        }
      } else {
        // No URL in response — show success and reload
        _showSuccess('PDF generated successfully!');
        await _loadCart();
      }
    } else {
      _showError(res.message);
    }
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,
          style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
        ),
        backgroundColor: const Color(0xFFEF4444),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showSuccess(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,
          style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
        ),
        backgroundColor: const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalAmount = (_cartData?['totalCost'] ?? 0).toDouble();

    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: _buildAppBar(),
      body: _isLoading && _cartItems.isEmpty
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.accentBlue),
            )
          : _cartItems.isEmpty
          ? _buildEmptyState()
          : Column(
              children: [
                // Cart summary header
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      bottom: BorderSide(color: Color(0xFFEEEEEE)),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          gradient: AppColors.gradient,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.shopping_cart_outlined,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_cartItems.length} Item${_cartItems.length == 1 ? '' : 's'} in Cart',
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const Text(
                              'Review before generating order',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 10,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            'Total',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 10,
                              color: AppColors.textMuted,
                            ),
                          ),
                          Text(
                            '₹${totalAmount.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.accentBlue,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Items list
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                    itemCount: _cartItems.length,
                    itemBuilder: (_, i) => _buildCartItem(_cartItems[i]),
                  ),
                ),

                // Bottom bar
                _buildBottomBar(totalAmount),
              ],
            ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios_new_rounded,
          color: AppColors.textSecond,
          size: 20,
        ),
        onPressed: () => Navigator.pop(context, true),
      ),
      titleSpacing: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Inventory Cart',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  gradient: AppColors.gradient,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5),
              ShaderMask(
                shaderCallback: (b) => AppColors.gradient.createShader(b),
                child: const Text(
                  'Material order summary',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 10,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: const Color(0xFFEEEEEE)),
      ),
      actions: [
        // Project picker
        if (_projects.isNotEmpty)
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            constraints: const BoxConstraints(maxWidth: 140),
            decoration: BoxDecoration(
              color: AppColors.bgItem,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.borderColor.withOpacity(0.25),
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedProjectId,
                hint: const Text(
                  'Project',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
                isExpanded: true,
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 16,
                  color: AppColors.textSecond,
                ),
                dropdownColor: Colors.white,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: AppColors.textPrimary,
                ),
                items: _projects
                    .map(
                      (p) => DropdownMenuItem<String>(
                        value: p['_id'] ?? p['id'],
                        child: Text(
                          (p['projectName'] ?? p['name'] ?? 'Unknown')
                              .toString(),
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                          ),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  setState(() => _selectedProjectId = v);
                  _loadCart();
                },
              ),
            ),
          ),
        if (_cartItems.isNotEmpty)
          GestureDetector(
            onTap: _isLoading ? null : _generatePdf,
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accentBlue.withOpacity(0.3),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.picture_as_pdf,
                    color: Colors.white,
                    size: 14,
                  ),
                  const SizedBox(width: 5),
                  const Text(
                    'PDF',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildBottomBar(double totalAmount) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Cost',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '₹${totalAmount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                  fontSize: 20,
                  color: AppColors.accentBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => Navigator.pop(context, true),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.bgItem,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.borderColor.withOpacity(0.3),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      '← Continue Shopping',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecond,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: _isLoading ? null : _generatePdf,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      gradient: AppColors.gradient,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accentBlue.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: _isLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.picture_as_pdf,
                                color: Colors.white,
                                size: 16,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Generate Order PDF',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: AppColors.accentBlue.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: ShaderMask(
                shaderCallback: (b) => AppColors.gradient.createShader(b),
                child: const Icon(
                  Icons.shopping_cart_outlined,
                  size: 44,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Your Cart is Empty',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Start adding materials to see them here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
            if (_selectedProjectId != null) ...[
              const SizedBox(height: 6),
              Text(
                'Project: ${_getProjectName()}',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  color: AppColors.accentBlue,
                ),
              ),
            ],
            const SizedBox(height: 28),
            GestureDetector(
              onTap: () => Navigator.pop(context, true),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 13,
                ),
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accentBlue.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Text(
                  'Browse Inventory',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartItem(Map<String, dynamic> item) {
    final spec = item['specification'] ?? {};
    final qty = (item['quantity'] ?? 0) as int;
    final cost = (item['singleItemCost'] ?? 0).toDouble();
    final total = cost * qty;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top: image + details
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: AppColors.bgItem,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.borderColor.withOpacity(0.2),
                    ),
                  ),
                  child:
                      spec['image'] != null &&
                          spec['image'].toString().isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            spec['image'],
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.broken_image_outlined,
                              color: AppColors.textMuted,
                            ),
                          ),
                        )
                      : const Icon(
                          Icons.image_outlined,
                          color: AppColors.textMuted,
                        ),
                ),
                const SizedBox(width: 12),
                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (spec['category'] ?? 'Item').toString(),
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${spec['brand'] ?? ''} • ${spec['itemCode'] ?? ''}',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11,
                          color: AppColors.textMuted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 5,
                        runSpacing: 5,
                        children: [
                          if (spec['color'] != null) _chip('${spec['color']}'),
                          if (spec['type'] != null) _chip('${spec['type']}'),
                          if (spec['materialType'] != null)
                            _chip('${spec['materialType']}'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Text(
                            'Unit: ',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11,
                              color: AppColors.textMuted,
                            ),
                          ),
                          Text(
                            '₹${cost.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),
            Container(height: 1, color: const Color(0xFFEEEEEE)),
            const SizedBox(height: 10),

            // Bottom: total + qty controls + delete
            Row(
              children: [
                // Total
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Item Total',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 10,
                          color: AppColors.textMuted,
                        ),
                      ),
                      Text(
                        '₹${total.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accentBlue,
                        ),
                      ),
                    ],
                  ),
                ),

                // Qty controls
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.bgItem,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.borderColor.withOpacity(0.2),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () =>
                            _updateQty(spec['itemCode'] ?? '', qty - 1),
                        child: Container(
                          width: 32,
                          height: 32,
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.remove,
                            size: 16,
                            color: Color(0xFFEF4444),
                          ),
                        ),
                      ),
                      Container(
                        width: 34,
                        alignment: Alignment.center,
                        child: Text(
                          '$qty',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () =>
                            _updateQty(spec['itemCode'] ?? '', qty + 1),
                        child: Container(
                          width: 32,
                          height: 32,
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.add,
                            size: 16,
                            color: Color(0xFF10B981),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 10),

                // Delete
                GestureDetector(
                  onTap: () => _updateQty(spec['itemCode'] ?? '', 0),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.delete_outline,
                      color: Color(0xFFEF4444),
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: AppColors.accentBlue.withOpacity(0.07),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 10,
        fontWeight: FontWeight.w500,
        color: AppColors.accentBlue,
      ),
    ),
  );

  String _getProjectName() {
    final p = _projects.firstWhere(
      (e) => (e['_id'] ?? e['id']) == _selectedProjectId,
      orElse: () => {},
    );
    return p['projectName'] ?? p['name'] ?? 'Selected Project';
  }
}
