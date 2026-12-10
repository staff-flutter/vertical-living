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

// import 'package:flutter/material.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'dart:async';

// import '../../../services/core/api_service_auth.dart';

// import '../../services/material_inventory_apis.dart';
// import '../../services/material_inventory_cart_service.dart';
// import '../../services/material_inventory_details.dart';
// import 'inventory_cart_page.dart'; // Import the new cart page

// class MaterialInventoryPage extends StatefulWidget {
//   final String organizationId;
//   const MaterialInventoryPage({super.key, required this.organizationId, required UserRole userRole});

//   @override
//   State<MaterialInventoryPage> createState() => _MaterialInventoryPageState();
// }

// class _MaterialInventoryPageState extends State<MaterialInventoryPage> {
//   bool _isLoading = false;
//   List<Map<String, dynamic>> _materials = [];
//   bool _showFilters = false;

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
//     "ALL MODELS",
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

//   ];

//   // Cart & Project State
//   List<Map<String, dynamic>> _projects = [];
//   String? _selectedProjectId;
//   int _cartCount = 0;
//   List<String> _cartItemIds = []; // To track what's in cart for UI feedback

//   Timer? _debounce;

//   @override
//   void initState() {
//     super.initState();
//     _fetchProjects(); // Load projects first, then materials
//   }

//   @override
//   void dispose() {
//     _searchCtrl.dispose();
//     _minPriceCtrl.dispose();
//     _maxPriceCtrl.dispose();
//     _debounce?.cancel();
//     super.dispose();
//   }

//   // --- Initial Data Loading ---
//   Future<void> _fetchProjects() async {
//     final apiService = ApiService();
//     final res = await apiService.getAllProjects(orgId: widget.organizationId);
//     if (res.success && res.data != null) {
//       setState(() {
//         _projects = List<Map<String, dynamic>>.from(res.data!);
//         if (_projects.isNotEmpty) {
//           _selectedProjectId = _projects.first['_id'] ?? _projects.first['id'];
//         }
//       });
//       // After getting project, load materials and cart status
//       _loadMaterials();
//       _refreshCartStatus();
//     } else {
//       // Fallback load if no projects found (just show materials)
//       _loadMaterials();
//     }
//   }

//   Future<void> _refreshCartStatus() async {
//     if (_selectedProjectId == null) return;
//     try {
//       final res = await MaterialInventoryCartService.getCart(
//         organizationId: widget.organizationId,
//         projectId: _selectedProjectId!,
//       );
//       if (res.success) {
//         final items = res.data?['items'] as List? ?? [];
//         setState(() {
//           _cartCount = items.length;
//           // Store itemCodes of items in cart to disable/modify add buttons
//           _cartItemIds = items.map((i) => i['specification']['itemCode'].toString()).toList();
//         });
//       }
//     } catch (_) {}
//   }

//   Future<void> _loadMaterials() async {
//     setState(() => _isLoading = true);
//     try {
//       final res = await MaterialInventoryService.getAllMaterials(
//         organizationId: widget.organizationId,
//         search: _searchCtrl.text,
//         category: _selectedCategory,
//         brand: _selectedBrand,
//         minMrp: double.tryParse(_minPriceCtrl.text),
//         maxMrp: double.tryParse(_maxPriceCtrl.text),
//         subcategory: _selectedSubCategory,
//         model: _selectedModel,
//       );

//       if (res.success) {
//         setState(() {
//           _materials = List<Map<String, dynamic>>.from(res.data?['materials'] ?? []);
//         });
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   Future<void> _addToCart(Map<String, dynamic> material, Map<String, dynamic> variant) async {
//     if (_selectedProjectId == null) {
//       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please select a project first")));
//       return;
//     }

//     // Prepare Specification Object based on payload requirement
//     final spec = material['specification'] ?? {};
//     final cartSpec = {
//       'itemCode': variant['itemCode'],
//       'mrp': variant['mrp'],
//       'color': variant['color'],
//       'image': variant['image'],
//       'hsn': spec['HSN'],
//       'brand': spec['brand'],
//       'description': spec['description'],
//       'styleType': spec['styleType'],
//       'type': spec['type'],
//       'materialType': spec['materialType'],
//       'category': spec['category'],
//       'subcategory': spec['subcategory'] ?? "",
//       'model': spec['model'] ?? ""
//     };

//     // Optimistic UI update could happen here
//     final res = await MaterialInventoryCartService.addToCart(
//       organizationId: widget.organizationId,
//       projectId: _selectedProjectId!,
//       productId: material['_id'],
//       quantity: 1, // Default add 1
//       specification: cartSpec,
//     );

//     if (res.success) {
//       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Item added to cart")));
//       _refreshCartStatus(); // Refresh badge
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message)));
//     }
//   }

//   void _openCart() async {
//     await Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => InventoryCartPage(
//           organizationId: widget.organizationId,
//           initialProjectId: _selectedProjectId,
//         ),
//       ),
//     );
//     // Refresh when returning (in case items deleted/qty changed)
//     _refreshCartStatus();
//   }

//   void _onSearchChanged(String query) {
//     if (_debounce?.isActive ?? false) _debounce!.cancel();
//     _debounce = Timer(const Duration(milliseconds: 500), () {
//       _loadMaterials();
//     });
//   }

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
//           )
//         ],
//       ),
//       body: Column(
//         children: [
//           // 1. PROJECT & CART BAR
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//             color: Colors.white,
//             child: Row(
//               children: [
//                 Expanded(
//                   child: Container(
//                     height: 40,
//                     padding: const EdgeInsets.symmetric(horizontal: 12),
//                     decoration: BoxDecoration(
//                       border: Border.all(color: Colors.grey.shade300),
//                       borderRadius: BorderRadius.circular(4),
//                     ),
//                     child: DropdownButtonHideUnderline(
//                       child: DropdownButton<String>(
//                         value: _selectedProjectId,
//                         hint: const Text("Select Project"),
//                         isExpanded: true,
//                         items: _projects.map((p) => DropdownMenuItem<String>(
//                           value: p['_id'] ?? p['id'],
//                           child: Text(p['projectName'] ?? p['name'] ?? 'Unknown', overflow: TextOverflow.ellipsis),
//                         )).toList(),
//                         onChanged: (v) {
//                           setState(() => _selectedProjectId = v);
//                           _refreshCartStatus(); // Reload cart for new project
//                         },
//                       ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 ElevatedButton.icon(
//                   onPressed: _openCart,
//                   style: ElevatedButton.styleFrom(
//                       backgroundColor: const Color(0xFF2563EB),
//                       foregroundColor: Colors.white,
//                       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12)
//                   ),
//                   icon: Badge(
//                     label: Text("$_cartCount"),
//                     isLabelVisible: _cartCount > 0,
//                     child: const Icon(Icons.shopping_cart, size: 20),
//                   ),
//                   label: const Text("Cart"),
//                 )
//               ],
//             ),
//           ),
//           const Divider(height: 1),

//           // 2. FILTERS (Collapsible)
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
//                               const DropdownMenuItem<String>(value: null, child: Text("All Categories")),
//                               ..._categories.map((c) => DropdownMenuItem<String>(value: c, child: Text(c))),
//                             ],
//                             onChanged: (v) {
//                               setState(() => _selectedCategory = v);
//                               _loadMaterials();
//                             },
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         Expanded(
//                           child: DropdownButtonFormField<String>(
//                             value: _selectedBrand,
//                             decoration: const InputDecoration(labelText: "Brand", border: OutlineInputBorder(), isDense: true),
//                             items: [
//                               const DropdownMenuItem<String>(value: null, child: Text("All Brands")),
//                               ..._brands.map((b) => DropdownMenuItem<String>(value: b, child: Text(b))),
//                             ],
//                             onChanged: (v) {
//                               setState(() => _selectedBrand = v);
//                               _loadMaterials();
//                             },
//                           ),
//                         ),const SizedBox(width: 12),

//                       ],
//                     ),
//                     const SizedBox(height: 12),
//                     DropdownButtonFormField<String>(
//                       value: _selectedSubCategory,
//                       decoration: const InputDecoration(labelText: "Sub Category", border: OutlineInputBorder(), isDense: true),
//                       items: [
//                         const DropdownMenuItem<String>(value: null, child: Text("All Sub Categories")),
//                         ..._subCategories.map((b) => DropdownMenuItem<String>(
//                           value: b,
//                           child: Text(b, overflow: TextOverflow.ellipsis),
//                         )),
//                       ],
//                       onChanged: (v) {
//                         setState(() => _selectedSubCategory = v);
//                         _loadMaterials();
//                       },
//                     ),
//                     const SizedBox(height: 12),
//                     DropdownButtonFormField<String>(
//                       value: _selectedModel,
//                       decoration: const InputDecoration(labelText: "Models", border: OutlineInputBorder(), isDense: true),
//                       items: [
//                         const DropdownMenuItem<String>(value: null, child: Text("All Models")),
//                         ..._models.map((b) => DropdownMenuItem<String>(
//                           value: b,
//                           child: Text(b, overflow: TextOverflow.ellipsis),
//                         )),
//                       ],
//                       onChanged: (v) {
//                         setState(() => _selectedModel = v);
//                         _loadMaterials();
//                       },
//                     ),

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

//   Widget _buildMaterialCard(Map<String, dynamic> data) {
//     final spec = data['specification'] ?? {};
//     final variants = (spec['variants'] as List?) ?? [];
//     final variant = variants.isNotEmpty ? variants.first : {};
//     final imageUrl = variant['image'] ?? '';
//     final itemCode = variant['itemCode'] ?? '';
//     final isInCart = _cartItemIds.contains(itemCode);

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
//               width: 100, height: 100,
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(8),
//                 color: Colors.grey.shade100,
//                 border: Border.all(color: Colors.grey.shade200),
//               ),
//               child: imageUrl.isNotEmpty && Uri.tryParse(imageUrl) != null
//                   ? ClipRRect(
//                       borderRadius: BorderRadius.circular(8),
//                       child: Image.network(
//                         imageUrl,
//                         fit: BoxFit.contain,
//                         errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, color: Colors.grey),
//                       )
//                     )
//                   : const Icon(Icons.image, color: Colors.grey),
//             ),
//             const SizedBox(width: 16),

//             // Info
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(spec['type']?.toString().toUpperCase() ?? 'ITEM', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF2563EB))),
//                   const SizedBox(height: 4),
//                   Text("${spec['brand']} • ${spec['category']}", style: const TextStyle(fontSize: 12, color: Colors.black87)),
//                   const SizedBox(height: 4),
//                   Text("${spec['description'] ?? ''}", style: const TextStyle(fontSize: 11, color: Colors.grey)),
//                   const SizedBox(height: 8),
//                   Text("₹${variant['mrp'] ?? 0}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//                   if (variants.length > 1)
//                     Text("+${variants.length - 1} more variants", style: const TextStyle(fontSize: 11, color: Colors.green)),

//                   const SizedBox(height: 12),
//                   // Add to Cart / View
//                   Row(
//                     children: [
//                       // View Details
//                       InkWell(
//                         onTap: () {
//                           Navigator.push(context, MaterialPageRoute(builder: (_) => MaterialInventoryDetailsPage(materialId: data['_id']))).then((_) => _loadMaterials());
//                         },
//                         child: const Text("View Details", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 12)),
//                       ),
//                       const Spacer(),

//                       // Add Button
//                       if (isInCart)
//                         Container(
//                           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                           decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.green)),
//                           child: const Row(
//                             children: [

//                               Icon(Icons.check, size: 14, color: Colors.green),
//                               SizedBox(width: 4),
//                               Text("Added", style: TextStyle(fontSize: 12, color: Colors.green, fontWeight: FontWeight.bold)),
//                             ],
//                           ),
//                         )
//                       else
//                         ElevatedButton(
//                           onPressed: () => _addToCart(data, variant),
//                           style: ElevatedButton.styleFrom(
//                               backgroundColor: const Color(0xFF2563EB),
//                               foregroundColor: Colors.white,
//                               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                               minimumSize: const Size(0, 32)
//                           ),
//                           child: const Text("Add to Cart", style: TextStyle(fontSize: 12)),
//                         )
//                     ],
//                   )
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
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
import 'inventory_cart_page.dart';
import 'package:vertical_living/theme/app_colors.dart';

class MaterialInventoryPage extends StatefulWidget {
  final String organizationId;
  const MaterialInventoryPage({
    super.key,
    required this.organizationId,
    required UserRole userRole,
  });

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

  final List<String> _categories = [
    "All Categories",
    "Light",
    "Socket",
    "Switch",
    "Regulators",
  ];
  final List<String> _brands = ["All Brand", "Jaquar"];
  final List<String> _subCategories = [
    "All Subcategories",
    "Downlights",
    "COB Downlights",
    "Designer Lights",
    "Panels",
    "Battens-Tubes",
    "Magnetic Lights",
    "Retail Lights",
    "Industrial Lights",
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
    "ULTRALITE HIGHBAY (>130 Lm/W)",
  ];

  List<Map<String, dynamic>> _projects = [];
  String? _selectedProjectId;
  int _cartCount = 0;
  List<String> _cartItemIds = [];

  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _fetchProjects();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _minPriceCtrl.dispose();
    _maxPriceCtrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _fetchProjects() async {
    final res = await ApiService().getAllProjects(orgId: widget.organizationId);
    if (res.success && res.data != null) {
      setState(() {
        _projects = List<Map<String, dynamic>>.from(res.data!);
        if (_projects.isNotEmpty) {
          _selectedProjectId = _projects.first['_id'] ?? _projects.first['id'];
        }
      });
      _loadMaterials();
      _refreshCartStatus();
    } else {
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
          _cartItemIds = items
              .map((i) => i['specification']['itemCode'].toString())
              .toList();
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
          _materials = List<Map<String, dynamic>>.from(
            res.data?['materials'] ?? [],
          );
        });
      }
    } catch (e) {
      _showError('Error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _addToCart(
    Map<String, dynamic> material,
    Map<String, dynamic> variant,
  ) async {
    if (_selectedProjectId == null) {
      _showError('Please select a project first');
      return;
    }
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
      'subcategory': spec['subcategory'] ?? '',
      'model': spec['model'] ?? '',
    };

    final res = await MaterialInventoryCartService.addToCart(
      organizationId: widget.organizationId,
      projectId: _selectedProjectId!,
      productId: material['_id'],
      quantity: 1,
      specification: cartSpec,
    );

    if (res.success) {
      _showSuccess('Item added to cart');
      _refreshCartStatus();
    } else {
      _showError(res.message);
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
    _refreshCartStatus();
  }

  void _onSearchChanged(String _) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), _loadMaterials);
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
    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          // Project selector + cart button bar
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            color: Colors.white,
            child: Row(
              children: [
                // Project dropdown
                Expanded(
                  child: Container(
                    height: 42,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppColors.bgItem,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.borderColor.withOpacity(0.25),
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedProjectId,
                        hint: const Text(
                          'Select Project',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            color: AppColors.textMuted,
                          ),
                        ),
                        isExpanded: true,
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.textSecond,
                          size: 18,
                        ),
                        dropdownColor: Colors.white,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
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
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          setState(() => _selectedProjectId = v);
                          _refreshCartStatus();
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Cart button
                GestureDetector(
                  onTap: _openCart,
                  child: Container(
                    height: 42,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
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
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            const Icon(
                              Icons.shopping_cart_outlined,
                              color: Colors.white,
                              size: 20,
                            ),
                            if (_cartCount > 0)
                              Positioned(
                                right: -6,
                                top: -6,
                                child: Container(
                                  width: 16,
                                  height: 16,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFEF4444),
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '$_cartCount',
                                    style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Cart',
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
              ],
            ),
          ),

          Container(height: 1, color: const Color(0xFFEEEEEE)),

          // Filters panel (collapsible)
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            height: _showFilters ? 320 : 0,
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Search
                    TextField(
                      controller: _searchCtrl,
                      onChanged: _onSearchChanged,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        color: AppColors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search by brand, category...',
                        hintStyle: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          color: AppColors.textMuted,
                        ),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: AppColors.accentBlue,
                          size: 18,
                        ),
                        filled: true,
                        fillColor: AppColors.bgItem,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(
                            color: AppColors.borderColor.withOpacity(0.2),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(
                            color: AppColors.accentBlue.withOpacity(0.4),
                          ),
                        ),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Category + Brand row
                    Row(
                      children: [
                        Expanded(
                          child: _filterDropdown<String>(
                            label: 'Category',
                            value: _selectedCategory,
                            items: [
                              const DropdownMenuItem<String>(
                                value: null,
                                child: Text('All Categories'),
                              ),
                              ..._categories.map(
                                (c) => DropdownMenuItem<String>(
                                  value: c,
                                  child: Text(c),
                                ),
                              ),
                            ],
                            onChanged: (v) {
                              setState(() => _selectedCategory = v);
                              _loadMaterials();
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _filterDropdown<String>(
                            label: 'Brand',
                            value: _selectedBrand,
                            items: [
                              const DropdownMenuItem<String>(
                                value: null,
                                child: Text('All Brands'),
                              ),
                              ..._brands.map(
                                (b) => DropdownMenuItem<String>(
                                  value: b,
                                  child: Text(b),
                                ),
                              ),
                            ],
                            onChanged: (v) {
                              setState(() => _selectedBrand = v);
                              _loadMaterials();
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Sub Category
                    _filterDropdown<String>(
                      label: 'Sub Category',
                      value: _selectedSubCategory,
                      items: [
                        const DropdownMenuItem<String>(
                          value: null,
                          child: Text('All Sub Categories'),
                        ),
                        ..._subCategories.map(
                          (b) => DropdownMenuItem<String>(
                            value: b,
                            child: Text(b, overflow: TextOverflow.ellipsis),
                          ),
                        ),
                      ],
                      onChanged: (v) {
                        setState(() => _selectedSubCategory = v);
                        _loadMaterials();
                      },
                    ),
                    const SizedBox(height: 10),

                    // Price range
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _minPriceCtrl,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              color: AppColors.textPrimary,
                            ),
                            decoration: _filterInputDec('Min ₹'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _maxPriceCtrl,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              color: AppColors.textPrimary,
                            ),
                            decoration: _filterInputDec('Max ₹'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Apply button
                    GestureDetector(
                      onTap: _loadMaterials,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          gradient: AppColors.gradient,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          'Apply Filters',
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
            ),
          ),

          if (_showFilters)
            Container(height: 1, color: const Color(0xFFEEEEEE)),

          // Results
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.accentBlue,
                    ),
                  )
                : _materials.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ShaderMask(
                          shaderCallback: (b) =>
                              AppColors.gradient.createShader(b),
                          child: const Icon(
                            Icons.inventory_2_outlined,
                            size: 52,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'No items found',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Try adjusting your filters',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                    itemCount: _materials.length,
                    itemBuilder: (_, i) => _buildMaterialCard(_materials[i]),
                  ),
          ),
        ],
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      titleSpacing: 0,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios_new_rounded,
          color: AppColors.textSecond,
          size: 20,
        ),
        onPressed: () => Navigator.pop(context),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Material Inventory',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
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
                  'Browse & order materials',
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
      actions: [
        IconButton(
          icon: Icon(
            _showFilters ? Icons.filter_list_off : Icons.filter_list,
            color: _showFilters ? AppColors.accentBlue : AppColors.textSecond,
          ),
          onPressed: () => setState(() => _showFilters = !_showFilters),
          tooltip: _showFilters ? 'Hide Filters' : 'Show Filters',
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: const Color(0xFFEEEEEE)),
      ),
    );
  }

  Widget _buildMaterialCard(Map<String, dynamic> data) {
    final spec = data['specification'] ?? {};
    final variants = (spec['variants'] as List?) ?? [];
    final variant = variants.isNotEmpty ? variants.first : {};
    final imageUrl = variant['image']?.toString() ?? '';
    final itemCode = variant['itemCode']?.toString() ?? '';
    final isInCart = _cartItemIds.contains(itemCode);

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
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: AppColors.bgItem,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.borderColor.withOpacity(0.2),
                ),
              ),
              child: imageUrl.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        imageUrl,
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

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Type as gradient label
                  ShaderMask(
                    shaderCallback: (b) => AppColors.gradient.createShader(b),
                    child: Text(
                      (spec['type']?.toString().toUpperCase() ?? 'ITEM'),
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${spec['brand'] ?? ''} • ${spec['category'] ?? ''}',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      color: AppColors.textSecond,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if ((spec['description'] ?? '').toString().isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      spec['description'].toString(),
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    '₹${variant['mrp'] ?? 0}',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (variants.length > 1)
                    Text(
                      '+${variants.length - 1} more variant${variants.length == 2 ? '' : 's'}',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 11,
                        color: Color(0xFF10B981),
                      ),
                    ),
                  const SizedBox(height: 10),

                  // Actions row
                  Row(
                    children: [
                      // View Details
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => MaterialInventoryDetailsPage(
                                materialId: data['_id'],
                              ),
                            ),
                          ).then((_) => _loadMaterials());
                        },
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ShaderMask(
                              shaderCallback: (b) =>
                                  AppColors.gradient.createShader(b),
                              child: const Icon(
                                Icons.visibility_outlined,
                                size: 14,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 4),
                            ShaderMask(
                              shaderCallback: (b) =>
                                  AppColors.gradient.createShader(b),
                              child: const Text(
                                'View',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),

                      // Cart button
                      if (isInCart)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFF10B981).withOpacity(0.4),
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.check,
                                size: 13,
                                color: Color(0xFF10B981),
                              ),
                              SizedBox(width: 4),
                              Text(
                                'In Cart',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF10B981),
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        GestureDetector(
                          onTap: () => _addToCart(data, variant),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              gradient: AppColors.gradient,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.accentBlue.withOpacity(0.25),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.add_shopping_cart,
                                  size: 13,
                                  color: Colors.white,
                                ),
                                SizedBox(width: 5),
                                Text(
                                  'Add',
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
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterDropdown<T>({
    required String label,
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10),
    decoration: BoxDecoration(
      color: AppColors.bgItem,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<T>(
        value: value,
        isExpanded: true,
        hint: Text(
          label,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            color: AppColors.textMuted,
          ),
        ),
        icon: const Icon(
          Icons.keyboard_arrow_down_rounded,
          color: AppColors.textSecond,
          size: 16,
        ),
        dropdownColor: Colors.white,
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 12,
          color: AppColors.textPrimary,
        ),
        items: items,
        onChanged: onChanged,
      ),
    ),
  );

  InputDecoration _filterInputDec(String label) => InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(
      fontFamily: 'Poppins',
      fontSize: 12,
      color: AppColors.textMuted,
    ),
    filled: true,
    fillColor: AppColors.bgItem,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.accentBlue.withOpacity(0.4)),
    ),
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
  );
}
