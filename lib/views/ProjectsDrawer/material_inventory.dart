// import 'package:flutter/material.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'dart:async';
// import '../../services/material_inventory_apis.dart';
// import '../../services/material_inventory_details.dart';
//
//
// class MaterialInventoryPage extends StatefulWidget {
//   final String organizationId;
//   final UserRole userRole;
//   const MaterialInventoryPage({super.key, required this.organizationId, required this.userRole});
//
//   @override
//   State<MaterialInventoryPage> createState() => _MaterialInventoryPageState();
// }
//
// class _MaterialInventoryPageState extends State<MaterialInventoryPage> {
//   bool _isLoading = false;
//   List<Map<String, dynamic>> _materials = [];
//   bool _showFilters = false; // Collapsible filter state
//
//   // Filter Controllers
//   final _searchCtrl = TextEditingController();
//   final _minPriceCtrl = TextEditingController(text: '0');
//   final _maxPriceCtrl = TextEditingController(text: '100000');
//   String? _selectedCategory;
//   String? _selectedBrand;
//   String? _selectedSubCategory;
//   String? _selectedModel;
//   // Mock data for dropdowns (in real app fetch these)
//   final List<String> _categories = [
//     "All Categories",
//     "Light",
//     "Socket",
//     "Switch",
//     "Regulators"
//   ];
//   final List<String> _brands = [
//     "All Brand",
//     "Jaquar"
//   ];
//   final List<String> _subCategories = [
//     "All Subcategories",
//     "Downlights",
//     "COB Downlights",
//     "Designer Lights",
//     "Panels",
//     "Battens-Tubes",
//     "Magnetic Lights",
//     "Retail Lights",
//     "Industrial Lights"
//   ];
//   final List<String> _models = [
//     "ALL MODELS"
//     "ENSAVE PLUS",
//     "AREVA PRIME",
//     "NERO SURFACE",
//     "LUCENT",
//     "LUCENT SQUARE",
//     "2 IN 1 STANDALONE",
//     "ERIS FIXED (LOW BORDER DEEP RECESSED)",
//     "ESTUS SWIVEL",
//     "ERIS SWIVEL",
//     "ERIS REFLECTO",
//     "ERIS FIXED",
//     "EMINA",
//     "EMINA TILTABLE",
//     "DIMAS",
//     "GLIDE",
//     "ERIS SURFACE ROUND",
//     "EPITO",
//     "EMPHA",
//     "RENE",
//     "CYNO",
//     "ULTIMA SLIM",
//     "ACCESSORIES FOR ULTIMA SLIM",
//     "ULTIMA ULTRA SLIM 1x4",
//     "ULTIMA ULTRA SLIM 1x1",
//     "ULTIMA ULTRA PRO (2x2)",
//     "ULTIMA MULTI-COLOUR",
//     "GLAZE",
//     "GLAZE ULTRA ALUMINIUM",
//     "KUBIK SMART",
//     "KUBIK ULTRA",
//     "T8 RETRO",
//     "T8 RETRO ACCESSORIES",
//     "PRIDE",
//     "ORELLI SLIM",
//     "ORELLI SLIM HANGING",
//     "INSTARAY SLIM LINEAR WITH LENS",
//     "INSTARAY SLIM LINEAR",
//     "INSTARAY ROUND SLIM",
//     "INSTARAY SLIM LINEAR DIFFUSED",
//     "INSTARAY SLIM TILTABLE & DIFFUSED",
//     "MAGNETIC TRACK LIGHT ACCESSORIES",
//     "MULTIBLE ZOOM LIGHT",
//     "TRACK LIGHT WHITE",
//     "TRACK LIGHT BLACK",
//     "TRACK LIGHT ACCESSORIES",
//     "IP20 STRIP LIGHT (24V DC)",
//     "IP65 STRIP LIGHT (24V DC)",
//     "COB STRIP LIGHT",
//     "POWER SUPPLY FOR IP20 STRIP LIGHT",
//     "POWER SUPPLY FOR IP65 STRIP LIGHT",
//     "BULK HEAD",
//     "PIT LIGHT",
//     "WELL GLASS",
//     "HIGHBAY (>100 Lm/W)",
//     "ULTRALITE HIGHBAY (>130 Lm/W)"
//
//   ];
//
//
//   Timer? _debounce;
//
//   @override
//   void initState() {
//     super.initState();
//     _loadMaterials();
//   }
//
//   @override
//   void dispose() {
//     _searchCtrl.dispose();
//     _minPriceCtrl.dispose();
//     _maxPriceCtrl.dispose();
//     _debounce?.cancel();
//     super.dispose();
//   }
//
//   void _onSearchChanged(String query) {
//     if (_debounce?.isActive ?? false) _debounce!.cancel();
//     _debounce = Timer(const Duration(milliseconds: 500), () {
//       _loadMaterials();
//     });
//   }
//
//   Future<void> _loadMaterials() async {
//     setState(() => _isLoading = true);
//
//     try {
//       final res = await MaterialInventoryService.getAllMaterials(
//         organizationId: widget.organizationId,
//         search: _searchCtrl.text,
//         category: _selectedCategory?.toLowerCase(),
//         brand: _selectedBrand?.toLowerCase(),
//         minMrp: double.tryParse(_minPriceCtrl.text),
//         maxMrp: double.tryParse(_maxPriceCtrl.text),
//         subcategory: _selectedSubCategory?.toLowerCase(),
//         model: _selectedModel?.toLowerCase(),
//       );
//
//       if (res.success) {
//         setState(() {
//           _materials = List<Map<String, dynamic>>.from(res.data?['materials'] ?? []);
//         });
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message)));
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }
//
//   Future<void> _deleteMaterial(String id) async {
//     final confirm = await showDialog<bool>(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text("Delete Material"),
//         content: const Text("Are you sure?"),
//         actions: [
//           TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Cancel")),
//           TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Delete", style: TextStyle(color: Colors.red))),
//         ],
//       ),
//     );
//
//     if (confirm == true) {
//       final res = await MaterialInventoryService.deleteMaterial(id);
//       if (res.success) {
//         _loadMaterials();
//         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Deleted successfully")));
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message)));
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F7FA),
//       appBar: AppBar(
//         title: const Text("Material Inventory"),
//         backgroundColor: Colors.white,
//         foregroundColor: Colors.black,
//         elevation: 1,
//         actions: [
//           IconButton(
//             icon: Icon(_showFilters ? Icons.filter_list_off : Icons.filter_list),
//             onPressed: () => setState(() => _showFilters = !_showFilters),
//             tooltip: "Toggle Filters",
//           )
//         ],
//       ),
//       body: Column(
//         children: [
//           // Collapsible Filters
//           AnimatedContainer(
//             duration: const Duration(milliseconds: 300),
//             height: _showFilters ? 280 : 0,
//             child: SingleChildScrollView(
//               child: Container(
//                 color: Colors.white,
//                 padding: const EdgeInsets.all(16),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     TextField(
//                       controller: _searchCtrl,
//                       onChanged: _onSearchChanged,
//                       decoration: InputDecoration(
//                         hintText: "Search by Brand, Category...",
//                         prefixIcon: const Icon(Icons.search),
//                         border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//                         isDense: true,
//                       ),
//                     ),
//                     const SizedBox(height: 12),
//                     Row(
//                       children: [
//                         Expanded(
//                           child: DropdownButtonFormField<String>(
//                             value: _selectedCategory,
//                             decoration: const InputDecoration(labelText: "Category", border: OutlineInputBorder(), isDense: true),
//                             items: [
//                               const DropdownMenuItem(value: null, child: Text("All Categories")),
//                               ..._categories.map((c) => DropdownMenuItem(value: c, child: Text(c))),
//                             ],
//                             onChanged: (v) => setState(() => _selectedCategory = v),
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         Expanded(
//                           child: DropdownButtonFormField<String>(
//                             value: _selectedBrand,
//                             decoration: const InputDecoration(labelText: "Brand", border: OutlineInputBorder(), isDense: true),
//                             items: [
//                               const DropdownMenuItem(value: null, child: Text("All Brands")),
//                               ..._brands.map((b) => DropdownMenuItem(value: b, child: Text(b))),
//                             ],
//                             onChanged: (v) => setState(() => _selectedBrand = v),
//                           ),
//                         ),const SizedBox(width: 12),
//
//                       ],
//                     ),
//                     const SizedBox(height: 12),
//
//                         Expanded(
//                           child: DropdownButtonFormField<String>(
//                             value: _selectedSubCategory,
//                             decoration: const InputDecoration(labelText: "Sub Category", border: OutlineInputBorder(), isDense: true),
//                             items: [
//                               const DropdownMenuItem(value: null, child: Text("All Sub Categories")),
//                               ..._subCategories.map((b) => DropdownMenuItem(value: b, child: Text(b))),
//                             ],
//                             onChanged: (v) => setState(() => _selectedSubCategory = v),
//                           ),
//                         ),const SizedBox(width: 12),
//                         Expanded(
//                           child: DropdownButtonFormField<String>(
//                             value: _selectedModel,
//                             decoration: const InputDecoration(labelText: "Models", border: OutlineInputBorder(), isDense: true),
//                             items: [
//                               const DropdownMenuItem(value: null, child: Text("All Models")),
//                               ..._models.map((b) => DropdownMenuItem(value: b, child: Text(b))),
//                             ],
//                             onChanged: (v) => setState(() => _selectedModel = v),
//                           ),
//                         ),
//
//                     const SizedBox(height: 12),
//                     const Text("Price Range (MRP)", style: TextStyle(fontWeight: FontWeight.bold)),
//                     const SizedBox(height: 8),
//                     Row(
//                       children: [
//                         Expanded(
//                           child: TextField(
//                             controller: _minPriceCtrl,
//                             keyboardType: TextInputType.number,
//                             decoration: const InputDecoration(labelText: "Min ₹", border: OutlineInputBorder(), isDense: true),
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         Expanded(
//                           child: TextField(
//                             controller: _maxPriceCtrl,
//                             keyboardType: TextInputType.number,
//                             decoration: const InputDecoration(labelText: "Max ₹", border: OutlineInputBorder(), isDense: true),
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 12),
//                     SizedBox(
//                       width: double.infinity,
//                       child: ElevatedButton(
//                         onPressed: _loadMaterials,
//                         style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white),
//                         child: const Text("Apply Filters"),
//                       ),
//                     )
//                   ],
//                 ),
//               ),
//             ),
//           ),
//
//           // Results List
//           Expanded(
//             child: _isLoading
//                 ? const Center(child: CircularProgressIndicator())
//                 : _materials.isEmpty
//                 ? const Center(child: Text("No items found"))
//                 : ListView.builder(
//               padding: const EdgeInsets.all(16),
//               itemCount: _materials.length,
//               itemBuilder: (context, index) {
//                 final item = _materials[index];
//                 return _buildMaterialCard(item);
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildMaterialCard(Map<String, dynamic> data) {
//     final spec = data['specification'] ?? {};
//     final variants = (spec['variants'] as List?) ?? [];
//     final firstVariant = variants.isNotEmpty ? variants.first : {};
//     final imageUrl = firstVariant['image'] ?? '';
//     final mrp = firstVariant['mrp']?.toString() ?? '0';
//
//     return Card(
//       margin: const EdgeInsets.only(bottom: 16),
//       elevation: 2,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(12),
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Image
//             Container(
//               width: 100,
//               height: 100,
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(8),
//                 color: Colors.grey.shade100,
//                 border: Border.all(color: Colors.grey.shade200),
//               ),
//               child: imageUrl.isNotEmpty
//                   ? ClipRRect(
//                 borderRadius: BorderRadius.circular(8),
//                 child: Image.network(imageUrl, fit: BoxFit.contain, errorBuilder: (_,__,___) => const Icon(Icons.broken_image)),
//               )
//                   : const Icon(Icons.image, color: Colors.grey),
//             ),
//             const SizedBox(width: 16),
//
//             // Details
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     spec['type']?.toString().toUpperCase() ?? 'ITEM',
//                     style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF2563EB)),
//                   ),
//                   const SizedBox(height: 4),
//                   Wrap(
//                     spacing: 8,
//                     children: [
//                       _chip(spec['brand'], Colors.blue.shade50, Colors.blue),
//                       _chip(spec['category'], Colors.orange.shade50, Colors.orange),
//                     ],
//                   ),
//                   const SizedBox(height: 8),
//                   Text("HSN: ${spec['HSN'] ?? '-'}", style: const TextStyle(fontSize: 12, color: Colors.grey)),
//                   Text("Style: ${spec['styleType'] ?? '-'}", style: const TextStyle(fontSize: 12, color: Colors.grey)),
//                   const SizedBox(height: 8),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text("₹$mrp", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//                       if (variants.length > 1)
//                         Text("+${variants.length - 1} more variants", style: const TextStyle(fontSize: 11, color: Colors.green)),
//                     ],
//                   )
//                 ],
//               ),
//             ),
//
//             // Actions
//             Column(
//               children: [
//                 IconButton(
//                   icon: const Icon(Icons.visibility, color: Color(0xFF2563EB)),
//                   onPressed: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (_) => MaterialInventoryDetailsPage(materialId: data['_id']),
//                       ),
//                     ).then((_) => _loadMaterials());
//                   },
//                 ),
//                 IconButton(
//                   icon: const Icon(Icons.delete_outline, color: Colors.red),
//                   onPressed: () => _deleteMaterial(data['_id']),
//                 ),
//               ],
//             )
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _chip(String? label, Color bg, Color text) {
//     if (label == null || label.isEmpty) return const SizedBox();
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
//       decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(4)),
//       child: Text(label.toUpperCase(), style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: text)),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:vertical_living/models/user_role.dart';
import 'dart:async';

import '../../../services/core/api_service_auth.dart';

import '../../services/material_inventory_apis.dart';
import '../../services/material_inventory_cart_service.dart';
import '../../services/material_inventory_details.dart';
import 'inventory_cart_page.dart'; // Import the new cart page

class MaterialInventoryPage extends StatefulWidget {
  final String organizationId;
  const MaterialInventoryPage({super.key, required this.organizationId, required UserRole userRole});

  @override
  State<MaterialInventoryPage> createState() => _MaterialInventoryPageState();
}

class _MaterialInventoryPageState extends State<MaterialInventoryPage> {
  bool _isLoading = false;
  List<Map<String, dynamic>> _materials = [];
  bool _showFilters = false;

  // Filter Controllers
  final _searchCtrl = TextEditingController();
  final _minPriceCtrl = TextEditingController(text: '0');
  final _maxPriceCtrl = TextEditingController(text: '100000');
  String? _selectedCategory;
  String? _selectedBrand;
  String? _selectedSubCategory;
  String? _selectedModel;
  // Mock data for dropdowns (in real app fetch these)
  final List<String> _categories = [
    "All Categories",
    "Light",
    "Socket",
    "Switch",
    "Regulators"
  ];
  final List<String> _brands = [
    "All Brand",
    "Jaquar"
  ];
  final List<String> _subCategories = [
    "All Subcategories",
    "Downlights",
    "COB Downlights",
    "Designer Lights",
    "Panels",
    "Battens-Tubes",
    "Magnetic Lights",
    "Retail Lights",
    "Industrial Lights"
  ];
  final List<String> _models = [
    "ALL MODELS",
    "ENSAVE PLUS",
    "AREVA PRIME",
    "NERO SURFACE",
    "LUCENT",
    "LUCENT SQUARE",
    "2 IN 1 STANDALONE",
    "ERIS FIXED (LOW BORDER DEEP RECESSED)",
    "ESTUS SWIVEL",
    "ERIS SWIVEL",
    "ERIS REFLECTO",
    "ERIS FIXED",
    "EMINA",
    "EMINA TILTABLE",
    "DIMAS",
    "GLIDE",
    "ERIS SURFACE ROUND",
    "EPITO",
    "EMPHA",
    "RENE",
    "CYNO",
    "ULTIMA SLIM",
    "ACCESSORIES FOR ULTIMA SLIM",
    "ULTIMA ULTRA SLIM 1x4",
    "ULTIMA ULTRA SLIM 1x1",
    "ULTIMA ULTRA PRO (2x2)",
    "ULTIMA MULTI-COLOUR",
    "GLAZE",
    "GLAZE ULTRA ALUMINIUM",
    "KUBIK SMART",
    "KUBIK ULTRA",
    "T8 RETRO",
    "T8 RETRO ACCESSORIES",
    "PRIDE",
    "ORELLI SLIM",
    "ORELLI SLIM HANGING",
    "INSTARAY SLIM LINEAR WITH LENS",
    "INSTARAY SLIM LINEAR",
    "INSTARAY ROUND SLIM",
    "INSTARAY SLIM LINEAR DIFFUSED",
    "INSTARAY SLIM TILTABLE & DIFFUSED",
    "MAGNETIC TRACK LIGHT ACCESSORIES",
    "MULTIBLE ZOOM LIGHT",
    "TRACK LIGHT WHITE",
    "TRACK LIGHT BLACK",
    "TRACK LIGHT ACCESSORIES",
    "IP20 STRIP LIGHT (24V DC)",
    "IP65 STRIP LIGHT (24V DC)",
    "COB STRIP LIGHT",
    "POWER SUPPLY FOR IP20 STRIP LIGHT",
    "POWER SUPPLY FOR IP65 STRIP LIGHT",
    "BULK HEAD",
    "PIT LIGHT",
    "WELL GLASS",
    "HIGHBAY (>100 Lm/W)",
    "ULTRALITE HIGHBAY (>130 Lm/W)"

  ];

  // Cart & Project State
  List<Map<String, dynamic>> _projects = [];
  String? _selectedProjectId;
  int _cartCount = 0;
  List<String> _cartItemIds = []; // To track what's in cart for UI feedback

  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _fetchProjects(); // Load projects first, then materials
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _minPriceCtrl.dispose();
    _maxPriceCtrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  // --- Initial Data Loading ---
  Future<void> _fetchProjects() async {
    final apiService = ApiService();
    final res = await apiService.getAllProjects(orgId: widget.organizationId);
    if (res.success && res.data != null) {
      setState(() {
        _projects = List<Map<String, dynamic>>.from(res.data!);
        if (_projects.isNotEmpty) {
          _selectedProjectId = _projects.first['_id'] ?? _projects.first['id'];
        }
      });
      // After getting project, load materials and cart status
      _loadMaterials();
      _refreshCartStatus();
    } else {
      // Fallback load if no projects found (just show materials)
      _loadMaterials();
    }
  }

  Future<void> _refreshCartStatus() async {
    if (_selectedProjectId == null) return;
    try {
      final res = await MaterialInventoryCartService.getCart(
        organizationId: widget.organizationId,
        projectId: _selectedProjectId!,
      );
      if (res.success) {
        final items = res.data?['items'] as List? ?? [];
        setState(() {
          _cartCount = items.length;
          // Store itemCodes of items in cart to disable/modify add buttons
          _cartItemIds = items.map((i) => i['specification']['itemCode'].toString()).toList();
        });
      }
    } catch (_) {}
  }

  Future<void> _loadMaterials() async {
    setState(() => _isLoading = true);
    try {
      final res = await MaterialInventoryService.getAllMaterials(
        organizationId: widget.organizationId,
        search: _searchCtrl.text,
        category: _selectedCategory,
        brand: _selectedBrand,
        minMrp: double.tryParse(_minPriceCtrl.text),
        maxMrp: double.tryParse(_maxPriceCtrl.text),
        subcategory: _selectedSubCategory,
        model: _selectedModel,
      );

      if (res.success) {
        setState(() {
          _materials = List<Map<String, dynamic>>.from(res.data?['materials'] ?? []);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _addToCart(Map<String, dynamic> material, Map<String, dynamic> variant) async {
    if (_selectedProjectId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please select a project first")));
      return;
    }

    // Prepare Specification Object based on payload requirement
    final spec = material['specification'] ?? {};
    final cartSpec = {
      'itemCode': variant['itemCode'],
      'mrp': variant['mrp'],
      'color': variant['color'],
      'image': variant['image'],
      'hsn': spec['HSN'],
      'brand': spec['brand'],
      'description': spec['description'],
      'styleType': spec['styleType'],
      'type': spec['type'],
      'materialType': spec['materialType'],
      'category': spec['category'],
      'subcategory': spec['subcategory'] ?? "",
      'model': spec['model'] ?? ""
    };

    // Optimistic UI update could happen here
    final res = await MaterialInventoryCartService.addToCart(
      organizationId: widget.organizationId,
      projectId: _selectedProjectId!,
      productId: material['_id'],
      quantity: 1, // Default add 1
      specification: cartSpec,
    );

    if (res.success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Item added to cart")));
      _refreshCartStatus(); // Refresh badge
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message)));
    }
  }

  void _openCart() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => InventoryCartPage(
          organizationId: widget.organizationId,
          initialProjectId: _selectedProjectId,
        ),
      ),
    );
    // Refresh when returning (in case items deleted/qty changed)
    _refreshCartStatus();
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _loadMaterials();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text("Material Inventory"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
        actions: [
          IconButton(
            icon: Icon(_showFilters ? Icons.filter_list_off : Icons.filter_list),
            onPressed: () => setState(() => _showFilters = !_showFilters),
          )
        ],
      ),
      body: Column(
        children: [
          // 1. PROJECT & CART BAR
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedProjectId,
                        hint: const Text("Select Project"),
                        isExpanded: true,
                        items: _projects.map((p) => DropdownMenuItem<String>(
                          value: p['_id'] ?? p['id'],
                          child: Text(p['projectName'] ?? p['name'] ?? 'Unknown', overflow: TextOverflow.ellipsis),
                        )).toList(),
                        onChanged: (v) {
                          setState(() => _selectedProjectId = v);
                          _refreshCartStatus(); // Reload cart for new project
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: _openCart,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12)
                  ),
                  icon: Badge(
                    label: Text("$_cartCount"),
                    isLabelVisible: _cartCount > 0,
                    child: const Icon(Icons.shopping_cart, size: 20),
                  ),
                  label: const Text("Cart"),
                )
              ],
            ),
          ),
          const Divider(height: 1),

          // 2. FILTERS (Collapsible)
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: _showFilters ? 280 : 0,
            child: SingleChildScrollView(
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _searchCtrl,
                      onChanged: _onSearchChanged,
                      decoration: InputDecoration(
                        hintText: "Search by Brand, Category...",
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedCategory,
                            decoration: const InputDecoration(labelText: "Category", border: OutlineInputBorder(), isDense: true),
                            items: [
                              const DropdownMenuItem<String>(value: null, child: Text("All Categories")),
                              ..._categories.map((c) => DropdownMenuItem<String>(value: c, child: Text(c))),
                            ],
                            onChanged: (v) {
                              setState(() => _selectedCategory = v);
                              _loadMaterials();
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedBrand,
                            decoration: const InputDecoration(labelText: "Brand", border: OutlineInputBorder(), isDense: true),
                            items: [
                              const DropdownMenuItem<String>(value: null, child: Text("All Brands")),
                              ..._brands.map((b) => DropdownMenuItem<String>(value: b, child: Text(b))),
                            ],
                            onChanged: (v) {
                              setState(() => _selectedBrand = v);
                              _loadMaterials();
                            },
                          ),
                        ),const SizedBox(width: 12),

                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _selectedSubCategory,
                      decoration: const InputDecoration(labelText: "Sub Category", border: OutlineInputBorder(), isDense: true),
                      items: [
                        const DropdownMenuItem<String>(value: null, child: Text("All Sub Categories")),
                        ..._subCategories.map((b) => DropdownMenuItem<String>(
                          value: b, 
                          child: Text(b, overflow: TextOverflow.ellipsis),
                        )),
                      ],
                      onChanged: (v) {
                        setState(() => _selectedSubCategory = v);
                        _loadMaterials();
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _selectedModel,
                      decoration: const InputDecoration(labelText: "Models", border: OutlineInputBorder(), isDense: true),
                      items: [
                        const DropdownMenuItem<String>(value: null, child: Text("All Models")),
                        ..._models.map((b) => DropdownMenuItem<String>(
                          value: b, 
                          child: Text(b, overflow: TextOverflow.ellipsis),
                        )),
                      ],
                      onChanged: (v) {
                        setState(() => _selectedModel = v);
                        _loadMaterials();
                      },
                    ),

                    const SizedBox(height: 12),
                    const Text("Price Range (MRP)", style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _minPriceCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: "Min ₹", border: OutlineInputBorder(), isDense: true),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _maxPriceCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: "Max ₹", border: OutlineInputBorder(), isDense: true),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _loadMaterials,
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white),
                        child: const Text("Apply Filters"),
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),

          // Results List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _materials.isEmpty
                ? const Center(child: Text("No items found"))
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _materials.length,
              itemBuilder: (context, index) {
                final item = _materials[index];
                return _buildMaterialCard(item);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMaterialCard(Map<String, dynamic> data) {
    final spec = data['specification'] ?? {};
    final variants = (spec['variants'] as List?) ?? [];
    final variant = variants.isNotEmpty ? variants.first : {};
    final imageUrl = variant['image'] ?? '';
    final itemCode = variant['itemCode'] ?? '';
    final isInCart = _cartItemIds.contains(itemCode);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Container(
              width: 100, height: 100,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey.shade100,
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: imageUrl.isNotEmpty && Uri.tryParse(imageUrl) != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8), 
                      child: Image.network(
                        imageUrl, 
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, color: Colors.grey),
                      )
                    )
                  : const Icon(Icons.image, color: Colors.grey),
            ),
            const SizedBox(width: 16),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(spec['type']?.toString().toUpperCase() ?? 'ITEM', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF2563EB))),
                  const SizedBox(height: 4),
                  Text("${spec['brand']} • ${spec['category']}", style: const TextStyle(fontSize: 12, color: Colors.black87)),
                  const SizedBox(height: 4),
                  Text("${spec['description'] ?? ''}", style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  const SizedBox(height: 8),
                  Text("₹${variant['mrp'] ?? 0}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  if (variants.length > 1)
                    Text("+${variants.length - 1} more variants", style: const TextStyle(fontSize: 11, color: Colors.green)),

                  const SizedBox(height: 12),
                  // Add to Cart / View
                  Row(
                    children: [
                      // View Details
                      InkWell(
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => MaterialInventoryDetailsPage(materialId: data['_id']))).then((_) => _loadMaterials());
                        },
                        child: const Text("View Details", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                      const Spacer(),

                      // Add Button
                      if (isInCart)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.green)),
                          child: const Row(
                            children: [
                              Icon(Icons.check, size: 14, color: Colors.green),
                              SizedBox(width: 4),
                              Text("Added", style: TextStyle(fontSize: 12, color: Colors.green, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        )
                      else
                        ElevatedButton(
                          onPressed: () => _addToCart(data, variant),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2563EB),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              minimumSize: const Size(0, 32)
                          ),
                          child: const Text("Add to Cart", style: TextStyle(fontSize: 12)),
                        )
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}