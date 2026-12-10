// // // import 'dart:io';
// // // import 'package:flutter/material.dart';
// // // import 'package:image_picker/image_picker.dart';
// // // import 'package:vertical_living/theme/app_colors.dart';
// // // import 'package:vertical_living/utiils/responsive_helper.dart';
// // // import 'package:vertical_living/viewmodels/cutlist_model.dart';

// // // /// Renders one numbered "PRODUCT" block: name field, image pickers for the
// // // /// back/front laminate photos, and the item rows table
// // // /// (Dimensions & Area / Plywood Thickness / Face Type / Laminate Thickness /
// // // /// Laminate Brand / Laminate Name & Code), matching the web app's
// // // /// Cutlist – Site Entry screen.
// // // class CutlistProductCard extends StatefulWidget {
// // //   final int index;
// // //   final CutlistProduct product;
// // //   final VoidCallback onChanged;
// // //   final VoidCallback onRemoveProduct;

// // //   const CutlistProductCard({
// // //     super.key,
// // //     required this.index,
// // //     required this.product,
// // //     required this.onChanged,
// // //     required this.onRemoveProduct,
// // //   });

// // //   @override
// // //   State<CutlistProductCard> createState() => _CutlistProductCardState();
// // // }

// // // class _CutlistProductCardState extends State<CutlistProductCard> {
// // //   late TextEditingController _nameController;

// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     _nameController = TextEditingController(text: widget.product.productName);
// // //   }

// // //   @override
// // //   void didUpdateWidget(covariant CutlistProductCard oldWidget) {
// // //     super.didUpdateWidget(oldWidget);
// // //     if (oldWidget.product != widget.product) {
// // //       _nameController.text = widget.product.productName;
// // //     }
// // //   }

// // //   @override
// // //   void dispose() {
// // //     _nameController.dispose();
// // //     super.dispose();
// // //   }

// // //   Future<void> _pickImage({required bool isBack}) async {
// // //     final picker = ImagePicker();
// // //     final picked = await picker.pickImage(
// // //       source: ImageSource.gallery,
// // //       imageQuality: 85,
// // //     );
// // //     if (picked == null) return;
// // //     setState(() {
// // //       if (isBack) {
// // //         widget.product.backSideLaminateImageFile = File(picked.path);
// // //       } else {
// // //         widget.product.frontSideLaminateImageFile = File(picked.path);
// // //       }
// // //     });
// // //     widget.onChanged();
// // //   }

// // //   void _addItem() {
// // //     setState(() => widget.product.items.add(CutlistItem()));
// // //     widget.onChanged();
// // //   }

// // //   void _removeItem(int i) {
// // //     if (widget.product.items.length <= 1) return;
// // //     setState(() => widget.product.items.removeAt(i));
// // //     widget.onChanged();
// // //   }

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     final isMobile = ResponsiveHelper(context).isMobile;

// // //     return Container(
// // //       margin: const EdgeInsets.only(bottom: 16),
// // //       decoration: BoxDecoration(
// // //         color: Colors.white,
// // //         borderRadius: BorderRadius.circular(16),
// // //         border: Border(left: BorderSide(color: AppColors.accentBlue, width: 4)),
// // //         boxShadow: [
// // //           BoxShadow(
// // //             color: Colors.black.withOpacity(0.04),
// // //             blurRadius: 10,
// // //             offset: const Offset(0, 3),
// // //           ),
// // //         ],
// // //       ),
// // //       padding: const EdgeInsets.all(16),
// // //       child: Column(
// // //         crossAxisAlignment: CrossAxisAlignment.start,
// // //         children: [
// // //           _buildHeader(isMobile),
// // //           const SizedBox(height: 14),
// // //           isMobile ? _buildMobileItems() : _buildWideTable(),
// // //           const SizedBox(height: 8),
// // //           TextButton.icon(
// // //             onPressed: _addItem,
// // //             icon: const Icon(Icons.add, size: 16, color: AppColors.accentBlue),
// // //             label: const Text(
// // //               'ADD ITEM',
// // //               style: TextStyle(
// // //                 fontFamily: 'Poppins',
// // //                 fontSize: 12,
// // //                 fontWeight: FontWeight.w600,
// // //                 color: AppColors.accentBlue,
// // //               ),
// // //             ),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   Widget _buildHeader(bool isMobile) {
// // //     return Row(
// // //       crossAxisAlignment: CrossAxisAlignment.start,
// // //       children: [
// // //         Container(
// // //           width: 26,
// // //           height: 26,
// // //           alignment: Alignment.center,
// // //           decoration: BoxDecoration(
// // //             color: AppColors.accentBlue,
// // //             borderRadius: BorderRadius.circular(8),
// // //           ),
// // //           child: Text(
// // //             '${widget.index}',
// // //             style: const TextStyle(
// // //               fontFamily: 'Poppins',
// // //               color: Colors.white,
// // //               fontSize: 13,
// // //               fontWeight: FontWeight.w600,
// // //             ),
// // //           ),
// // //         ),
// // //         const SizedBox(width: 10),
// // //         const Padding(
// // //           padding: EdgeInsets.only(top: 4),
// // //           child: Text(
// // //             'PRODUCT:',
// // //             style: TextStyle(
// // //               fontFamily: 'Poppins',
// // //               fontSize: 12,
// // //               fontWeight: FontWeight.w600,
// // //               color: AppColors.textSecond,
// // //             ),
// // //           ),
// // //         ),
// // //         const SizedBox(width: 8),
// // //         Expanded(
// // //           child: TextField(
// // //             controller: _nameController,
// // //             style: const TextStyle(
// // //               fontFamily: 'Poppins',
// // //               fontSize: 14,
// // //               fontWeight: FontWeight.w600,
// // //               color: AppColors.textPrimary,
// // //             ),
// // //             decoration: const InputDecoration(
// // //               hintText: 'Enter Product Name',
// // //               hintStyle: TextStyle(
// // //                 fontFamily: 'Poppins',
// // //                 fontWeight: FontWeight.w400,
// // //                 color: AppColors.textMuted,
// // //               ),
// // //               isDense: true,
// // //               border: InputBorder.none,
// // //             ),
// // //             onChanged: (v) {
// // //               widget.product.productName = v;
// // //               widget.onChanged();
// // //             },
// // //           ),
// // //         ),
// // //         if (!isMobile) ...[
// // //           _imagePickerButton(
// // //             label: 'BACK SIDE LAMINATE IMAGE',
// // //             file: widget.product.backSideLaminateImageFile,
// // //             onTap: () => _pickImage(isBack: true),
// // //           ),
// // //           const SizedBox(width: 10),
// // //           _imagePickerButton(
// // //             label: 'FRONT SIDE LAMINATE IMAGE',
// // //             file: widget.product.frontSideLaminateImageFile,
// // //             onTap: () => _pickImage(isBack: false),
// // //           ),
// // //         ],
// // //         IconButton(
// // //           icon: const Icon(
// // //             Icons.delete_outline,
// // //             color: AppColors.textMuted,
// // //             size: 20,
// // //           ),
// // //           onPressed: widget.onRemoveProduct,
// // //         ),
// // //       ],
// // //     );
// // //   }

// // //   Widget _imagePickerButton({
// // //     required String label,
// // //     required File? file,
// // //     required VoidCallback onTap,
// // //   }) {
// // //     return Column(
// // //       crossAxisAlignment: CrossAxisAlignment.center,
// // //       children: [
// // //         Text(
// // //           label,
// // //           style: const TextStyle(
// // //             fontFamily: 'Poppins',
// // //             fontSize: 9,
// // //             color: AppColors.textMuted,
// // //             fontWeight: FontWeight.w600,
// // //           ),
// // //         ),
// // //         const SizedBox(height: 4),
// // //         InkWell(
// // //           onTap: onTap,
// // //           borderRadius: BorderRadius.circular(8),
// // //           child: Container(
// // //             width: 44,
// // //             height: 44,
// // //             decoration: BoxDecoration(
// // //               borderRadius: BorderRadius.circular(8),
// // //               border: Border.all(color: AppColors.borderColor.withOpacity(0.3)),
// // //               image: file != null
// // //                   ? DecorationImage(image: FileImage(file), fit: BoxFit.cover)
// // //                   : null,
// // //             ),
// // //             child: file == null
// // //                 ? const Icon(
// // //                     Icons.camera_alt_outlined,
// // //                     size: 18,
// // //                     color: AppColors.textMuted,
// // //                   )
// // //                 : null,
// // //           ),
// // //         ),
// // //       ],
// // //     );
// // //   }

// // //   double _computeAreaSqft(CutlistItem item) {
// // //     final h = item.height ?? 0;
// // //     final w = item.width ?? 0;
// // //     if (h <= 0 || w <= 0) return 0;
// // //     // mm -> ft conversion
// // //     final areaSqft = (h / 304.8) * (w / 304.8);
// // //     return item.areaUnit == 'Sq.mm' ? h * w : areaSqft;
// // //   }

// // //   void _recalcArea(CutlistItem item) {
// // //     item.area = _computeAreaSqft(item);
// // //   }

// // //   Widget _buildWideTable() {
// // //     return Column(
// // //       children: [
// // //         Container(
// // //           padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
// // //           decoration: BoxDecoration(
// // //             border: Border(
// // //               bottom: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
// // //             ),
// // //           ),
// // //           child: const Row(
// // //             children: [
// // //               SizedBox(
// // //                 width: 28,
// // //                 child: Text(
// // //                   'S No',
// // //                   style: TextStyle(
// // //                     fontFamily: 'Poppins',
// // //                     fontSize: 11,
// // //                     fontWeight: FontWeight.w600,
// // //                     color: AppColors.textSecond,
// // //                   ),
// // //                 ),
// // //               ),
// // //               Expanded(
// // //                 flex: 3,
// // //                 child: Text(
// // //                   'DIMENSIONS & AREA',
// // //                   style: TextStyle(
// // //                     fontFamily: 'Poppins',
// // //                     fontSize: 11,
// // //                     fontWeight: FontWeight.w600,
// // //                     color: AppColors.textPrimary,
// // //                   ),
// // //                 ),
// // //               ),
// // //               Expanded(
// // //                 flex: 2,
// // //                 child: Text(
// // //                   'Plywood Thickness',
// // //                   style: TextStyle(
// // //                     fontFamily: 'Poppins',
// // //                     fontSize: 11,
// // //                     fontWeight: FontWeight.w600,
// // //                     color: AppColors.textSecond,
// // //                   ),
// // //                 ),
// // //               ),
// // //               Expanded(
// // //                 flex: 2,
// // //                 child: Text(
// // //                   'Face Type',
// // //                   style: TextStyle(
// // //                     fontFamily: 'Poppins',
// // //                     fontSize: 11,
// // //                     fontWeight: FontWeight.w600,
// // //                     color: AppColors.textSecond,
// // //                   ),
// // //                 ),
// // //               ),
// // //               Expanded(
// // //                 flex: 2,
// // //                 child: Text(
// // //                   'Laminate Thickness',
// // //                   style: TextStyle(
// // //                     fontFamily: 'Poppins',
// // //                     fontSize: 11,
// // //                     fontWeight: FontWeight.w600,
// // //                     color: AppColors.textSecond,
// // //                   ),
// // //                 ),
// // //               ),
// // //               Expanded(
// // //                 flex: 3,
// // //                 child: Text(
// // //                   'Laminate Brand',
// // //                   style: TextStyle(
// // //                     fontFamily: 'Poppins',
// // //                     fontSize: 11,
// // //                     fontWeight: FontWeight.w600,
// // //                     color: AppColors.textSecond,
// // //                   ),
// // //                 ),
// // //               ),
// // //               Expanded(
// // //                 flex: 4,
// // //                 child: Text(
// // //                   'Laminate Name & Code',
// // //                   style: TextStyle(
// // //                     fontFamily: 'Poppins',
// // //                     fontSize: 11,
// // //                     fontWeight: FontWeight.w600,
// // //                     color: AppColors.textSecond,
// // //                   ),
// // //                 ),
// // //               ),
// // //               SizedBox(
// // //                 width: 36,
// // //                 child: Text(
// // //                   'Action',
// // //                   style: TextStyle(
// // //                     fontFamily: 'Poppins',
// // //                     fontSize: 11,
// // //                     fontWeight: FontWeight.w600,
// // //                     color: AppColors.textSecond,
// // //                   ),
// // //                 ),
// // //               ),
// // //             ],
// // //           ),
// // //         ),
// // //         ...List.generate(widget.product.items.length, (i) => _wideItemRow(i)),
// // //       ],
// // //     );
// // //   }

// // //   Widget _wideItemRow(int i) {
// // //     final item = widget.product.items[i];
// // //     return Container(
// // //       padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
// // //       decoration: BoxDecoration(
// // //         border: Border(
// // //           bottom: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
// // //         ),
// // //       ),
// // //       child: Row(
// // //         crossAxisAlignment: CrossAxisAlignment.start,
// // //         children: [
// // //           SizedBox(
// // //             width: 28,
// // //             child: Padding(
// // //               padding: const EdgeInsets.only(top: 10),
// // //               child: Text(
// // //                 '${i + 1}',
// // //                 style: const TextStyle(
// // //                   fontFamily: 'Poppins',
// // //                   fontSize: 13,
// // //                   color: AppColors.textSecond,
// // //                 ),
// // //               ),
// // //             ),
// // //           ),
// // //           Expanded(
// // //             flex: 3,
// // //             child: Column(
// // //               crossAxisAlignment: CrossAxisAlignment.start,
// // //               children: [
// // //                 Row(
// // //                   children: [
// // //                     Expanded(
// // //                       child: _numberField(
// // //                         hint: 'H',
// // //                         value: item.height,
// // //                         onChanged: (v) {
// // //                           item.height = v;
// // //                           _recalcArea(item);
// // //                           setState(() {});
// // //                           widget.onChanged();
// // //                         },
// // //                       ),
// // //                     ),
// // //                     const Padding(
// // //                       padding: EdgeInsets.symmetric(horizontal: 4),
// // //                       child: Text(
// // //                         'x',
// // //                         style: TextStyle(
// // //                           fontFamily: 'Poppins',
// // //                           color: AppColors.textMuted,
// // //                         ),
// // //                       ),
// // //                     ),
// // //                     Expanded(
// // //                       child: _numberField(
// // //                         hint: 'W',
// // //                         value: item.width,
// // //                         onChanged: (v) {
// // //                           item.width = v;
// // //                           _recalcArea(item);
// // //                           setState(() {});
// // //                           widget.onChanged();
// // //                         },
// // //                       ),
// // //                     ),
// // //                   ],
// // //                 ),
// // //                 const SizedBox(height: 6),
// // //                 _areaUnitDropdown(item),
// // //                 const SizedBox(height: 6),
// // //                 Container(
// // //                   width: double.infinity,
// // //                   padding: const EdgeInsets.symmetric(vertical: 8),
// // //                   alignment: Alignment.center,
// // //                   decoration: BoxDecoration(
// // //                     color: AppColors.bgItem,
// // //                     borderRadius: BorderRadius.circular(6),
// // //                   ),
// // //                   child: Text(
// // //                     '${item.area.toStringAsFixed(2)} ${item.areaUnit}',
// // //                     style: const TextStyle(
// // //                       fontFamily: 'Poppins',
// // //                       fontSize: 12,
// // //                       fontWeight: FontWeight.w600,
// // //                       color: AppColors.textPrimary,
// // //                     ),
// // //                   ),
// // //                 ),
// // //               ],
// // //             ),
// // //           ),
// // //           Expanded(
// // //             flex: 2,
// // //             child: Padding(
// // //               padding: const EdgeInsets.only(top: 2),
// // //               child: _numberField(
// // //                 hint: '-',
// // //                 value: item.plywoodThickness,
// // //                 onChanged: (v) {
// // //                   item.plywoodThickness = v;
// // //                   widget.onChanged();
// // //                 },
// // //               ),
// // //             ),
// // //           ),
// // //           Expanded(
// // //             flex: 2,
// // //             child: Column(
// // //               children: const [
// // //                 _FaceTypeChip(label: 'INNER'),
// // //                 SizedBox(height: 22),
// // //                 _FaceTypeChip(label: 'OUTER'),
// // //               ],
// // //             ),
// // //           ),
// // //           Expanded(
// // //             flex: 2,
// // //             child: Column(
// // //               children: [
// // //                 _numberField(
// // //                   hint: '0.5',
// // //                   value: item.laminateThicknessInner,
// // //                   onChanged: (v) {
// // //                     item.laminateThicknessInner = v;
// // //                     widget.onChanged();
// // //                   },
// // //                 ),
// // //                 const SizedBox(height: 8),
// // //                 _numberField(
// // //                   hint: '0.5',
// // //                   value: item.laminateThicknessOuter,
// // //                   onChanged: (v) {
// // //                     item.laminateThicknessOuter = v;
// // //                     widget.onChanged();
// // //                   },
// // //                 ),
// // //               ],
// // //             ),
// // //           ),
// // //           Expanded(
// // //             flex: 3,
// // //             child: Column(
// // //               children: [
// // //                 _textField(
// // //                   hint: 'Brand',
// // //                   value: item.laminateBrandInner,
// // //                   onChanged: (v) {
// // //                     item.laminateBrandInner = v;
// // //                     widget.onChanged();
// // //                   },
// // //                 ),
// // //                 const SizedBox(height: 8),
// // //                 _textField(
// // //                   hint: 'Brand',
// // //                   value: item.laminateBrandOuter,
// // //                   onChanged: (v) {
// // //                     item.laminateBrandOuter = v;
// // //                     widget.onChanged();
// // //                   },
// // //                 ),
// // //               ],
// // //             ),
// // //           ),
// // //           Expanded(
// // //             flex: 4,
// // //             child: Column(
// // //               children: [
// // //                 _textField(
// // //                   hint: 'Code and Name',
// // //                   value: item.laminateNameCodeInner,
// // //                   onChanged: (v) {
// // //                     item.laminateNameCodeInner = v;
// // //                     widget.onChanged();
// // //                   },
// // //                 ),
// // //                 const SizedBox(height: 8),
// // //                 _textField(
// // //                   hint: 'Code and Name',
// // //                   value: item.laminateNameCodeOuter,
// // //                   onChanged: (v) {
// // //                     item.laminateNameCodeOuter = v;
// // //                     widget.onChanged();
// // //                   },
// // //                 ),
// // //               ],
// // //             ),
// // //           ),
// // //           SizedBox(
// // //             width: 36,
// // //             child: Padding(
// // //               padding: const EdgeInsets.only(top: 4),
// // //               child: IconButton(
// // //                 icon: const Icon(
// // //                   Icons.delete_outline,
// // //                   size: 18,
// // //                   color: AppColors.textMuted,
// // //                 ),
// // //                 onPressed: () => _removeItem(i),
// // //               ),
// // //             ),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   Widget _buildMobileItems() {
// // //     return Column(
// // //       children: List.generate(widget.product.items.length, (i) {
// // //         final item = widget.product.items[i];
// // //         return Container(
// // //           margin: const EdgeInsets.only(bottom: 12),
// // //           padding: const EdgeInsets.all(10),
// // //           decoration: BoxDecoration(
// // //             color: AppColors.bgItem,
// // //             borderRadius: BorderRadius.circular(10),
// // //           ),
// // //           child: Column(
// // //             crossAxisAlignment: CrossAxisAlignment.start,
// // //             children: [
// // //               Row(
// // //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
// // //                 children: [
// // //                   Text(
// // //                     'Item ${i + 1}',
// // //                     style: const TextStyle(
// // //                       fontFamily: 'Poppins',
// // //                       fontSize: 12,
// // //                       fontWeight: FontWeight.w600,
// // //                       color: AppColors.textPrimary,
// // //                     ),
// // //                   ),
// // //                   IconButton(
// // //                     icon: const Icon(
// // //                       Icons.delete_outline,
// // //                       size: 18,
// // //                       color: AppColors.textMuted,
// // //                     ),
// // //                     onPressed: () => _removeItem(i),
// // //                     constraints: const BoxConstraints(),
// // //                     padding: EdgeInsets.zero,
// // //                   ),
// // //                 ],
// // //               ),
// // //               const SizedBox(height: 8),
// // //               Row(
// // //                 children: [
// // //                   Expanded(
// // //                     child: _numberField(
// // //                       hint: 'H (mm)',
// // //                       value: item.height,
// // //                       onChanged: (v) {
// // //                         item.height = v;
// // //                         _recalcArea(item);
// // //                         setState(() {});
// // //                         widget.onChanged();
// // //                       },
// // //                     ),
// // //                   ),
// // //                   const SizedBox(width: 8),
// // //                   Expanded(
// // //                     child: _numberField(
// // //                       hint: 'W (mm)',
// // //                       value: item.width,
// // //                       onChanged: (v) {
// // //                         item.width = v;
// // //                         _recalcArea(item);
// // //                         setState(() {});
// // //                         widget.onChanged();
// // //                       },
// // //                     ),
// // //                   ),
// // //                 ],
// // //               ),
// // //               const SizedBox(height: 8),
// // //               _areaUnitDropdown(item),
// // //               const SizedBox(height: 6),
// // //               Text(
// // //                 'Area: ${item.area.toStringAsFixed(2)} ${item.areaUnit}',
// // //                 style: const TextStyle(
// // //                   fontFamily: 'Poppins',
// // //                   fontSize: 12,
// // //                   fontWeight: FontWeight.w600,
// // //                   color: AppColors.textPrimary,
// // //                 ),
// // //               ),
// // //               const SizedBox(height: 8),
// // //               _numberField(
// // //                 hint: 'Plywood Thickness',
// // //                 value: item.plywoodThickness,
// // //                 onChanged: (v) {
// // //                   item.plywoodThickness = v;
// // //                   widget.onChanged();
// // //                 },
// // //               ),
// // //               const SizedBox(height: 10),
// // //               Divider(color: AppColors.borderColor.withOpacity(0.2)),
// // //               const Text(
// // //                 'INNER',
// // //                 style: TextStyle(
// // //                   fontFamily: 'Poppins',
// // //                   fontSize: 11,
// // //                   fontWeight: FontWeight.w600,
// // //                   color: AppColors.accentBlue,
// // //                 ),
// // //               ),
// // //               const SizedBox(height: 6),
// // //               Row(
// // //                 children: [
// // //                   Expanded(
// // //                     child: _numberField(
// // //                       hint: 'Thickness',
// // //                       value: item.laminateThicknessInner,
// // //                       onChanged: (v) {
// // //                         item.laminateThicknessInner = v;
// // //                         widget.onChanged();
// // //                       },
// // //                     ),
// // //                   ),
// // //                   const SizedBox(width: 8),
// // //                   Expanded(
// // //                     flex: 2,
// // //                     child: _textField(
// // //                       hint: 'Brand',
// // //                       value: item.laminateBrandInner,
// // //                       onChanged: (v) {
// // //                         item.laminateBrandInner = v;
// // //                         widget.onChanged();
// // //                       },
// // //                     ),
// // //                   ),
// // //                 ],
// // //               ),
// // //               const SizedBox(height: 8),
// // //               _textField(
// // //                 hint: 'Code and Name',
// // //                 value: item.laminateNameCodeInner,
// // //                 onChanged: (v) {
// // //                   item.laminateNameCodeInner = v;
// // //                   widget.onChanged();
// // //                 },
// // //               ),
// // //               const SizedBox(height: 10),
// // //               Divider(color: AppColors.borderColor.withOpacity(0.2)),
// // //               const Text(
// // //                 'OUTER',
// // //                 style: TextStyle(
// // //                   fontFamily: 'Poppins',
// // //                   fontSize: 11,
// // //                   fontWeight: FontWeight.w600,
// // //                   color: AppColors.accentBlue,
// // //                 ),
// // //               ),
// // //               const SizedBox(height: 6),
// // //               Row(
// // //                 children: [
// // //                   Expanded(
// // //                     child: _numberField(
// // //                       hint: 'Thickness',
// // //                       value: item.laminateThicknessOuter,
// // //                       onChanged: (v) {
// // //                         item.laminateThicknessOuter = v;
// // //                         widget.onChanged();
// // //                       },
// // //                     ),
// // //                   ),
// // //                   const SizedBox(width: 8),
// // //                   Expanded(
// // //                     flex: 2,
// // //                     child: _textField(
// // //                       hint: 'Brand',
// // //                       value: item.laminateBrandOuter,
// // //                       onChanged: (v) {
// // //                         item.laminateBrandOuter = v;
// // //                         widget.onChanged();
// // //                       },
// // //                     ),
// // //                   ),
// // //                 ],
// // //               ),
// // //               const SizedBox(height: 8),
// // //               _textField(
// // //                 hint: 'Code and Name',
// // //                 value: item.laminateNameCodeOuter,
// // //                 onChanged: (v) {
// // //                   item.laminateNameCodeOuter = v;
// // //                   widget.onChanged();
// // //                 },
// // //               ),
// // //             ],
// // //           ),
// // //         );
// // //       }),
// // //     );
// // //   }

// // //   Widget _areaUnitDropdown(CutlistItem item) {
// // //     return Container(
// // //       padding: const EdgeInsets.symmetric(horizontal: 8),
// // //       decoration: BoxDecoration(
// // //         color: AppColors.bgItem,
// // //         borderRadius: BorderRadius.circular(6),
// // //       ),
// // //       child: DropdownButtonHideUnderline(
// // //         child: DropdownButton<String>(
// // //           isExpanded: true,
// // //           value: item.areaUnit,
// // //           isDense: true,
// // //           style: const TextStyle(
// // //             fontFamily: 'Poppins',
// // //             fontSize: 12,
// // //             color: AppColors.textPrimary,
// // //           ),
// // //           items: const [
// // //             DropdownMenuItem(value: 'Sq.ft', child: Text('Area (Sq/ft)')),
// // //             DropdownMenuItem(value: 'Sq.mm', child: Text('Area (Sq/mm)')),
// // //           ],
// // //           onChanged: (v) {
// // //             if (v == null) return;
// // //             item.areaUnit = v;
// // //             _recalcArea(item);
// // //             setState(() {});
// // //             widget.onChanged();
// // //           },
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   Widget _numberField({
// // //     required String hint,
// // //     required double? value,
// // //     required ValueChanged<double?> onChanged,
// // //   }) {
// // //     return TextFormField(
// // //       initialValue: value == null || value == 0 ? '' : _trimZero(value),
// // //       keyboardType: const TextInputType.numberWithOptions(decimal: true),
// // //       style: const TextStyle(
// // //         fontFamily: 'Poppins',
// // //         fontSize: 13,
// // //         color: AppColors.textPrimary,
// // //       ),
// // //       decoration: InputDecoration(
// // //         hintText: hint,
// // //         hintStyle: const TextStyle(
// // //           fontFamily: 'Poppins',
// // //           fontSize: 13,
// // //           color: AppColors.textMuted,
// // //         ),
// // //         isDense: true,
// // //         filled: true,
// // //         fillColor: AppColors.bgItem,
// // //         contentPadding: const EdgeInsets.symmetric(
// // //           horizontal: 10,
// // //           vertical: 10,
// // //         ),
// // //         border: OutlineInputBorder(
// // //           borderRadius: BorderRadius.circular(6),
// // //           borderSide: BorderSide.none,
// // //         ),
// // //       ),
// // //       onChanged: (v) => onChanged(double.tryParse(v)),
// // //     );
// // //   }

// // //   Widget _textField({
// // //     required String hint,
// // //     required String? value,
// // //     required ValueChanged<String> onChanged,
// // //   }) {
// // //     return TextFormField(
// // //       initialValue: value,
// // //       style: const TextStyle(
// // //         fontFamily: 'Poppins',
// // //         fontSize: 13,
// // //         color: AppColors.textPrimary,
// // //       ),
// // //       decoration: InputDecoration(
// // //         hintText: hint,
// // //         hintStyle: const TextStyle(
// // //           fontFamily: 'Poppins',
// // //           fontSize: 13,
// // //           color: AppColors.textMuted,
// // //         ),
// // //         isDense: true,
// // //         filled: true,
// // //         fillColor: AppColors.bgItem,
// // //         contentPadding: const EdgeInsets.symmetric(
// // //           horizontal: 10,
// // //           vertical: 10,
// // //         ),
// // //         border: OutlineInputBorder(
// // //           borderRadius: BorderRadius.circular(6),
// // //           borderSide: BorderSide.none,
// // //         ),
// // //       ),
// // //       onChanged: onChanged,
// // //     );
// // //   }

// // //   String _trimZero(double v) =>
// // //       v == v.roundToDouble() ? v.toInt().toString() : v.toString();
// // // }

// // // class _FaceTypeChip extends StatelessWidget {
// // //   final String label;
// // //   const _FaceTypeChip({required this.label});

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return Container(
// // //       width: double.infinity,
// // //       padding: const EdgeInsets.symmetric(vertical: 8),
// // //       alignment: Alignment.center,
// // //       decoration: BoxDecoration(
// // //         color: AppColors.bgItem,
// // //         borderRadius: BorderRadius.circular(6),
// // //       ),
// // //       child: Text(
// // //         label,
// // //         style: const TextStyle(
// // //           fontFamily: 'Poppins',
// // //           fontSize: 11,
// // //           fontWeight: FontWeight.w700,
// // //           color: AppColors.textPrimary,
// // //         ),
// // //       ),
// // //     );
// // //   }
// // // }
// // import 'dart:io';
// // import 'package:flutter/material.dart';
// // import 'package:image_picker/image_picker.dart';
// // import 'package:vertical_living/theme/app_colors.dart';
// // import 'package:vertical_living/utiils/responsive_helper.dart';
// // import 'package:vertical_living/viewmodels/cutlist_model.dart';

// // /// Renders one numbered "PRODUCT" block: name field, image pickers for the
// // /// back/front laminate photos, and the item rows table
// // /// (Dimensions & Area / Plywood Thickness / Face Type / Laminate Thickness /
// // /// Laminate Brand / Laminate Name & Code), matching the web app's
// // /// Cutlist – Site Entry screen. Restyled to use the same blue-boxed,
// // /// clearly separated field language as CutlistSiteEntryScreen.
// // class CutlistProductCard extends StatefulWidget {
// //   final int index;
// //   final CutlistProduct product;
// //   final VoidCallback onChanged;
// //   final VoidCallback onRemoveProduct;

// //   const CutlistProductCard({
// //     super.key,
// //     required this.index,
// //     required this.product,
// //     required this.onChanged,
// //     required this.onRemoveProduct,
// //   });

// //   @override
// //   State<CutlistProductCard> createState() => _CutlistProductCardState();
// // }

// // class _CutlistProductCardState extends State<CutlistProductCard> {
// //   // ── Soft blue-tinted palette — matches CutlistSiteEntryScreen exactly (no grey) ────────────
// //   static const Color boxBg = Color(0xFFEFF3FF);
// //   static const Color boxBorder = Color(0xFFD6E2FF);

// //   late TextEditingController _nameController;

// //   @override
// //   void initState() {
// //     super.initState();
// //     _nameController = TextEditingController(text: widget.product.productName);
// //   }

// //   @override
// //   void didUpdateWidget(covariant CutlistProductCard oldWidget) {
// //     super.didUpdateWidget(oldWidget);
// //     if (oldWidget.product != widget.product) {
// //       _nameController.text = widget.product.productName;
// //     }
// //   }

// //   @override
// //   void dispose() {
// //     _nameController.dispose();
// //     super.dispose();
// //   }

// //   Future<void> _pickImage({required bool isBack}) async {
// //     final picker = ImagePicker();
// //     final picked = await picker.pickImage(
// //       source: ImageSource.gallery,
// //       imageQuality: 85,
// //     );
// //     if (picked == null) return;
// //     setState(() {
// //       if (isBack) {
// //         widget.product.backSideLaminateImageFile = File(picked.path);
// //       } else {
// //         widget.product.frontSideLaminateImageFile = File(picked.path);
// //       }
// //     });
// //     widget.onChanged();
// //   }

// //   void _addItem() {
// //     setState(() => widget.product.items.add(CutlistItem()));
// //     widget.onChanged();
// //   }

// //   void _removeItem(int i) {
// //     if (widget.product.items.length <= 1) return;
// //     setState(() => widget.product.items.removeAt(i));
// //     widget.onChanged();
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     final isMobile = ResponsiveHelper(context).isMobile;

// //     return Container(
// //       margin: const EdgeInsets.only(bottom: 16),
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(16),
// //         border: Border(left: BorderSide(color: AppColors.accentBlue, width: 4)),
// //         boxShadow: [
// //           BoxShadow(
// //             color: Colors.black.withOpacity(0.04),
// //             blurRadius: 10,
// //             offset: const Offset(0, 3),
// //           ),
// //         ],
// //       ),
// //       padding: const EdgeInsets.all(16),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           _buildHeader(isMobile),
// //           const SizedBox(height: 14),
// //           isMobile ? _buildMobileItems() : _buildWideTable(),
// //           const SizedBox(height: 8),
// //           TextButton.icon(
// //             onPressed: _addItem,
// //             icon: const Icon(Icons.add, size: 16, color: AppColors.accentBlue),
// //             label: const Text(
// //               'ADD ITEM',
// //               style: TextStyle(
// //                 fontFamily: 'Poppins',
// //                 fontSize: 12,
// //                 fontWeight: FontWeight.w600,
// //                 color: AppColors.accentBlue,
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildHeader(bool isMobile) {
// //     return Row(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         Container(
// //           width: 26,
// //           height: 26,
// //           alignment: Alignment.center,
// //           decoration: BoxDecoration(
// //             color: AppColors.accentBlue,
// //             borderRadius: BorderRadius.circular(8),
// //           ),
// //           child: Text(
// //             '${widget.index}',
// //             style: const TextStyle(
// //               fontFamily: 'Poppins',
// //               color: Colors.white,
// //               fontSize: 13,
// //               fontWeight: FontWeight.w600,
// //             ),
// //           ),
// //         ),
// //         const SizedBox(width: 10),
// //         const Padding(
// //           padding: EdgeInsets.only(top: 4),
// //           child: Text(
// //             'PRODUCT:',
// //             style: TextStyle(
// //               fontFamily: 'Poppins',
// //               fontSize: 12,
// //               fontWeight: FontWeight.w600,
// //               color: AppColors.textSecond,
// //             ),
// //           ),
// //         ),
// //         const SizedBox(width: 8),
// //         Expanded(
// //           child: TextField(
// //             controller: _nameController,
// //             style: const TextStyle(
// //               fontFamily: 'Poppins',
// //               fontSize: 14,
// //               fontWeight: FontWeight.w600,
// //               color: AppColors.textPrimary,
// //             ),
// //             decoration: const InputDecoration(
// //               hintText: 'Enter Product Name',
// //               hintStyle: TextStyle(
// //                 fontFamily: 'Poppins',
// //                 fontWeight: FontWeight.w400,
// //                 color: AppColors.textMuted,
// //               ),
// //               isDense: true,
// //               border: InputBorder.none,
// //             ),
// //             onChanged: (v) {
// //               widget.product.productName = v;
// //               widget.onChanged();
// //             },
// //           ),
// //         ),
// //         if (!isMobile) ...[
// //           _imagePickerButton(
// //             label: 'BACK SIDE LAMINATE IMAGE',
// //             file: widget.product.backSideLaminateImageFile,
// //             onTap: () => _pickImage(isBack: true),
// //           ),
// //           const SizedBox(width: 10),
// //           _imagePickerButton(
// //             label: 'FRONT SIDE LAMINATE IMAGE',
// //             file: widget.product.frontSideLaminateImageFile,
// //             onTap: () => _pickImage(isBack: false),
// //           ),
// //         ],
// //         IconButton(
// //           icon: const Icon(
// //             Icons.delete_outline,
// //             color: AppColors.textMuted,
// //             size: 20,
// //           ),
// //           onPressed: widget.onRemoveProduct,
// //         ),
// //       ],
// //     );
// //   }

// //   Widget _imagePickerButton({
// //     required String label,
// //     required File? file,
// //     required VoidCallback onTap,
// //   }) {
// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.center,
// //       children: [
// //         Text(
// //           label,
// //           style: const TextStyle(
// //             fontFamily: 'Poppins',
// //             fontSize: 9,
// //             color: AppColors.textMuted,
// //             fontWeight: FontWeight.w600,
// //           ),
// //         ),
// //         const SizedBox(height: 4),
// //         InkWell(
// //           onTap: onTap,
// //           borderRadius: BorderRadius.circular(8),
// //           child: Container(
// //             width: 44,
// //             height: 44,
// //             decoration: BoxDecoration(
// //               borderRadius: BorderRadius.circular(8),
// //               border: Border.all(color: boxBorder),
// //               color: boxBg,
// //               image: file != null
// //                   ? DecorationImage(image: FileImage(file), fit: BoxFit.cover)
// //                   : null,
// //             ),
// //             child: file == null
// //                 ? const Icon(
// //                     Icons.camera_alt_outlined,
// //                     size: 18,
// //                     color: AppColors.textMuted,
// //                   )
// //                 : null,
// //           ),
// //         ),
// //       ],
// //     );
// //   }

// //   double _computeAreaSqft(CutlistItem item) {
// //     final h = item.height ?? 0;
// //     final w = item.width ?? 0;
// //     if (h <= 0 || w <= 0) return 0;
// //     // mm -> ft conversion
// //     final areaSqft = (h / 304.8) * (w / 304.8);
// //     return item.areaUnit == 'Sq.mm' ? h * w : areaSqft;
// //   }

// //   void _recalcArea(CutlistItem item) {
// //     item.area = _computeAreaSqft(item);
// //   }

// //   // ── Item block — replaces the old dense table row with a clearly
// //   // boxed "Item N" card (blue-tinted background + border), matching the mobile
// //   // item cards so wide and narrow layouts look consistent. ────────────
// //   Widget _buildWideTable() {
// //     return Column(
// //       children: List.generate(
// //         widget.product.items.length,
// //         (i) => _itemBox(i, wide: true),
// //       ),
// //     );
// //   }

// //   Widget _buildMobileItems() {
// //     return Column(
// //       children: List.generate(
// //         widget.product.items.length,
// //         (i) => _itemBox(i, wide: false),
// //       ),
// //     );
// //   }

// //   Widget _itemBox(int i, {required bool wide}) {
// //     final item = widget.product.items[i];
// //     return Container(
// //       margin: const EdgeInsets.only(bottom: 12),
// //       padding: const EdgeInsets.all(14),
// //       decoration: BoxDecoration(
// //         color: boxBg,
// //         borderRadius: BorderRadius.circular(12),
// //         border: Border.all(color: boxBorder),
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Row(
// //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //             children: [
// //               Text(
// //                 'Item ${i + 1}',
// //                 style: const TextStyle(
// //                   fontFamily: 'Poppins',
// //                   fontSize: 13,
// //                   fontWeight: FontWeight.w700,
// //                   color: AppColors.textPrimary,
// //                 ),
// //               ),
// //               IconButton(
// //                 icon: const Icon(
// //                   Icons.delete_outline,
// //                   size: 18,
// //                   color: AppColors.textMuted,
// //                 ),
// //                 onPressed: () => _removeItem(i),
// //                 constraints: const BoxConstraints(),
// //                 padding: EdgeInsets.zero,
// //               ),
// //             ],
// //           ),
// //           const SizedBox(height: 10),
// //           Row(
// //             children: [
// //               Expanded(
// //                 child: _numberField(
// //                   hint: 'H (mm)',
// //                   value: item.height,
// //                   onChanged: (v) {
// //                     item.height = v;
// //                     _recalcArea(item);
// //                     setState(() {});
// //                     widget.onChanged();
// //                   },
// //                 ),
// //               ),
// //               const SizedBox(width: 8),
// //               Expanded(
// //                 child: _numberField(
// //                   hint: 'W (mm)',
// //                   value: item.width,
// //                   onChanged: (v) {
// //                     item.width = v;
// //                     _recalcArea(item);
// //                     setState(() {});
// //                     widget.onChanged();
// //                   },
// //                 ),
// //               ),
// //             ],
// //           ),
// //           const SizedBox(height: 8),
// //           _areaUnitDropdown(item),
// //           const SizedBox(height: 8),
// //           Container(
// //             width: double.infinity,
// //             padding: const EdgeInsets.symmetric(vertical: 10),
// //             alignment: Alignment.center,
// //             decoration: BoxDecoration(
// //               color: Colors.white,
// //               borderRadius: BorderRadius.circular(8),
// //               border: Border.all(color: boxBorder),
// //             ),
// //             child: Text(
// //               'Area: ${item.area.toStringAsFixed(2)} ${item.areaUnit}',
// //               style: const TextStyle(
// //                 fontFamily: 'Poppins',
// //                 fontSize: 12,
// //                 fontWeight: FontWeight.w700,
// //                 color: AppColors.textPrimary,
// //               ),
// //             ),
// //           ),
// //           const SizedBox(height: 8),
// //           _numberField(
// //             hint: 'Plywood Thickness',
// //             value: item.plywoodThickness,
// //             onChanged: (v) {
// //               item.plywoodThickness = v;
// //               widget.onChanged();
// //             },
// //           ),
// //           const SizedBox(height: 12),
// //           _faceSection(
// //             label: 'INNER',
// //             thickness: item.laminateThicknessInner,
// //             brand: item.laminateBrandInner,
// //             code: item.laminateNameCodeInner,
// //             onThicknessChanged: (v) {
// //               item.laminateThicknessInner = v;
// //               widget.onChanged();
// //             },
// //             onBrandChanged: (v) {
// //               item.laminateBrandInner = v;
// //               widget.onChanged();
// //             },
// //             onCodeChanged: (v) {
// //               item.laminateNameCodeInner = v;
// //               widget.onChanged();
// //             },
// //           ),
// //           const SizedBox(height: 12),
// //           _faceSection(
// //             label: 'OUTER',
// //             thickness: item.laminateThicknessOuter,
// //             brand: item.laminateBrandOuter,
// //             code: item.laminateNameCodeOuter,
// //             onThicknessChanged: (v) {
// //               item.laminateThicknessOuter = v;
// //               widget.onChanged();
// //             },
// //             onBrandChanged: (v) {
// //               item.laminateBrandOuter = v;
// //               widget.onChanged();
// //             },
// //             onCodeChanged: (v) {
// //               item.laminateNameCodeOuter = v;
// //               widget.onChanged();
// //             },
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _faceSection({
// //     required String label,
// //     required double? thickness,
// //     required String? brand,
// //     required String? code,
// //     required ValueChanged<double?> onThicknessChanged,
// //     required ValueChanged<String> onBrandChanged,
// //     required ValueChanged<String> onCodeChanged,
// //   }) {
// //     return Container(
// //       padding: const EdgeInsets.all(10),
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(8),
// //         border: Border.all(color: boxBorder),
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Text(
// //             label,
// //             style: const TextStyle(
// //               fontFamily: 'Poppins',
// //               fontSize: 11,
// //               fontWeight: FontWeight.w700,
// //               color: AppColors.accentBlue,
// //             ),
// //           ),
// //           const SizedBox(height: 8),
// //           Row(
// //             children: [
// //               Expanded(
// //                 child: _numberField(
// //                   hint: 'Thickness',
// //                   value: thickness,
// //                   onChanged: onThicknessChanged,
// //                 ),
// //               ),
// //               const SizedBox(width: 8),
// //               Expanded(
// //                 flex: 2,
// //                 child: _textField(
// //                   hint: 'Brand',
// //                   value: brand,
// //                   onChanged: onBrandChanged,
// //                 ),
// //               ),
// //             ],
// //           ),
// //           const SizedBox(height: 8),
// //           _textField(
// //             hint: 'Code and Name',
// //             value: code,
// //             onChanged: onCodeChanged,
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _areaUnitDropdown(CutlistItem item) {
// //     return Container(
// //       padding: const EdgeInsets.symmetric(horizontal: 8),
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(8),
// //         border: Border.all(color: boxBorder),
// //       ),
// //       child: DropdownButtonHideUnderline(
// //         child: DropdownButton<String>(
// //           isExpanded: true,
// //           value: item.areaUnit,
// //           isDense: true,
// //           style: const TextStyle(
// //             fontFamily: 'Poppins',
// //             fontSize: 12,
// //             color: AppColors.textPrimary,
// //           ),
// //           items: const [
// //             DropdownMenuItem(value: 'Sq.ft', child: Text('Area (Sq/ft)')),
// //             DropdownMenuItem(value: 'Sq.mm', child: Text('Area (Sq/mm)')),
// //           ],
// //           onChanged: (v) {
// //             if (v == null) return;
// //             item.areaUnit = v;
// //             _recalcArea(item);
// //             setState(() {});
// //             widget.onChanged();
// //           },
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _numberField({
// //     required String hint,
// //     required double? value,
// //     required ValueChanged<double?> onChanged,
// //   }) {
// //     return TextFormField(
// //       initialValue: value == null || value == 0 ? '' : _trimZero(value),
// //       keyboardType: const TextInputType.numberWithOptions(decimal: true),
// //       style: const TextStyle(
// //         fontFamily: 'Poppins',
// //         fontSize: 13,
// //         color: AppColors.textPrimary,
// //       ),
// //       decoration: InputDecoration(
// //         hintText: hint,
// //         hintStyle: const TextStyle(
// //           fontFamily: 'Poppins',
// //           fontSize: 13,
// //           color: AppColors.textMuted,
// //         ),
// //         isDense: true,
// //         filled: true,
// //         fillColor: Colors.white,
// //         contentPadding: const EdgeInsets.symmetric(
// //           horizontal: 10,
// //           vertical: 10,
// //         ),
// //         border: OutlineInputBorder(
// //           borderRadius: BorderRadius.circular(6),
// //           borderSide: BorderSide(color: boxBorder),
// //         ),
// //       ),
// //       onChanged: (v) => onChanged(double.tryParse(v)),
// //     );
// //   }

// //   Widget _textField({
// //     required String hint,
// //     required String? value,
// //     required ValueChanged<String> onChanged,
// //   }) {
// //     return TextFormField(
// //       initialValue: value,
// //       style: const TextStyle(
// //         fontFamily: 'Poppins',
// //         fontSize: 13,
// //         color: AppColors.textPrimary,
// //       ),
// //       decoration: InputDecoration(
// //         hintText: hint,
// //         hintStyle: const TextStyle(
// //           fontFamily: 'Poppins',
// //           fontSize: 13,
// //           color: AppColors.textMuted,
// //         ),
// //         isDense: true,
// //         filled: true,
// //         fillColor: Colors.white,
// //         contentPadding: const EdgeInsets.symmetric(
// //           horizontal: 10,
// //           vertical: 10,
// //         ),
// //         border: OutlineInputBorder(
// //           borderRadius: BorderRadius.circular(6),
// //           borderSide: BorderSide(color: boxBorder),
// //         ),
// //       ),
// //       onChanged: onChanged,
// //     );
// //   }

// //   String _trimZero(double v) =>
// //       v == v.roundToDouble() ? v.toInt().toString() : v.toString();
// // }
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/utiils/responsive_helper.dart';
// import 'package:vertical_living/viewmodels/cutlist_model.dart';

// /// Renders one numbered "PRODUCT" block: name field, image pickers for the
// /// back/front laminate photos, and the item rows table
// /// (Dimensions & Area / Plywood Thickness / Face Type / Laminate Thickness /
// /// Laminate Brand / Laminate Name & Code), matching the web app's
// /// Cutlist – Site Entry screen. Restyled to use the same blue-boxed,
// /// clearly separated field language as CutlistSiteEntryScreen — every
// /// shadow on this card is tinted with AppColors.accentBlue, never black.
// class CutlistProductCard extends StatefulWidget {
//   final int index;
//   final CutlistProduct product;
//   final VoidCallback onChanged;
//   final VoidCallback onRemoveProduct;

//   const CutlistProductCard({
//     super.key,
//     required this.index,
//     required this.product,
//     required this.onChanged,
//     required this.onRemoveProduct,
//   });

//   @override
//   State<CutlistProductCard> createState() => _CutlistProductCardState();
// }

// class _CutlistProductCardState extends State<CutlistProductCard> {
//   // ── Soft blue-tinted palette — matches CutlistSiteEntryScreen exactly (no grey/black) ────────────
//   static const Color boxBg = Color(0xFFEFF3FF);
//   static const Color boxBorder = Color(0xFFD6E2FF);

//   late TextEditingController _nameController;

//   @override
//   void initState() {
//     super.initState();
//     _nameController = TextEditingController(text: widget.product.productName);
//   }

//   @override
//   void didUpdateWidget(covariant CutlistProductCard oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     if (oldWidget.product != widget.product) {
//       _nameController.text = widget.product.productName;
//     }
//   }

//   @override
//   void dispose() {
//     _nameController.dispose();
//     super.dispose();
//   }

//   Future<void> _pickImage({required bool isBack}) async {
//     final picker = ImagePicker();
//     final picked = await picker.pickImage(
//       source: ImageSource.gallery,
//       imageQuality: 85,
//     );
//     if (picked == null) return;
//     setState(() {
//       if (isBack) {
//         widget.product.backSideLaminateImageFile = File(picked.path);
//       } else {
//         widget.product.frontSideLaminateImageFile = File(picked.path);
//       }
//     });
//     widget.onChanged();
//   }

//   void _addItem() {
//     setState(() => widget.product.items.add(CutlistItem()));
//     widget.onChanged();
//   }

//   void _removeItem(int i) {
//     if (widget.product.items.length <= 1) return;
//     setState(() => widget.product.items.removeAt(i));
//     widget.onChanged();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isMobile = ResponsiveHelper(context).isMobile;

//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         border: Border(left: BorderSide(color: AppColors.accentBlue, width: 4)),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.accentBlue.withOpacity(0.08),
//             blurRadius: 10,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildHeader(isMobile),
//           const SizedBox(height: 14),
//           isMobile ? _buildMobileItems() : _buildWideTable(),
//           const SizedBox(height: 8),
//           TextButton.icon(
//             onPressed: _addItem,
//             icon: const Icon(Icons.add, size: 16, color: AppColors.accentBlue),
//             label: const Text(
//               'ADD ITEM',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 12,
//                 fontWeight: FontWeight.w600,
//                 color: AppColors.accentBlue,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildHeader(bool isMobile) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Container(
//           width: 26,
//           height: 26,
//           alignment: Alignment.center,
//           decoration: BoxDecoration(
//             color: AppColors.accentBlue,
//             borderRadius: BorderRadius.circular(8),
//           ),
//           child: Text(
//             '${widget.index}',
//             style: const TextStyle(
//               fontFamily: 'Poppins',
//               color: Colors.white,
//               fontSize: 13,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ),
//         const SizedBox(width: 10),
//         const Padding(
//           padding: EdgeInsets.only(top: 4),
//           child: Text(
//             'PRODUCT:',
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: 12,
//               fontWeight: FontWeight.w600,
//               color: AppColors.textSecond,
//             ),
//           ),
//         ),
//         const SizedBox(width: 8),
//         Expanded(
//           child: TextField(
//             controller: _nameController,
//             style: const TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: 14,
//               fontWeight: FontWeight.w600,
//               color: AppColors.textPrimary,
//             ),
//             decoration: const InputDecoration(
//               hintText: 'Enter Product Name',
//               hintStyle: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontWeight: FontWeight.w400,
//                 color: AppColors.textMuted,
//               ),
//               isDense: true,
//               border: InputBorder.none,
//             ),
//             onChanged: (v) {
//               widget.product.productName = v;
//               widget.onChanged();
//             },
//           ),
//         ),
//         if (!isMobile) ...[
//           _imagePickerButton(
//             label: 'BACK SIDE LAMINATE IMAGE',
//             file: widget.product.backSideLaminateImageFile,
//             onTap: () => _pickImage(isBack: true),
//           ),
//           const SizedBox(width: 10),
//           _imagePickerButton(
//             label: 'FRONT SIDE LAMINATE IMAGE',
//             file: widget.product.frontSideLaminateImageFile,
//             onTap: () => _pickImage(isBack: false),
//           ),
//         ],
//         IconButton(
//           icon: const Icon(
//             Icons.delete_outline,
//             color: AppColors.textMuted,
//             size: 20,
//           ),
//           onPressed: widget.onRemoveProduct,
//         ),
//       ],
//     );
//   }

//   Widget _imagePickerButton({
//     required String label,
//     required File? file,
//     required VoidCallback onTap,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.center,
//       children: [
//         Text(
//           label,
//           style: const TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: 9,
//             color: AppColors.textMuted,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         const SizedBox(height: 4),
//         InkWell(
//           onTap: onTap,
//           borderRadius: BorderRadius.circular(8),
//           child: Container(
//             width: 44,
//             height: 44,
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(8),
//               border: Border.all(color: boxBorder),
//               color: boxBg,
//               image: file != null
//                   ? DecorationImage(image: FileImage(file), fit: BoxFit.cover)
//                   : null,
//             ),
//             child: file == null
//                 ? const Icon(
//                     Icons.camera_alt_outlined,
//                     size: 18,
//                     color: AppColors.textMuted,
//                   )
//                 : null,
//           ),
//         ),
//       ],
//     );
//   }

//   double _computeAreaSqft(CutlistItem item) {
//     final h = item.height ?? 0;
//     final w = item.width ?? 0;
//     if (h <= 0 || w <= 0) return 0;
//     // mm -> ft conversion
//     final areaSqft = (h / 304.8) * (w / 304.8);
//     return item.areaUnit == 'Sq.mm' ? h * w : areaSqft;
//   }

//   void _recalcArea(CutlistItem item) {
//     item.area = _computeAreaSqft(item);
//   }

//   // ── Item block — replaces the old dense table row with a clearly
//   // boxed "Item N" card (blue-tinted background + border), matching the mobile
//   // item cards so wide and narrow layouts look consistent. ────────────
//   Widget _buildWideTable() {
//     return Column(
//       children: List.generate(
//         widget.product.items.length,
//         (i) => _itemBox(i, wide: true),
//       ),
//     );
//   }

//   Widget _buildMobileItems() {
//     return Column(
//       children: List.generate(
//         widget.product.items.length,
//         (i) => _itemBox(i, wide: false),
//       ),
//     );
//   }

//   Widget _itemBox(int i, {required bool wide}) {
//     final item = widget.product.items[i];
//     return Container(
//       margin: const EdgeInsets.only(bottom: 12),
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         color: boxBg,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: boxBorder),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 'Item ${i + 1}',
//                 style: const TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 13,
//                   fontWeight: FontWeight.w700,
//                   color: AppColors.textPrimary,
//                 ),
//               ),
//               IconButton(
//                 icon: const Icon(
//                   Icons.delete_outline,
//                   size: 18,
//                   color: AppColors.textMuted,
//                 ),
//                 onPressed: () => _removeItem(i),
//                 constraints: const BoxConstraints(),
//                 padding: EdgeInsets.zero,
//               ),
//             ],
//           ),
//           const SizedBox(height: 10),
//           Row(
//             children: [
//               Expanded(
//                 child: _numberField(
//                   hint: 'H (mm)',
//                   value: item.height,
//                   onChanged: (v) {
//                     item.height = v;
//                     _recalcArea(item);
//                     setState(() {});
//                     widget.onChanged();
//                   },
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Expanded(
//                 child: _numberField(
//                   hint: 'W (mm)',
//                   value: item.width,
//                   onChanged: (v) {
//                     item.width = v;
//                     _recalcArea(item);
//                     setState(() {});
//                     widget.onChanged();
//                   },
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 8),
//           _areaUnitDropdown(item),
//           const SizedBox(height: 8),
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.symmetric(vertical: 10),
//             alignment: Alignment.center,
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(8),
//               border: Border.all(color: boxBorder),
//             ),
//             child: Text(
//               'Area: ${item.area.toStringAsFixed(2)} ${item.areaUnit}',
//               style: const TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 12,
//                 fontWeight: FontWeight.w700,
//                 color: AppColors.accentBlue,
//               ),
//             ),
//           ),
//           const SizedBox(height: 8),
//           _numberField(
//             hint: 'Plywood Thickness',
//             value: item.plywoodThickness,
//             onChanged: (v) {
//               item.plywoodThickness = v;
//               widget.onChanged();
//             },
//           ),
//           const SizedBox(height: 12),
//           _faceSection(
//             label: 'INNER',
//             thickness: item.laminateThicknessInner,
//             brand: item.laminateBrandInner,
//             code: item.laminateNameCodeInner,
//             onThicknessChanged: (v) {
//               item.laminateThicknessInner = v;
//               widget.onChanged();
//             },
//             onBrandChanged: (v) {
//               item.laminateBrandInner = v;
//               widget.onChanged();
//             },
//             onCodeChanged: (v) {
//               item.laminateNameCodeInner = v;
//               widget.onChanged();
//             },
//           ),
//           const SizedBox(height: 12),
//           _faceSection(
//             label: 'OUTER',
//             thickness: item.laminateThicknessOuter,
//             brand: item.laminateBrandOuter,
//             code: item.laminateNameCodeOuter,
//             onThicknessChanged: (v) {
//               item.laminateThicknessOuter = v;
//               widget.onChanged();
//             },
//             onBrandChanged: (v) {
//               item.laminateBrandOuter = v;
//               widget.onChanged();
//             },
//             onCodeChanged: (v) {
//               item.laminateNameCodeOuter = v;
//               widget.onChanged();
//             },
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _faceSection({
//     required String label,
//     required double? thickness,
//     required String? brand,
//     required String? code,
//     required ValueChanged<double?> onThicknessChanged,
//     required ValueChanged<String> onBrandChanged,
//     required ValueChanged<String> onCodeChanged,
//   }) {
//     return Container(
//       padding: const EdgeInsets.all(10),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: boxBorder),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             label,
//             style: const TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: 11,
//               fontWeight: FontWeight.w700,
//               color: AppColors.accentBlue,
//             ),
//           ),
//           const SizedBox(height: 8),
//           Row(
//             children: [
//               Expanded(
//                 child: _numberField(
//                   hint: 'Thickness',
//                   value: thickness,
//                   onChanged: onThicknessChanged,
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Expanded(
//                 flex: 2,
//                 child: _textField(
//                   hint: 'Brand',
//                   value: brand,
//                   onChanged: onBrandChanged,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 8),
//           _textField(
//             hint: 'Code and Name',
//             value: code,
//             onChanged: onCodeChanged,
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _areaUnitDropdown(CutlistItem item) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: boxBorder),
//       ),
//       child: DropdownButtonHideUnderline(
//         child: DropdownButton<String>(
//           isExpanded: true,
//           value: item.areaUnit,
//           isDense: true,
//           style: const TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: 12,
//             color: AppColors.textPrimary,
//           ),
//           icon: const Icon(
//             Icons.keyboard_arrow_down_rounded,
//             color: AppColors.accentBlue,
//           ),
//           items: const [
//             DropdownMenuItem(value: 'Sq.ft', child: Text('Area (Sq/ft)')),
//             DropdownMenuItem(value: 'Sq.mm', child: Text('Area (Sq/mm)')),
//           ],
//           onChanged: (v) {
//             if (v == null) return;
//             item.areaUnit = v;
//             _recalcArea(item);
//             setState(() {});
//             widget.onChanged();
//           },
//         ),
//       ),
//     );
//   }

//   Widget _numberField({
//     required String hint,
//     required double? value,
//     required ValueChanged<double?> onChanged,
//   }) {
//     return TextFormField(
//       initialValue: value == null || value == 0 ? '' : _trimZero(value),
//       keyboardType: const TextInputType.numberWithOptions(decimal: true),
//       style: const TextStyle(
//         fontFamily: 'Poppins',
//         fontSize: 13,
//         color: AppColors.accentBlue,
//         fontWeight: FontWeight.w600,
//       ),
//       decoration: InputDecoration(
//         hintText: hint,
//         hintStyle: const TextStyle(
//           fontFamily: 'Poppins',
//           fontSize: 13,
//           color: AppColors.textMuted,
//         ),
//         isDense: true,
//         filled: true,
//         fillColor: Colors.white,
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 10,
//           vertical: 10,
//         ),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(6),
//           borderSide: BorderSide(color: boxBorder),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(6),
//           borderSide: const BorderSide(color: AppColors.accentBlue),
//         ),
//       ),
//       onChanged: (v) => onChanged(double.tryParse(v)),
//     );
//   }

//   Widget _textField({
//     required String hint,
//     required String? value,
//     required ValueChanged<String> onChanged,
//   }) {
//     return TextFormField(
//       initialValue: value,
//       style: const TextStyle(
//         fontFamily: 'Poppins',
//         fontSize: 13,
//         color: AppColors.textPrimary,
//       ),
//       decoration: InputDecoration(
//         hintText: hint,
//         hintStyle: const TextStyle(
//           fontFamily: 'Poppins',
//           fontSize: 13,
//           color: AppColors.textMuted,
//         ),
//         isDense: true,
//         filled: true,
//         fillColor: Colors.white,
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 10,
//           vertical: 10,
//         ),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(6),
//           borderSide: BorderSide(color: boxBorder),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(6),
//           borderSide: const BorderSide(color: AppColors.accentBlue),
//         ),
//       ),
//       onChanged: onChanged,
//     );
//   }

//   String _trimZero(double v) =>
//       v == v.roundToDouble() ? v.toInt().toString() : v.toString();
// }
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utiils/responsive_helper.dart';
import 'package:vertical_living/viewmodels/cutlist_model.dart';

/// Renders one numbered "PRODUCT" block: name field, image pickers for the
/// back/front laminate photos, and the item rows table
/// (Dimensions & Area / Plywood Thickness / Face Type / Laminate Thickness /
/// Laminate Brand / Laminate Name & Code), matching the web app's
/// Cutlist – Site Entry screen. Restyled to use the same blue-boxed,
/// clearly separated field language as CutlistSiteEntryScreen — every
/// shadow on this card is tinted with AppColors.accentBlue, never black.
class CutlistProductCard extends StatefulWidget {
  final int index;
  final CutlistProduct product;
  final VoidCallback onChanged;
  final VoidCallback onRemoveProduct;

  const CutlistProductCard({
    super.key,
    required this.index,
    required this.product,
    required this.onChanged,
    required this.onRemoveProduct,
  });

  @override
  State<CutlistProductCard> createState() => _CutlistProductCardState();
}

class _CutlistProductCardState extends State<CutlistProductCard> {
  // ── Soft blue-tinted palette — matches CutlistSiteEntryScreen exactly (no grey/black) ────────────
  static const Color boxBg = Color(0xFFEFF3FF);
  static const Color boxBorder = Color(0xFFD6E2FF);

  late TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product.productName);
  }

  @override
  void didUpdateWidget(covariant CutlistProductCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.product != widget.product) {
      _nameController.text = widget.product.productName;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickImage({required bool isBack}) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked == null) return;
    setState(() {
      if (isBack) {
        widget.product.backSideLaminateImageFile = File(picked.path);
      } else {
        widget.product.frontSideLaminateImageFile = File(picked.path);
      }
    });
    widget.onChanged();
  }

  void _addItem() {
    setState(() => widget.product.items.add(CutlistItem()));
    widget.onChanged();
  }

  void _removeItem(int i) {
    if (widget.product.items.length <= 1) return;
    setState(() => widget.product.items.removeAt(i));
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveHelper(context).isMobile;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border(left: BorderSide(color: AppColors.accentBlue, width: 4)),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentBlue.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(isMobile),
          const SizedBox(height: 14),
          isMobile ? _buildMobileItems() : _buildWideTable(),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: _addItem,
            icon: const Icon(Icons.add, size: 16, color: AppColors.accentBlue),
            label: const Text(
              'ADD ITEM',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.accentBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isMobile) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.accentBlue,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '${widget.index}',
            style: const TextStyle(
              fontFamily: 'Poppins',
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 10),
        const Padding(
          padding: EdgeInsets.only(top: 4),
          child: Text(
            'PRODUCT:',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecond,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TextField(
            controller: _nameController,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            decoration: const InputDecoration(
              hintText: 'Enter Product Name',
              hintStyle: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w400,
                color: AppColors.textMuted,
              ),
              isDense: true,
              border: InputBorder.none,
            ),
            onChanged: (v) {
              widget.product.productName = v;
              widget.onChanged();
            },
          ),
        ),
        if (!isMobile) ...[
          _imagePickerButton(
            label: 'BACK SIDE LAMINATE IMAGE',
            file: widget.product.backSideLaminateImageFile,
            onTap: () => _pickImage(isBack: true),
          ),
          const SizedBox(width: 10),
          _imagePickerButton(
            label: 'FRONT SIDE LAMINATE IMAGE',
            file: widget.product.frontSideLaminateImageFile,
            onTap: () => _pickImage(isBack: false),
          ),
        ],
        IconButton(
          icon: const Icon(
            Icons.delete_outline,
            color: AppColors.textMuted,
            size: 20,
          ),
          onPressed: widget.onRemoveProduct,
        ),
      ],
    );
  }

  Widget _imagePickerButton({
    required String label,
    required File? file,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 9,
            color: AppColors.textMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: boxBorder),
              color: boxBg,
              image: file != null
                  ? DecorationImage(image: FileImage(file), fit: BoxFit.cover)
                  : null,
            ),
            child: file == null
                ? const Icon(
                    Icons.camera_alt_outlined,
                    size: 18,
                    color: AppColors.textMuted,
                  )
                : null,
          ),
        ),
      ],
    );
  }

  double _computeAreaSqft(CutlistItem item) {
    final h = item.height ?? 0;
    final w = item.width ?? 0;
    if (h <= 0 || w <= 0) return 0;
    // mm -> ft conversion
    final areaSqft = (h / 304.8) * (w / 304.8);
    return item.areaUnit == 'Sq.mm' ? h * w : areaSqft;
  }

  void _recalcArea(CutlistItem item) {
    item.area = _computeAreaSqft(item);
  }

  // ── Item block — replaces the old dense table row with a clearly
  // boxed "Item N" card (blue-tinted background + border), matching the mobile
  // item cards so wide and narrow layouts look consistent. ────────────
  Widget _buildWideTable() {
    return Column(
      children: List.generate(
        widget.product.items.length,
        (i) => _itemBox(i, wide: true),
      ),
    );
  }

  Widget _buildMobileItems() {
    return Column(
      children: List.generate(
        widget.product.items.length,
        (i) => _itemBox(i, wide: false),
      ),
    );
  }

  Widget _itemBox(int i, {required bool wide}) {
    final item = widget.product.items[i];
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: boxBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: boxBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Item ${i + 1}',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.delete_outline,
                  size: 18,
                  color: AppColors.textMuted,
                ),
                onPressed: () => _removeItem(i),
                constraints: const BoxConstraints(),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _numberField(
                  hint: 'H (mm)',
                  value: item.height,
                  onChanged: (v) {
                    item.height = v;
                    _recalcArea(item);
                    setState(() {});
                    widget.onChanged();
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _numberField(
                  hint: 'W (mm)',
                  value: item.width,
                  onChanged: (v) {
                    item.width = v;
                    _recalcArea(item);
                    setState(() {});
                    widget.onChanged();
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _areaUnitDropdown(item),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: boxBorder),
            ),
            child: Text(
              'Area: ${item.area.toStringAsFixed(2)} ${item.areaUnit}',
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.accentBlue,
              ),
            ),
          ),
          const SizedBox(height: 8),
          _numberField(
            hint: 'Plywood Thickness',
            value: item.plywoodThickness,
            onChanged: (v) {
              item.plywoodThickness = v;
              widget.onChanged();
            },
          ),
          const SizedBox(height: 12),
          _faceSection(
            label: 'INNER',
            thickness: item.laminateThicknessInner,
            brand: item.laminateBrandInner,
            code: item.laminateNameCodeInner,
            onThicknessChanged: (v) {
              item.laminateThicknessInner = v;
              widget.onChanged();
            },
            onBrandChanged: (v) {
              item.laminateBrandInner = v;
              widget.onChanged();
            },
            onCodeChanged: (v) {
              item.laminateNameCodeInner = v;
              widget.onChanged();
            },
          ),
          const SizedBox(height: 12),
          _faceSection(
            label: 'OUTER',
            thickness: item.laminateThicknessOuter,
            brand: item.laminateBrandOuter,
            code: item.laminateNameCodeOuter,
            onThicknessChanged: (v) {
              item.laminateThicknessOuter = v;
              widget.onChanged();
            },
            onBrandChanged: (v) {
              item.laminateBrandOuter = v;
              widget.onChanged();
            },
            onCodeChanged: (v) {
              item.laminateNameCodeOuter = v;
              widget.onChanged();
            },
          ),
        ],
      ),
    );
  }

  Widget _faceSection({
    required String label,
    required double? thickness,
    required String? brand,
    required String? code,
    required ValueChanged<double?> onThicknessChanged,
    required ValueChanged<String> onBrandChanged,
    required ValueChanged<String> onCodeChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: boxBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.accentBlue,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _numberField(
                  hint: 'Thickness',
                  value: thickness,
                  onChanged: onThicknessChanged,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: _textField(
                  hint: 'Brand',
                  value: brand,
                  onChanged: onBrandChanged,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _textField(
            hint: 'Code and Name',
            value: code,
            onChanged: onCodeChanged,
          ),
        ],
      ),
    );
  }

  Widget _areaUnitDropdown(CutlistItem item) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: boxBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: item.areaUnit,
          isDense: true,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            color: AppColors.textPrimary,
          ),
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.accentBlue,
          ),
          items: const [
            DropdownMenuItem(value: 'Sq.ft', child: Text('Area (Sq/ft)')),
            DropdownMenuItem(value: 'Sq.mm', child: Text('Area (Sq/mm)')),
          ],
          onChanged: (v) {
            if (v == null) return;
            item.areaUnit = v;
            _recalcArea(item);
            setState(() {});
            widget.onChanged();
          },
        ),
      ),
    );
  }

  Widget _numberField({
    required String hint,
    required double? value,
    required ValueChanged<double?> onChanged,
  }) {
    return TextFormField(
      initialValue: value == null || value == 0 ? '' : _trimZero(value),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 13,
        color: AppColors.accentBlue,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 13,
          color: AppColors.textMuted,
        ),
        isDense: true,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: boxBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: boxBorder),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: boxBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: AppColors.accentBlue),
        ),
      ),
      onChanged: (v) => onChanged(double.tryParse(v)),
    );
  }

  Widget _textField({
    required String hint,
    required String? value,
    required ValueChanged<String> onChanged,
  }) {
    return TextFormField(
      initialValue: value,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 13,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 13,
          color: AppColors.textMuted,
        ),
        isDense: true,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: boxBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: boxBorder),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: boxBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: AppColors.accentBlue),
        ),
      ),
      onChanged: onChanged,
    );
  }

  String _trimZero(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();
}
