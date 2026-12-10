// import 'package:flutter/material.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/services/tools/tool_master_service.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/views/tools/register_tool_page.dart';
// import 'package:vertical_living/views/tools/tool_placeholder_screens.dart' hide ToolDetailsPage;
// import 'package:vertical_living/views/tools/tool_detail_page.dart';

// class ToolMasterPage extends StatefulWidget {
//   final Organization organization;
//   final UserRole userRole;

//   const ToolMasterPage({
//     Key? key,
//     required this.organization,
//     required this.userRole,
//   }) : super(key: key);

//   @override
//   State<ToolMasterPage> createState() => _ToolMasterPageState();
// }

// class _ToolMasterPageState extends State<ToolMasterPage> {
//   List<Map<String, dynamic>> _tools = [];
//   List<Map<String, dynamic>> _filteredTools = [];
//   bool _isLoading = true;

//   // Filter controllers
//   final _searchController = TextEditingController();
//   String _selectedCategory = 'All';
//   String _selectedAvailability = 'All';

//   final List<String> _categories = ['All', 'Hand Tools', 'Power Tools', 'Measuring Tools', 'Safety Equipment', 'Laser Level'];
//   final List<String> _availabilityOptions = ['All', 'Available', 'In Use', 'Damaged', 'Maintenance'];

//   @override
//   void initState() {
//     super.initState();
//     // Ensure selected values are valid or default to 'All'
//     if (!_categories.contains(_selectedCategory)) {
//       _selectedCategory = 'All';
//     }
//     if (!_availabilityOptions.contains(_selectedAvailability)) {
//       _selectedAvailability = 'All';
//     }
//     _loadTools();
//     _searchController.addListener(_applyFilters);
//   }

//   @override
//   void dispose() {
//     _searchController.dispose();
//     super.dispose();
//   }

//   Future<void> _loadTools() async {
//     setState(() => _isLoading = true);
//     try {
//       final response = await ToolMasterService.getAllTools(
//         organizationId: widget.organization.id,
//       );
//       if (response['ok'] == true) {
//         setState(() {
//           _tools = List<Map<String, dynamic>>.from(response['data'] ?? []);
//           _filteredTools = _tools;
//         });
//       } else {
//         ToastHelper.showError(response['message'] ?? 'Failed to load tools');
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to load tools');
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   void _applyFilters() {
//     final searchQuery = _searchController.text.toLowerCase();

//     setState(() {
//       _filteredTools = _tools.where((tool) {
//         final name = (tool['toolName'] ?? '').toLowerCase();
//         final brand = (tool['brand'] ?? '').toLowerCase();
//         final modelNumber = (tool['modelNumber'] ?? '').toLowerCase();
//         final category = tool['toolCategory'] ?? '';
//         final availability = tool['availabilityStatus'] ?? '';

//         bool matchesSearch = name.contains(searchQuery) ||
//                            brand.contains(searchQuery) ||
//                            modelNumber.contains(searchQuery);
//         bool matchesCategory = _selectedCategory == 'All' || category == _selectedCategory;
//         bool matchesAvailability = _selectedAvailability == 'All' || availability == _selectedAvailability;

//         return matchesSearch && matchesCategory && matchesAvailability;
//       }).toList();
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);

//     return SafeArea(
//       child: Scaffold(
//         backgroundColor: const Color(0xFFF8FAFC),
//         appBar: AppBar(
//           title: Text(
//             'Tool Master',
//             style: TextStyle(
//               fontSize: r.getFontSize(18),
//               fontWeight: FontWeight.w600,
//               color: Colors.white,
//             ),
//           ),
//           backgroundColor: const Color(0xFF3B82F6),
//           elevation: 0,
//           iconTheme: const IconThemeData(color: Colors.white),
//           actions: [
//             IconButton(
//               onPressed: () async {
//                 await Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (context) => const RegisterToolPage(),
//                   ),
//                 );
//                 _loadTools(); // Refresh the list after returning
//               },
//               icon: const Icon(Icons.add),
//             ),
//           ],
//         ),
//         body: _isLoading
//             ? const Center(child: CircularProgressIndicator())
//             : Column(
//                 children: [
//                   _buildFiltersSection(r),
//                   Expanded(child: _buildToolsList(r)),
//                 ],
//               ),
//         floatingActionButton: FloatingActionButton(
//           onPressed: () async {
//             await Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => const RegisterToolPages(),
//               ),
//             );
//             _loadTools(); // Refresh the list after returning
//           },
//           backgroundColor: const Color(0xFF3B82F6),
//           child: const Icon(Icons.add, color: Colors.white),
//         ),
//       ),
//     );
//   }

//   Widget _buildFiltersSection(ResponsiveHelper r) {
//     return Container(
//       margin: r.getPagePadding(),
//       padding: r.getCardPadding(),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.08),
//             blurRadius: 20,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           TextField(
//             controller: _searchController,
//             decoration: InputDecoration(
//               labelText: 'Search Tools',
//               hintText: 'Enter tool name, brand, or model...',
//               prefixIcon: const Icon(Icons.search, color: Color(0xFF3B82F6)),
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: BorderSide(color: Colors.grey.shade300),
//               ),
//               focusedBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
//               ),
//             ),
//           ),
//           SizedBox(height: r.getSpacing(16)),
//           // Changed to Column layout to prevent overflow
//           Column(
//             children: [
//               DropdownButtonFormField<String>(
//                 value: _selectedCategory,
//                 isExpanded: true,
//                 decoration: InputDecoration(
//                   labelText: 'Category',
//                   prefixIcon: const Icon(Icons.category, color: Color(0xFF3B82F6)),
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                     borderSide: BorderSide(color: Colors.grey.shade300),
//                   ),
//                   focusedBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                     borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
//                   ),
//                   contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//                 ),
//                 items: _categories
//                     .map((category) => DropdownMenuItem(
//                           value: category,
//                           child: Text(
//                             category,
//                             style: const TextStyle(fontSize: 14),
//                           ),
//                         ))
//                     .toList(),
//                 onChanged: (value) {
//                   setState(() {
//                     _selectedCategory = value!;
//                   });
//                   _applyFilters();
//                 },
//               ),
//               SizedBox(height: r.getSpacing(12)),
//               DropdownButtonFormField<String>(
//                 value: _selectedAvailability,
//                 isExpanded: true,
//                 decoration: InputDecoration(
//                   labelText: 'Status',
//                   prefixIcon: const Icon(Icons.info_outline, color: Color(0xFF3B82F6)),
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                     borderSide: BorderSide(color: Colors.grey.shade300),
//                   ),
//                   focusedBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                     borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
//                   ),
//                   contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//                 ),
//                 items: _availabilityOptions
//                     .map((availability) => DropdownMenuItem(
//                           value: availability,
//                           child: Text(
//                             availability,
//                             style: const TextStyle(fontSize: 14),
//                           ),
//                         ))
//                     .toList(),
//                 onChanged: (value) {
//                   setState(() {
//                     _selectedAvailability = value!;
//                   });
//                   _applyFilters();
//                 },
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildToolsList(ResponsiveHelper r) {
//     if (_filteredTools.isEmpty) {
//       return Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Container(
//               padding: const EdgeInsets.all(24),
//               decoration: BoxDecoration(
//                 color: Colors.grey.shade100,
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(
//                 Icons.build_outlined,
//                 size: 64,
//                 color: Colors.grey[400],
//               ),
//             ),
//             SizedBox(height: r.getSpacing(24)),
//             Text(
//               'No tools found',
//               style: TextStyle(
//                 fontSize: r.getFontSize(18),
//                 fontWeight: FontWeight.w600,
//                 color: Colors.grey[600],
//               ),
//             ),
//             SizedBox(height: r.getSpacing(8)),
//             Text(
//               'Try adjusting your search or filters',
//               style: TextStyle(
//                 fontSize: r.getFontSize(14),
//                 color: Colors.grey[500],
//               ),
//             ),
//           ],
//         ),
//       );
//     }

//     // Changed to ListView for one tool per row
//     return ListView.builder(
//       padding: r.getPagePadding(),
//       itemCount: _filteredTools.length,
//       itemBuilder: (context, index) {
//         final tool = _filteredTools[index];
//         return Padding(
//           padding: EdgeInsets.only(bottom: r.getSpacing(16)),
//           child: _buildToolCard(r, tool),
//         );
//       },
//     );
//   }

//   Widget _buildToolCard(ResponsiveHelper r, Map<String, dynamic> tool) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.08),
//             blurRadius: 20,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: InkWell(
//         onTap: () async {
//           await Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (context) => ToolDetailsPage(
//                 toolId: tool['_id'],
//               ),
//             ),
//           );
//           _loadTools();
//         },
//         borderRadius: BorderRadius.circular(16),
//         child: Padding(
//           padding: r.getCardPadding(),
//           child: Row(
//             children: [
//               // Tool Image
//               Container(
//                 width: 80,
//                 height: 80,
//                 decoration: BoxDecoration(
//                   color: Colors.grey.shade100,
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(color: Colors.grey.shade200),
//                 ),
//                 child: tool['toolImages'] != null && (tool['toolImages'] as List).isNotEmpty
//                     ? ClipRRect(
//                         borderRadius: BorderRadius.circular(12),
//                         child: Image.network(
//                           tool['toolImages'][0]['url'],
//                           fit: BoxFit.cover,
//                           errorBuilder: (context, error, stackTrace) => Icon(
//                             Icons.build,
//                             size: 32,
//                             color: Colors.grey.shade400,
//                           ),
//                         ),
//                       )
//                     : Icon(
//                         Icons.build,
//                         size: 32,
//                         color: Colors.grey.shade400,
//                       ),
//               ),
//               SizedBox(width: r.getSpacing(16)),

//               // Tool Details
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       tool['toolName'] ?? 'Unknown Tool',
//                       style: TextStyle(
//                         fontSize: r.getFontSize(18),
//                         fontWeight: FontWeight.w700,
//                         color: const Color(0xFF1F2937),
//                       ),
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                     SizedBox(height: r.getSpacing(4)),
//                     Row(
//                       children: [
//                         Icon(
//                           Icons.business,
//                           size: 16,
//                           color: Colors.grey.shade500,
//                         ),
//                         SizedBox(width: r.getSpacing(4)),
//                         Expanded(
//                           child: Text(
//                             '${tool['brand'] ?? 'Unknown'} • ${tool['modelNumber'] ?? 'N/A'}',
//                             style: TextStyle(
//                               fontSize: r.getFontSize(14),
//                               color: Colors.grey.shade600,
//                             ),
//                             maxLines: 1,
//                             overflow: TextOverflow.ellipsis,
//                           ),
//                         ),
//                       ],
//                     ),
//                     SizedBox(height: r.getSpacing(8)),
//                     Row(
//                       children: [
//                         Container(
//                           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                           decoration: BoxDecoration(
//                             color: _getStatusColor(tool['conditionStatus']).withOpacity(0.15),
//                             borderRadius: BorderRadius.circular(20),
//                             border: Border.all(
//                               color: _getStatusColor(tool['conditionStatus']).withOpacity(0.3),
//                             ),
//                           ),
//                           child: Row(
//                             mainAxisSize: MainAxisSize.min,
//                             children: [
//                               Container(
//                                 width: 6,
//                                 height: 6,
//                                 decoration: BoxDecoration(
//                                   color: _getStatusColor(tool['conditionStatus']),
//                                   shape: BoxShape.circle,
//                                 ),
//                               ),
//                               SizedBox(width: r.getSpacing(6)),
//                               Text(
//                                 tool['conditionStatus'] ?? 'Good',
//                                 style: TextStyle(
//                                   color: _getStatusColor(tool['conditionStatus']),
//                                   fontSize: r.getFontSize(12),
//                                   fontWeight: FontWeight.w600,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                         const Spacer(),
//                         Container(
//                           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                           decoration: BoxDecoration(
//                             color: const Color(0xFF3B82F6).withOpacity(0.1),
//                             borderRadius: BorderRadius.circular(20),
//                           ),
//                           child: Text(
//                             tool['toolCategory'] ?? 'General',
//                             style: TextStyle(
//                               color: const Color(0xFF3B82F6),
//                               fontSize: r.getFontSize(12),
//                               fontWeight: FontWeight.w500,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),

//               // Arrow Icon
//               Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF3B82F6).withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: const Icon(
//                   Icons.arrow_forward_ios,
//                   size: 16,
//                   color: Color(0xFF3B82F6),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Color _getStatusColor(String? status) {
//     switch (status?.toLowerCase()) {
//       case 'good':
//         return const Color(0xFF10B981);
//       case 'damaged':
//         return const Color(0xFFEF4444);
//       case 'maintenance':
//         return const Color(0xFFF59E0B);
//       default:
//         return const Color(0xFF10B981);
//     }
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/services/tools/tool_master_service.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/views/tools/register_tool_page.dart';
// import 'package:vertical_living/views/tools/tool_placeholder_screens.dart'
//     hide ToolDetailsPage;
// import 'package:vertical_living/views/tools/tool_detail_page.dart';

// class ToolMasterPage extends StatefulWidget {
//   final Organization organization;
//   final UserRole userRole;

//   const ToolMasterPage({
//     Key? key,
//     required this.organization,
//     required this.userRole,
//   }) : super(key: key);

//   @override
//   State<ToolMasterPage> createState() => _ToolMasterPageState();
// }

// class _ToolMasterPageState extends State<ToolMasterPage> {
//   List<Map<String, dynamic>> _tools = [];
//   List<Map<String, dynamic>> _filteredTools = [];
//   bool _isLoading = true;

//   final _searchController = TextEditingController();
//   String _selectedCategory = 'All';
//   String _selectedAvailability = 'All';

//   final List<String> _categories = [
//     'All',
//     'Carpentry',
//     'Tiling',
//     'Electrical',
//     'Plumbing',
//     'False ceiling',
//     'Painting',
//     'Finishing',
//     'Measurement',
//     'Hand Tools',
//     'Power Tools',
//     'Safety',
//     'Cleaning',
//     'Other',
//   ];
//   final List<String> _availabilityOptions = [
//     'All',
//     'Available',
//     'In Use',
//     'Damaged',
//     'Maintenance',
//   ];

//   @override
//   void initState() {
//     super.initState();
//     if (!_categories.contains(_selectedCategory)) _selectedCategory = 'All';
//     if (!_availabilityOptions.contains(_selectedAvailability)) {
//       _selectedAvailability = 'All';
//     }
//     _loadTools();
//     _searchController.addListener(_applyFilters);
//   }

//   @override
//   void dispose() {
//     _searchController.dispose();
//     super.dispose();
//   }

//   Future<void> _loadTools() async {
//     setState(() => _isLoading = true);
//     try {
//       final response = await ToolMasterService.getAllTools(
//         organizationId: widget.organization.id,
//       );
//       if (response['ok'] == true) {
//         setState(() {
//           _tools = List<Map<String, dynamic>>.from(response['data'] ?? []);
//           _filteredTools = _tools;
//         });
//       } else {
//         ToastHelper.showError(response['message'] ?? 'Failed to load tools');
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to load tools');
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   void _applyFilters() {
//     final q = _searchController.text.toLowerCase();
//     setState(() {
//       _filteredTools = _tools.where((tool) {
//         final name = (tool['toolName'] ?? '').toLowerCase();
//         final brand = (tool['brand'] ?? '').toLowerCase();
//         final model = (tool['modelNumber'] ?? '').toLowerCase();
//         final category = tool['toolCategory'] ?? '';
//         final availability = tool['availabilityStatus'] ?? '';

//         final matchesSearch =
//             name.contains(q) || brand.contains(q) || model.contains(q);
//         final matchesCategory =
//             _selectedCategory == 'All' || category == _selectedCategory;
//         final matchesAvailability =
//             _selectedAvailability == 'All' ||
//             availability == _selectedAvailability;

//         return matchesSearch && matchesCategory && matchesAvailability;
//       }).toList();
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.bgItem,
//       appBar: AppBar(
//         backgroundColor: AppColors.bgItem,
//         elevation: 0,
//         titleSpacing: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: AppColors.textSecond),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             const Text(
//               'Tool Master',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 17,
//                 fontWeight: FontWeight.w600,
//                 color: AppColors.textPrimary,
//               ),
//             ),
//             ShaderMask(
//               shaderCallback: (b) => AppColors.gradient.createShader(b),
//               child: const Text(
//                 'Centralized registry for all tools',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 11,
//                   color: Colors.white,
//                   fontWeight: FontWeight.w400,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () async {
//           await Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (context) =>
//                   RegisterToolPages(organization: widget.organization),
//             ),
//           );
//           _loadTools();
//         },
//         backgroundColor: AppColors.accentBlue,
//         child: const Icon(Icons.add, color: Colors.white),
//       ),
//       body: _isLoading
//           ? const Center(
//               child: CircularProgressIndicator(color: AppColors.accentBlue),
//             )
//           : Column(
//               children: [
//                 _buildFiltersSection(),
//                 Expanded(child: _buildToolsList()),
//               ],
//             ),
//     );
//   }

//   Widget _buildFiltersSection() {
//     return Container(
//       margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           // Search
//           Container(
//             decoration: BoxDecoration(
//               color: AppColors.bgItem,
//               borderRadius: BorderRadius.circular(10),
//               border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
//             ),
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
//             child: Row(
//               children: [
//                 ShaderMask(
//                   shaderCallback: (b) => AppColors.gradient.createShader(b),
//                   child: const Icon(
//                     Icons.search,
//                     color: Colors.white,
//                     size: 18,
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: TextField(
//                     controller: _searchController,
//                     style: const TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: 13,
//                       color: AppColors.textPrimary,
//                     ),
//                     decoration: InputDecoration(
//                       border: InputBorder.none,
//                       hintText: 'Search by name, brand or model...',
//                       hintStyle: TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: 13,
//                         color: AppColors.textMuted.withOpacity(0.7),
//                       ),
//                       isDense: true,
//                       contentPadding: const EdgeInsets.symmetric(vertical: 12),
//                     ),
//                   ),
//                 ),
//                 if (_searchController.text.isNotEmpty)
//                   GestureDetector(
//                     onTap: () => _searchController.clear(),
//                     child: const Icon(
//                       Icons.close,
//                       size: 16,
//                       color: AppColors.textMuted,
//                     ),
//                   ),
//               ],
//             ),
//           ),

//           const SizedBox(height: 12),

//           // Dropdowns
//           Row(
//             children: [
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'Category',
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: 11,
//                         fontWeight: FontWeight.w600,
//                         color: AppColors.textSecond,
//                       ),
//                     ),
//                     const SizedBox(height: 5),
//                     _filterDropdown<String>(
//                       value: _selectedCategory,
//                       items: _categories
//                           .map(
//                             (c) => DropdownMenuItem(
//                               value: c,
//                               child: Text(
//                                 c,
//                                 style: const TextStyle(
//                                   fontFamily: 'Poppins',
//                                   fontSize: 12,
//                                 ),
//                                 overflow: TextOverflow.ellipsis,
//                               ),
//                             ),
//                           )
//                           .toList(),
//                       onChanged: (v) {
//                         setState(() => _selectedCategory = v ?? 'All');
//                         _applyFilters();
//                       },
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'Status',
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: 11,
//                         fontWeight: FontWeight.w600,
//                         color: AppColors.textSecond,
//                       ),
//                     ),
//                     const SizedBox(height: 5),
//                     _filterDropdown<String>(
//                       value: _selectedAvailability,
//                       items: _availabilityOptions
//                           .map(
//                             (a) => DropdownMenuItem(
//                               value: a,
//                               child: Text(
//                                 a,
//                                 style: const TextStyle(
//                                   fontFamily: 'Poppins',
//                                   fontSize: 12,
//                                 ),
//                                 overflow: TextOverflow.ellipsis,
//                               ),
//                             ),
//                           )
//                           .toList(),
//                       onChanged: (v) {
//                         setState(() => _selectedAvailability = v ?? 'All');
//                         _applyFilters();
//                       },
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _filterDropdown<T>({
//     required T value,
//     required List<DropdownMenuItem<T>> items,
//     required ValueChanged<T?> onChanged,
//   }) => DropdownButtonFormField<T>(
//     value: value,
//     isExpanded: true,
//     dropdownColor: Colors.white,
//     style: const TextStyle(
//       fontFamily: 'Poppins',
//       fontSize: 12,
//       color: AppColors.textPrimary,
//     ),
//     decoration: InputDecoration(
//       isDense: true,
//       filled: true,
//       fillColor: AppColors.bgItem,
//       contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(8),
//         borderSide: BorderSide.none,
//       ),
//       enabledBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(8),
//         borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(8),
//         borderSide: BorderSide(color: AppColors.accentBlue.withOpacity(0.4)),
//       ),
//     ),
//     items: items,
//     onChanged: onChanged,
//   );

//   Widget _buildToolsList() {
//     if (_filteredTools.isEmpty) {
//       return Container(
//         width: double.infinity,
//         margin: const EdgeInsets.all(16),
//         padding: const EdgeInsets.symmetric(vertical: 60),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(14),
//         ),
//         child: Column(
//           children: [
//             ShaderMask(
//               shaderCallback: (b) => AppColors.gradient.createShader(b),
//               child: const Icon(
//                 Icons.build_outlined,
//                 size: 44,
//                 color: Colors.white,
//               ),
//             ),
//             const SizedBox(height: 12),
//             const Text(
//               'No tools found',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 14,
//                 fontWeight: FontWeight.w600,
//                 color: AppColors.textPrimary,
//               ),
//             ),
//             const SizedBox(height: 4),
//             const Text(
//               'Try adjusting your search or filters.',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 12,
//                 color: AppColors.textMuted,
//               ),
//             ),
//           ],
//         ),
//       );
//     }

//     return ListView.builder(
//       padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
//       itemCount: _filteredTools.length,
//       itemBuilder: (context, index) {
//         return Padding(
//           padding: const EdgeInsets.only(bottom: 12),
//           child: _buildToolCard(_filteredTools[index]),
//         );
//       },
//     );
//   }

//   Widget _buildToolCard(Map<String, dynamic> tool) {
//     final conditionColor = _getStatusColor(tool['conditionStatus']);

//     return GestureDetector(
//       onTap: () async {
//         await Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (context) => ToolDetailsPage(toolId: tool['_id']),
//           ),
//         );
//         _loadTools();
//       },
//       child: Container(
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(color: AppColors.borderColor.withOpacity(0.12)),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.03),
//               blurRadius: 8,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: IntrinsicHeight(
//           child: Row(
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: [
//               // Left accent bar
//               Container(
//                 width: 4,
//                 decoration: BoxDecoration(
//                   color: AppColors.accentBlue,
//                   borderRadius: const BorderRadius.only(
//                     topLeft: Radius.circular(16),
//                     bottomLeft: Radius.circular(16),
//                   ),
//                 ),
//               ),

//               Expanded(
//                 child: Padding(
//                   padding: const EdgeInsets.all(12),
//                   child: Row(
//                     children: [
//                       // Tool image
//                       Container(
//                         width: 56,
//                         height: 56,
//                         decoration: BoxDecoration(
//                           color: AppColors.bgItem,
//                           borderRadius: BorderRadius.circular(12),
//                           border: Border.all(
//                             color: AppColors.borderColor.withOpacity(0.15),
//                           ),
//                         ),
//                         child:
//                             tool['toolImages'] != null &&
//                                 (tool['toolImages'] as List).isNotEmpty
//                             ? ClipRRect(
//                                 borderRadius: BorderRadius.circular(12),
//                                 child: Image.network(
//                                   tool['toolImages'][0]['url'],
//                                   fit: BoxFit.cover,
//                                   errorBuilder: (_, __, ___) => Icon(
//                                     Icons.build_outlined,
//                                     size: 24,
//                                     color: AppColors.accentBlue.withOpacity(
//                                       0.5,
//                                     ),
//                                   ),
//                                 ),
//                               )
//                             : Icon(
//                                 Icons.build_outlined,
//                                 size: 24,
//                                 color: AppColors.accentBlue.withOpacity(0.5),
//                               ),
//                       ),

//                       const SizedBox(width: 12),

//                       // Details
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               tool['toolName'] ?? 'Unknown Tool',
//                               style: const TextStyle(
//                                 fontFamily: 'Poppins',
//                                 fontSize: 13,
//                                 fontWeight: FontWeight.w700,
//                                 color: AppColors.textPrimary,
//                               ),
//                               maxLines: 1,
//                               overflow: TextOverflow.ellipsis,
//                             ),
//                             const SizedBox(height: 3),
//                             Row(
//                               children: [
//                                 const Icon(
//                                   Icons.business_outlined,
//                                   size: 10,
//                                   color: AppColors.textMuted,
//                                 ),
//                                 const SizedBox(width: 3),
//                                 Flexible(
//                                   child: Text(
//                                     '${tool['brand'] ?? 'Unknown'} · ${tool['modelNumber'] ?? 'N/A'}',
//                                     style: const TextStyle(
//                                       fontFamily: 'Poppins',
//                                       fontSize: 10,
//                                       color: AppColors.textMuted,
//                                     ),
//                                     maxLines: 1,
//                                     overflow: TextOverflow.ellipsis,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(height: 8),
//                             Row(
//                               children: [
//                                 // Condition badge
//                                 Container(
//                                   padding: const EdgeInsets.symmetric(
//                                     horizontal: 8,
//                                     vertical: 3,
//                                   ),
//                                   decoration: BoxDecoration(
//                                     color: conditionColor.withOpacity(0.1),
//                                     borderRadius: BorderRadius.circular(6),
//                                   ),
//                                   child: Text(
//                                     tool['conditionStatus'] ?? 'Good',
//                                     style: TextStyle(
//                                       fontFamily: 'Poppins',
//                                       fontSize: 9,
//                                       fontWeight: FontWeight.w600,
//                                       color: conditionColor,
//                                     ),
//                                   ),
//                                 ),
//                                 const SizedBox(width: 6),
//                                 // Category badge
//                                 Container(
//                                   padding: const EdgeInsets.symmetric(
//                                     horizontal: 8,
//                                     vertical: 3,
//                                   ),
//                                   decoration: BoxDecoration(
//                                     color: AppColors.accentBlue.withOpacity(
//                                       0.08,
//                                     ),
//                                     borderRadius: BorderRadius.circular(6),
//                                   ),
//                                   child: Text(
//                                     tool['toolCategory'] ?? 'General',
//                                     style: const TextStyle(
//                                       fontFamily: 'Poppins',
//                                       fontSize: 9,
//                                       fontWeight: FontWeight.w600,
//                                       color: AppColors.accentBlue,
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//                       ),

//                       // Arrow
//                       Container(
//                         width: 30,
//                         height: 30,
//                         decoration: BoxDecoration(
//                           color: AppColors.accentBlue.withOpacity(0.08),
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: const Icon(
//                           Icons.chevron_right_rounded,
//                           color: AppColors.accentBlue,
//                           size: 18,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Color _getStatusColor(String? status) {
//     switch (status?.toLowerCase()) {
//       case 'damaged':
//         return const Color(0xFFEF4444);
//       case 'maintenance':
//         return const Color(0xFFF59E0B);
//       default:
//         return const Color(0xFF10B981);
//     }
//   }
// }
import 'package:flutter/material.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/tools/tool_master_service.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/views/tools/register_tool_page.dart';
import 'package:vertical_living/views/tools/tool_placeholder_screens.dart'
    hide ToolDetailsPage;
import 'package:vertical_living/views/tools/tool_detail_page.dart';

class ToolMasterPage extends StatefulWidget {
  final Organization organization;
  final UserRole userRole;

  const ToolMasterPage({
    Key? key,
    required this.organization,
    required this.userRole,
  }) : super(key: key);

  @override
  State<ToolMasterPage> createState() => _ToolMasterPageState();
}

class _ToolMasterPageState extends State<ToolMasterPage> {
  List<Map<String, dynamic>> _tools = [];
  List<Map<String, dynamic>> _filteredTools = [];
  bool _isLoading = true;

  // Track which tool IDs are currently being deleted
  final Set<String> _deletingIds = {};

  final _searchController = TextEditingController();
  String _selectedCategory = 'All';
  String _selectedAvailability = 'All';

  final List<String> _categories = [
    'All',
    'Carpentry',
    'Tiling',
    'Electrical',
    'Plumbing',
    'False ceiling',
    'Painting',
    'Finishing',
    'Measurement',
    'Hand Tools',
    'Power Tools',
    'Safety',
    'Cleaning',
    'Other',
  ];
  final List<String> _availabilityOptions = [
    'All',
    'Available',
    'In Use',
    'Damaged',
    'Maintenance',
  ];

  @override
  void initState() {
    super.initState();
    _loadTools();
    _searchController.addListener(_applyFilters);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadTools() async {
    setState(() => _isLoading = true);
    try {
      final response = await ToolMasterService.getAllTools(
        organizationId: widget.organization.id,
      );
      if (response['ok'] == true) {
        setState(() {
          _tools = List<Map<String, dynamic>>.from(response['data'] ?? []);
          _applyFilters();
        });
      } else {
        ToastHelper.showError(response['message'] ?? 'Failed to load tools');
      }
    } catch (e) {
      ToastHelper.showError('Failed to load tools');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _applyFilters() {
    final q = _searchController.text.toLowerCase();
    setState(() {
      _filteredTools = _tools.where((tool) {
        final name = (tool['toolName'] ?? '').toLowerCase();
        final brand = (tool['brand'] ?? '').toLowerCase();
        final model = (tool['modelNumber'] ?? '').toLowerCase();
        final category = tool['toolCategory'] ?? '';
        final availability = tool['availabilityStatus'] ?? '';

        final matchesSearch =
            name.contains(q) || brand.contains(q) || model.contains(q);
        final matchesCategory =
            _selectedCategory == 'All' || category == _selectedCategory;
        final matchesAvailability =
            _selectedAvailability == 'All' ||
            availability == _selectedAvailability;

        return matchesSearch && matchesCategory && matchesAvailability;
      }).toList();
    });
  }

  // ── Delete ─────────────────────────────────────────────────────────────────

  Future<void> _deleteTool(Map<String, dynamic> tool) async {
    final toolId = tool['_id']?.toString() ?? '';
    final toolName = tool['toolName'] ?? 'this tool';

    // Confirm dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.delete_outline,
                color: Color(0xFFEF4444),
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Delete Tool',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        content: RichText(
          text: TextSpan(
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              color: AppColors.textSecond,
              height: 1.5,
            ),
            children: [
              const TextSpan(text: 'Are you sure you want to delete '),
              TextSpan(
                text: toolName,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const TextSpan(text: '? This action cannot be undone.'),
            ],
          ),
        ),
        actionsPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        actions: [
          GestureDetector(
            onTap: () => Navigator.pop(ctx, false),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              decoration: BoxDecoration(
                color: AppColors.bgItem,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.borderColor.withOpacity(0.3),
                ),
              ),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecond,
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.pop(ctx, true),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Delete',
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
    );

    if (confirmed != true) return;

    setState(() => _deletingIds.add(toolId));
    try {
      final res = await ToolMasterService.deleteTool(toolId);
      if (res['ok'] == true) {
        ToastHelper.showSuccess('Tool deleted successfully');
        setState(() {
          _tools.removeWhere((t) => t['_id'] == toolId);
          _applyFilters();
        });
      } else {
        ToastHelper.showError(res['message'] ?? 'Failed to delete tool');
      }
    } catch (e) {
      debugPrint('Delete error: $e');
      ToastHelper.showError('Failed to delete tool');
    } finally {
      setState(() => _deletingIds.remove(toolId));
    }
  }

  // ══════════════════════════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.bgItem,
    appBar: AppBar(
      backgroundColor: AppColors.bgItem,
      elevation: 0,
      titleSpacing: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: AppColors.textSecond),
        onPressed: () => Navigator.pop(context),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Tool Master',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          ShaderMask(
            shaderCallback: (b) => AppColors.gradient.createShader(b),
            child: const Text(
              'Centralized registry for all tools',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                color: Colors.white,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    ),
    floatingActionButton: FloatingActionButton(
      onPressed: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                RegisterToolPages(organization: widget.organization),
          ),
        );
        _loadTools();
      },
      backgroundColor: AppColors.accentBlue,
      child: const Icon(Icons.add, color: Colors.white),
    ),
    body: _isLoading
        ? const Center(
            child: CircularProgressIndicator(color: AppColors.accentBlue),
          )
        : Column(
            children: [
              _filtersSection(),
              Expanded(child: _toolsList()),
            ],
          ),
  );

  // ── Filters ────────────────────────────────────────────────────────────────

  Widget _filtersSection() => Container(
    margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
    padding: const EdgeInsets.all(14),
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
      children: [
        // Search bar
        Container(
          decoration: BoxDecoration(
            color: AppColors.bgItem,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          child: Row(
            children: [
              ShaderMask(
                shaderCallback: (b) => AppColors.gradient.createShader(b),
                child: const Icon(Icons.search, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _searchController,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Search by name, brand or model...',
                    hintStyle: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      color: AppColors.textMuted.withOpacity(0.7),
                    ),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              if (_searchController.text.isNotEmpty)
                GestureDetector(
                  onTap: () => _searchController.clear(),
                  child: const Icon(
                    Icons.close,
                    size: 16,
                    color: AppColors.textMuted,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Category + Status dropdowns
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Category',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecond,
                    ),
                  ),
                  const SizedBox(height: 5),
                  _filterDrop<String>(
                    value: _selectedCategory,
                    items: _categories
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Text(
                              c,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      setState(() => _selectedCategory = v ?? 'All');
                      _applyFilters();
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Status',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecond,
                    ),
                  ),
                  const SizedBox(height: 5),
                  _filterDrop<String>(
                    value: _selectedAvailability,
                    items: _availabilityOptions
                        .map(
                          (a) => DropdownMenuItem(
                            value: a,
                            child: Text(
                              a,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      setState(() => _selectedAvailability = v ?? 'All');
                      _applyFilters();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _filterDrop<T>({
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) => DropdownButtonFormField<T>(
    value: value,
    isExpanded: true,
    dropdownColor: Colors.white,
    style: const TextStyle(
      fontFamily: 'Poppins',
      fontSize: 12,
      color: AppColors.textPrimary,
    ),
    decoration: InputDecoration(
      isDense: true,
      filled: true,
      fillColor: AppColors.bgItem,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppColors.accentBlue.withOpacity(0.4)),
      ),
    ),
    items: items,
    onChanged: onChanged,
  );

  // ── Tools list ─────────────────────────────────────────────────────────────

  Widget _toolsList() {
    if (_filteredTools.isEmpty) {
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.symmetric(vertical: 60),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            ShaderMask(
              shaderCallback: (b) => AppColors.gradient.createShader(b),
              child: const Icon(
                Icons.build_outlined,
                size: 44,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'No tools found',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Try adjusting your search or filters.',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
      itemCount: _filteredTools.length,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _toolCard(_filteredTools[i]),
      ),
    );
  }

  // ── Tool card ──────────────────────────────────────────────────────────────

  Widget _toolCard(Map<String, dynamic> tool) {
    final toolId = tool['_id']?.toString() ?? '';
    final conditionColor = _statusColor(tool['conditionStatus']);
    final isDeleting = _deletingIds.contains(toolId);

    return GestureDetector(
      onTap: isDeleting
          ? null
          : () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ToolDetailsPage(toolId: toolId),
                ),
              );
              _loadTools();
            },
      child: AnimatedOpacity(
        opacity: isDeleting ? 0.5 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderColor.withOpacity(0.12)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Left accent bar
                Container(
                  width: 4,
                  decoration: BoxDecoration(
                    color: AppColors.accentBlue,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      bottomLeft: Radius.circular(16),
                    ),
                  ),
                ),

                // Content
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        // Tool image / icon
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: AppColors.bgItem,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.borderColor.withOpacity(0.15),
                            ),
                          ),
                          child:
                              tool['toolImages'] != null &&
                                  (tool['toolImages'] as List).isNotEmpty
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.network(
                                    tool['toolImages'][0]['url'],
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Icon(
                                      Icons.build_outlined,
                                      size: 24,
                                      color: AppColors.accentBlue.withOpacity(
                                        0.5,
                                      ),
                                    ),
                                  ),
                                )
                              : Icon(
                                  Icons.build_outlined,
                                  size: 24,
                                  color: AppColors.accentBlue.withOpacity(0.5),
                                ),
                        ),

                        const SizedBox(width: 12),

                        // Name / brand / badges
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tool['toolName'] ?? 'Unknown Tool',
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.business_outlined,
                                    size: 10,
                                    color: AppColors.textMuted,
                                  ),
                                  const SizedBox(width: 3),
                                  Flexible(
                                    child: Text(
                                      '${tool['brand'] ?? 'Unknown'} · ${tool['modelNumber'] ?? 'N/A'}',
                                      style: const TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 10,
                                        color: AppColors.textMuted,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  _badge(
                                    tool['conditionStatus'] ?? 'Good',
                                    conditionColor,
                                  ),
                                  const SizedBox(width: 6),
                                  _badge(
                                    tool['toolCategory'] ?? 'General',
                                    AppColors.accentBlue,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 8),

                        // Action buttons column
                        Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Navigate arrow
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: AppColors.accentBlue.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.accentBlue,
                                size: 18,
                              ),
                            ),
                            const SizedBox(height: 6),
                            // Delete button
                            GestureDetector(
                              onTap: isDeleting
                                  ? null
                                  : () => _deleteTool(tool),
                              child: Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFFEF4444,
                                  ).withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: isDeleting
                                    ? const Padding(
                                        padding: EdgeInsets.all(7),
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Color(0xFFEF4444),
                                        ),
                                      )
                                    : const Icon(
                                        Icons.delete_outline,
                                        color: Color(0xFFEF4444),
                                        size: 16,
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _badge(String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      label,
      style: TextStyle(
        fontFamily: 'Poppins',
        fontSize: 9,
        fontWeight: FontWeight.w600,
        color: color,
      ),
    ),
  );

  Color _statusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'damaged':
        return const Color(0xFFEF4444);
      case 'maintenance':
        return const Color(0xFFF59E0B);
      default:
        return const Color(0xFF10B981);
    }
  }
}
