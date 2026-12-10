// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:vertical_living/services/quote/quote_varient_apis.dart';
// import 'package:vertical_living/theme/app_colors.dart';

// // ─────────────────────────────────────────────────────
// // Local models (parsed from raw API maps)
// // ─────────────────────────────────────────────────────

// class _BrandRate {
//   final String id;
//   final String brandName;
//   final String thickness; // e.g. "12", "18"
//   final double rs;

//   _BrandRate({
//     required this.id,
//     required this.brandName,
//     required this.thickness,
//     required this.rs,
//   });

//   factory _BrandRate.fromJson(Map<String, dynamic> j) {
//     final d = (j['data'] ?? {}) as Map<String, dynamic>;
//     final brand = (d['Brand'] ?? d['brand'] ?? '').toString().trim();
//     final thk = (d['thickness (mm)'] ?? d['thickness'] ?? d['Thickness'] ?? '')
//         .toString()
//         .trim();
//     final rs =
//         double.tryParse((d['Rs'] ?? d['rs'] ?? d['rS'] ?? 0).toString()) ?? 0;
//     return _BrandRate(
//       id: (j['_id'] ?? '').toString(),
//       brandName: brand,
//       thickness: thk,
//       rs: rs,
//     );
//   }
// }

// class _BrandOption {
//   final String id;
//   final String label;
//   _BrandOption({required this.id, required this.label});
// }

// // ─────────────────────────────────────────────────────
// // Detail Screen
// // ─────────────────────────────────────────────────────

// class QuoteVariantDetailScreen extends StatefulWidget {
//   final String organizationId;
//   final String quoteId;
//   final String quoteName;
//   final String quoteNo;

//   const QuoteVariantDetailScreen({
//     super.key,
//     required this.organizationId,
//     required this.quoteId,
//     required this.quoteName,
//     required this.quoteNo,
//   });

//   @override
//   State<QuoteVariantDetailScreen> createState() =>
//       _QuoteVariantDetailScreenState();
// }

// class _QuoteVariantDetailScreenState extends State<QuoteVariantDetailScreen> {
//   // ── Raw API data ──────────────────────────────────
//   Map<String, dynamic>? _quote;
//   List<_BrandRate> _plywoodBrands = [];
//   List<_BrandRate> _innerBrands = [];
//   List<_BrandRate> _outerBrands = [];

//   bool _loading = true;
//   bool _generating = false;
//   String? _error;

//   // ── Global controls ────────────────────────────────
//   double _globalTransportation = 0;
//   double _globalProfitPercent = 0;
//   double _commonProfitOverride = 0;

//   // ── Brand selections ───────────────────────────────
//   // We store the brand NAME (label) since that's what rates lookups use
//   String? _selectedPlywoodId;
//   String? _selectedInnerId;
//   String? _selectedOuterId;

//   // ── Per-furniture profit overrides ─────────────────
//   // index → profit %
//   Map<int, double> _furnitureProfitMap = {};

//   // ── Common materials (editable profit per row) ─────
//   List<Map<String, dynamic>> _commonMaterials = [];

//   // ── Furniture list (mutable for profit updates) ────
//   List<Map<String, dynamic>> _furnitures = [];

//   static const double _sheetSqft = 32.0;
//   static const double _labourCostPlaceholder = 1800.0; // replace with API value

//   final _rupee = NumberFormat.currency(
//     locale: 'en_IN',
//     symbol: '₹',
//     decimalDigits: 0,
//   );

//   @override
//   void initState() {
//     super.initState();
//     _loadAll();
//   }

//   // ── Load everything in parallel ───────────────────
//   Future<void> _loadAll() async {
//     setState(() {
//       _loading = true;
//       _error = null;
//     });
//     try {
//       final results = await Future.wait([
//         QuoteVariantService.getSingleQuote(
//           organizationId: widget.organizationId,
//           id: widget.quoteId,
//         ),
//         QuoteVariantService.getMaterialsByCategory(
//           organizationId: widget.organizationId,
//           categoryName: 'plywood',
//         ),
//         QuoteVariantService.getMaterialsByCategory(
//           organizationId: widget.organizationId,
//           categoryName: 'inner laminate',
//         ),
//         QuoteVariantService.getMaterialsByCategory(
//           organizationId: widget.organizationId,
//           categoryName: 'outer laminate',
//         ),
//       ]);

//       final quoteData = results[0] as Map<String, dynamic>;
//       final plywoodRaw = results[1] as List<dynamic>;
//       final innerRaw = results[2] as List<dynamic>;
//       final outerRaw = results[3] as List<dynamic>;

//       // Parse brands
//       _plywoodBrands = plywoodRaw
//           .map((e) => _BrandRate.fromJson(e as Map<String, dynamic>))
//           .where((b) => b.brandName.isNotEmpty)
//           .toList();
//       _innerBrands = innerRaw
//           .map((e) => _BrandRate.fromJson(e as Map<String, dynamic>))
//           .where((b) => b.brandName.isNotEmpty)
//           .toList();
//       _outerBrands = outerRaw
//           .map((e) => _BrandRate.fromJson(e as Map<String, dynamic>))
//           .where((b) => b.brandName.isNotEmpty)
//           .toList();

//       // The API returns either { data: {...} } or the quote directly
//       _quote = quoteData['quote'] as Map<String, dynamic>? ?? quoteData;

//       // Hydrate state from quote
//       _globalTransportation = (_quote!['globalTransportation'] ?? 0).toDouble();
//       _globalProfitPercent = (_quote!['globalProfitPercent'] ?? 0).toDouble();
//       _commonProfitOverride = (_quote!['commonProfitOverride'] ?? 0).toDouble();

//       // Deep-copy furnitures so we can mutate profit overrides
//       _furnitures = (_quote!['furnitures'] as List? ?? [])
//           .map((e) => Map<String, dynamic>.from(e as Map))
//           .toList();

//       // Init per-furniture profit from saved data or global
//       _furnitureProfitMap = {};
//       for (int i = 0; i < _furnitures.length; i++) {
//         _furnitureProfitMap[i] =
//             (_furnitures[i]['furnitureProfit'] ?? _globalProfitPercent)
//                 .toDouble();
//       }

//       // Deep-copy common materials
//       _commonMaterials = (_quote!['commonMaterials'] as List? ?? [])
//           .map((e) => Map<String, dynamic>.from(e as Map))
//           .toList();

//       // Pre-select saved brands using the saved IDs from the quote
//       final savedPlyId = (_quote!['plywoodBrandId'] ?? '').toString();
//       final savedInnerId = (_quote!['innerLaminateId'] ?? '').toString();
//       final savedOuterId = (_quote!['outerLaminateId'] ?? '').toString();

//       if (savedPlyId.isNotEmpty) _selectedPlywoodId = savedPlyId;
//       if (savedInnerId.isNotEmpty) _selectedInnerId = savedInnerId;
//       if (savedOuterId.isNotEmpty) _selectedOuterId = savedOuterId;

//       setState(() => _loading = false);
//     } catch (e) {
//       if (!mounted) return;
//       setState(() {
//         _error = e.toString();
//         _loading = false;
//       });
//     }
//   }

//   // ── Brand helpers ─────────────────────────────────
//   List<_BrandOption> _toOptions(List<_BrandRate> rates) {
//     final seen = <String>{};
//     return rates
//         .where((r) => r.brandName.isNotEmpty && seen.add(r.brandName))
//         .map((r) => _BrandOption(id: r.id, label: r.brandName))
//         .toList();
//   }

//   // Group by brandName for rate lookup
//   Map<String, List<_BrandRate>> _groupByBrand(List<_BrandRate> rates) {
//     final map = <String, List<_BrandRate>>{};
//     for (final r in rates) {
//       map.putIfAbsent(r.brandName, () => []).add(r);
//     }
//     return map;
//   }

//   String? _brandLabelById(String? id, List<_BrandRate> rates) {
//     if (id == null || id.isEmpty) return null;
//     try {
//       return rates.firstWhere((r) => r.id == id).brandName;
//     } catch (_) {
//       return null;
//     }
//   }

//   double _getRateForThickness(double thickness, List<_BrandRate> rates) {
//     final thkStr = thickness.toStringAsFixed(0).replaceAll('.0', '');
//     try {
//       return rates
//           .firstWhere((r) => r.thickness.replaceAll('mm', '').trim() == thkStr)
//           .rs;
//     } catch (_) {
//       return 0;
//     }
//   }

//   // ── Total calculations ────────────────────────────
//   double _calcFurnitureTotal(Map<String, dynamic> f, int idx) {
//     final typeOfWork = (f['typeOfWork'] ?? 'modular').toString();
//     final profit = _furnitureProfitMap[idx] ?? _globalProfitPercent;
//     final multiplier = 1 + (profit / 100);

//     if (typeOfWork == 'non-modular') {
//       final works = (f['works'] as List? ?? []);
//       final totalRows = works.length;
//       if (totalRows == 0) return 0;
//       final base = works[0] as Map<String, dynamic>;
//       final noofLabours = (base['noofLabours'] ?? 0).toDouble();
//       final noofDays = (base['noofDays'] ?? 0).toDouble();
//       final labRate = (base['labourRate'] ?? 0).toDouble();
//       final totalLabour = noofLabours * noofDays * labRate;
//       final labourPerRow = totalLabour / totalRows;

//       double total = 0;
//       for (final w in works) {
//         final wm = w as Map<String, dynamic>;
//         final sqft = (wm['totalSqft'] ?? 0).toDouble();
//         final matRate = (wm['sqftRate'] ?? 0).toDouble();
//         total += ((sqft * matRate) + labourPerRow) * multiplier;
//       }
//       return total;
//     }

//     // Modular
//     final plywoodLabel = _brandLabelById(_selectedPlywoodId, _plywoodBrands);
//     final innerLabel = _brandLabelById(_selectedInnerId, _innerBrands);
//     final outerLabel = _brandLabelById(_selectedOuterId, _outerBrands);

//     final plyRates = plywoodLabel != null
//         ? (_groupByBrand(_plywoodBrands)[plywoodLabel] ?? [])
//         : <_BrandRate>[];
//     final innerRates = innerLabel != null
//         ? (_groupByBrand(_innerBrands)[innerLabel] ?? [])
//         : <_BrandRate>[];
//     final outerRates = outerLabel != null
//         ? (_groupByBrand(_outerBrands)[outerLabel] ?? [])
//         : <_BrandRate>[];

//     final coreList = (f['coreMaterials'] as List? ?? []);
//     final totalRows = coreList.length;
//     if (totalRows == 0) return 0;

//     final base = coreList[0] as Map<String, dynamic>;
//     final totalLabour =
//         (base['carpenters'] ?? 0).toDouble() *
//         (base['days'] ?? 0).toDouble() *
//         _labourCostPlaceholder;
//     final labourWithProfit =
//         totalLabour * (1 + (base['profitOnLabour'] ?? 0).toDouble() / 100);
//     final labourPerRow = labourWithProfit / totalRows;
//     final fabPerRow = (f['fabricationCost'] ?? 0).toDouble() / totalRows;

//     double coreTotal = 0;
//     for (final row in coreList) {
//       final r = row as Map<String, dynamic>;
//       final ply = (r['plywoodNos'] ?? {}) as Map<String, dynamic>;
//       final inner = (r['innerLaminate'] ?? {}) as Map<String, dynamic>;
//       final outer = (r['outerLaminate'] ?? {}) as Map<String, dynamic>;

//       final plyRate = _getRateForThickness(
//         (ply['thickness'] ?? 0).toDouble(),
//         plyRates,
//       );
//       final innerRate = _getRateForThickness(
//         (inner['thickness'] ?? 0).toDouble(),
//         innerRates,
//       );
//       final outerRate = _getRateForThickness(
//         (outer['thickness'] ?? 0).toDouble(),
//         outerRates,
//       );

//       final matBase =
//           (ply['quantity'] ?? 0).toDouble() * plyRate * _sheetSqft +
//           (inner['quantity'] ?? 0).toDouble() * innerRate * _sheetSqft +
//           (outer['quantity'] ?? 0).toDouble() * outerRate * _sheetSqft;

//       final matWithProfit =
//           matBase * (1 + (r['profitOnMaterial'] ?? 0).toDouble() / 100);
//       coreTotal += (matWithProfit + labourPerRow + fabPerRow) * multiplier;
//     }

//     double simpleTotal(List rows, {bool isGlue = false}) {
//       double t = 0;
//       for (final row in rows) {
//         final r = row as Map<String, dynamic>;
//         final base = isGlue
//             ? (r['cost'] ?? 0).toDouble()
//             : (r['quantity'] ?? 0).toDouble() * (r['cost'] ?? 0).toDouble();
//         final profit = base * ((r['profitOnMaterial'] ?? 0).toDouble() / 100);
//         t += (base + profit) * multiplier;
//       }
//       return t;
//     }

//     return coreTotal +
//         simpleTotal(f['fittingsAndAccessories'] as List? ?? []) +
//         simpleTotal(f['glues'] as List? ?? [], isGlue: true) +
//         simpleTotal(f['nonBrandMaterials'] as List? ?? []);
//   }

//   double _calcCommonRowTotal(Map<String, dynamic> row) {
//     final base =
//         (row['quantity'] ?? 0).toDouble() * (row['cost'] ?? 0).toDouble();
//     final rowProfit = (row['profitOnMaterial'] ?? 0).toDouble();
//     final effectiveProfit = rowProfit > 0 ? rowProfit : _commonProfitOverride;
//     final multiplier = 1 + (effectiveProfit / 100);
//     // transport split
//     int totalRows =
//         _furnitures.fold(0, (acc, f) {
//           if ((f['typeOfWork'] ?? 'modular') == 'non-modular')
//             return acc + (f['works'] as List? ?? []).length;
//           return acc +
//               (f['coreMaterials'] as List? ?? []).length +
//               (f['fittingsAndAccessories'] as List? ?? []).length +
//               (f['glues'] as List? ?? []).length +
//               (f['nonBrandMaterials'] as List? ?? []).length;
//         }) +
//         _commonMaterials.length;
//     final transportPerRow = totalRows > 0
//         ? _globalTransportation / totalRows
//         : 0;
//     return base * multiplier + transportPerRow;
//   }

//   double get _grandTotal {
//     double total = 0;
//     for (int i = 0; i < _furnitures.length; i++) {
//       total += _calcFurnitureTotal(_furnitures[i], i);
//     }
//     total += _commonMaterials.fold(0.0, (s, r) => s + _calcCommonRowTotal(r));
//     return total;
//   }

//   double get _rawCostWithoutProfit {
//     double total = 0;
//     for (final f in _furnitures) {
//       final typeOfWork = (f['typeOfWork'] ?? 'modular').toString();
//       if (typeOfWork == 'non-modular') {
//         final works = (f['works'] as List? ?? []);
//         final totalRows = works.length;
//         if (totalRows == 0) continue;
//         final base = works[0] as Map<String, dynamic>;
//         final noofLabours = (base['noofLabours'] ?? 0).toDouble();
//         final noofDays = (base['noofDays'] ?? 0).toDouble();
//         final labRate = (base['labourRate'] ?? 0).toDouble();
//         final totalLabour = noofLabours * noofDays * labRate;
//         final labourPerRow = totalLabour / totalRows;
//         for (final w in works) {
//           final wm = w as Map<String, dynamic>;
//           total +=
//               (wm['totalSqft'] ?? 0).toDouble() *
//                   (wm['sqftRate'] ?? 0).toDouble() +
//               labourPerRow;
//         }
//         continue;
//       }
//       for (final row in (f['coreMaterials'] as List? ?? [])) {
//         final r = row as Map<String, dynamic>;
//         final ply = (r['plywoodNos'] ?? {}) as Map<String, dynamic>;
//         final plywoodLabel = _brandLabelById(
//           _selectedPlywoodId,
//           _plywoodBrands,
//         );
//         final plyRates = plywoodLabel != null
//             ? (_groupByBrand(_plywoodBrands)[plywoodLabel] ?? [])
//             : <_BrandRate>[];
//         final plyRate = _getRateForThickness(
//           (ply['thickness'] ?? 0).toDouble(),
//           plyRates,
//         );
//         total += (ply['quantity'] ?? 0).toDouble() * plyRate * _sheetSqft;
//       }
//       for (final r in (f['fittingsAndAccessories'] as List? ?? [])) {
//         final rm = r as Map<String, dynamic>;
//         total +=
//             (rm['quantity'] ?? 0).toDouble() * (rm['cost'] ?? 0).toDouble();
//       }
//       for (final r in (f['glues'] as List? ?? [])) {
//         total += ((r as Map<String, dynamic>)['cost'] ?? 0).toDouble();
//       }
//       for (final r in (f['nonBrandMaterials'] as List? ?? [])) {
//         final rm = r as Map<String, dynamic>;
//         total +=
//             (rm['quantity'] ?? 0).toDouble() * (rm['cost'] ?? 0).toDouble();
//       }
//     }
//     total += _commonMaterials.fold(
//       0.0,
//       (s, r) =>
//           s + (r['quantity'] ?? 0).toDouble() * (r['cost'] ?? 0).toDouble(),
//     );
//     return total;
//   }

//   double get _profitDiff => _grandTotal - _rawCostWithoutProfit;
//   double get _profitPct => _rawCostWithoutProfit > 0
//       ? (_profitDiff / _rawCostWithoutProfit) * 100
//       : 0;

//   // ── Generate PDF variant ──────────────────────────
//   Future<void> _generateQuote() async {
//     final plywoodLabel = _brandLabelById(_selectedPlywoodId, _plywoodBrands);
//     if (plywoodLabel == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Please select a Plywood Brand first'),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }

//     setState(() => _generating = true);
//     try {
//       // Build furnitures payload
//       final furnituresPayload = _furnitures.asMap().entries.map((entry) {
//         final i = entry.key;
//         final f = Map<String, dynamic>.from(entry.value);
//         f['furnitureProfit'] = _furnitureProfitMap[i] ?? _globalProfitPercent;
//         f['furnitureTotal'] = _calcFurnitureTotal(f, i);
//         // Attach selected brand IDs
//         f['plywoodBrandId'] = _selectedPlywoodId;
//         f['innerLaminateBrandId'] = _selectedInnerId;
//         f['outerLaminateBrandId'] = _selectedOuterId;
//         f['plywoodBrand'] = plywoodLabel;
//         f['innerLaminateBrand'] = _brandLabelById(
//           _selectedInnerId,
//           _innerBrands,
//         );
//         f['outerLaminateBrand'] = _brandLabelById(
//           _selectedOuterId,
//           _outerBrands,
//         );
//         return f;
//       }).toList();

//       await QuoteVariantService.generatePdfVariant(
//         quoteId: widget.quoteId,
//         brandName: plywoodLabel,
//         organizationId: widget.organizationId,
//         projectId:
//             (_quote!['projectId'] is Map
//                     ? (_quote!['projectId']['_id'] ?? '')
//                     : (_quote!['projectId'] ?? ''))
//                 .toString(),
//         furnitures: furnituresPayload,
//         grandTotal: _grandTotal.round(),
//         notes: 'Generated via Flutter app',
//       );

//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Quote generated! Check the Client Quotes section.'),
//           backgroundColor: Color(0xFF16A34A),
//         ),
//       );
//     } catch (e) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
//       );
//     } finally {
//       if (mounted) setState(() => _generating = false);
//     }
//   }

//   // ── Build ─────────────────────────────────────────
//   @override
//   Widget build(BuildContext context) {
//     if (_loading) {
//       return Scaffold(
//         backgroundColor: AppColors.bgMain,
//         appBar: _appBar(),
//         body: const Center(
//           child: CircularProgressIndicator(color: AppColors.accentBlue),
//         ),
//       );
//     }
//     if (_error != null) {
//       return Scaffold(
//         backgroundColor: AppColors.bgMain,
//         appBar: _appBar(),
//         body: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               const Icon(Icons.error_outline, color: Colors.red, size: 48),
//               const SizedBox(height: 12),
//               Text(
//                 _error!,
//                 textAlign: TextAlign.center,
//                 style: const TextStyle(color: AppColors.textSecond),
//               ),
//               const SizedBox(height: 16),
//               ElevatedButton(
//                 onPressed: _loadAll,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: AppColors.accentBlue,
//                 ),
//                 child: const Text(
//                   'Retry',
//                   style: TextStyle(color: Colors.white),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
//     }

//     final projectName = _quote!['projectId'] is Map
//         ? (_quote!['projectId']['projectName'] ?? '').toString()
//         : '';

//     return Scaffold(
//       backgroundColor: AppColors.bgMain,
//       appBar: _appBar(projectName: projectName),
//       body: Column(
//         children: [
//           _SummaryCards(
//             rawCost: _rawCostWithoutProfit,
//             grandTotal: _grandTotal,
//             profitDiff: _profitDiff,
//             profitPct: _profitPct,
//             labourCost: _labourCostPlaceholder,
//             rupee: _rupee,
//           ),
//           _BrandSelectors(
//             plywoodOptions: _toOptions(_plywoodBrands),
//             innerOptions: _toOptions(_innerBrands),
//             outerOptions: _toOptions(_outerBrands),
//             plywoodBrands: _plywoodBrands,
//             innerBrands: _innerBrands,
//             outerBrands: _outerBrands,
//             selectedPlywoodId: _selectedPlywoodId,
//             selectedInnerId: _selectedInnerId,
//             selectedOuterId: _selectedOuterId,
//             onPlywoodChanged: (id) => setState(() => _selectedPlywoodId = id),
//             onInnerChanged: (id) => setState(() => _selectedInnerId = id),
//             onOuterChanged: (id) => setState(() => _selectedOuterId = id),
//             groupByBrand: _groupByBrand,
//             brandLabelById: _brandLabelById,
//           ),
//           Expanded(
//             child: ListView(
//               padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
//               children: [
//                 ..._furnitures.asMap().entries.map((entry) {
//                   final i = entry.key;
//                   final f = entry.value;
//                   return _FurnitureVariantCard(
//                     key: ValueKey('fvc_$i'),
//                     furniture: f,
//                     index: i,
//                     rupee: _rupee,
//                     profitOverride:
//                         _furnitureProfitMap[i] ?? _globalProfitPercent,
//                     total: _calcFurnitureTotal(f, i),
//                     onProfitChanged: (v) =>
//                         setState(() => _furnitureProfitMap[i] = v),
//                   );
//                 }),
//                 if (_commonMaterials.isNotEmpty)
//                   _CommonMaterialsCard(
//                     rows: _commonMaterials,
//                     profitOverride: _commonProfitOverride,
//                     rupee: _rupee,
//                     calcRowTotal: _calcCommonRowTotal,
//                     onProfitOverrideChanged: (v) => setState(() {
//                       _commonProfitOverride = v;
//                       for (final r in _commonMaterials)
//                         r['profitOnMaterial'] = 0;
//                     }),
//                     onRowProfitChanged: (i, v) => setState(
//                       () => _commonMaterials[i]['profitOnMaterial'] = v,
//                     ),
//                   ),
//                 const SizedBox(height: 12),
//                 _OverheadsBar(
//                   globalTransportation: _globalTransportation,
//                   globalProfitPercent: _globalProfitPercent,
//                   onProfitChanged: (v) => setState(() {
//                     _globalProfitPercent = v;
//                     _commonProfitOverride = v;
//                     for (int i = 0; i < _furnitures.length; i++) {
//                       _furnitureProfitMap[i] = v;
//                     }
//                     for (final r in _commonMaterials) r['profitOnMaterial'] = 0;
//                   }),
//                 ),
//                 const SizedBox(height: 12),
//                 _TotalEstimate(grandTotal: _grandTotal, rupee: _rupee),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   AppBar _appBar({String? projectName}) => AppBar(
//     backgroundColor: Colors.white,
//     foregroundColor: AppColors.textPrimary,
//     elevation: 0,
//     leadingWidth: 48,
//     leading: IconButton(
//       icon: Container(
//         padding: const EdgeInsets.all(6),
//         decoration: BoxDecoration(
//           border: Border.all(color: const Color(0xFFE2E8F0)),
//           borderRadius: BorderRadius.circular(10),
//         ),
//         child: const Icon(
//           Icons.arrow_back,
//           size: 18,
//           color: AppColors.textPrimary,
//         ),
//       ),
//       onPressed: () => Navigator.pop(context),
//     ),
//     title: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           projectName?.isNotEmpty == true ? projectName! : widget.quoteName,
//           style: const TextStyle(
//             fontWeight: FontWeight.w800,
//             fontSize: 15,
//             color: AppColors.textPrimary,
//           ),
//         ),
//         if (widget.quoteNo.isNotEmpty && widget.quoteNo != 'N/A')
//           Text(
//             'Quote: #${widget.quoteNo}',
//             style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
//           ),
//       ],
//     ),
//     actions: [
//       Padding(
//         padding: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
//         child: ElevatedButton.icon(
//           onPressed: _generating ? null : _generateQuote,
//           style: ElevatedButton.styleFrom(
//             backgroundColor: AppColors.accentBlue,
//             padding: const EdgeInsets.symmetric(horizontal: 12),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(10),
//             ),
//             elevation: 0,
//           ),
//           icon: _generating
//               ? const SizedBox(
//                   width: 14,
//                   height: 14,
//                   child: CircularProgressIndicator(
//                     color: Colors.white,
//                     strokeWidth: 2,
//                   ),
//                 )
//               : const Icon(
//                   Icons.picture_as_pdf_outlined,
//                   color: Colors.white,
//                   size: 16,
//                 ),
//           label: const Text(
//             'Generate',
//             style: TextStyle(
//               color: Colors.white,
//               fontSize: 12,
//               fontWeight: FontWeight.w700,
//             ),
//           ),
//         ),
//       ),
//     ],
//     bottom: PreferredSize(
//       preferredSize: const Size.fromHeight(1),
//       child: Container(height: 1, color: const Color(0xFFE2E8F0)),
//     ),
//   );
// }

// // ─────────────────────────────────────────────────────
// // Summary Cards
// // ─────────────────────────────────────────────────────
// class _SummaryCards extends StatelessWidget {
//   final double rawCost;
//   final double grandTotal;
//   final double profitDiff;
//   final double profitPct;
//   final double labourCost;
//   final NumberFormat rupee;

//   const _SummaryCards({
//     required this.rawCost,
//     required this.grandTotal,
//     required this.profitDiff,
//     required this.profitPct,
//     required this.labourCost,
//     required this.rupee,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final cards = [
//       (
//         label: 'Project Cost',
//         sub: 'without profit',
//         value: rupee.format(rawCost),
//         color: AppColors.accentBlue,
//       ),
//       (
//         label: 'Client Quote',
//         sub: 'with profit',
//         value: rupee.format(grandTotal),
//         color: const Color(0xFF16A34A),
//       ),
//       (
//         label: 'Profit Amount',
//         sub: '${profitPct.toStringAsFixed(1)}%',
//         value: rupee.format(profitDiff),
//         color: const Color(0xFF7C3AED),
//       ),
//       (
//         label: 'Labour Cost',
//         sub: 'per unit',
//         value: rupee.format(labourCost),
//         color: const Color(0xFFEA580C),
//       ),
//     ];

//     return Container(
//       color: Colors.white,
//       padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
//       child: Row(
//         children: cards
//             .map(
//               (c) => Expanded(
//                 child: Container(
//                   margin: const EdgeInsets.symmetric(horizontal: 3),
//                   padding: const EdgeInsets.fromLTRB(8, 10, 8, 10),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(10),
//                     border: Border(left: BorderSide(color: c.color, width: 3)),
//                     boxShadow: const [
//                       BoxShadow(
//                         color: Color(0x06000000),
//                         blurRadius: 4,
//                         offset: Offset(0, 1),
//                       ),
//                     ],
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         c.label,
//                         style: const TextStyle(
//                           fontSize: 9,
//                           color: AppColors.textSecond,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                       Text(
//                         c.sub,
//                         style: const TextStyle(
//                           fontSize: 8,
//                           color: AppColors.textMuted,
//                         ),
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         c.value,
//                         style: TextStyle(
//                           fontSize: 11,
//                           fontWeight: FontWeight.w800,
//                           color: c.color,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             )
//             .toList(),
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────
// // Brand Selectors + Rate Preview
// // ─────────────────────────────────────────────────────
// class _BrandSelectors extends StatelessWidget {
//   final List<_BrandOption> plywoodOptions;
//   final List<_BrandOption> innerOptions;
//   final List<_BrandOption> outerOptions;
//   final List<_BrandRate> plywoodBrands;
//   final List<_BrandRate> innerBrands;
//   final List<_BrandRate> outerBrands;
//   final String? selectedPlywoodId;
//   final String? selectedInnerId;
//   final String? selectedOuterId;
//   final ValueChanged<String?> onPlywoodChanged;
//   final ValueChanged<String?> onInnerChanged;
//   final ValueChanged<String?> onOuterChanged;
//   final Map<String, List<_BrandRate>> Function(List<_BrandRate>) groupByBrand;
//   final String? Function(String?, List<_BrandRate>) brandLabelById;

//   const _BrandSelectors({
//     required this.plywoodOptions,
//     required this.innerOptions,
//     required this.outerOptions,
//     required this.plywoodBrands,
//     required this.innerBrands,
//     required this.outerBrands,
//     required this.selectedPlywoodId,
//     required this.selectedInnerId,
//     required this.selectedOuterId,
//     required this.onPlywoodChanged,
//     required this.onInnerChanged,
//     required this.onOuterChanged,
//     required this.groupByBrand,
//     required this.brandLabelById,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final plywoodLabel = brandLabelById(selectedPlywoodId, plywoodBrands);
//     final innerLabel = brandLabelById(selectedInnerId, innerBrands);
//     final outerLabel = brandLabelById(selectedOuterId, outerBrands);
//     final plyRates = plywoodLabel != null
//         ? (groupByBrand(plywoodBrands)[plywoodLabel] ?? [])
//         : <_BrandRate>[];
//     final innerRates = innerLabel != null
//         ? (groupByBrand(innerBrands)[innerLabel] ?? [])
//         : <_BrandRate>[];
//     final outerRates = outerLabel != null
//         ? (groupByBrand(outerBrands)[outerLabel] ?? [])
//         : <_BrandRate>[];

//     return Container(
//       color: const Color(0xFFF8FAFF),
//       padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _brandDrop(
//             'PLYWOOD BRAND',
//             AppColors.textSecond,
//             plywoodOptions,
//             selectedPlywoodId,
//             onPlywoodChanged,
//             'Select Plywood',
//           ),
//           const SizedBox(height: 8),
//           Row(
//             children: [
//               Expanded(
//                 child: _brandDrop(
//                   'INNER LAMINATE',
//                   AppColors.accentBlue,
//                   innerOptions,
//                   selectedInnerId,
//                   onInnerChanged,
//                   'Select Inner',
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Expanded(
//                 child: _brandDrop(
//                   'OUTER LAMINATE',
//                   const Color(0xFFEA580C),
//                   outerOptions,
//                   selectedOuterId,
//                   onOuterChanged,
//                   'Select Outer',
//                 ),
//               ),
//             ],
//           ),
//           if (plyRates.isNotEmpty ||
//               innerRates.isNotEmpty ||
//               outerRates.isNotEmpty) ...[
//             const SizedBox(height: 8),
//             Row(
//               children: [
//                 if (plyRates.isNotEmpty)
//                   Expanded(
//                     child: _RateTile(
//                       title: 'Plywood: $plywoodLabel',
//                       color: AppColors.textSecond,
//                       rates: plyRates,
//                       valueColor: const Color(0xFF16A34A),
//                     ),
//                   ),
//                 if (plyRates.isNotEmpty && innerRates.isNotEmpty)
//                   const SizedBox(width: 6),
//                 if (innerRates.isNotEmpty)
//                   Expanded(
//                     child: _RateTile(
//                       title: 'Inner: $innerLabel',
//                       color: AppColors.accentBlue,
//                       rates: innerRates,
//                       valueColor: AppColors.accentBlue,
//                     ),
//                   ),
//                 if (innerRates.isNotEmpty && outerRates.isNotEmpty)
//                   const SizedBox(width: 6),
//                 if (outerRates.isNotEmpty)
//                   Expanded(
//                     child: _RateTile(
//                       title: 'Outer: $outerLabel',
//                       color: const Color(0xFFEA580C),
//                       rates: outerRates,
//                       valueColor: const Color(0xFFEA580C),
//                     ),
//                   ),
//               ],
//             ),
//           ],
//         ],
//       ),
//     );
//   }

//   Widget _brandDrop(
//     String label,
//     Color labelColor,
//     List<_BrandOption> options,
//     String? selectedId,
//     ValueChanged<String?> onChanged,
//     String hint,
//   ) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: TextStyle(
//             fontSize: 9,
//             fontWeight: FontWeight.w800,
//             color: labelColor,
//             letterSpacing: 0.5,
//           ),
//         ),
//         const SizedBox(height: 4),
//         Container(
//           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(10),
//             border: Border.all(color: const Color(0xFFE2E8F0)),
//           ),
//           child: DropdownButtonHideUnderline(
//             child: DropdownButton<String?>(
//               value: selectedId,
//               isExpanded: true,
//               hint: Text(
//                 hint,
//                 style: const TextStyle(
//                   color: AppColors.textMuted,
//                   fontSize: 13,
//                 ),
//               ),
//               icon: const Icon(
//                 Icons.keyboard_arrow_down,
//                 color: AppColors.textMuted,
//                 size: 18,
//               ),
//               style: const TextStyle(
//                 color: AppColors.textPrimary,
//                 fontSize: 13,
//                 fontWeight: FontWeight.w600,
//               ),
//               items: [
//                 DropdownMenuItem<String?>(
//                   value: null,
//                   child: Text(
//                     hint,
//                     style: const TextStyle(
//                       color: AppColors.textMuted,
//                       fontSize: 13,
//                     ),
//                   ),
//                 ),
//                 ...options.map(
//                   (o) => DropdownMenuItem(value: o.id, child: Text(o.label)),
//                 ),
//               ],
//               onChanged: onChanged,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }

// class _RateTile extends StatelessWidget {
//   final String title;
//   final Color color;
//   final Color valueColor;
//   final List<_BrandRate> rates;

//   const _RateTile({
//     required this.title,
//     required this.color,
//     required this.rates,
//     required this.valueColor,
//   });

//   @override
//   Widget build(BuildContext context) => Container(
//     padding: const EdgeInsets.all(10),
//     decoration: BoxDecoration(
//       color: Colors.white,
//       borderRadius: BorderRadius.circular(10),
//       border: Border.all(color: color.withOpacity(0.2)),
//     ),
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           title,
//           style: TextStyle(
//             fontSize: 9,
//             fontWeight: FontWeight.w800,
//             color: color,
//           ),
//           overflow: TextOverflow.ellipsis,
//         ),
//         const SizedBox(height: 6),
//         ...rates.map(
//           (r) => Padding(
//             padding: const EdgeInsets.symmetric(vertical: 2),
//             child: Row(
//               children: [
//                 Text(
//                   '${r.thickness} mm',
//                   style: const TextStyle(
//                     fontSize: 10,
//                     color: AppColors.textSecond,
//                   ),
//                 ),
//                 const Spacer(),
//                 Text(
//                   '₹${r.rs.toStringAsFixed(2)}',
//                   style: TextStyle(
//                     fontSize: 10,
//                     fontWeight: FontWeight.w700,
//                     color: valueColor,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     ),
//   );
// }

// // ─────────────────────────────────────────────────────
// // Furniture Variant Card
// // ─────────────────────────────────────────────────────
// class _FurnitureVariantCard extends StatelessWidget {
//   final Map<String, dynamic> furniture;
//   final int index;
//   final NumberFormat rupee;
//   final double profitOverride;
//   final double total;
//   final ValueChanged<double> onProfitChanged;

//   const _FurnitureVariantCard({
//     super.key,
//     required this.furniture,
//     required this.index,
//     required this.rupee,
//     required this.profitOverride,
//     required this.total,
//     required this.onProfitChanged,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final isNonMod =
//         (furniture['typeOfWork'] ?? 'modular').toString() == 'non-modular';
//     final name = (furniture['furnitureName'] ?? '').toString();
//     final typeLabel = '${isNonMod ? "Work" : "Product"} ${index + 1}: $name';
//     final typeColor = isNonMod ? const Color(0xFF2563EB) : AppColors.accentBlue;
//     final dim = (furniture['dimention'] ?? {}) as Map<String, dynamic>;
//     final h = (dim['height'] ?? 0).toDouble();
//     final w = (dim['width'] ?? 0).toDouble();
//     final d = (dim['depth'] ?? 0).toDouble();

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
//           // Header
//           Padding(
//             padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: Text(
//                     typeLabel,
//                     style: TextStyle(
//                       fontWeight: FontWeight.w800,
//                       fontSize: 15,
//                       color: typeColor,
//                     ),
//                   ),
//                 ),
//                 if (!isNonMod && (h > 0 || w > 0)) ...[
//                   _DimBadge(
//                     label: 'H',
//                     value: h,
//                     bg: const Color(0xFFEFF6FF),
//                     fg: const Color(0xFF3B82F6),
//                   ),
//                   const SizedBox(width: 4),
//                   _DimBadge(
//                     label: 'W',
//                     value: w,
//                     bg: const Color(0xFFF0FDF4),
//                     fg: const Color(0xFF16A34A),
//                   ),
//                   const SizedBox(width: 4),
//                   _DimBadge(
//                     label: 'D',
//                     value: d,
//                     bg: const Color(0xFFF5F3FF),
//                     fg: const Color(0xFF7C3AED),
//                   ),
//                 ],
//               ],
//             ),
//           ),
//           Container(height: 1, color: const Color(0xFFF1F5FF)),
//           Padding(
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               children: [
//                 if (isNonMod)
//                   _NonModularTable(furniture: furniture, rupee: rupee)
//                 else
//                   _ModularContent(furniture: furniture, rupee: rupee),
//                 const SizedBox(height: 14),
//                 // Profit overlay + total
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.end,
//                   children: [
//                     const Text(
//                       'WORK PROFIT OVERLAY',
//                       style: TextStyle(
//                         fontSize: 9,
//                         fontWeight: FontWeight.w800,
//                         color: AppColors.accentBlue,
//                       ),
//                     ),
//                     const SizedBox(width: 8),
//                     SizedBox(
//                       width: 52,
//                       child: TextFormField(
//                         key: ValueKey('profit_$index'),
//                         initialValue: profitOverride.toStringAsFixed(0),
//                         keyboardType: TextInputType.number,
//                         textAlign: TextAlign.right,
//                         style: const TextStyle(
//                           fontWeight: FontWeight.w800,
//                           color: AppColors.accentBlue,
//                           fontSize: 13,
//                         ),
//                         decoration: InputDecoration(
//                           isDense: true,
//                           contentPadding: const EdgeInsets.symmetric(
//                             horizontal: 8,
//                             vertical: 6,
//                           ),
//                           filled: true,
//                           fillColor: AppColors.bgItem,
//                           border: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(8),
//                             borderSide: BorderSide(
//                               color: AppColors.accentBlue.withOpacity(0.3),
//                             ),
//                           ),
//                           enabledBorder: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(8),
//                             borderSide: BorderSide(
//                               color: AppColors.accentBlue.withOpacity(0.3),
//                             ),
//                           ),
//                           focusedBorder: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(8),
//                             borderSide: const BorderSide(
//                               color: AppColors.accentBlue,
//                             ),
//                           ),
//                         ),
//                         onChanged: (v) =>
//                             onProfitChanged(double.tryParse(v) ?? 0),
//                       ),
//                     ),
//                     const SizedBox(width: 4),
//                     const Text(
//                       '%',
//                       style: TextStyle(
//                         color: AppColors.accentBlue,
//                         fontWeight: FontWeight.w700,
//                       ),
//                     ),
//                     const SizedBox(width: 16),
//                     Text(
//                       'GRAND ${isNonMod ? "WORK" : "PRODUCT"} TOTAL',
//                       style: const TextStyle(
//                         fontSize: 9,
//                         fontWeight: FontWeight.w800,
//                         color: Color(0xFF16A34A),
//                       ),
//                     ),
//                     const SizedBox(width: 8),
//                     Text(
//                       rupee.format(total),
//                       style: const TextStyle(
//                         fontWeight: FontWeight.w900,
//                         fontSize: 18,
//                         color: Color(0xFF16A34A),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ── Non-Modular Table (read-only) ─────────────────────
// class _NonModularTable extends StatelessWidget {
//   final Map<String, dynamic> furniture;
//   final NumberFormat rupee;

//   const _NonModularTable({required this.furniture, required this.rupee});

//   @override
//   Widget build(BuildContext context) {
//     final works = (furniture['works'] as List? ?? [])
//         .cast<Map<String, dynamic>>();
//     if (works.isEmpty) return const SizedBox.shrink();
//     final base = works.first;

//     final typeLabel =
//         ((furniture['typeOfNonModularWork'] ??
//                     furniture['typeOfWork'] ??
//                     'NON-MODULAR')
//                 as String)
//             .toUpperCase();
//     final savedTotal = (furniture['furnitureTotal'] ?? 0).toDouble();

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             Text(
//               '$typeLabel WORKS',
//               style: const TextStyle(
//                 fontWeight: FontWeight.w700,
//                 fontSize: 13,
//                 color: Color(0xFF2563EB),
//               ),
//             ),
//             const Spacer(),
//             Text(
//               'Total: ${rupee.format(savedTotal)}',
//               style: const TextStyle(
//                 fontWeight: FontWeight.w700,
//                 color: Color(0xFF2563EB),
//                 fontSize: 13,
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 10),
//         SingleChildScrollView(
//           scrollDirection: Axis.horizontal,
//           child: DataTable(
//             headingRowColor: WidgetStateProperty.all(const Color(0xFFEFF6FF)),
//             dataRowMinHeight: 40,
//             columnSpacing: 16,
//             headingTextStyle: const TextStyle(
//               fontSize: 11,
//               fontWeight: FontWeight.w700,
//               color: AppColors.textSecond,
//             ),
//             dataTextStyle: const TextStyle(
//               fontSize: 12,
//               color: AppColors.textPrimary,
//             ),
//             columns: const [
//               DataColumn(label: Text('Work Description')),
//               DataColumn(label: Text('Sqft'), numeric: true),
//               DataColumn(label: Text('Mat. Rate'), numeric: true),
//               DataColumn(label: Text('No of Days'), numeric: true),
//               DataColumn(label: Text('No of Labours'), numeric: true),
//               DataColumn(label: Text('Lab. Rate'), numeric: true),
//               DataColumn(label: Text('Amount'), numeric: true),
//             ],
//             rows: works.asMap().entries.map((entry) {
//               final i = entry.key;
//               final w = entry.value;
//               return DataRow(
//                 cells: [
//                   DataCell(
//                     Text(
//                       (w['workName'] ?? '—').toString(),
//                       style: const TextStyle(fontWeight: FontWeight.w600),
//                     ),
//                   ),
//                   DataCell(Text((w['totalSqft'] ?? 0).toString())),
//                   DataCell(Text('₹${(w['sqftRate'] ?? 0)}')),
//                   DataCell(
//                     Text(i == 0 ? (base['noofDays'] ?? 0).toString() : ''),
//                   ),
//                   DataCell(
//                     Text(i == 0 ? (base['noofLabours'] ?? 0).toString() : ''),
//                   ),
//                   DataCell(Text(i == 0 ? '₹${base['labourRate'] ?? 0}' : '')),
//                   DataCell(
//                     Text(
//                       rupee.format((w['totalAmount'] ?? 0).toDouble()),
//                       style: const TextStyle(
//                         fontWeight: FontWeight.w800,
//                         color: AppColors.textPrimary,
//                       ),
//                     ),
//                   ),
//                 ],
//               );
//             }).toList(),
//           ),
//         ),
//       ],
//     );
//   }
// }

// // ── Modular Content (read-only) ───────────────────────
// class _ModularContent extends StatelessWidget {
//   final Map<String, dynamic> furniture;
//   final NumberFormat rupee;

//   const _ModularContent({required this.furniture, required this.rupee});

//   @override
//   Widget build(BuildContext context) {
//     final core = (furniture['coreMaterials'] as List? ?? [])
//         .cast<Map<String, dynamic>>();
//     final fittings = (furniture['fittingsAndAccessories'] as List? ?? [])
//         .cast<Map<String, dynamic>>()
//         .where((r) => (r['itemName'] ?? '').toString().isNotEmpty)
//         .toList();
//     final glues = (furniture['glues'] as List? ?? [])
//         .cast<Map<String, dynamic>>()
//         .where((r) => (r['itemName'] ?? '').toString().isNotEmpty)
//         .toList();
//     final nbms = (furniture['nonBrandMaterials'] as List? ?? [])
//         .cast<Map<String, dynamic>>()
//         .where((r) => (r['itemName'] ?? '').toString().isNotEmpty)
//         .toList();

//     final coreTotal = (furniture['coreMaterialsTotal'] ?? 0).toDouble();
//     final fittingsTotal = (furniture['fittingsAndAccessoriesTotal'] ?? 0)
//         .toDouble();
//     final gluesTotal = (furniture['gluesTotal'] ?? 0).toDouble();
//     final nbmsTotal = (furniture['nonBrandMaterialsTotal'] ?? 0).toDouble();

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         if (core.isNotEmpty) ...[
//           _SectionLabel(
//             title: 'Core Materials',
//             total: rupee.format(coreTotal),
//           ),
//           _CoreTable(rows: core, rupee: rupee),
//           const SizedBox(height: 12),
//         ],
//         if (fittings.isNotEmpty) ...[
//           _SectionLabel(
//             title: 'Fittings & Accessories',
//             total: rupee.format(fittingsTotal),
//           ),
//           _SimpleTable(rows: fittings, showBrand: true, rupee: rupee),
//           const SizedBox(height: 12),
//         ],
//         if (glues.isNotEmpty) ...[
//           _SectionLabel(title: 'Glues', total: rupee.format(gluesTotal)),
//           _SimpleTable(rows: glues, showBrand: false, rupee: rupee),
//           const SizedBox(height: 12),
//         ],
//         if (nbms.isNotEmpty) ...[
//           _SectionLabel(
//             title: 'Non-Branded Materials',
//             total: rupee.format(nbmsTotal),
//           ),
//           _SimpleTable(rows: nbms, showBrand: true, rupee: rupee),
//         ],
//       ],
//     );
//   }
// }

// class _SectionLabel extends StatelessWidget {
//   final String title;
//   final String total;
//   const _SectionLabel({required this.title, required this.total});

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

// class _CoreTable extends StatelessWidget {
//   final List<Map<String, dynamic>> rows;
//   final NumberFormat rupee;
//   const _CoreTable({required this.rows, required this.rupee});

//   @override
//   Widget build(BuildContext context) => SingleChildScrollView(
//     scrollDirection: Axis.horizontal,
//     child: DataTable(
//       headingRowColor: WidgetStateProperty.all(const Color(0xFFEFF6FF)),
//       columnSpacing: 12,
//       headingTextStyle: const TextStyle(
//         fontSize: 10,
//         fontWeight: FontWeight.w700,
//         color: AppColors.textSecond,
//       ),
//       dataTextStyle: const TextStyle(
//         fontSize: 11,
//         color: AppColors.textPrimary,
//       ),
//       columns: const [
//         DataColumn(label: Text('Item')),
//         DataColumn(label: Text('Ply Thk'), numeric: true),
//         DataColumn(label: Text('Ply Qty'), numeric: true),
//         DataColumn(label: Text('Out Thk'), numeric: true),
//         DataColumn(label: Text('Out Qty'), numeric: true),
//         DataColumn(label: Text('In Thk'), numeric: true),
//         DataColumn(label: Text('In Qty'), numeric: true),
//         DataColumn(label: Text('Carp.'), numeric: true),
//         DataColumn(label: Text('Days'), numeric: true),
//         DataColumn(label: Text('P%Mat'), numeric: true),
//         DataColumn(label: Text('P%Lab'), numeric: true),
//         DataColumn(label: Text('Remarks')),
//         DataColumn(label: Text('Total'), numeric: true),
//       ],
//       rows: rows.asMap().entries.map((entry) {
//         final i = entry.key;
//         final r = entry.value;
//         final ply = (r['plywoodNos'] ?? {}) as Map<String, dynamic>;
//         final inner = (r['innerLaminate'] ?? {}) as Map<String, dynamic>;
//         final outer = (r['outerLaminate'] ?? {}) as Map<String, dynamic>;
//         return DataRow(
//           cells: [
//             DataCell(Text((r['itemName'] ?? '—').toString())),
//             DataCell(Text((ply['thickness'] ?? 0).toString())),
//             DataCell(Text((ply['quantity'] ?? 0).toString())),
//             DataCell(Text((outer['thickness'] ?? 0).toString())),
//             DataCell(Text((outer['quantity'] ?? 0).toString())),
//             DataCell(Text((inner['thickness'] ?? 0).toString())),
//             DataCell(Text((inner['quantity'] ?? 0).toString())),
//             DataCell(Text(i == 0 ? (r['carpenters'] ?? 0).toString() : '')),
//             DataCell(Text(i == 0 ? (r['days'] ?? 0).toString() : '')),
//             DataCell(Text((r['profitOnMaterial'] ?? 0).toString())),
//             DataCell(Text(i == 0 ? (r['profitOnLabour'] ?? 0).toString() : '')),
//             DataCell(
//               Text(
//                 (r['remarks'] ?? '—').toString(),
//                 style: const TextStyle(
//                   color: AppColors.textMuted,
//                   fontStyle: FontStyle.italic,
//                 ),
//               ),
//             ),
//             DataCell(
//               Text(
//                 rupee.format((r['rowTotal'] ?? 0).toDouble()),
//                 style: const TextStyle(
//                   fontWeight: FontWeight.w700,
//                   color: Color(0xFF16A34A),
//                 ),
//               ),
//             ),
//           ],
//         );
//       }).toList(),
//     ),
//   );
// }

// class _SimpleTable extends StatelessWidget {
//   final List<Map<String, dynamic>> rows;
//   final bool showBrand;
//   final NumberFormat rupee;
//   const _SimpleTable({
//     required this.rows,
//     required this.showBrand,
//     required this.rupee,
//   });

//   @override
//   Widget build(BuildContext context) => SingleChildScrollView(
//     scrollDirection: Axis.horizontal,
//     child: DataTable(
//       headingRowColor: WidgetStateProperty.all(const Color(0xFFEFF6FF)),
//       columnSpacing: 14,
//       headingTextStyle: const TextStyle(
//         fontSize: 10,
//         fontWeight: FontWeight.w700,
//         color: AppColors.textSecond,
//       ),
//       dataTextStyle: const TextStyle(
//         fontSize: 11,
//         color: AppColors.textPrimary,
//       ),
//       columns: [
//         const DataColumn(label: Text('Item')),
//         const DataColumn(label: Text('Description')),
//         if (showBrand) const DataColumn(label: Text('Brand')),
//         const DataColumn(label: Text('Qty'), numeric: true),
//         const DataColumn(label: Text('Cost'), numeric: true),
//         const DataColumn(label: Text('Profit %'), numeric: true),
//         const DataColumn(label: Text('Total'), numeric: true),
//       ],
//       rows: rows
//           .map(
//             (r) => DataRow(
//               cells: [
//                 DataCell(Text((r['itemName'] ?? '—').toString())),
//                 DataCell(
//                   Text(
//                     (r['description'] ?? '—').toString(),
//                     style: const TextStyle(color: AppColors.textMuted),
//                   ),
//                 ),
//                 if (showBrand)
//                   DataCell(
//                     Text(
//                       (r['brandName'] ?? '—').toString(),
//                       style: const TextStyle(color: AppColors.textMuted),
//                     ),
//                   ),
//                 DataCell(Text((r['quantity'] ?? 0).toString())),
//                 DataCell(Text('₹${r['cost'] ?? 0}')),
//                 DataCell(Text('${r['profitOnMaterial'] ?? 0}%')),
//                 DataCell(
//                   Text(
//                     rupee.format((r['rowTotal'] ?? 0).toDouble()),
//                     style: const TextStyle(
//                       fontWeight: FontWeight.w700,
//                       color: Color(0xFF16A34A),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           )
//           .toList(),
//     ),
//   );
// }

// // ─────────────────────────────────────────────────────
// // Common Materials Card
// // ─────────────────────────────────────────────────────
// class _CommonMaterialsCard extends StatelessWidget {
//   final List<Map<String, dynamic>> rows;
//   final double profitOverride;
//   final NumberFormat rupee;
//   final double Function(Map<String, dynamic>) calcRowTotal;
//   final ValueChanged<double> onProfitOverrideChanged;
//   final void Function(int, double) onRowProfitChanged;

//   const _CommonMaterialsCard({
//     required this.rows,
//     required this.profitOverride,
//     required this.rupee,
//     required this.calcRowTotal,
//     required this.onProfitOverrideChanged,
//     required this.onRowProfitChanged,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final sectionTotal = rows.fold(0.0, (s, r) => s + calcRowTotal(r));

//     return Container(
//       margin: const EdgeInsets.only(bottom: 12),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: const Color(0xFFBFDBFE)),
//         boxShadow: const [
//           BoxShadow(
//             color: Color(0x06000000),
//             blurRadius: 8,
//             offset: Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(8),
//                   decoration: BoxDecoration(
//                     color: AppColors.bgItem,
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   child: const Icon(
//                     Icons.build_outlined,
//                     color: AppColors.accentBlue,
//                     size: 18,
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 const Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         'Common Site Materials',
//                         style: TextStyle(
//                           fontWeight: FontWeight.w800,
//                           fontSize: 14,
//                           color: AppColors.textPrimary,
//                         ),
//                       ),
//                       Text(
//                         'Quantities fixed. Only Profit % adjustable.',
//                         style: TextStyle(
//                           fontSize: 10,
//                           color: AppColors.textMuted,
//                           fontStyle: FontStyle.italic,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 12),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.end,
//               children: [
//                 const Text(
//                   'COMMON PROFIT OVERLAY',
//                   style: TextStyle(
//                     fontSize: 9,
//                     fontWeight: FontWeight.w800,
//                     color: AppColors.accentBlue,
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 SizedBox(
//                   width: 52,
//                   child: TextFormField(
//                     initialValue: profitOverride.toStringAsFixed(0),
//                     keyboardType: TextInputType.number,
//                     textAlign: TextAlign.right,
//                     style: const TextStyle(
//                       fontWeight: FontWeight.w800,
//                       color: AppColors.accentBlue,
//                       fontSize: 13,
//                     ),
//                     decoration: InputDecoration(
//                       isDense: true,
//                       contentPadding: const EdgeInsets.symmetric(
//                         horizontal: 8,
//                         vertical: 6,
//                       ),
//                       filled: true,
//                       fillColor: AppColors.bgItem,
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(8),
//                         borderSide: BorderSide(
//                           color: AppColors.accentBlue.withOpacity(0.3),
//                         ),
//                       ),
//                     ),
//                     onChanged: (v) =>
//                         onProfitOverrideChanged(double.tryParse(v) ?? 0),
//                   ),
//                 ),
//                 const SizedBox(width: 4),
//                 const Text(
//                   '%',
//                   style: TextStyle(
//                     color: AppColors.accentBlue,
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//                 const SizedBox(width: 16),
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.end,
//                   children: [
//                     const Text(
//                       'SECTION TOTAL',
//                       style: TextStyle(
//                         fontSize: 8,
//                         fontWeight: FontWeight.w800,
//                         color: AppColors.accentBlue,
//                       ),
//                     ),
//                     Text(
//                       rupee.format(sectionTotal),
//                       style: const TextStyle(
//                         fontWeight: FontWeight.w900,
//                         fontSize: 18,
//                         color: AppColors.accentBlue,
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//             const SizedBox(height: 12),
//             SingleChildScrollView(
//               scrollDirection: Axis.horizontal,
//               child: DataTable(
//                 headingRowColor: WidgetStateProperty.all(
//                   const Color(0xFFEFF6FF),
//                 ),
//                 columnSpacing: 14,
//                 headingTextStyle: const TextStyle(
//                   fontSize: 10,
//                   fontWeight: FontWeight.w700,
//                   color: AppColors.textSecond,
//                 ),
//                 dataTextStyle: const TextStyle(
//                   fontSize: 11,
//                   color: AppColors.textPrimary,
//                 ),
//                 columns: const [
//                   DataColumn(label: Text('Item Name')),
//                   DataColumn(label: Text('Description')),
//                   DataColumn(label: Text('Brand')),
//                   DataColumn(label: Text('Qty'), numeric: true),
//                   DataColumn(label: Text('Cost'), numeric: true),
//                   DataColumn(label: Text('Profit %'), numeric: true),
//                   DataColumn(label: Text('Total'), numeric: true),
//                 ],
//                 rows: rows.asMap().entries.map((entry) {
//                   final i = entry.key;
//                   final r = entry.value;
//                   return DataRow(
//                     cells: [
//                       DataCell(Text((r['itemName'] ?? '—').toString())),
//                       DataCell(
//                         Text(
//                           (r['description'] ?? '—').toString(),
//                           style: const TextStyle(color: AppColors.textMuted),
//                         ),
//                       ),
//                       DataCell(
//                         Text(
//                           (r['brandName'] ?? '—').toString(),
//                           style: const TextStyle(color: AppColors.textMuted),
//                         ),
//                       ),
//                       DataCell(Text((r['quantity'] ?? 0).toString())),
//                       DataCell(Text('₹${r['cost'] ?? 0}')),
//                       DataCell(
//                         SizedBox(
//                           width: 52,
//                           child: TextFormField(
//                             key: ValueKey('common_profit_$i'),
//                             initialValue: (r['profitOnMaterial'] ?? 0)
//                                 .toString(),
//                             keyboardType: TextInputType.number,
//                             textAlign: TextAlign.center,
//                             style: const TextStyle(
//                               fontSize: 11,
//                               fontWeight: FontWeight.w700,
//                             ),
//                             decoration: InputDecoration(
//                               isDense: true,
//                               contentPadding: const EdgeInsets.symmetric(
//                                 horizontal: 4,
//                                 vertical: 4,
//                               ),
//                               border: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(6),
//                                 borderSide: const BorderSide(
//                                   color: Color(0xFFBFDBFE),
//                                 ),
//                               ),
//                             ),
//                             onChanged: (v) =>
//                                 onRowProfitChanged(i, double.tryParse(v) ?? 0),
//                           ),
//                         ),
//                       ),
//                       DataCell(
//                         Text(
//                           rupee.format(calcRowTotal(r)),
//                           style: const TextStyle(
//                             fontWeight: FontWeight.w700,
//                             color: Color(0xFF16A34A),
//                           ),
//                         ),
//                       ),
//                     ],
//                   );
//                 }).toList(),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────
// // Overheads Bar
// // ─────────────────────────────────────────────────────
// class _OverheadsBar extends StatelessWidget {
//   final double globalTransportation;
//   final double globalProfitPercent;
//   final ValueChanged<double> onProfitChanged;

//   const _OverheadsBar({
//     required this.globalTransportation,
//     required this.globalProfitPercent,
//     required this.onProfitChanged,
//   });

//   @override
//   Widget build(BuildContext context) => Container(
//     decoration: BoxDecoration(
//       color: Colors.white,
//       borderRadius: BorderRadius.circular(14),
//       border: Border.all(color: const Color(0xFFE2E8F0)),
//     ),
//     padding: const EdgeInsets.all(16),
//     child: Row(
//       children: [
//         Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               'GLOBAL TRANSPORT COST',
//               style: TextStyle(
//                 fontSize: 8,
//                 fontWeight: FontWeight.w800,
//                 color: AppColors.accentBlue,
//                 letterSpacing: 0.5,
//               ),
//             ),
//             const SizedBox(height: 4),
//             Text(
//               '₹${globalTransportation.toStringAsFixed(0)}',
//               style: const TextStyle(
//                 fontWeight: FontWeight.w700,
//                 fontSize: 16,
//                 color: AppColors.textPrimary,
//               ),
//             ),
//           ],
//         ),
//         Container(
//           width: 1,
//           height: 36,
//           color: const Color(0xFFE2E8F0),
//           margin: const EdgeInsets.symmetric(horizontal: 16),
//         ),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const Text(
//                 'GLOBAL PROFIT MARGIN (%)',
//                 style: TextStyle(
//                   fontSize: 8,
//                   fontWeight: FontWeight.w800,
//                   color: Color(0xFF16A34A),
//                   letterSpacing: 0.5,
//                 ),
//               ),
//               const SizedBox(height: 4),
//               Row(
//                 children: [
//                   SizedBox(
//                     width: 64,
//                     child: TextFormField(
//                       initialValue: globalProfitPercent.toStringAsFixed(0),
//                       keyboardType: TextInputType.number,
//                       style: const TextStyle(
//                         fontWeight: FontWeight.w800,
//                         fontSize: 16,
//                         color: Color(0xFF16A34A),
//                       ),
//                       decoration: InputDecoration(
//                         isDense: true,
//                         contentPadding: const EdgeInsets.symmetric(
//                           horizontal: 8,
//                           vertical: 6,
//                         ),
//                         filled: true,
//                         fillColor: const Color(0xFFF0FDF4),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(8),
//                           borderSide: const BorderSide(
//                             color: Color(0xFFBBF7D0),
//                           ),
//                         ),
//                         enabledBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(8),
//                           borderSide: const BorderSide(
//                             color: Color(0xFFBBF7D0),
//                           ),
//                         ),
//                       ),
//                       onChanged: (v) =>
//                           onProfitChanged(double.tryParse(v) ?? 0),
//                     ),
//                   ),
//                   const SizedBox(width: 4),
//                   const Text(
//                     '%',
//                     style: TextStyle(
//                       color: Color(0xFF16A34A),
//                       fontWeight: FontWeight.w700,
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 2),
//               const Text(
//                 'Overrides all product margins',
//                 style: TextStyle(
//                   fontSize: 8,
//                   color: AppColors.textMuted,
//                   fontStyle: FontStyle.italic,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     ),
//   );
// }

// // ─────────────────────────────────────────────────────
// // Total Estimate
// // ─────────────────────────────────────────────────────
// class _TotalEstimate extends StatelessWidget {
//   final double grandTotal;
//   final NumberFormat rupee;
//   const _TotalEstimate({required this.grandTotal, required this.rupee});

//   @override
//   Widget build(BuildContext context) => Container(
//     decoration: BoxDecoration(
//       color: const Color(0xFFF0FDF4),
//       borderRadius: BorderRadius.circular(14),
//       border: Border.all(color: const Color(0xFFBBF7D0)),
//     ),
//     padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//     child: Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         const Text(
//           'Total Estimate',
//           style: TextStyle(
//             fontWeight: FontWeight.w700,
//             color: AppColors.textSecond,
//             fontSize: 14,
//           ),
//         ),
//         Text(
//           rupee.format(grandTotal),
//           style: const TextStyle(
//             fontWeight: FontWeight.w900,
//             fontSize: 22,
//             color: Color(0xFF16A34A),
//           ),
//         ),
//       ],
//     ),
//   );
// }

// // ── Dim Badge ─────────────────────────────────────────
// class _DimBadge extends StatelessWidget {
//   final String label;
//   final double value;
//   final Color bg;
//   final Color fg;
//   const _DimBadge({
//     required this.label,
//     required this.value,
//     required this.bg,
//     required this.fg,
//   });

//   @override
//   Widget build(BuildContext context) => Container(
//     padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
//     decoration: BoxDecoration(
//       color: bg,
//       borderRadius: BorderRadius.circular(6),
//       border: Border.all(color: fg.withOpacity(0.2)),
//     ),
//     child: Row(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Text(
//           label,
//           style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: fg),
//         ),
//         const SizedBox(width: 3),
//         Text(
//           value.toStringAsFixed(0),
//           style: TextStyle(
//             fontSize: 10,
//             fontWeight: FontWeight.w700,
//             color: fg,
//           ),
//         ),
//       ],
//     ),
//   );
// }
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/services/quote/quote_varient_apis.dart';
import 'package:vertical_living/theme/app_colors.dart';

// ─────────────────────────────────────────────────────
// Local models (parsed from raw API maps)
// ─────────────────────────────────────────────────────

class _BrandRate {
  final String id;
  final String brandName;
  final String thickness; // e.g. "12", "18"
  final double rs;

  _BrandRate({
    required this.id,
    required this.brandName,
    required this.thickness,
    required this.rs,
  });

  factory _BrandRate.fromJson(Map<String, dynamic> j) {
    final d = (j['data'] ?? {}) as Map<String, dynamic>;
    final brand = (d['Brand'] ?? d['brand'] ?? '').toString().trim();
    final thk = (d['thickness (mm)'] ?? d['thickness'] ?? d['Thickness'] ?? '')
        .toString()
        .trim();
    final rs =
        double.tryParse((d['Rs'] ?? d['rs'] ?? d['rS'] ?? 0).toString()) ?? 0;
    return _BrandRate(
      id: (j['_id'] ?? '').toString(),
      brandName: brand,
      thickness: thk,
      rs: rs,
    );
  }
}

class _BrandOption {
  final String id;
  final String label;
  _BrandOption({required this.id, required this.label});
}

// ─────────────────────────────────────────────────────
// Detail Screen
// ─────────────────────────────────────────────────────

class QuoteVariantDetailScreen extends StatefulWidget {
  final String organizationId;
  final String quoteId;
  final String quoteName;
  final String quoteNo;

  const QuoteVariantDetailScreen({
    super.key,
    required this.organizationId,
    required this.quoteId,
    required this.quoteName,
    required this.quoteNo,
  });

  @override
  State<QuoteVariantDetailScreen> createState() =>
      _QuoteVariantDetailScreenState();
}

class _QuoteVariantDetailScreenState extends State<QuoteVariantDetailScreen> {
  // ── Raw API data ──────────────────────────────────
  Map<String, dynamic>? _quote;
  List<_BrandRate> _plywoodBrands = [];
  List<_BrandRate> _innerBrands = [];
  List<_BrandRate> _outerBrands = [];

  bool _loading = true;
  bool _generating = false;
  String? _error;

  // ── Global controls ────────────────────────────────
  double _globalTransportation = 0;
  double _globalProfitPercent = 0;
  double _commonProfitOverride = 0;

  // ── Brand selections ───────────────────────────────
  // We store the brand NAME (label) since that's what rates lookups use
  String? _selectedPlywoodId;
  String? _selectedInnerId;
  String? _selectedOuterId;

  // ── Per-furniture profit overrides ─────────────────
  // index → profit %
  Map<int, double> _furnitureProfitMap = {};

  // ── Common materials (editable profit per row) ─────
  List<Map<String, dynamic>> _commonMaterials = [];

  // ── Furniture list (mutable for profit updates) ────
  List<Map<String, dynamic>> _furnitures = [];

  static const double _sheetSqft = 32.0;
  static const double _labourCostPlaceholder = 1800.0; // replace with API value

  final _rupee = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  // ── Load everything in parallel ───────────────────
  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        QuoteVariantService.getSingleQuote(
          organizationId: widget.organizationId,
          id: widget.quoteId,
        ),
        QuoteVariantService.getMaterialsByCategory(
          organizationId: widget.organizationId,
          categoryName: 'plywood',
        ),
        QuoteVariantService.getMaterialsByCategory(
          organizationId: widget.organizationId,
          categoryName: 'inner laminate',
        ),
        QuoteVariantService.getMaterialsByCategory(
          organizationId: widget.organizationId,
          categoryName: 'outer laminate',
        ),
      ]);

      final quoteData = results[0] as Map<String, dynamic>;
      final plywoodRaw = results[1] as List<dynamic>;
      final innerRaw = results[2] as List<dynamic>;
      final outerRaw = results[3] as List<dynamic>;

      // Parse brands
      _plywoodBrands = plywoodRaw
          .map((e) => _BrandRate.fromJson(e as Map<String, dynamic>))
          .where((b) => b.brandName.isNotEmpty)
          .toList();
      _innerBrands = innerRaw
          .map((e) => _BrandRate.fromJson(e as Map<String, dynamic>))
          .where((b) => b.brandName.isNotEmpty)
          .toList();
      _outerBrands = outerRaw
          .map((e) => _BrandRate.fromJson(e as Map<String, dynamic>))
          .where((b) => b.brandName.isNotEmpty)
          .toList();

      // The API returns either { data: {...} } or the quote directly
      _quote = quoteData['quote'] as Map<String, dynamic>? ?? quoteData;

      // Hydrate state from quote
      _globalTransportation = (_quote!['globalTransportation'] ?? 0).toDouble();
      _globalProfitPercent = (_quote!['globalProfitPercent'] ?? 0).toDouble();
      _commonProfitOverride = (_quote!['commonProfitOverride'] ?? 0).toDouble();

      // Deep-copy furnitures so we can mutate profit overrides
      _furnitures = (_quote!['furnitures'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();

      // Init per-furniture profit from saved data or global
      _furnitureProfitMap = {};
      for (int i = 0; i < _furnitures.length; i++) {
        _furnitureProfitMap[i] =
            (_furnitures[i]['furnitureProfit'] ?? _globalProfitPercent)
                .toDouble();
      }

      // Deep-copy common materials
      _commonMaterials = (_quote!['commonMaterials'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();

      // Pre-select saved brands using the saved IDs from the quote
      final savedPlyId = (_quote!['plywoodBrandId'] ?? '').toString();
      final savedInnerId = (_quote!['innerLaminateId'] ?? '').toString();
      final savedOuterId = (_quote!['outerLaminateId'] ?? '').toString();

      if (savedPlyId.isNotEmpty) _selectedPlywoodId = savedPlyId;
      if (savedInnerId.isNotEmpty) _selectedInnerId = savedInnerId;
      if (savedOuterId.isNotEmpty) _selectedOuterId = savedOuterId;

      setState(() => _loading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  // ── Brand helpers ─────────────────────────────────
  List<_BrandOption> _toOptions(List<_BrandRate> rates) {
    final seen = <String>{};
    return rates
        .where((r) => r.brandName.isNotEmpty && seen.add(r.brandName))
        .map((r) => _BrandOption(id: r.id, label: r.brandName))
        .toList();
  }

  // Group by brandName for rate lookup
  Map<String, List<_BrandRate>> _groupByBrand(List<_BrandRate> rates) {
    final map = <String, List<_BrandRate>>{};
    for (final r in rates) {
      map.putIfAbsent(r.brandName, () => []).add(r);
    }
    return map;
  }

  String? _brandLabelById(String? id, List<_BrandRate> rates) {
    if (id == null || id.isEmpty) return null;
    try {
      return rates.firstWhere((r) => r.id == id).brandName;
    } catch (_) {
      return null;
    }
  }

  double _getRateForThickness(double thickness, List<_BrandRate> rates) {
    final thkStr = thickness.toStringAsFixed(0).replaceAll('.0', '');
    try {
      return rates
          .firstWhere((r) => r.thickness.replaceAll('mm', '').trim() == thkStr)
          .rs;
    } catch (_) {
      return 0;
    }
  }

  // ── Total calculations ────────────────────────────
  double _calcFurnitureTotal(Map<String, dynamic> f, int idx) {
    final typeOfWork = (f['typeOfWork'] ?? 'modular').toString();
    final profit = _furnitureProfitMap[idx] ?? _globalProfitPercent;
    final multiplier = 1 + (profit / 100);

    if (typeOfWork == 'non-modular') {
      final works = (f['works'] as List? ?? []);
      final totalRows = works.length;
      if (totalRows == 0) return 0;
      final base = works[0] as Map<String, dynamic>;
      final noofLabours = (base['noofLabours'] ?? 0).toDouble();
      final noofDays = (base['noofDays'] ?? 0).toDouble();
      final labRate = (base['labourRate'] ?? 0).toDouble();
      final totalLabour = noofLabours * noofDays * labRate;
      final labourPerRow = totalLabour / totalRows;

      double total = 0;
      for (final w in works) {
        final wm = w as Map<String, dynamic>;
        final sqft = (wm['totalSqft'] ?? 0).toDouble();
        final matRate = (wm['sqftRate'] ?? 0).toDouble();
        total += ((sqft * matRate) + labourPerRow) * multiplier;
      }
      return total;
    }

    // Modular
    final plywoodLabel = _brandLabelById(_selectedPlywoodId, _plywoodBrands);
    final innerLabel = _brandLabelById(_selectedInnerId, _innerBrands);
    final outerLabel = _brandLabelById(_selectedOuterId, _outerBrands);

    final plyRates = plywoodLabel != null
        ? (_groupByBrand(_plywoodBrands)[plywoodLabel] ?? [])
        : <_BrandRate>[];
    final innerRates = innerLabel != null
        ? (_groupByBrand(_innerBrands)[innerLabel] ?? [])
        : <_BrandRate>[];
    final outerRates = outerLabel != null
        ? (_groupByBrand(_outerBrands)[outerLabel] ?? [])
        : <_BrandRate>[];

    final coreList = (f['coreMaterials'] as List? ?? []);
    final totalRows = coreList.length;
    if (totalRows == 0) return 0;

    final base = coreList[0] as Map<String, dynamic>;
    final totalLabour =
        (base['carpenters'] ?? 0).toDouble() *
        (base['days'] ?? 0).toDouble() *
        _labourCostPlaceholder;
    final labourWithProfit =
        totalLabour * (1 + (base['profitOnLabour'] ?? 0).toDouble() / 100);
    final labourPerRow = labourWithProfit / totalRows;
    final fabPerRow = (f['fabricationCost'] ?? 0).toDouble() / totalRows;

    double coreTotal = 0;
    for (final row in coreList) {
      final r = row as Map<String, dynamic>;
      final ply = (r['plywoodNos'] ?? {}) as Map<String, dynamic>;
      final inner = (r['innerLaminate'] ?? {}) as Map<String, dynamic>;
      final outer = (r['outerLaminate'] ?? {}) as Map<String, dynamic>;

      final plyRate = _getRateForThickness(
        (ply['thickness'] ?? 0).toDouble(),
        plyRates,
      );
      final innerRate = _getRateForThickness(
        (inner['thickness'] ?? 0).toDouble(),
        innerRates,
      );
      final outerRate = _getRateForThickness(
        (outer['thickness'] ?? 0).toDouble(),
        outerRates,
      );

      final matBase =
          (ply['quantity'] ?? 0).toDouble() * plyRate * _sheetSqft +
          (inner['quantity'] ?? 0).toDouble() * innerRate * _sheetSqft +
          (outer['quantity'] ?? 0).toDouble() * outerRate * _sheetSqft;

      final matWithProfit =
          matBase * (1 + (r['profitOnMaterial'] ?? 0).toDouble() / 100);
      coreTotal += (matWithProfit + labourPerRow + fabPerRow) * multiplier;
    }

    double simpleTotal(List rows, {bool isGlue = false}) {
      double t = 0;
      for (final row in rows) {
        final r = row as Map<String, dynamic>;
        final base = isGlue
            ? (r['cost'] ?? 0).toDouble()
            : (r['quantity'] ?? 0).toDouble() * (r['cost'] ?? 0).toDouble();
        final profit = base * ((r['profitOnMaterial'] ?? 0).toDouble() / 100);
        t += (base + profit) * multiplier;
      }
      return t;
    }

    return coreTotal +
        simpleTotal(f['fittingsAndAccessories'] as List? ?? []) +
        simpleTotal(f['glues'] as List? ?? [], isGlue: true) +
        simpleTotal(f['nonBrandMaterials'] as List? ?? []);
  }

  double _calcCommonRowTotal(Map<String, dynamic> row) {
    final base =
        (row['quantity'] ?? 0).toDouble() * (row['cost'] ?? 0).toDouble();
    final rowProfit = (row['profitOnMaterial'] ?? 0).toDouble();
    final effectiveProfit = rowProfit > 0 ? rowProfit : _commonProfitOverride;
    final multiplier = 1 + (effectiveProfit / 100);
    // transport split
    int totalRows =
        _furnitures.fold(0, (acc, f) {
          if ((f['typeOfWork'] ?? 'modular') == 'non-modular')
            return acc + (f['works'] as List? ?? []).length;
          return acc +
              (f['coreMaterials'] as List? ?? []).length +
              (f['fittingsAndAccessories'] as List? ?? []).length +
              (f['glues'] as List? ?? []).length +
              (f['nonBrandMaterials'] as List? ?? []).length;
        }) +
        _commonMaterials.length;
    final transportPerRow = totalRows > 0
        ? _globalTransportation / totalRows
        : 0;
    return base * multiplier + transportPerRow;
  }

  double get _grandTotal {
    double total = 0;
    for (int i = 0; i < _furnitures.length; i++) {
      total += _calcFurnitureTotal(_furnitures[i], i);
    }
    total += _commonMaterials.fold(0.0, (s, r) => s + _calcCommonRowTotal(r));
    return total;
  }

  double get _rawCostWithoutProfit {
    double total = 0;
    for (final f in _furnitures) {
      final typeOfWork = (f['typeOfWork'] ?? 'modular').toString();
      if (typeOfWork == 'non-modular') {
        final works = (f['works'] as List? ?? []);
        final totalRows = works.length;
        if (totalRows == 0) continue;
        final base = works[0] as Map<String, dynamic>;
        final noofLabours = (base['noofLabours'] ?? 0).toDouble();
        final noofDays = (base['noofDays'] ?? 0).toDouble();
        final labRate = (base['labourRate'] ?? 0).toDouble();
        final totalLabour = noofLabours * noofDays * labRate;
        final labourPerRow = totalLabour / totalRows;
        for (final w in works) {
          final wm = w as Map<String, dynamic>;
          total +=
              (wm['totalSqft'] ?? 0).toDouble() *
                  (wm['sqftRate'] ?? 0).toDouble() +
              labourPerRow;
        }
        continue;
      }
      for (final row in (f['coreMaterials'] as List? ?? [])) {
        final r = row as Map<String, dynamic>;
        final ply = (r['plywoodNos'] ?? {}) as Map<String, dynamic>;
        final plywoodLabel = _brandLabelById(
          _selectedPlywoodId,
          _plywoodBrands,
        );
        final plyRates = plywoodLabel != null
            ? (_groupByBrand(_plywoodBrands)[plywoodLabel] ?? [])
            : <_BrandRate>[];
        final plyRate = _getRateForThickness(
          (ply['thickness'] ?? 0).toDouble(),
          plyRates,
        );
        total += (ply['quantity'] ?? 0).toDouble() * plyRate * _sheetSqft;
      }
      for (final r in (f['fittingsAndAccessories'] as List? ?? [])) {
        final rm = r as Map<String, dynamic>;
        total +=
            (rm['quantity'] ?? 0).toDouble() * (rm['cost'] ?? 0).toDouble();
      }
      for (final r in (f['glues'] as List? ?? [])) {
        total += ((r as Map<String, dynamic>)['cost'] ?? 0).toDouble();
      }
      for (final r in (f['nonBrandMaterials'] as List? ?? [])) {
        final rm = r as Map<String, dynamic>;
        total +=
            (rm['quantity'] ?? 0).toDouble() * (rm['cost'] ?? 0).toDouble();
      }
    }
    total += _commonMaterials.fold(
      0.0,
      (s, r) =>
          s + (r['quantity'] ?? 0).toDouble() * (r['cost'] ?? 0).toDouble(),
    );
    return total;
  }

  double get _profitDiff => _grandTotal - _rawCostWithoutProfit;
  double get _profitPct => _rawCostWithoutProfit > 0
      ? (_profitDiff / _rawCostWithoutProfit) * 100
      : 0;

  // ── Generate PDF variant ──────────────────────────
  Future<void> _generateQuote() async {
    final plywoodLabel = _brandLabelById(_selectedPlywoodId, _plywoodBrands);
    if (plywoodLabel == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select a Plywood Brand first',
            style: TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
      return;
    }

    setState(() => _generating = true);
    try {
      // Build furnitures payload
      final furnituresPayload = _furnitures.asMap().entries.map((entry) {
        final i = entry.key;
        final f = Map<String, dynamic>.from(entry.value);
        f['furnitureProfit'] = _furnitureProfitMap[i] ?? _globalProfitPercent;
        f['furnitureTotal'] = _calcFurnitureTotal(f, i);
        // Attach selected brand IDs
        f['plywoodBrandId'] = _selectedPlywoodId;
        f['innerLaminateBrandId'] = _selectedInnerId;
        f['outerLaminateBrandId'] = _selectedOuterId;
        f['plywoodBrand'] = plywoodLabel;
        f['innerLaminateBrand'] = _brandLabelById(
          _selectedInnerId,
          _innerBrands,
        );
        f['outerLaminateBrand'] = _brandLabelById(
          _selectedOuterId,
          _outerBrands,
        );
        return f;
      }).toList();

      await QuoteVariantService.generatePdfVariant(
        quoteId: widget.quoteId,
        brandName: plywoodLabel,
        organizationId: widget.organizationId,
        projectId:
            (_quote!['projectId'] is Map
                    ? (_quote!['projectId']['_id'] ?? '')
                    : (_quote!['projectId'] ?? ''))
                .toString(),
        furnitures: furnituresPayload,
        grandTotal: _grandTotal.round(),
        notes: 'Generated via Flutter app',
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Quote generated! Check the Client Quotes section.',
            style: TextStyle(fontFamily: 'Poppins', color: Colors.white),
          ),
          backgroundColor: AppColors.accentBlue,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString(),
            style: const TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  // ── Build ─────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        backgroundColor: AppColors.bgMain,
        appBar: _appBar(),
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.accentBlue),
        ),
      );
    }
    if (_error != null) {
      return Scaffold(
        backgroundColor: AppColors.bgMain,
        appBar: _appBar(),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  color: AppColors.textMuted,
                  size: 48,
                ),
                const SizedBox(height: 12),
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    color: AppColors.textSecond,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _loadAll,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentBlue,
                  ),
                  child: const Text(
                    'Retry',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final projectName = _quote!['projectId'] is Map
        ? (_quote!['projectId']['projectName'] ?? '').toString()
        : '';

    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: _appBar(projectName: projectName),
      body: Column(
        children: [
          _SummaryCards(
            rawCost: _rawCostWithoutProfit,
            grandTotal: _grandTotal,
            profitDiff: _profitDiff,
            profitPct: _profitPct,
            labourCost: _labourCostPlaceholder,
            rupee: _rupee,
          ),
          _BrandSelectors(
            plywoodOptions: _toOptions(_plywoodBrands),
            innerOptions: _toOptions(_innerBrands),
            outerOptions: _toOptions(_outerBrands),
            plywoodBrands: _plywoodBrands,
            innerBrands: _innerBrands,
            outerBrands: _outerBrands,
            selectedPlywoodId: _selectedPlywoodId,
            selectedInnerId: _selectedInnerId,
            selectedOuterId: _selectedOuterId,
            onPlywoodChanged: (id) => setState(() => _selectedPlywoodId = id),
            onInnerChanged: (id) => setState(() => _selectedInnerId = id),
            onOuterChanged: (id) => setState(() => _selectedOuterId = id),
            groupByBrand: _groupByBrand,
            brandLabelById: _brandLabelById,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
              children: [
                ..._furnitures.asMap().entries.map((entry) {
                  final i = entry.key;
                  final f = entry.value;
                  return _FurnitureVariantCard(
                    key: ValueKey('fvc_$i'),
                    furniture: f,
                    index: i,
                    rupee: _rupee,
                    profitOverride:
                        _furnitureProfitMap[i] ?? _globalProfitPercent,
                    total: _calcFurnitureTotal(f, i),
                    onProfitChanged: (v) =>
                        setState(() => _furnitureProfitMap[i] = v),
                  );
                }),
                if (_commonMaterials.isNotEmpty)
                  _CommonMaterialsCard(
                    rows: _commonMaterials,
                    profitOverride: _commonProfitOverride,
                    rupee: _rupee,
                    calcRowTotal: _calcCommonRowTotal,
                    onProfitOverrideChanged: (v) => setState(() {
                      _commonProfitOverride = v;
                      for (final r in _commonMaterials)
                        r['profitOnMaterial'] = 0;
                    }),
                    onRowProfitChanged: (i, v) => setState(
                      () => _commonMaterials[i]['profitOnMaterial'] = v,
                    ),
                  ),
                const SizedBox(height: 12),
                _OverheadsBar(
                  globalTransportation: _globalTransportation,
                  globalProfitPercent: _globalProfitPercent,
                  onProfitChanged: (v) => setState(() {
                    _globalProfitPercent = v;
                    _commonProfitOverride = v;
                    for (int i = 0; i < _furnitures.length; i++) {
                      _furnitureProfitMap[i] = v;
                    }
                    for (final r in _commonMaterials) r['profitOnMaterial'] = 0;
                  }),
                ),
                const SizedBox(height: 12),
                _TotalEstimate(grandTotal: _grandTotal, rupee: _rupee),
              ],
            ),
          ),
        ],
      ),
    );
  }

  AppBar _appBar({String? projectName}) => AppBar(
    backgroundColor: AppColors.bgSurface,
    foregroundColor: AppColors.textPrimary,
    elevation: 0,
    leadingWidth: 48,
    titleSpacing: 0,
    leading: IconButton(
      icon: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.bgItem),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(
          Icons.arrow_back,
          size: 18,
          color: AppColors.textPrimary,
        ),
      ),
      onPressed: () => Navigator.pop(context),
    ),
    title: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          projectName?.isNotEmpty == true ? projectName! : widget.quoteName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
            fontSize: 15,
            color: AppColors.textPrimary,
          ),
        ),
        if (widget.quoteNo.isNotEmpty && widget.quoteNo != 'N/A')
          Text(
            'Quote: #${widget.quoteNo}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              color: AppColors.textMuted,
            ),
          ),
      ],
    ),
    actions: [
      Padding(
        padding: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
        child: ElevatedButton.icon(
          onPressed: _generating ? null : _generateQuote,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.accentBlue,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            elevation: 0,
          ),
          icon: _generating
              ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : const Icon(
                  Icons.picture_as_pdf_outlined,
                  color: Colors.white,
                  size: 16,
                ),
          label: const Text(
            'Generate',
            style: TextStyle(
              fontFamily: 'Poppins',
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    ],
    bottom: PreferredSize(
      preferredSize: const Size.fromHeight(1),
      child: Container(height: 1, color: AppColors.bgItem),
    ),
  );
}

// ─────────────────────────────────────────────────────
// Summary Cards
// Fixed: currency values were wrapping mid-digit on narrow screens.
// Now uses FittedBox to scale text down instead of wrapping, and
// labels get maxLines+ellipsis so they can't push layout around.
// ─────────────────────────────────────────────────────
class _SummaryCards extends StatelessWidget {
  final double rawCost;
  final double grandTotal;
  final double profitDiff;
  final double profitPct;
  final double labourCost;
  final NumberFormat rupee;

  const _SummaryCards({
    required this.rawCost,
    required this.grandTotal,
    required this.profitDiff,
    required this.profitPct,
    required this.labourCost,
    required this.rupee,
  });

  @override
  Widget build(BuildContext context) {
    final cards = [
      (
        label: 'Project Cost',
        sub: 'without profit',
        value: rupee.format(rawCost),
      ),
      (
        label: 'Client Quote',
        sub: 'with profit',
        value: rupee.format(grandTotal),
      ),
      (
        label: 'Profit Amount',
        sub: '${profitPct.toStringAsFixed(1)}%',
        value: rupee.format(profitDiff),
      ),
      (label: 'Labour Cost', sub: 'per unit', value: rupee.format(labourCost)),
    ];

    return Container(
      color: AppColors.bgSurface,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Row(
        children: cards
            .map(
              (c) => Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  padding: const EdgeInsets.fromLTRB(8, 10, 8, 10),
                  decoration: BoxDecoration(
                    color: AppColors.bgSurface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.bgItem),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.textPrimary.withOpacity(0.03),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 9,
                          color: AppColors.textSecond,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        c.sub,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 8,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          c.value,
                          maxLines: 1,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────
// Brand Selectors + Rate Preview
// Fixed: rate tiles in a 3-wide Row overflowed on narrow screens.
// Now uses Wrap so tiles flow to a new line instead of being clipped.
// ─────────────────────────────────────────────────────
class _BrandSelectors extends StatelessWidget {
  final List<_BrandOption> plywoodOptions;
  final List<_BrandOption> innerOptions;
  final List<_BrandOption> outerOptions;
  final List<_BrandRate> plywoodBrands;
  final List<_BrandRate> innerBrands;
  final List<_BrandRate> outerBrands;
  final String? selectedPlywoodId;
  final String? selectedInnerId;
  final String? selectedOuterId;
  final ValueChanged<String?> onPlywoodChanged;
  final ValueChanged<String?> onInnerChanged;
  final ValueChanged<String?> onOuterChanged;
  final Map<String, List<_BrandRate>> Function(List<_BrandRate>) groupByBrand;
  final String? Function(String?, List<_BrandRate>) brandLabelById;

  const _BrandSelectors({
    required this.plywoodOptions,
    required this.innerOptions,
    required this.outerOptions,
    required this.plywoodBrands,
    required this.innerBrands,
    required this.outerBrands,
    required this.selectedPlywoodId,
    required this.selectedInnerId,
    required this.selectedOuterId,
    required this.onPlywoodChanged,
    required this.onInnerChanged,
    required this.onOuterChanged,
    required this.groupByBrand,
    required this.brandLabelById,
  });

  @override
  Widget build(BuildContext context) {
    final plywoodLabel = brandLabelById(selectedPlywoodId, plywoodBrands);
    final innerLabel = brandLabelById(selectedInnerId, innerBrands);
    final outerLabel = brandLabelById(selectedOuterId, outerBrands);
    final plyRates = plywoodLabel != null
        ? (groupByBrand(plywoodBrands)[plywoodLabel] ?? [])
        : <_BrandRate>[];
    final innerRates = innerLabel != null
        ? (groupByBrand(innerBrands)[innerLabel] ?? [])
        : <_BrandRate>[];
    final outerRates = outerLabel != null
        ? (groupByBrand(outerBrands)[outerLabel] ?? [])
        : <_BrandRate>[];

    return Container(
      color: AppColors.bgCard,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _brandDrop(
            'PLYWOOD BRAND',
            plywoodOptions,
            selectedPlywoodId,
            onPlywoodChanged,
            'Select Plywood',
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _brandDrop(
                  'INNER LAMINATE',
                  innerOptions,
                  selectedInnerId,
                  onInnerChanged,
                  'Select Inner',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _brandDrop(
                  'OUTER LAMINATE',
                  outerOptions,
                  selectedOuterId,
                  onOuterChanged,
                  'Select Outer',
                ),
              ),
            ],
          ),
          if (plyRates.isNotEmpty ||
              innerRates.isNotEmpty ||
              outerRates.isNotEmpty) ...[
            const SizedBox(height: 8),
            // Wrap instead of a fixed-width Row of 3 Expanded tiles —
            // this is what was overflowing on narrow screens.
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (plyRates.isNotEmpty)
                  _RateTile(
                    title: 'Plywood: $plywoodLabel',
                    rates: plyRates,
                    width: _tileWidth(context),
                  ),
                if (innerRates.isNotEmpty)
                  _RateTile(
                    title: 'Inner: $innerLabel',
                    rates: innerRates,
                    width: _tileWidth(context),
                  ),
                if (outerRates.isNotEmpty)
                  _RateTile(
                    title: 'Outer: $outerLabel',
                    rates: outerRates,
                    width: _tileWidth(context),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // Roughly 1/3 of available width minus spacing, but never below a
  // usable minimum — falls back to wrapping onto its own line instead
  // of shrinking illegibly small on very narrow devices.
  double _tileWidth(BuildContext context) {
    final available = MediaQuery.of(context).size.width - 24;
    final third = (available - 12) / 3;
    return third < 100 ? available : third;
  }

  Widget _brandDrop(
    String label,
    List<_BrandOption> options,
    String? selectedId,
    ValueChanged<String?> onChanged,
    String hint,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: AppColors.textSecond,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.bgSurface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.bgItem),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String?>(
              value: selectedId,
              isExpanded: true,
              hint: Text(
                hint,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.textMuted,
                  fontSize: 13,
                ),
              ),
              icon: const Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.textMuted,
                size: 18,
              ),
              style: const TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              items: [
                DropdownMenuItem<String?>(
                  value: null,
                  child: Text(
                    hint,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      color: AppColors.textMuted,
                      fontSize: 13,
                    ),
                  ),
                ),
                ...options.map(
                  (o) => DropdownMenuItem(
                    value: o.id,
                    child: Text(
                      o.label,
                      style: const TextStyle(fontFamily: 'Poppins'),
                    ),
                  ),
                ),
              ],
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}

class _RateTile extends StatelessWidget {
  final String title;
  final List<_BrandRate> rates;
  final double width;

  const _RateTile({
    required this.title,
    required this.rates,
    required this.width,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.bgItem),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecond,
            ),
          ),
          const SizedBox(height: 6),
          ...rates.map(
            (r) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      '${r.thickness} mm',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 10,
                        color: AppColors.textSecond,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '₹${r.rs.toStringAsFixed(2)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

// ─────────────────────────────────────────────────────
// Furniture Variant Card
// ─────────────────────────────────────────────────────
class _FurnitureVariantCard extends StatelessWidget {
  final Map<String, dynamic> furniture;
  final int index;
  final NumberFormat rupee;
  final double profitOverride;
  final double total;
  final ValueChanged<double> onProfitChanged;

  const _FurnitureVariantCard({
    super.key,
    required this.furniture,
    required this.index,
    required this.rupee,
    required this.profitOverride,
    required this.total,
    required this.onProfitChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isNonMod =
        (furniture['typeOfWork'] ?? 'modular').toString() == 'non-modular';
    final name = (furniture['furnitureName'] ?? '').toString();
    final typeLabel = '${isNonMod ? "Work" : "Product"} ${index + 1}: $name';
    final dim = (furniture['dimention'] ?? {}) as Map<String, dynamic>;
    final h = (dim['height'] ?? 0).toDouble();
    final w = (dim['width'] ?? 0).toDouble();
    final d = (dim['depth'] ?? 0).toDouble();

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
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              runSpacing: 6,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.55,
                  ),
                  child: Text(
                    typeLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                if (!isNonMod && (h > 0 || w > 0)) ...[
                  _DimBadge(label: 'H', value: h),
                  _DimBadge(label: 'W', value: w),
                  _DimBadge(label: 'D', value: d),
                ],
              ],
            ),
          ),
          Container(height: 1, color: AppColors.bgItem),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                if (isNonMod)
                  _NonModularTable(furniture: furniture, rupee: rupee)
                else
                  _ModularContent(furniture: furniture, rupee: rupee),
                const SizedBox(height: 14),
                // Profit overlay + total — Wrap to avoid overflow on narrow screens
                Wrap(
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'PROFIT OVERLAY',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecond,
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 52,
                          child: TextFormField(
                            key: ValueKey('profit_$index'),
                            initialValue: profitOverride.toStringAsFixed(0),
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              fontSize: 13,
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 6,
                              ),
                              filled: true,
                              fillColor: AppColors.bgItem,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: AppColors.accentBlue.withOpacity(0.3),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: AppColors.accentBlue.withOpacity(0.3),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  color: AppColors.accentBlue,
                                ),
                              ),
                            ),
                            onChanged: (v) =>
                                onProfitChanged(double.tryParse(v) ?? 0),
                          ),
                        ),
                        const SizedBox(width: 4),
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
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${isNonMod ? "WORK" : "PRODUCT"} TOTAL',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecond,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          rupee.format(total),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            color: AppColors.textPrimary,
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
}

// ── Non-Modular Table (read-only) ─────────────────────
class _NonModularTable extends StatelessWidget {
  final Map<String, dynamic> furniture;
  final NumberFormat rupee;

  const _NonModularTable({required this.furniture, required this.rupee});

  @override
  Widget build(BuildContext context) {
    final works = (furniture['works'] as List? ?? [])
        .cast<Map<String, dynamic>>();
    if (works.isEmpty) return const SizedBox.shrink();
    final base = works.first;

    final typeLabel =
        ((furniture['typeOfNonModularWork'] ??
                    furniture['typeOfWork'] ??
                    'NON-MODULAR')
                as String)
            .toUpperCase();
    final savedTotal = (furniture['furnitureTotal'] ?? 0).toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '$typeLabel WORKS',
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
              'Total: ${rupee.format(savedTotal)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                fontSize: 13,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(AppColors.bgItem),
            dataRowMinHeight: 40,
            columnSpacing: 16,
            headingTextStyle: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecond,
            ),
            dataTextStyle: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              color: AppColors.textPrimary,
            ),
            columns: const [
              DataColumn(label: Text('Work Description')),
              DataColumn(label: Text('Sqft'), numeric: true),
              DataColumn(label: Text('Mat. Rate'), numeric: true),
              DataColumn(label: Text('No of Days'), numeric: true),
              DataColumn(label: Text('No of Labours'), numeric: true),
              DataColumn(label: Text('Lab. Rate'), numeric: true),
              DataColumn(label: Text('Amount'), numeric: true),
            ],
            rows: works.asMap().entries.map((entry) {
              final i = entry.key;
              final w = entry.value;
              return DataRow(
                cells: [
                  DataCell(
                    Text(
                      (w['workName'] ?? '—').toString(),
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  DataCell(Text((w['totalSqft'] ?? 0).toString())),
                  DataCell(Text('₹${(w['sqftRate'] ?? 0)}')),
                  DataCell(
                    Text(i == 0 ? (base['noofDays'] ?? 0).toString() : ''),
                  ),
                  DataCell(
                    Text(i == 0 ? (base['noofLabours'] ?? 0).toString() : ''),
                  ),
                  DataCell(Text(i == 0 ? '₹${base['labourRate'] ?? 0}' : '')),
                  DataCell(
                    Text(
                      rupee.format((w['totalAmount'] ?? 0).toDouble()),
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

// ── Modular Content (read-only) ───────────────────────
class _ModularContent extends StatelessWidget {
  final Map<String, dynamic> furniture;
  final NumberFormat rupee;

  const _ModularContent({required this.furniture, required this.rupee});

  @override
  Widget build(BuildContext context) {
    final core = (furniture['coreMaterials'] as List? ?? [])
        .cast<Map<String, dynamic>>();
    final fittings = (furniture['fittingsAndAccessories'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .where((r) => (r['itemName'] ?? '').toString().isNotEmpty)
        .toList();
    final glues = (furniture['glues'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .where((r) => (r['itemName'] ?? '').toString().isNotEmpty)
        .toList();
    final nbms = (furniture['nonBrandMaterials'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .where((r) => (r['itemName'] ?? '').toString().isNotEmpty)
        .toList();

    final coreTotal = (furniture['coreMaterialsTotal'] ?? 0).toDouble();
    final fittingsTotal = (furniture['fittingsAndAccessoriesTotal'] ?? 0)
        .toDouble();
    final gluesTotal = (furniture['gluesTotal'] ?? 0).toDouble();
    final nbmsTotal = (furniture['nonBrandMaterialsTotal'] ?? 0).toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (core.isNotEmpty) ...[
          _SectionLabel(
            title: 'Core Materials',
            total: rupee.format(coreTotal),
          ),
          _CoreTable(rows: core, rupee: rupee),
          const SizedBox(height: 12),
        ],
        if (fittings.isNotEmpty) ...[
          _SectionLabel(
            title: 'Fittings & Accessories',
            total: rupee.format(fittingsTotal),
          ),
          _SimpleTable(rows: fittings, showBrand: true, rupee: rupee),
          const SizedBox(height: 12),
        ],
        if (glues.isNotEmpty) ...[
          _SectionLabel(title: 'Glues', total: rupee.format(gluesTotal)),
          _SimpleTable(rows: glues, showBrand: false, rupee: rupee),
          const SizedBox(height: 12),
        ],
        if (nbms.isNotEmpty) ...[
          _SectionLabel(
            title: 'Non-Branded Materials',
            total: rupee.format(nbmsTotal),
          ),
          _SimpleTable(rows: nbms, showBrand: true, rupee: rupee),
        ],
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String title;
  final String total;
  const _SectionLabel({required this.title, required this.total});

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

class _CoreTable extends StatelessWidget {
  final List<Map<String, dynamic>> rows;
  final NumberFormat rupee;
  const _CoreTable({required this.rows, required this.rupee});

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: DataTable(
      headingRowColor: WidgetStateProperty.all(AppColors.bgItem),
      columnSpacing: 12,
      headingTextStyle: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 10,
        fontWeight: FontWeight.w700,
        color: AppColors.textSecond,
      ),
      dataTextStyle: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 11,
        color: AppColors.textPrimary,
      ),
      columns: const [
        DataColumn(label: Text('Item')),
        DataColumn(label: Text('Ply Thk'), numeric: true),
        DataColumn(label: Text('Ply Qty'), numeric: true),
        DataColumn(label: Text('Out Thk'), numeric: true),
        DataColumn(label: Text('Out Qty'), numeric: true),
        DataColumn(label: Text('In Thk'), numeric: true),
        DataColumn(label: Text('In Qty'), numeric: true),
        DataColumn(label: Text('Carp.'), numeric: true),
        DataColumn(label: Text('Days'), numeric: true),
        DataColumn(label: Text('P%Mat'), numeric: true),
        DataColumn(label: Text('P%Lab'), numeric: true),
        DataColumn(label: Text('Remarks')),
        DataColumn(label: Text('Total'), numeric: true),
      ],
      rows: rows.asMap().entries.map((entry) {
        final i = entry.key;
        final r = entry.value;
        final ply = (r['plywoodNos'] ?? {}) as Map<String, dynamic>;
        final inner = (r['innerLaminate'] ?? {}) as Map<String, dynamic>;
        final outer = (r['outerLaminate'] ?? {}) as Map<String, dynamic>;
        return DataRow(
          cells: [
            DataCell(Text((r['itemName'] ?? '—').toString())),
            DataCell(Text((ply['thickness'] ?? 0).toString())),
            DataCell(Text((ply['quantity'] ?? 0).toString())),
            DataCell(Text((outer['thickness'] ?? 0).toString())),
            DataCell(Text((outer['quantity'] ?? 0).toString())),
            DataCell(Text((inner['thickness'] ?? 0).toString())),
            DataCell(Text((inner['quantity'] ?? 0).toString())),
            DataCell(Text(i == 0 ? (r['carpenters'] ?? 0).toString() : '')),
            DataCell(Text(i == 0 ? (r['days'] ?? 0).toString() : '')),
            DataCell(Text((r['profitOnMaterial'] ?? 0).toString())),
            DataCell(Text(i == 0 ? (r['profitOnLabour'] ?? 0).toString() : '')),
            DataCell(
              Text(
                (r['remarks'] ?? '—').toString(),
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.textMuted,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
            DataCell(
              Text(
                rupee.format((r['rowTotal'] ?? 0).toDouble()),
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        );
      }).toList(),
    ),
  );
}

class _SimpleTable extends StatelessWidget {
  final List<Map<String, dynamic>> rows;
  final bool showBrand;
  final NumberFormat rupee;
  const _SimpleTable({
    required this.rows,
    required this.showBrand,
    required this.rupee,
  });

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: DataTable(
      headingRowColor: WidgetStateProperty.all(AppColors.bgItem),
      columnSpacing: 14,
      headingTextStyle: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 10,
        fontWeight: FontWeight.w700,
        color: AppColors.textSecond,
      ),
      dataTextStyle: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 11,
        color: AppColors.textPrimary,
      ),
      columns: [
        const DataColumn(label: Text('Item')),
        const DataColumn(label: Text('Description')),
        if (showBrand) const DataColumn(label: Text('Brand')),
        const DataColumn(label: Text('Qty'), numeric: true),
        const DataColumn(label: Text('Cost'), numeric: true),
        const DataColumn(label: Text('Profit %'), numeric: true),
        const DataColumn(label: Text('Total'), numeric: true),
      ],
      rows: rows
          .map(
            (r) => DataRow(
              cells: [
                DataCell(Text((r['itemName'] ?? '—').toString())),
                DataCell(
                  Text(
                    (r['description'] ?? '—').toString(),
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                if (showBrand)
                  DataCell(
                    Text(
                      (r['brandName'] ?? '—').toString(),
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                DataCell(Text((r['quantity'] ?? 0).toString())),
                DataCell(Text('₹${r['cost'] ?? 0}')),
                DataCell(Text('${r['profitOnMaterial'] ?? 0}%')),
                DataCell(
                  Text(
                    rupee.format((r['rowTotal'] ?? 0).toDouble()),
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          )
          .toList(),
    ),
  );
}

// ─────────────────────────────────────────────────────
// Common Materials Card
// ─────────────────────────────────────────────────────
class _CommonMaterialsCard extends StatelessWidget {
  final List<Map<String, dynamic>> rows;
  final double profitOverride;
  final NumberFormat rupee;
  final double Function(Map<String, dynamic>) calcRowTotal;
  final ValueChanged<double> onProfitOverrideChanged;
  final void Function(int, double) onRowProfitChanged;

  const _CommonMaterialsCard({
    required this.rows,
    required this.profitOverride,
    required this.rupee,
    required this.calcRowTotal,
    required this.onProfitOverrideChanged,
    required this.onRowProfitChanged,
  });

  @override
  Widget build(BuildContext context) {
    final sectionTotal = rows.fold(0.0, (s, r) => s + calcRowTotal(r));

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
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.bgItem,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.build_outlined,
                    color: AppColors.accentBlue,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Common Site Materials',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Quantities fixed. Only Profit % adjustable.',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 10,
                          color: AppColors.textMuted,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'COMMON PROFIT OVERLAY',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecond,
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 52,
                      child: TextFormField(
                        initialValue: profitOverride.toStringAsFixed(0),
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          fontSize: 13,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          filled: true,
                          fillColor: AppColors.bgItem,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: AppColors.accentBlue.withOpacity(0.3),
                            ),
                          ),
                        ),
                        onChanged: (v) =>
                            onProfitOverrideChanged(double.tryParse(v) ?? 0),
                      ),
                    ),
                    const SizedBox(width: 4),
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
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'SECTION TOTAL',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecond,
                      ),
                    ),
                    Text(
                      rupee.format(sectionTotal),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(AppColors.bgItem),
                columnSpacing: 14,
                headingTextStyle: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecond,
                ),
                dataTextStyle: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  color: AppColors.textPrimary,
                ),
                columns: const [
                  DataColumn(label: Text('Item Name')),
                  DataColumn(label: Text('Description')),
                  DataColumn(label: Text('Brand')),
                  DataColumn(label: Text('Qty'), numeric: true),
                  DataColumn(label: Text('Cost'), numeric: true),
                  DataColumn(label: Text('Profit %'), numeric: true),
                  DataColumn(label: Text('Total'), numeric: true),
                ],
                rows: rows.asMap().entries.map((entry) {
                  final i = entry.key;
                  final r = entry.value;
                  return DataRow(
                    cells: [
                      DataCell(Text((r['itemName'] ?? '—').toString())),
                      DataCell(
                        Text(
                          (r['description'] ?? '—').toString(),
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          (r['brandName'] ?? '—').toString(),
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                      DataCell(Text((r['quantity'] ?? 0).toString())),
                      DataCell(Text('₹${r['cost'] ?? 0}')),
                      DataCell(
                        SizedBox(
                          width: 52,
                          child: TextFormField(
                            key: ValueKey('common_profit_$i'),
                            initialValue: (r['profitOnMaterial'] ?? 0)
                                .toString(),
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 4,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6),
                                borderSide: const BorderSide(
                                  color: AppColors.bgItem,
                                ),
                              ),
                            ),
                            onChanged: (v) =>
                                onRowProfitChanged(i, double.tryParse(v) ?? 0),
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          rupee.format(calcRowTotal(r)),
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────
// Overheads Bar
// ─────────────────────────────────────────────────────
class _OverheadsBar extends StatelessWidget {
  final double globalTransportation;
  final double globalProfitPercent;
  final ValueChanged<double> onProfitChanged;

  const _OverheadsBar({
    required this.globalTransportation,
    required this.globalProfitPercent,
    required this.onProfitChanged,
  });

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppColors.bgSurface,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.bgItem),
    ),
    padding: const EdgeInsets.all(16),
    child: Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 16,
      runSpacing: 12,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'GLOBAL TRANSPORT COST',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 8,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecond,
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '₹${globalTransportation.toStringAsFixed(0)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'GLOBAL PROFIT MARGIN (%)',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 8,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecond,
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 64,
                  child: TextFormField(
                    initialValue: globalProfitPercent.toStringAsFixed(0),
                    keyboardType: TextInputType.number,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: AppColors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      filled: true,
                      fillColor: AppColors.bgItem,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: AppColors.accentBlue.withOpacity(0.3),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: AppColors.accentBlue.withOpacity(0.3),
                        ),
                      ),
                    ),
                    onChanged: (v) => onProfitChanged(double.tryParse(v) ?? 0),
                  ),
                ),
                const SizedBox(width: 4),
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
            const SizedBox(height: 2),
            const Text(
              'Overrides all product margins',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 8,
                color: AppColors.textMuted,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

// ─────────────────────────────────────────────────────
// Total Estimate
// ─────────────────────────────────────────────────────
class _TotalEstimate extends StatelessWidget {
  final double grandTotal;
  final NumberFormat rupee;
  const _TotalEstimate({required this.grandTotal, required this.rupee});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppColors.bgCard,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.accentBlue.withOpacity(0.2)),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Total Estimate',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
            color: AppColors.textSecond,
            fontSize: 14,
          ),
        ),
        Flexible(
          child: Text(
            rupee.format(grandTotal),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w800,
              fontSize: 20,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    ),
  );
}

// ── Dim Badge ─────────────────────────────────────────
class _DimBadge extends StatelessWidget {
  final String label;
  final double value;
  const _DimBadge({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
    decoration: BoxDecoration(
      color: AppColors.bgItem,
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: AppColors.accentBlue.withOpacity(0.2)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: AppColors.accentBlue,
          ),
        ),
        const SizedBox(width: 3),
        Text(
          value.toStringAsFixed(0),
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    ),
  );
}
