// // import 'dart:io';

// // import 'package:flutter/material.dart';
// // import 'package:flutter/services.dart';
// // import 'package:image_picker/image_picker.dart';
// // import 'package:vertical_living/services/RateConfiguration/materialrateconfig.dart';
// // import 'package:vertical_living/theme/app_colors.dart';
// // import 'package:vertical_living/utiils/responsive_helper.dart';
// // import 'package:vertical_living/views/ProjectsDrawer/Rateconfig/rateconfigcatalogue.dart';

// // /// Mobile card-based item list for a single Rate Config category.
// // /// Columns are dynamic — built from category['fields'] (each field has a
// // /// `key` and `type`: text | number | dimension | image), plus the fixed
// // /// Brand / thickness-style extra fields the backend stores per item,
// // /// matching the web reference table (S.NO | dimension cols | Brand |
// // /// thickness | Activity).
// // ///
// // /// On phone-width screens a wide table doesn't fit, so each item renders as
// // /// a card: field label -> value pairs stacked vertically, with inline edit
// // /// and a trailing "+ Add Item" card that mirrors the web's blank input row.
// // /// Fields of type `image` render as a thumbnail + tap-to-pick, uploaded via
// // /// MaterialRateConfigService.uploadCategoryItemImage.
// // class RateConfigItemsPage extends StatefulWidget {
// //   final String organizationId;
// //   final Map<String, dynamic> category;

// //   const RateConfigItemsPage({
// //     Key? key,
// //     required this.organizationId,
// //     required this.category,
// //   }) : super(key: key);

// //   @override
// //   State<RateConfigItemsPage> createState() => _RateConfigItemsPageState();
// // }

// // class _RateConfigItemsPageState extends State<RateConfigItemsPage> {
// //   final MaterialRateConfigService _service = MaterialRateConfigService();
// //   final TextEditingController _searchController = TextEditingController();

// //   List<Map<String, dynamic>> _fieldDefs = [];
// //   List<Map<String, dynamic>> _items = [];
// //   List<Map<String, dynamic>> _filtered = [];

// //   bool _isLoading = true;
// //   String _error = '';

// //   // Inline "add new item" row state — one TextEditingController per field key.
// //   final Map<String, TextEditingController> _newItemControllers = {};
// //   bool _isSavingNew = false;

// //   // Track which item is currently being edited (by id), and its draft values.
// //   String? _editingItemId;
// //   final Map<String, TextEditingController> _editControllers = {};
// //   bool _isSavingEdit = false;

// //   // Image-field state: which item is currently uploading (to disable the
// //   // upload button / show a spinner) while editing an existing item.
// //   String? _uploadingItemId;

// //   String get _categoryId => widget.category['_id']?.toString() ?? '';
// //   String get _categoryName => widget.category['name']?.toString() ?? 'Items';

// //   @override
// //   void initState() {
// //     super.initState();
// //     _fieldDefs =
// //         (widget.category['fields'] as List?)
// //             ?.whereType<Map>()
// //             .map((f) => Map<String, dynamic>.from(f))
// //             .toList() ??
// //         [];
// //     for (final f in _fieldDefs) {
// //       final key = (f['key'] ?? '').toString();
// //       if (key.isEmpty) continue;
// //       _newItemControllers[key] = TextEditingController();
// //     }
// //     _loadItems();
// //     _searchController.addListener(_onSearch);
// //   }

// //   @override
// //   void dispose() {
// //     _searchController.dispose();
// //     for (final c in _newItemControllers.values) {
// //       c.dispose();
// //     }
// //     for (final c in _editControllers.values) {
// //       c.dispose();
// //     }
// //     super.dispose();
// //   }

// //   void _onSearch() {
// //     final q = _searchController.text.toLowerCase();
// //     setState(() {
// //       _filtered = q.isEmpty
// //           ? List.from(_items)
// //           : _items.where((item) {
// //               final data = (item['data'] as Map?) ?? {};
// //               return _fieldDefs.any((f) {
// //                 final key = (f['key'] ?? '').toString();
// //                 final val = (data[key] ?? '').toString().toLowerCase();
// //                 return val.contains(q);
// //               });
// //             }).toList();
// //     });
// //   }

// //   Future<void> _loadItems() async {
// //     setState(() {
// //       _isLoading = true;
// //       _error = '';
// //     });
// //     try {
// //       final data = await _service.getCategoryItems(_categoryId);
// //       setState(() {
// //         _items = data.whereType<Map<String, dynamic>>().toList();
// //         _filtered = List.from(_items);
// //         _isLoading = false;
// //       });
// //     } catch (e) {
// //       setState(() {
// //         _error = e.toString();
// //         _isLoading = false;
// //       });
// //     }
// //   }

// //   void _showSnack(String msg, {bool isError = true}) {
// //     ScaffoldMessenger.of(context).showSnackBar(
// //       SnackBar(
// //         backgroundColor: isError ? Colors.red : Colors.green.shade600,
// //         behavior: SnackBarBehavior.floating,
// //         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
// //         content: Text(
// //           msg,
// //           style: const TextStyle(fontFamily: 'Poppins', color: Colors.white),
// //         ),
// //       ),
// //     );
// //   }

// //   // ── Image upload (existing item) ───────────────────────────────────────
// //   Future<void> _pickAndUploadItemImage(String itemId) async {
// //     final picker = ImagePicker();
// //     final XFile? picked = await picker.pickImage(
// //       source: ImageSource.gallery,
// //       imageQuality: 85,
// //     );
// //     if (picked == null) return;

// //     setState(() => _uploadingItemId = itemId);
// //     try {
// //       await _service.uploadCategoryItemImage(
// //         itemId: itemId,
// //         imageFile: File(picked.path),
// //       );
// //       _showSnack('Image uploaded', isError: false);
// //       await _loadItems();
// //     } catch (e) {
// //       _showSnack('Failed to upload image: $e');
// //     } finally {
// //       if (mounted) setState(() => _uploadingItemId = null);
// //     }
// //   }

// //   // ── Image upload (new item, before it's saved) ───────────────────────────
// //   // The backend's uploadCategoryItemImage takes an itemId, but a new item
// //   // doesn't have one yet. Pragmatic approach: create the item first (via
// //   // the normal Add Row flow), then immediately re-open it for edit so the
// //   // user can attach the image — this avoids inventing a "pending upload"
// //   // endpoint that doesn't exist. The new-item image field shows a hint
// //   // instead of an upload button to make this flow clear.

// //   // ── Add new item ────────────────────────────────────────────────────────
// //   Future<void> _saveNewItem() async {
// //     final fieldData = <String, dynamic>{};
// //     for (final f in _fieldDefs) {
// //       final key = (f['key'] ?? '').toString();
// //       if (key.isEmpty) continue;
// //       final raw = _newItemControllers[key]?.text.trim() ?? '';
// //       fieldData[key] = raw;
// //     }
// //     final hasAnyValue = fieldData.values.any((v) => v.toString().isNotEmpty);
// //     if (!hasAnyValue) {
// //       _showSnack('Fill at least one field before adding a row');
// //       return;
// //     }

// //     // Items are stored with field values nested under `data` (confirmed via
// //     // getCategoryItems response shape: { _id, categoryId, data: {...}, ... }).
// //     final payload = {'data': fieldData};

// //     setState(() => _isSavingNew = true);
// //     try {
// //       await _service.createCategoryItems(
// //         organizationId: widget.organizationId,
// //         categoryId: _categoryId,
// //         items: [payload],
// //       );
// //       for (final c in _newItemControllers.values) {
// //         c.clear();
// //       }
// //       _showSnack('Item added', isError: false);
// //       await _loadItems();
// //     } catch (e) {
// //       _showSnack('Failed to add item: $e');
// //     } finally {
// //       if (mounted) setState(() => _isSavingNew = false);
// //     }
// //   }

// //   // ── Edit existing item ──────────────────────────────────────────────────
// //   void _startEdit(Map<String, dynamic> item) {
// //     for (final c in _editControllers.values) {
// //       c.dispose();
// //     }
// //     _editControllers.clear();
// //     final data = (item['data'] as Map?) ?? {};
// //     for (final f in _fieldDefs) {
// //       final key = (f['key'] ?? '').toString();
// //       if (key.isEmpty) continue;
// //       _editControllers[key] = TextEditingController(
// //         text: (data[key] ?? '').toString(),
// //       );
// //     }
// //     setState(() => _editingItemId = item['_id']?.toString());
// //   }

// //   void _cancelEdit() {
// //     setState(() => _editingItemId = null);
// //   }

// //   Future<void> _saveEdit(String itemId) async {
// //     final fieldData = <String, dynamic>{};
// //     for (final f in _fieldDefs) {
// //       final key = (f['key'] ?? '').toString();
// //       if (key.isEmpty) continue;
// //       fieldData[key] = _editControllers[key]?.text.trim() ?? '';
// //     }
// //     final payload = {'data': fieldData};

// //     setState(() => _isSavingEdit = true);
// //     try {
// //       await _service.updateItem(itemId, payload);
// //       _showSnack('Item updated', isError: false);
// //       setState(() => _editingItemId = null);
// //       await _loadItems();
// //     } catch (e) {
// //       _showSnack('Failed to update item: $e');
// //     } finally {
// //       if (mounted) setState(() => _isSavingEdit = false);
// //     }
// //   }

// //   Future<void> _deleteItem(String itemId) async {
// //     final r = ResponsiveHelper(context);
// //     final confirm = await showDialog<bool>(
// //       context: context,
// //       builder: (_) => AlertDialog(
// //         backgroundColor: AppColors.bgCard,
// //         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
// //         title: Text(
// //           'Delete this item?',
// //           style: TextStyle(
// //             fontFamily: 'Poppins',
// //             fontWeight: FontWeight.w600,
// //             color: AppColors.textPrimary,
// //             fontSize: r.sp(16),
// //           ),
// //         ),
// //         content: Text(
// //           'This will permanently remove the item.',
// //           style: TextStyle(
// //             fontFamily: 'Poppins',
// //             color: AppColors.textSecond,
// //             fontSize: r.sp(13),
// //           ),
// //         ),
// //         actions: [
// //           TextButton(
// //             onPressed: () => Navigator.pop(context, false),
// //             child: Text(
// //               'Cancel',
// //               style: TextStyle(
// //                 fontFamily: 'Poppins',
// //                 color: AppColors.textMuted,
// //                 fontSize: r.sp(13),
// //               ),
// //             ),
// //           ),
// //           ElevatedButton(
// //             style: ElevatedButton.styleFrom(
// //               backgroundColor: Colors.red,
// //               shape: RoundedRectangleBorder(
// //                 borderRadius: BorderRadius.circular(8),
// //               ),
// //             ),
// //             onPressed: () => Navigator.pop(context, true),
// //             child: Text(
// //               'Delete',
// //               style: TextStyle(
// //                 fontFamily: 'Poppins',
// //                 color: Colors.white,
// //                 fontWeight: FontWeight.w600,
// //                 fontSize: r.sp(13),
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //     if (confirm != true) return;
// //     try {
// //       await _service.deleteItem(itemId);
// //       _showSnack('Item deleted', isError: false);
// //       await _loadItems();
// //     } catch (e) {
// //       _showSnack('Failed to delete: $e');
// //     }
// //   }

// //   void _openScopeConfig() {
// //     Navigator.push(
// //       context,
// //       MaterialPageRoute(
// //         builder: (_) => ScopeDisclaimerConfigPage(category: widget.category),
// //       ),
// //     );
// //   }

// //   void _openCatalogue() {
// //     Navigator.push(
// //       context,
// //       MaterialPageRoute(
// //         builder: (_) => RateConfigCataloguePage(category: widget.category),
// //       ),
// //     );
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     final r = ResponsiveHelper(context);
// //     return Scaffold(
// //       backgroundColor: AppColors.bgMain,
// //       body: SafeArea(
// //         child: Column(
// //           children: [
// //             _buildTopBar(r),
// //             _buildToolbar(r),
// //             Divider(height: 1, color: AppColors.borderColor.withOpacity(0.2)),
// //             Expanded(child: _buildBody(r)),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildTopBar(ResponsiveHelper r) {
// //     return Container(
// //       color: AppColors.bgSurface,
// //       padding: EdgeInsets.symmetric(horizontal: r.gap(8), vertical: r.gap(10)),
// //       child: Row(
// //         children: [
// //           IconButton(
// //             icon: Icon(
// //               Icons.arrow_back_ios_new_rounded,
// //               color: AppColors.textPrimary,
// //               size: r.sp(20),
// //             ),
// //             onPressed: () => Navigator.pop(context),
// //             padding: EdgeInsets.zero,
// //             constraints: const BoxConstraints(),
// //           ),
// //           SizedBox(width: r.gap(8)),
// //           Expanded(
// //             child: Text(
// //               _categoryName,
// //               style: TextStyle(
// //                 fontFamily: 'Poppins',
// //                 fontWeight: FontWeight.w700,
// //                 color: AppColors.textPrimary,
// //                 fontSize: r.sp(16),
// //               ),
// //               overflow: TextOverflow.ellipsis,
// //             ),
// //           ),
// //           GestureDetector(
// //             onTap: _openCatalogue,
// //             child: Container(
// //               margin: EdgeInsets.only(right: r.gap(8)),
// //               padding: EdgeInsets.symmetric(
// //                 horizontal: r.gap(10),
// //                 vertical: r.gap(7),
// //               ),
// //               decoration: BoxDecoration(
// //                 color: AppColors.accentBlue,
// //                 borderRadius: BorderRadius.circular(8),
// //               ),
// //               child: Row(
// //                 mainAxisSize: MainAxisSize.min,
// //                 children: [
// //                   Icon(
// //                     Icons.collections_bookmark_outlined,
// //                     color: Colors.white,
// //                     size: r.sp(14),
// //                   ),
// //                   SizedBox(width: r.gap(4)),
// //                   Text(
// //                     'Catalogue',
// //                     style: TextStyle(
// //                       fontFamily: 'Poppins',
// //                       color: Colors.white,
// //                       fontWeight: FontWeight.w600,
// //                       fontSize: r.sp(12),
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ),
// //           GestureDetector(
// //             onTap: _openScopeConfig,
// //             child: Container(
// //               padding: EdgeInsets.symmetric(
// //                 horizontal: r.gap(10),
// //                 vertical: r.gap(7),
// //               ),
// //               decoration: BoxDecoration(
// //                 gradient: AppColors.gradient,
// //                 borderRadius: BorderRadius.circular(8),
// //               ),
// //               child: Row(
// //                 mainAxisSize: MainAxisSize.min,
// //                 children: [
// //                   Icon(
// //                     Icons.description_outlined,
// //                     color: Colors.white,
// //                     size: r.sp(14),
// //                   ),
// //                   SizedBox(width: r.gap(4)),
// //                   Text(
// //                     'Scope',
// //                     style: TextStyle(
// //                       fontFamily: 'Poppins',
// //                       color: Colors.white,
// //                       fontWeight: FontWeight.w600,
// //                       fontSize: r.sp(12),
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildToolbar(ResponsiveHelper r) {
// //     return Container(
// //       color: AppColors.bgSurface,
// //       padding: EdgeInsets.fromLTRB(r.gap(12), r.gap(8), r.gap(12), r.gap(10)),
// //       child: SizedBox(
// //         height: 38,
// //         child: TextField(
// //           controller: _searchController,
// //           style: TextStyle(
// //             fontFamily: 'Poppins',
// //             fontSize: r.sp(12),
// //             color: AppColors.textPrimary,
// //           ),
// //           decoration: InputDecoration(
// //             hintText: 'Search items...',
// //             hintStyle: TextStyle(
// //               fontFamily: 'Poppins',
// //               fontSize: r.sp(11),
// //               color: AppColors.textMuted,
// //             ),
// //             prefixIcon: Icon(
// //               Icons.search,
// //               color: AppColors.textMuted,
// //               size: r.sp(16),
// //             ),
// //             filled: true,
// //             fillColor: AppColors.bgItem,
// //             contentPadding: const EdgeInsets.symmetric(vertical: 8),
// //             border: OutlineInputBorder(
// //               borderRadius: BorderRadius.circular(8),
// //               borderSide: BorderSide(
// //                 color: AppColors.borderColor.withOpacity(0.3),
// //               ),
// //             ),
// //             enabledBorder: OutlineInputBorder(
// //               borderRadius: BorderRadius.circular(8),
// //               borderSide: BorderSide(
// //                 color: AppColors.borderColor.withOpacity(0.3),
// //               ),
// //             ),
// //             focusedBorder: OutlineInputBorder(
// //               borderRadius: BorderRadius.circular(8),
// //               borderSide: BorderSide(color: AppColors.accentBlue),
// //             ),
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildBody(ResponsiveHelper r) {
// //     if (_fieldDefs.isEmpty) {
// //       return Center(
// //         child: Padding(
// //           padding: EdgeInsets.all(r.gap(24)),
// //           child: Text(
// //             'This category has no fields configured. Edit the category to add fields before adding items.',
// //             textAlign: TextAlign.center,
// //             style: TextStyle(
// //               fontFamily: 'Poppins',
// //               color: AppColors.textSecond,
// //               fontSize: r.sp(13),
// //             ),
// //           ),
// //         ),
// //       );
// //     }
// //     if (_isLoading) {
// //       return const Center(
// //         child: CircularProgressIndicator(color: AppColors.accentBlue),
// //       );
// //     }
// //     if (_error.isNotEmpty) {
// //       return Center(
// //         child: Padding(
// //           padding: EdgeInsets.all(r.gap(24)),
// //           child: Column(
// //             mainAxisSize: MainAxisSize.min,
// //             children: [
// //               Icon(Icons.error_outline, color: Colors.red, size: r.sp(48)),
// //               SizedBox(height: r.gap(12)),
// //               Text(
// //                 _error,
// //                 textAlign: TextAlign.center,
// //                 style: TextStyle(
// //                   fontFamily: 'Poppins',
// //                   color: AppColors.textSecond,
// //                   fontSize: r.sp(13),
// //                 ),
// //               ),
// //               SizedBox(height: r.gap(16)),
// //               GestureDetector(
// //                 onTap: _loadItems,
// //                 child: Container(
// //                   padding: EdgeInsets.symmetric(
// //                     horizontal: r.gap(24),
// //                     vertical: r.gap(10),
// //                   ),
// //                   decoration: BoxDecoration(
// //                     gradient: AppColors.gradient,
// //                     borderRadius: BorderRadius.circular(8),
// //                   ),
// //                   child: Text(
// //                     'Retry',
// //                     style: TextStyle(
// //                       fontFamily: 'Poppins',
// //                       color: Colors.white,
// //                       fontWeight: FontWeight.w600,
// //                       fontSize: r.sp(13),
// //                     ),
// //                   ),
// //                 ),
// //               ),
// //             ],
// //           ),
// //         ),
// //       );
// //     }

// //     return RefreshIndicator(
// //       color: AppColors.accentBlue,
// //       onRefresh: _loadItems,
// //       child: ListView(
// //         padding: EdgeInsets.all(r.gap(16)),
// //         children: [
// //           if (_filtered.isEmpty && _searchController.text.isEmpty)
// //             _buildEmptyHint(r)
// //           else if (_filtered.isEmpty)
// //             _buildNoResultsHint(r)
// //           else
// //             ..._filtered.asMap().entries.map(
// //               (e) => Padding(
// //                 padding: EdgeInsets.only(bottom: r.gap(10)),
// //                 child: _buildItemCard(e.key + 1, e.value, r),
// //               ),
// //             ),
// //           SizedBox(height: r.gap(4)),
// //           _buildAddItemCard(r),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildEmptyHint(ResponsiveHelper r) {
// //     return Padding(
// //       padding: EdgeInsets.symmetric(vertical: r.gap(24)),
// //       child: Column(
// //         children: [
// //           Icon(
// //             Icons.inventory_2_outlined,
// //             color: AppColors.textMuted,
// //             size: r.sp(44),
// //           ),
// //           SizedBox(height: r.gap(10)),
// //           Text(
// //             'No items yet — add the first one below',
// //             style: TextStyle(
// //               fontFamily: 'Poppins',
// //               color: AppColors.textSecond,
// //               fontSize: r.sp(13),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildNoResultsHint(ResponsiveHelper r) {
// //     return Padding(
// //       padding: EdgeInsets.symmetric(vertical: r.gap(24)),
// //       child: Center(
// //         child: Text(
// //           'No items match your search',
// //           style: TextStyle(
// //             fontFamily: 'Poppins',
// //             color: AppColors.textMuted,
// //             fontSize: r.sp(13),
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   // ── Item card (view / edit) ─────────────────────────────────────────────
// //   Widget _buildItemCard(
// //     int sNo,
// //     Map<String, dynamic> item,
// //     ResponsiveHelper r,
// //   ) {
// //     final itemId = item['_id']?.toString() ?? '';
// //     final isEditing = _editingItemId == itemId;

// //     return Container(
// //       decoration: BoxDecoration(
// //         color: AppColors.bgSurface,
// //         borderRadius: BorderRadius.circular(12),
// //         border: Border.all(color: AppColors.borderColor.withOpacity(0.25)),
// //         boxShadow: [
// //           BoxShadow(
// //             color: Colors.black.withOpacity(0.04),
// //             blurRadius: 6,
// //             offset: const Offset(0, 2),
// //           ),
// //         ],
// //       ),
// //       padding: EdgeInsets.all(r.gap(12)),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Row(
// //             children: [
// //               Container(
// //                 width: r.sp(22),
// //                 height: r.sp(22),
// //                 alignment: Alignment.center,
// //                 decoration: BoxDecoration(
// //                   color: AppColors.accentBlue.withOpacity(0.1),
// //                   borderRadius: BorderRadius.circular(6),
// //                 ),
// //                 child: Text(
// //                   '$sNo',
// //                   style: TextStyle(
// //                     fontFamily: 'Poppins',
// //                     fontWeight: FontWeight.w700,
// //                     fontSize: r.sp(11),
// //                     color: AppColors.accentBlue,
// //                   ),
// //                 ),
// //               ),
// //               const Spacer(),
// //               if (!isEditing) ...[
// //                 GestureDetector(
// //                   onTap: () => _startEdit(item),
// //                   child: Icon(
// //                     Icons.edit_outlined,
// //                     color: AppColors.accentBlue,
// //                     size: r.sp(17),
// //                   ),
// //                 ),
// //                 SizedBox(width: r.gap(12)),
// //                 GestureDetector(
// //                   onTap: () => _deleteItem(itemId),
// //                   child: Icon(
// //                     Icons.delete_outline_rounded,
// //                     color: Colors.red,
// //                     size: r.sp(18),
// //                   ),
// //                 ),
// //               ] else ...[
// //                 GestureDetector(
// //                   onTap: _isSavingEdit ? null : _cancelEdit,
// //                   child: Icon(
// //                     Icons.close,
// //                     color: AppColors.textMuted,
// //                     size: r.sp(18),
// //                   ),
// //                 ),
// //                 SizedBox(width: r.gap(12)),
// //                 GestureDetector(
// //                   onTap: _isSavingEdit ? null : () => _saveEdit(itemId),
// //                   child: _isSavingEdit
// //                       ? SizedBox(
// //                           width: r.sp(16),
// //                           height: r.sp(16),
// //                           child: const CircularProgressIndicator(
// //                             color: AppColors.accentBlue,
// //                             strokeWidth: 2,
// //                           ),
// //                         )
// //                       : Icon(
// //                           Icons.check_circle_outline,
// //                           color: Colors.green.shade600,
// //                           size: r.sp(19),
// //                         ),
// //                 ),
// //               ],
// //             ],
// //           ),
// //           SizedBox(height: r.gap(8)),
// //           ..._fieldDefs.map((f) {
// //             final key = (f['key'] ?? '').toString();
// //             final type = (f['type'] ?? 'text').toString();
// //             if (key.isEmpty) return const SizedBox.shrink();
// //             final data = (item['data'] as Map?) ?? {};
// //             return Padding(
// //               padding: EdgeInsets.only(bottom: r.gap(6)),
// //               child: isEditing
// //                   ? _editFieldRow(key, type, itemId, r)
// //                   : _viewFieldRow(key, type, data[key], r),
// //             );
// //           }),
// //           if (item['updatedAt'] != null && !isEditing) ...[
// //             SizedBox(height: r.gap(4)),
// //             Text(
// //               'Updated: ${item['updatedAt']}',
// //               style: TextStyle(
// //                 fontFamily: 'Poppins',
// //                 fontSize: r.sp(9),
// //                 color: AppColors.textMuted,
// //               ),
// //             ),
// //           ],
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _viewFieldRow(
// //     String key,
// //     String type,
// //     dynamic value,
// //     ResponsiveHelper r,
// //   ) {
// //     if (type == 'image') {
// //       final url = (value ?? '').toString();
// //       return Row(
// //         crossAxisAlignment: CrossAxisAlignment.center,
// //         children: [
// //           SizedBox(
// //             width: r.gap(90),
// //             child: Text(
// //               key.toUpperCase(),
// //               style: TextStyle(
// //                 fontFamily: 'Poppins',
// //                 fontWeight: FontWeight.w600,
// //                 fontSize: r.sp(9),
// //                 color: AppColors.textMuted,
// //                 letterSpacing: 0.3,
// //               ),
// //             ),
// //           ),
// //           Container(
// //             width: r.sp(40),
// //             height: r.sp(40),
// //             decoration: BoxDecoration(
// //               borderRadius: BorderRadius.circular(6),
// //               border: Border.all(color: AppColors.borderColor.withOpacity(0.3)),
// //               color: AppColors.bgItem,
// //             ),
// //             clipBehavior: Clip.antiAlias,
// //             child: url.isEmpty
// //                 ? Icon(
// //                     Icons.image_outlined,
// //                     color: AppColors.textMuted,
// //                     size: r.sp(18),
// //                   )
// //                 : Image.network(
// //                     url,
// //                     fit: BoxFit.cover,
// //                     errorBuilder: (_, __, ___) => Icon(
// //                       Icons.broken_image_outlined,
// //                       color: AppColors.textMuted,
// //                       size: r.sp(18),
// //                     ),
// //                   ),
// //           ),
// //         ],
// //       );
// //     }
// //     return Row(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         SizedBox(
// //           width: r.gap(90),
// //           child: Text(
// //             key.toUpperCase(),
// //             style: TextStyle(
// //               fontFamily: 'Poppins',
// //               fontWeight: FontWeight.w600,
// //               fontSize: r.sp(9),
// //               color: AppColors.textMuted,
// //               letterSpacing: 0.3,
// //             ),
// //           ),
// //         ),
// //         Expanded(
// //           child: Text(
// //             (value ?? '—').toString(),
// //             style: TextStyle(
// //               fontFamily: 'Poppins',
// //               fontSize: r.sp(12),
// //               color: AppColors.textPrimary,
// //             ),
// //           ),
// //         ),
// //       ],
// //     );
// //   }

// //   Widget _editFieldRow(
// //     String key,
// //     String type,
// //     String itemId,
// //     ResponsiveHelper r,
// //   ) {
// //     if (type == 'image') {
// //       return Row(
// //         crossAxisAlignment: CrossAxisAlignment.center,
// //         children: [
// //           SizedBox(
// //             width: r.gap(90),
// //             child: Text(
// //               key.toUpperCase(),
// //               style: TextStyle(
// //                 fontFamily: 'Poppins',
// //                 fontWeight: FontWeight.w600,
// //                 fontSize: r.sp(9),
// //                 color: AppColors.textMuted,
// //                 letterSpacing: 0.3,
// //               ),
// //             ),
// //           ),
// //           GestureDetector(
// //             onTap: _uploadingItemId == itemId
// //                 ? null
// //                 : () => _pickAndUploadItemImage(itemId),
// //             child: Container(
// //               padding: EdgeInsets.symmetric(
// //                 horizontal: r.gap(8),
// //                 vertical: r.gap(6),
// //               ),
// //               decoration: BoxDecoration(
// //                 color: AppColors.bgSurface,
// //                 borderRadius: BorderRadius.circular(7),
// //                 border: Border.all(
// //                   color: AppColors.accentBlue.withOpacity(0.4),
// //                 ),
// //               ),
// //               child: Row(
// //                 mainAxisSize: MainAxisSize.min,
// //                 children: [
// //                   _uploadingItemId == itemId
// //                       ? SizedBox(
// //                           width: r.sp(13),
// //                           height: r.sp(13),
// //                           child: const CircularProgressIndicator(
// //                             color: AppColors.accentBlue,
// //                             strokeWidth: 2,
// //                           ),
// //                         )
// //                       : Icon(
// //                           Icons.upload_outlined,
// //                           color: AppColors.accentBlue,
// //                           size: r.sp(13),
// //                         ),
// //                   SizedBox(width: r.gap(4)),
// //                   Text(
// //                     _uploadingItemId == itemId ? 'Uploading...' : 'Upload',
// //                     style: TextStyle(
// //                       fontFamily: 'Poppins',
// //                       fontSize: r.sp(10),
// //                       color: AppColors.accentBlue,
// //                       fontWeight: FontWeight.w600,
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ),
// //         ],
// //       );
// //     }
// //     return Row(
// //       crossAxisAlignment: CrossAxisAlignment.center,
// //       children: [
// //         SizedBox(
// //           width: r.gap(90),
// //           child: Text(
// //             key.toUpperCase(),
// //             style: TextStyle(
// //               fontFamily: 'Poppins',
// //               fontWeight: FontWeight.w600,
// //               fontSize: r.sp(9),
// //               color: AppColors.textMuted,
// //               letterSpacing: 0.3,
// //             ),
// //           ),
// //         ),
// //         Expanded(
// //           child: _smallInput(controller: _editControllers[key], r: r),
// //         ),
// //       ],
// //     );
// //   }

// //   // ── Add item card ────────────────────────────────────────────────────────
// //   Widget _buildAddItemCard(ResponsiveHelper r) {
// //     return Container(
// //       decoration: BoxDecoration(
// //         color: AppColors.bgItem,
// //         borderRadius: BorderRadius.circular(12),
// //         border: Border.all(color: AppColors.accentBlue.withOpacity(0.35)),
// //       ),
// //       padding: EdgeInsets.all(r.gap(12)),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Row(
// //             children: [
// //               Icon(
// //                 Icons.add_circle_outline,
// //                 color: AppColors.accentBlue,
// //                 size: r.sp(15),
// //               ),
// //               SizedBox(width: r.gap(6)),
// //               Text(
// //                 'Add New Item',
// //                 style: TextStyle(
// //                   fontFamily: 'Poppins',
// //                   fontWeight: FontWeight.w600,
// //                   fontSize: r.sp(12),
// //                   color: AppColors.accentBlue,
// //                 ),
// //               ),
// //             ],
// //           ),
// //           SizedBox(height: r.gap(10)),
// //           ..._fieldDefs.map((f) {
// //             final key = (f['key'] ?? '').toString();
// //             final type = (f['type'] ?? 'text').toString();
// //             if (key.isEmpty) return const SizedBox.shrink();
// //             if (type == 'image') {
// //               // Can't upload an image before the item has an _id — guide
// //               // the user to add the row first, then use the Edit (pencil)
// //               // icon on the new card to attach the image.
// //               return Padding(
// //                 padding: EdgeInsets.only(bottom: r.gap(8)),
// //                 child: Row(
// //                   crossAxisAlignment: CrossAxisAlignment.center,
// //                   children: [
// //                     SizedBox(
// //                       width: r.gap(90),
// //                       child: Text(
// //                         key.toUpperCase(),
// //                         style: TextStyle(
// //                           fontFamily: 'Poppins',
// //                           fontWeight: FontWeight.w600,
// //                           fontSize: r.sp(9),
// //                           color: AppColors.textMuted,
// //                           letterSpacing: 0.3,
// //                         ),
// //                       ),
// //                     ),
// //                     Expanded(
// //                       child: Text(
// //                         'Add row first, then tap edit to upload',
// //                         style: TextStyle(
// //                           fontFamily: 'Poppins',
// //                           fontSize: r.sp(9),
// //                           fontStyle: FontStyle.italic,
// //                           color: AppColors.textMuted,
// //                         ),
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               );
// //             }
// //             return Padding(
// //               padding: EdgeInsets.only(bottom: r.gap(8)),
// //               child: Row(
// //                 crossAxisAlignment: CrossAxisAlignment.center,
// //                 children: [
// //                   SizedBox(
// //                     width: r.gap(90),
// //                     child: Text(
// //                       key.toUpperCase(),
// //                       style: TextStyle(
// //                         fontFamily: 'Poppins',
// //                         fontWeight: FontWeight.w600,
// //                         fontSize: r.sp(9),
// //                         color: AppColors.textMuted,
// //                         letterSpacing: 0.3,
// //                       ),
// //                     ),
// //                   ),
// //                   Expanded(
// //                     child: _smallInput(
// //                       controller: _newItemControllers[key],
// //                       r: r,
// //                       hint: key,
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             );
// //           }),
// //           SizedBox(height: r.gap(4)),
// //           SizedBox(
// //             width: double.infinity,
// //             child: GestureDetector(
// //               onTap: _isSavingNew ? null : _saveNewItem,
// //               child: Container(
// //                 padding: EdgeInsets.symmetric(vertical: r.gap(10)),
// //                 decoration: BoxDecoration(
// //                   gradient: _isSavingNew ? null : AppColors.gradient,
// //                   color: _isSavingNew ? AppColors.textMuted : null,
// //                   borderRadius: BorderRadius.circular(8),
// //                 ),
// //                 alignment: Alignment.center,
// //                 child: _isSavingNew
// //                     ? const SizedBox(
// //                         width: 18,
// //                         height: 18,
// //                         child: CircularProgressIndicator(
// //                           color: Colors.white,
// //                           strokeWidth: 2,
// //                         ),
// //                       )
// //                     : Text(
// //                         '+ Add Row',
// //                         style: TextStyle(
// //                           fontFamily: 'Poppins',
// //                           fontWeight: FontWeight.w600,
// //                           fontSize: r.sp(12),
// //                           color: Colors.white,
// //                         ),
// //                       ),
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _smallInput({
// //     required TextEditingController? controller,
// //     required ResponsiveHelper r,
// //     String? hint,
// //   }) {
// //     return SizedBox(
// //       height: r.sp(34),
// //       child: TextField(
// //         controller: controller,
// //         style: TextStyle(
// //           fontFamily: 'Poppins',
// //           fontSize: r.sp(11),
// //           color: AppColors.textPrimary,
// //         ),
// //         decoration: InputDecoration(
// //           hintText: hint,
// //           hintStyle: TextStyle(
// //             fontFamily: 'Poppins',
// //             fontSize: r.sp(10),
// //             color: AppColors.textMuted,
// //           ),
// //           filled: true,
// //           fillColor: AppColors.bgSurface,
// //           isDense: true,
// //           contentPadding: EdgeInsets.symmetric(
// //             horizontal: r.gap(8),
// //             vertical: r.gap(6),
// //           ),
// //           border: OutlineInputBorder(
// //             borderRadius: BorderRadius.circular(7),
// //             borderSide: BorderSide(
// //               color: AppColors.borderColor.withOpacity(0.3),
// //             ),
// //           ),
// //           enabledBorder: OutlineInputBorder(
// //             borderRadius: BorderRadius.circular(7),
// //             borderSide: BorderSide(
// //               color: AppColors.borderColor.withOpacity(0.3),
// //             ),
// //           ),
// //           focusedBorder: OutlineInputBorder(
// //             borderRadius: BorderRadius.circular(7),
// //             borderSide: BorderSide(color: AppColors.accentBlue, width: 1.5),
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }

// // // ─────────────────────────────────────────────────────────────────────────────
// // // Scope & Disclaimer Config — What's Included / What's Not Included / Legal
// // // Disclaimer, three independently-saveable text areas per category, mapped
// // // to the existing service method updateCategoryDescription(categoryId,
// // // field, content) for field in {whatsIncluded, whatsNotIncluded, disclaimer}.
// // // ─────────────────────────────────────────────────────────────────────────────

// // class ScopeDisclaimerConfigPage extends StatefulWidget {
// //   final Map<String, dynamic> category;

// //   const ScopeDisclaimerConfigPage({Key? key, required this.category})
// //     : super(key: key);

// //   @override
// //   State<ScopeDisclaimerConfigPage> createState() =>
// //       _ScopeDisclaimerConfigPageState();
// // }

// // class _ScopeDisclaimerConfigPageState extends State<ScopeDisclaimerConfigPage> {
// //   final MaterialRateConfigService _service = MaterialRateConfigService();

// //   late final TextEditingController _includedController;
// //   late final TextEditingController _notIncludedController;
// //   late final TextEditingController _disclaimerController;

// //   bool _savingIncluded = false;
// //   bool _savingNotIncluded = false;
// //   bool _savingDisclaimer = false;

// //   String get _categoryId => widget.category['_id']?.toString() ?? '';
// //   String get _categoryName => widget.category['name']?.toString() ?? '';

// //   @override
// //   void initState() {
// //     super.initState();
// //     _includedController = TextEditingController(
// //       text: (widget.category['whatsIncluded'] ?? '').toString(),
// //     );
// //     _notIncludedController = TextEditingController(
// //       text: (widget.category['whatsNotIncluded'] ?? '').toString(),
// //     );
// //     _disclaimerController = TextEditingController(
// //       text: (widget.category['disclaimer'] ?? '').toString(),
// //     );
// //   }

// //   @override
// //   void dispose() {
// //     _includedController.dispose();
// //     _notIncludedController.dispose();
// //     _disclaimerController.dispose();
// //     super.dispose();
// //   }

// //   void _showSnack(String msg, {bool isError = true}) {
// //     ScaffoldMessenger.of(context).showSnackBar(
// //       SnackBar(
// //         backgroundColor: isError ? Colors.red : Colors.green.shade600,
// //         behavior: SnackBarBehavior.floating,
// //         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
// //         content: Text(
// //           msg,
// //           style: const TextStyle(fontFamily: 'Poppins', color: Colors.white),
// //         ),
// //       ),
// //     );
// //   }

// //   Future<void> _save({
// //     required String field,
// //     required String content,
// //     required void Function(bool) setSaving,
// //     required String successLabel,
// //   }) async {
// //     setSaving(true);
// //     setState(() {});
// //     try {
// //       await _service.updateCategoryDescription(
// //         categoryId: _categoryId,
// //         field: field,
// //         content: content,
// //       );
// //       _showSnack('$successLabel saved', isError: false);
// //     } catch (e) {
// //       _showSnack('Failed to save $successLabel: $e');
// //     } finally {
// //       setSaving(false);
// //       if (mounted) setState(() {});
// //     }
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     final r = ResponsiveHelper(context);
// //     return Scaffold(
// //       backgroundColor: AppColors.bgMain,
// //       body: SafeArea(
// //         child: Column(
// //           children: [
// //             _buildTopBar(r),
// //             Divider(height: 1, color: AppColors.borderColor.withOpacity(0.2)),
// //             Expanded(
// //               child: ListView(
// //                 padding: EdgeInsets.all(r.gap(16)),
// //                 children: [
// //                   _buildConfigCard(
// //                     r: r,
// //                     title: "WHAT'S INCLUDED",
// //                     titleColor: Colors.green.shade600,
// //                     borderColor: Colors.green.withOpacity(0.25),
// //                     controller: _includedController,
// //                     isSaving: _savingIncluded,
// //                     saveLabel: 'Save Included',
// //                     onSave: () => _save(
// //                       field: 'whatsIncluded',
// //                       content: _includedController.text.trim(),
// //                       setSaving: (v) => _savingIncluded = v,
// //                       successLabel: "What's Included",
// //                     ),
// //                   ),
// //                   SizedBox(height: r.gap(14)),
// //                   _buildConfigCard(
// //                     r: r,
// //                     title: "WHAT'S NOT INCLUDED",
// //                     titleColor: Colors.orange.shade700,
// //                     borderColor: Colors.orange.withOpacity(0.25),
// //                     controller: _notIncludedController,
// //                     isSaving: _savingNotIncluded,
// //                     saveLabel: 'Save Not Included',
// //                     saveButtonColor: AppColors.accentBlue,
// //                     onSave: () => _save(
// //                       field: 'whatsNotIncluded',
// //                       content: _notIncludedController.text.trim(),
// //                       setSaving: (v) => _savingNotIncluded = v,
// //                       successLabel: "What's Not Included",
// //                     ),
// //                   ),
// //                   SizedBox(height: r.gap(14)),
// //                   _buildConfigCard(
// //                     r: r,
// //                     title: 'LEGAL DISCLAIMER',
// //                     titleColor: AppColors.textPrimary,
// //                     borderColor: AppColors.borderColor.withOpacity(0.3),
// //                     controller: _disclaimerController,
// //                     isSaving: _savingDisclaimer,
// //                     saveLabel: 'Save Disclaimer',
// //                     saveButtonColor: Colors.black87,
// //                     onSave: () => _save(
// //                       field: 'disclaimer',
// //                       content: _disclaimerController.text.trim(),
// //                       setSaving: (v) => _savingDisclaimer = v,
// //                       successLabel: 'Legal Disclaimer',
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildTopBar(ResponsiveHelper r) {
// //     return Container(
// //       color: AppColors.bgSurface,
// //       padding: EdgeInsets.symmetric(horizontal: r.gap(8), vertical: r.gap(10)),
// //       child: Row(
// //         children: [
// //           IconButton(
// //             icon: Icon(
// //               Icons.arrow_back_ios_new_rounded,
// //               color: AppColors.textPrimary,
// //               size: r.sp(20),
// //             ),
// //             onPressed: () => Navigator.pop(context),
// //             padding: EdgeInsets.zero,
// //             constraints: const BoxConstraints(),
// //           ),
// //           SizedBox(width: r.gap(8)),
// //           Expanded(
// //             child: Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               mainAxisSize: MainAxisSize.min,
// //               children: [
// //                 Text(
// //                   'Scope & Disclaimer Config',
// //                   style: TextStyle(
// //                     fontFamily: 'Poppins',
// //                     fontWeight: FontWeight.w700,
// //                     color: AppColors.textPrimary,
// //                     fontSize: r.sp(15),
// //                   ),
// //                   overflow: TextOverflow.ellipsis,
// //                 ),
// //                 if (_categoryName.isNotEmpty)
// //                   Text(
// //                     'Category: $_categoryName',
// //                     style: TextStyle(
// //                       fontFamily: 'Poppins',
// //                       fontWeight: FontWeight.w600,
// //                       color: AppColors.accentBlue,
// //                       fontSize: r.sp(11),
// //                     ),
// //                   ),
// //               ],
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildConfigCard({
// //     required ResponsiveHelper r,
// //     required String title,
// //     required Color titleColor,
// //     required Color borderColor,
// //     required TextEditingController controller,
// //     required bool isSaving,
// //     required String saveLabel,
// //     required VoidCallback onSave,
// //     Color? saveButtonColor,
// //   }) {
// //     return Container(
// //       decoration: BoxDecoration(
// //         color: AppColors.bgSurface,
// //         borderRadius: BorderRadius.circular(14),
// //         border: Border.all(color: borderColor),
// //       ),
// //       padding: EdgeInsets.all(r.gap(14)),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Row(
// //             children: [
// //               Expanded(
// //                 child: Text(
// //                   title,
// //                   style: TextStyle(
// //                     fontFamily: 'Poppins',
// //                     fontWeight: FontWeight.w700,
// //                     fontSize: r.sp(12),
// //                     color: titleColor,
// //                     letterSpacing: 0.3,
// //                   ),
// //                 ),
// //               ),
// //               GestureDetector(
// //                 onTap: isSaving ? null : onSave,
// //                 child: Container(
// //                   padding: EdgeInsets.symmetric(
// //                     horizontal: r.gap(12),
// //                     vertical: r.gap(8),
// //                   ),
// //                   decoration: BoxDecoration(
// //                     color: isSaving
// //                         ? AppColors.textMuted
// //                         : (saveButtonColor ?? AppColors.accentBlue),
// //                     borderRadius: BorderRadius.circular(8),
// //                   ),
// //                   child: isSaving
// //                       ? SizedBox(
// //                           width: r.sp(14),
// //                           height: r.sp(14),
// //                           child: const CircularProgressIndicator(
// //                             color: Colors.white,
// //                             strokeWidth: 2,
// //                           ),
// //                         )
// //                       : Text(
// //                           saveLabel,
// //                           style: TextStyle(
// //                             fontFamily: 'Poppins',
// //                             fontWeight: FontWeight.w600,
// //                             fontSize: r.sp(11),
// //                             color: Colors.white,
// //                           ),
// //                         ),
// //                 ),
// //               ),
// //             ],
// //           ),
// //           SizedBox(height: r.gap(2)),
// //           Text(
// //             'Tip: Press Ctrl + Enter to save quickly',
// //             style: TextStyle(
// //               fontFamily: 'Poppins',
// //               fontSize: r.sp(9),
// //               color: AppColors.textMuted,
// //             ),
// //           ),
// //           SizedBox(height: r.gap(8)),
// //           Shortcuts(
// //             shortcuts: <LogicalKeySet, Intent>{
// //               LogicalKeySet(
// //                 LogicalKeyboardKey.control,
// //                 LogicalKeyboardKey.enter,
// //               ): const ActivateIntent(),
// //               LogicalKeySet(LogicalKeyboardKey.meta, LogicalKeyboardKey.enter):
// //                   const ActivateIntent(),
// //             },
// //             child: Actions(
// //               actions: <Type, Action<Intent>>{
// //                 ActivateIntent: CallbackAction<ActivateIntent>(
// //                   onInvoke: (_) {
// //                     if (!isSaving) onSave();
// //                     return null;
// //                   },
// //                 ),
// //               },
// //               child: Focus(
// //                 autofocus: false,
// //                 child: TextField(
// //                   controller: controller,
// //                   minLines: 4,
// //                   maxLines: 8,
// //                   style: TextStyle(
// //                     fontFamily: 'Poppins',
// //                     fontSize: r.sp(12),
// //                     color: AppColors.textPrimary,
// //                   ),
// //                   decoration: InputDecoration(
// //                     filled: true,
// //                     fillColor: AppColors.bgItem,
// //                     contentPadding: EdgeInsets.symmetric(
// //                       horizontal: r.gap(10),
// //                       vertical: r.gap(10),
// //                     ),
// //                     border: OutlineInputBorder(
// //                       borderRadius: BorderRadius.circular(8),
// //                       borderSide: BorderSide(
// //                         color: AppColors.borderColor.withOpacity(0.3),
// //                       ),
// //                     ),
// //                     enabledBorder: OutlineInputBorder(
// //                       borderRadius: BorderRadius.circular(8),
// //                       borderSide: BorderSide(
// //                         color: AppColors.borderColor.withOpacity(0.3),
// //                       ),
// //                     ),
// //                     focusedBorder: OutlineInputBorder(
// //                       borderRadius: BorderRadius.circular(8),
// //                       borderSide: BorderSide(
// //                         color: AppColors.accentBlue,
// //                         width: 1.5,
// //                       ),
// //                     ),
// //                   ),
// //                 ),
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }
// import 'dart:io';

// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:vertical_living/services/RateConfiguration/materialrateconfig.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/utiils/responsive_helper.dart';
// import 'package:vertical_living/views/ProjectsDrawer/Rateconfig/rateconfigcatalogue.dart';
// import 'package:vertical_living/views/ProjectsDrawer/Rateconfig/rateconfighistorypage.dart';

// /// Mobile card-based item list for a single Rate Config category.
// /// Columns are dynamic — built from category['fields'] (each field has a
// /// `key` and `type`: text | number | dimension | image), plus the fixed
// /// Brand / thickness-style extra fields the backend stores per item,
// /// matching the web reference table (S.NO | dimension cols | Brand |
// /// thickness | Activity).
// ///
// /// On phone-width screens a wide table doesn't fit, so each item renders as
// /// a card: field label -> value pairs stacked vertically, with inline edit
// /// and a trailing "+ Add Item" card that mirrors the web's blank input row.
// /// Fields of type `image` render as a thumbnail + tap-to-pick, uploaded via
// /// MaterialRateConfigService.uploadCategoryItemImage.
// class RateConfigItemsPage extends StatefulWidget {
//   final String organizationId;
//   final Map<String, dynamic> category;

//   const RateConfigItemsPage({
//     Key? key,
//     required this.organizationId,
//     required this.category,
//   }) : super(key: key);

//   @override
//   State<RateConfigItemsPage> createState() => _RateConfigItemsPageState();
// }

// class _RateConfigItemsPageState extends State<RateConfigItemsPage> {
//   final MaterialRateConfigService _service = MaterialRateConfigService();
//   final TextEditingController _searchController = TextEditingController();

//   List<Map<String, dynamic>> _fieldDefs = [];
//   List<Map<String, dynamic>> _items = [];
//   List<Map<String, dynamic>> _filtered = [];

//   bool _isLoading = true;
//   String _error = '';

//   // Inline "add new item" row state — one TextEditingController per field key.
//   final Map<String, TextEditingController> _newItemControllers = {};
//   bool _isSavingNew = false;

//   // Track which item is currently being edited (by id), and its draft values.
//   String? _editingItemId;
//   final Map<String, TextEditingController> _editControllers = {};
//   bool _isSavingEdit = false;

//   // Image-field state: which item is currently uploading (to disable the
//   // upload button / show a spinner) while editing an existing item.
//   String? _uploadingItemId;

//   String get _categoryId => widget.category['_id']?.toString() ?? '';
//   String get _categoryName => widget.category['name']?.toString() ?? 'Items';

//   @override
//   void initState() {
//     super.initState();
//     _fieldDefs =
//         (widget.category['fields'] as List?)
//             ?.whereType<Map>()
//             .map((f) => Map<String, dynamic>.from(f))
//             .toList() ??
//         [];
//     for (final f in _fieldDefs) {
//       final key = (f['key'] ?? '').toString();
//       if (key.isEmpty) continue;
//       _newItemControllers[key] = TextEditingController();
//     }
//     _loadItems();
//     _searchController.addListener(_onSearch);
//   }

//   @override
//   void dispose() {
//     _searchController.dispose();
//     for (final c in _newItemControllers.values) {
//       c.dispose();
//     }
//     for (final c in _editControllers.values) {
//       c.dispose();
//     }
//     super.dispose();
//   }

//   void _onSearch() {
//     final q = _searchController.text.toLowerCase();
//     setState(() {
//       _filtered = q.isEmpty
//           ? List.from(_items)
//           : _items.where((item) {
//               final data = (item['data'] as Map?) ?? {};
//               return _fieldDefs.any((f) {
//                 final key = (f['key'] ?? '').toString();
//                 final val = (data[key] ?? '').toString().toLowerCase();
//                 return val.contains(q);
//               });
//             }).toList();
//     });
//   }

//   Future<void> _loadItems() async {
//     setState(() {
//       _isLoading = true;
//       _error = '';
//     });
//     try {
//       final data = await _service.getCategoryItems(_categoryId);
//       setState(() {
//         _items = data.whereType<Map<String, dynamic>>().toList();
//         _filtered = List.from(_items);
//         _isLoading = false;
//       });
//     } catch (e) {
//       setState(() {
//         _error = e.toString();
//         _isLoading = false;
//       });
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

//   // ── Image upload (existing item) ───────────────────────────────────────
//   Future<void> _pickAndUploadItemImage(String itemId) async {
//     final picker = ImagePicker();
//     final XFile? picked = await picker.pickImage(
//       source: ImageSource.gallery,
//       imageQuality: 85,
//     );
//     if (picked == null) return;

//     setState(() => _uploadingItemId = itemId);
//     try {
//       await _service.uploadCategoryItemImage(
//         itemId: itemId,
//         imageFile: File(picked.path),
//       );
//       _showSnack('Image uploaded', isError: false);
//       await _loadItems();
//     } catch (e) {
//       _showSnack('Failed to upload image: $e');
//     } finally {
//       if (mounted) setState(() => _uploadingItemId = null);
//     }
//   }

//   // ── Image upload (new item, before it's saved) ───────────────────────────
//   // The backend's uploadCategoryItemImage takes an itemId, but a new item
//   // doesn't have one yet. Pragmatic approach: create the item first (via
//   // the normal Add Row flow), then immediately re-open it for edit so the
//   // user can attach the image — this avoids inventing a "pending upload"
//   // endpoint that doesn't exist. The new-item image field shows a hint
//   // instead of an upload button to make this flow clear.

//   // ── Add new item ────────────────────────────────────────────────────────
//   Future<void> _saveNewItem() async {
//     final fieldData = <String, dynamic>{};
//     for (final f in _fieldDefs) {
//       final key = (f['key'] ?? '').toString();
//       if (key.isEmpty) continue;
//       final raw = _newItemControllers[key]?.text.trim() ?? '';
//       fieldData[key] = raw;
//     }
//     final hasAnyValue = fieldData.values.any((v) => v.toString().isNotEmpty);
//     if (!hasAnyValue) {
//       _showSnack('Fill at least one field before adding a row');
//       return;
//     }

//     // Items are stored with field values nested under `data` (confirmed via
//     // getCategoryItems response shape: { _id, categoryId, data: {...}, ... }).
//     final payload = {'data': fieldData};

//     setState(() => _isSavingNew = true);
//     try {
//       await _service.createCategoryItems(
//         organizationId: widget.organizationId,
//         categoryId: _categoryId,
//         items: [payload],
//       );
//       for (final c in _newItemControllers.values) {
//         c.clear();
//       }
//       _showSnack('Item added', isError: false);
//       await _loadItems();
//     } catch (e) {
//       _showSnack('Failed to add item: $e');
//     } finally {
//       if (mounted) setState(() => _isSavingNew = false);
//     }
//   }

//   // ── Edit existing item ──────────────────────────────────────────────────
//   void _startEdit(Map<String, dynamic> item) {
//     for (final c in _editControllers.values) {
//       c.dispose();
//     }
//     _editControllers.clear();
//     final data = (item['data'] as Map?) ?? {};
//     for (final f in _fieldDefs) {
//       final key = (f['key'] ?? '').toString();
//       if (key.isEmpty) continue;
//       _editControllers[key] = TextEditingController(
//         text: (data[key] ?? '').toString(),
//       );
//     }
//     setState(() => _editingItemId = item['_id']?.toString());
//   }

//   void _cancelEdit() {
//     setState(() => _editingItemId = null);
//   }

//   Future<void> _saveEdit(String itemId) async {
//     final fieldData = <String, dynamic>{};
//     for (final f in _fieldDefs) {
//       final key = (f['key'] ?? '').toString();
//       if (key.isEmpty) continue;
//       fieldData[key] = _editControllers[key]?.text.trim() ?? '';
//     }
//     final payload = {'data': fieldData};

//     setState(() => _isSavingEdit = true);
//     try {
//       await _service.updateItem(itemId, payload);
//       _showSnack('Item updated', isError: false);
//       setState(() => _editingItemId = null);
//       await _loadItems();
//     } catch (e) {
//       _showSnack('Failed to update item: $e');
//     } finally {
//       if (mounted) setState(() => _isSavingEdit = false);
//     }
//   }

//   Future<void> _deleteItem(String itemId) async {
//     final r = ResponsiveHelper(context);
//     final confirm = await showDialog<bool>(
//       context: context,
//       builder: (_) => AlertDialog(
//         backgroundColor: AppColors.bgCard,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         title: Text(
//           'Delete this item?',
//           style: TextStyle(
//             fontFamily: 'Poppins',
//             fontWeight: FontWeight.w600,
//             color: AppColors.textPrimary,
//             fontSize: r.sp(16),
//           ),
//         ),
//         content: Text(
//           'This will permanently remove the item.',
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
//       await _service.deleteItem(itemId);
//       _showSnack('Item deleted', isError: false);
//       await _loadItems();
//     } catch (e) {
//       _showSnack('Failed to delete: $e');
//     }
//   }

//   void _openScopeConfig() {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => ScopeDisclaimerConfigPage(category: widget.category),
//       ),
//     );
//   }

//   void _openCatalogue() {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => RateConfigCataloguePage(
//           organizationId: widget.organizationId,
//           category: widget.category,
//         ),
//       ),
//     );
//   }

//   void _openHistory() {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => RateConfigHistoryPage(
//           organizationId: widget.organizationId,
//           category: widget.category,
//         ),
//       ),
//     );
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
//           Expanded(
//             child: Text(
//               _categoryName,
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontWeight: FontWeight.w700,
//                 color: AppColors.textPrimary,
//                 fontSize: r.sp(16),
//               ),
//               overflow: TextOverflow.ellipsis,
//             ),
//           ),
//           GestureDetector(
//             onTap: _openHistory,
//             child: Container(
//               margin: EdgeInsets.only(right: r.gap(8)),
//               padding: EdgeInsets.symmetric(
//                 horizontal: r.gap(10),
//                 vertical: r.gap(7),
//               ),
//               decoration: BoxDecoration(
//                 color: Colors.deepPurple.shade400,
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(
//                     Icons.history_rounded,
//                     color: Colors.white,
//                     size: r.sp(14),
//                   ),
//                   SizedBox(width: r.gap(4)),
//                   Text(
//                     'History',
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
//           GestureDetector(
//             onTap: _openCatalogue,
//             child: Container(
//               margin: EdgeInsets.only(right: r.gap(8)),
//               padding: EdgeInsets.symmetric(
//                 horizontal: r.gap(10),
//                 vertical: r.gap(7),
//               ),
//               decoration: BoxDecoration(
//                 color: AppColors.accentBlue,
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(
//                     Icons.collections_bookmark_outlined,
//                     color: Colors.white,
//                     size: r.sp(14),
//                   ),
//                   SizedBox(width: r.gap(4)),
//                   Text(
//                     'Catalogue',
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
//           GestureDetector(
//             onTap: _openScopeConfig,
//             child: Container(
//               padding: EdgeInsets.symmetric(
//                 horizontal: r.gap(10),
//                 vertical: r.gap(7),
//               ),
//               decoration: BoxDecoration(
//                 gradient: AppColors.gradient,
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(
//                     Icons.description_outlined,
//                     color: Colors.white,
//                     size: r.sp(14),
//                   ),
//                   SizedBox(width: r.gap(4)),
//                   Text(
//                     'Scope',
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

//   Widget _buildToolbar(ResponsiveHelper r) {
//     return Container(
//       color: AppColors.bgSurface,
//       padding: EdgeInsets.fromLTRB(r.gap(12), r.gap(8), r.gap(12), r.gap(10)),
//       child: SizedBox(
//         height: 38,
//         child: TextField(
//           controller: _searchController,
//           style: TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: r.sp(12),
//             color: AppColors.textPrimary,
//           ),
//           decoration: InputDecoration(
//             hintText: 'Search items...',
//             hintStyle: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: r.sp(11),
//               color: AppColors.textMuted,
//             ),
//             prefixIcon: Icon(
//               Icons.search,
//               color: AppColors.textMuted,
//               size: r.sp(16),
//             ),
//             filled: true,
//             fillColor: AppColors.bgItem,
//             contentPadding: const EdgeInsets.symmetric(vertical: 8),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: BorderSide(
//                 color: AppColors.borderColor.withOpacity(0.3),
//               ),
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: BorderSide(
//                 color: AppColors.borderColor.withOpacity(0.3),
//               ),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: BorderSide(color: AppColors.accentBlue),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildBody(ResponsiveHelper r) {
//     if (_fieldDefs.isEmpty) {
//       return Center(
//         child: Padding(
//           padding: EdgeInsets.all(r.gap(24)),
//           child: Text(
//             'This category has no fields configured. Edit the category to add fields before adding items.',
//             textAlign: TextAlign.center,
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               color: AppColors.textSecond,
//               fontSize: r.sp(13),
//             ),
//           ),
//         ),
//       );
//     }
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
//                 onTap: _loadItems,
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

//     return RefreshIndicator(
//       color: AppColors.accentBlue,
//       onRefresh: _loadItems,
//       child: ListView(
//         padding: EdgeInsets.all(r.gap(16)),
//         children: [
//           if (_filtered.isEmpty && _searchController.text.isEmpty)
//             _buildEmptyHint(r)
//           else if (_filtered.isEmpty)
//             _buildNoResultsHint(r)
//           else
//             ..._filtered.asMap().entries.map(
//               (e) => Padding(
//                 padding: EdgeInsets.only(bottom: r.gap(10)),
//                 child: _buildItemCard(e.key + 1, e.value, r),
//               ),
//             ),
//           SizedBox(height: r.gap(4)),
//           _buildAddItemCard(r),
//         ],
//       ),
//     );
//   }

//   Widget _buildEmptyHint(ResponsiveHelper r) {
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: r.gap(24)),
//       child: Column(
//         children: [
//           Icon(
//             Icons.inventory_2_outlined,
//             color: AppColors.textMuted,
//             size: r.sp(44),
//           ),
//           SizedBox(height: r.gap(10)),
//           Text(
//             'No items yet — add the first one below',
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               color: AppColors.textSecond,
//               fontSize: r.sp(13),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildNoResultsHint(ResponsiveHelper r) {
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: r.gap(24)),
//       child: Center(
//         child: Text(
//           'No items match your search',
//           style: TextStyle(
//             fontFamily: 'Poppins',
//             color: AppColors.textMuted,
//             fontSize: r.sp(13),
//           ),
//         ),
//       ),
//     );
//   }

//   // ── Item card (view / edit) ─────────────────────────────────────────────
//   Widget _buildItemCard(
//     int sNo,
//     Map<String, dynamic> item,
//     ResponsiveHelper r,
//   ) {
//     final itemId = item['_id']?.toString() ?? '';
//     final isEditing = _editingItemId == itemId;

//     return Container(
//       decoration: BoxDecoration(
//         color: AppColors.bgSurface,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: AppColors.borderColor.withOpacity(0.25)),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 6,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       padding: EdgeInsets.all(r.gap(12)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Container(
//                 width: r.sp(22),
//                 height: r.sp(22),
//                 alignment: Alignment.center,
//                 decoration: BoxDecoration(
//                   color: AppColors.accentBlue.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(6),
//                 ),
//                 child: Text(
//                   '$sNo',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontWeight: FontWeight.w700,
//                     fontSize: r.sp(11),
//                     color: AppColors.accentBlue,
//                   ),
//                 ),
//               ),
//               const Spacer(),
//               if (!isEditing) ...[
//                 GestureDetector(
//                   onTap: () => _startEdit(item),
//                   child: Icon(
//                     Icons.edit_outlined,
//                     color: AppColors.accentBlue,
//                     size: r.sp(17),
//                   ),
//                 ),
//                 SizedBox(width: r.gap(12)),
//                 GestureDetector(
//                   onTap: () => _deleteItem(itemId),
//                   child: Icon(
//                     Icons.delete_outline_rounded,
//                     color: Colors.red,
//                     size: r.sp(18),
//                   ),
//                 ),
//               ] else ...[
//                 GestureDetector(
//                   onTap: _isSavingEdit ? null : _cancelEdit,
//                   child: Icon(
//                     Icons.close,
//                     color: AppColors.textMuted,
//                     size: r.sp(18),
//                   ),
//                 ),
//                 SizedBox(width: r.gap(12)),
//                 GestureDetector(
//                   onTap: _isSavingEdit ? null : () => _saveEdit(itemId),
//                   child: _isSavingEdit
//                       ? SizedBox(
//                           width: r.sp(16),
//                           height: r.sp(16),
//                           child: const CircularProgressIndicator(
//                             color: AppColors.accentBlue,
//                             strokeWidth: 2,
//                           ),
//                         )
//                       : Icon(
//                           Icons.check_circle_outline,
//                           color: Colors.green.shade600,
//                           size: r.sp(19),
//                         ),
//                 ),
//               ],
//             ],
//           ),
//           SizedBox(height: r.gap(8)),
//           ..._fieldDefs.map((f) {
//             final key = (f['key'] ?? '').toString();
//             final type = (f['type'] ?? 'text').toString();
//             if (key.isEmpty) return const SizedBox.shrink();
//             final data = (item['data'] as Map?) ?? {};
//             return Padding(
//               padding: EdgeInsets.only(bottom: r.gap(6)),
//               child: isEditing
//                   ? _editFieldRow(key, type, itemId, r)
//                   : _viewFieldRow(key, type, data[key], r),
//             );
//           }),
//           if (item['updatedAt'] != null && !isEditing) ...[
//             SizedBox(height: r.gap(4)),
//             Text(
//               'Updated: ${item['updatedAt']}',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: r.sp(9),
//                 color: AppColors.textMuted,
//               ),
//             ),
//           ],
//         ],
//       ),
//     );
//   }

//   Widget _viewFieldRow(
//     String key,
//     String type,
//     dynamic value,
//     ResponsiveHelper r,
//   ) {
//     if (type == 'image') {
//       final url = (value ?? '').toString();
//       return Row(
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           SizedBox(
//             width: r.gap(90),
//             child: Text(
//               key.toUpperCase(),
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontWeight: FontWeight.w600,
//                 fontSize: r.sp(9),
//                 color: AppColors.textMuted,
//                 letterSpacing: 0.3,
//               ),
//             ),
//           ),
//           Container(
//             width: r.sp(40),
//             height: r.sp(40),
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(6),
//               border: Border.all(color: AppColors.borderColor.withOpacity(0.3)),
//               color: AppColors.bgItem,
//             ),
//             clipBehavior: Clip.antiAlias,
//             child: url.isEmpty
//                 ? Icon(
//                     Icons.image_outlined,
//                     color: AppColors.textMuted,
//                     size: r.sp(18),
//                   )
//                 : Image.network(
//                     url,
//                     fit: BoxFit.cover,
//                     errorBuilder: (_, __, ___) => Icon(
//                       Icons.broken_image_outlined,
//                       color: AppColors.textMuted,
//                       size: r.sp(18),
//                     ),
//                   ),
//           ),
//         ],
//       );
//     }
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         SizedBox(
//           width: r.gap(90),
//           child: Text(
//             key.toUpperCase(),
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontWeight: FontWeight.w600,
//               fontSize: r.sp(9),
//               color: AppColors.textMuted,
//               letterSpacing: 0.3,
//             ),
//           ),
//         ),
//         Expanded(
//           child: Text(
//             (value ?? '—').toString(),
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: r.sp(12),
//               color: AppColors.textPrimary,
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _editFieldRow(
//     String key,
//     String type,
//     String itemId,
//     ResponsiveHelper r,
//   ) {
//     if (type == 'image') {
//       return Row(
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           SizedBox(
//             width: r.gap(90),
//             child: Text(
//               key.toUpperCase(),
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontWeight: FontWeight.w600,
//                 fontSize: r.sp(9),
//                 color: AppColors.textMuted,
//                 letterSpacing: 0.3,
//               ),
//             ),
//           ),
//           GestureDetector(
//             onTap: _uploadingItemId == itemId
//                 ? null
//                 : () => _pickAndUploadItemImage(itemId),
//             child: Container(
//               padding: EdgeInsets.symmetric(
//                 horizontal: r.gap(8),
//                 vertical: r.gap(6),
//               ),
//               decoration: BoxDecoration(
//                 color: AppColors.bgSurface,
//                 borderRadius: BorderRadius.circular(7),
//                 border: Border.all(
//                   color: AppColors.accentBlue.withOpacity(0.4),
//                 ),
//               ),
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   _uploadingItemId == itemId
//                       ? SizedBox(
//                           width: r.sp(13),
//                           height: r.sp(13),
//                           child: const CircularProgressIndicator(
//                             color: AppColors.accentBlue,
//                             strokeWidth: 2,
//                           ),
//                         )
//                       : Icon(
//                           Icons.upload_outlined,
//                           color: AppColors.accentBlue,
//                           size: r.sp(13),
//                         ),
//                   SizedBox(width: r.gap(4)),
//                   Text(
//                     _uploadingItemId == itemId ? 'Uploading...' : 'Upload',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: r.sp(10),
//                       color: AppColors.accentBlue,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       );
//     }
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.center,
//       children: [
//         SizedBox(
//           width: r.gap(90),
//           child: Text(
//             key.toUpperCase(),
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontWeight: FontWeight.w600,
//               fontSize: r.sp(9),
//               color: AppColors.textMuted,
//               letterSpacing: 0.3,
//             ),
//           ),
//         ),
//         Expanded(
//           child: _smallInput(controller: _editControllers[key], r: r),
//         ),
//       ],
//     );
//   }

//   // ── Add item card ────────────────────────────────────────────────────────
//   Widget _buildAddItemCard(ResponsiveHelper r) {
//     return Container(
//       decoration: BoxDecoration(
//         color: AppColors.bgItem,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: AppColors.accentBlue.withOpacity(0.35)),
//       ),
//       padding: EdgeInsets.all(r.gap(12)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Icon(
//                 Icons.add_circle_outline,
//                 color: AppColors.accentBlue,
//                 size: r.sp(15),
//               ),
//               SizedBox(width: r.gap(6)),
//               Text(
//                 'Add New Item',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontWeight: FontWeight.w600,
//                   fontSize: r.sp(12),
//                   color: AppColors.accentBlue,
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: r.gap(10)),
//           ..._fieldDefs.map((f) {
//             final key = (f['key'] ?? '').toString();
//             final type = (f['type'] ?? 'text').toString();
//             if (key.isEmpty) return const SizedBox.shrink();
//             if (type == 'image') {
//               // Can't upload an image before the item has an _id — guide
//               // the user to add the row first, then use the Edit (pencil)
//               // icon on the new card to attach the image.
//               return Padding(
//                 padding: EdgeInsets.only(bottom: r.gap(8)),
//                 child: Row(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   children: [
//                     SizedBox(
//                       width: r.gap(90),
//                       child: Text(
//                         key.toUpperCase(),
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           fontWeight: FontWeight.w600,
//                           fontSize: r.sp(9),
//                           color: AppColors.textMuted,
//                           letterSpacing: 0.3,
//                         ),
//                       ),
//                     ),
//                     Expanded(
//                       child: Text(
//                         'Add row first, then tap edit to upload',
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: r.sp(9),
//                           fontStyle: FontStyle.italic,
//                           color: AppColors.textMuted,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               );
//             }
//             return Padding(
//               padding: EdgeInsets.only(bottom: r.gap(8)),
//               child: Row(
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 children: [
//                   SizedBox(
//                     width: r.gap(90),
//                     child: Text(
//                       key.toUpperCase(),
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         fontWeight: FontWeight.w600,
//                         fontSize: r.sp(9),
//                         color: AppColors.textMuted,
//                         letterSpacing: 0.3,
//                       ),
//                     ),
//                   ),
//                   Expanded(
//                     child: _smallInput(
//                       controller: _newItemControllers[key],
//                       r: r,
//                       hint: key,
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           }),
//           SizedBox(height: r.gap(4)),
//           SizedBox(
//             width: double.infinity,
//             child: GestureDetector(
//               onTap: _isSavingNew ? null : _saveNewItem,
//               child: Container(
//                 padding: EdgeInsets.symmetric(vertical: r.gap(10)),
//                 decoration: BoxDecoration(
//                   gradient: _isSavingNew ? null : AppColors.gradient,
//                   color: _isSavingNew ? AppColors.textMuted : null,
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 alignment: Alignment.center,
//                 child: _isSavingNew
//                     ? const SizedBox(
//                         width: 18,
//                         height: 18,
//                         child: CircularProgressIndicator(
//                           color: Colors.white,
//                           strokeWidth: 2,
//                         ),
//                       )
//                     : Text(
//                         '+ Add Row',
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           fontWeight: FontWeight.w600,
//                           fontSize: r.sp(12),
//                           color: Colors.white,
//                         ),
//                       ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _smallInput({
//     required TextEditingController? controller,
//     required ResponsiveHelper r,
//     String? hint,
//   }) {
//     return SizedBox(
//       height: r.sp(34),
//       child: TextField(
//         controller: controller,
//         style: TextStyle(
//           fontFamily: 'Poppins',
//           fontSize: r.sp(11),
//           color: AppColors.textPrimary,
//         ),
//         decoration: InputDecoration(
//           hintText: hint,
//           hintStyle: TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: r.sp(10),
//             color: AppColors.textMuted,
//           ),
//           filled: true,
//           fillColor: AppColors.bgSurface,
//           isDense: true,
//           contentPadding: EdgeInsets.symmetric(
//             horizontal: r.gap(8),
//             vertical: r.gap(6),
//           ),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(7),
//             borderSide: BorderSide(
//               color: AppColors.borderColor.withOpacity(0.3),
//             ),
//           ),
//           enabledBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(7),
//             borderSide: BorderSide(
//               color: AppColors.borderColor.withOpacity(0.3),
//             ),
//           ),
//           focusedBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(7),
//             borderSide: BorderSide(color: AppColors.accentBlue, width: 1.5),
//           ),
//         ),
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────────────────────
// // Scope & Disclaimer Config — What's Included / What's Not Included / Legal
// // Disclaimer, three independently-saveable text areas per category, mapped
// // to the existing service method updateCategoryDescription(categoryId,
// // field, content) for field in {whatsIncluded, whatsNotIncluded, disclaimer}.
// // ─────────────────────────────────────────────────────────────────────────────

// class ScopeDisclaimerConfigPage extends StatefulWidget {
//   final Map<String, dynamic> category;

//   const ScopeDisclaimerConfigPage({Key? key, required this.category})
//     : super(key: key);

//   @override
//   State<ScopeDisclaimerConfigPage> createState() =>
//       _ScopeDisclaimerConfigPageState();
// }

// class _ScopeDisclaimerConfigPageState extends State<ScopeDisclaimerConfigPage> {
//   final MaterialRateConfigService _service = MaterialRateConfigService();

//   late final TextEditingController _includedController;
//   late final TextEditingController _notIncludedController;
//   late final TextEditingController _disclaimerController;

//   bool _savingIncluded = false;
//   bool _savingNotIncluded = false;
//   bool _savingDisclaimer = false;

//   String get _categoryId => widget.category['_id']?.toString() ?? '';
//   String get _categoryName => widget.category['name']?.toString() ?? '';

//   @override
//   void initState() {
//     super.initState();
//     _includedController = TextEditingController(
//       text: (widget.category['whatsIncluded'] ?? '').toString(),
//     );
//     _notIncludedController = TextEditingController(
//       text: (widget.category['whatsNotIncluded'] ?? '').toString(),
//     );
//     _disclaimerController = TextEditingController(
//       text: (widget.category['disclaimer'] ?? '').toString(),
//     );
//   }

//   @override
//   void dispose() {
//     _includedController.dispose();
//     _notIncludedController.dispose();
//     _disclaimerController.dispose();
//     super.dispose();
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

//   Future<void> _save({
//     required String field,
//     required String content,
//     required void Function(bool) setSaving,
//     required String successLabel,
//   }) async {
//     setSaving(true);
//     setState(() {});
//     try {
//       await _service.updateCategoryDescription(
//         categoryId: _categoryId,
//         field: field,
//         content: content,
//       );
//       _showSnack('$successLabel saved', isError: false);
//     } catch (e) {
//       _showSnack('Failed to save $successLabel: $e');
//     } finally {
//       setSaving(false);
//       if (mounted) setState(() {});
//     }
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
//             Divider(height: 1, color: AppColors.borderColor.withOpacity(0.2)),
//             Expanded(
//               child: ListView(
//                 padding: EdgeInsets.all(r.gap(16)),
//                 children: [
//                   _buildConfigCard(
//                     r: r,
//                     title: "WHAT'S INCLUDED",
//                     titleColor: Colors.green.shade600,
//                     borderColor: Colors.green.withOpacity(0.25),
//                     controller: _includedController,
//                     isSaving: _savingIncluded,
//                     saveLabel: 'Save Included',
//                     onSave: () => _save(
//                       field: 'whatsIncluded',
//                       content: _includedController.text.trim(),
//                       setSaving: (v) => _savingIncluded = v,
//                       successLabel: "What's Included",
//                     ),
//                   ),
//                   SizedBox(height: r.gap(14)),
//                   _buildConfigCard(
//                     r: r,
//                     title: "WHAT'S NOT INCLUDED",
//                     titleColor: Colors.orange.shade700,
//                     borderColor: Colors.orange.withOpacity(0.25),
//                     controller: _notIncludedController,
//                     isSaving: _savingNotIncluded,
//                     saveLabel: 'Save Not Included',
//                     saveButtonColor: AppColors.accentBlue,
//                     onSave: () => _save(
//                       field: 'whatsNotIncluded',
//                       content: _notIncludedController.text.trim(),
//                       setSaving: (v) => _savingNotIncluded = v,
//                       successLabel: "What's Not Included",
//                     ),
//                   ),
//                   SizedBox(height: r.gap(14)),
//                   _buildConfigCard(
//                     r: r,
//                     title: 'LEGAL DISCLAIMER',
//                     titleColor: AppColors.textPrimary,
//                     borderColor: AppColors.borderColor.withOpacity(0.3),
//                     controller: _disclaimerController,
//                     isSaving: _savingDisclaimer,
//                     saveLabel: 'Save Disclaimer',
//                     saveButtonColor: Colors.black87,
//                     onSave: () => _save(
//                       field: 'disclaimer',
//                       content: _disclaimerController.text.trim(),
//                       setSaving: (v) => _savingDisclaimer = v,
//                       successLabel: 'Legal Disclaimer',
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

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
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Text(
//                   'Scope & Disclaimer Config',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontWeight: FontWeight.w700,
//                     color: AppColors.textPrimary,
//                     fontSize: r.sp(15),
//                   ),
//                   overflow: TextOverflow.ellipsis,
//                 ),
//                 if (_categoryName.isNotEmpty)
//                   Text(
//                     'Category: $_categoryName',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontWeight: FontWeight.w600,
//                       color: AppColors.accentBlue,
//                       fontSize: r.sp(11),
//                     ),
//                   ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildConfigCard({
//     required ResponsiveHelper r,
//     required String title,
//     required Color titleColor,
//     required Color borderColor,
//     required TextEditingController controller,
//     required bool isSaving,
//     required String saveLabel,
//     required VoidCallback onSave,
//     Color? saveButtonColor,
//   }) {
//     return Container(
//       decoration: BoxDecoration(
//         color: AppColors.bgSurface,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: borderColor),
//       ),
//       padding: EdgeInsets.all(r.gap(14)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Expanded(
//                 child: Text(
//                   title,
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontWeight: FontWeight.w700,
//                     fontSize: r.sp(12),
//                     color: titleColor,
//                     letterSpacing: 0.3,
//                   ),
//                 ),
//               ),
//               GestureDetector(
//                 onTap: isSaving ? null : onSave,
//                 child: Container(
//                   padding: EdgeInsets.symmetric(
//                     horizontal: r.gap(12),
//                     vertical: r.gap(8),
//                   ),
//                   decoration: BoxDecoration(
//                     color: isSaving
//                         ? AppColors.textMuted
//                         : (saveButtonColor ?? AppColors.accentBlue),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: isSaving
//                       ? SizedBox(
//                           width: r.sp(14),
//                           height: r.sp(14),
//                           child: const CircularProgressIndicator(
//                             color: Colors.white,
//                             strokeWidth: 2,
//                           ),
//                         )
//                       : Text(
//                           saveLabel,
//                           style: TextStyle(
//                             fontFamily: 'Poppins',
//                             fontWeight: FontWeight.w600,
//                             fontSize: r.sp(11),
//                             color: Colors.white,
//                           ),
//                         ),
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: r.gap(2)),
//           Text(
//             'Tip: Press Ctrl + Enter to save quickly',
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: r.sp(9),
//               color: AppColors.textMuted,
//             ),
//           ),
//           SizedBox(height: r.gap(8)),
//           Shortcuts(
//             shortcuts: <LogicalKeySet, Intent>{
//               LogicalKeySet(
//                 LogicalKeyboardKey.control,
//                 LogicalKeyboardKey.enter,
//               ): const ActivateIntent(),
//               LogicalKeySet(LogicalKeyboardKey.meta, LogicalKeyboardKey.enter):
//                   const ActivateIntent(),
//             },
//             child: Actions(
//               actions: <Type, Action<Intent>>{
//                 ActivateIntent: CallbackAction<ActivateIntent>(
//                   onInvoke: (_) {
//                     if (!isSaving) onSave();
//                     return null;
//                   },
//                 ),
//               },
//               child: Focus(
//                 autofocus: false,
//                 child: TextField(
//                   controller: controller,
//                   minLines: 4,
//                   maxLines: 8,
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: r.sp(12),
//                     color: AppColors.textPrimary,
//                   ),
//                   decoration: InputDecoration(
//                     filled: true,
//                     fillColor: AppColors.bgItem,
//                     contentPadding: EdgeInsets.symmetric(
//                       horizontal: r.gap(10),
//                       vertical: r.gap(10),
//                     ),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(8),
//                       borderSide: BorderSide(
//                         color: AppColors.borderColor.withOpacity(0.3),
//                       ),
//                     ),
//                     enabledBorder: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(8),
//                       borderSide: BorderSide(
//                         color: AppColors.borderColor.withOpacity(0.3),
//                       ),
//                     ),
//                     focusedBorder: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(8),
//                       borderSide: BorderSide(
//                         color: AppColors.accentBlue,
//                         width: 1.5,
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vertical_living/services/RateConfiguration/materialrateconfig.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utiils/responsive_helper.dart';
import 'package:vertical_living/views/ProjectsDrawer/Rateconfig/rateconfigcatalogue.dart';
import 'package:vertical_living/views/ProjectsDrawer/Rateconfig/rateconfighistorypage.dart';

/// Mobile card-based item list for a single Rate Config category.
/// Columns are dynamic — built from category['fields'] (each field has a
/// `key` and `type`: text | number | dimension | image), plus the fixed
/// Brand / thickness-style extra fields the backend stores per item,
/// matching the web reference table (S.NO | dimension cols | Brand |
/// thickness | Activity).
///
/// On phone-width screens a wide table doesn't fit, so each item renders as
/// a card: field label -> value pairs stacked vertically, with inline edit
/// and a trailing "+ Add Item" card that mirrors the web's blank input row.
/// Fields of type `image` render as a thumbnail + tap-to-pick, uploaded via
/// MaterialRateConfigService.uploadCategoryItemImage.
class RateConfigItemsPage extends StatefulWidget {
  final String organizationId;
  final Map<String, dynamic> category;

  const RateConfigItemsPage({
    Key? key,
    required this.organizationId,
    required this.category,
  }) : super(key: key);

  @override
  State<RateConfigItemsPage> createState() => _RateConfigItemsPageState();
}

class _RateConfigItemsPageState extends State<RateConfigItemsPage> {
  final MaterialRateConfigService _service = MaterialRateConfigService();
  final TextEditingController _searchController = TextEditingController();

  List<Map<String, dynamic>> _fieldDefs = [];
  List<Map<String, dynamic>> _items = [];
  List<Map<String, dynamic>> _filtered = [];

  bool _isLoading = true;
  String _error = '';

  // Inline "add new item" row state — one TextEditingController per field key.
  final Map<String, TextEditingController> _newItemControllers = {};
  bool _isSavingNew = false;

  // Track which item is currently being edited (by id), and its draft values.
  String? _editingItemId;
  final Map<String, TextEditingController> _editControllers = {};
  bool _isSavingEdit = false;

  // Image-field state: which item is currently uploading (to disable the
  // upload button / show a spinner) while editing an existing item.
  String? _uploadingItemId;

  String get _categoryId => widget.category['_id']?.toString() ?? '';
  String get _categoryName => widget.category['name']?.toString() ?? 'Items';

  @override
  void initState() {
    super.initState();
    _fieldDefs =
        (widget.category['fields'] as List?)
            ?.whereType<Map>()
            .map((f) => Map<String, dynamic>.from(f))
            .toList() ??
        [];
    for (final f in _fieldDefs) {
      final key = (f['key'] ?? '').toString();
      if (key.isEmpty) continue;
      _newItemControllers[key] = TextEditingController();
    }
    _loadItems();
    _searchController.addListener(_onSearch);
  }

  @override
  void dispose() {
    _searchController.dispose();
    for (final c in _newItemControllers.values) {
      c.dispose();
    }
    for (final c in _editControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _onSearch() {
    final q = _searchController.text.toLowerCase();
    setState(() {
      _filtered = q.isEmpty
          ? List.from(_items)
          : _items.where((item) {
              final data = (item['data'] as Map?) ?? {};
              return _fieldDefs.any((f) {
                final key = (f['key'] ?? '').toString();
                final val = (data[key] ?? '').toString().toLowerCase();
                return val.contains(q);
              });
            }).toList();
    });
  }

  Future<void> _loadItems() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });
    try {
      final data = await _service.getCategoryItems(_categoryId);
      setState(() {
        _items = data.whereType<Map<String, dynamic>>().toList();
        _filtered = List.from(_items);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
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

  // ── Image upload (existing item) ───────────────────────────────────────
  Future<void> _pickAndUploadItemImage(String itemId) async {
    final picker = ImagePicker();
    final XFile? picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked == null) return;

    setState(() => _uploadingItemId = itemId);
    try {
      await _service.uploadCategoryItemImage(
        itemId: itemId,
        imageFile: File(picked.path),
      );
      _showSnack('Image uploaded', isError: false);
      await _loadItems();
    } catch (e) {
      _showSnack('Failed to upload image: $e');
    } finally {
      if (mounted) setState(() => _uploadingItemId = null);
    }
  }

  // ── Image upload (new item, before it's saved) ───────────────────────────
  // The backend's uploadCategoryItemImage takes an itemId, but a new item
  // doesn't have one yet. Pragmatic approach: create the item first (via
  // the normal Add Row flow), then immediately re-open it for edit so the
  // user can attach the image — this avoids inventing a "pending upload"
  // endpoint that doesn't exist. The new-item image field shows a hint
  // instead of an upload button to make this flow clear.

  // ── Add new item ────────────────────────────────────────────────────────
  Future<void> _saveNewItem() async {
    final fieldData = <String, dynamic>{};
    for (final f in _fieldDefs) {
      final key = (f['key'] ?? '').toString();
      if (key.isEmpty) continue;
      final raw = _newItemControllers[key]?.text.trim() ?? '';
      fieldData[key] = raw;
    }
    final hasAnyValue = fieldData.values.any((v) => v.toString().isNotEmpty);
    if (!hasAnyValue) {
      _showSnack('Fill at least one field before adding a row');
      return;
    }

    // Items are stored with field values nested under `data` (confirmed via
    // getCategoryItems response shape: { _id, categoryId, data: {...}, ... }).
    final payload = {'data': fieldData};

    setState(() => _isSavingNew = true);
    try {
      await _service.createCategoryItems(
        organizationId: widget.organizationId,
        categoryId: _categoryId,
        items: [payload],
      );
      for (final c in _newItemControllers.values) {
        c.clear();
      }
      _showSnack('Item added', isError: false);
      await _loadItems();
    } catch (e) {
      _showSnack('Failed to add item: $e');
    } finally {
      if (mounted) setState(() => _isSavingNew = false);
    }
  }

  // ── Edit existing item ──────────────────────────────────────────────────
  void _startEdit(Map<String, dynamic> item) {
    for (final c in _editControllers.values) {
      c.dispose();
    }
    _editControllers.clear();
    final data = (item['data'] as Map?) ?? {};
    for (final f in _fieldDefs) {
      final key = (f['key'] ?? '').toString();
      if (key.isEmpty) continue;
      _editControllers[key] = TextEditingController(
        text: (data[key] ?? '').toString(),
      );
    }
    setState(() => _editingItemId = item['_id']?.toString());
  }

  void _cancelEdit() {
    setState(() => _editingItemId = null);
  }

  Future<void> _saveEdit(String itemId) async {
    final fieldData = <String, dynamic>{};
    for (final f in _fieldDefs) {
      final key = (f['key'] ?? '').toString();
      if (key.isEmpty) continue;
      fieldData[key] = _editControllers[key]?.text.trim() ?? '';
    }
    final payload = {'data': fieldData};

    setState(() => _isSavingEdit = true);
    try {
      await _service.updateItem(itemId, payload);
      _showSnack('Item updated', isError: false);
      setState(() => _editingItemId = null);
      await _loadItems();
    } catch (e) {
      _showSnack('Failed to update item: $e');
    } finally {
      if (mounted) setState(() => _isSavingEdit = false);
    }
  }

  Future<void> _deleteItem(String itemId) async {
    final r = ResponsiveHelper(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Delete this item?',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
            fontSize: r.sp(16),
          ),
        ),
        content: Text(
          'This will permanently remove the item.',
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
      await _service.deleteItem(itemId);
      _showSnack('Item deleted', isError: false);
      await _loadItems();
    } catch (e) {
      _showSnack('Failed to delete: $e');
    }
  }

  void _openScopeConfig() async {
    final updated = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => ScopeDisclaimerConfigPage(category: widget.category),
      ),
    );
    if (updated != null) {
      setState(() {
        widget.category['whatsIncluded'] = updated['whatsIncluded'];
        widget.category['whatsNotIncluded'] = updated['whatsNotIncluded'];
        widget.category['disclaimer'] = updated['disclaimer'];
      });
    }
  }

  void _openCatalogue() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RateConfigCataloguePage(
          organizationId: widget.organizationId,
          category: widget.category,
        ),
      ),
    );
  }

  void _openHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RateConfigHistoryPage(
          organizationId: widget.organizationId,
          category: widget.category,
        ),
      ),
    );
  }

  void _showImagePreview(String url) {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (_) => GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(
            child: Hero(
              tag: url,
              child: InteractiveViewer(
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.broken_image_outlined,
                        color: Colors.white54,
                        size: 48,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Could not load image',
                        style: const TextStyle(
                          color: Colors.white54,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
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
          Expanded(
            child: Text(
              _categoryName,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                fontSize: r.sp(16),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          GestureDetector(
            onTap: _openHistory,
            child: Container(
              margin: EdgeInsets.only(right: r.gap(8)),
              padding: EdgeInsets.symmetric(
                horizontal: r.gap(10),
                vertical: r.gap(7),
              ),
              decoration: BoxDecoration(
                color: AppColors.accentBlue,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.history_rounded,
                    color: Colors.white,
                    size: r.sp(14),
                  ),
                  SizedBox(width: r.gap(4)),
                  Text(
                    'History',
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
          GestureDetector(
            onTap: _openCatalogue,
            child: Container(
              margin: EdgeInsets.only(right: r.gap(8)),
              padding: EdgeInsets.symmetric(
                horizontal: r.gap(10),
                vertical: r.gap(7),
              ),
              decoration: BoxDecoration(
                color: AppColors.accentBlue,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.collections_bookmark_outlined,
                    color: Colors.white,
                    size: r.sp(14),
                  ),
                  SizedBox(width: r.gap(4)),
                  Text(
                    'Catalogue',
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
          GestureDetector(
            onTap: _openScopeConfig,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: r.gap(10),
                vertical: r.gap(7),
              ),
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.description_outlined,
                    color: Colors.white,
                    size: r.sp(14),
                  ),
                  SizedBox(width: r.gap(4)),
                  Text(
                    'Scope',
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

  Widget _buildToolbar(ResponsiveHelper r) {
    return Container(
      color: AppColors.bgSurface,
      padding: EdgeInsets.fromLTRB(r.gap(12), r.gap(8), r.gap(12), r.gap(10)),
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
            hintText: 'Search items...',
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
    );
  }

  Widget _buildBody(ResponsiveHelper r) {
    if (_fieldDefs.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(r.gap(24)),
          child: Text(
            'This category has no fields configured. Edit the category to add fields before adding items.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Poppins',
              color: AppColors.textSecond,
              fontSize: r.sp(13),
            ),
          ),
        ),
      );
    }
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
                onTap: _loadItems,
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

    return RefreshIndicator(
      color: AppColors.accentBlue,
      onRefresh: _loadItems,
      child: ListView(
        padding: EdgeInsets.all(r.gap(16)),
        children: [
          if (_filtered.isEmpty && _searchController.text.isEmpty)
            _buildEmptyHint(r)
          else if (_filtered.isEmpty)
            _buildNoResultsHint(r)
          else
            ..._filtered.asMap().entries.map(
              (e) => Padding(
                padding: EdgeInsets.only(bottom: r.gap(10)),
                child: _buildItemCard(e.key + 1, e.value, r),
              ),
            ),
          SizedBox(height: r.gap(4)),
          _buildAddItemCard(r),
        ],
      ),
    );
  }

  Widget _buildEmptyHint(ResponsiveHelper r) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: r.gap(24)),
      child: Column(
        children: [
          Icon(
            Icons.inventory_2_outlined,
            color: AppColors.textMuted,
            size: r.sp(44),
          ),
          SizedBox(height: r.gap(10)),
          Text(
            'No items yet — add the first one below',
            style: TextStyle(
              fontFamily: 'Poppins',
              color: AppColors.textSecond,
              fontSize: r.sp(13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResultsHint(ResponsiveHelper r) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: r.gap(24)),
      child: Center(
        child: Text(
          'No items match your search',
          style: TextStyle(
            fontFamily: 'Poppins',
            color: AppColors.textMuted,
            fontSize: r.sp(13),
          ),
        ),
      ),
    );
  }

  // ── Item card (view / edit) ─────────────────────────────────────────────
  Widget _buildItemCard(
    int sNo,
    Map<String, dynamic> item,
    ResponsiveHelper r,
  ) {
    final itemId = item['_id']?.toString() ?? '';
    final isEditing = _editingItemId == itemId;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(r.gap(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: r.sp(22),
                height: r.sp(22),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.accentBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '$sNo',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    fontSize: r.sp(11),
                    color: AppColors.accentBlue,
                  ),
                ),
              ),
              const Spacer(),
              if (!isEditing) ...[
                GestureDetector(
                  onTap: () => _startEdit(item),
                  child: Icon(
                    Icons.edit_outlined,
                    color: AppColors.accentBlue,
                    size: r.sp(17),
                  ),
                ),
                SizedBox(width: r.gap(12)),
                GestureDetector(
                  onTap: () => _deleteItem(itemId),
                  child: Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.red,
                    size: r.sp(18),
                  ),
                ),
              ] else ...[
                GestureDetector(
                  onTap: _isSavingEdit ? null : _cancelEdit,
                  child: Icon(
                    Icons.close,
                    color: AppColors.textMuted,
                    size: r.sp(18),
                  ),
                ),
                SizedBox(width: r.gap(12)),
                GestureDetector(
                  onTap: _isSavingEdit ? null : () => _saveEdit(itemId),
                  child: _isSavingEdit
                      ? SizedBox(
                          width: r.sp(16),
                          height: r.sp(16),
                          child: const CircularProgressIndicator(
                            color: AppColors.accentBlue,
                            strokeWidth: 2,
                          ),
                        )
                      : Icon(
                          Icons.check_circle_outline,
                          color: Colors.green.shade600,
                          size: r.sp(19),
                        ),
                ),
              ],
            ],
          ),
          SizedBox(height: r.gap(8)),
          ..._fieldDefs.map((f) {
            final key = (f['key'] ?? '').toString();
            final type = (f['type'] ?? 'text').toString();
            if (key.isEmpty) return const SizedBox.shrink();
            final data = (item['data'] as Map?) ?? {};
            return Padding(
              padding: EdgeInsets.only(bottom: r.gap(6)),
              child: isEditing
                  ? _editFieldRow(key, type, itemId, r)
                  : _viewFieldRow(key, type, data[key], r),
            );
          }),
          if (item['updatedAt'] != null && !isEditing) ...[
            SizedBox(height: r.gap(4)),
            Text(
              'Updated: ${item['updatedAt']}',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.sp(9),
                color: AppColors.textMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // Returns true if a value looks like an image URL — used so that image
  // fields render as thumbnails even when the backend stored the field type
  // as 'string'/'text' instead of 'image' (type normalization maps those to
  // 'text', causing the image branch to be skipped).
  bool _looksLikeImageUrl(dynamic value) {
    if (value == null) return false;
    final s = value.toString().toLowerCase().trim();
    if (s.isEmpty) return false;
    return (s.startsWith('http://') || s.startsWith('https://')) &&
        (s.endsWith('.jpg') ||
            s.endsWith('.jpeg') ||
            s.endsWith('.png') ||
            s.endsWith('.webp') ||
            s.endsWith('.gif') ||
            s.contains('/images/') ||
            s.contains('/uploads/'));
  }

  Widget _viewFieldRow(
    String key,
    String type,
    dynamic value,
    ResponsiveHelper r,
  ) {
    final isImageField = type == 'image' || _looksLikeImageUrl(value);
    if (isImageField) {
      final url = (value ?? '').toString();
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: r.gap(90),
            child: Text(
              key.toUpperCase(),
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: r.sp(9),
                color: AppColors.textMuted,
                letterSpacing: 0.3,
              ),
            ),
          ),
          GestureDetector(
            onTap: url.isEmpty ? null : () => _showImagePreview(url),
            child: Container(
              width: r.sp(56),
              height: r.sp(56),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.borderColor.withOpacity(0.3),
                ),
                color: AppColors.bgItem,
              ),
              clipBehavior: Clip.antiAlias,
              child: url.isEmpty
                  ? Icon(
                      Icons.image_outlined,
                      color: AppColors.textMuted,
                      size: r.sp(22),
                    )
                  : Image.network(
                      url,
                      fit: BoxFit.cover,
                      loadingBuilder: (_, child, progress) => progress == null
                          ? child
                          : Center(
                              child: SizedBox(
                                width: r.sp(16),
                                height: r.sp(16),
                                child: CircularProgressIndicator(
                                  color: AppColors.accentBlue,
                                  strokeWidth: 2,
                                  value: progress.expectedTotalBytes != null
                                      ? progress.cumulativeBytesLoaded /
                                            progress.expectedTotalBytes!
                                      : null,
                                ),
                              ),
                            ),
                      errorBuilder: (_, __, ___) => Icon(
                        Icons.broken_image_outlined,
                        color: AppColors.textMuted,
                        size: r.sp(22),
                      ),
                    ),
            ),
          ),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: r.gap(90),
          child: Text(
            key.toUpperCase(),
            style: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
              fontSize: r.sp(9),
              color: AppColors.textMuted,
              letterSpacing: 0.3,
            ),
          ),
        ),
        Expanded(
          child: Text(
            (value ?? '—').toString(),
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.sp(12),
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _editFieldRow(
    String key,
    String type,
    String itemId,
    ResponsiveHelper r,
  ) {
    if (type == 'image') {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: r.gap(90),
            child: Text(
              key.toUpperCase(),
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: r.sp(9),
                color: AppColors.textMuted,
                letterSpacing: 0.3,
              ),
            ),
          ),
          GestureDetector(
            onTap: _uploadingItemId == itemId
                ? null
                : () => _pickAndUploadItemImage(itemId),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: r.gap(8),
                vertical: r.gap(6),
              ),
              decoration: BoxDecoration(
                color: AppColors.bgSurface,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(
                  color: AppColors.accentBlue.withOpacity(0.4),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _uploadingItemId == itemId
                      ? SizedBox(
                          width: r.sp(13),
                          height: r.sp(13),
                          child: const CircularProgressIndicator(
                            color: AppColors.accentBlue,
                            strokeWidth: 2,
                          ),
                        )
                      : Icon(
                          Icons.upload_outlined,
                          color: AppColors.accentBlue,
                          size: r.sp(13),
                        ),
                  SizedBox(width: r.gap(4)),
                  Text(
                    _uploadingItemId == itemId ? 'Uploading...' : 'Upload',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.sp(10),
                      color: AppColors.accentBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: r.gap(90),
          child: Text(
            key.toUpperCase(),
            style: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
              fontSize: r.sp(9),
              color: AppColors.textMuted,
              letterSpacing: 0.3,
            ),
          ),
        ),
        Expanded(
          child: _smallInput(controller: _editControllers[key], r: r),
        ),
      ],
    );
  }

  // ── Add item card ────────────────────────────────────────────────────────
  Widget _buildAddItemCard(ResponsiveHelper r) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.accentBlue.withOpacity(0.35)),
      ),
      padding: EdgeInsets.all(r.gap(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.add_circle_outline,
                color: AppColors.accentBlue,
                size: r.sp(15),
              ),
              SizedBox(width: r.gap(6)),
              Text(
                'Add New Item',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  fontSize: r.sp(12),
                  color: AppColors.accentBlue,
                ),
              ),
            ],
          ),
          SizedBox(height: r.gap(10)),
          ..._fieldDefs.map((f) {
            final key = (f['key'] ?? '').toString();
            final type = (f['type'] ?? 'text').toString();
            if (key.isEmpty) return const SizedBox.shrink();
            if (type == 'image') {
              // Can't upload an image before the item has an _id — guide
              // the user to add the row first, then use the Edit (pencil)
              // icon on the new card to attach the image.
              return Padding(
                padding: EdgeInsets.only(bottom: r.gap(8)),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: r.gap(90),
                      child: Text(
                        key.toUpperCase(),
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                          fontSize: r.sp(9),
                          color: AppColors.textMuted,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Add row first, then tap edit to upload',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.sp(9),
                          fontStyle: FontStyle.italic,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }
            return Padding(
              padding: EdgeInsets.only(bottom: r.gap(8)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: r.gap(90),
                    child: Text(
                      key.toUpperCase(),
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        fontSize: r.sp(9),
                        color: AppColors.textMuted,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                  Expanded(
                    child: _smallInput(
                      controller: _newItemControllers[key],
                      r: r,
                      hint: key,
                    ),
                  ),
                ],
              ),
            );
          }),
          SizedBox(height: r.gap(4)),
          SizedBox(
            width: double.infinity,
            child: GestureDetector(
              onTap: _isSavingNew ? null : _saveNewItem,
              child: Container(
                padding: EdgeInsets.symmetric(vertical: r.gap(10)),
                decoration: BoxDecoration(
                  gradient: _isSavingNew ? null : AppColors.gradient,
                  color: _isSavingNew ? AppColors.textMuted : null,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: _isSavingNew
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        '+ Add Row',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                          fontSize: r.sp(12),
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _smallInput({
    required TextEditingController? controller,
    required ResponsiveHelper r,
    String? hint,
  }) {
    return SizedBox(
      height: r.sp(34),
      child: TextField(
        controller: controller,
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
          fillColor: AppColors.bgSurface,
          isDense: true,
          contentPadding: EdgeInsets.symmetric(
            horizontal: r.gap(8),
            vertical: r.gap(6),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(7),
            borderSide: BorderSide(
              color: AppColors.borderColor.withOpacity(0.3),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(7),
            borderSide: BorderSide(
              color: AppColors.borderColor.withOpacity(0.3),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(7),
            borderSide: BorderSide(color: AppColors.accentBlue, width: 1.5),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Scope & Disclaimer Config — What's Included / What's Not Included / Legal
// Disclaimer, three independently-saveable text areas per category, mapped
// to the existing service method updateCategoryDescription(categoryId,
// field, content) for field in {whatsIncluded, whatsNotIncluded, disclaimer}.
// ─────────────────────────────────────────────────────────────────────────────

// ─────────────────────────────────────────────────────────────────────────────
// Scope & Disclaimer Config — What's Included / What's Not Included / Legal
// Disclaimer, three independently-saveable text areas per category, mapped
// to updateCategoryDescription(categoryId, field, content) for field in
// {whatsIncluded, whatsNotIncluded, disclaimer}.
//
// FIX: previously this page only ever read widget.category once in
// initState() and never reported saved values back to the caller, so
// re-opening Scope (without a full app restart / re-fetch) showed stale
// data even after a successful save. Now a local mutable copy is kept and
// returned via Navigator.pop when the user leaves, so the caller can merge
// it back into its own category map.
// ─────────────────────────────────────────────────────────────────────────────

class ScopeDisclaimerConfigPage extends StatefulWidget {
  final Map<String, dynamic> category;

  const ScopeDisclaimerConfigPage({Key? key, required this.category})
    : super(key: key);

  @override
  State<ScopeDisclaimerConfigPage> createState() =>
      _ScopeDisclaimerConfigPageState();
}

class _ScopeDisclaimerConfigPageState extends State<ScopeDisclaimerConfigPage> {
  final MaterialRateConfigService _service = MaterialRateConfigService();

  late final TextEditingController _includedController;
  late final TextEditingController _notIncludedController;
  late final TextEditingController _disclaimerController;

  bool _savingIncluded = false;
  bool _savingNotIncluded = false;
  bool _savingDisclaimer = false;

  // Local mirror of the three saveable fields — updated on every successful
  // save and handed back to the caller when this page is popped.
  late final Map<String, dynamic> _localValues;

  String get _categoryId => widget.category['_id']?.toString() ?? '';
  String get _categoryName => widget.category['name']?.toString() ?? '';

  @override
  void initState() {
    super.initState();
    _includedController = TextEditingController(
      text: (widget.category['whatsIncluded'] ?? '').toString(),
    );
    _notIncludedController = TextEditingController(
      text: (widget.category['whatsNotIncluded'] ?? '').toString(),
    );
    _disclaimerController = TextEditingController(
      text: (widget.category['disclaimer'] ?? '').toString(),
    );
    _localValues = {
      'whatsIncluded': widget.category['whatsIncluded'] ?? '',
      'whatsNotIncluded': widget.category['whatsNotIncluded'] ?? '',
      'disclaimer': widget.category['disclaimer'] ?? '',
    };
  }

  @override
  void dispose() {
    _includedController.dispose();
    _notIncludedController.dispose();
    _disclaimerController.dispose();
    super.dispose();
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

  Future<void> _save({
    required String field,
    required String content,
    required void Function(bool) setSaving,
    required String successLabel,
  }) async {
    setSaving(true);
    setState(() {});
    try {
      await _service.updateCategoryDescription(
        categoryId: _categoryId,
        field: field,
        content: content,
      );
      _localValues[field] = content;
      _showSnack('$successLabel saved', isError: false);
    } catch (e) {
      _showSnack('Failed to save $successLabel: $e');
    } finally {
      setSaving(false);
      if (mounted) setState(() {});
    }
  }

  void _handleBack() {
    Navigator.pop(context, _localValues);
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.pop(context, _localValues);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.bgMain,
        body: SafeArea(
          child: Column(
            children: [
              _buildTopBar(r),
              Divider(height: 1, color: AppColors.borderColor.withOpacity(0.2)),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.all(r.gap(16)),
                  children: [
                    _buildConfigCard(
                      r: r,
                      title: "WHAT'S INCLUDED",
                      titleColor: Colors.green.shade600,
                      borderColor: Colors.green.withOpacity(0.25),
                      controller: _includedController,
                      isSaving: _savingIncluded,
                      saveLabel: 'Save Included',
                      onSave: () => _save(
                        field: 'whatsIncluded',
                        content: _includedController.text.trim(),
                        setSaving: (v) => _savingIncluded = v,
                        successLabel: "What's Included",
                      ),
                    ),
                    SizedBox(height: r.gap(14)),
                    _buildConfigCard(
                      r: r,
                      title: "WHAT'S NOT INCLUDED",
                      titleColor: Colors.orange.shade700,
                      borderColor: Colors.orange.withOpacity(0.25),
                      controller: _notIncludedController,
                      isSaving: _savingNotIncluded,
                      saveLabel: 'Save Not Included',
                      saveButtonColor: AppColors.accentBlue,
                      onSave: () => _save(
                        field: 'whatsNotIncluded',
                        content: _notIncludedController.text.trim(),
                        setSaving: (v) => _savingNotIncluded = v,
                        successLabel: "What's Not Included",
                      ),
                    ),
                    SizedBox(height: r.gap(14)),
                    _buildConfigCard(
                      r: r,
                      title: 'LEGAL DISCLAIMER',
                      titleColor: AppColors.textPrimary,
                      borderColor: AppColors.borderColor.withOpacity(0.3),
                      controller: _disclaimerController,
                      isSaving: _savingDisclaimer,
                      saveLabel: 'Save Disclaimer',
                      saveButtonColor: Colors.black87,
                      onSave: () => _save(
                        field: 'disclaimer',
                        content: _disclaimerController.text.trim(),
                        setSaving: (v) => _savingDisclaimer = v,
                        successLabel: 'Legal Disclaimer',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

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
            onPressed: _handleBack,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          SizedBox(width: r.gap(8)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Scope & Disclaimer Config',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    fontSize: r.sp(15),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                if (_categoryName.isNotEmpty)
                  Text(
                    'Category: $_categoryName',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      color: AppColors.accentBlue,
                      fontSize: r.sp(11),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfigCard({
    required ResponsiveHelper r,
    required String title,
    required Color titleColor,
    required Color borderColor,
    required TextEditingController controller,
    required bool isSaving,
    required String saveLabel,
    required VoidCallback onSave,
    Color? saveButtonColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      padding: EdgeInsets.all(r.gap(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    fontSize: r.sp(12),
                    color: titleColor,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              GestureDetector(
                onTap: isSaving ? null : onSave,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: r.gap(12),
                    vertical: r.gap(8),
                  ),
                  decoration: BoxDecoration(
                    color: isSaving
                        ? AppColors.textMuted
                        : (saveButtonColor ?? AppColors.accentBlue),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: isSaving
                      ? SizedBox(
                          width: r.sp(14),
                          height: r.sp(14),
                          child: const CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          saveLabel,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                            fontSize: r.sp(11),
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ],
          ),
          SizedBox(height: r.gap(2)),
          Text(
            'Tip: Press Ctrl + Enter to save quickly',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.sp(9),
              color: AppColors.textMuted,
            ),
          ),
          SizedBox(height: r.gap(8)),
          Shortcuts(
            shortcuts: <LogicalKeySet, Intent>{
              LogicalKeySet(
                LogicalKeyboardKey.control,
                LogicalKeyboardKey.enter,
              ): const ActivateIntent(),
              LogicalKeySet(LogicalKeyboardKey.meta, LogicalKeyboardKey.enter):
                  const ActivateIntent(),
            },
            child: Actions(
              actions: <Type, Action<Intent>>{
                ActivateIntent: CallbackAction<ActivateIntent>(
                  onInvoke: (_) {
                    if (!isSaving) onSave();
                    return null;
                  },
                ),
              },
              child: Focus(
                autofocus: false,
                child: TextField(
                  controller: controller,
                  minLines: 4,
                  maxLines: 8,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.sp(12),
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppColors.bgItem,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: r.gap(10),
                      vertical: r.gap(10),
                    ),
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
                      borderSide: BorderSide(
                        color: AppColors.accentBlue,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
