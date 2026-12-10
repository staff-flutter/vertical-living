// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:vertical_living/services/design/Modular_units_apis.dart';
// import 'package:vertical_living/views/project/payment_page.dart';
// import 'package:vertical_living/models/project.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/utils/stage_completion_helper.dart';
// import 'package:vertical_living/widgets/back_button_widget.dart';

// import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
// import 'create_modular_page.dart';

// class ModularUnitsPage extends StatefulWidget {
//   final Project project;
//   final Organization organization;
//   final UserRole userRole;

//   const ModularUnitsPage({
//     Key? key,
//     required this.project,
//     required this.organization,
//     required this.userRole,
//   }) : super(key: key);

//   @override
//   State<ModularUnitsPage> createState() => _ModularUnitsPageState();
// }

// class _ModularUnitsPageState extends State<ModularUnitsPage> {
//   /// current list for this page – from either getUnits (unfiltered)
//   /// or getAllUnits (filtered)
//   late List<Map<String, dynamic>> _units = [];

//   bool _isLoading = true;
//   String? _error;

//   // sort/filter state
//   final List<String> _sortByOptions = ['Created Date', 'Amount'];
//   String _selectedSortBy = 'Created Date';

//   final List<String> _sortOrderOptions = ['Descending', 'Ascending'];
//   String _selectedSortOrder = 'Descending';

//   final TextEditingController _searchController = TextEditingController();
//   final TextEditingController _categoryController = TextEditingController();
//   final TextEditingController _minController = TextEditingController();
//   final TextEditingController _maxController = TextEditingController();

//   bool _filtersExpanded = false;
//   bool _filtersApplied = false;

//   int? _maxPriceFilter;
//   int _page = 1;
//   final int _limit = 20;

//   @override
//   void initState() {
//     super.initState();
//     _loadUnits(); // default, unfiltered selection
//   }

//   @override
//   void dispose() {
//     _searchController.dispose();
//     _categoryController.dispose();
//     _minController.dispose();
//     _maxController.dispose();
//     super.dispose();
//   }

//   // ---------------------- API LOADERS ----------------------

//   Future<void> _loadUnits() async {
//     setState(() {
//       _isLoading = true;
//       _error = null;
//     });

//     // Use getAllUnits to show all available units, then merge with cart data
//     final allUnitsResponse = await ModularUnitsApiService.getAllUnits(
//       organizationId: widget.organization.id,
//       page: 1,
//       limit: 100, // Get more units for default view
//       sortBy: 'createdAt',
//       sortOrder: 'desc',
//     );

//     final cartResponse = await ModularUnitsApiService.getUnits(
//       widget.project.id,
//     );

//     if (allUnitsResponse.success && allUnitsResponse.data != null) {
//       final allUnits = List<Map<String, dynamic>>.from(
//         allUnitsResponse.data!['units'] ?? [],
//       );

//       // Merge cart quantities with all units
//       if (cartResponse.success && cartResponse.data != null) {
//         final cartUnits = List<Map<String, dynamic>>.from(
//           cartResponse.data!['selectedUnits'] ?? [],
//         );
//         final cartMap = {for (var unit in cartUnits) unit['_id']: unit};

//         for (var unit in allUnits) {
//           final cartUnit = cartMap[unit['_id']];
//           unit['quantity'] = cartUnit?['quantity'] ?? 0;
//           unit['singleUnitCost'] = cartUnit?['singleUnitCost'] ?? 0;
//         }
//       } else {
//         // Set default quantities to 0
//         for (var unit in allUnits) {
//           unit['quantity'] = 0;
//           unit['singleUnitCost'] = 0;
//         }
//       }

//       setState(() {
//         _units = allUnits;
//         _isLoading = false;
//       });
//     } else {
//       setState(() {
//         _error = allUnitsResponse.message ?? 'Failed to load units';
//         _isLoading = false;
//       });
//     }
//   }

//   Future<void> _loadFilteredUnits() async {
//     setState(() {
//       _isLoading = true;
//       _error = null;
//     });

//     final sortByField = _selectedSortBy == 'Amount'
//         ? 'fabricationCost'
//         : 'createdAt'; // map labels to field names
//     final sortOrderValue = _selectedSortOrder == 'Descending' ? 'desc' : 'asc';

//     final allUnitsResponse = await ModularUnitsApiService.getAllUnits(
//       organizationId: widget.organization.id,
//       page: _page,
//       limit: _limit,
//       maxPrice: _maxPriceFilter,
//       sortBy: sortByField,
//       sortOrder: sortOrderValue,
//     );

//     final cartResponse = await ModularUnitsApiService.getUnits(
//       widget.project.id,
//     );

//     if (allUnitsResponse.success && allUnitsResponse.data != null) {
//       final allUnits = List<Map<String, dynamic>>.from(
//         allUnitsResponse.data!['units'] ?? [],
//       );

//       // Merge cart quantities with filtered units
//       if (cartResponse.success && cartResponse.data != null) {
//         final cartUnits = List<Map<String, dynamic>>.from(
//           cartResponse.data!['selectedUnits'] ?? [],
//         );
//         final cartMap = {for (var unit in cartUnits) unit['_id']: unit};

//         for (var unit in allUnits) {
//           final cartUnit = cartMap[unit['_id']];
//           unit['quantity'] = cartUnit?['quantity'] ?? 0;
//           unit['singleUnitCost'] = cartUnit?['singleUnitCost'] ?? 0;
//         }
//       } else {
//         // Set default quantities to 0
//         for (var unit in allUnits) {
//           unit['quantity'] = 0;
//           unit['singleUnitCost'] = 0;
//         }
//       }

//       setState(() {
//         _units = allUnits;
//         _isLoading = false;
//       });
//     } else {
//       setState(() {
//         _error = allUnitsResponse.message ?? 'Failed to load units';
//         _isLoading = false;
//       });
//     }
//   }

//   // ---------------------- FILTER ACTIONS ----------------------

//   void _applyFilter() {
//     setState(() {
//       _filtersApplied = true;
//       _page = 1;
//       _maxPriceFilter = _maxController.text.isNotEmpty
//           ? int.tryParse(_maxController.text)
//           : null;
//     });
//     _loadFilteredUnits();
//   }

//   void _resetFilters() {
//     setState(() {
//       _filtersApplied = false;
//       _page = 1;
//       _selectedSortBy = 'Created Date';
//       _selectedSortOrder = 'Descending';
//       _searchController.clear();
//       _categoryController.clear();
//       _minController.clear();
//       _maxController.clear();
//       _maxPriceFilter = null;
//     });
//     _loadUnits();
//   }

//   // ---------------------- OTHER ACTIONS ----------------------

//   Future<void> _deleteUnit(String unitId) async {
//     final res = await ModularUnitsApiService.deleteUnit(
//       projectId: widget.project.id,
//       unitId: unitId,
//     );
//     if (!res.success) {
//       ToastHelper.showError(res.message ?? 'Failed to delete unit');
//       return;
//     }
//     ToastHelper.showSuccess('Unit deleted');
//     _filtersApplied ? _loadFilteredUnits() : _loadUnits();
//   }

//   Future<void> _openCart() async {
//     final res = await ModularUnitsApiService.getUnits(widget.project.id);
//     if (!res.success || res.data == null) {
//       ToastHelper.showError(res.message ?? 'Failed to fetch selected units');
//       return;
//     }
//     final data = res.data!['data'] ?? res.data!; // handle both wrapping styles

//     if (!mounted) return;
//     await Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => SelectedUnitsPage(
//           project: widget.project,
//           organization: widget.organization,
//           userRole: widget.userRole,
//           orderData: data as Map<String, dynamic>,
//           onCartUpdated: () {
//             _filtersApplied ? _loadFilteredUnits() : _loadUnits();
//           },
//         ),
//       ),
//     );
//   }

//   Future<void> _openCreateProductPage() async {
//     final created = await Navigator.push<bool>(
//       context,
//       MaterialPageRoute(
//         builder: (_) =>
//             CreateModularProductPage(organizationId: widget.organization.id),
//       ),
//     );
//     if (created == true) {
//       _filtersApplied ? _loadFilteredUnits() : _loadUnits();
//     }
//   }

//   // ---------------------- UI ----------------------

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);

//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       backgroundColor: const Color(0xFFF5F7FA),
//       appBar: AppBar(
//         backgroundColor: Colors.white,
//         elevation: 1,

//         automaticallyImplyLeading: false, // ✅ removes back button
//         leading: Builder(
//           builder: (context) => IconButton(
//             icon: const Icon(Icons.menu, color: Colors.black),
//             onPressed: () => Scaffold.of(context).openDrawer(),
//           ),
//         ),
//         title: Row(
//           children: [
//             Icon(
//               Icons.grid_view_rounded, // ✅ modular-like icon
//               color: const Color(0xFF2563EB),
//               size: 22,
//             ),
//             const SizedBox(width: 8),
//             Text(
//               'Modular Units',
//               style: TextStyle(
//                 fontSize: responsive.getFontSize(18),
//                 fontWeight: FontWeight.w700,
//                 color: const Color(0xFF1F2937),
//               ),
//             ),
//           ],
//         ),

//         actions: [
//           Stack(
//             children: [
//               IconButton(
//                 icon: const Icon(Icons.shopping_cart_outlined),
//                 onPressed: _openCart,
//               ),
//               if (_units.where((u) => (u['quantity'] ?? 0) > 0).isNotEmpty)
//                 Positioned(
//                   right: 8,
//                   top: 8,
//                   child: Container(
//                     padding: const EdgeInsets.all(2),
//                     decoration: BoxDecoration(
//                       color: Colors.red,
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     child: Text(
//                       '${_units.where((u) => (u['quantity'] ?? 0) > 0).length}',
//                       style: const TextStyle(color: Colors.white, fontSize: 12),
//                     ),
//                   ),
//                 ),
//             ],
//           ),
//         ],
//       ),

//       drawer: ProjectDetailPageDrawer(
//         project: widget.project,
//         organization: widget.organization,
//         userRole: widget.userRole,
//       ),
//       body: SafeArea(
//         child: Padding(
//           padding: EdgeInsets.all(responsive.getSpacing(16)),
//           child: ListView(
//             children: [
//               // FILTERS CARD
//               Container(
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(12),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.05),
//                       blurRadius: 4,
//                       offset: const Offset(0, 2),
//                     ),
//                   ],
//                 ),
//                 child: ExpansionTile(
//                   initiallyExpanded: _filtersExpanded,
//                   onExpansionChanged: (v) =>
//                       setState(() => _filtersExpanded = v),
//                   tilePadding: EdgeInsets.symmetric(
//                     horizontal: responsive.getSpacing(20),
//                     vertical: responsive.getSpacing(8),
//                   ),
//                   title: const Text(
//                     'Filters',
//                     style: TextStyle(
//                       fontWeight: FontWeight.w600,
//                       color: Color(0xFF111827),
//                     ),
//                   ),
//                   children: [
//                     Padding(
//                       padding: EdgeInsets.all(responsive.getSpacing(20)),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           const Text('Search'),
//                           const SizedBox(height: 6),
//                           TextFormField(
//                             controller: _searchController,
//                             decoration: const InputDecoration(
//                               hintText: 'Name, Serial no...',
//                               border: OutlineInputBorder(),
//                               isDense: true,
//                             ),
//                           ),
//                           const SizedBox(height: 12),
//                           const Text('Category'),
//                           const SizedBox(height: 6),
//                           TextFormField(
//                             controller: _categoryController,
//                             decoration: const InputDecoration(
//                               hintText: 'Wardrobe, Cabinet...',
//                               border: OutlineInputBorder(),
//                               isDense: true,
//                             ),
//                           ),
//                           const SizedBox(height: 12),
//                           const Text('Amount Range'),
//                           const SizedBox(height: 8),
//                           Row(
//                             children: [
//                               Expanded(
//                                 child: TextFormField(
//                                   controller: _minController,
//                                   keyboardType: TextInputType.number,
//                                   decoration: const InputDecoration(
//                                     prefixText: '₹',
//                                     hintText: 'Min',
//                                     border: OutlineInputBorder(),
//                                     isDense: true,
//                                   ),
//                                 ),
//                               ),
//                               const SizedBox(width: 8),
//                               Expanded(
//                                 child: TextFormField(
//                                   controller: _maxController,
//                                   keyboardType: TextInputType.number,
//                                   decoration: const InputDecoration(
//                                     prefixText: '₹',
//                                     hintText: 'Max',
//                                     border: OutlineInputBorder(),
//                                     isDense: true,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 12),
//                           const Text('Sort By'),
//                           const SizedBox(height: 6),
//                           DropdownButtonFormField<String>(
//                             value: _selectedSortBy,
//                             items: _sortByOptions
//                                 .map(
//                                   (s) => DropdownMenuItem(
//                                     value: s,
//                                     child: Text(s),
//                                   ),
//                                 )
//                                 .toList(),
//                             onChanged: (v) {
//                               setState(() {
//                                 _selectedSortBy = v ?? _sortByOptions.first;
//                               });
//                             },
//                             decoration: const InputDecoration(
//                               border: OutlineInputBorder(),
//                               isDense: true,
//                             ),
//                           ),
//                           const SizedBox(height: 12),
//                           const Text('Sort Order'),
//                           const SizedBox(height: 6),
//                           DropdownButtonFormField<String>(
//                             value: _selectedSortOrder,
//                             items: _sortOrderOptions
//                                 .map(
//                                   (o) => DropdownMenuItem(
//                                     value: o,
//                                     child: Text(o),
//                                   ),
//                                 )
//                                 .toList(),
//                             onChanged: (v) {
//                               setState(() {
//                                 _selectedSortOrder =
//                                     v ?? _sortOrderOptions.first;
//                               });
//                             },
//                             decoration: const InputDecoration(
//                               border: OutlineInputBorder(),
//                               isDense: true,
//                             ),
//                           ),
//                           const SizedBox(height: 20),
//                           Row(
//                             children: [
//                               Expanded(
//                                 child: OutlinedButton(
//                                   onPressed: _resetFilters,
//                                   child: const Text('Reset'),
//                                 ),
//                               ),
//                               const SizedBox(width: 12),
//                               Expanded(
//                                 child: ElevatedButton(
//                                   onPressed: _applyFilter,
//                                   child: const Text('Apply'),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),

//               SizedBox(height: responsive.getSpacing(16)),

//               // Optional "Add Product" button row when filters applied
//               if (_filtersApplied && _units.isNotEmpty)
//                 Align(
//                   alignment: Alignment.centerRight,
//                   child: ElevatedButton.icon(
//                     onPressed: _openCreateProductPage,
//                     icon: const Icon(Icons.add),
//                     label: const Text('Add Product'),
//                   ),
//                 ),

//               if (_filtersApplied && _units.isNotEmpty)
//                 SizedBox(height: responsive.getSpacing(12)),

//               // UNITS LIST
//               _isLoading
//                   ? const Center(child: CircularProgressIndicator())
//                   : _error != null
//                   ? Center(
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           const Icon(
//                             Icons.error_outline,
//                             size: 48,
//                             color: Colors.red,
//                           ),
//                           const SizedBox(height: 16),
//                           Text('Error: $_error'),
//                           const SizedBox(height: 16),
//                           ElevatedButton(
//                             onPressed: _filtersApplied
//                                 ? _loadFilteredUnits
//                                 : _loadUnits,
//                             child: const Text('Retry'),
//                           ),
//                         ],
//                       ),
//                     )
//                   : _units.isEmpty
//                   ? _buildEmptyState()
//                   : ListView.builder(
//                       shrinkWrap: true, // ✅ ADD THIS
//                       physics: NeverScrollableScrollPhysics(),
//                       itemCount: _units.length,
//                       itemBuilder: (context, index) {
//                         final unit = _units[index];
//                         final dimension = unit['dimention'] ?? {};
//                         final images = (unit['productImages'] ?? []) as List;
//                         final imageUrl = images.isNotEmpty
//                             ? images[0]['url'] as String?
//                             : null;
//                         final attrs = (unit['attributes'] ?? []) as List;
//                         final int quantity = (unit['quantity'] ?? 0) as int;
//                         final num fabricCost = unit['fabricationCost'] ?? 0;
//                         final num total = unit['singleUnitCost'] ?? fabricCost;

//                         return Card(
//                           margin: EdgeInsets.only(
//                             bottom: responsive.getSpacing(12),
//                           ),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(16),
//                           ),
//                           clipBehavior: Clip.antiAlias,
//                           child: Stack(
//                             children: [
//                               Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Stack(
//                                     children: [
//                                       imageUrl != null && imageUrl.isNotEmpty
//                                           ? Image.network(
//                                               imageUrl,
//                                               height: 150,
//                                               width: double.infinity,
//                                               fit: BoxFit.cover,
//                                               errorBuilder:
//                                                   (context, error, stackTrace) {
//                                                     return Container(
//                                                       height: 150,
//                                                       width: double.infinity,
//                                                       color: Colors.grey[200],
//                                                       child: const Icon(
//                                                         Icons
//                                                             .image_not_supported,
//                                                         size: 50,
//                                                         color: Colors.grey,
//                                                       ),
//                                                     );
//                                                   },
//                                             )
//                                           : Container(
//                                               height: 150,
//                                               width: double.infinity,
//                                               color: Colors.grey[200],
//                                               child: const Icon(
//                                                 Icons.image,
//                                                 size: 50,
//                                                 color: Colors.grey,
//                                               ),
//                                             ),
//                                       Positioned(
//                                         top: 8,
//                                         right: 8,
//                                         child: Container(
//                                           padding: const EdgeInsets.symmetric(
//                                             horizontal: 10,
//                                             vertical: 4,
//                                           ),
//                                           decoration: BoxDecoration(
//                                             color: Colors.white.withOpacity(
//                                               0.9,
//                                             ),
//                                             borderRadius: BorderRadius.circular(
//                                               20,
//                                             ),
//                                           ),
//                                           child: Text(
//                                             unit['category'] ?? 'Category',
//                                             style: const TextStyle(
//                                               fontWeight: FontWeight.w600,
//                                             ),
//                                           ),
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                   Padding(
//                                     padding: const EdgeInsets.all(12),
//                                     child: Column(
//                                       crossAxisAlignment:
//                                           CrossAxisAlignment.start,
//                                       children: [
//                                         Text(
//                                           unit['productName'] ?? 'Unknown Unit',
//                                           style: const TextStyle(
//                                             fontSize: 16,
//                                             fontWeight: FontWeight.w700,
//                                           ),
//                                         ),
//                                         const SizedBox(height: 4),
//                                         Text(
//                                           '# ${unit['serialNo'] ?? 'N/A'}',
//                                           style: const TextStyle(
//                                             fontSize: 12,
//                                             color: Colors.grey,
//                                           ),
//                                         ),
//                                         const SizedBox(height: 6),
//                                         Text(
//                                           'H: ${dimension['height'] ?? '-'}   '
//                                           'W: ${dimension['width'] ?? '-'}   '
//                                           'D: ${dimension['depth'] ?? '-'} mm',
//                                           style: const TextStyle(fontSize: 12),
//                                         ),
//                                         const SizedBox(height: 6),
//                                         Wrap(
//                                           spacing: 6,
//                                           runSpacing: -4,
//                                           children: attrs
//                                               .map(
//                                                 (a) => Chip(
//                                                   label: Text(
//                                                     a.toString(),
//                                                     style: const TextStyle(
//                                                       fontSize: 11,
//                                                     ),
//                                                   ),
//                                                   padding:
//                                                       const EdgeInsets.symmetric(
//                                                         horizontal: 4,
//                                                       ),
//                                                   visualDensity:
//                                                       VisualDensity.compact,
//                                                 ),
//                                               )
//                                               .toList(),
//                                         ),
//                                         const SizedBox(height: 8),
//                                         Text(
//                                           '₹$fabricCost',
//                                           style: const TextStyle(
//                                             fontSize: 20,
//                                             fontWeight: FontWeight.w700,
//                                             color: Colors.green,
//                                           ),
//                                         ),
//                                         const SizedBox(height: 8),
//                                         Row(
//                                           mainAxisAlignment:
//                                               MainAxisAlignment.spaceBetween,
//                                           children: [
//                                             Row(
//                                               children: [
//                                                 IconButton(
//                                                   icon: const Icon(
//                                                     Icons.remove_circle_outline,
//                                                   ),
//                                                   onPressed: quantity > 0
//                                                       ? () async {
//                                                           final newQuantity =
//                                                               quantity - 1;
//                                                           final res =
//                                                               await ModularUnitsApiService.addUnit(
//                                                                 projectId:
//                                                                     widget
//                                                                         .project
//                                                                         .id,
//                                                                 product: unit,
//                                                                 quantity:
//                                                                     newQuantity,
//                                                                 singleUnitCost:
//                                                                     (unit['fabricationCost'] ??
//                                                                         0) *
//                                                                     newQuantity,
//                                                               );
//                                                           if (res.success) {
//                                                             ToastHelper.showSuccess(
//                                                               newQuantity > 0
//                                                                   ? 'Updated cart'
//                                                                   : 'Removed from cart',
//                                                             );
//                                                             // Reload units to update cart count
//                                                             _filtersApplied
//                                                                 ? _loadFilteredUnits()
//                                                                 : _loadUnits();
//                                                           } else {
//                                                             ToastHelper.showError(
//                                                               res.message ??
//                                                                   'Failed to update cart',
//                                                             );
//                                                           }
//                                                         }
//                                                       : null,
//                                                 ),
//                                                 Text(quantity.toString()),
//                                                 IconButton(
//                                                   icon: const Icon(
//                                                     Icons.add_circle_outline,
//                                                   ),
//                                                   onPressed: () async {
//                                                     final newQuantity =
//                                                         quantity + 1;
//                                                     final res =
//                                                         await ModularUnitsApiService.addUnit(
//                                                           projectId:
//                                                               widget.project.id,
//                                                           product: unit,
//                                                           quantity: newQuantity,
//                                                           singleUnitCost:
//                                                               (unit['fabricationCost'] ??
//                                                                   0) *
//                                                               newQuantity,
//                                                         );
//                                                     if (res.success) {
//                                                       ToastHelper.showSuccess(
//                                                         'Added to cart',
//                                                       );
//                                                       // Reload units to update cart count
//                                                       _filtersApplied
//                                                           ? _loadFilteredUnits()
//                                                           : _loadUnits();
//                                                     } else {
//                                                       ToastHelper.showError(
//                                                         res.message ??
//                                                             'Failed to add to cart',
//                                                       );
//                                                     }
//                                                   },
//                                                 ),
//                                               ],
//                                             ),
//                                             Column(
//                                               crossAxisAlignment:
//                                                   CrossAxisAlignment.end,
//                                               children: [
//                                                 Text(
//                                                   'Total: ₹$total',
//                                                   style: const TextStyle(
//                                                     fontWeight: FontWeight.w600,
//                                                   ),
//                                                 ),
//                                                 const SizedBox(height: 4),
//                                                 ElevatedButton.icon(
//                                                   onPressed: _openCart,
//                                                   icon: const Icon(
//                                                     Icons
//                                                         .shopping_cart_outlined,
//                                                   ),
//                                                   label: quantity > 0
//                                                       ? Text('Cart ($quantity)')
//                                                       : const Text('Cart'),
//                                                   style:
//                                                       ElevatedButton.styleFrom(
//                                                         backgroundColor:
//                                                             quantity > 0
//                                                             ? Colors.green
//                                                             : null,
//                                                       ),
//                                                 ),
//                                               ],
//                                             ),
//                                           ],
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                               // if (_filtersApplied)
//                               //   Positioned(
//                               //     top: 8,
//                               //     right: 8,
//                               //     child: IconButton(
//                               //       icon: const Icon(
//                               //         Icons.delete_outline,
//                               //         color: Colors.red,
//                               //       ),
//                               //       tooltip: 'Delete unit',
//                               //       onPressed: () => _deleteUnit(
//                               //         unit['_id'] as String,
//                               //       ),
//                               //     ),
//                               //   ),
//                             ],
//                           ),
//                         );
//                       },
//                     ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildEmptyState() {
//     if (_filtersApplied) {
//       return Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             const Icon(
//               Icons.inventory_2_outlined,
//               size: 48,
//               color: Colors.grey,
//             ),
//             const SizedBox(height: 16),
//             const Text('No products match current filters'),
//             const SizedBox(height: 16),
//             ElevatedButton.icon(
//               onPressed: _openCreateProductPage,
//               icon: const Icon(Icons.add),
//               label: const Text('Add Product'),
//             ),
//           ],
//         ),
//       );
//     }

//     return const Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(Icons.inventory_2_outlined, size: 48, color: Colors.grey),
//           SizedBox(height: 16),
//           Text('No modular units found'),
//         ],
//       ),
//     );
//   }
// }

// class SelectedUnitsPage extends StatefulWidget {
//   final Project project;
//   final Organization organization;
//   final UserRole userRole;
//   final Map<String, dynamic> orderData; // this is response.data from API
//   final VoidCallback? onCartUpdated;

//   const SelectedUnitsPage({
//     super.key,
//     required this.project,
//     required this.organization,
//     required this.userRole,
//     required this.orderData,
//     this.onCartUpdated,
//   });

//   @override
//   State<SelectedUnitsPage> createState() => _SelectedUnitsPageState();
// }

// class _SelectedUnitsPageState extends State<SelectedUnitsPage> {
//   late List<Map<String, dynamic>> _selectedUnits;
//   late List<Map<String, dynamic>> _pdfList;
//   late num _totalCost;

//   int get totalUnits => _selectedUnits.length;
//   int get totalQuantity => _selectedUnits.fold<int>(
//     0,
//     (sum, u) => sum + (u['quantity'] ?? 0) as int,
//   );

//   @override
//   void initState() {
//     super.initState();
//     final data = widget.orderData;
//     _selectedUnits = List<Map<String, dynamic>>.from(
//       data['selectedUnits'] ?? [],
//     );
//     _pdfList = List<Map<String, dynamic>>.from(data['pdfList'] ?? []);
//     _totalCost = data['totalCost'] ?? 0;
//   }

//   // Future<void> _generatePdf() async {
//   //   final res = await ModularUnitsApiService.generatePdf(widget.project.id);
//   //   if (!res.success) {
//   //     ToastHelper.showError(res.message ?? 'Failed to generate PDF');
//   //     return;
//   //   }
//   //   ToastHelper.showSuccess('PDF generated successfully');
//   //   // Refresh data to get new PDF
//   //   final updatedRes = await ModularUnitsApiService.getUnits(widget.project.id);
//   //   if (updatedRes.success && updatedRes.data != null) {
//   //     setState(() {
//   //       _pdfList = List<Map<String, dynamic>>.from(
//   //         updatedRes.data!['pdfList'] ?? [],
//   //       );
//   //     });
//   //   }
//   // }
//   Future<void> _generatePdf() async {
//     print("STEP 1: clicked generate");

//     if (_selectedUnits.isEmpty) {
//       print("❌ Cart empty");
//       ToastHelper.showError('Cart is empty');
//       return;
//     }

//     final res = await ModularUnitsApiService.generatePdf(widget.project.id);

//     print("API SUCCESS: ${res.success}");
//     print("API MESSAGE: ${res.message}");
//     print("API DATA: ${res.data}");

//     if (!res.success) {
//       ToastHelper.showError(res.message ?? 'Failed to generate PDF');
//       return;
//     }

//     print("✅ PDF GENERATED");

//     final updatedRes = await ModularUnitsApiService.getUnits(widget.project.id);

//     print("UPDATED DATA: ${updatedRes.data}");

//     if (updatedRes.success && updatedRes.data != null) {
//       setState(() {
//         _pdfList = List<Map<String, dynamic>>.from(
//           updatedRes.data!['pdfList'] ?? [],
//         );
//       });
//     }
//   }

//   Future<void> _openUrl(String url) async {
//     final uri = Uri.parse(url);
//     if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
//       ToastHelper.showError('Unable to open PDF');
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);

//     return SafeArea(
//       child: LayoutBuilder(
//         builder: (context, constraints) {
//           final isWide = constraints.maxWidth >= 900;

//           return Scaffold(
//             backgroundColor: const Color(0xFFF5F7FA),
//             appBar: AppBar(
//               backgroundColor: Colors.white,
//               elevation: 1,
//               leading: IconButton(
//                 icon: const Icon(Icons.arrow_back),
//                 onPressed: () => Navigator.pop(context),
//               ),
//               title: const Text(
//                 'Selected Units',
//                 style: TextStyle(
//                   fontSize: 20, // 🔽 reduced size
//                   fontWeight: FontWeight.bold, // 🔥 bold
//                 ),
//               ),
//               actions: [
//                 // Padding(
//                 //   padding: const EdgeInsets.symmetric(horizontal: 12),
//                 //   child: Center(
//                 //     child: Text(
//                 //       '₹${_totalCost.toStringAsFixed(2)}',
//                 //       style: const TextStyle(
//                 //         color: Colors.green,
//                 //         fontSize: 16,
//                 //         fontWeight: FontWeight.w700,
//                 //       ),
//                 //     ),
//                 //   ),
//                 // ),
//                 Padding(
//                   padding: const EdgeInsets.only(right: 16),
//                   child: ElevatedButton(
//                     onPressed: _generatePdf,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: const Color(0xFF16A34A),
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 16,
//                         vertical: 8,
//                       ),
//                     ),
//                     child: const Text('Generate PDF'),
//                   ),
//                 ),
//               ],
//             ),
//             body: SingleChildScrollView(
//               padding: EdgeInsets.all(responsive.getSpacing(16)),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   if (isWide)
//                     Row(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Expanded(flex: 3, child: _buildUnitsColumn(responsive)),
//                         const SizedBox(width: 16),
//                         Expanded(flex: 2, child: _buildOrderSummaryCard()),
//                         const SizedBox(width: 16),
//                         Expanded(flex: 2, child: _buildExportPdfSection()),
//                       ],
//                     )
//                   else ...[
//                     _buildUnitsColumn(responsive),
//                     const SizedBox(height: 16),
//                     _buildOrderSummaryCard(),
//                     const SizedBox(height: 16),
//                     _buildExportPdfSection(),
//                   ],
//                 ],
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }

//   // Left column – selected unit cards
//   Widget _buildUnitsColumn(ResponsiveHelper responsive) {
//     if (_selectedUnits.isEmpty) {
//       return const Card(
//         child: Padding(
//           padding: EdgeInsets.all(24),
//           child: Center(child: Text('No units in cart')),
//         ),
//       );
//     }

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: _selectedUnits.map((unit) {
//         final dimension = unit['dimention'] ?? {};
//         final images = (unit['productImages'] ?? []) as List;
//         final imageUrl = images.isNotEmpty ? images[0]['url'] as String? : null;
//         final attrs = (unit['attributes'] ?? []) as List;
//         final int quantity = (unit['quantity'] ?? 0) as int;
//         final num unitCost = unit['fabricationCost'] ?? 0;
//         final num total = unit['singleUnitCost'] ?? (unitCost * quantity);

//         return Card(
//           margin: EdgeInsets.only(bottom: responsive.getSpacing(16)),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16),
//           ),
//           clipBehavior: Clip.antiAlias,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Stack(
//                 children: [
//                   imageUrl != null && imageUrl.isNotEmpty
//                       ? Image.network(
//                           imageUrl,
//                           height: 180,
//                           width: double.infinity,
//                           fit: BoxFit.cover,
//                           errorBuilder: (context, error, stackTrace) {
//                             return Container(
//                               height: 180,
//                               width: double.infinity,
//                               color: Colors.grey[200],
//                               child: const Icon(
//                                 Icons.image_not_supported,
//                                 size: 60,
//                                 color: Colors.grey,
//                               ),
//                             );
//                           },
//                         )
//                       : Container(
//                           height: 180,
//                           width: double.infinity,
//                           color: Colors.grey[200],
//                           child: const Icon(
//                             Icons.image,
//                             size: 60,
//                             color: Colors.grey,
//                           ),
//                         ),
//                   Positioned(
//                     bottom: 8,
//                     left: 8,
//                     child: Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 10,
//                         vertical: 4,
//                       ),
//                       decoration: BoxDecoration(
//                         color: Colors.black.withOpacity(0.6),
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                       child: Text(
//                         unit['category'] ?? 'Category',
//                         style: const TextStyle(
//                           color: Colors.white,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 unit['productName'] ?? 'Unknown Unit',
//                                 style: const TextStyle(
//                                   fontSize: 16,
//                                   fontWeight: FontWeight.w700,
//                                 ),
//                               ),
//                               const SizedBox(height: 4),
//                               Text(
//                                 '# ${unit['serialNo'] ?? 'N/A'}',
//                                 style: const TextStyle(
//                                   fontSize: 12,
//                                   color: Colors.grey,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                         IconButton(
//                           icon: const Icon(
//                             Icons.delete_outline,
//                             color: Colors.red,
//                           ),
//                           onPressed: () async {
//                             final res = await ModularUnitsApiService.addUnit(
//                               projectId: widget.project.id,
//                               product: unit,
//                               quantity: 0,
//                               singleUnitCost: 0,
//                             );
//                             if (res.success) {
//                               setState(() {
//                                 _selectedUnits.removeWhere(
//                                   (u) => u['_id'] == unit['_id'],
//                                 );
//                                 _totalCost = _selectedUnits.fold<num>(
//                                   0,
//                                   (sum, u) =>
//                                       sum + ((u['singleUnitCost'] ?? 0) as num),
//                                 );
//                               });
//                               widget.onCartUpdated?.call();
//                               ToastHelper.showSuccess('Removed from cart');
//                             } else {
//                               ToastHelper.showError(
//                                 res.message ?? 'Failed to remove from cart',
//                               );
//                             }
//                           },
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 8),
//                     Wrap(
//                       spacing: 6,
//                       children: attrs
//                           .map(
//                             (a) => Chip(
//                               label: Text(
//                                 a.toString(),
//                                 style: const TextStyle(fontSize: 11),
//                               ),
//                               padding: const EdgeInsets.symmetric(
//                                 horizontal: 4,
//                               ),
//                               visualDensity: VisualDensity.compact,
//                             ),
//                           )
//                           .toList(),
//                     ),
//                     const SizedBox(height: 8),
//                     const Text(
//                       'Dimensions:',
//                       style: TextStyle(
//                         fontSize: 12,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                     const SizedBox(height: 2),
//                     Text(
//                       ' (${dimension['height'] ?? '-'}H × '
//                       '${dimension['width'] ?? '-'}W × '
//                       '${dimension['depth'] ?? '-'}D mm)',
//                       style: const TextStyle(fontSize: 12),
//                     ),
//                     const SizedBox(height: 12),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         // quantity controls
//                         Row(
//                           children: [
//                             const Text('Quantity:  '),
//                             Container(
//                               decoration: BoxDecoration(
//                                 borderRadius: BorderRadius.circular(20),
//                                 border: Border.all(
//                                   color: const Color(0xFFE5E7EB),
//                                 ),
//                               ),
//                               child: Row(
//                                 children: [
//                                   IconButton(
//                                     icon: const Icon(
//                                       Icons.remove_circle_outline,
//                                       size: 18,
//                                     ),
//                                     onPressed: quantity > 0
//                                         ? () {
//                                             setState(() {
//                                               unit['quantity'] = quantity - 1;
//                                               unit['singleUnitCost'] =
//                                                   (unit['fabricationCost'] ??
//                                                       0) *
//                                                   unit['quantity'];
//                                               _totalCost = _selectedUnits
//                                                   .fold<num>(
//                                                     0,
//                                                     (sum, u) =>
//                                                         sum +
//                                                         ((u['singleUnitCost'] ??
//                                                                 0)
//                                                             as num),
//                                                   );
//                                             });
//                                           }
//                                         : null,
//                                   ),
//                                   Text(quantity.toString()),
//                                   IconButton(
//                                     icon: const Icon(
//                                       Icons.add_circle_outline,
//                                       size: 18,
//                                     ),
//                                     onPressed: () {
//                                       setState(() {
//                                         unit['quantity'] = quantity + 1;
//                                         unit['singleUnitCost'] =
//                                             (unit['fabricationCost'] ?? 0) *
//                                             unit['quantity'];
//                                         _totalCost = _selectedUnits.fold<num>(
//                                           0,
//                                           (sum, u) =>
//                                               sum +
//                                               ((u['singleUnitCost'] ?? 0)
//                                                   as num),
//                                         );
//                                       });
//                                     },
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         ),
//                         Column(
//                           crossAxisAlignment: CrossAxisAlignment.end,
//                           children: [
//                             Text(
//                               'Unit Cost: ₹${unitCost.toStringAsFixed(2)}',
//                               style: const TextStyle(fontSize: 12),
//                             ),
//                             const SizedBox(height: 4),
//                             Text(
//                               'Total: ₹${total.toStringAsFixed(2)}',
//                               style: const TextStyle(
//                                 fontSize: 14,
//                                 fontWeight: FontWeight.w700,
//                                 color: Colors.green,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         );
//       }).toList(),
//     );
//   }

//   // Middle / right card – Order Summary
//   Widget _buildOrderSummaryCard() {
//     return Card(
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Row(
//               children: [
//                 Icon(Icons.list_alt_outlined, color: Colors.blue),
//                 SizedBox(width: 8),
//                 Text(
//                   'Order Summary',
//                   style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 16),
//             Row(
//               children: [
//                 Expanded(
//                   child: _summaryTile(
//                     title: 'Total Units',
//                     value: totalUnits.toString(),
//                     color: const Color(0xFFE0ECFF),
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: _summaryTile(
//                     title: 'Total Quantity',
//                     value: totalQuantity.toString(),
//                     color: const Color(0xFFFBE7FF),
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: _summaryTile(
//                     title: 'Total Cost',
//                     value: '₹${_totalCost.toStringAsFixed(2)}',
//                     color: const Color(0xFFE5FFED),
//                     valueColor: Colors.green,
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _summaryTile({
//     required String title,
//     required String value,
//     required Color color,
//     Color valueColor = const Color(0xFF111827),
//   }) {
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: color,
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             title,
//             style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
//           ),
//           const SizedBox(height: 4),
//           Text(
//             value,
//             style: TextStyle(
//               fontSize: 18,
//               fontWeight: FontWeight.w700,
//               color: valueColor,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // Bottom section – Export Order Material
//   Widget _buildExportPdfSection() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text(
//           'Export Order Material',
//           style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
//         ),
//         const SizedBox(height: 4),
//         const Text(
//           'Generate a PDF document of your order materials',
//           style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
//         ),
//         const SizedBox(height: 12),
//         if (_pdfList.isEmpty)
//           Card(
//             child: Padding(
//               padding: const EdgeInsets.all(16),
//               child: Column(
//                 children: [
//                   Icon(
//                     Icons.picture_as_pdf_outlined,
//                     size: 48,
//                     color: Colors.grey[400],
//                   ),
//                   const SizedBox(height: 8),
//                   const Text('No PDFs generated yet'),
//                 ],
//               ),
//             ),
//           )
//         else
//           ..._pdfList.map((pdf) {
//             return Card(
//               elevation: 2,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       children: [
//                         Container(
//                           padding: const EdgeInsets.all(8),
//                           decoration: BoxDecoration(
//                             color: Colors.red[50],
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                           child: Icon(
//                             Icons.picture_as_pdf,
//                             color: Colors.red[600],
//                             size: 24,
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 pdf['originalName'] ??
//                                     'Modular Units Order Summary',
//                                 style: const TextStyle(
//                                   fontWeight: FontWeight.w600,
//                                   fontSize: 14,
//                                 ),
//                               ),
//                               const SizedBox(height: 4),
//                               Text(
//                                 'Generated PDF ready for download',
//                                 style: TextStyle(
//                                   fontSize: 12,
//                                   color: Colors.grey[600],
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 12),
//                     Row(
//                       children: [
//                         Expanded(
//                           child: OutlinedButton.icon(
//                             onPressed: () => _openUrl(pdf['url'] ?? ''),
//                             icon: const Icon(Icons.visibility, size: 16),
//                             label: const Text('View'),
//                           ),
//                         ),
//                         const SizedBox(width: 8),
//                         Expanded(
//                           child: ElevatedButton.icon(
//                             onPressed: () => _openUrl(pdf['url'] ?? ''),
//                             icon: const Icon(Icons.download, size: 16),
//                             label: const Text('Download'),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           }).toList(),
//       ],
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vertical_living/services/design/Modular_units_apis.dart';
import 'package:vertical_living/views/project/payment_page.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
import 'create_modular_page.dart';

// ── Design tokens (shared with rest of app) ──────────────────────────────────
const _gradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF5B89FF), Color(0xFFA4B9FF)],
);
const _accentBlue = Color(0xFF5B89FF);
const _textPrimary = Color(0xFF343D49);
const _textSecond = Color(0xFF64748B);
const _textMuted = Color(0xFF94A3B8);
const _bgPage = Color(0xFFF1F5FF);
const _bgCard = Color(0xFFF8FAFF);
const _bgItem = Color(0xFFF1F5FF);
const _borderColor = Color(0xFF5B89FF);
// ─────────────────────────────────────────────────────────────────────────────

class ModularUnitsPage extends StatefulWidget {
  final Project project;
  final Organization organization;
  final UserRole userRole;

  const ModularUnitsPage({
    Key? key,
    required this.project,
    required this.organization,
    required this.userRole,
  }) : super(key: key);

  @override
  State<ModularUnitsPage> createState() => _ModularUnitsPageState();
}

class _ModularUnitsPageState extends State<ModularUnitsPage> {
  late List<Map<String, dynamic>> _units = [];
  bool _isLoading = true;
  String? _error;

  final List<String> _sortByOptions = ['Created Date', 'Amount'];
  String _selectedSortBy = 'Created Date';

  final List<String> _sortOrderOptions = ['Descending', 'Ascending'];
  String _selectedSortOrder = 'Descending';

  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();
  final TextEditingController _minController = TextEditingController();
  final TextEditingController _maxController = TextEditingController();

  bool _filtersExpanded = false;
  bool _filtersApplied = false;
  int? _maxPriceFilter;
  int _page = 1;
  final int _limit = 20;

  @override
  void initState() {
    super.initState();
    _loadUnits();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _categoryController.dispose();
    _minController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  // ── Loaders ────────────────────────────────────────────────────────────────

  Future<void> _loadUnits() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final allUnitsResponse = await ModularUnitsApiService.getAllUnits(
      organizationId: widget.organization.id,
      page: 1,
      limit: 100,
      sortBy: 'createdAt',
      sortOrder: 'desc',
    );
    final cartResponse = await ModularUnitsApiService.getUnits(
      widget.project.id,
    );

    if (allUnitsResponse.success && allUnitsResponse.data != null) {
      final allUnits = List<Map<String, dynamic>>.from(
        allUnitsResponse.data!['units'] ?? [],
      );
      if (cartResponse.success && cartResponse.data != null) {
        final cartUnits = List<Map<String, dynamic>>.from(
          cartResponse.data!['selectedUnits'] ?? [],
        );
        final cartMap = {for (var u in cartUnits) u['_id']: u};
        for (var unit in allUnits) {
          final cu = cartMap[unit['_id']];
          unit['quantity'] = cu?['quantity'] ?? 0;
          unit['singleUnitCost'] = cu?['singleUnitCost'] ?? 0;
        }
      } else {
        for (var unit in allUnits) {
          unit['quantity'] = 0;
          unit['singleUnitCost'] = 0;
        }
      }
      setState(() {
        _units = allUnits;
        _isLoading = false;
      });
    } else {
      setState(() {
        _error = allUnitsResponse.message ?? 'Failed to load units';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadFilteredUnits() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final sortByField = _selectedSortBy == 'Amount'
        ? 'fabricationCost'
        : 'createdAt';
    final sortOrderValue = _selectedSortOrder == 'Descending' ? 'desc' : 'asc';

    final allUnitsResponse = await ModularUnitsApiService.getAllUnits(
      organizationId: widget.organization.id,
      page: _page,
      limit: _limit,
      maxPrice: _maxPriceFilter,
      sortBy: sortByField,
      sortOrder: sortOrderValue,
    );
    final cartResponse = await ModularUnitsApiService.getUnits(
      widget.project.id,
    );

    if (allUnitsResponse.success && allUnitsResponse.data != null) {
      final allUnits = List<Map<String, dynamic>>.from(
        allUnitsResponse.data!['units'] ?? [],
      );
      if (cartResponse.success && cartResponse.data != null) {
        final cartUnits = List<Map<String, dynamic>>.from(
          cartResponse.data!['selectedUnits'] ?? [],
        );
        final cartMap = {for (var u in cartUnits) u['_id']: u};
        for (var unit in allUnits) {
          final cu = cartMap[unit['_id']];
          unit['quantity'] = cu?['quantity'] ?? 0;
          unit['singleUnitCost'] = cu?['singleUnitCost'] ?? 0;
        }
      } else {
        for (var unit in allUnits) {
          unit['quantity'] = 0;
          unit['singleUnitCost'] = 0;
        }
      }
      setState(() {
        _units = allUnits;
        _isLoading = false;
      });
    } else {
      setState(() {
        _error = allUnitsResponse.message ?? 'Failed to load units';
        _isLoading = false;
      });
    }
  }

  // ── Filter actions ─────────────────────────────────────────────────────────

  void _applyFilter() {
    setState(() {
      _filtersApplied = true;
      _page = 1;
      _maxPriceFilter = _maxController.text.isNotEmpty
          ? int.tryParse(_maxController.text)
          : null;
    });
    _loadFilteredUnits();
  }

  void _resetFilters() {
    setState(() {
      _filtersApplied = false;
      _page = 1;
      _selectedSortBy = 'Created Date';
      _selectedSortOrder = 'Descending';
      _searchController.clear();
      _categoryController.clear();
      _minController.clear();
      _maxController.clear();
      _maxPriceFilter = null;
    });
    _loadUnits();
  }

  // ── Other actions ──────────────────────────────────────────────────────────

  Future<void> _openCart() async {
    final res = await ModularUnitsApiService.getUnits(widget.project.id);
    if (!res.success || res.data == null) {
      ToastHelper.showError(res.message ?? 'Failed to fetch selected units');
      return;
    }
    final data = res.data!['data'] ?? res.data!;
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SelectedUnitsPage(
          project: widget.project,
          organization: widget.organization,
          userRole: widget.userRole,
          orderData: data as Map<String, dynamic>,
          onCartUpdated: () =>
              _filtersApplied ? _loadFilteredUnits() : _loadUnits(),
        ),
      ),
    );
  }

  Future<void> _openCreateProductPage() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            CreateModularProductPage(organizationId: widget.organization.id),
      ),
    );
    if (created == true) _filtersApplied ? _loadFilteredUnits() : _loadUnits();
  }

  int get _cartCount => _units.where((u) => (u['quantity'] ?? 0) > 0).length;

  // ═══════════════════════════════════════════════════════════════════════════
  //  BUILD
  // ═══════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    final width = MediaQuery.of(context).size.width;
    final isWide = width > 640;

    return Scaffold(
      backgroundColor: _bgPage,
      resizeToAvoidBottomInset: true,

      // ── AppBar ─────────────────────────────────────────────────────────────
      appBar: AppBar(
        backgroundColor: _bgPage,
        elevation: 0,
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.menu, color: _textSecond),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Modular Units',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(17),
                fontWeight: FontWeight.w500,
                color: _textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    gradient: _gradient,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                ShaderMask(
                  shaderCallback: (b) => _gradient.createShader(b),
                  child: Text(
                    'Stage Active',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(11),
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          // Cart icon with badge
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: GestureDetector(
              onTap: _openCart,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    margin: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _bgItem,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _borderColor.withOpacity(0.2)),
                    ),
                    child: ShaderMask(
                      shaderCallback: (b) => _gradient.createShader(b),
                      child: const Icon(
                        Icons.shopping_cart_outlined,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                  if (_cartCount > 0)
                    Positioned(
                      right: 8,
                      top: 4,
                      child: Container(
                        width: 17,
                        height: 17,
                        decoration: const BoxDecoration(
                          gradient: _gradient,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '$_cartCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),

      drawer: ProjectDetailPageDrawer(
        project: widget.project,
        organization: widget.organization,
        userRole: widget.userRole,
      ),

      body: SafeArea(
        child: RefreshIndicator(
          color: _accentBlue,
          onRefresh: _filtersApplied ? _loadFilteredUnits : _loadUnits,
          child: ListView(
            padding: EdgeInsets.symmetric(
              horizontal: isWide ? 24 : 12,
              vertical: 12,
            ),
            children: [
              // ── Filters card ─────────────────────────────────────────────
              _buildFiltersCard(r),
              const SizedBox(height: 14),

              // ── Add product (when filters applied + results exist) ────────
              if (_filtersApplied && _units.isNotEmpty)
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: _openCreateProductPage,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: const BoxDecoration(
                        gradient: _gradient,
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.add, color: Colors.white, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            'Add Product',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: r.getFontSize(12),
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              // ── Units list ───────────────────────────────────────────────
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 60),
                  child: Center(
                    child: CircularProgressIndicator(color: _accentBlue),
                  ),
                )
              else if (_error != null)
                _buildErrorState(r)
              else if (_units.isEmpty)
                _buildEmptyState(r)
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _units.length,
                  itemBuilder: (_, i) => _buildUnitCard(_units[i], r),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Filters card ───────────────────────────────────────────────────────────

  Widget _buildFiltersCard(ResponsiveHelper r) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: _filtersExpanded,
          onExpansionChanged: (v) => setState(() => _filtersExpanded = v),
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              gradient: _gradient,
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Center(
              child: Icon(Icons.tune_rounded, color: Colors.white, size: 17),
            ),
          ),
          title: Text(
            'Filters',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(13),
              fontWeight: FontWeight.w600,
              color: _textPrimary,
            ),
          ),
          subtitle: _filtersApplied
              ? Text(
                  'Filters applied',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(11),
                    color: _accentBlue,
                  ),
                )
              : null,
          trailing: Icon(
            _filtersExpanded
                ? Icons.keyboard_arrow_up
                : Icons.keyboard_arrow_down,
            color: _textMuted,
            size: 20,
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(),
                  const SizedBox(height: 8),
                  _filterLabel('Search', r),
                  const SizedBox(height: 6),
                  _styledField(_searchController, 'Name, Serial no...', r),
                  const SizedBox(height: 12),
                  _filterLabel('Category', r),
                  const SizedBox(height: 6),
                  _styledField(_categoryController, 'Wardrobe, Cabinet...', r),
                  const SizedBox(height: 12),
                  _filterLabel('Amount Range', r),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: _styledField(
                          _minController,
                          'Min',
                          r,
                          prefix: '₹',
                          isNumber: true,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _styledField(
                          _maxController,
                          'Max',
                          r,
                          prefix: '₹',
                          isNumber: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _filterLabel('Sort By', r),
                  const SizedBox(height: 6),
                  _styledDropdown<String>(
                    value: _selectedSortBy,
                    items: _sortByOptions,
                    onChanged: (v) => setState(
                      () => _selectedSortBy = v ?? _sortByOptions.first,
                    ),
                    r: r,
                  ),
                  const SizedBox(height: 12),
                  _filterLabel('Sort Order', r),
                  const SizedBox(height: 6),
                  _styledDropdown<String>(
                    value: _selectedSortOrder,
                    items: _sortOrderOptions,
                    onChanged: (v) => setState(
                      () => _selectedSortOrder = v ?? _sortOrderOptions.first,
                    ),
                    r: r,
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: _resetFilters,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            decoration: BoxDecoration(
                              color: _bgItem,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: _borderColor.withOpacity(0.2),
                              ),
                            ),
                            child: Center(
                              child: Text(
                                'Reset',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: r.getFontSize(13),
                                  fontWeight: FontWeight.w500,
                                  color: _textSecond,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: GestureDetector(
                          onTap: _applyFilter,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            decoration: const BoxDecoration(
                              gradient: _gradient,
                              borderRadius: BorderRadius.all(
                                Radius.circular(10),
                              ),
                            ),
                            child: Center(
                              child: Text(
                                'Apply',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: r.getFontSize(13),
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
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

  Widget _filterLabel(String text, ResponsiveHelper r) => Text(
    text,
    style: TextStyle(
      fontFamily: 'Poppins',
      fontSize: r.getFontSize(12),
      fontWeight: FontWeight.w500,
      color: _textSecond,
    ),
  );

  Widget _styledField(
    TextEditingController ctrl,
    String hint,
    ResponsiveHelper r, {
    String? prefix,
    bool isNumber = false,
  }) {
    return TextField(
      controller: ctrl,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 13,
        color: _textPrimary,
      ),
      decoration: InputDecoration(
        hintText: hint,
        prefixText: prefix,
        hintStyle: const TextStyle(
          fontFamily: 'Poppins',
          color: _textMuted,
          fontSize: 13,
        ),
        filled: true,
        fillColor: _bgItem,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 11,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _styledDropdown<T>({
    required T value,
    required List<T> items,
    required void Function(T?) onChanged,
    required ResponsiveHelper r,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 13,
        color: _textPrimary,
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: _bgItem,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 11,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      ),
      items: items
          .map(
            (v) => DropdownMenuItem<T>(
              value: v,
              child: Text(
                v.toString(),
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
              ),
            ),
          )
          .toList(),
      onChanged: onChanged,
    );
  }

  // ── Unit card ──────────────────────────────────────────────────────────────

  Widget _buildUnitCard(Map<String, dynamic> unit, ResponsiveHelper r) {
    final dimension = unit['dimention'] ?? {};
    final images = (unit['productImages'] ?? []) as List;
    final imageUrl = images.isNotEmpty ? images[0]['url'] as String? : null;
    final attrs = (unit['attributes'] ?? []) as List;
    final int quantity = (unit['quantity'] ?? 0) as int;
    final num fabricCost = unit['fabricationCost'] ?? 0;
    final num total = unit['singleUnitCost'] ?? fabricCost;
    final bool inCart = quantity > 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Image hero ──
          Stack(
            children: [
              imageUrl != null && imageUrl.isNotEmpty
                  ? Image.network(
                      imageUrl,
                      height: 160,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _imagePlaceholder(),
                    )
                  : _imagePlaceholder(),

              // Category badge (top-left)
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.92),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _borderColor.withOpacity(0.15)),
                  ),
                  child: Text(
                    unit['category'] ?? 'Category',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(10),
                      fontWeight: FontWeight.w600,
                      color: _textPrimary,
                    ),
                  ),
                ),
              ),

              // In-cart badge (top-right)
              if (inCart)
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      gradient: _gradient,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'In cart · $quantity',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(10),
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

              // Price overlay (bottom-right of image)
              Positioned(
                bottom: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.10),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                  child: Text(
                    '₹$fabricCost',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(13),
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1D9E75),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // ── Card body ──
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name + serial
                Text(
                  unit['productName'] ?? 'Unknown Unit',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(14),
                    fontWeight: FontWeight.w700,
                    color: _textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '# ${unit['serialNo'] ?? 'N/A'}',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(11),
                    color: _textMuted,
                  ),
                ),

                const SizedBox(height: 8),

                // Dimensions pill row
                Row(
                  children: [
                    _dimPill('H', '${dimension['height'] ?? '-'}', r),
                    const SizedBox(width: 6),
                    _dimPill('W', '${dimension['width'] ?? '-'}', r),
                    const SizedBox(width: 6),
                    _dimPill('D', '${dimension['depth'] ?? '-'}', r),
                    const SizedBox(width: 4),
                    Text(
                      'mm',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(10),
                        color: _textMuted,
                      ),
                    ),
                  ],
                ),

                if (attrs.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 5,
                    runSpacing: 5,
                    children: attrs
                        .map(
                          (a) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: _bgItem,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: _borderColor.withOpacity(0.15),
                              ),
                            ),
                            child: Text(
                              a.toString(),
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: r.getFontSize(10),
                                color: _textSecond,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],

                const SizedBox(height: 12),
                Divider(color: _borderColor.withOpacity(0.1), height: 1),
                const SizedBox(height: 12),

                // Quantity controls + cart button
                Row(
                  children: [
                    // Stepper
                    Container(
                      decoration: BoxDecoration(
                        color: _bgItem,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _borderColor.withOpacity(0.18),
                        ),
                      ),
                      child: Row(
                        children: [
                          _stepperBtn(
                            icon: Icons.remove,
                            enabled: quantity > 0,
                            onTap: () async {
                              final newQty = quantity - 1;
                              final res = await ModularUnitsApiService.addUnit(
                                projectId: widget.project.id,
                                product: unit,
                                quantity: newQty,
                                singleUnitCost:
                                    (unit['fabricationCost'] ?? 0) * newQty,
                              );
                              if (res.success) {
                                ToastHelper.showSuccess(
                                  newQty > 0
                                      ? 'Updated cart'
                                      : 'Removed from cart',
                                );
                                _filtersApplied
                                    ? _loadFilteredUnits()
                                    : _loadUnits();
                              } else {
                                ToastHelper.showError(
                                  res.message ?? 'Failed to update cart',
                                );
                              }
                            },
                            r: r,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              '$quantity',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: r.getFontSize(13),
                                fontWeight: FontWeight.w600,
                                color: _textPrimary,
                              ),
                            ),
                          ),
                          _stepperBtn(
                            icon: Icons.add,
                            enabled: true,
                            onTap: () async {
                              final newQty = quantity + 1;
                              final res = await ModularUnitsApiService.addUnit(
                                projectId: widget.project.id,
                                product: unit,
                                quantity: newQty,
                                singleUnitCost:
                                    (unit['fabricationCost'] ?? 0) * newQty,
                              );
                              if (res.success) {
                                ToastHelper.showSuccess('Added to cart');
                                _filtersApplied
                                    ? _loadFilteredUnits()
                                    : _loadUnits();
                              } else {
                                ToastHelper.showError(
                                  res.message ?? 'Failed to add to cart',
                                );
                              }
                            },
                            r: r,
                          ),
                        ],
                      ),
                    ),

                    const Spacer(),

                    // Total + cart button
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (inCart)
                          Text(
                            '₹$total total',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: r.getFontSize(12),
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF1D9E75),
                            ),
                          ),
                        if (inCart) const SizedBox(height: 4),
                        GestureDetector(
                          onTap: _openCart,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              gradient: inCart ? _gradient : null,
                              color: inCart ? null : _bgItem,
                              borderRadius: BorderRadius.circular(10),
                              border: inCart
                                  ? null
                                  : Border.all(
                                      color: _borderColor.withOpacity(0.2),
                                    ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.shopping_cart_outlined,
                                  color: inCart ? Colors.white : _textSecond,
                                  size: 15,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  inCart ? 'Cart ($quantity)' : 'Cart',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: r.getFontSize(12),
                                    fontWeight: FontWeight.w500,
                                    color: inCart ? Colors.white : _textSecond,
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
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dimPill(String label, String value, ResponsiveHelper r) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _bgItem,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: _borderColor.withOpacity(0.12)),
      ),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: '$label: ',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(10),
                color: _textMuted,
              ),
            ),
            TextSpan(
              text: value,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(10),
                fontWeight: FontWeight.w600,
                color: _textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepperBtn({
    required IconData icon,
    required bool enabled,
    required VoidCallback onTap,
    required ResponsiveHelper r,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: enabled ? null : Colors.transparent,
        ),
        child: Icon(icon, size: 17, color: enabled ? _accentBlue : _textMuted),
      ),
    );
  }

  Widget _imagePlaceholder() => Container(
    height: 160,
    width: double.infinity,
    color: _bgItem,
    child: const Center(
      child: Icon(Icons.image_outlined, size: 48, color: _textMuted),
    ),
  );

  // ── Empty / error states ───────────────────────────────────────────────────

  Widget _buildEmptyState(ResponsiveHelper r) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 56),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          ShaderMask(
            shaderCallback: (b) => _gradient.createShader(b),
            child: Icon(
              Icons.inventory_2_outlined,
              size: r.getIconSize(52),
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'No modular units found',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(14),
              fontWeight: FontWeight.w600,
              color: _textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _filtersApplied
                ? 'No products match current filters'
                : 'Units will appear here once added',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(12),
              color: _textMuted,
            ),
          ),
          if (_filtersApplied) ...[
            const SizedBox(height: 14),
            GestureDetector(
              onTap: _openCreateProductPage,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                decoration: const BoxDecoration(
                  gradient: _gradient,
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.add, color: Colors.white, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      'Add Product',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(12),
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildErrorState(ResponsiveHelper r) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 48),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Icon(Icons.error_outline, size: 48, color: Color(0xFFEF4444)),
          const SizedBox(height: 12),
          Text(
            'Something went wrong',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(14),
              fontWeight: FontWeight.w600,
              color: _textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              _error ?? '',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(12),
                color: _textMuted,
              ),
            ),
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: _filtersApplied ? _loadFilteredUnits : _loadUnits,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: const BoxDecoration(
                gradient: _gradient,
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
              child: Text(
                'Retry',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(12),
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
//  SELECTED UNITS PAGE
// ════════════════════════════════════════════════════════════════════════════

class SelectedUnitsPage extends StatefulWidget {
  final Project project;
  final Organization organization;
  final UserRole userRole;
  final Map<String, dynamic> orderData;
  final VoidCallback? onCartUpdated;

  const SelectedUnitsPage({
    super.key,
    required this.project,
    required this.organization,
    required this.userRole,
    required this.orderData,
    this.onCartUpdated,
  });

  @override
  State<SelectedUnitsPage> createState() => _SelectedUnitsPageState();
}

class _SelectedUnitsPageState extends State<SelectedUnitsPage> {
  late List<Map<String, dynamic>> _selectedUnits;
  late List<Map<String, dynamic>> _pdfList;
  late num _totalCost;
  bool _generatingPdf = false;

  int get totalUnits => _selectedUnits.length;
  int get totalQuantity => _selectedUnits.fold<int>(
    0,
    (sum, u) => sum + (u['quantity'] ?? 0) as int,
  );

  @override
  void initState() {
    super.initState();
    final data = widget.orderData;
    _selectedUnits = List<Map<String, dynamic>>.from(
      data['selectedUnits'] ?? [],
    );
    _pdfList = List<Map<String, dynamic>>.from(data['pdfList'] ?? []);
    _totalCost = data['totalCost'] ?? 0;
  }

  Future<void> _generatePdf() async {
    if (_selectedUnits.isEmpty) {
      ToastHelper.showError('Cart is empty');
      return;
    }
    setState(() => _generatingPdf = true);
    final res = await ModularUnitsApiService.generatePdf(widget.project.id);
    if (!res.success) {
      ToastHelper.showError(res.message ?? 'Failed to generate PDF');
      setState(() => _generatingPdf = false);
      return;
    }
    ToastHelper.showSuccess('PDF generated successfully');
    final updatedRes = await ModularUnitsApiService.getUnits(widget.project.id);
    if (updatedRes.success && updatedRes.data != null) {
      setState(() {
        _pdfList = List<Map<String, dynamic>>.from(
          updatedRes.data!['pdfList'] ?? [],
        );
      });
    }
    setState(() => _generatingPdf = false);
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      ToastHelper.showError('Unable to open PDF');
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);

    return SafeArea(
      child: Scaffold(
        backgroundColor: _bgPage,

        // ── AppBar ──────────────────────────────────────────────────────────
        appBar: AppBar(
          backgroundColor: _bgPage,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: _textSecond,
              size: 18,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          titleSpacing: 0,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Selected Units',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(17),
                  fontWeight: FontWeight.w500,
                  color: _textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      gradient: _gradient,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  ShaderMask(
                    shaderCallback: (b) => _gradient.createShader(b),
                    child: Text(
                      '$totalUnits units · $totalQuantity qty',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(11),
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: GestureDetector(
                onTap: _generatingPdf ? null : _generatePdf,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: const BoxDecoration(
                    gradient: _gradient,
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  child: _generatingPdf
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.picture_as_pdf_outlined,
                              color: Colors.white,
                              size: 15,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'Generate PDF',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: r.getFontSize(12),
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

        body: SingleChildScrollView(
          padding: EdgeInsets.all(r.getSpacing(12)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Order summary card (always shown) ───────────────
              _buildOrderSummaryCard(r),
              const SizedBox(height: 16),

              // ── Cart items section ──────────────────────────────
              Text(
                'Cart Items',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(13),
                  fontWeight: FontWeight.w600,
                  color: _textPrimary,
                ),
              ),
              const SizedBox(height: 10),

              if (_selectedUnits.isEmpty)
                _buildEmptyCartInline(r)
              else
                ..._selectedUnits.map(
                  (unit) => _buildSelectedUnitCard(unit, r),
                ),

              const SizedBox(height: 16),

              // ── PDF export section (always shown) ───────────────
              _buildPdfSection(r),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  // ── Order summary card ─────────────────────────────────────────────────────

  Widget _buildOrderSummaryCard(ResponsiveHelper r) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF5B89FF), Color(0xFFA2B8FF), Color(0xFFA4B9FF)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.receipt_long_outlined,
                color: Colors.white,
                size: 17,
              ),
              const SizedBox(width: 7),
              Text(
                'Order Summary',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(13),
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _summaryInfoBox('Total Units', '$totalUnits', r)),
              const SizedBox(width: 8),
              Expanded(
                child: _summaryInfoBox('Total Qty', '$totalQuantity', r),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _summaryInfoBox(
                  'Total Cost',
                  '₹${_totalCost.toStringAsFixed(0)}',
                  r,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryInfoBox(String label, String value, ResponsiveHelper r) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.16),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(10),
              color: Colors.white.withOpacity(0.80),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(14),
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  // ── Selected unit card ─────────────────────────────────────────────────────

  Widget _buildSelectedUnitCard(Map<String, dynamic> unit, ResponsiveHelper r) {
    final dimension = unit['dimention'] ?? {};
    final images = (unit['productImages'] ?? []) as List;
    final imageUrl = images.isNotEmpty ? images[0]['url'] as String? : null;
    final attrs = (unit['attributes'] ?? []) as List;
    final int quantity = (unit['quantity'] ?? 0) as int;
    final num unitCost = unit['fabricationCost'] ?? 0;
    final num total = unit['singleUnitCost'] ?? (unitCost * quantity);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image + overlay
          Stack(
            children: [
              imageUrl != null && imageUrl.isNotEmpty
                  ? Image.network(
                      imageUrl,
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        height: 150,
                        color: _bgItem,
                        child: const Center(
                          child: Icon(
                            Icons.image_outlined,
                            color: _textMuted,
                            size: 40,
                          ),
                        ),
                      ),
                    )
                  : Container(
                      height: 150,
                      color: _bgItem,
                      child: const Center(
                        child: Icon(
                          Icons.image_outlined,
                          color: _textMuted,
                          size: 40,
                        ),
                      ),
                    ),

              // Category overlay (bottom-left)
              Positioned(
                bottom: 8,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.55),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    unit['category'] ?? 'Category',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(10),
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              // Delete button (top-right)
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: () async {
                    final res = await ModularUnitsApiService.addUnit(
                      projectId: widget.project.id,
                      product: unit,
                      quantity: 0,
                      singleUnitCost: 0,
                    );
                    if (res.success) {
                      setState(() {
                        _selectedUnits.removeWhere(
                          (u) => u['_id'] == unit['_id'],
                        );
                        _totalCost = _selectedUnits.fold<num>(
                          0,
                          (s, u) => s + ((u['singleUnitCost'] ?? 0) as num),
                        );
                      });
                      widget.onCartUpdated?.call();
                      ToastHelper.showSuccess('Removed from cart');
                    } else {
                      ToastHelper.showError(res.message ?? 'Failed to remove');
                    }
                  },
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.12),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.delete_outline,
                      color: Color(0xFFEF4444),
                      size: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Card body
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  unit['productName'] ?? 'Unknown Unit',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(14),
                    fontWeight: FontWeight.w700,
                    color: _textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '# ${unit['serialNo'] ?? 'N/A'}',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(11),
                    color: _textMuted,
                  ),
                ),

                const SizedBox(height: 8),

                // Dims
                Text(
                  '${dimension['height'] ?? '-'}H × ${dimension['width'] ?? '-'}W × ${dimension['depth'] ?? '-'}D mm',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(11),
                    color: _textSecond,
                  ),
                ),

                if (attrs.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 5,
                    runSpacing: 5,
                    children: attrs
                        .map(
                          (a) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: _bgItem,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: _borderColor.withOpacity(0.15),
                              ),
                            ),
                            child: Text(
                              a.toString(),
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: r.getFontSize(10),
                                color: _textSecond,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],

                const SizedBox(height: 12),
                Divider(color: _borderColor.withOpacity(0.1), height: 1),
                const SizedBox(height: 12),

                // Quantity + cost
                Row(
                  children: [
                    // Inline stepper
                    Row(
                      children: [
                        Text(
                          'Qty: ',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: r.getFontSize(12),
                            color: _textSecond,
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: _bgItem,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: _borderColor.withOpacity(0.15),
                            ),
                          ),
                          child: Row(
                            children: [
                              _cartStepBtn(Icons.remove, quantity > 0, () {
                                setState(() {
                                  unit['quantity'] = quantity - 1;
                                  unit['singleUnitCost'] =
                                      (unit['fabricationCost'] ?? 0) *
                                      unit['quantity'];
                                  _totalCost = _selectedUnits.fold<num>(
                                    0,
                                    (s, u) =>
                                        s + ((u['singleUnitCost'] ?? 0) as num),
                                  );
                                });
                              }, r),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                child: Text(
                                  '$quantity',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: r.getFontSize(12),
                                    fontWeight: FontWeight.w600,
                                    color: _textPrimary,
                                  ),
                                ),
                              ),
                              _cartStepBtn(Icons.add, true, () {
                                setState(() {
                                  unit['quantity'] = quantity + 1;
                                  unit['singleUnitCost'] =
                                      (unit['fabricationCost'] ?? 0) *
                                      unit['quantity'];
                                  _totalCost = _selectedUnits.fold<num>(
                                    0,
                                    (s, u) =>
                                        s + ((u['singleUnitCost'] ?? 0) as num),
                                  );
                                });
                              }, r),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const Spacer(),

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Unit: ₹${unitCost.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: r.getFontSize(11),
                            color: _textMuted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '₹${total.toStringAsFixed(0)} total',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: r.getFontSize(13),
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1D9E75),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cartStepBtn(
    IconData icon,
    bool enabled,
    VoidCallback onTap,
    ResponsiveHelper r,
  ) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 30,
        height: 30,
        child: Icon(icon, size: 16, color: enabled ? _accentBlue : _textMuted),
      ),
    );
  }

  // ── PDF export section ─────────────────────────────────────────────────────

  Widget _buildPdfSection(ResponsiveHelper r) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Center(
                  child: Icon(
                    Icons.picture_as_pdf,
                    color: Color(0xFFDC2626),
                    size: 17,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Export Order Material',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(13),
                        fontWeight: FontWeight.w600,
                        color: _textPrimary,
                      ),
                    ),
                    Text(
                      'Generate a PDF document of your order',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(11),
                        color: _textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          if (_pdfList.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 28),
              decoration: BoxDecoration(
                color: _bgItem,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.picture_as_pdf_outlined,
                    size: 38,
                    color: _textMuted,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No PDFs generated yet',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(12),
                      color: _textMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap "Generate PDF" to create one',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(11),
                      color: _textMuted,
                    ),
                  ),
                ],
              ),
            )
          else
            ..._pdfList
                .map(
                  (pdf) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _bgItem,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _borderColor.withOpacity(0.12)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEE2E2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.picture_as_pdf,
                              color: Color(0xFFDC2626),
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                pdf['originalName'] ??
                                    'Modular Units Order Summary',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: r.getFontSize(12),
                                  fontWeight: FontWeight.w600,
                                  color: _textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                'Ready for download',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: r.getFontSize(10),
                                  color: _textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Row(
                          children: [
                            _pdfAction(
                              'View',
                              Icons.visibility_outlined,
                              _textSecond,
                              () => _openUrl(pdf['url'] ?? ''),
                            ),
                            const SizedBox(width: 6),
                            _pdfAction(
                              'Download',
                              Icons.download_rounded,
                              Colors.white,
                              () => _openUrl(pdf['url'] ?? ''),
                              filled: true,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
        ],
      ),
    );
  }

  Widget _pdfAction(
    String label,
    IconData icon,
    Color textColor,
    VoidCallback onTap, {
    bool filled = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          gradient: filled ? _gradient : null,
          color: filled ? null : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: filled
              ? null
              : Border.all(color: _borderColor.withOpacity(0.2)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: textColor),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Empty cart inline notice ───────────────────────────────────────────────

  Widget _buildEmptyCartInline(ResponsiveHelper r) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36),
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _borderColor.withOpacity(0.12)),
      ),
      child: Column(
        children: [
          ShaderMask(
            shaderCallback: (b) => _gradient.createShader(b),
            child: Icon(
              Icons.shopping_cart_outlined,
              size: r.getIconSize(44),
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Your cart is empty',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(14),
              fontWeight: FontWeight.w600,
              color: _textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Add modular units from the catalogue',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(12),
              color: _textMuted,
            ),
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
              decoration: const BoxDecoration(
                gradient: _gradient,
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
              child: Text(
                'Browse Units',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(12),
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
