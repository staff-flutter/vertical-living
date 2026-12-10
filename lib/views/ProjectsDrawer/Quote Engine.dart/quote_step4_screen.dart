// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:vertical_living/services/quote/presalesquote.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'quote_stepper_header.dart';
// import 'quote_preview_screen.dart';

// // ─────────────────────────────────────────────────────────────
// //  Models
// // ─────────────────────────────────────────────────────────────

// class FurnitureValuation {
//   final String roomName;
//   final String unitName;
//   final String dimLabel;
//   double price;

//   String materialType;
//   String? masterPlywood;
//   String? masterInnerLaminate;
//   String? masterOuterLaminate;

//   String? unitMaterialType;
//   String? unitPlywood;
//   String? unitInnerLaminate;
//   String? unitOuterLaminate;

//   FurnitureValuation({
//     required this.roomName,
//     required this.unitName,
//     required this.dimLabel,
//     this.price = 0,
//     this.materialType = 'ALL',
//     this.masterPlywood,
//     this.masterInnerLaminate,
//     this.masterOuterLaminate,
//     this.unitMaterialType = 'ALL',
//     this.unitPlywood,
//     this.unitInnerLaminate,
//     this.unitOuterLaminate,
//   });
// }

// // ─────────────────────────────────────────────────────────────
// //  Screen
// // ─────────────────────────────────────────────────────────────

// class QuoteStep4Screen extends StatefulWidget {
//   final Map<String, dynamic> quote;
//   final String organizationId;
//   final Map<String, dynamic> config;
//   final String globalDimType;

//   const QuoteStep4Screen({
//     super.key,
//     required this.quote,
//     required this.organizationId,
//     required this.config,
//     required this.globalDimType,
//   });

//   @override
//   State<QuoteStep4Screen> createState() => _QuoteStep4ScreenState();
// }

// class _QuoteStep4ScreenState extends State<QuoteStep4Screen> {
//   final _profitCtrl = TextEditingController(text: '0');
//   double _globalProfit = 0;

//   late final List<FurnitureValuation> _valuations;

//   // Material lists fetched from API
//   List<String> _materialTypes = ['ALL'];
//   List<String> _plywoodOptions = [];
//   List<String> _innerLaminateOptions = [];
//   List<String> _outerLaminateOptions = [];

//   bool _materialsLoading = true;
//   bool _generating = false;

//   @override
//   void initState() {
//     super.initState();
//     _valuations = _buildValuations();
//     _globalProfit =
//         num.tryParse(
//           widget.quote['globalProfitPercentage']?.toString() ?? '0',
//         )?.toDouble() ??
//         0;
//     _profitCtrl.text = _globalProfit.toStringAsFixed(0);
//     _fetchAllMaterials();
//   }

//   @override
//   void dispose() {
//     _profitCtrl.dispose();
//     super.dispose();
//   }

//   // ── Fetch all three categories in parallel ─────────────────
//   Future<void> _fetchAllMaterials() async {
//     setState(() => _materialsLoading = true);
//     try {
//       final results = await Future.wait([
//         PreSalesQuoteAPIs.getMaterialsByCategory(
//           organizationId: widget.organizationId,
//           categoryName: 'Plywood',
//         ),
//         PreSalesQuoteAPIs.getMaterialsByCategory(
//           organizationId: widget.organizationId,
//           categoryName: 'inner laminate',
//         ),
//         PreSalesQuoteAPIs.getMaterialsByCategory(
//           organizationId: widget.organizationId,
//           categoryName: 'outer laminate',
//         ),
//       ]);

//       // Each item has a 'name' field — extract label strings
//       List<String> _extractNames(List<dynamic> items) =>
//           items.map((e) => (e['name'] ?? e.toString()).toString()).toList();

//       if (mounted) {
//         setState(() {
//           _plywoodOptions = _extractNames(results[0]);
//           _innerLaminateOptions = _extractNames(results[1]);
//           _outerLaminateOptions = _extractNames(results[2]);
//           _materialsLoading = false;
//         });
//       }
//     } catch (e) {
//       debugPrint('Material fetch failed: $e');
//       if (mounted) setState(() => _materialsLoading = false);
//     }
//   }

//   // ── Build valuations from config ───────────────────────────
//   List<FurnitureValuation> _buildValuations() {
//     final list = <FurnitureValuation>[];
//     for (final roomEntry in widget.config.entries) {
//       final roomName = roomEntry.key
//           .toString()
//           .replaceAll('_', ' ')
//           .toUpperCase();
//       final roomData = roomEntry.value;
//       if (roomData is! Map) continue;
//       final items = roomData['items'];
//       if (items is! List) continue;
//       for (final item in items) {
//         final name = (item['name'] ?? '').toString().toUpperCase();
//         final dims = item['dimensions'];
//         String dimLabel = '';
//         if (dims is List && dims.isNotEmpty) {
//           final d = dims.first;
//           final h = d['height'] ?? 0;
//           final w = d['width'] ?? 0;
//           final count = item['count'] ?? 1;
//           dimLabel = '${w}W × ${h}H ft × $count';
//         }
//         list.add(
//           FurnitureValuation(
//             roomName: roomName,
//             unitName: name,
//             dimLabel: dimLabel,
//           ),
//         );
//       }
//     }
//     return list;
//   }

//   double get _grandTotal => _valuations.fold(0.0, (s, v) => s + v.price);

//   String _formatAmount(double v) {
//     if (v == 0) return '₹0';
//     final n = v.toInt();
//     final s = n.toString();
//     if (s.length <= 3) return '₹$s';
//     final last3 = s.substring(s.length - 3);
//     final rest = s.substring(0, s.length - 3);
//     final formatted = rest.replaceAllMapped(
//       RegExp(r'(\d{1,2})(?=(\d{2})+$)'),
//       (m) => '${m[1]},',
//     );
//     return '₹$formatted,$last3';
//   }

//   // ── Generate & save ────────────────────────────────────────
//   Future<void> _generate() async {
//     setState(() => _generating = true);
//     try {
//       final processedConfig = <String, dynamic>{};
//       for (final v in _valuations) {
//         final rk = v.roomName.toLowerCase().replaceAll(' ', '_');
//         processedConfig.putIfAbsent(rk, () => {'items': []});
//         (processedConfig[rk]['items'] as List).add({
//           'name': v.unitName,
//           'materialType': v.unitMaterialType,
//           'plywood': v.unitPlywood,
//           'innerLaminate': v.unitInnerLaminate,
//           'outerLaminate': v.unitOuterLaminate,
//           'price': v.price,
//         });
//       }

//       final updated = await PreSalesQuoteAPIs.updateQuote(
//         quoteId: widget.quote['_id'].toString(),
//         organizationId: widget.organizationId,
//         config: widget.config,
//         totalAmount: _grandTotal,
//         globalProfitPercentage: _globalProfit,
//         globalDimType: widget.globalDimType,
//         status: 'draft',
//       );

//       if (!mounted) return;
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => QuotePreviewScreen(
//             quote: {...widget.quote, ...updated},
//             organizationId: widget.organizationId,
//             processedConfig: processedConfig,
//           ),
//         ),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Failed to generate: $e'),
//           backgroundColor: Colors.red[700],
//           behavior: SnackBarBehavior.floating,
//         ),
//       );
//     } finally {
//       setState(() => _generating = false);
//     }
//   }

//   // ─────────────────────────────────────────────────────────────
//   //  Build
//   // ─────────────────────────────────────────────────────────────
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.bgMain,
//       body: Column(
//         children: [
//           QuoteStepperHeader(
//             quote: widget.quote,
//             currentStep: 4,
//             onBack: () => Navigator.pop(context),
//           ),

//           // ── Page subtitle strip ──────────────────────────
//           Container(
//             width: double.infinity,
//             decoration: const BoxDecoration(gradient: AppColors.gradient),
//             padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text(
//                   'TECHNICAL MAPPING & VALUATION',
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 13,
//                     fontWeight: FontWeight.w700,
//                     letterSpacing: 1.0,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 Text(
//                   'Select materials to see unit pricing',
//                   style: TextStyle(
//                     color: Colors.white.withOpacity(0.75),
//                     fontSize: 11,
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // ── Body ────────────────────────────────────────
//           Expanded(
//             child: _materialsLoading
//                 ? const Center(
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         CircularProgressIndicator(color: AppColors.accentBlue),
//                         SizedBox(height: 14),
//                         Text(
//                           'Loading materials...',
//                           style: TextStyle(
//                             color: AppColors.textMuted,
//                             fontSize: 13,
//                           ),
//                         ),
//                       ],
//                     ),
//                   )
//                 : ListView(
//                     padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
//                     children: [
//                       // Profit margin card
//                       _ProfitMarginCard(
//                         profitCtrl: _profitCtrl,
//                         onChanged: (v) => setState(() => _globalProfit = v),
//                       ),
//                       const SizedBox(height: 16),

//                       // Per-furniture cards
//                       ..._valuations.map(
//                         (v) => _FurnitureValuationCard(
//                           valuation: v,
//                           materialTypes: _materialTypes,
//                           plywoodOptions: _plywoodOptions,
//                           innerLaminateOptions: _innerLaminateOptions,
//                           outerLaminateOptions: _outerLaminateOptions,
//                           formatAmount: _formatAmount,
//                           onChanged: () => setState(() {}),
//                         ),
//                       ),

//                       const SizedBox(height: 100),
//                     ],
//                   ),
//           ),

//           // ── Bottom bar ────────────────────────────────────
//           _BottomBar(
//             grandTotal: _formatAmount(_grandTotal),
//             generating: _generating,
//             onBack: () => Navigator.pop(context),
//             onGenerate: _generate,
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Profit Margin Card
// // ─────────────────────────────────────────────────────────────
// class _ProfitMarginCard extends StatelessWidget {
//   final TextEditingController profitCtrl;
//   final ValueChanged<double> onChanged;

//   const _ProfitMarginCard({required this.profitCtrl, required this.onChanged});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         gradient: const LinearGradient(
//           colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.circular(14),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.accentBlue.withOpacity(0.18),
//             blurRadius: 16,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//       child: Row(
//         children: [
//           // Icon badge
//           Container(
//             width: 40,
//             height: 40,
//             decoration: BoxDecoration(
//               gradient: AppColors.gradient,
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: const Center(
//               child: Icon(Icons.percent_rounded, color: Colors.white, size: 20),
//             ),
//           ),
//           const SizedBox(width: 14),
//           // Labels
//           const Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'GLOBAL VALUATION',
//                   style: TextStyle(
//                     color: Colors.white38,
//                     fontSize: 9,
//                     letterSpacing: 1.2,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//                 SizedBox(height: 3),
//                 Text(
//                   'Profit Margin',
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 14,
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           // Input + % badge
//           Container(
//             width: 70,
//             decoration: BoxDecoration(
//               color: Colors.white.withOpacity(0.08),
//               borderRadius: BorderRadius.circular(8),
//               border: Border.all(color: Colors.white12),
//             ),
//             child: TextField(
//               controller: profitCtrl,
//               keyboardType: const TextInputType.numberWithOptions(
//                 decimal: true,
//               ),
//               inputFormatters: [
//                 FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
//               ],
//               textAlign: TextAlign.center,
//               style: const TextStyle(
//                 color: Colors.white,
//                 fontWeight: FontWeight.w700,
//                 fontSize: 16,
//               ),
//               onChanged: (v) => onChanged(double.tryParse(v) ?? 0),
//               decoration: const InputDecoration(
//                 isDense: true,
//                 contentPadding: EdgeInsets.symmetric(
//                   horizontal: 8,
//                   vertical: 10,
//                 ),
//                 border: InputBorder.none,
//               ),
//             ),
//           ),
//           const SizedBox(width: 8),
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
//             decoration: BoxDecoration(
//               color: AppColors.accentBlue.withOpacity(0.25),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: const Text(
//               '%',
//               style: TextStyle(
//                 color: Colors.white,
//                 fontWeight: FontWeight.w800,
//                 fontSize: 16,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Per-Furniture Valuation Card
// // ─────────────────────────────────────────────────────────────
// class _FurnitureValuationCard extends StatelessWidget {
//   final FurnitureValuation valuation;
//   final List<String> materialTypes;
//   final List<String> plywoodOptions;
//   final List<String> innerLaminateOptions;
//   final List<String> outerLaminateOptions;
//   final String Function(double) formatAmount;
//   final VoidCallback onChanged;

//   const _FurnitureValuationCard({
//     required this.valuation,
//     required this.materialTypes,
//     required this.plywoodOptions,
//     required this.innerLaminateOptions,
//     required this.outerLaminateOptions,
//     required this.formatAmount,
//     required this.onChanged,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 14),
//       decoration: BoxDecoration(
//         color: AppColors.bgSurface,
//         borderRadius: BorderRadius.circular(14),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.accentBlue.withOpacity(0.06),
//             blurRadius: 12,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           // ── Header: room tag + unit name + dim + price ───
//           Container(
//             decoration: const BoxDecoration(
//               gradient: AppColors.gradient,
//               borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
//             ),
//             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
//             child: Row(
//               children: [
//                 // Room pill
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 8,
//                     vertical: 3,
//                   ),
//                   decoration: BoxDecoration(
//                     color: Colors.white.withOpacity(0.2),
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: Text(
//                     valuation.roomName,
//                     style: const TextStyle(
//                       color: Colors.white,
//                       fontSize: 9,
//                       fontWeight: FontWeight.w700,
//                       letterSpacing: 0.4,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: Text(
//                     valuation.unitName,
//                     style: const TextStyle(
//                       color: Colors.white,
//                       fontSize: 13,
//                       fontWeight: FontWeight.w700,
//                     ),
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ),
//                 if (valuation.dimLabel.isNotEmpty) ...[
//                   const SizedBox(width: 8),
//                   Text(
//                     valuation.dimLabel,
//                     style: TextStyle(
//                       color: Colors.white.withOpacity(0.7),
//                       fontSize: 10,
//                     ),
//                   ),
//                 ],
//                 const SizedBox(width: 12),
//                 // Price badge
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 10,
//                     vertical: 4,
//                   ),
//                   decoration: BoxDecoration(
//                     color: valuation.price > 0
//                         ? Colors.white
//                         : Colors.white.withOpacity(0.15),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Text(
//                     formatAmount(valuation.price),
//                     style: TextStyle(
//                       fontSize: 13,
//                       fontWeight: FontWeight.w700,
//                       color: valuation.price > 0
//                           ? AppColors.accentBlue
//                           : Colors.white,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // ── Bulk-apply section ───────────────────────────
//           Padding(
//             padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   children: [
//                     Container(
//                       width: 3,
//                       height: 14,
//                       decoration: BoxDecoration(
//                         color: AppColors.accentBlue,
//                         borderRadius: BorderRadius.circular(2),
//                       ),
//                     ),
//                     const SizedBox(width: 8),
//                     const Text(
//                       'BULK APPLY TO ALL UNITS',
//                       style: TextStyle(
//                         fontSize: 9,
//                         fontWeight: FontWeight.w700,
//                         color: AppColors.textMuted,
//                         letterSpacing: 0.6,
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 10),
//                 _ThreeDropdownRow(
//                   label1: 'PLYWOOD',
//                   label2: 'INNER LAMINATE',
//                   label3: 'OUTER LAMINATE',
//                   value1: valuation.masterPlywood,
//                   value2: valuation.masterInnerLaminate,
//                   value3: valuation.masterOuterLaminate,
//                   options1: plywoodOptions,
//                   options2: innerLaminateOptions,
//                   options3: outerLaminateOptions,
//                   onChanged1: (v) {
//                     valuation.masterPlywood = v;
//                     valuation.unitPlywood = v;
//                     onChanged();
//                   },
//                   onChanged2: (v) {
//                     valuation.masterInnerLaminate = v;
//                     valuation.unitInnerLaminate = v;
//                     onChanged();
//                   },
//                   onChanged3: (v) {
//                     valuation.masterOuterLaminate = v;
//                     valuation.unitOuterLaminate = v;
//                     onChanged();
//                   },
//                 ),
//               ],
//             ),
//           ),

//           // ── Divider ──────────────────────────────────────
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
//             child: Row(
//               children: [
//                 Container(
//                   width: 3,
//                   height: 14,
//                   decoration: BoxDecoration(
//                     color: const Color(0xFF22C55E),
//                     borderRadius: BorderRadius.circular(2),
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 const Text(
//                   'UNIT OVERRIDE',
//                   style: TextStyle(
//                     fontSize: 9,
//                     fontWeight: FontWeight.w700,
//                     color: AppColors.textMuted,
//                     letterSpacing: 0.6,
//                   ),
//                 ),
//                 const Spacer(),
//                 // Material type pill
//                 _MaterialTypePill(
//                   value: valuation.unitMaterialType ?? 'ALL',
//                   options: materialTypes,
//                   onChanged: (v) {
//                     valuation.unitMaterialType = v;
//                     onChanged();
//                   },
//                 ),
//               ],
//             ),
//           ),

//           // ── Unit-level overrides ─────────────────────────
//           Padding(
//             padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
//             child: _ThreeDropdownRow(
//               label1: 'PLYWOOD',
//               label2: 'INNER LAMINATE',
//               label3: 'OUTER LAMINATE',
//               value1: valuation.unitPlywood,
//               value2: valuation.unitInnerLaminate,
//               value3: valuation.unitOuterLaminate,
//               options1: plywoodOptions,
//               options2: innerLaminateOptions,
//               options3: outerLaminateOptions,
//               onChanged1: (v) {
//                 valuation.unitPlywood = v;
//                 onChanged();
//               },
//               onChanged2: (v) {
//                 valuation.unitInnerLaminate = v;
//                 onChanged();
//               },
//               onChanged3: (v) {
//                 valuation.unitOuterLaminate = v;
//                 onChanged();
//               },
//               accent: const Color(0xFF22C55E),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Material Type Pill Selector
// // ─────────────────────────────────────────────────────────────
// class _MaterialTypePill extends StatelessWidget {
//   final String value;
//   final List<String> options;
//   final ValueChanged<String> onChanged;

//   const _MaterialTypePill({
//     required this.value,
//     required this.options,
//     required this.onChanged,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
//       decoration: BoxDecoration(
//         color: AppColors.bgItem,
//         borderRadius: BorderRadius.circular(20),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: options.map((o) {
//           final active = value == o;
//           return GestureDetector(
//             onTap: () => onChanged(o),
//             child: AnimatedContainer(
//               duration: const Duration(milliseconds: 150),
//               padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//               decoration: BoxDecoration(
//                 color: active ? AppColors.accentBlue : Colors.transparent,
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: Text(
//                 o,
//                 style: TextStyle(
//                   fontSize: 9,
//                   fontWeight: FontWeight.w700,
//                   color: active ? Colors.white : AppColors.textMuted,
//                 ),
//               ),
//             ),
//           );
//         }).toList(),
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Three-column dropdown row
// // ─────────────────────────────────────────────────────────────
// class _ThreeDropdownRow extends StatelessWidget {
//   final String label1, label2, label3;
//   final String? value1, value2, value3;
//   final List<String> options1, options2, options3;
//   final ValueChanged<String?>? onChanged1, onChanged2, onChanged3;
//   final Color accent;

//   const _ThreeDropdownRow({
//     required this.label1,
//     required this.label2,
//     required this.label3,
//     this.value1,
//     this.value2,
//     this.value3,
//     required this.options1,
//     required this.options2,
//     required this.options3,
//     this.onChanged1,
//     this.onChanged2,
//     this.onChanged3,
//     this.accent = AppColors.accentBlue,
//   });

//   @override
//   Widget build(BuildContext context) {
//     if (options1.isEmpty && options2.isEmpty && options3.isEmpty) {
//       return const _EmptyMaterialsHint();
//     }
//     return Row(
//       children: [
//         Expanded(
//           child: _LabeledDropdown(
//             label: label1,
//             value: value1,
//             options: options1,
//             onChanged: onChanged1,
//             accentColor: accent,
//           ),
//         ),
//         const SizedBox(width: 8),
//         Expanded(
//           child: _LabeledDropdown(
//             label: label2,
//             value: value2,
//             options: options2,
//             onChanged: onChanged2,
//             accentColor: accent,
//           ),
//         ),
//         const SizedBox(width: 8),
//         Expanded(
//           child: _LabeledDropdown(
//             label: label3,
//             value: value3,
//             options: options3,
//             onChanged: onChanged3,
//             accentColor: accent,
//           ),
//         ),
//       ],
//     );
//   }
// }

// class _EmptyMaterialsHint extends StatelessWidget {
//   const _EmptyMaterialsHint();

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(vertical: 10),
//       child: const Row(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(Icons.info_outline, size: 14, color: AppColors.textMuted),
//           SizedBox(width: 6),
//           Text(
//             'No materials found for this category',
//             style: TextStyle(fontSize: 11, color: AppColors.textMuted),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Labeled Dropdown
// // ─────────────────────────────────────────────────────────────
// class _LabeledDropdown extends StatelessWidget {
//   final String label;
//   final String? value;
//   final List<String> options;
//   final ValueChanged<String?>? onChanged;
//   final Color accentColor;

//   const _LabeledDropdown({
//     required this.label,
//     this.value,
//     required this.options,
//     this.onChanged,
//     this.accentColor = AppColors.accentBlue,
//   });

//   @override
//   Widget build(BuildContext context) {
//     if (options.isEmpty) {
//       return const SizedBox.shrink();
//     }

//     final safeValue = (value != null && options.contains(value))
//         ? value
//         : options.first;

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Text(
//           label,
//           style: TextStyle(
//             fontSize: 8,
//             fontWeight: FontWeight.w700,
//             color: accentColor,
//             letterSpacing: 0.5,
//           ),
//         ),
//         const SizedBox(height: 4),
//         Container(
//           decoration: BoxDecoration(
//             color: AppColors.bgCard,
//             borderRadius: BorderRadius.circular(8),
//             border: Border.all(color: const Color(0xFFE2E8F0)),
//           ),
//           child: DropdownButtonHideUnderline(
//             child: DropdownButton<String>(
//               value: safeValue,
//               isExpanded: true,
//               isDense: true,
//               icon: const Icon(
//                 Icons.keyboard_arrow_down_rounded,
//                 size: 15,
//                 color: AppColors.textMuted,
//               ),
//               padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
//               borderRadius: BorderRadius.circular(8),
//               items: options
//                   .map(
//                     (o) => DropdownMenuItem(
//                       value: o,
//                       child: Text(
//                         o,
//                         style: const TextStyle(
//                           fontSize: 10,
//                           color: AppColors.textPrimary,
//                         ),
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                     ),
//                   )
//                   .toList(),
//               onChanged: onChanged,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Bottom Bar
// // ─────────────────────────────────────────────────────────────
// class _BottomBar extends StatelessWidget {
//   final String grandTotal;
//   final bool generating;
//   final VoidCallback onBack;
//   final VoidCallback onGenerate;

//   const _BottomBar({
//     required this.grandTotal,
//     required this.generating,
//     required this.onBack,
//     required this.onGenerate,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: AppColors.bgSurface,
//       padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
//       child: Row(
//         children: [
//           // Grand total
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               const Text(
//                 'GRAND TOTAL',
//                 style: TextStyle(
//                   fontSize: 9,
//                   color: AppColors.textMuted,
//                   fontWeight: FontWeight.w600,
//                   letterSpacing: 0.8,
//                 ),
//               ),
//               Text(
//                 grandTotal,
//                 style: const TextStyle(
//                   fontSize: 20,
//                   fontWeight: FontWeight.w800,
//                   color: AppColors.textPrimary,
//                 ),
//               ),
//             ],
//           ),
//           const Spacer(),
//           OutlinedButton(
//             onPressed: generating ? null : onBack,
//             style: OutlinedButton.styleFrom(
//               padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//               side: const BorderSide(color: Color(0xFFE2E8F0)),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(10),
//               ),
//             ),
//             child: const Text(
//               'BACK',
//               style: TextStyle(
//                 color: AppColors.textSecond,
//                 fontWeight: FontWeight.w600,
//                 fontSize: 12,
//               ),
//             ),
//           ),
//           const SizedBox(width: 10),
//           DecoratedBox(
//             decoration: BoxDecoration(
//               gradient: generating ? null : AppColors.gradient,
//               color: generating ? AppColors.accentBlue.withOpacity(0.4) : null,
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: ElevatedButton(
//               onPressed: generating ? null : onGenerate,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.transparent,
//                 shadowColor: Colors.transparent,
//                 foregroundColor: Colors.white,
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 22,
//                   vertical: 12,
//                 ),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//               ),
//               child: generating
//                   ? const SizedBox(
//                       width: 18,
//                       height: 18,
//                       child: CircularProgressIndicator(
//                         strokeWidth: 2,
//                         color: Colors.white,
//                       ),
//                     )
//                   : const Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Text(
//                           'Generate Quote',
//                           style: TextStyle(
//                             fontWeight: FontWeight.w700,
//                             fontSize: 13,
//                           ),
//                         ),
//                         SizedBox(width: 6),
//                         Icon(Icons.chevron_right_rounded, size: 18),
//                       ],
//                     ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:vertical_living/services/quote/presalesquote.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'material_brand.dart';
// import 'quote_stepper_header.dart';
// import 'quote_preview_screen.dart';

// // ─────────────────────────────────────────────────────────────
// //  Models
// // ─────────────────────────────────────────────────────────────

// /// One furniture instance inside a group (e.g. one "Wardrobe" in
// /// Master Bedroom). Mirrors a single entry of the web's `groupedUnits[label]`
// /// array — { roomId, rIdx, prodId, pIdx, details, name }.
// class UnitEntry {
//   final String roomName;
//   final String unitName; // furniture label, e.g. "Wardrobe"
//   final double h;
//   final double w;
//   final int count;

//   // Per-unit overrides (mirrors `details.plywoodId/plywoodType/...` on web)
//   String? plywoodId;
//   String? plywoodName;
//   double plywoodCost = 0; // resolved rate for THIS unit's dimensions
//   String plywoodType; // material type filter, defaults to group's type

//   String? innerId;
//   String? innerName;
//   double innerCost = 0;

//   String? outerId;
//   String? outerName;
//   double outerCost = 0;

//   UnitEntry({
//     required this.roomName,
//     required this.unitName,
//     required this.h,
//     required this.w,
//     required this.count,
//     this.plywoodType = 'all',
//   });

//   /// price = (h*w) * plywoodCost * (1 + margin/100)
//   /// Mirrors web exactly: only plywoodCost feeds price, inner/outer do not.
//   double price(double effectiveMarginPercent) {
//     final area = h * w;
//     final multiplier = 1 + (effectiveMarginPercent / 100);
//     return area * plywoodCost * multiplier;
//   }
// }

// /// A group of units sharing the same furniture label (e.g. all "Wardrobe"
// /// units across every room). Mirrors web's `groupedUnits[label]` plus the
// /// per-group plywood fetch + margin state from `CategoryMaterialGroup`.
// class FurnitureGroup {
//   final String label; // e.g. "Wardrobe"
//   final List<UnitEntry> units;

//   List<MaterialBrand> plywoodOptions = [];
//   bool plywoodLoading = true;

//   String masterMaterialType = 'all';
//   double? marginOverride; // null => falls back to global margin

//   FurnitureGroup({required this.label, required this.units});

//   double effectiveMargin(double globalMargin) => marginOverride ?? globalMargin;

//   List<MaterialBrand> get filteredPlywoodOptions {
//     if (masterMaterialType == 'all') return plywoodOptions;
//     return plywoodOptions
//         .where(
//           (b) =>
//               b.materialType.toLowerCase() == masterMaterialType.toLowerCase(),
//         )
//         .toList();
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Screen
// // ─────────────────────────────────────────────────────────────

// class QuoteStep4Screen extends StatefulWidget {
//   final Map<String, dynamic> quote;
//   final String organizationId;
//   final Map<String, dynamic> config;
//   final String globalDimType;

//   const QuoteStep4Screen({
//     super.key,
//     required this.quote,
//     required this.organizationId,
//     required this.config,
//     required this.globalDimType,
//   });

//   @override
//   State<QuoteStep4Screen> createState() => _QuoteStep4ScreenState();
// }

// class _QuoteStep4ScreenState extends State<QuoteStep4Screen> {
//   final _profitCtrl = TextEditingController(text: '0');
//   double _globalProfit = 0;

//   late final List<FurnitureGroup> _groups;

//   // Shared across all groups (fetched once) — mirrors web's top-level
//   // innerOptions/outerOptions in PreSalesQuoteStep4.
//   List<MaterialBrand> _innerOptions = [];
//   List<MaterialBrand> _outerOptions = [];

//   static const List<String> _materialTypeOptions = [
//     'all',
//     'commercial',
//     'marine',
//   ];

//   bool _loading = true;
//   bool _generating = false;

//   @override
//   void initState() {
//     super.initState();
//     debugPrint('=== INCOMING widget.quote[config] ===');
//     debugPrint(widget.quote['config'].toString());
//     _groups = _buildGroupsFromConfig();
//     _globalProfit =
//         num.tryParse(
//           widget.quote['globalProfitPercentage']?.toString() ?? '0',
//         )?.toDouble() ??
//         0;
//     _profitCtrl.text = _globalProfit.toStringAsFixed(0);
//     _fetchAllMaterials();
//   }

//   @override
//   void dispose() {
//     _profitCtrl.dispose();
//     super.dispose();
//   }

//   // ── Build furniture groups from config ─────────────────────
//   // Mirrors web's `groupedUnits` useMemo: group by furniture label
//   // (productDef.label), collecting every instance across every room.
//   List<FurnitureGroup> _buildGroupsFromConfig() {
//     final Map<String, List<UnitEntry>> grouped = {};

//     for (final roomEntry in widget.config.entries) {
//       final roomName = roomEntry.key
//           .toString()
//           .replaceAll('_', ' ')
//           .toUpperCase();
//       final roomData = roomEntry.value;
//       if (roomData is! Map) continue;
//       final items = roomData['items'];
//       if (items is! List) continue;

//       for (final item in items) {
//         final name = (item['name'] ?? '').toString();
//         if (name.isEmpty) continue;
//         final dims = item['dimensions'];
//         final count = (item['count'] as num?)?.toInt() ?? 1;

//         if (dims is List && dims.isNotEmpty) {
//           for (final d in dims) {
//             final h = (d['height'] as num?)?.toDouble() ?? 0;
//             final w = (d['width'] as num?)?.toDouble() ?? 0;
//             grouped
//                 .putIfAbsent(name, () => [])
//                 .add(
//                   UnitEntry(
//                     roomName: roomName,
//                     unitName: name,
//                     h: h,
//                     w: w,
//                     count: count,
//                   ),
//                 );
//           }
//         } else {
//           grouped
//               .putIfAbsent(name, () => [])
//               .add(
//                 UnitEntry(
//                   roomName: roomName,
//                   unitName: name,
//                   h: 0,
//                   w: 0,
//                   count: count,
//                 ),
//               );
//         }
//       }
//     }

//     return grouped.entries
//         .map((e) => FurnitureGroup(label: e.key, units: e.value))
//         .toList();
//   }

//   // ── Fetch materials: per-group plywood + shared inner/outer ─
//   // Mirrors web exactly:
//   //   - innerLaminate / outerLaminate fetched ONCE, globally
//   //   - plywood fetched ONCE PER GROUP LABEL (e.g. "Wardrobe", "TV Unit")
//   Future<void> _fetchAllMaterials() async {
//     setState(() => _loading = true);
//     try {
//       final globalResults = await Future.wait([
//         PreSalesQuoteAPIs.getMaterialsByCategory(
//           organizationId: widget.organizationId,
//           categoryName: 'inner laminate',
//         ),
//         PreSalesQuoteAPIs.getMaterialsByCategory(
//           organizationId: widget.organizationId,
//           categoryName: 'outer laminate',
//         ),
//       ]);

//       _innerOptions = globalResults[0].map(MaterialBrand.fromJson).toList();
//       _outerOptions = globalResults[1].map(MaterialBrand.fromJson).toList();

//       // One plywood fetch per furniture-group label, in parallel.
//       await Future.wait(
//         _groups.map((group) async {
//           try {
//             final raw = await PreSalesQuoteAPIs.getMaterialsByCategory(
//               organizationId: widget.organizationId,
//               categoryName: group.label,
//             );
//             group.plywoodOptions = raw.map(MaterialBrand.fromJson).toList();
//           } catch (e) {
//             debugPrint('Plywood fetch failed for group "${group.label}": $e');
//             group.plywoodOptions = [];
//           } finally {
//             group.plywoodLoading = false;
//           }
//         }),
//       );

//       if (mounted) setState(() => _loading = false);
//     } catch (e) {
//       debugPrint('Material fetch failed: $e');
//       if (mounted) {
//         setState(() {
//           for (final g in _groups) {
//             g.plywoodLoading = false;
//           }
//           _loading = false;
//         });
//       }
//     }
//   }

//   // ── Apply a plywood brand to every unit in a group ──────────
//   // Mirrors web's master plywood `onChange` in CategoryMaterialGroup:
//   // resolves the dimension-matched rate PER UNIT (since each unit may
//   // have different H×W), not a single flat rate for the whole group.
//   void _applyPlywoodToGroup(FurnitureGroup group, MaterialBrand brand) {
//     for (final unit in group.units) {
//       final result = getDynamicRate(brand.data, unit.h, unit.w);
//       unit.plywoodId = brand.id;
//       unit.plywoodName = brand.name;
//       unit.plywoodCost = result.rate;
//     }
//     setState(() {});
//   }

//   void _applyPlywoodToUnit(UnitEntry unit, MaterialBrand brand) {
//     final result = getDynamicRate(brand.data, unit.h, unit.w);
//     unit.plywoodId = brand.id;
//     unit.plywoodName = brand.name;
//     unit.plywoodCost = result.rate;
//     setState(() {});
//   }

//   void _applyInnerToGroup(FurnitureGroup group, MaterialBrand brand) {
//     for (final unit in group.units) {
//       unit.innerId = brand.id;
//       unit.innerName = brand.name;
//       unit.innerCost = brand.cost;
//     }
//     setState(() {});
//   }

//   void _applyOuterToGroup(FurnitureGroup group, MaterialBrand brand) {
//     for (final unit in group.units) {
//       unit.outerId = brand.id;
//       unit.outerName = brand.name;
//       unit.outerCost = brand.cost;
//     }
//     setState(() {});
//   }

//   // ── Global margin change cascades into existing group overrides ─
//   // Mirrors web: editing the global % loops every group that already has
//   // an override and resets it to the new global value too.
//   void _onGlobalMarginChanged(double value) {
//     setState(() {
//       _globalProfit = value;
//       for (final g in _groups) {
//         if (g.marginOverride != null) g.marginOverride = value;
//       }
//     });
//   }

//   double get _grandTotal {
//     double total = 0;
//     for (final g in _groups) {
//       final margin = g.effectiveMargin(_globalProfit);
//       for (final u in g.units) {
//         total += u.price(margin);
//       }
//     }
//     return total;
//   }

//   String _formatAmount(double v) {
//     if (v == 0) return '₹0';
//     final n = v.round();
//     final s = n.toString();
//     if (s.length <= 3) return '₹$s';
//     final last3 = s.substring(s.length - 3);
//     final rest = s.substring(0, s.length - 3);
//     final formatted = rest.replaceAllMapped(
//       RegExp(r'(\d{1,2})(?=(\d{2})+$)'),
//       (m) => '${m[1]},',
//     );
//     return '₹$formatted,$last3';
//   }

//   // ── Generate & save ────────────────────────────────────────
//   Future<void> _generate() async {
//     setState(() => _generating = true);
//     try {
//       final processedConfig = <String, dynamic>{};
//       for (final g in _groups) {
//         final margin = g.effectiveMargin(_globalProfit);
//         for (final u in g.units) {
//           final rk = u.roomName.toLowerCase().replaceAll(' ', '_');
//           processedConfig.putIfAbsent(rk, () => {'items': []});
//           (processedConfig[rk]['items'] as List).add({
//             'name': u.unitName,
//             'h': u.h,
//             'w': u.w,
//             'count': u.count,
//             'plywoodId': u.plywoodId,
//             'plywoodName': u.plywoodName,
//             'plywoodCost': u.plywoodCost,
//             'innerId': u.innerId,
//             'innerName': u.innerName,
//             'innerCost': u.innerCost,
//             'outerId': u.outerId,
//             'outerName': u.outerName,
//             'outerCost': u.outerCost,
//             'profitPercentage': margin,
//             'productTotal': u.price(margin),
//           });
//         }
//       }

//       final updated = await PreSalesQuoteAPIs.updateQuote(
//         quoteId: widget.quote['_id'].toString(),
//         organizationId: widget.organizationId,
//         config: processedConfig, // ← change widget.config to processedConfig
//         totalAmount: _grandTotal,
//         globalProfitPercentage: _globalProfit,
//         globalDimType: widget.globalDimType,
//         status: 'draft',
//       );

//       if (!mounted) return;
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => QuotePreviewScreen(
//             quote: {...widget.quote, ...updated},
//             organizationId: widget.organizationId,
//             processedConfig: processedConfig,
//           ),
//         ),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Failed to generate: $e'),
//           backgroundColor: Colors.red[700],
//           behavior: SnackBarBehavior.floating,
//         ),
//       );
//     } finally {
//       setState(() => _generating = false);
//     }
//   }

//   // ─────────────────────────────────────────────────────────────
//   //  Build
//   // ─────────────────────────────────────────────────────────────
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.bgMain,
//       body: Column(
//         children: [
//           QuoteStepperHeader(
//             quote: widget.quote,
//             currentStep: 4,
//             onBack: () => Navigator.pop(context),
//           ),

//           Container(
//             width: double.infinity,
//             decoration: const BoxDecoration(gradient: AppColors.gradient),
//             padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text(
//                   'TECHNICAL MAPPING & VALUATION',
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 13,
//                     fontWeight: FontWeight.w700,
//                     letterSpacing: 1.0,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 Text(
//                   'Select materials to see live unit pricing',
//                   style: TextStyle(
//                     color: Colors.white.withOpacity(0.75),
//                     fontSize: 11,
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           Expanded(
//             child: _loading
//                 ? const Center(
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         CircularProgressIndicator(color: AppColors.accentBlue),
//                         SizedBox(height: 14),
//                         Text(
//                           'Loading materials...',
//                           style: TextStyle(
//                             color: AppColors.textMuted,
//                             fontSize: 13,
//                           ),
//                         ),
//                       ],
//                     ),
//                   )
//                 : ListView(
//                     padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
//                     children: [
//                       _ProfitMarginCard(
//                         profitCtrl: _profitCtrl,
//                         onChanged: _onGlobalMarginChanged,
//                       ),
//                       const SizedBox(height: 20),

//                       ..._groups.map(
//                         (g) => _FurnitureGroupCard(
//                           group: g,
//                           globalMargin: _globalProfit,
//                           innerOptions: _innerOptions,
//                           outerOptions: _outerOptions,
//                           materialTypeOptions: _materialTypeOptions,
//                           formatAmount: _formatAmount,
//                           onApplyPlywoodToGroup: (brand) =>
//                               _applyPlywoodToGroup(g, brand),
//                           onApplyInnerToGroup: (brand) =>
//                               _applyInnerToGroup(g, brand),
//                           onApplyOuterToGroup: (brand) =>
//                               _applyOuterToGroup(g, brand),
//                           onApplyPlywoodToUnit: _applyPlywoodToUnit,
//                           onGroupMaterialTypeChanged: (type) {
//                             setState(() {
//                               g.masterMaterialType = type;
//                               for (final u in g.units) {
//                                 u.plywoodType = type;
//                                 u.plywoodId = null;
//                                 u.plywoodName = null;
//                                 u.plywoodCost = 0;
//                               }
//                             });
//                           },
//                           onUnitMaterialTypeChanged: (unit, type) {
//                             setState(() {
//                               unit.plywoodType = type;
//                               unit.plywoodId = null;
//                               unit.plywoodName = null;
//                               unit.plywoodCost = 0;
//                             });
//                           },
//                           onGroupMarginChanged: (value) {
//                             setState(() => g.marginOverride = value);
//                           },
//                           onAnyChange: () => setState(() {}),
//                         ),
//                       ),

//                       const SizedBox(height: 100),
//                     ],
//                   ),
//           ),

//           _BottomBar(
//             grandTotal: _formatAmount(_grandTotal),
//             generating: _generating,
//             onBack: () => Navigator.pop(context),
//             onGenerate: _generate,
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Global Profit Margin Card  (unchanged visually from before)
// // ─────────────────────────────────────────────────────────────
// class _ProfitMarginCard extends StatelessWidget {
//   final TextEditingController profitCtrl;
//   final ValueChanged<double> onChanged;

//   const _ProfitMarginCard({required this.profitCtrl, required this.onChanged});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         gradient: const LinearGradient(
//           colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.circular(14),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.accentBlue.withOpacity(0.18),
//             blurRadius: 16,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//       child: Row(
//         children: [
//           Container(
//             width: 40,
//             height: 40,
//             decoration: BoxDecoration(
//               gradient: AppColors.gradient,
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: const Center(
//               child: Icon(Icons.percent_rounded, color: Colors.white, size: 20),
//             ),
//           ),
//           const SizedBox(width: 14),
//           const Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'GLOBAL VALUATION',
//                   style: TextStyle(
//                     color: Colors.white38,
//                     fontSize: 9,
//                     letterSpacing: 1.2,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//                 SizedBox(height: 3),
//                 Text(
//                   'Profit Margin',
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 14,
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Container(
//             width: 70,
//             decoration: BoxDecoration(
//               color: Colors.white.withOpacity(0.08),
//               borderRadius: BorderRadius.circular(8),
//               border: Border.all(color: Colors.white12),
//             ),
//             child: TextField(
//               controller: profitCtrl,
//               keyboardType: const TextInputType.numberWithOptions(
//                 decimal: true,
//               ),
//               inputFormatters: [
//                 FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
//               ],
//               textAlign: TextAlign.center,
//               style: const TextStyle(
//                 color: Colors.white,
//                 fontWeight: FontWeight.w700,
//                 fontSize: 16,
//               ),
//               onChanged: (v) => onChanged(double.tryParse(v) ?? 0),
//               decoration: const InputDecoration(
//                 isDense: true,
//                 contentPadding: EdgeInsets.symmetric(
//                   horizontal: 8,
//                   vertical: 10,
//                 ),
//                 border: InputBorder.none,
//               ),
//             ),
//           ),
//           const SizedBox(width: 8),
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
//             decoration: BoxDecoration(
//               color: AppColors.accentBlue.withOpacity(0.25),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: const Text(
//               '%',
//               style: TextStyle(
//                 color: Colors.white,
//                 fontWeight: FontWeight.w800,
//                 fontSize: 16,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Furniture Group Card
// //  (one card per furniture label — Wardrobe, TV Unit, etc.)
// //  Mirrors web's <CategoryMaterialGroup>: master selectors at top,
// //  then one row per individual unit below.
// // ─────────────────────────────────────────────────────────────
// class _FurnitureGroupCard extends StatelessWidget {
//   final FurnitureGroup group;
//   final double globalMargin;
//   final List<MaterialBrand> innerOptions;
//   final List<MaterialBrand> outerOptions;
//   final List<String> materialTypeOptions;
//   final String Function(double) formatAmount;

//   final ValueChanged<MaterialBrand> onApplyPlywoodToGroup;
//   final ValueChanged<MaterialBrand> onApplyInnerToGroup;
//   final ValueChanged<MaterialBrand> onApplyOuterToGroup;
//   final void Function(UnitEntry, MaterialBrand) onApplyPlywoodToUnit;
//   final ValueChanged<String> onGroupMaterialTypeChanged;
//   final void Function(UnitEntry, String) onUnitMaterialTypeChanged;
//   final ValueChanged<double> onGroupMarginChanged;
//   final VoidCallback onAnyChange;

//   const _FurnitureGroupCard({
//     required this.group,
//     required this.globalMargin,
//     required this.innerOptions,
//     required this.outerOptions,
//     required this.materialTypeOptions,
//     required this.formatAmount,
//     required this.onApplyPlywoodToGroup,
//     required this.onApplyInnerToGroup,
//     required this.onApplyOuterToGroup,
//     required this.onApplyPlywoodToUnit,
//     required this.onGroupMaterialTypeChanged,
//     required this.onUnitMaterialTypeChanged,
//     required this.onGroupMarginChanged,
//     required this.onAnyChange,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final effectiveMargin = group.effectiveMargin(globalMargin);

//     return Container(
//       margin: const EdgeInsets.only(bottom: 20),
//       decoration: BoxDecoration(
//         color: AppColors.bgSurface,
//         borderRadius: BorderRadius.circular(16),
//         border: const Border(
//           left: BorderSide(color: AppColors.accentBlue, width: 5),
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.accentBlue.withOpacity(0.08),
//             blurRadius: 14,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // ── Group header ─────────────────────────────────
//           Padding(
//             padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         group.label.toUpperCase(),
//                         style: const TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.w800,
//                           color: AppColors.textPrimary,
//                         ),
//                       ),
//                       const SizedBox(height: 2),
//                       Text(
//                         'Bulk update ${group.label} units (${group.units.length})',
//                         style: const TextStyle(
//                           fontSize: 10,
//                           color: AppColors.textMuted,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // ── Master selector row ──────────────────────────
//           Padding(
//             padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
//             child: group.plywoodLoading
//                 ? const Padding(
//                     padding: EdgeInsets.symmetric(vertical: 8),
//                     child: Row(
//                       children: [
//                         SizedBox(
//                           width: 14,
//                           height: 14,
//                           child: CircularProgressIndicator(
//                             strokeWidth: 2,
//                             color: AppColors.accentBlue,
//                           ),
//                         ),
//                         SizedBox(width: 8),
//                         Text(
//                           'Loading plywood options...',
//                           style: TextStyle(
//                             fontSize: 11,
//                             color: AppColors.textMuted,
//                           ),
//                         ),
//                       ],
//                     ),
//                   )
//                 : Wrap(
//                     spacing: 10,
//                     runSpacing: 10,
//                     children: [
//                       _MaterialTypeDropdown(
//                         value: group.masterMaterialType,
//                         options: materialTypeOptions,
//                         onChanged: onGroupMaterialTypeChanged,
//                       ),
//                       _MasterBrandDropdown(
//                         label: 'Plywood',
//                         accent: AppColors.accentBlue,
//                         options: group.filteredPlywoodOptions,
//                         sampleUnit: group.units.isNotEmpty
//                             ? group.units.first
//                             : null,
//                         onSelected: onApplyPlywoodToGroup,
//                       ),
//                       _MasterBrandDropdown(
//                         label: 'Inner Laminate',
//                         accent: const Color(0xFF22C55E),
//                         options: innerOptions,
//                         sampleUnit: null,
//                         onSelected: onApplyInnerToGroup,
//                       ),
//                       _MasterBrandDropdown(
//                         label: 'Outer Laminate',
//                         accent: const Color(0xFFF97316),
//                         options: outerOptions,
//                         sampleUnit: null,
//                         onSelected: onApplyOuterToGroup,
//                       ),
//                       _GroupMarginField(
//                         value: effectiveMargin,
//                         onChanged: onGroupMarginChanged,
//                       ),
//                     ],
//                   ),
//           ),

//           const Divider(height: 1, color: Color(0xFFE2E8F0)),

//           // ── Individual unit rows ─────────────────────────
//           ...group.units.map(
//             (unit) => _UnitRow(
//               unit: unit,
//               margin: effectiveMargin,
//               plywoodOptionsForType: group.plywoodOptions
//                   .where(
//                     (b) =>
//                         unit.plywoodType == 'all' ||
//                         b.materialType.toLowerCase() ==
//                             unit.plywoodType.toLowerCase(),
//                   )
//                   .toList(),
//               innerOptions: innerOptions,
//               outerOptions: outerOptions,
//               materialTypeOptions: materialTypeOptions,
//               formatAmount: formatAmount,
//               onPlywoodSelected: (brand) => onApplyPlywoodToUnit(unit, brand),
//               onMaterialTypeChanged: (type) =>
//                   onUnitMaterialTypeChanged(unit, type),
//               onAnyChange: onAnyChange,
//             ),
//           ),
//           const SizedBox(height: 8),
//         ],
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Material type dropdown (group-level)
// // ─────────────────────────────────────────────────────────────
// class _MaterialTypeDropdown extends StatelessWidget {
//   final String value;
//   final List<String> options;
//   final ValueChanged<String> onChanged;

//   const _MaterialTypeDropdown({
//     required this.value,
//     required this.options,
//     required this.onChanged,
//   });

//   String _label(String o) => o.length <= 3
//       ? o.toUpperCase()
//       : '${o[0].toUpperCase()}${o.substring(1)}';

//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       width: 130,
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           const Text(
//             'MATERIAL TYPE',
//             style: TextStyle(
//               fontSize: 8,
//               fontWeight: FontWeight.w700,
//               color: Colors.amber,
//               letterSpacing: 0.5,
//             ),
//           ),
//           const SizedBox(height: 4),
//           Container(
//             decoration: BoxDecoration(
//               color: AppColors.bgCard,
//               borderRadius: BorderRadius.circular(8),
//               border: Border.all(color: const Color(0xFFE2E8F0)),
//             ),
//             child: DropdownButtonHideUnderline(
//               child: DropdownButton<String>(
//                 value: value,
//                 isExpanded: true,
//                 isDense: true,
//                 icon: const Icon(
//                   Icons.keyboard_arrow_down_rounded,
//                   size: 15,
//                   color: AppColors.textMuted,
//                 ),
//                 padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
//                 items: options
//                     .map(
//                       (o) => DropdownMenuItem(
//                         value: o,
//                         child: Text(
//                           _label(o),
//                           style: const TextStyle(
//                             fontSize: 10,
//                             color: AppColors.textPrimary,
//                           ),
//                         ),
//                       ),
//                     )
//                     .toList(),
//                 onChanged: (v) {
//                   if (v != null) onChanged(v);
//                 },
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Master brand dropdown — applies to ALL units in the group.
// //  Shows the dimension-matched rate per option (only meaningful
// //  for plywood; inner/outer show flat cost).
// // ─────────────────────────────────────────────────────────────
// class _MasterBrandDropdown extends StatelessWidget {
//   final String label;
//   final Color accent;
//   final List<MaterialBrand> options;
//   final UnitEntry? sampleUnit; // used to preview dimension-matched rate
//   final ValueChanged<MaterialBrand> onSelected;

//   const _MasterBrandDropdown({
//     required this.label,
//     required this.accent,
//     required this.options,
//     required this.sampleUnit,
//     required this.onSelected,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final hasOptions = options.isNotEmpty;

//     return SizedBox(
//       width: 210,
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Text(
//             'MASTER ${label.toUpperCase()}',
//             style: TextStyle(
//               fontSize: 8,
//               fontWeight: FontWeight.w700,
//               color: accent,
//               letterSpacing: 0.5,
//             ),
//           ),
//           const SizedBox(height: 4),
//           Container(
//             decoration: BoxDecoration(
//               color: AppColors.bgCard,
//               borderRadius: BorderRadius.circular(8),
//               border: Border.all(
//                 color: hasOptions
//                     ? const Color(0xFFE2E8F0)
//                     : Colors.amber.shade200,
//               ),
//             ),
//             child: !hasOptions
//                 ? Padding(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 10,
//                       vertical: 10,
//                     ),
//                     child: Text(
//                       'No $label brands found',
//                       style: const TextStyle(
//                         fontSize: 10,
//                         color: Colors.red,
//                         fontWeight: FontWeight.w600,
//                       ),
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                   )
//                 : DropdownButtonHideUnderline(
//                     child: DropdownButton<String>(
//                       isExpanded: true,
//                       isDense: true,
//                       hint: Text(
//                         'Apply $label to all...',
//                         style: const TextStyle(
//                           fontSize: 10,
//                           color: AppColors.textMuted,
//                         ),
//                       ),
//                       icon: const Icon(
//                         Icons.keyboard_arrow_down_rounded,
//                         size: 15,
//                         color: AppColors.textMuted,
//                       ),
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 8,
//                         vertical: 7,
//                       ),
//                       items: options.map((o) {
//                         String rateText = '';
//                         if (sampleUnit != null) {
//                           final r = getDynamicRate(
//                             o.data,
//                             sampleUnit!.h,
//                             sampleUnit!.w,
//                           );
//                           rateText = '  ₹${r.rate.toStringAsFixed(0)}/sqft';
//                         } else if (o.cost > 0) {
//                           rateText = '  ₹${o.cost.toStringAsFixed(0)}/sqft';
//                         }
//                         return DropdownMenuItem(
//                           value: o.id,
//                           child: Text(
//                             '${o.name} | ${o.thickness}mm$rateText',
//                             style: const TextStyle(
//                               fontSize: 10,
//                               color: AppColors.textPrimary,
//                             ),
//                             overflow: TextOverflow.ellipsis,
//                           ),
//                         );
//                       }).toList(),
//                       onChanged: (id) {
//                         final brand = options.firstWhere((o) => o.id == id);
//                         onSelected(brand);
//                       },
//                     ),
//                   ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Group margin override field
// // ─────────────────────────────────────────────────────────────
// class _GroupMarginField extends StatefulWidget {
//   final double value;
//   final ValueChanged<double> onChanged;

//   const _GroupMarginField({required this.value, required this.onChanged});

//   @override
//   State<_GroupMarginField> createState() => _GroupMarginFieldState();
// }

// class _GroupMarginFieldState extends State<_GroupMarginField> {
//   late final TextEditingController _ctrl;

//   @override
//   void initState() {
//     super.initState();
//     _ctrl = TextEditingController(text: widget.value.toStringAsFixed(0));
//   }

//   @override
//   void didUpdateWidget(covariant _GroupMarginField old) {
//     super.didUpdateWidget(old);
//     final text = widget.value.toStringAsFixed(0);
//     if (_ctrl.text != text && !_ctrl.selection.isValid) {
//       _ctrl.text = text;
//     }
//   }

//   @override
//   void dispose() {
//     _ctrl.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       width: 100,
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           const Text(
//             'GROUP MARGIN',
//             style: TextStyle(
//               fontSize: 8,
//               fontWeight: FontWeight.w700,
//               color: AppColors.accentBlue,
//               letterSpacing: 0.5,
//             ),
//           ),
//           const SizedBox(height: 4),
//           Container(
//             decoration: BoxDecoration(
//               color: AppColors.bgCard,
//               borderRadius: BorderRadius.circular(8),
//               border: Border.all(color: const Color(0xFFE2E8F0)),
//             ),
//             child: TextField(
//               controller: _ctrl,
//               keyboardType: const TextInputType.numberWithOptions(
//                 decimal: true,
//               ),
//               inputFormatters: [
//                 FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
//               ],
//               style: const TextStyle(
//                 fontSize: 12,
//                 fontWeight: FontWeight.w700,
//                 color: AppColors.textPrimary,
//               ),
//               decoration: const InputDecoration(
//                 isDense: true,
//                 suffixText: '%',
//                 suffixStyle: TextStyle(
//                   fontSize: 10,
//                   color: AppColors.textMuted,
//                 ),
//                 contentPadding: EdgeInsets.symmetric(
//                   horizontal: 10,
//                   vertical: 9,
//                 ),
//                 border: InputBorder.none,
//               ),
//               onChanged: (v) => widget.onChanged(double.tryParse(v) ?? 0),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Individual unit row — shows live price + per-unit overrides
// // ─────────────────────────────────────────────────────────────
// class _UnitRow extends StatelessWidget {
//   final UnitEntry unit;
//   final double margin;
//   final List<MaterialBrand> plywoodOptionsForType;
//   final List<MaterialBrand> innerOptions;
//   final List<MaterialBrand> outerOptions;
//   final List<String> materialTypeOptions;
//   final String Function(double) formatAmount;
//   final ValueChanged<MaterialBrand> onPlywoodSelected;
//   final ValueChanged<String> onMaterialTypeChanged;
//   final VoidCallback onAnyChange;

//   const _UnitRow({
//     required this.unit,
//     required this.margin,
//     required this.plywoodOptionsForType,
//     required this.innerOptions,
//     required this.outerOptions,
//     required this.materialTypeOptions,
//     required this.formatAmount,
//     required this.onPlywoodSelected,
//     required this.onMaterialTypeChanged,
//     required this.onAnyChange,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final price = unit.price(margin);

//     return Container(
//       margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
//       decoration: BoxDecoration(
//         color: AppColors.bgCard,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: const Color(0xFFE2E8F0)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
//             child: Row(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 8,
//                     vertical: 3,
//                   ),
//                   decoration: BoxDecoration(
//                     color: AppColors.accentBlue,
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: Text(
//                     unit.roomName,
//                     style: const TextStyle(
//                       color: Colors.white,
//                       fontSize: 9,
//                       fontWeight: FontWeight.w700,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: Text(
//                     '${unit.h}H × ${unit.w}W ft',
//                     style: const TextStyle(
//                       fontSize: 11,
//                       fontWeight: FontWeight.w600,
//                       color: AppColors.textSecond,
//                     ),
//                   ),
//                 ),
//                 Text(
//                   formatAmount(price),
//                   style: const TextStyle(
//                     fontSize: 14,
//                     fontWeight: FontWeight.w800,
//                     color: Color(0xFF22C55E),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const Divider(height: 1, color: Color(0xFFE2E8F0)),
//           Padding(
//             padding: const EdgeInsets.all(12),
//             child: Wrap(
//               spacing: 10,
//               runSpacing: 10,
//               children: [
//                 _MaterialTypeDropdown(
//                   value: unit.plywoodType,
//                   options: materialTypeOptions,
//                   onChanged: onMaterialTypeChanged,
//                 ),
//                 _UnitBrandDropdown(
//                   label: 'Plywood',
//                   accent: AppColors.accentBlue,
//                   options: plywoodOptionsForType,
//                   selectedId: unit.plywoodId,
//                   unit: unit,
//                   onSelected: onPlywoodSelected,
//                 ),
//                 _UnitBrandDropdown(
//                   label: 'Inner Laminate',
//                   accent: const Color(0xFF22C55E),
//                   options: innerOptions,
//                   selectedId: unit.innerId,
//                   unit: null,
//                   onSelected: (brand) {
//                     unit.innerId = brand.id;
//                     unit.innerName = brand.name;
//                     unit.innerCost = brand.cost;
//                     onAnyChange();
//                   },
//                 ),
//                 _UnitBrandDropdown(
//                   label: 'Outer Laminate',
//                   accent: const Color(0xFFF97316),
//                   options: outerOptions,
//                   selectedId: unit.outerId,
//                   unit: null,
//                   onSelected: (brand) {
//                     unit.outerId = brand.id;
//                     unit.outerName = brand.name;
//                     unit.outerCost = brand.cost;
//                     onAnyChange();
//                   },
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _UnitBrandDropdown extends StatelessWidget {
//   final String label;
//   final Color accent;
//   final List<MaterialBrand> options;
//   final String? selectedId;
//   final UnitEntry? unit; // non-null only for plywood (dimension matching)
//   final ValueChanged<MaterialBrand> onSelected;

//   const _UnitBrandDropdown({
//     required this.label,
//     required this.accent,
//     required this.options,
//     required this.selectedId,
//     required this.unit,
//     required this.onSelected,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final hasOptions = options.isNotEmpty;

//     return SizedBox(
//       width: 190,
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Text(
//             label.toUpperCase(),
//             style: TextStyle(
//               fontSize: 8,
//               fontWeight: FontWeight.w700,
//               color: accent,
//               letterSpacing: 0.5,
//             ),
//           ),
//           const SizedBox(height: 4),
//           Container(
//             decoration: BoxDecoration(
//               color: AppColors.bgSurface,
//               borderRadius: BorderRadius.circular(8),
//               border: Border.all(
//                 color: hasOptions
//                     ? const Color(0xFFE2E8F0)
//                     : Colors.amber.shade200,
//               ),
//             ),
//             child: !hasOptions
//                 ? const Padding(
//                     padding: EdgeInsets.symmetric(horizontal: 10, vertical: 9),
//                     child: Text(
//                       'No brands found',
//                       style: TextStyle(
//                         fontSize: 10,
//                         color: Colors.red,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   )
//                 : DropdownButtonHideUnderline(
//                     child: DropdownButton<String>(
//                       isExpanded: true,
//                       isDense: true,
//                       value:
//                           (selectedId != null &&
//                               options.any((o) => o.id == selectedId))
//                           ? selectedId
//                           : null,
//                       hint: const Text(
//                         'Select Brand',
//                         style: TextStyle(
//                           fontSize: 10,
//                           color: AppColors.textMuted,
//                         ),
//                       ),
//                       icon: const Icon(
//                         Icons.keyboard_arrow_down_rounded,
//                         size: 14,
//                         color: AppColors.textMuted,
//                       ),
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 8,
//                         vertical: 6,
//                       ),
//                       items: options.map((o) {
//                         String rateText = '';
//                         if (unit != null) {
//                           final r = getDynamicRate(o.data, unit!.h, unit!.w);
//                           rateText = r.matchedKey != null
//                               ? '  ₹${r.rate.toStringAsFixed(0)}/sqft'
//                               : '  no dim match';
//                         } else if (o.cost > 0) {
//                           rateText = '  ₹${o.cost.toStringAsFixed(0)}/sqft';
//                         }
//                         return DropdownMenuItem(
//                           value: o.id,
//                           child: Text(
//                             '${o.name} | ${o.thickness}mm$rateText',
//                             style: const TextStyle(
//                               fontSize: 10,
//                               color: AppColors.textPrimary,
//                             ),
//                             overflow: TextOverflow.ellipsis,
//                           ),
//                         );
//                       }).toList(),
//                       onChanged: (id) {
//                         final brand = options.firstWhere((o) => o.id == id);
//                         onSelected(brand);
//                       },
//                     ),
//                   ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Bottom Bar (unchanged from before)
// // ─────────────────────────────────────────────────────────────
// class _BottomBar extends StatelessWidget {
//   final String grandTotal;
//   final bool generating;
//   final VoidCallback onBack;
//   final VoidCallback onGenerate;

//   const _BottomBar({
//     required this.grandTotal,
//     required this.generating,
//     required this.onBack,
//     required this.onGenerate,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: AppColors.bgSurface,
//       padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
//       child: Row(
//         children: [
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               const Text(
//                 'GRAND TOTAL',
//                 style: TextStyle(
//                   fontSize: 9,
//                   color: AppColors.textMuted,
//                   fontWeight: FontWeight.w600,
//                   letterSpacing: 0.8,
//                 ),
//               ),
//               Text(
//                 grandTotal,
//                 style: const TextStyle(
//                   fontSize: 20,
//                   fontWeight: FontWeight.w800,
//                   color: AppColors.textPrimary,
//                 ),
//               ),
//             ],
//           ),
//           const Spacer(),
//           OutlinedButton(
//             onPressed: generating ? null : onBack,
//             style: OutlinedButton.styleFrom(
//               padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//               side: const BorderSide(color: Color(0xFFE2E8F0)),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(10),
//               ),
//             ),
//             child: const Text(
//               'BACK',
//               style: TextStyle(
//                 color: AppColors.textSecond,
//                 fontWeight: FontWeight.w600,
//                 fontSize: 12,
//               ),
//             ),
//           ),
//           const SizedBox(width: 10),
//           DecoratedBox(
//             decoration: BoxDecoration(
//               gradient: generating ? null : AppColors.gradient,
//               color: generating ? AppColors.accentBlue.withOpacity(0.4) : null,
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: ElevatedButton(
//               onPressed: generating ? null : onGenerate,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.transparent,
//                 shadowColor: Colors.transparent,
//                 foregroundColor: Colors.white,
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 22,
//                   vertical: 12,
//                 ),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//               ),
//               child: generating
//                   ? const SizedBox(
//                       width: 18,
//                       height: 18,
//                       child: CircularProgressIndicator(
//                         strokeWidth: 2,
//                         color: Colors.white,
//                       ),
//                     )
//                   : const Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Text(
//                           'Generate Quote',
//                           style: TextStyle(
//                             fontWeight: FontWeight.w700,
//                             fontSize: 13,
//                           ),
//                         ),
//                         SizedBox(width: 6),
//                         Icon(Icons.chevron_right_rounded, size: 18),
//                       ],
//                     ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vertical_living/services/quote/presalesquote.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'material_brand.dart';
import 'quote_stepper_header.dart';
import 'quote_preview_screen.dart';

// ─────────────────────────────────────────────────────────────
//  Models
// ─────────────────────────────────────────────────────────────

/// One furniture instance inside a group (e.g. one "Wardrobe" in
/// Master Bedroom). Mirrors a single entry of the web's `groupedUnits[label]`
/// array — { roomId, rIdx, prodId, pIdx, details, name }.
class UnitEntry {
  final String roomKey; // raw config key, e.g. "master_bedroom"
  final String roomName; // display label, e.g. "MASTER BEDROOM"
  final String prodId; // catalog id, e.g. "book_shelf" — needed so the
  // backend's config[roomId][rIdx][prodId][pIdx] lookup can find a real
  // nested object instead of crashing on a flat items[] list.
  final String pIdx; // instance index within this product, e.g. "0"
  final String unitName; // furniture label, e.g. "Wardrobe"
  final double h;
  final double w;
  final int count;

  // Per-unit overrides (mirrors `details.plywoodId/plywoodType/...` on web)
  String? plywoodId;
  String? plywoodName;
  double plywoodCost = 0; // resolved rate for THIS unit's dimensions
  String plywoodType; // material type filter, defaults to group's type

  String? innerId;
  String? innerName;
  double innerCost = 0;

  String? outerId;
  String? outerName;
  double outerCost = 0;

  UnitEntry({
    required this.roomKey,
    required this.roomName,
    required this.prodId,
    required this.pIdx,
    required this.unitName,
    required this.h,
    required this.w,
    required this.count,
    this.plywoodType = 'all',
  });

  /// price = (h*w) * plywoodCost * (1 + margin/100)
  /// Mirrors web exactly: only plywoodCost feeds price, inner/outer do not.
  double price(double effectiveMarginPercent) {
    final area = h * w;
    final multiplier = 1 + (effectiveMarginPercent / 100);
    return area * plywoodCost * multiplier;
  }
}

/// A group of units sharing the same furniture label (e.g. all "Wardrobe"
/// units across every room). Mirrors web's `groupedUnits[label]` plus the
/// per-group plywood fetch + margin state from `CategoryMaterialGroup`.
class FurnitureGroup {
  final String label; // e.g. "Wardrobe"
  final List<UnitEntry> units;

  List<MaterialBrand> plywoodOptions = [];
  bool plywoodLoading = true;

  String masterMaterialType = 'all';
  double? marginOverride; // null => falls back to global margin

  FurnitureGroup({required this.label, required this.units});

  double effectiveMargin(double globalMargin) => marginOverride ?? globalMargin;

  List<MaterialBrand> get filteredPlywoodOptions {
    if (masterMaterialType == 'all') return plywoodOptions;
    return plywoodOptions
        .where(
          (b) =>
              b.materialType.toLowerCase() == masterMaterialType.toLowerCase(),
        )
        .toList();
  }
}

// ─────────────────────────────────────────────────────────────
//  Helpers
// ─────────────────────────────────────────────────────────────

/// Fallback slug if the incoming config item has no explicit id field,
/// e.g. "Book Shelf" -> "book_shelf". Prefer a real catalog id
/// (item['id'] / item['prodId']) whenever the item carries one, since a
/// slug only coincidentally matches the real catalog id for some entries
/// (e.g. "Wardrobe" -> "wardrobe" matches, but "TV Unit" -> "tv_unit"
/// does NOT match the real catalog id "grand_tv").
String _slugify(String input) {
  return input
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');
}

// ─────────────────────────────────────────────────────────────
//  Screen
// ─────────────────────────────────────────────────────────────

class QuoteStep4Screen extends StatefulWidget {
  final Map<String, dynamic> quote;
  final String organizationId;
  final Map<String, dynamic> config;
  final String globalDimType;

  const QuoteStep4Screen({
    super.key,
    required this.quote,
    required this.organizationId,
    required this.config,
    required this.globalDimType,
  });

  @override
  State<QuoteStep4Screen> createState() => _QuoteStep4ScreenState();
}

class _QuoteStep4ScreenState extends State<QuoteStep4Screen> {
  final _profitCtrl = TextEditingController(text: '0');
  double _globalProfit = 0;

  late final List<FurnitureGroup> _groups;

  // Shared across all groups (fetched once) — mirrors web's top-level
  // innerOptions/outerOptions in PreSalesQuoteStep4.
  List<MaterialBrand> _innerOptions = [];
  List<MaterialBrand> _outerOptions = [];

  static const List<String> _materialTypeOptions = [
    'all',
    'commercial',
    'marine',
  ];

  bool _loading = true;
  bool _generating = false;

  @override
  void initState() {
    super.initState();
    _groups = _buildGroupsFromConfig();
    _globalProfit =
        num.tryParse(
          widget.quote['globalProfitPercentage']?.toString() ?? '0',
        )?.toDouble() ??
        0;
    _profitCtrl.text = _globalProfit.toStringAsFixed(0);
    _fetchAllMaterials();
  }

  @override
  void dispose() {
    _profitCtrl.dispose();
    super.dispose();
  }

  // ── Build furniture groups from config ─────────────────────
  // Mirrors web's `groupedUnits` useMemo: group by furniture label
  // (productDef.label), collecting every instance across every room.
  //
  // Each UnitEntry now keeps roomKey / prodId / pIdx so _generate() can
  // rebuild the 4-level nested shape the backend expects:
  //   config[roomKey]['0'][prodId][pIdx] = {...}
  // Previously only roomName/unitName (display strings) were tracked,
  // which made it impossible to write back into that nested shape —
  // that gap is what caused the backend crash
  // ("Cannot create property 'scopeOfWork' on string 'Book Shelf'").
  List<FurnitureGroup> _buildGroupsFromConfig() {
    final Map<String, List<UnitEntry>> grouped = {};

    for (final roomEntry in widget.config.entries) {
      final roomKey = roomEntry.key.toString();
      final roomName = roomKey.replaceAll('_', ' ').toUpperCase();
      final roomData = roomEntry.value;
      if (roomData is! Map) continue;
      final items = roomData['items'];
      if (items is! List) continue;

      for (int itemIdx = 0; itemIdx < items.length; itemIdx++) {
        final item = items[itemIdx];
        if (item is! Map) continue;
        final name = (item['name'] ?? '').toString();
        if (name.isEmpty) continue;

        // Prefer a real catalog id if the item carries one; otherwise
        // fall back to a slug of the display name.
        final prodId =
            (item['id'] ?? item['prodId'])?.toString() ?? _slugify(name);

        final dims = item['dimensions'];
        final count = (item['count'] as num?)?.toInt() ?? 1;

        if (dims is List && dims.isNotEmpty) {
          for (int dimIdx = 0; dimIdx < dims.length; dimIdx++) {
            final d = dims[dimIdx];
            final h = (d['height'] as num?)?.toDouble() ?? 0;
            final w = (d['width'] as num?)?.toDouble() ?? 0;
            grouped
                .putIfAbsent(name, () => [])
                .add(
                  UnitEntry(
                    roomKey: roomKey,
                    roomName: roomName,
                    prodId: prodId,
                    pIdx: '$dimIdx',
                    unitName: name,
                    h: h,
                    w: w,
                    count: count,
                  ),
                );
          }
        } else {
          grouped
              .putIfAbsent(name, () => [])
              .add(
                UnitEntry(
                  roomKey: roomKey,
                  roomName: roomName,
                  prodId: prodId,
                  pIdx: '$itemIdx',
                  unitName: name,
                  h: 0,
                  w: 0,
                  count: count,
                ),
              );
        }
      }
    }

    return grouped.entries
        .map((e) => FurnitureGroup(label: e.key, units: e.value))
        .toList();
  }

  // ── Fetch materials: per-group plywood + shared inner/outer ─
  // Mirrors web exactly:
  //   - innerLaminate / outerLaminate fetched ONCE, globally
  //   - plywood fetched ONCE PER GROUP LABEL (e.g. "Wardrobe", "TV Unit")
  Future<void> _fetchAllMaterials() async {
    setState(() => _loading = true);
    try {
      final globalResults = await Future.wait([
        PreSalesQuoteAPIs.getMaterialsByCategory(
          organizationId: widget.organizationId,
          categoryName: 'inner laminate',
        ),
        PreSalesQuoteAPIs.getMaterialsByCategory(
          organizationId: widget.organizationId,
          categoryName: 'outer laminate',
        ),
      ]);

      _innerOptions = globalResults[0].map(MaterialBrand.fromJson).toList();
      _outerOptions = globalResults[1].map(MaterialBrand.fromJson).toList();

      // One plywood fetch per furniture-group label, in parallel.
      await Future.wait(
        _groups.map((group) async {
          try {
            final raw = await PreSalesQuoteAPIs.getMaterialsByCategory(
              organizationId: widget.organizationId,
              categoryName: group.label,
            );
            group.plywoodOptions = raw.map(MaterialBrand.fromJson).toList();
          } catch (e) {
            debugPrint('Plywood fetch failed for group "${group.label}": $e');
            group.plywoodOptions = [];
          } finally {
            group.plywoodLoading = false;
          }
        }),
      );

      if (mounted) setState(() => _loading = false);
    } catch (e) {
      debugPrint('Material fetch failed: $e');
      if (mounted) {
        setState(() {
          for (final g in _groups) {
            g.plywoodLoading = false;
          }
          _loading = false;
        });
      }
    }
  }

  // ── Apply a plywood brand to every unit in a group ──────────
  // Mirrors web's master plywood `onChange` in CategoryMaterialGroup:
  // resolves the dimension-matched rate PER UNIT (since each unit may
  // have different H×W), not a single flat rate for the whole group.
  void _applyPlywoodToGroup(FurnitureGroup group, MaterialBrand brand) {
    for (final unit in group.units) {
      final result = getDynamicRate(brand.data, unit.h, unit.w);
      unit.plywoodId = brand.id;
      unit.plywoodName = brand.name;
      unit.plywoodCost = result.rate;
    }
    setState(() {});
  }

  void _applyPlywoodToUnit(UnitEntry unit, MaterialBrand brand) {
    final result = getDynamicRate(brand.data, unit.h, unit.w);
    unit.plywoodId = brand.id;
    unit.plywoodName = brand.name;
    unit.plywoodCost = result.rate;
    setState(() {});
  }

  void _applyInnerToGroup(FurnitureGroup group, MaterialBrand brand) {
    for (final unit in group.units) {
      unit.innerId = brand.id;
      unit.innerName = brand.name;
      unit.innerCost = brand.cost;
    }
    setState(() {});
  }

  void _applyOuterToGroup(FurnitureGroup group, MaterialBrand brand) {
    for (final unit in group.units) {
      unit.outerId = brand.id;
      unit.outerName = brand.name;
      unit.outerCost = brand.cost;
    }
    setState(() {});
  }

  // ── Global margin change cascades into existing group overrides ─
  // Mirrors web: editing the global % loops every group that already has
  // an override and resets it to the new global value too.
  void _onGlobalMarginChanged(double value) {
    setState(() {
      _globalProfit = value;
      for (final g in _groups) {
        if (g.marginOverride != null) g.marginOverride = value;
      }
    });
  }

  double get _grandTotal {
    double total = 0;
    for (final g in _groups) {
      final margin = g.effectiveMargin(_globalProfit);
      for (final u in g.units) {
        total += u.price(margin);
      }
    }
    return total;
  }

  String _formatAmount(double v) {
    if (v == 0) return '₹0';
    final n = v.round();
    final s = n.toString();
    if (s.length <= 3) return '₹$s';
    final last3 = s.substring(s.length - 3);
    final rest = s.substring(0, s.length - 3);
    final formatted = rest.replaceAllMapped(
      RegExp(r'(\d{1,2})(?=(\d{2})+$)'),
      (m) => '${m[1]},',
    );
    return '₹$formatted,$last3';
  }

  // ── Generate & save ────────────────────────────────────────
  // Rebuilds the 4-level nested shape the backend expects:
  //   config[roomKey]['0'][prodId][pIdx] = { h, w, plywoodName, ... }
  // Sending the old flat { roomKey: { items: [...] } } shape made the
  // backend's nested Object.entries() walk land `details` on a raw
  // string field value instead of an object, crashing on
  // `details.scopeOfWork = ...`. Building real nested maps here makes
  // that crash structurally impossible.
  Future<void> _generate() async {
    setState(() => _generating = true);
    try {
      final processedConfig = <String, dynamic>{};

      for (final g in _groups) {
        final margin = g.effectiveMargin(_globalProfit);

        for (final u in g.units) {
          // config[roomKey]
          final roomBucket =
              processedConfig.putIfAbsent(u.roomKey, () => <String, dynamic>{})
                  as Map<String, dynamic>;

          // config[roomKey]['0']  — rIdx; no multi-instance rooms today
          const rIdx = '0';
          final rIdxBucket =
              roomBucket.putIfAbsent(rIdx, () => <String, dynamic>{})
                  as Map<String, dynamic>;

          // config[roomKey]['0'][prodId]
          final prodBucket =
              rIdxBucket.putIfAbsent(u.prodId, () => <String, dynamic>{})
                  as Map<String, dynamic>;

          // config[roomKey]['0'][prodId][pIdx] = details
          prodBucket[u.pIdx] = {
            'name': u.unitName,
            'h': u.h,
            'w': u.w,
            'count': u.count,
            'plywoodId': u.plywoodId,
            'plywoodName': u.plywoodName,
            'plywoodCost': u.plywoodCost,
            'plywoodType': u.plywoodType,
            'innerId': u.innerId,
            'innerName': u.innerName,
            'innerCost': u.innerCost,
            'outerId': u.outerId,
            'outerName': u.outerName,
            'outerCost': u.outerCost,
            'profitPercentage': margin,
            'productTotal': u.price(margin),
          };
        }
      }

      final updated = await PreSalesQuoteAPIs.updateQuote(
        quoteId: widget.quote['_id'].toString(),
        organizationId: widget.organizationId,
        config: processedConfig,
        totalAmount: _grandTotal,
        globalProfitPercentage: _globalProfit,
        globalDimType: widget.globalDimType,
        status: 'draft',
      );

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => QuotePreviewScreen(
            quote: {...widget.quote, ...updated},
            organizationId: widget.organizationId,
            processedConfig: processedConfig,
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to generate: $e'),
          backgroundColor: Colors.red[700],
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      setState(() => _generating = false);
    }
  }

  // ─────────────────────────────────────────────────────────────
  //  Build
  // ─────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      body: Column(
        children: [
          QuoteStepperHeader(
            quote: widget.quote,
            currentStep: 4,
            onBack: () => Navigator.pop(context),
          ),

          Container(
            width: double.infinity,
            decoration: const BoxDecoration(gradient: AppColors.gradient),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'TECHNICAL MAPPING & VALUATION',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Select materials to see live unit pricing',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.75),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: _loading
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(color: AppColors.accentBlue),
                        SizedBox(height: 14),
                        Text(
                          'Loading materials...',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    children: [
                      _ProfitMarginCard(
                        profitCtrl: _profitCtrl,
                        onChanged: _onGlobalMarginChanged,
                      ),
                      const SizedBox(height: 20),

                      ..._groups.map(
                        (g) => _FurnitureGroupCard(
                          group: g,
                          globalMargin: _globalProfit,
                          innerOptions: _innerOptions,
                          outerOptions: _outerOptions,
                          materialTypeOptions: _materialTypeOptions,
                          formatAmount: _formatAmount,
                          onApplyPlywoodToGroup: (brand) =>
                              _applyPlywoodToGroup(g, brand),
                          onApplyInnerToGroup: (brand) =>
                              _applyInnerToGroup(g, brand),
                          onApplyOuterToGroup: (brand) =>
                              _applyOuterToGroup(g, brand),
                          onApplyPlywoodToUnit: _applyPlywoodToUnit,
                          onGroupMaterialTypeChanged: (type) {
                            setState(() {
                              g.masterMaterialType = type;
                              for (final u in g.units) {
                                u.plywoodType = type;
                                u.plywoodId = null;
                                u.plywoodName = null;
                                u.plywoodCost = 0;
                              }
                            });
                          },
                          onUnitMaterialTypeChanged: (unit, type) {
                            setState(() {
                              unit.plywoodType = type;
                              unit.plywoodId = null;
                              unit.plywoodName = null;
                              unit.plywoodCost = 0;
                            });
                          },
                          onGroupMarginChanged: (value) {
                            setState(() => g.marginOverride = value);
                          },
                          onAnyChange: () => setState(() {}),
                        ),
                      ),

                      const SizedBox(height: 100),
                    ],
                  ),
          ),

          _BottomBar(
            grandTotal: _formatAmount(_grandTotal),
            generating: _generating,
            onBack: () => Navigator.pop(context),
            onGenerate: _generate,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Global Profit Margin Card
// ─────────────────────────────────────────────────────────────
class _ProfitMarginCard extends StatelessWidget {
  final TextEditingController profitCtrl;
  final ValueChanged<double> onChanged;

  const _ProfitMarginCard({required this.profitCtrl, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentBlue.withOpacity(0.18),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: AppColors.gradient,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Center(
              child: Icon(Icons.percent_rounded, color: Colors.white, size: 20),
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'GLOBAL VALUATION',
                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: 9,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Profit Margin',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          // Constrained so this field can't be squeezed into clipping
          // its own text on a narrow screen.
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 56, maxWidth: 70),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white12),
              ),
              child: TextField(
                controller: profitCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
                ],
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
                onChanged: (v) => onChanged(double.tryParse(v) ?? 0),
                decoration: const InputDecoration(
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 10,
                  ),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              color: AppColors.accentBlue.withOpacity(0.25),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              '%',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Furniture Group Card
//  (one card per furniture label — Wardrobe, TV Unit, etc.)
//  Mirrors web's <CategoryMaterialGroup>: master selectors at top,
//  then one row per individual unit below.
// ─────────────────────────────────────────────────────────────
class _FurnitureGroupCard extends StatelessWidget {
  final FurnitureGroup group;
  final double globalMargin;
  final List<MaterialBrand> innerOptions;
  final List<MaterialBrand> outerOptions;
  final List<String> materialTypeOptions;
  final String Function(double) formatAmount;

  final ValueChanged<MaterialBrand> onApplyPlywoodToGroup;
  final ValueChanged<MaterialBrand> onApplyInnerToGroup;
  final ValueChanged<MaterialBrand> onApplyOuterToGroup;
  final void Function(UnitEntry, MaterialBrand) onApplyPlywoodToUnit;
  final ValueChanged<String> onGroupMaterialTypeChanged;
  final void Function(UnitEntry, String) onUnitMaterialTypeChanged;
  final ValueChanged<double> onGroupMarginChanged;
  final VoidCallback onAnyChange;

  const _FurnitureGroupCard({
    required this.group,
    required this.globalMargin,
    required this.innerOptions,
    required this.outerOptions,
    required this.materialTypeOptions,
    required this.formatAmount,
    required this.onApplyPlywoodToGroup,
    required this.onApplyInnerToGroup,
    required this.onApplyOuterToGroup,
    required this.onApplyPlywoodToUnit,
    required this.onGroupMaterialTypeChanged,
    required this.onUnitMaterialTypeChanged,
    required this.onGroupMarginChanged,
    required this.onAnyChange,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveMargin = group.effectiveMargin(globalMargin);

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: const Border(
          left: BorderSide(color: AppColors.accentBlue, width: 5),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentBlue.withOpacity(0.08),
            blurRadius: 14,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Group header ─────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        group.label.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Bulk update ${group.label} units (${group.units.length})',
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Master selector row ──────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: group.plywoodLoading
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.accentBlue,
                          ),
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Loading plywood options...',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  )
                : Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _MaterialTypeDropdown(
                        value: group.masterMaterialType,
                        options: materialTypeOptions,
                        onChanged: onGroupMaterialTypeChanged,
                      ),
                      _MasterBrandDropdown(
                        label: 'Plywood',
                        accent: AppColors.accentBlue,
                        options: group.filteredPlywoodOptions,
                        sampleUnit: group.units.isNotEmpty
                            ? group.units.first
                            : null,
                        onSelected: onApplyPlywoodToGroup,
                      ),
                      _MasterBrandDropdown(
                        label: 'Inner Laminate',
                        accent: const Color(0xFF22C55E),
                        options: innerOptions,
                        sampleUnit: null,
                        onSelected: onApplyInnerToGroup,
                      ),
                      _MasterBrandDropdown(
                        label: 'Outer Laminate',
                        accent: const Color(0xFFF97316),
                        options: outerOptions,
                        sampleUnit: null,
                        onSelected: onApplyOuterToGroup,
                      ),
                      _GroupMarginField(
                        value: effectiveMargin,
                        onChanged: onGroupMarginChanged,
                      ),
                    ],
                  ),
          ),

          const Divider(height: 1, color: Color(0xFFE2E8F0)),

          // ── Individual unit rows ─────────────────────────
          ...group.units.map(
            (unit) => _UnitRow(
              unit: unit,
              margin: effectiveMargin,
              plywoodOptionsForType: group.plywoodOptions
                  .where(
                    (b) =>
                        unit.plywoodType == 'all' ||
                        b.materialType.toLowerCase() ==
                            unit.plywoodType.toLowerCase(),
                  )
                  .toList(),
              innerOptions: innerOptions,
              outerOptions: outerOptions,
              materialTypeOptions: materialTypeOptions,
              formatAmount: formatAmount,
              onPlywoodSelected: (brand) => onApplyPlywoodToUnit(unit, brand),
              onMaterialTypeChanged: (type) =>
                  onUnitMaterialTypeChanged(unit, type),
              onAnyChange: onAnyChange,
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Material type dropdown (group-level)
// ─────────────────────────────────────────────────────────────
class _MaterialTypeDropdown extends StatelessWidget {
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  const _MaterialTypeDropdown({
    required this.value,
    required this.options,
    required this.onChanged,
  });

  String _label(String o) => o.length <= 3
      ? o.toUpperCase()
      : '${o[0].toUpperCase()}${o.substring(1)}';

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 130,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'MATERIAL TYPE',
            style: TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w700,
              color: Colors.amber,
              letterSpacing: 0.5,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
          const SizedBox(height: 4),
          Container(
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                isExpanded: true,
                isDense: true,
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 15,
                  color: AppColors.textMuted,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                items: options
                    .map(
                      (o) => DropdownMenuItem(
                        value: o,
                        child: Text(
                          _label(o),
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) onChanged(v);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Master brand dropdown — applies to ALL units in the group.
//  Shows the dimension-matched rate per option (only meaningful
//  for plywood; inner/outer show flat cost).
// ─────────────────────────────────────────────────────────────
class _MasterBrandDropdown extends StatelessWidget {
  final String label;
  final Color accent;
  final List<MaterialBrand> options;
  final UnitEntry? sampleUnit; // used to preview dimension-matched rate
  final ValueChanged<MaterialBrand> onSelected;

  const _MasterBrandDropdown({
    required this.label,
    required this.accent,
    required this.options,
    required this.sampleUnit,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final hasOptions = options.isNotEmpty;

    return SizedBox(
      width: 210,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'MASTER ${label.toUpperCase()}',
            style: TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w700,
              color: accent,
              letterSpacing: 0.5,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
          const SizedBox(height: 4),
          Container(
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: hasOptions
                    ? const Color(0xFFE2E8F0)
                    : Colors.amber.shade200,
              ),
            ),
            child: !hasOptions
                ? Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    child: Text(
                      'No $label brands found',
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  )
                : DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      isDense: true,
                      hint: Text(
                        'Apply $label to all...',
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.textMuted,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                      icon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 15,
                        color: AppColors.textMuted,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 7,
                      ),
                      items: options.map((o) {
                        String rateText = '';
                        if (sampleUnit != null) {
                          final r = getDynamicRate(
                            o.data,
                            sampleUnit!.h,
                            sampleUnit!.w,
                          );
                          rateText = '  ₹${r.rate.toStringAsFixed(0)}/sqft';
                        } else if (o.cost > 0) {
                          rateText = '  ₹${o.cost.toStringAsFixed(0)}/sqft';
                        }
                        return DropdownMenuItem(
                          value: o.id,
                          child: Text(
                            '${o.name} | ${o.thickness}mm$rateText',
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        );
                      }).toList(),
                      onChanged: (id) {
                        final brand = options.firstWhere((o) => o.id == id);
                        onSelected(brand);
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Group margin override field
// ─────────────────────────────────────────────────────────────
class _GroupMarginField extends StatefulWidget {
  final double value;
  final ValueChanged<double> onChanged;

  const _GroupMarginField({required this.value, required this.onChanged});

  @override
  State<_GroupMarginField> createState() => _GroupMarginFieldState();
}

class _GroupMarginFieldState extends State<_GroupMarginField> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.value.toStringAsFixed(0));
  }

  @override
  void didUpdateWidget(covariant _GroupMarginField old) {
    super.didUpdateWidget(old);
    final text = widget.value.toStringAsFixed(0);
    if (_ctrl.text != text && !_ctrl.selection.isValid) {
      _ctrl.text = text;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 100,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'GROUP MARGIN',
            style: TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w700,
              color: AppColors.accentBlue,
              letterSpacing: 0.5,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
          const SizedBox(height: 4),
          Container(
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: TextField(
              controller: _ctrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
              ],
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
              decoration: const InputDecoration(
                isDense: true,
                suffixText: '%',
                suffixStyle: TextStyle(
                  fontSize: 10,
                  color: AppColors.textMuted,
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 9,
                ),
                border: InputBorder.none,
              ),
              onChanged: (v) => widget.onChanged(double.tryParse(v) ?? 0),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Individual unit row — shows live price + per-unit overrides
// ─────────────────────────────────────────────────────────────
class _UnitRow extends StatelessWidget {
  final UnitEntry unit;
  final double margin;
  final List<MaterialBrand> plywoodOptionsForType;
  final List<MaterialBrand> innerOptions;
  final List<MaterialBrand> outerOptions;
  final List<String> materialTypeOptions;
  final String Function(double) formatAmount;
  final ValueChanged<MaterialBrand> onPlywoodSelected;
  final ValueChanged<String> onMaterialTypeChanged;
  final VoidCallback onAnyChange;

  const _UnitRow({
    required this.unit,
    required this.margin,
    required this.plywoodOptionsForType,
    required this.innerOptions,
    required this.outerOptions,
    required this.materialTypeOptions,
    required this.formatAmount,
    required this.onPlywoodSelected,
    required this.onMaterialTypeChanged,
    required this.onAnyChange,
  });

  @override
  Widget build(BuildContext context) {
    final price = unit.price(margin);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                // Room badge — capped width + ellipsis so a long room
                // name can never push the price off the right edge.
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 110),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accentBlue,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      unit.roomName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${unit.h}H × ${unit.w}W ft',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecond,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                const SizedBox(width: 8),
                // Price — Flexible + FittedBox so it shrinks to fit
                // instead of overflowing on narrow screens. This is
                // the fix for the "RenderFlex overflowed by 17 pixels"
                // error from earlier.
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      formatAmount(price),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF22C55E),
                      ),
                      maxLines: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _MaterialTypeDropdown(
                  value: unit.plywoodType,
                  options: materialTypeOptions,
                  onChanged: onMaterialTypeChanged,
                ),
                _UnitBrandDropdown(
                  label: 'Plywood',
                  accent: AppColors.accentBlue,
                  options: plywoodOptionsForType,
                  selectedId: unit.plywoodId,
                  unit: unit,
                  onSelected: onPlywoodSelected,
                ),
                _UnitBrandDropdown(
                  label: 'Inner Laminate',
                  accent: const Color(0xFF22C55E),
                  options: innerOptions,
                  selectedId: unit.innerId,
                  unit: null,
                  onSelected: (brand) {
                    unit.innerId = brand.id;
                    unit.innerName = brand.name;
                    unit.innerCost = brand.cost;
                    onAnyChange();
                  },
                ),
                _UnitBrandDropdown(
                  label: 'Outer Laminate',
                  accent: const Color(0xFFF97316),
                  options: outerOptions,
                  selectedId: unit.outerId,
                  unit: null,
                  onSelected: (brand) {
                    unit.outerId = brand.id;
                    unit.outerName = brand.name;
                    unit.outerCost = brand.cost;
                    onAnyChange();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UnitBrandDropdown extends StatelessWidget {
  final String label;
  final Color accent;
  final List<MaterialBrand> options;
  final String? selectedId;
  final UnitEntry? unit; // non-null only for plywood (dimension matching)
  final ValueChanged<MaterialBrand> onSelected;

  const _UnitBrandDropdown({
    required this.label,
    required this.accent,
    required this.options,
    required this.selectedId,
    required this.unit,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final hasOptions = options.isNotEmpty;

    return SizedBox(
      width: 190,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w700,
              color: accent,
              letterSpacing: 0.5,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
          const SizedBox(height: 4),
          Container(
            decoration: BoxDecoration(
              color: AppColors.bgSurface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: hasOptions
                    ? const Color(0xFFE2E8F0)
                    : Colors.amber.shade200,
              ),
            ),
            child: !hasOptions
                ? const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                    child: Text(
                      'No brands found',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  )
                : DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      isDense: true,
                      value:
                          (selectedId != null &&
                              options.any((o) => o.id == selectedId))
                          ? selectedId
                          : null,
                      hint: const Text(
                        'Select Brand',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.textMuted,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                      icon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 14,
                        color: AppColors.textMuted,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      items: options.map((o) {
                        String rateText = '';
                        if (unit != null) {
                          final r = getDynamicRate(o.data, unit!.h, unit!.w);
                          rateText = r.matchedKey != null
                              ? '  ₹${r.rate.toStringAsFixed(0)}/sqft'
                              : '  no dim match';
                        } else if (o.cost > 0) {
                          rateText = '  ₹${o.cost.toStringAsFixed(0)}/sqft';
                        }
                        return DropdownMenuItem(
                          value: o.id,
                          child: Text(
                            '${o.name} | ${o.thickness}mm$rateText',
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        );
                      }).toList(),
                      onChanged: (id) {
                        final brand = options.firstWhere((o) => o.id == id);
                        onSelected(brand);
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Bottom Bar
// ─────────────────────────────────────────────────────────────
class _BottomBar extends StatelessWidget {
  final String grandTotal;
  final bool generating;
  final VoidCallback onBack;
  final VoidCallback onGenerate;

  const _BottomBar({
    required this.grandTotal,
    required this.generating,
    required this.onBack,
    required this.onGenerate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bgSurface,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Row(
        children: [
          // Grand total block — Flexible so it shrinks instead of
          // pushing buttons off the right edge on narrow screens.
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'GRAND TOTAL',
                  style: TextStyle(
                    fontSize: 9,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    grandTotal,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          OutlinedButton(
            onPressed: generating ? null : onBack,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              side: const BorderSide(color: Color(0xFFE2E8F0)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              'BACK',
              style: TextStyle(
                color: AppColors.textSecond,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 10),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: generating ? null : AppColors.gradient,
              color: generating ? AppColors.accentBlue.withOpacity(0.4) : null,
              borderRadius: BorderRadius.circular(10),
            ),
            child: ElevatedButton(
              onPressed: generating ? null : onGenerate,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: generating
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Generate Quote',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        SizedBox(width: 6),
                        Icon(Icons.chevron_right_rounded, size: 18),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:vertical_living/services/quote/presalesquote.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'material_brand.dart';
// import 'quote_stepper_header.dart';
// import 'quote_preview_screen.dart';

// // ─────────────────────────────────────────────────────────────
// //  Models
// // ─────────────────────────────────────────────────────────────

// /// One furniture instance inside a group (e.g. one "Wardrobe" in
// /// Master Bedroom). Mirrors a single entry of the web's `groupedUnits[label]`
// /// array — { roomId, rIdx, prodId, pIdx, details, name }.
// ///
// /// IMPORTANT: roomKey / prodId / rIdx / pIdx are kept around so the
// /// outgoing payload can be rebuilt into the SAME 4-level nested shape
// /// the backend expects: config[roomKey][rIdx][prodId][pIdx] = {...}.
// /// Losing any one of these is what caused the backend crash
// /// ("Cannot create property 'scopeOfWork' on string 'Wardrobe'") —
// /// without them, the save step had no way to know where each unit's
// /// details object was supposed to live in the nested structure.
// class UnitEntry {
//   final String
//   roomKey; // raw config key, e.g. "master_bedroom" (NOT display-cased)
//   final String roomName; // display label, e.g. "MASTER BEDROOM"
//   final String rIdx; // which instance of this room, e.g. "0"
//   final String prodId; // catalog product id, e.g. "wardrobe"
//   final String pIdx; // which instance of this product within the room, e.g. "0"
//   final String unitName; // furniture label, e.g. "Wardrobe"
//   final double h;
//   final double w;
//   final double d;
//   final int count;

//   // Per-unit overrides (mirrors `details.plywoodId/plywoodType/...` on web)
//   String? plywoodId;
//   String? plywoodName;
//   double plywoodCost = 0; // resolved rate for THIS unit's dimensions
//   String plywoodType; // material type filter, defaults to group's type

//   String? innerId;
//   String? innerName;
//   double innerCost = 0;

//   String? outerId;
//   String? outerName;
//   double outerCost = 0;

//   UnitEntry({
//     required this.roomKey,
//     required this.roomName,
//     required this.rIdx,
//     required this.prodId,
//     required this.pIdx,
//     required this.unitName,
//     required this.h,
//     required this.w,
//     this.d = 0,
//     required this.count,
//     this.plywoodType = 'all',
//   });

//   /// price = (h*w) * plywoodCost * (1 + margin/100)
//   /// Mirrors web exactly: only plywoodCost feeds price, inner/outer do not.
//   double price(double effectiveMarginPercent) {
//     final area = h * w;
//     final multiplier = 1 + (effectiveMarginPercent / 100);
//     return area * plywoodCost * multiplier;
//   }
// }

// /// A group of units sharing the same furniture label (e.g. all "Wardrobe"
// /// units across every room). Mirrors web's `groupedUnits[label]` plus the
// /// per-group plywood fetch + margin state from `CategoryMaterialGroup`.
// class FurnitureGroup {
//   final String label; // e.g. "Wardrobe"
//   final List<UnitEntry> units;

//   List<MaterialBrand> plywoodOptions = [];
//   bool plywoodLoading = true;

//   String masterMaterialType = 'all';
//   double? marginOverride; // null => falls back to global margin

//   FurnitureGroup({required this.label, required this.units});

//   double effectiveMargin(double globalMargin) => marginOverride ?? globalMargin;

//   List<MaterialBrand> get filteredPlywoodOptions {
//     if (masterMaterialType == 'all') return plywoodOptions;
//     return plywoodOptions
//         .where(
//           (b) =>
//               b.materialType.toLowerCase() == masterMaterialType.toLowerCase(),
//         )
//         .toList();
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Helpers
// // ─────────────────────────────────────────────────────────────

// /// Turns "Wardrobe" -> "wardrobe", "TV Unit" -> "tv_unit" as a last-resort
// /// fallback prodId if the incoming config item has no explicit id field.
// /// Prefer real catalog ids (item['id'] / item['prodId'] / item['productId'])
// /// whenever present so round-tripping to the backend's PRODUCT_CATALOG
// /// lookup stays accurate.
// String _slugify(String input) {
//   return input
//       .trim()
//       .toLowerCase()
//       .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
//       .replaceAll(RegExp(r'^_+|_+$'), '');
// }

// // ─────────────────────────────────────────────────────────────
// //  Screen
// // ─────────────────────────────────────────────────────────────

// class QuoteStep4Screen extends StatefulWidget {
//   final Map<String, dynamic> quote;
//   final String organizationId;
//   final Map<String, dynamic> config;
//   final String globalDimType;

//   const QuoteStep4Screen({
//     super.key,
//     required this.quote,
//     required this.organizationId,
//     required this.config,
//     required this.globalDimType,
//   });

//   @override
//   State<QuoteStep4Screen> createState() => _QuoteStep4ScreenState();
// }

// class _QuoteStep4ScreenState extends State<QuoteStep4Screen> {
//   final _profitCtrl = TextEditingController(text: '0');
//   double _globalProfit = 0;

//   late final List<FurnitureGroup> _groups;

//   // Shared across all groups (fetched once) — mirrors web's top-level
//   // innerOptions/outerOptions in PreSalesQuoteStep4.
//   List<MaterialBrand> _innerOptions = [];
//   List<MaterialBrand> _outerOptions = [];

//   static const List<String> _materialTypeOptions = [
//     'all',
//     'commercial',
//     'marine',
//   ];

//   bool _loading = true;
//   bool _generating = false;

//   @override
//   void initState() {
//     super.initState();
//     _groups = _buildGroupsFromConfig();
//     _globalProfit =
//         num.tryParse(
//           widget.quote['globalProfitPercentage']?.toString() ?? '0',
//         )?.toDouble() ??
//         0;
//     _profitCtrl.text = _globalProfit.toStringAsFixed(0);
//     _fetchAllMaterials();
//   }

//   @override
//   void dispose() {
//     _profitCtrl.dispose();
//     super.dispose();
//   }

//   // ── Build furniture groups from config ─────────────────────
//   // Mirrors web's `groupedUnits` useMemo: group by furniture label
//   // (productDef.label), collecting every instance across every room.
//   //
//   // CRITICAL: every UnitEntry keeps roomKey / rIdx / prodId / pIdx so
//   // _generate() can rebuild the exact 4-level nested shape
//   // (config[roomKey][rIdx][prodId][pIdx]) the backend update controller
//   // expects. Previously only a display-cased roomName + unitName label
//   // were kept, which made it impossible to write the payload back into
//   // that nested shape — that mismatch is what produced the 500 error.
//   List<FurnitureGroup> _buildGroupsFromConfig() {
//     final Map<String, List<UnitEntry>> grouped = {};

//     for (final roomEntry in widget.config.entries) {
//       final roomKey = roomEntry.key.toString();
//       final roomName = roomKey.replaceAll('_', ' ').toUpperCase();
//       final roomData = roomEntry.value;
//       if (roomData is! Map) continue;
//       final items = roomData['items'];
//       if (items is! List) continue;

//       // rIdx: if your config ever supports multiple instances of the same
//       // room (e.g. "Master Bedroom 1" vs "2"), that needs to be encoded
//       // upstream in widget.config (e.g. roomData['rIdx']). For now this
//       // defaults to '0', matching a single-instance-per-room assumption.
//       final rIdx = (roomData['rIdx'] ?? '0').toString();

//       for (int itemIdx = 0; itemIdx < items.length; itemIdx++) {
//         final item = items[itemIdx];
//         if (item is! Map) continue;
//         final name = (item['name'] ?? '').toString();
//         if (name.isEmpty) continue;

//         final prodId =
//             (item['id'] ?? item['prodId'] ?? item['productId'])?.toString() ??
//             _slugify(name);

//         final dims = item['dimensions'];
//         final count = (item['count'] as num?)?.toInt() ?? 1;
//         final depth = (item['d'] as num?)?.toDouble() ?? 0;

//         if (dims is List && dims.isNotEmpty) {
//           for (int dimIdx = 0; dimIdx < dims.length; dimIdx++) {
//             final d = dims[dimIdx];
//             final h = (d['height'] as num?)?.toDouble() ?? 0;
//             final w = (d['width'] as num?)?.toDouble() ?? 0;
//             grouped
//                 .putIfAbsent(name, () => [])
//                 .add(
//                   UnitEntry(
//                     roomKey: roomKey,
//                     roomName: roomName,
//                     rIdx: rIdx,
//                     prodId: prodId,
//                     pIdx: '$dimIdx',
//                     unitName: name,
//                     h: h,
//                     w: w,
//                     d: depth,
//                     count: count,
//                   ),
//                 );
//           }
//         } else {
//           grouped
//               .putIfAbsent(name, () => [])
//               .add(
//                 UnitEntry(
//                   roomKey: roomKey,
//                   roomName: roomName,
//                   rIdx: rIdx,
//                   prodId: prodId,
//                   pIdx: '$itemIdx',
//                   unitName: name,
//                   h: 0,
//                   w: 0,
//                   d: depth,
//                   count: count,
//                 ),
//               );
//         }
//       }
//     }

//     return grouped.entries
//         .map((e) => FurnitureGroup(label: e.key, units: e.value))
//         .toList();
//   }

//   // ── Fetch materials: per-group plywood + shared inner/outer ─
//   // Mirrors web exactly:
//   //   - innerLaminate / outerLaminate fetched ONCE, globally
//   //   - plywood fetched ONCE PER GROUP LABEL (e.g. "Wardrobe", "TV Unit")
//   Future<void> _fetchAllMaterials() async {
//     setState(() => _loading = true);
//     try {
//       final globalResults = await Future.wait([
//         PreSalesQuoteAPIs.getMaterialsByCategory(
//           organizationId: widget.organizationId,
//           categoryName: 'inner laminate',
//         ),
//         PreSalesQuoteAPIs.getMaterialsByCategory(
//           organizationId: widget.organizationId,
//           categoryName: 'outer laminate',
//         ),
//       ]);

//       _innerOptions = globalResults[0].map(MaterialBrand.fromJson).toList();
//       _outerOptions = globalResults[1].map(MaterialBrand.fromJson).toList();

//       // One plywood fetch per furniture-group label, in parallel.
//       await Future.wait(
//         _groups.map((group) async {
//           try {
//             final raw = await PreSalesQuoteAPIs.getMaterialsByCategory(
//               organizationId: widget.organizationId,
//               categoryName: group.label,
//             );
//             group.plywoodOptions = raw.map(MaterialBrand.fromJson).toList();
//           } catch (e) {
//             debugPrint('Plywood fetch failed for group "${group.label}": $e');
//             group.plywoodOptions = [];
//           } finally {
//             group.plywoodLoading = false;
//           }
//         }),
//       );

//       if (mounted) setState(() => _loading = false);
//     } catch (e) {
//       debugPrint('Material fetch failed: $e');
//       if (mounted) {
//         setState(() {
//           for (final g in _groups) {
//             g.plywoodLoading = false;
//           }
//           _loading = false;
//         });
//       }
//     }
//   }

//   // ── Apply a plywood brand to every unit in a group ──────────
//   // Mirrors web's master plywood `onChange` in CategoryMaterialGroup:
//   // resolves the dimension-matched rate PER UNIT (since each unit may
//   // have different H×W), not a single flat rate for the whole group.
//   void _applyPlywoodToGroup(FurnitureGroup group, MaterialBrand brand) {
//     for (final unit in group.units) {
//       final result = getDynamicRate(brand.data, unit.h, unit.w);
//       unit.plywoodId = brand.id;
//       unit.plywoodName = brand.name;
//       unit.plywoodCost = result.rate;
//     }
//     setState(() {});
//   }

//   void _applyPlywoodToUnit(UnitEntry unit, MaterialBrand brand) {
//     final result = getDynamicRate(brand.data, unit.h, unit.w);
//     unit.plywoodId = brand.id;
//     unit.plywoodName = brand.name;
//     unit.plywoodCost = result.rate;
//     setState(() {});
//   }

//   void _applyInnerToGroup(FurnitureGroup group, MaterialBrand brand) {
//     for (final unit in group.units) {
//       unit.innerId = brand.id;
//       unit.innerName = brand.name;
//       unit.innerCost = brand.cost;
//     }
//     setState(() {});
//   }

//   void _applyOuterToGroup(FurnitureGroup group, MaterialBrand brand) {
//     for (final unit in group.units) {
//       unit.outerId = brand.id;
//       unit.outerName = brand.name;
//       unit.outerCost = brand.cost;
//     }
//     setState(() {});
//   }

//   // ── Global margin change cascades into existing group overrides ─
//   // Mirrors web: editing the global % loops every group that already has
//   // an override and resets it to the new global value too.
//   void _onGlobalMarginChanged(double value) {
//     setState(() {
//       _globalProfit = value;
//       for (final g in _groups) {
//         if (g.marginOverride != null) g.marginOverride = value;
//       }
//     });
//   }

//   double get _grandTotal {
//     double total = 0;
//     for (final g in _groups) {
//       final margin = g.effectiveMargin(_globalProfit);
//       for (final u in g.units) {
//         total += u.price(margin);
//       }
//     }
//     return total;
//   }

//   String _formatAmount(double v) {
//     if (v == 0) return '₹0';
//     final n = v.round();
//     final s = n.toString();
//     if (s.length <= 3) return '₹$s';
//     final last3 = s.substring(s.length - 3);
//     final rest = s.substring(0, s.length - 3);
//     final formatted = rest.replaceAllMapped(
//       RegExp(r'(\d{1,2})(?=(\d{2})+$)'),
//       (m) => '${m[1]},',
//     );
//     return '₹$formatted,$last3';
//   }

//   // ── Generate & save ────────────────────────────────────────
//   // Rebuilds the SAME 4-level nested shape the web app/backend use:
//   //   config[roomKey][rIdx][prodId][pIdx] = { h, w, plywoodName, ... }
//   // This is what the backend's update controller walks with nested
//   // Object.entries() calls before attaching `scopeOfWork`. Sending a
//   // flattened { roomKey: { items: [...] } } shape instead is what made
//   // the controller's `pIdx` resolve onto a raw field value (a string)
//   // rather than a details object, crashing on `details.scopeOfWork = ...`.
//   Future<void> _generate() async {
//     setState(() => _generating = true);
//     try {
//       final processedConfig = <String, dynamic>{};

//       for (final g in _groups) {
//         final margin = g.effectiveMargin(_globalProfit);

//         for (final u in g.units) {
//           // config[roomKey]
//           final roomBucket =
//               processedConfig.putIfAbsent(u.roomKey, () => <String, dynamic>{})
//                   as Map<String, dynamic>;

//           // config[roomKey][rIdx]
//           final rIdxBucket =
//               roomBucket.putIfAbsent(u.rIdx, () => <String, dynamic>{})
//                   as Map<String, dynamic>;

//           // config[roomKey][rIdx][prodId]
//           final prodBucket =
//               rIdxBucket.putIfAbsent(u.prodId, () => <String, dynamic>{})
//                   as Map<String, dynamic>;

//           // config[roomKey][rIdx][prodId][pIdx] = details
//           prodBucket[u.pIdx] = {
//             'name': u.unitName,
//             'h': u.h,
//             'w': u.w,
//             'd': u.d,
//             'count': u.count,
//             'plywoodId': u.plywoodId,
//             'plywoodName': u.plywoodName,
//             'plywoodCost': u.plywoodCost,
//             'plywoodType': u.plywoodType,
//             'innerId': u.innerId,
//             'innerName': u.innerName,
//             'innerCost': u.innerCost,
//             'outerId': u.outerId,
//             'outerName': u.outerName,
//             'outerCost': u.outerCost,
//             'profitPercentage': margin,
//             'productTotal': u.price(margin),
//           };
//         }
//       }

//       final updated = await PreSalesQuoteAPIs.updateQuote(
//         quoteId: widget.quote['_id'].toString(),
//         organizationId: widget.organizationId,
//         config: processedConfig,
//         totalAmount: _grandTotal,
//         globalProfitPercentage: _globalProfit,
//         globalDimType: widget.globalDimType,
//         status: 'draft',
//       );

//       if (!mounted) return;
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => QuotePreviewScreen(
//             quote: {...widget.quote, ...updated},
//             organizationId: widget.organizationId,
//             processedConfig: processedConfig,
//           ),
//         ),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Failed to generate: $e'),
//           backgroundColor: Colors.red[700],
//           behavior: SnackBarBehavior.floating,
//         ),
//       );
//     } finally {
//       setState(() => _generating = false);
//     }
//   }

//   // ─────────────────────────────────────────────────────────────
//   //  Build
//   // ─────────────────────────────────────────────────────────────
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.bgMain,
//       body: Column(
//         children: [
//           QuoteStepperHeader(
//             quote: widget.quote,
//             currentStep: 4,
//             onBack: () => Navigator.pop(context),
//           ),

//           Container(
//             width: double.infinity,
//             decoration: const BoxDecoration(gradient: AppColors.gradient),
//             padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text(
//                   'TECHNICAL MAPPING & VALUATION',
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 13,
//                     fontWeight: FontWeight.w700,
//                     letterSpacing: 1.0,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 Text(
//                   'Select materials to see live unit pricing',
//                   style: TextStyle(
//                     color: Colors.white.withOpacity(0.75),
//                     fontSize: 11,
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           Expanded(
//             child: _loading
//                 ? const Center(
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         CircularProgressIndicator(color: AppColors.accentBlue),
//                         SizedBox(height: 14),
//                         Text(
//                           'Loading materials...',
//                           style: TextStyle(
//                             color: AppColors.textMuted,
//                             fontSize: 13,
//                           ),
//                         ),
//                       ],
//                     ),
//                   )
//                 : ListView(
//                     padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
//                     children: [
//                       _ProfitMarginCard(
//                         profitCtrl: _profitCtrl,
//                         onChanged: _onGlobalMarginChanged,
//                       ),
//                       const SizedBox(height: 20),

//                       ..._groups.map(
//                         (g) => _FurnitureGroupCard(
//                           group: g,
//                           globalMargin: _globalProfit,
//                           innerOptions: _innerOptions,
//                           outerOptions: _outerOptions,
//                           materialTypeOptions: _materialTypeOptions,
//                           formatAmount: _formatAmount,
//                           onApplyPlywoodToGroup: (brand) =>
//                               _applyPlywoodToGroup(g, brand),
//                           onApplyInnerToGroup: (brand) =>
//                               _applyInnerToGroup(g, brand),
//                           onApplyOuterToGroup: (brand) =>
//                               _applyOuterToGroup(g, brand),
//                           onApplyPlywoodToUnit: _applyPlywoodToUnit,
//                           onGroupMaterialTypeChanged: (type) {
//                             setState(() {
//                               g.masterMaterialType = type;
//                               for (final u in g.units) {
//                                 u.plywoodType = type;
//                                 u.plywoodId = null;
//                                 u.plywoodName = null;
//                                 u.plywoodCost = 0;
//                               }
//                             });
//                           },
//                           onUnitMaterialTypeChanged: (unit, type) {
//                             setState(() {
//                               unit.plywoodType = type;
//                               unit.plywoodId = null;
//                               unit.plywoodName = null;
//                               unit.plywoodCost = 0;
//                             });
//                           },
//                           onGroupMarginChanged: (value) {
//                             setState(() => g.marginOverride = value);
//                           },
//                           onAnyChange: () => setState(() {}),
//                         ),
//                       ),

//                       const SizedBox(height: 100),
//                     ],
//                   ),
//           ),

//           _BottomBar(
//             grandTotal: _formatAmount(_grandTotal),
//             generating: _generating,
//             onBack: () => Navigator.pop(context),
//             onGenerate: _generate,
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Global Profit Margin Card
// // ─────────────────────────────────────────────────────────────
// class _ProfitMarginCard extends StatelessWidget {
//   final TextEditingController profitCtrl;
//   final ValueChanged<double> onChanged;

//   const _ProfitMarginCard({required this.profitCtrl, required this.onChanged});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         gradient: const LinearGradient(
//           colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.circular(14),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.accentBlue.withOpacity(0.18),
//             blurRadius: 16,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//       child: Row(
//         children: [
//           Container(
//             width: 40,
//             height: 40,
//             decoration: BoxDecoration(
//               gradient: AppColors.gradient,
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: const Center(
//               child: Icon(Icons.percent_rounded, color: Colors.white, size: 20),
//             ),
//           ),
//           const SizedBox(width: 14),
//           const Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'GLOBAL VALUATION',
//                   style: TextStyle(
//                     color: Colors.white38,
//                     fontSize: 9,
//                     letterSpacing: 1.2,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//                 SizedBox(height: 3),
//                 Text(
//                   'Profit Margin',
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 14,
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           // Fixed-width input — was already safe, but constrained further
//           // and given a minWidth via ConstrainedBox so very small screens
//           // can't squeeze it into clipping its own text.
//           ConstrainedBox(
//             constraints: const BoxConstraints(minWidth: 56, maxWidth: 70),
//             child: Container(
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.08),
//                 borderRadius: BorderRadius.circular(8),
//                 border: Border.all(color: Colors.white12),
//               ),
//               child: TextField(
//                 controller: profitCtrl,
//                 keyboardType: const TextInputType.numberWithOptions(
//                   decimal: true,
//                 ),
//                 inputFormatters: [
//                   FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
//                 ],
//                 textAlign: TextAlign.center,
//                 style: const TextStyle(
//                   color: Colors.white,
//                   fontWeight: FontWeight.w700,
//                   fontSize: 16,
//                 ),
//                 onChanged: (v) => onChanged(double.tryParse(v) ?? 0),
//                 decoration: const InputDecoration(
//                   isDense: true,
//                   contentPadding: EdgeInsets.symmetric(
//                     horizontal: 8,
//                     vertical: 10,
//                   ),
//                   border: InputBorder.none,
//                 ),
//               ),
//             ),
//           ),
//           const SizedBox(width: 8),
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
//             decoration: BoxDecoration(
//               color: AppColors.accentBlue.withOpacity(0.25),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: const Text(
//               '%',
//               style: TextStyle(
//                 color: Colors.white,
//                 fontWeight: FontWeight.w800,
//                 fontSize: 16,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Furniture Group Card
// //  (one card per furniture label — Wardrobe, TV Unit, etc.)
// //  Mirrors web's <CategoryMaterialGroup>: master selectors at top,
// //  then one row per individual unit below.
// // ─────────────────────────────────────────────────────────────
// class _FurnitureGroupCard extends StatelessWidget {
//   final FurnitureGroup group;
//   final double globalMargin;
//   final List<MaterialBrand> innerOptions;
//   final List<MaterialBrand> outerOptions;
//   final List<String> materialTypeOptions;
//   final String Function(double) formatAmount;

//   final ValueChanged<MaterialBrand> onApplyPlywoodToGroup;
//   final ValueChanged<MaterialBrand> onApplyInnerToGroup;
//   final ValueChanged<MaterialBrand> onApplyOuterToGroup;
//   final void Function(UnitEntry, MaterialBrand) onApplyPlywoodToUnit;
//   final ValueChanged<String> onGroupMaterialTypeChanged;
//   final void Function(UnitEntry, String) onUnitMaterialTypeChanged;
//   final ValueChanged<double> onGroupMarginChanged;
//   final VoidCallback onAnyChange;

//   const _FurnitureGroupCard({
//     required this.group,
//     required this.globalMargin,
//     required this.innerOptions,
//     required this.outerOptions,
//     required this.materialTypeOptions,
//     required this.formatAmount,
//     required this.onApplyPlywoodToGroup,
//     required this.onApplyInnerToGroup,
//     required this.onApplyOuterToGroup,
//     required this.onApplyPlywoodToUnit,
//     required this.onGroupMaterialTypeChanged,
//     required this.onUnitMaterialTypeChanged,
//     required this.onGroupMarginChanged,
//     required this.onAnyChange,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final effectiveMargin = group.effectiveMargin(globalMargin);

//     return Container(
//       margin: const EdgeInsets.only(bottom: 20),
//       clipBehavior: Clip.antiAlias,
//       decoration: BoxDecoration(
//         color: AppColors.bgSurface,
//         borderRadius: BorderRadius.circular(16),
//         border: const Border(
//           left: BorderSide(color: AppColors.accentBlue, width: 5),
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.accentBlue.withOpacity(0.08),
//             blurRadius: 14,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // ── Group header ─────────────────────────────────
//           Padding(
//             padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         group.label.toUpperCase(),
//                         style: const TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.w800,
//                           color: AppColors.textPrimary,
//                         ),
//                         overflow: TextOverflow.ellipsis,
//                         maxLines: 1,
//                       ),
//                       const SizedBox(height: 2),
//                       Text(
//                         'Bulk update ${group.label} units (${group.units.length})',
//                         style: const TextStyle(
//                           fontSize: 10,
//                           color: AppColors.textMuted,
//                           fontWeight: FontWeight.w600,
//                         ),
//                         overflow: TextOverflow.ellipsis,
//                         maxLines: 1,
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // ── Master selector row ──────────────────────────
//           Padding(
//             padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
//             child: group.plywoodLoading
//                 ? const Padding(
//                     padding: EdgeInsets.symmetric(vertical: 8),
//                     child: Row(
//                       children: [
//                         SizedBox(
//                           width: 14,
//                           height: 14,
//                           child: CircularProgressIndicator(
//                             strokeWidth: 2,
//                             color: AppColors.accentBlue,
//                           ),
//                         ),
//                         SizedBox(width: 8),
//                         Text(
//                           'Loading plywood options...',
//                           style: TextStyle(
//                             fontSize: 11,
//                             color: AppColors.textMuted,
//                           ),
//                         ),
//                       ],
//                     ),
//                   )
//                 : Wrap(
//                     spacing: 10,
//                     runSpacing: 10,
//                     children: [
//                       _MaterialTypeDropdown(
//                         value: group.masterMaterialType,
//                         options: materialTypeOptions,
//                         onChanged: onGroupMaterialTypeChanged,
//                       ),
//                       _MasterBrandDropdown(
//                         label: 'Plywood',
//                         accent: AppColors.accentBlue,
//                         options: group.filteredPlywoodOptions,
//                         sampleUnit: group.units.isNotEmpty
//                             ? group.units.first
//                             : null,
//                         onSelected: onApplyPlywoodToGroup,
//                       ),
//                       _MasterBrandDropdown(
//                         label: 'Inner Laminate',
//                         accent: const Color(0xFF22C55E),
//                         options: innerOptions,
//                         sampleUnit: null,
//                         onSelected: onApplyInnerToGroup,
//                       ),
//                       _MasterBrandDropdown(
//                         label: 'Outer Laminate',
//                         accent: const Color(0xFFF97316),
//                         options: outerOptions,
//                         sampleUnit: null,
//                         onSelected: onApplyOuterToGroup,
//                       ),
//                       _GroupMarginField(
//                         value: effectiveMargin,
//                         onChanged: onGroupMarginChanged,
//                       ),
//                     ],
//                   ),
//           ),

//           const Divider(height: 1, color: Color(0xFFE2E8F0)),

//           // ── Individual unit rows ─────────────────────────
//           ...group.units.map(
//             (unit) => _UnitRow(
//               unit: unit,
//               margin: effectiveMargin,
//               plywoodOptionsForType: group.plywoodOptions
//                   .where(
//                     (b) =>
//                         unit.plywoodType == 'all' ||
//                         b.materialType.toLowerCase() ==
//                             unit.plywoodType.toLowerCase(),
//                   )
//                   .toList(),
//               innerOptions: innerOptions,
//               outerOptions: outerOptions,
//               materialTypeOptions: materialTypeOptions,
//               formatAmount: formatAmount,
//               onPlywoodSelected: (brand) => onApplyPlywoodToUnit(unit, brand),
//               onMaterialTypeChanged: (type) =>
//                   onUnitMaterialTypeChanged(unit, type),
//               onAnyChange: onAnyChange,
//             ),
//           ),
//           const SizedBox(height: 8),
//         ],
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Material type dropdown (group-level)
// // ─────────────────────────────────────────────────────────────
// class _MaterialTypeDropdown extends StatelessWidget {
//   final String value;
//   final List<String> options;
//   final ValueChanged<String> onChanged;

//   const _MaterialTypeDropdown({
//     required this.value,
//     required this.options,
//     required this.onChanged,
//   });

//   String _label(String o) => o.length <= 3
//       ? o.toUpperCase()
//       : '${o[0].toUpperCase()}${o.substring(1)}';

//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       width: 130,
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           const Text(
//             'MATERIAL TYPE',
//             style: TextStyle(
//               fontSize: 8,
//               fontWeight: FontWeight.w700,
//               color: Colors.amber,
//               letterSpacing: 0.5,
//             ),
//             overflow: TextOverflow.ellipsis,
//             maxLines: 1,
//           ),
//           const SizedBox(height: 4),
//           Container(
//             decoration: BoxDecoration(
//               color: AppColors.bgCard,
//               borderRadius: BorderRadius.circular(8),
//               border: Border.all(color: const Color(0xFFE2E8F0)),
//             ),
//             child: DropdownButtonHideUnderline(
//               child: DropdownButton<String>(
//                 value: value,
//                 isExpanded: true,
//                 isDense: true,
//                 icon: const Icon(
//                   Icons.keyboard_arrow_down_rounded,
//                   size: 15,
//                   color: AppColors.textMuted,
//                 ),
//                 padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
//                 items: options
//                     .map(
//                       (o) => DropdownMenuItem(
//                         value: o,
//                         child: Text(
//                           _label(o),
//                           style: const TextStyle(
//                             fontSize: 10,
//                             color: AppColors.textPrimary,
//                           ),
//                           overflow: TextOverflow.ellipsis,
//                           maxLines: 1,
//                         ),
//                       ),
//                     )
//                     .toList(),
//                 onChanged: (v) {
//                   if (v != null) onChanged(v);
//                 },
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Master brand dropdown — applies to ALL units in the group.
// //  Shows the dimension-matched rate per option (only meaningful
// //  for plywood; inner/outer show flat cost).
// // ─────────────────────────────────────────────────────────────
// class _MasterBrandDropdown extends StatelessWidget {
//   final String label;
//   final Color accent;
//   final List<MaterialBrand> options;
//   final UnitEntry? sampleUnit; // used to preview dimension-matched rate
//   final ValueChanged<MaterialBrand> onSelected;

//   const _MasterBrandDropdown({
//     required this.label,
//     required this.accent,
//     required this.options,
//     required this.sampleUnit,
//     required this.onSelected,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final hasOptions = options.isNotEmpty;

//     return SizedBox(
//       width: 210,
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Text(
//             'MASTER ${label.toUpperCase()}',
//             style: TextStyle(
//               fontSize: 8,
//               fontWeight: FontWeight.w700,
//               color: accent,
//               letterSpacing: 0.5,
//             ),
//             overflow: TextOverflow.ellipsis,
//             maxLines: 1,
//           ),
//           const SizedBox(height: 4),
//           Container(
//             decoration: BoxDecoration(
//               color: AppColors.bgCard,
//               borderRadius: BorderRadius.circular(8),
//               border: Border.all(
//                 color: hasOptions
//                     ? const Color(0xFFE2E8F0)
//                     : Colors.amber.shade200,
//               ),
//             ),
//             child: !hasOptions
//                 ? Padding(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 10,
//                       vertical: 10,
//                     ),
//                     child: Text(
//                       'No $label brands found',
//                       style: const TextStyle(
//                         fontSize: 10,
//                         color: Colors.red,
//                         fontWeight: FontWeight.w600,
//                       ),
//                       overflow: TextOverflow.ellipsis,
//                       maxLines: 1,
//                     ),
//                   )
//                 : DropdownButtonHideUnderline(
//                     child: DropdownButton<String>(
//                       isExpanded: true,
//                       isDense: true,
//                       hint: Text(
//                         'Apply $label to all...',
//                         style: const TextStyle(
//                           fontSize: 10,
//                           color: AppColors.textMuted,
//                         ),
//                         overflow: TextOverflow.ellipsis,
//                         maxLines: 1,
//                       ),
//                       icon: const Icon(
//                         Icons.keyboard_arrow_down_rounded,
//                         size: 15,
//                         color: AppColors.textMuted,
//                       ),
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 8,
//                         vertical: 7,
//                       ),
//                       items: options.map((o) {
//                         String rateText = '';
//                         if (sampleUnit != null) {
//                           final r = getDynamicRate(
//                             o.data,
//                             sampleUnit!.h,
//                             sampleUnit!.w,
//                           );
//                           rateText = '  ₹${r.rate.toStringAsFixed(0)}/sqft';
//                         } else if (o.cost > 0) {
//                           rateText = '  ₹${o.cost.toStringAsFixed(0)}/sqft';
//                         }
//                         return DropdownMenuItem(
//                           value: o.id,
//                           child: Text(
//                             '${o.name} | ${o.thickness}mm$rateText',
//                             style: const TextStyle(
//                               fontSize: 10,
//                               color: AppColors.textPrimary,
//                             ),
//                             overflow: TextOverflow.ellipsis,
//                             maxLines: 1,
//                           ),
//                         );
//                       }).toList(),
//                       onChanged: (id) {
//                         final brand = options.firstWhere((o) => o.id == id);
//                         onSelected(brand);
//                       },
//                     ),
//                   ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Group margin override field
// // ─────────────────────────────────────────────────────────────
// class _GroupMarginField extends StatefulWidget {
//   final double value;
//   final ValueChanged<double> onChanged;

//   const _GroupMarginField({required this.value, required this.onChanged});

//   @override
//   State<_GroupMarginField> createState() => _GroupMarginFieldState();
// }

// class _GroupMarginFieldState extends State<_GroupMarginField> {
//   late final TextEditingController _ctrl;

//   @override
//   void initState() {
//     super.initState();
//     _ctrl = TextEditingController(text: widget.value.toStringAsFixed(0));
//   }

//   @override
//   void didUpdateWidget(covariant _GroupMarginField old) {
//     super.didUpdateWidget(old);
//     final text = widget.value.toStringAsFixed(0);
//     if (_ctrl.text != text && !_ctrl.selection.isValid) {
//       _ctrl.text = text;
//     }
//   }

//   @override
//   void dispose() {
//     _ctrl.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       width: 100,
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           const Text(
//             'GROUP MARGIN',
//             style: TextStyle(
//               fontSize: 8,
//               fontWeight: FontWeight.w700,
//               color: AppColors.accentBlue,
//               letterSpacing: 0.5,
//             ),
//             overflow: TextOverflow.ellipsis,
//             maxLines: 1,
//           ),
//           const SizedBox(height: 4),
//           Container(
//             decoration: BoxDecoration(
//               color: AppColors.bgCard,
//               borderRadius: BorderRadius.circular(8),
//               border: Border.all(color: const Color(0xFFE2E8F0)),
//             ),
//             child: TextField(
//               controller: _ctrl,
//               keyboardType: const TextInputType.numberWithOptions(
//                 decimal: true,
//               ),
//               inputFormatters: [
//                 FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
//               ],
//               style: const TextStyle(
//                 fontSize: 12,
//                 fontWeight: FontWeight.w700,
//                 color: AppColors.textPrimary,
//               ),
//               decoration: const InputDecoration(
//                 isDense: true,
//                 suffixText: '%',
//                 suffixStyle: TextStyle(
//                   fontSize: 10,
//                   color: AppColors.textMuted,
//                 ),
//                 contentPadding: EdgeInsets.symmetric(
//                   horizontal: 10,
//                   vertical: 9,
//                 ),
//                 border: InputBorder.none,
//               ),
//               onChanged: (v) => widget.onChanged(double.tryParse(v) ?? 0),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Individual unit row — shows live price + per-unit overrides
// // ─────────────────────────────────────────────────────────────
// class _UnitRow extends StatelessWidget {
//   final UnitEntry unit;
//   final double margin;
//   final List<MaterialBrand> plywoodOptionsForType;
//   final List<MaterialBrand> innerOptions;
//   final List<MaterialBrand> outerOptions;
//   final List<String> materialTypeOptions;
//   final String Function(double) formatAmount;
//   final ValueChanged<MaterialBrand> onPlywoodSelected;
//   final ValueChanged<String> onMaterialTypeChanged;
//   final VoidCallback onAnyChange;

//   const _UnitRow({
//     required this.unit,
//     required this.margin,
//     required this.plywoodOptionsForType,
//     required this.innerOptions,
//     required this.outerOptions,
//     required this.materialTypeOptions,
//     required this.formatAmount,
//     required this.onPlywoodSelected,
//     required this.onMaterialTypeChanged,
//     required this.onAnyChange,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final price = unit.price(margin);

//     return Container(
//       margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
//       decoration: BoxDecoration(
//         color: AppColors.bgCard,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: const Color(0xFFE2E8F0)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
//             child: Row(
//               children: [
//                 // Room badge — capped width + ellipsis so a long room
//                 // name (e.g. "MASTER BEDROOM 2") can never push the
//                 // price off the right edge. This, combined with the
//                 // Flexible+FittedBox price below, is what removes the
//                 // 17px RenderFlex overflow.
//                 ConstrainedBox(
//                   constraints: const BoxConstraints(maxWidth: 110),
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 8,
//                       vertical: 3,
//                     ),
//                     decoration: BoxDecoration(
//                       color: AppColors.accentBlue,
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                     child: Text(
//                       unit.roomName,
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontSize: 9,
//                         fontWeight: FontWeight.w700,
//                       ),
//                       overflow: TextOverflow.ellipsis,
//                       maxLines: 1,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: Text(
//                     '${unit.h}H × ${unit.w}W ft',
//                     style: const TextStyle(
//                       fontSize: 11,
//                       fontWeight: FontWeight.w600,
//                       color: AppColors.textSecond,
//                     ),
//                     overflow: TextOverflow.ellipsis,
//                     maxLines: 1,
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 // Price — wrapped in Flexible + FittedBox so it shrinks
//                 // to fit available space instead of overflowing when the
//                 // room badge + dimension text + price can't all fit at
//                 // their natural widths on a narrow screen.
//                 Flexible(
//                   child: FittedBox(
//                     fit: BoxFit.scaleDown,
//                     alignment: Alignment.centerRight,
//                     child: Text(
//                       formatAmount(price),
//                       style: const TextStyle(
//                         fontSize: 14,
//                         fontWeight: FontWeight.w800,
//                         color: Color(0xFF22C55E),
//                       ),
//                       maxLines: 1,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const Divider(height: 1, color: Color(0xFFE2E8F0)),
//           Padding(
//             padding: const EdgeInsets.all(12),
//             child: Wrap(
//               spacing: 10,
//               runSpacing: 10,
//               children: [
//                 _MaterialTypeDropdown(
//                   value: unit.plywoodType,
//                   options: materialTypeOptions,
//                   onChanged: onMaterialTypeChanged,
//                 ),
//                 _UnitBrandDropdown(
//                   label: 'Plywood',
//                   accent: AppColors.accentBlue,
//                   options: plywoodOptionsForType,
//                   selectedId: unit.plywoodId,
//                   unit: unit,
//                   onSelected: onPlywoodSelected,
//                 ),
//                 _UnitBrandDropdown(
//                   label: 'Inner Laminate',
//                   accent: const Color(0xFF22C55E),
//                   options: innerOptions,
//                   selectedId: unit.innerId,
//                   unit: null,
//                   onSelected: (brand) {
//                     unit.innerId = brand.id;
//                     unit.innerName = brand.name;
//                     unit.innerCost = brand.cost;
//                     onAnyChange();
//                   },
//                 ),
//                 _UnitBrandDropdown(
//                   label: 'Outer Laminate',
//                   accent: const Color(0xFFF97316),
//                   options: outerOptions,
//                   selectedId: unit.outerId,
//                   unit: null,
//                   onSelected: (brand) {
//                     unit.outerId = brand.id;
//                     unit.outerName = brand.name;
//                     unit.outerCost = brand.cost;
//                     onAnyChange();
//                   },
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _UnitBrandDropdown extends StatelessWidget {
//   final String label;
//   final Color accent;
//   final List<MaterialBrand> options;
//   final String? selectedId;
//   final UnitEntry? unit; // non-null only for plywood (dimension matching)
//   final ValueChanged<MaterialBrand> onSelected;

//   const _UnitBrandDropdown({
//     required this.label,
//     required this.accent,
//     required this.options,
//     required this.selectedId,
//     required this.unit,
//     required this.onSelected,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final hasOptions = options.isNotEmpty;

//     return SizedBox(
//       width: 190,
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Text(
//             label.toUpperCase(),
//             style: TextStyle(
//               fontSize: 8,
//               fontWeight: FontWeight.w700,
//               color: accent,
//               letterSpacing: 0.5,
//             ),
//             overflow: TextOverflow.ellipsis,
//             maxLines: 1,
//           ),
//           const SizedBox(height: 4),
//           Container(
//             decoration: BoxDecoration(
//               color: AppColors.bgSurface,
//               borderRadius: BorderRadius.circular(8),
//               border: Border.all(
//                 color: hasOptions
//                     ? const Color(0xFFE2E8F0)
//                     : Colors.amber.shade200,
//               ),
//             ),
//             child: !hasOptions
//                 ? const Padding(
//                     padding: EdgeInsets.symmetric(horizontal: 10, vertical: 9),
//                     child: Text(
//                       'No brands found',
//                       style: TextStyle(
//                         fontSize: 10,
//                         color: Colors.red,
//                         fontWeight: FontWeight.w600,
//                       ),
//                       overflow: TextOverflow.ellipsis,
//                       maxLines: 1,
//                     ),
//                   )
//                 : DropdownButtonHideUnderline(
//                     child: DropdownButton<String>(
//                       isExpanded: true,
//                       isDense: true,
//                       value:
//                           (selectedId != null &&
//                               options.any((o) => o.id == selectedId))
//                           ? selectedId
//                           : null,
//                       hint: const Text(
//                         'Select Brand',
//                         style: TextStyle(
//                           fontSize: 10,
//                           color: AppColors.textMuted,
//                         ),
//                         overflow: TextOverflow.ellipsis,
//                         maxLines: 1,
//                       ),
//                       icon: const Icon(
//                         Icons.keyboard_arrow_down_rounded,
//                         size: 14,
//                         color: AppColors.textMuted,
//                       ),
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 8,
//                         vertical: 6,
//                       ),
//                       items: options.map((o) {
//                         String rateText = '';
//                         if (unit != null) {
//                           final r = getDynamicRate(o.data, unit!.h, unit!.w);
//                           rateText = r.matchedKey != null
//                               ? '  ₹${r.rate.toStringAsFixed(0)}/sqft'
//                               : '  no dim match';
//                         } else if (o.cost > 0) {
//                           rateText = '  ₹${o.cost.toStringAsFixed(0)}/sqft';
//                         }
//                         return DropdownMenuItem(
//                           value: o.id,
//                           child: Text(
//                             '${o.name} | ${o.thickness}mm$rateText',
//                             style: const TextStyle(
//                               fontSize: 10,
//                               color: AppColors.textPrimary,
//                             ),
//                             overflow: TextOverflow.ellipsis,
//                             maxLines: 1,
//                           ),
//                         );
//                       }).toList(),
//                       onChanged: (id) {
//                         final brand = options.firstWhere((o) => o.id == id);
//                         onSelected(brand);
//                       },
//                     ),
//                   ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Bottom Bar
// // ─────────────────────────────────────────────────────────────
// class _BottomBar extends StatelessWidget {
//   final String grandTotal;
//   final bool generating;
//   final VoidCallback onBack;
//   final VoidCallback onGenerate;

//   const _BottomBar({
//     required this.grandTotal,
//     required this.generating,
//     required this.onBack,
//     required this.onGenerate,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: AppColors.bgSurface,
//       padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
//       child: Row(
//         children: [
//           // Grand total block — wrapped in Flexible so on very narrow
//           // screens it shrinks instead of pushing the buttons out and
//           // causing overflow on the right.
//           Flexible(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 const Text(
//                   'GRAND TOTAL',
//                   style: TextStyle(
//                     fontSize: 9,
//                     color: AppColors.textMuted,
//                     fontWeight: FontWeight.w600,
//                     letterSpacing: 0.8,
//                   ),
//                   overflow: TextOverflow.ellipsis,
//                   maxLines: 1,
//                 ),
//                 FittedBox(
//                   fit: BoxFit.scaleDown,
//                   alignment: Alignment.centerLeft,
//                   child: Text(
//                     grandTotal,
//                     style: const TextStyle(
//                       fontSize: 20,
//                       fontWeight: FontWeight.w800,
//                       color: AppColors.textPrimary,
//                     ),
//                     maxLines: 1,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(width: 10),
//           OutlinedButton(
//             onPressed: generating ? null : onBack,
//             style: OutlinedButton.styleFrom(
//               padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//               side: const BorderSide(color: Color(0xFFE2E8F0)),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(10),
//               ),
//             ),
//             child: const Text(
//               'BACK',
//               style: TextStyle(
//                 color: AppColors.textSecond,
//                 fontWeight: FontWeight.w600,
//                 fontSize: 12,
//               ),
//             ),
//           ),
//           const SizedBox(width: 10),
//           DecoratedBox(
//             decoration: BoxDecoration(
//               gradient: generating ? null : AppColors.gradient,
//               color: generating ? AppColors.accentBlue.withOpacity(0.4) : null,
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: ElevatedButton(
//               onPressed: generating ? null : onGenerate,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.transparent,
//                 shadowColor: Colors.transparent,
//                 foregroundColor: Colors.white,
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 22,
//                   vertical: 12,
//                 ),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//               ),
//               child: generating
//                   ? const SizedBox(
//                       width: 18,
//                       height: 18,
//                       child: CircularProgressIndicator(
//                         strokeWidth: 2,
//                         color: Colors.white,
//                       ),
//                     )
//                   : const Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Text(
//                           'Generate Quote',
//                           style: TextStyle(
//                             fontWeight: FontWeight.w700,
//                             fontSize: 13,
//                           ),
//                         ),
//                         SizedBox(width: 6),
//                         Icon(Icons.chevron_right_rounded, size: 18),
//                       ],
//                     ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
