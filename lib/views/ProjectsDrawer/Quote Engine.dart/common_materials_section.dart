// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/internalqoutemodels.dart';

// /// General/Common Site Materials section (Image 5 bottom)
// class CommonMaterialsSection extends StatelessWidget {
//   final List<SimpleItemRow> rows;
//   final double commonProfitOverride;
//   final NumberFormat rupee;
//   final ValueChanged<List<SimpleItemRow>> onRowsChanged;
//   final ValueChanged<double> onProfitOverrideChanged;

//   const CommonMaterialsSection({
//     super.key,
//     required this.rows,
//     required this.commonProfitOverride,
//     required this.rupee,
//     required this.onRowsChanged,
//     required this.onProfitOverrideChanged,
//   });

//   double get _total => rows.fold(0.0, (s, r) => s + r.rowTotal);

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: const Color(0xFFFED7AA)),
//         boxShadow: const [
//           BoxShadow(
//             color: Color(0x06000000),
//             blurRadius: 8,
//             offset: Offset(0, 2),
//           ),
//         ],
//       ),
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Header
//           Row(
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFFFFF7ED),
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: const Icon(
//                   Icons.inventory_2_outlined,
//                   color: Color(0xFFEA580C),
//                   size: 18,
//                 ),
//               ),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'General / Common Site Materials',
//                       style: TextStyle(
//                         fontWeight: FontWeight.w800,
//                         fontSize: 14,
//                         color: AppColors.textPrimary,
//                       ),
//                     ),
//                     Text(
//                       'Total: ${rupee.format(_total)}',
//                       style: const TextStyle(
//                         fontSize: 12,
//                         color: Color(0xFF16A34A),
//                         fontWeight: FontWeight.w700,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           // Profit override
//           Align(
//             alignment: Alignment.centerRight,
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//               decoration: BoxDecoration(
//                 color: const Color(0xFFFFF7ED),
//                 borderRadius: BorderRadius.circular(10),
//                 border: Border.all(color: const Color(0xFFFED7AA)),
//               ),
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   const Text(
//                     'Common Profit Overlay',
//                     style: TextStyle(
//                       fontSize: 10,
//                       fontWeight: FontWeight.w700,
//                       color: Color(0xFFEA580C),
//                       letterSpacing: 0.3,
//                     ),
//                   ),
//                   const SizedBox(width: 8),
//                   SizedBox(
//                     width: 40,
//                     child: TextFormField(
//                       initialValue: commonProfitOverride == 0
//                           ? ''
//                           : commonProfitOverride.toStringAsFixed(0),
//                       keyboardType: TextInputType.number,
//                       textAlign: TextAlign.right,
//                       style: const TextStyle(
//                         fontWeight: FontWeight.w800,
//                         color: Color(0xFFEA580C),
//                         fontSize: 13,
//                       ),
//                       decoration: const InputDecoration(
//                         isDense: true,
//                         border: InputBorder.none,
//                         contentPadding: EdgeInsets.zero,
//                         hintText: '0',
//                       ),
//                       onChanged: (v) =>
//                           onProfitOverrideChanged(double.tryParse(v) ?? 0),
//                     ),
//                   ),
//                   const Text(
//                     '%',
//                     style: TextStyle(
//                       color: Color(0xFFEA580C),
//                       fontWeight: FontWeight.w800,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           const SizedBox(height: 12),
//           // Rows
//           ...rows.asMap().entries.map((entry) {
//             final i = entry.key;
//             final row = entry.value;
//             return _CommonItemRow(
//               row: row,
//               onUpdate: (updated) {
//                 final list = [...rows];
//                 list[i] = updated;
//                 onRowsChanged(list);
//               },
//               onRemove: () {
//                 final list = [...rows];
//                 list.removeAt(i);
//                 onRowsChanged(list);
//               },
//             );
//           }),
//           const SizedBox(height: 8),
//           // Add button
//           Align(
//             alignment: Alignment.centerRight,
//             child: TextButton.icon(
//               onPressed: () => onRowsChanged([...rows, const SimpleItemRow()]),
//               icon: const Icon(Icons.add, size: 16, color: Color(0xFFEA580C)),
//               label: const Text(
//                 '+ Add Common Item',
//                 style: TextStyle(
//                   color: Color(0xFFEA580C),
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _CommonItemRow extends StatelessWidget {
//   final SimpleItemRow row;
//   final ValueChanged<SimpleItemRow> onUpdate;
//   final VoidCallback onRemove;

//   const _CommonItemRow({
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
//         color: const Color(0xFFFFFBF5),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: const Color(0xFFFED7AA).withOpacity(0.5)),
//       ),
//       child: Column(
//         children: [
//           // Name + total + remove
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
//                   color: Color(0xFF16A34A),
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

// // Re-used micro widgets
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
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/internalqoutemodels.dart';

/// General/Common Site Materials section (Image 5 bottom)
class CommonMaterialsSection extends StatelessWidget {
  final List<SimpleItemRow> rows;
  final double commonProfitOverride;
  final NumberFormat rupee;
  final ValueChanged<List<SimpleItemRow>> onRowsChanged;
  final ValueChanged<double> onProfitOverrideChanged;

  const CommonMaterialsSection({
    super.key,
    required this.rows,
    required this.commonProfitOverride,
    required this.rupee,
    required this.onRowsChanged,
    required this.onProfitOverrideChanged,
  });

  double get _total => rows.fold(0.0, (s, r) => s + r.rowTotal);

  @override
  Widget build(BuildContext context) {
    return Container(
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
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.bgItem,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.inventory_2_outlined,
                  color: AppColors.accentBlue,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'General / Common Site Materials',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Total: ${rupee.format(_total)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: AppColors.textSecond,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Profit override
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.bgItem,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.accentBlue.withOpacity(0.2),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Common Profit Overlay',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecond,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 40,
                    child: TextFormField(
                      initialValue: commonProfitOverride == 0
                          ? ''
                          : commonProfitOverride.toStringAsFixed(0),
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
                        hintText: '0',
                      ),
                      onChanged: (v) =>
                          onProfitOverrideChanged(double.tryParse(v) ?? 0),
                    ),
                  ),
                  const Text(
                    '%',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Rows
          ...rows.asMap().entries.map((entry) {
            final i = entry.key;
            final row = entry.value;
            return _CommonItemRow(
              row: row,
              onUpdate: (updated) {
                final list = [...rows];
                list[i] = updated;
                onRowsChanged(list);
              },
              onRemove: () {
                final list = [...rows];
                list.removeAt(i);
                onRowsChanged(list);
              },
            );
          }),
          const SizedBox(height: 8),
          // Add button
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => onRowsChanged([...rows, const SimpleItemRow()]),
              icon: const Icon(
                Icons.add,
                size: 16,
                color: AppColors.accentBlue,
              ),
              label: const Text(
                'Add Common Item',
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
      ),
    );
  }
}

class _CommonItemRow extends StatelessWidget {
  final SimpleItemRow row;
  final ValueChanged<SimpleItemRow> onUpdate;
  final VoidCallback onRemove;

  const _CommonItemRow({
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
          // Name + total + remove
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

// Re-used micro widgets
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
