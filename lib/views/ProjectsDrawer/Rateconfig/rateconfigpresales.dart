// import 'package:flutter/material.dart';
// import 'package:vertical_living/services/RateConfiguration/materialrateconfig.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/utiils/responsive_helper.dart';

// class RateConfigPreSalesPage extends StatefulWidget {
//   final String organizationId;

//   const RateConfigPreSalesPage({Key? key, required this.organizationId})
//     : super(key: key);

//   @override
//   State<RateConfigPreSalesPage> createState() => _RateConfigPreSalesPageState();
// }

// class _RateConfigPreSalesPageState extends State<RateConfigPreSalesPage> {
//   final MaterialRateConfigService _service = MaterialRateConfigService();
//   final TextEditingController _searchController = TextEditingController();

//   List<Map<String, dynamic>> _categories = [];
//   List<Map<String, dynamic>> _filtered = [];
//   bool _isLoading = true;
//   bool _isGrid = true;
//   String _error = '';

//   @override
//   void initState() {
//     super.initState();
//     _loadCategories();
//     _searchController.addListener(_onSearch);
//   }

//   @override
//   void dispose() {
//     _searchController.dispose();
//     super.dispose();
//   }

//   void _onSearch() {
//     final q = _searchController.text.toLowerCase();
//     setState(() {
//       _filtered = q.isEmpty
//           ? List.from(_categories)
//           : _categories
//                 .where(
//                   (c) => (c['name'] ?? '').toString().toLowerCase().contains(q),
//                 )
//                 .toList();
//     });
//   }

//   // NOTE: Uses getPresalesCategories (v1/presales module-scoped endpoint)
//   // instead of the generic getCategories, since this page is specifically
//   // the Presales rate-config view.
//   Future<void> _loadCategories() async {
//     setState(() {
//       _isLoading = true;
//       _error = '';
//     });
//     try {
//       final data = await _service.getPreSalesCategories(widget.organizationId);
//       setState(() {
//         _categories = data.whereType<Map<String, dynamic>>().toList();
//         _filtered = List.from(_categories);
//         _isLoading = false;
//       });
//     } catch (e) {
//       setState(() {
//         _error = e.toString();
//         _isLoading = false;
//       });
//     }
//   }

//   Future<void> _deleteCategory(String categoryId, String name) async {
//     final r = ResponsiveHelper(context);
//     final confirm = await showDialog<bool>(
//       context: context,
//       builder: (_) => AlertDialog(
//         backgroundColor: AppColors.bgCard,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         title: Text(
//           'Delete "$name"?',
//           style: TextStyle(
//             fontFamily: 'Poppins',
//             fontWeight: FontWeight.w600,
//             color: AppColors.textPrimary,
//             fontSize: r.sp(16),
//           ),
//         ),
//         content: Text(
//           'This will permanently delete the category and all its items.',
//           style: TextStyle(
//             fontFamily: 'Poppins',
//             color: AppColors.textSecond,
//             fontSize: r.sp(13),
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context, false),
//             child: Text(
//               'Cancel',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 color: AppColors.textMuted,
//                 fontSize: r.sp(13),
//               ),
//             ),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.red,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(8),
//               ),
//             ),
//             onPressed: () => Navigator.pop(context, true),
//             child: Text(
//               'Delete',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 color: Colors.white,
//                 fontWeight: FontWeight.w600,
//                 fontSize: r.sp(13),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//     if (confirm != true) return;
//     try {
//       await _service.deleteCategory(categoryId);
//       _showSnack('Category deleted successfully', isError: false);
//       _loadCategories();
//     } catch (e) {
//       _showSnack('Failed to delete: $e');
//     }
//   }

//   void _showSnack(String msg, {bool isError = true}) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         backgroundColor: isError ? Colors.red : Colors.green.shade600,
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//         content: Text(
//           msg,
//           style: const TextStyle(fontFamily: 'Poppins', color: Colors.white),
//         ),
//       ),
//     );
//   }

//   void _openCreateDialog() async {
//     final created = await showDialog<bool>(
//       context: context,
//       barrierDismissible: false,
//       builder: (_) => _CategoryDialog(
//         organizationId: widget.organizationId,
//         service: _service,
//       ),
//     );
//     if (created == true) _loadCategories();
//   }

//   void _openEditDialog(Map<String, dynamic> category) async {
//     final updated = await showDialog<bool>(
//       context: context,
//       barrierDismissible: false,
//       builder: (_) => _CategoryDialog(
//         organizationId: widget.organizationId,
//         service: _service,
//         existingCategory: category,
//       ),
//     );
//     if (updated == true) _loadCategories();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);
//     return Scaffold(
//       backgroundColor: AppColors.bgMain,
//       body: SafeArea(
//         child: Column(
//           children: [
//             _buildTopBar(r),
//             _buildToolbar(r),
//             Divider(height: 1, color: AppColors.borderColor.withOpacity(0.2)),
//             Expanded(child: _buildBody(r)),
//           ],
//         ),
//       ),
//     );
//   }

//   // ── Top bar: back + title ──────────────────────────────────────────────────
//   Widget _buildTopBar(ResponsiveHelper r) {
//     return Container(
//       color: AppColors.bgSurface,
//       padding: EdgeInsets.symmetric(horizontal: r.gap(8), vertical: r.gap(10)),
//       child: Row(
//         children: [
//           IconButton(
//             icon: Icon(
//               Icons.arrow_back_ios_new_rounded,
//               color: AppColors.textPrimary,
//               size: r.sp(20),
//             ),
//             onPressed: () => Navigator.pop(context),
//             padding: EdgeInsets.zero,
//             constraints: const BoxConstraints(),
//           ),
//           SizedBox(width: r.gap(8)),
//           Container(
//             padding: EdgeInsets.all(r.gap(6)),
//             decoration: BoxDecoration(
//               gradient: AppColors.gradient,
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Icon(
//               Icons.settings_outlined,
//               color: Colors.white,
//               size: r.sp(16),
//             ),
//           ),
//           SizedBox(width: r.gap(8)),
//           Expanded(
//             child: Text(
//               'Rate Config — Pre Sales',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontWeight: FontWeight.w700,
//                 color: AppColors.textPrimary,
//                 fontSize: r.sp(15),
//               ),
//               overflow: TextOverflow.ellipsis,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── Toolbar: search + toggle + create ─────────────────────────────────────
//   Widget _buildToolbar(ResponsiveHelper r) {
//     return Container(
//       color: AppColors.bgSurface,
//       padding: EdgeInsets.fromLTRB(r.gap(12), r.gap(8), r.gap(12), r.gap(10)),
//       child: Row(
//         children: [
//           // Search
//           Expanded(
//             child: SizedBox(
//               height: 38,
//               child: TextField(
//                 controller: _searchController,
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: r.sp(12),
//                   color: AppColors.textPrimary,
//                 ),
//                 decoration: InputDecoration(
//                   hintText: 'Search categories...',
//                   hintStyle: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: r.sp(11),
//                     color: AppColors.textMuted,
//                   ),
//                   prefixIcon: Icon(
//                     Icons.search,
//                     color: AppColors.textMuted,
//                     size: r.sp(16),
//                   ),
//                   filled: true,
//                   fillColor: AppColors.bgItem,
//                   contentPadding: const EdgeInsets.symmetric(vertical: 8),
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(8),
//                     borderSide: BorderSide(
//                       color: AppColors.borderColor.withOpacity(0.3),
//                     ),
//                   ),
//                   enabledBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(8),
//                     borderSide: BorderSide(
//                       color: AppColors.borderColor.withOpacity(0.3),
//                     ),
//                   ),
//                   focusedBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(8),
//                     borderSide: BorderSide(color: AppColors.accentBlue),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//           SizedBox(width: r.gap(8)),
//           // Grid / List toggle
//           Container(
//             height: 38,
//             decoration: BoxDecoration(
//               color: AppColors.bgItem,
//               borderRadius: BorderRadius.circular(8),
//               border: Border.all(color: AppColors.borderColor.withOpacity(0.3)),
//             ),
//             child: Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 _toggleBtn(Icons.grid_view_rounded, true, r),
//                 _toggleBtn(Icons.list_rounded, false, r),
//               ],
//             ),
//           ),
//           SizedBox(width: r.gap(8)),
//           // Create button
//           GestureDetector(
//             onTap: _openCreateDialog,
//             child: Container(
//               height: 38,
//               padding: EdgeInsets.symmetric(horizontal: r.gap(12)),
//               decoration: BoxDecoration(
//                 gradient: AppColors.gradient,
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(Icons.add, color: Colors.white, size: r.sp(16)),
//                   SizedBox(width: r.gap(4)),
//                   Text(
//                     r.isMobile ? 'New' : 'Create New Category',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       color: Colors.white,
//                       fontWeight: FontWeight.w600,
//                       fontSize: r.sp(12),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _toggleBtn(IconData icon, bool isGridMode, ResponsiveHelper r) {
//     final active = _isGrid == isGridMode;
//     return GestureDetector(
//       onTap: () => setState(() => _isGrid = isGridMode),
//       child: Container(
//         width: 36,
//         height: 36,
//         decoration: BoxDecoration(
//           color: active ? AppColors.accentBlue : Colors.transparent,
//           borderRadius: BorderRadius.circular(7),
//         ),
//         child: Icon(
//           icon,
//           color: active ? Colors.white : AppColors.textMuted,
//           size: r.sp(18),
//         ),
//       ),
//     );
//   }

//   // ── Body ──────────────────────────────────────────────────────────────────
//   Widget _buildBody(ResponsiveHelper r) {
//     if (_isLoading) {
//       return const Center(
//         child: CircularProgressIndicator(color: AppColors.accentBlue),
//       );
//     }
//     if (_error.isNotEmpty) {
//       return Center(
//         child: Padding(
//           padding: EdgeInsets.all(r.gap(24)),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Icon(Icons.error_outline, color: Colors.red, size: r.sp(48)),
//               SizedBox(height: r.gap(12)),
//               Text(
//                 _error,
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   color: AppColors.textSecond,
//                   fontSize: r.sp(13),
//                 ),
//               ),
//               SizedBox(height: r.gap(16)),
//               GestureDetector(
//                 onTap: _loadCategories,
//                 child: Container(
//                   padding: EdgeInsets.symmetric(
//                     horizontal: r.gap(24),
//                     vertical: r.gap(10),
//                   ),
//                   decoration: BoxDecoration(
//                     gradient: AppColors.gradient,
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Text(
//                     'Retry',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       color: Colors.white,
//                       fontWeight: FontWeight.w600,
//                       fontSize: r.sp(13),
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
//     }
//     if (_filtered.isEmpty) {
//       return _buildEmptyState(r);
//     }
//     return RefreshIndicator(
//       color: AppColors.accentBlue,
//       onRefresh: _loadCategories,
//       child: _isGrid ? _buildGrid(r) : _buildList(r),
//     );
//   }

//   Widget _buildEmptyState(ResponsiveHelper r) {
//     return Center(
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(
//             Icons.category_outlined,
//             color: AppColors.textMuted,
//             size: r.sp(52),
//           ),
//           SizedBox(height: r.gap(12)),
//           Text(
//             'No categories yet',
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               color: AppColors.textSecond,
//               fontWeight: FontWeight.w600,
//               fontSize: r.sp(16),
//             ),
//           ),
//           SizedBox(height: r.gap(6)),
//           Text(
//             'Tap "New" to create your first category',
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               color: AppColors.textMuted,
//               fontSize: r.sp(12),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildGrid(ResponsiveHelper r) {
//     return GridView.builder(
//       padding: EdgeInsets.all(r.gap(16)),
//       gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//         crossAxisCount: r.getGridCrossAxisCount(),
//         crossAxisSpacing: r.gap(12),
//         mainAxisSpacing: r.gap(12),
//         childAspectRatio: r.isMobile ? 1.8 : 2.2,
//       ),
//       itemCount: _filtered.length,
//       itemBuilder: (_, i) => _CategoryCard(
//         category: _filtered[i],
//         r: r,
//         onDelete: () => _deleteCategory(
//           _filtered[i]['_id']?.toString() ?? '',
//           _filtered[i]['name'] ?? '',
//         ),
//         onEdit: () => _openEditDialog(_filtered[i]),
//         onView: () {
//           // TODO: Navigate to RateConfigItemsPage
//         },
//       ),
//     );
//   }

//   Widget _buildList(ResponsiveHelper r) {
//     return ListView.separated(
//       padding: EdgeInsets.all(r.gap(16)),
//       itemCount: _filtered.length,
//       separatorBuilder: (_, __) => SizedBox(height: r.gap(10)),
//       itemBuilder: (_, i) => _CategoryCard(
//         category: _filtered[i],
//         r: r,
//         onDelete: () => _deleteCategory(
//           _filtered[i]['_id']?.toString() ?? '',
//           _filtered[i]['name'] ?? '',
//         ),
//         onEdit: () => _openEditDialog(_filtered[i]),
//         onView: () {
//           // TODO: Navigate to RateConfigItemsPage
//         },
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────────────────────
// // Category Card — extracted widget so layout is clean
// //
// // FIX #1: Removed `const Spacer()` from the inner Column. Spacer() is an
// // Expanded widget — it requires a *bounded* height to expand into. Inside a
// // ListView.separated/GridView.builder item, the Column gets an unbounded
// // height (0..Infinity) so it can size itself to its content. That mismatch
// // threw "RenderFlex children have non-zero flex but incoming height
// // constraints are unbounded", which made every card fail to lay out and
// // rendered the whole list/grid as blank. Replaced with a fixed SizedBox gap.
// //
// // FIX #2: The card's outer Container previously combined a non-uniform
// // Border (blue left accent + gray top/right/bottom) with a borderRadius,
// // which Flutter doesn't support ("A borderRadius can only be given on
// // borders with uniform colors"). Reworked using ClipRRect + IntrinsicHeight
// // + a Row, with a separate solid-color Container as the left accent strip
// // and a uniform border on the content container.
// // ─────────────────────────────────────────────────────────────────────────────

// class _CategoryCard extends StatelessWidget {
//   final Map<String, dynamic> category;
//   final ResponsiveHelper r;
//   final VoidCallback onDelete;
//   final VoidCallback onEdit;
//   final VoidCallback onView;

//   const _CategoryCard({
//     required this.category,
//     required this.r,
//     required this.onDelete,
//     required this.onEdit,
//     required this.onView,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final name = category['name']?.toString() ?? 'Unnamed';
//     final rawFields = category['fields'] as List?;
//     final fields =
//         rawFields
//             ?.map((f) => (f['key'] ?? '').toString())
//             .where((k) => k.isNotEmpty)
//             .join(', ') ??
//         '';
//     final isProductSpecific = category['isProductSpecific'] == true;

//     return ClipRRect(
//       borderRadius: BorderRadius.circular(12),
//       child: DecoratedBox(
//         decoration: BoxDecoration(
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.04),
//               blurRadius: 6,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: IntrinsicHeight(
//           child: Row(
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: [
//               // Left accent strip
//               Container(width: 3, color: AppColors.accentBlue),
//               // Main content
//               Expanded(
//                 child: Container(
//                   decoration: BoxDecoration(
//                     color: AppColors.bgSurface,
//                     border: Border(
//                       top: BorderSide(
//                         color: AppColors.borderColor.withOpacity(0.25),
//                       ),
//                       right: BorderSide(
//                         color: AppColors.borderColor.withOpacity(0.25),
//                       ),
//                       bottom: BorderSide(
//                         color: AppColors.borderColor.withOpacity(0.25),
//                       ),
//                     ),
//                   ),
//                   padding: EdgeInsets.all(r.gap(12)),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       // Row 1: name + delete icon
//                       Row(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Expanded(
//                             child: Text(
//                               name,
//                               style: TextStyle(
//                                 fontFamily: 'Poppins',
//                                 fontWeight: FontWeight.w600,
//                                 color: AppColors.accentBlue,
//                                 fontSize: r.sp(13),
//                               ),
//                               overflow: TextOverflow.ellipsis,
//                               maxLines: 1,
//                             ),
//                           ),
//                           SizedBox(width: r.gap(4)),
//                           GestureDetector(
//                             onTap: onDelete,
//                             child: Icon(
//                               Icons.delete_outline_rounded,
//                               color: Colors.red,
//                               size: r.sp(18),
//                             ),
//                           ),
//                         ],
//                       ),

//                       // Product Specific badge
//                       if (isProductSpecific) ...[
//                         SizedBox(height: r.gap(4)),
//                         Container(
//                           padding: EdgeInsets.symmetric(
//                             horizontal: r.gap(6),
//                             vertical: 2,
//                           ),
//                           decoration: BoxDecoration(
//                             color: AppColors.accentBlue.withOpacity(0.1),
//                             borderRadius: BorderRadius.circular(4),
//                           ),
//                           child: Text(
//                             'Product Specific',
//                             style: TextStyle(
//                               fontFamily: 'Poppins',
//                               fontSize: r.sp(9),
//                               color: AppColors.accentBlue,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                         ),
//                       ],

//                       SizedBox(height: r.gap(6)),

//                       // Fields preview
//                       if (fields.isNotEmpty)
//                         RichText(
//                           maxLines: 2,
//                           overflow: TextOverflow.ellipsis,
//                           text: TextSpan(
//                             children: [
//                               TextSpan(
//                                 text: 'FIELDS:  ',
//                                 style: TextStyle(
//                                   fontFamily: 'Poppins',
//                                   fontWeight: FontWeight.w700,
//                                   fontSize: r.sp(9),
//                                   color: AppColors.textMuted,
//                                   letterSpacing: 0.4,
//                                 ),
//                               ),
//                               TextSpan(
//                                 text: fields,
//                                 style: TextStyle(
//                                   fontFamily: 'Poppins',
//                                   fontSize: r.sp(10),
//                                   color: AppColors.textSecond,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),

//                       // FIX #1: was `const Spacer()` — caused unbounded-height
//                       // RenderFlex crash inside ListView/GridView items.
//                       SizedBox(height: r.gap(10)),

//                       // Edit + View buttons
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.end,
//                         children: [
//                           _actionBtn(
//                             label: 'Edit',
//                             icon: Icons.edit_outlined,
//                             filled: false,
//                             onTap: onEdit,
//                             r: r,
//                           ),
//                           SizedBox(width: r.gap(8)),
//                           _actionBtn(
//                             label: 'View',
//                             icon: Icons.remove_red_eye_outlined,
//                             filled: true,
//                             onTap: onView,
//                             r: r,
//                           ),
//                         ],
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

//   Widget _actionBtn({
//     required String label,
//     required IconData icon,
//     required bool filled,
//     required VoidCallback onTap,
//     required ResponsiveHelper r,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: EdgeInsets.symmetric(horizontal: r.gap(8), vertical: r.gap(4)),
//         decoration: BoxDecoration(
//           color: filled ? AppColors.accentBlue : Colors.transparent,
//           borderRadius: BorderRadius.circular(6),
//           border: Border.all(color: AppColors.accentBlue),
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(
//               icon,
//               color: filled ? Colors.white : AppColors.accentBlue,
//               size: r.sp(12),
//             ),
//             SizedBox(width: r.gap(3)),
//             Text(
//               label,
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: r.sp(11),
//                 fontWeight: FontWeight.w500,
//                 color: filled ? Colors.white : AppColors.accentBlue,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────────────────────
// // Create / Edit Category Dialog
// // ─────────────────────────────────────────────────────────────────────────────

// const List<String> _kModules = ['All Modules', 'Materials', 'Presales'];
// const List<String> _kFieldTypes = ['text', 'number', 'dimension'];

// class _CategoryDialog extends StatefulWidget {
//   final String organizationId;
//   final MaterialRateConfigService service;
//   final Map<String, dynamic>? existingCategory;

//   const _CategoryDialog({
//     required this.organizationId,
//     required this.service,
//     this.existingCategory,
//   });

//   @override
//   State<_CategoryDialog> createState() => _CategoryDialogState();
// }

// class _CategoryDialogState extends State<_CategoryDialog> {
//   final TextEditingController _nameController = TextEditingController();
//   bool _isProductSpecific = false;
//   bool _isLoading = false;
//   List<Map<String, dynamic>> _fields = [];

//   bool get _isEdit => widget.existingCategory != null;

//   @override
//   void initState() {
//     super.initState();
//     if (_isEdit) {
//       final cat = widget.existingCategory!;
//       _nameController.text = cat['name'] ?? '';
//       _isProductSpecific = cat['isProductSpecific'] == true;
//       final rawFields = cat['fields'] as List?;
//       if (rawFields != null && rawFields.isNotEmpty) {
//         _fields = rawFields.map((f) {
//           final visibleIn =
//               (f['visibleIn'] as List?)?.map((e) => e.toString()).toList() ??
//               ['All Modules'];
//           return {
//             'key': f['key'] ?? '',
//             'type': _normalizeType(f['type']),
//             'visibleIn': visibleIn,
//           };
//         }).toList();
//       } else {
//         _fields = [_emptyField()];
//       }
//     } else {
//       _fields = [_emptyField()];
//     }
//   }

//   Map<String, dynamic> _emptyField() => {
//     'key': '',
//     'type': 'text',
//     'visibleIn': <String>['All Modules'],
//   };

//   /// Maps legacy/unexpected backend `type` values onto a value guaranteed
//   /// to exist in `_kFieldTypes`. Without this, a saved field with e.g.
//   /// `"type": "string"` would be passed straight into the type
//   /// DropdownButton's `value`, which throws:
//   ///   "There should be exactly one item with [DropdownButton]'s value...
//   ///    Either zero or 2 or more [DropdownMenuItem]s were detected with
//   ///    the same value"
//   /// because 'string' has zero matches in _kFieldTypes (text/number/dimension).
//   String _normalizeType(dynamic rawType) {
//     final t = (rawType ?? '').toString().trim().toLowerCase();
//     switch (t) {
//       case 'string':
//         return 'text';
//       case 'text':
//       case 'number':
//       case 'dimension':
//         return t;
//       default:
//         return 'text';
//     }
//   }

//   @override
//   void dispose() {
//     _nameController.dispose();
//     super.dispose();
//   }

//   void _toggleModule(int fieldIndex, String module) {
//     final current = List<String>.from(_fields[fieldIndex]['visibleIn'] as List);
//     if (module == 'All Modules') {
//       if (current.contains('All Modules')) {
//         setState(() => _fields[fieldIndex]['visibleIn'] = <String>[]);
//       } else {
//         setState(
//           () => _fields[fieldIndex]['visibleIn'] = List<String>.from(_kModules),
//         );
//       }
//     } else {
//       if (current.contains(module)) {
//         current.remove(module);
//         current.remove('All Modules');
//       } else {
//         current.add(module);
//         final nonAll = _kModules.where((m) => m != 'All Modules').toList();
//         if (nonAll.every((m) => current.contains(m))) {
//           current.add('All Modules');
//         }
//       }
//       setState(() => _fields[fieldIndex]['visibleIn'] = current);
//     }
//   }

//   Future<void> _submit() async {
//     final name = _nameController.text.trim();
//     if (name.isEmpty) {
//       _showSnack('Category name is required');
//       return;
//     }
//     if (_fields.any((f) => (f['key'] ?? '').toString().trim().isEmpty)) {
//       _showSnack('All field keys must be filled');
//       return;
//     }
//     setState(() => _isLoading = true);
//     final fieldPayload = _fields
//         .map(
//           (f) => {
//             'key': f['key'].toString().trim(),
//             'type': f['type'],
//             'visibleIn': f['visibleIn'],
//           },
//         )
//         .toList();
//     try {
//       if (_isEdit) {
//         await widget.service.updateCategory(
//           categoryId: widget.existingCategory!['_id'],
//           organizationId: widget.organizationId,
//           name: name,
//           fields: fieldPayload,
//           isProductSpecific: _isProductSpecific,
//         );
//       } else {
//         await widget.service.createCategory(
//           organizationId: widget.organizationId,
//           name: name,
//           fields: fieldPayload,
//           isProductSpecific: _isProductSpecific,
//         );
//       }
//       if (mounted) Navigator.pop(context, true);
//     } catch (e) {
//       setState(() => _isLoading = false);
//       _showSnack('Error: $e');
//     }
//   }

//   void _showSnack(String msg) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         backgroundColor: Colors.red,
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//         content: Text(
//           msg,
//           style: const TextStyle(fontFamily: 'Poppins', color: Colors.white),
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);
//     return Dialog(
//       backgroundColor: Colors.transparent,
//       insetPadding: EdgeInsets.symmetric(
//         horizontal: r.gap(16),
//         vertical: r.gap(24),
//       ),
//       child: Container(
//         width: r.getDialogWidth(),
//         constraints: r.getDialogConstraints(),
//         decoration: BoxDecoration(
//           color: AppColors.bgSurface,
//           borderRadius: BorderRadius.circular(20),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.12),
//               blurRadius: 24,
//               offset: const Offset(0, 8),
//             ),
//           ],
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             _buildHeader(r),
//             Flexible(
//               child: SingleChildScrollView(
//                 padding: EdgeInsets.fromLTRB(
//                   r.gap(16),
//                   r.gap(16),
//                   r.gap(16),
//                   r.gap(20),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _buildNameAndToggle(r),
//                     SizedBox(height: r.gap(10)),
//                     _buildWarningBanner(r),
//                     SizedBox(height: r.gap(8)),
//                     _buildDimensionTip(r),
//                     SizedBox(height: r.gap(14)),
//                     _buildColumnHeaders(r),
//                     SizedBox(height: r.gap(6)),
//                     ..._fields.asMap().entries.map(
//                       (e) => _buildFieldRow(e.key, r),
//                     ),
//                     SizedBox(height: r.gap(12)),
//                     _buildAddFieldBtn(r),
//                     SizedBox(height: r.gap(20)),
//                     _buildSubmitBtn(r),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildHeader(ResponsiveHelper r) {
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: r.gap(16), vertical: r.gap(14)),
//       decoration: BoxDecoration(
//         gradient: AppColors.gradient,
//         borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       child: Row(
//         children: [
//           Icon(Icons.category_outlined, color: Colors.white, size: r.sp(18)),
//           SizedBox(width: r.gap(10)),
//           Expanded(
//             child: Text(
//               _isEdit ? 'Edit Category Fields' : 'Create New Material Category',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontWeight: FontWeight.w700,
//                 color: Colors.white,
//                 fontSize: r.sp(14),
//               ),
//             ),
//           ),
//           GestureDetector(
//             onTap: () => Navigator.pop(context),
//             child: Icon(Icons.close, color: Colors.white70, size: r.sp(20)),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildNameAndToggle(ResponsiveHelper r) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Container(
//           decoration: BoxDecoration(
//             color: AppColors.bgItem,
//             borderRadius: BorderRadius.circular(10),
//             border: Border.all(color: AppColors.borderColor.withOpacity(0.3)),
//           ),
//           child: TextField(
//             controller: _nameController,
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: r.sp(13),
//               color: AppColors.textPrimary,
//             ),
//             decoration: InputDecoration(
//               hintText: 'Category name (e.g. Plywood)',
//               hintStyle: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: r.sp(12),
//                 color: AppColors.textMuted,
//               ),
//               border: InputBorder.none,
//               contentPadding: EdgeInsets.symmetric(
//                 horizontal: r.gap(14),
//                 vertical: r.gap(12),
//               ),
//             ),
//           ),
//         ),
//         SizedBox(height: r.gap(10)),
//         Row(
//           children: [
//             Text(
//               'Define Fields',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontWeight: FontWeight.w600,
//                 color: AppColors.textPrimary,
//                 fontSize: r.sp(13),
//               ),
//             ),
//             const Spacer(),
//             Transform.scale(
//               scale: 0.85,
//               child: Checkbox(
//                 value: _isProductSpecific,
//                 onChanged: (v) =>
//                     setState(() => _isProductSpecific = v ?? false),
//                 activeColor: AppColors.accentBlue,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(4),
//                 ),
//               ),
//             ),
//             Text(
//               'Product Specific',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: r.sp(12),
//                 color: AppColors.textSecond,
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }

//   Widget _buildWarningBanner(ResponsiveHelper r) {
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: r.gap(10), vertical: r.gap(8)),
//       decoration: BoxDecoration(
//         color: Colors.orange.withOpacity(0.08),
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: Colors.orange.withOpacity(0.35)),
//       ),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Icon(
//             Icons.warning_amber_rounded,
//             color: Colors.orange,
//             size: r.sp(14),
//           ),
//           SizedBox(width: r.gap(6)),
//           Expanded(
//             child: Text(
//               'Ensure keys are named accurately. Renaming a field key after data has been entered will delete the data.',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: r.sp(10),
//                 color: Colors.orange.shade700,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildDimensionTip(ResponsiveHelper r) {
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: r.gap(10), vertical: r.gap(8)),
//       decoration: BoxDecoration(
//         color: AppColors.accentBlue.withOpacity(0.07),
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: AppColors.accentBlue.withOpacity(0.25)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Icon(
//                 Icons.info_outline,
//                 color: AppColors.accentBlue,
//                 size: r.sp(12),
//               ),
//               SizedBox(width: r.gap(6)),
//               Text(
//                 'DIMENSION NAMING GUIDE:',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: r.sp(9),
//                   fontWeight: FontWeight.w700,
//                   color: AppColors.accentBlue,
//                   letterSpacing: 0.3,
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: r.gap(4)),
//           Text(
//             "Use an 'x' between Height and Width for automatic calculation.\nValid Formats: 7x6  or  7ft h x 6ft w  or  7h x 6w",
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: r.sp(10),
//               color: AppColors.accentBlue.withOpacity(0.85),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildColumnHeaders(ResponsiveHelper r) {
//     return Row(
//       children: [
//         Expanded(flex: 4, child: _colLabel('FIELD KEY', r)),
//         SizedBox(width: r.gap(6)),
//         Expanded(flex: 3, child: _colLabel('TYPE', r)),
//         SizedBox(width: r.gap(6)),
//         Expanded(flex: 3, child: _colLabel('VISIBLE IN\n(SELECT MODULES)', r)),
//         SizedBox(width: r.gap(6)),
//         SizedBox(width: r.sp(34)),
//       ],
//     );
//   }

//   Widget _colLabel(String text, ResponsiveHelper r) {
//     return Text(
//       text,
//       style: TextStyle(
//         fontFamily: 'Poppins',
//         fontSize: r.sp(9),
//         fontWeight: FontWeight.w700,
//         color: AppColors.textMuted,
//         letterSpacing: 0.4,
//       ),
//     );
//   }

//   Widget _buildFieldRow(int index, ResponsiveHelper r) {
//     final field = _fields[index];
//     final selected = List<String>.from(field['visibleIn'] as List? ?? []);
//     final displayLabel = selected.isEmpty
//         ? '0 Selected'
//         : selected.contains('All Modules')
//         ? 'All Selected'
//         : '${selected.length} Selected';

//     return Padding(
//       padding: EdgeInsets.only(bottom: r.gap(8)),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           Expanded(
//             flex: 4,
//             child: _styledTextInput(
//               hint: 'e.g: brand, sqft',
//               initialValue: field['key']?.toString() ?? '',
//               onChanged: (v) => setState(() => _fields[index]['key'] = v),
//               r: r,
//             ),
//           ),
//           SizedBox(width: r.gap(6)),
//           Expanded(flex: 3, child: _typeDropdown(index, r)),
//           SizedBox(width: r.gap(6)),
//           Expanded(flex: 3, child: _visibleInBtn(index, displayLabel, r)),
//           SizedBox(width: r.gap(6)),
//           GestureDetector(
//             onTap: () {
//               if (_fields.length > 1) {
//                 setState(() => _fields.removeAt(index));
//               }
//             },
//             child: Container(
//               width: r.sp(34),
//               height: r.sp(36),
//               decoration: BoxDecoration(
//                 color: Colors.red.shade50,
//                 borderRadius: BorderRadius.circular(7),
//                 border: Border.all(color: Colors.red.withOpacity(0.4)),
//               ),
//               child: Icon(
//                 Icons.delete_outline_rounded,
//                 color: Colors.red,
//                 size: r.sp(15),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _typeDropdown(int index, ResponsiveHelper r) {
//     return Container(
//       height: r.sp(36),
//       padding: EdgeInsets.symmetric(horizontal: r.gap(6)),
//       decoration: BoxDecoration(
//         color: AppColors.bgItem,
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: AppColors.borderColor.withOpacity(0.3)),
//       ),
//       child: DropdownButtonHideUnderline(
//         child: DropdownButton<String>(
//           value: _normalizeType(_fields[index]['type']),
//           isExpanded: true,
//           dropdownColor: AppColors.bgSurface,
//           icon: Icon(
//             Icons.keyboard_arrow_down,
//             color: AppColors.textMuted,
//             size: r.sp(14),
//           ),
//           style: TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: r.sp(11),
//             color: AppColors.textPrimary,
//           ),
//           onChanged: _isEdit
//               ? null
//               : (v) => setState(() => _fields[index]['type'] = v ?? 'text'),
//           items: _kFieldTypes
//               .map(
//                 (t) => DropdownMenuItem(
//                   value: t,
//                   child: Text(
//                     t,
//                     style: TextStyle(fontFamily: 'Poppins', fontSize: r.sp(11)),
//                   ),
//                 ),
//               )
//               .toList(),
//         ),
//       ),
//     );
//   }

//   Widget _visibleInBtn(int index, String displayLabel, ResponsiveHelper r) {
//     return GestureDetector(
//       onTap: () => _showModulesPicker(index, r),
//       child: Container(
//         height: r.sp(36),
//         padding: EdgeInsets.symmetric(horizontal: r.gap(6)),
//         decoration: BoxDecoration(
//           color: AppColors.bgItem,
//           borderRadius: BorderRadius.circular(8),
//           border: Border.all(color: AppColors.borderColor.withOpacity(0.3)),
//         ),
//         child: Row(
//           children: [
//             Expanded(
//               child: Text(
//                 displayLabel,
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: r.sp(11),
//                   color: AppColors.textPrimary,
//                 ),
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ),
//             Icon(
//               Icons.keyboard_arrow_down,
//               color: AppColors.textMuted,
//               size: r.sp(14),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   void _showModulesPicker(int fieldIndex, ResponsiveHelper r) {
//     showDialog(
//       context: context,
//       barrierColor: Colors.black26,
//       builder: (_) => StatefulBuilder(
//         builder: (ctx, setInner) {
//           return Dialog(
//             backgroundColor: Colors.transparent,
//             insetPadding: EdgeInsets.symmetric(
//               horizontal: r.gap(60),
//               vertical: r.gap(200),
//             ),
//             child: Container(
//               decoration: BoxDecoration(
//                 color: AppColors.bgSurface,
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(
//                   color: AppColors.borderColor.withOpacity(0.3),
//                 ),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.1),
//                     blurRadius: 16,
//                     offset: const Offset(0, 4),
//                   ),
//                 ],
//               ),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: _kModules.map((module) {
//                   final selected = List<String>.from(
//                     _fields[fieldIndex]['visibleIn'] as List? ?? [],
//                   );
//                   final isChecked = selected.contains(module);
//                   return InkWell(
//                     borderRadius: BorderRadius.circular(12),
//                     onTap: () {
//                       _toggleModule(fieldIndex, module);
//                       setInner(() {});
//                     },
//                     child: Padding(
//                       padding: EdgeInsets.symmetric(
//                         horizontal: r.gap(14),
//                         vertical: r.gap(10),
//                       ),
//                       child: Row(
//                         children: [
//                           Container(
//                             width: r.sp(18),
//                             height: r.sp(18),
//                             decoration: BoxDecoration(
//                               color: isChecked
//                                   ? AppColors.accentBlue
//                                   : Colors.transparent,
//                               borderRadius: BorderRadius.circular(4),
//                               border: Border.all(
//                                 color: isChecked
//                                     ? AppColors.accentBlue
//                                     : AppColors.textMuted,
//                               ),
//                             ),
//                             child: isChecked
//                                 ? Icon(
//                                     Icons.check,
//                                     color: Colors.white,
//                                     size: r.sp(13),
//                                   )
//                                 : null,
//                           ),
//                           SizedBox(width: r.gap(10)),
//                           Text(
//                             module,
//                             style: TextStyle(
//                               fontFamily: 'Poppins',
//                               fontSize: r.sp(13),
//                               fontWeight: module == 'All Modules'
//                                   ? FontWeight.w600
//                                   : FontWeight.w400,
//                               color: AppColors.textPrimary,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 }).toList(),
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }

//   Widget _buildAddFieldBtn(ResponsiveHelper r) {
//     return GestureDetector(
//       onTap: () => setState(() => _fields.add(_emptyField())),
//       child: Container(
//         padding: EdgeInsets.symmetric(
//           horizontal: r.gap(12),
//           vertical: r.gap(10),
//         ),
//         decoration: BoxDecoration(
//           color: AppColors.bgItem,
//           borderRadius: BorderRadius.circular(8),
//           border: Border.all(color: AppColors.accentBlue.withOpacity(0.4)),
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(
//               Icons.add_circle_outline,
//               color: AppColors.accentBlue,
//               size: r.sp(15),
//             ),
//             SizedBox(width: r.gap(6)),
//             Text(
//               '+ Add Field',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: r.sp(12),
//                 color: AppColors.accentBlue,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildSubmitBtn(ResponsiveHelper r) {
//     return SizedBox(
//       width: double.infinity,
//       child: GestureDetector(
//         onTap: _isLoading ? null : _submit,
//         child: Container(
//           padding: EdgeInsets.symmetric(vertical: r.gap(14)),
//           decoration: BoxDecoration(
//             gradient: _isLoading ? null : AppColors.gradient,
//             color: _isLoading ? AppColors.textMuted : null,
//             borderRadius: BorderRadius.circular(12),
//           ),
//           alignment: Alignment.center,
//           child: _isLoading
//               ? const SizedBox(
//                   width: 20,
//                   height: 20,
//                   child: CircularProgressIndicator(
//                     color: Colors.white,
//                     strokeWidth: 2,
//                   ),
//                 )
//               : Text(
//                   _isEdit ? 'Update Category' : 'Create Category',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontWeight: FontWeight.w600,
//                     fontSize: r.sp(14),
//                     color: Colors.white,
//                   ),
//                 ),
//         ),
//       ),
//     );
//   }

//   Widget _styledTextInput({
//     required String hint,
//     required String initialValue,
//     required ValueChanged<String> onChanged,
//     required ResponsiveHelper r,
//   }) {
//     return TextFormField(
//       initialValue: initialValue,
//       onChanged: onChanged,
//       style: TextStyle(
//         fontFamily: 'Poppins',
//         fontSize: r.sp(11),
//         color: AppColors.textPrimary,
//       ),
//       decoration: InputDecoration(
//         hintText: hint,
//         hintStyle: TextStyle(
//           fontFamily: 'Poppins',
//           fontSize: r.sp(10),
//           color: AppColors.textMuted,
//         ),
//         filled: true,
//         fillColor: AppColors.bgItem,
//         isDense: true,
//         contentPadding: EdgeInsets.symmetric(
//           horizontal: r.gap(8),
//           vertical: r.gap(10),
//         ),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(8),
//           borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.3)),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(8),
//           borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.3)),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(8),
//           borderSide: BorderSide(color: AppColors.accentBlue, width: 1.5),
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:vertical_living/services/RateConfiguration/materialrateconfig.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utiils/responsive_helper.dart';
import 'package:vertical_living/views/ProjectsDrawer/Rateconfig/rateconfigpresalesdetails.dart';

class RateConfigPreSalesPage extends StatefulWidget {
  final String organizationId;

  const RateConfigPreSalesPage({Key? key, required this.organizationId})
    : super(key: key);

  @override
  State<RateConfigPreSalesPage> createState() => _RateConfigPreSalesPageState();
}

class _RateConfigPreSalesPageState extends State<RateConfigPreSalesPage> {
  final MaterialRateConfigService _service = MaterialRateConfigService();
  final TextEditingController _searchController = TextEditingController();

  List<Map<String, dynamic>> _categories = [];
  List<Map<String, dynamic>> _filtered = [];
  bool _isLoading = true;
  bool _isGrid = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _searchController.addListener(_onSearch);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch() {
    final q = _searchController.text.toLowerCase();
    setState(() {
      _filtered = q.isEmpty
          ? List.from(_categories)
          : _categories
                .where(
                  (c) => (c['name'] ?? '').toString().toLowerCase().contains(q),
                )
                .toList();
    });
  }

  // NOTE: Uses getPresalesCategories (v1/presales module-scoped endpoint)
  // instead of the generic getCategories, since this page is specifically
  // the Presales rate-config view.
  Future<void> _loadCategories() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });
    try {
      final data = await _service.getPresalesCategories(widget.organizationId);
      setState(() {
        _categories = data.whereType<Map<String, dynamic>>().toList();
        _filtered = List.from(_categories);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteCategory(String categoryId, String name) async {
    final r = ResponsiveHelper(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Delete "$name"?',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
            fontSize: r.sp(16),
          ),
        ),
        content: Text(
          'This will permanently delete the category and all its items.',
          style: TextStyle(
            fontFamily: 'Poppins',
            color: AppColors.textSecond,
            fontSize: r.sp(13),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textMuted,
                fontSize: r.sp(13),
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Delete',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: r.sp(13),
              ),
            ),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await _service.deleteCategory(categoryId);
      _showSnack('Category deleted successfully', isError: false);
      _loadCategories();
    } catch (e) {
      _showSnack('Failed to delete: $e');
    }
  }

  void _showSnack(String msg, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: isError ? Colors.red : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        content: Text(
          msg,
          style: const TextStyle(fontFamily: 'Poppins', color: Colors.white),
        ),
      ),
    );
  }

  void _openCreateDialog() async {
    final created = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _CategoryDialog(
        organizationId: widget.organizationId,
        service: _service,
      ),
    );
    if (created == true) _loadCategories();
  }

  void _openEditDialog(Map<String, dynamic> category) async {
    final updated = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _CategoryDialog(
        organizationId: widget.organizationId,
        service: _service,
        existingCategory: category,
      ),
    );
    if (updated == true) _loadCategories();
  }

  void _openItemsPage(Map<String, dynamic> category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RateConfigItemsPage(
          organizationId: widget.organizationId,
          category: category,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(r),
            _buildToolbar(r),
            Divider(height: 1, color: AppColors.borderColor.withOpacity(0.2)),
            Expanded(child: _buildBody(r)),
          ],
        ),
      ),
    );
  }

  // ── Top bar: back + title ──────────────────────────────────────────────────
  Widget _buildTopBar(ResponsiveHelper r) {
    return Container(
      color: AppColors.bgSurface,
      padding: EdgeInsets.symmetric(horizontal: r.gap(8), vertical: r.gap(10)),
      child: Row(
        children: [
          IconButton(
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.textPrimary,
              size: r.sp(20),
            ),
            onPressed: () => Navigator.pop(context),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          SizedBox(width: r.gap(8)),
          Container(
            padding: EdgeInsets.all(r.gap(6)),
            decoration: BoxDecoration(
              gradient: AppColors.gradient,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.settings_outlined,
              color: Colors.white,
              size: r.sp(16),
            ),
          ),
          SizedBox(width: r.gap(8)),
          Expanded(
            child: Text(
              'Rate Config — Pre Sales',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                fontSize: r.sp(15),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  // ── Toolbar: search + toggle + create ─────────────────────────────────────
  Widget _buildToolbar(ResponsiveHelper r) {
    return Container(
      color: AppColors.bgSurface,
      padding: EdgeInsets.fromLTRB(r.gap(12), r.gap(8), r.gap(12), r.gap(10)),
      child: Row(
        children: [
          // Search
          Expanded(
            child: SizedBox(
              height: 38,
              child: TextField(
                controller: _searchController,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.sp(12),
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'Search categories...',
                  hintStyle: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.sp(11),
                    color: AppColors.textMuted,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: AppColors.textMuted,
                    size: r.sp(16),
                  ),
                  filled: true,
                  fillColor: AppColors.bgItem,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                      color: AppColors.borderColor.withOpacity(0.3),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                      color: AppColors.borderColor.withOpacity(0.3),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: AppColors.accentBlue),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: r.gap(8)),
          // Grid / List toggle
          Container(
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.bgItem,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.borderColor.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _toggleBtn(Icons.grid_view_rounded, true, r),
                _toggleBtn(Icons.list_rounded, false, r),
              ],
            ),
          ),
          SizedBox(width: r.gap(8)),
          // Create button
          GestureDetector(
            onTap: _openCreateDialog,
            child: Container(
              height: 38,
              padding: EdgeInsets.symmetric(horizontal: r.gap(12)),
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add, color: Colors.white, size: r.sp(16)),
                  SizedBox(width: r.gap(4)),
                  Text(
                    r.isMobile ? 'New' : 'Create New Category',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: r.sp(12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _toggleBtn(IconData icon, bool isGridMode, ResponsiveHelper r) {
    final active = _isGrid == isGridMode;
    return GestureDetector(
      onTap: () => setState(() => _isGrid = isGridMode),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: active ? AppColors.accentBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Icon(
          icon,
          color: active ? Colors.white : AppColors.textMuted,
          size: r.sp(18),
        ),
      ),
    );
  }

  // ── Body ──────────────────────────────────────────────────────────────────
  Widget _buildBody(ResponsiveHelper r) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.accentBlue),
      );
    }
    if (_error.isNotEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(r.gap(24)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, color: Colors.red, size: r.sp(48)),
              SizedBox(height: r.gap(12)),
              Text(
                _error,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.textSecond,
                  fontSize: r.sp(13),
                ),
              ),
              SizedBox(height: r.gap(16)),
              GestureDetector(
                onTap: _loadCategories,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: r.gap(24),
                    vertical: r.gap(10),
                  ),
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Retry',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: r.sp(13),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    if (_filtered.isEmpty) {
      return _buildEmptyState(r);
    }
    return RefreshIndicator(
      color: AppColors.accentBlue,
      onRefresh: _loadCategories,
      child: _isGrid ? _buildGrid(r) : _buildList(r),
    );
  }

  Widget _buildEmptyState(ResponsiveHelper r) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.category_outlined,
            color: AppColors.textMuted,
            size: r.sp(52),
          ),
          SizedBox(height: r.gap(12)),
          Text(
            'No categories yet',
            style: TextStyle(
              fontFamily: 'Poppins',
              color: AppColors.textSecond,
              fontWeight: FontWeight.w600,
              fontSize: r.sp(16),
            ),
          ),
          SizedBox(height: r.gap(6)),
          Text(
            'Tap "New" to create your first category',
            style: TextStyle(
              fontFamily: 'Poppins',
              color: AppColors.textMuted,
              fontSize: r.sp(12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGrid(ResponsiveHelper r) {
    return GridView.builder(
      padding: EdgeInsets.all(r.gap(16)),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: r.getGridCrossAxisCount(),
        crossAxisSpacing: r.gap(12),
        mainAxisSpacing: r.gap(12),
        childAspectRatio: r.isMobile ? 1.8 : 2.2,
      ),
      itemCount: _filtered.length,
      itemBuilder: (_, i) => _CategoryCard(
        category: _filtered[i],
        r: r,
        onDelete: () => _deleteCategory(
          _filtered[i]['_id']?.toString() ?? '',
          _filtered[i]['name'] ?? '',
        ),
        onEdit: () => _openEditDialog(_filtered[i]),
        onView: () => _openItemsPage(_filtered[i]),
      ),
    );
  }

  Widget _buildList(ResponsiveHelper r) {
    return ListView.separated(
      padding: EdgeInsets.all(r.gap(16)),
      itemCount: _filtered.length,
      separatorBuilder: (_, __) => SizedBox(height: r.gap(10)),
      itemBuilder: (_, i) => _CategoryCard(
        category: _filtered[i],
        r: r,
        onDelete: () => _deleteCategory(
          _filtered[i]['_id']?.toString() ?? '',
          _filtered[i]['name'] ?? '',
        ),
        onEdit: () => _openEditDialog(_filtered[i]),
        onView: () => _openItemsPage(_filtered[i]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Category Card — extracted widget so layout is clean
//
// FIX #1: Removed `const Spacer()` from the inner Column. Spacer() is an
// Expanded widget — it requires a *bounded* height to expand into. Inside a
// ListView.separated/GridView.builder item, the Column gets an unbounded
// height (0..Infinity) so it can size itself to its content. That mismatch
// threw "RenderFlex children have non-zero flex but incoming height
// constraints are unbounded", which made every card fail to lay out and
// rendered the whole list/grid as blank. Replaced with a fixed SizedBox gap.
//
// FIX #2: The card's outer Container previously combined a non-uniform
// Border (blue left accent + gray top/right/bottom) with a borderRadius,
// which Flutter doesn't support ("A borderRadius can only be given on
// borders with uniform colors"). Reworked using ClipRRect + IntrinsicHeight
// + a Row, with a separate solid-color Container as the left accent strip
// and a uniform border on the content container.
// ─────────────────────────────────────────────────────────────────────────────

class _CategoryCard extends StatelessWidget {
  final Map<String, dynamic> category;
  final ResponsiveHelper r;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final VoidCallback onView;

  const _CategoryCard({
    required this.category,
    required this.r,
    required this.onDelete,
    required this.onEdit,
    required this.onView,
  });

  @override
  Widget build(BuildContext context) {
    final name = category['name']?.toString() ?? 'Unnamed';
    final rawFields = category['fields'] as List?;
    final fields =
        rawFields
            ?.map((f) => (f['key'] ?? '').toString())
            .where((k) => k.isNotEmpty)
            .join(', ') ??
        '';
    final isProductSpecific = category['isProductSpecific'] == true;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left accent strip
              Container(width: 3, color: AppColors.accentBlue),
              // Main content
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.bgSurface,
                    border: Border(
                      top: BorderSide(
                        color: AppColors.borderColor.withOpacity(0.25),
                      ),
                      right: BorderSide(
                        color: AppColors.borderColor.withOpacity(0.25),
                      ),
                      bottom: BorderSide(
                        color: AppColors.borderColor.withOpacity(0.25),
                      ),
                    ),
                  ),
                  padding: EdgeInsets.all(r.gap(12)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Row 1: name + delete icon
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              name,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w600,
                                color: AppColors.accentBlue,
                                fontSize: r.sp(13),
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                          SizedBox(width: r.gap(4)),
                          GestureDetector(
                            onTap: onDelete,
                            child: Icon(
                              Icons.delete_outline_rounded,
                              color: Colors.red,
                              size: r.sp(18),
                            ),
                          ),
                        ],
                      ),

                      // Product Specific badge
                      if (isProductSpecific) ...[
                        SizedBox(height: r.gap(4)),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: r.gap(6),
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accentBlue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Product Specific',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: r.sp(9),
                              color: AppColors.accentBlue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],

                      SizedBox(height: r.gap(6)),

                      // Fields preview
                      if (fields.isNotEmpty)
                        RichText(
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: 'FIELDS:  ',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w700,
                                  fontSize: r.sp(9),
                                  color: AppColors.textMuted,
                                  letterSpacing: 0.4,
                                ),
                              ),
                              TextSpan(
                                text: fields,
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: r.sp(10),
                                  color: AppColors.textSecond,
                                ),
                              ),
                            ],
                          ),
                        ),

                      // FIX #1: was `const Spacer()` — caused unbounded-height
                      // RenderFlex crash inside ListView/GridView items.
                      SizedBox(height: r.gap(10)),

                      // Edit + View buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          _actionBtn(
                            label: 'Edit',
                            icon: Icons.edit_outlined,
                            filled: false,
                            onTap: onEdit,
                            r: r,
                          ),
                          SizedBox(width: r.gap(8)),
                          _actionBtn(
                            label: 'View',
                            icon: Icons.remove_red_eye_outlined,
                            filled: true,
                            onTap: onView,
                            r: r,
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
    );
  }

  Widget _actionBtn({
    required String label,
    required IconData icon,
    required bool filled,
    required VoidCallback onTap,
    required ResponsiveHelper r,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: r.gap(8), vertical: r.gap(4)),
        decoration: BoxDecoration(
          color: filled ? AppColors.accentBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColors.accentBlue),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: filled ? Colors.white : AppColors.accentBlue,
              size: r.sp(12),
            ),
            SizedBox(width: r.gap(3)),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.sp(11),
                fontWeight: FontWeight.w500,
                color: filled ? Colors.white : AppColors.accentBlue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Create / Edit Category Dialog
// ─────────────────────────────────────────────────────────────────────────────

const List<String> _kModules = ['All Modules', 'Materials', 'Presales'];
const List<String> _kFieldTypes = ['text', 'number', 'dimension'];

class _CategoryDialog extends StatefulWidget {
  final String organizationId;
  final MaterialRateConfigService service;
  final Map<String, dynamic>? existingCategory;

  const _CategoryDialog({
    required this.organizationId,
    required this.service,
    this.existingCategory,
  });

  @override
  State<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<_CategoryDialog> {
  final TextEditingController _nameController = TextEditingController();
  bool _isProductSpecific = false;
  bool _isLoading = false;
  List<Map<String, dynamic>> _fields = [];

  bool get _isEdit => widget.existingCategory != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      final cat = widget.existingCategory!;
      _nameController.text = cat['name'] ?? '';
      _isProductSpecific = cat['isProductSpecific'] == true;
      final rawFields = cat['fields'] as List?;
      if (rawFields != null && rawFields.isNotEmpty) {
        _fields = rawFields.map((f) {
          final visibleIn =
              (f['visibleIn'] as List?)?.map((e) => e.toString()).toList() ??
              ['All Modules'];
          return {
            'key': f['key'] ?? '',
            'type': _normalizeType(f['type']),
            'visibleIn': visibleIn,
          };
        }).toList();
      } else {
        _fields = [_emptyField()];
      }
    } else {
      _fields = [_emptyField()];
    }
  }

  Map<String, dynamic> _emptyField() => {
    'key': '',
    'type': 'text',
    'visibleIn': <String>['All Modules'],
  };

  /// Maps legacy/unexpected backend `type` values onto a value guaranteed
  /// to exist in `_kFieldTypes`. Without this, a saved field with e.g.
  /// `"type": "string"` would be passed straight into the type
  /// DropdownButton's `value`, which throws:
  ///   "There should be exactly one item with [DropdownButton]'s value...
  ///    Either zero or 2 or more [DropdownMenuItem]s were detected with
  ///    the same value"
  /// because 'string' has zero matches in _kFieldTypes (text/number/dimension).
  String _normalizeType(dynamic rawType) {
    final t = (rawType ?? '').toString().trim().toLowerCase();
    switch (t) {
      case 'string':
        return 'text';
      case 'text':
      case 'number':
      case 'dimension':
        return t;
      default:
        return 'text';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _toggleModule(int fieldIndex, String module) {
    final current = List<String>.from(_fields[fieldIndex]['visibleIn'] as List);
    if (module == 'All Modules') {
      if (current.contains('All Modules')) {
        setState(() => _fields[fieldIndex]['visibleIn'] = <String>[]);
      } else {
        setState(
          () => _fields[fieldIndex]['visibleIn'] = List<String>.from(_kModules),
        );
      }
    } else {
      if (current.contains(module)) {
        current.remove(module);
        current.remove('All Modules');
      } else {
        current.add(module);
        final nonAll = _kModules.where((m) => m != 'All Modules').toList();
        if (nonAll.every((m) => current.contains(m))) {
          current.add('All Modules');
        }
      }
      setState(() => _fields[fieldIndex]['visibleIn'] = current);
    }
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showSnack('Category name is required');
      return;
    }
    if (_fields.any((f) => (f['key'] ?? '').toString().trim().isEmpty)) {
      _showSnack('All field keys must be filled');
      return;
    }
    setState(() => _isLoading = true);
    final fieldPayload = _fields
        .map(
          (f) => {
            'key': f['key'].toString().trim(),
            'type': f['type'],
            'visibleIn': f['visibleIn'],
          },
        )
        .toList();
    try {
      if (_isEdit) {
        await widget.service.updateCategory(
          categoryId: widget.existingCategory!['_id'],
          organizationId: widget.organizationId,
          name: name,
          fields: fieldPayload,
          isProductSpecific: _isProductSpecific,
        );
      } else {
        await widget.service.createCategory(
          organizationId: widget.organizationId,
          name: name,
          fields: fieldPayload,
          isProductSpecific: _isProductSpecific,
        );
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnack('Error: $e');
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        content: Text(
          msg,
          style: const TextStyle(fontFamily: 'Poppins', color: Colors.white),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: r.gap(16),
        vertical: r.gap(24),
      ),
      child: Container(
        width: r.getDialogWidth(),
        constraints: r.getDialogConstraints(),
        decoration: BoxDecoration(
          color: AppColors.bgSurface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(r),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  r.gap(16),
                  r.gap(16),
                  r.gap(16),
                  r.gap(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildNameAndToggle(r),
                    SizedBox(height: r.gap(10)),
                    _buildWarningBanner(r),
                    SizedBox(height: r.gap(8)),
                    _buildDimensionTip(r),
                    SizedBox(height: r.gap(14)),
                    _buildColumnHeaders(r),
                    SizedBox(height: r.gap(6)),
                    ..._fields.asMap().entries.map(
                      (e) => _buildFieldRow(e.key, r),
                    ),
                    SizedBox(height: r.gap(12)),
                    _buildAddFieldBtn(r),
                    SizedBox(height: r.gap(20)),
                    _buildSubmitBtn(r),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ResponsiveHelper r) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: r.gap(16), vertical: r.gap(14)),
      decoration: BoxDecoration(
        gradient: AppColors.gradient,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Row(
        children: [
          Icon(Icons.category_outlined, color: Colors.white, size: r.sp(18)),
          SizedBox(width: r.gap(10)),
          Expanded(
            child: Text(
              _isEdit ? 'Edit Category Fields' : 'Create New Material Category',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                color: Colors.white,
                fontSize: r.sp(14),
              ),
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Icon(Icons.close, color: Colors.white70, size: r.sp(20)),
          ),
        ],
      ),
    );
  }

  Widget _buildNameAndToggle(ResponsiveHelper r) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.bgItem,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.borderColor.withOpacity(0.3)),
          ),
          child: TextField(
            controller: _nameController,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.sp(13),
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'Category name (e.g. Plywood)',
              hintStyle: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.sp(12),
                color: AppColors.textMuted,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: r.gap(14),
                vertical: r.gap(12),
              ),
            ),
          ),
        ),
        SizedBox(height: r.gap(10)),
        Row(
          children: [
            Text(
              'Define Fields',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
                fontSize: r.sp(13),
              ),
            ),
            const Spacer(),
            Transform.scale(
              scale: 0.85,
              child: Checkbox(
                value: _isProductSpecific,
                onChanged: (v) =>
                    setState(() => _isProductSpecific = v ?? false),
                activeColor: AppColors.accentBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            Text(
              'Product Specific',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.sp(12),
                color: AppColors.textSecond,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWarningBanner(ResponsiveHelper r) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: r.gap(10), vertical: r.gap(8)),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange.withOpacity(0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: Colors.orange,
            size: r.sp(14),
          ),
          SizedBox(width: r.gap(6)),
          Expanded(
            child: Text(
              'Ensure keys are named accurately. Renaming a field key after data has been entered will delete the data.',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.sp(10),
                color: Colors.orange.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDimensionTip(ResponsiveHelper r) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: r.gap(10), vertical: r.gap(8)),
      decoration: BoxDecoration(
        color: AppColors.accentBlue.withOpacity(0.07),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.accentBlue.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline,
                color: AppColors.accentBlue,
                size: r.sp(12),
              ),
              SizedBox(width: r.gap(6)),
              Text(
                'DIMENSION NAMING GUIDE:',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.sp(9),
                  fontWeight: FontWeight.w700,
                  color: AppColors.accentBlue,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
          SizedBox(height: r.gap(4)),
          Text(
            "Use an 'x' between Height and Width for automatic calculation.\nValid Formats: 7x6  or  7ft h x 6ft w  or  7h x 6w",
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.sp(10),
              color: AppColors.accentBlue.withOpacity(0.85),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColumnHeaders(ResponsiveHelper r) {
    return Row(
      children: [
        Expanded(flex: 4, child: _colLabel('FIELD KEY', r)),
        SizedBox(width: r.gap(6)),
        Expanded(flex: 3, child: _colLabel('TYPE', r)),
        SizedBox(width: r.gap(6)),
        Expanded(flex: 3, child: _colLabel('VISIBLE IN\n(SELECT MODULES)', r)),
        SizedBox(width: r.gap(6)),
        SizedBox(width: r.sp(34)),
      ],
    );
  }

  Widget _colLabel(String text, ResponsiveHelper r) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: 'Poppins',
        fontSize: r.sp(9),
        fontWeight: FontWeight.w700,
        color: AppColors.textMuted,
        letterSpacing: 0.4,
      ),
    );
  }

  Widget _buildFieldRow(int index, ResponsiveHelper r) {
    final field = _fields[index];
    final selected = List<String>.from(field['visibleIn'] as List? ?? []);
    final displayLabel = selected.isEmpty
        ? '0 Selected'
        : selected.contains('All Modules')
        ? 'All Selected'
        : '${selected.length} Selected';

    return Padding(
      padding: EdgeInsets.only(bottom: r.gap(8)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 4,
            child: _styledTextInput(
              hint: 'e.g: brand, sqft',
              initialValue: field['key']?.toString() ?? '',
              onChanged: (v) => setState(() => _fields[index]['key'] = v),
              r: r,
            ),
          ),
          SizedBox(width: r.gap(6)),
          Expanded(flex: 3, child: _typeDropdown(index, r)),
          SizedBox(width: r.gap(6)),
          Expanded(flex: 3, child: _visibleInBtn(index, displayLabel, r)),
          SizedBox(width: r.gap(6)),
          GestureDetector(
            onTap: () {
              if (_fields.length > 1) {
                setState(() => _fields.removeAt(index));
              }
            },
            child: Container(
              width: r.sp(34),
              height: r.sp(36),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(color: Colors.red.withOpacity(0.4)),
              ),
              child: Icon(
                Icons.delete_outline_rounded,
                color: Colors.red,
                size: r.sp(15),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _typeDropdown(int index, ResponsiveHelper r) {
    return Container(
      height: r.sp(36),
      padding: EdgeInsets.symmetric(horizontal: r.gap(6)),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.3)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _normalizeType(_fields[index]['type']),
          isExpanded: true,
          dropdownColor: AppColors.bgSurface,
          icon: Icon(
            Icons.keyboard_arrow_down,
            color: AppColors.textMuted,
            size: r.sp(14),
          ),
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: r.sp(11),
            color: AppColors.textPrimary,
          ),
          onChanged: _isEdit
              ? null
              : (v) => setState(() => _fields[index]['type'] = v ?? 'text'),
          items: _kFieldTypes
              .map(
                (t) => DropdownMenuItem(
                  value: t,
                  child: Text(
                    t,
                    style: TextStyle(fontFamily: 'Poppins', fontSize: r.sp(11)),
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  Widget _visibleInBtn(int index, String displayLabel, ResponsiveHelper r) {
    return GestureDetector(
      onTap: () => _showModulesPicker(index, r),
      child: Container(
        height: r.sp(36),
        padding: EdgeInsets.symmetric(horizontal: r.gap(6)),
        decoration: BoxDecoration(
          color: AppColors.bgItem,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.borderColor.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                displayLabel,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.sp(11),
                  color: AppColors.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down,
              color: AppColors.textMuted,
              size: r.sp(14),
            ),
          ],
        ),
      ),
    );
  }

  void _showModulesPicker(int fieldIndex, ResponsiveHelper r) {
    showDialog(
      context: context,
      barrierColor: Colors.black26,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setInner) {
          return Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: EdgeInsets.symmetric(
              horizontal: r.gap(60),
              vertical: r.gap(200),
            ),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.bgSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.borderColor.withOpacity(0.3),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: _kModules.map((module) {
                  final selected = List<String>.from(
                    _fields[fieldIndex]['visibleIn'] as List? ?? [],
                  );
                  final isChecked = selected.contains(module);
                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      _toggleModule(fieldIndex, module);
                      setInner(() {});
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: r.gap(14),
                        vertical: r.gap(10),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: r.sp(18),
                            height: r.sp(18),
                            decoration: BoxDecoration(
                              color: isChecked
                                  ? AppColors.accentBlue
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: isChecked
                                    ? AppColors.accentBlue
                                    : AppColors.textMuted,
                              ),
                            ),
                            child: isChecked
                                ? Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: r.sp(13),
                                  )
                                : null,
                          ),
                          SizedBox(width: r.gap(10)),
                          Text(
                            module,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: r.sp(13),
                              fontWeight: module == 'All Modules'
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAddFieldBtn(ResponsiveHelper r) {
    return GestureDetector(
      onTap: () => setState(() => _fields.add(_emptyField())),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: r.gap(12),
          vertical: r.gap(10),
        ),
        decoration: BoxDecoration(
          color: AppColors.bgItem,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.accentBlue.withOpacity(0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.add_circle_outline,
              color: AppColors.accentBlue,
              size: r.sp(15),
            ),
            SizedBox(width: r.gap(6)),
            Text(
              '+ Add Field',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.sp(12),
                color: AppColors.accentBlue,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitBtn(ResponsiveHelper r) {
    return SizedBox(
      width: double.infinity,
      child: GestureDetector(
        onTap: _isLoading ? null : _submit,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: r.gap(14)),
          decoration: BoxDecoration(
            gradient: _isLoading ? null : AppColors.gradient,
            color: _isLoading ? AppColors.textMuted : null,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : Text(
                  _isEdit ? 'Update Category' : 'Create Category',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    fontSize: r.sp(14),
                    color: Colors.white,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _styledTextInput({
    required String hint,
    required String initialValue,
    required ValueChanged<String> onChanged,
    required ResponsiveHelper r,
  }) {
    return TextFormField(
      initialValue: initialValue,
      onChanged: onChanged,
      style: TextStyle(
        fontFamily: 'Poppins',
        fontSize: r.sp(11),
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          fontFamily: 'Poppins',
          fontSize: r.sp(10),
          color: AppColors.textMuted,
        ),
        filled: true,
        fillColor: AppColors.bgItem,
        isDense: true,
        contentPadding: EdgeInsets.symmetric(
          horizontal: r.gap(8),
          vertical: r.gap(10),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppColors.accentBlue, width: 1.5),
        ),
      ),
    );
  }
}
