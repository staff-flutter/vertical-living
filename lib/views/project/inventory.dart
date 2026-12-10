// import 'package:flutter/material.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/project.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/widgets/project_detail_page_drawer.dart';

// import 'package:vertical_living/services/inventory_apis.dart';

// const List<String> _kUnits = [
//   'Pieces',
//   'Bags',
//   'Kg',
//   'Tons',
//   'Litres',
//   'Meters',
//   'Sq. Ft',
//   'Sq. Mt',
//   'Nos',
//   'Other',
// ];

// class InventoryPage extends StatefulWidget {
//   final Project project;
//   final Organization organization;
//   final UserRole userRole;

//   const InventoryPage({
//     Key? key,
//     required this.project,
//     required this.organization,
//     required this.userRole,
//   }) : super(key: key);

//   @override
//   State<InventoryPage> createState() => _InventoryPageState();
// }

// class _InventoryPageState extends State<InventoryPage>
//     with SingleTickerProviderStateMixin {
//   late TabController _tabController;

//   List<InventorySubItem> _items = [];
//   bool _loadingInventory = true;

//   List<RecycleMaterialSubItem> _recycleItems = [];
//   bool _loadingRecycle = true;
//   bool _syncing = false;

//   final _nameCtrl = TextEditingController();
//   final _qtyCtrl = TextEditingController();
//   String _selectedUnit = _kUnits.first;

//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: 2, vsync: this);
//     _loadInventory();
//     _loadRecycleMaterials();
//   }

//   @override
//   void dispose() {
//     _tabController.dispose();
//     _nameCtrl.dispose();
//     _qtyCtrl.dispose();
//     super.dispose();
//   }

//   // ── Snack ──────────────────────────────────────────────────────────────────

//   void _snack(String msg, {bool error = false}) {
//     if (!mounted) return;
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(
//           msg,
//           style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
//         ),
//         backgroundColor: error
//             ? const Color(0xFFEF4444)
//             : const Color(0xFF10B981),
//         behavior: SnackBarBehavior.floating,
//         margin: const EdgeInsets.all(16),
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       ),
//     );
//   }

//   // ── Loaders ────────────────────────────────────────────────────────────────

//   Future<void> _loadInventory() async {
//     if (mounted) setState(() => _loadingInventory = true);
//     final res = await InventoryService.getInventory(
//       projectId: widget.project.id,
//     );
//     if (!mounted) return;
//     setState(() {
//       _loadingInventory = false;
//       if (res.success)
//         _items = InventoryService.parseSubItems(res.data);
//       else
//         _snack(res.message, error: true);
//     });
//   }

//   Future<void> _loadRecycleMaterials() async {
//     if (mounted) setState(() => _loadingRecycle = true);
//     final res = await InventoryService.getProjectRecycleMaterials(
//       organizationId: widget.organization.id,
//       projectId: widget.project.id,
//     );
//     if (!mounted) return;
//     setState(() {
//       _loadingRecycle = false;
//       if (res.success)
//         _recycleItems = InventoryService.parseRecycleSubItems(res.data);
//       else
//         _snack(res.message, error: true);
//     });
//   }

//   // ── Actions ────────────────────────────────────────────────────────────────

//   Future<void> _addItem() async {
//     final name = _nameCtrl.text.trim();
//     final qty = num.tryParse(_qtyCtrl.text.trim());
//     if (name.isEmpty) {
//       _snack('Enter a material name', error: true);
//       return;
//     }
//     if (qty == null || qty <= 0) {
//       _snack('Enter a valid quantity', error: true);
//       return;
//     }
//     final res = await InventoryService.createSubItem(
//       projectId: widget.project.id,
//       itemName: name,
//       unit: _selectedUnit,
//       totalQuantity: qty,
//     );
//     if (res.success) {
//       _nameCtrl.clear();
//       _qtyCtrl.clear();
//       setState(() => _selectedUnit = _kUnits.first);
//       await _loadInventory();
//       _snack('Item added');
//     } else {
//       _snack(res.message, error: true);
//     }
//   }

//   Future<void> _deleteItem(InventorySubItem item) async {
//     final ok = await _confirmDialog(
//       title: 'Delete Item',
//       body: 'Delete "${item.itemName}"?',
//       confirmText: 'Delete',
//       danger: true,
//     );
//     if (!ok) return;
//     final res = await InventoryService.deleteSubItem(
//       projectId: widget.project.id,
//       subItemId: item.id,
//     );
//     if (res.success) {
//       await _loadInventory();
//       _snack('Deleted');
//     } else
//       _snack(res.message, error: true);
//   }

//   Future<void> _syncRecycle() async {
//     if (!mounted) return;
//     setState(() => _syncing = true);
//     final res = await InventoryService.syncRecycleMaterials(
//       organizationId: widget.organization.id,
//       projectId: widget.project.id,
//     );
//     if (!mounted) return; // ✅ guard before setState
//     setState(() => _syncing = false);
//     if (res.success) {
//       await _loadRecycleMaterials();
//       _snack('Synced!');
//     } else {
//       _snack(res.message, error: true);
//     }
//   }

//   // ── Dialogs ────────────────────────────────────────────────────────────────

//   Future<bool> _confirmDialog({
//     required String title,
//     required String body,
//     required String confirmText,
//     bool danger = false,
//   }) async {
//     return await showDialog<bool>(
//           context: context,
//           builder: (ctx) => _StyledDialog(
//             title: title,
//             icon: danger ? Icons.delete_outline : Icons.check_circle_outline,
//             iconColor: danger ? const Color(0xFFEF4444) : AppColors.accentBlue,
//             content: Text(
//               body,
//               textAlign: TextAlign.center,
//               style: const TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 13,
//                 color: AppColors.textSecond,
//               ),
//             ),
//             actions: [
//               _OutlineBtn('Cancel', () => Navigator.pop(ctx, false)),
//               _GradientBtn(
//                 confirmText,
//                 danger: danger,
//                 onTap: () => Navigator.pop(ctx, true),
//               ),
//             ],
//           ),
//         ) ??
//         false;
//   }

//   void _showEditDialog(InventorySubItem item) {
//     final nameCtrl = TextEditingController(text: item.itemName);
//     final qtyCtrl = TextEditingController(text: item.totalQuantity.toString());
//     String unit = _kUnits.contains(item.unit) ? item.unit : _kUnits.first;

//     showDialog(
//       context: context,
//       builder: (ctx) => StatefulBuilder(
//         builder: (_, ss) {
//           return _StyledDialog(
//             title: 'Edit Material',
//             icon: Icons.edit_outlined,
//             iconColor: AppColors.accentBlue,
//             content: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 _Field(
//                   ctrl: nameCtrl,
//                   label: 'Material Name',
//                   icon: Icons.inventory_2_outlined,
//                 ),
//                 const SizedBox(height: 10),
//                 _Field(
//                   ctrl: qtyCtrl,
//                   label: 'Total Quantity',
//                   icon: Icons.numbers,
//                   keyboardType: TextInputType.number,
//                 ),
//                 const SizedBox(height: 10),
//                 _UnitDrop(value: unit, onChanged: (v) => ss(() => unit = v!)),
//               ],
//             ),
//             actions: [
//               _OutlineBtn('Cancel', () => Navigator.pop(ctx)),
//               _GradientBtn(
//                 'Update',
//                 onTap: () async {
//                   final name = nameCtrl.text.trim();
//                   final qty = num.tryParse(qtyCtrl.text.trim());
//                   if (name.isEmpty || qty == null) return;
//                   Navigator.pop(ctx);
//                   final res = await InventoryService.updateSubItem(
//                     projectId: widget.project.id,
//                     subItemId: item.id,
//                     itemName: name,
//                     unit: unit,
//                     totalQuantity: qty,
//                   );
//                   if (res.success) {
//                     await _loadInventory();
//                     _snack('Updated');
//                   } else
//                     _snack(res.message, error: true);
//                 },
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }

//   void _showRecycleUpdateDialog(RecycleMaterialSubItem item) {
//     final qtyCtrl = TextEditingController();
//     final numCtrl = TextEditingController();

//     showDialog(
//       context: context,
//       builder: (ctx) => _StyledDialog(
//         title: item.itemName,
//         icon: Icons.recycling,
//         iconColor: AppColors.accentBlue,
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               width: double.infinity,
//               padding: const EdgeInsets.all(10),
//               decoration: BoxDecoration(
//                 color: AppColors.accentBlue.withOpacity(0.07),
//                 borderRadius: BorderRadius.circular(10),
//                 border: Border.all(
//                   color: AppColors.accentBlue.withOpacity(0.2),
//                 ),
//               ),
//               child: Text(
//                 'Remaining: ${item.remainingQuantity} ${item.unit}',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 12,
//                   color: AppColors.accentBlue.withOpacity(0.9),
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//             ),
//             const SizedBox(height: 12),
//             _Field(
//               ctrl: qtyCtrl,
//               label: 'Quantity',
//               icon: Icons.straighten,
//               keyboardType: TextInputType.number,
//             ),
//             const SizedBox(height: 10),
//             _Field(
//               ctrl: numCtrl,
//               label: 'Number',
//               icon: Icons.tag,
//               keyboardType: TextInputType.number,
//             ),
//           ],
//         ),
//         actions: [
//           _OutlineBtn('Cancel', () => Navigator.pop(ctx)),
//           _GradientBtn(
//             'Update',
//             onTap: () async {
//               final qty = num.tryParse(qtyCtrl.text.trim());
//               final number = num.tryParse(numCtrl.text.trim());
//               if (qty == null || qty <= 0 || number == null || number <= 0) {
//                 _snack(
//                   'Enter valid values',
//                   error: true,
//                 ); // snack on parent context ✅
//                 return; // dialog stays open ✅
//               }
//               // pop AFTER validation, BEFORE async call is fine here
//               // but capture navigator before async gap
//               final nav = Navigator.of(ctx);
//               nav.pop();
//               final res = await InventoryService.updateRecycleQuantity(
//                 organizationId: widget.organization.id,
//                 projectId: widget.project.id,
//                 itemId: item.id,
//                 quantity: qty,
//                 number: number,
//               );
//               if (!mounted) return;
//               if (res.success) {
//                 await _loadRecycleMaterials();
//                 _snack('Updated');
//               } else {
//                 _snack(res.message, error: true);
//               }
//             },
//           ),
//         ],
//       ),
//     );
//   }

//   // ── Build ──────────────────────────────────────────────────────────────────

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);
//     return Scaffold(
//       backgroundColor: AppColors.bgItem,
//       appBar: _appBar(r),
//       drawer: ProjectDetailPageDrawer(
//         project: widget.project,
//         organization: widget.organization,
//         userRole: widget.userRole,
//       ),
//       body: Column(
//         children: [
//           _tabBar(r),
//           Expanded(
//             child: TabBarView(
//               controller: _tabController,
//               children: [_inventoryTab(r), _recycleTab(r)],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── AppBar ─────────────────────────────────────────────────────────────────

//   AppBar _appBar(ResponsiveHelper r) => AppBar(
//     backgroundColor: AppColors.bgItem,
//     elevation: 0,
//     leading: Builder(
//       builder: (ctx) => IconButton(
//         icon: const Icon(Icons.menu, color: AppColors.textSecond),
//         onPressed: () => Scaffold.of(ctx).openDrawer(),
//       ),
//     ),
//     titleSpacing: 0,
//     title: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Inventory Items',
//           style: TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: r.getFontSize(17),
//             fontWeight: FontWeight.w600,
//             color: AppColors.textPrimary,
//           ),
//         ),
//         Row(
//           children: [
//             Container(
//               width: 6,
//               height: 6,
//               decoration: const BoxDecoration(
//                 gradient: AppColors.gradient,
//                 shape: BoxShape.circle,
//               ),
//             ),
//             const SizedBox(width: 5),
//             ShaderMask(
//               shaderCallback: (b) => AppColors.gradient.createShader(b),
//               child: Text(
//                 'Manage and track project materials',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: r.getFontSize(10),
//                   color: Colors.white,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ],
//     ),
//   );

//   // ── Tab Bar ────────────────────────────────────────────────────────────────

//   Widget _tabBar(ResponsiveHelper r) => Padding(
//     padding: EdgeInsets.fromLTRB(
//       r.getSpacing(16),
//       r.getSpacing(10),
//       r.getSpacing(16),
//       r.getSpacing(6),
//     ),
//     child: Container(
//       decoration: BoxDecoration(
//         color: AppColors.bgCard,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: AppColors.borderColor.withOpacity(0.15)),
//       ),
//       padding: const EdgeInsets.all(4),
//       child: TabBar(
//         controller: _tabController,
//         labelStyle: TextStyle(
//           fontFamily: 'Poppins',
//           fontSize: r.getFontSize(13),
//           fontWeight: FontWeight.w600,
//         ),
//         unselectedLabelStyle: TextStyle(
//           fontFamily: 'Poppins',
//           fontSize: r.getFontSize(13),
//           fontWeight: FontWeight.w400,
//         ),
//         labelColor: Colors.white,
//         unselectedLabelColor: AppColors.textSecond,
//         indicator: BoxDecoration(
//           gradient: AppColors.gradient,
//           borderRadius: BorderRadius.circular(10),
//         ),
//         indicatorSize: TabBarIndicatorSize.tab,
//         dividerColor: Colors.transparent,
//         tabs: const [
//           Tab(text: 'Material Items'),
//           Tab(text: 'Recycled Materials'),
//         ],
//       ),
//     ),
//   );

//   // ── Inventory Tab ──────────────────────────────────────────────────────────

//   Widget _inventoryTab(ResponsiveHelper r) => RefreshIndicator(
//     color: AppColors.accentBlue,
//     onRefresh: _loadInventory,
//     child: _loadingInventory
//         ? const Center(
//             child: CircularProgressIndicator(color: AppColors.accentBlue),
//           )
//         : SingleChildScrollView(
//             physics: const AlwaysScrollableScrollPhysics(),
//             padding: EdgeInsets.all(r.getSpacing(16)),
//             child: Column(
//               children: [
//                 _summaryRow(r),
//                 SizedBox(height: r.getSpacing(14)),
//                 _inventoryCard(r),
//                 const SizedBox(height: 80),
//               ],
//             ),
//           ),
//   );

//   // Summary chips
//   Widget _summaryRow(ResponsiveHelper r) {
//     final total = _items.length;
//     final low = _items
//         .where(
//           (i) =>
//               i.totalQuantity > 0 &&
//               (i.remainingQuantity / i.totalQuantity) < 0.2,
//         )
//         .length;
//     return Row(
//       children: [
//         Expanded(
//           child: _chip(
//             'Total',
//             '$total',
//             Icons.inventory_2_outlined,
//             AppColors.accentBlue,
//             r,
//           ),
//         ),
//         SizedBox(width: r.getSpacing(10)),
//         Expanded(
//           child: _chip(
//             'Low Stock',
//             '$low',
//             Icons.warning_amber_outlined,
//             const Color(0xFFEF4444),
//             r,
//           ),
//         ),
//         SizedBox(width: r.getSpacing(10)),
//         Expanded(
//           child: _chip(
//             'In Stock',
//             '${total - low}',
//             Icons.check_circle_outline,
//             const Color(0xFF10B981),
//             r,
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _chip(
//     String label,
//     String value,
//     IconData icon,
//     Color color,
//     ResponsiveHelper r,
//   ) {
//     return Container(
//       padding: EdgeInsets.all(r.getSpacing(12)),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(14),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             width: 30,
//             height: 30,
//             decoration: BoxDecoration(
//               color: color.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Icon(icon, size: 16, color: color),
//           ),
//           SizedBox(height: r.getSpacing(8)),
//           Text(
//             value,
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: r.getFontSize(18),
//               fontWeight: FontWeight.w700,
//               color: AppColors.textPrimary,
//             ),
//           ),
//           Text(
//             label,
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: r.getFontSize(10),
//               color: AppColors.textMuted,
//             ),
//             overflow: TextOverflow.ellipsis,
//           ),
//         ],
//       ),
//     );
//   }

//   // Inventory card
//   Widget _inventoryCard(ResponsiveHelper r) {
//     return Container(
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
//           // Card header
//           Padding(
//             padding: EdgeInsets.all(r.getSpacing(14)),
//             child: Row(
//               children: [
//                 Container(
//                   width: 34,
//                   height: 34,
//                   decoration: BoxDecoration(
//                     gradient: AppColors.gradient,
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   child: const Icon(
//                     Icons.list_alt,
//                     color: Colors.white,
//                     size: 17,
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         'Material Items',
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: r.getFontSize(14),
//                           fontWeight: FontWeight.w600,
//                           color: AppColors.textPrimary,
//                         ),
//                       ),
//                       Text(
//                         'Tap to edit • Delete icon to remove',
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: r.getFontSize(10),
//                           color: AppColors.textMuted,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // Column headers — all flex, no fixed widths
//           Container(
//             color: AppColors.bgItem,
//             padding: EdgeInsets.symmetric(
//               horizontal: r.getSpacing(14),
//               vertical: r.getSpacing(8),
//             ),
//             child: Row(
//               children: [
//                 Expanded(flex: 5, child: _hdr('MATERIAL', r)),
//                 Expanded(flex: 2, child: _hdr('QTY', r, center: true)),
//                 Expanded(flex: 2, child: _hdr('LEFT', r, center: true)),
//                 Expanded(flex: 2, child: _hdr('ACTIONS', r, center: true)),
//               ],
//             ),
//           ),

//           const Divider(height: 1, color: Color(0xFFEEEEEE)),

//           _items.isEmpty
//               ? _emptyInventory(r)
//               : ListView.separated(
//                   shrinkWrap: true,
//                   physics: const NeverScrollableScrollPhysics(),
//                   itemCount: _items.length,
//                   separatorBuilder: (_, __) =>
//                       const Divider(height: 1, color: Color(0xFFEEEEEE)),
//                   itemBuilder: (_, i) => _itemRow(_items[i], r),
//                 ),

//           const Divider(height: 1, color: Color(0xFFEEEEEE)),
//           _addRow(r),
//         ],
//       ),
//     );
//   }

//   Widget _hdr(String t, ResponsiveHelper r, {bool center = false}) => Text(
//     t,
//     textAlign: center ? TextAlign.center : TextAlign.left,
//     style: TextStyle(
//       fontFamily: 'Poppins',
//       fontSize: r.getFontSize(10),
//       fontWeight: FontWeight.w600,
//       color: AppColors.textSecond,
//       letterSpacing: 0.4,
//     ),
//   );

//   Widget _itemRow(InventorySubItem item, ResponsiveHelper r) {
//     final total = item.totalQuantity;
//     final rem = item.remainingQuantity;
//     final isLow = total > 0 && (rem / total) < 0.2;
//     final pct = total > 0 ? (rem / total).clamp(0.0, 1.0).toDouble() : 0.0;

//     return GestureDetector(
//       onTap: () => _showEditDialog(item),
//       child: Container(
//         color: Colors.transparent,
//         padding: EdgeInsets.symmetric(
//           horizontal: r.getSpacing(14),
//           vertical: r.getSpacing(10),
//         ),
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           children: [
//             // Name + unit + progress bar
//             Expanded(
//               flex: 5,
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     item.itemName,
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: r.getFontSize(13),
//                       fontWeight: FontWeight.w500,
//                       color: AppColors.textPrimary,
//                     ),
//                     overflow: TextOverflow.ellipsis,
//                     maxLines: 1,
//                   ),
//                   Text(
//                     item.unit.toUpperCase(),
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: r.getFontSize(9),
//                       color: AppColors.textMuted,
//                       letterSpacing: 0.3,
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   ClipRRect(
//                     borderRadius: BorderRadius.circular(4),
//                     child: LinearProgressIndicator(
//                       value: pct,
//                       minHeight: 3,
//                       backgroundColor: const Color(0xFFEEEEEE),
//                       valueColor: AlwaysStoppedAnimation<Color>(
//                         isLow
//                             ? const Color(0xFFEF4444)
//                             : const Color(0xFF10B981),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),

//             // Total qty
//             Expanded(
//               flex: 2,
//               child: Text(
//                 '$total',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: r.getFontSize(13),
//                   fontWeight: FontWeight.w500,
//                   color: AppColors.textPrimary,
//                 ),
//               ),
//             ),

//             // Remaining badge
//             Expanded(
//               flex: 2,
//               child: Center(
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 6,
//                     vertical: 3,
//                   ),
//                   decoration: BoxDecoration(
//                     color:
//                         (isLow
//                                 ? const Color(0xFFEF4444)
//                                 : const Color(0xFF10B981))
//                             .withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Text(
//                     '$rem',
//                     textAlign: TextAlign.center,
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: r.getFontSize(12),
//                       fontWeight: FontWeight.w600,
//                       color: isLow
//                           ? const Color(0xFFEF4444)
//                           : const Color(0xFF10B981),
//                     ),
//                   ),
//                 ),
//               ),
//             ),

//             // Actions — edit + delete as icon buttons
//             Expanded(
//               flex: 2,
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   _iconBtn(
//                     Icons.edit_outlined,
//                     AppColors.accentBlue,
//                     () => _showEditDialog(item),
//                     r,
//                   ),
//                   SizedBox(width: r.getSpacing(4)),
//                   _iconBtn(
//                     Icons.delete_outline,
//                     const Color(0xFFEF4444),
//                     () => _deleteItem(item),
//                     r,
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _iconBtn(
//     IconData icon,
//     Color color,
//     VoidCallback onTap,
//     ResponsiveHelper r,
//   ) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         width: r.getIconContainerSize(28),
//         height: r.getIconContainerSize(28),
//         decoration: BoxDecoration(
//           color: color.withOpacity(0.1),
//           borderRadius: BorderRadius.circular(8),
//         ),
//         child: Icon(icon, size: r.getIconSize(14), color: color),
//       ),
//     );
//   }

//   Widget _addRow(ResponsiveHelper r) => Container(
//     padding: EdgeInsets.all(r.getSpacing(12)),
//     decoration: BoxDecoration(
//       color: AppColors.bgItem.withOpacity(0.6),
//       borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
//     ),
//     child: Row(
//       children: [
//         // Name
//         Expanded(flex: 5, child: _addField(_nameCtrl, 'Material name...', r)),
//         SizedBox(width: r.getSpacing(6)),
//         // Qty
//         Expanded(
//           flex: 2,
//           child: _addField(
//             _qtyCtrl,
//             'Qty',
//             r,
//             keyboardType: TextInputType.number,
//             center: true,
//           ),
//         ),
//         SizedBox(width: r.getSpacing(6)),
//         // Unit
//         Expanded(
//           flex: 3,
//           child: Container(
//             height: 38,
//             padding: const EdgeInsets.symmetric(horizontal: 8),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: DropdownButtonHideUnderline(
//               child: DropdownButton<String>(
//                 value: _selectedUnit,
//                 isExpanded: true,
//                 isDense: true,
//                 dropdownColor: AppColors.bgCard,
//                 icon: const Icon(
//                   Icons.keyboard_arrow_down,
//                   size: 14,
//                   color: AppColors.textSecond,
//                 ),
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: r.getFontSize(11),
//                   color: AppColors.textPrimary,
//                 ),
//                 items: _kUnits
//                     .map(
//                       (u) => DropdownMenuItem(
//                         value: u,
//                         child: Text(u, overflow: TextOverflow.ellipsis),
//                       ),
//                     )
//                     .toList(),
//                 onChanged: (v) => setState(() => _selectedUnit = v!),
//               ),
//             ),
//           ),
//         ),
//         SizedBox(width: r.getSpacing(6)),
//         // Add button
//         GestureDetector(
//           onTap: _addItem,
//           child: Container(
//             width: 38,
//             height: 38,
//             decoration: const BoxDecoration(
//               gradient: AppColors.gradient,
//               shape: BoxShape.circle,
//             ),
//             child: const Icon(Icons.add, color: Colors.white, size: 18),
//           ),
//         ),
//       ],
//     ),
//   );

//   Widget _addField(
//     TextEditingController ctrl,
//     String hint,
//     ResponsiveHelper r, {
//     TextInputType keyboardType = TextInputType.text,
//     bool center = false,
//   }) {
//     return SizedBox(
//       height: 38,
//       child: TextField(
//         controller: ctrl,
//         keyboardType: keyboardType,
//         textAlign: center ? TextAlign.center : TextAlign.left,
//         style: TextStyle(
//           fontFamily: 'Poppins',
//           fontSize: r.getFontSize(12),
//           color: AppColors.textPrimary,
//         ),
//         decoration: InputDecoration(
//           hintText: hint,
//           hintStyle: TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: r.getFontSize(11),
//             color: AppColors.textMuted,
//           ),
//           filled: true,
//           fillColor: Colors.white,
//           contentPadding: const EdgeInsets.symmetric(
//             horizontal: 10,
//             vertical: 0,
//           ),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(10),
//             borderSide: BorderSide.none,
//           ),
//         ),
//         onSubmitted: (_) => _addItem(),
//       ),
//     );
//   }

//   Widget _emptyInventory(ResponsiveHelper r) => Padding(
//     padding: EdgeInsets.symmetric(vertical: r.getSpacing(40)),
//     child: Center(
//       child: Column(
//         children: [
//           ShaderMask(
//             shaderCallback: (b) => AppColors.gradient.createShader(b),
//             child: Icon(
//               Icons.inventory_2_outlined,
//               size: r.getIconSize(48),
//               color: Colors.white,
//             ),
//           ),
//           SizedBox(height: r.getSpacing(12)),
//           Text(
//             'No Materials Added Yet',
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: r.getFontSize(14),
//               fontWeight: FontWeight.w600,
//               color: AppColors.textPrimary,
//             ),
//           ),
//           SizedBox(height: r.getSpacing(6)),
//           Text(
//             'Add your first material below',
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: r.getFontSize(12),
//               color: AppColors.textMuted,
//             ),
//           ),
//         ],
//       ),
//     ),
//   );

//   // ── Recycle Tab ────────────────────────────────────────────────────────────

//   Widget _recycleTab(ResponsiveHelper r) => RefreshIndicator(
//     color: AppColors.accentBlue,
//     onRefresh: _loadRecycleMaterials,
//     child: _loadingRecycle
//         ? const Center(
//             child: CircularProgressIndicator(color: AppColors.accentBlue),
//           )
//         : SingleChildScrollView(
//             physics: const AlwaysScrollableScrollPhysics(),
//             padding: EdgeInsets.all(r.getSpacing(16)),
//             child: Column(
//               children: [
//                 _recycleHeader(r),
//                 SizedBox(height: r.getSpacing(14)),
//                 _recycleList(r),
//                 const SizedBox(height: 80),
//               ],
//             ),
//           ),
//   );

//   Widget _recycleHeader(ResponsiveHelper r) => Container(
//     padding: EdgeInsets.all(r.getSpacing(16)),
//     decoration: BoxDecoration(
//       gradient: AppColors.gradient,
//       borderRadius: BorderRadius.circular(16),
//       boxShadow: [
//         BoxShadow(
//           color: AppColors.accentBlue.withOpacity(0.25),
//           blurRadius: 16,
//           offset: const Offset(0, 6),
//         ),
//       ],
//     ),
//     child: Row(
//       children: [
//         Container(
//           width: 42,
//           height: 42,
//           decoration: BoxDecoration(
//             color: Colors.white.withOpacity(0.2),
//             borderRadius: BorderRadius.circular(12),
//           ),
//           child: const Icon(Icons.recycling, color: Colors.white, size: 20),
//         ),
//         const SizedBox(width: 12),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 'Recycled Materials',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: r.getFontSize(14),
//                   fontWeight: FontWeight.w600,
//                   color: Colors.white,
//                 ),
//               ),
//               Text(
//                 'Track & manage leftover stock',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: r.getFontSize(10),
//                   color: Colors.white.withOpacity(0.8),
//                 ),
//               ),
//             ],
//           ),
//         ),
//         GestureDetector(
//           onTap: _syncing ? null : _syncRecycle,
//           child: Container(
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 _syncing
//                     ? SizedBox(
//                         width: 14,
//                         height: 14,
//                         child: CircularProgressIndicator(
//                           color: AppColors.accentBlue,
//                           strokeWidth: 2,
//                         ),
//                       )
//                     : ShaderMask(
//                         shaderCallback: (b) =>
//                             AppColors.gradient.createShader(b),
//                         child: const Icon(
//                           Icons.sync,
//                           color: Colors.white,
//                           size: 14,
//                         ),
//                       ),
//                 const SizedBox(width: 6),
//                 ShaderMask(
//                   shaderCallback: (b) => AppColors.gradient.createShader(b),
//                   child: Text(
//                     _syncing ? 'Syncing...' : 'Sync',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: r.getFontSize(12),
//                       fontWeight: FontWeight.w600,
//                       color: Colors.white,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     ),
//   );

//   Widget _recycleList(ResponsiveHelper r) {
//     if (_recycleItems.isEmpty) {
//       return Container(
//         padding: EdgeInsets.symmetric(vertical: r.getSpacing(50)),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(16),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.04),
//               blurRadius: 8,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: Center(
//           child: Column(
//             children: [
//               ShaderMask(
//                 shaderCallback: (b) => AppColors.gradient.createShader(b),
//                 child: Icon(
//                   Icons.recycling,
//                   size: r.getIconSize(44),
//                   color: Colors.white,
//                 ),
//               ),
//               SizedBox(height: r.getSpacing(12)),
//               Text(
//                 'No recycled materials',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: r.getFontSize(14),
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.textPrimary,
//                 ),
//               ),
//               SizedBox(height: r.getSpacing(6)),
//               Text(
//                 'Tap Sync to pull from inventory',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: r.getFontSize(12),
//                   color: AppColors.textMuted,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
//     }

//     return Container(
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
//           // Header row
//           Container(
//             padding: EdgeInsets.symmetric(
//               horizontal: r.getSpacing(14),
//               vertical: r.getSpacing(10),
//             ),
//             decoration: BoxDecoration(
//               color: AppColors.bgItem,
//               borderRadius: const BorderRadius.vertical(
//                 top: Radius.circular(16),
//               ),
//             ),
//             child: Row(
//               children: [
//                 Expanded(flex: 5, child: _hdr('MATERIAL NAME', r)),
//                 Expanded(flex: 3, child: _hdr('REMAINING', r, center: true)),
//                 Expanded(flex: 2, child: _hdr('ACTION', r, center: true)),
//               ],
//             ),
//           ),
//           const Divider(height: 1, color: Color(0xFFEEEEEE)),
//           ListView.separated(
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             itemCount: _recycleItems.length,
//             separatorBuilder: (_, __) =>
//                 const Divider(height: 1, color: Color(0xFFEEEEEE)),
//             itemBuilder: (_, i) => _recycleRow(_recycleItems[i], r),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _recycleRow(
//     RecycleMaterialSubItem item,
//     ResponsiveHelper r,
//   ) => Padding(
//     padding: EdgeInsets.symmetric(
//       horizontal: r.getSpacing(14),
//       vertical: r.getSpacing(12),
//     ),
//     child: Row(
//       children: [
//         // Icon + name
//         Expanded(
//           flex: 5,
//           child: Row(
//             children: [
//               Container(
//                 width: 34,
//                 height: 34,
//                 decoration: BoxDecoration(
//                   gradient: AppColors.gradient,
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: const Icon(
//                   Icons.inventory_2_outlined,
//                   color: Colors.white,
//                   size: 15,
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       item.itemName,
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: r.getFontSize(13),
//                         fontWeight: FontWeight.w500,
//                         color: AppColors.textPrimary,
//                       ),
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                     if (item.lastUpdatedBy != null)
//                       Text(
//                         'by ${item.lastUpdatedBy}',
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: r.getFontSize(10),
//                           color: AppColors.textMuted,
//                         ),
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),

//         // Remaining
//         Expanded(
//           flex: 3,
//           child: Center(
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//               decoration: BoxDecoration(
//                 color: AppColors.accentBlue.withOpacity(0.08),
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Text(
//                 '${item.remainingQuantity} ${item.unit}',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: r.getFontSize(11),
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.accentBlue,
//                 ),
//                 textAlign: TextAlign.center,
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ),
//           ),
//         ),

//         // Update button
//         Expanded(
//           flex: 2,
//           child: Center(
//             child: GestureDetector(
//               onTap: () => _showRecycleUpdateDialog(item),
//               child: Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
//                 decoration: BoxDecoration(
//                   gradient: AppColors.gradient,
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Text(
//                   'Update',
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: r.getFontSize(11),
//                     color: Colors.white,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ],
//     ),
//   );
// }

// // ─────────────────────────────────────────────────────────────────────────────
// // Reusable dialog widget
// // ─────────────────────────────────────────────────────────────────────────────

// class _StyledDialog extends StatelessWidget {
//   final String title;
//   final IconData icon;
//   final Color iconColor;
//   final Widget content;
//   final List<Widget> actions;

//   const _StyledDialog({
//     required this.title,
//     required this.icon,
//     required this.iconColor,
//     required this.content,
//     required this.actions,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Dialog(
//       backgroundColor: Colors.transparent,
//       insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
//       child: Container(
//         decoration: BoxDecoration(
//           color: AppColors.bgCard,
//           borderRadius: BorderRadius.circular(20),
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             // Gradient header
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
//               decoration: const BoxDecoration(
//                 gradient: AppColors.gradient,
//                 borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//               ),
//               child: Row(
//                 children: [
//                   Icon(icon, color: Colors.white, size: 18),
//                   const SizedBox(width: 8),
//                   Expanded(
//                     child: Text(
//                       title,
//                       style: const TextStyle(
//                         fontFamily: 'Poppins',
//                         fontWeight: FontWeight.w600,
//                         color: Colors.white,
//                         fontSize: 15,
//                       ),
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                   ),
//                   GestureDetector(
//                     onTap: () => Navigator.of(context).pop(),
//                     child: const Icon(
//                       Icons.close,
//                       color: Colors.white,
//                       size: 18,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             // Content
//             Padding(
//               padding: const EdgeInsets.all(20),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   content,
//                   const SizedBox(height: 20),
//                   Row(
//                     children: actions.map((a) {
//                       final idx = actions.indexOf(a);
//                       return idx == 0
//                           ? Expanded(child: a)
//                           : Row(
//                               mainAxisSize: MainAxisSize.min,
//                               children: [
//                                 const SizedBox(width: 10),
//                                 Expanded(child: a),
//                               ],
//                             );
//                     }).toList(),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────────────────────
// // Reusable small widgets
// // ─────────────────────────────────────────────────────────────────────────────

// class _Field extends StatelessWidget {
//   final TextEditingController ctrl;
//   final String label;
//   final IconData icon;
//   final TextInputType keyboardType;

//   const _Field({
//     required this.ctrl,
//     required this.label,
//     required this.icon,
//     this.keyboardType = TextInputType.text,
//   });

//   @override
//   Widget build(BuildContext context) => TextField(
//     controller: ctrl,
//     keyboardType: keyboardType,
//     style: const TextStyle(
//       fontFamily: 'Poppins',
//       color: AppColors.textPrimary,
//       fontSize: 14,
//     ),
//     decoration: InputDecoration(
//       labelText: label,
//       labelStyle: const TextStyle(
//         fontFamily: 'Poppins',
//         color: AppColors.textSecond,
//         fontSize: 13,
//       ),
//       prefixIcon: Icon(icon, size: 18, color: AppColors.textSecond),
//       filled: true,
//       fillColor: AppColors.bgItem,
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12),
//         borderSide: BorderSide.none,
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12),
//         borderSide: BorderSide(
//           color: AppColors.accentBlue.withOpacity(0.5),
//           width: 1.5,
//         ),
//       ),
//       contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
//     ),
//   );
// }

// class _UnitDrop extends StatelessWidget {
//   final String value;
//   final ValueChanged<String?> onChanged;
//   const _UnitDrop({required this.value, required this.onChanged});

//   @override
//   Widget build(BuildContext context) {
//     final safe = _kUnits.contains(value) ? value : _kUnits.first;
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 14),
//       decoration: BoxDecoration(
//         color: AppColors.bgItem,
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: DropdownButtonHideUnderline(
//         child: DropdownButton<String>(
//           value: safe,
//           isExpanded: true,
//           dropdownColor: AppColors.bgCard,
//           icon: const Icon(
//             Icons.keyboard_arrow_down,
//             color: AppColors.textSecond,
//           ),
//           style: const TextStyle(
//             fontFamily: 'Poppins',
//             color: AppColors.textPrimary,
//             fontSize: 14,
//           ),
//           items: _kUnits
//               .map((u) => DropdownMenuItem(value: u, child: Text(u)))
//               .toList(),
//           onChanged: onChanged,
//         ),
//       ),
//     );
//   }
// }

// class _OutlineBtn extends StatelessWidget {
//   final String label;
//   final VoidCallback onTap;
//   const _OutlineBtn(this.label, this.onTap);

//   @override
//   Widget build(BuildContext context) => OutlinedButton(
//     onPressed: onTap,
//     style: OutlinedButton.styleFrom(
//       padding: const EdgeInsets.symmetric(vertical: 13),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       side: BorderSide(color: AppColors.borderColor.withOpacity(0.3)),
//     ),
//     child: Text(
//       label,
//       style: const TextStyle(
//         fontFamily: 'Poppins',
//         color: AppColors.textSecond,
//       ),
//     ),
//   );
// }

// class _GradientBtn extends StatelessWidget {
//   final String label;
//   final VoidCallback onTap;
//   final bool danger;
//   const _GradientBtn(this.label, {required this.onTap, this.danger = false});

//   @override
//   Widget build(BuildContext context) => GestureDetector(
//     onTap: onTap,
//     child: Container(
//       padding: const EdgeInsets.symmetric(vertical: 13),
//       decoration: BoxDecoration(
//         gradient: danger
//             ? const LinearGradient(
//                 colors: [Color(0xFFEF4444), Color(0xFFFF6B6B)],
//               )
//             : AppColors.gradient,
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Center(
//         child: Text(
//           label,
//           style: const TextStyle(
//             fontFamily: 'Poppins',
//             color: Colors.white,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//       ),
//     ),
//   );
// }
import 'package:flutter/material.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/widgets/project_detail_page_drawer.dart';

import 'package:vertical_living/services/inventory_apis.dart';

const List<String> _kUnits = [
  'Pieces',
  'Bags',
  'Kg',
  'Tons',
  'Litres',
  'Meters',
  'Sq. Ft',
  'Sq. Mt',
  'Nos',
  'Other',
];

class InventoryPage extends StatefulWidget {
  final Project project;
  final Organization organization;
  final UserRole userRole;

  const InventoryPage({
    Key? key,
    required this.project,
    required this.organization,
    required this.userRole,
  }) : super(key: key);

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<InventorySubItem> _items = [];
  bool _loadingInventory = true;

  List<RecycleMaterialSubItem> _recycleItems = [];
  bool _loadingRecycle = true;
  bool _syncing = false;

  final _nameCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController();
  String _selectedUnit = _kUnits.first;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadInventory();
    _loadRecycleMaterials();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameCtrl.dispose();
    _qtyCtrl.dispose();
    super.dispose();
  }

  // ── Snack ──────────────────────────────────────────────────────────────────

  void _snack(String msg, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,
          style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
        ),
        backgroundColor: error
            ? const Color(0xFFEF4444)
            : const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // ── Loaders ────────────────────────────────────────────────────────────────

  Future<void> _loadInventory() async {
    if (mounted) setState(() => _loadingInventory = true);
    final res = await InventoryService.getInventory(
      projectId: widget.project.id,
    );
    if (!mounted) return;
    setState(() {
      _loadingInventory = false;
      if (res.success) {
        _items = InventoryService.parseSubItems(res.data);
      } else {
        _snack(res.message, error: true);
      }
    });
  }

  Future<void> _loadRecycleMaterials() async {
    if (mounted) setState(() => _loadingRecycle = true);
    final res = await InventoryService.getProjectRecycleMaterials(
      organizationId: widget.organization.id,
      projectId: widget.project.id,
    );
    if (!mounted) return;
    setState(() {
      _loadingRecycle = false;
      if (res.success) {
        _recycleItems = InventoryService.parseRecycleSubItems(res.data);
      } else {
        _snack(res.message, error: true);
      }
    });
  }

  // ── Actions ────────────────────────────────────────────────────────────────

  Future<void> _addItem() async {
    final name = _nameCtrl.text.trim();
    final qty = num.tryParse(_qtyCtrl.text.trim());
    if (name.isEmpty) {
      _snack('Enter a material name', error: true);
      return;
    }
    if (qty == null || qty <= 0) {
      _snack('Enter a valid quantity', error: true);
      return;
    }
    final res = await InventoryService.createSubItem(
      projectId: widget.project.id,
      itemName: name,
      unit: _selectedUnit,
      totalQuantity: qty,
    );
    if (!mounted) return;
    if (res.success) {
      _nameCtrl.clear();
      _qtyCtrl.clear();
      setState(() => _selectedUnit = _kUnits.first);
      await _loadInventory();
      _snack('Item added');
    } else {
      _snack(res.message, error: true);
    }
  }

  Future<void> _deleteItem(InventorySubItem item) async {
    final ok = await _confirmDialog(
      title: 'Delete Item',
      body: 'Delete "${item.itemName}"?',
      confirmText: 'Delete',
      danger: true,
    );
    if (!ok) return;
    final res = await InventoryService.deleteSubItem(
      projectId: widget.project.id,
      subItemId: item.id,
    );
    if (!mounted) return;
    if (res.success) {
      await _loadInventory();
      _snack('Deleted');
    } else {
      _snack(res.message, error: true);
    }
  }

  // FIX: added mounted guard before setState
  Future<void> _syncRecycle() async {
    if (!mounted) return;
    setState(() => _syncing = true);
    final res = await InventoryService.syncRecycleMaterials(
      organizationId: widget.organization.id,
      projectId: widget.project.id,
    );
    if (!mounted) return;
    setState(() => _syncing = false);
    if (res.success) {
      await _loadRecycleMaterials();
      _snack('Synced!');
    } else {
      _snack(res.message, error: true);
    }
  }

  // ── Dialogs ────────────────────────────────────────────────────────────────

  Future<bool> _confirmDialog({
    required String title,
    required String body,
    required String confirmText,
    bool danger = false,
  }) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => _StyledDialog(
            title: title,
            icon: danger ? Icons.delete_outline : Icons.check_circle_outline,
            iconColor: danger ? const Color(0xFFEF4444) : AppColors.accentBlue,
            content: Text(
              body,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                color: AppColors.textSecond,
              ),
            ),
            actions: [
              _OutlineBtn('Cancel', () => Navigator.pop(ctx, false)),
              _GradientBtn(
                confirmText,
                danger: danger,
                onTap: () => Navigator.pop(ctx, true),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _showEditDialog(InventorySubItem item) {
    final nameCtrl = TextEditingController(text: item.itemName);
    final qtyCtrl = TextEditingController(text: item.totalQuantity.toString());
    String unit = _kUnits.contains(item.unit) ? item.unit : _kUnits.first;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (_, ss) {
          return _StyledDialog(
            title: 'Edit Material',
            icon: Icons.edit_outlined,
            iconColor: AppColors.accentBlue,
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Field(
                  ctrl: nameCtrl,
                  label: 'Material Name',
                  icon: Icons.inventory_2_outlined,
                ),
                const SizedBox(height: 10),
                _Field(
                  ctrl: qtyCtrl,
                  label: 'Total Quantity',
                  icon: Icons.numbers,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 10),
                _UnitDrop(value: unit, onChanged: (v) => ss(() => unit = v!)),
              ],
            ),
            actions: [
              _OutlineBtn('Cancel', () => Navigator.pop(ctx)),
              _GradientBtn(
                'Update',
                onTap: () async {
                  final name = nameCtrl.text.trim();
                  final qty = num.tryParse(qtyCtrl.text.trim());
                  if (name.isEmpty || qty == null) return;
                  Navigator.pop(ctx);
                  final res = await InventoryService.updateSubItem(
                    projectId: widget.project.id,
                    subItemId: item.id,
                    itemName: name,
                    unit: unit,
                    totalQuantity: qty,
                  );
                  if (!mounted) return;
                  if (res.success) {
                    await _loadInventory();
                    _snack('Updated');
                  } else {
                    _snack(res.message, error: true);
                  }
                },
              ),
            ],
          );
        },
      ),
    );
  }

  void _showRecycleUpdateDialog(RecycleMaterialSubItem item) {
    final qtyCtrl = TextEditingController();
    final numberCtrl = TextEditingController();
    print('🔍 RECYCLE ITEM DEBUG:');
    print('   item.id       = ${item.id}');
    print('   item.itemName = ${item.itemName}');
    print('   item.unit     = ${item.unit}');
    print('   item.remaining= ${item.remainingQuantity}');
    print('   orgId         = ${widget.organization.id}');
    print('   projectId     = ${widget.project.id}');
    showDialog(
      context: context,
      builder: (ctx) => _StyledDialog(
        title: item.itemName,
        icon: Icons.recycling,
        iconColor: AppColors.accentBlue,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.accentBlue.withOpacity(0.07),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.accentBlue.withOpacity(0.2),
                ),
              ),
              child: Text(
                'Remaining: ${item.remainingQuantity} ${item.unit}',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: AppColors.accentBlue.withOpacity(0.9),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 12),
            _Field(
              ctrl: qtyCtrl,
              label: 'Quantity',
              icon: Icons.straighten,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            _Field(
              ctrl: numberCtrl,
              label: 'Number',
              icon: Icons.tag,
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          _OutlineBtn('Cancel', () => Navigator.pop(ctx)),
          // FIX: validation keeps dialog open; pop only on success path;
          // mounted guard after async gap
          _GradientBtn(
            'Update',
            onTap: () async {
              final qty = num.tryParse(qtyCtrl.text.trim());
              final number = num.tryParse(numberCtrl.text.trim());

              // Validate BEFORE closing — keep dialog open on bad input
              if (qty == null || qty <= 0) {
                _snack('Enter a valid quantity', error: true);
                return;
              }
              if (number == null || number <= 0) {
                _snack('Enter a valid number', error: true);
                return;
              }

              // Capture navigator ref before the async gap
              final nav = Navigator.of(ctx);
              nav.pop();

              final res = await InventoryService.updateRecycleQuantity(
                organizationId: widget.organization.id,
                projectId: widget.project.id,
                itemId: item.id,
                quantity: qty,
                number: number,
              );

              if (!mounted) return;
              if (res.success) {
                await _loadRecycleMaterials();
                _snack('Updated');
              } else {
                _snack(res.message, error: true);
              }
            },
          ),
        ],
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: _appBar(r),
      drawer: ProjectDetailPageDrawer(
        project: widget.project,
        organization: widget.organization,
        userRole: widget.userRole,
      ),
      body: Column(
        children: [
          _tabBar(r),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [_inventoryTab(r), _recycleTab(r)],
            ),
          ),
        ],
      ),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────

  AppBar _appBar(ResponsiveHelper r) => AppBar(
    backgroundColor: AppColors.bgItem,
    elevation: 0,
    leading: Builder(
      builder: (ctx) => IconButton(
        icon: const Icon(Icons.menu, color: AppColors.textSecond),
        onPressed: () => Scaffold.of(ctx).openDrawer(),
      ),
    ),
    titleSpacing: 0,
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Inventory Items',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: r.getFontSize(17),
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        Row(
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
              child: Text(
                'Manage and track project materials',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(10),
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  // ── Tab Bar ────────────────────────────────────────────────────────────────

  Widget _tabBar(ResponsiveHelper r) => Padding(
    padding: EdgeInsets.fromLTRB(
      r.getSpacing(16),
      r.getSpacing(10),
      r.getSpacing(16),
      r.getSpacing(6),
    ),
    child: Container(
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.15)),
      ),
      padding: const EdgeInsets.all(4),
      child: TabBar(
        controller: _tabController,
        labelStyle: TextStyle(
          fontFamily: 'Poppins',
          fontSize: r.getFontSize(13),
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: TextStyle(
          fontFamily: 'Poppins',
          fontSize: r.getFontSize(13),
          fontWeight: FontWeight.w400,
        ),
        labelColor: Colors.white,
        unselectedLabelColor: AppColors.textSecond,
        indicator: BoxDecoration(
          gradient: AppColors.gradient,
          borderRadius: BorderRadius.circular(10),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        tabs: const [
          Tab(text: 'Material Items'),
          Tab(text: 'Recycled Materials'),
        ],
      ),
    ),
  );

  // ── Inventory Tab ──────────────────────────────────────────────────────────

  Widget _inventoryTab(ResponsiveHelper r) => RefreshIndicator(
    color: AppColors.accentBlue,
    onRefresh: _loadInventory,
    child: _loadingInventory
        ? const Center(
            child: CircularProgressIndicator(color: AppColors.accentBlue),
          )
        : SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(r.getSpacing(16)),
            child: Column(
              children: [
                _summaryRow(r),
                SizedBox(height: r.getSpacing(14)),
                _inventoryCard(r),
                const SizedBox(height: 80),
              ],
            ),
          ),
  );

  // Summary chips
  Widget _summaryRow(ResponsiveHelper r) {
    final total = _items.length;
    final low = _items
        .where(
          (i) =>
              i.totalQuantity > 0 &&
              (i.remainingQuantity / i.totalQuantity) < 0.2,
        )
        .length;
    return Row(
      children: [
        Expanded(
          child: _chip(
            'Total',
            '$total',
            Icons.inventory_2_outlined,
            AppColors.accentBlue,
            r,
          ),
        ),
        SizedBox(width: r.getSpacing(10)),
        Expanded(
          child: _chip(
            'Low Stock',
            '$low',
            Icons.warning_amber_outlined,
            const Color(0xFFEF4444),
            r,
          ),
        ),
        SizedBox(width: r.getSpacing(10)),
        Expanded(
          child: _chip(
            'In Stock',
            '${total - low}',
            Icons.check_circle_outline,
            const Color(0xFF10B981),
            r,
          ),
        ),
      ],
    );
  }

  Widget _chip(
    String label,
    String value,
    IconData icon,
    Color color,
    ResponsiveHelper r,
  ) {
    return Container(
      padding: EdgeInsets.all(r.getSpacing(12)),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          SizedBox(height: r.getSpacing(8)),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(18),
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(10),
              color: AppColors.textMuted,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // Inventory card
  Widget _inventoryCard(ResponsiveHelper r) {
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
      child: Column(
        children: [
          // Card header
          Padding(
            padding: EdgeInsets.all(r.getSpacing(14)),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.list_alt,
                    color: Colors.white,
                    size: 17,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Material Items',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(14),
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Tap to edit • Delete icon to remove',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(10),
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Column headers
          Container(
            color: AppColors.bgItem,
            padding: EdgeInsets.symmetric(
              horizontal: r.getSpacing(14),
              vertical: r.getSpacing(8),
            ),
            child: Row(
              children: [
                Expanded(flex: 5, child: _hdr('MATERIAL', r)),
                Expanded(flex: 2, child: _hdr('QTY', r, center: true)),
                Expanded(flex: 2, child: _hdr('LEFT', r, center: true)),
                Expanded(flex: 2, child: _hdr('ACTIONS', r, center: true)),
              ],
            ),
          ),

          const Divider(height: 1, color: Color(0xFFEEEEEE)),

          _items.isEmpty
              ? _emptyInventory(r)
              : ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _items.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, color: Color(0xFFEEEEEE)),
                  itemBuilder: (_, i) => _itemRow(_items[i], r),
                ),

          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          _addRow(r),
        ],
      ),
    );
  }

  Widget _hdr(String t, ResponsiveHelper r, {bool center = false}) => Text(
    t,
    textAlign: center ? TextAlign.center : TextAlign.left,
    style: TextStyle(
      fontFamily: 'Poppins',
      fontSize: r.getFontSize(10),
      fontWeight: FontWeight.w600,
      color: AppColors.textSecond,
      letterSpacing: 0.4,
    ),
  );

  Widget _itemRow(InventorySubItem item, ResponsiveHelper r) {
    final total = item.totalQuantity;
    final rem = item.remainingQuantity;
    final isLow = total > 0 && (rem / total) < 0.2;
    final pct = total > 0 ? (rem / total).clamp(0.0, 1.0).toDouble() : 0.0;

    return GestureDetector(
      onTap: () => _showEditDialog(item),
      child: Container(
        color: Colors.transparent,
        padding: EdgeInsets.symmetric(
          horizontal: r.getSpacing(14),
          vertical: r.getSpacing(10),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Name + unit + progress bar
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.itemName,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(13),
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                  Text(
                    item.unit.toUpperCase(),
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(9),
                      color: AppColors.textMuted,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: pct,
                      minHeight: 3,
                      backgroundColor: const Color(0xFFEEEEEE),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isLow
                            ? const Color(0xFFEF4444)
                            : const Color(0xFF10B981),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Total qty
            Expanded(
              flex: 2,
              child: Text(
                '$total',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(13),
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ),

            // Remaining badge
            Expanded(
              flex: 2,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color:
                        (isLow
                                ? const Color(0xFFEF4444)
                                : const Color(0xFF10B981))
                            .withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '$rem',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(12),
                      fontWeight: FontWeight.w600,
                      color: isLow
                          ? const Color(0xFFEF4444)
                          : const Color(0xFF10B981),
                    ),
                  ),
                ),
              ),
            ),

            // Actions
            Expanded(
              flex: 2,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _iconBtn(
                    Icons.edit_outlined,
                    AppColors.accentBlue,
                    () => _showEditDialog(item),
                    r,
                  ),
                  SizedBox(width: r.getSpacing(4)),
                  _iconBtn(
                    Icons.delete_outline,
                    const Color(0xFFEF4444),
                    () => _deleteItem(item),
                    r,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _iconBtn(
    IconData icon,
    Color color,
    VoidCallback onTap,
    ResponsiveHelper r,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: r.getIconContainerSize(28),
        height: r.getIconContainerSize(28),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: r.getIconSize(14), color: color),
      ),
    );
  }

  Widget _addRow(ResponsiveHelper r) => Container(
    padding: EdgeInsets.all(r.getSpacing(12)),
    decoration: BoxDecoration(
      color: AppColors.bgItem.withOpacity(0.6),
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
    ),
    child: Row(
      children: [
        Expanded(flex: 5, child: _addField(_nameCtrl, 'Material name...', r)),
        SizedBox(width: r.getSpacing(6)),
        Expanded(
          flex: 2,
          child: _addField(
            _qtyCtrl,
            'Qty',
            r,
            keyboardType: TextInputType.number,
            center: true,
          ),
        ),
        SizedBox(width: r.getSpacing(6)),
        Expanded(
          flex: 3,
          child: Container(
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedUnit,
                isExpanded: true,
                isDense: true,
                dropdownColor: AppColors.bgCard,
                icon: const Icon(
                  Icons.keyboard_arrow_down,
                  size: 14,
                  color: AppColors.textSecond,
                ),
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(11),
                  color: AppColors.textPrimary,
                ),
                items: _kUnits
                    .map(
                      (u) => DropdownMenuItem(
                        value: u,
                        child: Text(u, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _selectedUnit = v!),
              ),
            ),
          ),
        ),
        SizedBox(width: r.getSpacing(6)),
        GestureDetector(
          onTap: _addItem,
          child: Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              gradient: AppColors.gradient,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.add, color: Colors.white, size: 18),
          ),
        ),
      ],
    ),
  );

  Widget _addField(
    TextEditingController ctrl,
    String hint,
    ResponsiveHelper r, {
    TextInputType keyboardType = TextInputType.text,
    bool center = false,
  }) {
    return SizedBox(
      height: 38,
      child: TextField(
        controller: ctrl,
        keyboardType: keyboardType,
        textAlign: center ? TextAlign.center : TextAlign.left,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: r.getFontSize(12),
          color: AppColors.textPrimary,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            fontFamily: 'Poppins',
            fontSize: r.getFontSize(11),
            color: AppColors.textMuted,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 0,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
        ),
        onSubmitted: (_) => _addItem(),
      ),
    );
  }

  Widget _emptyInventory(ResponsiveHelper r) => Padding(
    padding: EdgeInsets.symmetric(vertical: r.getSpacing(40)),
    child: Center(
      child: Column(
        children: [
          ShaderMask(
            shaderCallback: (b) => AppColors.gradient.createShader(b),
            child: Icon(
              Icons.inventory_2_outlined,
              size: r.getIconSize(48),
              color: Colors.white,
            ),
          ),
          SizedBox(height: r.getSpacing(12)),
          Text(
            'No Materials Added Yet',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(14),
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: r.getSpacing(6)),
          Text(
            'Add your first material below',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(12),
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    ),
  );

  // ── Recycle Tab ────────────────────────────────────────────────────────────

  Widget _recycleTab(ResponsiveHelper r) => RefreshIndicator(
    color: AppColors.accentBlue,
    onRefresh: _loadRecycleMaterials,
    child: _loadingRecycle
        ? const Center(
            child: CircularProgressIndicator(color: AppColors.accentBlue),
          )
        : SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(r.getSpacing(16)),
            child: Column(
              children: [
                _recycleHeader(r),
                SizedBox(height: r.getSpacing(14)),
                _recycleList(r),
                const SizedBox(height: 80),
              ],
            ),
          ),
  );

  Widget _recycleHeader(ResponsiveHelper r) => Container(
    padding: EdgeInsets.all(r.getSpacing(16)),
    decoration: BoxDecoration(
      gradient: AppColors.gradient,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: AppColors.accentBlue.withOpacity(0.25),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    child: Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.recycling, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Recycled Materials',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(14),
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              Text(
                'Track & manage leftover stock',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(10),
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: _syncing ? null : _syncRecycle,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _syncing
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          color: AppColors.accentBlue,
                          strokeWidth: 2,
                        ),
                      )
                    : ShaderMask(
                        shaderCallback: (b) =>
                            AppColors.gradient.createShader(b),
                        child: const Icon(
                          Icons.sync,
                          color: Colors.white,
                          size: 14,
                        ),
                      ),
                const SizedBox(width: 6),
                ShaderMask(
                  shaderCallback: (b) => AppColors.gradient.createShader(b),
                  child: Text(
                    _syncing ? 'Syncing...' : 'Sync',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(12),
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _recycleList(ResponsiveHelper r) {
    if (_recycleItems.isEmpty) {
      return Container(
        padding: EdgeInsets.symmetric(vertical: r.getSpacing(50)),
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
        child: Center(
          child: Column(
            children: [
              ShaderMask(
                shaderCallback: (b) => AppColors.gradient.createShader(b),
                child: Icon(
                  Icons.recycling,
                  size: r.getIconSize(44),
                  color: Colors.white,
                ),
              ),
              SizedBox(height: r.getSpacing(12)),
              Text(
                'No recycled materials',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(14),
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: r.getSpacing(6)),
              Text(
                'Tap Sync to pull from inventory',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(12),
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      );
    }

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
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: r.getSpacing(14),
              vertical: r.getSpacing(10),
            ),
            decoration: BoxDecoration(
              color: AppColors.bgItem,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Expanded(flex: 5, child: _hdr('MATERIAL NAME', r)),
                Expanded(flex: 3, child: _hdr('REMAINING', r, center: true)),
                Expanded(flex: 2, child: _hdr('ACTION', r, center: true)),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _recycleItems.length,
            separatorBuilder: (_, __) =>
                const Divider(height: 1, color: Color(0xFFEEEEEE)),
            itemBuilder: (_, i) => _recycleRow(_recycleItems[i], r),
          ),
        ],
      ),
    );
  }

  Widget _recycleRow(
    RecycleMaterialSubItem item,
    ResponsiveHelper r,
  ) => Padding(
    padding: EdgeInsets.symmetric(
      horizontal: r.getSpacing(14),
      vertical: r.getSpacing(12),
    ),
    child: Row(
      children: [
        Expanded(
          flex: 5,
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.inventory_2_outlined,
                  color: Colors.white,
                  size: 15,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.itemName,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(13),
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (item.lastUpdatedBy != null)
                      Text(
                        'by ${item.lastUpdatedBy}',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(10),
                          color: AppColors.textMuted,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          flex: 3,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.accentBlue.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${item.remainingQuantity} ${item.unit}',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(11),
                  fontWeight: FontWeight.w600,
                  color: AppColors.accentBlue,
                ),
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Center(
            child: GestureDetector(
              onTap: () => _showRecycleUpdateDialog(item),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Update',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(11),
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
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

// ─────────────────────────────────────────────────────────────────────────────
// _StyledDialog — FIXED: actions row no longer uses .map() with nested
// Expanded widgets, which caused "RenderBox was not laid out" crashes.
// Now uses a plain Row with explicit spacing between children.
// ─────────────────────────────────────────────────────────────────────────────

class _StyledDialog extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final Widget content;
  final List<Widget> actions;

  const _StyledDialog({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.content,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Gradient header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: const BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  Icon(icon, color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        fontSize: 15,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ],
              ),
            ),

            // Content + actions
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  content,
                  const SizedBox(height: 20),

                  // FIX: plain IntrinsicHeight + Row instead of .map() with
                  // nested Expanded — avoids unconstrained layout crash
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (int i = 0; i < actions.length; i++) ...[
                          if (i > 0) const SizedBox(width: 10),
                          Expanded(child: actions[i]),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Reusable small widgets
// ─────────────────────────────────────────────────────────────────────────────

class _Field extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final IconData icon;
  final TextInputType keyboardType;

  const _Field({
    required this.ctrl,
    required this.label,
    required this.icon,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) => TextField(
    controller: ctrl,
    keyboardType: keyboardType,
    style: const TextStyle(
      fontFamily: 'Poppins',
      color: AppColors.textPrimary,
      fontSize: 14,
    ),
    decoration: InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(
        fontFamily: 'Poppins',
        color: AppColors.textSecond,
        fontSize: 13,
      ),
      prefixIcon: Icon(icon, size: 18, color: AppColors.textSecond),
      filled: true,
      fillColor: AppColors.bgItem,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: AppColors.accentBlue.withOpacity(0.5),
          width: 1.5,
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    ),
  );
}

class _UnitDrop extends StatelessWidget {
  final String value;
  final ValueChanged<String?> onChanged;
  const _UnitDrop({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final safe = _kUnits.contains(value) ? value : _kUnits.first;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: safe,
          isExpanded: true,
          dropdownColor: AppColors.bgCard,
          icon: const Icon(
            Icons.keyboard_arrow_down,
            color: AppColors.textSecond,
          ),
          style: const TextStyle(
            fontFamily: 'Poppins',
            color: AppColors.textPrimary,
            fontSize: 14,
          ),
          items: _kUnits
              .map((u) => DropdownMenuItem(value: u, child: Text(u)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _OutlineBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _OutlineBtn(this.label, this.onTap);

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: onTap,
    style: OutlinedButton.styleFrom(
      padding: const EdgeInsets.symmetric(vertical: 13),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      side: BorderSide(color: AppColors.borderColor.withOpacity(0.3)),
    ),
    child: Text(
      label,
      style: const TextStyle(
        fontFamily: 'Poppins',
        color: AppColors.textSecond,
      ),
    ),
  );
}

class _GradientBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool danger;
  const _GradientBtn(this.label, {required this.onTap, this.danger = false});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: BoxDecoration(
        gradient: danger
            ? const LinearGradient(
                colors: [Color(0xFFEF4444), Color(0xFFFF6B6B)],
              )
            : AppColors.gradient,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Text(
          label,
          style: const TextStyle(
            fontFamily: 'Poppins',
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ),
  );
}
