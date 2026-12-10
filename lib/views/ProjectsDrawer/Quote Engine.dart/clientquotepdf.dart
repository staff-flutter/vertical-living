// // ignore_for_file: avoid_print
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pw;
// import 'package:printing/printing.dart';
// import 'dart:typed_data';

// // ─── Colors ────────────────────────────────────────────────────────────────────
// const _cBlue = PdfColor.fromInt(0xFF2563EB);
// const _cBlueBg = PdfColor.fromInt(0xFFEFF6FF);
// const _cGreen = PdfColor.fromInt(0xFF22C55E);
// const _cGreenBg = PdfColor.fromInt(0xFFDCFCE7);
// const _cRed = PdfColor.fromInt(0xFFEF4444);
// const _cRedBg = PdfColor.fromInt(0xFFFEE2E2);
// const _cOrange = PdfColor.fromInt(0xFFF97316);
// const _cOrangeBg = PdfColor.fromInt(0xFFFFF7ED);
// const _cBorder = PdfColor.fromInt(0xFFE2E8F0);
// const _cBg = PdfColor.fromInt(0xFFF8FAFC);
// const _cText = PdfColor.fromInt(0xFF0F172A);
// const _cTextSub = PdfColor.fromInt(0xFF475569);
// const _cTextMuted = PdfColor.fromInt(0xFF94A3B8);
// const _cWhite = PdfColors.white;

// // ─── Default texts ─────────────────────────────────────────────────────────────
// const _dIncluded = '''• Modular Furniture (As per Approved Design)
//   Supply and installation of modular furniture strictly as per the final approved designs, layouts, dimensions, and specifications.

// • Materials & Hardware (As Specified in the Quote)
//   Quality raw materials including boards/plywood, laminates/finishes, and premium hardware as mentioned in this quotation by brand, model, thickness, and finish.

// • Factory Finish & Edge Banding (2mm Standard Finish)
//   Professional factory finish with 2mm edge banding as part of the standard manufacturing process for the selected materials and finishes.''';

// const _dExcluded =
//     '''• Electrical, Plumbing, Painting & Civil Works (Unless Specifically Quoted)
//   Electrical works, plumbing works, painting, wall cutting/chasing, patchwork, plastering, and any other civil modifications are not included unless they are specifically mentioned in this quotation.

// • Appliances, Lights & Loose Accessories
//   Appliances, lights, fixtures, decorative fittings, and loose accessories are not included unless explicitly specified in the quotation.

// • Debris Removal, Permissions & Third-Party Charges
//   Debris removal, waste disposal, building permissions, society or association charges, parking or loading fees, lift usage charges, and any third-party coordination or approvals are not included unless clearly mentioned in this quotation.''';

// const _dFree = '''Complimentary (Applicable for projects above Rs.5,00,000):
//   - Electrical labour for open-wall wiring only
//   - Excludes wall cutting/chasing, plastering, patchwork, painting
//   - Excludes all electrical materials and accessories
//   - Subject to Complimentary Terms mentioned in Disclaimer''';

// const _dTerms = '''Vertical Living - PAYMENT TERMS
// MILESTONE | AMOUNT | WORK INCLUDED
// * Booking Advance: INR 10,000 (fixed) - Site visit, discussion, proposal
// * Design Approval: INR 15,000 (fixed) - 2D/3D design, site measurement, BOQ
// * Procurement: 80% of total - Material purchase, fabrication initiation
// * Execution: 10% of total - Installation, finishing, electrical/plumbing
// * Handover: 10% of total - Snag closure, cleaning, final handover

// PAYMENT TERMS AND CONDITIONS
// • Delayed Payments: Interest of 2% per month applies after 5 working days.
// • GST: Added as applicable by law.
// • Forfeiture Clause: If next milestone is not paid within 7 days, previous fixed payments (INR 25,000) are forfeited.
// • Legal Validity: Acceptance via digital/physical signature or email is enforceable under the IT Act, 2000.''';

// const _dDisclaimer = '''DISCLAIMER, PRELIMINARY ESTIMATE & CHANGE CONTROL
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

// // ─── Public entry ──────────────────────────────────────────────────────────────
// Future<void> generateAndShowQuotePdf({
//   required BuildContext context,
//   required Map<String, dynamic> quoteData,
//   required String templateType,
//   required String quoteName,
//   required String quoteNo,
// }) async {
//   final bytes = await _buildPdf(
//     quoteData: quoteData,
//     templateType: templateType,
//     quoteName: quoteName,
//     quoteNo: quoteNo,
//   );

//   final fileName = 'Quote_${quoteNo}_$templateType.pdf';

//   Navigator.push(
//     context,
//     MaterialPageRoute(
//       builder: (_) => Scaffold(
//         appBar: AppBar(title: Text(fileName)),
//         body: PdfPreview(
//           build: (format) => Uint8List.fromList(bytes),
//           allowPrinting: false,
//           allowSharing: true,
//           canChangePageFormat: false,
//           canChangeOrientation: false,
//           pdfFileName: fileName,
//         ),
//       ),
//     ),
//   );
// }

// Future<List<int>> _buildPdf({
//   required Map<String, dynamic> quoteData,
//   required String templateType,
//   required String quoteName,
//   required String quoteNo,
// }) async {
//   final doc = pw.Document(title: quoteName, author: 'Vertical Living');

//   if (templateType == 'type4') {
//     _addType4Pages(doc, quoteData, quoteNo);
//   } else {
//     _addType123Pages(doc, quoteData, quoteName, quoteNo, templateType);
//   }

//   return doc.save();
// }

// // ── Add this new public function right after ──
// Future<List<int>> buildQuotePdfBytes({
//   required Map<String, dynamic> quoteData,
//   required String templateType,
//   required String quoteName,
//   required String quoteNo,
// }) async {
//   final doc = pw.Document(title: quoteName, author: 'Vertical Living');

//   if (templateType == 'type4') {
//     _addType4Pages(doc, quoteData, quoteNo);
//   } else {
//     _addType123Pages(doc, quoteData, quoteName, quoteNo, templateType);
//   }

//   return doc.save();
// }

// Future<void> generateAndPrintQuotePdf({
//   required Map<String, dynamic> quoteData,
//   required String templateType,
//   required String quoteName,
//   required String quoteNo,
// }) async {
//   final bytes = await _buildPdf(
//     quoteData: quoteData,
//     templateType: templateType,
//     quoteName: quoteName,
//     quoteNo: quoteNo,
//   );
//   await Printing.layoutPdf(
//     onLayout: (_) async => Uint8List.fromList(bytes),
//     name: 'Quote_${quoteNo}_$templateType.pdf',
//   );
// }

// // ─── Build ─────────────────────────────────────────────────────────────────────

// // Future<List<int>> _buildPdf({
// //   required Map<String, dynamic> quoteData,
// //   required String templateType,
// //   required String quoteName,
// //   required String quoteNo,
// // }) async {
// //   final doc = pw.Document(title: quoteName, author: 'Vertical Living');

// //   if (templateType == 'type4') {
// //     _addType4Pages(doc, quoteData, quoteNo);
// //   } else {
// //     _addType123Pages(doc, quoteData, quoteName, quoteNo, templateType);
// //   }

// //   return doc.save();
// // }

// // ══════════════════════════════════════════════════════════════════════════════
// // TYPE 4 — flat document style matching Image 3
// // ══════════════════════════════════════════════════════════════════════════════

// void _addType4Pages(pw.Document doc, Map<String, dynamic> q, String quoteNo) {
//   // Pre-compute all values outside page build to avoid repeated work
//   final furnitures = q['furnitures'] as List<dynamic>? ?? [];
//   final commonMats = q['commonMaterials'] as List<dynamic>? ?? [];
//   final grandTotal = q['grandTotal'] ?? q['totalCost'] ?? 0;

//   final quoteNoVal = q['quoteNo']?.toString() ?? quoteNo;
//   final version = ((q['__v'] ?? 0) as int) + 1;
//   final createdAt = q['createdAt']?.toString();
//   String dateStr = '--', timeStr = '--';
//   try {
//     if (createdAt != null) {
//       final dt = DateTime.parse(createdAt).toLocal();
//       dateStr = DateFormat('d MMM yyyy').format(dt);
//       timeStr = DateFormat('hh:mm a').format(dt);
//     }
//   } catch (_) {}

//   final brandStr = _buildBrandText(furnitures, q);

//   // Text section data
//   String _t(String? v, String fb) =>
//       (v?.trim().isNotEmpty == true) ? v!.trim() : fb;

//   final sections = [
//     _SectionData(
//       title: 'WHAT IS INCLUDED',
//       content: _t(q['whatsIncluded']?.toString(), _dIncluded),
//       titleColor: _cGreen,
//       bgColor: _cGreenBg,
//     ),
//     _SectionData(
//       title: 'WHAT IS EXCLUDED',
//       content: _t(q['whatsNotIncluded']?.toString(), _dExcluded),
//       titleColor: _cRed,
//       bgColor: _cRedBg,
//     ),
//     _SectionData(
//       title: 'WHAT IS FREE',
//       content: _t(q['whatIsFree']?.toString(), _dFree),
//       titleColor: _cBlue,
//       bgColor: _cBlueBg,
//     ),
//     _SectionData(
//       title: 'BRANDS SPECIFICATION',
//       content: _t(q['brandlist']?.toString(), brandStr),
//       titleColor: _cOrange,
//       bgColor: _cOrangeBg,
//     ),
//     _SectionData(
//       title: 'TERMS & CONDITIONS',
//       content: _t(q['TermsAndConditions']?.toString(), _dTerms),
//       titleColor: _cBlue,
//       bgColor: _cBlueBg,
//     ),
//     _SectionData(
//       title: 'PROJECT DISCLAIMER',
//       content: _t(q['disclaimer']?.toString(), _dDisclaimer),
//       titleColor: _cOrange,
//       bgColor: _cOrangeBg,
//     ),
//   ];

//   doc.addPage(
//     pw.MultiPage(
//       pageFormat: PdfPageFormat.a4,
//       margin: const pw.EdgeInsets.fromLTRB(28, 28, 28, 36),
//       footer: (ctx) => _footer(ctx),
//       build: (ctx) {
//         final widgets = <pw.Widget>[];

//         // ── 1. Header ──
//         widgets.add(_header(quoteNoVal, version, dateStr, timeStr));
//         widgets.add(pw.SizedBox(height: 10));

//         // ── 2. Company bar ──
//         widgets.add(_companyBar(q));
//         widgets.add(pw.SizedBox(height: 10));

//         // ── 3. Client + Site ──
//         widgets.add(
//           pw.Row(
//             crossAxisAlignment: pw.CrossAxisAlignment.start,
//             children: [
//               pw.Expanded(
//                 child: _infoBox(
//                   'CLIENT INFO',
//                   q['clientDetails']?.toString() ?? '--',
//                 ),
//               ),
//               pw.SizedBox(width: 8),
//               pw.Expanded(
//                 child: _infoBox(
//                   'SITE CONTEXT',
//                   q['projectDetails']?.toString() ?? '--',
//                 ),
//               ),
//             ],
//           ),
//         );
//         widgets.add(pw.SizedBox(height: 12));

//         // ── 4. Text sections ──
//         for (final s in sections) {
//           if (s.content.isNotEmpty) {
//             widgets.add(_textSection(s));
//             widgets.add(pw.SizedBox(height: 8));
//           }
//         }

//         widgets.add(pw.SizedBox(height: 8));

//         // ── 5. Furniture blocks ──
//         if (furnitures.isNotEmpty) {
//           widgets.add(_sectionHeading('EXECUTION SCOPE & PRODUCT ESTIMATES'));
//           widgets.add(pw.SizedBox(height: 8));
//           for (int i = 0; i < furnitures.length; i++) {
//             widgets.addAll(_furnitureBlock(i + 1, furnitures[i]));
//             widgets.add(pw.SizedBox(height: 10));
//           }
//         }

//         // ── 6. Common materials ──
//         final commonTotal = commonMats.fold<double>(
//           0,
//           (s, m) => s + (double.tryParse((m['rowTotal'] ?? 0).toString()) ?? 0),
//         );
//         if (commonMats.isNotEmpty && commonTotal > 0) {
//           widgets.add(
//             _sectionHeading('TECHNICAL HARDWARE / COMMON SITE MATERIALS'),
//           );
//           widgets.add(pw.SizedBox(height: 8));
//           widgets.add(_commonMatsTable(commonMats));
//           widgets.add(pw.SizedBox(height: 12));
//         }

//         // ── 7. Grand total ──
//         widgets.add(_grandTotal(grandTotal));
//         widgets.add(pw.SizedBox(height: 14));
//         widgets.add(
//           pw.Center(
//             child: pw.Text(
//               '© ${DateTime.now().year} Vertical Living – Official Quotation',
//               style: pw.TextStyle(
//                 fontSize: 8,
//                 color: _cTextMuted,
//                 fontStyle: pw.FontStyle.italic,
//               ),
//             ),
//           ),
//         );

//         return widgets;
//       },
//     ),
//   );
// }

// // ─── Header ────────────────────────────────────────────────────────────────────

// pw.Widget _header(String quoteNo, int version, String dateStr, String timeStr) {
//   return pw.Container(
//     padding: const pw.EdgeInsets.all(12),
//     decoration: pw.BoxDecoration(
//       border: pw.Border.all(color: _cBorder),
//       borderRadius: pw.BorderRadius.circular(8),
//     ),
//     child: pw.Row(
//       crossAxisAlignment: pw.CrossAxisAlignment.center,
//       children: [
//         // Logo box
//         pw.Container(
//           width: 52,
//           height: 52,
//           decoration: pw.BoxDecoration(
//             color: _cBlueBg,
//             borderRadius: pw.BorderRadius.circular(8),
//           ),
//           child: pw.Center(
//             child: pw.Text(
//               'VL',
//               style: pw.TextStyle(
//                 fontSize: 20,
//                 color: _cBlue,
//                 fontWeight: pw.FontWeight.bold,
//               ),
//             ),
//           ),
//         ),
//         pw.SizedBox(width: 12),
//         // Brand name
//         pw.Expanded(
//           child: pw.Column(
//             crossAxisAlignment: pw.CrossAxisAlignment.start,
//             children: [
//               pw.Text(
//                 'VERTICAL LIVING',
//                 style: pw.TextStyle(
//                   fontSize: 18,
//                   color: _cBlue,
//                   fontWeight: pw.FontWeight.bold,
//                   letterSpacing: 1.2,
//                 ),
//               ),
//               pw.Text(
//                 'PREMIUM INTERIOR DESIGN & MODULAR EXECUTION',
//                 style: pw.TextStyle(fontSize: 7.5, color: _cTextSub),
//               ),
//             ],
//           ),
//         ),
//         // Meta grid
//         pw.Column(
//           crossAxisAlignment: pw.CrossAxisAlignment.end,
//           children: [
//             _metaPair('QUOTE REF NO', quoteNo),
//             _metaPair('DIVISION NO', 'R$version'),
//             _metaPair('ISSUED ON', dateStr),
//             _metaPair('TIMESTAMP', timeStr),
//           ],
//         ),
//       ],
//     ),
//   );
// }

// pw.Widget _metaPair(String label, String value) {
//   return pw.Padding(
//     padding: const pw.EdgeInsets.only(bottom: 2),
//     child: pw.Row(
//       mainAxisSize: pw.MainAxisSize.min,
//       children: [
//         pw.Text(
//           '$label   ',
//           style: pw.TextStyle(
//             fontSize: 7,
//             color: _cTextMuted,
//             fontWeight: pw.FontWeight.bold,
//           ),
//         ),
//         pw.Text(
//           value,
//           style: pw.TextStyle(
//             fontSize: 9,
//             color: _cText,
//             fontWeight: pw.FontWeight.bold,
//           ),
//         ),
//       ],
//     ),
//   );
// }

// // ─── Company bar ───────────────────────────────────────────────────────────────

// pw.Widget _companyBar(Map<String, dynamic> q) {
//   // Try to get phone from quoteData if available
//   final phone = q['organizationPhone']?.toString() ?? '--';

//   return pw.Container(
//     padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 9),
//     decoration: pw.BoxDecoration(
//       color: _cBlueBg,
//       border: pw.Border.all(color: _cBorder),
//       borderRadius: pw.BorderRadius.circular(8),
//     ),
//     child: pw.Row(
//       crossAxisAlignment: pw.CrossAxisAlignment.start,
//       children: [
//         pw.Expanded(
//           child: _companyCol('REGISTERED ENTITY', [
//             'RAMS TECH CIRCLE (OPC) PVT LTD',
//             'No-22, 13th Main Road, Anna Nagar',
//             'West, Chennai – 600040',
//           ]),
//         ),
//         pw.SizedBox(width: 10),
//         pw.Expanded(
//           child: _companyCol('CONTACT DETAILS', [
//             phone,
//             'info@verticallivng.com',
//             '@verticallivng',
//           ]),
//         ),
//         pw.SizedBox(width: 10),
//         pw.Expanded(
//           child: _companyCol('TAX REGISTRATION', [
//             'GSTIN: 33AABCR6315Q1ZM',
//             'Status: Active',
//           ]),
//         ),
//       ],
//     ),
//   );
// }

// pw.Widget _companyCol(String title, List<String> lines) {
//   return pw.Column(
//     crossAxisAlignment: pw.CrossAxisAlignment.start,
//     children: [
//       pw.Text(
//         title,
//         style: pw.TextStyle(
//           fontSize: 8,
//           color: _cBlue,
//           fontWeight: pw.FontWeight.bold,
//           letterSpacing: 0.3,
//         ),
//       ),
//       pw.SizedBox(height: 3),
//       ...lines.map(
//         (l) => pw.Text(l, style: pw.TextStyle(fontSize: 8.5, color: _cText)),
//       ),
//     ],
//   );
// }

// // ─── Info box (client / site) ──────────────────────────────────────────────────

// pw.Widget _infoBox(String title, String content) {
//   return pw.Container(
//     padding: const pw.EdgeInsets.all(10),
//     decoration: pw.BoxDecoration(
//       border: pw.Border.all(color: _cBorder),
//       borderRadius: pw.BorderRadius.circular(6),
//     ),
//     child: pw.Column(
//       crossAxisAlignment: pw.CrossAxisAlignment.start,
//       children: [
//         pw.Text(
//           title,
//           style: pw.TextStyle(
//             fontSize: 8,
//             color: _cBlue,
//             fontWeight: pw.FontWeight.bold,
//             letterSpacing: 0.3,
//           ),
//         ),
//         pw.SizedBox(height: 4),
//         pw.Text(
//           content,
//           style: pw.TextStyle(fontSize: 9, color: _cTextSub, lineSpacing: 1.5),
//         ),
//       ],
//     ),
//   );
// }

// // ─── Text section (included / excluded / etc.) ─────────────────────────────────

// class _SectionData {
//   final String title, content;
//   final PdfColor titleColor, bgColor;
//   const _SectionData({
//     required this.title,
//     required this.content,
//     required this.titleColor,
//     required this.bgColor,
//   });
// }

// pw.Widget _textSection(_SectionData s) {
//   return pw.Container(
//     decoration: pw.BoxDecoration(
//       border: pw.Border.all(color: _cBorder),
//       borderRadius: pw.BorderRadius.circular(6),
//     ),
//     child: pw.Column(
//       crossAxisAlignment: pw.CrossAxisAlignment.start,
//       children: [
//         // Title bar
//         pw.Container(
//           width: double.infinity,
//           padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//           decoration: pw.BoxDecoration(
//             color: s.bgColor,
//             borderRadius: const pw.BorderRadius.only(
//               topLeft: pw.Radius.circular(6),
//               topRight: pw.Radius.circular(6),
//             ),
//           ),
//           child: pw.Text(
//             s.title,
//             style: pw.TextStyle(
//               fontSize: 9,
//               color: s.titleColor,
//               fontWeight: pw.FontWeight.bold,
//               letterSpacing: 0.3,
//             ),
//           ),
//         ),
//         // Content
//         pw.Container(
//           width: double.infinity,
//           padding: const pw.EdgeInsets.all(10),
//           child: pw.Text(
//             s.content,
//             style: pw.TextStyle(
//               fontSize: 8.5,
//               color: _cTextSub,
//               lineSpacing: 1.6,
//             ),
//           ),
//         ),
//       ],
//     ),
//   );
// }

// // ─── Section heading ───────────────────────────────────────────────────────────

// pw.Widget _sectionHeading(String title) {
//   return pw.Row(
//     children: [
//       pw.Container(width: 4, height: 14, color: _cBlue),
//       pw.SizedBox(width: 7),
//       pw.Text(
//         title,
//         style: pw.TextStyle(
//           fontSize: 11,
//           color: _cBlue,
//           fontWeight: pw.FontWeight.bold,
//           letterSpacing: 0.3,
//         ),
//       ),
//     ],
//   );
// }

// // ─── Furniture block ────────────────────────────────────────────────────────────

// List<pw.Widget> _furnitureBlock(int index, dynamic f) {
//   final name = f['furnitureName']?.toString() ?? 'Product';
//   final isNM = _isNonModular(f);
//   final total = _productTotal(f, isNM);
//   final typeLabel = f['typeOfNonModularWork']?.toString() ?? '';
//   final works = f['works'] as List<dynamic>? ?? [];
//   final dim = f['dimention'] as Map<String, dynamic>?;

//   String scope;
//   if (isNM) {
//     scope = f['engineeringDescription']?.toString() ?? '';
//   } else {
//     final s = f['scopeOfWork']?.toString() ?? '';
//     scope = s.isNotEmpty
//         ? s
//         : 'Comprehensive manufacturing and installation of $name as per the approved site measurements and material standards.';
//   }

//   final coreTotal = f['coreMaterialsTotal'] ?? 0;
//   final fittingsTotal = f['fittingsAndAccessoriesTotal'] ?? 0;
//   final gluesTotal = f['gluesTotal'] ?? 0;
//   final nbmsTotal = f['nonBrandMaterialsTotal'] ?? 0;

//   final result = <pw.Widget>[];

//   // Card container — top header strip
//   result.add(
//     pw.Container(
//       decoration: pw.BoxDecoration(
//         border: pw.Border.all(color: _cBorder),
//         borderRadius: pw.BorderRadius.circular(7),
//       ),
//       child: pw.Column(
//         crossAxisAlignment: pw.CrossAxisAlignment.start,
//         children: [
//           // ── Blue header strip ──
//           pw.Container(
//             padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
//             decoration: const pw.BoxDecoration(
//               color: _cBlueBg,
//               borderRadius: pw.BorderRadius.only(
//                 topLeft: pw.Radius.circular(7),
//                 topRight: pw.Radius.circular(7),
//               ),
//             ),
//             child: pw.Row(
//               children: [
//                 pw.Container(
//                   width: 22,
//                   height: 22,
//                   decoration: const pw.BoxDecoration(color: _cBlue),
//                   child: pw.Center(
//                     child: pw.Text(
//                       '$index',
//                       style: pw.TextStyle(
//                         fontSize: 10,
//                         color: _cWhite,
//                         fontWeight: pw.FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                 ),
//                 pw.SizedBox(width: 8),
//                 pw.Expanded(
//                   child: pw.Column(
//                     crossAxisAlignment: pw.CrossAxisAlignment.start,
//                     children: [
//                       pw.Text(
//                         name,
//                         style: pw.TextStyle(
//                           fontSize: 12,
//                           color: _cBlue,
//                           fontWeight: pw.FontWeight.bold,
//                         ),
//                       ),
//                       if (isNM && typeLabel.isNotEmpty)
//                         pw.Text(
//                           typeLabel.toUpperCase(),
//                           style: pw.TextStyle(
//                             fontSize: 7.5,
//                             color: _cBlue,
//                             fontWeight: pw.FontWeight.bold,
//                             letterSpacing: 0.4,
//                           ),
//                         ),
//                     ],
//                   ),
//                 ),
//                 pw.Text(
//                   _fmt(total),
//                   style: pw.TextStyle(
//                     fontSize: 13,
//                     color: _cGreen,
//                     fontWeight: pw.FontWeight.bold,
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // ── Body ──
//           pw.Padding(
//             padding: const pw.EdgeInsets.all(10),
//             child: pw.Column(
//               crossAxisAlignment: pw.CrossAxisAlignment.start,
//               children: [
//                 // Dimensions (modular only)
//                 if (dim != null && !isNM) ...[
//                   _dimRow(dim),
//                   pw.SizedBox(height: 8),
//                 ],

//                 // Scope
//                 if (scope.isNotEmpty) ...[
//                   pw.Text(
//                     'SCOPE OF WORK',
//                     style: pw.TextStyle(
//                       fontSize: 8,
//                       color: _cTextMuted,
//                       fontWeight: pw.FontWeight.bold,
//                       letterSpacing: 0.5,
//                     ),
//                   ),
//                   pw.SizedBox(height: 4),
//                   pw.Container(
//                     width: double.infinity,
//                     padding: const pw.EdgeInsets.all(8),
//                     decoration: pw.BoxDecoration(
//                       color: _cBg,
//                       border: pw.Border.all(color: _cBorder),
//                       borderRadius: pw.BorderRadius.circular(5),
//                     ),
//                     child: pw.Text(
//                       scope,
//                       style: pw.TextStyle(
//                         fontSize: 8.5,
//                         color: _cTextSub,
//                         lineSpacing: 1.5,
//                       ),
//                     ),
//                   ),
//                   pw.SizedBox(height: 8),
//                 ],

//                 // Non-modular works table
//                 if (isNM && works.isNotEmpty) ...[
//                   pw.Text(
//                     'EXECUTION BREAKDOWN',
//                     style: pw.TextStyle(
//                       fontSize: 8,
//                       color: _cTextMuted,
//                       fontWeight: pw.FontWeight.bold,
//                       letterSpacing: 0.5,
//                     ),
//                   ),
//                   pw.SizedBox(height: 4),
//                   _worksTable(works),
//                 ],

//                 // Modular cost breakup
//                 if (!isNM) ...[
//                   pw.Text(
//                     'COST BREAK-UP',
//                     style: pw.TextStyle(
//                       fontSize: 8,
//                       color: _cTextMuted,
//                       fontWeight: pw.FontWeight.bold,
//                       letterSpacing: 0.5,
//                     ),
//                   ),
//                   pw.SizedBox(height: 4),
//                   _costBreakupTable(
//                     coreTotal,
//                     fittingsTotal,
//                     gluesTotal,
//                     nbmsTotal,
//                   ),
//                 ],
//               ],
//             ),
//           ),
//         ],
//       ),
//     ),
//   );

//   return result;
// }

// // ─── Dim row ────────────────────────────────────────────────────────────────────

// pw.Widget _dimRow(Map<String, dynamic> dim) {
//   return pw.Container(
//     padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 7),
//     decoration: pw.BoxDecoration(
//       color: _cBg,
//       border: pw.Border.all(color: _cBorder),
//       borderRadius: pw.BorderRadius.circular(5),
//     ),
//     child: pw.Row(
//       children: [
//         pw.Text(
//           'Dimensions',
//           style: pw.TextStyle(
//             fontSize: 8,
//             color: _cTextMuted,
//             fontWeight: pw.FontWeight.bold,
//           ),
//         ),
//         pw.SizedBox(width: 10),
//         _dimCell('Length', '${dim['width'] ?? 0} ft'),
//         pw.Padding(
//           padding: const pw.EdgeInsets.symmetric(horizontal: 6),
//           child: pw.Text(
//             ' x ',
//             style: pw.TextStyle(fontSize: 10, color: _cTextMuted),
//           ),
//         ),
//         _dimCell('Height', '${dim['height'] ?? 0} ft'),
//         pw.Padding(
//           padding: const pw.EdgeInsets.symmetric(horizontal: 6),
//           child: pw.Text(
//             ' x ',
//             style: pw.TextStyle(fontSize: 10, color: _cTextMuted),
//           ),
//         ),
//         _dimCell('Depth', '${dim['depth'] ?? 0} ft'),
//       ],
//     ),
//   );
// }

// pw.Widget _dimCell(String label, String val) {
//   return pw.Column(
//     crossAxisAlignment: pw.CrossAxisAlignment.center,
//     children: [
//       pw.Text(label, style: pw.TextStyle(fontSize: 7, color: _cTextMuted)),
//       pw.Text(
//         val,
//         style: pw.TextStyle(
//           fontSize: 11,
//           color: _cText,
//           fontWeight: pw.FontWeight.bold,
//         ),
//       ),
//     ],
//   );
// }

// // ─── Works table ────────────────────────────────────────────────────────────────

// pw.Widget _worksTable(List<dynamic> items) {
//   return pw.Table(
//     border: pw.TableBorder.all(color: _cBorder, width: 0.5),
//     columnWidths: const {
//       0: pw.FlexColumnWidth(3),
//       1: pw.FixedColumnWidth(55),
//       2: pw.FixedColumnWidth(70),
//     },
//     children: [
//       pw.TableRow(
//         decoration: const pw.BoxDecoration(color: _cBlueBg),
//         children: [_th('DESCRIPTION'), _th('SQ.FT'), _th('AMOUNT')],
//       ),
//       ...items.map(
//         (item) => pw.TableRow(
//           children: [
//             _td(item['workName']?.toString() ?? '--'),
//             _td(item['totalSqft']?.toString() ?? '--'),
//             _tdGreen(_fmt(item['totalAmount'] ?? item['total'] ?? 0)),
//           ],
//         ),
//       ),
//     ],
//   );
// }

// // ─── Cost breakup table ─────────────────────────────────────────────────────────

// pw.Widget _costBreakupTable(
//   dynamic core,
//   dynamic fittings,
//   dynamic glues,
//   dynamic nbms,
// ) {
//   final rows = [
//     ['Core Materials (Plywood & Laminates)', core],
//     ['Fittings & Accessories', fittings],
//     ['Adhesives & Glues', glues],
//     ['Non-Branded Materials', nbms],
//   ];
//   return pw.Table(
//     border: pw.TableBorder.all(color: _cBorder, width: 0.5),
//     columnWidths: const {0: pw.FlexColumnWidth(3), 1: pw.FixedColumnWidth(80)},
//     children: rows.map((r) {
//       final val = double.tryParse((r[1] ?? 0).toString()) ?? 0;
//       return pw.TableRow(children: [_td(r[0].toString()), _tdBold(_fmt(val))]);
//     }).toList(),
//   );
// }

// // ─── Common materials table ─────────────────────────────────────────────────────

// pw.Widget _commonMatsTable(List<dynamic> items) {
//   return pw.Table(
//     border: pw.TableBorder.all(color: _cBorder, width: 0.5),
//     columnWidths: const {
//       0: pw.FlexColumnWidth(2),
//       1: pw.FlexColumnWidth(2),
//       2: pw.FixedColumnWidth(45),
//       3: pw.FixedColumnWidth(70),
//     },
//     children: [
//       pw.TableRow(
//         decoration: const pw.BoxDecoration(color: _cBlueBg),
//         children: [_th('ITEM'), _th('DESCRIPTION'), _th('QTY'), _th('TOTAL')],
//       ),
//       ...items.map(
//         (item) => pw.TableRow(
//           children: [
//             _td(item['itemName']?.toString() ?? '--'),
//             _td(item['description']?.toString() ?? '--'),
//             _td(item['quantity']?.toString() ?? '--'),
//             _tdGreen(_fmt(item['rowTotal'] ?? item['total'] ?? 0)),
//           ],
//         ),
//       ),
//     ],
//   );
// }

// // ─── Grand total ────────────────────────────────────────────────────────────────

// pw.Widget _grandTotal(dynamic total) {
//   return pw.Container(
//     padding: const pw.EdgeInsets.symmetric(horizontal: 18, vertical: 16),
//     decoration: pw.BoxDecoration(
//       color: _cGreenBg,
//       border: pw.Border.all(color: _cGreen),
//       borderRadius: pw.BorderRadius.circular(8),
//     ),
//     child: pw.Row(
//       children: [
//         pw.Expanded(
//           child: pw.Column(
//             crossAxisAlignment: pw.CrossAxisAlignment.start,
//             children: [
//               pw.Text(
//                 'GRAND TOTAL',
//                 style: pw.TextStyle(
//                   fontSize: 11,
//                   color: _cTextSub,
//                   fontWeight: pw.FontWeight.bold,
//                   letterSpacing: 0.5,
//                 ),
//               ),
//               pw.Text(
//                 'Inclusive of all works',
//                 style: pw.TextStyle(fontSize: 9, color: _cTextMuted),
//               ),
//             ],
//           ),
//         ),
//         pw.Text(
//           _fmt(total),
//           style: pw.TextStyle(
//             fontSize: 22,
//             color: _cGreen,
//             fontWeight: pw.FontWeight.bold,
//           ),
//         ),
//       ],
//     ),
//   );
// }

// // ─── Footer ────────────────────────────────────────────────────────────────────

// pw.Widget _footer(pw.Context ctx) {
//   return pw.Container(
//     padding: const pw.EdgeInsets.only(top: 4),
//     decoration: const pw.BoxDecoration(
//       border: pw.Border(top: pw.BorderSide(color: _cBorder, width: 0.5)),
//     ),
//     child: pw.Row(
//       mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//       children: [
//         pw.Text(
//           'Vertical Living – Confidential Quotation',
//           style: pw.TextStyle(fontSize: 7.5, color: _cTextMuted),
//         ),
//         pw.Text(
//           'Page ${ctx.pageNumber} of ${ctx.pagesCount}',
//           style: pw.TextStyle(fontSize: 7.5, color: _cTextMuted),
//         ),
//       ],
//     ),
//   );
// }

// // ══════════════════════════════════════════════════════════════════════════════
// // TYPE 1 / 2 / 3
// // ══════════════════════════════════════════════════════════════════════════════

// void _addType123Pages(
//   pw.Document doc,
//   Map<String, dynamic> q,
//   String quoteName,
//   String quoteNo,
//   String templateType,
// ) {
//   final furnitures = q['furnitures'] as List<dynamic>? ?? [];
//   final commonMats = q['commonMaterials'] as List<dynamic>? ?? [];
//   final grandTotal = q['grandTotal'] ?? q['totalCost'] ?? 0;

//   final showAmounts = templateType != 'type3';
//   final showRate = templateType == 'type1';
//   final showStats = templateType == 'type1';
//   final hideCommon = templateType == 'type2';

//   final createdAt = q['createdAt']?.toString();
//   String dateStr = '--';
//   try {
//     if (createdAt != null) {
//       dateStr = DateFormat(
//         'd MMM yyyy',
//       ).format(DateTime.parse(createdAt).toLocal());
//     }
//   } catch (_) {}

//   doc.addPage(
//     pw.MultiPage(
//       pageFormat: PdfPageFormat.a4,
//       margin: const pw.EdgeInsets.fromLTRB(28, 28, 28, 36),
//       header: (ctx) => _123Header(quoteName, quoteNo),
//       footer: (ctx) => _footer(ctx),
//       build: (ctx) {
//         final widgets = <pw.Widget>[];
//         widgets.add(pw.SizedBox(height: 10));

//         // Meta row
//         widgets.add(_123Meta(q, dateStr));
//         widgets.add(pw.SizedBox(height: 14));

//         // Products
//         for (int i = 0; i < furnitures.length; i++) {
//           widgets.addAll(
//             _123Product(
//               index: i + 1,
//               product: furnitures[i],
//               showAmounts: showAmounts,
//               showRate: showRate,
//               showStats: showStats,
//             ),
//           );
//           widgets.add(pw.SizedBox(height: 12));
//         }

//         // Common materials
//         if (!hideCommon && commonMats.isNotEmpty) {
//           widgets.add(_123CommonSection(commonMats, showAmounts: showAmounts));
//           widgets.add(pw.SizedBox(height: 12));
//         }

//         // Grand total
//         widgets.add(_grandTotal(grandTotal));
//         widgets.add(pw.SizedBox(height: 14));
//         widgets.add(
//           pw.Center(
//             child: pw.Text(
//               '© ${DateTime.now().year} Vertical Living – Official Quotation',
//               style: pw.TextStyle(
//                 fontSize: 8,
//                 color: _cTextMuted,
//                 fontStyle: pw.FontStyle.italic,
//               ),
//             ),
//           ),
//         );
//         return widgets;
//       },
//     ),
//   );
// }

// pw.Widget _123Header(String quoteName, String quoteNo) {
//   return pw.Container(
//     padding: const pw.EdgeInsets.only(bottom: 6),
//     decoration: const pw.BoxDecoration(
//       border: pw.Border(bottom: pw.BorderSide(color: _cBorder, width: 0.5)),
//     ),
//     child: pw.Row(
//       mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//       children: [
//         pw.Column(
//           crossAxisAlignment: pw.CrossAxisAlignment.start,
//           children: [
//             pw.Text(
//               'VERTICAL LIVING',
//               style: pw.TextStyle(
//                 fontSize: 15,
//                 color: _cBlue,
//                 fontWeight: pw.FontWeight.bold,
//                 letterSpacing: 1,
//               ),
//             ),
//             pw.Text(
//               'PREMIUM INTERIOR DESIGN & MODULAR EXECUTION',
//               style: pw.TextStyle(fontSize: 7, color: _cTextSub),
//             ),
//           ],
//         ),
//         pw.Text(
//           quoteName,
//           style: pw.TextStyle(
//             fontSize: 10,
//             color: _cText,
//             fontWeight: pw.FontWeight.bold,
//           ),
//         ),
//       ],
//     ),
//   );
// }

// pw.Widget _123Meta(Map<String, dynamic> q, String dateStr) {
//   final quoteNo = q['quoteNo']?.toString() ?? '--';
//   final version = ((q['__v'] ?? 0) as int) + 1;
//   final client = q['clientDetails']?.toString() ?? '--';
//   return pw.Container(
//     padding: const pw.EdgeInsets.all(10),
//     decoration: pw.BoxDecoration(
//       color: _cBlueBg,
//       border: pw.Border.all(color: _cBorder),
//       borderRadius: pw.BorderRadius.circular(6),
//     ),
//     child: pw.Row(
//       children: [
//         _metaChip('QUOTE NO', quoteNo),
//         pw.SizedBox(width: 18),
//         _metaChip('DATE', dateStr),
//         pw.SizedBox(width: 18),
//         _metaChip('REVISION', 'R$version'),
//         pw.SizedBox(width: 18),
//         _metaChip('CLIENT', client),
//       ],
//     ),
//   );
// }

// pw.Widget _metaChip(String label, String value) {
//   return pw.Column(
//     crossAxisAlignment: pw.CrossAxisAlignment.start,
//     children: [
//       pw.Text(label, style: pw.TextStyle(fontSize: 7, color: _cTextMuted)),
//       pw.Text(
//         value,
//         style: pw.TextStyle(
//           fontSize: 9.5,
//           color: _cText,
//           fontWeight: pw.FontWeight.bold,
//         ),
//       ),
//     ],
//   );
// }

// List<pw.Widget> _123Product({
//   required int index,
//   required dynamic product,
//   required bool showAmounts,
//   required bool showRate,
//   required bool showStats,
// }) {
//   final name = product['furnitureName']?.toString() ?? 'Product';
//   final isNM = _isNonModular(product);
//   final total = _productTotal(product, isNM);
//   final typeLabel = product['typeOfNonModularWork']?.toString() ?? '';
//   final works = product['works'] as List<dynamic>? ?? [];
//   final coreMats = product['coreMaterials'] as List<dynamic>? ?? [];
//   final fittings = product['fittingsAndAccessories'] as List<dynamic>? ?? [];
//   final glues = product['glues'] as List<dynamic>? ?? [];
//   final nonBranded = product['nonBrandMaterials'] as List<dynamic>? ?? [];
//   final plywoodBrand = product['plywoodBrand']?.toString() ?? '';
//   final innerLam = product['innerLaminateBrand']?.toString() ?? '';
//   final outerLam = product['outerLaminateBrand']?.toString() ?? '';

//   final result = <pw.Widget>[];

//   result.add(
//     pw.Container(
//       decoration: pw.BoxDecoration(
//         border: pw.Border.all(color: _cBorder),
//         borderRadius: pw.BorderRadius.circular(7),
//       ),
//       child: pw.Column(
//         crossAxisAlignment: pw.CrossAxisAlignment.start,
//         children: [
//           // Header
//           pw.Container(
//             padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
//             decoration: const pw.BoxDecoration(
//               color: _cBlueBg,
//               borderRadius: pw.BorderRadius.only(
//                 topLeft: pw.Radius.circular(7),
//                 topRight: pw.Radius.circular(7),
//               ),
//             ),
//             child: pw.Row(
//               children: [
//                 pw.Container(
//                   width: 22,
//                   height: 22,
//                   decoration: const pw.BoxDecoration(color: _cBlue),
//                   child: pw.Center(
//                     child: pw.Text(
//                       '$index',
//                       style: pw.TextStyle(
//                         fontSize: 10,
//                         color: _cWhite,
//                         fontWeight: pw.FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                 ),
//                 pw.SizedBox(width: 8),
//                 pw.Expanded(
//                   child: pw.Column(
//                     crossAxisAlignment: pw.CrossAxisAlignment.start,
//                     children: [
//                       pw.Text(
//                         name,
//                         style: pw.TextStyle(
//                           fontSize: 12,
//                           color: _cText,
//                           fontWeight: pw.FontWeight.bold,
//                         ),
//                       ),
//                       if (isNM && typeLabel.isNotEmpty)
//                         pw.Text(
//                           typeLabel.toUpperCase(),
//                           style: pw.TextStyle(
//                             fontSize: 7.5,
//                             color: _cBlue,
//                             fontWeight: pw.FontWeight.bold,
//                           ),
//                         ),
//                     ],
//                   ),
//                 ),
//                 if (showAmounts && total > 0)
//                   pw.Text(
//                     _fmt(total),
//                     style: pw.TextStyle(
//                       fontSize: 12,
//                       color: _cGreen,
//                       fontWeight: pw.FontWeight.bold,
//                     ),
//                   ),
//               ],
//             ),
//           ),

//           // Body
//           pw.Padding(
//             padding: const pw.EdgeInsets.all(10),
//             child: pw.Column(
//               crossAxisAlignment: pw.CrossAxisAlignment.start,
//               children: [
//                 // Brand specs
//                 if (!isNM &&
//                     (plywoodBrand.isNotEmpty ||
//                         innerLam.isNotEmpty ||
//                         outerLam.isNotEmpty)) ...[
//                   _brandChips(plywoodBrand, innerLam, outerLam, fittings),
//                   pw.SizedBox(height: 8),
//                 ],

//                 if (isNM) ...[
//                   _subLabel('EXECUTION BREAKDOWN'),
//                   pw.SizedBox(height: 4),
//                   _123WorksTable(
//                     works,
//                     showRate: showRate,
//                     showArea: showAmounts,
//                     showAmount: showAmounts,
//                   ),
//                 ] else ...[
//                   // Core materials
//                   _subLabelWithTotal(
//                     'CORE MATERIALS',
//                     showAmounts ? product['coreMaterialsTotal'] : null,
//                   ),
//                   pw.SizedBox(height: 4),
//                   _123CoreTable(
//                     coreMats,
//                     showAmounts: showAmounts,
//                     showStats: showStats,
//                   ),
//                   pw.SizedBox(height: 8),

//                   // Fittings
//                   _subLabelWithTotal(
//                     'FITTINGS & ACCESSORIES',
//                     showAmounts ? product['fittingsAndAccessoriesTotal'] : null,
//                   ),
//                   pw.SizedBox(height: 4),
//                   _123SimpleTable(fittings, showAmounts: showAmounts),
//                   pw.SizedBox(height: 8),

//                   // Glues
//                   _subLabelWithTotal(
//                     'ADHESIVES & GLUES',
//                     showAmounts ? product['gluesTotal'] : null,
//                   ),
//                   pw.SizedBox(height: 4),
//                   _123SimpleTable(glues, showAmounts: showAmounts),
//                   pw.SizedBox(height: 8),

//                   // Non-branded
//                   _subLabelWithTotal(
//                     'NON-BRANDED MATERIALS',
//                     showAmounts ? product['nonBrandMaterialsTotal'] : null,
//                   ),
//                   pw.SizedBox(height: 4),
//                   _123SimpleTable(nonBranded, showAmounts: showAmounts),
//                 ],
//               ],
//             ),
//           ),
//         ],
//       ),
//     ),
//   );

//   return result;
// }

// pw.Widget _subLabel(String text) {
//   return pw.Text(
//     text,
//     style: pw.TextStyle(
//       fontSize: 8,
//       color: _cTextMuted,
//       fontWeight: pw.FontWeight.bold,
//       letterSpacing: 0.5,
//     ),
//   );
// }

// pw.Widget _subLabelWithTotal(String text, dynamic total) {
//   final val = total != null ? (double.tryParse(total.toString()) ?? 0.0) : 0.0;
//   return pw.Row(
//     children: [
//       pw.Container(width: 3, height: 12, color: _cBlue),
//       pw.SizedBox(width: 5),
//       pw.Text(
//         text,
//         style: pw.TextStyle(
//           fontSize: 9,
//           color: _cText,
//           fontWeight: pw.FontWeight.bold,
//         ),
//       ),
//       if (total != null && val > 0) ...[
//         pw.SizedBox(width: 5),
//         pw.Text(
//           '(${_fmt(val)})',
//           style: pw.TextStyle(
//             fontSize: 9,
//             color: _cGreen,
//             fontWeight: pw.FontWeight.bold,
//           ),
//         ),
//       ],
//     ],
//   );
// }

// pw.Widget _brandChips(
//   String plywood,
//   String inner,
//   String outer,
//   List<dynamic> fittings,
// ) {
//   final specs = <String>[];
//   if (plywood.isNotEmpty) specs.add('Plywood: $plywood');
//   if (inner.isNotEmpty) specs.add('Inner Lam: $inner');
//   if (outer.isNotEmpty) specs.add('Outer Lam: $outer');
//   final fb = fittings
//       .map((f) => f['brandName']?.toString() ?? '')
//       .where((b) => b.isNotEmpty)
//       .join(', ');
//   if (fb.isNotEmpty) specs.add('Fittings: $fb');
//   if (specs.isEmpty) return pw.SizedBox.shrink();

//   return pw.Container(
//     padding: const pw.EdgeInsets.all(8),
//     decoration: pw.BoxDecoration(
//       color: _cBlueBg,
//       border: pw.Border.all(color: _cBorder),
//       borderRadius: pw.BorderRadius.circular(5),
//     ),
//     child: pw.Column(
//       crossAxisAlignment: pw.CrossAxisAlignment.start,
//       children: [
//         pw.Text(
//           'BRAND SPECIFICATIONS',
//           style: pw.TextStyle(
//             fontSize: 8,
//             color: _cBlue,
//             fontWeight: pw.FontWeight.bold,
//             letterSpacing: 0.4,
//           ),
//         ),
//         pw.SizedBox(height: 4),
//         pw.Text(
//           specs.join('   |   '),
//           style: pw.TextStyle(fontSize: 8.5, color: _cTextSub),
//         ),
//       ],
//     ),
//   );
// }

// pw.Widget _123WorksTable(
//   List<dynamic> items, {
//   required bool showRate,
//   required bool showArea,
//   required bool showAmount,
// }) {
//   if (items.isEmpty) return _emptyCell();
//   final headers = <String>['DESCRIPTION'];
//   if (showArea) headers.add('SQ.FT');
//   if (showRate) headers.add('RATE');
//   if (showAmount) headers.add('AMOUNT');

//   final colWidths = <int, pw.TableColumnWidth>{0: const pw.FlexColumnWidth(3)};
//   int idx = 1;
//   if (showArea) colWidths[idx++] = const pw.FixedColumnWidth(55);
//   if (showRate) colWidths[idx++] = const pw.FixedColumnWidth(65);
//   if (showAmount) colWidths[idx] = const pw.FixedColumnWidth(70);

//   return pw.Table(
//     border: pw.TableBorder.all(color: _cBorder, width: 0.5),
//     columnWidths: colWidths,
//     children: [
//       pw.TableRow(
//         decoration: const pw.BoxDecoration(color: _cBlueBg),
//         children: headers.map(_th).toList(),
//       ),
//       ...items.map((item) {
//         final cells = <pw.Widget>[_td(item['workName']?.toString() ?? '--')];
//         if (showArea) cells.add(_td(item['totalSqft']?.toString() ?? '--'));
//         if (showRate)
//           cells.add(_td(item['rate'] != null ? 'Rs.${item['rate']}' : '--'));
//         if (showAmount)
//           cells.add(_tdGreen(_fmt(item['totalAmount'] ?? item['total'] ?? 0)));
//         return pw.TableRow(children: cells);
//       }),
//     ],
//   );
// }

// pw.Widget _123CoreTable(
//   List<dynamic> items, {
//   required bool showAmounts,
//   required bool showStats,
// }) {
//   if (items.isEmpty) return _emptyCell();
//   final headers = ['ITEM'];
//   if (showStats) {
//     headers.addAll([
//       'PLY QTY',
//       'PLY THK',
//       'IN QTY',
//       'IN THK',
//       'OUT QTY',
//       'OUT THK',
//     ]);
//   }
//   if (showAmounts) headers.add('TOTAL');

//   final colWidths = <int, pw.TableColumnWidth>{0: const pw.FlexColumnWidth(2)};
//   for (int i = 1; i < headers.length; i++) {
//     colWidths[i] = const pw.FixedColumnWidth(48);
//   }

//   return pw.Table(
//     border: pw.TableBorder.all(color: _cBorder, width: 0.5),
//     columnWidths: colWidths,
//     children: [
//       pw.TableRow(
//         decoration: const pw.BoxDecoration(color: _cBlueBg),
//         children: headers.map(_th).toList(),
//       ),
//       ...items.map((item) {
//         final cells = <pw.Widget>[_td(item['itemName']?.toString() ?? '--')];
//         if (showStats) {
//           for (final key in [
//             'plywoodQty',
//             'plywoodThickness',
//             'innerLaminateQty',
//             'innerLaminateThickness',
//             'outerLaminateQty',
//             'outerLaminateThickness',
//           ]) {
//             cells.add(_td(item[key]?.toString() ?? '0'));
//           }
//         }
//         if (showAmounts) {
//           cells.add(_tdGreen(_fmt(item['rowTotal'] ?? item['total'] ?? 0)));
//         }
//         return pw.TableRow(children: cells);
//       }),
//     ],
//   );
// }

// pw.Widget _123SimpleTable(List<dynamic> items, {required bool showAmounts}) {
//   if (items.isEmpty) return _emptyCell();
//   final headers = ['ITEM', 'DESC', 'QTY'];
//   if (showAmounts) headers.add('TOTAL');

//   final colWidths = <int, pw.TableColumnWidth>{
//     0: const pw.FlexColumnWidth(2),
//     1: const pw.FlexColumnWidth(2),
//     2: const pw.FixedColumnWidth(45),
//   };
//   if (showAmounts) colWidths[3] = const pw.FixedColumnWidth(70);

//   return pw.Table(
//     border: pw.TableBorder.all(color: _cBorder, width: 0.5),
//     columnWidths: colWidths,
//     children: [
//       pw.TableRow(
//         decoration: const pw.BoxDecoration(color: _cBlueBg),
//         children: headers.map(_th).toList(),
//       ),
//       ...items.map((item) {
//         final cells = <pw.Widget>[
//           _td(item['itemName']?.toString() ?? '--'),
//           _td(item['description']?.toString() ?? '--'),
//           _td(item['quantity']?.toString() ?? '--'),
//         ];
//         if (showAmounts) {
//           cells.add(_tdGreen(_fmt(item['rowTotal'] ?? item['total'] ?? 0)));
//         }
//         return pw.TableRow(children: cells);
//       }),
//     ],
//   );
// }

// pw.Widget _123CommonSection(List<dynamic> items, {required bool showAmounts}) {
//   final total = items.fold<double>(
//     0,
//     (s, i) => s + (double.tryParse((i['rowTotal'] ?? 0).toString()) ?? 0),
//   );
//   return pw.Column(
//     crossAxisAlignment: pw.CrossAxisAlignment.start,
//     children: [
//       pw.Row(
//         children: [
//           pw.Container(width: 3, height: 13, color: _cOrange),
//           pw.SizedBox(width: 6),
//           pw.Text(
//             'Common Site Materials',
//             style: pw.TextStyle(
//               fontSize: 11,
//               color: _cText,
//               fontWeight: pw.FontWeight.bold,
//             ),
//           ),
//           if (showAmounts) ...[
//             pw.SizedBox(width: 6),
//             pw.Text(
//               '(${_fmt(total)})',
//               style: pw.TextStyle(
//                 fontSize: 10,
//                 color: _cGreen,
//                 fontWeight: pw.FontWeight.bold,
//               ),
//             ),
//           ],
//         ],
//       ),
//       pw.SizedBox(height: 6),
//       _123SimpleTable(items, showAmounts: showAmounts),
//     ],
//   );
// }

// // ─── Shared table cell helpers ─────────────────────────────────────────────────

// pw.Widget _th(String text) => pw.Padding(
//   padding: const pw.EdgeInsets.symmetric(horizontal: 7, vertical: 5),
//   child: pw.Text(
//     text,
//     style: pw.TextStyle(
//       fontSize: 8,
//       color: _cBlue,
//       fontWeight: pw.FontWeight.bold,
//       letterSpacing: 0.2,
//     ),
//   ),
// );

// pw.Widget _td(String text) => pw.Padding(
//   padding: const pw.EdgeInsets.symmetric(horizontal: 7, vertical: 6),
//   child: pw.Text(text, style: pw.TextStyle(fontSize: 9, color: _cText)),
// );

// pw.Widget _tdGreen(String text) => pw.Padding(
//   padding: const pw.EdgeInsets.symmetric(horizontal: 7, vertical: 6),
//   child: pw.Text(
//     text,
//     style: pw.TextStyle(
//       fontSize: 9,
//       color: _cGreen,
//       fontWeight: pw.FontWeight.bold,
//     ),
//   ),
// );

// pw.Widget _tdBold(String text) => pw.Padding(
//   padding: const pw.EdgeInsets.symmetric(horizontal: 7, vertical: 6),
//   child: pw.Text(
//     text,
//     style: pw.TextStyle(
//       fontSize: 9,
//       color: _cText,
//       fontWeight: pw.FontWeight.bold,
//     ),
//   ),
// );

// pw.Widget _emptyCell() => pw.Container(
//   padding: const pw.EdgeInsets.symmetric(vertical: 8),
//   child: pw.Text('—', style: pw.TextStyle(fontSize: 10, color: _cTextMuted)),
// );

// // ─── Utility ────────────────────────────────────────────────────────────────────

// String _fmt(dynamic val) {
//   if (val == null) return 'Rs.0';
//   final n = double.tryParse(val.toString()) ?? 0;
//   return NumberFormat.currency(
//     locale: 'en_IN',
//     symbol: 'Rs.',
//     decimalDigits: 0,
//   ).format(n);
// }

// bool _isNonModular(dynamic product) {
//   final raw =
//       product['typeOfWork']?.toString().toLowerCase().replaceAll('-', '') ??
//       'modular';
//   return raw == 'nonmodular';
// }

// double _productTotal(dynamic product, bool isNM) {
//   final stored =
//       double.tryParse((product['furnitureTotal'] ?? 0).toString()) ?? 0;
//   if (stored > 0) return stored;
//   if (!isNM) return stored;
//   final works = product['works'] as List<dynamic>? ?? [];
//   return works.fold<double>(
//     0,
//     (s, w) => s + (double.tryParse((w['totalAmount'] ?? 0).toString()) ?? 0),
//   );
// }

// String _buildBrandText(List<dynamic> furnitures, Map<String, dynamic> q) {
//   final plywood = furnitures
//       .map((f) => f['plywoodBrand']?.toString() ?? '')
//       .where((b) => b.isNotEmpty)
//       .toSet();
//   final inner = furnitures
//       .map((f) => f['innerLaminateBrand']?.toString() ?? '')
//       .where((b) => b.isNotEmpty)
//       .toSet();
//   final outer = furnitures
//       .map((f) => f['outerLaminateBrand']?.toString() ?? '')
//       .where((b) => b.isNotEmpty)
//       .toSet();
//   final fittings = furnitures
//       .expand((f) => (f['fittingsAndAccessories'] as List? ?? []))
//       .map((i) => i['brandName']?.toString() ?? '')
//       .where((b) => b.isNotEmpty)
//       .toSet();
//   final common = (q['commonMaterials'] as List? ?? [])
//       .map((i) => i['brandName']?.toString() ?? '')
//       .where((b) => b.isNotEmpty)
//       .toSet();

//   final rows = <String>[];
//   if (plywood.isNotEmpty) rows.add('Plywood: ${plywood.join(", ")}');
//   if (inner.isNotEmpty) rows.add('Inner Laminate: ${inner.join(", ")}');
//   if (outer.isNotEmpty) rows.add('Outer Laminate: ${outer.join(", ")}');
//   if (fittings.isNotEmpty) rows.add('Fittings: ${fittings.join(", ")}');
//   if (common.isNotEmpty) rows.add('Common Materials: ${common.join(", ")}');
//   return rows.join('\n');
// }
// ignore_for_file: avoid_print
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'dart:typed_data';

// ─── Colors ────────────────────────────────────────────────────────────────────
const _cBlue = PdfColor.fromInt(0xFF2563EB);
const _cBlueBg = PdfColor.fromInt(0xFFEFF6FF);
const _cGreen = PdfColor.fromInt(0xFF22C55E);
const _cGreenBg = PdfColor.fromInt(0xFFDCFCE7);
const _cRed = PdfColor.fromInt(0xFFEF4444);
const _cRedBg = PdfColor.fromInt(0xFFFEE2E2);
const _cOrange = PdfColor.fromInt(0xFFF97316);
const _cOrangeBg = PdfColor.fromInt(0xFFFFF7ED);
const _cBorder = PdfColor.fromInt(0xFFE2E8F0);
const _cBg = PdfColor.fromInt(0xFFF8FAFC);
const _cText = PdfColor.fromInt(0xFF0F172A);
const _cTextSub = PdfColor.fromInt(0xFF475569);
const _cTextMuted = PdfColor.fromInt(0xFF94A3B8);
const _cWhite = PdfColors.white;

// ─── Default texts ─────────────────────────────────────────────────────────────
const _dIncluded = '''• Modular Furniture (As per Approved Design)
  Supply and installation of modular furniture strictly as per the final approved designs, layouts, dimensions, and specifications.

• Materials & Hardware (As Specified in the Quote)
  Quality raw materials including boards/plywood, laminates/finishes, and premium hardware as mentioned in this quotation by brand, model, thickness, and finish.

• Factory Finish & Edge Banding (2mm Standard Finish)
  Professional factory finish with 2mm edge banding as part of the standard manufacturing process for the selected materials and finishes.''';

const _dExcluded =
    '''• Electrical, Plumbing, Painting & Civil Works (Unless Specifically Quoted)
  Electrical works, plumbing works, painting, wall cutting/chasing, patchwork, plastering, and any other civil modifications are not included unless they are specifically mentioned in this quotation.

• Appliances, Lights & Loose Accessories
  Appliances, lights, fixtures, decorative fittings, and loose accessories are not included unless explicitly specified in the quotation.

• Debris Removal, Permissions & Third-Party Charges
  Debris removal, waste disposal, building permissions, society or association charges, parking or loading fees, lift usage charges, and any third-party coordination or approvals are not included unless clearly mentioned in this quotation.''';

const _dFree = '''Complimentary (Applicable for projects above Rs.5,00,000):
  - Electrical labour for open-wall wiring only
  - Excludes wall cutting/chasing, plastering, patchwork, painting
  - Excludes all electrical materials and accessories
  - Subject to Complimentary Terms mentioned in Disclaimer''';

const _dTerms = '''Vertical Living - PAYMENT TERMS
MILESTONE | AMOUNT | WORK INCLUDED
* Booking Advance: INR 10,000 (fixed) - Site visit, discussion, proposal
* Design Approval: INR 15,000 (fixed) - 2D/3D design, site measurement, BOQ
* Procurement: 80% of total - Material purchase, fabrication initiation
* Execution: 10% of total - Installation, finishing, electrical/plumbing
* Handover: 10% of total - Snag closure, cleaning, final handover

PAYMENT TERMS AND CONDITIONS
• Delayed Payments: Interest of 2% per month applies after 5 working days.
• GST: Added as applicable by law.
• Forfeiture Clause: If next milestone is not paid within 7 days, previous fixed payments (INR 25,000) are forfeited.
• Legal Validity: Acceptance via digital/physical signature or email is enforceable under the IT Act, 2000.''';

const _dDisclaimer = '''DISCLAIMER, PRELIMINARY ESTIMATE & CHANGE CONTROL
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

// ─── Public entry ──────────────────────────────────────────────────────────────
Future<void> generateAndShowQuotePdf({
  required BuildContext context,
  required Map<String, dynamic> quoteData,
  required String templateType,
  required String quoteName,
  required String quoteNo,
}) async {
  final bytes = await _buildPdf(
    quoteData: quoteData,
    templateType: templateType,
    quoteName: quoteName,
    quoteNo: quoteNo,
  );

  final fileName = 'Quote_${quoteNo}_$templateType.pdf';

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(
          title: Text(fileName, overflow: TextOverflow.ellipsis),
          actions: [
            IconButton(
              tooltip: 'Share',
              icon: const Icon(Icons.share_outlined),
              onPressed: () => Printing.sharePdf(
                bytes: Uint8List.fromList(bytes),
                filename: fileName,
              ),
            ),
            IconButton(
              tooltip: 'Print',
              icon: const Icon(Icons.print_outlined),
              onPressed: () => Printing.layoutPdf(
                onLayout: (_) async => Uint8List.fromList(bytes),
                name: fileName,
              ),
            ),
          ],
        ),
        // ── Plain preview only — no built-in bottom action bar ──
        body: PdfPreview(
          build: (format) => Uint8List.fromList(bytes),
          useActions: false,
          canChangePageFormat: false,
          canChangeOrientation: false,
          canDebug: false,
          pdfFileName: fileName,
        ),
      ),
    ),
  );
}

Future<List<int>> _buildPdf({
  required Map<String, dynamic> quoteData,
  required String templateType,
  required String quoteName,
  required String quoteNo,
}) async {
  final doc = pw.Document(title: quoteName, author: 'Vertical Living');

  if (templateType == 'type4') {
    _addType4Pages(doc, quoteData, quoteNo);
  } else {
    _addType123Pages(doc, quoteData, quoteName, quoteNo, templateType);
  }

  return doc.save();
}

// ── Add this new public function right after ──
Future<List<int>> buildQuotePdfBytes({
  required Map<String, dynamic> quoteData,
  required String templateType,
  required String quoteName,
  required String quoteNo,
}) async {
  final doc = pw.Document(title: quoteName, author: 'Vertical Living');

  if (templateType == 'type4') {
    _addType4Pages(doc, quoteData, quoteNo);
  } else {
    _addType123Pages(doc, quoteData, quoteName, quoteNo, templateType);
  }

  return doc.save();
}

Future<void> generateAndPrintQuotePdf({
  required Map<String, dynamic> quoteData,
  required String templateType,
  required String quoteName,
  required String quoteNo,
}) async {
  final bytes = await _buildPdf(
    quoteData: quoteData,
    templateType: templateType,
    quoteName: quoteName,
    quoteNo: quoteNo,
  );
  await Printing.layoutPdf(
    onLayout: (_) async => Uint8List.fromList(bytes),
    name: 'Quote_${quoteNo}_$templateType.pdf',
  );
}

// ══════════════════════════════════════════════════════════════════════════════
// TYPE 4 — flat document style matching Image 3
// ══════════════════════════════════════════════════════════════════════════════

void _addType4Pages(pw.Document doc, Map<String, dynamic> q, String quoteNo) {
  // Pre-compute all values outside page build to avoid repeated work
  final furnitures = q['furnitures'] as List<dynamic>? ?? [];
  final commonMats = q['commonMaterials'] as List<dynamic>? ?? [];
  final grandTotal = q['grandTotal'] ?? q['totalCost'] ?? 0;

  final quoteNoVal = q['quoteNo']?.toString() ?? quoteNo;
  final version = ((q['__v'] ?? 0) as int) + 1;
  final createdAt = q['createdAt']?.toString();
  String dateStr = '--', timeStr = '--';
  try {
    if (createdAt != null) {
      final dt = DateTime.parse(createdAt).toLocal();
      dateStr = DateFormat('d MMM yyyy').format(dt);
      timeStr = DateFormat('hh:mm a').format(dt);
    }
  } catch (_) {}

  final brandStr = _buildBrandText(furnitures, q);

  // Text section data
  String _t(String? v, String fb) =>
      (v?.trim().isNotEmpty == true) ? v!.trim() : fb;

  final sections = [
    _SectionData(
      title: 'WHAT IS INCLUDED',
      content: _t(q['whatsIncluded']?.toString(), _dIncluded),
      titleColor: _cGreen,
      bgColor: _cGreenBg,
    ),
    _SectionData(
      title: 'WHAT IS EXCLUDED',
      content: _t(q['whatsNotIncluded']?.toString(), _dExcluded),
      titleColor: _cRed,
      bgColor: _cRedBg,
    ),
    _SectionData(
      title: 'WHAT IS FREE',
      content: _t(q['whatIsFree']?.toString(), _dFree),
      titleColor: _cBlue,
      bgColor: _cBlueBg,
    ),
    _SectionData(
      title: 'BRANDS SPECIFICATION',
      content: _t(q['brandlist']?.toString(), brandStr),
      titleColor: _cOrange,
      bgColor: _cOrangeBg,
    ),
    _SectionData(
      title: 'TERMS & CONDITIONS',
      content: _t(q['TermsAndConditions']?.toString(), _dTerms),
      titleColor: _cBlue,
      bgColor: _cBlueBg,
    ),
    _SectionData(
      title: 'PROJECT DISCLAIMER',
      content: _t(q['disclaimer']?.toString(), _dDisclaimer),
      titleColor: _cOrange,
      bgColor: _cOrangeBg,
    ),
  ];

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(28, 28, 28, 36),
      footer: (ctx) => _footer(ctx),
      build: (ctx) {
        final widgets = <pw.Widget>[];

        // ── 1. Header ──
        widgets.add(_header(quoteNoVal, version, dateStr, timeStr));
        widgets.add(pw.SizedBox(height: 10));

        // ── 2. Company bar ──
        widgets.add(_companyBar(q));
        widgets.add(pw.SizedBox(height: 10));

        // ── 3. Client + Site ──
        widgets.add(
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: _infoBox(
                  'CLIENT INFO',
                  q['clientDetails']?.toString() ?? '--',
                ),
              ),
              pw.SizedBox(width: 8),
              pw.Expanded(
                child: _infoBox(
                  'SITE CONTEXT',
                  q['projectDetails']?.toString() ?? '--',
                ),
              ),
            ],
          ),
        );
        widgets.add(pw.SizedBox(height: 12));

        // ── 4. Text sections ──
        for (final s in sections) {
          if (s.content.isNotEmpty) {
            widgets.add(_textSection(s));
            widgets.add(pw.SizedBox(height: 8));
          }
        }

        widgets.add(pw.SizedBox(height: 8));

        // ── 5. Furniture blocks ──
        if (furnitures.isNotEmpty) {
          widgets.add(_sectionHeading('EXECUTION SCOPE & PRODUCT ESTIMATES'));
          widgets.add(pw.SizedBox(height: 8));
          for (int i = 0; i < furnitures.length; i++) {
            widgets.addAll(_furnitureBlock(i + 1, furnitures[i]));
            widgets.add(pw.SizedBox(height: 10));
          }
        }

        // ── 6. Common materials ──
        final commonTotal = commonMats.fold<double>(
          0,
          (s, m) => s + (double.tryParse((m['rowTotal'] ?? 0).toString()) ?? 0),
        );
        if (commonMats.isNotEmpty && commonTotal > 0) {
          widgets.add(
            _sectionHeading('TECHNICAL HARDWARE / COMMON SITE MATERIALS'),
          );
          widgets.add(pw.SizedBox(height: 8));
          widgets.add(_commonMatsTable(commonMats));
          widgets.add(pw.SizedBox(height: 12));
        }

        // ── 7. Grand total ──
        widgets.add(_grandTotal(grandTotal));
        widgets.add(pw.SizedBox(height: 14));
        widgets.add(
          pw.Center(
            child: pw.Text(
              '© ${DateTime.now().year} Vertical Living – Official Quotation',
              style: pw.TextStyle(
                fontSize: 8,
                color: _cTextMuted,
                fontStyle: pw.FontStyle.italic,
              ),
            ),
          ),
        );

        return widgets;
      },
    ),
  );
}

// ─── Header ────────────────────────────────────────────────────────────────────

pw.Widget _header(String quoteNo, int version, String dateStr, String timeStr) {
  return pw.Container(
    padding: const pw.EdgeInsets.all(12),
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: _cBorder),
      borderRadius: pw.BorderRadius.circular(8),
    ),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        // Logo box
        pw.Container(
          width: 52,
          height: 52,
          decoration: pw.BoxDecoration(
            color: _cBlueBg,
            borderRadius: pw.BorderRadius.circular(8),
          ),
          child: pw.Center(
            child: pw.Text(
              'VL',
              style: pw.TextStyle(
                fontSize: 20,
                color: _cBlue,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
        ),
        pw.SizedBox(width: 12),
        // Brand name
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'VERTICAL LIVING',
                style: pw.TextStyle(
                  fontSize: 18,
                  color: _cBlue,
                  fontWeight: pw.FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              pw.Text(
                'PREMIUM INTERIOR DESIGN & MODULAR EXECUTION',
                style: pw.TextStyle(fontSize: 7.5, color: _cTextSub),
              ),
            ],
          ),
        ),
        // Meta grid
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            _metaPair('QUOTE REF NO', quoteNo),
            _metaPair('DIVISION NO', 'R$version'),
            _metaPair('ISSUED ON', dateStr),
            _metaPair('TIMESTAMP', timeStr),
          ],
        ),
      ],
    ),
  );
}

pw.Widget _metaPair(String label, String value) {
  return pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 2),
    child: pw.Row(
      mainAxisSize: pw.MainAxisSize.min,
      children: [
        pw.Text(
          '$label   ',
          style: pw.TextStyle(
            fontSize: 7,
            color: _cTextMuted,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: 9,
            color: _cText,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ],
    ),
  );
}

// ─── Company bar ───────────────────────────────────────────────────────────────

pw.Widget _companyBar(Map<String, dynamic> q) {
  // Try to get phone from quoteData if available
  final phone = q['organizationPhone']?.toString() ?? '--';

  return pw.Container(
    padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    decoration: pw.BoxDecoration(
      color: _cBlueBg,
      border: pw.Border.all(color: _cBorder),
      borderRadius: pw.BorderRadius.circular(8),
    ),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: _companyCol('REGISTERED ENTITY', [
            'RAMS TECH CIRCLE (OPC) PVT LTD',
            'No-22, 13th Main Road, Anna Nagar',
            'West, Chennai – 600040',
          ]),
        ),
        pw.SizedBox(width: 10),
        pw.Expanded(
          child: _companyCol('CONTACT DETAILS', [
            phone,
            'info@verticallivng.com',
            '@verticallivng',
          ]),
        ),
        pw.SizedBox(width: 10),
        pw.Expanded(
          child: _companyCol('TAX REGISTRATION', [
            'GSTIN: 33AABCR6315Q1ZM',
            'Status: Active',
          ]),
        ),
      ],
    ),
  );
}

pw.Widget _companyCol(String title, List<String> lines) {
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(
        title,
        style: pw.TextStyle(
          fontSize: 8,
          color: _cBlue,
          fontWeight: pw.FontWeight.bold,
          letterSpacing: 0.3,
        ),
      ),
      pw.SizedBox(height: 3),
      ...lines.map(
        (l) => pw.Text(l, style: pw.TextStyle(fontSize: 8.5, color: _cText)),
      ),
    ],
  );
}

// ─── Info box (client / site) ──────────────────────────────────────────────────

pw.Widget _infoBox(String title, String content) {
  return pw.Container(
    padding: const pw.EdgeInsets.all(10),
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: _cBorder),
      borderRadius: pw.BorderRadius.circular(6),
    ),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          title,
          style: pw.TextStyle(
            fontSize: 8,
            color: _cBlue,
            fontWeight: pw.FontWeight.bold,
            letterSpacing: 0.3,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          content,
          style: pw.TextStyle(fontSize: 9, color: _cTextSub, lineSpacing: 1.5),
        ),
      ],
    ),
  );
}

// ─── Text section (included / excluded / etc.) ─────────────────────────────────

class _SectionData {
  final String title, content;
  final PdfColor titleColor, bgColor;
  const _SectionData({
    required this.title,
    required this.content,
    required this.titleColor,
    required this.bgColor,
  });
}

pw.Widget _textSection(_SectionData s) {
  return pw.Container(
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: _cBorder),
      borderRadius: pw.BorderRadius.circular(6),
    ),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // Title bar
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: pw.BoxDecoration(
            color: s.bgColor,
            borderRadius: const pw.BorderRadius.only(
              topLeft: pw.Radius.circular(6),
              topRight: pw.Radius.circular(6),
            ),
          ),
          child: pw.Text(
            s.title,
            style: pw.TextStyle(
              fontSize: 9,
              color: s.titleColor,
              fontWeight: pw.FontWeight.bold,
              letterSpacing: 0.3,
            ),
          ),
        ),
        // Content
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.all(10),
          child: pw.Text(
            s.content,
            style: pw.TextStyle(
              fontSize: 8.5,
              color: _cTextSub,
              lineSpacing: 1.6,
            ),
          ),
        ),
      ],
    ),
  );
}

// ─── Section heading ───────────────────────────────────────────────────────────

pw.Widget _sectionHeading(String title) {
  return pw.Row(
    children: [
      pw.Container(width: 4, height: 14, color: _cBlue),
      pw.SizedBox(width: 7),
      pw.Text(
        title,
        style: pw.TextStyle(
          fontSize: 11,
          color: _cBlue,
          fontWeight: pw.FontWeight.bold,
          letterSpacing: 0.3,
        ),
      ),
    ],
  );
}

// ─── Furniture block ────────────────────────────────────────────────────────────

List<pw.Widget> _furnitureBlock(int index, dynamic f) {
  final name = f['furnitureName']?.toString() ?? 'Product';
  final isNM = _isNonModular(f);
  final total = _productTotal(f, isNM);
  final typeLabel = f['typeOfNonModularWork']?.toString() ?? '';
  final works = f['works'] as List<dynamic>? ?? [];
  final dim = f['dimention'] as Map<String, dynamic>?;

  String scope;
  if (isNM) {
    scope = f['engineeringDescription']?.toString() ?? '';
  } else {
    final s = f['scopeOfWork']?.toString() ?? '';
    scope = s.isNotEmpty
        ? s
        : 'Comprehensive manufacturing and installation of $name as per the approved site measurements and material standards.';
  }

  final coreTotal = f['coreMaterialsTotal'] ?? 0;
  final fittingsTotal = f['fittingsAndAccessoriesTotal'] ?? 0;
  final gluesTotal = f['gluesTotal'] ?? 0;
  final nbmsTotal = f['nonBrandMaterialsTotal'] ?? 0;

  final result = <pw.Widget>[];

  // Card container — top header strip
  result.add(
    pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: _cBorder),
        borderRadius: pw.BorderRadius.circular(7),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          // ── Blue header strip ──
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: const pw.BoxDecoration(
              color: _cBlueBg,
              borderRadius: pw.BorderRadius.only(
                topLeft: pw.Radius.circular(7),
                topRight: pw.Radius.circular(7),
              ),
            ),
            child: pw.Row(
              children: [
                pw.Container(
                  width: 22,
                  height: 22,
                  decoration: const pw.BoxDecoration(color: _cBlue),
                  child: pw.Center(
                    child: pw.Text(
                      '$index',
                      style: pw.TextStyle(
                        fontSize: 10,
                        color: _cWhite,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                pw.SizedBox(width: 8),
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        name,
                        style: pw.TextStyle(
                          fontSize: 12,
                          color: _cBlue,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      if (isNM && typeLabel.isNotEmpty)
                        pw.Text(
                          typeLabel.toUpperCase(),
                          style: pw.TextStyle(
                            fontSize: 7.5,
                            color: _cBlue,
                            fontWeight: pw.FontWeight.bold,
                            letterSpacing: 0.4,
                          ),
                        ),
                    ],
                  ),
                ),
                pw.Text(
                  _fmt(total),
                  style: pw.TextStyle(
                    fontSize: 13,
                    color: _cGreen,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // ── Body ──
          pw.Padding(
            padding: const pw.EdgeInsets.all(10),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Dimensions (modular only)
                if (dim != null && !isNM) ...[
                  _dimRow(dim),
                  pw.SizedBox(height: 8),
                ],

                // Scope
                if (scope.isNotEmpty) ...[
                  pw.Text(
                    'SCOPE OF WORK',
                    style: pw.TextStyle(
                      fontSize: 8,
                      color: _cTextMuted,
                      fontWeight: pw.FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Container(
                    width: double.infinity,
                    padding: const pw.EdgeInsets.all(8),
                    decoration: pw.BoxDecoration(
                      color: _cBg,
                      border: pw.Border.all(color: _cBorder),
                      borderRadius: pw.BorderRadius.circular(5),
                    ),
                    child: pw.Text(
                      scope,
                      style: pw.TextStyle(
                        fontSize: 8.5,
                        color: _cTextSub,
                        lineSpacing: 1.5,
                      ),
                    ),
                  ),
                  pw.SizedBox(height: 8),
                ],

                // Non-modular works table
                if (isNM && works.isNotEmpty) ...[
                  pw.Text(
                    'EXECUTION BREAKDOWN',
                    style: pw.TextStyle(
                      fontSize: 8,
                      color: _cTextMuted,
                      fontWeight: pw.FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  _worksTable(works),
                ],

                // Modular cost breakup
                if (!isNM) ...[
                  pw.Text(
                    'COST BREAK-UP',
                    style: pw.TextStyle(
                      fontSize: 8,
                      color: _cTextMuted,
                      fontWeight: pw.FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  _costBreakupTable(
                    coreTotal,
                    fittingsTotal,
                    gluesTotal,
                    nbmsTotal,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    ),
  );

  return result;
}

// ─── Dim row ────────────────────────────────────────────────────────────────────

pw.Widget _dimRow(Map<String, dynamic> dim) {
  return pw.Container(
    padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    decoration: pw.BoxDecoration(
      color: _cBg,
      border: pw.Border.all(color: _cBorder),
      borderRadius: pw.BorderRadius.circular(5),
    ),
    child: pw.Row(
      children: [
        pw.Text(
          'Dimensions',
          style: pw.TextStyle(
            fontSize: 8,
            color: _cTextMuted,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(width: 10),
        _dimCell('Length', '${dim['width'] ?? 0} ft'),
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 6),
          child: pw.Text(
            ' x ',
            style: pw.TextStyle(fontSize: 10, color: _cTextMuted),
          ),
        ),
        _dimCell('Height', '${dim['height'] ?? 0} ft'),
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 6),
          child: pw.Text(
            ' x ',
            style: pw.TextStyle(fontSize: 10, color: _cTextMuted),
          ),
        ),
        _dimCell('Depth', '${dim['depth'] ?? 0} ft'),
      ],
    ),
  );
}

pw.Widget _dimCell(String label, String val) {
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.center,
    children: [
      pw.Text(label, style: pw.TextStyle(fontSize: 7, color: _cTextMuted)),
      pw.Text(
        val,
        style: pw.TextStyle(
          fontSize: 11,
          color: _cText,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    ],
  );
}

// ─── Works table ────────────────────────────────────────────────────────────────

pw.Widget _worksTable(List<dynamic> items) {
  return pw.Table(
    border: pw.TableBorder.all(color: _cBorder, width: 0.5),
    columnWidths: const {
      0: pw.FlexColumnWidth(3),
      1: pw.FixedColumnWidth(55),
      2: pw.FixedColumnWidth(70),
    },
    children: [
      pw.TableRow(
        decoration: const pw.BoxDecoration(color: _cBlueBg),
        children: [_th('DESCRIPTION'), _th('SQ.FT'), _th('AMOUNT')],
      ),
      ...items.map(
        (item) => pw.TableRow(
          children: [
            _td(item['workName']?.toString() ?? '--'),
            _td(item['totalSqft']?.toString() ?? '--'),
            _tdGreen(_fmt(item['totalAmount'] ?? item['total'] ?? 0)),
          ],
        ),
      ),
    ],
  );
}

// ─── Cost breakup table ─────────────────────────────────────────────────────────

pw.Widget _costBreakupTable(
  dynamic core,
  dynamic fittings,
  dynamic glues,
  dynamic nbms,
) {
  final rows = [
    ['Core Materials (Plywood & Laminates)', core],
    ['Fittings & Accessories', fittings],
    ['Adhesives & Glues', glues],
    ['Non-Branded Materials', nbms],
  ];
  return pw.Table(
    border: pw.TableBorder.all(color: _cBorder, width: 0.5),
    columnWidths: const {0: pw.FlexColumnWidth(3), 1: pw.FixedColumnWidth(80)},
    children: rows.map((r) {
      final val = double.tryParse((r[1] ?? 0).toString()) ?? 0;
      return pw.TableRow(children: [_td(r[0].toString()), _tdBold(_fmt(val))]);
    }).toList(),
  );
}

// ─── Common materials table ─────────────────────────────────────────────────────

pw.Widget _commonMatsTable(List<dynamic> items) {
  return pw.Table(
    border: pw.TableBorder.all(color: _cBorder, width: 0.5),
    columnWidths: const {
      0: pw.FlexColumnWidth(2),
      1: pw.FlexColumnWidth(2),
      2: pw.FixedColumnWidth(45),
      3: pw.FixedColumnWidth(70),
    },
    children: [
      pw.TableRow(
        decoration: const pw.BoxDecoration(color: _cBlueBg),
        children: [_th('ITEM'), _th('DESCRIPTION'), _th('QTY'), _th('TOTAL')],
      ),
      ...items.map(
        (item) => pw.TableRow(
          children: [
            _td(item['itemName']?.toString() ?? '--'),
            _td(item['description']?.toString() ?? '--'),
            _td(item['quantity']?.toString() ?? '--'),
            _tdGreen(_fmt(item['rowTotal'] ?? item['total'] ?? 0)),
          ],
        ),
      ),
    ],
  );
}

// ─── Grand total ────────────────────────────────────────────────────────────────

pw.Widget _grandTotal(dynamic total) {
  return pw.Container(
    padding: const pw.EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    decoration: pw.BoxDecoration(
      color: _cGreenBg,
      border: pw.Border.all(color: _cGreen),
      borderRadius: pw.BorderRadius.circular(8),
    ),
    child: pw.Row(
      children: [
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'GRAND TOTAL',
                style: pw.TextStyle(
                  fontSize: 11,
                  color: _cTextSub,
                  fontWeight: pw.FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              pw.Text(
                'Inclusive of all works',
                style: pw.TextStyle(fontSize: 9, color: _cTextMuted),
              ),
            ],
          ),
        ),
        pw.Text(
          _fmt(total),
          style: pw.TextStyle(
            fontSize: 22,
            color: _cGreen,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ],
    ),
  );
}

// ─── Footer ────────────────────────────────────────────────────────────────────

pw.Widget _footer(pw.Context ctx) {
  return pw.Container(
    padding: const pw.EdgeInsets.only(top: 4),
    decoration: const pw.BoxDecoration(
      border: pw.Border(top: pw.BorderSide(color: _cBorder, width: 0.5)),
    ),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          'Vertical Living – Confidential Quotation',
          style: pw.TextStyle(fontSize: 7.5, color: _cTextMuted),
        ),
        pw.Text(
          'Page ${ctx.pageNumber} of ${ctx.pagesCount}',
          style: pw.TextStyle(fontSize: 7.5, color: _cTextMuted),
        ),
      ],
    ),
  );
}

// ══════════════════════════════════════════════════════════════════════════════
// TYPE 1 / 2 / 3
// ══════════════════════════════════════════════════════════════════════════════

void _addType123Pages(
  pw.Document doc,
  Map<String, dynamic> q,
  String quoteName,
  String quoteNo,
  String templateType,
) {
  final furnitures = q['furnitures'] as List<dynamic>? ?? [];
  final commonMats = q['commonMaterials'] as List<dynamic>? ?? [];
  final grandTotal = q['grandTotal'] ?? q['totalCost'] ?? 0;

  final showAmounts = templateType != 'type3';
  final showRate = templateType == 'type1';
  final showStats = templateType == 'type1';
  final hideCommon = templateType == 'type2';

  final createdAt = q['createdAt']?.toString();
  String dateStr = '--';
  try {
    if (createdAt != null) {
      dateStr = DateFormat(
        'd MMM yyyy',
      ).format(DateTime.parse(createdAt).toLocal());
    }
  } catch (_) {}

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(28, 28, 28, 36),
      header: (ctx) => _123Header(quoteName, quoteNo),
      footer: (ctx) => _footer(ctx),
      build: (ctx) {
        final widgets = <pw.Widget>[];
        widgets.add(pw.SizedBox(height: 10));

        // Meta row
        widgets.add(_123Meta(q, dateStr));
        widgets.add(pw.SizedBox(height: 14));

        // Products
        for (int i = 0; i < furnitures.length; i++) {
          widgets.addAll(
            _123Product(
              index: i + 1,
              product: furnitures[i],
              showAmounts: showAmounts,
              showRate: showRate,
              showStats: showStats,
            ),
          );
          widgets.add(pw.SizedBox(height: 12));
        }

        // Common materials
        if (!hideCommon && commonMats.isNotEmpty) {
          widgets.add(_123CommonSection(commonMats, showAmounts: showAmounts));
          widgets.add(pw.SizedBox(height: 12));
        }

        // Grand total
        widgets.add(_grandTotal(grandTotal));
        widgets.add(pw.SizedBox(height: 14));
        widgets.add(
          pw.Center(
            child: pw.Text(
              '© ${DateTime.now().year} Vertical Living – Official Quotation',
              style: pw.TextStyle(
                fontSize: 8,
                color: _cTextMuted,
                fontStyle: pw.FontStyle.italic,
              ),
            ),
          ),
        );
        return widgets;
      },
    ),
  );
}

pw.Widget _123Header(String quoteName, String quoteNo) {
  return pw.Container(
    padding: const pw.EdgeInsets.only(bottom: 6),
    decoration: const pw.BoxDecoration(
      border: pw.Border(bottom: pw.BorderSide(color: _cBorder, width: 0.5)),
    ),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'VERTICAL LIVING',
              style: pw.TextStyle(
                fontSize: 15,
                color: _cBlue,
                fontWeight: pw.FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            pw.Text(
              'PREMIUM INTERIOR DESIGN & MODULAR EXECUTION',
              style: pw.TextStyle(fontSize: 7, color: _cTextSub),
            ),
          ],
        ),
        pw.Text(
          quoteName,
          style: pw.TextStyle(
            fontSize: 10,
            color: _cText,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ],
    ),
  );
}

pw.Widget _123Meta(Map<String, dynamic> q, String dateStr) {
  final quoteNo = q['quoteNo']?.toString() ?? '--';
  final version = ((q['__v'] ?? 0) as int) + 1;
  final client = q['clientDetails']?.toString() ?? '--';
  return pw.Container(
    padding: const pw.EdgeInsets.all(10),
    decoration: pw.BoxDecoration(
      color: _cBlueBg,
      border: pw.Border.all(color: _cBorder),
      borderRadius: pw.BorderRadius.circular(6),
    ),
    child: pw.Row(
      children: [
        _metaChip('QUOTE NO', quoteNo),
        pw.SizedBox(width: 18),
        _metaChip('DATE', dateStr),
        pw.SizedBox(width: 18),
        _metaChip('REVISION', 'R$version'),
        pw.SizedBox(width: 18),
        _metaChip('CLIENT', client),
      ],
    ),
  );
}

pw.Widget _metaChip(String label, String value) {
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(label, style: pw.TextStyle(fontSize: 7, color: _cTextMuted)),
      pw.Text(
        value,
        style: pw.TextStyle(
          fontSize: 9.5,
          color: _cText,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    ],
  );
}

List<pw.Widget> _123Product({
  required int index,
  required dynamic product,
  required bool showAmounts,
  required bool showRate,
  required bool showStats,
}) {
  final name = product['furnitureName']?.toString() ?? 'Product';
  final isNM = _isNonModular(product);
  final total = _productTotal(product, isNM);
  final typeLabel = product['typeOfNonModularWork']?.toString() ?? '';
  final works = product['works'] as List<dynamic>? ?? [];
  final coreMats = product['coreMaterials'] as List<dynamic>? ?? [];
  final fittings = product['fittingsAndAccessories'] as List<dynamic>? ?? [];
  final glues = product['glues'] as List<dynamic>? ?? [];
  final nonBranded = product['nonBrandMaterials'] as List<dynamic>? ?? [];
  final plywoodBrand = product['plywoodBrand']?.toString() ?? '';
  final innerLam = product['innerLaminateBrand']?.toString() ?? '';
  final outerLam = product['outerLaminateBrand']?.toString() ?? '';

  final result = <pw.Widget>[];

  result.add(
    pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: _cBorder),
        borderRadius: pw.BorderRadius.circular(7),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          // Header
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: const pw.BoxDecoration(
              color: _cBlueBg,
              borderRadius: pw.BorderRadius.only(
                topLeft: pw.Radius.circular(7),
                topRight: pw.Radius.circular(7),
              ),
            ),
            child: pw.Row(
              children: [
                pw.Container(
                  width: 22,
                  height: 22,
                  decoration: const pw.BoxDecoration(color: _cBlue),
                  child: pw.Center(
                    child: pw.Text(
                      '$index',
                      style: pw.TextStyle(
                        fontSize: 10,
                        color: _cWhite,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                pw.SizedBox(width: 8),
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        name,
                        style: pw.TextStyle(
                          fontSize: 12,
                          color: _cText,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      if (isNM && typeLabel.isNotEmpty)
                        pw.Text(
                          typeLabel.toUpperCase(),
                          style: pw.TextStyle(
                            fontSize: 7.5,
                            color: _cBlue,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                ),
                if (showAmounts && total > 0)
                  pw.Text(
                    _fmt(total),
                    style: pw.TextStyle(
                      fontSize: 12,
                      color: _cGreen,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ),

          // Body
          pw.Padding(
            padding: const pw.EdgeInsets.all(10),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Brand specs
                if (!isNM &&
                    (plywoodBrand.isNotEmpty ||
                        innerLam.isNotEmpty ||
                        outerLam.isNotEmpty)) ...[
                  _brandChips(plywoodBrand, innerLam, outerLam, fittings),
                  pw.SizedBox(height: 8),
                ],

                if (isNM) ...[
                  _subLabel('EXECUTION BREAKDOWN'),
                  pw.SizedBox(height: 4),
                  _123WorksTable(
                    works,
                    showRate: showRate,
                    showArea: showAmounts,
                    showAmount: showAmounts,
                  ),
                ] else ...[
                  // Core materials
                  _subLabelWithTotal(
                    'CORE MATERIALS',
                    showAmounts ? product['coreMaterialsTotal'] : null,
                  ),
                  pw.SizedBox(height: 4),
                  _123CoreTable(
                    coreMats,
                    showAmounts: showAmounts,
                    showStats: showStats,
                  ),
                  pw.SizedBox(height: 8),

                  // Fittings
                  _subLabelWithTotal(
                    'FITTINGS & ACCESSORIES',
                    showAmounts ? product['fittingsAndAccessoriesTotal'] : null,
                  ),
                  pw.SizedBox(height: 4),
                  _123SimpleTable(fittings, showAmounts: showAmounts),
                  pw.SizedBox(height: 8),

                  // Glues
                  _subLabelWithTotal(
                    'ADHESIVES & GLUES',
                    showAmounts ? product['gluesTotal'] : null,
                  ),
                  pw.SizedBox(height: 4),
                  _123SimpleTable(glues, showAmounts: showAmounts),
                  pw.SizedBox(height: 8),

                  // Non-branded
                  _subLabelWithTotal(
                    'NON-BRANDED MATERIALS',
                    showAmounts ? product['nonBrandMaterialsTotal'] : null,
                  ),
                  pw.SizedBox(height: 4),
                  _123SimpleTable(nonBranded, showAmounts: showAmounts),
                ],
              ],
            ),
          ),
        ],
      ),
    ),
  );

  return result;
}

pw.Widget _subLabel(String text) {
  return pw.Text(
    text,
    style: pw.TextStyle(
      fontSize: 8,
      color: _cTextMuted,
      fontWeight: pw.FontWeight.bold,
      letterSpacing: 0.5,
    ),
  );
}

pw.Widget _subLabelWithTotal(String text, dynamic total) {
  final val = total != null ? (double.tryParse(total.toString()) ?? 0.0) : 0.0;
  return pw.Row(
    children: [
      pw.Container(width: 3, height: 12, color: _cBlue),
      pw.SizedBox(width: 5),
      pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 9,
          color: _cText,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
      if (total != null && val > 0) ...[
        pw.SizedBox(width: 5),
        pw.Text(
          '(${_fmt(val)})',
          style: pw.TextStyle(
            fontSize: 9,
            color: _cGreen,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ],
    ],
  );
}

pw.Widget _brandChips(
  String plywood,
  String inner,
  String outer,
  List<dynamic> fittings,
) {
  final specs = <String>[];
  if (plywood.isNotEmpty) specs.add('Plywood: $plywood');
  if (inner.isNotEmpty) specs.add('Inner Lam: $inner');
  if (outer.isNotEmpty) specs.add('Outer Lam: $outer');
  final fb = fittings
      .map((f) => f['brandName']?.toString() ?? '')
      .where((b) => b.isNotEmpty)
      .join(', ');
  if (fb.isNotEmpty) specs.add('Fittings: $fb');
  if (specs.isEmpty) return pw.SizedBox.shrink();

  return pw.Container(
    padding: const pw.EdgeInsets.all(8),
    decoration: pw.BoxDecoration(
      color: _cBlueBg,
      border: pw.Border.all(color: _cBorder),
      borderRadius: pw.BorderRadius.circular(5),
    ),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'BRAND SPECIFICATIONS',
          style: pw.TextStyle(
            fontSize: 8,
            color: _cBlue,
            fontWeight: pw.FontWeight.bold,
            letterSpacing: 0.4,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          specs.join('   |   '),
          style: pw.TextStyle(fontSize: 8.5, color: _cTextSub),
        ),
      ],
    ),
  );
}

pw.Widget _123WorksTable(
  List<dynamic> items, {
  required bool showRate,
  required bool showArea,
  required bool showAmount,
}) {
  if (items.isEmpty) return _emptyCell();
  final headers = <String>['DESCRIPTION'];
  if (showArea) headers.add('SQ.FT');
  if (showRate) headers.add('RATE');
  if (showAmount) headers.add('AMOUNT');

  final colWidths = <int, pw.TableColumnWidth>{0: const pw.FlexColumnWidth(3)};
  int idx = 1;
  if (showArea) colWidths[idx++] = const pw.FixedColumnWidth(55);
  if (showRate) colWidths[idx++] = const pw.FixedColumnWidth(65);
  if (showAmount) colWidths[idx] = const pw.FixedColumnWidth(70);

  return pw.Table(
    border: pw.TableBorder.all(color: _cBorder, width: 0.5),
    columnWidths: colWidths,
    children: [
      pw.TableRow(
        decoration: const pw.BoxDecoration(color: _cBlueBg),
        children: headers.map(_th).toList(),
      ),
      ...items.map((item) {
        final cells = <pw.Widget>[_td(item['workName']?.toString() ?? '--')];
        if (showArea) cells.add(_td(item['totalSqft']?.toString() ?? '--'));
        if (showRate)
          cells.add(_td(item['rate'] != null ? 'Rs.${item['rate']}' : '--'));
        if (showAmount)
          cells.add(_tdGreen(_fmt(item['totalAmount'] ?? item['total'] ?? 0)));
        return pw.TableRow(children: cells);
      }),
    ],
  );
}

pw.Widget _123CoreTable(
  List<dynamic> items, {
  required bool showAmounts,
  required bool showStats,
}) {
  if (items.isEmpty) return _emptyCell();
  final headers = ['ITEM'];
  if (showStats) {
    headers.addAll([
      'PLY QTY',
      'PLY THK',
      'IN QTY',
      'IN THK',
      'OUT QTY',
      'OUT THK',
    ]);
  }
  if (showAmounts) headers.add('TOTAL');

  final colWidths = <int, pw.TableColumnWidth>{0: const pw.FlexColumnWidth(2)};
  for (int i = 1; i < headers.length; i++) {
    colWidths[i] = const pw.FixedColumnWidth(48);
  }

  return pw.Table(
    border: pw.TableBorder.all(color: _cBorder, width: 0.5),
    columnWidths: colWidths,
    children: [
      pw.TableRow(
        decoration: const pw.BoxDecoration(color: _cBlueBg),
        children: headers.map(_th).toList(),
      ),
      ...items.map((item) {
        final cells = <pw.Widget>[_td(item['itemName']?.toString() ?? '--')];
        if (showStats) {
          for (final key in [
            'plywoodQty',
            'plywoodThickness',
            'innerLaminateQty',
            'innerLaminateThickness',
            'outerLaminateQty',
            'outerLaminateThickness',
          ]) {
            cells.add(_td(item[key]?.toString() ?? '0'));
          }
        }
        if (showAmounts) {
          cells.add(_tdGreen(_fmt(item['rowTotal'] ?? item['total'] ?? 0)));
        }
        return pw.TableRow(children: cells);
      }),
    ],
  );
}

pw.Widget _123SimpleTable(List<dynamic> items, {required bool showAmounts}) {
  if (items.isEmpty) return _emptyCell();
  final headers = ['ITEM', 'DESC', 'QTY'];
  if (showAmounts) headers.add('TOTAL');

  final colWidths = <int, pw.TableColumnWidth>{
    0: const pw.FlexColumnWidth(2),
    1: const pw.FlexColumnWidth(2),
    2: const pw.FixedColumnWidth(45),
  };
  if (showAmounts) colWidths[3] = const pw.FixedColumnWidth(70);

  return pw.Table(
    border: pw.TableBorder.all(color: _cBorder, width: 0.5),
    columnWidths: colWidths,
    children: [
      pw.TableRow(
        decoration: const pw.BoxDecoration(color: _cBlueBg),
        children: headers.map(_th).toList(),
      ),
      ...items.map((item) {
        final cells = <pw.Widget>[
          _td(item['itemName']?.toString() ?? '--'),
          _td(item['description']?.toString() ?? '--'),
          _td(item['quantity']?.toString() ?? '--'),
        ];
        if (showAmounts) {
          cells.add(_tdGreen(_fmt(item['rowTotal'] ?? item['total'] ?? 0)));
        }
        return pw.TableRow(children: cells);
      }),
    ],
  );
}

pw.Widget _123CommonSection(List<dynamic> items, {required bool showAmounts}) {
  final total = items.fold<double>(
    0,
    (s, i) => s + (double.tryParse((i['rowTotal'] ?? 0).toString()) ?? 0),
  );
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Row(
        children: [
          pw.Container(width: 3, height: 13, color: _cOrange),
          pw.SizedBox(width: 6),
          pw.Text(
            'Common Site Materials',
            style: pw.TextStyle(
              fontSize: 11,
              color: _cText,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          if (showAmounts) ...[
            pw.SizedBox(width: 6),
            pw.Text(
              '(${_fmt(total)})',
              style: pw.TextStyle(
                fontSize: 10,
                color: _cGreen,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ],
        ],
      ),
      pw.SizedBox(height: 6),
      _123SimpleTable(items, showAmounts: showAmounts),
    ],
  );
}

// ─── Shared table cell helpers ─────────────────────────────────────────────────

pw.Widget _th(String text) => pw.Padding(
  padding: const pw.EdgeInsets.symmetric(horizontal: 7, vertical: 5),
  child: pw.Text(
    text,
    style: pw.TextStyle(
      fontSize: 8,
      color: _cBlue,
      fontWeight: pw.FontWeight.bold,
      letterSpacing: 0.2,
    ),
  ),
);

pw.Widget _td(String text) => pw.Padding(
  padding: const pw.EdgeInsets.symmetric(horizontal: 7, vertical: 6),
  child: pw.Text(text, style: pw.TextStyle(fontSize: 9, color: _cText)),
);

pw.Widget _tdGreen(String text) => pw.Padding(
  padding: const pw.EdgeInsets.symmetric(horizontal: 7, vertical: 6),
  child: pw.Text(
    text,
    style: pw.TextStyle(
      fontSize: 9,
      color: _cGreen,
      fontWeight: pw.FontWeight.bold,
    ),
  ),
);

pw.Widget _tdBold(String text) => pw.Padding(
  padding: const pw.EdgeInsets.symmetric(horizontal: 7, vertical: 6),
  child: pw.Text(
    text,
    style: pw.TextStyle(
      fontSize: 9,
      color: _cText,
      fontWeight: pw.FontWeight.bold,
    ),
  ),
);

pw.Widget _emptyCell() => pw.Container(
  padding: const pw.EdgeInsets.symmetric(vertical: 8),
  child: pw.Text('—', style: pw.TextStyle(fontSize: 10, color: _cTextMuted)),
);

// ─── Utility ────────────────────────────────────────────────────────────────────

String _fmt(dynamic val) {
  if (val == null) return 'Rs.0';
  final n = double.tryParse(val.toString()) ?? 0;
  return NumberFormat.currency(
    locale: 'en_IN',
    symbol: 'Rs.',
    decimalDigits: 0,
  ).format(n);
}

bool _isNonModular(dynamic product) {
  final raw =
      product['typeOfWork']?.toString().toLowerCase().replaceAll('-', '') ??
      'modular';
  return raw == 'nonmodular';
}

double _productTotal(dynamic product, bool isNM) {
  final stored =
      double.tryParse((product['furnitureTotal'] ?? 0).toString()) ?? 0;
  if (stored > 0) return stored;
  if (!isNM) return stored;
  final works = product['works'] as List<dynamic>? ?? [];
  return works.fold<double>(
    0,
    (s, w) => s + (double.tryParse((w['totalAmount'] ?? 0).toString()) ?? 0),
  );
}

String _buildBrandText(List<dynamic> furnitures, Map<String, dynamic> q) {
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
  final common = (q['commonMaterials'] as List? ?? [])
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
