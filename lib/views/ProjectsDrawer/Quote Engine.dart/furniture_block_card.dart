// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/internalqoutemodels.dart';

// /// Renders a single FurnitureBlock (modular product OR non-modular work)
// class FurnitureBlockCard extends StatefulWidget {
//   final FurnitureBlock furniture;
//   final NumberFormat rupee;
//   final ValueChanged<FurnitureBlock> onUpdate;
//   final VoidCallback onDuplicate;
//   final VoidCallback onRemove;

//   const FurnitureBlockCard({
//     super.key,
//     required this.furniture,
//     required this.rupee,
//     required this.onUpdate,
//     required this.onDuplicate,
//     required this.onRemove,
//   });

//   @override
//   State<FurnitureBlockCard> createState() => _FurnitureBlockCardState();
// }

// class _FurnitureBlockCardState extends State<FurnitureBlockCard> {
//   bool _expanded = true;

//   FurnitureBlock get _f => widget.furniture;

//   @override
//   Widget build(BuildContext context) {
//     final isNonMod = _f.typeOfWork == 'non-modular';
//     final typeLabel = isNonMod
//         ? (_f.typeOfNonModularWork?.toUpperCase() ?? 'NON-MODULAR')
//         : 'MODULAR';
//     final typeColor = isNonMod ? const Color(0xFF7C3AED) : AppColors.accentBlue;
//     final typeBg = isNonMod ? const Color(0xFFF5F3FF) : AppColors.bgItem;

//     return Container(
//       margin: const EdgeInsets.only(bottom: 12),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: const Color(0xFFE2E8F0)),
//         boxShadow: const [
//           BoxShadow(
//             color: Color(0x06000000),
//             blurRadius: 8,
//             offset: Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           // ── Header ─────────────────────────────────
//           InkWell(
//             onTap: () => setState(() => _expanded = !_expanded),
//             borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
//             child: Padding(
//               padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
//               child: Row(
//                 children: [
//                   // Type badge
//                   Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 8,
//                       vertical: 3,
//                     ),
//                     decoration: BoxDecoration(
//                       color: typeBg,
//                       borderRadius: BorderRadius.circular(6),
//                     ),
//                     child: Text(
//                       typeLabel,
//                       style: TextStyle(
//                         fontSize: 9,
//                         fontWeight: FontWeight.w800,
//                         color: typeColor,
//                         letterSpacing: 0.5,
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 10),
//                   // Name (editable)
//                   Expanded(
//                     child: _EditableText(
//                       value: _f.furnitureName,
//                       style: const TextStyle(
//                         fontWeight: FontWeight.w700,
//                         fontSize: 15,
//                         color: AppColors.textPrimary,
//                       ),
//                       onChanged: (v) =>
//                           widget.onUpdate(_f.copyWith(furnitureName: v)),
//                     ),
//                   ),
//                   const SizedBox(width: 8),
//                   // Total
//                   Text(
//                     widget.rupee.format(_f.totals.furnitureTotal),
//                     style: const TextStyle(
//                       fontWeight: FontWeight.w800,
//                       fontSize: 14,
//                       color: Color(0xFF16A34A),
//                     ),
//                   ),
//                   const SizedBox(width: 8),
//                   Icon(
//                     _expanded
//                         ? Icons.keyboard_arrow_up
//                         : Icons.keyboard_arrow_down,
//                     color: AppColors.textMuted,
//                   ),
//                 ],
//               ),
//             ),
//           ),

//           // ── Divider + Actions row ───────────────────
//           if (_expanded) ...[
//             Container(height: 1, color: const Color(0xFFF1F5FF)),
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
//               child: Row(
//                 children: [
//                   // Dimensions (modular only)
//                   if (!isNonMod) ...[
//                     _DimInput(
//                       label: 'H',
//                       value: _f.height,
//                       onChanged: (v) => widget.onUpdate(_f.copyWith(height: v)),
//                     ),
//                     const SizedBox(width: 8),
//                     _DimInput(
//                       label: 'W',
//                       value: _f.width,
//                       onChanged: (v) => widget.onUpdate(_f.copyWith(width: v)),
//                     ),
//                     const SizedBox(width: 8),
//                     _DimInput(
//                       label: 'D',
//                       value: _f.depth,
//                       onChanged: (v) => widget.onUpdate(_f.copyWith(depth: v)),
//                     ),
//                   ],
//                   const Spacer(),
//                   _SmallButton(
//                     label: 'Duplicate',
//                     icon: Icons.copy_outlined,
//                     color: AppColors.accentBlue,
//                     onTap: widget.onDuplicate,
//                   ),
//                   const SizedBox(width: 8),
//                   _SmallButton(
//                     label: 'Remove',
//                     icon: Icons.delete_outline,
//                     color: Colors.red,
//                     onTap: widget.onRemove,
//                   ),
//                 ],
//               ),
//             ),

//             // ── Body ─────────────────────────────────
//             Padding(
//               padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
//               child: isNonMod
//                   ? _NonModularSection(
//                       furniture: _f,
//                       rupee: widget.rupee,
//                       onUpdate: widget.onUpdate,
//                     )
//                   : _ModularSection(
//                       furniture: _f,
//                       rupee: widget.rupee,
//                       onUpdate: widget.onUpdate,
//                     ),
//             ),
//           ],
//         ],
//       ),
//     );
//   }
// }

// // ── Modular Section ─────────────────────────────────
// class _ModularSection extends StatelessWidget {
//   final FurnitureBlock furniture;
//   final NumberFormat rupee;
//   final ValueChanged<FurnitureBlock> onUpdate;

//   const _ModularSection({
//     required this.furniture,
//     required this.rupee,
//     required this.onUpdate,
//   });

//   FurnitureBlock get _f => furniture;

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // Core materials
//         _SectionHeader(
//           title: 'Core Materials',
//           total: rupee.format(_f.totals.core),
//         ),
//         _CoreMaterialsTable(
//           rows: _f.coreMaterials,
//           onUpdate: (rows) => onUpdate(_f.copyWith(coreMaterials: rows)),
//         ),
//         const SizedBox(height: 16),

//         // Fittings
//         _SectionHeader(
//           title: 'Fittings & Accessories',
//           total: rupee.format(_f.totals.fittings),
//         ),
//         _SimpleItemsTable(
//           rows: _f.fittingsAndAccessories,
//           onUpdate: (rows) =>
//               onUpdate(_f.copyWith(fittingsAndAccessories: rows)),
//         ),
//         const SizedBox(height: 16),

//         // Glues
//         _SectionHeader(title: 'Glues', total: rupee.format(_f.totals.glues)),
//         _SimpleItemsTable(
//           rows: _f.glues,
//           onUpdate: (rows) => onUpdate(_f.copyWith(glues: rows)),
//         ),
//         const SizedBox(height: 16),

//         // Non-brand materials
//         _SectionHeader(
//           title: 'Non-Branded Materials',
//           total: rupee.format(_f.totals.nbms),
//         ),
//         _SimpleItemsTable(
//           rows: _f.nonBrandMaterials,
//           onUpdate: (rows) => onUpdate(_f.copyWith(nonBrandMaterials: rows)),
//         ),
//         const SizedBox(height: 16),

//         // Product profit overlay
//         _OverlayRow(
//           profitValue: _f.furnitureProfit,
//           fabricationValue: _f.fabricationCost,
//           totalLabel: 'Product Total',
//           total: _f.totals.furnitureTotal,
//           rupee: rupee,
//           onProfitChanged: (v) => onUpdate(_f.copyWith(furnitureProfit: v)),
//           onFabricationChanged: (v) =>
//               onUpdate(_f.copyWith(fabricationCost: v)),
//         ),
//       ],
//     );
//   }
// }

// // ── Non-Modular Section (Civil/Electrical/Plumbing) ─
// class _NonModularSection extends StatelessWidget {
//   final FurnitureBlock furniture;
//   final NumberFormat rupee;
//   final ValueChanged<FurnitureBlock> onUpdate;

//   const _NonModularSection({
//     required this.furniture,
//     required this.rupee,
//     required this.onUpdate,
//   });

//   FurnitureBlock get _f => furniture;

//   void _updateWork(int i, NonModularWorkRow updated) {
//     final works = [..._f.works];
//     works[i] = updated;
//     onUpdate(_f.copyWith(works: works));
//   }

//   void _removeWork(int i) {
//     final works = [..._f.works];
//     works.removeAt(i);
//     onUpdate(_f.copyWith(works: works));
//   }

//   void _addWork() {
//     final works = [..._f.works, NonModularWorkRow(workName: '')];
//     onUpdate(_f.copyWith(works: works));
//   }

//   @override
//   Widget build(BuildContext context) {
//     final label =
//         '${_f.typeOfNonModularWork?.toUpperCase() ?? "NON-MODULAR"} WORKS';
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             Text(
//               label,
//               style: const TextStyle(
//                 fontWeight: FontWeight.w700,
//                 fontSize: 13,
//                 color: Color(0xFF7C3AED),
//               ),
//             ),
//             const Spacer(),
//             Text(
//               'Total: ${rupee.format(_f.totals.furnitureTotal)}',
//               style: const TextStyle(
//                 fontWeight: FontWeight.w700,
//                 color: Color(0xFF7C3AED),
//                 fontSize: 13,
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 10),
//         // Work rows
//         ..._f.works.asMap().entries.map((entry) {
//           final i = entry.key;
//           final row = entry.value;
//           return _WorkRowCard(
//             row: row,
//             index: i,
//             rupee: rupee,
//             onUpdate: (updated) => _updateWork(i, updated),
//             onRemove: () => _removeWork(i),
//           );
//         }),
//         // Add row button
//         const SizedBox(height: 8),
//         TextButton.icon(
//           onPressed: _addWork,
//           icon: const Icon(Icons.add, size: 16, color: AppColors.accentBlue),
//           label: const Text(
//             'Add Row',
//             style: TextStyle(
//               color: AppColors.accentBlue,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ),
//         const SizedBox(height: 8),
//         // Profit overlay
//         _OverlayRow(
//           profitValue: _f.furnitureProfit,
//           fabricationValue: null,
//           totalLabel: 'Work Total',
//           total: _f.totals.furnitureTotal,
//           rupee: rupee,
//           onProfitChanged: (v) => onUpdate(_f.copyWith(furnitureProfit: v)),
//           onFabricationChanged: null,
//         ),
//       ],
//     );
//   }
// }

// class _WorkRowCard extends StatelessWidget {
//   final NonModularWorkRow row;
//   final int index;
//   final NumberFormat rupee;
//   final ValueChanged<NonModularWorkRow> onUpdate;
//   final VoidCallback onRemove;

//   const _WorkRowCard({
//     required this.row,
//     required this.index,
//     required this.rupee,
//     required this.onUpdate,
//     required this.onRemove,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 8),
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: const Color(0xFFFAF5FF),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: const Color(0xFFE9D5FF)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Work name + amount + remove
//           Row(
//             children: [
//               Expanded(
//                 child: _FieldInput(
//                   label: 'Work Description',
//                   value: row.workName,
//                   onChanged: (v) => onUpdate(row.copyWith(workName: v)),
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Text(
//                 rupee.format(row.totalAmount),
//                 style: const TextStyle(
//                   fontWeight: FontWeight.w800,
//                   fontSize: 14,
//                   color: Color(0xFF7C3AED),
//                 ),
//               ),
//               const SizedBox(width: 8),
//               GestureDetector(
//                 onTap: onRemove,
//                 child: Container(
//                   padding: const EdgeInsets.all(6),
//                   decoration: BoxDecoration(
//                     color: Colors.red.shade50,
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: const Icon(Icons.close, color: Colors.red, size: 14),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 10),
//           // Sqft / Rate
//           Row(
//             children: [
//               Expanded(
//                 child: _NumFieldInput(
//                   label: 'Total Sqft',
//                   value: row.totalSqft,
//                   onChanged: (v) => onUpdate(row.copyWith(totalSqft: v)),
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Expanded(
//                 child: _NumFieldInput(
//                   label: 'Material Rate/Sqft',
//                   value: row.sqftRate,
//                   onChanged: (v) => onUpdate(row.copyWith(sqftRate: v)),
//                 ),
//               ),
//             ],
//           ),
//           // Only first row shows labour fields (merged display)
//           if (index == 0) ...[
//             const SizedBox(height: 8),
//             Row(
//               children: [
//                 Expanded(
//                   child: _NumFieldInput(
//                     label: 'No. Days',
//                     value: row.noofDays,
//                     onChanged: (v) => onUpdate(row.copyWith(noofDays: v)),
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 Expanded(
//                   child: _NumFieldInput(
//                     label: 'No. Labours',
//                     value: row.noofLabours,
//                     onChanged: (v) => onUpdate(row.copyWith(noofLabours: v)),
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 Expanded(
//                   child: _NumFieldInput(
//                     label: 'Labour Rate',
//                     value: row.labourRate,
//                     onChanged: (v) => onUpdate(row.copyWith(labourRate: v)),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ],
//       ),
//     );
//   }
// }

// // ── Core Materials Table ────────────────────────────
// class _CoreMaterialsTable extends StatelessWidget {
//   final List<CoreMaterialRow> rows;
//   final ValueChanged<List<CoreMaterialRow>> onUpdate;

//   const _CoreMaterialsTable({required this.rows, required this.onUpdate});

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         ...rows.asMap().entries.map((entry) {
//           final i = entry.key;
//           final row = entry.value;
//           return _CoreRowCard(
//             row: row,
//             isFirst: i == 0,
//             onUpdate: (updated) {
//               final list = [...rows];
//               list[i] = updated;
//               onUpdate(list);
//             },
//             onRemove: () {
//               final list = [...rows];
//               list.removeAt(i);
//               onUpdate(list);
//             },
//           );
//         }),
//         const SizedBox(height: 6),
//         Align(
//           alignment: Alignment.centerRight,
//           child: TextButton.icon(
//             onPressed: () => onUpdate([...rows, const CoreMaterialRow()]),
//             icon: const Icon(Icons.add, size: 16, color: AppColors.accentBlue),
//             label: const Text(
//               'Add Core Material',
//               style: TextStyle(
//                 color: AppColors.accentBlue,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }

// class _CoreRowCard extends StatelessWidget {
//   final CoreMaterialRow row;
//   final bool isFirst;
//   final ValueChanged<CoreMaterialRow> onUpdate;
//   final VoidCallback onRemove;

//   const _CoreRowCard({
//     required this.row,
//     required this.isFirst,
//     required this.onUpdate,
//     required this.onRemove,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 8),
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: AppColors.bgCard,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: const Color(0xFFE2E8F0)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Item name + total + remove
//           Row(
//             children: [
//               Expanded(
//                 child: _FieldInput(
//                   label: 'Item Name',
//                   value: row.itemName,
//                   onChanged: (v) => onUpdate(row.copyWith(itemName: v)),
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Text(
//                 '₹${row.rowTotal.toStringAsFixed(0)}',
//                 style: const TextStyle(
//                   fontWeight: FontWeight.w800,
//                   fontSize: 13,
//                   color: AppColors.textPrimary,
//                 ),
//               ),
//               const SizedBox(width: 8),
//               GestureDetector(
//                 onTap: onRemove,
//                 child: Container(
//                   padding: const EdgeInsets.all(6),
//                   decoration: BoxDecoration(
//                     color: Colors.red.shade50,
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: const Icon(Icons.close, color: Colors.red, size: 14),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 10),
//           // Plywood
//           _SubSectionLabel(label: 'Plywood'),
//           Row(
//             children: [
//               Expanded(
//                 child: _NumFieldInput(
//                   label: 'Thickness',
//                   value: row.plywoodNos.thickness,
//                   onChanged: (v) => onUpdate(
//                     row.copyWith(
//                       plywoodNos: row.plywoodNos.copyWith(thickness: v),
//                     ),
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Expanded(
//                 child: _NumFieldInput(
//                   label: 'Qty',
//                   value: row.plywoodNos.quantity,
//                   onChanged: (v) => onUpdate(
//                     row.copyWith(
//                       plywoodNos: row.plywoodNos.copyWith(quantity: v),
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 8),
//           // Laminates side by side
//           Row(
//             children: [
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _SubSectionLabel(label: 'Outer Laminate'),
//                     Row(
//                       children: [
//                         Expanded(
//                           child: _NumFieldInput(
//                             label: 'Thk',
//                             value: row.outerLaminate.thickness,
//                             onChanged: (v) => onUpdate(
//                               row.copyWith(
//                                 outerLaminate: row.outerLaminate.copyWith(
//                                   thickness: v,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 6),
//                         Expanded(
//                           child: _NumFieldInput(
//                             label: 'Qty',
//                             value: row.outerLaminate.quantity,
//                             onChanged: (v) => onUpdate(
//                               row.copyWith(
//                                 outerLaminate: row.outerLaminate.copyWith(
//                                   quantity: v,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _SubSectionLabel(label: 'Inner Laminate'),
//                     Row(
//                       children: [
//                         Expanded(
//                           child: _NumFieldInput(
//                             label: 'Thk',
//                             value: row.innerLaminate.thickness,
//                             onChanged: (v) => onUpdate(
//                               row.copyWith(
//                                 innerLaminate: row.innerLaminate.copyWith(
//                                   thickness: v,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 6),
//                         Expanded(
//                           child: _NumFieldInput(
//                             label: 'Qty',
//                             value: row.innerLaminate.quantity,
//                             onChanged: (v) => onUpdate(
//                               row.copyWith(
//                                 innerLaminate: row.innerLaminate.copyWith(
//                                   quantity: v,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//           // Labour (first row only)
//           if (isFirst) ...[
//             const SizedBox(height: 8),
//             Row(
//               children: [
//                 Expanded(
//                   child: _NumFieldInput(
//                     label: 'Carpenters',
//                     value: row.carpenters,
//                     onChanged: (v) => onUpdate(row.copyWith(carpenters: v)),
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 Expanded(
//                   child: _NumFieldInput(
//                     label: 'Days',
//                     value: row.days,
//                     onChanged: (v) => onUpdate(row.copyWith(days: v)),
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 Expanded(
//                   child: _NumFieldInput(
//                     label: 'Profit % Labour',
//                     value: row.profitOnLabour,
//                     onChanged: (v) => onUpdate(row.copyWith(profitOnLabour: v)),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//           const SizedBox(height: 8),
//           Row(
//             children: [
//               Expanded(
//                 child: _NumFieldInput(
//                   label: 'Profit % Material',
//                   value: row.profitOnMaterial,
//                   onChanged: (v) => onUpdate(row.copyWith(profitOnMaterial: v)),
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Expanded(
//                 flex: 2,
//                 child: _FieldInput(
//                   label: 'Remarks',
//                   value: row.remarks,
//                   onChanged: (v) => onUpdate(row.copyWith(remarks: v)),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ── Simple Items Table (Fittings / Glues / NBM) ─────
// class _SimpleItemsTable extends StatelessWidget {
//   final List<SimpleItemRow> rows;
//   final ValueChanged<List<SimpleItemRow>> onUpdate;

//   const _SimpleItemsTable({required this.rows, required this.onUpdate});

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         ...rows.asMap().entries.map((entry) {
//           final i = entry.key;
//           final row = entry.value;
//           return _SimpleRowCard(
//             row: row,
//             onUpdate: (updated) {
//               final list = [...rows];
//               list[i] = updated;
//               onUpdate(list);
//             },
//             onRemove: () {
//               final list = [...rows];
//               list.removeAt(i);
//               onUpdate(list);
//             },
//           );
//         }),
//         const SizedBox(height: 4),
//         Align(
//           alignment: Alignment.centerRight,
//           child: TextButton.icon(
//             onPressed: () => onUpdate([...rows, const SimpleItemRow()]),
//             icon: const Icon(Icons.add, size: 16, color: AppColors.accentBlue),
//             label: const Text(
//               'Add Item',
//               style: TextStyle(
//                 color: AppColors.accentBlue,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }

// class _SimpleRowCard extends StatelessWidget {
//   final SimpleItemRow row;
//   final ValueChanged<SimpleItemRow> onUpdate;
//   final VoidCallback onRemove;

//   const _SimpleRowCard({
//     required this.row,
//     required this.onUpdate,
//     required this.onRemove,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 8),
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: AppColors.bgCard,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: const Color(0xFFE2E8F0)),
//       ),
//       child: Column(
//         children: [
//           Row(
//             children: [
//               Expanded(
//                 child: _FieldInput(
//                   label: 'Item Name',
//                   value: row.itemName,
//                   onChanged: (v) => onUpdate(row.copyWith(itemName: v)),
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Text(
//                 '₹${row.rowTotal.toStringAsFixed(0)}',
//                 style: const TextStyle(
//                   fontWeight: FontWeight.w800,
//                   fontSize: 13,
//                   color: AppColors.textPrimary,
//                 ),
//               ),
//               const SizedBox(width: 8),
//               GestureDetector(
//                 onTap: onRemove,
//                 child: Container(
//                   padding: const EdgeInsets.all(6),
//                   decoration: BoxDecoration(
//                     color: Colors.red.shade50,
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: const Icon(Icons.close, color: Colors.red, size: 14),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 8),
//           Row(
//             children: [
//               Expanded(
//                 child: _FieldInput(
//                   label: 'Description',
//                   value: row.description,
//                   onChanged: (v) => onUpdate(row.copyWith(description: v)),
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Expanded(
//                 child: _FieldInput(
//                   label: 'Brand',
//                   value: row.brandName,
//                   onChanged: (v) => onUpdate(row.copyWith(brandName: v)),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 8),
//           Row(
//             children: [
//               Expanded(
//                 child: _NumFieldInput(
//                   label: 'Quantity',
//                   value: row.quantity,
//                   onChanged: (v) => onUpdate(row.copyWith(quantity: v)),
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Expanded(
//                 child: _NumFieldInput(
//                   label: 'Cost',
//                   value: row.cost,
//                   onChanged: (v) => onUpdate(row.copyWith(cost: v)),
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Expanded(
//                 child: _NumFieldInput(
//                   label: 'Profit %',
//                   value: row.profitOnMaterial,
//                   onChanged: (v) => onUpdate(row.copyWith(profitOnMaterial: v)),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ── Overlay Row (Profit + Fabrication + Total) ───────
// class _OverlayRow extends StatelessWidget {
//   final double profitValue;
//   final double? fabricationValue;
//   final String totalLabel;
//   final double total;
//   final NumberFormat rupee;
//   final ValueChanged<double> onProfitChanged;
//   final ValueChanged<double>? onFabricationChanged;

//   const _OverlayRow({
//     required this.profitValue,
//     required this.fabricationValue,
//     required this.totalLabel,
//     required this.total,
//     required this.rupee,
//     required this.onProfitChanged,
//     required this.onFabricationChanged,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.end,
//       children: [
//         if (fabricationValue != null && onFabricationChanged != null) ...[
//           _OverlayChip(
//             label: 'Fabrication Cost',
//             prefix: '₹',
//             value: fabricationValue!,
//             color: const Color(0xFFEA580C),
//             bgColor: const Color(0xFFFFF7ED),
//             onChanged: onFabricationChanged!,
//           ),
//           const SizedBox(width: 8),
//         ],
//         _OverlayChip(
//           label: 'Profit Overlay',
//           suffix: '%',
//           value: profitValue,
//           color: AppColors.accentBlue,
//           bgColor: AppColors.bgItem,
//           onChanged: onProfitChanged,
//         ),
//         const SizedBox(width: 12),
//         Text(
//           '$totalLabel: ${rupee.format(total)}',
//           style: const TextStyle(
//             fontWeight: FontWeight.w800,
//             fontSize: 14,
//             color: Color(0xFF16A34A),
//           ),
//         ),
//       ],
//     );
//   }
// }

// class _OverlayChip extends StatelessWidget {
//   final String label;
//   final String? prefix;
//   final String? suffix;
//   final double value;
//   final Color color;
//   final Color bgColor;
//   final ValueChanged<double> onChanged;

//   const _OverlayChip({
//     required this.label,
//     this.prefix,
//     this.suffix,
//     required this.value,
//     required this.color,
//     required this.bgColor,
//     required this.onChanged,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//       decoration: BoxDecoration(
//         color: bgColor,
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(color: color.withOpacity(0.2)),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Text(
//             label,
//             style: TextStyle(
//               fontSize: 10,
//               fontWeight: FontWeight.w700,
//               color: color,
//               letterSpacing: 0.3,
//             ),
//           ),
//           const SizedBox(width: 6),
//           if (prefix != null)
//             Text(prefix!, style: TextStyle(color: color, fontSize: 12)),
//           SizedBox(
//             width: 44,
//             child: TextFormField(
//               initialValue: value == 0 ? '' : value.toStringAsFixed(0),
//               keyboardType: TextInputType.number,
//               textAlign: TextAlign.right,
//               style: TextStyle(
//                 fontWeight: FontWeight.w800,
//                 color: color,
//                 fontSize: 13,
//               ),
//               decoration: const InputDecoration(
//                 isDense: true,
//                 border: InputBorder.none,
//                 contentPadding: EdgeInsets.zero,
//               ),
//               onChanged: (v) => onChanged(double.tryParse(v) ?? 0),
//             ),
//           ),
//           if (suffix != null)
//             Text(
//               suffix!,
//               style: TextStyle(
//                 color: color,
//                 fontSize: 12,
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//         ],
//       ),
//     );
//   }
// }

// // ── Shared small widgets ────────────────────────────

// class _SectionHeader extends StatelessWidget {
//   final String title;
//   final String total;

//   const _SectionHeader({required this.title, required this.total});

//   @override
//   Widget build(BuildContext context) => Padding(
//     padding: const EdgeInsets.only(bottom: 8),
//     child: Row(
//       children: [
//         Container(
//           width: 3,
//           height: 14,
//           decoration: BoxDecoration(
//             gradient: AppColors.gradient,
//             borderRadius: BorderRadius.circular(2),
//           ),
//         ),
//         const SizedBox(width: 8),
//         Text(
//           title,
//           style: const TextStyle(
//             fontWeight: FontWeight.w700,
//             fontSize: 13,
//             color: AppColors.textPrimary,
//           ),
//         ),
//         const Spacer(),
//         Text(
//           'Total: $total',
//           style: const TextStyle(
//             fontWeight: FontWeight.w700,
//             fontSize: 12,
//             color: AppColors.textSecond,
//           ),
//         ),
//       ],
//     ),
//   );
// }

// class _SubSectionLabel extends StatelessWidget {
//   final String label;
//   const _SubSectionLabel({required this.label});

//   @override
//   Widget build(BuildContext context) => Padding(
//     padding: const EdgeInsets.only(bottom: 4),
//     child: Text(
//       label,
//       style: const TextStyle(
//         fontSize: 10,
//         fontWeight: FontWeight.w700,
//         color: AppColors.textMuted,
//         letterSpacing: 0.5,
//       ),
//     ),
//   );
// }

// class _DimInput extends StatelessWidget {
//   final String label;
//   final double value;
//   final ValueChanged<double> onChanged;

//   const _DimInput({
//     required this.label,
//     required this.value,
//     required this.onChanged,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final colors = {
//       'H': (const Color(0xFFEFF6FF), const Color(0xFF3B82F6)),
//       'W': (const Color(0xFFF0FDF4), const Color(0xFF16A34A)),
//       'D': (const Color(0xFFF5F3FF), const Color(0xFF7C3AED)),
//     };
//     final (bg, fg) = colors[label] ?? (AppColors.bgItem, AppColors.accentBlue);

//     return Container(
//       width: 64,
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         color: bg,
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: fg.withOpacity(0.2)),
//       ),
//       child: Row(
//         children: [
//           Text(
//             label,
//             style: TextStyle(
//               fontSize: 10,
//               fontWeight: FontWeight.w800,
//               color: fg,
//             ),
//           ),
//           const SizedBox(width: 4),
//           Expanded(
//             child: TextFormField(
//               initialValue: value == 0 ? '' : value.toStringAsFixed(0),
//               keyboardType: TextInputType.number,
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontSize: 12,
//                 fontWeight: FontWeight.w700,
//                 color: fg,
//               ),
//               decoration: const InputDecoration(
//                 isDense: true,
//                 border: InputBorder.none,
//                 contentPadding: EdgeInsets.zero,
//                 hintText: '0',
//               ),
//               onChanged: (v) => onChanged(double.tryParse(v) ?? 0),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _FieldInput extends StatelessWidget {
//   final String label;
//   final String value;
//   final ValueChanged<String> onChanged;

//   const _FieldInput({
//     required this.label,
//     required this.value,
//     required this.onChanged,
//   });

//   @override
//   Widget build(BuildContext context) => Column(
//     crossAxisAlignment: CrossAxisAlignment.start,
//     children: [
//       Text(
//         label,
//         style: const TextStyle(
//           fontSize: 9,
//           fontWeight: FontWeight.w700,
//           color: AppColors.textMuted,
//           letterSpacing: 0.4,
//         ),
//       ),
//       const SizedBox(height: 3),
//       TextFormField(
//         initialValue: value,
//         style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
//         decoration: InputDecoration(
//           isDense: true,
//           contentPadding: const EdgeInsets.symmetric(
//             horizontal: 10,
//             vertical: 8,
//           ),
//           filled: true,
//           fillColor: Colors.white,
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(8),
//             borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
//           ),
//           enabledBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(8),
//             borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
//           ),
//           focusedBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(8),
//             borderSide: const BorderSide(
//               color: AppColors.accentBlue,
//               width: 1.5,
//             ),
//           ),
//         ),
//         onChanged: onChanged,
//       ),
//     ],
//   );
// }

// class _NumFieldInput extends StatelessWidget {
//   final String label;
//   final double value;
//   final ValueChanged<double> onChanged;

//   const _NumFieldInput({
//     required this.label,
//     required this.value,
//     required this.onChanged,
//   });

//   @override
//   Widget build(BuildContext context) => Column(
//     crossAxisAlignment: CrossAxisAlignment.start,
//     children: [
//       Text(
//         label,
//         style: const TextStyle(
//           fontSize: 9,
//           fontWeight: FontWeight.w700,
//           color: AppColors.textMuted,
//           letterSpacing: 0.4,
//         ),
//       ),
//       const SizedBox(height: 3),
//       TextFormField(
//         initialValue: value == 0 ? '' : value.toStringAsFixed(0),
//         keyboardType: const TextInputType.numberWithOptions(decimal: true),
//         style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
//         decoration: InputDecoration(
//           isDense: true,
//           contentPadding: const EdgeInsets.symmetric(
//             horizontal: 10,
//             vertical: 8,
//           ),
//           filled: true,
//           fillColor: Colors.white,
//           hintText: '0',
//           hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 12),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(8),
//             borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
//           ),
//           enabledBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(8),
//             borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
//           ),
//           focusedBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(8),
//             borderSide: const BorderSide(
//               color: AppColors.accentBlue,
//               width: 1.5,
//             ),
//           ),
//         ),
//         onChanged: (v) => onChanged(double.tryParse(v) ?? 0),
//       ),
//     ],
//   );
// }

// class _EditableText extends StatelessWidget {
//   final String value;
//   final TextStyle style;
//   final ValueChanged<String> onChanged;

//   const _EditableText({
//     required this.value,
//     required this.style,
//     required this.onChanged,
//   });

//   @override
//   Widget build(BuildContext context) => TextFormField(
//     initialValue: value,
//     style: style,
//     decoration: const InputDecoration(
//       isDense: true,
//       border: InputBorder.none,
//       contentPadding: EdgeInsets.zero,
//     ),
//     onChanged: onChanged,
//   );
// }

// class _SmallButton extends StatelessWidget {
//   final String label;
//   final IconData icon;
//   final Color color;
//   final VoidCallback onTap;

//   const _SmallButton({
//     required this.label,
//     required this.icon,
//     required this.color,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) => GestureDetector(
//     onTap: onTap,
//     child: Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(icon, size: 13, color: color),
//           const SizedBox(width: 4),
//           Text(
//             label,
//             style: TextStyle(
//               fontSize: 11,
//               color: color,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ],
//       ),
//     ),
//   );
// }
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/internalqoutemodels.dart';

/// Renders a single FurnitureBlock (modular product OR non-modular work)
class FurnitureBlockCard extends StatefulWidget {
  final FurnitureBlock furniture;
  final NumberFormat rupee;
  final ValueChanged<FurnitureBlock> onUpdate;
  final VoidCallback onDuplicate;
  final VoidCallback onRemove;

  const FurnitureBlockCard({
    super.key,
    required this.furniture,
    required this.rupee,
    required this.onUpdate,
    required this.onDuplicate,
    required this.onRemove,
  });

  @override
  State<FurnitureBlockCard> createState() => _FurnitureBlockCardState();
}

class _FurnitureBlockCardState extends State<FurnitureBlockCard> {
  bool _expanded = true;

  FurnitureBlock get _f => widget.furniture;

  @override
  Widget build(BuildContext context) {
    final isNonMod = _f.typeOfWork == 'non-modular';
    final typeLabel = isNonMod
        ? (_f.typeOfNonModularWork?.toUpperCase() ?? 'NON-MODULAR')
        : 'MODULAR';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.bgItem),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Header ─────────────────────────────────
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
              child: Row(
                children: [
                  // Type badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.bgItem,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      typeLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accentBlue,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Name (editable)
                  Expanded(
                    child: _EditableText(
                      value: _f.furnitureName,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                      onChanged: (v) =>
                          widget.onUpdate(_f.copyWith(furnitureName: v)),
                    ),
                  ),
                  const SizedBox(width: 6),
                  // Total
                  Flexible(
                    child: Text(
                      widget.rupee.format(_f.totals.furnitureTotal),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ),
          ),

          // ── Divider + Actions row ───────────────────
          if (_expanded) ...[
            Container(height: 1, color: AppColors.bgItem),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  // Dimensions (modular only)
                  if (!isNonMod) ...[
                    _DimInput(
                      label: 'H',
                      value: _f.height,
                      onChanged: (v) => widget.onUpdate(_f.copyWith(height: v)),
                    ),
                    _DimInput(
                      label: 'W',
                      value: _f.width,
                      onChanged: (v) => widget.onUpdate(_f.copyWith(width: v)),
                    ),
                    _DimInput(
                      label: 'D',
                      value: _f.depth,
                      onChanged: (v) => widget.onUpdate(_f.copyWith(depth: v)),
                    ),
                  ],
                  _SmallButton(
                    label: 'Duplicate',
                    icon: Icons.copy_outlined,
                    color: AppColors.accentBlue,
                    onTap: widget.onDuplicate,
                  ),
                  _SmallButton(
                    label: 'Remove',
                    icon: Icons.delete_outline,
                    color: Colors.red,
                    onTap: widget.onRemove,
                  ),
                ],
              ),
            ),

            // ── Body ─────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
              child: isNonMod
                  ? _NonModularSection(
                      furniture: _f,
                      rupee: widget.rupee,
                      onUpdate: widget.onUpdate,
                    )
                  : _ModularSection(
                      furniture: _f,
                      rupee: widget.rupee,
                      onUpdate: widget.onUpdate,
                    ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Modular Section ─────────────────────────────────
class _ModularSection extends StatelessWidget {
  final FurnitureBlock furniture;
  final NumberFormat rupee;
  final ValueChanged<FurnitureBlock> onUpdate;

  const _ModularSection({
    required this.furniture,
    required this.rupee,
    required this.onUpdate,
  });

  FurnitureBlock get _f => furniture;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Core materials
        _SectionHeader(
          title: 'Core Materials',
          total: rupee.format(_f.totals.core),
        ),
        _CoreMaterialsTable(
          rows: _f.coreMaterials,
          onUpdate: (rows) => onUpdate(_f.copyWith(coreMaterials: rows)),
        ),
        const SizedBox(height: 16),

        // Fittings
        _SectionHeader(
          title: 'Fittings & Accessories',
          total: rupee.format(_f.totals.fittings),
        ),
        _SimpleItemsTable(
          rows: _f.fittingsAndAccessories,
          onUpdate: (rows) =>
              onUpdate(_f.copyWith(fittingsAndAccessories: rows)),
        ),
        const SizedBox(height: 16),

        // Glues
        _SectionHeader(title: 'Glues', total: rupee.format(_f.totals.glues)),
        _SimpleItemsTable(
          rows: _f.glues,
          onUpdate: (rows) => onUpdate(_f.copyWith(glues: rows)),
        ),
        const SizedBox(height: 16),

        // Non-brand materials
        _SectionHeader(
          title: 'Non-Branded Materials',
          total: rupee.format(_f.totals.nbms),
        ),
        _SimpleItemsTable(
          rows: _f.nonBrandMaterials,
          onUpdate: (rows) => onUpdate(_f.copyWith(nonBrandMaterials: rows)),
        ),
        const SizedBox(height: 16),

        // Product profit overlay
        _OverlayRow(
          profitValue: _f.furnitureProfit,
          fabricationValue: _f.fabricationCost,
          totalLabel: 'Product Total',
          total: _f.totals.furnitureTotal,
          rupee: rupee,
          onProfitChanged: (v) => onUpdate(_f.copyWith(furnitureProfit: v)),
          onFabricationChanged: (v) =>
              onUpdate(_f.copyWith(fabricationCost: v)),
        ),
      ],
    );
  }
}

// ── Non-Modular Section (Civil/Electrical/Plumbing) ─
class _NonModularSection extends StatelessWidget {
  final FurnitureBlock furniture;
  final NumberFormat rupee;
  final ValueChanged<FurnitureBlock> onUpdate;

  const _NonModularSection({
    required this.furniture,
    required this.rupee,
    required this.onUpdate,
  });

  FurnitureBlock get _f => furniture;

  void _updateWork(int i, NonModularWorkRow updated) {
    final works = [..._f.works];
    works[i] = updated;
    onUpdate(_f.copyWith(works: works));
  }

  void _removeWork(int i) {
    final works = [..._f.works];
    works.removeAt(i);
    onUpdate(_f.copyWith(works: works));
  }

  void _addWork() {
    final works = [..._f.works, NonModularWorkRow(workName: '')];
    onUpdate(_f.copyWith(works: works));
  }

  @override
  Widget build(BuildContext context) {
    final label =
        '${_f.typeOfNonModularWork?.toUpperCase() ?? "NON-MODULAR"} WORKS';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Total: ${rupee.format(_f.totals.furnitureTotal)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // Work rows
        ..._f.works.asMap().entries.map((entry) {
          final i = entry.key;
          final row = entry.value;
          return _WorkRowCard(
            row: row,
            index: i,
            rupee: rupee,
            onUpdate: (updated) => _updateWork(i, updated),
            onRemove: () => _removeWork(i),
          );
        }),
        // Add row button
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: _addWork,
          icon: const Icon(Icons.add, size: 16, color: AppColors.accentBlue),
          label: const Text(
            'Add Row',
            style: TextStyle(
              fontFamily: 'Poppins',
              color: AppColors.accentBlue,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Profit overlay
        _OverlayRow(
          profitValue: _f.furnitureProfit,
          fabricationValue: null,
          totalLabel: 'Work Total',
          total: _f.totals.furnitureTotal,
          rupee: rupee,
          onProfitChanged: (v) => onUpdate(_f.copyWith(furnitureProfit: v)),
          onFabricationChanged: null,
        ),
      ],
    );
  }
}

class _WorkRowCard extends StatelessWidget {
  final NonModularWorkRow row;
  final int index;
  final NumberFormat rupee;
  final ValueChanged<NonModularWorkRow> onUpdate;
  final VoidCallback onRemove;

  const _WorkRowCard({
    required this.row,
    required this.index,
    required this.rupee,
    required this.onUpdate,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.bgItem),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Work name + amount + remove
          Row(
            children: [
              Expanded(
                child: _FieldInput(
                  label: 'Work Description',
                  value: row.workName,
                  onChanged: (v) => onUpdate(row.copyWith(workName: v)),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  rupee.format(row.totalAmount),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onRemove,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.close, color: Colors.red, size: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Sqft / Rate
          Row(
            children: [
              Expanded(
                child: _NumFieldInput(
                  label: 'Total Sqft',
                  value: row.totalSqft,
                  onChanged: (v) => onUpdate(row.copyWith(totalSqft: v)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _NumFieldInput(
                  label: 'Material Rate/Sqft',
                  value: row.sqftRate,
                  onChanged: (v) => onUpdate(row.copyWith(sqftRate: v)),
                ),
              ),
            ],
          ),
          // Only first row shows labour fields (merged display)
          if (index == 0) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _NumFieldInput(
                    label: 'No. Days',
                    value: row.noofDays,
                    onChanged: (v) => onUpdate(row.copyWith(noofDays: v)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _NumFieldInput(
                    label: 'No. Labours',
                    value: row.noofLabours,
                    onChanged: (v) => onUpdate(row.copyWith(noofLabours: v)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _NumFieldInput(
                    label: 'Labour Rate',
                    value: row.labourRate,
                    onChanged: (v) => onUpdate(row.copyWith(labourRate: v)),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ── Core Materials Table ────────────────────────────
class _CoreMaterialsTable extends StatelessWidget {
  final List<CoreMaterialRow> rows;
  final ValueChanged<List<CoreMaterialRow>> onUpdate;

  const _CoreMaterialsTable({required this.rows, required this.onUpdate});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ...rows.asMap().entries.map((entry) {
          final i = entry.key;
          final row = entry.value;
          return _CoreRowCard(
            row: row,
            isFirst: i == 0,
            onUpdate: (updated) {
              final list = [...rows];
              list[i] = updated;
              onUpdate(list);
            },
            onRemove: () {
              final list = [...rows];
              list.removeAt(i);
              onUpdate(list);
            },
          );
        }),
        const SizedBox(height: 6),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () => onUpdate([...rows, const CoreMaterialRow()]),
            icon: const Icon(Icons.add, size: 16, color: AppColors.accentBlue),
            label: const Text(
              'Add Core Material',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.accentBlue,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CoreRowCard extends StatelessWidget {
  final CoreMaterialRow row;
  final bool isFirst;
  final ValueChanged<CoreMaterialRow> onUpdate;
  final VoidCallback onRemove;

  const _CoreRowCard({
    required this.row,
    required this.isFirst,
    required this.onUpdate,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.bgItem),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Item name + total + remove
          Row(
            children: [
              Expanded(
                child: _FieldInput(
                  label: 'Item Name',
                  value: row.itemName,
                  onChanged: (v) => onUpdate(row.copyWith(itemName: v)),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  '₹${row.rowTotal.toStringAsFixed(0)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onRemove,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.close, color: Colors.red, size: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Plywood
          const _SubSectionLabel(label: 'Plywood'),
          Row(
            children: [
              Expanded(
                child: _NumFieldInput(
                  label: 'Thickness',
                  value: row.plywoodNos.thickness,
                  onChanged: (v) => onUpdate(
                    row.copyWith(
                      plywoodNos: row.plywoodNos.copyWith(thickness: v),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _NumFieldInput(
                  label: 'Qty',
                  value: row.plywoodNos.quantity,
                  onChanged: (v) => onUpdate(
                    row.copyWith(
                      plywoodNos: row.plywoodNos.copyWith(quantity: v),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Laminates side by side
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _SubSectionLabel(label: 'Outer Laminate'),
                    Row(
                      children: [
                        Expanded(
                          child: _NumFieldInput(
                            label: 'Thk',
                            value: row.outerLaminate.thickness,
                            onChanged: (v) => onUpdate(
                              row.copyWith(
                                outerLaminate: row.outerLaminate.copyWith(
                                  thickness: v,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _NumFieldInput(
                            label: 'Qty',
                            value: row.outerLaminate.quantity,
                            onChanged: (v) => onUpdate(
                              row.copyWith(
                                outerLaminate: row.outerLaminate.copyWith(
                                  quantity: v,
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
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _SubSectionLabel(label: 'Inner Laminate'),
                    Row(
                      children: [
                        Expanded(
                          child: _NumFieldInput(
                            label: 'Thk',
                            value: row.innerLaminate.thickness,
                            onChanged: (v) => onUpdate(
                              row.copyWith(
                                innerLaminate: row.innerLaminate.copyWith(
                                  thickness: v,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _NumFieldInput(
                            label: 'Qty',
                            value: row.innerLaminate.quantity,
                            onChanged: (v) => onUpdate(
                              row.copyWith(
                                innerLaminate: row.innerLaminate.copyWith(
                                  quantity: v,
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
          // Labour (first row only)
          if (isFirst) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _NumFieldInput(
                    label: 'Carpenters',
                    value: row.carpenters,
                    onChanged: (v) => onUpdate(row.copyWith(carpenters: v)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _NumFieldInput(
                    label: 'Days',
                    value: row.days,
                    onChanged: (v) => onUpdate(row.copyWith(days: v)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _NumFieldInput(
                    label: 'Profit % Labour',
                    value: row.profitOnLabour,
                    onChanged: (v) => onUpdate(row.copyWith(profitOnLabour: v)),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _NumFieldInput(
                  label: 'Profit % Material',
                  value: row.profitOnMaterial,
                  onChanged: (v) => onUpdate(row.copyWith(profitOnMaterial: v)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: _FieldInput(
                  label: 'Remarks',
                  value: row.remarks,
                  onChanged: (v) => onUpdate(row.copyWith(remarks: v)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Simple Items Table (Fittings / Glues / NBM) ─────
class _SimpleItemsTable extends StatelessWidget {
  final List<SimpleItemRow> rows;
  final ValueChanged<List<SimpleItemRow>> onUpdate;

  const _SimpleItemsTable({required this.rows, required this.onUpdate});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ...rows.asMap().entries.map((entry) {
          final i = entry.key;
          final row = entry.value;
          return _SimpleRowCard(
            row: row,
            onUpdate: (updated) {
              final list = [...rows];
              list[i] = updated;
              onUpdate(list);
            },
            onRemove: () {
              final list = [...rows];
              list.removeAt(i);
              onUpdate(list);
            },
          );
        }),
        const SizedBox(height: 4),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () => onUpdate([...rows, const SimpleItemRow()]),
            icon: const Icon(Icons.add, size: 16, color: AppColors.accentBlue),
            label: const Text(
              'Add Item',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.accentBlue,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SimpleRowCard extends StatelessWidget {
  final SimpleItemRow row;
  final ValueChanged<SimpleItemRow> onUpdate;
  final VoidCallback onRemove;

  const _SimpleRowCard({
    required this.row,
    required this.onUpdate,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.bgItem),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _FieldInput(
                  label: 'Item Name',
                  value: row.itemName,
                  onChanged: (v) => onUpdate(row.copyWith(itemName: v)),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  '₹${row.rowTotal.toStringAsFixed(0)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onRemove,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.close, color: Colors.red, size: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _FieldInput(
                  label: 'Description',
                  value: row.description,
                  onChanged: (v) => onUpdate(row.copyWith(description: v)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _FieldInput(
                  label: 'Brand',
                  value: row.brandName,
                  onChanged: (v) => onUpdate(row.copyWith(brandName: v)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _NumFieldInput(
                  label: 'Quantity',
                  value: row.quantity,
                  onChanged: (v) => onUpdate(row.copyWith(quantity: v)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _NumFieldInput(
                  label: 'Cost',
                  value: row.cost,
                  onChanged: (v) => onUpdate(row.copyWith(cost: v)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _NumFieldInput(
                  label: 'Profit %',
                  value: row.profitOnMaterial,
                  onChanged: (v) => onUpdate(row.copyWith(profitOnMaterial: v)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Overlay Row (Profit + Fabrication + Total) ───────
// Fixed: was a single unwrapped Row that overflowed on narrow screens.
// Now uses Wrap so chips and total flow onto a new line when needed.
class _OverlayRow extends StatelessWidget {
  final double profitValue;
  final double? fabricationValue;
  final String totalLabel;
  final double total;
  final NumberFormat rupee;
  final ValueChanged<double> onProfitChanged;
  final ValueChanged<double>? onFabricationChanged;

  const _OverlayRow({
    required this.profitValue,
    required this.fabricationValue,
    required this.totalLabel,
    required this.total,
    required this.rupee,
    required this.onProfitChanged,
    required this.onFabricationChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        if (fabricationValue != null && onFabricationChanged != null)
          _OverlayChip(
            label: 'Fabrication Cost',
            prefix: '₹',
            value: fabricationValue!,
            onChanged: onFabricationChanged!,
          ),
        _OverlayChip(
          label: 'Profit Overlay',
          suffix: '%',
          value: profitValue,
          onChanged: onProfitChanged,
        ),
        Text(
          '$totalLabel: ${rupee.format(total)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
            fontSize: 14,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _OverlayChip extends StatelessWidget {
  final String label;
  final String? prefix;
  final String? suffix;
  final double value;
  final ValueChanged<double> onChanged;

  const _OverlayChip({
    required this.label,
    this.prefix,
    this.suffix,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.accentBlue.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecond,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(width: 6),
          if (prefix != null)
            Text(
              prefix!,
              style: const TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textPrimary,
                fontSize: 12,
              ),
            ),
          SizedBox(
            width: 44,
            child: TextFormField(
              initialValue: value == 0 ? '' : value.toStringAsFixed(0),
              keyboardType: TextInputType.number,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                fontSize: 13,
              ),
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: (v) => onChanged(double.tryParse(v) ?? 0),
            ),
          ),
          if (suffix != null)
            Text(
              suffix!,
              style: const TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
        ],
      ),
    );
  }
}

// ── Shared small widgets ────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  final String total;

  const _SectionHeader({required this.title, required this.total});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        Container(
          width: 3,
          height: 14,
          decoration: BoxDecoration(
            color: AppColors.accentBlue,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'Total: $total',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
            fontSize: 12,
            color: AppColors.textSecond,
          ),
        ),
      ],
    ),
  );
}

class _SubSectionLabel extends StatelessWidget {
  final String label;
  const _SubSectionLabel({required this.label});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(
      label,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 10,
        fontWeight: FontWeight.w700,
        color: AppColors.textMuted,
        letterSpacing: 0.4,
      ),
    ),
  );
}

class _DimInput extends StatelessWidget {
  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  const _DimInput({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.accentBlue.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.accentBlue,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: TextFormField(
              initialValue: value == 0 ? '' : value.toStringAsFixed(0),
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: '0',
                hintStyle: TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.textMuted,
                ),
              ),
              onChanged: (v) => onChanged(double.tryParse(v) ?? 0),
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldInput extends StatelessWidget {
  final String label;
  final String value;
  final ValueChanged<String> onChanged;

  const _FieldInput({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 9,
          fontWeight: FontWeight.w600,
          color: AppColors.textMuted,
          letterSpacing: 0.3,
        ),
      ),
      const SizedBox(height: 3),
      TextFormField(
        initialValue: value,
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 12,
          color: AppColors.textPrimary,
        ),
        decoration: InputDecoration(
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 8,
          ),
          filled: true,
          fillColor: AppColors.bgSurface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.bgItem),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.bgItem),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(
              color: AppColors.accentBlue,
              width: 1.5,
            ),
          ),
        ),
        onChanged: onChanged,
      ),
    ],
  );
}

class _NumFieldInput extends StatelessWidget {
  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  const _NumFieldInput({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 9,
          fontWeight: FontWeight.w600,
          color: AppColors.textMuted,
          letterSpacing: 0.3,
        ),
      ),
      const SizedBox(height: 3),
      TextFormField(
        initialValue: value == 0 ? '' : value.toStringAsFixed(0),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 12,
          color: AppColors.textPrimary,
        ),
        decoration: InputDecoration(
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 8,
          ),
          filled: true,
          fillColor: AppColors.bgSurface,
          hintText: '0',
          hintStyle: const TextStyle(
            fontFamily: 'Poppins',
            color: AppColors.textMuted,
            fontSize: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.bgItem),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.bgItem),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(
              color: AppColors.accentBlue,
              width: 1.5,
            ),
          ),
        ),
        onChanged: (v) => onChanged(double.tryParse(v) ?? 0),
      ),
    ],
  );
}

class _EditableText extends StatelessWidget {
  final String value;
  final TextStyle style;
  final ValueChanged<String> onChanged;

  const _EditableText({
    required this.value,
    required this.style,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => TextFormField(
    initialValue: value,
    style: style,
    decoration: const InputDecoration(
      isDense: true,
      border: InputBorder.none,
      contentPadding: EdgeInsets.zero,
    ),
    onChanged: onChanged,
  );
}

class _SmallButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _SmallButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}
