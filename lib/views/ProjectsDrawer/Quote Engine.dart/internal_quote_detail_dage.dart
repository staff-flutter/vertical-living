// // // // // ─────────────────────────────────────────────────────────────────────────────
// // // // // internal_quote_detail_page.dart
// // // // // Uses: API 303 (load), 300 (update name/type), 301 (edit quote/save), 306 (sqft save)
// // // // // ─────────────────────────────────────────────────────────────────────────────

// // // // import 'package:flutter/material.dart';
// // // // import 'package:flutter/services.dart';
// // // // import 'package:vertical_living/services/quote/internalquoteapis.dart';
// // // // import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/internalqoutemodels.dart';

// // // // abstract final class AppColors {
// // // //   static const gradient = LinearGradient(
// // // //     begin: Alignment.topCenter,
// // // //     end: Alignment.bottomCenter,
// // // //     colors: [Color(0xFF5B89FF), Color(0xFFA4B9FF)],
// // // //   );
// // // //   static const accentBlue = Color(0xFF5B89FF);
// // // //   static const textPrimary = Color(0xFF343D49);
// // // //   static const textSecond = Color(0xFF64748B);
// // // //   static const textMuted = Color(0xFF94A3B8);
// // // //   static const bgSurface = Colors.white;
// // // //   static const bgMain = Color(0xFFF8FAFC);
// // // //   static const bgCard = Color(0xFFF8FAFF);
// // // //   static const bgItem = Color(0xFFF1F5FF);
// // // // }

// // // // class InternalQuoteDetailPage extends StatefulWidget {
// // // //   final InternalQuoteGenerateAPIs api;
// // // //   final String organizationId;
// // // //   final String quoteId;
// // // //   final String projectId;

// // // //   const InternalQuoteDetailPage({
// // // //     super.key,
// // // //     required this.api,
// // // //     required this.organizationId,
// // // //     required this.quoteId,
// // // //     required this.projectId,
// // // //   });

// // // //   @override
// // // //   State<InternalQuoteDetailPage> createState() =>
// // // //       _InternalQuoteDetailPageState();
// // // // }

// // // // class _InternalQuoteDetailPageState extends State<InternalQuoteDetailPage> {
// // // //   // ── Load state ─────────────────────────────────────────────────────────────
// // // //   bool _loading = true;
// // // //   String? _loadError;

// // // //   // ── Quote data (mutable local copy for editing) ────────────────────────────
// // // //   IQDetail? _detail;

// // // //   // Mutable working copies rebuilt from _detail on load
// // // //   late String _mainQuoteName;
// // // //   late String _quoteType;
// // // //   late String _quoteCategory;
// // // //   late List<IQProduct> _furnitures;
// // // //   late List<IQWork> _works;
// // // //   late List<IQCommonMaterial> _commonMaterials;
// // // //   late String _globalProfitPercent;
// // // //   late String _notes;
// // // //   late String _commonProfitOverlay;
// // // //   late String _transportCost;

// // // //   // ── Save state ─────────────────────────────────────────────────────────────
// // // //   bool _saving = false;
// // // //   bool _allChangesSaved = true;

// // // //   @override
// // // //   void initState() {
// // // //     super.initState();
// // // //     _loadQuote(); // API 303
// // // //   }

// // // //   // ── API 303: Load single quote ─────────────────────────────────────────────
// // // //   Future<void> _loadQuote() async {
// // // //     setState(() {
// // // //       _loading = true;
// // // //       _loadError = null;
// // // //     });
// // // //     try {
// // // //       final res = await widget.api.getSingleQuote(id: widget.quoteId);
// // // //       final raw = res.data;
// // // //       // Handle wrapper: {quote: {...}} or direct object
// // // //       final Map<String, dynamic> json = raw is Map
// // // //           ? (raw['quote'] ?? raw['data'] ?? raw) as Map<String, dynamic>
// // // //           : raw as Map<String, dynamic>;

// // // //       final detail = IQDetail.fromJson(json);
// // // //       setState(() {
// // // //         _detail = detail;
// // // //         _mainQuoteName = detail.mainQuoteName;
// // // //         _quoteType = detail.quoteType;
// // // //         _quoteCategory = detail.quoteCategory;
// // // //         _furnitures = List.from(detail.furnitures);
// // // //         _works = List.from(detail.works);
// // // //         _commonMaterials = List.from(detail.commonMaterials);
// // // //         _globalProfitPercent = detail.globalProfitPercent.toString();
// // // //         _notes = detail.notes ?? '';
// // // //         _commonProfitOverlay = '0';
// // // //         _transportCost = '0';
// // // //         _allChangesSaved = true;
// // // //       });
// // // //     } catch (e) {
// // // //       setState(() => _loadError = e.toString());
// // // //     } finally {
// // // //       if (mounted) setState(() => _loading = false);
// // // //     }
// // // //   }

// // // //   void _markUnsaved() => setState(() => _allChangesSaved = false);

// // // //   // ── Computed grand total ───────────────────────────────────────────────────
// // // //   double get _grandTotal {
// // // //     double total = 0;
// // // //     for (final w in _works) {
// // // //       total += w.total;
// // // //     }
// // // //     for (final p in _furnitures) {
// // // //       // sum product items
// // // //       for (final c in p.coreMaterials) {
// // // //         final plywoodQ = double.tryParse(c.plywoodQty) ?? 0;
// // // //         final outerQ = double.tryParse(c.outerQty) ?? 0;
// // // //         final innerQ = double.tryParse(c.innerQty) ?? 0;
// // // //         final days = double.tryParse(c.noDays) ?? 0;
// // // //         final carpenters = double.tryParse(c.carpentersPerDay) ?? 0;
// // // //         total += plywoodQ + outerQ + innerQ + days * carpenters;
// // // //       }
// // // //       for (final f in p.fittings) total += f.total;
// // // //       for (final g in p.glues) total += g.total;
// // // //       for (final n in p.nonBranded) total += n.total;
// // // //     }
// // // //     final gp = double.tryParse(_globalProfitPercent) ?? 0;
// // // //     final transport = double.tryParse(_transportCost) ?? 0;
// // // //     return total * (1 + gp / 100) + transport;
// // // //   }

// // // //   String get _grandTotalStr => _formatAmount(_grandTotal);

// // // //   String _formatAmount(double v) {
// // // //     if (v >= 100000) {
// // // //       return '₹${(v / 100000).toStringAsFixed(2)}L';
// // // //     }
// // // //     if (v >= 1000) {
// // // //       final thousands = (v / 1000).floor();
// // // //       final remainder = (v % 1000).toInt();
// // // //       return '₹$thousands,${remainder.toString().padLeft(3, '0')}';
// // // //     }
// // // //     return '₹${v.toStringAsFixed(0)}';
// // // //   }

// // // //   // ── API 300: Update main quote name/type ───────────────────────────────────
// // // //   Future<void> _updateMainQuote() async {
// // // //     try {
// // // //       await widget.api.updateMainQuote(
// // // //         id: widget.quoteId,
// // // //         projectId: widget.projectId,
// // // //         mainQuoteName: _mainQuoteName,
// // // //         quoteCategory: _quoteCategory,
// // // //         quoteType: _quoteType,
// // // //       );
// // // //     } catch (e) {
// // // //       _showSnack('Failed to update quote name: $e', color: Colors.red);
// // // //     }
// // // //   }

// // // //   // ── API 301: Save full quote (Basic type) ──────────────────────────────────
// // // //   Future<void> _saveBasicQuote() async {
// // // //     setState(() => _saving = true);
// // // //     try {
// // // //       // Also update main quote metadata (API 300)
// // // //       await _updateMainQuote();

// // // //       // Build furnitures payload
// // // //       final furnituresPayload = _furnitures.map((p) => p.toJson()).toList();

// // // //       // Build commonMaterials payload
// // // //       final commonPayload = _commonMaterials.map((c) => c.toJson()).toList();

// // // //       await widget.api.editQuote(
// // // //         organizationId: widget.organizationId,
// // // //         projectId: widget.projectId,
// // // //         id: widget.quoteId,
// // // //         furnitures: furnituresPayload,
// // // //         commonMaterials: commonPayload,
// // // //         grandTotal: _grandTotal,
// // // //         globalProfitPercent: double.tryParse(_globalProfitPercent) ?? 0,
// // // //         notes: _notes.isEmpty ? null : _notes,
// // // //       );
// // // //       setState(() => _allChangesSaved = true);
// // // //       _showSnack('Quote saved!', color: Colors.green);
// // // //     } catch (e) {
// // // //       _showSnack('Save failed: $e', color: Colors.red);
// // // //     } finally {
// // // //       if (mounted) setState(() => _saving = false);
// // // //     }
// // // //   }

// // // //   // ── API 306: Save sqft-rate quote ─────────────────────────────────────────
// // // //   Future<void> _saveSqftQuote() async {
// // // //     setState(() => _saving = true);
// // // //     try {
// // // //       await _updateMainQuote(); // API 300 first

// // // //       final sqftPayload = _works.map((w) => w.toJson()).toList();

// // // //       await widget.api.updateSqftRateQuote(
// // // //         id: widget.quoteId,
// // // //         sqftRateWork: sqftPayload,
// // // //         grandTotal: _grandTotal,
// // // //         globalProfitPercent: double.tryParse(_globalProfitPercent) ?? 0,
// // // //         notes: _notes.isEmpty ? null : _notes,
// // // //       );
// // // //       setState(() => _allChangesSaved = true);
// // // //       _showSnack('Quote saved!', color: Colors.green);
// // // //     } catch (e) {
// // // //       _showSnack('Save failed: $e', color: Colors.red);
// // // //     } finally {
// // // //       if (mounted) setState(() => _saving = false);
// // // //     }
// // // //   }

// // // //   Future<void> _onSave() async {
// // // //     if (_quoteType == 'Sqft Rate') {
// // // //       await _saveSqftQuote();
// // // //     } else {
// // // //       await _saveBasicQuote();
// // // //     }
// // // //   }

// // // //   void _showSnack(String msg, {required Color color}) {
// // // //     if (!mounted) return;
// // // //     ScaffoldMessenger.of(
// // // //       context,
// // // //     ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: color));
// // // //   }

// // // //   // ── Add product dialog ─────────────────────────────────────────────────────
// // // //   void _openAddProductDialog() {
// // // //     showDialog(
// // // //       context: context,
// // // //       builder: (_) => _AddProductDialog(
// // // //         onAdd: (name, type) {
// // // //           setState(() {
// // // //             _furnitures.add(IQProduct(name: name, workType: type));
// // // //             _allChangesSaved = false;
// // // //           });
// // // //         },
// // // //       ),
// // // //     );
// // // //   }

// // // //   // ── Build ──────────────────────────────────────────────────────────────────
// // // //   @override
// // // //   Widget build(BuildContext context) {
// // // //     if (_loading) {
// // // //       return const Scaffold(
// // // //         backgroundColor: AppColors.bgMain,
// // // //         body: Center(
// // // //           child: CircularProgressIndicator(color: AppColors.accentBlue),
// // // //         ),
// // // //       );
// // // //     }
// // // //     if (_loadError != null) {
// // // //       return Scaffold(
// // // //         backgroundColor: AppColors.bgMain,
// // // //         body: Center(
// // // //           child: Column(
// // // //             mainAxisSize: MainAxisSize.min,
// // // //             children: [
// // // //               const Icon(Icons.error_outline, color: Colors.red, size: 48),
// // // //               const SizedBox(height: 12),
// // // //               Text(
// // // //                 _loadError!,
// // // //                 style: const TextStyle(color: AppColors.textSecond),
// // // //               ),
// // // //               const SizedBox(height: 16),
// // // //               ElevatedButton(
// // // //                 style: ElevatedButton.styleFrom(
// // // //                   backgroundColor: AppColors.accentBlue,
// // // //                 ),
// // // //                 onPressed: _loadQuote,
// // // //                 child: const Text(
// // // //                   'Retry',
// // // //                   style: TextStyle(color: Colors.white),
// // // //                 ),
// // // //               ),
// // // //             ],
// // // //           ),
// // // //         ),
// // // //       );
// // // //     }

// // // //     return Scaffold(
// // // //       backgroundColor: AppColors.bgMain,
// // // //       body: Column(
// // // //         children: [
// // // //           _buildTopBar(),
// // // //           Expanded(
// // // //             child: SingleChildScrollView(
// // // //               padding: const EdgeInsets.all(16),
// // // //               child: Column(
// // // //                 crossAxisAlignment: CrossAxisAlignment.stretch,
// // // //                 children: [
// // // //                   // ── Furniture/Product sections (modular) ─────────────────
// // // //                   ..._furnitures.asMap().entries.map(
// // // //                     (e) => _ProductCard(
// // // //                       product: e.value,
// // // //                       index: e.key,
// // // //                       formatAmount: _formatAmount,
// // // //                       onChanged: _markUnsaved,
// // // //                       onDuplicate: () => setState(() {
// // // //                         _furnitures.insert(
// // // //                           e.key + 1,
// // // //                           IQProduct(
// // // //                             name: 'Copy of ${e.value.name}',
// // // //                             workType: e.value.workType,
// // // //                           ),
// // // //                         );
// // // //                         _allChangesSaved = false;
// // // //                       }),
// // // //                       onRemove: () => setState(() {
// // // //                         _furnitures.removeAt(e.key);
// // // //                         _allChangesSaved = false;
// // // //                       }),
// // // //                     ),
// // // //                   ),

// // // //                   // ── Work sections (civil/electrical/plumbing) ────────────
// // // //                   ..._works.asMap().entries.map(
// // // //                     (e) => _WorkCard(
// // // //                       work: e.value,
// // // //                       formatAmount: _formatAmount,
// // // //                       onChanged: _markUnsaved,
// // // //                       onDuplicate: () => setState(() {
// // // //                         _works.insert(
// // // //                           e.key + 1,
// // // //                           IQWork(
// // // //                             name: 'Copy of ${e.value.name}',
// // // //                             type: e.value.type,
// // // //                           ),
// // // //                         );
// // // //                         _allChangesSaved = false;
// // // //                       }),
// // // //                       onRemove: () => setState(() {
// // // //                         _works.removeAt(e.key);
// // // //                         _allChangesSaved = false;
// // // //                       }),
// // // //                     ),
// // // //                   ),

// // // //                   const SizedBox(height: 8),

// // // //                   // ── Common/General site materials ────────────────────────
// // // //                   _CommonMaterialsCard(
// // // //                     rows: _commonMaterials,
// // // //                     profitOverlay: _commonProfitOverlay,
// // // //                     formatAmount: _formatAmount,
// // // //                     onProfitChanged: (v) {
// // // //                       _commonProfitOverlay = v;
// // // //                       _markUnsaved();
// // // //                     },
// // // //                     onRowChanged: _markUnsaved,
// // // //                     onAddRow: () => setState(() {
// // // //                       _commonMaterials.add(IQCommonMaterial());
// // // //                       _allChangesSaved = false;
// // // //                     }),
// // // //                     onRemoveRow: (i) => setState(() {
// // // //                       _commonMaterials.removeAt(i);
// // // //                       _allChangesSaved = false;
// // // //                     }),
// // // //                   ),

// // // //                   const SizedBox(height: 16),

// // // //                   // ── Bottom save bar ──────────────────────────────────────
// // // //                   _BottomBar(
// // // //                     transportCost: _transportCost,
// // // //                     globalProfitMargin: _globalProfitPercent,
// // // //                     saving: _saving,
// // // //                     onTransportChanged: (v) {
// // // //                       _transportCost = v;
// // // //                       _markUnsaved();
// // // //                     },
// // // //                     onProfitChanged: (v) {
// // // //                       _globalProfitPercent = v;
// // // //                       _markUnsaved();
// // // //                     },
// // // //                     onSave: _onSave,
// // // //                   ),
// // // //                   const SizedBox(height: 32),
// // // //                 ],
// // // //               ),
// // // //             ),
// // // //           ),
// // // //         ],
// // // //       ),
// // // //     );
// // // //   }

// // // //   // ── Top bar ────────────────────────────────────────────────────────────────
// // // //   Widget _buildTopBar() {
// // // //     final detail = _detail;
// // // //     return Container(
// // // //       color: AppColors.bgSurface,
// // // //       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
// // // //       child: Row(
// // // //         children: [
// // // //           IconButton(
// // // //             icon: const Icon(
// // // //               Icons.arrow_back_rounded,
// // // //               color: AppColors.textPrimary,
// // // //               size: 20,
// // // //             ),
// // // //             onPressed: () => Navigator.pop(context),
// // // //             padding: EdgeInsets.zero,
// // // //             constraints: const BoxConstraints(),
// // // //           ),
// // // //           const SizedBox(width: 12),
// // // //           Expanded(
// // // //             child: Column(
// // // //               crossAxisAlignment: CrossAxisAlignment.start,
// // // //               children: [
// // // //                 Row(
// // // //                   children: [
// // // //                     Flexible(
// // // //                       child: Text(
// // // //                         _mainQuoteName,
// // // //                         style: const TextStyle(
// // // //                           fontSize: 18,
// // // //                           fontWeight: FontWeight.w700,
// // // //                           color: AppColors.textPrimary,
// // // //                         ),
// // // //                         overflow: TextOverflow.ellipsis,
// // // //                       ),
// // // //                     ),
// // // //                     const SizedBox(width: 6),
// // // //                     GestureDetector(
// // // //                       onTap: _openRenameDialog,
// // // //                       child: const Icon(
// // // //                         Icons.edit_outlined,
// // // //                         size: 16,
// // // //                         color: AppColors.accentBlue,
// // // //                       ),
// // // //                     ),
// // // //                   ],
// // // //                 ),
// // // //                 Text(
// // // //                   '${(detail?.projectName ?? '').toUpperCase()}   •   '
// // // //                   '${_quoteType.toUpperCase()} QUOTE   •   '
// // // //                   '${detail?.quoteNo ?? 'N/A'}',
// // // //                   style: const TextStyle(
// // // //                     fontSize: 11,
// // // //                     color: AppColors.textMuted,
// // // //                     letterSpacing: 0.3,
// // // //                   ),
// // // //                 ),
// // // //               ],
// // // //             ),
// // // //           ),
// // // //           // Saved indicator
// // // //           Row(
// // // //             children: [
// // // //               Icon(
// // // //                 _allChangesSaved
// // // //                     ? Icons.check_circle_outline
// // // //                     : Icons.sync_rounded,
// // // //                 size: 14,
// // // //                 color: _allChangesSaved ? Colors.green : AppColors.textMuted,
// // // //               ),
// // // //               const SizedBox(width: 4),
// // // //               Text(
// // // //                 _allChangesSaved ? 'ALL CHANGES SAVED' : 'UNSAVED',
// // // //                 style: TextStyle(
// // // //                   fontSize: 10,
// // // //                   color: _allChangesSaved ? Colors.green : AppColors.textMuted,
// // // //                   fontWeight: FontWeight.w600,
// // // //                   letterSpacing: 0.5,
// // // //                 ),
// // // //               ),
// // // //             ],
// // // //           ),
// // // //           const SizedBox(width: 20),
// // // //           // Single Labour Cost
// // // //           _topStat(
// // // //             label: 'Single Labour Cost',
// // // //             value: _formatAmount((detail?.singleLabourCost ?? 0).toDouble()),
// // // //           ),
// // // //           Container(width: 1, height: 40, color: const Color(0xFFE2E8F0)),
// // // //           // Grand Total
// // // //           _topStat(
// // // //             label: 'GRAND TOTAL',
// // // //             value: _grandTotalStr,
// // // //             valueColor: AppColors.accentBlue,
// // // //             valueFontSize: 20,
// // // //             bold: true,
// // // //           ),
// // // //           const SizedBox(width: 16),
// // // //           ElevatedButton.icon(
// // // //             style: ElevatedButton.styleFrom(
// // // //               backgroundColor: AppColors.accentBlue,
// // // //               foregroundColor: Colors.white,
// // // //               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
// // // //               shape: RoundedRectangleBorder(
// // // //                 borderRadius: BorderRadius.circular(8),
// // // //               ),
// // // //               elevation: 0,
// // // //             ),
// // // //             onPressed: _openAddProductDialog,
// // // //             icon: const Icon(Icons.add, size: 16),
// // // //             label: const Text(
// // // //               'Create Product',
// // // //               style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
// // // //             ),
// // // //           ),
// // // //         ],
// // // //       ),
// // // //     );
// // // //   }

// // // //   Widget _topStat({
// // // //     required String label,
// // // //     required String value,
// // // //     Color valueColor = AppColors.textPrimary,
// // // //     double valueFontSize = 14,
// // // //     bool bold = false,
// // // //   }) {
// // // //     return Padding(
// // // //       padding: const EdgeInsets.symmetric(horizontal: 14),
// // // //       child: Column(
// // // //         crossAxisAlignment: CrossAxisAlignment.start,
// // // //         children: [
// // // //           Text(
// // // //             label,
// // // //             style: const TextStyle(
// // // //               fontSize: 10,
// // // //               color: AppColors.textMuted,
// // // //               fontWeight: FontWeight.w500,
// // // //             ),
// // // //           ),
// // // //           const SizedBox(height: 2),
// // // //           Text(
// // // //             value,
// // // //             style: TextStyle(
// // // //               fontSize: valueFontSize,
// // // //               fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
// // // //               color: valueColor,
// // // //             ),
// // // //           ),
// // // //         ],
// // // //       ),
// // // //     );
// // // //   }

// // // //   // ── Rename dialog (calls API 300 on confirm) ───────────────────────────────
// // // //   void _openRenameDialog() {
// // // //     final ctrl = TextEditingController(text: _mainQuoteName);
// // // //     showDialog(
// // // //       context: context,
// // // //       builder: (_) => AlertDialog(
// // // //         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
// // // //         title: const Text(
// // // //           'Rename Quote',
// // // //           style: TextStyle(
// // // //             color: AppColors.textPrimary,
// // // //             fontWeight: FontWeight.w600,
// // // //           ),
// // // //         ),
// // // //         content: TextField(
// // // //           controller: ctrl,
// // // //           autofocus: true,
// // // //           decoration: InputDecoration(
// // // //             hintText: 'Quote name',
// // // //             border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
// // // //             focusedBorder: OutlineInputBorder(
// // // //               borderRadius: BorderRadius.circular(8),
// // // //               borderSide: const BorderSide(
// // // //                 color: AppColors.accentBlue,
// // // //                 width: 1.5,
// // // //               ),
// // // //             ),
// // // //           ),
// // // //         ),
// // // //         actions: [
// // // //           TextButton(
// // // //             onPressed: () => Navigator.pop(context),
// // // //             child: const Text(
// // // //               'Cancel',
// // // //               style: TextStyle(color: AppColors.textSecond),
// // // //             ),
// // // //           ),
// // // //           ElevatedButton(
// // // //             style: ElevatedButton.styleFrom(
// // // //               backgroundColor: AppColors.accentBlue,
// // // //             ),
// // // //             onPressed: () async {
// // // //               final newName = ctrl.text.trim();
// // // //               if (newName.isEmpty) return;
// // // //               Navigator.pop(context);
// // // //               setState(() => _mainQuoteName = newName);
// // // //               await _updateMainQuote(); // API 300
// // // //             },
// // // //             child: const Text('Save', style: TextStyle(color: Colors.white)),
// // // //           ),
// // // //         ],
// // // //       ),
// // // //     );
// // // //   }
// // // // }

// // // // // ─── Product Card ─────────────────────────────────────────────────────────────
// // // // class _ProductCard extends StatefulWidget {
// // // //   final IQProduct product;
// // // //   final int index;
// // // //   final String Function(double) formatAmount;
// // // //   final VoidCallback onChanged, onDuplicate, onRemove;

// // // //   const _ProductCard({
// // // //     required this.product,
// // // //     required this.index,
// // // //     required this.formatAmount,
// // // //     required this.onChanged,
// // // //     required this.onDuplicate,
// // // //     required this.onRemove,
// // // //   });

// // // //   @override
// // // //   State<_ProductCard> createState() => _ProductCardState();
// // // // }

// // // // class _ProductCardState extends State<_ProductCard> {
// // // //   void _rebuild() {
// // // //     setState(() {});
// // // //     widget.onChanged();
// // // //   }

// // // //   double get _coreMaterialsTotal {
// // // //     double t = 0;
// // // //     for (final c in widget.product.coreMaterials) {
// // // //       t +=
// // // //           (double.tryParse(c.plywoodQty) ?? 0) +
// // // //           (double.tryParse(c.outerQty) ?? 0) +
// // // //           (double.tryParse(c.innerQty) ?? 0);
// // // //     }
// // // //     return t;
// // // //   }

// // // //   double get _fittingsTotal =>
// // // //       widget.product.fittings.fold(0.0, (s, r) => s + r.total);
// // // //   double get _gluesTotal =>
// // // //       widget.product.glues.fold(0.0, (s, r) => s + r.total);
// // // //   double get _nonBrandedTotal =>
// // // //       widget.product.nonBranded.fold(0.0, (s, r) => s + r.total);

// // // //   @override
// // // //   Widget build(BuildContext context) {
// // // //     final p = widget.product;
// // // //     return Container(
// // // //       margin: const EdgeInsets.only(bottom: 16),
// // // //       decoration: BoxDecoration(
// // // //         color: AppColors.bgSurface,
// // // //         borderRadius: BorderRadius.circular(12),
// // // //         border: Border.all(color: const Color(0xFFE8EEFF)),
// // // //         boxShadow: [
// // // //           BoxShadow(
// // // //             color: Colors.black.withOpacity(0.03),
// // // //             blurRadius: 6,
// // // //             offset: const Offset(0, 2),
// // // //           ),
// // // //         ],
// // // //       ),
// // // //       child: Padding(
// // // //         padding: const EdgeInsets.all(16),
// // // //         child: Column(
// // // //           crossAxisAlignment: CrossAxisAlignment.start,
// // // //           children: [
// // // //             // Header
// // // //             Row(
// // // //               children: [
// // // //                 const Text(
// // // //                   'PRODUCT NAME: ',
// // // //                   style: TextStyle(
// // // //                     fontSize: 11,
// // // //                     color: AppColors.textMuted,
// // // //                     fontWeight: FontWeight.w600,
// // // //                     letterSpacing: 0.5,
// // // //                   ),
// // // //                 ),
// // // //                 Expanded(
// // // //                   child: Text(
// // // //                     p.name,
// // // //                     style: const TextStyle(
// // // //                       fontSize: 18,
// // // //                       fontWeight: FontWeight.w700,
// // // //                       color: AppColors.textPrimary,
// // // //                     ),
// // // //                   ),
// // // //                 ),
// // // //                 _blueBtn('Duplicate Product', onTap: widget.onDuplicate),
// // // //                 const SizedBox(width: 8),
// // // //                 _redBtn('Remove Product', onTap: widget.onRemove),
// // // //               ],
// // // //             ),
// // // //             const SizedBox(height: 14),
// // // //             // Dimensions
// // // //             Row(
// // // //               children: [
// // // //                 const Text(
// // // //                   'DIMENSIONS (FT)',
// // // //                   style: TextStyle(
// // // //                     fontSize: 10,
// // // //                     color: AppColors.textMuted,
// // // //                     fontWeight: FontWeight.w600,
// // // //                     letterSpacing: 0.5,
// // // //                   ),
// // // //                 ),
// // // //                 const SizedBox(width: 16),
// // // //                 _dimField('H', p.heightFt, (v) => p.heightFt = v),
// // // //                 const SizedBox(width: 8),
// // // //                 _dimField('W', p.widthFt, (v) => p.widthFt = v),
// // // //                 const SizedBox(width: 8),
// // // //                 _dimField('D', p.depthFt, (v) => p.depthFt = v),
// // // //               ],
// // // //             ),
// // // //             const SizedBox(height: 20),

// // // //             // ── Core Materials ─────────────────────────────────────────────
// // // //             _sectionTitle(
// // // //               'Core Materials',
// // // //               widget.formatAmount(_coreMaterialsTotal),
// // // //             ),
// // // //             const SizedBox(height: 8),
// // // //             _CoreMaterialTable(rows: p.coreMaterials, onChanged: _rebuild),
// // // //             _addBtn(
// // // //               '+ Add Core Material',
// // // //               onTap: () => setState(() {
// // // //                 p.coreMaterials.add(IQCoreMaterial());
// // // //                 widget.onChanged();
// // // //               }),
// // // //             ),
// // // //             const SizedBox(height: 16),

// // // //             // ── Fittings ──────────────────────────────────────────────────
// // // //             _sectionTitle('Fittings', widget.formatAmount(_fittingsTotal)),
// // // //             const SizedBox(height: 8),
// // // //             _GenericItemTable(
// // // //               headers: const [
// // // //                 'ITEM NAME',
// // // //                 'DESCRIPTION',
// // // //                 'BRAND',
// // // //                 'QUANTITY',
// // // //                 'COST',
// // // //                 'PROFIT %',
// // // //                 'TOTAL',
// // // //                 'ACTIONS',
// // // //               ],
// // // //               rows: p.fittings,
// // // //               showBrand: true,
// // // //               onRemove: (i) => setState(() {
// // // //                 p.fittings.removeAt(i);
// // // //                 widget.onChanged();
// // // //               }),
// // // //               onChanged: _rebuild,
// // // //             ),
// // // //             _addBtn(
// // // //               '+ Add Fittings Item',
// // // //               onTap: () => setState(() {
// // // //                 p.fittings.add(IQItemRow());
// // // //                 widget.onChanged();
// // // //               }),
// // // //             ),
// // // //             const SizedBox(height: 16),

// // // //             // ── Glues ─────────────────────────────────────────────────────
// // // //             _sectionTitle('Glues', widget.formatAmount(_gluesTotal)),
// // // //             const SizedBox(height: 8),
// // // //             _GenericItemTable(
// // // //               headers: const [
// // // //                 'ITEM NAME',
// // // //                 'DESCRIPTION',
// // // //                 'QUANTITY',
// // // //                 'COST',
// // // //                 'PROFIT %',
// // // //                 'TOTAL',
// // // //                 'ACTIONS',
// // // //               ],
// // // //               rows: p.glues,
// // // //               showBrand: false,
// // // //               onRemove: (i) => setState(() {
// // // //                 p.glues.removeAt(i);
// // // //                 widget.onChanged();
// // // //               }),
// // // //               onChanged: _rebuild,
// // // //             ),
// // // //             _addBtn(
// // // //               '+ Add Glues Item',
// // // //               onTap: () => setState(() {
// // // //                 p.glues.add(IQItemRow());
// // // //                 widget.onChanged();
// // // //               }),
// // // //             ),
// // // //             const SizedBox(height: 16),

// // // //             // ── Non-Branded Materials ─────────────────────────────────────
// // // //             _sectionTitle(
// // // //               'Non-Branded Materials',
// // // //               widget.formatAmount(_nonBrandedTotal),
// // // //             ),
// // // //             const SizedBox(height: 8),
// // // //             _GenericItemTable(
// // // //               headers: const [
// // // //                 'ITEM NAME',
// // // //                 'DESCRIPTION',
// // // //                 'BRAND',
// // // //                 'QUANTITY',
// // // //                 'COST',
// // // //                 'PROFIT %',
// // // //                 'TOTAL',
// // // //                 'ACTIONS',
// // // //               ],
// // // //               rows: p.nonBranded,
// // // //               showBrand: true,
// // // //               onRemove: (i) => setState(() {
// // // //                 p.nonBranded.removeAt(i);
// // // //                 widget.onChanged();
// // // //               }),
// // // //               onChanged: _rebuild,
// // // //             ),
// // // //             _addBtn(
// // // //               '+ Add Non-Branded Materials Item',
// // // //               onTap: () => setState(() {
// // // //                 p.nonBranded.add(IQItemRow());
// // // //                 widget.onChanged();
// // // //               }),
// // // //             ),
// // // //             const SizedBox(height: 16),

// // // //             // Footer: Fabrication cost + profit overlay + product total
// // // //             Row(
// // // //               mainAxisAlignment: MainAxisAlignment.end,
// // // //               children: [
// // // //                 _overlayBox(
// // // //                   label: 'FABRICATION COST ₹',
// // // //                   value: p.fabricationCost,
// // // //                   accentColor: const Color(0xFFFF8C42),
// // // //                   onChanged: (v) {
// // // //                     p.fabricationCost = v;
// // // //                     widget.onChanged();
// // // //                   },
// // // //                 ),
// // // //                 const SizedBox(width: 12),
// // // //                 _overlayBox(
// // // //                   label: 'PRODUCT PROFIT OVERLAY',
// // // //                   value: p.productProfitOverlay,
// // // //                   suffix: '%',
// // // //                   onChanged: (v) {
// // // //                     p.productProfitOverlay = v;
// // // //                     widget.onChanged();
// // // //                   },
// // // //                 ),
// // // //                 const SizedBox(width: 16),
// // // //                 const Text(
// // // //                   'Product Total: ',
// // // //                   style: TextStyle(
// // // //                     fontSize: 14,
// // // //                     color: AppColors.textSecond,
// // // //                     fontWeight: FontWeight.w600,
// // // //                   ),
// // // //                 ),
// // // //                 Text(
// // // //                   widget.formatAmount(
// // // //                     _fittingsTotal + _gluesTotal + _nonBrandedTotal,
// // // //                   ),
// // // //                   style: const TextStyle(
// // // //                     fontSize: 14,
// // // //                     color: Colors.green,
// // // //                     fontWeight: FontWeight.w700,
// // // //                   ),
// // // //                 ),
// // // //               ],
// // // //             ),
// // // //           ],
// // // //         ),
// // // //       ),
// // // //     );
// // // //   }

// // // //   Widget _dimField(String label, String val, ValueChanged<String> onChange) {
// // // //     return Row(
// // // //       children: [
// // // //         Container(
// // // //           padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
// // // //           decoration: const BoxDecoration(
// // // //             color: AppColors.bgItem,
// // // //             borderRadius: BorderRadius.only(
// // // //               topLeft: Radius.circular(6),
// // // //               bottomLeft: Radius.circular(6),
// // // //             ),
// // // //           ),
// // // //           child: Text(
// // // //             label,
// // // //             style: const TextStyle(
// // // //               fontSize: 11,
// // // //               fontWeight: FontWeight.w600,
// // // //               color: AppColors.accentBlue,
// // // //             ),
// // // //           ),
// // // //         ),
// // // //         SizedBox(
// // // //           width: 56,
// // // //           child: TextField(
// // // //             controller: TextEditingController(text: val),
// // // //             onChanged: (v) {
// // // //               onChange(v);
// // // //               widget.onChanged();
// // // //             },
// // // //             textAlign: TextAlign.center,
// // // //             keyboardType: TextInputType.number,
// // // //             inputFormatters: [
// // // //               FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
// // // //             ],
// // // //             style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
// // // //             decoration: InputDecoration(
// // // //               contentPadding: const EdgeInsets.symmetric(
// // // //                 horizontal: 6,
// // // //                 vertical: 6,
// // // //               ),
// // // //               border: _cellBorder(),
// // // //               enabledBorder: _cellBorder(),
// // // //               focusedBorder: _cellBorder(focused: true),
// // // //               isDense: true,
// // // //             ),
// // // //           ),
// // // //         ),
// // // //       ],
// // // //     );
// // // //   }

// // // //   Widget _sectionTitle(String title, String total) => Text(
// // // //     '$title - Total: $total',
// // // //     style: const TextStyle(
// // // //       fontSize: 13,
// // // //       fontWeight: FontWeight.w600,
// // // //       color: AppColors.textPrimary,
// // // //     ),
// // // //   );

// // // //   Widget _addBtn(String label, {required VoidCallback onTap}) => Align(
// // // //     alignment: Alignment.centerRight,
// // // //     child: OutlinedButton(
// // // //       style: OutlinedButton.styleFrom(
// // // //         foregroundColor: AppColors.accentBlue,
// // // //         side: const BorderSide(color: AppColors.accentBlue),
// // // //         padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
// // // //         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
// // // //         textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
// // // //       ),
// // // //       onPressed: onTap,
// // // //       child: Text(label),
// // // //     ),
// // // //   );

// // // //   Widget _overlayBox({
// // // //     required String label,
// // // //     required String value,
// // // //     Color accentColor = AppColors.textMuted,
// // // //     String? suffix,
// // // //     required ValueChanged<String> onChanged,
// // // //   }) {
// // // //     return Container(
// // // //       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
// // // //       decoration: BoxDecoration(
// // // //         border: Border.all(color: accentColor),
// // // //         borderRadius: BorderRadius.circular(6),
// // // //       ),
// // // //       child: Row(
// // // //         mainAxisSize: MainAxisSize.min,
// // // //         children: [
// // // //           Text(
// // // //             label,
// // // //             style: TextStyle(
// // // //               fontSize: 10,
// // // //               color: accentColor,
// // // //               fontWeight: FontWeight.w600,
// // // //               letterSpacing: 0.3,
// // // //             ),
// // // //           ),
// // // //           const SizedBox(width: 6),
// // // //           SizedBox(
// // // //             width: 40,
// // // //             child: TextField(
// // // //               controller: TextEditingController(text: value),
// // // //               onChanged: onChanged,
// // // //               textAlign: TextAlign.center,
// // // //               keyboardType: TextInputType.number,
// // // //               style: const TextStyle(
// // // //                 fontSize: 13,
// // // //                 color: AppColors.textPrimary,
// // // //               ),
// // // //               decoration: const InputDecoration(
// // // //                 isDense: true,
// // // //                 contentPadding: EdgeInsets.zero,
// // // //                 border: InputBorder.none,
// // // //               ),
// // // //             ),
// // // //           ),
// // // //           if (suffix != null)
// // // //             Text(
// // // //               suffix,
// // // //               style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
// // // //             ),
// // // //         ],
// // // //       ),
// // // //     );
// // // //   }

// // // //   OutlineInputBorder _cellBorder({bool focused = false}) => OutlineInputBorder(
// // // //     borderRadius: const BorderRadius.only(
// // // //       topRight: Radius.circular(6),
// // // //       bottomRight: Radius.circular(6),
// // // //     ),
// // // //     borderSide: BorderSide(
// // // //       color: focused ? AppColors.accentBlue : const Color(0xFFE2E8F0),
// // // //       width: focused ? 1.5 : 1,
// // // //     ),
// // // //   );
// // // // }

// // // // // ─── Core Material Table ──────────────────────────────────────────────────────
// // // // class _CoreMaterialTable extends StatelessWidget {
// // // //   final List<IQCoreMaterial> rows;
// // // //   final VoidCallback onChanged;
// // // //   const _CoreMaterialTable({required this.rows, required this.onChanged});

// // // //   @override
// // // //   Widget build(BuildContext context) {
// // // //     if (rows.isEmpty) return const SizedBox.shrink();
// // // //     return SingleChildScrollView(
// // // //       scrollDirection: Axis.horizontal,
// // // //       child: DataTable(
// // // //         headingRowColor: WidgetStateProperty.all(AppColors.bgItem),
// // // //         dataRowMinHeight: 44,
// // // //         dataRowMaxHeight: 56,
// // // //         columnSpacing: 10,
// // // //         headingTextStyle: const TextStyle(
// // // //           fontSize: 10,
// // // //           fontWeight: FontWeight.w600,
// // // //           color: AppColors.textSecond,
// // // //           letterSpacing: 0.3,
// // // //         ),
// // // //         columns: const [
// // // //           DataColumn(label: Text('IMAGE')),
// // // //           DataColumn(label: Text('ITEM\nNAME')),
// // // //           DataColumn(label: Text('PLY\nTHK')),
// // // //           DataColumn(label: Text('PLY\nQTY')),
// // // //           DataColumn(label: Text('OUT\nTHK')),
// // // //           DataColumn(label: Text('OUT\nQTY')),
// // // //           DataColumn(label: Text('INN\nTHK')),
// // // //           DataColumn(label: Text('INN\nQTY')),
// // // //           DataColumn(label: Text('CARP\n/DAY')),
// // // //           DataColumn(label: Text('DAYS')),
// // // //           DataColumn(label: Text('PROFIT%\nMAT')),
// // // //           DataColumn(label: Text('PROFIT%\nLAB')),
// // // //           DataColumn(label: Text('REMARKS')),
// // // //           DataColumn(label: Text('TOTAL')),
// // // //           DataColumn(label: Text('ACTIONS')),
// // // //         ],
// // // //         rows: rows.asMap().entries.map((e) {
// // // //           final r = e.value;
// // // //           return DataRow(
// // // //             cells: [
// // // //               // Image
// // // //               DataCell(
// // // //                 Container(
// // // //                   width: 80,
// // // //                   height: 32,
// // // //                   decoration: BoxDecoration(
// // // //                     border: Border.all(color: const Color(0xFFE2E8F0)),
// // // //                     borderRadius: BorderRadius.circular(4),
// // // //                   ),
// // // //                   child: r.imageUrl.isEmpty
// // // //                       ? const Center(
// // // //                           child: Text(
// // // //                             'Choose file',
// // // //                             style: TextStyle(
// // // //                               fontSize: 9,
// // // //                               color: AppColors.textMuted,
// // // //                             ),
// // // //                           ),
// // // //                         )
// // // //                       : Image.network(r.imageUrl, fit: BoxFit.cover),
// // // //                 ),
// // // //               ),
// // // //               DataCell(
// // // //                 _cellEdit(
// // // //                   r.itemName,
// // // //                   'item name',
// // // //                   (v) => r.itemName = v,
// // // //                   onChanged,
// // // //                 ),
// // // //               ),
// // // //               DataCell(
// // // //                 _cellEdit(
// // // //                   r.plywoodThk,
// // // //                   'THK',
// // // //                   (v) => r.plywoodThk = v,
// // // //                   onChanged,
// // // //                   numeric: true,
// // // //                 ),
// // // //               ),
// // // //               DataCell(
// // // //                 _cellEdit(
// // // //                   r.plywoodQty,
// // // //                   'QTY',
// // // //                   (v) => r.plywoodQty = v,
// // // //                   onChanged,
// // // //                   numeric: true,
// // // //                 ),
// // // //               ),
// // // //               DataCell(
// // // //                 _cellEdit(
// // // //                   r.outerThk,
// // // //                   'THK',
// // // //                   (v) => r.outerThk = v,
// // // //                   onChanged,
// // // //                   numeric: true,
// // // //                 ),
// // // //               ),
// // // //               DataCell(
// // // //                 _cellEdit(
// // // //                   r.outerQty,
// // // //                   'QTY',
// // // //                   (v) => r.outerQty = v,
// // // //                   onChanged,
// // // //                   numeric: true,
// // // //                 ),
// // // //               ),
// // // //               DataCell(
// // // //                 _cellEdit(
// // // //                   r.innerThk,
// // // //                   'THK',
// // // //                   (v) => r.innerThk = v,
// // // //                   onChanged,
// // // //                   numeric: true,
// // // //                 ),
// // // //               ),
// // // //               DataCell(
// // // //                 _cellEdit(
// // // //                   r.innerQty,
// // // //                   'QTY',
// // // //                   (v) => r.innerQty = v,
// // // //                   onChanged,
// // // //                   numeric: true,
// // // //                 ),
// // // //               ),
// // // //               DataCell(
// // // //                 _cellEdit(
// // // //                   r.carpentersPerDay,
// // // //                   '0',
// // // //                   (v) => r.carpentersPerDay = v,
// // // //                   onChanged,
// // // //                   numeric: true,
// // // //                 ),
// // // //               ),
// // // //               DataCell(
// // // //                 _cellEdit(
// // // //                   r.noDays,
// // // //                   '0',
// // // //                   (v) => r.noDays = v,
// // // //                   onChanged,
// // // //                   numeric: true,
// // // //                 ),
// // // //               ),
// // // //               DataCell(
// // // //                 _cellEdit(
// // // //                   r.profitMaterial,
// // // //                   '0',
// // // //                   (v) => r.profitMaterial = v,
// // // //                   onChanged,
// // // //                   numeric: true,
// // // //                 ),
// // // //               ),
// // // //               DataCell(
// // // //                 _cellEdit(
// // // //                   r.profitLabour,
// // // //                   '0',
// // // //                   (v) => r.profitLabour = v,
// // // //                   onChanged,
// // // //                   numeric: true,
// // // //                 ),
// // // //               ),
// // // //               DataCell(
// // // //                 _cellEdit(
// // // //                   r.remarks,
// // // //                   'remarks',
// // // //                   (v) => r.remarks = v,
// // // //                   onChanged,
// // // //                 ),
// // // //               ),
// // // //               const DataCell(
// // // //                 Text(
// // // //                   '₹0',
// // // //                   style: TextStyle(fontSize: 12, color: AppColors.textPrimary),
// // // //                 ),
// // // //               ),
// // // //               DataCell(
// // // //                 GestureDetector(
// // // //                   onTap: () {
// // // //                     rows.removeAt(e.key);
// // // //                     onChanged();
// // // //                   },
// // // //                   child: Container(
// // // //                     padding: const EdgeInsets.symmetric(
// // // //                       horizontal: 10,
// // // //                       vertical: 5,
// // // //                     ),
// // // //                     decoration: BoxDecoration(
// // // //                       color: Colors.red,
// // // //                       borderRadius: BorderRadius.circular(5),
// // // //                     ),
// // // //                     child: const Text(
// // // //                       'Remove',
// // // //                       style: TextStyle(
// // // //                         color: Colors.white,
// // // //                         fontSize: 11,
// // // //                         fontWeight: FontWeight.w500,
// // // //                       ),
// // // //                     ),
// // // //                   ),
// // // //                 ),
// // // //               ),
// // // //             ],
// // // //           );
// // // //         }).toList(),
// // // //       ),
// // // //     );
// // // //   }

// // // //   Widget _cellEdit(
// // // //     String value,
// // // //     String hint,
// // // //     ValueChanged<String> onChange,
// // // //     VoidCallback rebuild, {
// // // //     bool numeric = false,
// // // //   }) {
// // // //     return SizedBox(
// // // //       width: 72,
// // // //       child: TextField(
// // // //         controller: TextEditingController(text: value),
// // // //         onChanged: (v) {
// // // //           onChange(v);
// // // //           rebuild();
// // // //         },
// // // //         textAlign: TextAlign.center,
// // // //         keyboardType: numeric ? TextInputType.number : TextInputType.text,
// // // //         inputFormatters: numeric
// // // //             ? [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))]
// // // //             : null,
// // // //         style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
// // // //         decoration: InputDecoration(
// // // //           hintText: hint,
// // // //           hintStyle: const TextStyle(fontSize: 10, color: AppColors.textMuted),
// // // //           contentPadding: const EdgeInsets.symmetric(
// // // //             horizontal: 6,
// // // //             vertical: 6,
// // // //           ),
// // // //           border: OutlineInputBorder(
// // // //             borderRadius: BorderRadius.circular(4),
// // // //             borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
// // // //           ),
// // // //           enabledBorder: OutlineInputBorder(
// // // //             borderRadius: BorderRadius.circular(4),
// // // //             borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
// // // //           ),
// // // //           focusedBorder: OutlineInputBorder(
// // // //             borderRadius: BorderRadius.circular(4),
// // // //             borderSide: const BorderSide(color: AppColors.accentBlue),
// // // //           ),
// // // //           isDense: true,
// // // //         ),
// // // //       ),
// // // //     );
// // // //   }
// // // // }

// // // // // ─── Generic Item Table (Fittings / Glues / Non-Branded) ─────────────────────
// // // // class _GenericItemTable extends StatelessWidget {
// // // //   final List<String> headers;
// // // //   final List<IQItemRow> rows;
// // // //   final bool showBrand;
// // // //   final void Function(int) onRemove;
// // // //   final VoidCallback onChanged;

// // // //   const _GenericItemTable({
// // // //     required this.headers,
// // // //     required this.rows,
// // // //     required this.showBrand,
// // // //     required this.onRemove,
// // // //     required this.onChanged,
// // // //   });

// // // //   @override
// // // //   Widget build(BuildContext context) {
// // // //     if (rows.isEmpty) {
// // // //       return Container(
// // // //         height: 36,
// // // //         decoration: BoxDecoration(
// // // //           color: AppColors.bgCard,
// // // //           borderRadius: BorderRadius.circular(6),
// // // //         ),
// // // //       );
// // // //     }
// // // //     return SingleChildScrollView(
// // // //       scrollDirection: Axis.horizontal,
// // // //       child: DataTable(
// // // //         headingRowColor: WidgetStateProperty.all(AppColors.bgItem),
// // // //         dataRowMinHeight: 44,
// // // //         dataRowMaxHeight: 56,
// // // //         columnSpacing: 12,
// // // //         headingTextStyle: const TextStyle(
// // // //           fontSize: 10,
// // // //           fontWeight: FontWeight.w600,
// // // //           color: AppColors.textSecond,
// // // //         ),
// // // //         columns: headers.map((h) => DataColumn(label: Text(h))).toList(),
// // // //         rows: rows.asMap().entries.map((e) {
// // // //           final r = e.value;
// // // //           final cells = <DataCell>[
// // // //             DataCell(_edit(r.itemName, 'name', (v) => r.itemName = v)),
// // // //             DataCell(_edit(r.description, 'details', (v) => r.description = v)),
// // // //             if (showBrand)
// // // //               DataCell(_edit(r.brand, 'brand', (v) => r.brand = v)),
// // // //             DataCell(
// // // //               _edit(r.quantity, '0', (v) => r.quantity = v, numeric: true),
// // // //             ),
// // // //             DataCell(_edit(r.cost, '0', (v) => r.cost = v, numeric: true)),
// // // //             DataCell(
// // // //               _edit(
// // // //                 r.profitPercent,
// // // //                 '0',
// // // //                 (v) => r.profitPercent = v,
// // // //                 numeric: true,
// // // //               ),
// // // //             ),
// // // //             DataCell(
// // // //               Text(
// // // //                 r.total > 0 ? '₹${r.total.toStringAsFixed(0)}' : '₹0',
// // // //                 style: const TextStyle(
// // // //                   fontSize: 12,
// // // //                   color: AppColors.textPrimary,
// // // //                 ),
// // // //               ),
// // // //             ),
// // // //             DataCell(
// // // //               GestureDetector(
// // // //                 onTap: () => onRemove(e.key),
// // // //                 child: Container(
// // // //                   padding: const EdgeInsets.symmetric(
// // // //                     horizontal: 10,
// // // //                     vertical: 5,
// // // //                   ),
// // // //                   decoration: BoxDecoration(
// // // //                     color: Colors.red,
// // // //                     borderRadius: BorderRadius.circular(5),
// // // //                   ),
// // // //                   child: const Text(
// // // //                     'Remove',
// // // //                     style: TextStyle(
// // // //                       color: Colors.white,
// // // //                       fontSize: 11,
// // // //                       fontWeight: FontWeight.w500,
// // // //                     ),
// // // //                   ),
// // // //                 ),
// // // //               ),
// // // //             ),
// // // //           ];
// // // //           return DataRow(cells: cells);
// // // //         }).toList(),
// // // //       ),
// // // //     );
// // // //   }

// // // //   Widget _edit(
// // // //     String value,
// // // //     String hint,
// // // //     ValueChanged<String> onChange, {
// // // //     bool numeric = false,
// // // //   }) {
// // // //     return SizedBox(
// // // //       width: 90,
// // // //       child: TextField(
// // // //         controller: TextEditingController(text: value),
// // // //         onChanged: (v) {
// // // //           onChange(v);
// // // //           onChanged();
// // // //         },
// // // //         textAlign: TextAlign.center,
// // // //         keyboardType: numeric ? TextInputType.number : TextInputType.text,
// // // //         inputFormatters: numeric
// // // //             ? [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))]
// // // //             : null,
// // // //         style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
// // // //         decoration: InputDecoration(
// // // //           hintText: hint,
// // // //           hintStyle: const TextStyle(fontSize: 10, color: AppColors.textMuted),
// // // //           contentPadding: const EdgeInsets.symmetric(
// // // //             horizontal: 6,
// // // //             vertical: 6,
// // // //           ),
// // // //           border: OutlineInputBorder(
// // // //             borderRadius: BorderRadius.circular(4),
// // // //             borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
// // // //           ),
// // // //           enabledBorder: OutlineInputBorder(
// // // //             borderRadius: BorderRadius.circular(4),
// // // //             borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
// // // //           ),
// // // //           focusedBorder: OutlineInputBorder(
// // // //             borderRadius: BorderRadius.circular(4),
// // // //             borderSide: const BorderSide(color: AppColors.accentBlue),
// // // //           ),
// // // //           isDense: true,
// // // //         ),
// // // //       ),
// // // //     );
// // // //   }
// // // // }

// // // // // ─── Work Card (Civil / Electrical / Plumbing) ────────────────────────────────
// // // // class _WorkCard extends StatefulWidget {
// // // //   final IQWork work;
// // // //   final String Function(double) formatAmount;
// // // //   final VoidCallback onChanged, onDuplicate, onRemove;

// // // //   const _WorkCard({
// // // //     required this.work,
// // // //     required this.formatAmount,
// // // //     required this.onChanged,
// // // //     required this.onDuplicate,
// // // //     required this.onRemove,
// // // //   });

// // // //   @override
// // // //   State<_WorkCard> createState() => _WorkCardState();
// // // // }

// // // // class _WorkCardState extends State<_WorkCard> {
// // // //   String _typeLabel(IQWorkType t) {
// // // //     switch (t) {
// // // //       case IQWorkType.civil:
// // // //         return 'CIVIL WORKS';
// // // //       case IQWorkType.electrical:
// // // //         return 'ELECTRICAL WORKS';
// // // //       case IQWorkType.plumbing:
// // // //         return 'PLUMBING WORKS';
// // // //       default:
// // // //         return 'WORKS';
// // // //     }
// // // //   }

// // // //   @override
// // // //   Widget build(BuildContext context) {
// // // //     final w = widget.work;
// // // //     return Container(
// // // //       margin: const EdgeInsets.only(bottom: 12),
// // // //       decoration: BoxDecoration(
// // // //         color: AppColors.bgSurface,
// // // //         borderRadius: BorderRadius.circular(12),
// // // //         border: Border.all(color: const Color(0xFFE8EEFF)),
// // // //         boxShadow: [
// // // //           BoxShadow(
// // // //             color: Colors.black.withOpacity(0.03),
// // // //             blurRadius: 6,
// // // //             offset: const Offset(0, 2),
// // // //           ),
// // // //         ],
// // // //       ),
// // // //       child: Padding(
// // // //         padding: const EdgeInsets.all(16),
// // // //         child: Column(
// // // //           crossAxisAlignment: CrossAxisAlignment.start,
// // // //           children: [
// // // //             // Header
// // // //             Row(
// // // //               children: [
// // // //                 const Text(
// // // //                   'WORK NAME: ',
// // // //                   style: TextStyle(
// // // //                     fontSize: 11,
// // // //                     color: AppColors.textMuted,
// // // //                     fontWeight: FontWeight.w600,
// // // //                     letterSpacing: 0.5,
// // // //                   ),
// // // //                 ),
// // // //                 Expanded(
// // // //                   child: Text(
// // // //                     w.name,
// // // //                     style: const TextStyle(
// // // //                       fontSize: 16,
// // // //                       fontWeight: FontWeight.w700,
// // // //                       color: AppColors.textPrimary,
// // // //                     ),
// // // //                   ),
// // // //                 ),
// // // //                 _blueBtn('Duplicate Work', onTap: widget.onDuplicate),
// // // //                 const SizedBox(width: 8),
// // // //                 _redBtn('Remove Work', onTap: widget.onRemove),
// // // //               ],
// // // //             ),
// // // //             const SizedBox(height: 12),
// // // //             Text(
// // // //               '${_typeLabel(w.type)} - Total: ${widget.formatAmount(w.total)}',
// // // //               style: const TextStyle(
// // // //                 fontSize: 13,
// // // //                 fontWeight: FontWeight.w600,
// // // //                 color: AppColors.accentBlue,
// // // //               ),
// // // //             ),
// // // //             const SizedBox(height: 10),

// // // //             // Rows table
// // // //             SingleChildScrollView(
// // // //               scrollDirection: Axis.horizontal,
// // // //               child: DataTable(
// // // //                 headingRowColor: WidgetStateProperty.all(AppColors.bgItem),
// // // //                 columnSpacing: 10,
// // // //                 dataRowMinHeight: 44,
// // // //                 dataRowMaxHeight: 56,
// // // //                 headingTextStyle: const TextStyle(
// // // //                   fontSize: 10,
// // // //                   fontWeight: FontWeight.w600,
// // // //                   color: AppColors.textSecond,
// // // //                 ),
// // // //                 columns: const [
// // // //                   DataColumn(label: Text('WORK DESC / NAME')),
// // // //                   DataColumn(label: Text('TOTAL\nSQFT')),
// // // //                   DataColumn(label: Text('MAT RATE\n/SQFT')),
// // // //                   DataColumn(label: Text('NO.\nDAYS')),
// // // //                   DataColumn(label: Text('NO.\nLABOURS')),
// // // //                   DataColumn(label: Text('LABOUR\nRATE')),
// // // //                   DataColumn(label: Text('AMOUNT')),
// // // //                   DataColumn(label: Text('ACTION')),
// // // //                 ],
// // // //                 rows: w.rows.asMap().entries.map((e) {
// // // //                   final r = e.value;
// // // //                   return DataRow(
// // // //                     cells: [
// // // //                       DataCell(
// // // //                         _rowEdit(r.description, 'description', (v) {
// // // //                           r.description = v;
// // // //                           setState(() {});
// // // //                           widget.onChanged();
// // // //                         }),
// // // //                       ),
// // // //                       DataCell(
// // // //                         _rowEdit(r.totalSqft, '0', (v) {
// // // //                           r.totalSqft = v;
// // // //                           setState(() {});
// // // //                           widget.onChanged();
// // // //                         }, numeric: true),
// // // //                       ),
// // // //                       DataCell(
// // // //                         _rowEdit(r.materialRatePerSqft, '0', (v) {
// // // //                           r.materialRatePerSqft = v;
// // // //                           setState(() {});
// // // //                           widget.onChanged();
// // // //                         }, numeric: true),
// // // //                       ),
// // // //                       DataCell(
// // // //                         _rowEdit(r.noDays, '', (v) {
// // // //                           r.noDays = v;
// // // //                           setState(() {});
// // // //                           widget.onChanged();
// // // //                         }, numeric: true),
// // // //                       ),
// // // //                       DataCell(
// // // //                         _rowEdit(r.noLabours, '', (v) {
// // // //                           r.noLabours = v;
// // // //                           setState(() {});
// // // //                           widget.onChanged();
// // // //                         }, numeric: true),
// // // //                       ),
// // // //                       DataCell(
// // // //                         _rowEdit(r.labourRate, '', (v) {
// // // //                           r.labourRate = v;
// // // //                           setState(() {});
// // // //                           widget.onChanged();
// // // //                         }, numeric: true),
// // // //                       ),
// // // //                       DataCell(
// // // //                         Text(
// // // //                           r.amount > 0 ? widget.formatAmount(r.amount) : '',
// // // //                           style: const TextStyle(
// // // //                             fontSize: 12,
// // // //                             fontWeight: FontWeight.w600,
// // // //                             color: AppColors.textPrimary,
// // // //                           ),
// // // //                         ),
// // // //                       ),
// // // //                       DataCell(
// // // //                         GestureDetector(
// // // //                           onTap: () => setState(() => w.rows.removeAt(e.key)),
// // // //                           child: Container(
// // // //                             padding: const EdgeInsets.symmetric(
// // // //                               horizontal: 10,
// // // //                               vertical: 5,
// // // //                             ),
// // // //                             decoration: BoxDecoration(
// // // //                               color: Colors.red,
// // // //                               borderRadius: BorderRadius.circular(5),
// // // //                             ),
// // // //                             child: const Text(
// // // //                               'Remove',
// // // //                               style: TextStyle(
// // // //                                 color: Colors.white,
// // // //                                 fontSize: 11,
// // // //                                 fontWeight: FontWeight.w500,
// // // //                               ),
// // // //                             ),
// // // //                           ),
// // // //                         ),
// // // //                       ),
// // // //                     ],
// // // //                   );
// // // //                 }).toList(),
// // // //               ),
// // // //             ),

// // // //             // + Add Row
// // // //             Align(
// // // //               alignment: Alignment.centerRight,
// // // //               child: TextButton(
// // // //                 onPressed: () {
// // // //                   setState(() => w.rows.add(IQSqftRow()));
// // // //                   widget.onChanged();
// // // //                 },
// // // //                 child: const Text(
// // // //                   '+ Add Row',
// // // //                   style: TextStyle(
// // // //                     color: AppColors.accentBlue,
// // // //                     fontSize: 12,
// // // //                     fontWeight: FontWeight.w500,
// // // //                   ),
// // // //                 ),
// // // //               ),
// // // //             ),

// // // //             // Work profit overlay + work total
// // // //             Row(
// // // //               mainAxisAlignment: MainAxisAlignment.end,
// // // //               children: [
// // // //                 Container(
// // // //                   padding: const EdgeInsets.symmetric(
// // // //                     horizontal: 10,
// // // //                     vertical: 6,
// // // //                   ),
// // // //                   decoration: BoxDecoration(
// // // //                     border: Border.all(color: const Color(0xFFE2E8F0)),
// // // //                     borderRadius: BorderRadius.circular(6),
// // // //                   ),
// // // //                   child: Row(
// // // //                     mainAxisSize: MainAxisSize.min,
// // // //                     children: [
// // // //                       const Text(
// // // //                         'WORK PROFIT OVERLAY',
// // // //                         style: TextStyle(
// // // //                           fontSize: 10,
// // // //                           color: AppColors.textMuted,
// // // //                           fontWeight: FontWeight.w600,
// // // //                           letterSpacing: 0.3,
// // // //                         ),
// // // //                       ),
// // // //                       const SizedBox(width: 8),
// // // //                       SizedBox(
// // // //                         width: 36,
// // // //                         child: TextField(
// // // //                           controller: TextEditingController(
// // // //                             text: w.workProfitOverlay,
// // // //                           ),
// // // //                           onChanged: (v) {
// // // //                             w.workProfitOverlay = v;
// // // //                             setState(() {});
// // // //                             widget.onChanged();
// // // //                           },
// // // //                           textAlign: TextAlign.center,
// // // //                           keyboardType: TextInputType.number,
// // // //                           style: const TextStyle(
// // // //                             fontSize: 13,
// // // //                             color: AppColors.textPrimary,
// // // //                           ),
// // // //                           decoration: const InputDecoration(
// // // //                             isDense: true,
// // // //                             contentPadding: EdgeInsets.zero,
// // // //                             border: InputBorder.none,
// // // //                           ),
// // // //                         ),
// // // //                       ),
// // // //                       const Text(
// // // //                         '%',
// // // //                         style: TextStyle(
// // // //                           fontSize: 11,
// // // //                           color: AppColors.textMuted,
// // // //                         ),
// // // //                       ),
// // // //                     ],
// // // //                   ),
// // // //                 ),
// // // //                 const SizedBox(width: 16),
// // // //                 Text(
// // // //                   'Work Total: ${widget.formatAmount(w.total)}',
// // // //                   style: const TextStyle(
// // // //                     fontSize: 14,
// // // //                     fontWeight: FontWeight.w700,
// // // //                     color: Colors.green,
// // // //                   ),
// // // //                 ),
// // // //               ],
// // // //             ),
// // // //           ],
// // // //         ),
// // // //       ),
// // // //     );
// // // //   }

// // // //   Widget _rowEdit(
// // // //     String value,
// // // //     String hint,
// // // //     ValueChanged<String> onChange, {
// // // //     bool numeric = false,
// // // //   }) {
// // // //     return SizedBox(
// // // //       width: 100,
// // // //       child: TextField(
// // // //         controller: TextEditingController(text: value),
// // // //         onChanged: onChange,
// // // //         textAlign: TextAlign.center,
// // // //         keyboardType: numeric ? TextInputType.number : TextInputType.text,
// // // //         inputFormatters: numeric
// // // //             ? [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))]
// // // //             : null,
// // // //         style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
// // // //         decoration: InputDecoration(
// // // //           hintText: hint,
// // // //           hintStyle: const TextStyle(fontSize: 10, color: AppColors.textMuted),
// // // //           contentPadding: const EdgeInsets.symmetric(
// // // //             horizontal: 6,
// // // //             vertical: 6,
// // // //           ),
// // // //           border: OutlineInputBorder(
// // // //             borderRadius: BorderRadius.circular(4),
// // // //             borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
// // // //           ),
// // // //           enabledBorder: OutlineInputBorder(
// // // //             borderRadius: BorderRadius.circular(4),
// // // //             borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
// // // //           ),
// // // //           focusedBorder: OutlineInputBorder(
// // // //             borderRadius: BorderRadius.circular(4),
// // // //             borderSide: const BorderSide(color: AppColors.accentBlue),
// // // //           ),
// // // //           isDense: true,
// // // //         ),
// // // //       ),
// // // //     );
// // // //   }
// // // // }

// // // // // ─── Common Materials Card ────────────────────────────────────────────────────
// // // // class _CommonMaterialsCard extends StatelessWidget {
// // // //   final List<IQCommonMaterial> rows;
// // // //   final String profitOverlay;
// // // //   final String Function(double) formatAmount;
// // // //   final ValueChanged<String> onProfitChanged;
// // // //   final VoidCallback onRowChanged, onAddRow;
// // // //   final void Function(int) onRemoveRow;

// // // //   const _CommonMaterialsCard({
// // // //     required this.rows,
// // // //     required this.profitOverlay,
// // // //     required this.formatAmount,
// // // //     required this.onProfitChanged,
// // // //     required this.onRowChanged,
// // // //     required this.onAddRow,
// // // //     required this.onRemoveRow,
// // // //   });

// // // //   double get _total => rows.fold(0.0, (s, r) {
// // // //     final q = double.tryParse(r.quantity) ?? 0;
// // // //     final c = double.tryParse(r.cost) ?? 0;
// // // //     final p = double.tryParse(r.profitPercent) ?? 0;
// // // //     return s + q * c * (1 + p / 100);
// // // //   });

// // // //   @override
// // // //   Widget build(BuildContext context) {
// // // //     return Container(
// // // //       decoration: BoxDecoration(
// // // //         color: AppColors.bgSurface,
// // // //         borderRadius: BorderRadius.circular(12),
// // // //         border: Border.all(color: const Color(0xFFE8EEFF)),
// // // //         boxShadow: [
// // // //           BoxShadow(
// // // //             color: Colors.black.withOpacity(0.03),
// // // //             blurRadius: 6,
// // // //             offset: const Offset(0, 2),
// // // //           ),
// // // //         ],
// // // //       ),
// // // //       child: Padding(
// // // //         padding: const EdgeInsets.all(16),
// // // //         child: Column(
// // // //           crossAxisAlignment: CrossAxisAlignment.start,
// // // //           children: [
// // // //             Row(
// // // //               children: [
// // // //                 const Icon(
// // // //                   Icons.inventory_2_outlined,
// // // //                   color: Color(0xFFFF8C42),
// // // //                   size: 18,
// // // //                 ),
// // // //                 const SizedBox(width: 8),
// // // //                 Expanded(
// // // //                   child: Text(
// // // //                     'General/Common Site Materials - Total: ${formatAmount(_total)}',
// // // //                     style: const TextStyle(
// // // //                       fontSize: 14,
// // // //                       fontWeight: FontWeight.w700,
// // // //                       color: AppColors.textPrimary,
// // // //                     ),
// // // //                   ),
// // // //                 ),
// // // //                 // Common profit overlay
// // // //                 Container(
// // // //                   padding: const EdgeInsets.symmetric(
// // // //                     horizontal: 10,
// // // //                     vertical: 6,
// // // //                   ),
// // // //                   decoration: BoxDecoration(
// // // //                     border: Border.all(color: const Color(0xFFFF8C42)),
// // // //                     borderRadius: BorderRadius.circular(6),
// // // //                   ),
// // // //                   child: Row(
// // // //                     mainAxisSize: MainAxisSize.min,
// // // //                     children: [
// // // //                       const Text(
// // // //                         'COMMON PROFIT OVERLAY',
// // // //                         style: TextStyle(
// // // //                           fontSize: 10,
// // // //                           color: Color(0xFFFF8C42),
// // // //                           fontWeight: FontWeight.w600,
// // // //                           letterSpacing: 0.3,
// // // //                         ),
// // // //                       ),
// // // //                       const SizedBox(width: 6),
// // // //                       SizedBox(
// // // //                         width: 30,
// // // //                         child: TextField(
// // // //                           controller: TextEditingController(
// // // //                             text: profitOverlay,
// // // //                           ),
// // // //                           onChanged: onProfitChanged,
// // // //                           textAlign: TextAlign.center,
// // // //                           keyboardType: TextInputType.number,
// // // //                           style: const TextStyle(
// // // //                             fontSize: 13,
// // // //                             color: AppColors.textPrimary,
// // // //                           ),
// // // //                           decoration: const InputDecoration(
// // // //                             isDense: true,
// // // //                             contentPadding: EdgeInsets.zero,
// // // //                             border: InputBorder.none,
// // // //                           ),
// // // //                         ),
// // // //                       ),
// // // //                       const Text(
// // // //                         '%',
// // // //                         style: TextStyle(
// // // //                           fontSize: 11,
// // // //                           color: AppColors.textMuted,
// // // //                         ),
// // // //                       ),
// // // //                     ],
// // // //                   ),
// // // //                 ),
// // // //                 const SizedBox(width: 12),
// // // //                 Text(
// // // //                   'Total: ${formatAmount(_total)}',
// // // //                   style: const TextStyle(
// // // //                     fontSize: 13,
// // // //                     fontWeight: FontWeight.w700,
// // // //                     color: Colors.green,
// // // //                   ),
// // // //                 ),
// // // //               ],
// // // //             ),
// // // //             const SizedBox(height: 12),
// // // //             if (rows.isNotEmpty)
// // // //               SingleChildScrollView(
// // // //                 scrollDirection: Axis.horizontal,
// // // //                 child: DataTable(
// // // //                   headingRowColor: WidgetStateProperty.all(AppColors.bgItem),
// // // //                   columnSpacing: 12,
// // // //                   dataRowMinHeight: 44,
// // // //                   dataRowMaxHeight: 56,
// // // //                   headingTextStyle: const TextStyle(
// // // //                     fontSize: 10,
// // // //                     fontWeight: FontWeight.w600,
// // // //                     color: AppColors.textSecond,
// // // //                     letterSpacing: 0.3,
// // // //                   ),
// // // //                   columns: const [
// // // //                     DataColumn(label: Text('ITEM NAME')),
// // // //                     DataColumn(label: Text('DESCRIPTION')),
// // // //                     DataColumn(label: Text('BRAND')),
// // // //                     DataColumn(label: Text('QUANTITY')),
// // // //                     DataColumn(label: Text('COST')),
// // // //                     DataColumn(label: Text('PROFIT %')),
// // // //                     DataColumn(label: Text('TOTAL')),
// // // //                     DataColumn(label: Text('ACTIONS')),
// // // //                   ],
// // // //                   rows: rows.asMap().entries.map((e) {
// // // //                     final r = e.value;
// // // //                     final rowTotal =
// // // //                         (double.tryParse(r.quantity) ?? 0) *
// // // //                         (double.tryParse(r.cost) ?? 0) *
// // // //                         (1 + (double.tryParse(r.profitPercent) ?? 0) / 100);
// // // //                     return DataRow(
// // // //                       cells: [
// // // //                         DataCell(
// // // //                           _commonEdit(r.itemName, 'e.g. Screws', (v) {
// // // //                             r.itemName = v;
// // // //                             onRowChanged();
// // // //                           }),
// // // //                         ),
// // // //                         DataCell(
// // // //                           _commonEdit(r.description, 'details', (v) {
// // // //                             r.description = v;
// // // //                             onRowChanged();
// // // //                           }),
// // // //                         ),
// // // //                         DataCell(
// // // //                           _commonEdit(r.brand, 'brand', (v) {
// // // //                             r.brand = v;
// // // //                             onRowChanged();
// // // //                           }),
// // // //                         ),
// // // //                         DataCell(
// // // //                           _commonEdit(r.quantity, '0', (v) {
// // // //                             r.quantity = v;
// // // //                             onRowChanged();
// // // //                           }, numeric: true),
// // // //                         ),
// // // //                         DataCell(
// // // //                           _commonEdit(r.cost, '0', (v) {
// // // //                             r.cost = v;
// // // //                             onRowChanged();
// // // //                           }, numeric: true),
// // // //                         ),
// // // //                         DataCell(
// // // //                           _commonEdit(r.profitPercent, '0', (v) {
// // // //                             r.profitPercent = v;
// // // //                             onRowChanged();
// // // //                           }, numeric: true),
// // // //                         ),
// // // //                         DataCell(
// // // //                           Text(
// // // //                             rowTotal > 0
// // // //                                 ? '₹${rowTotal.toStringAsFixed(0)}'
// // // //                                 : '₹0',
// // // //                             style: const TextStyle(
// // // //                               fontSize: 12,
// // // //                               color: AppColors.textPrimary,
// // // //                             ),
// // // //                           ),
// // // //                         ),
// // // //                         DataCell(
// // // //                           GestureDetector(
// // // //                             onTap: () => onRemoveRow(e.key),
// // // //                             child: Container(
// // // //                               padding: const EdgeInsets.symmetric(
// // // //                                 horizontal: 10,
// // // //                                 vertical: 5,
// // // //                               ),
// // // //                               decoration: BoxDecoration(
// // // //                                 color: Colors.red,
// // // //                                 borderRadius: BorderRadius.circular(5),
// // // //                               ),
// // // //                               child: const Text(
// // // //                                 'Remove',
// // // //                                 style: TextStyle(
// // // //                                   color: Colors.white,
// // // //                                   fontSize: 11,
// // // //                                   fontWeight: FontWeight.w500,
// // // //                                 ),
// // // //                               ),
// // // //                             ),
// // // //                           ),
// // // //                         ),
// // // //                       ],
// // // //                     );
// // // //                   }).toList(),
// // // //                 ),
// // // //               ),
// // // //             const SizedBox(height: 8),
// // // //             Align(
// // // //               alignment: Alignment.centerRight,
// // // //               child: OutlinedButton(
// // // //                 style: OutlinedButton.styleFrom(
// // // //                   foregroundColor: AppColors.accentBlue,
// // // //                   side: const BorderSide(color: AppColors.accentBlue),
// // // //                   padding: const EdgeInsets.symmetric(
// // // //                     horizontal: 14,
// // // //                     vertical: 8,
// // // //                   ),
// // // //                   shape: RoundedRectangleBorder(
// // // //                     borderRadius: BorderRadius.circular(6),
// // // //                   ),
// // // //                   textStyle: const TextStyle(
// // // //                     fontSize: 12,
// // // //                     fontWeight: FontWeight.w600,
// // // //                   ),
// // // //                 ),
// // // //                 onPressed: onAddRow,
// // // //                 child: const Text('+ Add Common Item'),
// // // //               ),
// // // //             ),
// // // //           ],
// // // //         ),
// // // //       ),
// // // //     );
// // // //   }

// // // //   Widget _commonEdit(
// // // //     String value,
// // // //     String hint,
// // // //     ValueChanged<String> onChange, {
// // // //     bool numeric = false,
// // // //   }) {
// // // //     return SizedBox(
// // // //       width: 100,
// // // //       child: TextField(
// // // //         controller: TextEditingController(text: value),
// // // //         onChanged: onChange,
// // // //         textAlign: TextAlign.center,
// // // //         keyboardType: numeric ? TextInputType.number : TextInputType.text,
// // // //         inputFormatters: numeric
// // // //             ? [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))]
// // // //             : null,
// // // //         style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
// // // //         decoration: InputDecoration(
// // // //           hintText: hint,
// // // //           hintStyle: const TextStyle(fontSize: 10, color: AppColors.textMuted),
// // // //           contentPadding: const EdgeInsets.symmetric(
// // // //             horizontal: 6,
// // // //             vertical: 6,
// // // //           ),
// // // //           border: OutlineInputBorder(
// // // //             borderRadius: BorderRadius.circular(4),
// // // //             borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
// // // //           ),
// // // //           enabledBorder: OutlineInputBorder(
// // // //             borderRadius: BorderRadius.circular(4),
// // // //             borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
// // // //           ),
// // // //           focusedBorder: OutlineInputBorder(
// // // //             borderRadius: BorderRadius.circular(4),
// // // //             borderSide: const BorderSide(color: AppColors.accentBlue),
// // // //           ),
// // // //           isDense: true,
// // // //         ),
// // // //       ),
// // // //     );
// // // //   }
// // // // }

// // // // // ─── Bottom Bar ───────────────────────────────────────────────────────────────
// // // // class _BottomBar extends StatelessWidget {
// // // //   final String transportCost, globalProfitMargin;
// // // //   final bool saving;
// // // //   final ValueChanged<String> onTransportChanged, onProfitChanged;
// // // //   final VoidCallback onSave;

// // // //   const _BottomBar({
// // // //     required this.transportCost,
// // // //     required this.globalProfitMargin,
// // // //     required this.saving,
// // // //     required this.onTransportChanged,
// // // //     required this.onProfitChanged,
// // // //     required this.onSave,
// // // //   });

// // // //   @override
// // // //   Widget build(BuildContext context) {
// // // //     return Container(
// // // //       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
// // // //       decoration: BoxDecoration(
// // // //         color: AppColors.bgSurface,
// // // //         borderRadius: BorderRadius.circular(12),
// // // //         border: Border.all(color: const Color(0xFFE8EEFF)),
// // // //       ),
// // // //       child: Row(
// // // //         children: [
// // // //           _costField(
// // // //             label: 'TRANSPORT COST',
// // // //             prefix: '₹',
// // // //             value: transportCost,
// // // //             onChanged: onTransportChanged,
// // // //           ),
// // // //           const SizedBox(width: 24),
// // // //           _costField(
// // // //             label: 'GLOBAL PROFIT MARGIN',
// // // //             suffix: '%',
// // // //             value: globalProfitMargin,
// // // //             onChanged: onProfitChanged,
// // // //           ),
// // // //           const Spacer(),
// // // //           ElevatedButton(
// // // //             style: ElevatedButton.styleFrom(
// // // //               backgroundColor: AppColors.accentBlue,
// // // //               foregroundColor: Colors.white,
// // // //               padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
// // // //               shape: RoundedRectangleBorder(
// // // //                 borderRadius: BorderRadius.circular(8),
// // // //               ),
// // // //               elevation: 0,
// // // //             ),
// // // //             onPressed: saving ? null : onSave,
// // // //             child: saving
// // // //                 ? const SizedBox(
// // // //                     width: 18,
// // // //                     height: 18,
// // // //                     child: CircularProgressIndicator(
// // // //                       strokeWidth: 2,
// // // //                       color: Colors.white,
// // // //                     ),
// // // //                   )
// // // //                 : const Text(
// // // //                     'Save Quote',
// // // //                     style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
// // // //                   ),
// // // //           ),
// // // //         ],
// // // //       ),
// // // //     );
// // // //   }

// // // //   Widget _costField({
// // // //     required String label,
// // // //     String? prefix,
// // // //     String? suffix,
// // // //     required String value,
// // // //     required ValueChanged<String> onChanged,
// // // //   }) {
// // // //     return Column(
// // // //       crossAxisAlignment: CrossAxisAlignment.start,
// // // //       children: [
// // // //         Text(
// // // //           label,
// // // //           style: const TextStyle(
// // // //             fontSize: 10,
// // // //             color: AppColors.accentBlue,
// // // //             fontWeight: FontWeight.w600,
// // // //             letterSpacing: 0.4,
// // // //           ),
// // // //         ),
// // // //         const SizedBox(height: 4),
// // // //         Row(
// // // //           children: [
// // // //             if (prefix != null)
// // // //               Text(
// // // //                 prefix,
// // // //                 style: const TextStyle(
// // // //                   fontSize: 13,
// // // //                   color: AppColors.textSecond,
// // // //                 ),
// // // //               ),
// // // //             SizedBox(
// // // //               width: 60,
// // // //               child: TextField(
// // // //                 controller: TextEditingController(text: value),
// // // //                 onChanged: onChanged,
// // // //                 keyboardType: TextInputType.number,
// // // //                 style: const TextStyle(
// // // //                   fontSize: 14,
// // // //                   color: AppColors.textPrimary,
// // // //                 ),
// // // //                 decoration: const InputDecoration(
// // // //                   isDense: true,
// // // //                   contentPadding: EdgeInsets.symmetric(
// // // //                     horizontal: 4,
// // // //                     vertical: 4,
// // // //                   ),
// // // //                   border: InputBorder.none,
// // // //                 ),
// // // //               ),
// // // //             ),
// // // //             if (suffix != null)
// // // //               Text(
// // // //                 suffix,
// // // //                 style: const TextStyle(
// // // //                   fontSize: 13,
// // // //                   color: AppColors.textSecond,
// // // //                 ),
// // // //               ),
// // // //           ],
// // // //         ),
// // // //       ],
// // // //     );
// // // //   }
// // // // }

// // // // // ─── Add Product Dialog ───────────────────────────────────────────────────────
// // // // class _AddProductDialog extends StatefulWidget {
// // // //   final void Function(String name, IQWorkType type) onAdd;
// // // //   const _AddProductDialog({required this.onAdd});

// // // //   @override
// // // //   State<_AddProductDialog> createState() => _AddProductDialogState();
// // // // }

// // // // class _AddProductDialogState extends State<_AddProductDialog> {
// // // //   final _nameCtrl = TextEditingController();
// // // //   IQWorkType _type = IQWorkType.modular;

// // // //   @override
// // // //   void dispose() {
// // // //     _nameCtrl.dispose();
// // // //     super.dispose();
// // // //   }

// // // //   @override
// // // //   Widget build(BuildContext context) {
// // // //     return Dialog(
// // // //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
// // // //       child: SizedBox(
// // // //         width: 360,
// // // //         child: Padding(
// // // //           padding: const EdgeInsets.all(24),
// // // //           child: Column(
// // // //             mainAxisSize: MainAxisSize.min,
// // // //             crossAxisAlignment: CrossAxisAlignment.start,
// // // //             children: [
// // // //               const Text(
// // // //                 'Add New Product',
// // // //                 style: TextStyle(
// // // //                   fontSize: 17,
// // // //                   fontWeight: FontWeight.w700,
// // // //                   color: AppColors.textPrimary,
// // // //                 ),
// // // //               ),
// // // //               const SizedBox(height: 16),
// // // //               TextField(
// // // //                 controller: _nameCtrl,
// // // //                 autofocus: true,
// // // //                 style: const TextStyle(
// // // //                   fontSize: 14,
// // // //                   color: AppColors.textPrimary,
// // // //                 ),
// // // //                 decoration: InputDecoration(
// // // //                   hintText: 'Enter Product Name',
// // // //                   hintStyle: const TextStyle(
// // // //                     fontSize: 14,
// // // //                     color: AppColors.textMuted,
// // // //                   ),
// // // //                   contentPadding: const EdgeInsets.symmetric(
// // // //                     horizontal: 14,
// // // //                     vertical: 12,
// // // //                   ),
// // // //                   border: OutlineInputBorder(
// // // //                     borderRadius: BorderRadius.circular(8),
// // // //                     borderSide: const BorderSide(
// // // //                       color: AppColors.accentBlue,
// // // //                       width: 1.5,
// // // //                     ),
// // // //                   ),
// // // //                   enabledBorder: OutlineInputBorder(
// // // //                     borderRadius: BorderRadius.circular(8),
// // // //                     borderSide: const BorderSide(
// // // //                       color: AppColors.accentBlue,
// // // //                       width: 1.5,
// // // //                     ),
// // // //                   ),
// // // //                   focusedBorder: OutlineInputBorder(
// // // //                     borderRadius: BorderRadius.circular(8),
// // // //                     borderSide: const BorderSide(
// // // //                       color: AppColors.accentBlue,
// // // //                       width: 2,
// // // //                     ),
// // // //                   ),
// // // //                 ),
// // // //               ),
// // // //               const SizedBox(height: 14),
// // // //               Wrap(
// // // //                 spacing: 4,
// // // //                 children: IQWorkType.values.map((t) {
// // // //                   final label = t.name[0].toUpperCase() + t.name.substring(1);
// // // //                   return Row(
// // // //                     mainAxisSize: MainAxisSize.min,
// // // //                     children: [
// // // //                       Radio<IQWorkType>(
// // // //                         value: t,
// // // //                         groupValue: _type,
// // // //                         activeColor: AppColors.accentBlue,
// // // //                         onChanged: (v) => setState(() => _type = v ?? _type),
// // // //                       ),
// // // //                       Text(
// // // //                         label,
// // // //                         style: const TextStyle(
// // // //                           fontSize: 13,
// // // //                           color: AppColors.textPrimary,
// // // //                         ),
// // // //                       ),
// // // //                     ],
// // // //                   );
// // // //                 }).toList(),
// // // //               ),
// // // //               const SizedBox(height: 20),
// // // //               Row(
// // // //                 children: [
// // // //                   Expanded(
// // // //                     child: OutlinedButton(
// // // //                       style: OutlinedButton.styleFrom(
// // // //                         padding: const EdgeInsets.symmetric(vertical: 12),
// // // //                         side: const BorderSide(color: Color(0xFFE2E8F0)),
// // // //                         shape: RoundedRectangleBorder(
// // // //                           borderRadius: BorderRadius.circular(8),
// // // //                         ),
// // // //                       ),
// // // //                       onPressed: () => Navigator.pop(context),
// // // //                       child: const Text(
// // // //                         'Cancel',
// // // //                         style: TextStyle(color: AppColors.textSecond),
// // // //                       ),
// // // //                     ),
// // // //                   ),
// // // //                   const SizedBox(width: 12),
// // // //                   Expanded(
// // // //                     child: ElevatedButton(
// // // //                       style: ElevatedButton.styleFrom(
// // // //                         backgroundColor: AppColors.accentBlue,
// // // //                         foregroundColor: Colors.white,
// // // //                         padding: const EdgeInsets.symmetric(vertical: 12),
// // // //                         elevation: 0,
// // // //                         shape: RoundedRectangleBorder(
// // // //                           borderRadius: BorderRadius.circular(8),
// // // //                         ),
// // // //                       ),
// // // //                       onPressed: () {
// // // //                         if (_nameCtrl.text.trim().isEmpty) return;
// // // //                         widget.onAdd(_nameCtrl.text.trim(), _type);
// // // //                         Navigator.pop(context);
// // // //                       },
// // // //                       child: const Text(
// // // //                         'Create',
// // // //                         style: TextStyle(fontWeight: FontWeight.w600),
// // // //                       ),
// // // //                     ),
// // // //                   ),
// // // //                 ],
// // // //               ),
// // // //             ],
// // // //           ),
// // // //         ),
// // // //       ),
// // // //     );
// // // //   }
// // // // }

// // // // // ─── Shared button helpers ────────────────────────────────────────────────────
// // // // Widget _blueBtn(String label, {required VoidCallback onTap}) => ElevatedButton(
// // // //   style: ElevatedButton.styleFrom(
// // // //     backgroundColor: AppColors.accentBlue,
// // // //     foregroundColor: Colors.white,
// // // //     padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
// // // //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
// // // //     elevation: 0,
// // // //     textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
// // // //   ),
// // // //   onPressed: onTap,
// // // //   child: Text(label),
// // // // );

// // // // Widget _redBtn(String label, {required VoidCallback onTap}) => ElevatedButton(
// // // //   style: ElevatedButton.styleFrom(
// // // //     backgroundColor: Colors.red,
// // // //     foregroundColor: Colors.white,
// // // //     padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
// // // //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
// // // //     elevation: 0,
// // // //     textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
// // // //   ),
// // // //   onPressed: onTap,
// // // //   child: Text(label),
// // // // );
// // // import 'package:flutter/material.dart';
// // // import 'package:intl/intl.dart';
// // // import 'package:vertical_living/services/quote/internalquoteapis.dart';
// // // import 'package:vertical_living/theme/app_colors.dart';
// // // import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/common_materials_section.dart';
// // // import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/footer_bar.dart';
// // // import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/furniture_block_card.dart';
// // // import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/internalqoutemodels.dart';

// // // /// Quote Detail Screen — mirrors React InternalQuoteEntrySingle (Images 3-6)
// // // class QuoteDetailScreen extends StatefulWidget {
// // //   final String organizationId;
// // //   final String quoteId;

// // //   const QuoteDetailScreen({
// // //     super.key,
// // //     required this.organizationId,
// // //     required this.quoteId,
// // //   });

// // //   @override
// // //   State<QuoteDetailScreen> createState() => _QuoteDetailScreenState();
// // // }

// // // class _QuoteDetailScreenState extends State<QuoteDetailScreen> {
// // //   QuoteDetail? _quote;
// // //   bool _loading = true;
// // //   String? _error;
// // //   bool _saving = false;

// // //   List<FurnitureBlock> _furnitures = [];
// // //   List<SimpleItemRow> _commonMaterials = [];
// // //   double _globalTransportation = 0;
// // //   double _globalProfitPercent = 0;
// // //   double _commonProfitOverride = 0;

// // //   final _rupee = NumberFormat.currency(
// // //     locale: 'en_IN',
// // //     symbol: '₹',
// // //     decimalDigits: 0,
// // //   );

// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     _load();
// // //   }

// // //   Future<void> _load() async {
// // //     setState(() {
// // //       _loading = true;
// // //       _error = null;
// // //     });
// // //     final res = await InternalQuoteGenerateService.getSingleQuote(
// // //       id: widget.quoteId,
// // //     );
// // //     if (!mounted) return;
// // //     if (res.success && res.data != null) {
// // //       final detail = QuoteDetail.fromJson(res.data!['quote'] ?? res.data!);
// // //       setState(() {
// // //         _quote = detail;
// // //         _furnitures = detail.furnitures;
// // //         _commonMaterials = detail.commonMaterials.isEmpty
// // //             ? [_emptySimpleItem()]
// // //             : detail.commonMaterials;
// // //         _globalTransportation = detail.globalTransportation;
// // //         _globalProfitPercent = detail.globalProfitPercent;
// // //         _commonProfitOverride = detail.commonProfitOverride;
// // //         _loading = false;
// // //       });
// // //     } else {
// // //       setState(() {
// // //         _error = res.message;
// // //         _loading = false;
// // //       });
// // //     }
// // //   }

// // //   SimpleItemRow _emptySimpleItem() => const SimpleItemRow();

// // //   double get _furnitureTotal =>
// // //       _furnitures.fold(0.0, (s, f) => s + (f.totals.furnitureTotal));

// // //   double get _commonTotal =>
// // //       _commonMaterials.fold(0.0, (s, i) => s + i.rowTotal);

// // //   double get _grandTotal =>
// // //       _furnitures.isEmpty ? 0 : _furnitureTotal + _commonTotal;

// // //   Future<void> _save() async {
// // //     if (_quote == null) return;
// // //     setState(() => _saving = true);

// // //     final furnituresPayload = _furnitures
// // //         .map(
// // //           (f) => {
// // //             'furnitureName': f.furnitureName,
// // //             'dimention': {
// // //               'height': f.height,
// // //               'width': f.width,
// // //               'depth': f.depth,
// // //             },
// // //             'furnitureProfit': f.furnitureProfit,
// // //             'coreMaterials': f.coreMaterials.map((c) => c.toJson()).toList(),
// // //             'fittingsAndAccessories': f.fittingsAndAccessories
// // //                 .where((i) => i.itemName.isNotEmpty || i.cost > 0)
// // //                 .map((i) => i.toJson())
// // //                 .toList(),
// // //             'glues': f.glues
// // //                 .where((i) => i.itemName.isNotEmpty || i.cost > 0)
// // //                 .map((i) => i.toJson())
// // //                 .toList(),
// // //             'nonBrandMaterials': f.nonBrandMaterials
// // //                 .where((i) => i.itemName.isNotEmpty || i.cost > 0)
// // //                 .map((i) => i.toJson())
// // //                 .toList(),
// // //             'coreMaterialsTotal': f.totals.core,
// // //             'fittingsAndAccessoriesTotal': f.totals.fittings,
// // //             'gluesTotal': f.totals.glues,
// // //             'nonBrandMaterialsTotal': f?.totals.nbms,
// // //             'furnitureTotal': f.totals.furnitureTotal,
// // //             'typeOfWork': f.typeOfWork,
// // //             'typeOfNonModularWork': f.typeOfNonModularWork,
// // //             'works': f.works
// // //                 .where((w) => w.workName.isNotEmpty)
// // //                 .map((w) => w.toJson())
// // //                 .toList(),
// // //           },
// // //         )
// // //         .toList();

// // //     final validCommon = _commonMaterials
// // //         .where(
// // //           (i) => i.brandId.isNotEmpty || (i.itemName.isNotEmpty && i.cost > 0),
// // //         )
// // //         .map((i) => i.toJson())
// // //         .toList();

// // //     final res = await InternalQuoteGenerateService.editQuote(
// // //       organizationId: widget.organizationId,
// // //       projectId: _quote!.projectId,
// // //       id: widget.quoteId,
// // //       furnitures: furnituresPayload,
// // //       commonMaterials: validCommon,
// // //       grandTotal: _grandTotal,
// // //       globalProfitPercent: _globalProfitPercent,
// // //       notes: 'Updated via Flutter app',
// // //     );

// // //     if (!mounted) return;
// // //     setState(() => _saving = false);
// // //     if (res.success) {
// // //       ScaffoldMessenger.of(context).showSnackBar(
// // //         const SnackBar(
// // //           content: Text('Quote saved successfully'),
// // //           backgroundColor: Color(0xFF16A34A),
// // //         ),
// // //       );
// // //     } else {
// // //       ScaffoldMessenger.of(
// // //         context,
// // //       ).showSnackBar(SnackBar(content: Text(res.message ?? 'Save failed')));
// // //     }
// // //   }

// // //   void _showAddProductModal() {
// // //     showModalBottomSheet(
// // //       context: context,
// // //       isScrollControlled: true,
// // //       backgroundColor: Colors.transparent,
// // //       builder: (_) => _AddProductBottomSheet(
// // //         onAdd: (name, typeOfWork, typeOfNonModularWork) {
// // //           setState(() {
// // //             _furnitures = [
// // //               ..._furnitures,
// // //               FurnitureBlock(
// // //                 furnitureName: name,
// // //                 typeOfWork: typeOfWork,
// // //                 typeOfNonModularWork: typeOfNonModularWork,
// // //                 coreMaterials: typeOfWork == 'modular'
// // //                     ? [const CoreMaterialRow()]
// // //                     : [],
// // //                 fittingsAndAccessories: typeOfWork == 'modular'
// // //                     ? [const SimpleItemRow()]
// // //                     : [],
// // //                 glues: typeOfWork == 'modular' ? [const SimpleItemRow()] : [],
// // //                 nonBrandMaterials: typeOfWork == 'modular'
// // //                     ? [const SimpleItemRow()]
// // //                     : [],
// // //                 works: typeOfWork == 'non-modular'
// // //                     ? [NonModularWorkRow(workName: name)]
// // //                     : [],
// // //               ),
// // //             ];
// // //           });
// // //         },
// // //       ),
// // //     );
// // //   }

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     if (_loading) {
// // //       return Scaffold(
// // //         backgroundColor: AppColors.bgMain,
// // //         appBar: AppBar(
// // //           backgroundColor: Colors.white,
// // //           foregroundColor: AppColors.textPrimary,
// // //           elevation: 0,
// // //           title: const Text(
// // //             'Loading...',
// // //             style: TextStyle(fontWeight: FontWeight.w700),
// // //           ),
// // //         ),
// // //         body: const Center(
// // //           child: CircularProgressIndicator(color: AppColors.accentBlue),
// // //         ),
// // //       );
// // //     }
// // //     if (_error != null) {
// // //       return Scaffold(
// // //         backgroundColor: AppColors.bgMain,
// // //         body: Center(
// // //           child: Column(
// // //             mainAxisAlignment: MainAxisAlignment.center,
// // //             children: [
// // //               const Icon(Icons.error_outline, color: Colors.red, size: 48),
// // //               const SizedBox(height: 12),
// // //               Text(_error!),
// // //               const SizedBox(height: 16),
// // //               ElevatedButton(onPressed: _load, child: const Text('Retry')),
// // //             ],
// // //           ),
// // //         ),
// // //       );
// // //     }

// // //     return Scaffold(
// // //       backgroundColor: AppColors.bgMain,
// // //       appBar: _buildAppBar(),
// // //       body: Column(
// // //         children: [
// // //           Expanded(
// // //             child: _furnitures.isEmpty ? _buildEmpty() : _buildContent(),
// // //           ),
// // //           // Footer bar — always visible
// // //           FooterBar(
// // //             globalTransportation: _globalTransportation,
// // //             globalProfitPercent: _globalProfitPercent,
// // //             saving: _saving,
// // //             grandTotal: _grandTotal,
// // //             onTransportChanged: (v) =>
// // //                 setState(() => _globalTransportation = v),
// // //             onProfitChanged: (v) => setState(() {
// // //               _globalProfitPercent = v;
// // //               _commonProfitOverride = v;
// // //             }),
// // //             onSave: _save,
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   AppBar _buildAppBar() => AppBar(
// // //     backgroundColor: Colors.white,
// // //     foregroundColor: AppColors.textPrimary,
// // //     elevation: 0,
// // //     leadingWidth: 48,
// // //     leading: IconButton(
// // //       icon: Container(
// // //         padding: const EdgeInsets.all(6),
// // //         decoration: BoxDecoration(
// // //           border: Border.all(color: const Color(0xFFE2E8F0)),
// // //           borderRadius: BorderRadius.circular(10),
// // //         ),
// // //         child: const Icon(
// // //           Icons.arrow_back,
// // //           size: 18,
// // //           color: AppColors.textPrimary,
// // //         ),
// // //       ),
// // //       onPressed: () => Navigator.pop(context),
// // //     ),
// // //     title: Column(
// // //       crossAxisAlignment: CrossAxisAlignment.start,
// // //       children: [
// // //         Text(
// // //           _quote?.mainQuoteName ?? '',
// // //           style: const TextStyle(
// // //             fontWeight: FontWeight.w800,
// // //             fontSize: 16,
// // //             color: AppColors.textPrimary,
// // //           ),
// // //         ),
// // //         Text(
// // //           '${_quote?.projectName ?? ''} • ${_quote?.quoteNo ?? ''}',
// // //           style: const TextStyle(
// // //             fontSize: 10,
// // //             color: AppColors.textMuted,
// // //             fontWeight: FontWeight.w600,
// // //           ),
// // //         ),
// // //       ],
// // //     ),
// // //     actions: [
// // //       // Grand Total chip
// // //       if (_furnitures.isNotEmpty)
// // //         Container(
// // //           margin: const EdgeInsets.only(right: 8),
// // //           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
// // //           decoration: BoxDecoration(
// // //             color: const Color(0xFFF0FDF4),
// // //             borderRadius: BorderRadius.circular(20),
// // //             border: Border.all(color: const Color(0xFFBBF7D0)),
// // //           ),
// // //           child: Column(
// // //             mainAxisSize: MainAxisSize.min,
// // //             children: [
// // //               const Text(
// // //                 'Grand Total',
// // //                 style: TextStyle(
// // //                   fontSize: 8,
// // //                   color: Color(0xFF16A34A),
// // //                   fontWeight: FontWeight.w700,
// // //                 ),
// // //               ),
// // //               Text(
// // //                 _rupee.format(_grandTotal),
// // //                 style: const TextStyle(
// // //                   fontSize: 13,
// // //                   fontWeight: FontWeight.w800,
// // //                   color: Color(0xFF16A34A),
// // //                 ),
// // //               ),
// // //             ],
// // //           ),
// // //         ),
// // //       // Saving indicator
// // //       if (_saving)
// // //         const Padding(
// // //           padding: EdgeInsets.only(right: 12),
// // //           child: Center(
// // //             child: SizedBox(
// // //               width: 16,
// // //               height: 16,
// // //               child: CircularProgressIndicator(
// // //                 strokeWidth: 2,
// // //                 color: AppColors.accentBlue,
// // //               ),
// // //             ),
// // //           ),
// // //         ),
// // //       // Create button
// // //       Padding(
// // //         padding: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
// // //         child: ElevatedButton.icon(
// // //           onPressed: _showAddProductModal,
// // //           style: ElevatedButton.styleFrom(
// // //             backgroundColor: AppColors.accentBlue,
// // //             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
// // //             shape: RoundedRectangleBorder(
// // //               borderRadius: BorderRadius.circular(10),
// // //             ),
// // //             elevation: 0,
// // //           ),
// // //           icon: const Icon(Icons.add, color: Colors.white, size: 16),
// // //           label: const Text(
// // //             'Create',
// // //             style: TextStyle(
// // //               color: Colors.white,
// // //               fontSize: 13,
// // //               fontWeight: FontWeight.w600,
// // //             ),
// // //           ),
// // //         ),
// // //       ),
// // //     ],
// // //     bottom: PreferredSize(
// // //       preferredSize: const Size.fromHeight(1),
// // //       child: Container(height: 1, color: const Color(0xFFE2E8F0)),
// // //     ),
// // //   );

// // //   Widget _buildEmpty() => Center(
// // //     child: Padding(
// // //       padding: const EdgeInsets.all(32),
// // //       child: Column(
// // //         mainAxisAlignment: MainAxisAlignment.center,
// // //         children: [
// // //           Container(
// // //             padding: const EdgeInsets.all(28),
// // //             decoration: BoxDecoration(
// // //               gradient: AppColors.gradient,
// // //               borderRadius: BorderRadius.circular(24),
// // //             ),
// // //             child: const Icon(
// // //               Icons.inventory_2_outlined,
// // //               color: Colors.white,
// // //               size: 48,
// // //             ),
// // //           ),
// // //           const SizedBox(height: 20),
// // //           const Text(
// // //             'No products yet',
// // //             style: TextStyle(
// // //               fontWeight: FontWeight.w800,
// // //               fontSize: 18,
// // //               color: AppColors.textPrimary,
// // //             ),
// // //           ),
// // //           const SizedBox(height: 8),
// // //           const Text(
// // //             'Tap Create to start adding products or works',
// // //             textAlign: TextAlign.center,
// // //             style: TextStyle(color: AppColors.textSecond, fontSize: 13),
// // //           ),
// // //           const SizedBox(height: 24),
// // //           ElevatedButton.icon(
// // //             onPressed: _showAddProductModal,
// // //             style: ElevatedButton.styleFrom(
// // //               backgroundColor: AppColors.accentBlue,
// // //               padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
// // //               shape: RoundedRectangleBorder(
// // //                 borderRadius: BorderRadius.circular(12),
// // //               ),
// // //             ),
// // //             icon: const Icon(Icons.add, color: Colors.white),
// // //             label: const Text(
// // //               'Create Product',
// // //               style: TextStyle(
// // //                 color: Colors.white,
// // //                 fontWeight: FontWeight.w700,
// // //               ),
// // //             ),
// // //           ),
// // //         ],
// // //       ),
// // //     ),
// // //   );

// // //   Widget _buildContent() {
// // //     return ListView(
// // //       padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
// // //       children: [
// // //         // Furniture blocks
// // //         ..._furnitures.asMap().entries.map((entry) {
// // //           final i = entry.key;
// // //           final furniture = entry.value;
// // //           return FurnitureBlockCard(
// // //             key: ValueKey('furniture_$i'),
// // //             furniture: furniture,
// // //             rupee: _rupee,
// // //             onUpdate: (updated) {
// // //               setState(() {
// // //                 final list = [..._furnitures];
// // //                 list[i] = updated;
// // //                 _furnitures = list;
// // //               });
// // //             },
// // //             onDuplicate: () {
// // //               setState(() {
// // //                 _furnitures = [..._furnitures, furniture];
// // //               });
// // //             },
// // //             onRemove: () {
// // //               setState(() {
// // //                 final list = [..._furnitures];
// // //                 list.removeAt(i);
// // //                 _furnitures = list;
// // //               });
// // //             },
// // //           );
// // //         }),

// // //         // Common materials section
// // //         const SizedBox(height: 8),
// // //         CommonMaterialsSection(
// // //           rows: _commonMaterials,
// // //           commonProfitOverride: _commonProfitOverride,
// // //           rupee: _rupee,
// // //           onRowsChanged: (rows) => setState(() => _commonMaterials = rows),
// // //           onProfitOverrideChanged: (v) =>
// // //               setState(() => _commonProfitOverride = v),
// // //         ),
// // //         const SizedBox(height: 16),
// // //       ],
// // //     );
// // //   }
// // // }

// // // // ── Add Product Bottom Sheet (Image 7) ─────────────
// // // class _AddProductBottomSheet extends StatefulWidget {
// // //   final void Function(
// // //     String name,
// // //     String typeOfWork,
// // //     String? typeOfNonModularWork,
// // //   )
// // //   onAdd;

// // //   const _AddProductBottomSheet({required this.onAdd});

// // //   @override
// // //   State<_AddProductBottomSheet> createState() => _AddProductBottomSheetState();
// // // }

// // // class _AddProductBottomSheetState extends State<_AddProductBottomSheet> {
// // //   final _nameCtrl = TextEditingController();
// // //   String _typeOfWork = 'modular';
// // //   String? _nonModularType;

// // //   static const _nonModularOptions = [
// // //     {'value': 'civil', 'label': 'Civil'},
// // //     {'value': 'electrical', 'label': 'Electrical'},
// // //     {'value': 'plumbing', 'label': 'Plumbing'},
// // //   ];

// // //   @override
// // //   void dispose() {
// // //     _nameCtrl.dispose();
// // //     super.dispose();
// // //   }

// // //   void _submit() {
// // //     if (_nameCtrl.text.trim().isEmpty) {
// // //       ScaffoldMessenger.of(
// // //         context,
// // //       ).showSnackBar(const SnackBar(content: Text('Please enter a name')));
// // //       return;
// // //     }
// // //     if (_typeOfWork == 'non-modular' && _nonModularType == null) {
// // //       ScaffoldMessenger.of(
// // //         context,
// // //       ).showSnackBar(const SnackBar(content: Text('Please select work type')));
// // //       return;
// // //     }
// // //     Navigator.pop(context);
// // //     widget.onAdd(
// // //       _nameCtrl.text.trim(),
// // //       _typeOfWork,
// // //       _typeOfWork == 'non-modular' ? _nonModularType : null,
// // //     );
// // //   }

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     final isNonMod = _typeOfWork == 'non-modular';
// // //     return Container(
// // //       decoration: const BoxDecoration(
// // //         color: Colors.white,
// // //         borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
// // //       ),
// // //       padding: EdgeInsets.fromLTRB(
// // //         24,
// // //         20,
// // //         24,
// // //         MediaQuery.of(context).viewInsets.bottom + 24,
// // //       ),
// // //       child: Column(
// // //         mainAxisSize: MainAxisSize.min,
// // //         crossAxisAlignment: CrossAxisAlignment.start,
// // //         children: [
// // //           // Handle
// // //           Center(
// // //             child: Container(
// // //               width: 40,
// // //               height: 4,
// // //               decoration: BoxDecoration(
// // //                 color: const Color(0xFFE2E8F0),
// // //                 borderRadius: BorderRadius.circular(2),
// // //               ),
// // //             ),
// // //           ),
// // //           const SizedBox(height: 20),
// // //           Text(
// // //             isNonMod ? 'Add New Work' : 'Add New Product',
// // //             style: const TextStyle(
// // //               fontWeight: FontWeight.w800,
// // //               fontSize: 18,
// // //               color: AppColors.textPrimary,
// // //             ),
// // //           ),
// // //           const SizedBox(height: 16),
// // //           // Name input
// // //           TextField(
// // //             controller: _nameCtrl,
// // //             autofocus: true,
// // //             decoration: InputDecoration(
// // //               hintText: isNonMod ? 'Enter Work Name' : 'Enter Product Name',
// // //               hintStyle: const TextStyle(color: AppColors.textMuted),
// // //               contentPadding: const EdgeInsets.symmetric(
// // //                 horizontal: 14,
// // //                 vertical: 12,
// // //               ),
// // //               border: OutlineInputBorder(
// // //                 borderRadius: BorderRadius.circular(12),
// // //                 borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
// // //               ),
// // //               enabledBorder: OutlineInputBorder(
// // //                 borderRadius: BorderRadius.circular(12),
// // //                 borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
// // //               ),
// // //               focusedBorder: OutlineInputBorder(
// // //                 borderRadius: BorderRadius.circular(12),
// // //                 borderSide: const BorderSide(
// // //                   color: AppColors.accentBlue,
// // //                   width: 1.5,
// // //                 ),
// // //               ),
// // //             ),
// // //           ),
// // //           const SizedBox(height: 16),
// // //           // Radio options (Modular / Civil / Electrical / Plumbing)
// // //           Wrap(
// // //             spacing: 12,
// // //             runSpacing: 8,
// // //             children: [
// // //               _RadioChip(
// // //                 label: 'Modular',
// // //                 selected: _typeOfWork == 'modular',
// // //                 onTap: () => setState(() {
// // //                   _typeOfWork = 'modular';
// // //                   _nonModularType = null;
// // //                 }),
// // //               ),
// // //               ..._nonModularOptions.map(
// // //                 (opt) => _RadioChip(
// // //                   label: opt['label']!,
// // //                   selected:
// // //                       _typeOfWork == 'non-modular' &&
// // //                       _nonModularType == opt['value'],
// // //                   onTap: () => setState(() {
// // //                     _typeOfWork = 'non-modular';
// // //                     _nonModularType = opt['value'];
// // //                   }),
// // //                 ),
// // //               ),
// // //             ],
// // //           ),
// // //           const SizedBox(height: 24),
// // //           // Buttons
// // //           Row(
// // //             children: [
// // //               Expanded(
// // //                 child: OutlinedButton(
// // //                   onPressed: () => Navigator.pop(context),
// // //                   style: OutlinedButton.styleFrom(
// // //                     padding: const EdgeInsets.symmetric(vertical: 14),
// // //                     shape: RoundedRectangleBorder(
// // //                       borderRadius: BorderRadius.circular(12),
// // //                     ),
// // //                     side: const BorderSide(color: Color(0xFFE2E8F0)),
// // //                   ),
// // //                   child: const Text(
// // //                     'Cancel',
// // //                     style: TextStyle(
// // //                       color: AppColors.textSecond,
// // //                       fontWeight: FontWeight.w600,
// // //                     ),
// // //                   ),
// // //                 ),
// // //               ),
// // //               const SizedBox(width: 12),
// // //               Expanded(
// // //                 child: ElevatedButton(
// // //                   onPressed: _submit,
// // //                   style: ElevatedButton.styleFrom(
// // //                     backgroundColor: AppColors.accentBlue,
// // //                     padding: const EdgeInsets.symmetric(vertical: 14),
// // //                     shape: RoundedRectangleBorder(
// // //                       borderRadius: BorderRadius.circular(12),
// // //                     ),
// // //                     elevation: 0,
// // //                   ),
// // //                   child: const Text(
// // //                     'Create',
// // //                     style: TextStyle(
// // //                       color: Colors.white,
// // //                       fontWeight: FontWeight.w700,
// // //                       fontSize: 15,
// // //                     ),
// // //                   ),
// // //                 ),
// // //               ),
// // //             ],
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }
// // // }

// // // class _RadioChip extends StatelessWidget {
// // //   final String label;
// // //   final bool selected;
// // //   final VoidCallback onTap;

// // //   const _RadioChip({
// // //     required this.label,
// // //     required this.selected,
// // //     required this.onTap,
// // //   });

// // //   @override
// // //   Widget build(BuildContext context) => GestureDetector(
// // //     onTap: onTap,
// // //     child: AnimatedContainer(
// // //       duration: const Duration(milliseconds: 150),
// // //       padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
// // //       decoration: BoxDecoration(
// // //         color: selected ? AppColors.accentBlue : AppColors.bgItem,
// // //         borderRadius: BorderRadius.circular(24),
// // //         border: Border.all(
// // //           color: selected ? AppColors.accentBlue : const Color(0xFFE2E8F0),
// // //         ),
// // //       ),
// // //       child: Row(
// // //         mainAxisSize: MainAxisSize.min,
// // //         children: [
// // //           Container(
// // //             width: 14,
// // //             height: 14,
// // //             decoration: BoxDecoration(
// // //               shape: BoxShape.circle,
// // //               border: Border.all(
// // //                 color: selected ? Colors.white : AppColors.textMuted,
// // //                 width: 1.5,
// // //               ),
// // //             ),
// // //             child: selected
// // //                 ? const Center(
// // //                     child: CircleAvatar(
// // //                       radius: 3,
// // //                       backgroundColor: Colors.white,
// // //                     ),
// // //                   )
// // //                 : null,
// // //           ),
// // //           const SizedBox(width: 6),
// // //           Text(
// // //             label,
// // //             style: TextStyle(
// // //               fontSize: 13,
// // //               fontWeight: FontWeight.w600,
// // //               color: selected ? Colors.white : AppColors.textPrimary,
// // //             ),
// // //           ),
// // //         ],
// // //       ),
// // //     ),
// // //   );
// // // }
// // import 'package:flutter/material.dart';
// // import 'package:intl/intl.dart';
// // import 'package:vertical_living/services/quote/internalquoteapis.dart';
// // import 'package:vertical_living/theme/app_colors.dart';
// // import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/common_materials_section.dart';
// // import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/footer_bar.dart';
// // import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/furniture_block_card.dart';
// // import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/internalqoutemodels.dart';

// // /// Quote Detail Screen — mirrors React InternalQuoteEntrySingle (Images 3-6)
// // class QuoteDetailScreen extends StatefulWidget {
// //   final String organizationId;
// //   final String quoteId;

// //   const QuoteDetailScreen({
// //     super.key,
// //     required this.organizationId,
// //     required this.quoteId,
// //   });

// //   @override
// //   State<QuoteDetailScreen> createState() => _QuoteDetailScreenState();
// // }

// // class _QuoteDetailScreenState extends State<QuoteDetailScreen> {
// //   QuoteDetail? _quote;
// //   bool _loading = true;
// //   String? _error;
// //   bool _saving = false;

// //   List<FurnitureBlock> _furnitures = [];
// //   List<SimpleItemRow> _commonMaterials = [];
// //   double _globalTransportation = 0;
// //   double _globalProfitPercent = 0;
// //   double _commonProfitOverride = 0;

// //   final _rupee = NumberFormat.currency(
// //     locale: 'en_IN',
// //     symbol: '₹',
// //     decimalDigits: 0,
// //   );

// //   @override
// //   void initState() {
// //     super.initState();
// //     _load();
// //   }

// //   Future<void> _load() async {
// //     setState(() {
// //       _loading = true;
// //       _error = null;
// //     });
// //     final res = await InternalQuoteGenerateService.getSingleQuote(
// //       id: widget.quoteId,
// //     );
// //     if (!mounted) return;
// //     if (res.success && res.data != null) {
// //       final detail = QuoteDetail.fromJson(res.data!['quote'] ?? res.data!);
// //       setState(() {
// //         _quote = detail;
// //         _furnitures = detail.furnitures;
// //         _commonMaterials = detail.commonMaterials.isEmpty
// //             ? [_emptySimpleItem()]
// //             : detail.commonMaterials;
// //         _globalTransportation = detail.globalTransportation;
// //         _globalProfitPercent = detail.globalProfitPercent;
// //         _commonProfitOverride = detail.commonProfitOverride;
// //         _loading = false;
// //       });
// //     } else {
// //       setState(() {
// //         _error = res.message;
// //         _loading = false;
// //       });
// //     }
// //   }

// //   SimpleItemRow _emptySimpleItem() => const SimpleItemRow();

// //   double get _furnitureTotal =>
// //       _furnitures.fold(0.0, (s, f) => s + (f.totals.furnitureTotal));

// //   double get _commonTotal =>
// //       _commonMaterials.fold(0.0, (s, i) => s + i.rowTotal);

// //   double get _grandTotal =>
// //       _furnitures.isEmpty ? 0 : _furnitureTotal + _commonTotal;

// //   Future<void> _save() async {
// //     if (_quote == null) return;
// //     setState(() => _saving = true);

// //     final furnituresPayload = _furnitures
// //         .map(
// //           (f) => {
// //             'furnitureName': f.furnitureName,
// //             'dimention': {
// //               'height': f.height,
// //               'width': f.width,
// //               'depth': f.depth,
// //             },
// //             'furnitureProfit': f.furnitureProfit,
// //             'coreMaterials': f.coreMaterials.map((c) => c.toJson()).toList(),
// //             'fittingsAndAccessories': f.fittingsAndAccessories
// //                 .where((i) => i.itemName.isNotEmpty || i.cost > 0)
// //                 .map((i) => i.toJson())
// //                 .toList(),
// //             'glues': f.glues
// //                 .where((i) => i.itemName.isNotEmpty || i.cost > 0)
// //                 .map((i) => i.toJson())
// //                 .toList(),
// //             'nonBrandMaterials': f.nonBrandMaterials
// //                 .where((i) => i.itemName.isNotEmpty || i.cost > 0)
// //                 .map((i) => i.toJson())
// //                 .toList(),
// //             'coreMaterialsTotal': f.totals.core,
// //             'fittingsAndAccessoriesTotal': f.totals.fittings,
// //             'gluesTotal': f.totals.glues,
// //             'nonBrandMaterialsTotal': f?.totals.nbms,
// //             'furnitureTotal': f.totals.furnitureTotal,
// //             'typeOfWork': f.typeOfWork,
// //             'typeOfNonModularWork': f.typeOfNonModularWork,
// //             'works': f.works
// //                 .where((w) => w.workName.isNotEmpty)
// //                 .map((w) => w.toJson())
// //                 .toList(),
// //           },
// //         )
// //         .toList();

// //     final validCommon = _commonMaterials
// //         .where(
// //           (i) => i.brandId.isNotEmpty || (i.itemName.isNotEmpty && i.cost > 0),
// //         )
// //         .map((i) => i.toJson())
// //         .toList();

// //     final res = await InternalQuoteGenerateService.editQuote(
// //       organizationId: widget.organizationId,
// //       projectId: _quote!.projectId,
// //       id: widget.quoteId,
// //       furnitures: furnituresPayload,
// //       commonMaterials: validCommon,
// //       grandTotal: _grandTotal,
// //       globalProfitPercent: _globalProfitPercent,
// //       notes: 'Updated via Flutter app',
// //     );

// //     if (!mounted) return;
// //     setState(() => _saving = false);
// //     if (res.success) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(
// //           content: const Text(
// //             'Quote saved successfully',
// //             style: TextStyle(fontFamily: 'Poppins', color: Colors.white),
// //           ),
// //           backgroundColor: AppColors.accentBlue,
// //         ),
// //       );
// //     } else {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(
// //           content: Text(
// //             res.message ?? 'Save failed',
// //             style: const TextStyle(fontFamily: 'Poppins'),
// //           ),
// //         ),
// //       );
// //     }
// //   }

// //   void _showAddProductModal() {
// //     showModalBottomSheet(
// //       context: context,
// //       isScrollControlled: true,
// //       backgroundColor: Colors.transparent,
// //       builder: (_) => _AddProductBottomSheet(
// //         onAdd: (name, typeOfWork, typeOfNonModularWork) {
// //           setState(() {
// //             _furnitures = [
// //               ..._furnitures,
// //               FurnitureBlock(
// //                 furnitureName: name,
// //                 typeOfWork: typeOfWork,
// //                 typeOfNonModularWork: typeOfNonModularWork,
// //                 coreMaterials: typeOfWork == 'modular'
// //                     ? [const CoreMaterialRow()]
// //                     : [],
// //                 fittingsAndAccessories: typeOfWork == 'modular'
// //                     ? [const SimpleItemRow()]
// //                     : [],
// //                 glues: typeOfWork == 'modular' ? [const SimpleItemRow()] : [],
// //                 nonBrandMaterials: typeOfWork == 'modular'
// //                     ? [const SimpleItemRow()]
// //                     : [],
// //                 works: typeOfWork == 'non-modular'
// //                     ? [NonModularWorkRow(workName: name)]
// //                     : [],
// //               ),
// //             ];
// //           });
// //         },
// //       ),
// //     );
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     if (_loading) {
// //       return Scaffold(
// //         backgroundColor: AppColors.bgMain,
// //         appBar: AppBar(
// //           backgroundColor: AppColors.bgSurface,
// //           foregroundColor: AppColors.textPrimary,
// //           elevation: 0,
// //           title: const Text(
// //             'Loading...',
// //             style: TextStyle(
// //               fontFamily: 'Poppins',
// //               fontWeight: FontWeight.w700,
// //               fontSize: 16,
// //               color: AppColors.textPrimary,
// //             ),
// //           ),
// //         ),
// //         body: const Center(
// //           child: CircularProgressIndicator(color: AppColors.accentBlue),
// //         ),
// //       );
// //     }
// //     if (_error != null) {
// //       return Scaffold(
// //         backgroundColor: AppColors.bgMain,
// //         body: Center(
// //           child: Padding(
// //             padding: const EdgeInsets.all(24),
// //             child: Column(
// //               mainAxisAlignment: MainAxisAlignment.center,
// //               children: [
// //                 const Icon(
// //                   Icons.error_outline,
// //                   color: AppColors.textMuted,
// //                   size: 48,
// //                 ),
// //                 const SizedBox(height: 12),
// //                 Text(
// //                   _error!,
// //                   textAlign: TextAlign.center,
// //                   style: const TextStyle(
// //                     fontFamily: 'Poppins',
// //                     fontSize: 13,
// //                     color: AppColors.textSecond,
// //                   ),
// //                 ),
// //                 const SizedBox(height: 16),
// //                 ElevatedButton(
// //                   onPressed: _load,
// //                   style: ElevatedButton.styleFrom(
// //                     backgroundColor: AppColors.accentBlue,
// //                   ),
// //                   child: const Text(
// //                     'Retry',
// //                     style: TextStyle(
// //                       fontFamily: 'Poppins',
// //                       color: Colors.white,
// //                     ),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ),
// //       );
// //     }

// //     return Scaffold(
// //       backgroundColor: AppColors.bgMain,
// //       appBar: _buildAppBar(),
// //       body: Column(
// //         children: [
// //           Expanded(
// //             child: _furnitures.isEmpty ? _buildEmpty() : _buildContent(),
// //           ),
// //           // Footer bar — always visible
// //           FooterBar(
// //             globalTransportation: _globalTransportation,
// //             globalProfitPercent: _globalProfitPercent,
// //             saving: _saving,
// //             grandTotal: _grandTotal,
// //             onTransportChanged: (v) =>
// //                 setState(() => _globalTransportation = v),
// //             onProfitChanged: (v) => setState(() {
// //               _globalProfitPercent = v;
// //               _commonProfitOverride = v;
// //             }),
// //             onSave: _save,
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   AppBar _buildAppBar() => AppBar(
// //     backgroundColor: AppColors.bgSurface,
// //     foregroundColor: AppColors.textPrimary,
// //     elevation: 0,
// //     leadingWidth: 48,
// //     titleSpacing: 0,
// //     leading: IconButton(
// //       icon: Container(
// //         padding: const EdgeInsets.all(6),
// //         decoration: BoxDecoration(
// //           border: Border.all(color: AppColors.bgItem),
// //           borderRadius: BorderRadius.circular(10),
// //         ),
// //         child: const Icon(
// //           Icons.arrow_back,
// //           size: 18,
// //           color: AppColors.textPrimary,
// //         ),
// //       ),
// //       onPressed: () => Navigator.pop(context),
// //     ),
// //     title: Column(
// //       mainAxisSize: MainAxisSize.min,
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         Text(
// //           _quote?.mainQuoteName ?? '',
// //           maxLines: 1,
// //           overflow: TextOverflow.ellipsis,
// //           style: const TextStyle(
// //             fontFamily: 'Poppins',
// //             fontWeight: FontWeight.w700,
// //             fontSize: 15,
// //             color: AppColors.textPrimary,
// //           ),
// //         ),
// //         Text(
// //           '${_quote?.projectName ?? ''} • ${_quote?.quoteNo ?? ''}',
// //           maxLines: 1,
// //           overflow: TextOverflow.ellipsis,
// //           style: const TextStyle(
// //             fontFamily: 'Poppins',
// //             fontSize: 10,
// //             color: AppColors.textMuted,
// //             fontWeight: FontWeight.w500,
// //           ),
// //         ),
// //       ],
// //     ),
// //     actions: [
// //       // Grand Total chip
// //       if (_furnitures.isNotEmpty)
// //         Container(
// //           margin: const EdgeInsets.only(right: 8),
// //           padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
// //           decoration: BoxDecoration(
// //             color: AppColors.bgItem,
// //             borderRadius: BorderRadius.circular(20),
// //             border: Border.all(color: AppColors.accentBlue.withOpacity(0.25)),
// //           ),
// //           child: Column(
// //             mainAxisSize: MainAxisSize.min,
// //             children: [
// //               const Text(
// //                 'Grand Total',
// //                 style: TextStyle(
// //                   fontFamily: 'Poppins',
// //                   fontSize: 8,
// //                   color: AppColors.textMuted,
// //                   fontWeight: FontWeight.w600,
// //                 ),
// //               ),
// //               Text(
// //                 _rupee.format(_grandTotal),
// //                 style: const TextStyle(
// //                   fontFamily: 'Poppins',
// //                   fontSize: 12,
// //                   fontWeight: FontWeight.w700,
// //                   color: AppColors.textPrimary,
// //                 ),
// //               ),
// //             ],
// //           ),
// //         ),
// //       // Saving indicator
// //       if (_saving)
// //         const Padding(
// //           padding: EdgeInsets.only(right: 12),
// //           child: Center(
// //             child: SizedBox(
// //               width: 16,
// //               height: 16,
// //               child: CircularProgressIndicator(
// //                 strokeWidth: 2,
// //                 color: AppColors.accentBlue,
// //               ),
// //             ),
// //           ),
// //         ),
// //       // Create button
// //       Padding(
// //         padding: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
// //         child: ElevatedButton.icon(
// //           onPressed: _showAddProductModal,
// //           style: ElevatedButton.styleFrom(
// //             backgroundColor: AppColors.accentBlue,
// //             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
// //             shape: RoundedRectangleBorder(
// //               borderRadius: BorderRadius.circular(10),
// //             ),
// //             elevation: 0,
// //           ),
// //           icon: const Icon(Icons.add, color: Colors.white, size: 16),
// //           label: const Text(
// //             'Create',
// //             style: TextStyle(
// //               fontFamily: 'Poppins',
// //               color: Colors.white,
// //               fontSize: 13,
// //               fontWeight: FontWeight.w600,
// //             ),
// //           ),
// //         ),
// //       ),
// //     ],
// //     bottom: PreferredSize(
// //       preferredSize: const Size.fromHeight(1),
// //       child: Container(height: 1, color: AppColors.bgItem),
// //     ),
// //   );

// //   Widget _buildEmpty() => Center(
// //     child: Padding(
// //       padding: const EdgeInsets.all(32),
// //       child: Column(
// //         mainAxisSize: MainAxisSize.min,
// //         mainAxisAlignment: MainAxisAlignment.center,
// //         children: [
// //           Container(
// //             padding: const EdgeInsets.all(28),
// //             decoration: BoxDecoration(
// //               gradient: AppColors.gradient,
// //               borderRadius: BorderRadius.circular(24),
// //             ),
// //             child: const Icon(
// //               Icons.inventory_2_outlined,
// //               color: Colors.white,
// //               size: 48,
// //             ),
// //           ),
// //           const SizedBox(height: 20),
// //           const Text(
// //             'No products yet',
// //             textAlign: TextAlign.center,
// //             style: TextStyle(
// //               fontFamily: 'Poppins',
// //               fontWeight: FontWeight.w700,
// //               fontSize: 17,
// //               color: AppColors.textPrimary,
// //             ),
// //           ),
// //           const SizedBox(height: 8),
// //           const Text(
// //             'Tap Create to start adding products or works',
// //             textAlign: TextAlign.center,
// //             style: TextStyle(
// //               fontFamily: 'Poppins',
// //               color: AppColors.textSecond,
// //               fontSize: 13,
// //             ),
// //           ),
// //           const SizedBox(height: 24),
// //           ElevatedButton.icon(
// //             onPressed: _showAddProductModal,
// //             style: ElevatedButton.styleFrom(
// //               backgroundColor: AppColors.accentBlue,
// //               padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
// //               shape: RoundedRectangleBorder(
// //                 borderRadius: BorderRadius.circular(12),
// //               ),
// //             ),
// //             icon: const Icon(Icons.add, color: Colors.white),
// //             label: const Text(
// //               'Create Product',
// //               style: TextStyle(
// //                 fontFamily: 'Poppins',
// //                 color: Colors.white,
// //                 fontWeight: FontWeight.w700,
// //                 fontSize: 14,
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     ),
// //   );

// //   Widget _buildContent() {
// //     return ListView(
// //       padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
// //       children: [
// //         // Furniture blocks
// //         ..._furnitures.asMap().entries.map((entry) {
// //           final i = entry.key;
// //           final furniture = entry.value;
// //           return FurnitureBlockCard(
// //             key: ValueKey('furniture_$i'),
// //             furniture: furniture,
// //             rupee: _rupee,
// //             onUpdate: (updated) {
// //               setState(() {
// //                 final list = [..._furnitures];
// //                 list[i] = updated;
// //                 _furnitures = list;
// //               });
// //             },
// //             onDuplicate: () {
// //               setState(() {
// //                 _furnitures = [..._furnitures, furniture];
// //               });
// //             },
// //             onRemove: () {
// //               setState(() {
// //                 final list = [..._furnitures];
// //                 list.removeAt(i);
// //                 _furnitures = list;
// //               });
// //             },
// //           );
// //         }),

// //         // Common materials section
// //         const SizedBox(height: 8),
// //         CommonMaterialsSection(
// //           rows: _commonMaterials,
// //           commonProfitOverride: _commonProfitOverride,
// //           rupee: _rupee,
// //           onRowsChanged: (rows) => setState(() => _commonMaterials = rows),
// //           onProfitOverrideChanged: (v) =>
// //               setState(() => _commonProfitOverride = v),
// //         ),
// //         const SizedBox(height: 16),
// //       ],
// //     );
// //   }
// // }

// // // ── Add Product Bottom Sheet (Image 7) ─────────────
// // class _AddProductBottomSheet extends StatefulWidget {
// //   final void Function(
// //     String name,
// //     String typeOfWork,
// //     String? typeOfNonModularWork,
// //   )
// //   onAdd;

// //   const _AddProductBottomSheet({required this.onAdd});

// //   @override
// //   State<_AddProductBottomSheet> createState() => _AddProductBottomSheetState();
// // }

// // class _AddProductBottomSheetState extends State<_AddProductBottomSheet> {
// //   final _nameCtrl = TextEditingController();
// //   String _typeOfWork = 'modular';
// //   String? _nonModularType;

// //   static const _nonModularOptions = [
// //     {'value': 'civil', 'label': 'Civil'},
// //     {'value': 'electrical', 'label': 'Electrical'},
// //     {'value': 'plumbing', 'label': 'Plumbing'},
// //   ];

// //   @override
// //   void dispose() {
// //     _nameCtrl.dispose();
// //     super.dispose();
// //   }

// //   void _submit() {
// //     if (_nameCtrl.text.trim().isEmpty) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(
// //           content: Text(
// //             'Please enter a name',
// //             style: TextStyle(fontFamily: 'Poppins'),
// //           ),
// //         ),
// //       );
// //       return;
// //     }
// //     if (_typeOfWork == 'non-modular' && _nonModularType == null) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(
// //           content: Text(
// //             'Please select work type',
// //             style: TextStyle(fontFamily: 'Poppins'),
// //           ),
// //         ),
// //       );
// //       return;
// //     }
// //     Navigator.pop(context);
// //     widget.onAdd(
// //       _nameCtrl.text.trim(),
// //       _typeOfWork,
// //       _typeOfWork == 'non-modular' ? _nonModularType : null,
// //     );
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     final isNonMod = _typeOfWork == 'non-modular';
// //     return Container(
// //       decoration: const BoxDecoration(
// //         color: AppColors.bgSurface,
// //         borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
// //       ),
// //       padding: EdgeInsets.fromLTRB(
// //         24,
// //         20,
// //         24,
// //         MediaQuery.of(context).viewInsets.bottom + 24,
// //       ),
// //       child: SingleChildScrollView(
// //         child: Column(
// //           mainAxisSize: MainAxisSize.min,
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             // Handle
// //             Center(
// //               child: Container(
// //                 width: 40,
// //                 height: 4,
// //                 decoration: BoxDecoration(
// //                   color: AppColors.bgItem,
// //                   borderRadius: BorderRadius.circular(2),
// //                 ),
// //               ),
// //             ),
// //             const SizedBox(height: 20),
// //             Text(
// //               isNonMod ? 'Add New Work' : 'Add New Product',
// //               style: const TextStyle(
// //                 fontFamily: 'Poppins',
// //                 fontWeight: FontWeight.w700,
// //                 fontSize: 17,
// //                 color: AppColors.textPrimary,
// //               ),
// //             ),
// //             const SizedBox(height: 16),
// //             // Name input
// //             TextField(
// //               controller: _nameCtrl,
// //               autofocus: true,
// //               style: const TextStyle(
// //                 fontFamily: 'Poppins',
// //                 fontSize: 14,
// //                 color: AppColors.textPrimary,
// //               ),
// //               decoration: InputDecoration(
// //                 hintText: isNonMod ? 'Enter Work Name' : 'Enter Product Name',
// //                 hintStyle: const TextStyle(
// //                   fontFamily: 'Poppins',
// //                   color: AppColors.textMuted,
// //                 ),
// //                 contentPadding: const EdgeInsets.symmetric(
// //                   horizontal: 14,
// //                   vertical: 12,
// //                 ),
// //                 border: OutlineInputBorder(
// //                   borderRadius: BorderRadius.circular(12),
// //                   borderSide: const BorderSide(color: AppColors.bgItem),
// //                 ),
// //                 enabledBorder: OutlineInputBorder(
// //                   borderRadius: BorderRadius.circular(12),
// //                   borderSide: const BorderSide(color: AppColors.bgItem),
// //                 ),
// //                 focusedBorder: OutlineInputBorder(
// //                   borderRadius: BorderRadius.circular(12),
// //                   borderSide: const BorderSide(
// //                     color: AppColors.accentBlue,
// //                     width: 1.5,
// //                   ),
// //                 ),
// //               ),
// //             ),
// //             const SizedBox(height: 16),
// //             // Radio options (Modular / Civil / Electrical / Plumbing)
// //             Wrap(
// //               spacing: 12,
// //               runSpacing: 8,
// //               children: [
// //                 _RadioChip(
// //                   label: 'Modular',
// //                   selected: _typeOfWork == 'modular',
// //                   onTap: () => setState(() {
// //                     _typeOfWork = 'modular';
// //                     _nonModularType = null;
// //                   }),
// //                 ),
// //                 ..._nonModularOptions.map(
// //                   (opt) => _RadioChip(
// //                     label: opt['label']!,
// //                     selected:
// //                         _typeOfWork == 'non-modular' &&
// //                         _nonModularType == opt['value'],
// //                     onTap: () => setState(() {
// //                       _typeOfWork = 'non-modular';
// //                       _nonModularType = opt['value'];
// //                     }),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //             const SizedBox(height: 24),
// //             // Buttons
// //             Row(
// //               children: [
// //                 Expanded(
// //                   child: OutlinedButton(
// //                     onPressed: () => Navigator.pop(context),
// //                     style: OutlinedButton.styleFrom(
// //                       padding: const EdgeInsets.symmetric(vertical: 14),
// //                       shape: RoundedRectangleBorder(
// //                         borderRadius: BorderRadius.circular(12),
// //                       ),
// //                       side: const BorderSide(color: AppColors.bgItem),
// //                     ),
// //                     child: const Text(
// //                       'Cancel',
// //                       style: TextStyle(
// //                         fontFamily: 'Poppins',
// //                         color: AppColors.textSecond,
// //                         fontWeight: FontWeight.w600,
// //                         fontSize: 14,
// //                       ),
// //                     ),
// //                   ),
// //                 ),
// //                 const SizedBox(width: 12),
// //                 Expanded(
// //                   child: ElevatedButton(
// //                     onPressed: _submit,
// //                     style: ElevatedButton.styleFrom(
// //                       backgroundColor: AppColors.accentBlue,
// //                       padding: const EdgeInsets.symmetric(vertical: 14),
// //                       shape: RoundedRectangleBorder(
// //                         borderRadius: BorderRadius.circular(12),
// //                       ),
// //                       elevation: 0,
// //                     ),
// //                     child: const Text(
// //                       'Create',
// //                       style: TextStyle(
// //                         fontFamily: 'Poppins',
// //                         color: Colors.white,
// //                         fontWeight: FontWeight.w700,
// //                         fontSize: 15,
// //                       ),
// //                     ),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }

// // class _RadioChip extends StatelessWidget {
// //   final String label;
// //   final bool selected;
// //   final VoidCallback onTap;

// //   const _RadioChip({
// //     required this.label,
// //     required this.selected,
// //     required this.onTap,
// //   });

// //   @override
// //   Widget build(BuildContext context) => GestureDetector(
// //     onTap: onTap,
// //     child: AnimatedContainer(
// //       duration: const Duration(milliseconds: 150),
// //       padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
// //       decoration: BoxDecoration(
// //         color: selected ? AppColors.accentBlue : AppColors.bgItem,
// //         borderRadius: BorderRadius.circular(24),
// //         border: Border.all(
// //           color: selected ? AppColors.accentBlue : AppColors.bgItem,
// //         ),
// //       ),
// //       child: Row(
// //         mainAxisSize: MainAxisSize.min,
// //         children: [
// //           Container(
// //             width: 14,
// //             height: 14,
// //             decoration: BoxDecoration(
// //               shape: BoxShape.circle,
// //               border: Border.all(
// //                 color: selected ? Colors.white : AppColors.textMuted,
// //                 width: 1.5,
// //               ),
// //             ),
// //             child: selected
// //                 ? const Center(
// //                     child: CircleAvatar(
// //                       radius: 3,
// //                       backgroundColor: Colors.white,
// //                     ),
// //                   )
// //                 : null,
// //           ),
// //           const SizedBox(width: 6),
// //           Text(
// //             label,
// //             style: TextStyle(
// //               fontFamily: 'Poppins',
// //               fontSize: 13,
// //               fontWeight: FontWeight.w600,
// //               color: selected ? Colors.white : AppColors.textPrimary,
// //             ),
// //           ),
// //         ],
// //       ),
// //     ),
// //   );
// // }
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:vertical_living/services/quote/internalquoteapis.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/common_materials_section.dart';
// import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/footer_bar.dart';
// import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/furniture_block_card.dart';
// import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/internalqoutemodels.dart';

// /// Quote Detail Screen — mirrors React InternalQuoteEntrySingle (Images 3-6)
// class QuoteDetailScreen extends StatefulWidget {
//   final String organizationId;
//   final String quoteId;

//   const QuoteDetailScreen({
//     super.key,
//     required this.organizationId,
//     required this.quoteId,
//   });

//   @override
//   State<QuoteDetailScreen> createState() => _QuoteDetailScreenState();
// }

// class _QuoteDetailScreenState extends State<QuoteDetailScreen> {
//   QuoteDetail? _quote;
//   bool _loading = true;
//   String? _error;
//   bool _saving = false;

//   List<FurnitureBlock> _furnitures = [];
//   List<SimpleItemRow> _commonMaterials = [];
//   double _globalTransportation = 0;
//   double _globalProfitPercent = 0;
//   double _commonProfitOverride = 0;

//   final _rupee = NumberFormat.currency(
//     locale: 'en_IN',
//     symbol: '₹',
//     decimalDigits: 0,
//   );

//   @override
//   void initState() {
//     super.initState();
//     _load();
//   }

//   Future<void> _load() async {
//     setState(() {
//       _loading = true;
//       _error = null;
//     });
//     final res = await InternalQuoteGenerateService.getSingleQuote(
//       id: widget.quoteId,
//     );
//     if (!mounted) return;
//     if (res.success && res.data != null) {
//       final detail = QuoteDetail.fromJson(res.data!['quote'] ?? res.data!);
//       setState(() {
//         _quote = detail;
//         _furnitures = detail.furnitures;
//         _commonMaterials = detail.commonMaterials.isEmpty
//             ? [_emptySimpleItem()]
//             : detail.commonMaterials;
//         _globalTransportation = detail.globalTransportation;
//         _globalProfitPercent = detail.globalProfitPercent;
//         _commonProfitOverride = detail.commonProfitOverride;
//         _loading = false;
//       });
//     } else {
//       setState(() {
//         _error = res.message;
//         _loading = false;
//       });
//     }
//   }

//   SimpleItemRow _emptySimpleItem() => const SimpleItemRow();

//   double get _furnitureTotal =>
//       _furnitures.fold(0.0, (s, f) => s + (f.totals.furnitureTotal));

//   double get _commonTotal =>
//       _commonMaterials.fold(0.0, (s, i) => s + i.rowTotal);

//   double get _grandTotal =>
//       _furnitures.isEmpty ? 0 : _furnitureTotal + _commonTotal;

//   Future<void> _save() async {
//     if (_quote == null) return;
//     setState(() => _saving = true);

//     final furnituresPayload = _furnitures
//         .map(
//           (f) => {
//             'furnitureName': f.furnitureName,
//             'dimention': {
//               'height': f.height,
//               'width': f.width,
//               'depth': f.depth,
//             },
//             'furnitureProfit': f.furnitureProfit,
//             'coreMaterials': f.coreMaterials.map((c) => c.toJson()).toList(),
//             'fittingsAndAccessories': f.fittingsAndAccessories
//                 .where((i) => i.itemName.isNotEmpty || i.cost > 0)
//                 .map((i) => i.toJson())
//                 .toList(),
//             'glues': f.glues
//                 .where((i) => i.itemName.isNotEmpty || i.cost > 0)
//                 .map((i) => i.toJson())
//                 .toList(),
//             'nonBrandMaterials': f.nonBrandMaterials
//                 .where((i) => i.itemName.isNotEmpty || i.cost > 0)
//                 .map((i) => i.toJson())
//                 .toList(),
//             'coreMaterialsTotal': f.totals.core,
//             'fittingsAndAccessoriesTotal': f.totals.fittings,
//             'gluesTotal': f.totals.glues,
//             'nonBrandMaterialsTotal': f.totals.nbms,
//             'furnitureTotal': f.totals.furnitureTotal,
//             'typeOfWork': f.typeOfWork,
//             'typeOfNonModularWork': f.typeOfNonModularWork,
//             'works': f.works
//                 .where((w) => w.workName.isNotEmpty)
//                 .map((w) => w.toJson())
//                 .toList(),
//           },
//         )
//         .toList();

//     final validCommon = _commonMaterials
//         .where(
//           (i) => i.brandId.isNotEmpty || (i.itemName.isNotEmpty && i.cost > 0),
//         )
//         .map((i) => i.toJson())
//         .toList();

//     debugPrint('SAVE projectId="${_quote!.projectId}"');
//     debugPrint('SAVE furnituresPayload=$furnituresPayload');
//     debugPrint('SAVE validCommon=$validCommon');

//     final res = await InternalQuoteGenerateService.editQuote(
//       organizationId: widget.organizationId,
//       projectId: _quote!.projectId,
//       id: widget.quoteId,
//       furnitures: furnituresPayload,
//       commonMaterials: validCommon,
//       grandTotal: _grandTotal,
//       globalProfitPercent: _globalProfitPercent,
//       notes: 'Updated via Flutter app',
//     );

//     if (!mounted) return;
//     setState(() => _saving = false);
//     if (res.success) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: const Text(
//             'Quote saved successfully',
//             style: TextStyle(fontFamily: 'Poppins', color: Colors.white),
//           ),
//           backgroundColor: AppColors.accentBlue,
//         ),
//       );
//     } else {
//       debugPrint(
//         'SAVE FAILED message="${res.message}" statusCode=${res.statusCode}',
//       );
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(
//             res.message ?? 'Save failed',
//             style: const TextStyle(fontFamily: 'Poppins'),
//           ),
//         ),
//       );
//     }
//   }

//   void _showAddProductModal() {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (_) => _AddProductBottomSheet(
//         onAdd: (name, typeOfWork, typeOfNonModularWork) {
//           setState(() {
//             _furnitures = [
//               ..._furnitures,
//               FurnitureBlock(
//                 furnitureName: name,
//                 typeOfWork: typeOfWork,
//                 typeOfNonModularWork: typeOfNonModularWork,
//                 coreMaterials: typeOfWork == 'modular'
//                     ? [const CoreMaterialRow()]
//                     : [],
//                 fittingsAndAccessories: typeOfWork == 'modular'
//                     ? [const SimpleItemRow()]
//                     : [],
//                 glues: typeOfWork == 'modular' ? [const SimpleItemRow()] : [],
//                 nonBrandMaterials: typeOfWork == 'modular'
//                     ? [const SimpleItemRow()]
//                     : [],
//                 works: typeOfWork == 'non-modular'
//                     ? [NonModularWorkRow(workName: name)]
//                     : [],
//               ),
//             ];
//           });
//         },
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (_loading) {
//       return Scaffold(
//         backgroundColor: AppColors.bgMain,
//         appBar: AppBar(
//           backgroundColor: AppColors.bgSurface,
//           foregroundColor: AppColors.textPrimary,
//           elevation: 0,
//           title: const Text(
//             'Loading...',
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontWeight: FontWeight.w700,
//               fontSize: 16,
//               color: AppColors.textPrimary,
//             ),
//           ),
//         ),
//         body: const Center(
//           child: CircularProgressIndicator(color: AppColors.accentBlue),
//         ),
//       );
//     }
//     if (_error != null) {
//       return Scaffold(
//         backgroundColor: AppColors.bgMain,
//         body: Center(
//           child: Padding(
//             padding: const EdgeInsets.all(24),
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 const Icon(
//                   Icons.error_outline,
//                   color: AppColors.textMuted,
//                   size: 48,
//                 ),
//                 const SizedBox(height: 12),
//                 Text(
//                   _error!,
//                   textAlign: TextAlign.center,
//                   style: const TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: 13,
//                     color: AppColors.textSecond,
//                   ),
//                 ),
//                 const SizedBox(height: 16),
//                 ElevatedButton(
//                   onPressed: _load,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: AppColors.accentBlue,
//                   ),
//                   child: const Text(
//                     'Retry',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       color: Colors.white,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       );
//     }

//     return Scaffold(
//       backgroundColor: AppColors.bgMain,
//       appBar: _buildAppBar(),
//       body: Column(
//         children: [
//           Expanded(
//             child: _furnitures.isEmpty ? _buildEmpty() : _buildContent(),
//           ),
//           // Footer bar — always visible
//           FooterBar(
//             globalTransportation: _globalTransportation,
//             globalProfitPercent: _globalProfitPercent,
//             saving: _saving,
//             grandTotal: _grandTotal,
//             onTransportChanged: (v) =>
//                 setState(() => _globalTransportation = v),
//             onProfitChanged: (v) => setState(() {
//               _globalProfitPercent = v;
//               _commonProfitOverride = v;
//             }),
//             onSave: _save,
//           ),
//         ],
//       ),
//     );
//   }

//   AppBar _buildAppBar() => AppBar(
//     backgroundColor: AppColors.bgSurface,
//     foregroundColor: AppColors.textPrimary,
//     elevation: 0,
//     leadingWidth: 48,
//     titleSpacing: 0,
//     leading: IconButton(
//       icon: Container(
//         padding: const EdgeInsets.all(6),
//         decoration: BoxDecoration(
//           border: Border.all(color: AppColors.bgItem),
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
//       mainAxisSize: MainAxisSize.min,
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           _quote?.mainQuoteName ?? '',
//           maxLines: 1,
//           overflow: TextOverflow.ellipsis,
//           style: const TextStyle(
//             fontFamily: 'Poppins',
//             fontWeight: FontWeight.w700,
//             fontSize: 15,
//             color: AppColors.textPrimary,
//           ),
//         ),
//         Text(
//           '${_quote?.projectName ?? ''} • ${_quote?.quoteNo ?? ''}',
//           maxLines: 1,
//           overflow: TextOverflow.ellipsis,
//           style: const TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: 10,
//             color: AppColors.textMuted,
//             fontWeight: FontWeight.w500,
//           ),
//         ),
//       ],
//     ),
//     actions: [
//       // Grand Total chip
//       if (_furnitures.isNotEmpty)
//         Container(
//           margin: const EdgeInsets.only(right: 8),
//           padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//           decoration: BoxDecoration(
//             color: AppColors.bgItem,
//             borderRadius: BorderRadius.circular(20),
//             border: Border.all(color: AppColors.accentBlue.withOpacity(0.25)),
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               const Text(
//                 'Grand Total',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 8,
//                   color: AppColors.textMuted,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//               Text(
//                 _rupee.format(_grandTotal),
//                 style: const TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 12,
//                   fontWeight: FontWeight.w700,
//                   color: AppColors.textPrimary,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       // Saving indicator
//       if (_saving)
//         const Padding(
//           padding: EdgeInsets.only(right: 12),
//           child: Center(
//             child: SizedBox(
//               width: 16,
//               height: 16,
//               child: CircularProgressIndicator(
//                 strokeWidth: 2,
//                 color: AppColors.accentBlue,
//               ),
//             ),
//           ),
//         ),
//       // Create button
//       Padding(
//         padding: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
//         child: ElevatedButton.icon(
//           onPressed: _showAddProductModal,
//           style: ElevatedButton.styleFrom(
//             backgroundColor: AppColors.accentBlue,
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(10),
//             ),
//             elevation: 0,
//           ),
//           icon: const Icon(Icons.add, color: Colors.white, size: 16),
//           label: const Text(
//             'Create',
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               color: Colors.white,
//               fontSize: 13,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ),
//       ),
//     ],
//     bottom: PreferredSize(
//       preferredSize: const Size.fromHeight(1),
//       child: Container(height: 1, color: AppColors.bgItem),
//     ),
//   );

//   Widget _buildEmpty() => Center(
//     child: Padding(
//       padding: const EdgeInsets.all(32),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Container(
//             padding: const EdgeInsets.all(28),
//             decoration: BoxDecoration(
//               gradient: AppColors.gradient,
//               borderRadius: BorderRadius.circular(24),
//             ),
//             child: const Icon(
//               Icons.inventory_2_outlined,
//               color: Colors.white,
//               size: 48,
//             ),
//           ),
//           const SizedBox(height: 20),
//           const Text(
//             'No products yet',
//             textAlign: TextAlign.center,
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontWeight: FontWeight.w700,
//               fontSize: 17,
//               color: AppColors.textPrimary,
//             ),
//           ),
//           const SizedBox(height: 8),
//           const Text(
//             'Tap Create to start adding products or works',
//             textAlign: TextAlign.center,
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               color: AppColors.textSecond,
//               fontSize: 13,
//             ),
//           ),
//           const SizedBox(height: 24),
//           ElevatedButton.icon(
//             onPressed: _showAddProductModal,
//             style: ElevatedButton.styleFrom(
//               backgroundColor: AppColors.accentBlue,
//               padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12),
//               ),
//             ),
//             icon: const Icon(Icons.add, color: Colors.white),
//             label: const Text(
//               'Create Product',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 color: Colors.white,
//                 fontWeight: FontWeight.w700,
//                 fontSize: 14,
//               ),
//             ),
//           ),
//         ],
//       ),
//     ),
//   );

//   Widget _buildContent() {
//     return ListView(
//       padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
//       children: [
//         // Furniture blocks
//         ..._furnitures.asMap().entries.map((entry) {
//           final i = entry.key;
//           final furniture = entry.value;
//           return FurnitureBlockCard(
//             key: ValueKey('furniture_$i'),
//             furniture: furniture,
//             rupee: _rupee,
//             onUpdate: (updated) {
//               setState(() {
//                 final list = [..._furnitures];
//                 list[i] = updated;
//                 _furnitures = list;
//               });
//             },
//             onDuplicate: () {
//               setState(() {
//                 _furnitures = [..._furnitures, furniture];
//               });
//             },
//             onRemove: () {
//               setState(() {
//                 final list = [..._furnitures];
//                 list.removeAt(i);
//                 _furnitures = list;
//               });
//             },
//           );
//         }),

//         // Common materials section
//         const SizedBox(height: 8),
//         CommonMaterialsSection(
//           rows: _commonMaterials,
//           commonProfitOverride: _commonProfitOverride,
//           rupee: _rupee,
//           onRowsChanged: (rows) => setState(() => _commonMaterials = rows),
//           onProfitOverrideChanged: (v) =>
//               setState(() => _commonProfitOverride = v),
//         ),
//         const SizedBox(height: 16),
//       ],
//     );
//   }
// }

// // ── Add Product Bottom Sheet (Image 7) ─────────────
// class _AddProductBottomSheet extends StatefulWidget {
//   final void Function(
//     String name,
//     String typeOfWork,
//     String? typeOfNonModularWork,
//   )
//   onAdd;

//   const _AddProductBottomSheet({required this.onAdd});

//   @override
//   State<_AddProductBottomSheet> createState() => _AddProductBottomSheetState();
// }

// class _AddProductBottomSheetState extends State<_AddProductBottomSheet> {
//   final _nameCtrl = TextEditingController();
//   String _typeOfWork = 'modular';
//   String? _nonModularType;

//   static const _nonModularOptions = [
//     {'value': 'civil', 'label': 'Civil'},
//     {'value': 'electrical', 'label': 'Electrical'},
//     {'value': 'plumbing', 'label': 'Plumbing'},
//   ];

//   @override
//   void dispose() {
//     _nameCtrl.dispose();
//     super.dispose();
//   }

//   void _submit() {
//     if (_nameCtrl.text.trim().isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text(
//             'Please enter a name',
//             style: TextStyle(fontFamily: 'Poppins'),
//           ),
//         ),
//       );
//       return;
//     }
//     if (_typeOfWork == 'non-modular' && _nonModularType == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text(
//             'Please select work type',
//             style: TextStyle(fontFamily: 'Poppins'),
//           ),
//         ),
//       );
//       return;
//     }
//     Navigator.pop(context);
//     widget.onAdd(
//       _nameCtrl.text.trim(),
//       _typeOfWork,
//       _typeOfWork == 'non-modular' ? _nonModularType : null,
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isNonMod = _typeOfWork == 'non-modular';
//     return Container(
//       decoration: const BoxDecoration(
//         color: AppColors.bgSurface,
//         borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
//       ),
//       padding: EdgeInsets.fromLTRB(
//         24,
//         20,
//         24,
//         MediaQuery.of(context).viewInsets.bottom + 24,
//       ),
//       child: SingleChildScrollView(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Handle
//             Center(
//               child: Container(
//                 width: 40,
//                 height: 4,
//                 decoration: BoxDecoration(
//                   color: AppColors.bgItem,
//                   borderRadius: BorderRadius.circular(2),
//                 ),
//               ),
//             ),
//             const SizedBox(height: 20),
//             Text(
//               isNonMod ? 'Add New Work' : 'Add New Product',
//               style: const TextStyle(
//                 fontFamily: 'Poppins',
//                 fontWeight: FontWeight.w700,
//                 fontSize: 17,
//                 color: AppColors.textPrimary,
//               ),
//             ),
//             const SizedBox(height: 16),
//             // Name input
//             TextField(
//               controller: _nameCtrl,
//               autofocus: true,
//               style: const TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 14,
//                 color: AppColors.textPrimary,
//               ),
//               decoration: InputDecoration(
//                 hintText: isNonMod ? 'Enter Work Name' : 'Enter Product Name',
//                 hintStyle: const TextStyle(
//                   fontFamily: 'Poppins',
//                   color: AppColors.textMuted,
//                 ),
//                 contentPadding: const EdgeInsets.symmetric(
//                   horizontal: 14,
//                   vertical: 12,
//                 ),
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(12),
//                   borderSide: const BorderSide(color: AppColors.bgItem),
//                 ),
//                 enabledBorder: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(12),
//                   borderSide: const BorderSide(color: AppColors.bgItem),
//                 ),
//                 focusedBorder: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(12),
//                   borderSide: const BorderSide(
//                     color: AppColors.accentBlue,
//                     width: 1.5,
//                   ),
//                 ),
//               ),
//             ),
//             const SizedBox(height: 16),
//             // Radio options (Modular / Civil / Electrical / Plumbing)
//             Wrap(
//               spacing: 12,
//               runSpacing: 8,
//               children: [
//                 _RadioChip(
//                   label: 'Modular',
//                   selected: _typeOfWork == 'modular',
//                   onTap: () => setState(() {
//                     _typeOfWork = 'modular';
//                     _nonModularType = null;
//                   }),
//                 ),
//                 ..._nonModularOptions.map(
//                   (opt) => _RadioChip(
//                     label: opt['label']!,
//                     selected:
//                         _typeOfWork == 'non-modular' &&
//                         _nonModularType == opt['value'],
//                     onTap: () => setState(() {
//                       _typeOfWork = 'non-modular';
//                       _nonModularType = opt['value'];
//                     }),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 24),
//             // Buttons
//             Row(
//               children: [
//                 Expanded(
//                   child: OutlinedButton(
//                     onPressed: () => Navigator.pop(context),
//                     style: OutlinedButton.styleFrom(
//                       padding: const EdgeInsets.symmetric(vertical: 14),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       side: const BorderSide(color: AppColors.bgItem),
//                     ),
//                     child: const Text(
//                       'Cancel',
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         color: AppColors.textSecond,
//                         fontWeight: FontWeight.w600,
//                         fontSize: 14,
//                       ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: ElevatedButton(
//                     onPressed: _submit,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: AppColors.accentBlue,
//                       padding: const EdgeInsets.symmetric(vertical: 14),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       elevation: 0,
//                     ),
//                     child: const Text(
//                       'Create',
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         color: Colors.white,
//                         fontWeight: FontWeight.w700,
//                         fontSize: 15,
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _RadioChip extends StatelessWidget {
//   final String label;
//   final bool selected;
//   final VoidCallback onTap;

//   const _RadioChip({
//     required this.label,
//     required this.selected,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) => GestureDetector(
//     onTap: onTap,
//     child: AnimatedContainer(
//       duration: const Duration(milliseconds: 150),
//       padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
//       decoration: BoxDecoration(
//         color: selected ? AppColors.accentBlue : AppColors.bgItem,
//         borderRadius: BorderRadius.circular(24),
//         border: Border.all(
//           color: selected ? AppColors.accentBlue : AppColors.bgItem,
//         ),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Container(
//             width: 14,
//             height: 14,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               border: Border.all(
//                 color: selected ? Colors.white : AppColors.textMuted,
//                 width: 1.5,
//               ),
//             ),
//             child: selected
//                 ? const Center(
//                     child: CircleAvatar(
//                       radius: 3,
//                       backgroundColor: Colors.white,
//                     ),
//                   )
//                 : null,
//           ),
//           const SizedBox(width: 6),
//           Text(
//             label,
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: 13,
//               fontWeight: FontWeight.w600,
//               color: selected ? Colors.white : AppColors.textPrimary,
//             ),
//           ),
//         ],
//       ),
//     ),
//   );
// }
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/services/quote/internalquoteapis.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/common_materials_section.dart';
import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/footer_bar.dart';
import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/furniture_block_card.dart';
import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/internalqoutemodels.dart';
import 'dart:convert';

/// Quote Detail Screen — mirrors React InternalQuoteEntrySingle (Images 3-6)
class QuoteDetailScreen extends StatefulWidget {
  final String organizationId;
  final String quoteId;

  const QuoteDetailScreen({
    super.key,
    required this.organizationId,
    required this.quoteId,
  });

  @override
  State<QuoteDetailScreen> createState() => _QuoteDetailScreenState();
}

class _QuoteDetailScreenState extends State<QuoteDetailScreen> {
  QuoteDetail? _quote;
  bool _loading = true;
  String? _error;
  bool _saving = false;

  List<FurnitureBlock> _furnitures = [];
  List<SimpleItemRow> _commonMaterials = [];
  double _globalTransportation = 0;
  double _globalProfitPercent = 0;
  double _commonProfitOverride = 0;

  final _rupee = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final res = await InternalQuoteGenerateService.getSingleQuote(
      id: widget.quoteId,
    );
    if (!mounted) return;
    if (res.success && res.data != null) {
      final detail = QuoteDetail.fromJson(res.data!['quote'] ?? res.data!);
      setState(() {
        _quote = detail;
        _furnitures = detail.furnitures;
        _commonMaterials = detail.commonMaterials.isEmpty
            ? [_emptySimpleItem()]
            : detail.commonMaterials;
        _globalTransportation = detail.globalTransportation;
        _globalProfitPercent = detail.globalProfitPercent;
        _commonProfitOverride = detail.commonProfitOverride;
        _loading = false;
      });
    } else {
      setState(() {
        _error = res.message;
        _loading = false;
      });
    }
  }

  SimpleItemRow _emptySimpleItem() => const SimpleItemRow();

  double get _furnitureTotal =>
      _furnitures.fold(0.0, (s, f) => s + (f.totals.furnitureTotal));

  double get _commonTotal =>
      _commonMaterials.fold(0.0, (s, i) => s + i.rowTotal);

  double get _grandTotal =>
      _furnitures.isEmpty ? 0 : _furnitureTotal + _commonTotal;

  Future<void> _save() async {
    if (_quote == null) return;
    setState(() => _saving = true);

    final furnituresPayload = _furnitures
        .map(
          (f) => {
            'furnitureName': f.furnitureName,
            'dimention': {
              'height': f.height,
              'width': f.width,
              'depth': f.depth,
            },
            'furnitureProfit': f.furnitureProfit,
            'coreMaterials': f.coreMaterials.map((c) => c.toJson()).toList(),
            'fittingsAndAccessories': f.fittingsAndAccessories
                .where((i) => i.itemName.isNotEmpty || i.cost > 0)
                .map((i) => i.toJson())
                .toList(),
            'glues': f.glues
                .where((i) => i.itemName.isNotEmpty || i.cost > 0)
                .map((i) => i.toJson())
                .toList(),
            'nonBrandMaterials': f.nonBrandMaterials
                .where((i) => i.itemName.isNotEmpty || i.cost > 0)
                .map((i) => i.toJson())
                .toList(),
            'coreMaterialsTotal': f.totals.core,
            'fittingsAndAccessoriesTotal': f.totals.fittings,
            'gluesTotal': f.totals.glues,
            'nonBrandMaterialsTotal': f.totals.nbms,
            'furnitureTotal': f.totals.furnitureTotal,
            'typeOfWork': f.typeOfWork,
            'typeOfNonModularWork': f.typeOfNonModularWork,
            'works': f.works
                .where((w) => w.workName.isNotEmpty)
                .map((w) => w.toJson())
                .toList(),
          },
        )
        .toList();

    final validCommon = _commonMaterials
        .where(
          (i) => i.brandId.isNotEmpty || (i.itemName.isNotEmpty && i.cost > 0),
        )
        .map((i) => i.toJson())
        .toList();

    debugPrint('SAVE projectId="${_quote!.projectId}"');
    debugPrint('SAVE furnituresPayload=$furnituresPayload');
    debugPrint('SAVE validCommon=$validCommon');

    try {
      final res = await InternalQuoteGenerateService.editQuote(
        organizationId: widget.organizationId,
        projectId: _quote!.projectId,
        id: widget.quoteId,
        furnitures: furnituresPayload,
        commonMaterials: validCommon,
        grandTotal: _grandTotal,
        globalProfitPercent: _globalProfitPercent,
        notes: 'Updated via Flutter app',
      );

      if (!mounted) return;
      setState(() => _saving = false);
      if (res.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Quote saved successfully',
              style: TextStyle(fontFamily: 'Poppins', color: Colors.white),
            ),
            backgroundColor: AppColors.accentBlue,
          ),
        );
      } else {
        debugPrint(
          'SAVE FAILED message="${res.message}" statusCode=${res.statusCode}',
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              res.message ?? 'Save failed',
              style: const TextStyle(fontFamily: 'Poppins'),
            ),
          ),
        );
      }
    } catch (e, st) {
      // This catch is temporary instrumentation — it surfaces the REAL
      // client-side exception that editQuote's own catch block is masking
      // behind the generic "Internal server error" / statusCode=0 message.
      debugPrint('SAVE THREW: ${e.runtimeType}: $e');
      debugPrint('SAVE STACK: $st');
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Save threw: $e',
            style: const TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
    }
  }

  void _showAddProductModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddProductBottomSheet(
        onAdd: (name, typeOfWork, typeOfNonModularWork) {
          setState(() {
            _furnitures = [
              ..._furnitures,
              FurnitureBlock(
                furnitureName: name,
                typeOfWork: typeOfWork,
                typeOfNonModularWork: typeOfNonModularWork,
                coreMaterials: typeOfWork == 'modular'
                    ? [const CoreMaterialRow()]
                    : [],
                fittingsAndAccessories: typeOfWork == 'modular'
                    ? [const SimpleItemRow()]
                    : [],
                glues: typeOfWork == 'modular' ? [const SimpleItemRow()] : [],
                nonBrandMaterials: typeOfWork == 'modular'
                    ? [const SimpleItemRow()]
                    : [],
                works: typeOfWork == 'non-modular'
                    ? [NonModularWorkRow(workName: name)]
                    : [],
              ),
            ];
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        backgroundColor: AppColors.bgMain,
        appBar: AppBar(
          backgroundColor: AppColors.bgSurface,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
          title: const Text(
            'Loading...',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.accentBlue),
        ),
      );
    }
    if (_error != null) {
      return Scaffold(
        backgroundColor: AppColors.bgMain,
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
                  onPressed: _load,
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

    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: _furnitures.isEmpty ? _buildEmpty() : _buildContent(),
          ),
          // Footer bar — always visible
          FooterBar(
            globalTransportation: _globalTransportation,
            globalProfitPercent: _globalProfitPercent,
            saving: _saving,
            grandTotal: _grandTotal,
            onTransportChanged: (v) =>
                setState(() => _globalTransportation = v),
            onProfitChanged: (v) => setState(() {
              _globalProfitPercent = v;
              _commonProfitOverride = v;
            }),
            onSave: _save,
          ),
        ],
      ),
    );
  }

  AppBar _buildAppBar() => AppBar(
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
          _quote?.mainQuoteName ?? '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
            fontSize: 15,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          '${_quote?.projectName ?? ''} • ${_quote?.quoteNo ?? ''}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 10,
            color: AppColors.textMuted,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    ),
    actions: [
      // Grand Total chip
      if (_furnitures.isNotEmpty)
        Container(
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.bgItem,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.accentBlue.withOpacity(0.25)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Grand Total',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 8,
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                _rupee.format(_grandTotal),
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      // Saving indicator
      if (_saving)
        const Padding(
          padding: EdgeInsets.only(right: 12),
          child: Center(
            child: SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.accentBlue,
              ),
            ),
          ),
        ),
      // Create button
      Padding(
        padding: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
        child: ElevatedButton.icon(
          onPressed: _showAddProductModal,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.accentBlue,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            elevation: 0,
          ),
          icon: const Icon(Icons.add, color: Colors.white, size: 16),
          label: const Text(
            'Create',
            style: TextStyle(
              fontFamily: 'Poppins',
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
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

  Widget _buildEmpty() => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              gradient: AppColors.gradient,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
              color: Colors.white,
              size: 48,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'No products yet',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w700,
              fontSize: 17,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tap Create to start adding products or works',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Poppins',
              color: AppColors.textSecond,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _showAddProductModal,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentBlue,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text(
              'Create Product',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _buildContent() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      children: [
        // Furniture blocks
        ..._furnitures.asMap().entries.map((entry) {
          final i = entry.key;
          final furniture = entry.value;
          return FurnitureBlockCard(
            key: ValueKey('furniture_$i'),
            furniture: furniture,
            rupee: _rupee,
            onUpdate: (updated) {
              setState(() {
                final list = [..._furnitures];
                list[i] = updated;
                _furnitures = list;
              });
            },
            onDuplicate: () {
              setState(() {
                _furnitures = [..._furnitures, furniture];
              });
            },
            onRemove: () {
              setState(() {
                final list = [..._furnitures];
                list.removeAt(i);
                _furnitures = list;
              });
            },
          );
        }),

        // Common materials section
        const SizedBox(height: 8),
        CommonMaterialsSection(
          rows: _commonMaterials,
          commonProfitOverride: _commonProfitOverride,
          rupee: _rupee,
          onRowsChanged: (rows) => setState(() => _commonMaterials = rows),
          onProfitOverrideChanged: (v) =>
              setState(() => _commonProfitOverride = v),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

// ── Add Product Bottom Sheet (Image 7) ─────────────
class _AddProductBottomSheet extends StatefulWidget {
  final void Function(
    String name,
    String typeOfWork,
    String? typeOfNonModularWork,
  )
  onAdd;

  const _AddProductBottomSheet({required this.onAdd});

  @override
  State<_AddProductBottomSheet> createState() => _AddProductBottomSheetState();
}

class _AddProductBottomSheetState extends State<_AddProductBottomSheet> {
  final _nameCtrl = TextEditingController();
  String _typeOfWork = 'modular';
  String? _nonModularType;

  static const _nonModularOptions = [
    {'value': 'civil', 'label': 'Civil'},
    {'value': 'electrical', 'label': 'Electrical'},
    {'value': 'plumbing', 'label': 'Plumbing'},
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter a name',
            style: TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
      return;
    }
    if (_typeOfWork == 'non-modular' && _nonModularType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select work type',
            style: TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
      return;
    }
    Navigator.pop(context);
    widget.onAdd(
      _nameCtrl.text.trim(),
      _typeOfWork,
      _typeOfWork == 'non-modular' ? _nonModularType : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isNonMod = _typeOfWork == 'non-modular';
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
        24,
        20,
        24,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.bgItem,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              isNonMod ? 'Add New Work' : 'Add New Product',
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                fontSize: 17,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            // Name input
            TextField(
              controller: _nameCtrl,
              autofocus: true,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                color: AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: isNonMod ? 'Enter Work Name' : 'Enter Product Name',
                hintStyle: const TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.textMuted,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.bgItem),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.bgItem),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.accentBlue,
                    width: 1.5,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Radio options (Modular / Civil / Electrical / Plumbing)
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                _RadioChip(
                  label: 'Modular',
                  selected: _typeOfWork == 'modular',
                  onTap: () => setState(() {
                    _typeOfWork = 'modular';
                    _nonModularType = null;
                  }),
                ),
                ..._nonModularOptions.map(
                  (opt) => _RadioChip(
                    label: opt['label']!,
                    selected:
                        _typeOfWork == 'non-modular' &&
                        _nonModularType == opt['value'],
                    onTap: () => setState(() {
                      _typeOfWork = 'non-modular';
                      _nonModularType = opt['value'];
                    }),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      side: const BorderSide(color: AppColors.bgItem),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: AppColors.textSecond,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentBlue,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Create',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RadioChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RadioChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: selected ? AppColors.accentBlue : AppColors.bgItem,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: selected ? AppColors.accentBlue : AppColors.bgItem,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? Colors.white : AppColors.textMuted,
                width: 1.5,
              ),
            ),
            child: selected
                ? const Center(
                    child: CircleAvatar(
                      radius: 3,
                      backgroundColor: Colors.white,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    ),
  );
}
