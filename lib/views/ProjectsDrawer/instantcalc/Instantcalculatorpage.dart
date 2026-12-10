// import 'package:flutter/material.dart';
// import 'package:vertical_living/services/instantcostcalculatorservice.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/utiils/responsive_helper.dart';
// import 'package:vertical_living/viewmodels/instant_cost_calculatormodel.dart';
// import 'package:vertical_living/views/ProjectsDrawer/instantcalc/instantcategorypage.dart';

// class InstantCostCalculatorPage extends StatefulWidget {
//   final String organizationId;
//   final String? categoryId;
//   final String? categoryName;
//   final String? dimensionKey;

//   const InstantCostCalculatorPage({
//     super.key,
//     required this.organizationId,
//     this.categoryId,
//     this.categoryName,
//     this.dimensionKey,
//   });

//   bool get isProductScoped => categoryId != null && dimensionKey != null;

//   @override
//   State<InstantCostCalculatorPage> createState() =>
//       _InstantCostCalculatorPageState();
// }

// class _InstantCostCalculatorPageState extends State<InstantCostCalculatorPage> {
//   static const Color boxBg = Color(0xFFEFF3FF);
//   static const Color boxBorder = Color(0xFFD6E2FF);

//   bool _loading = true;
//   bool _saving = false;
//   late InstantCostCalculatorConfig _config;

//   final List<String> _finishTypes = const [
//     'Laminate Finish',
//     'PU Finish',
//     'DUCO Finish',
//     'Varnish Finish',
//     'Paint Finish',
//   ];

//   static const List<double> _thicknessOptions = [4, 6, 8, 12, 16, 18, 19, 25];

//   @override
//   void initState() {
//     super.initState();
//     _config = InstantCostCalculatorConfig.empty(widget.organizationId);
//     if (widget.isProductScoped) {
//       _config.categoryId = widget.categoryId;
//       _config.dimensionKey = widget.dimensionKey;
//     }
//     _loadConfig();
//   }

//   Future<void> _loadConfig() async {
//     setState(() => _loading = true);
//     final res = widget.isProductScoped
//         ? await InstantCostCalculatorService.getConfigForDimension(
//             widget.organizationId,
//             widget.categoryId!,
//             widget.dimensionKey!,
//           )
//         : await InstantCostCalculatorService.getConfig(widget.organizationId);
//     if (!mounted) return;
//     if (res.success && res.data != null) {
//       setState(() {
//         _config = res.data!;
//         if (widget.isProductScoped) {
//           _config.categoryId ??= widget.categoryId;
//           _config.dimensionKey ??= widget.dimensionKey;
//         }
//         _loading = false;
//       });
//     } else {
//       setState(() => _loading = false);
//       _showSnack(res.message, isError: true);
//     }
//   }

//   Future<void> _saveMatrix() async {
//     setState(() => _saving = true);
//     final res = widget.isProductScoped
//         ? await InstantCostCalculatorService.upsertProductConfig(_config)
//         : await InstantCostCalculatorService.upsertConfig(_config);
//     if (!mounted) return;
//     setState(() => _saving = false);
//     _showSnack(
//       res.success ? 'Matrix saved successfully' : res.message,
//       isError: !res.success,
//     );
//     if (res.success && res.data != null) {
//       setState(() => _config = res.data!);
//     }
//   }

//   void _clearAll() {
//     setState(() {
//       _config = InstantCostCalculatorConfig.empty(widget.organizationId);
//       if (widget.isProductScoped) {
//         _config.categoryId = widget.categoryId;
//         _config.dimensionKey = widget.dimensionKey;
//       }
//     });
//   }

//   void _showSnack(String message, {bool isError = false}) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message, style: const TextStyle(fontFamily: 'Poppins')),
//         behavior: SnackBarBehavior.floating,
//         backgroundColor: isError ? Colors.red : AppColors.accentBlue,
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isMobile = ResponsiveHelper(context).isMobile;

//     return Scaffold(
//       backgroundColor: boxBg,
//       body: SafeArea(
//         child: Column(
//           children: [
//             _buildTopBar(isMobile),
//             Expanded(
//               child: _loading
//                   ? const Center(child: CircularProgressIndicator())
//                   : RefreshIndicator(
//                       onRefresh: _loadConfig,
//                       child: ListView(
//                         padding: const EdgeInsets.all(16),
//                         children: [
//                           _buildOverallSizeCard(),
//                           const SizedBox(height: 16),
//                           _buildCoreMaterialsCard(isMobile),
//                           const SizedBox(height: 16),
//                           _buildFittingsCard(),
//                           const SizedBox(height: 16),
//                           _buildNailsGluesCard(),
//                           const SizedBox(height: 16),
//                           _buildLabourCard(),
//                           const SizedBox(height: 16),
//                           _buildFabricationCard(),
//                           const SizedBox(height: 16),
//                           _buildTotalsCard(),
//                           const SizedBox(height: 16),
//                           _buildBreakdownCard(),
//                           const SizedBox(height: 24),
//                         ],
//                       ),
//                     ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ---------------------------------------------------------------------
//   // Top bar
//   // ---------------------------------------------------------------------

//   Widget _buildTopBar(bool isMobile) {
//     final subtitle = widget.dimensionKey != null
//         ? 'MODULAR WORK COST ESTIMATOR — ${widget.dimensionKey!.toUpperCase()}'
//         : 'Configure dimensions and pricing models';

//     return Container(
//       color: Colors.white,
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//       child: Wrap(
//         spacing: 12,
//         runSpacing: 12,
//         crossAxisAlignment: WrapCrossAlignment.center,
//         children: [
//           Row(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               _iconButton(
//                 icon: Icons.arrow_back,
//                 onTap: () => Navigator.of(context).maybePop(),
//               ),
//               const SizedBox(width: 10),
//               Container(
//                 width: 34,
//                 height: 34,
//                 alignment: Alignment.center,
//                 decoration: BoxDecoration(
//                   color: boxBg,
//                   borderRadius: BorderRadius.circular(9),
//                 ),
//                 child: const Icon(
//                   Icons.calculate_outlined,
//                   size: 18,
//                   color: AppColors.accentBlue,
//                 ),
//               ),
//               const SizedBox(width: 10),
//               ConstrainedBox(
//                 constraints: const BoxConstraints(maxWidth: 220),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     const Text(
//                       'Instant Cost Calculator',
//                       overflow: TextOverflow.ellipsis,
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         fontWeight: FontWeight.w700,
//                         fontSize: 15,
//                         color: AppColors.textPrimary,
//                       ),
//                     ),
//                     Text(
//                       subtitle,
//                       overflow: TextOverflow.ellipsis,
//                       style: const TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: 10,
//                         fontWeight: FontWeight.w600,
//                         color: AppColors.textMuted,
//                         letterSpacing: 0.3,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//           Wrap(
//             spacing: 8,
//             runSpacing: 8,
//             children: [
//               _actionButton(
//                 label: 'Products',
//                 icon: Icons.shopping_bag_outlined,
//                 filled: false,
//                 onTap: () => Navigator.of(context).push(
//                   MaterialPageRoute(
//                     builder: (_) => InstantCostCalculatorCategoryPage(
//                       organizationId: widget.organizationId,
//                     ),
//                   ),
//                 ),
//               ),
//               _actionButton(
//                 label: _saving ? 'Saving...' : 'Save Matrix',
//                 icon: Icons.save_outlined,
//                 filled: true,
//                 onTap: _saving ? null : _saveMatrix,
//               ),
//               _actionButton(
//                 label: 'Clear All',
//                 icon: Icons.refresh,
//                 filled: false,
//                 onTap: _clearAll,
//               ),
//               SizedBox(width: 160, child: _finishTypeDropdown()),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _iconButton({required IconData icon, required VoidCallback onTap}) {
//     return InkWell(
//       onTap: onTap,
//       borderRadius: BorderRadius.circular(9),
//       child: Container(
//         width: 34,
//         height: 34,
//         alignment: Alignment.center,
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(9),
//           border: Border.all(color: boxBorder),
//         ),
//         child: Icon(icon, size: 16, color: AppColors.textPrimary),
//       ),
//     );
//   }

//   Widget _actionButton({
//     required String label,
//     required IconData icon,
//     required bool filled,
//     required VoidCallback? onTap,
//   }) {
//     return InkWell(
//       onTap: onTap,
//       borderRadius: BorderRadius.circular(9),
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
//         decoration: BoxDecoration(
//           color: filled ? AppColors.accentBlue : Colors.white,
//           borderRadius: BorderRadius.circular(9),
//           border: Border.all(color: filled ? AppColors.accentBlue : boxBorder),
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(
//               icon,
//               size: 15,
//               color: filled ? Colors.white : AppColors.textPrimary,
//             ),
//             const SizedBox(width: 6),
//             Text(
//               label,
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 12,
//                 fontWeight: FontWeight.w600,
//                 color: filled ? Colors.white : AppColors.textPrimary,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _finishTypeDropdown() {
//     return DropdownButtonFormField<String>(
//       value: (_config.finishType != null && _config.finishType!.isNotEmpty)
//           ? _config.finishType
//           : null,
//       isExpanded: true,
//       icon: const Icon(Icons.arrow_drop_down, color: AppColors.textMuted),
//       style: const TextStyle(
//         fontFamily: 'Poppins',
//         fontSize: 12,
//         fontWeight: FontWeight.w600,
//         color: AppColors.textPrimary,
//       ),
//       decoration: InputDecoration(
//         isDense: true,
//         filled: true,
//         fillColor: Colors.white,
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 10,
//           vertical: 10,
//         ),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(9),
//           borderSide: const BorderSide(color: boxBorder),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(9),
//           borderSide: const BorderSide(color: boxBorder),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(9),
//           borderSide: const BorderSide(color: AppColors.accentBlue),
//         ),
//       ),
//       hint: const Text(
//         'Finish Type',
//         style: TextStyle(
//           fontFamily: 'Poppins',
//           fontSize: 12,
//           color: AppColors.textMuted,
//         ),
//       ),
//       items: _finishTypes
//           .map((f) => DropdownMenuItem(value: f, child: Text(f)))
//           .toList(),
//       onChanged: (v) => setState(() => _config.finishType = v),
//     );
//   }

//   // ---------------------------------------------------------------------
//   // Shared building blocks
//   // ---------------------------------------------------------------------

//   Widget _sectionCard({
//     required String title,
//     required IconData icon,
//     Widget? trailing,
//     required Widget child,
//   }) {
//     return Container(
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
//           Row(
//             children: [
//               Container(
//                 width: 26,
//                 height: 26,
//                 alignment: Alignment.center,
//                 decoration: BoxDecoration(
//                   color: AppColors.accentBlue,
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Icon(icon, size: 14, color: Colors.white),
//               ),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: Text(
//                   title,
//                   style: const TextStyle(
//                     fontFamily: 'Poppins',
//                     fontWeight: FontWeight.w700,
//                     fontSize: 13,
//                     color: AppColors.textPrimary,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           // trailing chips now sit below the title on their own row, so a
//           // long title never squeezes them into overflow (image 4 bug).
//           if (trailing != null) ...[
//             const SizedBox(height: 10),
//             Align(alignment: Alignment.centerLeft, child: trailing),
//           ],
//           const SizedBox(height: 14),
//           child,
//         ],
//       ),
//     );
//   }

//   Widget _itemBox({
//     required String indexLabel,
//     required VoidCallback? onRemove,
//     required Widget child,
//   }) {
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
//                 indexLabel,
//                 style: const TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 13,
//                   fontWeight: FontWeight.w700,
//                   color: AppColors.textPrimary,
//                 ),
//               ),
//               if (onRemove != null)
//                 IconButton(
//                   icon: const Icon(
//                     Icons.delete_outline,
//                     size: 18,
//                     color: AppColors.textMuted,
//                   ),
//                   onPressed: onRemove,
//                   constraints: const BoxConstraints(),
//                   padding: EdgeInsets.zero,
//                 ),
//             ],
//           ),
//           const SizedBox(height: 10),
//           child,
//         ],
//       ),
//     );
//   }

//   Widget _numberField({
//     required String hint,
//     required double? value,
//     required ValueChanged<double?> onChanged,
//   }) {
//     return TextFormField(
//       initialValue: (value == null || value == 0) ? '' : _trimZero(value),
//       keyboardType: const TextInputType.numberWithOptions(decimal: true),
//       style: const TextStyle(
//         fontFamily: 'Poppins',
//         fontSize: 13,
//         color: AppColors.accentBlue,
//         fontWeight: FontWeight.w600,
//       ),
//       decoration: _fieldDecoration(hint),
//       onChanged: (v) => onChanged(double.tryParse(v)),
//     );
//   }

//   Widget _intField({
//     required String hint,
//     required int value,
//     required ValueChanged<int?> onChanged,
//   }) {
//     return TextFormField(
//       initialValue: value.toString(),
//       keyboardType: TextInputType.number,
//       style: const TextStyle(
//         fontFamily: 'Poppins',
//         fontSize: 13,
//         color: AppColors.accentBlue,
//         fontWeight: FontWeight.w600,
//       ),
//       decoration: _fieldDecoration(hint),
//       onChanged: (v) => onChanged(int.tryParse(v)),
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
//       decoration: _fieldDecoration(hint),
//       onChanged: onChanged,
//     );
//   }

//   InputDecoration _fieldDecoration(String hint) {
//     return InputDecoration(
//       hintText: hint,
//       hintStyle: const TextStyle(
//         fontFamily: 'Poppins',
//         fontSize: 12,
//         color: AppColors.textMuted,
//       ),
//       isDense: true,
//       filled: true,
//       fillColor: Colors.white,
//       contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(6),
//         borderSide: BorderSide(color: boxBorder),
//       ),
//       enabledBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(6),
//         borderSide: BorderSide(color: boxBorder),
//       ),
//       disabledBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(6),
//         borderSide: BorderSide(color: boxBorder),
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(6),
//         borderSide: const BorderSide(color: AppColors.accentBlue),
//       ),
//     );
//   }

//   String _trimZero(double v) =>
//       v == v.roundToDouble() ? v.toInt().toString() : v.toString();

//   Widget _computedBox(String label) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.symmetric(vertical: 10),
//       alignment: Alignment.center,
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: boxBorder),
//       ),
//       child: Text(
//         label,
//         style: const TextStyle(
//           fontFamily: 'Poppins',
//           fontSize: 12,
//           fontWeight: FontWeight.w700,
//           color: AppColors.accentBlue,
//         ),
//       ),
//     );
//   }

//   Widget _totalChip(String label, double amount) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         color: boxBg,
//         borderRadius: BorderRadius.circular(6),
//         border: Border.all(color: boxBorder),
//       ),
//       child: Text(
//         '$label ₹${amount.toStringAsFixed(0)}',
//         style: const TextStyle(
//           fontFamily: 'Poppins',
//           fontSize: 10,
//           fontWeight: FontWeight.w600,
//           color: AppColors.textPrimary,
//         ),
//       ),
//     );
//   }

//   Widget _thicknessDropdown({
//     required double? value,
//     required ValueChanged<double?> onChanged,
//   }) {
//     return DropdownButtonFormField<double>(
//       value: _thicknessOptions.contains(value) ? value : null,
//       isExpanded: true,
//       icon: const Icon(
//         Icons.arrow_drop_down,
//         size: 18,
//         color: AppColors.textMuted,
//       ),
//       style: const TextStyle(
//         fontFamily: 'Poppins',
//         fontSize: 13,
//         fontWeight: FontWeight.w600,
//         color: AppColors.accentBlue,
//       ),
//       decoration: _fieldDecoration('Select'),
//       items: _thicknessOptions
//           .map(
//             (t) =>
//                 DropdownMenuItem(value: t, child: Text('${_trimZero(t)} mm')),
//           )
//           .toList(),
//       onChanged: onChanged,
//     );
//   }

//   // ---------------------------------------------------------------------
//   // Overall Product Size
//   // ---------------------------------------------------------------------

//   Widget _buildOverallSizeCard() {
//     return _sectionCard(
//       title: 'OVERALL PRODUCT SIZE · Used for final rate calculation',
//       icon: Icons.straighten,
//       child: Row(
//         children: [
//           Expanded(
//             child: _numberField(
//               hint: 'Width (ft)',
//               value: _config.width,
//               onChanged: (v) => setState(() => _config.width = v ?? 0),
//             ),
//           ),
//           const SizedBox(width: 10),
//           Expanded(
//             child: _numberField(
//               hint: 'Height (ft)',
//               value: _config.height,
//               onChanged: (v) => setState(() => _config.height = v ?? 0),
//             ),
//           ),
//           const SizedBox(width: 10),
//           Expanded(
//             child: _computedBox(
//               '${_config.totalAreaSqft.toStringAsFixed(0)} SqFt',
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ---------------------------------------------------------------------
//   // Core Materials — branches on _config.isProductMode. MAIN mode always
//   // shows 3 columns (Plywood / Inner Lam / Outer Lam) regardless of finish
//   // type, matching the web quick-check screen. PRODUCT mode is finish-type
//   // aware per the 359 schema.
//   // ---------------------------------------------------------------------

//   Widget _buildCoreMaterialsCard(bool isMobile) {
//     if (!_config.isProductMode) {
//       return _sectionCard(
//         title: 'CORE MATERIALS',
//         icon: Icons.layers,
//         trailing: Wrap(
//           spacing: 6,
//           runSpacing: 6,
//           children: [
//             _totalChip('Plywood', _config.plywoodTotal),
//             _totalChip('Inner Lam', _config.innerLamTotal),
//             _totalChip('Outer Lam', _config.outerLamTotal),
//           ],
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             _mainMaterialGroup('PLYWOOD', _config.plywood),
//             const SizedBox(height: 6),
//             _mainMaterialGroup('INNER LAMINATE', _config.innerLaminate),
//             const SizedBox(height: 6),
//             _mainMaterialGroup('OUTER LAMINATE', _config.outerLaminate),
//           ],
//         ),
//       );
//     }

//     final isLaminate = _config.finishType == 'Laminate Finish';
//     return _sectionCard(
//       title: 'CORE MATERIALS',
//       icon: Icons.layers,
//       trailing: Wrap(
//         spacing: 6,
//         runSpacing: 6,
//         children: [
//           _totalChip('Plywood', _config.plywoodTotal),
//           if (isLaminate) ...[
//             _totalChip('Inner Lam', _config.innerLamTotal),
//             _totalChip('Outer Lam', _config.outerLamTotal),
//           ] else
//             _totalChip(_config.finishType ?? 'Finish', _config.finishTotal),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _plywoodGroup(),
//           const SizedBox(height: 6),
//           if (isLaminate) ...[
//             _laminateGroup(
//               label: 'INNER LAMINATE',
//               items: _config.innerLaminate,
//               onAdd: () =>
//                   setState(() => _config.innerLaminate.add(MaterialItem())),
//               onRemove: (i) =>
//                   setState(() => _config.innerLaminate.removeAt(i)),
//             ),
//             const SizedBox(height: 6),
//             _laminateGroup(
//               label: 'OUTER LAMINATE',
//               items: _config.outerLaminate,
//               onAdd: () =>
//                   setState(() => _config.outerLaminate.add(MaterialItem())),
//               onRemove: (i) =>
//                   setState(() => _config.outerLaminate.removeAt(i)),
//             ),
//           ] else
//             _flatFinishGroup(),
//         ],
//       ),
//     );
//   }

//   List<FinishFlatItem> _currentFlatFinishList() {
//     switch (_config.finishType) {
//       case 'PU Finish':
//         return _config.pu;
//       case 'DUCO Finish':
//         return _config.du;
//       case 'Varnish Finish':
//         return _config.varnish;
//       case 'Paint Finish':
//         return _config.paint;
//       default:
//         return _config.pu;
//     }
//   }

//   // MAIN mode group — Brand + Thickness (select) + Rate + Qty + Dim SqFt.
//   Widget _mainMaterialGroup(String label, List<MaterialItem> items) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             Text(
//               label,
//               style: const TextStyle(
//                 fontFamily: 'Poppins',
//                 fontWeight: FontWeight.w700,
//                 fontSize: 11,
//                 color: AppColors.accentBlue,
//                 letterSpacing: 0.4,
//               ),
//             ),
//             const Spacer(),
//             IconButton(
//               visualDensity: VisualDensity.compact,
//               icon: const Icon(
//                 Icons.add_circle,
//                 color: AppColors.accentBlue,
//                 size: 20,
//               ),
//               onPressed: () => setState(() => items.add(MaterialItem())),
//             ),
//           ],
//         ),
//         ...items.asMap().entries.map((entry) {
//           final i = entry.key;
//           final item = entry.value;
//           return _itemBox(
//             indexLabel: 'Item ${i + 1}',
//             onRemove: items.length > 1
//                 ? () => setState(() => items.removeAt(i))
//                 : null,
//             child: Column(
//               children: [
//                 Row(
//                   children: [
//                     Expanded(
//                       flex: 3,
//                       child: _CatalogSearchField(
//                         organizationId: widget.organizationId,
//                         category: label,
//                         hint: 'Brand',
//                         initialValue: item.brand,
//                         onSelected: (v) => setState(() => item.brand = v),
//                       ),
//                     ),
//                     const SizedBox(width: 8),
//                     Expanded(
//                       flex: 2,
//                       child: _thicknessDropdown(
//                         value: double.tryParse(item.thickness ?? ''),
//                         onChanged: (v) =>
//                             setState(() => item.thickness = v?.toString()),
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 8),
//                 Row(
//                   children: [
//                     Expanded(
//                       child: _numberField(
//                         hint: 'Rate (₹)',
//                         value: item.rate,
//                         onChanged: (v) => setState(() => item.rate = v ?? 0),
//                       ),
//                     ),
//                     const SizedBox(width: 8),
//                     Expanded(
//                       child: _numberField(
//                         hint: 'Qty',
//                         value: item.qty,
//                         onChanged: (v) => setState(() => item.qty = v ?? 0),
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 8),
//                 _numberField(
//                   hint: 'Dim SqFt',
//                   value: item.dimSqft,
//                   onChanged: (v) => item.dimSqft = v ?? 0,
//                 ),
//               ],
//             ),
//           );
//         }),
//       ],
//     );
//   }

//   // PRODUCT mode — Plywood: Brand + Rate + Qty (no thickness/dimSqft).
//   Widget _plywoodGroup() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             const Text(
//               'PLYWOOD',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontWeight: FontWeight.w700,
//                 fontSize: 11,
//                 color: AppColors.accentBlue,
//                 letterSpacing: 0.4,
//               ),
//             ),
//             const Spacer(),
//             IconButton(
//               visualDensity: VisualDensity.compact,
//               icon: const Icon(
//                 Icons.add_circle,
//                 color: AppColors.accentBlue,
//                 size: 20,
//               ),
//               onPressed: () =>
//                   setState(() => _config.plywood.add(MaterialItem())),
//             ),
//           ],
//         ),
//         ..._config.plywood.asMap().entries.map((entry) {
//           final i = entry.key;
//           final item = entry.value;
//           return _itemBox(
//             indexLabel: 'Plywood ${i + 1}',
//             onRemove: _config.plywood.length > 1
//                 ? () => setState(() => _config.plywood.removeAt(i))
//                 : null,
//             child: Column(
//               children: [
//                 _CatalogSearchField(
//                   organizationId: widget.organizationId,
//                   category: 'Plywood',
//                   hint: 'Brand',
//                   initialValue: item.brand,
//                   onSelected: (v) => setState(() => item.brand = v),
//                 ),
//                 const SizedBox(height: 8),
//                 Row(
//                   children: [
//                     Expanded(
//                       child: _numberField(
//                         hint: 'Rate (₹)',
//                         value: item.rate,
//                         onChanged: (v) => setState(() => item.rate = v ?? 0),
//                       ),
//                     ),
//                     const SizedBox(width: 8),
//                     Expanded(
//                       child: _numberField(
//                         hint: 'Qty (sheets)',
//                         value: item.qty,
//                         onChanged: (v) => setState(() => item.qty = v ?? 0),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           );
//         }),
//       ],
//     );
//   }

//   // PRODUCT mode — Laminate (inner/outer): Brand + Thickness (free text) + Rate + Qty.
//   Widget _laminateGroup({
//     required String label,
//     required List<MaterialItem> items,
//     required VoidCallback onAdd,
//     required void Function(int index) onRemove,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             Text(
//               label,
//               style: const TextStyle(
//                 fontFamily: 'Poppins',
//                 fontWeight: FontWeight.w700,
//                 fontSize: 11,
//                 color: AppColors.accentBlue,
//                 letterSpacing: 0.4,
//               ),
//             ),
//             const Spacer(),
//             IconButton(
//               visualDensity: VisualDensity.compact,
//               icon: const Icon(
//                 Icons.add_circle,
//                 color: AppColors.accentBlue,
//                 size: 20,
//               ),
//               onPressed: onAdd,
//             ),
//           ],
//         ),
//         ...items.asMap().entries.map((entry) {
//           final i = entry.key;
//           final item = entry.value;
//           return _itemBox(
//             indexLabel: 'Item ${i + 1}',
//             onRemove: items.length > 1 ? () => onRemove(i) : null,
//             child: Column(
//               children: [
//                 Row(
//                   children: [
//                     Expanded(
//                       flex: 3,
//                       child: _CatalogSearchField(
//                         organizationId: widget.organizationId,
//                         category: label,
//                         hint: 'Brand',
//                         initialValue: item.brand,
//                         onSelected: (v) => setState(() => item.brand = v),
//                       ),
//                     ),
//                     const SizedBox(width: 8),
//                     Expanded(
//                       flex: 2,
//                       child: _textField(
//                         hint: 'Thickness',
//                         value: item.thickness,
//                         onChanged: (v) => item.thickness = v,
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 8),
//                 Row(
//                   children: [
//                     Expanded(
//                       child: _numberField(
//                         hint: 'Rate (₹)',
//                         value: item.rate,
//                         onChanged: (v) => setState(() => item.rate = v ?? 0),
//                       ),
//                     ),
//                     const SizedBox(width: 8),
//                     Expanded(
//                       child: _numberField(
//                         hint: 'Qty',
//                         value: item.qty,
//                         onChanged: (v) => setState(() => item.qty = v ?? 0),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           );
//         }),
//       ],
//     );
//   }

//   // PRODUCT mode — flat finish (PU/DUCO/Varnish/Paint): Rate + Qty only.
//   Widget _flatFinishGroup() {
//     final items = _currentFlatFinishList();
//     final label = _config.finishType ?? 'FINISH';
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             Text(
//               label.toUpperCase(),
//               style: const TextStyle(
//                 fontFamily: 'Poppins',
//                 fontWeight: FontWeight.w700,
//                 fontSize: 11,
//                 color: AppColors.accentBlue,
//                 letterSpacing: 0.4,
//               ),
//             ),
//             const Spacer(),
//             IconButton(
//               visualDensity: VisualDensity.compact,
//               icon: const Icon(
//                 Icons.add_circle,
//                 color: AppColors.accentBlue,
//                 size: 20,
//               ),
//               onPressed: () => setState(() => items.add(FinishFlatItem())),
//             ),
//           ],
//         ),
//         ...items.asMap().entries.map((entry) {
//           final i = entry.key;
//           final item = entry.value;
//           return _itemBox(
//             indexLabel: '$label ${i + 1}',
//             onRemove: items.length > 1
//                 ? () => setState(() => items.removeAt(i))
//                 : null,
//             child: Row(
//               children: [
//                 Expanded(
//                   child: _numberField(
//                     hint: 'Rate (₹)',
//                     value: item.rate,
//                     onChanged: (v) => setState(() => item.rate = v ?? 0),
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 Expanded(
//                   child: _numberField(
//                     hint: 'Qty',
//                     value: item.qty,
//                     onChanged: (v) => setState(() => item.qty = v ?? 0),
//                   ),
//                 ),
//               ],
//             ),
//           );
//         }),
//       ],
//     );
//   }

//   // ---------------------------------------------------------------------
//   // Fittings & Accessories
//   // ---------------------------------------------------------------------

//   Widget _buildFittingsCard() {
//     return _sectionCard(
//       title: 'FITTINGS & ACCESSORIES',
//       icon: Icons.build_outlined,
//       trailing: Text(
//         '₹${_config.fittingsTotal.toStringAsFixed(0)}',
//         style: const TextStyle(
//           fontFamily: 'Poppins',
//           fontWeight: FontWeight.w700,
//           color: AppColors.textPrimary,
//         ),
//       ),
//       child: Column(
//         children: [
//           ..._config.fittings.asMap().entries.map((entry) {
//             final i = entry.key;
//             final item = entry.value;
//             return _itemBox(
//               indexLabel: 'Item ${i + 1}',
//               onRemove: () => setState(() => _config.fittings.removeAt(i)),
//               child: Column(
//                 children: [
//                   Row(
//                     children: [
//                       Expanded(
//                         flex: 3,
//                         child: _textField(
//                           hint: 'Category (e.g. Hinges, Handles)',
//                           value: item.category,
//                           onChanged: (v) => setState(() => item.category = v),
//                         ),
//                       ),
//                       const SizedBox(width: 8),
//                       Expanded(
//                         flex: 2,
//                         child: _CatalogSearchField(
//                           organizationId: widget.organizationId,
//                           category: item.category.isEmpty
//                               ? 'General'
//                               : item.category,
//                           hint: 'Brand',
//                           initialValue: item.brand,
//                           onSelected: (v) => setState(() => item.brand = v),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 8),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: _numberField(
//                           hint: 'Rate (₹)',
//                           value: item.rate,
//                           onChanged: (v) => setState(() => item.rate = v ?? 0),
//                         ),
//                       ),
//                       const SizedBox(width: 8),
//                       Expanded(
//                         child: _numberField(
//                           hint: 'Qty',
//                           value: item.qty,
//                           onChanged: (v) => setState(() => item.qty = v ?? 0),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             );
//           }),
//           Align(
//             alignment: Alignment.centerRight,
//             child: TextButton.icon(
//               onPressed: () =>
//                   setState(() => _config.fittings.add(FittingItem())),
//               icon: const Icon(Icons.add, color: AppColors.accentBlue),
//               label: const Text(
//                 'ADD FITTING',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 12,
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.accentBlue,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ---------------------------------------------------------------------
//   // Nails & Glues
//   // ---------------------------------------------------------------------

//   Widget _buildNailsGluesCard() {
//     return _sectionCard(
//       title: 'NAILS & GLUES',
//       icon: Icons.handyman_outlined,
//       trailing: Text(
//         '₹${_config.nailsGluesTotal.toStringAsFixed(0)}',
//         style: const TextStyle(
//           fontFamily: 'Poppins',
//           fontWeight: FontWeight.w700,
//           color: AppColors.textPrimary,
//         ),
//       ),
//       child: Column(
//         children: [
//           ..._config.nailsAndGlues.asMap().entries.map((entry) {
//             final i = entry.key;
//             final item = entry.value;
//             return _itemBox(
//               indexLabel: 'Item ${i + 1}',
//               onRemove: () => setState(() => _config.nailsAndGlues.removeAt(i)),
//               child: Row(
//                 children: [
//                   Expanded(
//                     flex: 3,
//                     child: _textField(
//                       hint: 'Item name (e.g. Fevicol, Nails)',
//                       value: item.itemName,
//                       onChanged: (v) => item.itemName = v,
//                     ),
//                   ),
//                   const SizedBox(width: 8),
//                   Expanded(
//                     flex: 2,
//                     child: _numberField(
//                       hint: 'Rate (₹)',
//                       value: item.rate,
//                       onChanged: (v) => setState(() => item.rate = v ?? 0),
//                     ),
//                   ),
//                   const SizedBox(width: 8),
//                   Expanded(
//                     child: _numberField(
//                       hint: 'Qty',
//                       value: item.qty,
//                       onChanged: (v) => setState(() => item.qty = v ?? 0),
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           }),
//           Align(
//             alignment: Alignment.centerRight,
//             child: TextButton.icon(
//               onPressed: () =>
//                   setState(() => _config.nailsAndGlues.add(NailsGlueItem())),
//               icon: const Icon(Icons.add, color: AppColors.accentBlue),
//               label: const Text(
//                 'ADD ITEM',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 12,
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.accentBlue,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ---------------------------------------------------------------------
//   // Labour Output — categoryId picker only shown in product mode, since the
//   // main "quick check" screen (web image 2) has no labour category field.
//   // ---------------------------------------------------------------------

//   Widget _buildLabourCard() {
//     return _sectionCard(
//       title: 'LABOUR OUTPUT',
//       icon: Icons.groups_outlined,
//       trailing: Text(
//         '₹${_config.labourTotal.toStringAsFixed(0)}',
//         style: const TextStyle(
//           fontFamily: 'Poppins',
//           fontWeight: FontWeight.w700,
//           color: AppColors.textPrimary,
//         ),
//       ),
//       child: Column(
//         children: [
//           if (_config.isProductMode) ...[
//             _CatalogSearchField(
//               organizationId: widget.organizationId,
//               category: 'Labour',
//               hint: 'Labour Category',
//               initialValue: null,
//               onSelected: (v) => setState(() => _config.labour.categoryId = v),
//             ),
//             const SizedBox(height: 8),
//           ],
//           Row(
//             children: [
//               Expanded(
//                 child: _numberField(
//                   hint: 'Rate / day (₹)',
//                   value: _config.labour.rate,
//                   onChanged: (v) =>
//                       setState(() => _config.labour.rate = v ?? 0),
//                 ),
//               ),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: _intField(
//                   hint: 'No. workers',
//                   value: _config.labour.workers,
//                   onChanged: (v) =>
//                       setState(() => _config.labour.workers = v ?? 1),
//                 ),
//               ),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: _intField(
//                   hint: 'No. days',
//                   value: _config.labour.days,
//                   onChanged: (v) =>
//                       setState(() => _config.labour.days = v ?? 1),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   // ---------------------------------------------------------------------
//   // Factory / Fabrication Cost
//   // ---------------------------------------------------------------------

//   Widget _buildFabricationCard() {
//     return _sectionCard(
//       title: 'FACTORY / FABRICATION COST',
//       icon: Icons.factory_outlined,
//       child: Row(
//         children: [
//           Expanded(
//             child: _numberField(
//               hint: 'Cost / SqFt (₹)',
//               value: _config.fabrication.rate,
//               onChanged: (v) =>
//                   setState(() => _config.fabrication.rate = v ?? 0),
//             ),
//           ),
//           const SizedBox(width: 10),
//           Expanded(
//             child: _numberField(
//               hint: 'Total area (SqFt)',
//               value: _config.fabrication.area,
//               onChanged: (v) =>
//                   setState(() => _config.fabrication.area = v ?? 0),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ---------------------------------------------------------------------
//   // Totals + Save
//   // ---------------------------------------------------------------------

//   Widget _buildTotalsCard() {
//     return Container(
//       padding: const EdgeInsets.all(16),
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
//       child: Column(
//         children: [
//           Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'TOTAL PROJECT COST',
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: 11,
//                         fontWeight: FontWeight.w600,
//                         color: AppColors.textSecond,
//                       ),
//                     ),
//                     const SizedBox(height: 4),
//                     Text(
//                       '₹${_config.totalProductAmount.toStringAsFixed(0)}',
//                       style: const TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: 22,
//                         fontWeight: FontWeight.w700,
//                         color: AppColors.textPrimary,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.end,
//                   children: [
//                     const Text(
//                       'FINAL RATE (PER SQFT)',
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: 11,
//                         fontWeight: FontWeight.w600,
//                         color: AppColors.textSecond,
//                       ),
//                     ),
//                     const SizedBox(height: 4),
//                     Text(
//                       '₹${_config.finalRatePerSqft.toStringAsFixed(0)}',
//                       style: const TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: 22,
//                         fontWeight: FontWeight.w700,
//                         color: AppColors.accentBlue,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//           SizedBox(
//             width: double.infinity,
//             child: ElevatedButton.icon(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: AppColors.accentBlue,
//                 foregroundColor: Colors.white,
//                 padding: const EdgeInsets.symmetric(vertical: 14),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 elevation: 0,
//               ),
//               onPressed: _saving ? null : _saveMatrix,
//               icon: _saving
//                   ? const SizedBox(
//                       width: 16,
//                       height: 16,
//                       child: CircularProgressIndicator(
//                         strokeWidth: 2,
//                         color: Colors.white,
//                       ),
//                     )
//                   : const Icon(Icons.save),
//               label: Text(
//                 _saving ? 'SAVING...' : 'SAVE MATRIX',
//                 style: const TextStyle(
//                   fontFamily: 'Poppins',
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ---------------------------------------------------------------------
//   // Calculation Breakdown
//   // ---------------------------------------------------------------------

//   Widget _buildBreakdownCard() {
//     final rows = <MapEntry<String, double>>[
//       MapEntry('Plywood', _config.plywoodTotal),
//       MapEntry(
//         _config.isProductMode
//             ? 'Finish (${_config.finishType ?? '—'})'
//             : 'Inner + Outer Laminate',
//         _config.finishTotal,
//       ),
//       MapEntry('Fittings & Accessories', _config.fittingsTotal),
//       MapEntry('Nails & Glues', _config.nailsGluesTotal),
//       MapEntry('Labour', _config.labourTotal),
//       MapEntry('Factory / Fabrication', _config.fabricationTotal),
//     ];

//     return _sectionCard(
//       title: 'CALCULATION BREAKDOWN',
//       icon: Icons.receipt_long_outlined,
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           ...rows.map(
//             (r) => Padding(
//               padding: const EdgeInsets.symmetric(vertical: 6),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Expanded(
//                     child: Text(
//                       r.key,
//                       overflow: TextOverflow.ellipsis,
//                       style: const TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: 13,
//                         color: AppColors.textSecond,
//                       ),
//                     ),
//                   ),
//                   Text(
//                     '₹${r.value.toStringAsFixed(0)}',
//                     style: const TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: 13,
//                       fontWeight: FontWeight.w600,
//                       color: AppColors.textPrimary,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           Divider(height: 24, color: boxBorder),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               const Text(
//                 'GRAND TOTAL',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontWeight: FontWeight.w700,
//                   fontSize: 13,
//                   color: AppColors.textPrimary,
//                 ),
//               ),
//               Text(
//                 '₹${_config.totalProductAmount.toStringAsFixed(0)}',
//                 style: const TextStyle(
//                   fontFamily: 'Poppins',
//                   fontWeight: FontWeight.w700,
//                   fontSize: 14,
//                   color: AppColors.textPrimary,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           // width: double.infinity was missing before — Wrap had nothing to
//           // spread against, causing the cramped/overflowing box (image 1).
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//             decoration: BoxDecoration(
//               color: boxBg,
//               borderRadius: BorderRadius.circular(8),
//               border: Border.all(color: boxBorder),
//             ),
//             child: Wrap(
//               alignment: WrapAlignment.spaceBetween,
//               runSpacing: 6,
//               children: [
//                 Text(
//                   '₹${_config.totalProductAmount.toStringAsFixed(0)} ÷ ${_config.totalAreaSqft.toStringAsFixed(0)} SqFt',
//                   style: const TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: 12,
//                     color: AppColors.textSecond,
//                   ),
//                 ),
//                 Text(
//                   'EQUALS: ₹${_config.finalRatePerSqft.toStringAsFixed(0)} / SqFt',
//                   style: const TextStyle(
//                     fontFamily: 'Poppins',
//                     fontWeight: FontWeight.w700,
//                     fontSize: 12,
//                     color: AppColors.accentBlue,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ---------------------------------------------------------------------
// // Reusable searchable catalog field.
// // TODO: point searchCatalog() (in the service) at your real Rate
// // Configuration / material lookup endpoint once confirmed.
// // ---------------------------------------------------------------------

// class _CatalogSearchField extends StatefulWidget {
//   final String organizationId;
//   final String category;
//   final String hint;
//   final String? initialValue;
//   final ValueChanged<String> onSelected;

//   const _CatalogSearchField({
//     required this.organizationId,
//     required this.category,
//     required this.hint,
//     required this.onSelected,
//     this.initialValue,
//   });

//   @override
//   State<_CatalogSearchField> createState() => _CatalogSearchFieldState();
// }

// class _CatalogSearchFieldState extends State<_CatalogSearchField> {
//   static const Color boxBorder = Color(0xFFD6E2FF);

//   late final TextEditingController _controller = TextEditingController(
//     text: widget.initialValue,
//   );
//   final LayerLink _link = LayerLink();
//   OverlayEntry? _overlayEntry;
//   bool _searching = false;

//   @override
//   void dispose() {
//     _removeOverlay();
//     _controller.dispose();
//     super.dispose();
//   }

//   Future<void> _search(String query) async {
//     setState(() => _searching = true);
//     final res = await InstantCostCalculatorService.searchCatalog(
//       widget.organizationId,
//       category: widget.category,
//       query: query,
//     );
//     if (!mounted) return;
//     setState(() => _searching = false);
//     _showOverlay(res.data ?? []);
//   }

//   void _showOverlay(List<String> options) {
//     _removeOverlay();
//     if (options.isEmpty) return;
//     final renderBox = context.findRenderObject() as RenderBox;
//     final size = renderBox.size;
//     _overlayEntry = OverlayEntry(
//       builder: (context) => Positioned(
//         width: size.width,
//         child: CompositedTransformFollower(
//           link: _link,
//           showWhenUnlinked: false,
//           offset: Offset(0, size.height + 4),
//           child: Material(
//             elevation: 3,
//             borderRadius: BorderRadius.circular(8),
//             child: ConstrainedBox(
//               constraints: const BoxConstraints(maxHeight: 180),
//               child: ListView.builder(
//                 shrinkWrap: true,
//                 padding: EdgeInsets.zero,
//                 itemCount: options.length,
//                 itemBuilder: (context, i) => ListTile(
//                   dense: true,
//                   title: Text(
//                     options[i],
//                     style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
//                   ),
//                   onTap: () {
//                     _controller.text = options[i];
//                     widget.onSelected(options[i]);
//                     _removeOverlay();
//                     setState(() {});
//                   },
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//     Overlay.of(context).insert(_overlayEntry!);
//   }

//   void _removeOverlay() {
//     _overlayEntry?.remove();
//     _overlayEntry = null;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return CompositedTransformTarget(
//       link: _link,
//       child: TextFormField(
//         controller: _controller,
//         style: const TextStyle(
//           fontFamily: 'Poppins',
//           fontSize: 13,
//           color: AppColors.textPrimary,
//         ),
//         decoration: InputDecoration(
//           hintText: widget.hint,
//           hintStyle: const TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: 12,
//             color: AppColors.textMuted,
//           ),
//           isDense: true,
//           filled: true,
//           fillColor: Colors.white,
//           suffixIcon: _searching
//               ? const Padding(
//                   padding: EdgeInsets.all(10),
//                   child: SizedBox(
//                     width: 14,
//                     height: 14,
//                     child: CircularProgressIndicator(strokeWidth: 2),
//                   ),
//                 )
//               : (_controller.text.isNotEmpty
//                     ? IconButton(
//                         icon: const Icon(
//                           Icons.close,
//                           size: 16,
//                           color: AppColors.textMuted,
//                         ),
//                         onPressed: () {
//                           _controller.clear();
//                           widget.onSelected('');
//                           _removeOverlay();
//                           setState(() {});
//                         },
//                       )
//                     : const Icon(
//                         Icons.arrow_drop_down,
//                         color: AppColors.textMuted,
//                       )),
//           contentPadding: const EdgeInsets.symmetric(
//             horizontal: 10,
//             vertical: 10,
//           ),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(6),
//             borderSide: const BorderSide(color: boxBorder),
//           ),
//           enabledBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(6),
//             borderSide: const BorderSide(color: boxBorder),
//           ),
//           focusedBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(6),
//             borderSide: const BorderSide(color: AppColors.accentBlue),
//           ),
//         ),
//         onChanged: (v) {
//           setState(() {});
//           _search(v);
//         },
//         onTap: () {
//           if (_controller.text.isEmpty) _search('');
//         },
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:vertical_living/services/instantcostcalculatorservice.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utiils/responsive_helper.dart';
import 'package:vertical_living/viewmodels/instant_cost_calculatormodel.dart';
import 'package:vertical_living/views/ProjectsDrawer/instantcalc/instantcategorypage.dart';

class InstantCostCalculatorPage extends StatefulWidget {
  final String organizationId;
  final String? categoryId;
  final String? categoryName;
  final String? dimensionKey;

  const InstantCostCalculatorPage({
    super.key,
    required this.organizationId,
    this.categoryId,
    this.categoryName,
    this.dimensionKey,
  });

  bool get isProductScoped => categoryId != null && dimensionKey != null;

  @override
  State<InstantCostCalculatorPage> createState() =>
      _InstantCostCalculatorPageState();
}

class _InstantCostCalculatorPageState extends State<InstantCostCalculatorPage> {
  static const Color boxBg = Color(0xFFEFF3FF);
  static const Color boxBorder = Color(0xFFD6E2FF);

  bool _loading = true;
  bool _saving = false;
  late InstantCostCalculatorConfig _config;

  final List<String> _finishTypes = const [
    'Laminate Finish',
    'PU Finish',
    'DUCO Finish',
    'Varnish Finish',
    'Paint Finish',
  ];

  static const List<double> _thicknessOptions = [4, 6, 8, 12, 16, 18, 19, 25];

  @override
  void initState() {
    super.initState();
    _config = InstantCostCalculatorConfig.empty(widget.organizationId);
    if (widget.isProductScoped) {
      _config.categoryId = widget.categoryId;
      _config.dimensionKey = widget.dimensionKey;
    }
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    setState(() => _loading = true);
    final res = widget.isProductScoped
        ? await InstantCostCalculatorService.getConfigForDimension(
            widget.organizationId,
            widget.categoryId!,
            widget.dimensionKey!,
          )
        : await InstantCostCalculatorService.getConfig(widget.organizationId);
    if (!mounted) return;
    if (res.success && res.data != null) {
      setState(() {
        _config = res.data!;
        if (widget.isProductScoped) {
          _config.categoryId ??= widget.categoryId;
          _config.dimensionKey ??= widget.dimensionKey;
        }
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
      _showSnack(res.message, isError: true);
    }
  }

  Future<void> _saveMatrix() async {
    setState(() => _saving = true);
    final res = widget.isProductScoped
        ? await InstantCostCalculatorService.upsertProductConfig(_config)
        : await InstantCostCalculatorService.upsertConfig(_config);
    if (!mounted) return;
    setState(() => _saving = false);
    _showSnack(
      res.success ? 'Matrix saved successfully' : res.message,
      isError: !res.success,
    );
    if (res.success && res.data != null) {
      setState(() => _config = res.data!);
    }
  }

  void _clearAll() {
    setState(() {
      _config = InstantCostCalculatorConfig.empty(widget.organizationId);
      if (widget.isProductScoped) {
        _config.categoryId = widget.categoryId;
        _config.dimensionKey = widget.dimensionKey;
      }
    });
  }

  void _showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontFamily: 'Poppins')),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? Colors.red : AppColors.accentBlue,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveHelper(context).isMobile;

    return Scaffold(
      backgroundColor: boxBg,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(isMobile),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: _loadConfig,
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          _buildOverallSizeCard(),
                          const SizedBox(height: 16),
                          _buildCoreMaterialsCard(isMobile),
                          const SizedBox(height: 16),
                          _buildFittingsCard(),
                          const SizedBox(height: 16),
                          _buildNailsGluesCard(),
                          const SizedBox(height: 16),
                          _buildLabourCard(),
                          const SizedBox(height: 16),
                          _buildFabricationCard(),
                          const SizedBox(height: 16),
                          _buildTotalsCard(),
                          const SizedBox(height: 16),
                          _buildBreakdownCard(),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Top bar — title row and button row are separate; title uses Expanded
  // so it always fits the actual available width (fixes the recurring
  // right-edge overflow).
  // ---------------------------------------------------------------------

  Widget _buildTopBar(bool isMobile) {
    final subtitle = widget.dimensionKey != null
        ? 'MODULAR WORK COST ESTIMATOR — ${widget.dimensionKey!.toUpperCase()}'
        : 'Configure dimensions and pricing models';

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _iconButton(
                icon: Icons.arrow_back,
                onTap: () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(width: 10),
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: boxBg,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.calculate_outlined,
                  size: 18,
                  color: AppColors.accentBlue,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Instant Cost Calculator',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMuted,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _actionButton(
                label: 'Products',
                icon: Icons.shopping_bag_outlined,
                filled: false,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => InstantCostCalculatorCategoryPage(
                      organizationId: widget.organizationId,
                    ),
                  ),
                ),
              ),
              _actionButton(
                label: _saving ? 'Saving...' : 'Save Matrix',
                icon: Icons.save_outlined,
                filled: true,
                onTap: _saving ? null : _saveMatrix,
              ),
              _actionButton(
                label: 'Clear All',
                icon: Icons.refresh,
                filled: false,
                onTap: _clearAll,
              ),
              SizedBox(
                width: isMobile ? 140 : 160,
                child: _finishTypeDropdown(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _iconButton({required IconData icon, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        width: 34,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: boxBorder),
        ),
        child: Icon(icon, size: 16, color: AppColors.textPrimary),
      ),
    );
  }

  Widget _actionButton({
    required String label,
    required IconData icon,
    required bool filled,
    required VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: filled ? AppColors.accentBlue : Colors.white,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: filled ? AppColors.accentBlue : boxBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: filled ? Colors.white : AppColors.textPrimary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: filled ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _finishTypeDropdown() {
    return DropdownButtonFormField<String>(
      value: (_config.finishType != null && _config.finishType!.isNotEmpty)
          ? _config.finishType
          : null,
      isExpanded: true,
      icon: const Icon(Icons.arrow_drop_down, color: AppColors.textMuted),
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9),
          borderSide: const BorderSide(color: boxBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9),
          borderSide: const BorderSide(color: boxBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9),
          borderSide: const BorderSide(color: AppColors.accentBlue),
        ),
      ),
      hint: const Text(
        'Finish Type',
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 12,
          color: AppColors.textMuted,
        ),
      ),
      items: _finishTypes
          .map((f) => DropdownMenuItem(value: f, child: Text(f)))
          .toList(),
      onChanged: (v) => setState(() => _config.finishType = v),
    );
  }

  // ---------------------------------------------------------------------
  // Shared building blocks
  // ---------------------------------------------------------------------

  Widget _sectionCard({
    required String title,
    required IconData icon,
    Widget? trailing,
    required Widget child,
  }) {
    return Container(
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
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.accentBlue,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 14, color: Colors.white),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          if (trailing != null) ...[
            const SizedBox(height: 10),
            Align(alignment: Alignment.centerLeft, child: trailing),
          ],
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _itemBox({
    required String indexLabel,
    required VoidCallback? onRemove,
    required Widget child,
  }) {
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
                indexLabel,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              if (onRemove != null)
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    size: 18,
                    color: AppColors.textMuted,
                  ),
                  onPressed: onRemove,
                  constraints: const BoxConstraints(),
                  padding: EdgeInsets.zero,
                ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _numberField({
    required String hint,
    required double? value,
    required ValueChanged<double?> onChanged,
  }) {
    return TextFormField(
      initialValue: (value == null || value == 0) ? '' : _trimZero(value),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 13,
        color: AppColors.accentBlue,
        fontWeight: FontWeight.w600,
      ),
      decoration: _fieldDecoration(hint),
      onChanged: (v) => onChanged(double.tryParse(v)),
    );
  }

  Widget _intField({
    required String hint,
    required int value,
    required ValueChanged<int?> onChanged,
  }) {
    return TextFormField(
      initialValue: value.toString(),
      keyboardType: TextInputType.number,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 13,
        color: AppColors.accentBlue,
        fontWeight: FontWeight.w600,
      ),
      decoration: _fieldDecoration(hint),
      onChanged: (v) => onChanged(int.tryParse(v)),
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
      decoration: _fieldDecoration(hint),
      onChanged: onChanged,
    );
  }

  InputDecoration _fieldDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 12,
        color: AppColors.textMuted,
      ),
      isDense: true,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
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
    );
  }

  String _trimZero(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  Widget _computedBox(String label) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: boxBorder),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.accentBlue,
        ),
      ),
    );
  }

  Widget _totalChip(String label, double amount) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: boxBg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: boxBorder),
      ),
      child: Text(
        '$label ₹${amount.toStringAsFixed(0)}',
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _thicknessDropdown({
    required double? value,
    required ValueChanged<double?> onChanged,
  }) {
    return DropdownButtonFormField<double>(
      value: _thicknessOptions.contains(value) ? value : null,
      isExpanded: true,
      icon: const Icon(
        Icons.arrow_drop_down,
        size: 18,
        color: AppColors.textMuted,
      ),
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.accentBlue,
      ),
      decoration: _fieldDecoration('Select'),
      items: _thicknessOptions
          .map(
            (t) =>
                DropdownMenuItem(value: t, child: Text('${_trimZero(t)} mm')),
          )
          .toList(),
      onChanged: onChanged,
    );
  }

  // ---------------------------------------------------------------------
  // Overall Product Size
  // ---------------------------------------------------------------------

  Widget _buildOverallSizeCard() {
    return _sectionCard(
      title: 'OVERALL PRODUCT SIZE · Used for final rate calculation',
      icon: Icons.straighten,
      child: Row(
        children: [
          Expanded(
            child: _numberField(
              hint: 'Width (ft)',
              value: _config.width,
              onChanged: (v) => setState(() => _config.width = v ?? 0),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _numberField(
              hint: 'Height (ft)',
              value: _config.height,
              onChanged: (v) => setState(() => _config.height = v ?? 0),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _computedBox(
              '${_config.totalAreaSqft.toStringAsFixed(0)} SqFt',
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Core Materials — Plywood always shown; second/third column switches
  // by Finish Type (Laminate → Inner+Outer Lam, else the matching flat
  // finish array). Same rule applies in both main and product modes now
  // that the schema is unified.
  // ---------------------------------------------------------------------

  Widget _buildCoreMaterialsCard(bool isMobile) {
    final isLaminate =
        _config.finishType == null || _config.finishType == 'Laminate Finish';

    return _sectionCard(
      title: 'CORE MATERIALS',
      icon: Icons.layers,
      trailing: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          _totalChip('Plywood', _config.plywoodTotal),
          if (isLaminate) ...[
            _totalChip('Inner Lam', _config.innerLamTotal),
            _totalChip('Outer Lam', _config.outerLamTotal),
          ] else
            _totalChip(_config.finishType ?? 'Finish', _config.finishTotal),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _plywoodGroup(),
          const SizedBox(height: 6),
          if (isLaminate) ...[
            _laminateGroup(
              label: 'INNER LAMINATE',
              items: _config.innerLaminate,
              onAdd: () =>
                  setState(() => _config.innerLaminate.add(MaterialItem())),
              onRemove: (i) =>
                  setState(() => _config.innerLaminate.removeAt(i)),
            ),
            const SizedBox(height: 6),
            _laminateGroup(
              label: 'OUTER LAMINATE',
              items: _config.outerLaminate,
              onAdd: () =>
                  setState(() => _config.outerLaminate.add(MaterialItem())),
              onRemove: (i) =>
                  setState(() => _config.outerLaminate.removeAt(i)),
            ),
          ] else
            _flatFinishGroup(),
        ],
      ),
    );
  }

  List<FinishFlatItem> _currentFlatFinishList() {
    switch (_config.finishType) {
      case 'PU Finish':
        return _config.pu;
      case 'DUCO Finish':
        return _config.du;
      case 'Varnish Finish':
        return _config.varnish;
      case 'Paint Finish':
        return _config.paint;
      default:
        return _config.pu;
    }
  }

  Widget _plywoodGroup() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'PLYWOOD',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                fontSize: 11,
                color: AppColors.accentBlue,
                letterSpacing: 0.4,
              ),
            ),
            const Spacer(),
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: const Icon(
                Icons.add_circle,
                color: AppColors.accentBlue,
                size: 20,
              ),
              onPressed: () =>
                  setState(() => _config.plywood.add(MaterialItem())),
            ),
          ],
        ),
        ..._config.plywood.asMap().entries.map((entry) {
          final i = entry.key;
          final item = entry.value;
          return _itemBox(
            indexLabel: 'Plywood ${i + 1}',
            onRemove: _config.plywood.length > 1
                ? () => setState(() => _config.plywood.removeAt(i))
                : null,
            child: Column(
              children: [
                _CatalogSearchField(
                  organizationId: widget.organizationId,
                  category: 'Plywood',
                  hint: 'Brand',
                  initialValue: item.brand,
                  onSelected: (v) => setState(() => item.brand = v),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _numberField(
                        hint: 'Rate (₹)',
                        value: item.rate,
                        onChanged: (v) => setState(() => item.rate = v ?? 0),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _numberField(
                        hint: 'Qty',
                        value: item.quantity,
                        onChanged: (v) =>
                            setState(() => item.quantity = v ?? 1),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _numberField(
                  hint: 'Dim SqFt',
                  value: item.dimSqft,
                  onChanged: (v) => setState(() => item.dimSqft = v ?? 1),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _laminateGroup({
    required String label,
    required List<MaterialItem> items,
    required VoidCallback onAdd,
    required void Function(int index) onRemove,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                fontSize: 11,
                color: AppColors.accentBlue,
                letterSpacing: 0.4,
              ),
            ),
            const Spacer(),
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: const Icon(
                Icons.add_circle,
                color: AppColors.accentBlue,
                size: 20,
              ),
              onPressed: onAdd,
            ),
          ],
        ),
        ...items.asMap().entries.map((entry) {
          final i = entry.key;
          final item = entry.value;
          return _itemBox(
            indexLabel: 'Item ${i + 1}',
            onRemove: items.length > 1 ? () => onRemove(i) : null,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: _CatalogSearchField(
                        organizationId: widget.organizationId,
                        category: label,
                        hint: 'Brand',
                        initialValue: item.brand,
                        onSelected: (v) => setState(() => item.brand = v),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: _thicknessDropdown(
                        value: double.tryParse(item.thickness ?? ''),
                        onChanged: (v) =>
                            setState(() => item.thickness = v?.toString()),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _numberField(
                        hint: 'Rate (₹)',
                        value: item.rate,
                        onChanged: (v) => setState(() => item.rate = v ?? 0),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _numberField(
                        hint: 'Qty',
                        value: item.quantity,
                        onChanged: (v) =>
                            setState(() => item.quantity = v ?? 1),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _numberField(
                  hint: 'Dim SqFt',
                  value: item.dimSqft,
                  onChanged: (v) => setState(() => item.dimSqft = v ?? 1),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _flatFinishGroup() {
    final items = _currentFlatFinishList();
    final label = _config.finishType ?? 'FINISH';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label.toUpperCase(),
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                fontSize: 11,
                color: AppColors.accentBlue,
                letterSpacing: 0.4,
              ),
            ),
            const Spacer(),
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: const Icon(
                Icons.add_circle,
                color: AppColors.accentBlue,
                size: 20,
              ),
              onPressed: () => setState(() => items.add(FinishFlatItem())),
            ),
          ],
        ),
        ...items.asMap().entries.map((entry) {
          final i = entry.key;
          final item = entry.value;
          return _itemBox(
            indexLabel: '$label ${i + 1}',
            onRemove: items.length > 1
                ? () => setState(() => items.removeAt(i))
                : null,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _numberField(
                        hint: 'Rate (₹)',
                        value: item.rate,
                        onChanged: (v) => setState(() => item.rate = v ?? 0),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _numberField(
                        hint: 'Qty',
                        value: item.quantity,
                        onChanged: (v) =>
                            setState(() => item.quantity = v ?? 1),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _numberField(
                  hint: 'Dim SqFt',
                  value: item.dimSqft,
                  onChanged: (v) => setState(() => item.dimSqft = v ?? 1),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  // ---------------------------------------------------------------------
  // Fittings & Accessories
  // ---------------------------------------------------------------------

  Widget _buildFittingsCard() {
    return _sectionCard(
      title: 'FITTINGS & ACCESSORIES',
      icon: Icons.build_outlined,
      trailing: Text(
        '₹${_config.fittingsTotal.toStringAsFixed(0)}',
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
      child: Column(
        children: [
          ..._config.fittings.asMap().entries.map((entry) {
            final i = entry.key;
            final item = entry.value;
            return _itemBox(
              indexLabel: 'Item ${i + 1}',
              onRemove: () => setState(() => _config.fittings.removeAt(i)),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: _textField(
                          hint: 'Category (e.g. Hinges, Handles)',
                          value: item.category,
                          onChanged: (v) => setState(() => item.category = v),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: _CatalogSearchField(
                          organizationId: widget.organizationId,
                          category: item.category.isEmpty
                              ? 'General'
                              : item.category,
                          hint: 'Brand',
                          initialValue: null,
                          onSelected: (v) => setState(() => item.brandId = v),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _numberField(
                          hint: 'Rate (₹)',
                          value: item.rate,
                          onChanged: (v) => setState(() => item.rate = v ?? 0),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _numberField(
                          hint: 'Qty',
                          value: item.quantity,
                          onChanged: (v) =>
                              setState(() => item.quantity = v ?? 1),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () =>
                  setState(() => _config.fittings.add(FittingItem())),
              icon: const Icon(Icons.add, color: AppColors.accentBlue),
              label: const Text(
                'ADD FITTING',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.accentBlue,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Nails & Glues
  // ---------------------------------------------------------------------

  Widget _buildNailsGluesCard() {
    return _sectionCard(
      title: 'NAILS & GLUES',
      icon: Icons.handyman_outlined,
      trailing: Text(
        '₹${_config.nailsGluesTotal.toStringAsFixed(0)}',
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
      child: Column(
        children: [
          ..._config.nailsAndGlues.asMap().entries.map((entry) {
            final i = entry.key;
            final item = entry.value;
            return _itemBox(
              indexLabel: 'Item ${i + 1}',
              onRemove: () => setState(() => _config.nailsAndGlues.removeAt(i)),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: _textField(
                      hint: 'Item name (e.g. Fevicol, Nails)',
                      value: item.itemName,
                      onChanged: (v) => item.itemName = v,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: _numberField(
                      hint: 'Rate (₹)',
                      value: item.rate,
                      onChanged: (v) => setState(() => item.rate = v ?? 0),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _numberField(
                      hint: 'Qty',
                      value: item.quantity,
                      onChanged: (v) => setState(() => item.quantity = v ?? 1),
                    ),
                  ),
                ],
              ),
            );
          }),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () =>
                  setState(() => _config.nailsAndGlues.add(NailsGlueItem())),
              icon: const Icon(Icons.add, color: AppColors.accentBlue),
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
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Labour Output — real category picker, auto-fills Rate/Day on select.
  // ---------------------------------------------------------------------

  Widget _buildLabourCard() {
    return _sectionCard(
      title: 'LABOUR OUTPUT',
      icon: Icons.groups_outlined,
      trailing: Text(
        '₹${_config.labourTotal.toStringAsFixed(0)}',
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
      child: Column(
        children: [
          _LabourCategoryDropdown(
            organizationId: widget.organizationId,
            selectedId: _config.labour.categoryId,
            onSelected: (id, name, rate) => setState(() {
              _config.labour.categoryId = id;
              _config.labour.categoryName = name;
              _config.labour.rate = rate;
            }),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _numberField(
                  hint: 'Rate / day (₹)',
                  value: _config.labour.rate,
                  onChanged: (v) =>
                      setState(() => _config.labour.rate = v ?? 0),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _intField(
                  hint: 'No. workers',
                  value: _config.labour.noOfPersons,
                  onChanged: (v) =>
                      setState(() => _config.labour.noOfPersons = v ?? 1),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _intField(
                  hint: 'No. days',
                  value: _config.labour.noOfDays,
                  onChanged: (v) =>
                      setState(() => _config.labour.noOfDays = v ?? 1),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Factory / Fabrication Cost
  // ---------------------------------------------------------------------

  Widget _buildFabricationCard() {
    return _sectionCard(
      title: 'FACTORY / FABRICATION COST',
      icon: Icons.factory_outlined,
      child: Row(
        children: [
          Expanded(
            child: _numberField(
              hint: 'Cost / SqFt (₹)',
              value: _config.fabrication.sqftRate,
              onChanged: (v) =>
                  setState(() => _config.fabrication.sqftRate = v ?? 0),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _numberField(
              hint: 'Total area (SqFt)',
              value: _config.fabrication.areaSqft,
              onChanged: (v) =>
                  setState(() => _config.fabrication.areaSqft = v ?? 0),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Totals + Save
  // ---------------------------------------------------------------------

  Widget _buildTotalsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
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
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'TOTAL PROJECT COST',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecond,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '₹${_config.totalProductAmount.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'FINAL RATE (PER SQFT)',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecond,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '₹${_config.finalRatePerSqft.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accentBlue,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accentBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
              onPressed: _saving ? null : _saveMatrix,
              icon: _saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save),
              label: Text(
                _saving ? 'SAVING...' : 'SAVE MATRIX',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Calculation Breakdown
  // ---------------------------------------------------------------------

  Widget _buildBreakdownCard() {
    final rows = <MapEntry<String, double>>[
      MapEntry('Plywood', _config.plywoodTotal),
      MapEntry(
        (_config.finishType == null || _config.finishType == 'Laminate Finish')
            ? 'Inner + Outer Laminate'
            : 'Finish (${_config.finishType})',
        _config.finishTotal,
      ),
      MapEntry('Fittings & Accessories', _config.fittingsTotal),
      MapEntry('Nails & Glues', _config.nailsGluesTotal),
      MapEntry('Labour', _config.labourTotal),
      MapEntry('Factory / Fabrication', _config.fabricationTotal),
    ];

    return _sectionCard(
      title: 'CALCULATION BREAKDOWN',
      icon: Icons.receipt_long_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...rows.map(
            (r) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      r.key,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        color: AppColors.textSecond,
                      ),
                    ),
                  ),
                  Text(
                    '₹${r.value.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Divider(height: 24, color: boxBorder),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'GRAND TOTAL',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '₹${_config.totalProductAmount.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: boxBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: boxBorder),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'FINAL RATE: ',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecond,
                  ),
                ),
                Text(
                  '₹${_config.finalRatePerSqft.toStringAsFixed(0)} / SqFt',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: AppColors.accentBlue,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------
// Reusable searchable catalog field (material Brand dropdowns).
// TODO: point searchCatalog() at your real getMaterialBrand equivalent.
// ---------------------------------------------------------------------

class _CatalogSearchField extends StatefulWidget {
  final String organizationId;
  final String category;
  final String hint;
  final String? initialValue;
  final ValueChanged<String> onSelected;

  const _CatalogSearchField({
    required this.organizationId,
    required this.category,
    required this.hint,
    required this.onSelected,
    this.initialValue,
  });

  @override
  State<_CatalogSearchField> createState() => _CatalogSearchFieldState();
}

class _CatalogSearchFieldState extends State<_CatalogSearchField> {
  static const Color boxBorder = Color(0xFFD6E2FF);

  late final TextEditingController _controller = TextEditingController(
    text: widget.initialValue,
  );
  final LayerLink _link = LayerLink();
  OverlayEntry? _overlayEntry;
  bool _searching = false;

  @override
  void dispose() {
    _removeOverlay();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search(String query) async {
    setState(() => _searching = true);
    final res = await InstantCostCalculatorService.searchCatalog(
      widget.organizationId,
      category: widget.category,
      query: query,
    );
    if (!mounted) return;
    setState(() => _searching = false);
    _showOverlay(res.data ?? []);
  }

  void _showOverlay(List<String> options) {
    _removeOverlay();
    if (options.isEmpty) return;
    final renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;
    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        width: size.width,
        child: CompositedTransformFollower(
          link: _link,
          showWhenUnlinked: false,
          offset: Offset(0, size.height + 4),
          child: Material(
            elevation: 3,
            borderRadius: BorderRadius.circular(8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 180),
              child: ListView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: options.length,
                itemBuilder: (context, i) => ListTile(
                  dense: true,
                  title: Text(
                    options[i],
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
                  ),
                  onTap: () {
                    _controller.text = options[i];
                    widget.onSelected(options[i]);
                    _removeOverlay();
                    setState(() {});
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _link,
      child: TextFormField(
        controller: _controller,
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 13,
          color: AppColors.textPrimary,
        ),
        decoration: InputDecoration(
          hintText: widget.hint,
          hintStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            color: AppColors.textMuted,
          ),
          isDense: true,
          filled: true,
          fillColor: Colors.white,
          suffixIcon: _searching
              ? const Padding(
                  padding: EdgeInsets.all(10),
                  child: SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : (_controller.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(
                          Icons.close,
                          size: 16,
                          color: AppColors.textMuted,
                        ),
                        onPressed: () {
                          _controller.clear();
                          widget.onSelected('');
                          _removeOverlay();
                          setState(() {});
                        },
                      )
                    : const Icon(
                        Icons.arrow_drop_down,
                        color: AppColors.textMuted,
                      )),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 10,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: boxBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: boxBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: AppColors.accentBlue),
          ),
        ),
        onChanged: (v) {
          setState(() {});
          _search(v);
        },
        onTap: () {
          if (_controller.text.isEmpty) _search('');
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------
// Labour category dropdown — lists real categories, auto-fetches salary
// (Rate / day) the moment one is picked.
// TODO: confirm the exact list-endpoint path in InstantCostCalculatorService.getLabourCategories.
// ---------------------------------------------------------------------

class _LabourCategoryDropdown extends StatefulWidget {
  final String organizationId;
  final String? selectedId;
  final void Function(String id, String name, double rate) onSelected;

  const _LabourCategoryDropdown({
    required this.organizationId,
    required this.onSelected,
    this.selectedId,
  });

  @override
  State<_LabourCategoryDropdown> createState() =>
      _LabourCategoryDropdownState();
}

class _LabourCategoryDropdownState extends State<_LabourCategoryDropdown> {
  static const Color boxBorder = Color(0xFFD6E2FF);
  List<Map<String, String>> _categories = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final res = await InstantCostCalculatorService.getLabourCategories(
      widget.organizationId,
    );
    if (!mounted) return;
    setState(() {
      _categories = res.data ?? [];
      _loading = false;
    });
  }

  Future<void> _pick(String id, String name) async {
    widget.onSelected(id, name, 0); // clear rate while fetching
    final res = await InstantCostCalculatorService.getLabourSalary(
      widget.organizationId,
      id,
    );
    if (!mounted) return;
    widget.onSelected(id, name, res.data ?? 0);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const SizedBox(
        height: 40,
        child: Center(
          child: SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    return DropdownButtonFormField<String>(
      value: _categories.any((c) => c['id'] == widget.selectedId)
          ? widget.selectedId
          : null,
      isExpanded: true,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 13,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: 'Labour Category',
        hintStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 12,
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
          borderSide: const BorderSide(color: boxBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: boxBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: AppColors.accentBlue),
        ),
      ),
      items: _categories
          .map(
            (c) =>
                DropdownMenuItem(value: c['id'], child: Text(c['name'] ?? '')),
          )
          .toList(),
      onChanged: (id) {
        final cat = _categories.firstWhere((c) => c['id'] == id);
        _pick(id!, cat['name'] ?? '');
      },
    );
  }
}
