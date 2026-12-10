// // import 'package:flutter/material.dart';
// // import 'package:intl/intl.dart';
// // import 'package:vertical_living/services/quote/client_quote_apis.dart';
// // import 'package:vertical_living/theme/app_colors.dart';

// // // ─── Constants ─────────────────────────────────────────────────────────────────

// // const _kSuccess = Color(0xFF22C55E);
// // const _kError = Color(0xFFEF4444);
// // const _kWarning = Color(0xFFF97316);
// // const _kDivider = Color(0xFFE2E8F0);

// // // ─── Default Quote Texts ───────────────────────────────────────────────────────

// // class _DefaultQuoteTexts {
// //   static const included = '''• Modular Furniture (As per Approved Design)
// //   Supply and installation of modular furniture strictly as per the final approved designs, layouts, dimensions, and specifications.

// // • Materials & Hardware (As Specified in the Quote)
// //   Quality raw materials including boards/plywood, laminates/finishes, and premium hardware as mentioned in this quotation by brand, model, thickness, and finish.

// // • Factory Finish & Edge Banding (2mm Standard Finish)
// //   Professional factory finish with 2mm edge banding as part of the standard manufacturing process for the selected materials and finishes.''';

// //   static const excluded =
// //       '''• Electrical, Plumbing, Painting & Civil Works (Unless Specifically Quoted)
// //   Electrical works, plumbing works, painting, wall cutting/chasing, patchwork, plastering, and any other civil modifications are not included unless they are specifically mentioned in this quotation.

// // • Appliances, Lights & Loose Accessories
// //   Appliances, lights, fixtures, decorative fittings, and loose accessories are not included unless explicitly specified in the quotation.

// // • Debris Removal, Permissions & Third-Party Charges
// //   Debris removal, waste disposal, building permissions, society or association charges, parking or loading fees, lift usage charges, and any third-party coordination or approvals are not included unless clearly mentioned in this quotation.''';

// //   static const free =
// //       '''Complimentary (Applicable for projects above ₹5,00,000):

// //   Electrical labour for open-wall wiring only
// //   Excludes wall cutting/chasing, plastering, patchwork, painting
// //   Excludes all electrical materials and accessories
// //   Subject to Complimentary Terms mentioned in Disclaimer''';

// //   static const terms = '''Vertical Living – PAYMENT TERMS
// // ------------------------------------------------------------
// // MILESTONE | AMOUNT | WORK INCLUDED
// // ◆ Booking Advance: INR 10,000 (fixed) (Site visit, discussion, proposal)
// // ◆ Design Approval: INR 15,000 (fixed) (2D/3D design, site measurement, BOQ)
// // ◆ Procurement: 80% of total (Material purchase, fabrication initiation)
// // ◆ Execution: 10% of total (Installation, finishing, electrical/plumbing)
// // ◆ Handover: 10% of total (Snag closure, cleaning, final handover)

// // PAYMENT TERMS AND CONDITIONS
// // ------------------------------------------------------------
// // • Delayed Payments: Interest of 2% per month applies after 5 working days.
// // • GST: Added as applicable by law.
// // • Forfeiture Clause: If next milestone is not paid within 7 days, previous fixed payments (INR 25,000) are forfeited.
// // • Legal Validity: Acceptance via digital/physical signature or email is enforceable under the IT Act, 2000.''';

// //   static const disclaimer = '''DISCLAIMER, PRELIMINARY ESTIMATE & CHANGE CONTROL
// // ------------------------------------------------------------
// // 1. PURPOSE OF PRELIMINARY QUOTES: Any rough estimate or sqft-based pricing is shared solely to help the Client assess budget feasibility.
// // 2. INDICATIVE NATURE OF QUOTES: Rates shared without complete inputs are only indicative and not binding.
// // 3. DESIGN FINALITY: All dimensions, finishes, and specifications are based on details approved at the time of quotation.
// // 4. SCOPE BOUNDARIES: Covers only explicitly mentioned items.
// // 5. MATERIAL & PRICE FLUCTUATIONS: Materials are subject to market availability and price changes.
// // 6. TIMELINE DEPENDENCIES: Estimates depend on timely approvals and site readiness.
// // 7. CLIENT APPROVALS: Approvals given via email, WhatsApp, or signature are final.
// // 8. SITE CONDITIONS: Hidden structural defects discovered during execution are out of scope.
// // 9. NO COMMITMENT: No price or timeline is locked until a detailed final quotation is formally approved.
// // 10. NO VERBAL COMMITMENTS: Only specifications recorded in writing within this document shall be binding.
// // 11. FORCE MAJEURE: The Company is not liable for delays caused by strikes, lockdowns, or natural calamities.''';
// // }

// // // ─── Helpers ───────────────────────────────────────────────────────────────────

// // double _resolveProductTotal(dynamic product, bool isNonModular) {
// //   final stored =
// //       double.tryParse((product['furnitureTotal'] ?? 0).toString()) ?? 0;
// //   if (stored > 0) return stored;
// //   if (!isNonModular) return stored;
// //   final works = product['works'] as List<dynamic>? ?? [];
// //   return works.fold<double>(
// //     0,
// //     (sum, w) =>
// //         sum + (double.tryParse((w['totalAmount'] ?? 0).toString()) ?? 0),
// //   );
// // }

// // bool _isNonModularProduct(dynamic product) {
// //   final raw =
// //       product['typeOfWork']?.toString().toLowerCase().replaceAll('-', '') ??
// //       'modular';
// //   return raw == 'nonmodular';
// // }

// // // ─── Template Type ─────────────────────────────────────────────────────────────

// // enum QuoteTemplateType {
// //   type1('Detailed Quote'),
// //   type2('Type 2'),
// //   type3('Type 3'),
// //   type4('Type 4');

// //   final String label;
// //   const QuoteTemplateType(this.label);
// // }

// // // ─── Main Page ─────────────────────────────────────────────────────────────────

// // class ClientQuoteDetailPage extends StatefulWidget {
// //   final String organizationId;
// //   final String quoteId;
// //   final String quoteName;
// //   final String quoteNo;

// //   const ClientQuoteDetailPage({
// //     super.key,
// //     required this.organizationId,
// //     required this.quoteId,
// //     required this.quoteName,
// //     required this.quoteNo,
// //   });

// //   @override
// //   State<ClientQuoteDetailPage> createState() => _ClientQuoteDetailPageState();
// // }

// // class _ClientQuoteDetailPageState extends State<ClientQuoteDetailPage> {
// //   Map<String, dynamic>? _quoteData;
// //   bool _isLoading = true;
// //   String? _error;

// //   QuoteTemplateType _templateType = QuoteTemplateType.type4;
// //   bool _showStats = false;

// //   bool _isSendingToPayment = false;
// //   bool _isCreatingOrder = false;
// //   bool _isGeneratingPdf = false;

// //   @override
// //   void initState() {
// //     super.initState();
// //     _fetchQuote();
// //   }

// //   Future<void> _fetchQuote() async {
// //     setState(() {
// //       _isLoading = true;
// //       _error = null;
// //     });
// //     try {
// //       final res = await ClientQuoteApis.getSingleClientQuote(
// //         widget.organizationId,
// //         widget.quoteId,
// //       );
// //       final raw = res is Map<String, dynamic> ? res : <String, dynamic>{};
// //       final data = raw['data'] ?? raw;
// //       setState(() {
// //         _quoteData = data as Map<String, dynamic>?;
// //         _isLoading = false;
// //       });
// //     } catch (e) {
// //       setState(() {
// //         _error = e.toString();
// //         _isLoading = false;
// //       });
// //     }
// //   }

// //   Future<void> _createOrderFromQuote() async {
// //     if (_isCreatingOrder) return;
// //     setState(() => _isCreatingOrder = true);
// //     try {
// //       await ClientQuoteApis.createOrderMaterial(widget.quoteId);
// //       if (mounted) _showSnack('Order created successfully', _kSuccess);
// //     } catch (e) {
// //       if (mounted) _showSnack('Order creation failed: $e', _kError);
// //     } finally {
// //       if (mounted) setState(() => _isCreatingOrder = false);
// //     }
// //   }

// //   Future<void> _sendToPayment() async {
// //     final confirmed = await _showConfirmDialog(
// //       title: 'Send to Payment',
// //       message: 'Are you sure you want to send this quote to payment stage?',
// //       confirmLabel: 'Send',
// //       confirmColor: _kSuccess,
// //     );
// //     if (!confirmed) return;
// //     setState(() => _isSendingToPayment = true);
// //     try {
// //       await ClientQuoteApis.storeToPaymentStage(
// //         widget.organizationId,
// //         widget.quoteId,
// //       );
// //       if (mounted) _showSnack('Quote sent to payment stage', _kSuccess);
// //     } catch (e) {
// //       if (mounted) _showSnack('Failed: $e', _kError);
// //     } finally {
// //       if (mounted) setState(() => _isSendingToPayment = false);
// //     }
// //   }

// //   Future<void> _generatePdf() async {
// //     setState(() => _isGeneratingPdf = true);
// //     try {
// //       final projectId = _quoteData?['projectId'] is Map
// //           ? (_quoteData!['projectId']['_id']?.toString() ?? '')
// //           : (_quoteData?['projectId']?.toString() ?? '');
// //       await ClientQuoteApis.generateClientQuotePdf(projectId, widget.quoteId);
// //       if (mounted) _showSnack('PDF generated successfully', _kSuccess);
// //     } catch (e) {
// //       if (mounted) _showSnack('PDF generation failed: $e', _kError);
// //     } finally {
// //       if (mounted) setState(() => _isGeneratingPdf = false);
// //     }
// //   }

// //   Future<bool> _showConfirmDialog({
// //     required String title,
// //     required String message,
// //     required String confirmLabel,
// //     required Color confirmColor,
// //   }) async {
// //     final result = await showDialog<bool>(
// //       context: context,
// //       builder: (ctx) => AlertDialog(
// //         backgroundColor: AppColors.bgSurface,
// //         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
// //         title: Text(
// //           title,
// //           style: const TextStyle(
// //             color: AppColors.textPrimary,
// //             fontSize: 16,
// //             fontWeight: FontWeight.w700,
// //           ),
// //         ),
// //         content: Text(
// //           message,
// //           style: const TextStyle(
// //             color: AppColors.textSecond,
// //             fontSize: 14,
// //             height: 1.5,
// //           ),
// //         ),
// //         actions: [
// //           TextButton(
// //             onPressed: () => Navigator.pop(ctx, false),
// //             child: const Text(
// //               'Cancel',
// //               style: TextStyle(color: AppColors.textSecond),
// //             ),
// //           ),
// //           ElevatedButton(
// //             onPressed: () => Navigator.pop(ctx, true),
// //             style: ElevatedButton.styleFrom(
// //               backgroundColor: confirmColor,
// //               elevation: 0,
// //               shape: RoundedRectangleBorder(
// //                 borderRadius: BorderRadius.circular(8),
// //               ),
// //             ),
// //             child: Text(
// //               confirmLabel,
// //               style: const TextStyle(color: Colors.white),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //     return result ?? false;
// //   }

// //   void _showSnack(String msg, Color color) {
// //     ScaffoldMessenger.of(context).showSnackBar(
// //       SnackBar(
// //         content: Text(msg),
// //         backgroundColor: color,
// //         behavior: SnackBarBehavior.floating,
// //       ),
// //     );
// //   }

// //   String _formatCurrency(dynamic val) {
// //     if (val == null) return '₹0';
// //     final num = double.tryParse(val.toString()) ?? 0;
// //     return NumberFormat.currency(
// //       locale: 'en_IN',
// //       symbol: '₹',
// //       decimalDigits: 0,
// //     ).format(num);
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       backgroundColor: AppColors.bgMain,
// //       body: Column(
// //         children: [
// //           _buildTopBar(),
// //           if (!_isLoading && _error == null) _buildActionBar(),
// //           Expanded(
// //             child: _isLoading
// //                 ? const Center(
// //                     child: CircularProgressIndicator(
// //                       color: AppColors.accentBlue,
// //                     ),
// //                   )
// //                 : _error != null
// //                 ? _buildErrorBody()
// //                 : _buildBody(),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildTopBar() {
// //     final totalCost = _quoteData?['grandTotal'] ?? _quoteData?['totalCost'];
// //     return Container(
// //       color: AppColors.bgSurface,
// //       child: SafeArea(
// //         bottom: false,
// //         child: Padding(
// //           padding: const EdgeInsets.fromLTRB(4, 6, 12, 10),
// //           child: Row(
// //             children: [
// //               IconButton(
// //                 onPressed: () => Navigator.pop(context),
// //                 icon: const Icon(
// //                   Icons.arrow_back_ios_new_rounded,
// //                   color: AppColors.textPrimary,
// //                   size: 18,
// //                 ),
// //                 padding: const EdgeInsets.all(8),
// //                 constraints: const BoxConstraints(),
// //               ),
// //               const SizedBox(width: 4),
// //               Expanded(
// //                 child: Column(
// //                   crossAxisAlignment: CrossAxisAlignment.start,
// //                   children: [
// //                     Text(
// //                       widget.quoteName,
// //                       style: const TextStyle(
// //                         color: AppColors.textPrimary,
// //                         fontSize: 15,
// //                         fontWeight: FontWeight.w700,
// //                       ),
// //                       maxLines: 1,
// //                       overflow: TextOverflow.ellipsis,
// //                     ),
// //                     Text(
// //                       'Quote: #${widget.quoteNo}',
// //                       style: const TextStyle(
// //                         color: AppColors.textSecond,
// //                         fontSize: 11,
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //               if (totalCost != null)
// //                 Container(
// //                   padding: const EdgeInsets.symmetric(
// //                     horizontal: 10,
// //                     vertical: 6,
// //                   ),
// //                   decoration: BoxDecoration(
// //                     color: _kSuccess.withOpacity(0.1),
// //                     borderRadius: BorderRadius.circular(8),
// //                     border: Border.all(color: _kSuccess.withOpacity(0.3)),
// //                   ),
// //                   child: Column(
// //                     crossAxisAlignment: CrossAxisAlignment.end,
// //                     children: [
// //                       Text(
// //                         'TOTAL',
// //                         style: TextStyle(
// //                           color: _kSuccess,
// //                           fontSize: 8,
// //                           fontWeight: FontWeight.w700,
// //                           letterSpacing: 0.5,
// //                         ),
// //                       ),
// //                       Text(
// //                         _formatCurrency(totalCost),
// //                         style: TextStyle(
// //                           color: _kSuccess,
// //                           fontSize: 15,
// //                           fontWeight: FontWeight.w800,
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildActionBar() {
// //     final bool isType4 = _templateType == QuoteTemplateType.type4;

// //     return Container(
// //       color: AppColors.bgSurface,
// //       child: Column(
// //         children: [
// //           Divider(height: 1, color: _kDivider),
// //           // Row 1: Create Order + Template picker
// //           Padding(
// //             padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
// //             child: Row(
// //               children: [
// //                 Expanded(
// //                   child: _ActionBtn(
// //                     label: 'Create Order',
// //                     icon: Icons.add_circle_outline_rounded,
// //                     color: AppColors.accentBlue,
// //                     isLoading: _isCreatingOrder,
// //                     onTap: _createOrderFromQuote,
// //                     filled: true,
// //                   ),
// //                 ),
// //                 const SizedBox(width: 8),
// //                 _TemplateBtn(
// //                   selected: _templateType,
// //                   onChanged: (t) => setState(() {
// //                     _templateType = t;
// //                     if (t == QuoteTemplateType.type4) _showStats = false;
// //                   }),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           // Row 2: Payment + PDF + Stats toggle
// //           Padding(
// //             padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
// //             child: Row(
// //               children: [
// //                 _ActionBtn(
// //                   label: 'Payment',
// //                   icon: Icons.payment_rounded,
// //                   color: AppColors.textPrimary,
// //                   isLoading: _isSendingToPayment,
// //                   onTap: _sendToPayment,
// //                   filled: false,
// //                 ),
// //                 const SizedBox(width: 8),
// //                 if (!isType4) ...[
// //                   _ActionBtn(
// //                     label: 'PDF',
// //                     icon: Icons.picture_as_pdf_rounded,
// //                     color: _kError,
// //                     isLoading: _isGeneratingPdf,
// //                     onTap: _generatePdf,
// //                     filled: false,
// //                   ),
// //                   const Spacer(),
// //                   // Stats toggle
// //                   GestureDetector(
// //                     onTap: () => setState(() => _showStats = !_showStats),
// //                     child: AnimatedContainer(
// //                       duration: const Duration(milliseconds: 180),
// //                       height: 34,
// //                       padding: const EdgeInsets.symmetric(horizontal: 10),
// //                       decoration: BoxDecoration(
// //                         color: _showStats
// //                             ? AppColors.accentBlue.withOpacity(0.1)
// //                             : AppColors.bgMain,
// //                         borderRadius: BorderRadius.circular(8),
// //                         border: Border.all(
// //                           color: _showStats
// //                               ? AppColors.accentBlue.withOpacity(0.5)
// //                               : _kDivider,
// //                         ),
// //                       ),
// //                       child: Row(
// //                         mainAxisSize: MainAxisSize.min,
// //                         children: [
// //                           Icon(
// //                             _showStats
// //                                 ? Icons.bar_chart_rounded
// //                                 : Icons.bar_chart_outlined,
// //                             size: 14,
// //                             color: _showStats
// //                                 ? AppColors.accentBlue
// //                                 : AppColors.textMuted,
// //                           ),
// //                           const SizedBox(width: 5),
// //                           Text(
// //                             'Stats',
// //                             style: TextStyle(
// //                               color: _showStats
// //                                   ? AppColors.accentBlue
// //                                   : AppColors.textSecond,
// //                               fontSize: 12,
// //                               fontWeight: FontWeight.w600,
// //                             ),
// //                           ),
// //                           const SizedBox(width: 5),
// //                           Container(
// //                             width: 7,
// //                             height: 7,
// //                             decoration: BoxDecoration(
// //                               shape: BoxShape.circle,
// //                               color: _showStats
// //                                   ? AppColors.accentBlue
// //                                   : AppColors.textMuted,
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //                   ),
// //                 ],
// //               ],
// //             ),
// //           ),
// //           Divider(height: 1, color: _kDivider),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildErrorBody() {
// //     return Center(
// //       child: Padding(
// //         padding: const EdgeInsets.all(32),
// //         child: Column(
// //           mainAxisSize: MainAxisSize.min,
// //           children: [
// //             const Icon(Icons.error_outline_rounded, color: _kError, size: 52),
// //             const SizedBox(height: 12),
// //             const Text(
// //               'Failed to load quote',
// //               style: TextStyle(
// //                 color: AppColors.textPrimary,
// //                 fontSize: 16,
// //                 fontWeight: FontWeight.w600,
// //               ),
// //             ),
// //             const SizedBox(height: 6),
// //             Text(
// //               _error!,
// //               textAlign: TextAlign.center,
// //               style: const TextStyle(color: AppColors.textSecond, fontSize: 13),
// //             ),
// //             const SizedBox(height: 20),
// //             ElevatedButton(
// //               onPressed: _fetchQuote,
// //               style: ElevatedButton.styleFrom(
// //                 backgroundColor: AppColors.accentBlue,
// //                 shape: RoundedRectangleBorder(
// //                   borderRadius: BorderRadius.circular(8),
// //                 ),
// //               ),
// //               child: const Text('Retry', style: TextStyle(color: Colors.white)),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildBody() {
// //     if (_templateType == QuoteTemplateType.type4) {
// //       return _Type4View(
// //         quoteData: _quoteData!,
// //         formatCurrency: _formatCurrency,
// //       );
// //     }
// //     return _QuoteContentView(
// //       quoteData: _quoteData!,
// //       templateType: _templateType,
// //       showStats: _showStats,
// //       formatCurrency: _formatCurrency,
// //     );
// //   }
// // }

// // // ─── Action Button ─────────────────────────────────────────────────────────────

// // class _ActionBtn extends StatelessWidget {
// //   final String label;
// //   final IconData icon;
// //   final Color color;
// //   final bool isLoading;
// //   final VoidCallback onTap;
// //   final bool filled;

// //   const _ActionBtn({
// //     required this.label,
// //     required this.icon,
// //     required this.color,
// //     required this.isLoading,
// //     required this.onTap,
// //     required this.filled,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return GestureDetector(
// //       onTap: isLoading ? null : onTap,
// //       child: Container(
// //         height: 34,
// //         padding: const EdgeInsets.symmetric(horizontal: 12),
// //         decoration: BoxDecoration(
// //           color: filled ? color : color.withOpacity(0.07),
// //           borderRadius: BorderRadius.circular(8),
// //           border: filled ? null : Border.all(color: color.withOpacity(0.35)),
// //         ),
// //         child: isLoading
// //             ? Center(
// //                 child: SizedBox(
// //                   width: 15,
// //                   height: 15,
// //                   child: CircularProgressIndicator(
// //                     strokeWidth: 2,
// //                     color: filled ? Colors.white : color,
// //                   ),
// //                 ),
// //               )
// //             : Row(
// //                 mainAxisSize: MainAxisSize.min,
// //                 children: [
// //                   Icon(icon, size: 14, color: filled ? Colors.white : color),
// //                   const SizedBox(width: 5),
// //                   Text(
// //                     label,
// //                     style: TextStyle(
// //                       color: filled ? Colors.white : color,
// //                       fontSize: 12,
// //                       fontWeight: FontWeight.w600,
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //       ),
// //     );
// //   }
// // }

// // // ─── Template Picker ───────────────────────────────────────────────────────────

// // class _TemplateBtn extends StatelessWidget {
// //   final QuoteTemplateType selected;
// //   final void Function(QuoteTemplateType) onChanged;

// //   const _TemplateBtn({required this.selected, required this.onChanged});

// //   @override
// //   Widget build(BuildContext context) {
// //     return PopupMenuButton<QuoteTemplateType>(
// //       onSelected: onChanged,
// //       offset: const Offset(0, 40),
// //       color: AppColors.bgSurface,
// //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
// //       child: Container(
// //         height: 34,
// //         padding: const EdgeInsets.symmetric(horizontal: 10),
// //         decoration: BoxDecoration(
// //           color: AppColors.bgMain,
// //           borderRadius: BorderRadius.circular(8),
// //           border: Border.all(color: _kDivider),
// //         ),
// //         child: Row(
// //           mainAxisSize: MainAxisSize.min,
// //           children: [
// //             Icon(Icons.layers_outlined, size: 14, color: AppColors.textSecond),
// //             const SizedBox(width: 5),
// //             Text(
// //               selected.label,
// //               style: const TextStyle(
// //                 color: AppColors.textPrimary,
// //                 fontSize: 12,
// //                 fontWeight: FontWeight.w500,
// //               ),
// //             ),
// //             const SizedBox(width: 3),
// //             const Icon(
// //               Icons.keyboard_arrow_down_rounded,
// //               size: 15,
// //               color: AppColors.textSecond,
// //             ),
// //           ],
// //         ),
// //       ),
// //       itemBuilder: (_) => QuoteTemplateType.values.map((t) {
// //         final isSel = t == selected;
// //         return PopupMenuItem<QuoteTemplateType>(
// //           value: t,
// //           child: Row(
// //             children: [
// //               Container(
// //                 width: 6,
// //                 height: 6,
// //                 decoration: BoxDecoration(
// //                   shape: BoxShape.circle,
// //                   color: isSel ? AppColors.accentBlue : Colors.transparent,
// //                 ),
// //               ),
// //               const SizedBox(width: 10),
// //               Text(
// //                 t.label,
// //                 style: TextStyle(
// //                   color: isSel ? AppColors.accentBlue : AppColors.textPrimary,
// //                   fontSize: 13,
// //                   fontWeight: isSel ? FontWeight.w600 : FontWeight.w400,
// //                 ),
// //               ),
// //             ],
// //           ),
// //         );
// //       }).toList(),
// //     );
// //   }
// // }

// // // ─── Quote Content View (Type 1 / 2 / 3) ──────────────────────────────────────

// // class _QuoteContentView extends StatelessWidget {
// //   final Map<String, dynamic> quoteData;
// //   final QuoteTemplateType templateType;
// //   final bool showStats;
// //   final String Function(dynamic) formatCurrency;

// //   const _QuoteContentView({
// //     required this.quoteData,
// //     required this.templateType,
// //     required this.showStats,
// //     required this.formatCurrency,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     final furnitures = quoteData['furnitures'] as List<dynamic>? ?? [];
// //     final commonMaterials =
// //         quoteData['commonMaterials'] as List<dynamic>? ?? [];

// //     return ListView(
// //       padding: const EdgeInsets.all(14),
// //       children: [
// //         ...furnitures.asMap().entries.map(
// //           (e) => Padding(
// //             padding: const EdgeInsets.only(bottom: 14),
// //             child: _ProductCard(
// //               index: e.key + 1,
// //               product: e.value,
// //               templateType: templateType,
// //               showStats: showStats,
// //               formatCurrency: formatCurrency,
// //             ),
// //           ),
// //         ),
// //         if (commonMaterials.isNotEmpty &&
// //             templateType != QuoteTemplateType.type2) ...[
// //           _CommonMaterialsCard(
// //             items: commonMaterials,
// //             formatCurrency: formatCurrency,
// //             showTotal: templateType != QuoteTemplateType.type3,
// //           ),
// //           const SizedBox(height: 14),
// //         ],
// //         _GrandTotalCard(quoteData: quoteData, formatCurrency: formatCurrency),
// //         const SizedBox(height: 24),
// //       ],
// //     );
// //   }
// // }

// // // ─── Product Card ──────────────────────────────────────────────────────────────

// // class _ProductCard extends StatefulWidget {
// //   final int index;
// //   final dynamic product;
// //   final QuoteTemplateType templateType;
// //   final bool showStats;
// //   final String Function(dynamic) formatCurrency;

// //   const _ProductCard({
// //     required this.index,
// //     required this.product,
// //     required this.templateType,
// //     required this.showStats,
// //     required this.formatCurrency,
// //   });

// //   @override
// //   State<_ProductCard> createState() => _ProductCardState();
// // }

// // class _ProductCardState extends State<_ProductCard> {
// //   bool _expanded = true;

// //   @override
// //   Widget build(BuildContext context) {
// //     final name = widget.product['furnitureName']?.toString() ?? 'Product';
// //     final isNonModular = _isNonModularProduct(widget.product);
// //     final effectiveTotal = _resolveProductTotal(widget.product, isNonModular);

// //     final coreMaterials =
// //         widget.product['coreMaterials'] as List<dynamic>? ?? [];
// //     final fittings =
// //         widget.product['fittingsAndAccessories'] as List<dynamic>? ?? [];
// //     final glues = widget.product['glues'] as List<dynamic>? ?? [];
// //     final nonBranded =
// //         widget.product['nonBrandMaterials'] as List<dynamic>? ?? [];

// //     final plywoodBrand = widget.product['plywoodBrand']?.toString() ?? '';
// //     final innerLam = widget.product['innerLaminateBrand']?.toString() ?? '';
// //     final outerLam = widget.product['outerLaminateBrand']?.toString() ?? '';
// //     final typeOfNonModularWork =
// //         widget.product['typeOfNonModularWork']?.toString() ?? '';

// //     final bool isType3 = widget.templateType == QuoteTemplateType.type3;
// //     final bool isType1 = widget.templateType == QuoteTemplateType.type1;

// //     return Container(
// //       decoration: BoxDecoration(
// //         color: AppColors.bgSurface,
// //         borderRadius: BorderRadius.circular(12),
// //         border: Border.all(color: _kDivider),
// //         boxShadow: [
// //           BoxShadow(
// //             color: Colors.black.withOpacity(0.03),
// //             blurRadius: 6,
// //             offset: const Offset(0, 2),
// //           ),
// //         ],
// //       ),
// //       child: Column(
// //         children: [
// //           GestureDetector(
// //             onTap: () => setState(() => _expanded = !_expanded),
// //             child: Container(
// //               padding: const EdgeInsets.all(14),
// //               decoration: BoxDecoration(
// //                 color: AppColors.accentBlue.withOpacity(0.03),
// //                 borderRadius: BorderRadius.vertical(
// //                   top: const Radius.circular(12),
// //                   bottom: _expanded ? Radius.zero : const Radius.circular(12),
// //                 ),
// //               ),
// //               child: Row(
// //                 children: [
// //                   Container(
// //                     width: 26,
// //                     height: 26,
// //                     decoration: BoxDecoration(
// //                       color: AppColors.accentBlue,
// //                       borderRadius: BorderRadius.circular(6),
// //                     ),
// //                     child: Center(
// //                       child: Text(
// //                         '${widget.index}',
// //                         style: const TextStyle(
// //                           color: Colors.white,
// //                           fontSize: 11,
// //                           fontWeight: FontWeight.w800,
// //                         ),
// //                       ),
// //                     ),
// //                   ),
// //                   const SizedBox(width: 10),
// //                   Expanded(
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         Text(
// //                           name,
// //                           style: const TextStyle(
// //                             color: AppColors.textPrimary,
// //                             fontSize: 13,
// //                             fontWeight: FontWeight.w700,
// //                           ),
// //                           maxLines: 2,
// //                           overflow: TextOverflow.ellipsis,
// //                         ),
// //                         if (isNonModular && typeOfNonModularWork.isNotEmpty)
// //                           Padding(
// //                             padding: const EdgeInsets.only(top: 4),
// //                             child: Container(
// //                               padding: const EdgeInsets.symmetric(
// //                                 horizontal: 6,
// //                                 vertical: 2,
// //                               ),
// //                               decoration: BoxDecoration(
// //                                 color: AppColors.accentBlue.withOpacity(0.1),
// //                                 borderRadius: BorderRadius.circular(4),
// //                                 border: Border.all(
// //                                   color: AppColors.accentBlue.withOpacity(0.3),
// //                                 ),
// //                               ),
// //                               child: Text(
// //                                 typeOfNonModularWork.toUpperCase(),
// //                                 style: const TextStyle(
// //                                   color: AppColors.accentBlue,
// //                                   fontSize: 9,
// //                                   fontWeight: FontWeight.w700,
// //                                   letterSpacing: 0.4,
// //                                 ),
// //                               ),
// //                             ),
// //                           ),
// //                       ],
// //                     ),
// //                   ),
// //                   const SizedBox(width: 8),
// //                   if (!isType3 && effectiveTotal > 0)
// //                     Text(
// //                       widget.formatCurrency(effectiveTotal),
// //                       style: const TextStyle(
// //                         color: _kSuccess,
// //                         fontSize: 13,
// //                         fontWeight: FontWeight.w800,
// //                       ),
// //                     ),
// //                   const SizedBox(width: 4),
// //                   Icon(
// //                     _expanded
// //                         ? Icons.keyboard_arrow_up_rounded
// //                         : Icons.keyboard_arrow_down_rounded,
// //                     color: AppColors.textMuted,
// //                     size: 20,
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ),
// //           if (_expanded) ...[
// //             Divider(height: 1, color: _kDivider),
// //             Padding(
// //               padding: const EdgeInsets.all(14),
// //               child: Column(
// //                 crossAxisAlignment: CrossAxisAlignment.start,
// //                 children: [
// //                   if (plywoodBrand.isNotEmpty ||
// //                       innerLam.isNotEmpty ||
// //                       outerLam.isNotEmpty) ...[
// //                     _BrandSpecsRow(
// //                       plywoodBrand: plywoodBrand,
// //                       innerLam: innerLam,
// //                       outerLam: outerLam,
// //                       fittingsBrands: fittings
// //                           .map((f) => f['brandName']?.toString() ?? '')
// //                           .where((b) => b.isNotEmpty)
// //                           .toSet()
// //                           .toList(),
// //                     ),
// //                     const SizedBox(height: 14),
// //                   ],
// //                   if (isNonModular) ...[
// //                     _SectionLabel(
// //                       title: 'Execution Breakdown',
// //                       total: effectiveTotal,
// //                       formatCurrency: widget.formatCurrency,
// //                       showTotal: !isType3,
// //                     ),
// //                     const SizedBox(height: 6),
// //                     _WorkItemsTable(
// //                       items: widget.product['works'] as List<dynamic>? ?? [],
// //                       showRate: isType1,
// //                       showArea: !isType3,
// //                       showAmount: !isType3,
// //                       formatCurrency: widget.formatCurrency,
// //                     ),
// //                   ] else ...[
// //                     _SectionLabel(
// //                       title: 'Core Materials',
// //                       total: widget.product['coreMaterialsTotal'],
// //                       formatCurrency: widget.formatCurrency,
// //                       showTotal: !isType3,
// //                     ),
// //                     const SizedBox(height: 6),
// //                     _CoreMaterialsTable(
// //                       items: coreMaterials,
// //                       templateType: widget.templateType,
// //                       showStats: widget.showStats,
// //                       formatCurrency: widget.formatCurrency,
// //                     ),
// //                     const SizedBox(height: 12),
// //                     _SectionLabel(
// //                       title: 'Fittings & Accessories',
// //                       total: widget.product['fittingsAndAccessoriesTotal'],
// //                       formatCurrency: widget.formatCurrency,
// //                       showTotal: !isType3,
// //                     ),
// //                     const SizedBox(height: 6),
// //                     _SimpleItemsTable(
// //                       items: fittings,
// //                       formatCurrency: widget.formatCurrency,
// //                       showTotal: !isType3,
// //                     ),
// //                     const SizedBox(height: 12),
// //                     _SectionLabel(
// //                       title: 'Adhesives & Glues',
// //                       total: widget.product['gluesTotal'],
// //                       formatCurrency: widget.formatCurrency,
// //                       showTotal: !isType3,
// //                     ),
// //                     const SizedBox(height: 6),
// //                     _SimpleItemsTable(
// //                       items: glues,
// //                       formatCurrency: widget.formatCurrency,
// //                       showTotal: !isType3,
// //                     ),
// //                     const SizedBox(height: 12),
// //                     _SectionLabel(
// //                       title: 'Non-Branded Materials',
// //                       total: widget.product['nonBrandMaterialsTotal'],
// //                       formatCurrency: widget.formatCurrency,
// //                       showTotal: !isType3,
// //                     ),
// //                     const SizedBox(height: 6),
// //                     _SimpleItemsTable(
// //                       items: nonBranded,
// //                       formatCurrency: widget.formatCurrency,
// //                       showTotal: !isType3,
// //                     ),
// //                   ],
// //                 ],
// //               ),
// //             ),
// //           ],
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ─── Brand Specs Row ───────────────────────────────────────────────────────────

// // class _BrandSpecsRow extends StatelessWidget {
// //   final String plywoodBrand;
// //   final String innerLam;
// //   final String outerLam;
// //   final List<String> fittingsBrands;

// //   const _BrandSpecsRow({
// //     required this.plywoodBrand,
// //     required this.innerLam,
// //     required this.outerLam,
// //     required this.fittingsBrands,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     final specs = <Map<String, String>>[];
// //     if (plywoodBrand.isNotEmpty)
// //       specs.add({'label': 'Plywood', 'value': plywoodBrand});
// //     if (innerLam.isNotEmpty)
// //       specs.add({'label': 'Inner Lam', 'value': innerLam});
// //     if (outerLam.isNotEmpty)
// //       specs.add({'label': 'Outer Lam', 'value': outerLam});
// //     if (fittingsBrands.isNotEmpty)
// //       specs.add({'label': 'Fittings', 'value': fittingsBrands.join(', ')});
// //     if (specs.isEmpty) return const SizedBox.shrink();

// //     return Container(
// //       padding: const EdgeInsets.all(10),
// //       decoration: BoxDecoration(
// //         color: AppColors.accentBlue.withOpacity(0.04),
// //         borderRadius: BorderRadius.circular(8),
// //         border: Border.all(color: AppColors.accentBlue.withOpacity(0.15)),
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           const Text(
// //             'BRAND SPECIFICATIONS',
// //             style: TextStyle(
// //               color: AppColors.accentBlue,
// //               fontSize: 10,
// //               fontWeight: FontWeight.w700,
// //               letterSpacing: 0.4,
// //             ),
// //           ),
// //           const SizedBox(height: 8),
// //           Wrap(
// //             spacing: 8,
// //             runSpacing: 6,
// //             children: specs
// //                 .map(
// //                   (s) => Container(
// //                     padding: const EdgeInsets.symmetric(
// //                       horizontal: 8,
// //                       vertical: 4,
// //                     ),
// //                     decoration: BoxDecoration(
// //                       color: AppColors.bgSurface,
// //                       borderRadius: BorderRadius.circular(6),
// //                       border: Border.all(
// //                         color: AppColors.accentBlue.withOpacity(0.2),
// //                       ),
// //                     ),
// //                     child: RichText(
// //                       text: TextSpan(
// //                         children: [
// //                           TextSpan(
// //                             text: '${s['label']}: ',
// //                             style: const TextStyle(
// //                               color: AppColors.textMuted,
// //                               fontSize: 10,
// //                               fontWeight: FontWeight.w500,
// //                             ),
// //                           ),
// //                           TextSpan(
// //                             text: s['value'],
// //                             style: const TextStyle(
// //                               color: AppColors.accentBlue,
// //                               fontSize: 10,
// //                               fontWeight: FontWeight.w700,
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //                   ),
// //                 )
// //                 .toList(),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ─── Section Label ─────────────────────────────────────────────────────────────

// // class _SectionLabel extends StatelessWidget {
// //   final String title;
// //   final dynamic total;
// //   final String Function(dynamic) formatCurrency;
// //   final bool showTotal;

// //   const _SectionLabel({
// //     required this.title,
// //     required this.total,
// //     required this.formatCurrency,
// //     this.showTotal = true,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     final totalVal = total is double
// //         ? total
// //         : double.tryParse(total?.toString() ?? '0') ?? 0;

// //     return Row(
// //       children: [
// //         Container(
// //           width: 3,
// //           height: 14,
// //           decoration: BoxDecoration(
// //             color: AppColors.accentBlue,
// //             borderRadius: BorderRadius.circular(2),
// //           ),
// //         ),
// //         const SizedBox(width: 6),
// //         Text(
// //           title,
// //           style: const TextStyle(
// //             color: AppColors.textPrimary,
// //             fontSize: 12,
// //             fontWeight: FontWeight.w600,
// //           ),
// //         ),
// //         if (showTotal && total != null && totalVal > 0) ...[
// //           const SizedBox(width: 6),
// //           Text(
// //             '(${formatCurrency(total)})',
// //             style: const TextStyle(
// //               color: _kSuccess,
// //               fontSize: 11,
// //               fontWeight: FontWeight.w600,
// //             ),
// //           ),
// //         ],
// //       ],
// //     );
// //   }
// // }

// // // ─── Core Materials Table ──────────────────────────────────────────────────────

// // class _CoreMaterialsTable extends StatelessWidget {
// //   final List<dynamic> items;
// //   final QuoteTemplateType templateType;
// //   final bool showStats;
// //   final String Function(dynamic) formatCurrency;

// //   const _CoreMaterialsTable({
// //     required this.items,
// //     required this.templateType,
// //     required this.showStats,
// //     required this.formatCurrency,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     if (items.isEmpty) return _emptyWidget();
// //     final bool isType1 = templateType == QuoteTemplateType.type1;
// //     final bool isType3 = templateType == QuoteTemplateType.type3;

// //     return Container(
// //       decoration: BoxDecoration(
// //         border: Border.all(color: _kDivider),
// //         borderRadius: BorderRadius.circular(8),
// //       ),
// //       child: SingleChildScrollView(
// //         scrollDirection: Axis.horizontal,
// //         child: DataTable(
// //           headingRowHeight: 34,
// //           dataRowMinHeight: 42,
// //           dataRowMaxHeight: 54,
// //           horizontalMargin: 12,
// //           columnSpacing: 14,
// //           headingRowColor: WidgetStateProperty.all(
// //             AppColors.accentBlue.withOpacity(0.05),
// //           ),
// //           columns: [
// //             _col('IMAGE'),
// //             _col('ITEM'),
// //             if (isType1 && showStats) ...[
// //               _col('PLY QTY'),
// //               _col('PLY THK'),
// //               _col('IN QTY'),
// //               _col('IN THK'),
// //               _col('OUT QTY'),
// //               _col('OUT THK'),
// //             ],
// //             if (!isType3) _col('TOTAL', numeric: true),
// //           ],
// //           rows: items.map((item) {
// //             return DataRow(
// //               cells: [
// //                 DataCell(_imageCell(item['imageUrl']?.toString())),
// //                 DataCell(
// //                   Text(
// //                     item['itemName']?.toString() ?? '—',
// //                     style: const TextStyle(
// //                       color: AppColors.textPrimary,
// //                       fontSize: 12,
// //                     ),
// //                   ),
// //                 ),
// //                 if (isType1 && showStats) ...[
// //                   DataCell(_numText(item['plywoodQty'])),
// //                   DataCell(_numText(item['plywoodThickness'])),
// //                   DataCell(_numText(item['innerLaminateQty'])),
// //                   DataCell(_numText(item['innerLaminateThickness'])),
// //                   DataCell(_numText(item['outerLaminateQty'])),
// //                   DataCell(_numText(item['outerLaminateThickness'])),
// //                 ],
// //                 if (!isType3)
// //                   DataCell(
// //                     Text(
// //                       formatCurrency(item['rowTotal'] ?? item['total'] ?? 0),
// //                       style: const TextStyle(
// //                         color: _kSuccess,
// //                         fontSize: 12,
// //                         fontWeight: FontWeight.w700,
// //                       ),
// //                     ),
// //                   ),
// //               ],
// //             );
// //           }).toList(),
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _imageCell(String? url) {
// //     if (url == null || url.isEmpty) {
// //       return Container(
// //         width: 34,
// //         height: 34,
// //         decoration: BoxDecoration(
// //           color: AppColors.bgMain,
// //           borderRadius: BorderRadius.circular(6),
// //         ),
// //         child: const Icon(
// //           Icons.image_outlined,
// //           color: AppColors.textMuted,
// //           size: 16,
// //         ),
// //       );
// //     }
// //     return ClipRRect(
// //       borderRadius: BorderRadius.circular(6),
// //       child: Image.network(
// //         url,
// //         width: 34,
// //         height: 34,
// //         fit: BoxFit.cover,
// //         errorBuilder: (_, __, ___) => Container(
// //           width: 34,
// //           height: 34,
// //           color: AppColors.bgMain,
// //           child: const Icon(
// //             Icons.broken_image_outlined,
// //             color: AppColors.textMuted,
// //             size: 16,
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   Text _numText(dynamic val) => Text(
// //     val?.toString() ?? '0',
// //     style: const TextStyle(color: AppColors.textSecond, fontSize: 12),
// //   );

// //   DataColumn _col(String label, {bool numeric = false}) => DataColumn(
// //     numeric: numeric,
// //     label: Text(
// //       label,
// //       style: const TextStyle(
// //         color: AppColors.textMuted,
// //         fontSize: 10,
// //         fontWeight: FontWeight.w600,
// //       ),
// //     ),
// //   );

// //   Widget _emptyWidget() => Container(
// //     width: double.infinity,
// //     padding: const EdgeInsets.symmetric(vertical: 14),
// //     decoration: BoxDecoration(
// //       color: AppColors.bgMain,
// //       borderRadius: BorderRadius.circular(8),
// //     ),
// //     child: const Text(
// //       '—',
// //       textAlign: TextAlign.center,
// //       style: TextStyle(color: AppColors.textMuted, fontSize: 13),
// //     ),
// //   );
// // }

// // // ─── Simple Items Table ────────────────────────────────────────────────────────

// // class _SimpleItemsTable extends StatelessWidget {
// //   final List<dynamic> items;
// //   final String Function(dynamic) formatCurrency;
// //   final bool showTotal;

// //   const _SimpleItemsTable({
// //     required this.items,
// //     required this.formatCurrency,
// //     this.showTotal = true,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     if (items.isEmpty) {
// //       return Container(
// //         width: double.infinity,
// //         padding: const EdgeInsets.symmetric(vertical: 12),
// //         decoration: BoxDecoration(
// //           color: AppColors.bgMain,
// //           borderRadius: BorderRadius.circular(8),
// //           border: Border.all(color: _kDivider),
// //         ),
// //         child: const Text(
// //           '—',
// //           textAlign: TextAlign.center,
// //           style: TextStyle(color: AppColors.textMuted, fontSize: 12),
// //         ),
// //       );
// //     }

// //     return Container(
// //       decoration: BoxDecoration(
// //         border: Border.all(color: _kDivider),
// //         borderRadius: BorderRadius.circular(8),
// //       ),
// //       child: SingleChildScrollView(
// //         scrollDirection: Axis.horizontal,
// //         child: DataTable(
// //           headingRowHeight: 32,
// //           dataRowMinHeight: 40,
// //           dataRowMaxHeight: 46,
// //           horizontalMargin: 12,
// //           columnSpacing: 14,
// //           headingRowColor: WidgetStateProperty.all(
// //             AppColors.accentBlue.withOpacity(0.04),
// //           ),
// //           columns: [
// //             _col('ITEM'),
// //             _col('DESC'),
// //             _col('QTY'),
// //             if (showTotal) _col('TOTAL', numeric: true),
// //           ],
// //           rows: items.map((item) {
// //             return DataRow(
// //               cells: [
// //                 DataCell(
// //                   Text(
// //                     item['itemName']?.toString() ?? '—',
// //                     style: const TextStyle(
// //                       color: AppColors.textPrimary,
// //                       fontSize: 12,
// //                     ),
// //                   ),
// //                 ),
// //                 DataCell(
// //                   Text(
// //                     item['description']?.toString() ?? '—',
// //                     style: const TextStyle(
// //                       color: AppColors.textSecond,
// //                       fontSize: 11,
// //                     ),
// //                   ),
// //                 ),
// //                 DataCell(
// //                   Text(
// //                     item['quantity']?.toString() ?? '—',
// //                     style: const TextStyle(
// //                       color: AppColors.textSecond,
// //                       fontSize: 12,
// //                     ),
// //                   ),
// //                 ),
// //                 if (showTotal)
// //                   DataCell(
// //                     Text(
// //                       formatCurrency(item['rowTotal'] ?? item['total'] ?? 0),
// //                       style: const TextStyle(
// //                         color: _kSuccess,
// //                         fontSize: 12,
// //                         fontWeight: FontWeight.w700,
// //                       ),
// //                     ),
// //                   ),
// //               ],
// //             );
// //           }).toList(),
// //         ),
// //       ),
// //     );
// //   }

// //   DataColumn _col(String label, {bool numeric = false}) => DataColumn(
// //     numeric: numeric,
// //     label: Text(
// //       label,
// //       style: const TextStyle(
// //         color: AppColors.textMuted,
// //         fontSize: 10,
// //         fontWeight: FontWeight.w600,
// //       ),
// //     ),
// //   );
// // }

// // // ─── Common Materials Card ─────────────────────────────────────────────────────

// // class _CommonMaterialsCard extends StatefulWidget {
// //   final List<dynamic> items;
// //   final String Function(dynamic) formatCurrency;
// //   final bool showTotal;

// //   const _CommonMaterialsCard({
// //     required this.items,
// //     required this.formatCurrency,
// //     this.showTotal = true,
// //   });

// //   @override
// //   State<_CommonMaterialsCard> createState() => _CommonMaterialsCardState();
// // }

// // class _CommonMaterialsCardState extends State<_CommonMaterialsCard> {
// //   bool _expanded = true;

// //   @override
// //   Widget build(BuildContext context) {
// //     final sectionTotal = widget.items.fold<double>(
// //       0,
// //       (sum, item) =>
// //           sum + (double.tryParse((item['rowTotal'] ?? 0).toString()) ?? 0),
// //     );

// //     return Container(
// //       decoration: BoxDecoration(
// //         color: AppColors.bgSurface,
// //         borderRadius: BorderRadius.circular(12),
// //         border: Border.all(color: _kDivider),
// //         boxShadow: [
// //           BoxShadow(
// //             color: Colors.black.withOpacity(0.03),
// //             blurRadius: 6,
// //             offset: const Offset(0, 2),
// //           ),
// //         ],
// //       ),
// //       child: Column(
// //         children: [
// //           GestureDetector(
// //             onTap: () => setState(() => _expanded = !_expanded),
// //             child: Container(
// //               padding: const EdgeInsets.all(14),
// //               decoration: BoxDecoration(
// //                 color: AppColors.accentBlue.withOpacity(0.03),
// //                 borderRadius: BorderRadius.vertical(
// //                   top: const Radius.circular(12),
// //                   bottom: _expanded ? Radius.zero : const Radius.circular(12),
// //                 ),
// //               ),
// //               child: Row(
// //                 children: [
// //                   Container(
// //                     width: 26,
// //                     height: 26,
// //                     decoration: BoxDecoration(
// //                       color: _kWarning,
// //                       borderRadius: BorderRadius.circular(6),
// //                     ),
// //                     child: const Center(
// //                       child: Icon(
// //                         Icons.hardware_outlined,
// //                         size: 14,
// //                         color: Colors.white,
// //                       ),
// //                     ),
// //                   ),
// //                   const SizedBox(width: 10),
// //                   const Expanded(
// //                     child: Text(
// //                       'Common Site Materials',
// //                       style: TextStyle(
// //                         color: AppColors.textPrimary,
// //                         fontSize: 13,
// //                         fontWeight: FontWeight.w700,
// //                       ),
// //                     ),
// //                   ),
// //                   if (widget.showTotal)
// //                     Text(
// //                       widget.formatCurrency(sectionTotal),
// //                       style: const TextStyle(
// //                         color: _kSuccess,
// //                         fontSize: 13,
// //                         fontWeight: FontWeight.w800,
// //                       ),
// //                     ),
// //                   const SizedBox(width: 4),
// //                   Icon(
// //                     _expanded
// //                         ? Icons.keyboard_arrow_up_rounded
// //                         : Icons.keyboard_arrow_down_rounded,
// //                     color: AppColors.textMuted,
// //                     size: 20,
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ),
// //           if (_expanded) ...[
// //             Divider(height: 1, color: _kDivider),
// //             Padding(
// //               padding: const EdgeInsets.all(14),
// //               child: _SimpleItemsTable(
// //                 items: widget.items,
// //                 formatCurrency: widget.formatCurrency,
// //                 showTotal: widget.showTotal,
// //               ),
// //             ),
// //           ],
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ─── Work Items Table ──────────────────────────────────────────────────────────

// // class _WorkItemsTable extends StatelessWidget {
// //   final List<dynamic> items;
// //   final bool showRate;
// //   final bool showArea;
// //   final bool showAmount;
// //   final String Function(dynamic) formatCurrency;

// //   const _WorkItemsTable({
// //     required this.items,
// //     required this.showRate,
// //     required this.showArea,
// //     required this.showAmount,
// //     required this.formatCurrency,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     if (items.isEmpty) {
// //       return Container(
// //         width: double.infinity,
// //         padding: const EdgeInsets.symmetric(vertical: 12),
// //         decoration: BoxDecoration(
// //           color: AppColors.bgMain,
// //           borderRadius: BorderRadius.circular(8),
// //           border: Border.all(color: _kDivider),
// //         ),
// //         child: const Text(
// //           '—',
// //           textAlign: TextAlign.center,
// //           style: TextStyle(color: AppColors.textMuted, fontSize: 12),
// //         ),
// //       );
// //     }

// //     return Container(
// //       decoration: BoxDecoration(
// //         border: Border.all(color: _kDivider),
// //         borderRadius: BorderRadius.circular(8),
// //       ),
// //       child: SingleChildScrollView(
// //         scrollDirection: Axis.horizontal,
// //         child: DataTable(
// //           headingRowHeight: 34,
// //           dataRowMinHeight: 42,
// //           horizontalMargin: 12,
// //           columnSpacing: 16,
// //           headingRowColor: WidgetStateProperty.all(
// //             AppColors.accentBlue.withOpacity(0.05),
// //           ),
// //           columns: [
// //             _col('DESCRIPTION'),
// //             if (showArea) _col('SQ.FT', numeric: true),
// //             if (showRate) _col('RATE', numeric: true),
// //             if (showAmount) _col('AMOUNT', numeric: true),
// //           ],
// //           rows: items.map((item) {
// //             return DataRow(
// //               cells: [
// //                 DataCell(
// //                   Text(
// //                     item['workName']?.toString() ?? '—',
// //                     style: const TextStyle(
// //                       color: AppColors.textPrimary,
// //                       fontSize: 12,
// //                     ),
// //                   ),
// //                 ),
// //                 if (showArea)
// //                   DataCell(
// //                     Text(
// //                       item['totalSqft']?.toString() ?? '—',
// //                       style: const TextStyle(
// //                         color: AppColors.textSecond,
// //                         fontSize: 12,
// //                       ),
// //                     ),
// //                   ),
// //                 if (showRate)
// //                   DataCell(
// //                     Text(
// //                       item['rate'] != null ? '₹${item['rate']}' : '—',
// //                       style: const TextStyle(
// //                         color: AppColors.textSecond,
// //                         fontSize: 12,
// //                       ),
// //                     ),
// //                   ),
// //                 if (showAmount)
// //                   DataCell(
// //                     Text(
// //                       formatCurrency(item['totalAmount'] ?? item['total'] ?? 0),
// //                       style: const TextStyle(
// //                         color: _kSuccess,
// //                         fontSize: 12,
// //                         fontWeight: FontWeight.w700,
// //                       ),
// //                     ),
// //                   ),
// //               ],
// //             );
// //           }).toList(),
// //         ),
// //       ),
// //     );
// //   }

// //   DataColumn _col(String label, {bool numeric = false}) => DataColumn(
// //     numeric: numeric,
// //     label: Text(
// //       label,
// //       style: const TextStyle(
// //         color: AppColors.accentBlue,
// //         fontSize: 10,
// //         fontWeight: FontWeight.w600,
// //       ),
// //     ),
// //   );
// // }

// // // ─── Grand Total Card ──────────────────────────────────────────────────────────

// // class _GrandTotalCard extends StatelessWidget {
// //   final Map<String, dynamic> quoteData;
// //   final String Function(dynamic) formatCurrency;

// //   const _GrandTotalCard({
// //     required this.quoteData,
// //     required this.formatCurrency,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     final grandTotal = quoteData['grandTotal'] ?? quoteData['totalCost'] ?? 0;
// //     return Container(
// //       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
// //       decoration: BoxDecoration(
// //         gradient: LinearGradient(
// //           colors: [
// //             AppColors.accentBlue.withOpacity(0.06),
// //             _kSuccess.withOpacity(0.06),
// //           ],
// //           begin: Alignment.topLeft,
// //           end: Alignment.bottomRight,
// //         ),
// //         borderRadius: BorderRadius.circular(14),
// //         border: Border.all(color: _kSuccess.withOpacity(0.3)),
// //       ),
// //       child: Row(
// //         children: [
// //           const Expanded(
// //             child: Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Text(
// //                   'GRAND TOTAL',
// //                   style: TextStyle(
// //                     color: AppColors.textSecond,
// //                     fontSize: 11,
// //                     fontWeight: FontWeight.w700,
// //                     letterSpacing: 0.5,
// //                   ),
// //                 ),
// //                 SizedBox(height: 2),
// //                 Text(
// //                   'Inclusive of all works',
// //                   style: TextStyle(color: AppColors.textMuted, fontSize: 11),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           Text(
// //             formatCurrency(grandTotal),
// //             style: const TextStyle(
// //               color: _kSuccess,
// //               fontSize: 26,
// //               fontWeight: FontWeight.w800,
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ─── Type 4 View ───────────────────────────────────────────────────────────────

// // class _Type4View extends StatelessWidget {
// //   final Map<String, dynamic> quoteData;
// //   final String Function(dynamic) formatCurrency;

// //   const _Type4View({required this.quoteData, required this.formatCurrency});

// //   String _buildDynamicBrandList(List<dynamic> furnitures) {
// //     final plywood = furnitures
// //         .map((f) => f['plywoodBrand']?.toString() ?? '')
// //         .where((b) => b.isNotEmpty)
// //         .toSet();
// //     final inner = furnitures
// //         .map((f) => f['innerLaminateBrand']?.toString() ?? '')
// //         .where((b) => b.isNotEmpty)
// //         .toSet();
// //     final outer = furnitures
// //         .map((f) => f['outerLaminateBrand']?.toString() ?? '')
// //         .where((b) => b.isNotEmpty)
// //         .toSet();
// //     final fittings = furnitures
// //         .expand((f) => (f['fittingsAndAccessories'] as List? ?? []))
// //         .map((i) => i['brandName']?.toString() ?? '')
// //         .where((b) => b.isNotEmpty)
// //         .toSet();
// //     final common = (quoteData['commonMaterials'] as List? ?? [])
// //         .map((i) => i['brandName']?.toString() ?? '')
// //         .where((b) => b.isNotEmpty)
// //         .toSet();
// //     final rows = <String>[];
// //     if (plywood.isNotEmpty) rows.add('• Plywood: ${plywood.join(", ")}');
// //     if (inner.isNotEmpty) rows.add('• Inner Laminate: ${inner.join(", ")}');
// //     if (outer.isNotEmpty) rows.add('• Outer Laminate: ${outer.join(", ")}');
// //     if (fittings.isNotEmpty) rows.add('• Fittings: ${fittings.join(", ")}');
// //     if (common.isNotEmpty) rows.add('• Common Materials: ${common.join(", ")}');
// //     return rows.join('\n');
// //   }

// //   String? _resolveText(String? stored, String fallback) {
// //     final v = stored?.trim() ?? '';
// //     return v.isNotEmpty ? v : (fallback.trim().isNotEmpty ? fallback : null);
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     final furnitures = quoteData['furnitures'] as List<dynamic>? ?? [];
// //     final commonMaterials =
// //         quoteData['commonMaterials'] as List<dynamic>? ?? [];
// //     final commonTotal = commonMaterials.fold<double>(
// //       0,
// //       (sum, item) =>
// //           sum + (double.tryParse((item['rowTotal'] ?? 0).toString()) ?? 0),
// //     );
// //     final dynamicBrandList = _buildDynamicBrandList(furnitures);

// //     return SingleChildScrollView(
// //       padding: const EdgeInsets.all(14),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           _Type4Header(quoteData: quoteData),
// //           const SizedBox(height: 12),
// //           _Type4InfoRow(quoteData: quoteData),
// //           const SizedBox(height: 12),

// //           // Text sections with show more/less
// //           _buildTextSections(dynamicBrandList),

// //           // Execution scope
// //           if (furnitures.isNotEmpty) ...[
// //             _sectionTitle('Execution Scope & Product Estimates'),
// //             const SizedBox(height: 10),
// //             ...furnitures.asMap().entries.map(
// //               (e) => Padding(
// //                 padding: const EdgeInsets.only(bottom: 12),
// //                 child: _Type4FurnitureCard(
// //                   index: e.key + 1,
// //                   furniture: e.value,
// //                   formatCurrency: formatCurrency,
// //                 ),
// //               ),
// //             ),
// //           ],

// //           if (commonMaterials.isNotEmpty && commonTotal > 0) ...[
// //             _sectionTitle('Technical Hardwares'),
// //             const SizedBox(height: 10),
// //             _CommonMaterialsCard(
// //               items: commonMaterials,
// //               formatCurrency: formatCurrency,
// //             ),
// //             const SizedBox(height: 12),
// //           ],

// //           _GrandTotalCard(quoteData: quoteData, formatCurrency: formatCurrency),
// //           const SizedBox(height: 20),
// //           Center(
// //             child: Text(
// //               '© ${DateTime.now().year} Vertical Living – Official Quotation',
// //               style: const TextStyle(
// //                 color: AppColors.textMuted,
// //                 fontSize: 10,
// //                 fontStyle: FontStyle.italic,
// //               ),
// //             ),
// //           ),
// //           const SizedBox(height: 20),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildTextSections(String dynamicBrandList) {
// //     final sections = [
// //       {
// //         'icon': Icons.check_circle_outline_rounded,
// //         'color': _kSuccess,
// //         'title': 'What Is Included',
// //         'text': _resolveText(
// //           quoteData['whatsIncluded']?.toString(),
// //           _DefaultQuoteTexts.included,
// //         ),
// //       },
// //       {
// //         'icon': Icons.cancel_outlined,
// //         'color': _kError,
// //         'title': 'What Is Excluded',
// //         'text': _resolveText(
// //           quoteData['whatsNotIncluded']?.toString(),
// //           _DefaultQuoteTexts.excluded,
// //         ),
// //       },
// //       {
// //         'icon': Icons.card_giftcard_rounded,
// //         'color': AppColors.accentBlue,
// //         'title': 'What Is Free',
// //         'text': _resolveText(
// //           quoteData['whatIsFree']?.toString(),
// //           _DefaultQuoteTexts.free,
// //         ),
// //       },
// //       {
// //         'icon': Icons.label_outline_rounded,
// //         'color': _kWarning,
// //         'title': 'Brands Specification',
// //         'text': _resolveText(
// //           quoteData['brandlist']?.toString(),
// //           dynamicBrandList,
// //         ),
// //       },
// //       {
// //         'icon': Icons.description_outlined,
// //         'color': AppColors.accentBlue,
// //         'title': 'Terms & Conditions',
// //         'text': _resolveText(
// //           quoteData['TermsAndConditions']?.toString(),
// //           _DefaultQuoteTexts.terms,
// //         ),
// //       },
// //       {
// //         'icon': Icons.warning_amber_rounded,
// //         'color': _kWarning,
// //         'title': 'Project Disclaimer',
// //         'text': _resolveText(
// //           quoteData['disclaimer']?.toString(),
// //           _DefaultQuoteTexts.disclaimer,
// //         ),
// //       },
// //     ];

// //     return Column(
// //       children: sections.map((s) {
// //         final text = s['text'] as String?;
// //         if (text == null) return const SizedBox.shrink();
// //         return Padding(
// //           padding: const EdgeInsets.only(bottom: 10),
// //           child: _Type4TextSection(
// //             icon: s['icon'] as IconData,
// //             iconColor: s['color'] as Color,
// //             title: s['title'] as String,
// //             content: text,
// //           ),
// //         );
// //       }).toList(),
// //     );
// //   }

// //   Widget _sectionTitle(String text) => Padding(
// //     padding: const EdgeInsets.only(bottom: 0),
// //     child: Text(
// //       text,
// //       style: const TextStyle(
// //         color: AppColors.accentBlue,
// //         fontSize: 13,
// //         fontWeight: FontWeight.w800,
// //         letterSpacing: 0.3,
// //       ),
// //     ),
// //   );
// // }

// // // ─── Type4 Header ──────────────────────────────────────────────────────────────

// // class _Type4Header extends StatelessWidget {
// //   final Map<String, dynamic> quoteData;
// //   const _Type4Header({required this.quoteData});

// //   @override
// //   Widget build(BuildContext context) {
// //     final quoteNo = quoteData['quoteNo']?.toString() ?? '—';
// //     final version = ((quoteData['__v'] ?? 0) as int) + 1;
// //     final createdAt = quoteData['createdAt']?.toString();
// //     String dateStr = '—';
// //     try {
// //       if (createdAt != null) {
// //         dateStr = DateFormat(
// //           'd MMM yyyy',
// //         ).format(DateTime.parse(createdAt).toLocal());
// //       }
// //     } catch (_) {}

// //     return Container(
// //       padding: const EdgeInsets.all(14),
// //       decoration: BoxDecoration(
// //         color: AppColors.bgSurface,
// //         borderRadius: BorderRadius.circular(12),
// //         border: Border.all(color: _kDivider),
// //       ),
// //       child: Row(
// //         children: [
// //           Container(
// //             width: 48,
// //             height: 48,
// //             decoration: BoxDecoration(
// //               color: AppColors.accentBlue.withOpacity(0.1),
// //               borderRadius: BorderRadius.circular(10),
// //             ),
// //             child: const Icon(
// //               Icons.home_work_outlined,
// //               color: AppColors.accentBlue,
// //               size: 24,
// //             ),
// //           ),
// //           const SizedBox(width: 12),
// //           const Expanded(
// //             child: Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Text(
// //                   'VERTICAL LIVING',
// //                   style: TextStyle(
// //                     color: AppColors.accentBlue,
// //                     fontSize: 15,
// //                     fontWeight: FontWeight.w900,
// //                     letterSpacing: 0.8,
// //                   ),
// //                 ),
// //                 Text(
// //                   'Premium Interior Design',
// //                   style: TextStyle(
// //                     color: AppColors.textSecond,
// //                     fontSize: 10,
// //                     fontWeight: FontWeight.w500,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           Column(
// //             crossAxisAlignment: CrossAxisAlignment.end,
// //             children: [
// //               _metaRow('REF', quoteNo),
// //               _metaRow('REV', 'R$version'),
// //               _metaRow('DATE', dateStr),
// //             ],
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _metaRow(String label, String value) => Padding(
// //     padding: const EdgeInsets.only(bottom: 2),
// //     child: Row(
// //       mainAxisSize: MainAxisSize.min,
// //       children: [
// //         Text(
// //           '$label  ',
// //           style: const TextStyle(
// //             color: AppColors.textMuted,
// //             fontSize: 9,
// //             fontWeight: FontWeight.w600,
// //             letterSpacing: 0.3,
// //           ),
// //         ),
// //         Text(
// //           value,
// //           style: const TextStyle(
// //             color: AppColors.textPrimary,
// //             fontSize: 11,
// //             fontWeight: FontWeight.w700,
// //           ),
// //         ),
// //       ],
// //     ),
// //   );
// // }

// // // ─── Type4 Info Row ────────────────────────────────────────────────────────────

// // class _Type4InfoRow extends StatelessWidget {
// //   final Map<String, dynamic> quoteData;
// //   const _Type4InfoRow({required this.quoteData});

// //   @override
// //   Widget build(BuildContext context) {
// //     return Row(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         Expanded(
// //           child: _infoCard(
// //             icon: Icons.person_outline_rounded,
// //             title: 'CLIENT INFO',
// //             content: quoteData['clientDetails']?.toString() ?? '—',
// //           ),
// //         ),
// //         const SizedBox(width: 10),
// //         Expanded(
// //           child: _infoCard(
// //             icon: Icons.location_on_outlined,
// //             title: 'SITE CONTEXT',
// //             content: quoteData['projectDetails']?.toString() ?? '—',
// //           ),
// //         ),
// //       ],
// //     );
// //   }

// //   Widget _infoCard({
// //     required IconData icon,
// //     required String title,
// //     required String content,
// //   }) {
// //     return Container(
// //       padding: const EdgeInsets.all(12),
// //       decoration: BoxDecoration(
// //         color: AppColors.bgSurface,
// //         borderRadius: BorderRadius.circular(10),
// //         border: Border.all(color: _kDivider),
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Row(
// //             children: [
// //               Icon(icon, color: AppColors.accentBlue, size: 12),
// //               const SizedBox(width: 4),
// //               Text(
// //                 title,
// //                 style: const TextStyle(
// //                   color: AppColors.accentBlue,
// //                   fontSize: 9,
// //                   fontWeight: FontWeight.w700,
// //                   letterSpacing: 0.3,
// //                 ),
// //               ),
// //             ],
// //           ),
// //           const SizedBox(height: 6),
// //           Text(
// //             content,
// //             style: const TextStyle(
// //               color: AppColors.textSecond,
// //               fontSize: 12,
// //               height: 1.5,
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ─── Type4 Text Section (collapsible) ─────────────────────────────────────────

// // class _Type4TextSection extends StatefulWidget {
// //   final IconData icon;
// //   final Color iconColor;
// //   final String title;
// //   final String content;

// //   const _Type4TextSection({
// //     required this.icon,
// //     required this.iconColor,
// //     required this.title,
// //     required this.content,
// //   });

// //   @override
// //   State<_Type4TextSection> createState() => _Type4TextSectionState();
// // }

// // class _Type4TextSectionState extends State<_Type4TextSection> {
// //   bool _expanded = false;
// //   static const _previewLength = 120;

// //   @override
// //   Widget build(BuildContext context) {
// //     if (widget.content.isEmpty) return const SizedBox.shrink();
// //     final isLong = widget.content.length > _previewLength;
// //     final displayText = isLong && !_expanded
// //         ? '${widget.content.substring(0, _previewLength)}…'
// //         : widget.content;

// //     return Container(
// //       padding: const EdgeInsets.all(12),
// //       decoration: BoxDecoration(
// //         color: AppColors.bgSurface,
// //         borderRadius: BorderRadius.circular(10),
// //         border: Border.all(color: _kDivider),
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Row(
// //             children: [
// //               Icon(widget.icon, size: 13, color: widget.iconColor),
// //               const SizedBox(width: 6),
// //               Expanded(
// //                 child: Text(
// //                   widget.title.toUpperCase(),
// //                   style: TextStyle(
// //                     color: widget.iconColor,
// //                     fontSize: 10,
// //                     fontWeight: FontWeight.w700,
// //                     letterSpacing: 0.4,
// //                   ),
// //                 ),
// //               ),
// //               if (isLong)
// //                 GestureDetector(
// //                   onTap: () => setState(() => _expanded = !_expanded),
// //                   child: Text(
// //                     _expanded ? 'Show less' : 'Show more',
// //                     style: const TextStyle(
// //                       color: AppColors.accentBlue,
// //                       fontSize: 10,
// //                       fontWeight: FontWeight.w600,
// //                     ),
// //                   ),
// //                 ),
// //             ],
// //           ),
// //           Divider(height: 12, color: _kDivider),
// //           Text(
// //             displayText,
// //             style: const TextStyle(
// //               color: AppColors.textSecond,
// //               fontSize: 12,
// //               height: 1.6,
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ─── Type4 Furniture Card ──────────────────────────────────────────────────────
// // // FIX: Uses ClipRRect + Row for left blue accent — avoids the non-uniform
// // // border + borderRadius Flutter exception.

// // class _Type4FurnitureCard extends StatefulWidget {
// //   final int index;
// //   final dynamic furniture;
// //   final String Function(dynamic) formatCurrency;

// //   const _Type4FurnitureCard({
// //     required this.index,
// //     required this.furniture,
// //     required this.formatCurrency,
// //   });

// //   @override
// //   State<_Type4FurnitureCard> createState() => _Type4FurnitureCardState();
// // }

// // class _Type4FurnitureCardState extends State<_Type4FurnitureCard> {
// //   bool _expanded = true;

// //   @override
// //   Widget build(BuildContext context) {
// //     final name = widget.furniture['furnitureName']?.toString() ?? 'Product';
// //     final isNonModular = _isNonModularProduct(widget.furniture);
// //     final effectiveTotal = _resolveProductTotal(widget.furniture, isNonModular);
// //     final typeOfNonModularWork =
// //         widget.furniture['typeOfNonModularWork']?.toString() ?? '';

// //     String scopeOfWork;
// //     if (isNonModular) {
// //       scopeOfWork =
// //           widget.furniture['engineeringDescription']?.toString() ?? '';
// //     } else {
// //       final stored = widget.furniture['scopeOfWork']?.toString() ?? '';
// //       scopeOfWork = stored.isNotEmpty
// //           ? stored
// //           : 'Comprehensive manufacturing and installation of $name as per the approved site measurements and material standards.';
// //     }

// //     final dimention = widget.furniture['dimention'] as Map<String, dynamic>?;
// //     final works = widget.furniture['works'] as List<dynamic>? ?? [];
// //     final coreTotal = widget.furniture['coreMaterialsTotal'] ?? 0;
// //     final fittingsTotal = widget.furniture['fittingsAndAccessoriesTotal'] ?? 0;
// //     final gluesTotal = widget.furniture['gluesTotal'] ?? 0;
// //     final nbmsTotal = widget.furniture['nonBrandMaterialsTotal'] ?? 0;
// //     final coreMaterials =
// //         widget.furniture['coreMaterials'] as List<dynamic>? ?? [];
// //     final displayImageUrl = coreMaterials.isNotEmpty
// //         ? coreMaterials[0]['imageUrl']?.toString()
// //         : null;

// //     // ── FIX: use ClipRRect + Row instead of non-uniform Border ────────────
// //     return ClipRRect(
// //       borderRadius: BorderRadius.circular(12),
// //       child: Container(
// //         decoration: BoxDecoration(
// //           color: AppColors.bgSurface,
// //           borderRadius: BorderRadius.circular(12),
// //           border: Border.all(color: _kDivider),
// //           boxShadow: [
// //             BoxShadow(
// //               color: Colors.black.withOpacity(0.03),
// //               blurRadius: 6,
// //               offset: const Offset(0, 2),
// //             ),
// //           ],
// //         ),
// //         child: IntrinsicHeight(
// //           child: Row(
// //             crossAxisAlignment: CrossAxisAlignment.stretch,
// //             children: [
// //               // ── Left blue accent bar (4px) ─────────────────────────────
// //               Container(width: 4, color: AppColors.accentBlue),

// //               // ── Card content ───────────────────────────────────────────
// //               Expanded(
// //                 child: Column(
// //                   children: [
// //                     GestureDetector(
// //                       onTap: () => setState(() => _expanded = !_expanded),
// //                       child: Padding(
// //                         padding: const EdgeInsets.all(14),
// //                         child: Row(
// //                           children: [
// //                             Expanded(
// //                               child: Column(
// //                                 crossAxisAlignment: CrossAxisAlignment.start,
// //                                 children: [
// //                                   Row(
// //                                     children: [
// //                                       Expanded(
// //                                         child: Text(
// //                                           '${widget.index}. $name',
// //                                           style: const TextStyle(
// //                                             color: AppColors.accentBlue,
// //                                             fontSize: 13,
// //                                             fontWeight: FontWeight.w700,
// //                                           ),
// //                                         ),
// //                                       ),
// //                                       if (isNonModular &&
// //                                           typeOfNonModularWork.isNotEmpty)
// //                                         Container(
// //                                           margin: const EdgeInsets.only(
// //                                             left: 6,
// //                                           ),
// //                                           padding: const EdgeInsets.symmetric(
// //                                             horizontal: 6,
// //                                             vertical: 2,
// //                                           ),
// //                                           decoration: BoxDecoration(
// //                                             color: AppColors.accentBlue
// //                                                 .withOpacity(0.1),
// //                                             borderRadius: BorderRadius.circular(
// //                                               4,
// //                                             ),
// //                                             border: Border.all(
// //                                               color: AppColors.accentBlue
// //                                                   .withOpacity(0.3),
// //                                             ),
// //                                           ),
// //                                           child: Text(
// //                                             typeOfNonModularWork.toUpperCase(),
// //                                             style: const TextStyle(
// //                                               color: AppColors.accentBlue,
// //                                               fontSize: 9,
// //                                               fontWeight: FontWeight.w700,
// //                                               letterSpacing: 0.4,
// //                                             ),
// //                                           ),
// //                                         ),
// //                                     ],
// //                                   ),
// //                                   const SizedBox(height: 2),
// //                                   Text(
// //                                     'Total: ${widget.formatCurrency(effectiveTotal)}',
// //                                     style: const TextStyle(
// //                                       color: _kSuccess,
// //                                       fontSize: 12,
// //                                       fontWeight: FontWeight.w700,
// //                                     ),
// //                                   ),
// //                                 ],
// //                               ),
// //                             ),
// //                             Icon(
// //                               _expanded
// //                                   ? Icons.keyboard_arrow_up_rounded
// //                                   : Icons.keyboard_arrow_down_rounded,
// //                               color: AppColors.textMuted,
// //                               size: 20,
// //                             ),
// //                           ],
// //                         ),
// //                       ),
// //                     ),

// //                     if (_expanded) ...[
// //                       Divider(height: 1, color: _kDivider),
// //                       Padding(
// //                         padding: const EdgeInsets.all(14),
// //                         child: Column(
// //                           crossAxisAlignment: CrossAxisAlignment.start,
// //                           children: [
// //                             // Product image
// //                             if (displayImageUrl != null &&
// //                                 displayImageUrl.isNotEmpty) ...[
// //                               ClipRRect(
// //                                 borderRadius: BorderRadius.circular(8),
// //                                 child: Image.network(
// //                                   displayImageUrl,
// //                                   width: double.infinity,
// //                                   height: 160,
// //                                   fit: BoxFit.cover,
// //                                   errorBuilder: (_, __, ___) =>
// //                                       const SizedBox.shrink(),
// //                                 ),
// //                               ),
// //                               const SizedBox(height: 12),
// //                             ],

// //                             // Dimensions (modular only)
// //                             if (dimention != null && !isNonModular) ...[
// //                               _dimensionRow(dimention),
// //                               const SizedBox(height: 12),
// //                             ],

// //                             // Scope of Work
// //                             if (scopeOfWork.isNotEmpty) ...[
// //                               const Text(
// //                                 'SCOPE OF WORK',
// //                                 style: TextStyle(
// //                                   color: AppColors.textMuted,
// //                                   fontSize: 10,
// //                                   fontWeight: FontWeight.w700,
// //                                   letterSpacing: 0.4,
// //                                 ),
// //                               ),
// //                               const SizedBox(height: 6),
// //                               Container(
// //                                 width: double.infinity,
// //                                 padding: const EdgeInsets.all(12),
// //                                 decoration: BoxDecoration(
// //                                   color: AppColors.bgMain,
// //                                   borderRadius: BorderRadius.circular(8),
// //                                   border: Border.all(color: _kDivider),
// //                                 ),
// //                                 child: Text(
// //                                   scopeOfWork,
// //                                   style: const TextStyle(
// //                                     color: AppColors.textSecond,
// //                                     fontSize: 12,
// //                                     height: 1.6,
// //                                   ),
// //                                 ),
// //                               ),
// //                               const SizedBox(height: 12),
// //                             ],

// //                             // Non-modular: works breakdown
// //                             if (isNonModular && works.isNotEmpty) ...[
// //                               const Text(
// //                                 'EXECUTION BREAKDOWN',
// //                                 style: TextStyle(
// //                                   color: AppColors.textMuted,
// //                                   fontSize: 10,
// //                                   fontWeight: FontWeight.w700,
// //                                   letterSpacing: 0.4,
// //                                 ),
// //                               ),
// //                               const SizedBox(height: 6),
// //                               _WorkItemsTable(
// //                                 items: works,
// //                                 showRate: false,
// //                                 showArea: true,
// //                                 showAmount: true,
// //                                 formatCurrency: widget.formatCurrency,
// //                               ),
// //                               const SizedBox(height: 12),
// //                             ],

// //                             // Modular: cost breakup
// //                             if (!isNonModular) ...[
// //                               const Text(
// //                                 'COST BREAK-UP',
// //                                 style: TextStyle(
// //                                   color: AppColors.textMuted,
// //                                   fontSize: 10,
// //                                   fontWeight: FontWeight.w700,
// //                                   letterSpacing: 0.4,
// //                                 ),
// //                               ),
// //                               const SizedBox(height: 6),
// //                               _CostBreakupTable(
// //                                 coreTotal: coreTotal,
// //                                 fittingsTotal: fittingsTotal,
// //                                 gluesTotal: gluesTotal,
// //                                 nbmsTotal: nbmsTotal,
// //                                 formatCurrency: widget.formatCurrency,
// //                               ),
// //                             ],
// //                           ],
// //                         ),
// //                       ),
// //                     ],
// //                   ],
// //                 ),
// //               ),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _dimensionRow(Map<String, dynamic> dim) {
// //     final dims = [
// //       {'label': 'Length', 'value': dim['width']},
// //       {'label': 'Height', 'value': dim['height']},
// //       {'label': 'Depth', 'value': dim['depth']},
// //     ];
// //     return Container(
// //       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
// //       decoration: BoxDecoration(
// //         color: AppColors.bgMain,
// //         borderRadius: BorderRadius.circular(8),
// //         border: Border.all(color: _kDivider),
// //       ),
// //       child: Row(
// //         children: [
// //           const Icon(
// //             Icons.straighten_rounded,
// //             size: 14,
// //             color: AppColors.textMuted,
// //           ),
// //           const SizedBox(width: 8),
// //           ...dims.asMap().entries.map(
// //             (e) => Row(
// //               children: [
// //                 if (e.key > 0)
// //                   const Padding(
// //                     padding: EdgeInsets.symmetric(horizontal: 6),
// //                     child: Text(
// //                       '×',
// //                       style: TextStyle(
// //                         color: AppColors.textMuted,
// //                         fontSize: 13,
// //                       ),
// //                     ),
// //                   ),
// //                 Column(
// //                   children: [
// //                     Text(
// //                       e.value['label'].toString(),
// //                       style: const TextStyle(
// //                         color: AppColors.textMuted,
// //                         fontSize: 9,
// //                         fontWeight: FontWeight.w600,
// //                       ),
// //                     ),
// //                     Text(
// //                       '${e.value['value'] ?? 0} ft',
// //                       style: const TextStyle(
// //                         color: AppColors.textPrimary,
// //                         fontSize: 12,
// //                         fontWeight: FontWeight.w700,
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ─── Cost Breakup Table ────────────────────────────────────────────────────────

// // class _CostBreakupTable extends StatelessWidget {
// //   final dynamic coreTotal;
// //   final dynamic fittingsTotal;
// //   final dynamic gluesTotal;
// //   final dynamic nbmsTotal;
// //   final String Function(dynamic) formatCurrency;

// //   const _CostBreakupTable({
// //     required this.coreTotal,
// //     required this.fittingsTotal,
// //     required this.gluesTotal,
// //     required this.nbmsTotal,
// //     required this.formatCurrency,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     final rows = [
// //       {'label': 'Core Materials (Plywood & Laminates)', 'value': coreTotal},
// //       {'label': 'Fittings & Accessories', 'value': fittingsTotal},
// //       {'label': 'Adhesives & Glues', 'value': gluesTotal},
// //       {'label': 'Non-Branded Materials', 'value': nbmsTotal},
// //     ];

// //     return Container(
// //       decoration: BoxDecoration(
// //         border: Border.all(color: _kDivider),
// //         borderRadius: BorderRadius.circular(8),
// //       ),
// //       child: Column(
// //         children: rows.asMap().entries.map((e) {
// //           final isLast = e.key == rows.length - 1;
// //           return Container(
// //             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
// //             decoration: BoxDecoration(
// //               border: isLast
// //                   ? null
// //                   : Border(bottom: BorderSide(color: _kDivider)),
// //             ),
// //             child: Row(
// //               children: [
// //                 Expanded(
// //                   child: Text(
// //                     e.value['label'].toString(),
// //                     style: const TextStyle(
// //                       color: AppColors.textSecond,
// //                       fontSize: 12,
// //                     ),
// //                   ),
// //                 ),
// //                 Text(
// //                   formatCurrency(e.value['value']),
// //                   style: const TextStyle(
// //                     color: AppColors.textPrimary,
// //                     fontSize: 12,
// //                     fontWeight: FontWeight.w700,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           );
// //         }).toList(),
// //       ),
// //     );
// //   }
// // }
// // import 'dart:typed_data';

// // import 'package:flutter/material.dart';
// // import 'package:intl/intl.dart';
// // import 'package:printing/printing.dart';
// // import 'package:vertical_living/services/quote/client_quote_apis.dart';
// // import 'package:vertical_living/theme/app_colors.dart';
// // import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/clientquotepdf.dart';

// // // ─── Constants ─────────────────────────────────────────────────────────────────

// // const _kSuccess = Color(0xFF22C55E);
// // const _kError = Color(0xFFEF4444);
// // const _kWarning = Color(0xFFF97316);
// // const _kDivider = Color(0xFFE2E8F0);
// // const _kBgPage = Color(0xFFF8FAFC);
// // const _kBlueLight = Color(0xFFEFF6FF);

// // // ─── Default Quote Texts ───────────────────────────────────────────────────────

// // class _DefaultQuoteTexts {
// //   static const included = '''• Modular Furniture (As per Approved Design)
// //   Supply and installation of modular furniture strictly as per the final approved designs, layouts, dimensions, and specifications.

// // • Materials & Hardware (As Specified in the Quote)
// //   Quality raw materials including boards/plywood, laminates/finishes, and premium hardware as mentioned in this quotation by brand, model, thickness, and finish.

// // • Factory Finish & Edge Banding (2mm Standard Finish)
// //   Professional factory finish with 2mm edge banding as part of the standard manufacturing process for the selected materials and finishes.''';

// //   static const excluded =
// //       '''• Electrical, Plumbing, Painting & Civil Works (Unless Specifically Quoted)
// //   Electrical works, plumbing works, painting, wall cutting/chasing, patchwork, plastering, and any other civil modifications are not included unless they are specifically mentioned in this quotation.

// // • Appliances, Lights & Loose Accessories
// //   Appliances, lights, fixtures, decorative fittings, and loose accessories are not included unless explicitly specified in the quotation.

// // • Debris Removal, Permissions & Third-Party Charges
// //   Debris removal, waste disposal, building permissions, society or association charges, parking or loading fees, lift usage charges, and any third-party coordination or approvals are not included unless clearly mentioned in this quotation.''';

// //   static const free =
// //       '''Complimentary (Applicable for projects above ₹5,00,000):

// //   Electrical labour for open-wall wiring only
// //   Excludes wall cutting/chasing, plastering, patchwork, painting
// //   Excludes all electrical materials and accessories
// //   Subject to Complimentary Terms mentioned in Disclaimer''';

// //   static const terms = '''Vertical Living – PAYMENT TERMS
// // ------------------------------------------------------------
// // MILESTONE | AMOUNT | WORK INCLUDED
// // ◆ Booking Advance: INR 10,000 (fixed) (Site visit, discussion, proposal)
// // ◆ Design Approval: INR 15,000 (fixed) (2D/3D design, site measurement, BOQ)
// // ◆ Procurement: 80% of total (Material purchase, fabrication initiation)
// // ◆ Execution: 10% of total (Installation, finishing, electrical/plumbing)
// // ◆ Handover: 10% of total (Snag closure, cleaning, final handover)

// // PAYMENT TERMS AND CONDITIONS
// // ------------------------------------------------------------
// // • Delayed Payments: Interest of 2% per month applies after 5 working days.
// // • GST: Added as applicable by law.
// // • Forfeiture Clause: If next milestone is not paid within 7 days, previous fixed payments (INR 25,000) are forfeited.
// // • Legal Validity: Acceptance via digital/physical signature or email is enforceable under the IT Act, 2000.''';

// //   static const disclaimer = '''DISCLAIMER, PRELIMINARY ESTIMATE & CHANGE CONTROL
// // ------------------------------------------------------------
// // 1. PURPOSE OF PRELIMINARY QUOTES: Any rough estimate or sqft-based pricing is shared solely to help the Client assess budget feasibility.
// // 2. INDICATIVE NATURE OF QUOTES: Rates shared without complete inputs are only indicative and not binding.
// // 3. DESIGN FINALITY: All dimensions, finishes, and specifications are based on details approved at the time of quotation.
// // 4. SCOPE BOUNDARIES: Covers only explicitly mentioned items.
// // 5. MATERIAL & PRICE FLUCTUATIONS: Materials are subject to market availability and price changes.
// // 6. TIMELINE DEPENDENCIES: Estimates depend on timely approvals and site readiness.
// // 7. CLIENT APPROVALS: Approvals given via email, WhatsApp, or signature are final.
// // 8. SITE CONDITIONS: Hidden structural defects discovered during execution are out of scope.
// // 9. NO COMMITMENT: No price or timeline is locked until a detailed final quotation is formally approved.
// // 10. NO VERBAL COMMITMENTS: Only specifications recorded in writing within this document shall be binding.
// // 11. FORCE MAJEURE: The Company is not liable for delays caused by strikes, lockdowns, or natural calamities.''';
// // }

// // // ─── Helpers ───────────────────────────────────────────────────────────────────

// // double _resolveProductTotal(dynamic product, bool isNonModular) {
// //   final stored =
// //       double.tryParse((product['furnitureTotal'] ?? 0).toString()) ?? 0;
// //   if (stored > 0) return stored;
// //   if (!isNonModular) return stored;
// //   final works = product['works'] as List<dynamic>? ?? [];
// //   return works.fold<double>(
// //     0,
// //     (sum, w) =>
// //         sum + (double.tryParse((w['totalAmount'] ?? 0).toString()) ?? 0),
// //   );
// // }

// // bool _isNonModularProduct(dynamic product) {
// //   final raw =
// //       product['typeOfWork']?.toString().toLowerCase().replaceAll('-', '') ??
// //       'modular';
// //   return raw == 'nonmodular';
// // }

// // // ─── Template Type ─────────────────────────────────────────────────────────────

// // enum QuoteTemplateType {
// //   type1('Detailed Quote'),
// //   type2('Type 2'),
// //   type3('Type 3'),
// //   type4('Type 4');

// //   final String label;
// //   const QuoteTemplateType(this.label);
// // }

// // // ─── Main Page ─────────────────────────────────────────────────────────────────

// // class ClientQuoteDetailPage extends StatefulWidget {
// //   final String organizationId;
// //   final String quoteId;
// //   final String quoteName;
// //   final String quoteNo;

// //   const ClientQuoteDetailPage({
// //     super.key,
// //     required this.organizationId,
// //     required this.quoteId,
// //     required this.quoteName,
// //     required this.quoteNo,
// //   });

// //   @override
// //   State<ClientQuoteDetailPage> createState() => _ClientQuoteDetailPageState();
// // }

// // class _ClientQuoteDetailPageState extends State<ClientQuoteDetailPage> {
// //   Map<String, dynamic>? _quoteData;
// //   bool _isLoading = true;
// //   String? _error;

// //   QuoteTemplateType _templateType = QuoteTemplateType.type4;
// //   bool _showStats = false;

// //   bool _isSendingToPayment = false;
// //   bool _isCreatingOrder = false;
// //   bool _isGeneratingPdf = false;

// //   @override
// //   void initState() {
// //     super.initState();
// //     _fetchQuote();
// //   }

// //   Future<void> _fetchQuote() async {
// //     setState(() {
// //       _isLoading = true;
// //       _error = null;
// //     });
// //     try {
// //       final res = await ClientQuoteApis.getSingleClientQuote(
// //         widget.organizationId,
// //         widget.quoteId,
// //       );
// //       final raw = res is Map<String, dynamic> ? res : <String, dynamic>{};
// //       final data = raw['data'] ?? raw;
// //       setState(() {
// //         _quoteData = data as Map<String, dynamic>?;
// //         _isLoading = false;
// //       });
// //     } catch (e) {
// //       setState(() {
// //         _error = e.toString();
// //         _isLoading = false;
// //       });
// //     }
// //   }

// //   Future<void> _createOrderFromQuote() async {
// //     if (_isCreatingOrder) return;
// //     setState(() => _isCreatingOrder = true);
// //     try {
// //       await ClientQuoteApis.createOrderMaterial(widget.quoteId);
// //       if (mounted) _showSnack('Order created successfully', _kSuccess);
// //     } catch (e) {
// //       if (mounted) _showSnack('Order creation failed: $e', _kError);
// //     } finally {
// //       if (mounted) setState(() => _isCreatingOrder = false);
// //     }
// //   }

// //   Future<void> _sendToPayment() async {
// //     final confirmed = await _showConfirmDialog(
// //       title: 'Send to Payment',
// //       message: 'Are you sure you want to send this quote to payment stage?',
// //       confirmLabel: 'Send',
// //       confirmColor: _kSuccess,
// //     );
// //     if (!confirmed) return;
// //     setState(() => _isSendingToPayment = true);
// //     try {
// //       await ClientQuoteApis.storeToPaymentStage(
// //         widget.organizationId,
// //         widget.quoteId,
// //       );
// //       if (mounted) _showSnack('Quote sent to payment stage', _kSuccess);
// //     } catch (e) {
// //       if (mounted) _showSnack('Failed: $e', _kError);
// //     } finally {
// //       if (mounted) setState(() => _isSendingToPayment = false);
// //     }
// //   }

// //   /// ── PDF generation — works for ALL template types client-side ──────────────
// //   Future<void> _generatePdf() async {
// //     if (_quoteData == null) return;
// //     setState(() => _isGeneratingPdf = true);
// //     try {
// //       await generateAndShowQuotePdf(
// //         context: context,
// //         quoteData: _quoteData!,
// //         templateType:
// //             _templateType.name, // 'type1' | 'type2' | 'type3' | 'type4'
// //         quoteName: widget.quoteName,
// //         quoteNo: widget.quoteNo,
// //       );
// //     } catch (e) {
// //       if (mounted) _showSnack('PDF generation failed: $e', _kError);
// //     } finally {
// //       if (mounted) setState(() => _isGeneratingPdf = false);
// //     }
// //   }

// //   Future<bool> _showConfirmDialog({
// //     required String title,
// //     required String message,
// //     required String confirmLabel,
// //     required Color confirmColor,
// //   }) async {
// //     final result = await showDialog<bool>(
// //       context: context,
// //       builder: (ctx) => AlertDialog(
// //         backgroundColor: AppColors.bgSurface,
// //         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
// //         title: Text(
// //           title,
// //           style: const TextStyle(
// //             color: AppColors.textPrimary,
// //             fontSize: 16,
// //             fontWeight: FontWeight.w700,
// //           ),
// //         ),
// //         content: Text(
// //           message,
// //           style: const TextStyle(
// //             color: AppColors.textSecond,
// //             fontSize: 14,
// //             height: 1.5,
// //           ),
// //         ),
// //         actions: [
// //           TextButton(
// //             onPressed: () => Navigator.pop(ctx, false),
// //             child: const Text(
// //               'Cancel',
// //               style: TextStyle(color: AppColors.textSecond),
// //             ),
// //           ),
// //           ElevatedButton(
// //             onPressed: () => Navigator.pop(ctx, true),
// //             style: ElevatedButton.styleFrom(
// //               backgroundColor: confirmColor,
// //               elevation: 0,
// //               shape: RoundedRectangleBorder(
// //                 borderRadius: BorderRadius.circular(8),
// //               ),
// //             ),
// //             child: Text(
// //               confirmLabel,
// //               style: const TextStyle(color: Colors.white),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //     return result ?? false;
// //   }

// //   void _showSnack(String msg, Color color) {
// //     ScaffoldMessenger.of(context).showSnackBar(
// //       SnackBar(
// //         content: Text(msg),
// //         backgroundColor: color,
// //         behavior: SnackBarBehavior.floating,
// //       ),
// //     );
// //   }

// //   String _formatCurrency(dynamic val) {
// //     if (val == null) return '₹0';
// //     final num = double.tryParse(val.toString()) ?? 0;
// //     return NumberFormat.currency(
// //       locale: 'en_IN',
// //       symbol: '₹',
// //       decimalDigits: 0,
// //     ).format(num);
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       backgroundColor: AppColors.bgMain,
// //       body: Column(
// //         children: [
// //           _buildTopBar(),
// //           if (!_isLoading && _error == null) _buildActionBar(),
// //           Expanded(
// //             child: _isLoading
// //                 ? const Center(
// //                     child: CircularProgressIndicator(
// //                       color: AppColors.accentBlue,
// //                     ),
// //                   )
// //                 : _error != null
// //                 ? _buildErrorBody()
// //                 : _buildBody(),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildTopBar() {
// //     final totalCost = _quoteData?['grandTotal'] ?? _quoteData?['totalCost'];
// //     return Container(
// //       color: AppColors.bgSurface,
// //       child: SafeArea(
// //         bottom: false,
// //         child: Padding(
// //           padding: const EdgeInsets.fromLTRB(4, 6, 12, 10),
// //           child: Row(
// //             children: [
// //               IconButton(
// //                 onPressed: () => Navigator.pop(context),
// //                 icon: const Icon(
// //                   Icons.arrow_back_ios_new_rounded,
// //                   color: AppColors.textPrimary,
// //                   size: 18,
// //                 ),
// //                 padding: const EdgeInsets.all(8),
// //                 constraints: const BoxConstraints(),
// //               ),
// //               const SizedBox(width: 4),
// //               Expanded(
// //                 child: Column(
// //                   crossAxisAlignment: CrossAxisAlignment.start,
// //                   children: [
// //                     Text(
// //                       widget.quoteName,
// //                       style: const TextStyle(
// //                         color: AppColors.textPrimary,
// //                         fontSize: 15,
// //                         fontWeight: FontWeight.w700,
// //                       ),
// //                       maxLines: 1,
// //                       overflow: TextOverflow.ellipsis,
// //                     ),
// //                     Text(
// //                       'Quote: #${widget.quoteNo}',
// //                       style: const TextStyle(
// //                         color: AppColors.textSecond,
// //                         fontSize: 11,
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //               if (totalCost != null)
// //                 Container(
// //                   padding: const EdgeInsets.symmetric(
// //                     horizontal: 10,
// //                     vertical: 6,
// //                   ),
// //                   decoration: BoxDecoration(
// //                     color: _kSuccess.withOpacity(0.1),
// //                     borderRadius: BorderRadius.circular(8),
// //                     border: Border.all(color: _kSuccess.withOpacity(0.3)),
// //                   ),
// //                   child: Column(
// //                     crossAxisAlignment: CrossAxisAlignment.end,
// //                     children: [
// //                       Text(
// //                         'TOTAL',
// //                         style: TextStyle(
// //                           color: _kSuccess,
// //                           fontSize: 8,
// //                           fontWeight: FontWeight.w700,
// //                           letterSpacing: 0.5,
// //                         ),
// //                       ),
// //                       Text(
// //                         _formatCurrency(totalCost),
// //                         style: TextStyle(
// //                           color: _kSuccess,
// //                           fontSize: 15,
// //                           fontWeight: FontWeight.w800,
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildActionBar() {
// //     return Container(
// //       color: AppColors.bgSurface,
// //       child: Column(
// //         children: [
// //           Divider(height: 1, color: _kDivider),
// //           Padding(
// //             padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
// //             child: Row(
// //               children: [
// //                 Expanded(
// //                   child: _ActionBtn(
// //                     label: 'Create Order',
// //                     icon: Icons.add_circle_outline_rounded,
// //                     color: AppColors.accentBlue,
// //                     isLoading: _isCreatingOrder,
// //                     onTap: _createOrderFromQuote,
// //                     filled: true,
// //                   ),
// //                 ),
// //                 const SizedBox(width: 8),
// //                 _TemplateBtn(
// //                   selected: _templateType,
// //                   onChanged: (t) => setState(() {
// //                     _templateType = t;
// //                     if (t == QuoteTemplateType.type4) _showStats = false;
// //                   }),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           Padding(
// //             padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
// //             child: Row(
// //               children: [
// //                 _ActionBtn(
// //                   label: 'Payment',
// //                   icon: Icons.payment_rounded,
// //                   color: AppColors.textPrimary,
// //                   isLoading: _isSendingToPayment,
// //                   onTap: _sendToPayment,
// //                   filled: false,
// //                 ),
// //                 const SizedBox(width: 8),
// //                 // PDF button — now available for ALL types
// //                 _ActionBtn(
// //                   label: 'PDF',
// //                   icon: Icons.picture_as_pdf_rounded,
// //                   color: _kError,
// //                   isLoading: _isGeneratingPdf,
// //                   onTap: _generatePdf,
// //                   filled: false,
// //                 ),
// //                 if (_templateType != QuoteTemplateType.type4) ...[
// //                   const Spacer(),
// //                   // Stats toggle (only for type1/2/3)
// //                   GestureDetector(
// //                     onTap: () => setState(() => _showStats = !_showStats),
// //                     child: AnimatedContainer(
// //                       duration: const Duration(milliseconds: 180),
// //                       height: 34,
// //                       padding: const EdgeInsets.symmetric(horizontal: 10),
// //                       decoration: BoxDecoration(
// //                         color: _showStats
// //                             ? AppColors.accentBlue.withOpacity(0.1)
// //                             : AppColors.bgMain,
// //                         borderRadius: BorderRadius.circular(8),
// //                         border: Border.all(
// //                           color: _showStats
// //                               ? AppColors.accentBlue.withOpacity(0.5)
// //                               : _kDivider,
// //                         ),
// //                       ),
// //                       child: Row(
// //                         mainAxisSize: MainAxisSize.min,
// //                         children: [
// //                           Icon(
// //                             _showStats
// //                                 ? Icons.bar_chart_rounded
// //                                 : Icons.bar_chart_outlined,
// //                             size: 14,
// //                             color: _showStats
// //                                 ? AppColors.accentBlue
// //                                 : AppColors.textMuted,
// //                           ),
// //                           const SizedBox(width: 5),
// //                           Text(
// //                             'Stats',
// //                             style: TextStyle(
// //                               color: _showStats
// //                                   ? AppColors.accentBlue
// //                                   : AppColors.textSecond,
// //                               fontSize: 12,
// //                               fontWeight: FontWeight.w600,
// //                             ),
// //                           ),
// //                           const SizedBox(width: 5),
// //                           Container(
// //                             width: 7,
// //                             height: 7,
// //                             decoration: BoxDecoration(
// //                               shape: BoxShape.circle,
// //                               color: _showStats
// //                                   ? AppColors.accentBlue
// //                                   : AppColors.textMuted,
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //                   ),
// //                 ],
// //               ],
// //             ),
// //           ),
// //           Divider(height: 1, color: _kDivider),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildErrorBody() {
// //     return Center(
// //       child: Padding(
// //         padding: const EdgeInsets.all(32),
// //         child: Column(
// //           mainAxisSize: MainAxisSize.min,
// //           children: [
// //             const Icon(Icons.error_outline_rounded, color: _kError, size: 52),
// //             const SizedBox(height: 12),
// //             const Text(
// //               'Failed to load quote',
// //               style: TextStyle(
// //                 color: AppColors.textPrimary,
// //                 fontSize: 16,
// //                 fontWeight: FontWeight.w600,
// //               ),
// //             ),
// //             const SizedBox(height: 6),
// //             Text(
// //               _error!,
// //               textAlign: TextAlign.center,
// //               style: const TextStyle(color: AppColors.textSecond, fontSize: 13),
// //             ),
// //             const SizedBox(height: 20),
// //             ElevatedButton(
// //               onPressed: _fetchQuote,
// //               style: ElevatedButton.styleFrom(
// //                 backgroundColor: AppColors.accentBlue,
// //                 shape: RoundedRectangleBorder(
// //                   borderRadius: BorderRadius.circular(8),
// //                 ),
// //               ),
// //               child: const Text('Retry', style: TextStyle(color: Colors.white)),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildBody() {
// //     if (_templateType == QuoteTemplateType.type4) {
// //       return _Type4PdfView(
// //         quoteData: _quoteData!,
// //         quoteName: widget.quoteName,
// //         quoteNo: widget.quoteNo,
// //       );
// //     }
// //     return _QuoteContentView(
// //       quoteData: _quoteData!,
// //       templateType: _templateType,
// //       showStats: _showStats,
// //       formatCurrency: _formatCurrency,
// //     );
// //   }
// // }

// // class _Type4PdfView extends StatefulWidget {
// //   final Map<String, dynamic> quoteData;
// //   final String quoteName;
// //   final String quoteNo;

// //   const _Type4PdfView({
// //     required this.quoteData,
// //     required this.quoteName,
// //     required this.quoteNo,
// //   });

// //   @override
// //   State<_Type4PdfView> createState() => _Type4PdfViewState();
// // }

// // class _Type4PdfViewState extends State<_Type4PdfView> {
// //   Uint8List? _bytes;
// //   bool _loading = true;
// //   String? _error;

// //   @override
// //   void initState() {
// //     super.initState();
// //     _build();
// //   }

// //   Future<void> _build() async {
// //     try {
// //       final bytes = await buildQuotePdfBytes(
// //         quoteData: widget.quoteData,
// //         templateType: 'type4',
// //         quoteName: widget.quoteName,
// //         quoteNo: widget.quoteNo,
// //       );
// //       if (mounted) {
// //         setState(() {
// //           _bytes = Uint8List.fromList(bytes);
// //           _loading = false;
// //         });
// //       }
// //     } catch (e) {
// //       if (mounted) {
// //         setState(() {
// //           _error = e.toString();
// //           _loading = false;
// //         });
// //       }
// //     }
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     if (_loading) {
// //       return const Center(
// //         child: CircularProgressIndicator(color: AppColors.accentBlue),
// //       );
// //     }
// //     if (_error != null || _bytes == null) {
// //       return Center(
// //         child: Text('Failed to load document: ${_error ?? "unknown"}'),
// //       );
// //     }
// //     return PdfPreview(
// //       build: (format) => _bytes!,
// //       allowPrinting: false,
// //       allowSharing: true,
// //       canChangePageFormat: false,
// //       canChangeOrientation: false,
// //       scrollViewDecoration: const BoxDecoration(color: Colors.white),
// //     );
// //   }
// // }

// // // ─── Action Button ─────────────────────────────────────────────────────────────

// // class _ActionBtn extends StatelessWidget {
// //   final String label;
// //   final IconData icon;
// //   final Color color;
// //   final bool isLoading;
// //   final VoidCallback onTap;
// //   final bool filled;

// //   const _ActionBtn({
// //     required this.label,
// //     required this.icon,
// //     required this.color,
// //     required this.isLoading,
// //     required this.onTap,
// //     required this.filled,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return GestureDetector(
// //       onTap: isLoading ? null : onTap,
// //       child: Container(
// //         height: 34,
// //         padding: const EdgeInsets.symmetric(horizontal: 12),
// //         decoration: BoxDecoration(
// //           color: filled ? color : color.withOpacity(0.07),
// //           borderRadius: BorderRadius.circular(8),
// //           border: filled ? null : Border.all(color: color.withOpacity(0.35)),
// //         ),
// //         child: isLoading
// //             ? Center(
// //                 child: SizedBox(
// //                   width: 15,
// //                   height: 15,
// //                   child: CircularProgressIndicator(
// //                     strokeWidth: 2,
// //                     color: filled ? Colors.white : color,
// //                   ),
// //                 ),
// //               )
// //             : Row(
// //                 mainAxisSize: MainAxisSize.min,
// //                 children: [
// //                   Icon(icon, size: 14, color: filled ? Colors.white : color),
// //                   const SizedBox(width: 5),
// //                   Text(
// //                     label,
// //                     style: TextStyle(
// //                       color: filled ? Colors.white : color,
// //                       fontSize: 12,
// //                       fontWeight: FontWeight.w600,
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //       ),
// //     );
// //   }
// // }

// // // ─── Template Picker ───────────────────────────────────────────────────────────

// // class _TemplateBtn extends StatelessWidget {
// //   final QuoteTemplateType selected;
// //   final void Function(QuoteTemplateType) onChanged;

// //   const _TemplateBtn({required this.selected, required this.onChanged});

// //   @override
// //   Widget build(BuildContext context) {
// //     return PopupMenuButton<QuoteTemplateType>(
// //       onSelected: onChanged,
// //       offset: const Offset(0, 40),
// //       color: AppColors.bgSurface,
// //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
// //       child: Container(
// //         height: 34,
// //         padding: const EdgeInsets.symmetric(horizontal: 10),
// //         decoration: BoxDecoration(
// //           color: AppColors.bgMain,
// //           borderRadius: BorderRadius.circular(8),
// //           border: Border.all(color: _kDivider),
// //         ),
// //         child: Row(
// //           mainAxisSize: MainAxisSize.min,
// //           children: [
// //             Icon(Icons.layers_outlined, size: 14, color: AppColors.textSecond),
// //             const SizedBox(width: 5),
// //             Text(
// //               selected.label,
// //               style: const TextStyle(
// //                 color: AppColors.textPrimary,
// //                 fontSize: 12,
// //                 fontWeight: FontWeight.w500,
// //               ),
// //             ),
// //             const SizedBox(width: 3),
// //             const Icon(
// //               Icons.keyboard_arrow_down_rounded,
// //               size: 15,
// //               color: AppColors.textSecond,
// //             ),
// //           ],
// //         ),
// //       ),
// //       itemBuilder: (_) => QuoteTemplateType.values.map((t) {
// //         final isSel = t == selected;
// //         return PopupMenuItem<QuoteTemplateType>(
// //           value: t,
// //           child: Row(
// //             children: [
// //               Container(
// //                 width: 6,
// //                 height: 6,
// //                 decoration: BoxDecoration(
// //                   shape: BoxShape.circle,
// //                   color: isSel ? AppColors.accentBlue : Colors.transparent,
// //                 ),
// //               ),
// //               const SizedBox(width: 10),
// //               Text(
// //                 t.label,
// //                 style: TextStyle(
// //                   color: isSel ? AppColors.accentBlue : AppColors.textPrimary,
// //                   fontSize: 13,
// //                   fontWeight: isSel ? FontWeight.w600 : FontWeight.w400,
// //                 ),
// //               ),
// //             ],
// //           ),
// //         );
// //       }).toList(),
// //     );
// //   }
// // }

// // // ═══════════════════════════════════════════════════════════════════════════════
// // // TYPE 4 — Document-style view (matches screenshot layout)
// // // ═══════════════════════════════════════════════════════════════════════════════

// // class _Type4DocumentView extends StatelessWidget {
// //   final Map<String, dynamic> quoteData;
// //   final String Function(dynamic) formatCurrency;

// //   const _Type4DocumentView({
// //     required this.quoteData,
// //     required this.formatCurrency,
// //   });

// //   String _resolveText(String? stored, String fallback) {
// //     final v = stored?.trim() ?? '';
// //     return v.isNotEmpty ? v : fallback;
// //   }

// //   String _buildBrandList(List<dynamic> furnitures) {
// //     final plywood = furnitures
// //         .map((f) => f['plywoodBrand']?.toString() ?? '')
// //         .where((b) => b.isNotEmpty)
// //         .toSet();
// //     final inner = furnitures
// //         .map((f) => f['innerLaminateBrand']?.toString() ?? '')
// //         .where((b) => b.isNotEmpty)
// //         .toSet();
// //     final outer = furnitures
// //         .map((f) => f['outerLaminateBrand']?.toString() ?? '')
// //         .where((b) => b.isNotEmpty)
// //         .toSet();
// //     final fittings = furnitures
// //         .expand((f) => (f['fittingsAndAccessories'] as List? ?? []))
// //         .map((i) => i['brandName']?.toString() ?? '')
// //         .where((b) => b.isNotEmpty)
// //         .toSet();
// //     final common = (quoteData['commonMaterials'] as List? ?? [])
// //         .map((i) => i['brandName']?.toString() ?? '')
// //         .where((b) => b.isNotEmpty)
// //         .toSet();

// //     final rows = <String>[];
// //     if (plywood.isNotEmpty) rows.add('Plywood: ${plywood.join(", ")}');
// //     if (inner.isNotEmpty) rows.add('Inner Laminate: ${inner.join(", ")}');
// //     if (outer.isNotEmpty) rows.add('Outer Laminate: ${outer.join(", ")}');
// //     if (fittings.isNotEmpty) rows.add('Fittings: ${fittings.join(", ")}');
// //     if (common.isNotEmpty) rows.add('Common Materials: ${common.join(", ")}');
// //     return rows.join('\n');
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     final furnitures = quoteData['furnitures'] as List<dynamic>? ?? [];
// //     final commonMaterials =
// //         quoteData['commonMaterials'] as List<dynamic>? ?? [];
// //     final commonTotal = commonMaterials.fold<double>(
// //       0,
// //       (sum, item) =>
// //           sum + (double.tryParse((item['rowTotal'] ?? 0).toString()) ?? 0),
// //     );
// //     final grandTotal = quoteData['grandTotal'] ?? quoteData['totalCost'] ?? 0;
// //     final brandList = _buildBrandList(furnitures);

// //     final quoteNo = quoteData['quoteNo']?.toString() ?? '—';
// //     final version = ((quoteData['__v'] ?? 0) as int) + 1;
// //     final createdAt = quoteData['createdAt']?.toString();
// //     String dateStr = '—';
// //     String timeStr = '—';
// //     try {
// //       if (createdAt != null) {
// //         final dt = DateTime.parse(createdAt).toLocal();
// //         dateStr = DateFormat('d MMM yyyy').format(dt);
// //         timeStr = DateFormat('hh:mm a').format(dt);
// //       }
// //     } catch (_) {}

// //     return Container(
// //       color: _kBgPage,
// //       child: SingleChildScrollView(
// //         padding: const EdgeInsets.all(14),
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             // ── Header ─────────────────────────────────────────────────────
// //             _DocHeader(
// //               quoteNo: quoteNo,
// //               version: version,
// //               dateStr: dateStr,
// //               timeStr: timeStr,
// //             ),
// //             const SizedBox(height: 10),

// //             // ── Company info bar ────────────────────────────────────────────
// //             _CompanyInfoBar(),
// //             const SizedBox(height: 10),

// //             // ── Client + Site row ───────────────────────────────────────────
// //             Row(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Expanded(
// //                   child: _DocInfoBox(
// //                     icon: Icons.person_outline_rounded,
// //                     title: 'CLIENT INFO',
// //                     content: quoteData['clientDetails']?.toString() ?? '—',
// //                   ),
// //                 ),
// //                 const SizedBox(width: 10),
// //                 Expanded(
// //                   child: _DocInfoBox(
// //                     icon: Icons.location_on_outlined,
// //                     title: 'SITE CONTEXT',
// //                     content: quoteData['projectDetails']?.toString() ?? '—',
// //                   ),
// //                 ),
// //               ],
// //             ),
// //             const SizedBox(height: 10),

// //             // ── Text sections ───────────────────────────────────────────────
// //             _DocTextSection(
// //               icon: Icons.check_circle_outline_rounded,
// //               iconColor: _kSuccess,
// //               title: 'WHAT IS INCLUDED',
// //               content: _resolveText(
// //                 quoteData['whatsIncluded']?.toString(),
// //                 _DefaultQuoteTexts.included,
// //               ),
// //             ),
// //             const SizedBox(height: 8),
// //             _DocTextSection(
// //               icon: Icons.cancel_outlined,
// //               iconColor: _kError,
// //               title: 'WHAT IS EXCLUDED',
// //               content: _resolveText(
// //                 quoteData['whatsNotIncluded']?.toString(),
// //                 _DefaultQuoteTexts.excluded,
// //               ),
// //             ),
// //             const SizedBox(height: 8),
// //             _DocTextSection(
// //               icon: Icons.card_giftcard_rounded,
// //               iconColor: AppColors.accentBlue,
// //               title: 'WHAT IS FREE',
// //               content: _resolveText(
// //                 quoteData['whatIsFree']?.toString(),
// //                 _DefaultQuoteTexts.free,
// //               ),
// //             ),
// //             const SizedBox(height: 8),
// //             _DocTextSection(
// //               icon: Icons.label_outline_rounded,
// //               iconColor: _kWarning,
// //               title: 'BRANDS SPECIFICATION',
// //               content: _resolveText(
// //                 quoteData['brandlist']?.toString(),
// //                 brandList,
// //               ),
// //             ),
// //             const SizedBox(height: 8),
// //             _DocTextSection(
// //               icon: Icons.description_outlined,
// //               iconColor: AppColors.accentBlue,
// //               title: 'TERMS & CONDITIONS',
// //               content: _resolveText(
// //                 quoteData['TermsAndConditions']?.toString(),
// //                 _DefaultQuoteTexts.terms,
// //               ),
// //             ),
// //             const SizedBox(height: 8),
// //             _DocTextSection(
// //               icon: Icons.warning_amber_rounded,
// //               iconColor: _kWarning,
// //               title: 'PROJECT DISCLAIMER',
// //               content: _resolveText(
// //                 quoteData['disclaimer']?.toString(),
// //                 _DefaultQuoteTexts.disclaimer,
// //               ),
// //             ),
// //             const SizedBox(height: 16),

// //             // ── Execution scope heading ─────────────────────────────────────
// //             if (furnitures.isNotEmpty) ...[
// //               _DocSectionHeading(title: 'EXECUTION SCOPE & PRODUCT ESTIMATES'),
// //               const SizedBox(height: 10),
// //               ...furnitures.asMap().entries.map(
// //                 (e) => Padding(
// //                   padding: const EdgeInsets.only(bottom: 12),
// //                   child: _DocFurnitureBlock(
// //                     index: e.key + 1,
// //                     furniture: e.value,
// //                     formatCurrency: formatCurrency,
// //                   ),
// //                 ),
// //               ),
// //             ],

// //             // ── Technical hardware ──────────────────────────────────────────
// //             if (commonMaterials.isNotEmpty && commonTotal > 0) ...[
// //               _DocSectionHeading(
// //                 title: 'TECHNICAL HARDWARE / COMMON SITE MATERIALS',
// //               ),
// //               const SizedBox(height: 10),
// //               _DocCommonMaterialsTable(
// //                 items: commonMaterials,
// //                 formatCurrency: formatCurrency,
// //               ),
// //               const SizedBox(height: 14),
// //             ],

// //             // ── Grand total ─────────────────────────────────────────────────
// //             _DocGrandTotal(
// //               grandTotal: grandTotal,
// //               formatCurrency: formatCurrency,
// //             ),
// //             const SizedBox(height: 16),

// //             // ── Footer note ─────────────────────────────────────────────────
// //             Center(
// //               child: Text(
// //                 '© ${DateTime.now().year} Vertical Living – Official Quotation',
// //                 style: const TextStyle(
// //                   color: AppColors.textMuted,
// //                   fontSize: 10,
// //                   fontStyle: FontStyle.italic,
// //                 ),
// //               ),
// //             ),
// //             const SizedBox(height: 24),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }

// // // ── Document Header ─────────────────────────────────────────────────────────────

// // class _DocHeader extends StatelessWidget {
// //   final String quoteNo;
// //   final int version;
// //   final String dateStr;
// //   final String timeStr;

// //   const _DocHeader({
// //     required this.quoteNo,
// //     required this.version,
// //     required this.dateStr,
// //     required this.timeStr,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       padding: const EdgeInsets.all(14),
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(10),
// //         border: Border.all(color: _kDivider),
// //       ),
// //       child: Row(
// //         children: [
// //           // Logo
// //           Container(
// //             width: 54,
// //             height: 54,
// //             decoration: BoxDecoration(
// //               borderRadius: BorderRadius.circular(10),
// //               color: _kBlueLight,
// //             ),
// //             child: const Icon(
// //               Icons.home_work_outlined,
// //               color: AppColors.accentBlue,
// //               size: 28,
// //             ),
// //           ),
// //           const SizedBox(width: 12),
// //           // Brand
// //           const Expanded(
// //             child: Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Text(
// //                   'VERTICAL LIVING',
// //                   style: TextStyle(
// //                     color: AppColors.accentBlue,
// //                     fontSize: 18,
// //                     fontWeight: FontWeight.w900,
// //                     letterSpacing: 1,
// //                   ),
// //                 ),
// //                 Text(
// //                   'PREMIUM INTERIOR DESIGN & MODULAR EXECUTION',
// //                   style: TextStyle(
// //                     color: AppColors.textSecond,
// //                     fontSize: 9,
// //                     fontWeight: FontWeight.w500,
// //                     letterSpacing: 0.2,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           // Meta
// //           Column(
// //             crossAxisAlignment: CrossAxisAlignment.end,
// //             children: [
// //               _metaRow('QUOTE REF NO', quoteNo),
// //               _metaRow('DIVISION NO', 'R$version'),
// //               _metaRow('ISSUED ON', dateStr),
// //               _metaRow('TIMESTAMP', timeStr),
// //             ],
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _metaRow(String label, String value) => Padding(
// //     padding: const EdgeInsets.only(bottom: 2),
// //     child: Row(
// //       mainAxisSize: MainAxisSize.min,
// //       children: [
// //         Text(
// //           '$label   ',
// //           style: const TextStyle(
// //             color: AppColors.textMuted,
// //             fontSize: 8,
// //             fontWeight: FontWeight.w600,
// //             letterSpacing: 0.3,
// //           ),
// //         ),
// //         Text(
// //           value,
// //           style: const TextStyle(
// //             color: AppColors.textPrimary,
// //             fontSize: 10,
// //             fontWeight: FontWeight.w700,
// //           ),
// //         ),
// //       ],
// //     ),
// //   );
// // }

// // // ── Company Info Bar ────────────────────────────────────────────────────────────

// // class _CompanyInfoBar extends StatelessWidget {
// //   const _CompanyInfoBar();

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
// //       decoration: BoxDecoration(
// //         color: const Color(0xFFF0F6FF),
// //         borderRadius: BorderRadius.circular(8),
// //         border: Border.all(color: _kDivider),
// //       ),
// //       child: Row(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           _companyCol(
// //             icon: Icons.business_outlined,
// //             title: 'REGISTERED ENTITY',
// //             lines: const [
// //               'RAMS TECH CIRCLE (OPC) PVT LTD',
// //               'No-22, 13th Main Road, Anna Nagar',
// //               'West, Chennai – 600040',
// //             ],
// //           ),
// //           const SizedBox(width: 12),
// //           _companyCol(
// //             icon: Icons.phone_outlined,
// //             title: 'CONTACT DETAILS',
// //             lines: const ['—', 'info@verticallivng.com', '@verticallivng'],
// //           ),
// //           const SizedBox(width: 12),
// //           _companyCol(
// //             icon: Icons.verified_outlined,
// //             title: 'TAX REGISTRATION',
// //             lines: const ['GSTIN: 33AABCR6315Q1ZM', 'Status: Active'],
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _companyCol({
// //     required IconData icon,
// //     required String title,
// //     required List<String> lines,
// //   }) {
// //     return Expanded(
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Row(
// //             children: [
// //               Icon(icon, size: 10, color: AppColors.accentBlue),
// //               const SizedBox(width: 4),
// //               Text(
// //                 title,
// //                 style: const TextStyle(
// //                   color: AppColors.accentBlue,
// //                   fontSize: 9,
// //                   fontWeight: FontWeight.w700,
// //                   letterSpacing: 0.3,
// //                 ),
// //               ),
// //             ],
// //           ),
// //           const SizedBox(height: 4),
// //           ...lines.map(
// //             (l) => Padding(
// //               padding: const EdgeInsets.only(bottom: 1),
// //               child: Text(
// //                 l,
// //                 style: const TextStyle(
// //                   color: AppColors.textPrimary,
// //                   fontSize: 9,
// //                   height: 1.4,
// //                 ),
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ── Doc Info Box ────────────────────────────────────────────────────────────────

// // class _DocInfoBox extends StatelessWidget {
// //   final IconData icon;
// //   final String title;
// //   final String content;

// //   const _DocInfoBox({
// //     required this.icon,
// //     required this.title,
// //     required this.content,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       padding: const EdgeInsets.all(12),
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(8),
// //         border: Border.all(color: _kDivider),
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Row(
// //             children: [
// //               Icon(icon, color: AppColors.accentBlue, size: 11),
// //               const SizedBox(width: 4),
// //               Text(
// //                 title,
// //                 style: const TextStyle(
// //                   color: AppColors.accentBlue,
// //                   fontSize: 9,
// //                   fontWeight: FontWeight.w700,
// //                   letterSpacing: 0.3,
// //                 ),
// //               ),
// //             ],
// //           ),
// //           const SizedBox(height: 6),
// //           Text(
// //             content,
// //             style: const TextStyle(
// //               color: AppColors.textSecond,
// //               fontSize: 11,
// //               height: 1.5,
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ── Doc Text Section ────────────────────────────────────────────────────────────

// // class _DocTextSection extends StatefulWidget {
// //   final IconData icon;
// //   final Color iconColor;
// //   final String title;
// //   final String content;

// //   const _DocTextSection({
// //     required this.icon,
// //     required this.iconColor,
// //     required this.title,
// //     required this.content,
// //   });

// //   @override
// //   State<_DocTextSection> createState() => _DocTextSectionState();
// // }

// // class _DocTextSectionState extends State<_DocTextSection> {
// //   bool _expanded = false;
// //   static const _previewLength = 200;

// //   @override
// //   Widget build(BuildContext context) {
// //     if (widget.content.isEmpty) return const SizedBox.shrink();
// //     final isLong = widget.content.length > _previewLength;
// //     final displayText = isLong && !_expanded
// //         ? '${widget.content.substring(0, _previewLength)}…'
// //         : widget.content;

// //     return Container(
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(8),
// //         border: Border.all(color: _kDivider),
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           // Title bar with tinted background
// //           GestureDetector(
// //             onTap: isLong ? () => setState(() => _expanded = !_expanded) : null,
// //             child: Container(
// //               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
// //               decoration: BoxDecoration(
// //                 color: widget.iconColor.withOpacity(0.06),
// //                 border: Border(
// //                   bottom: BorderSide(color: _kDivider, width: 0.5),
// //                 ),
// //                 borderRadius: const BorderRadius.vertical(
// //                   top: Radius.circular(8),
// //                 ),
// //               ),
// //               child: Row(
// //                 children: [
// //                   Icon(widget.icon, size: 12, color: widget.iconColor),
// //                   const SizedBox(width: 6),
// //                   Expanded(
// //                     child: Text(
// //                       widget.title,
// //                       style: TextStyle(
// //                         color: widget.iconColor,
// //                         fontSize: 10,
// //                         fontWeight: FontWeight.w700,
// //                         letterSpacing: 0.4,
// //                       ),
// //                     ),
// //                   ),
// //                   if (isLong)
// //                     Row(
// //                       mainAxisSize: MainAxisSize.min,
// //                       children: [
// //                         Text(
// //                           _expanded ? 'Show less' : 'Show more',
// //                           style: const TextStyle(
// //                             color: AppColors.accentBlue,
// //                             fontSize: 9,
// //                             fontWeight: FontWeight.w600,
// //                           ),
// //                         ),
// //                         Icon(
// //                           _expanded
// //                               ? Icons.keyboard_arrow_up_rounded
// //                               : Icons.keyboard_arrow_down_rounded,
// //                           size: 14,
// //                           color: AppColors.accentBlue,
// //                         ),
// //                       ],
// //                     ),
// //                 ],
// //               ),
// //             ),
// //           ),
// //           Padding(
// //             padding: const EdgeInsets.all(12),
// //             child: Text(
// //               displayText,
// //               style: const TextStyle(
// //                 color: AppColors.textSecond,
// //                 fontSize: 11,
// //                 height: 1.65,
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ── Doc Section Heading ─────────────────────────────────────────────────────────

// // class _DocSectionHeading extends StatelessWidget {
// //   final String title;
// //   const _DocSectionHeading({required this.title});

// //   @override
// //   Widget build(BuildContext context) {
// //     return Row(
// //       children: [
// //         Container(
// //           width: 4,
// //           height: 16,
// //           decoration: BoxDecoration(
// //             color: AppColors.accentBlue,
// //             borderRadius: BorderRadius.circular(2),
// //           ),
// //         ),
// //         const SizedBox(width: 8),
// //         Text(
// //           title,
// //           style: const TextStyle(
// //             color: AppColors.accentBlue,
// //             fontSize: 12,
// //             fontWeight: FontWeight.w800,
// //             letterSpacing: 0.3,
// //           ),
// //         ),
// //       ],
// //     );
// //   }
// // }

// // // ── Doc Furniture Block ─────────────────────────────────────────────────────────

// // class _DocFurnitureBlock extends StatefulWidget {
// //   final int index;
// //   final dynamic furniture;
// //   final String Function(dynamic) formatCurrency;

// //   const _DocFurnitureBlock({
// //     required this.index,
// //     required this.furniture,
// //     required this.formatCurrency,
// //   });

// //   @override
// //   State<_DocFurnitureBlock> createState() => _DocFurnitureBlockState();
// // }

// // class _DocFurnitureBlockState extends State<_DocFurnitureBlock> {
// //   bool _expanded = true;

// //   @override
// //   Widget build(BuildContext context) {
// //     final name = widget.furniture['furnitureName']?.toString() ?? 'Product';
// //     final isNM = _isNonModularProduct(widget.furniture);
// //     final total = _resolveProductTotal(widget.furniture, isNM);
// //     final typeOfNMWork =
// //         widget.furniture['typeOfNonModularWork']?.toString() ?? '';

// //     String scope;
// //     if (isNM) {
// //       scope = widget.furniture['engineeringDescription']?.toString() ?? '';
// //     } else {
// //       final stored = widget.furniture['scopeOfWork']?.toString() ?? '';
// //       scope = stored.isNotEmpty
// //           ? stored
// //           : 'Comprehensive manufacturing and installation of $name as per the approved site measurements and material standards.';
// //     }

// //     final dim = widget.furniture['dimention'] as Map<String, dynamic>?;
// //     final works = widget.furniture['works'] as List<dynamic>? ?? [];
// //     final coreTotal = widget.furniture['coreMaterialsTotal'] ?? 0;
// //     final fittingsTotal = widget.furniture['fittingsAndAccessoriesTotal'] ?? 0;
// //     final gluesTotal = widget.furniture['gluesTotal'] ?? 0;
// //     final nbmsTotal = widget.furniture['nonBrandMaterialsTotal'] ?? 0;

// //     return Container(
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(10),
// //         border: Border.all(color: _kDivider),
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           // ── Card header ────────────────────────────────────────────────
// //           GestureDetector(
// //             onTap: () => setState(() => _expanded = !_expanded),
// //             child: Container(
// //               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
// //               decoration: const BoxDecoration(
// //                 color: _kBlueLight,
// //                 borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
// //               ),
// //               child: Row(
// //                 children: [
// //                   Container(
// //                     width: 24,
// //                     height: 24,
// //                     decoration: BoxDecoration(
// //                       color: AppColors.accentBlue,
// //                       borderRadius: BorderRadius.circular(5),
// //                     ),
// //                     child: Center(
// //                       child: Text(
// //                         '${widget.index}',
// //                         style: const TextStyle(
// //                           color: Colors.white,
// //                           fontSize: 11,
// //                           fontWeight: FontWeight.w800,
// //                         ),
// //                       ),
// //                     ),
// //                   ),
// //                   const SizedBox(width: 10),
// //                   Expanded(
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         Text(
// //                           name,
// //                           style: const TextStyle(
// //                             color: AppColors.accentBlue,
// //                             fontSize: 13,
// //                             fontWeight: FontWeight.w700,
// //                           ),
// //                         ),
// //                         if (isNM && typeOfNMWork.isNotEmpty)
// //                           Container(
// //                             margin: const EdgeInsets.only(top: 3),
// //                             padding: const EdgeInsets.symmetric(
// //                               horizontal: 6,
// //                               vertical: 2,
// //                             ),
// //                             decoration: BoxDecoration(
// //                               color: AppColors.accentBlue.withOpacity(0.12),
// //                               borderRadius: BorderRadius.circular(4),
// //                               border: Border.all(
// //                                 color: AppColors.accentBlue.withOpacity(0.3),
// //                               ),
// //                             ),
// //                             child: Text(
// //                               typeOfNMWork.toUpperCase(),
// //                               style: const TextStyle(
// //                                 color: AppColors.accentBlue,
// //                                 fontSize: 8,
// //                                 fontWeight: FontWeight.w700,
// //                                 letterSpacing: 0.4,
// //                               ),
// //                             ),
// //                           ),
// //                       ],
// //                     ),
// //                   ),
// //                   Text(
// //                     widget.formatCurrency(total),
// //                     style: const TextStyle(
// //                       color: _kSuccess,
// //                       fontSize: 14,
// //                       fontWeight: FontWeight.w800,
// //                     ),
// //                   ),
// //                   const SizedBox(width: 6),
// //                   Icon(
// //                     _expanded
// //                         ? Icons.keyboard_arrow_up_rounded
// //                         : Icons.keyboard_arrow_down_rounded,
// //                     color: AppColors.textMuted,
// //                     size: 20,
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ),

// //           if (_expanded) ...[
// //             Divider(height: 1, color: _kDivider),
// //             Padding(
// //               padding: const EdgeInsets.all(14),
// //               child: Column(
// //                 crossAxisAlignment: CrossAxisAlignment.start,
// //                 children: [
// //                   // Dimensions
// //                   if (dim != null && !isNM) ...[
// //                     _DimRow(dim: dim),
// //                     const SizedBox(height: 12),
// //                   ],

// //                   // Scope of Work
// //                   if (scope.isNotEmpty) ...[
// //                     _SubLabel(text: 'SCOPE OF WORK'),
// //                     const SizedBox(height: 6),
// //                     Container(
// //                       width: double.infinity,
// //                       padding: const EdgeInsets.all(12),
// //                       decoration: BoxDecoration(
// //                         color: _kBgPage,
// //                         borderRadius: BorderRadius.circular(7),
// //                         border: Border.all(color: _kDivider),
// //                       ),
// //                       child: Text(
// //                         scope,
// //                         style: const TextStyle(
// //                           color: AppColors.textSecond,
// //                           fontSize: 11,
// //                           height: 1.6,
// //                         ),
// //                       ),
// //                     ),
// //                     const SizedBox(height: 12),
// //                   ],

// //                   // Works table (non-modular)
// //                   if (isNM && works.isNotEmpty) ...[
// //                     _SubLabel(text: 'EXECUTION BREAKDOWN'),
// //                     const SizedBox(height: 6),
// //                     _DocWorksTable(
// //                       items: works,
// //                       formatCurrency: widget.formatCurrency,
// //                     ),
// //                     const SizedBox(height: 12),
// //                   ],

// //                   // Cost breakup (modular)
// //                   if (!isNM) ...[
// //                     _SubLabel(text: 'COST BREAK-UP'),
// //                     const SizedBox(height: 6),
// //                     _DocCostBreakup(
// //                       coreTotal: coreTotal,
// //                       fittingsTotal: fittingsTotal,
// //                       gluesTotal: gluesTotal,
// //                       nbmsTotal: nbmsTotal,
// //                       formatCurrency: widget.formatCurrency,
// //                     ),
// //                   ],
// //                 ],
// //               ),
// //             ),
// //           ],
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ── Dimension Row ───────────────────────────────────────────────────────────────

// // class _DimRow extends StatelessWidget {
// //   final Map<String, dynamic> dim;
// //   const _DimRow({required this.dim});

// //   @override
// //   Widget build(BuildContext context) {
// //     final dims = [
// //       {'label': 'Length', 'value': '${dim['width'] ?? 0} ft'},
// //       {'label': 'Height', 'value': '${dim['height'] ?? 0} ft'},
// //       {'label': 'Depth', 'value': '${dim['depth'] ?? 0} ft'},
// //     ];
// //     return Container(
// //       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
// //       decoration: BoxDecoration(
// //         color: _kBgPage,
// //         borderRadius: BorderRadius.circular(7),
// //         border: Border.all(color: _kDivider),
// //       ),
// //       child: Row(
// //         children: [
// //           const Icon(
// //             Icons.straighten_rounded,
// //             size: 13,
// //             color: AppColors.textMuted,
// //           ),
// //           const SizedBox(width: 8),
// //           const Text(
// //             'Dimensions',
// //             style: TextStyle(
// //               color: AppColors.textMuted,
// //               fontSize: 9,
// //               fontWeight: FontWeight.w600,
// //             ),
// //           ),
// //           const SizedBox(width: 12),
// //           ...dims.asMap().entries.map(
// //             (e) => Row(
// //               children: [
// //                 if (e.key > 0)
// //                   const Padding(
// //                     padding: EdgeInsets.symmetric(horizontal: 8),
// //                     child: Text(
// //                       '×',
// //                       style: TextStyle(
// //                         color: AppColors.textMuted,
// //                         fontSize: 14,
// //                       ),
// //                     ),
// //                   ),
// //                 Column(
// //                   crossAxisAlignment: CrossAxisAlignment.center,
// //                   children: [
// //                     Text(
// //                       e.value['label']!,
// //                       style: const TextStyle(
// //                         color: AppColors.textMuted,
// //                         fontSize: 8,
// //                         fontWeight: FontWeight.w500,
// //                       ),
// //                     ),
// //                     Text(
// //                       e.value['value']!,
// //                       style: const TextStyle(
// //                         color: AppColors.textPrimary,
// //                         fontSize: 12,
// //                         fontWeight: FontWeight.w700,
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ── Sub Label ───────────────────────────────────────────────────────────────────

// // class _SubLabel extends StatelessWidget {
// //   final String text;
// //   const _SubLabel({required this.text});

// //   @override
// //   Widget build(BuildContext context) => Text(
// //     text,
// //     style: const TextStyle(
// //       color: AppColors.textMuted,
// //       fontSize: 9,
// //       fontWeight: FontWeight.w700,
// //       letterSpacing: 0.5,
// //     ),
// //   );
// // }

// // // ── Doc Works Table ─────────────────────────────────────────────────────────────

// // class _DocWorksTable extends StatelessWidget {
// //   final List<dynamic> items;
// //   final String Function(dynamic) formatCurrency;
// //   const _DocWorksTable({required this.items, required this.formatCurrency});

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       decoration: BoxDecoration(
// //         border: Border.all(color: _kDivider),
// //         borderRadius: BorderRadius.circular(7),
// //       ),
// //       child: Column(
// //         children: [
// //           // Header
// //           Container(
// //             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
// //             decoration: const BoxDecoration(
// //               color: _kBlueLight,
// //               borderRadius: BorderRadius.vertical(top: Radius.circular(7)),
// //             ),
// //             child: Row(
// //               children: const [
// //                 Expanded(
// //                   flex: 3,
// //                   child: Text(
// //                     'DESCRIPTION',
// //                     style: TextStyle(
// //                       color: AppColors.accentBlue,
// //                       fontSize: 9,
// //                       fontWeight: FontWeight.w700,
// //                     ),
// //                   ),
// //                 ),
// //                 SizedBox(width: 8),
// //                 Text(
// //                   'SQ.FT',
// //                   style: TextStyle(
// //                     color: AppColors.accentBlue,
// //                     fontSize: 9,
// //                     fontWeight: FontWeight.w700,
// //                   ),
// //                 ),
// //                 SizedBox(width: 16),
// //                 Text(
// //                   'AMOUNT',
// //                   style: TextStyle(
// //                     color: AppColors.accentBlue,
// //                     fontSize: 9,
// //                     fontWeight: FontWeight.w700,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           ...items.asMap().entries.map((e) {
// //             final item = e.value;
// //             final isLast = e.key == items.length - 1;
// //             return Container(
// //               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
// //               decoration: BoxDecoration(
// //                 border: isLast
// //                     ? null
// //                     : const Border(
// //                         top: BorderSide(color: _kDivider, width: 0.5),
// //                       ),
// //               ),
// //               child: Row(
// //                 children: [
// //                   Expanded(
// //                     flex: 3,
// //                     child: Text(
// //                       item['workName']?.toString() ?? '—',
// //                       style: const TextStyle(
// //                         color: AppColors.textPrimary,
// //                         fontSize: 11,
// //                       ),
// //                     ),
// //                   ),
// //                   const SizedBox(width: 8),
// //                   Text(
// //                     item['totalSqft']?.toString() ?? '—',
// //                     style: const TextStyle(
// //                       color: AppColors.textSecond,
// //                       fontSize: 11,
// //                     ),
// //                   ),
// //                   const SizedBox(width: 16),
// //                   Text(
// //                     formatCurrency(item['totalAmount'] ?? item['total'] ?? 0),
// //                     style: const TextStyle(
// //                       color: _kSuccess,
// //                       fontSize: 11,
// //                       fontWeight: FontWeight.w700,
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             );
// //           }),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ── Doc Cost Breakup ────────────────────────────────────────────────────────────

// // class _DocCostBreakup extends StatelessWidget {
// //   final dynamic coreTotal;
// //   final dynamic fittingsTotal;
// //   final dynamic gluesTotal;
// //   final dynamic nbmsTotal;
// //   final String Function(dynamic) formatCurrency;

// //   const _DocCostBreakup({
// //     required this.coreTotal,
// //     required this.fittingsTotal,
// //     required this.gluesTotal,
// //     required this.nbmsTotal,
// //     required this.formatCurrency,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     final rows = [
// //       {'label': 'Core Materials (Plywood & Laminates)', 'value': coreTotal},
// //       {'label': 'Fittings & Accessories', 'value': fittingsTotal},
// //       {'label': 'Adhesives & Glues', 'value': gluesTotal},
// //       {'label': 'Non-Branded Materials', 'value': nbmsTotal},
// //     ];
// //     return Container(
// //       decoration: BoxDecoration(
// //         border: Border.all(color: _kDivider),
// //         borderRadius: BorderRadius.circular(7),
// //       ),
// //       child: Column(
// //         children: rows.asMap().entries.map((e) {
// //           final isLast = e.key == rows.length - 1;
// //           final val = double.tryParse((e.value['value'] ?? 0).toString()) ?? 0;
// //           return Container(
// //             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
// //             decoration: BoxDecoration(
// //               border: isLast
// //                   ? null
// //                   : const Border(
// //                       bottom: BorderSide(color: _kDivider, width: 0.5),
// //                     ),
// //             ),
// //             child: Row(
// //               children: [
// //                 Expanded(
// //                   child: Text(
// //                     e.value['label'].toString(),
// //                     style: const TextStyle(
// //                       color: AppColors.textSecond,
// //                       fontSize: 11,
// //                     ),
// //                   ),
// //                 ),
// //                 Text(
// //                   formatCurrency(val),
// //                   style: const TextStyle(
// //                     color: AppColors.textPrimary,
// //                     fontSize: 11,
// //                     fontWeight: FontWeight.w700,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           );
// //         }).toList(),
// //       ),
// //     );
// //   }
// // }

// // // ── Doc Common Materials Table ──────────────────────────────────────────────────

// // class _DocCommonMaterialsTable extends StatelessWidget {
// //   final List<dynamic> items;
// //   final String Function(dynamic) formatCurrency;
// //   const _DocCommonMaterialsTable({
// //     required this.items,
// //     required this.formatCurrency,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         border: Border.all(color: _kDivider),
// //         borderRadius: BorderRadius.circular(8),
// //       ),
// //       child: Column(
// //         children: [
// //           Container(
// //             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
// //             decoration: const BoxDecoration(
// //               color: _kBlueLight,
// //               borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
// //             ),
// //             child: Row(
// //               children: const [
// //                 Expanded(
// //                   flex: 2,
// //                   child: Text(
// //                     'ITEM',
// //                     style: TextStyle(
// //                       color: AppColors.accentBlue,
// //                       fontSize: 9,
// //                       fontWeight: FontWeight.w700,
// //                     ),
// //                   ),
// //                 ),
// //                 Expanded(
// //                   flex: 2,
// //                   child: Text(
// //                     'DESCRIPTION',
// //                     style: TextStyle(
// //                       color: AppColors.accentBlue,
// //                       fontSize: 9,
// //                       fontWeight: FontWeight.w700,
// //                     ),
// //                   ),
// //                 ),
// //                 Text(
// //                   'QTY',
// //                   style: TextStyle(
// //                     color: AppColors.accentBlue,
// //                     fontSize: 9,
// //                     fontWeight: FontWeight.w700,
// //                   ),
// //                 ),
// //                 SizedBox(width: 14),
// //                 Text(
// //                   'TOTAL',
// //                   style: TextStyle(
// //                     color: AppColors.accentBlue,
// //                     fontSize: 9,
// //                     fontWeight: FontWeight.w700,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           ...items.asMap().entries.map((e) {
// //             final item = e.value;
// //             final isLast = e.key == items.length - 1;
// //             return Container(
// //               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
// //               decoration: BoxDecoration(
// //                 border: isLast
// //                     ? null
// //                     : const Border(
// //                         top: BorderSide(color: _kDivider, width: 0.5),
// //                       ),
// //               ),
// //               child: Row(
// //                 children: [
// //                   Expanded(
// //                     flex: 2,
// //                     child: Text(
// //                       item['itemName']?.toString() ?? '—',
// //                       style: const TextStyle(
// //                         color: AppColors.textPrimary,
// //                         fontSize: 11,
// //                       ),
// //                     ),
// //                   ),
// //                   Expanded(
// //                     flex: 2,
// //                     child: Text(
// //                       item['description']?.toString() ?? '—',
// //                       style: const TextStyle(
// //                         color: AppColors.textSecond,
// //                         fontSize: 11,
// //                       ),
// //                     ),
// //                   ),
// //                   Text(
// //                     item['quantity']?.toString() ?? '—',
// //                     style: const TextStyle(
// //                       color: AppColors.textSecond,
// //                       fontSize: 11,
// //                     ),
// //                   ),
// //                   const SizedBox(width: 14),
// //                   Text(
// //                     formatCurrency(item['rowTotal'] ?? item['total'] ?? 0),
// //                     style: const TextStyle(
// //                       color: _kSuccess,
// //                       fontSize: 11,
// //                       fontWeight: FontWeight.w700,
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             );
// //           }),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ── Doc Grand Total ─────────────────────────────────────────────────────────────

// // class _DocGrandTotal extends StatelessWidget {
// //   final dynamic grandTotal;
// //   final String Function(dynamic) formatCurrency;
// //   const _DocGrandTotal({
// //     required this.grandTotal,
// //     required this.formatCurrency,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
// //       decoration: BoxDecoration(
// //         gradient: LinearGradient(
// //           colors: [
// //             AppColors.accentBlue.withOpacity(0.07),
// //             _kSuccess.withOpacity(0.07),
// //           ],
// //           begin: Alignment.topLeft,
// //           end: Alignment.bottomRight,
// //         ),
// //         borderRadius: BorderRadius.circular(12),
// //         border: Border.all(color: _kSuccess.withOpacity(0.35)),
// //       ),
// //       child: Row(
// //         children: [
// //           const Expanded(
// //             child: Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Text(
// //                   'GRAND TOTAL',
// //                   style: TextStyle(
// //                     color: AppColors.textSecond,
// //                     fontSize: 11,
// //                     fontWeight: FontWeight.w700,
// //                     letterSpacing: 0.5,
// //                   ),
// //                 ),
// //                 SizedBox(height: 2),
// //                 Text(
// //                   'Inclusive of all works',
// //                   style: TextStyle(color: AppColors.textMuted, fontSize: 11),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           Text(
// //             formatCurrency(grandTotal),
// //             style: const TextStyle(
// //               color: _kSuccess,
// //               fontSize: 26,
// //               fontWeight: FontWeight.w800,
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ═══════════════════════════════════════════════════════════════════════════════
// // // QUOTE CONTENT VIEW (Type 1 / 2 / 3) — unchanged from original
// // // ═══════════════════════════════════════════════════════════════════════════════

// // class _QuoteContentView extends StatelessWidget {
// //   final Map<String, dynamic> quoteData;
// //   final QuoteTemplateType templateType;
// //   final bool showStats;
// //   final String Function(dynamic) formatCurrency;

// //   const _QuoteContentView({
// //     required this.quoteData,
// //     required this.templateType,
// //     required this.showStats,
// //     required this.formatCurrency,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     final furnitures = quoteData['furnitures'] as List<dynamic>? ?? [];
// //     final commonMaterials =
// //         quoteData['commonMaterials'] as List<dynamic>? ?? [];

// //     return ListView(
// //       padding: const EdgeInsets.all(14),
// //       children: [
// //         ...furnitures.asMap().entries.map(
// //           (e) => Padding(
// //             padding: const EdgeInsets.only(bottom: 14),
// //             child: _ProductCard(
// //               index: e.key + 1,
// //               product: e.value,
// //               templateType: templateType,
// //               showStats: showStats,
// //               formatCurrency: formatCurrency,
// //             ),
// //           ),
// //         ),
// //         if (commonMaterials.isNotEmpty &&
// //             templateType != QuoteTemplateType.type2) ...[
// //           _CommonMaterialsCard(
// //             items: commonMaterials,
// //             formatCurrency: formatCurrency,
// //             showTotal: templateType != QuoteTemplateType.type3,
// //           ),
// //           const SizedBox(height: 14),
// //         ],
// //         _GrandTotalCard(quoteData: quoteData, formatCurrency: formatCurrency),
// //         const SizedBox(height: 24),
// //       ],
// //     );
// //   }
// // }

// // // ─── (All original _ProductCard, _BrandSpecsRow, _SectionLabel,
// // //      _CoreMaterialsTable, _SimpleItemsTable, _CommonMaterialsCard,
// // //      _WorkItemsTable, _GrandTotalCard remain EXACTLY as before) ──────────────

// // class _ProductCard extends StatefulWidget {
// //   final int index;
// //   final dynamic product;
// //   final QuoteTemplateType templateType;
// //   final bool showStats;
// //   final String Function(dynamic) formatCurrency;

// //   const _ProductCard({
// //     required this.index,
// //     required this.product,
// //     required this.templateType,
// //     required this.showStats,
// //     required this.formatCurrency,
// //   });

// //   @override
// //   State<_ProductCard> createState() => _ProductCardState();
// // }

// // class _ProductCardState extends State<_ProductCard> {
// //   bool _expanded = true;

// //   @override
// //   Widget build(BuildContext context) {
// //     final name = widget.product['furnitureName']?.toString() ?? 'Product';
// //     final isNonModular = _isNonModularProduct(widget.product);
// //     final effectiveTotal = _resolveProductTotal(widget.product, isNonModular);
// //     final coreMaterials =
// //         widget.product['coreMaterials'] as List<dynamic>? ?? [];
// //     final fittings =
// //         widget.product['fittingsAndAccessories'] as List<dynamic>? ?? [];
// //     final glues = widget.product['glues'] as List<dynamic>? ?? [];
// //     final nonBranded =
// //         widget.product['nonBrandMaterials'] as List<dynamic>? ?? [];
// //     final plywoodBrand = widget.product['plywoodBrand']?.toString() ?? '';
// //     final innerLam = widget.product['innerLaminateBrand']?.toString() ?? '';
// //     final outerLam = widget.product['outerLaminateBrand']?.toString() ?? '';
// //     final typeOfNonModularWork =
// //         widget.product['typeOfNonModularWork']?.toString() ?? '';
// //     final bool isType3 = widget.templateType == QuoteTemplateType.type3;
// //     final bool isType1 = widget.templateType == QuoteTemplateType.type1;

// //     return Container(
// //       decoration: BoxDecoration(
// //         color: AppColors.bgSurface,
// //         borderRadius: BorderRadius.circular(12),
// //         border: Border.all(color: _kDivider),
// //         boxShadow: [
// //           BoxShadow(
// //             color: Colors.black.withOpacity(0.03),
// //             blurRadius: 6,
// //             offset: const Offset(0, 2),
// //           ),
// //         ],
// //       ),
// //       child: Column(
// //         children: [
// //           GestureDetector(
// //             onTap: () => setState(() => _expanded = !_expanded),
// //             child: Container(
// //               padding: const EdgeInsets.all(14),
// //               decoration: BoxDecoration(
// //                 color: AppColors.accentBlue.withOpacity(0.03),
// //                 borderRadius: BorderRadius.vertical(
// //                   top: const Radius.circular(12),
// //                   bottom: _expanded ? Radius.zero : const Radius.circular(12),
// //                 ),
// //               ),
// //               child: Row(
// //                 children: [
// //                   Container(
// //                     width: 26,
// //                     height: 26,
// //                     decoration: BoxDecoration(
// //                       color: AppColors.accentBlue,
// //                       borderRadius: BorderRadius.circular(6),
// //                     ),
// //                     child: Center(
// //                       child: Text(
// //                         '${widget.index}',
// //                         style: const TextStyle(
// //                           color: Colors.white,
// //                           fontSize: 11,
// //                           fontWeight: FontWeight.w800,
// //                         ),
// //                       ),
// //                     ),
// //                   ),
// //                   const SizedBox(width: 10),
// //                   Expanded(
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         Text(
// //                           name,
// //                           style: const TextStyle(
// //                             color: AppColors.textPrimary,
// //                             fontSize: 13,
// //                             fontWeight: FontWeight.w700,
// //                           ),
// //                           maxLines: 2,
// //                           overflow: TextOverflow.ellipsis,
// //                         ),
// //                         if (isNonModular && typeOfNonModularWork.isNotEmpty)
// //                           Padding(
// //                             padding: const EdgeInsets.only(top: 4),
// //                             child: Container(
// //                               padding: const EdgeInsets.symmetric(
// //                                 horizontal: 6,
// //                                 vertical: 2,
// //                               ),
// //                               decoration: BoxDecoration(
// //                                 color: AppColors.accentBlue.withOpacity(0.1),
// //                                 borderRadius: BorderRadius.circular(4),
// //                                 border: Border.all(
// //                                   color: AppColors.accentBlue.withOpacity(0.3),
// //                                 ),
// //                               ),
// //                               child: Text(
// //                                 typeOfNonModularWork.toUpperCase(),
// //                                 style: const TextStyle(
// //                                   color: AppColors.accentBlue,
// //                                   fontSize: 9,
// //                                   fontWeight: FontWeight.w700,
// //                                   letterSpacing: 0.4,
// //                                 ),
// //                               ),
// //                             ),
// //                           ),
// //                       ],
// //                     ),
// //                   ),
// //                   const SizedBox(width: 8),
// //                   if (!isType3 && effectiveTotal > 0)
// //                     Text(
// //                       widget.formatCurrency(effectiveTotal),
// //                       style: const TextStyle(
// //                         color: _kSuccess,
// //                         fontSize: 13,
// //                         fontWeight: FontWeight.w800,
// //                       ),
// //                     ),
// //                   const SizedBox(width: 4),
// //                   Icon(
// //                     _expanded
// //                         ? Icons.keyboard_arrow_up_rounded
// //                         : Icons.keyboard_arrow_down_rounded,
// //                     color: AppColors.textMuted,
// //                     size: 20,
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ),
// //           if (_expanded) ...[
// //             Divider(height: 1, color: _kDivider),
// //             Padding(
// //               padding: const EdgeInsets.all(14),
// //               child: Column(
// //                 crossAxisAlignment: CrossAxisAlignment.start,
// //                 children: [
// //                   if (plywoodBrand.isNotEmpty ||
// //                       innerLam.isNotEmpty ||
// //                       outerLam.isNotEmpty) ...[
// //                     _BrandSpecsRow(
// //                       plywoodBrand: plywoodBrand,
// //                       innerLam: innerLam,
// //                       outerLam: outerLam,
// //                       fittingsBrands: fittings
// //                           .map((f) => f['brandName']?.toString() ?? '')
// //                           .where((b) => b.isNotEmpty)
// //                           .toSet()
// //                           .toList(),
// //                     ),
// //                     const SizedBox(height: 14),
// //                   ],
// //                   if (isNonModular) ...[
// //                     _SectionLabel(
// //                       title: 'Execution Breakdown',
// //                       total: effectiveTotal,
// //                       formatCurrency: widget.formatCurrency,
// //                       showTotal: !isType3,
// //                     ),
// //                     const SizedBox(height: 6),
// //                     _WorkItemsTable(
// //                       items: widget.product['works'] as List<dynamic>? ?? [],
// //                       showRate: isType1,
// //                       showArea: !isType3,
// //                       showAmount: !isType3,
// //                       formatCurrency: widget.formatCurrency,
// //                     ),
// //                   ] else ...[
// //                     _SectionLabel(
// //                       title: 'Core Materials',
// //                       total: widget.product['coreMaterialsTotal'],
// //                       formatCurrency: widget.formatCurrency,
// //                       showTotal: !isType3,
// //                     ),
// //                     const SizedBox(height: 6),
// //                     _CoreMaterialsTable(
// //                       items: coreMaterials,
// //                       templateType: widget.templateType,
// //                       showStats: widget.showStats,
// //                       formatCurrency: widget.formatCurrency,
// //                     ),
// //                     const SizedBox(height: 12),
// //                     _SectionLabel(
// //                       title: 'Fittings & Accessories',
// //                       total: widget.product['fittingsAndAccessoriesTotal'],
// //                       formatCurrency: widget.formatCurrency,
// //                       showTotal: !isType3,
// //                     ),
// //                     const SizedBox(height: 6),
// //                     _SimpleItemsTable(
// //                       items: fittings,
// //                       formatCurrency: widget.formatCurrency,
// //                       showTotal: !isType3,
// //                     ),
// //                     const SizedBox(height: 12),
// //                     _SectionLabel(
// //                       title: 'Adhesives & Glues',
// //                       total: widget.product['gluesTotal'],
// //                       formatCurrency: widget.formatCurrency,
// //                       showTotal: !isType3,
// //                     ),
// //                     const SizedBox(height: 6),
// //                     _SimpleItemsTable(
// //                       items: glues,
// //                       formatCurrency: widget.formatCurrency,
// //                       showTotal: !isType3,
// //                     ),
// //                     const SizedBox(height: 12),
// //                     _SectionLabel(
// //                       title: 'Non-Branded Materials',
// //                       total: widget.product['nonBrandMaterialsTotal'],
// //                       formatCurrency: widget.formatCurrency,
// //                       showTotal: !isType3,
// //                     ),
// //                     const SizedBox(height: 6),
// //                     _SimpleItemsTable(
// //                       items: nonBranded,
// //                       formatCurrency: widget.formatCurrency,
// //                       showTotal: !isType3,
// //                     ),
// //                   ],
// //                 ],
// //               ),
// //             ),
// //           ],
// //         ],
// //       ),
// //     );
// //   }
// // }

// // class _BrandSpecsRow extends StatelessWidget {
// //   final String plywoodBrand, innerLam, outerLam;
// //   final List<String> fittingsBrands;
// //   const _BrandSpecsRow({
// //     required this.plywoodBrand,
// //     required this.innerLam,
// //     required this.outerLam,
// //     required this.fittingsBrands,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     final specs = <Map<String, String>>[];
// //     if (plywoodBrand.isNotEmpty)
// //       specs.add({'label': 'Plywood', 'value': plywoodBrand});
// //     if (innerLam.isNotEmpty)
// //       specs.add({'label': 'Inner Lam', 'value': innerLam});
// //     if (outerLam.isNotEmpty)
// //       specs.add({'label': 'Outer Lam', 'value': outerLam});
// //     if (fittingsBrands.isNotEmpty)
// //       specs.add({'label': 'Fittings', 'value': fittingsBrands.join(', ')});
// //     if (specs.isEmpty) return const SizedBox.shrink();

// //     return Container(
// //       padding: const EdgeInsets.all(10),
// //       decoration: BoxDecoration(
// //         color: AppColors.accentBlue.withOpacity(0.04),
// //         borderRadius: BorderRadius.circular(8),
// //         border: Border.all(color: AppColors.accentBlue.withOpacity(0.15)),
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           const Text(
// //             'BRAND SPECIFICATIONS',
// //             style: TextStyle(
// //               color: AppColors.accentBlue,
// //               fontSize: 10,
// //               fontWeight: FontWeight.w700,
// //               letterSpacing: 0.4,
// //             ),
// //           ),
// //           const SizedBox(height: 8),
// //           Wrap(
// //             spacing: 8,
// //             runSpacing: 6,
// //             children: specs
// //                 .map(
// //                   (s) => Container(
// //                     padding: const EdgeInsets.symmetric(
// //                       horizontal: 8,
// //                       vertical: 4,
// //                     ),
// //                     decoration: BoxDecoration(
// //                       color: AppColors.bgSurface,
// //                       borderRadius: BorderRadius.circular(6),
// //                       border: Border.all(
// //                         color: AppColors.accentBlue.withOpacity(0.2),
// //                       ),
// //                     ),
// //                     child: RichText(
// //                       text: TextSpan(
// //                         children: [
// //                           TextSpan(
// //                             text: '${s['label']}: ',
// //                             style: const TextStyle(
// //                               color: AppColors.textMuted,
// //                               fontSize: 10,
// //                               fontWeight: FontWeight.w500,
// //                             ),
// //                           ),
// //                           TextSpan(
// //                             text: s['value'],
// //                             style: const TextStyle(
// //                               color: AppColors.accentBlue,
// //                               fontSize: 10,
// //                               fontWeight: FontWeight.w700,
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //                   ),
// //                 )
// //                 .toList(),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // class _SectionLabel extends StatelessWidget {
// //   final String title;
// //   final dynamic total;
// //   final String Function(dynamic) formatCurrency;
// //   final bool showTotal;
// //   const _SectionLabel({
// //     required this.title,
// //     required this.total,
// //     required this.formatCurrency,
// //     this.showTotal = true,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     final totalVal = total is double
// //         ? total
// //         : double.tryParse(total?.toString() ?? '0') ?? 0;
// //     return Row(
// //       children: [
// //         Container(
// //           width: 3,
// //           height: 14,
// //           decoration: BoxDecoration(
// //             color: AppColors.accentBlue,
// //             borderRadius: BorderRadius.circular(2),
// //           ),
// //         ),
// //         const SizedBox(width: 6),
// //         Text(
// //           title,
// //           style: const TextStyle(
// //             color: AppColors.textPrimary,
// //             fontSize: 12,
// //             fontWeight: FontWeight.w600,
// //           ),
// //         ),
// //         if (showTotal && total != null && totalVal > 0) ...[
// //           const SizedBox(width: 6),
// //           Text(
// //             '(${formatCurrency(total)})',
// //             style: const TextStyle(
// //               color: _kSuccess,
// //               fontSize: 11,
// //               fontWeight: FontWeight.w600,
// //             ),
// //           ),
// //         ],
// //       ],
// //     );
// //   }
// // }

// // class _CoreMaterialsTable extends StatelessWidget {
// //   final List<dynamic> items;
// //   final QuoteTemplateType templateType;
// //   final bool showStats;
// //   final String Function(dynamic) formatCurrency;
// //   const _CoreMaterialsTable({
// //     required this.items,
// //     required this.templateType,
// //     required this.showStats,
// //     required this.formatCurrency,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     if (items.isEmpty) return _emptyWidget();
// //     final bool isType1 = templateType == QuoteTemplateType.type1;
// //     final bool isType3 = templateType == QuoteTemplateType.type3;
// //     return Container(
// //       decoration: BoxDecoration(
// //         border: Border.all(color: _kDivider),
// //         borderRadius: BorderRadius.circular(8),
// //       ),
// //       child: SingleChildScrollView(
// //         scrollDirection: Axis.horizontal,
// //         child: DataTable(
// //           headingRowHeight: 34,
// //           dataRowMinHeight: 42,
// //           dataRowMaxHeight: 54,
// //           horizontalMargin: 12,
// //           columnSpacing: 14,
// //           headingRowColor: WidgetStateProperty.all(
// //             AppColors.accentBlue.withOpacity(0.05),
// //           ),
// //           columns: [
// //             _col('IMAGE'),
// //             _col('ITEM'),
// //             if (isType1 && showStats) ...[
// //               _col('PLY QTY'),
// //               _col('PLY THK'),
// //               _col('IN QTY'),
// //               _col('IN THK'),
// //               _col('OUT QTY'),
// //               _col('OUT THK'),
// //             ],
// //             if (!isType3) _col('TOTAL', numeric: true),
// //           ],
// //           rows: items.map((item) {
// //             return DataRow(
// //               cells: [
// //                 DataCell(_imageCell(item['imageUrl']?.toString())),
// //                 DataCell(
// //                   Text(
// //                     item['itemName']?.toString() ?? '—',
// //                     style: const TextStyle(
// //                       color: AppColors.textPrimary,
// //                       fontSize: 12,
// //                     ),
// //                   ),
// //                 ),
// //                 if (isType1 && showStats) ...[
// //                   DataCell(_numText(item['plywoodQty'])),
// //                   DataCell(_numText(item['plywoodThickness'])),
// //                   DataCell(_numText(item['innerLaminateQty'])),
// //                   DataCell(_numText(item['innerLaminateThickness'])),
// //                   DataCell(_numText(item['outerLaminateQty'])),
// //                   DataCell(_numText(item['outerLaminateThickness'])),
// //                 ],
// //                 if (!isType3)
// //                   DataCell(
// //                     Text(
// //                       formatCurrency(item['rowTotal'] ?? item['total'] ?? 0),
// //                       style: const TextStyle(
// //                         color: _kSuccess,
// //                         fontSize: 12,
// //                         fontWeight: FontWeight.w700,
// //                       ),
// //                     ),
// //                   ),
// //               ],
// //             );
// //           }).toList(),
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _imageCell(String? url) {
// //     if (url == null || url.isEmpty) {
// //       return Container(
// //         width: 34,
// //         height: 34,
// //         decoration: BoxDecoration(
// //           color: AppColors.bgMain,
// //           borderRadius: BorderRadius.circular(6),
// //         ),
// //         child: const Icon(
// //           Icons.image_outlined,
// //           color: AppColors.textMuted,
// //           size: 16,
// //         ),
// //       );
// //     }
// //     return ClipRRect(
// //       borderRadius: BorderRadius.circular(6),
// //       child: Image.network(
// //         url,
// //         width: 34,
// //         height: 34,
// //         fit: BoxFit.cover,
// //         errorBuilder: (_, __, ___) => Container(
// //           width: 34,
// //           height: 34,
// //           color: AppColors.bgMain,
// //           child: const Icon(
// //             Icons.broken_image_outlined,
// //             color: AppColors.textMuted,
// //             size: 16,
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   Text _numText(dynamic val) => Text(
// //     val?.toString() ?? '0',
// //     style: const TextStyle(color: AppColors.textSecond, fontSize: 12),
// //   );
// //   DataColumn _col(String label, {bool numeric = false}) => DataColumn(
// //     numeric: numeric,
// //     label: Text(
// //       label,
// //       style: const TextStyle(
// //         color: AppColors.textMuted,
// //         fontSize: 10,
// //         fontWeight: FontWeight.w600,
// //       ),
// //     ),
// //   );
// //   Widget _emptyWidget() => Container(
// //     width: double.infinity,
// //     padding: const EdgeInsets.symmetric(vertical: 14),
// //     decoration: BoxDecoration(
// //       color: AppColors.bgMain,
// //       borderRadius: BorderRadius.circular(8),
// //     ),
// //     child: const Text(
// //       '—',
// //       textAlign: TextAlign.center,
// //       style: TextStyle(color: AppColors.textMuted, fontSize: 13),
// //     ),
// //   );
// // }

// // class _SimpleItemsTable extends StatelessWidget {
// //   final List<dynamic> items;
// //   final String Function(dynamic) formatCurrency;
// //   final bool showTotal;
// //   const _SimpleItemsTable({
// //     required this.items,
// //     required this.formatCurrency,
// //     this.showTotal = true,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     if (items.isEmpty) {
// //       return Container(
// //         width: double.infinity,
// //         padding: const EdgeInsets.symmetric(vertical: 12),
// //         decoration: BoxDecoration(
// //           color: AppColors.bgMain,
// //           borderRadius: BorderRadius.circular(8),
// //           border: Border.all(color: _kDivider),
// //         ),
// //         child: const Text(
// //           '—',
// //           textAlign: TextAlign.center,
// //           style: TextStyle(color: AppColors.textMuted, fontSize: 12),
// //         ),
// //       );
// //     }
// //     return Container(
// //       decoration: BoxDecoration(
// //         border: Border.all(color: _kDivider),
// //         borderRadius: BorderRadius.circular(8),
// //       ),
// //       child: SingleChildScrollView(
// //         scrollDirection: Axis.horizontal,
// //         child: DataTable(
// //           headingRowHeight: 32,
// //           dataRowMinHeight: 40,
// //           dataRowMaxHeight: 46,
// //           horizontalMargin: 12,
// //           columnSpacing: 14,
// //           headingRowColor: WidgetStateProperty.all(
// //             AppColors.accentBlue.withOpacity(0.04),
// //           ),
// //           columns: [
// //             _col('ITEM'),
// //             _col('DESC'),
// //             _col('QTY'),
// //             if (showTotal) _col('TOTAL', numeric: true),
// //           ],
// //           rows: items.map((item) {
// //             return DataRow(
// //               cells: [
// //                 DataCell(
// //                   Text(
// //                     item['itemName']?.toString() ?? '—',
// //                     style: const TextStyle(
// //                       color: AppColors.textPrimary,
// //                       fontSize: 12,
// //                     ),
// //                   ),
// //                 ),
// //                 DataCell(
// //                   Text(
// //                     item['description']?.toString() ?? '—',
// //                     style: const TextStyle(
// //                       color: AppColors.textSecond,
// //                       fontSize: 11,
// //                     ),
// //                   ),
// //                 ),
// //                 DataCell(
// //                   Text(
// //                     item['quantity']?.toString() ?? '—',
// //                     style: const TextStyle(
// //                       color: AppColors.textSecond,
// //                       fontSize: 12,
// //                     ),
// //                   ),
// //                 ),
// //                 if (showTotal)
// //                   DataCell(
// //                     Text(
// //                       formatCurrency(item['rowTotal'] ?? item['total'] ?? 0),
// //                       style: const TextStyle(
// //                         color: _kSuccess,
// //                         fontSize: 12,
// //                         fontWeight: FontWeight.w700,
// //                       ),
// //                     ),
// //                   ),
// //               ],
// //             );
// //           }).toList(),
// //         ),
// //       ),
// //     );
// //   }

// //   DataColumn _col(String label, {bool numeric = false}) => DataColumn(
// //     numeric: numeric,
// //     label: Text(
// //       label,
// //       style: const TextStyle(
// //         color: AppColors.textMuted,
// //         fontSize: 10,
// //         fontWeight: FontWeight.w600,
// //       ),
// //     ),
// //   );
// // }

// // class _CommonMaterialsCard extends StatefulWidget {
// //   final List<dynamic> items;
// //   final String Function(dynamic) formatCurrency;
// //   final bool showTotal;
// //   const _CommonMaterialsCard({
// //     required this.items,
// //     required this.formatCurrency,
// //     this.showTotal = true,
// //   });

// //   @override
// //   State<_CommonMaterialsCard> createState() => _CommonMaterialsCardState();
// // }

// // class _CommonMaterialsCardState extends State<_CommonMaterialsCard> {
// //   bool _expanded = true;

// //   @override
// //   Widget build(BuildContext context) {
// //     final sectionTotal = widget.items.fold<double>(
// //       0,
// //       (sum, item) =>
// //           sum + (double.tryParse((item['rowTotal'] ?? 0).toString()) ?? 0),
// //     );
// //     return Container(
// //       decoration: BoxDecoration(
// //         color: AppColors.bgSurface,
// //         borderRadius: BorderRadius.circular(12),
// //         border: Border.all(color: _kDivider),
// //         boxShadow: [
// //           BoxShadow(
// //             color: Colors.black.withOpacity(0.03),
// //             blurRadius: 6,
// //             offset: const Offset(0, 2),
// //           ),
// //         ],
// //       ),
// //       child: Column(
// //         children: [
// //           GestureDetector(
// //             onTap: () => setState(() => _expanded = !_expanded),
// //             child: Container(
// //               padding: const EdgeInsets.all(14),
// //               decoration: BoxDecoration(
// //                 color: AppColors.accentBlue.withOpacity(0.03),
// //                 borderRadius: BorderRadius.vertical(
// //                   top: const Radius.circular(12),
// //                   bottom: _expanded ? Radius.zero : const Radius.circular(12),
// //                 ),
// //               ),
// //               child: Row(
// //                 children: [
// //                   Container(
// //                     width: 26,
// //                     height: 26,
// //                     decoration: BoxDecoration(
// //                       color: _kWarning,
// //                       borderRadius: BorderRadius.circular(6),
// //                     ),
// //                     child: const Center(
// //                       child: Icon(
// //                         Icons.hardware_outlined,
// //                         size: 14,
// //                         color: Colors.white,
// //                       ),
// //                     ),
// //                   ),
// //                   const SizedBox(width: 10),
// //                   const Expanded(
// //                     child: Text(
// //                       'Common Site Materials',
// //                       style: TextStyle(
// //                         color: AppColors.textPrimary,
// //                         fontSize: 13,
// //                         fontWeight: FontWeight.w700,
// //                       ),
// //                     ),
// //                   ),
// //                   if (widget.showTotal)
// //                     Text(
// //                       widget.formatCurrency(sectionTotal),
// //                       style: const TextStyle(
// //                         color: _kSuccess,
// //                         fontSize: 13,
// //                         fontWeight: FontWeight.w800,
// //                       ),
// //                     ),
// //                   const SizedBox(width: 4),
// //                   Icon(
// //                     _expanded
// //                         ? Icons.keyboard_arrow_up_rounded
// //                         : Icons.keyboard_arrow_down_rounded,
// //                     color: AppColors.textMuted,
// //                     size: 20,
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ),
// //           if (_expanded) ...[
// //             Divider(height: 1, color: _kDivider),
// //             Padding(
// //               padding: const EdgeInsets.all(14),
// //               child: _SimpleItemsTable(
// //                 items: widget.items,
// //                 formatCurrency: widget.formatCurrency,
// //                 showTotal: widget.showTotal,
// //               ),
// //             ),
// //           ],
// //         ],
// //       ),
// //     );
// //   }
// // }

// // class _WorkItemsTable extends StatelessWidget {
// //   final List<dynamic> items;
// //   final bool showRate, showArea, showAmount;
// //   final String Function(dynamic) formatCurrency;
// //   const _WorkItemsTable({
// //     required this.items,
// //     required this.showRate,
// //     required this.showArea,
// //     required this.showAmount,
// //     required this.formatCurrency,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     if (items.isEmpty) {
// //       return Container(
// //         width: double.infinity,
// //         padding: const EdgeInsets.symmetric(vertical: 12),
// //         decoration: BoxDecoration(
// //           color: AppColors.bgMain,
// //           borderRadius: BorderRadius.circular(8),
// //           border: Border.all(color: _kDivider),
// //         ),
// //         child: const Text(
// //           '—',
// //           textAlign: TextAlign.center,
// //           style: TextStyle(color: AppColors.textMuted, fontSize: 12),
// //         ),
// //       );
// //     }
// //     return Container(
// //       decoration: BoxDecoration(
// //         border: Border.all(color: _kDivider),
// //         borderRadius: BorderRadius.circular(8),
// //       ),
// //       child: SingleChildScrollView(
// //         scrollDirection: Axis.horizontal,
// //         child: DataTable(
// //           headingRowHeight: 34,
// //           dataRowMinHeight: 42,
// //           horizontalMargin: 12,
// //           columnSpacing: 16,
// //           headingRowColor: WidgetStateProperty.all(
// //             AppColors.accentBlue.withOpacity(0.05),
// //           ),
// //           columns: [
// //             _col('DESCRIPTION'),
// //             if (showArea) _col('SQ.FT', numeric: true),
// //             if (showRate) _col('RATE', numeric: true),
// //             if (showAmount) _col('AMOUNT', numeric: true),
// //           ],
// //           rows: items.map((item) {
// //             return DataRow(
// //               cells: [
// //                 DataCell(
// //                   Text(
// //                     item['workName']?.toString() ?? '—',
// //                     style: const TextStyle(
// //                       color: AppColors.textPrimary,
// //                       fontSize: 12,
// //                     ),
// //                   ),
// //                 ),
// //                 if (showArea)
// //                   DataCell(
// //                     Text(
// //                       item['totalSqft']?.toString() ?? '—',
// //                       style: const TextStyle(
// //                         color: AppColors.textSecond,
// //                         fontSize: 12,
// //                       ),
// //                     ),
// //                   ),
// //                 if (showRate)
// //                   DataCell(
// //                     Text(
// //                       item['rate'] != null ? '₹${item['rate']}' : '—',
// //                       style: const TextStyle(
// //                         color: AppColors.textSecond,
// //                         fontSize: 12,
// //                       ),
// //                     ),
// //                   ),
// //                 if (showAmount)
// //                   DataCell(
// //                     Text(
// //                       formatCurrency(item['totalAmount'] ?? item['total'] ?? 0),
// //                       style: const TextStyle(
// //                         color: _kSuccess,
// //                         fontSize: 12,
// //                         fontWeight: FontWeight.w700,
// //                       ),
// //                     ),
// //                   ),
// //               ],
// //             );
// //           }).toList(),
// //         ),
// //       ),
// //     );
// //   }

// //   DataColumn _col(String label, {bool numeric = false}) => DataColumn(
// //     numeric: numeric,
// //     label: Text(
// //       label,
// //       style: const TextStyle(
// //         color: AppColors.accentBlue,
// //         fontSize: 10,
// //         fontWeight: FontWeight.w600,
// //       ),
// //     ),
// //   );
// // }

// // class _GrandTotalCard extends StatelessWidget {
// //   final Map<String, dynamic> quoteData;
// //   final String Function(dynamic) formatCurrency;
// //   const _GrandTotalCard({
// //     required this.quoteData,
// //     required this.formatCurrency,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     final grandTotal = quoteData['grandTotal'] ?? quoteData['totalCost'] ?? 0;
// //     return Container(
// //       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
// //       decoration: BoxDecoration(
// //         gradient: LinearGradient(
// //           colors: [
// //             AppColors.accentBlue.withOpacity(0.06),
// //             _kSuccess.withOpacity(0.06),
// //           ],
// //           begin: Alignment.topLeft,
// //           end: Alignment.bottomRight,
// //         ),
// //         borderRadius: BorderRadius.circular(14),
// //         border: Border.all(color: _kSuccess.withOpacity(0.3)),
// //       ),
// //       child: Row(
// //         children: [
// //           const Expanded(
// //             child: Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Text(
// //                   'GRAND TOTAL',
// //                   style: TextStyle(
// //                     color: AppColors.textSecond,
// //                     fontSize: 11,
// //                     fontWeight: FontWeight.w700,
// //                     letterSpacing: 0.5,
// //                   ),
// //                 ),
// //                 SizedBox(height: 2),
// //                 Text(
// //                   'Inclusive of all works',
// //                   style: TextStyle(color: AppColors.textMuted, fontSize: 11),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           Text(
// //             formatCurrency(grandTotal),
// //             style: const TextStyle(
// //               color: _kSuccess,
// //               fontSize: 26,
// //               fontWeight: FontWeight.w800,
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }
// import 'dart:typed_data';

// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:printing/printing.dart';
// import 'package:vertical_living/services/quote/client_quote_apis.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/clientquotepdf.dart';

// // ─── Constants ─────────────────────────────────────────────────────────────────

// const _kSuccess = Color(0xFF22C55E);
// const _kError = Color(0xFFEF4444);
// const _kWarning = Color(0xFFF97316);
// const _kDivider = Color(0xFFE2E8F0);
// const _kBgPage = Color(0xFFF8FAFC);
// const _kBlueLight = Color(0xFFEFF6FF);

// // ─── Text sanitizer ─────────────────────────────────────────────────────────────
// // Strips stray emoji / variation-selector / control glyphs that sometimes get
// // pasted into rich-text fields (these render as a small odd square/symbol).
// String _cleanText(String input) {
//   if (input.isEmpty) return input;
//   final buffer = StringBuffer();
//   for (final rune in input.runes) {
//     // Keep normal printable ASCII, common punctuation, whitespace, and the
//     // Indian Rupee sign (U+20B9). Strip emoji/symbol blocks and variation
//     // selectors / zero-width characters that show up as a stray glyph.
//     final isBasicPrintable = rune >= 0x09 && rune <= 0x7E;
//     final isRupee = rune == 0x20B9;
//     final isCommonPunctuation =
//         rune == 0x2018 || // ‘
//         rune == 0x2019 || // ’
//         rune == 0x201C || // “
//         rune == 0x201D || // ”
//         rune == 0x2013 || // –
//         rune == 0x2014 || // —
//         rune == 0x2022 || // •
//         rune == 0x00D7; // ×
//     if (isBasicPrintable || isRupee || isCommonPunctuation) {
//       buffer.writeCharCode(rune);
//     } else if (rune == 0x0A || rune == 0x0D) {
//       buffer.writeCharCode(rune);
//     }
//     // Anything else (emoji, variation selectors, dingbats, etc.) is dropped.
//   }
//   return buffer.toString();
// }

// // ─── Default Quote Texts ───────────────────────────────────────────────────────

// class _DefaultQuoteTexts {
//   static const included = '''• Modular Furniture (As per Approved Design)
//   Supply and installation of modular furniture strictly as per the final approved designs, layouts, dimensions, and specifications.

// • Materials & Hardware (As Specified in the Quote)
//   Quality raw materials including boards/plywood, laminates/finishes, and premium hardware as mentioned in this quotation by brand, model, thickness, and finish.

// • Factory Finish & Edge Banding (2mm Standard Finish)
//   Professional factory finish with 2mm edge banding as part of the standard manufacturing process for the selected materials and finishes.''';

//   static const excluded =
//       '''• Electrical, Plumbing, Painting & Civil Works (Unless Specifically Quoted)
//   Electrical works, plumbing works, painting, wall cutting/chasing, patchwork, plastering, and any other civil modifications are not included unless they are specifically mentioned in this quotation.

// • Appliances, Lights & Loose Accessories
//   Appliances, lights, fixtures, decorative fittings, and loose accessories are not included unless explicitly specified in the quotation.

// • Debris Removal, Permissions & Third-Party Charges
//   Debris removal, waste disposal, building permissions, society or association charges, parking or loading fees, lift usage charges, and any third-party coordination or approvals are not included unless clearly mentioned in this quotation.''';

//   static const free =
//       '''Complimentary (Applicable for projects above ₹5,00,000):

//   Electrical labour for open-wall wiring only
//   Excludes wall cutting/chasing, plastering, patchwork, painting
//   Excludes all electrical materials and accessories
//   Subject to Complimentary Terms mentioned in Disclaimer''';

//   static const terms = '''Vertical Living – PAYMENT TERMS
// ------------------------------------------------------------
// MILESTONE | AMOUNT | WORK INCLUDED
// ◆ Booking Advance: INR 10,000 (fixed) (Site visit, discussion, proposal)
// ◆ Design Approval: INR 15,000 (fixed) (2D/3D design, site measurement, BOQ)
// ◆ Procurement: 80% of total (Material purchase, fabrication initiation)
// ◆ Execution: 10% of total (Installation, finishing, electrical/plumbing)
// ◆ Handover: 10% of total (Snag closure, cleaning, final handover)

// PAYMENT TERMS AND CONDITIONS
// ------------------------------------------------------------
// • Delayed Payments: Interest of 2% per month applies after 5 working days.
// • GST: Added as applicable by law.
// • Forfeiture Clause: If next milestone is not paid within 7 days, previous fixed payments (INR 25,000) are forfeited.
// • Legal Validity: Acceptance via digital/physical signature or email is enforceable under the IT Act, 2000.''';

//   static const disclaimer = '''DISCLAIMER, PRELIMINARY ESTIMATE & CHANGE CONTROL
// ------------------------------------------------------------
// 1. PURPOSE OF PRELIMINARY QUOTES: Any rough estimate or sqft-based pricing is shared solely to help the Client assess budget feasibility.
// 2. INDICATIVE NATURE OF QUOTES: Rates shared without complete inputs are only indicative and not binding.
// 3. DESIGN FINALITY: All dimensions, finishes, and specifications are based on details approved at the time of quotation.
// 4. SCOPE BOUNDARIES: Covers only explicitly mentioned items.
// 5. MATERIAL & PRICE FLUCTUATIONS: Materials are subject to market availability and price changes.
// 6. TIMELINE DEPENDENCIES: Estimates depend on timely approvals and site readiness.
// 7. CLIENT APPROVALS: Approvals given via email, WhatsApp, or signature are final.
// 8. SITE CONDITIONS: Hidden structural defects discovered during execution are out of scope.
// 9. NO COMMITMENT: No price or timeline is locked until a detailed final quotation is formally approved.
// 10. NO VERBAL COMMITMENTS: Only specifications recorded in writing within this document shall be binding.
// 11. FORCE MAJEURE: The Company is not liable for delays caused by strikes, lockdowns, or natural calamities.''';
// }

// // ─── Helpers ───────────────────────────────────────────────────────────────────

// double _resolveProductTotal(dynamic product, bool isNonModular) {
//   final stored =
//       double.tryParse((product['furnitureTotal'] ?? 0).toString()) ?? 0;
//   if (stored > 0) return stored;
//   if (!isNonModular) return stored;
//   final works = product['works'] as List<dynamic>? ?? [];
//   return works.fold<double>(
//     0,
//     (sum, w) =>
//         sum + (double.tryParse((w['totalAmount'] ?? 0).toString()) ?? 0),
//   );
// }

// bool _isNonModularProduct(dynamic product) {
//   final raw =
//       product['typeOfWork']?.toString().toLowerCase().replaceAll('-', '') ??
//       'modular';
//   return raw == 'nonmodular';
// }

// // ─── Template Type ─────────────────────────────────────────────────────────────

// enum QuoteTemplateType {
//   type1('Detailed Quote'),
//   type2('Type 2'),
//   type3('Type 3'),
//   type4('Type 4');

//   final String label;
//   const QuoteTemplateType(this.label);
// }

// // ─── Main Page ─────────────────────────────────────────────────────────────────

// class ClientQuoteDetailPage extends StatefulWidget {
//   final String organizationId;
//   final String quoteId;
//   final String quoteName;
//   final String quoteNo;

//   const ClientQuoteDetailPage({
//     super.key,
//     required this.organizationId,
//     required this.quoteId,
//     required this.quoteName,
//     required this.quoteNo,
//   });

//   @override
//   State<ClientQuoteDetailPage> createState() => _ClientQuoteDetailPageState();
// }

// class _ClientQuoteDetailPageState extends State<ClientQuoteDetailPage> {
//   Map<String, dynamic>? _quoteData;
//   bool _isLoading = true;
//   String? _error;

//   QuoteTemplateType _templateType = QuoteTemplateType.type4;

//   bool _isSendingToPayment = false;
//   bool _isCreatingOrder = false;
//   bool _isGeneratingPdf = false;

//   @override
//   void initState() {
//     super.initState();
//     _fetchQuote();
//   }

//   Future<void> _fetchQuote() async {
//     setState(() {
//       _isLoading = true;
//       _error = null;
//     });
//     try {
//       final res = await ClientQuoteApis.getSingleClientQuote(
//         widget.organizationId,
//         widget.quoteId,
//       );
//       final raw = res is Map<String, dynamic> ? res : <String, dynamic>{};
//       final data = raw['data'] ?? raw;
//       setState(() {
//         _quoteData = data as Map<String, dynamic>?;
//         _isLoading = false;
//       });
//     } catch (e) {
//       setState(() {
//         _error = e.toString();
//         _isLoading = false;
//       });
//     }
//   }

//   Future<void> _createOrderFromQuote() async {
//     if (_isCreatingOrder) return;
//     setState(() => _isCreatingOrder = true);
//     try {
//       await ClientQuoteApis.createOrderMaterial(widget.quoteId);
//       if (mounted) _showSnack('Order created successfully', _kSuccess);
//     } catch (e) {
//       if (mounted) _showSnack('Order creation failed: $e', _kError);
//     } finally {
//       if (mounted) setState(() => _isCreatingOrder = false);
//     }
//   }

//   Future<void> _sendToPayment() async {
//     final confirmed = await _showConfirmDialog(
//       title: 'Send to Payment',
//       message: 'Are you sure you want to send this quote to payment stage?',
//       confirmLabel: 'Send',
//       confirmColor: _kSuccess,
//     );
//     if (!confirmed) return;
//     setState(() => _isSendingToPayment = true);
//     try {
//       await ClientQuoteApis.storeToPaymentStage(
//         widget.organizationId,
//         widget.quoteId,
//       );
//       if (mounted) _showSnack('Quote sent to payment stage', _kSuccess);
//     } catch (e) {
//       if (mounted) _showSnack('Failed: $e', _kError);
//     } finally {
//       if (mounted) setState(() => _isSendingToPayment = false);
//     }
//   }

//   /// ── PDF generation — works for ALL template types client-side ──────────────
//   Future<void> _generatePdf() async {
//     if (_quoteData == null) return;
//     setState(() => _isGeneratingPdf = true);
//     try {
//       await generateAndShowQuotePdf(
//         context: context,
//         quoteData: _quoteData!,
//         templateType:
//             _templateType.name, // 'type1' | 'type2' | 'type3' | 'type4'
//         quoteName: widget.quoteName,
//         quoteNo: widget.quoteNo,
//       );
//     } catch (e) {
//       if (mounted) _showSnack('PDF generation failed: $e', _kError);
//     } finally {
//       if (mounted) setState(() => _isGeneratingPdf = false);
//     }
//   }

//   Future<bool> _showConfirmDialog({
//     required String title,
//     required String message,
//     required String confirmLabel,
//     required Color confirmColor,
//   }) async {
//     final result = await showDialog<bool>(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         backgroundColor: AppColors.bgSurface,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
//         title: Text(
//           title,
//           style: const TextStyle(
//             color: AppColors.textPrimary,
//             fontSize: 16,
//             fontWeight: FontWeight.w700,
//           ),
//         ),
//         content: Text(
//           message,
//           style: const TextStyle(
//             color: AppColors.textSecond,
//             fontSize: 14,
//             height: 1.5,
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx, false),
//             child: const Text(
//               'Cancel',
//               style: TextStyle(color: AppColors.textSecond),
//             ),
//           ),
//           ElevatedButton(
//             onPressed: () => Navigator.pop(ctx, true),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: confirmColor,
//               elevation: 0,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(8),
//               ),
//             ),
//             child: Text(
//               confirmLabel,
//               style: const TextStyle(color: Colors.white),
//             ),
//           ),
//         ],
//       ),
//     );
//     return result ?? false;
//   }

//   void _showSnack(String msg, Color color) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(msg),
//         backgroundColor: color,
//         behavior: SnackBarBehavior.floating,
//       ),
//     );
//   }

//   String _formatCurrency(dynamic val) {
//     if (val == null) return '₹0';
//     final num = double.tryParse(val.toString()) ?? 0;
//     return NumberFormat.currency(
//       locale: 'en_IN',
//       symbol: '₹',
//       decimalDigits: 0,
//     ).format(num);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.bgMain,
//       body: Column(
//         children: [
//           _buildTopBar(),
//           if (!_isLoading && _error == null) _buildActionBar(),
//           Expanded(
//             child: _isLoading
//                 ? const Center(
//                     child: CircularProgressIndicator(
//                       color: AppColors.accentBlue,
//                     ),
//                   )
//                 : _error != null
//                 ? _buildErrorBody()
//                 : _buildBody(),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildTopBar() {
//     final totalCost = _quoteData?['grandTotal'] ?? _quoteData?['totalCost'];
//     return Container(
//       color: AppColors.bgSurface,
//       child: SafeArea(
//         bottom: false,
//         child: Padding(
//           padding: const EdgeInsets.fromLTRB(4, 6, 12, 10),
//           child: Row(
//             children: [
//               IconButton(
//                 onPressed: () => Navigator.pop(context),
//                 icon: const Icon(
//                   Icons.arrow_back_ios_new_rounded,
//                   color: AppColors.textPrimary,
//                   size: 18,
//                 ),
//                 padding: const EdgeInsets.all(8),
//                 constraints: const BoxConstraints(),
//               ),
//               const SizedBox(width: 4),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       widget.quoteName,
//                       style: const TextStyle(
//                         color: AppColors.textPrimary,
//                         fontSize: 15,
//                         fontWeight: FontWeight.w700,
//                       ),
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                     Text(
//                       'Quote: #${widget.quoteNo}',
//                       style: const TextStyle(
//                         color: AppColors.textSecond,
//                         fontSize: 11,
//                       ),
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                   ],
//                 ),
//               ),
//               if (totalCost != null)
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 10,
//                     vertical: 6,
//                   ),
//                   decoration: BoxDecoration(
//                     color: _kSuccess.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(8),
//                     border: Border.all(color: _kSuccess.withOpacity(0.3)),
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.end,
//                     children: [
//                       Text(
//                         'TOTAL',
//                         style: TextStyle(
//                           color: _kSuccess,
//                           fontSize: 8,
//                           fontWeight: FontWeight.w700,
//                           letterSpacing: 0.5,
//                         ),
//                       ),
//                       Text(
//                         _formatCurrency(totalCost),
//                         style: TextStyle(
//                           color: _kSuccess,
//                           fontSize: 15,
//                           fontWeight: FontWeight.w800,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildActionBar() {
//     return Container(
//       color: AppColors.bgSurface,
//       child: Column(
//         children: [
//           Divider(height: 1, color: _kDivider),
//           Padding(
//             padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: _ActionBtn(
//                     label: 'Create Order',
//                     icon: Icons.add_circle_outline_rounded,
//                     color: AppColors.accentBlue,
//                     isLoading: _isCreatingOrder,
//                     onTap: _createOrderFromQuote,
//                     filled: true,
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 _TemplateBtn(
//                   selected: _templateType,
//                   onChanged: (t) => setState(() => _templateType = t),
//                 ),
//               ],
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
//             child: Row(
//               children: [
//                 _ActionBtn(
//                   label: 'Payment',
//                   icon: Icons.payment_rounded,
//                   color: AppColors.textPrimary,
//                   isLoading: _isSendingToPayment,
//                   onTap: _sendToPayment,
//                   filled: false,
//                 ),
//                 const SizedBox(width: 8),
//                 // PDF button — now available for ALL types
//                 _ActionBtn(
//                   label: 'PDF',
//                   icon: Icons.picture_as_pdf_rounded,
//                   color: _kError,
//                   isLoading: _isGeneratingPdf,
//                   onTap: _generatePdf,
//                   filled: false,
//                 ),
//               ],
//             ),
//           ),
//           Divider(height: 1, color: _kDivider),
//         ],
//       ),
//     );
//   }

//   Widget _buildErrorBody() {
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.all(32),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             const Icon(Icons.error_outline_rounded, color: _kError, size: 52),
//             const SizedBox(height: 12),
//             const Text(
//               'Failed to load quote',
//               style: TextStyle(
//                 color: AppColors.textPrimary,
//                 fontSize: 16,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//             const SizedBox(height: 6),
//             Text(
//               _error!,
//               textAlign: TextAlign.center,
//               style: const TextStyle(color: AppColors.textSecond, fontSize: 13),
//             ),
//             const SizedBox(height: 20),
//             ElevatedButton(
//               onPressed: _fetchQuote,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: AppColors.accentBlue,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//               ),
//               child: const Text('Retry', style: TextStyle(color: Colors.white)),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildBody() {
//     if (_templateType == QuoteTemplateType.type4) {
//       return _Type4PdfView(
//         quoteData: _quoteData!,
//         quoteName: widget.quoteName,
//         quoteNo: widget.quoteNo,
//       );
//     }
//     return _QuoteContentView(
//       quoteData: _quoteData!,
//       templateType: _templateType,
//       formatCurrency: _formatCurrency,
//     );
//   }
// }

// class _Type4PdfView extends StatefulWidget {
//   final Map<String, dynamic> quoteData;
//   final String quoteName;
//   final String quoteNo;

//   const _Type4PdfView({
//     required this.quoteData,
//     required this.quoteName,
//     required this.quoteNo,
//   });

//   @override
//   State<_Type4PdfView> createState() => _Type4PdfViewState();
// }

// class _Type4PdfViewState extends State<_Type4PdfView> {
//   Uint8List? _bytes;
//   bool _loading = true;
//   String? _error;

//   @override
//   void initState() {
//     super.initState();
//     _build();
//   }

//   Future<void> _build() async {
//     try {
//       final bytes = await buildQuotePdfBytes(
//         quoteData: widget.quoteData,
//         templateType: 'type4',
//         quoteName: widget.quoteName,
//         quoteNo: widget.quoteNo,
//       );
//       if (mounted) {
//         setState(() {
//           _bytes = Uint8List.fromList(bytes);
//           _loading = false;
//         });
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() {
//           _error = e.toString();
//           _loading = false;
//         });
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (_loading) {
//       return const Center(
//         child: CircularProgressIndicator(color: AppColors.accentBlue),
//       );
//     }
//     if (_error != null || _bytes == null) {
//       return Center(
//         child: Text('Failed to load document: ${_error ?? "unknown"}'),
//       );
//     }
//     // ── Plain preview only — no built-in bottom action/share bar ──
//     return PdfPreview(
//       build: (format) => _bytes!,
//       useActions: false,
//       canChangePageFormat: false,
//       canChangeOrientation: false,
//       canDebug: false,
//       scrollViewDecoration: const BoxDecoration(color: Colors.white),
//     );
//   }
// }

// // ─── Action Button ─────────────────────────────────────────────────────────────

// class _ActionBtn extends StatelessWidget {
//   final String label;
//   final IconData icon;
//   final Color color;
//   final bool isLoading;
//   final VoidCallback onTap;
//   final bool filled;

//   const _ActionBtn({
//     required this.label,
//     required this.icon,
//     required this.color,
//     required this.isLoading,
//     required this.onTap,
//     required this.filled,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: isLoading ? null : onTap,
//       child: Container(
//         height: 34,
//         padding: const EdgeInsets.symmetric(horizontal: 12),
//         decoration: BoxDecoration(
//           color: filled ? color : color.withOpacity(0.07),
//           borderRadius: BorderRadius.circular(8),
//           border: filled ? null : Border.all(color: color.withOpacity(0.35)),
//         ),
//         child: isLoading
//             ? Center(
//                 child: SizedBox(
//                   width: 15,
//                   height: 15,
//                   child: CircularProgressIndicator(
//                     strokeWidth: 2,
//                     color: filled ? Colors.white : color,
//                   ),
//                 ),
//               )
//             : Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(icon, size: 14, color: filled ? Colors.white : color),
//                   const SizedBox(width: 5),
//                   Text(
//                     label,
//                     style: TextStyle(
//                       color: filled ? Colors.white : color,
//                       fontSize: 12,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ],
//               ),
//       ),
//     );
//   }
// }

// // ─── Template Picker ───────────────────────────────────────────────────────────

// class _TemplateBtn extends StatelessWidget {
//   final QuoteTemplateType selected;
//   final void Function(QuoteTemplateType) onChanged;

//   const _TemplateBtn({required this.selected, required this.onChanged});

//   @override
//   Widget build(BuildContext context) {
//     return PopupMenuButton<QuoteTemplateType>(
//       onSelected: onChanged,
//       offset: const Offset(0, 40),
//       color: AppColors.bgSurface,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Container(
//         height: 34,
//         padding: const EdgeInsets.symmetric(horizontal: 10),
//         decoration: BoxDecoration(
//           color: AppColors.bgMain,
//           borderRadius: BorderRadius.circular(8),
//           border: Border.all(color: _kDivider),
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(Icons.layers_outlined, size: 14, color: AppColors.textSecond),
//             const SizedBox(width: 5),
//             Text(
//               selected.label,
//               style: const TextStyle(
//                 color: AppColors.textPrimary,
//                 fontSize: 12,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//             const SizedBox(width: 3),
//             const Icon(
//               Icons.keyboard_arrow_down_rounded,
//               size: 15,
//               color: AppColors.textSecond,
//             ),
//           ],
//         ),
//       ),
//       itemBuilder: (_) => QuoteTemplateType.values.map((t) {
//         final isSel = t == selected;
//         return PopupMenuItem<QuoteTemplateType>(
//           value: t,
//           child: Row(
//             children: [
//               Container(
//                 width: 6,
//                 height: 6,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   color: isSel ? AppColors.accentBlue : Colors.transparent,
//                 ),
//               ),
//               const SizedBox(width: 10),
//               Text(
//                 t.label,
//                 style: TextStyle(
//                   color: isSel ? AppColors.accentBlue : AppColors.textPrimary,
//                   fontSize: 13,
//                   fontWeight: isSel ? FontWeight.w600 : FontWeight.w400,
//                 ),
//               ),
//             ],
//           ),
//         );
//       }).toList(),
//     );
//   }
// }

// // ═══════════════════════════════════════════════════════════════════════════════
// // TYPE 4 — Document-style view (matches screenshot layout)
// // (Not used directly anymore for in-app display — kept for reference/possible
// // future use. The active flow renders the PDF bytes via _Type4PdfView above.)
// // ═══════════════════════════════════════════════════════════════════════════════

// class _Type4DocumentView extends StatelessWidget {
//   final Map<String, dynamic> quoteData;
//   final String Function(dynamic) formatCurrency;

//   const _Type4DocumentView({
//     required this.quoteData,
//     required this.formatCurrency,
//   });

//   String _resolveText(String? stored, String fallback) {
//     final v = _cleanText(stored?.trim() ?? '');
//     return v.isNotEmpty ? v : fallback;
//   }

//   String _buildBrandList(List<dynamic> furnitures) {
//     final plywood = furnitures
//         .map((f) => f['plywoodBrand']?.toString() ?? '')
//         .where((b) => b.isNotEmpty)
//         .toSet();
//     final inner = furnitures
//         .map((f) => f['innerLaminateBrand']?.toString() ?? '')
//         .where((b) => b.isNotEmpty)
//         .toSet();
//     final outer = furnitures
//         .map((f) => f['outerLaminateBrand']?.toString() ?? '')
//         .where((b) => b.isNotEmpty)
//         .toSet();
//     final fittings = furnitures
//         .expand((f) => (f['fittingsAndAccessories'] as List? ?? []))
//         .map((i) => i['brandName']?.toString() ?? '')
//         .where((b) => b.isNotEmpty)
//         .toSet();
//     final common = (quoteData['commonMaterials'] as List? ?? [])
//         .map((i) => i['brandName']?.toString() ?? '')
//         .where((b) => b.isNotEmpty)
//         .toSet();

//     final rows = <String>[];
//     if (plywood.isNotEmpty) rows.add('Plywood: ${plywood.join(", ")}');
//     if (inner.isNotEmpty) rows.add('Inner Laminate: ${inner.join(", ")}');
//     if (outer.isNotEmpty) rows.add('Outer Laminate: ${outer.join(", ")}');
//     if (fittings.isNotEmpty) rows.add('Fittings: ${fittings.join(", ")}');
//     if (common.isNotEmpty) rows.add('Common Materials: ${common.join(", ")}');
//     return rows.join('\n');
//   }

//   @override
//   Widget build(BuildContext context) {
//     final furnitures = quoteData['furnitures'] as List<dynamic>? ?? [];
//     final commonMaterials =
//         quoteData['commonMaterials'] as List<dynamic>? ?? [];
//     final commonTotal = commonMaterials.fold<double>(
//       0,
//       (sum, item) =>
//           sum + (double.tryParse((item['rowTotal'] ?? 0).toString()) ?? 0),
//     );
//     final grandTotal = quoteData['grandTotal'] ?? quoteData['totalCost'] ?? 0;
//     final brandList = _buildBrandList(furnitures);

//     final quoteNo = quoteData['quoteNo']?.toString() ?? '—';
//     final version = ((quoteData['__v'] ?? 0) as int) + 1;
//     final createdAt = quoteData['createdAt']?.toString();
//     String dateStr = '—';
//     String timeStr = '—';
//     try {
//       if (createdAt != null) {
//         final dt = DateTime.parse(createdAt).toLocal();
//         dateStr = DateFormat('d MMM yyyy').format(dt);
//         timeStr = DateFormat('hh:mm a').format(dt);
//       }
//     } catch (_) {}

//     return Container(
//       color: _kBgPage,
//       child: SingleChildScrollView(
//         padding: const EdgeInsets.all(14),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // ── Header ─────────────────────────────────────────────────────
//             _DocHeader(
//               quoteNo: quoteNo,
//               version: version,
//               dateStr: dateStr,
//               timeStr: timeStr,
//             ),
//             const SizedBox(height: 10),

//             // ── Company info bar ────────────────────────────────────────────
//             _CompanyInfoBar(),
//             const SizedBox(height: 10),

//             // ── Client + Site row ───────────────────────────────────────────
//             Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Expanded(
//                   child: _DocInfoBox(
//                     icon: Icons.person_outline_rounded,
//                     title: 'CLIENT INFO',
//                     content: _cleanText(
//                       quoteData['clientDetails']?.toString() ?? '—',
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: _DocInfoBox(
//                     icon: Icons.location_on_outlined,
//                     title: 'SITE CONTEXT',
//                     content: _cleanText(
//                       quoteData['projectDetails']?.toString() ?? '—',
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 10),

//             // ── Text sections ───────────────────────────────────────────────
//             _DocTextSection(
//               icon: Icons.check_circle_outline_rounded,
//               iconColor: _kSuccess,
//               title: 'WHAT IS INCLUDED',
//               content: _resolveText(
//                 quoteData['whatsIncluded']?.toString(),
//                 _DefaultQuoteTexts.included,
//               ),
//             ),
//             const SizedBox(height: 8),
//             _DocTextSection(
//               icon: Icons.cancel_outlined,
//               iconColor: _kError,
//               title: 'WHAT IS EXCLUDED',
//               content: _resolveText(
//                 quoteData['whatsNotIncluded']?.toString(),
//                 _DefaultQuoteTexts.excluded,
//               ),
//             ),
//             const SizedBox(height: 8),
//             _DocTextSection(
//               icon: Icons.card_giftcard_rounded,
//               iconColor: AppColors.accentBlue,
//               title: 'WHAT IS FREE',
//               content: _resolveText(
//                 quoteData['whatIsFree']?.toString(),
//                 _DefaultQuoteTexts.free,
//               ),
//             ),
//             const SizedBox(height: 8),
//             _DocTextSection(
//               icon: Icons.label_outline_rounded,
//               iconColor: _kWarning,
//               title: 'BRANDS SPECIFICATION',
//               content: _resolveText(
//                 quoteData['brandlist']?.toString(),
//                 brandList,
//               ),
//             ),
//             const SizedBox(height: 8),
//             _DocTextSection(
//               icon: Icons.description_outlined,
//               iconColor: AppColors.accentBlue,
//               title: 'TERMS & CONDITIONS',
//               content: _resolveText(
//                 quoteData['TermsAndConditions']?.toString(),
//                 _DefaultQuoteTexts.terms,
//               ),
//             ),
//             const SizedBox(height: 8),
//             _DocTextSection(
//               icon: Icons.warning_amber_rounded,
//               iconColor: _kWarning,
//               title: 'PROJECT DISCLAIMER',
//               content: _resolveText(
//                 quoteData['disclaimer']?.toString(),
//                 _DefaultQuoteTexts.disclaimer,
//               ),
//             ),
//             const SizedBox(height: 16),

//             // ── Execution scope heading ─────────────────────────────────────
//             if (furnitures.isNotEmpty) ...[
//               _DocSectionHeading(title: 'EXECUTION SCOPE & PRODUCT ESTIMATES'),
//               const SizedBox(height: 10),
//               ...furnitures.asMap().entries.map(
//                 (e) => Padding(
//                   padding: const EdgeInsets.only(bottom: 12),
//                   child: _DocFurnitureBlock(
//                     index: e.key + 1,
//                     furniture: e.value,
//                     formatCurrency: formatCurrency,
//                   ),
//                 ),
//               ),
//             ],

//             // ── Technical hardware ──────────────────────────────────────────
//             if (commonMaterials.isNotEmpty && commonTotal > 0) ...[
//               _DocSectionHeading(
//                 title: 'TECHNICAL HARDWARE / COMMON SITE MATERIALS',
//               ),
//               const SizedBox(height: 10),
//               _DocCommonMaterialsTable(
//                 items: commonMaterials,
//                 formatCurrency: formatCurrency,
//               ),
//               const SizedBox(height: 14),
//             ],

//             // ── Grand total ─────────────────────────────────────────────────
//             _DocGrandTotal(
//               grandTotal: grandTotal,
//               formatCurrency: formatCurrency,
//             ),
//             const SizedBox(height: 16),

//             // ── Footer note ─────────────────────────────────────────────────
//             Center(
//               child: Text(
//                 '© ${DateTime.now().year} Vertical Living – Official Quotation',
//                 style: const TextStyle(
//                   color: AppColors.textMuted,
//                   fontSize: 10,
//                   fontStyle: FontStyle.italic,
//                 ),
//               ),
//             ),
//             const SizedBox(height: 24),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // ── Document Header ─────────────────────────────────────────────────────────────

// class _DocHeader extends StatelessWidget {
//   final String quoteNo;
//   final int version;
//   final String dateStr;
//   final String timeStr;

//   const _DocHeader({
//     required this.quoteNo,
//     required this.version,
//     required this.dateStr,
//     required this.timeStr,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(color: _kDivider),
//       ),
//       child: Row(
//         children: [
//           // Logo
//           Container(
//             width: 54,
//             height: 54,
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(10),
//               color: _kBlueLight,
//             ),
//             child: const Icon(
//               Icons.home_work_outlined,
//               color: AppColors.accentBlue,
//               size: 28,
//             ),
//           ),
//           const SizedBox(width: 12),
//           // Brand
//           const Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'VERTICAL LIVING',
//                   style: TextStyle(
//                     color: AppColors.accentBlue,
//                     fontSize: 18,
//                     fontWeight: FontWeight.w900,
//                     letterSpacing: 1,
//                   ),
//                 ),
//                 Text(
//                   'PREMIUM INTERIOR DESIGN & MODULAR EXECUTION',
//                   style: TextStyle(
//                     color: AppColors.textSecond,
//                     fontSize: 9,
//                     fontWeight: FontWeight.w500,
//                     letterSpacing: 0.2,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           // Meta
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.end,
//             children: [
//               _metaRow('QUOTE REF NO', quoteNo),
//               _metaRow('DIVISION NO', 'R$version'),
//               _metaRow('ISSUED ON', dateStr),
//               _metaRow('TIMESTAMP', timeStr),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _metaRow(String label, String value) => Padding(
//     padding: const EdgeInsets.only(bottom: 2),
//     child: Row(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Text(
//           '$label   ',
//           style: const TextStyle(
//             color: AppColors.textMuted,
//             fontSize: 8,
//             fontWeight: FontWeight.w600,
//             letterSpacing: 0.3,
//           ),
//         ),
//         Text(
//           value,
//           style: const TextStyle(
//             color: AppColors.textPrimary,
//             fontSize: 10,
//             fontWeight: FontWeight.w700,
//           ),
//         ),
//       ],
//     ),
//   );
// }

// // ── Company Info Bar ────────────────────────────────────────────────────────────

// class _CompanyInfoBar extends StatelessWidget {
//   const _CompanyInfoBar();

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
//       decoration: BoxDecoration(
//         color: const Color(0xFFF0F6FF),
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: _kDivider),
//       ),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _companyCol(
//             icon: Icons.business_outlined,
//             title: 'REGISTERED ENTITY',
//             lines: const [
//               'RAMS TECH CIRCLE (OPC) PVT LTD',
//               'No-22, 13th Main Road, Anna Nagar',
//               'West, Chennai – 600040',
//             ],
//           ),
//           const SizedBox(width: 12),
//           _companyCol(
//             icon: Icons.phone_outlined,
//             title: 'CONTACT DETAILS',
//             lines: const ['—', 'info@verticallivng.com', '@verticallivng'],
//           ),
//           const SizedBox(width: 12),
//           _companyCol(
//             icon: Icons.verified_outlined,
//             title: 'TAX REGISTRATION',
//             lines: const ['GSTIN: 33AABCR6315Q1ZM', 'Status: Active'],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _companyCol({
//     required IconData icon,
//     required String title,
//     required List<String> lines,
//   }) {
//     return Expanded(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Icon(icon, size: 10, color: AppColors.accentBlue),
//               const SizedBox(width: 4),
//               Text(
//                 title,
//                 style: const TextStyle(
//                   color: AppColors.accentBlue,
//                   fontSize: 9,
//                   fontWeight: FontWeight.w700,
//                   letterSpacing: 0.3,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 4),
//           ...lines.map(
//             (l) => Padding(
//               padding: const EdgeInsets.only(bottom: 1),
//               child: Text(
//                 l,
//                 style: const TextStyle(
//                   color: AppColors.textPrimary,
//                   fontSize: 9,
//                   height: 1.4,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ── Doc Info Box ────────────────────────────────────────────────────────────────

// class _DocInfoBox extends StatelessWidget {
//   final IconData icon;
//   final String title;
//   final String content;

//   const _DocInfoBox({
//     required this.icon,
//     required this.title,
//     required this.content,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: _kDivider),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Icon(icon, color: AppColors.accentBlue, size: 11),
//               const SizedBox(width: 4),
//               Text(
//                 title,
//                 style: const TextStyle(
//                   color: AppColors.accentBlue,
//                   fontSize: 9,
//                   fontWeight: FontWeight.w700,
//                   letterSpacing: 0.3,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 6),
//           Text(
//             content,
//             style: const TextStyle(
//               color: AppColors.textSecond,
//               fontSize: 11,
//               height: 1.5,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ── Doc Text Section ────────────────────────────────────────────────────────────

// class _DocTextSection extends StatefulWidget {
//   final IconData icon;
//   final Color iconColor;
//   final String title;
//   final String content;

//   const _DocTextSection({
//     required this.icon,
//     required this.iconColor,
//     required this.title,
//     required this.content,
//   });

//   @override
//   State<_DocTextSection> createState() => _DocTextSectionState();
// }

// class _DocTextSectionState extends State<_DocTextSection> {
//   bool _expanded = false;
//   static const _previewLength = 200;

//   @override
//   Widget build(BuildContext context) {
//     if (widget.content.isEmpty) return const SizedBox.shrink();
//     final isLong = widget.content.length > _previewLength;
//     final displayText = isLong && !_expanded
//         ? '${widget.content.substring(0, _previewLength)}…'
//         : widget.content;

//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: _kDivider),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Title bar with tinted background
//           GestureDetector(
//             onTap: isLong ? () => setState(() => _expanded = !_expanded) : null,
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//               decoration: BoxDecoration(
//                 color: widget.iconColor.withOpacity(0.06),
//                 border: Border(
//                   bottom: BorderSide(color: _kDivider, width: 0.5),
//                 ),
//                 borderRadius: const BorderRadius.vertical(
//                   top: Radius.circular(8),
//                 ),
//               ),
//               child: Row(
//                 children: [
//                   Icon(widget.icon, size: 12, color: widget.iconColor),
//                   const SizedBox(width: 6),
//                   Expanded(
//                     child: Text(
//                       widget.title,
//                       style: TextStyle(
//                         color: widget.iconColor,
//                         fontSize: 10,
//                         fontWeight: FontWeight.w700,
//                         letterSpacing: 0.4,
//                       ),
//                     ),
//                   ),
//                   if (isLong)
//                     Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Text(
//                           _expanded ? 'Show less' : 'Show more',
//                           style: const TextStyle(
//                             color: AppColors.accentBlue,
//                             fontSize: 9,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                         Icon(
//                           _expanded
//                               ? Icons.keyboard_arrow_up_rounded
//                               : Icons.keyboard_arrow_down_rounded,
//                           size: 14,
//                           color: AppColors.accentBlue,
//                         ),
//                       ],
//                     ),
//                 ],
//               ),
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.all(12),
//             child: Text(
//               displayText,
//               style: const TextStyle(
//                 color: AppColors.textSecond,
//                 fontSize: 11,
//                 height: 1.65,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ── Doc Section Heading ─────────────────────────────────────────────────────────

// class _DocSectionHeading extends StatelessWidget {
//   final String title;
//   const _DocSectionHeading({required this.title});

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       children: [
//         Container(
//           width: 4,
//           height: 16,
//           decoration: BoxDecoration(
//             color: AppColors.accentBlue,
//             borderRadius: BorderRadius.circular(2),
//           ),
//         ),
//         const SizedBox(width: 8),
//         Text(
//           title,
//           style: const TextStyle(
//             color: AppColors.accentBlue,
//             fontSize: 12,
//             fontWeight: FontWeight.w800,
//             letterSpacing: 0.3,
//           ),
//         ),
//       ],
//     );
//   }
// }

// // ── Doc Furniture Block ─────────────────────────────────────────────────────────

// class _DocFurnitureBlock extends StatefulWidget {
//   final int index;
//   final dynamic furniture;
//   final String Function(dynamic) formatCurrency;

//   const _DocFurnitureBlock({
//     required this.index,
//     required this.furniture,
//     required this.formatCurrency,
//   });

//   @override
//   State<_DocFurnitureBlock> createState() => _DocFurnitureBlockState();
// }

// class _DocFurnitureBlockState extends State<_DocFurnitureBlock> {
//   bool _expanded = true;

//   @override
//   Widget build(BuildContext context) {
//     final name = widget.furniture['furnitureName']?.toString() ?? 'Product';
//     final isNM = _isNonModularProduct(widget.furniture);
//     final total = _resolveProductTotal(widget.furniture, isNM);
//     final typeOfNMWork =
//         widget.furniture['typeOfNonModularWork']?.toString() ?? '';

//     String scope;
//     if (isNM) {
//       scope = _cleanText(
//         widget.furniture['engineeringDescription']?.toString() ?? '',
//       );
//     } else {
//       final stored = _cleanText(
//         widget.furniture['scopeOfWork']?.toString() ?? '',
//       );
//       scope = stored.isNotEmpty
//           ? stored
//           : 'Comprehensive manufacturing and installation of $name as per the approved site measurements and material standards.';
//     }

//     final dim = widget.furniture['dimention'] as Map<String, dynamic>?;
//     final works = widget.furniture['works'] as List<dynamic>? ?? [];
//     final coreTotal = widget.furniture['coreMaterialsTotal'] ?? 0;
//     final fittingsTotal = widget.furniture['fittingsAndAccessoriesTotal'] ?? 0;
//     final gluesTotal = widget.furniture['gluesTotal'] ?? 0;
//     final nbmsTotal = widget.furniture['nonBrandMaterialsTotal'] ?? 0;

//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(color: _kDivider),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // ── Card header ────────────────────────────────────────────────
//           GestureDetector(
//             onTap: () => setState(() => _expanded = !_expanded),
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//               decoration: const BoxDecoration(
//                 color: _kBlueLight,
//                 borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
//               ),
//               child: Row(
//                 children: [
//                   Container(
//                     width: 24,
//                     height: 24,
//                     decoration: BoxDecoration(
//                       color: AppColors.accentBlue,
//                       borderRadius: BorderRadius.circular(5),
//                     ),
//                     child: Center(
//                       child: Text(
//                         '${widget.index}',
//                         style: const TextStyle(
//                           color: Colors.white,
//                           fontSize: 11,
//                           fontWeight: FontWeight.w800,
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 10),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           name,
//                           style: const TextStyle(
//                             color: AppColors.accentBlue,
//                             fontSize: 13,
//                             fontWeight: FontWeight.w700,
//                           ),
//                         ),
//                         if (isNM && typeOfNMWork.isNotEmpty)
//                           Container(
//                             margin: const EdgeInsets.only(top: 3),
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 6,
//                               vertical: 2,
//                             ),
//                             decoration: BoxDecoration(
//                               color: AppColors.accentBlue.withOpacity(0.12),
//                               borderRadius: BorderRadius.circular(4),
//                               border: Border.all(
//                                 color: AppColors.accentBlue.withOpacity(0.3),
//                               ),
//                             ),
//                             child: Text(
//                               typeOfNMWork.toUpperCase(),
//                               style: const TextStyle(
//                                 color: AppColors.accentBlue,
//                                 fontSize: 8,
//                                 fontWeight: FontWeight.w700,
//                                 letterSpacing: 0.4,
//                               ),
//                             ),
//                           ),
//                       ],
//                     ),
//                   ),
//                   Text(
//                     widget.formatCurrency(total),
//                     style: const TextStyle(
//                       color: _kSuccess,
//                       fontSize: 14,
//                       fontWeight: FontWeight.w800,
//                     ),
//                   ),
//                   const SizedBox(width: 6),
//                   Icon(
//                     _expanded
//                         ? Icons.keyboard_arrow_up_rounded
//                         : Icons.keyboard_arrow_down_rounded,
//                     color: AppColors.textMuted,
//                     size: 20,
//                   ),
//                 ],
//               ),
//             ),
//           ),

//           if (_expanded) ...[
//             Divider(height: 1, color: _kDivider),
//             Padding(
//               padding: const EdgeInsets.all(14),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // Dimensions
//                   if (dim != null && !isNM) ...[
//                     _DimRow(dim: dim),
//                     const SizedBox(height: 12),
//                   ],

//                   // Scope of Work
//                   if (scope.isNotEmpty) ...[
//                     _SubLabel(text: 'SCOPE OF WORK'),
//                     const SizedBox(height: 6),
//                     Container(
//                       width: double.infinity,
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         color: _kBgPage,
//                         borderRadius: BorderRadius.circular(7),
//                         border: Border.all(color: _kDivider),
//                       ),
//                       child: Text(
//                         scope,
//                         style: const TextStyle(
//                           color: AppColors.textSecond,
//                           fontSize: 11,
//                           height: 1.6,
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 12),
//                   ],

//                   // Works table (non-modular)
//                   if (isNM && works.isNotEmpty) ...[
//                     _SubLabel(text: 'EXECUTION BREAKDOWN'),
//                     const SizedBox(height: 6),
//                     _DocWorksTable(
//                       items: works,
//                       formatCurrency: widget.formatCurrency,
//                     ),
//                     const SizedBox(height: 12),
//                   ],

//                   // Cost breakup (modular)
//                   if (!isNM) ...[
//                     _SubLabel(text: 'COST BREAK-UP'),
//                     const SizedBox(height: 6),
//                     _DocCostBreakup(
//                       coreTotal: coreTotal,
//                       fittingsTotal: fittingsTotal,
//                       gluesTotal: gluesTotal,
//                       nbmsTotal: nbmsTotal,
//                       formatCurrency: widget.formatCurrency,
//                     ),
//                   ],
//                 ],
//               ),
//             ),
//           ],
//         ],
//       ),
//     );
//   }
// }

// // ── Dimension Row ───────────────────────────────────────────────────────────────

// class _DimRow extends StatelessWidget {
//   final Map<String, dynamic> dim;
//   const _DimRow({required this.dim});

//   @override
//   Widget build(BuildContext context) {
//     final dims = [
//       {'label': 'Length', 'value': '${dim['width'] ?? 0} ft'},
//       {'label': 'Height', 'value': '${dim['height'] ?? 0} ft'},
//       {'label': 'Depth', 'value': '${dim['depth'] ?? 0} ft'},
//     ];
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
//       decoration: BoxDecoration(
//         color: _kBgPage,
//         borderRadius: BorderRadius.circular(7),
//         border: Border.all(color: _kDivider),
//       ),
//       child: Row(
//         children: [
//           const Icon(
//             Icons.straighten_rounded,
//             size: 13,
//             color: AppColors.textMuted,
//           ),
//           const SizedBox(width: 8),
//           const Text(
//             'Dimensions',
//             style: TextStyle(
//               color: AppColors.textMuted,
//               fontSize: 9,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//           const SizedBox(width: 12),
//           ...dims.asMap().entries.map(
//             (e) => Row(
//               children: [
//                 if (e.key > 0)
//                   const Padding(
//                     padding: EdgeInsets.symmetric(horizontal: 8),
//                     child: Text(
//                       '×',
//                       style: TextStyle(
//                         color: AppColors.textMuted,
//                         fontSize: 14,
//                       ),
//                     ),
//                   ),
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   children: [
//                     Text(
//                       e.value['label']!,
//                       style: const TextStyle(
//                         color: AppColors.textMuted,
//                         fontSize: 8,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                     Text(
//                       e.value['value']!,
//                       style: const TextStyle(
//                         color: AppColors.textPrimary,
//                         fontSize: 12,
//                         fontWeight: FontWeight.w700,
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

// // ── Sub Label ───────────────────────────────────────────────────────────────────

// class _SubLabel extends StatelessWidget {
//   final String text;
//   const _SubLabel({required this.text});

//   @override
//   Widget build(BuildContext context) => Text(
//     text,
//     style: const TextStyle(
//       color: AppColors.textMuted,
//       fontSize: 9,
//       fontWeight: FontWeight.w700,
//       letterSpacing: 0.5,
//     ),
//   );
// }

// // ── Doc Works Table ─────────────────────────────────────────────────────────────

// class _DocWorksTable extends StatelessWidget {
//   final List<dynamic> items;
//   final String Function(dynamic) formatCurrency;
//   const _DocWorksTable({required this.items, required this.formatCurrency});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         border: Border.all(color: _kDivider),
//         borderRadius: BorderRadius.circular(7),
//       ),
//       child: Column(
//         children: [
//           // Header
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
//             decoration: const BoxDecoration(
//               color: _kBlueLight,
//               borderRadius: BorderRadius.vertical(top: Radius.circular(7)),
//             ),
//             child: Row(
//               children: const [
//                 Expanded(
//                   flex: 3,
//                   child: Text(
//                     'DESCRIPTION',
//                     style: TextStyle(
//                       color: AppColors.accentBlue,
//                       fontSize: 9,
//                       fontWeight: FontWeight.w700,
//                     ),
//                   ),
//                 ),
//                 SizedBox(width: 8),
//                 Text(
//                   'SQ.FT',
//                   style: TextStyle(
//                     color: AppColors.accentBlue,
//                     fontSize: 9,
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//                 SizedBox(width: 16),
//                 Text(
//                   'AMOUNT',
//                   style: TextStyle(
//                     color: AppColors.accentBlue,
//                     fontSize: 9,
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           ...items.asMap().entries.map((e) {
//             final item = e.value;
//             final isLast = e.key == items.length - 1;
//             return Container(
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
//               decoration: BoxDecoration(
//                 border: isLast
//                     ? null
//                     : const Border(
//                         top: BorderSide(color: _kDivider, width: 0.5),
//                       ),
//               ),
//               child: Row(
//                 children: [
//                   Expanded(
//                     flex: 3,
//                     child: Text(
//                       item['workName']?.toString() ?? '—',
//                       style: const TextStyle(
//                         color: AppColors.textPrimary,
//                         fontSize: 11,
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 8),
//                   Text(
//                     item['totalSqft']?.toString() ?? '—',
//                     style: const TextStyle(
//                       color: AppColors.textSecond,
//                       fontSize: 11,
//                     ),
//                   ),
//                   const SizedBox(width: 16),
//                   Text(
//                     formatCurrency(item['totalAmount'] ?? item['total'] ?? 0),
//                     style: const TextStyle(
//                       color: _kSuccess,
//                       fontSize: 11,
//                       fontWeight: FontWeight.w700,
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           }),
//         ],
//       ),
//     );
//   }
// }

// // ── Doc Cost Breakup ────────────────────────────────────────────────────────────

// class _DocCostBreakup extends StatelessWidget {
//   final dynamic coreTotal;
//   final dynamic fittingsTotal;
//   final dynamic gluesTotal;
//   final dynamic nbmsTotal;
//   final String Function(dynamic) formatCurrency;

//   const _DocCostBreakup({
//     required this.coreTotal,
//     required this.fittingsTotal,
//     required this.gluesTotal,
//     required this.nbmsTotal,
//     required this.formatCurrency,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final rows = [
//       {'label': 'Core Materials (Plywood & Laminates)', 'value': coreTotal},
//       {'label': 'Fittings & Accessories', 'value': fittingsTotal},
//       {'label': 'Adhesives & Glues', 'value': gluesTotal},
//       {'label': 'Non-Branded Materials', 'value': nbmsTotal},
//     ];
//     return Container(
//       decoration: BoxDecoration(
//         border: Border.all(color: _kDivider),
//         borderRadius: BorderRadius.circular(7),
//       ),
//       child: Column(
//         children: rows.asMap().entries.map((e) {
//           final isLast = e.key == rows.length - 1;
//           final val = double.tryParse((e.value['value'] ?? 0).toString()) ?? 0;
//           return Container(
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//             decoration: BoxDecoration(
//               border: isLast
//                   ? null
//                   : const Border(
//                       bottom: BorderSide(color: _kDivider, width: 0.5),
//                     ),
//             ),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: Text(
//                     e.value['label'].toString(),
//                     style: const TextStyle(
//                       color: AppColors.textSecond,
//                       fontSize: 11,
//                     ),
//                   ),
//                 ),
//                 Text(
//                   formatCurrency(val),
//                   style: const TextStyle(
//                     color: AppColors.textPrimary,
//                     fontSize: 11,
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//               ],
//             ),
//           );
//         }).toList(),
//       ),
//     );
//   }
// }

// // ── Doc Common Materials Table ──────────────────────────────────────────────────

// class _DocCommonMaterialsTable extends StatelessWidget {
//   final List<dynamic> items;
//   final String Function(dynamic) formatCurrency;
//   const _DocCommonMaterialsTable({
//     required this.items,
//     required this.formatCurrency,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         border: Border.all(color: _kDivider),
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Column(
//         children: [
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//             decoration: const BoxDecoration(
//               color: _kBlueLight,
//               borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
//             ),
//             child: Row(
//               children: const [
//                 Expanded(
//                   flex: 2,
//                   child: Text(
//                     'ITEM',
//                     style: TextStyle(
//                       color: AppColors.accentBlue,
//                       fontSize: 9,
//                       fontWeight: FontWeight.w700,
//                     ),
//                   ),
//                 ),
//                 Expanded(
//                   flex: 2,
//                   child: Text(
//                     'DESCRIPTION',
//                     style: TextStyle(
//                       color: AppColors.accentBlue,
//                       fontSize: 9,
//                       fontWeight: FontWeight.w700,
//                     ),
//                   ),
//                 ),
//                 Text(
//                   'QTY',
//                   style: TextStyle(
//                     color: AppColors.accentBlue,
//                     fontSize: 9,
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//                 SizedBox(width: 14),
//                 Text(
//                   'TOTAL',
//                   style: TextStyle(
//                     color: AppColors.accentBlue,
//                     fontSize: 9,
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           ...items.asMap().entries.map((e) {
//             final item = e.value;
//             final isLast = e.key == items.length - 1;
//             return Container(
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
//               decoration: BoxDecoration(
//                 border: isLast
//                     ? null
//                     : const Border(
//                         top: BorderSide(color: _kDivider, width: 0.5),
//                       ),
//               ),
//               child: Row(
//                 children: [
//                   Expanded(
//                     flex: 2,
//                     child: Text(
//                       item['itemName']?.toString() ?? '—',
//                       style: const TextStyle(
//                         color: AppColors.textPrimary,
//                         fontSize: 11,
//                       ),
//                     ),
//                   ),
//                   Expanded(
//                     flex: 2,
//                     child: Text(
//                       item['description']?.toString() ?? '—',
//                       style: const TextStyle(
//                         color: AppColors.textSecond,
//                         fontSize: 11,
//                       ),
//                     ),
//                   ),
//                   Text(
//                     item['quantity']?.toString() ?? '—',
//                     style: const TextStyle(
//                       color: AppColors.textSecond,
//                       fontSize: 11,
//                     ),
//                   ),
//                   const SizedBox(width: 14),
//                   Text(
//                     formatCurrency(item['rowTotal'] ?? item['total'] ?? 0),
//                     style: const TextStyle(
//                       color: _kSuccess,
//                       fontSize: 11,
//                       fontWeight: FontWeight.w700,
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           }),
//         ],
//       ),
//     );
//   }
// }

// // ── Doc Grand Total ─────────────────────────────────────────────────────────────

// class _DocGrandTotal extends StatelessWidget {
//   final dynamic grandTotal;
//   final String Function(dynamic) formatCurrency;
//   const _DocGrandTotal({
//     required this.grandTotal,
//     required this.formatCurrency,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             AppColors.accentBlue.withOpacity(0.07),
//             _kSuccess.withOpacity(0.07),
//           ],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: _kSuccess.withOpacity(0.35)),
//       ),
//       child: Row(
//         children: [
//           const Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'GRAND TOTAL',
//                   style: TextStyle(
//                     color: AppColors.textSecond,
//                     fontSize: 11,
//                     fontWeight: FontWeight.w700,
//                     letterSpacing: 0.5,
//                   ),
//                 ),
//                 SizedBox(height: 2),
//                 Text(
//                   'Inclusive of all works',
//                   style: TextStyle(color: AppColors.textMuted, fontSize: 11),
//                 ),
//               ],
//             ),
//           ),
//           Text(
//             formatCurrency(grandTotal),
//             style: const TextStyle(
//               color: _kSuccess,
//               fontSize: 26,
//               fontWeight: FontWeight.w800,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ═══════════════════════════════════════════════════════════════════════════════
// // QUOTE CONTENT VIEW (Type 1 / 2 / 3) — Stats toggle removed
// // ═══════════════════════════════════════════════════════════════════════════════

// class _QuoteContentView extends StatelessWidget {
//   final Map<String, dynamic> quoteData;
//   final QuoteTemplateType templateType;
//   final String Function(dynamic) formatCurrency;

//   const _QuoteContentView({
//     required this.quoteData,
//     required this.templateType,
//     required this.formatCurrency,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final furnitures = quoteData['furnitures'] as List<dynamic>? ?? [];
//     final commonMaterials =
//         quoteData['commonMaterials'] as List<dynamic>? ?? [];

//     return ListView(
//       padding: const EdgeInsets.all(14),
//       children: [
//         ...furnitures.asMap().entries.map(
//           (e) => Padding(
//             padding: const EdgeInsets.only(bottom: 14),
//             child: _ProductCard(
//               index: e.key + 1,
//               product: e.value,
//               templateType: templateType,
//               formatCurrency: formatCurrency,
//             ),
//           ),
//         ),
//         if (commonMaterials.isNotEmpty &&
//             templateType != QuoteTemplateType.type2) ...[
//           _CommonMaterialsCard(
//             items: commonMaterials,
//             formatCurrency: formatCurrency,
//             showTotal: templateType != QuoteTemplateType.type3,
//           ),
//           const SizedBox(height: 14),
//         ],
//         _GrandTotalCard(quoteData: quoteData, formatCurrency: formatCurrency),
//         const SizedBox(height: 24),
//       ],
//     );
//   }
// }

// class _ProductCard extends StatefulWidget {
//   final int index;
//   final dynamic product;
//   final QuoteTemplateType templateType;
//   final String Function(dynamic) formatCurrency;

//   const _ProductCard({
//     required this.index,
//     required this.product,
//     required this.templateType,
//     required this.formatCurrency,
//   });

//   @override
//   State<_ProductCard> createState() => _ProductCardState();
// }

// class _ProductCardState extends State<_ProductCard> {
//   bool _expanded = true;

//   @override
//   Widget build(BuildContext context) {
//     final name = widget.product['furnitureName']?.toString() ?? 'Product';
//     final isNonModular = _isNonModularProduct(widget.product);
//     final effectiveTotal = _resolveProductTotal(widget.product, isNonModular);
//     final coreMaterials =
//         widget.product['coreMaterials'] as List<dynamic>? ?? [];
//     final fittings =
//         widget.product['fittingsAndAccessories'] as List<dynamic>? ?? [];
//     final glues = widget.product['glues'] as List<dynamic>? ?? [];
//     final nonBranded =
//         widget.product['nonBrandMaterials'] as List<dynamic>? ?? [];
//     final plywoodBrand = widget.product['plywoodBrand']?.toString() ?? '';
//     final innerLam = widget.product['innerLaminateBrand']?.toString() ?? '';
//     final outerLam = widget.product['outerLaminateBrand']?.toString() ?? '';
//     final typeOfNonModularWork =
//         widget.product['typeOfNonModularWork']?.toString() ?? '';
//     final bool isType3 = widget.templateType == QuoteTemplateType.type3;
//     final bool isType1 = widget.templateType == QuoteTemplateType.type1;

//     return Container(
//       decoration: BoxDecoration(
//         color: AppColors.bgSurface,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: _kDivider),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.03),
//             blurRadius: 6,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           GestureDetector(
//             onTap: () => setState(() => _expanded = !_expanded),
//             child: Container(
//               padding: const EdgeInsets.all(14),
//               decoration: BoxDecoration(
//                 color: AppColors.accentBlue.withOpacity(0.03),
//                 borderRadius: BorderRadius.vertical(
//                   top: const Radius.circular(12),
//                   bottom: _expanded ? Radius.zero : const Radius.circular(12),
//                 ),
//               ),
//               child: Row(
//                 children: [
//                   Container(
//                     width: 26,
//                     height: 26,
//                     decoration: BoxDecoration(
//                       color: AppColors.accentBlue,
//                       borderRadius: BorderRadius.circular(6),
//                     ),
//                     child: Center(
//                       child: Text(
//                         '${widget.index}',
//                         style: const TextStyle(
//                           color: Colors.white,
//                           fontSize: 11,
//                           fontWeight: FontWeight.w800,
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 10),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           name,
//                           style: const TextStyle(
//                             color: AppColors.textPrimary,
//                             fontSize: 13,
//                             fontWeight: FontWeight.w700,
//                           ),
//                           maxLines: 2,
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                         if (isNonModular && typeOfNonModularWork.isNotEmpty)
//                           Padding(
//                             padding: const EdgeInsets.only(top: 4),
//                             child: Container(
//                               padding: const EdgeInsets.symmetric(
//                                 horizontal: 6,
//                                 vertical: 2,
//                               ),
//                               decoration: BoxDecoration(
//                                 color: AppColors.accentBlue.withOpacity(0.1),
//                                 borderRadius: BorderRadius.circular(4),
//                                 border: Border.all(
//                                   color: AppColors.accentBlue.withOpacity(0.3),
//                                 ),
//                               ),
//                               child: Text(
//                                 typeOfNonModularWork.toUpperCase(),
//                                 style: const TextStyle(
//                                   color: AppColors.accentBlue,
//                                   fontSize: 9,
//                                   fontWeight: FontWeight.w700,
//                                   letterSpacing: 0.4,
//                                 ),
//                               ),
//                             ),
//                           ),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(width: 8),
//                   if (!isType3 && effectiveTotal > 0)
//                     Text(
//                       widget.formatCurrency(effectiveTotal),
//                       style: const TextStyle(
//                         color: _kSuccess,
//                         fontSize: 13,
//                         fontWeight: FontWeight.w800,
//                       ),
//                     ),
//                   const SizedBox(width: 4),
//                   Icon(
//                     _expanded
//                         ? Icons.keyboard_arrow_up_rounded
//                         : Icons.keyboard_arrow_down_rounded,
//                     color: AppColors.textMuted,
//                     size: 20,
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           if (_expanded) ...[
//             Divider(height: 1, color: _kDivider),
//             Padding(
//               padding: const EdgeInsets.all(14),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   if (plywoodBrand.isNotEmpty ||
//                       innerLam.isNotEmpty ||
//                       outerLam.isNotEmpty) ...[
//                     _BrandSpecsRow(
//                       plywoodBrand: plywoodBrand,
//                       innerLam: innerLam,
//                       outerLam: outerLam,
//                       fittingsBrands: fittings
//                           .map((f) => f['brandName']?.toString() ?? '')
//                           .where((b) => b.isNotEmpty)
//                           .toSet()
//                           .toList(),
//                     ),
//                     const SizedBox(height: 14),
//                   ],
//                   if (isNonModular) ...[
//                     _SectionLabel(
//                       title: 'Execution Breakdown',
//                       total: effectiveTotal,
//                       formatCurrency: widget.formatCurrency,
//                       showTotal: !isType3,
//                     ),
//                     const SizedBox(height: 6),
//                     _WorkItemsTable(
//                       items: widget.product['works'] as List<dynamic>? ?? [],
//                       showRate: isType1,
//                       showArea: !isType3,
//                       showAmount: !isType3,
//                       formatCurrency: widget.formatCurrency,
//                     ),
//                   ] else ...[
//                     _SectionLabel(
//                       title: 'Core Materials',
//                       total: widget.product['coreMaterialsTotal'],
//                       formatCurrency: widget.formatCurrency,
//                       showTotal: !isType3,
//                     ),
//                     const SizedBox(height: 6),
//                     _CoreMaterialsTable(
//                       items: coreMaterials,
//                       templateType: widget.templateType,
//                       formatCurrency: widget.formatCurrency,
//                     ),
//                     const SizedBox(height: 12),
//                     _SectionLabel(
//                       title: 'Fittings & Accessories',
//                       total: widget.product['fittingsAndAccessoriesTotal'],
//                       formatCurrency: widget.formatCurrency,
//                       showTotal: !isType3,
//                     ),
//                     const SizedBox(height: 6),
//                     _SimpleItemsTable(
//                       items: fittings,
//                       formatCurrency: widget.formatCurrency,
//                       showTotal: !isType3,
//                     ),
//                     const SizedBox(height: 12),
//                     _SectionLabel(
//                       title: 'Adhesives & Glues',
//                       total: widget.product['gluesTotal'],
//                       formatCurrency: widget.formatCurrency,
//                       showTotal: !isType3,
//                     ),
//                     const SizedBox(height: 6),
//                     _SimpleItemsTable(
//                       items: glues,
//                       formatCurrency: widget.formatCurrency,
//                       showTotal: !isType3,
//                     ),
//                     const SizedBox(height: 12),
//                     _SectionLabel(
//                       title: 'Non-Branded Materials',
//                       total: widget.product['nonBrandMaterialsTotal'],
//                       formatCurrency: widget.formatCurrency,
//                       showTotal: !isType3,
//                     ),
//                     const SizedBox(height: 6),
//                     _SimpleItemsTable(
//                       items: nonBranded,
//                       formatCurrency: widget.formatCurrency,
//                       showTotal: !isType3,
//                     ),
//                   ],
//                 ],
//               ),
//             ),
//           ],
//         ],
//       ),
//     );
//   }
// }

// class _BrandSpecsRow extends StatelessWidget {
//   final String plywoodBrand, innerLam, outerLam;
//   final List<String> fittingsBrands;
//   const _BrandSpecsRow({
//     required this.plywoodBrand,
//     required this.innerLam,
//     required this.outerLam,
//     required this.fittingsBrands,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final specs = <Map<String, String>>[];
//     if (plywoodBrand.isNotEmpty)
//       specs.add({'label': 'Plywood', 'value': plywoodBrand});
//     if (innerLam.isNotEmpty)
//       specs.add({'label': 'Inner Lam', 'value': innerLam});
//     if (outerLam.isNotEmpty)
//       specs.add({'label': 'Outer Lam', 'value': outerLam});
//     if (fittingsBrands.isNotEmpty)
//       specs.add({'label': 'Fittings', 'value': fittingsBrands.join(', ')});
//     if (specs.isEmpty) return const SizedBox.shrink();

//     return Container(
//       padding: const EdgeInsets.all(10),
//       decoration: BoxDecoration(
//         color: AppColors.accentBlue.withOpacity(0.04),
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: AppColors.accentBlue.withOpacity(0.15)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             'BRAND SPECIFICATIONS',
//             style: TextStyle(
//               color: AppColors.accentBlue,
//               fontSize: 10,
//               fontWeight: FontWeight.w700,
//               letterSpacing: 0.4,
//             ),
//           ),
//           const SizedBox(height: 8),
//           Wrap(
//             spacing: 8,
//             runSpacing: 6,
//             children: specs
//                 .map(
//                   (s) => Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 8,
//                       vertical: 4,
//                     ),
//                     decoration: BoxDecoration(
//                       color: AppColors.bgSurface,
//                       borderRadius: BorderRadius.circular(6),
//                       border: Border.all(
//                         color: AppColors.accentBlue.withOpacity(0.2),
//                       ),
//                     ),
//                     child: RichText(
//                       text: TextSpan(
//                         children: [
//                           TextSpan(
//                             text: '${s['label']}: ',
//                             style: const TextStyle(
//                               color: AppColors.textMuted,
//                               fontSize: 10,
//                               fontWeight: FontWeight.w500,
//                             ),
//                           ),
//                           TextSpan(
//                             text: s['value'],
//                             style: const TextStyle(
//                               color: AppColors.accentBlue,
//                               fontSize: 10,
//                               fontWeight: FontWeight.w700,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 )
//                 .toList(),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _SectionLabel extends StatelessWidget {
//   final String title;
//   final dynamic total;
//   final String Function(dynamic) formatCurrency;
//   final bool showTotal;
//   const _SectionLabel({
//     required this.title,
//     required this.total,
//     required this.formatCurrency,
//     this.showTotal = true,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final totalVal = total is double
//         ? total
//         : double.tryParse(total?.toString() ?? '0') ?? 0;
//     return Row(
//       children: [
//         Container(
//           width: 3,
//           height: 14,
//           decoration: BoxDecoration(
//             color: AppColors.accentBlue,
//             borderRadius: BorderRadius.circular(2),
//           ),
//         ),
//         const SizedBox(width: 6),
//         Text(
//           title,
//           style: const TextStyle(
//             color: AppColors.textPrimary,
//             fontSize: 12,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         if (showTotal && total != null && totalVal > 0) ...[
//           const SizedBox(width: 6),
//           Text(
//             '(${formatCurrency(total)})',
//             style: const TextStyle(
//               color: _kSuccess,
//               fontSize: 11,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ],
//       ],
//     );
//   }
// }

// class _CoreMaterialsTable extends StatelessWidget {
//   final List<dynamic> items;
//   final QuoteTemplateType templateType;
//   final String Function(dynamic) formatCurrency;
//   const _CoreMaterialsTable({
//     required this.items,
//     required this.templateType,
//     required this.formatCurrency,
//   });

//   @override
//   Widget build(BuildContext context) {
//     if (items.isEmpty) return _emptyWidget();
//     final bool isType3 = templateType == QuoteTemplateType.type3;
//     return Container(
//       decoration: BoxDecoration(
//         border: Border.all(color: _kDivider),
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: SingleChildScrollView(
//         scrollDirection: Axis.horizontal,
//         child: DataTable(
//           headingRowHeight: 34,
//           dataRowMinHeight: 42,
//           dataRowMaxHeight: 54,
//           horizontalMargin: 12,
//           columnSpacing: 14,
//           headingRowColor: WidgetStateProperty.all(
//             AppColors.accentBlue.withOpacity(0.05),
//           ),
//           columns: [
//             _col('IMAGE'),
//             _col('ITEM'),
//             if (!isType3) _col('TOTAL', numeric: true),
//           ],
//           rows: items.map((item) {
//             return DataRow(
//               cells: [
//                 DataCell(_imageCell(item['imageUrl']?.toString())),
//                 DataCell(
//                   Text(
//                     item['itemName']?.toString() ?? '—',
//                     style: const TextStyle(
//                       color: AppColors.textPrimary,
//                       fontSize: 12,
//                     ),
//                   ),
//                 ),
//                 if (!isType3)
//                   DataCell(
//                     Text(
//                       formatCurrency(item['rowTotal'] ?? item['total'] ?? 0),
//                       style: const TextStyle(
//                         color: _kSuccess,
//                         fontSize: 12,
//                         fontWeight: FontWeight.w700,
//                       ),
//                     ),
//                   ),
//               ],
//             );
//           }).toList(),
//         ),
//       ),
//     );
//   }

//   Widget _imageCell(String? url) {
//     if (url == null || url.isEmpty) {
//       return Container(
//         width: 34,
//         height: 34,
//         decoration: BoxDecoration(
//           color: AppColors.bgMain,
//           borderRadius: BorderRadius.circular(6),
//         ),
//         child: const Icon(
//           Icons.image_outlined,
//           color: AppColors.textMuted,
//           size: 16,
//         ),
//       );
//     }
//     return ClipRRect(
//       borderRadius: BorderRadius.circular(6),
//       child: Image.network(
//         url,
//         width: 34,
//         height: 34,
//         fit: BoxFit.cover,
//         errorBuilder: (_, __, ___) => Container(
//           width: 34,
//           height: 34,
//           color: AppColors.bgMain,
//           child: const Icon(
//             Icons.broken_image_outlined,
//             color: AppColors.textMuted,
//             size: 16,
//           ),
//         ),
//       ),
//     );
//   }

//   DataColumn _col(String label, {bool numeric = false}) => DataColumn(
//     numeric: numeric,
//     label: Text(
//       label,
//       style: const TextStyle(
//         color: AppColors.textMuted,
//         fontSize: 10,
//         fontWeight: FontWeight.w600,
//       ),
//     ),
//   );
//   Widget _emptyWidget() => Container(
//     width: double.infinity,
//     padding: const EdgeInsets.symmetric(vertical: 14),
//     decoration: BoxDecoration(
//       color: AppColors.bgMain,
//       borderRadius: BorderRadius.circular(8),
//     ),
//     child: const Text(
//       '—',
//       textAlign: TextAlign.center,
//       style: TextStyle(color: AppColors.textMuted, fontSize: 13),
//     ),
//   );
// }

// class _SimpleItemsTable extends StatelessWidget {
//   final List<dynamic> items;
//   final String Function(dynamic) formatCurrency;
//   final bool showTotal;
//   const _SimpleItemsTable({
//     required this.items,
//     required this.formatCurrency,
//     this.showTotal = true,
//   });

//   @override
//   Widget build(BuildContext context) {
//     if (items.isEmpty) {
//       return Container(
//         width: double.infinity,
//         padding: const EdgeInsets.symmetric(vertical: 12),
//         decoration: BoxDecoration(
//           color: AppColors.bgMain,
//           borderRadius: BorderRadius.circular(8),
//           border: Border.all(color: _kDivider),
//         ),
//         child: const Text(
//           '—',
//           textAlign: TextAlign.center,
//           style: TextStyle(color: AppColors.textMuted, fontSize: 12),
//         ),
//       );
//     }
//     return Container(
//       decoration: BoxDecoration(
//         border: Border.all(color: _kDivider),
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: SingleChildScrollView(
//         scrollDirection: Axis.horizontal,
//         child: DataTable(
//           headingRowHeight: 32,
//           dataRowMinHeight: 40,
//           dataRowMaxHeight: 46,
//           horizontalMargin: 12,
//           columnSpacing: 14,
//           headingRowColor: WidgetStateProperty.all(
//             AppColors.accentBlue.withOpacity(0.04),
//           ),
//           columns: [
//             _col('ITEM'),
//             _col('DESC'),
//             _col('QTY'),
//             if (showTotal) _col('TOTAL', numeric: true),
//           ],
//           rows: items.map((item) {
//             return DataRow(
//               cells: [
//                 DataCell(
//                   Text(
//                     item['itemName']?.toString() ?? '—',
//                     style: const TextStyle(
//                       color: AppColors.textPrimary,
//                       fontSize: 12,
//                     ),
//                   ),
//                 ),
//                 DataCell(
//                   Text(
//                     item['description']?.toString() ?? '—',
//                     style: const TextStyle(
//                       color: AppColors.textSecond,
//                       fontSize: 11,
//                     ),
//                   ),
//                 ),
//                 DataCell(
//                   Text(
//                     item['quantity']?.toString() ?? '—',
//                     style: const TextStyle(
//                       color: AppColors.textSecond,
//                       fontSize: 12,
//                     ),
//                   ),
//                 ),
//                 if (showTotal)
//                   DataCell(
//                     Text(
//                       formatCurrency(item['rowTotal'] ?? item['total'] ?? 0),
//                       style: const TextStyle(
//                         color: _kSuccess,
//                         fontSize: 12,
//                         fontWeight: FontWeight.w700,
//                       ),
//                     ),
//                   ),
//               ],
//             );
//           }).toList(),
//         ),
//       ),
//     );
//   }

//   DataColumn _col(String label, {bool numeric = false}) => DataColumn(
//     numeric: numeric,
//     label: Text(
//       label,
//       style: const TextStyle(
//         color: AppColors.textMuted,
//         fontSize: 10,
//         fontWeight: FontWeight.w600,
//       ),
//     ),
//   );
// }

// class _CommonMaterialsCard extends StatefulWidget {
//   final List<dynamic> items;
//   final String Function(dynamic) formatCurrency;
//   final bool showTotal;
//   const _CommonMaterialsCard({
//     required this.items,
//     required this.formatCurrency,
//     this.showTotal = true,
//   });

//   @override
//   State<_CommonMaterialsCard> createState() => _CommonMaterialsCardState();
// }

// class _CommonMaterialsCardState extends State<_CommonMaterialsCard> {
//   bool _expanded = true;

//   @override
//   Widget build(BuildContext context) {
//     final sectionTotal = widget.items.fold<double>(
//       0,
//       (sum, item) =>
//           sum + (double.tryParse((item['rowTotal'] ?? 0).toString()) ?? 0),
//     );
//     return Container(
//       decoration: BoxDecoration(
//         color: AppColors.bgSurface,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: _kDivider),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.03),
//             blurRadius: 6,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           GestureDetector(
//             onTap: () => setState(() => _expanded = !_expanded),
//             child: Container(
//               padding: const EdgeInsets.all(14),
//               decoration: BoxDecoration(
//                 color: AppColors.accentBlue.withOpacity(0.03),
//                 borderRadius: BorderRadius.vertical(
//                   top: const Radius.circular(12),
//                   bottom: _expanded ? Radius.zero : const Radius.circular(12),
//                 ),
//               ),
//               child: Row(
//                 children: [
//                   Container(
//                     width: 26,
//                     height: 26,
//                     decoration: BoxDecoration(
//                       color: _kWarning,
//                       borderRadius: BorderRadius.circular(6),
//                     ),
//                     child: const Center(
//                       child: Icon(
//                         Icons.hardware_outlined,
//                         size: 14,
//                         color: Colors.white,
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 10),
//                   const Expanded(
//                     child: Text(
//                       'Common Site Materials',
//                       style: TextStyle(
//                         color: AppColors.textPrimary,
//                         fontSize: 13,
//                         fontWeight: FontWeight.w700,
//                       ),
//                     ),
//                   ),
//                   if (widget.showTotal)
//                     Text(
//                       widget.formatCurrency(sectionTotal),
//                       style: const TextStyle(
//                         color: _kSuccess,
//                         fontSize: 13,
//                         fontWeight: FontWeight.w800,
//                       ),
//                     ),
//                   const SizedBox(width: 4),
//                   Icon(
//                     _expanded
//                         ? Icons.keyboard_arrow_up_rounded
//                         : Icons.keyboard_arrow_down_rounded,
//                     color: AppColors.textMuted,
//                     size: 20,
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           if (_expanded) ...[
//             Divider(height: 1, color: _kDivider),
//             Padding(
//               padding: const EdgeInsets.all(14),
//               child: _SimpleItemsTable(
//                 items: widget.items,
//                 formatCurrency: widget.formatCurrency,
//                 showTotal: widget.showTotal,
//               ),
//             ),
//           ],
//         ],
//       ),
//     );
//   }
// }

// class _WorkItemsTable extends StatelessWidget {
//   final List<dynamic> items;
//   final bool showRate, showArea, showAmount;
//   final String Function(dynamic) formatCurrency;
//   const _WorkItemsTable({
//     required this.items,
//     required this.showRate,
//     required this.showArea,
//     required this.showAmount,
//     required this.formatCurrency,
//   });

//   @override
//   Widget build(BuildContext context) {
//     if (items.isEmpty) {
//       return Container(
//         width: double.infinity,
//         padding: const EdgeInsets.symmetric(vertical: 12),
//         decoration: BoxDecoration(
//           color: AppColors.bgMain,
//           borderRadius: BorderRadius.circular(8),
//           border: Border.all(color: _kDivider),
//         ),
//         child: const Text(
//           '—',
//           textAlign: TextAlign.center,
//           style: TextStyle(color: AppColors.textMuted, fontSize: 12),
//         ),
//       );
//     }
//     return Container(
//       decoration: BoxDecoration(
//         border: Border.all(color: _kDivider),
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: SingleChildScrollView(
//         scrollDirection: Axis.horizontal,
//         child: DataTable(
//           headingRowHeight: 34,
//           dataRowMinHeight: 42,
//           horizontalMargin: 12,
//           columnSpacing: 16,
//           headingRowColor: WidgetStateProperty.all(
//             AppColors.accentBlue.withOpacity(0.05),
//           ),
//           columns: [
//             _col('DESCRIPTION'),
//             if (showArea) _col('SQ.FT', numeric: true),
//             if (showRate) _col('RATE', numeric: true),
//             if (showAmount) _col('AMOUNT', numeric: true),
//           ],
//           rows: items.map((item) {
//             return DataRow(
//               cells: [
//                 DataCell(
//                   Text(
//                     item['workName']?.toString() ?? '—',
//                     style: const TextStyle(
//                       color: AppColors.textPrimary,
//                       fontSize: 12,
//                     ),
//                   ),
//                 ),
//                 if (showArea)
//                   DataCell(
//                     Text(
//                       item['totalSqft']?.toString() ?? '—',
//                       style: const TextStyle(
//                         color: AppColors.textSecond,
//                         fontSize: 12,
//                       ),
//                     ),
//                   ),
//                 if (showRate)
//                   DataCell(
//                     Text(
//                       item['rate'] != null ? '₹${item['rate']}' : '—',
//                       style: const TextStyle(
//                         color: AppColors.textSecond,
//                         fontSize: 12,
//                       ),
//                     ),
//                   ),
//                 if (showAmount)
//                   DataCell(
//                     Text(
//                       formatCurrency(item['totalAmount'] ?? item['total'] ?? 0),
//                       style: const TextStyle(
//                         color: _kSuccess,
//                         fontSize: 12,
//                         fontWeight: FontWeight.w700,
//                       ),
//                     ),
//                   ),
//               ],
//             );
//           }).toList(),
//         ),
//       ),
//     );
//   }

//   DataColumn _col(String label, {bool numeric = false}) => DataColumn(
//     numeric: numeric,
//     label: Text(
//       label,
//       style: const TextStyle(
//         color: AppColors.accentBlue,
//         fontSize: 10,
//         fontWeight: FontWeight.w600,
//       ),
//     ),
//   );
// }

// class _GrandTotalCard extends StatelessWidget {
//   final Map<String, dynamic> quoteData;
//   final String Function(dynamic) formatCurrency;
//   const _GrandTotalCard({
//     required this.quoteData,
//     required this.formatCurrency,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final grandTotal = quoteData['grandTotal'] ?? quoteData['totalCost'] ?? 0;
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             AppColors.accentBlue.withOpacity(0.06),
//             _kSuccess.withOpacity(0.06),
//           ],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: _kSuccess.withOpacity(0.3)),
//       ),
//       child: Row(
//         children: [
//           const Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'GRAND TOTAL',
//                   style: TextStyle(
//                     color: AppColors.textSecond,
//                     fontSize: 11,
//                     fontWeight: FontWeight.w700,
//                     letterSpacing: 0.5,
//                   ),
//                 ),
//                 SizedBox(height: 2),
//                 Text(
//                   'Inclusive of all works',
//                   style: TextStyle(color: AppColors.textMuted, fontSize: 11),
//                 ),
//               ],
//             ),
//           ),
//           Text(
//             formatCurrency(grandTotal),
//             style: const TextStyle(
//               color: _kSuccess,
//               fontSize: 26,
//               fontWeight: FontWeight.w800,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:vertical_living/services/quote/client_quote_apis.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/clientquotepdf.dart';

// ─── Constants ─────────────────────────────────────────────────────────────────

const _kSuccess = Color(0xFF22C55E);
const _kError = Color(0xFFEF4444);
const _kWarning = Color(0xFFF97316);
const _kDivider = Color(0xFFE2E8F0);
const _kBgPage = Color(0xFFF8FAFC);
const _kBlueLight = Color(0xFFEFF6FF);

// ─── Text sanitizer ─────────────────────────────────────────────────────────────
String _cleanText(String input) {
  if (input.isEmpty) return input;
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    final isBasicPrintable = rune >= 0x09 && rune <= 0x7E;
    final isRupee = rune == 0x20B9;
    final isCommonPunctuation =
        rune == 0x2018 ||
        rune == 0x2019 ||
        rune == 0x201C ||
        rune == 0x201D ||
        rune == 0x2013 ||
        rune == 0x2014 ||
        rune == 0x2022 ||
        rune == 0x00D7;
    if (isBasicPrintable || isRupee || isCommonPunctuation) {
      buffer.writeCharCode(rune);
    } else if (rune == 0x0A || rune == 0x0D) {
      buffer.writeCharCode(rune);
    }
  }
  return buffer.toString();
}

// ─── Default Quote Texts ───────────────────────────────────────────────────────

class _DefaultQuoteTexts {
  static const included = '''• Modular Furniture (As per Approved Design)
  Supply and installation of modular furniture strictly as per the final approved designs, layouts, dimensions, and specifications.

• Materials & Hardware (As Specified in the Quote)
  Quality raw materials including boards/plywood, laminates/finishes, and premium hardware as mentioned in this quotation by brand, model, thickness, and finish.

• Factory Finish & Edge Banding (2mm Standard Finish)
  Professional factory finish with 2mm edge banding as part of the standard manufacturing process for the selected materials and finishes.''';

  static const excluded =
      '''• Electrical, Plumbing, Painting & Civil Works (Unless Specifically Quoted)
  Electrical works, plumbing works, painting, wall cutting/chasing, patchwork, plastering, and any other civil modifications are not included unless they are specifically mentioned in this quotation.

• Appliances, Lights & Loose Accessories
  Appliances, lights, fixtures, decorative fittings, and loose accessories are not included unless explicitly specified in the quotation.

• Debris Removal, Permissions & Third-Party Charges
  Debris removal, waste disposal, building permissions, society or association charges, parking or loading fees, lift usage charges, and any third-party coordination or approvals are not included unless clearly mentioned in this quotation.''';

  static const free =
      '''Complimentary (Applicable for projects above ₹5,00,000):

  Electrical labour for open-wall wiring only
  Excludes wall cutting/chasing, plastering, patchwork, painting
  Excludes all electrical materials and accessories
  Subject to Complimentary Terms mentioned in Disclaimer''';

  static const terms = '''Vertical Living – PAYMENT TERMS
------------------------------------------------------------
MILESTONE | AMOUNT | WORK INCLUDED
◆ Booking Advance: INR 10,000 (fixed) (Site visit, discussion, proposal)
◆ Design Approval: INR 15,000 (fixed) (2D/3D design, site measurement, BOQ)
◆ Procurement: 80% of total (Material purchase, fabrication initiation)
◆ Execution: 10% of total (Installation, finishing, electrical/plumbing)
◆ Handover: 10% of total (Snag closure, cleaning, final handover)

PAYMENT TERMS AND CONDITIONS
------------------------------------------------------------
• Delayed Payments: Interest of 2% per month applies after 5 working days.
• GST: Added as applicable by law.
• Forfeiture Clause: If next milestone is not paid within 7 days, previous fixed payments (INR 25,000) are forfeited.
• Legal Validity: Acceptance via digital/physical signature or email is enforceable under the IT Act, 2000.''';

  static const disclaimer = '''DISCLAIMER, PRELIMINARY ESTIMATE & CHANGE CONTROL
------------------------------------------------------------
1. PURPOSE OF PRELIMINARY QUOTES: Any rough estimate or sqft-based pricing is shared solely to help the Client assess budget feasibility.
2. INDICATIVE NATURE OF QUOTES: Rates shared without complete inputs are only indicative and not binding.
3. DESIGN FINALITY: All dimensions, finishes, and specifications are based on details approved at the time of quotation.
4. SCOPE BOUNDARIES: Covers only explicitly mentioned items.
5. MATERIAL & PRICE FLUCTUATIONS: Materials are subject to market availability and price changes.
6. TIMELINE DEPENDENCIES: Estimates depend on timely approvals and site readiness.
7. CLIENT APPROVALS: Approvals given via email, WhatsApp, or signature are final.
8. SITE CONDITIONS: Hidden structural defects discovered during execution are out of scope.
9. NO COMMITMENT: No price or timeline is locked until a detailed final quotation is formally approved.
10. NO VERBAL COMMITMENTS: Only specifications recorded in writing within this document shall be binding.
11. FORCE MAJEURE: The Company is not liable for delays caused by strikes, lockdowns, or natural calamities.''';
}

// ─── Helpers ───────────────────────────────────────────────────────────────────

double _resolveProductTotal(dynamic product, bool isNonModular) {
  final stored =
      double.tryParse((product['furnitureTotal'] ?? 0).toString()) ?? 0;
  if (stored > 0) return stored;
  if (!isNonModular) return stored;
  final works = product['works'] as List<dynamic>? ?? [];
  return works.fold<double>(
    0,
    (sum, w) =>
        sum + (double.tryParse((w['totalAmount'] ?? 0).toString()) ?? 0),
  );
}

bool _isNonModularProduct(dynamic product) {
  final raw =
      product['typeOfWork']?.toString().toLowerCase().replaceAll('-', '') ??
      'modular';
  return raw == 'nonmodular';
}

// ─── Template Type ─────────────────────────────────────────────────────────────

enum QuoteTemplateType {
  type1('Detailed Quote'),
  type2('Type 2'),
  type3('Type 3'),
  type4('Type 4');

  final String label;
  const QuoteTemplateType(this.label);
}

// ─── Main Page ─────────────────────────────────────────────────────────────────

class ClientQuoteDetailPage extends StatefulWidget {
  final String organizationId;
  final String quoteId;
  final String quoteName;
  final String quoteNo;

  const ClientQuoteDetailPage({
    super.key,
    required this.organizationId,
    required this.quoteId,
    required this.quoteName,
    required this.quoteNo,
  });

  @override
  State<ClientQuoteDetailPage> createState() => _ClientQuoteDetailPageState();
}

class _ClientQuoteDetailPageState extends State<ClientQuoteDetailPage> {
  Map<String, dynamic>? _quoteData;
  bool _isLoading = true;
  String? _error;

  QuoteTemplateType _templateType = QuoteTemplateType.type4;

  bool _isSendingToPayment = false;
  bool _isCreatingOrder = false;
  bool _isGeneratingPdf = false;

  @override
  void initState() {
    super.initState();
    _fetchQuote();
  }

  Future<void> _fetchQuote() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final res = await ClientQuoteApis.getSingleClientQuote(
        widget.organizationId,
        widget.quoteId,
      );
      final raw = res is Map<String, dynamic> ? res : <String, dynamic>{};
      final data = raw['data'] ?? raw;
      setState(() {
        _quoteData = data as Map<String, dynamic>?;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _createOrderFromQuote() async {
    if (_isCreatingOrder) return;
    setState(() => _isCreatingOrder = true);
    try {
      await ClientQuoteApis.createOrderMaterial(widget.quoteId);
      if (mounted) _showSnack('Order created successfully', _kSuccess);
    } catch (e) {
      if (mounted) _showSnack('Order creation failed: $e', _kError);
    } finally {
      if (mounted) setState(() => _isCreatingOrder = false);
    }
  }

  Future<void> _sendToPayment() async {
    final confirmed = await _showConfirmDialog(
      title: 'Send to Payment',
      message: 'Are you sure you want to send this quote to payment stage?',
      confirmLabel: 'Send',
      confirmColor: _kSuccess,
    );
    if (!confirmed) return;
    setState(() => _isSendingToPayment = true);
    try {
      await ClientQuoteApis.storeToPaymentStage(
        widget.organizationId,
        widget.quoteId,
      );
      if (mounted) _showSnack('Quote sent to payment stage', _kSuccess);
    } catch (e) {
      if (mounted) _showSnack('Failed: $e', _kError);
    } finally {
      if (mounted) setState(() => _isSendingToPayment = false);
    }
  }

  Future<void> _generatePdf() async {
    if (_quoteData == null) return;
    setState(() => _isGeneratingPdf = true);
    try {
      await generateAndShowQuotePdf(
        context: context,
        quoteData: _quoteData!,
        templateType: _templateType.name,
        quoteName: widget.quoteName,
        quoteNo: widget.quoteNo,
      );
    } catch (e) {
      if (mounted) _showSnack('PDF generation failed: $e', _kError);
    } finally {
      if (mounted) setState(() => _isGeneratingPdf = false);
    }
  }

  Future<bool> _showConfirmDialog({
    required String title,
    required String message,
    required String confirmLabel,
    required Color confirmColor,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          message,
          style: const TextStyle(
            color: AppColors.textSecond,
            fontSize: 14,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.textSecond),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: confirmColor,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              confirmLabel,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _formatCurrency(dynamic val) {
    if (val == null) return '₹0';
    final num = double.tryParse(val.toString()) ?? 0;
    return NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 0,
    ).format(num);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      body: Column(
        children: [
          _buildTopBar(),
          if (!_isLoading && _error == null) _buildActionBar(),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.accentBlue,
                    ),
                  )
                : _error != null
                ? _buildErrorBody()
                : _buildBody(),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    final totalCost = _quoteData?['grandTotal'] ?? _quoteData?['totalCost'];
    return Container(
      color: AppColors.bgSurface,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 6, 12, 10),
          child: Row(
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: AppColors.textPrimary,
                  size: 18,
                ),
                padding: const EdgeInsets.all(8),
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.quoteName,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Quote: #${widget.quoteNo}',
                      style: const TextStyle(
                        color: AppColors.textSecond,
                        fontSize: 11,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (totalCost != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _kSuccess.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _kSuccess.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'TOTAL',
                        style: TextStyle(
                          color: _kSuccess,
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Text(
                        _formatCurrency(totalCost),
                        style: TextStyle(
                          color: _kSuccess,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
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

  Widget _buildActionBar() {
    return Container(
      color: AppColors.bgSurface,
      child: Column(
        children: [
          Divider(height: 1, color: _kDivider),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: Row(
              children: [
                Expanded(
                  child: _ActionBtn(
                    label: 'Create Order',
                    icon: Icons.add_circle_outline_rounded,
                    color: AppColors.accentBlue,
                    isLoading: _isCreatingOrder,
                    onTap: _createOrderFromQuote,
                    filled: true,
                  ),
                ),
                const SizedBox(width: 8),
                _TemplateBtn(
                  selected: _templateType,
                  onChanged: (t) => setState(() => _templateType = t),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: Row(
              children: [
                _ActionBtn(
                  label: 'Payment',
                  icon: Icons.payment_rounded,
                  color: AppColors.textPrimary,
                  isLoading: _isSendingToPayment,
                  onTap: _sendToPayment,
                  filled: false,
                ),
                const SizedBox(width: 8),
                _ActionBtn(
                  label: 'PDF',
                  icon: Icons.picture_as_pdf_rounded,
                  color: _kError,
                  isLoading: _isGeneratingPdf,
                  onTap: _generatePdf,
                  filled: false,
                ),
              ],
            ),
          ),
          Divider(height: 1, color: _kDivider),
        ],
      ),
    );
  }

  Widget _buildErrorBody() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded, color: _kError, size: 52),
            const SizedBox(height: 12),
            const Text(
              'Failed to load quote',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecond, fontSize: 13),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _fetchQuote,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accentBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Retry', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_templateType == QuoteTemplateType.type4) {
      return _Type4PdfView(
        quoteData: _quoteData!,
        quoteName: widget.quoteName,
        quoteNo: widget.quoteNo,
      );
    }
    return _QuoteContentView(
      quoteData: _quoteData!,
      templateType: _templateType,
      formatCurrency: _formatCurrency,
    );
  }
}

// ─── Type 4 PDF View ───────────────────────────────────────────────────────────

class _Type4PdfView extends StatefulWidget {
  final Map<String, dynamic> quoteData;
  final String quoteName;
  final String quoteNo;

  const _Type4PdfView({
    required this.quoteData,
    required this.quoteName,
    required this.quoteNo,
  });

  @override
  State<_Type4PdfView> createState() => _Type4PdfViewState();
}

class _Type4PdfViewState extends State<_Type4PdfView> {
  Uint8List? _bytes;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _build();
  }

  Future<void> _build() async {
    try {
      final bytes = await buildQuotePdfBytes(
        quoteData: widget.quoteData,
        templateType: 'type4',
        quoteName: widget.quoteName,
        quoteNo: widget.quoteNo,
      );
      if (mounted) {
        setState(() {
          _bytes = Uint8List.fromList(bytes);
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.accentBlue),
      );
    }
    if (_error != null || _bytes == null) {
      return Center(
        child: Text('Failed to load document: ${_error ?? "unknown"}'),
      );
    }
    return PdfPreview(
      build: (format) => _bytes!,
      useActions: false,
      canChangePageFormat: false,
      canChangeOrientation: false,
      canDebug: false,
      scrollViewDecoration: const BoxDecoration(color: Colors.white),
    );
  }
}

// ─── Action Button ─────────────────────────────────────────────────────────────

class _ActionBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool isLoading;
  final VoidCallback onTap;
  final bool filled;

  const _ActionBtn({
    required this.label,
    required this.icon,
    required this.color,
    required this.isLoading,
    required this.onTap,
    required this.filled,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: filled ? color : color.withOpacity(0.07),
          borderRadius: BorderRadius.circular(8),
          border: filled ? null : Border.all(color: color.withOpacity(0.35)),
        ),
        child: isLoading
            ? Center(
                child: SizedBox(
                  width: 15,
                  height: 15,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: filled ? Colors.white : color,
                  ),
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 14, color: filled ? Colors.white : color),
                  const SizedBox(width: 5),
                  Text(
                    label,
                    style: TextStyle(
                      color: filled ? Colors.white : color,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

// ─── Template Picker ───────────────────────────────────────────────────────────

class _TemplateBtn extends StatelessWidget {
  final QuoteTemplateType selected;
  final void Function(QuoteTemplateType) onChanged;

  const _TemplateBtn({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<QuoteTemplateType>(
      onSelected: onChanged,
      offset: const Offset(0, 40),
      color: AppColors.bgSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.bgMain,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _kDivider),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.layers_outlined, size: 14, color: AppColors.textSecond),
            const SizedBox(width: 5),
            Text(
              selected.label,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 3),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 15,
              color: AppColors.textSecond,
            ),
          ],
        ),
      ),
      itemBuilder: (_) => QuoteTemplateType.values.map((t) {
        final isSel = t == selected;
        return PopupMenuItem<QuoteTemplateType>(
          value: t,
          child: Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSel ? AppColors.accentBlue : Colors.transparent,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                t.label,
                style: TextStyle(
                  color: isSel ? AppColors.accentBlue : AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: isSel ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// TYPE 4 — Document-style view (reference / kept for possible future use)
// ═══════════════════════════════════════════════════════════════════════════════

class _Type4DocumentView extends StatelessWidget {
  final Map<String, dynamic> quoteData;
  final String Function(dynamic) formatCurrency;

  const _Type4DocumentView({
    required this.quoteData,
    required this.formatCurrency,
  });

  String _resolveText(String? stored, String fallback) {
    final v = _cleanText(stored?.trim() ?? '');
    return v.isNotEmpty ? v : fallback;
  }

  String _buildBrandList(List<dynamic> furnitures) {
    final plywood = furnitures
        .map((f) => f['plywoodBrand']?.toString() ?? '')
        .where((b) => b.isNotEmpty)
        .toSet();
    final inner = furnitures
        .map((f) => f['innerLaminateBrand']?.toString() ?? '')
        .where((b) => b.isNotEmpty)
        .toSet();
    final outer = furnitures
        .map((f) => f['outerLaminateBrand']?.toString() ?? '')
        .where((b) => b.isNotEmpty)
        .toSet();
    final fittings = furnitures
        .expand((f) => (f['fittingsAndAccessories'] as List? ?? []))
        .map((i) => i['brandName']?.toString() ?? '')
        .where((b) => b.isNotEmpty)
        .toSet();
    final common = (quoteData['commonMaterials'] as List? ?? [])
        .map((i) => i['brandName']?.toString() ?? '')
        .where((b) => b.isNotEmpty)
        .toSet();

    final rows = <String>[];
    if (plywood.isNotEmpty) rows.add('Plywood: ${plywood.join(", ")}');
    if (inner.isNotEmpty) rows.add('Inner Laminate: ${inner.join(", ")}');
    if (outer.isNotEmpty) rows.add('Outer Laminate: ${outer.join(", ")}');
    if (fittings.isNotEmpty) rows.add('Fittings: ${fittings.join(", ")}');
    if (common.isNotEmpty) rows.add('Common Materials: ${common.join(", ")}');
    return rows.join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final furnitures = quoteData['furnitures'] as List<dynamic>? ?? [];
    final commonMaterials =
        quoteData['commonMaterials'] as List<dynamic>? ?? [];
    final commonTotal = commonMaterials.fold<double>(
      0,
      (sum, item) =>
          sum + (double.tryParse((item['rowTotal'] ?? 0).toString()) ?? 0),
    );
    final grandTotal = quoteData['grandTotal'] ?? quoteData['totalCost'] ?? 0;
    final brandList = _buildBrandList(furnitures);

    final quoteNo = quoteData['quoteNo']?.toString() ?? '—';
    final version = ((quoteData['__v'] ?? 0) as int) + 1;
    final createdAt = quoteData['createdAt']?.toString();
    String dateStr = '—';
    String timeStr = '—';
    try {
      if (createdAt != null) {
        final dt = DateTime.parse(createdAt).toLocal();
        dateStr = DateFormat('d MMM yyyy').format(dt);
        timeStr = DateFormat('hh:mm a').format(dt);
      }
    } catch (_) {}

    return Container(
      color: _kBgPage,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DocHeader(
              quoteNo: quoteNo,
              version: version,
              dateStr: dateStr,
              timeStr: timeStr,
            ),
            const SizedBox(height: 10),
            _CompanyInfoBar(),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _DocInfoBox(
                    icon: Icons.person_outline_rounded,
                    title: 'CLIENT INFO',
                    content: _cleanText(
                      quoteData['clientDetails']?.toString() ?? '—',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _DocInfoBox(
                    icon: Icons.location_on_outlined,
                    title: 'SITE CONTEXT',
                    content: _cleanText(
                      quoteData['projectDetails']?.toString() ?? '—',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _DocTextSection(
              icon: Icons.check_circle_outline_rounded,
              iconColor: _kSuccess,
              title: 'WHAT IS INCLUDED',
              content: _resolveText(
                quoteData['whatsIncluded']?.toString(),
                _DefaultQuoteTexts.included,
              ),
            ),
            const SizedBox(height: 8),
            _DocTextSection(
              icon: Icons.cancel_outlined,
              iconColor: _kError,
              title: 'WHAT IS EXCLUDED',
              content: _resolveText(
                quoteData['whatsNotIncluded']?.toString(),
                _DefaultQuoteTexts.excluded,
              ),
            ),
            const SizedBox(height: 8),
            _DocTextSection(
              icon: Icons.card_giftcard_rounded,
              iconColor: AppColors.accentBlue,
              title: 'WHAT IS FREE',
              content: _resolveText(
                quoteData['whatIsFree']?.toString(),
                _DefaultQuoteTexts.free,
              ),
            ),
            const SizedBox(height: 8),
            _DocTextSection(
              icon: Icons.label_outline_rounded,
              iconColor: _kWarning,
              title: 'BRANDS SPECIFICATION',
              content: _resolveText(
                quoteData['brandlist']?.toString(),
                brandList,
              ),
            ),
            const SizedBox(height: 8),
            _DocTextSection(
              icon: Icons.description_outlined,
              iconColor: AppColors.accentBlue,
              title: 'TERMS & CONDITIONS',
              content: _resolveText(
                quoteData['TermsAndConditions']?.toString(),
                _DefaultQuoteTexts.terms,
              ),
            ),
            const SizedBox(height: 8),
            _DocTextSection(
              icon: Icons.warning_amber_rounded,
              iconColor: _kWarning,
              title: 'PROJECT DISCLAIMER',
              content: _resolveText(
                quoteData['disclaimer']?.toString(),
                _DefaultQuoteTexts.disclaimer,
              ),
            ),
            const SizedBox(height: 16),
            if (furnitures.isNotEmpty) ...[
              _DocSectionHeading(title: 'EXECUTION SCOPE & PRODUCT ESTIMATES'),
              const SizedBox(height: 10),
              ...furnitures.asMap().entries.map(
                (e) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _DocFurnitureBlock(
                    index: e.key + 1,
                    furniture: e.value,
                    formatCurrency: formatCurrency,
                  ),
                ),
              ),
            ],
            if (commonMaterials.isNotEmpty && commonTotal > 0) ...[
              _DocSectionHeading(
                title: 'TECHNICAL HARDWARE / COMMON SITE MATERIALS',
              ),
              const SizedBox(height: 10),
              _DocCommonMaterialsTable(
                items: commonMaterials,
                formatCurrency: formatCurrency,
              ),
              const SizedBox(height: 14),
            ],
            _DocGrandTotal(
              grandTotal: grandTotal,
              formatCurrency: formatCurrency,
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                '© ${DateTime.now().year} Vertical Living – Official Quotation',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 10,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// ── Document Header ─────────────────────────────────────────────────────────────

class _DocHeader extends StatelessWidget {
  final String quoteNo;
  final int version;
  final String dateStr;
  final String timeStr;

  const _DocHeader({
    required this.quoteNo,
    required this.version,
    required this.dateStr,
    required this.timeStr,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _kDivider),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: _kBlueLight,
            ),
            child: const Icon(
              Icons.home_work_outlined,
              color: AppColors.accentBlue,
              size: 28,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'VERTICAL LIVING',
                  style: TextStyle(
                    color: AppColors.accentBlue,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
                Text(
                  'PREMIUM INTERIOR DESIGN & MODULAR EXECUTION',
                  style: TextStyle(
                    color: AppColors.textSecond,
                    fontSize: 9,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _metaRow('QUOTE REF NO', quoteNo),
              _metaRow('DIVISION NO', 'R$version'),
              _metaRow('ISSUED ON', dateStr),
              _metaRow('TIMESTAMP', timeStr),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metaRow(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 2),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label   ',
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 8,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

// ── Company Info Bar ────────────────────────────────────────────────────────────

class _CompanyInfoBar extends StatelessWidget {
  const _CompanyInfoBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F6FF),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _kDivider),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _companyCol(
            icon: Icons.business_outlined,
            title: 'REGISTERED ENTITY',
            lines: const [
              'RAMS TECH CIRCLE (OPC) PVT LTD',
              'No-22, 13th Main Road, Anna Nagar',
              'West, Chennai – 600040',
            ],
          ),
          const SizedBox(width: 12),
          _companyCol(
            icon: Icons.phone_outlined,
            title: 'CONTACT DETAILS',
            lines: const ['—', 'info@verticallivng.com', '@verticallivng'],
          ),
          const SizedBox(width: 12),
          _companyCol(
            icon: Icons.verified_outlined,
            title: 'TAX REGISTRATION',
            lines: const ['GSTIN: 33AABCR6315Q1ZM', 'Status: Active'],
          ),
        ],
      ),
    );
  }

  Widget _companyCol({
    required IconData icon,
    required String title,
    required List<String> lines,
  }) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 10, color: AppColors.accentBlue),
              const SizedBox(width: 4),
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.accentBlue,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ...lines.map(
            (l) => Padding(
              padding: const EdgeInsets.only(bottom: 1),
              child: Text(
                l,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 9,
                  height: 1.4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Doc Info Box ────────────────────────────────────────────────────────────────

class _DocInfoBox extends StatelessWidget {
  final IconData icon;
  final String title;
  final String content;

  const _DocInfoBox({
    required this.icon,
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _kDivider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.accentBlue, size: 11),
              const SizedBox(width: 4),
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.accentBlue,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            content,
            style: const TextStyle(
              color: AppColors.textSecond,
              fontSize: 11,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Doc Text Section ────────────────────────────────────────────────────────────

class _DocTextSection extends StatefulWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String content;

  const _DocTextSection({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.content,
  });

  @override
  State<_DocTextSection> createState() => _DocTextSectionState();
}

class _DocTextSectionState extends State<_DocTextSection> {
  bool _expanded = false;
  static const _previewLength = 200;

  @override
  Widget build(BuildContext context) {
    if (widget.content.isEmpty) return const SizedBox.shrink();
    final isLong = widget.content.length > _previewLength;
    final displayText = isLong && !_expanded
        ? '${widget.content.substring(0, _previewLength)}…'
        : widget.content;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _kDivider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: isLong ? () => setState(() => _expanded = !_expanded) : null,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: widget.iconColor.withOpacity(0.06),
                border: Border(
                  bottom: BorderSide(color: _kDivider, width: 0.5),
                ),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(8),
                ),
              ),
              child: Row(
                children: [
                  Icon(widget.icon, size: 12, color: widget.iconColor),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: TextStyle(
                        color: widget.iconColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                  if (isLong)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _expanded ? 'Show less' : 'Show more',
                          style: const TextStyle(
                            color: AppColors.accentBlue,
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Icon(
                          _expanded
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          size: 14,
                          color: AppColors.accentBlue,
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              displayText,
              style: const TextStyle(
                color: AppColors.textSecond,
                fontSize: 11,
                height: 1.65,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Doc Section Heading ─────────────────────────────────────────────────────────

class _DocSectionHeading extends StatelessWidget {
  final String title;
  const _DocSectionHeading({required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 16,
          decoration: BoxDecoration(
            color: AppColors.accentBlue,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: AppColors.accentBlue,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }
}

// ── Doc Furniture Block ─────────────────────────────────────────────────────────

class _DocFurnitureBlock extends StatefulWidget {
  final int index;
  final dynamic furniture;
  final String Function(dynamic) formatCurrency;

  const _DocFurnitureBlock({
    required this.index,
    required this.furniture,
    required this.formatCurrency,
  });

  @override
  State<_DocFurnitureBlock> createState() => _DocFurnitureBlockState();
}

class _DocFurnitureBlockState extends State<_DocFurnitureBlock> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final name = widget.furniture['furnitureName']?.toString() ?? 'Product';
    final isNM = _isNonModularProduct(widget.furniture);
    final total = _resolveProductTotal(widget.furniture, isNM);
    final typeOfNMWork =
        widget.furniture['typeOfNonModularWork']?.toString() ?? '';

    String scope;
    if (isNM) {
      scope = _cleanText(
        widget.furniture['engineeringDescription']?.toString() ?? '',
      );
    } else {
      final stored = _cleanText(
        widget.furniture['scopeOfWork']?.toString() ?? '',
      );
      scope = stored.isNotEmpty
          ? stored
          : 'Comprehensive manufacturing and installation of $name as per the approved site measurements and material standards.';
    }

    final dim = widget.furniture['dimention'] as Map<String, dynamic>?;
    final works = widget.furniture['works'] as List<dynamic>? ?? [];
    final coreTotal = widget.furniture['coreMaterialsTotal'] ?? 0;
    final fittingsTotal = widget.furniture['fittingsAndAccessoriesTotal'] ?? 0;
    final gluesTotal = widget.furniture['gluesTotal'] ?? 0;
    final nbmsTotal = widget.furniture['nonBrandMaterialsTotal'] ?? 0;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _kDivider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: const BoxDecoration(
                color: _kBlueLight,
                borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: AppColors.accentBlue,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Center(
                      child: Text(
                        '${widget.index}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            color: AppColors.accentBlue,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (isNM && typeOfNMWork.isNotEmpty)
                          Container(
                            margin: const EdgeInsets.only(top: 3),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.accentBlue.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: AppColors.accentBlue.withOpacity(0.3),
                              ),
                            ),
                            child: Text(
                              typeOfNMWork.toUpperCase(),
                              style: const TextStyle(
                                color: AppColors.accentBlue,
                                fontSize: 8,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Text(
                    widget.formatCurrency(total),
                    style: const TextStyle(
                      color: _kSuccess,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.textMuted,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          if (_expanded) ...[
            Divider(height: 1, color: _kDivider),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (dim != null && !isNM) ...[
                    _DimRow(dim: dim),
                    const SizedBox(height: 12),
                  ],
                  if (scope.isNotEmpty) ...[
                    _SubLabel(text: 'SCOPE OF WORK'),
                    const SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _kBgPage,
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(color: _kDivider),
                      ),
                      child: Text(
                        scope,
                        style: const TextStyle(
                          color: AppColors.textSecond,
                          fontSize: 11,
                          height: 1.6,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (isNM && works.isNotEmpty) ...[
                    _SubLabel(text: 'EXECUTION BREAKDOWN'),
                    const SizedBox(height: 6),
                    _DocWorksTable(
                      items: works,
                      formatCurrency: widget.formatCurrency,
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (!isNM) ...[
                    _SubLabel(text: 'COST BREAK-UP'),
                    const SizedBox(height: 6),
                    _DocCostBreakup(
                      coreTotal: coreTotal,
                      fittingsTotal: fittingsTotal,
                      gluesTotal: gluesTotal,
                      nbmsTotal: nbmsTotal,
                      formatCurrency: widget.formatCurrency,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Dimension Row ───────────────────────────────────────────────────────────────

class _DimRow extends StatelessWidget {
  final Map<String, dynamic> dim;
  const _DimRow({required this.dim});

  @override
  Widget build(BuildContext context) {
    final dims = [
      {'label': 'Length', 'value': '${dim['width'] ?? 0} ft'},
      {'label': 'Height', 'value': '${dim['height'] ?? 0} ft'},
      {'label': 'Depth', 'value': '${dim['depth'] ?? 0} ft'},
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: _kBgPage,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: _kDivider),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.straighten_rounded,
            size: 13,
            color: AppColors.textMuted,
          ),
          const SizedBox(width: 8),
          const Text(
            'Dimensions',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 12),
          ...dims.asMap().entries.map(
            (e) => Row(
              children: [
                if (e.key > 0)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      '×',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 14,
                      ),
                    ),
                  ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      e.value['label']!,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 8,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      e.value['value']!,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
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

// ── Sub Label ───────────────────────────────────────────────────────────────────

class _SubLabel extends StatelessWidget {
  final String text;
  const _SubLabel({required this.text});

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      color: AppColors.textMuted,
      fontSize: 9,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.5,
    ),
  );
}

// ── Doc Works Table ─────────────────────────────────────────────────────────────

class _DocWorksTable extends StatelessWidget {
  final List<dynamic> items;
  final String Function(dynamic) formatCurrency;
  const _DocWorksTable({required this.items, required this.formatCurrency});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: _kDivider),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: const BoxDecoration(
              color: _kBlueLight,
              borderRadius: BorderRadius.vertical(top: Radius.circular(7)),
            ),
            child: Row(
              children: const [
                Expanded(
                  flex: 3,
                  child: Text(
                    'DESCRIPTION',
                    style: TextStyle(
                      color: AppColors.accentBlue,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                SizedBox(width: 8),
                Text(
                  'SQ.FT',
                  style: TextStyle(
                    color: AppColors.accentBlue,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(width: 16),
                Text(
                  'AMOUNT',
                  style: TextStyle(
                    color: AppColors.accentBlue,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          ...items.asMap().entries.map((e) {
            final item = e.value;
            final isLast = e.key == items.length - 1;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                border: isLast
                    ? null
                    : const Border(
                        top: BorderSide(color: _kDivider, width: 0.5),
                      ),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Text(
                      item['workName']?.toString() ?? '—',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    item['totalSqft']?.toString() ?? '—',
                    style: const TextStyle(
                      color: AppColors.textSecond,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    formatCurrency(item['totalAmount'] ?? item['total'] ?? 0),
                    style: const TextStyle(
                      color: _kSuccess,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ── Doc Cost Breakup ────────────────────────────────────────────────────────────

class _DocCostBreakup extends StatelessWidget {
  final dynamic coreTotal;
  final dynamic fittingsTotal;
  final dynamic gluesTotal;
  final dynamic nbmsTotal;
  final String Function(dynamic) formatCurrency;

  const _DocCostBreakup({
    required this.coreTotal,
    required this.fittingsTotal,
    required this.gluesTotal,
    required this.nbmsTotal,
    required this.formatCurrency,
  });

  @override
  Widget build(BuildContext context) {
    final rows = [
      {'label': 'Core Materials (Plywood & Laminates)', 'value': coreTotal},
      {'label': 'Fittings & Accessories', 'value': fittingsTotal},
      {'label': 'Adhesives & Glues', 'value': gluesTotal},
      {'label': 'Non-Branded Materials', 'value': nbmsTotal},
    ];
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: _kDivider),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Column(
        children: rows.asMap().entries.map((e) {
          final isLast = e.key == rows.length - 1;
          final val = double.tryParse((e.value['value'] ?? 0).toString()) ?? 0;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              border: isLast
                  ? null
                  : const Border(
                      bottom: BorderSide(color: _kDivider, width: 0.5),
                    ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    e.value['label'].toString(),
                    style: const TextStyle(
                      color: AppColors.textSecond,
                      fontSize: 11,
                    ),
                  ),
                ),
                Text(
                  formatCurrency(val),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ── Doc Common Materials Table ──────────────────────────────────────────────────

class _DocCommonMaterialsTable extends StatelessWidget {
  final List<dynamic> items;
  final String Function(dynamic) formatCurrency;
  const _DocCommonMaterialsTable({
    required this.items,
    required this.formatCurrency,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _kDivider),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: const BoxDecoration(
              color: _kBlueLight,
              borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
            ),
            child: Row(
              children: const [
                Expanded(
                  flex: 2,
                  child: Text(
                    'ITEM',
                    style: TextStyle(
                      color: AppColors.accentBlue,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'DESCRIPTION',
                    style: TextStyle(
                      color: AppColors.accentBlue,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  'QTY',
                  style: TextStyle(
                    color: AppColors.accentBlue,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(width: 14),
                Text(
                  'TOTAL',
                  style: TextStyle(
                    color: AppColors.accentBlue,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          ...items.asMap().entries.map((e) {
            final item = e.value;
            final isLast = e.key == items.length - 1;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                border: isLast
                    ? null
                    : const Border(
                        top: BorderSide(color: _kDivider, width: 0.5),
                      ),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      item['itemName']?.toString() ?? '—',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      item['description']?.toString() ?? '—',
                      style: const TextStyle(
                        color: AppColors.textSecond,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  Text(
                    item['quantity']?.toString() ?? '—',
                    style: const TextStyle(
                      color: AppColors.textSecond,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    formatCurrency(item['rowTotal'] ?? item['total'] ?? 0),
                    style: const TextStyle(
                      color: _kSuccess,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ── Doc Grand Total ─────────────────────────────────────────────────────────────

class _DocGrandTotal extends StatelessWidget {
  final dynamic grandTotal;
  final String Function(dynamic) formatCurrency;
  const _DocGrandTotal({
    required this.grandTotal,
    required this.formatCurrency,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.accentBlue.withOpacity(0.07),
            _kSuccess.withOpacity(0.07),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _kSuccess.withOpacity(0.35)),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'GRAND TOTAL',
                  style: TextStyle(
                    color: AppColors.textSecond,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Inclusive of all works',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                ),
              ],
            ),
          ),
          Text(
            formatCurrency(grandTotal),
            style: const TextStyle(
              color: _kSuccess,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// QUOTE CONTENT VIEW (Type 1 / 2 / 3)
// ═══════════════════════════════════════════════════════════════════════════════

class _QuoteContentView extends StatelessWidget {
  final Map<String, dynamic> quoteData;
  final QuoteTemplateType templateType;
  final String Function(dynamic) formatCurrency;

  const _QuoteContentView({
    required this.quoteData,
    required this.templateType,
    required this.formatCurrency,
  });

  @override
  Widget build(BuildContext context) {
    final furnitures = quoteData['furnitures'] as List<dynamic>? ?? [];
    final commonMaterials =
        quoteData['commonMaterials'] as List<dynamic>? ?? [];

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        ...furnitures.asMap().entries.map(
          (e) => Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: _ProductCard(
              index: e.key + 1,
              product: e.value,
              templateType: templateType,
              formatCurrency: formatCurrency,
            ),
          ),
        ),
        // Type 2 hides common materials entirely; Type 3 shows without totals
        if (commonMaterials.isNotEmpty &&
            templateType != QuoteTemplateType.type2) ...[
          _CommonMaterialsCard(
            items: commonMaterials,
            formatCurrency: formatCurrency,
            showTotal: templateType != QuoteTemplateType.type3,
          ),
          const SizedBox(height: 14),
        ],
        _GrandTotalCard(quoteData: quoteData, formatCurrency: formatCurrency),
        const SizedBox(height: 24),
      ],
    );
  }
}

// ─── Product Card ───────────────────────────────────────────────────────────────

class _ProductCard extends StatefulWidget {
  final int index;
  final dynamic product;
  final QuoteTemplateType templateType;
  final String Function(dynamic) formatCurrency;

  const _ProductCard({
    required this.index,
    required this.product,
    required this.templateType,
    required this.formatCurrency,
  });

  @override
  State<_ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<_ProductCard> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final name = widget.product['furnitureName']?.toString() ?? 'Product';
    final isNonModular = _isNonModularProduct(widget.product);
    final effectiveTotal = _resolveProductTotal(widget.product, isNonModular);

    final coreMaterials =
        widget.product['coreMaterials'] as List<dynamic>? ?? [];
    final fittings =
        widget.product['fittingsAndAccessories'] as List<dynamic>? ?? [];
    final glues = widget.product['glues'] as List<dynamic>? ?? [];
    final nonBranded =
        widget.product['nonBrandMaterials'] as List<dynamic>? ?? [];

    final plywoodBrand = widget.product['plywoodBrand']?.toString() ?? '';
    final innerLam = widget.product['innerLaminateBrand']?.toString() ?? '';
    final outerLam = widget.product['outerLaminateBrand']?.toString() ?? '';
    final typeOfNonModularWork =
        widget.product['typeOfNonModularWork']?.toString() ?? '';

    // ── Template flags ────────────────────────────────────────────────────────
    // Type 1 (Detailed Quote): show Rate + Sq.ft + Amount in works table
    // Type 2              : show Sq.ft + Amount (no Rate)
    // Type 3              : show Sq.ft only (no Rate, no Amount) + hide totals
    final bool isType1 = widget.templateType == QuoteTemplateType.type1;
    final bool isType2 = widget.templateType == QuoteTemplateType.type2;
    final bool isType3 = widget.templateType == QuoteTemplateType.type3;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _kDivider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Card header ──────────────────────────────────────────────────
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.accentBlue.withOpacity(0.03),
                borderRadius: BorderRadius.vertical(
                  top: const Radius.circular(12),
                  bottom: _expanded ? Radius.zero : const Radius.circular(12),
                ),
              ),
              child: Row(
                children: [
                  // Index badge
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: AppColors.accentBlue,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Center(
                      child: Text(
                        '${widget.index}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Name + work-type badge
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (isNonModular && typeOfNonModularWork.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.accentBlue.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: AppColors.accentBlue.withOpacity(0.3),
                                ),
                              ),
                              child: Text(
                                typeOfNonModularWork.toUpperCase(),
                                style: const TextStyle(
                                  color: AppColors.accentBlue,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Product total — hidden in Type 3
                  if (!isType3 && effectiveTotal > 0)
                    Text(
                      widget.formatCurrency(effectiveTotal),
                      style: const TextStyle(
                        color: _kSuccess,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  const SizedBox(width: 4),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.textMuted,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),

          // ── Expanded body ────────────────────────────────────────────────
          if (_expanded) ...[
            Divider(height: 1, color: _kDivider),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Brand specs row (modular only)
                  if (!isNonModular &&
                      (plywoodBrand.isNotEmpty ||
                          innerLam.isNotEmpty ||
                          outerLam.isNotEmpty)) ...[
                    _BrandSpecsRow(
                      plywoodBrand: plywoodBrand,
                      innerLam: innerLam,
                      outerLam: outerLam,
                      fittingsBrands: fittings
                          .map((f) => f['brandName']?.toString() ?? '')
                          .where((b) => b.isNotEmpty)
                          .toSet()
                          .toList(),
                    ),
                    const SizedBox(height: 14),
                  ],

                  // ── Non-modular (civil / electrical / plumbing) ──────────
                  if (isNonModular) ...[
                    _SectionLabel(
                      title: 'Execution Breakdown',
                      total: effectiveTotal,
                      formatCurrency: widget.formatCurrency,
                      showTotal: !isType3,
                    ),
                    const SizedBox(height: 6),
                    // Works table
                    // Type 1: Description | Sq.ft | Rate | Amount
                    // Type 2: Description | Sq.ft | Amount
                    // Type 3: Description | Sq.ft
                    _WorkItemsTable(
                      items: widget.product['works'] as List<dynamic>? ?? [],
                      showRate: isType1,
                      showArea: true, // always show Sq.ft
                      showAmount: !isType3,
                      formatCurrency: widget.formatCurrency,
                    ),
                  ]
                  // ── Modular ───────────────────────────────────────────────
                  else ...[
                    _SectionLabel(
                      title: 'Core Materials',
                      total: widget.product['coreMaterialsTotal'],
                      formatCurrency: widget.formatCurrency,
                      showTotal: !isType3,
                    ),
                    const SizedBox(height: 6),
                    // Type 3: only IMAGE column; Type 1 & 2: IMAGE + ITEM + TOTAL
                    _CoreMaterialsTable(
                      items: coreMaterials,
                      templateType: widget.templateType,
                      formatCurrency: widget.formatCurrency,
                    ),
                    const SizedBox(height: 12),

                    _SectionLabel(
                      title: 'Fittings & Accessories',
                      total: widget.product['fittingsAndAccessoriesTotal'],
                      formatCurrency: widget.formatCurrency,
                      showTotal: !isType3,
                    ),
                    const SizedBox(height: 6),
                    // Type 3: hides TOTAL column; Type 1 & 2: shows TOTAL
                    _SimpleItemsTable(
                      items: fittings,
                      formatCurrency: widget.formatCurrency,
                      showTotal: !isType3,
                    ),
                    const SizedBox(height: 12),

                    _SectionLabel(
                      title: 'Adhesives & Glues',
                      total: widget.product['gluesTotal'],
                      formatCurrency: widget.formatCurrency,
                      showTotal: !isType3,
                    ),
                    const SizedBox(height: 6),
                    _SimpleItemsTable(
                      items: glues,
                      formatCurrency: widget.formatCurrency,
                      showTotal: !isType3,
                    ),
                    const SizedBox(height: 12),

                    _SectionLabel(
                      title: 'Non-Branded Materials',
                      total: widget.product['nonBrandMaterialsTotal'],
                      formatCurrency: widget.formatCurrency,
                      showTotal: !isType3,
                    ),
                    const SizedBox(height: 6),
                    _SimpleItemsTable(
                      items: nonBranded,
                      formatCurrency: widget.formatCurrency,
                      showTotal: !isType3,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Brand Specs Row ────────────────────────────────────────────────────────────

class _BrandSpecsRow extends StatelessWidget {
  final String plywoodBrand, innerLam, outerLam;
  final List<String> fittingsBrands;
  const _BrandSpecsRow({
    required this.plywoodBrand,
    required this.innerLam,
    required this.outerLam,
    required this.fittingsBrands,
  });

  @override
  Widget build(BuildContext context) {
    final specs = <Map<String, String>>[];
    if (plywoodBrand.isNotEmpty)
      specs.add({'label': 'Plywood', 'value': plywoodBrand});
    if (innerLam.isNotEmpty)
      specs.add({'label': 'Inner Lam', 'value': innerLam});
    if (outerLam.isNotEmpty)
      specs.add({'label': 'Outer Lam', 'value': outerLam});
    if (fittingsBrands.isNotEmpty)
      specs.add({'label': 'Fittings', 'value': fittingsBrands.join(', ')});
    if (specs.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.accentBlue.withOpacity(0.04),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.accentBlue.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'BRAND SPECIFICATIONS',
            style: TextStyle(
              color: AppColors.accentBlue,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: specs
                .map(
                  (s) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.bgSurface,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: AppColors.accentBlue.withOpacity(0.2),
                      ),
                    ),
                    child: RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '${s['label']}: ',
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          TextSpan(
                            text: s['value'],
                            style: const TextStyle(
                              color: AppColors.accentBlue,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

// ─── Section Label ──────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String title;
  final dynamic total;
  final String Function(dynamic) formatCurrency;
  final bool showTotal;
  const _SectionLabel({
    required this.title,
    required this.total,
    required this.formatCurrency,
    this.showTotal = true,
  });

  @override
  Widget build(BuildContext context) {
    final totalVal = total is double
        ? total
        : double.tryParse(total?.toString() ?? '0') ?? 0;
    return Row(
      children: [
        Container(
          width: 3,
          height: 14,
          decoration: BoxDecoration(
            color: AppColors.accentBlue,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (showTotal && total != null && totalVal > 0) ...[
          const SizedBox(width: 6),
          Text(
            '(${formatCurrency(total)})',
            style: const TextStyle(
              color: _kSuccess,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}

// ─── Core Materials Table ───────────────────────────────────────────────────────
// Type 1 & 2 : IMAGE | ITEM | TOTAL
// Type 3     : IMAGE only  (matches web screenshot — only image column visible)

class _CoreMaterialsTable extends StatelessWidget {
  final List<dynamic> items;
  final QuoteTemplateType templateType;
  final String Function(dynamic) formatCurrency;
  const _CoreMaterialsTable({
    required this.items,
    required this.templateType,
    required this.formatCurrency,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return _emptyWidget();
    final bool isType3 = templateType == QuoteTemplateType.type3;

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: _kDivider),
        borderRadius: BorderRadius.circular(8),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowHeight: 34,
          dataRowMinHeight: 42,
          dataRowMaxHeight: 54,
          horizontalMargin: 12,
          columnSpacing: 14,
          headingRowColor: WidgetStateProperty.all(
            AppColors.accentBlue.withOpacity(0.05),
          ),
          columns: [
            _col('IMAGE'),
            if (!isType3) _col('ITEM'),
            if (!isType3) _col('TOTAL', numeric: true),
          ],
          rows: items.map((item) {
            return DataRow(
              cells: [
                DataCell(_imageCell(item['imageUrl']?.toString())),
                if (!isType3)
                  DataCell(
                    Text(
                      item['itemName']?.toString() ?? '—',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                if (!isType3)
                  DataCell(
                    Text(
                      formatCurrency(item['rowTotal'] ?? item['total'] ?? 0),
                      style: const TextStyle(
                        color: _kSuccess,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _imageCell(String? url) {
    if (url == null || url.isEmpty) {
      return Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: AppColors.bgMain,
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Icon(
          Icons.image_outlined,
          color: AppColors.textMuted,
          size: 16,
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Image.network(
        url,
        width: 34,
        height: 34,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          width: 34,
          height: 34,
          color: AppColors.bgMain,
          child: const Icon(
            Icons.broken_image_outlined,
            color: AppColors.textMuted,
            size: 16,
          ),
        ),
      ),
    );
  }

  DataColumn _col(String label, {bool numeric = false}) => DataColumn(
    numeric: numeric,
    label: Text(
      label,
      style: const TextStyle(
        color: AppColors.textMuted,
        fontSize: 10,
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  Widget _emptyWidget() => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: 14),
    decoration: BoxDecoration(
      color: AppColors.bgMain,
      borderRadius: BorderRadius.circular(8),
    ),
    child: const Text(
      '—',
      textAlign: TextAlign.center,
      style: TextStyle(color: AppColors.textMuted, fontSize: 13),
    ),
  );
}

// ─── Simple Items Table ─────────────────────────────────────────────────────────
// Type 1 & 2 : ITEM | DESC | QTY | TOTAL
// Type 3     : ITEM | DESC | QTY  (no TOTAL)

class _SimpleItemsTable extends StatelessWidget {
  final List<dynamic> items;
  final String Function(dynamic) formatCurrency;
  final bool showTotal;
  const _SimpleItemsTable({
    required this.items,
    required this.formatCurrency,
    this.showTotal = true,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.bgMain,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _kDivider),
        ),
        child: const Text(
          '—',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
      );
    }
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: _kDivider),
        borderRadius: BorderRadius.circular(8),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowHeight: 32,
          dataRowMinHeight: 40,
          dataRowMaxHeight: 46,
          horizontalMargin: 12,
          columnSpacing: 14,
          headingRowColor: WidgetStateProperty.all(
            AppColors.accentBlue.withOpacity(0.04),
          ),
          columns: [
            _col('ITEM'),
            _col('DESC'),
            _col('QTY'),
            if (showTotal) _col('TOTAL', numeric: true),
          ],
          rows: items.map((item) {
            return DataRow(
              cells: [
                DataCell(
                  Text(
                    item['itemName']?.toString() ?? '—',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12,
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    item['description']?.toString() ?? '—',
                    style: const TextStyle(
                      color: AppColors.textSecond,
                      fontSize: 11,
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    item['quantity']?.toString() ?? '—',
                    style: const TextStyle(
                      color: AppColors.textSecond,
                      fontSize: 12,
                    ),
                  ),
                ),
                if (showTotal)
                  DataCell(
                    Text(
                      formatCurrency(item['rowTotal'] ?? item['total'] ?? 0),
                      style: const TextStyle(
                        color: _kSuccess,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  DataColumn _col(String label, {bool numeric = false}) => DataColumn(
    numeric: numeric,
    label: Text(
      label,
      style: const TextStyle(
        color: AppColors.textMuted,
        fontSize: 10,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

// ─── Common Materials Card ──────────────────────────────────────────────────────

class _CommonMaterialsCard extends StatefulWidget {
  final List<dynamic> items;
  final String Function(dynamic) formatCurrency;
  final bool showTotal;
  const _CommonMaterialsCard({
    required this.items,
    required this.formatCurrency,
    this.showTotal = true,
  });

  @override
  State<_CommonMaterialsCard> createState() => _CommonMaterialsCardState();
}

class _CommonMaterialsCardState extends State<_CommonMaterialsCard> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final sectionTotal = widget.items.fold<double>(
      0,
      (sum, item) =>
          sum + (double.tryParse((item['rowTotal'] ?? 0).toString()) ?? 0),
    );
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _kDivider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.accentBlue.withOpacity(0.03),
                borderRadius: BorderRadius.vertical(
                  top: const Radius.circular(12),
                  bottom: _expanded ? Radius.zero : const Radius.circular(12),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: _kWarning,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.hardware_outlined,
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Common Site Materials',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (widget.showTotal)
                    Text(
                      widget.formatCurrency(sectionTotal),
                      style: const TextStyle(
                        color: _kSuccess,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  const SizedBox(width: 4),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.textMuted,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          if (_expanded) ...[
            Divider(height: 1, color: _kDivider),
            Padding(
              padding: const EdgeInsets.all(14),
              child: _SimpleItemsTable(
                items: widget.items,
                formatCurrency: widget.formatCurrency,
                showTotal: widget.showTotal,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Work Items Table ───────────────────────────────────────────────────────────
// Type 1 (Detailed): DESCRIPTION | SQ.FT | RATE | AMOUNT
// Type 2           : DESCRIPTION | SQ.FT | AMOUNT
// Type 3           : DESCRIPTION | SQ.FT

class _WorkItemsTable extends StatelessWidget {
  final List<dynamic> items;
  final bool showRate;
  final bool showArea;
  final bool showAmount;
  final String Function(dynamic) formatCurrency;
  const _WorkItemsTable({
    required this.items,
    required this.showRate,
    required this.showArea,
    required this.showAmount,
    required this.formatCurrency,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.bgMain,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _kDivider),
        ),
        child: const Text(
          '—',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
      );
    }
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: _kDivider),
        borderRadius: BorderRadius.circular(8),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowHeight: 34,
          dataRowMinHeight: 42,
          horizontalMargin: 12,
          columnSpacing: 16,
          headingRowColor: WidgetStateProperty.all(
            AppColors.accentBlue.withOpacity(0.05),
          ),
          columns: [
            _col('DESCRIPTION'),
            if (showArea) _col('SQ.FT', numeric: true),
            if (showRate) _col('RATE', numeric: true),
            if (showAmount) _col('AMOUNT', numeric: true),
          ],
          rows: items.map((item) {
            return DataRow(
              cells: [
                DataCell(
                  Text(
                    item['workName']?.toString() ?? '—',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12,
                    ),
                  ),
                ),
                if (showArea)
                  DataCell(
                    Text(
                      item['totalSqft']?.toString() ?? '—',
                      style: const TextStyle(
                        color: AppColors.textSecond,
                        fontSize: 12,
                      ),
                    ),
                  ),
                if (showRate)
                  DataCell(
                    Text(
                      item['rate'] != null ? '₹${item['rate']}' : '—',
                      style: const TextStyle(
                        color: AppColors.textSecond,
                        fontSize: 12,
                      ),
                    ),
                  ),
                if (showAmount)
                  DataCell(
                    Text(
                      formatCurrency(item['totalAmount'] ?? item['total'] ?? 0),
                      style: const TextStyle(
                        color: _kSuccess,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  DataColumn _col(String label, {bool numeric = false}) => DataColumn(
    numeric: numeric,
    label: Text(
      label,
      style: const TextStyle(
        color: AppColors.accentBlue,
        fontSize: 10,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

// ─── Grand Total Card ───────────────────────────────────────────────────────────

class _GrandTotalCard extends StatelessWidget {
  final Map<String, dynamic> quoteData;
  final String Function(dynamic) formatCurrency;
  const _GrandTotalCard({
    required this.quoteData,
    required this.formatCurrency,
  });

  @override
  Widget build(BuildContext context) {
    final grandTotal = quoteData['grandTotal'] ?? quoteData['totalCost'] ?? 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.accentBlue.withOpacity(0.06),
            _kSuccess.withOpacity(0.06),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _kSuccess.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'GRAND TOTAL',
                  style: TextStyle(
                    color: AppColors.textSecond,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Inclusive of all works',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                ),
              ],
            ),
          ),
          Text(
            formatCurrency(grandTotal),
            style: const TextStyle(
              color: _kSuccess,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
