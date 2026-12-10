// // import 'package:flutter/material.dart';
// // import 'package:vertical_living/services/quote/presalesquote.dart';
// // import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/quote_stepper_header.dart';

// // class QuotePreviewScreen extends StatefulWidget {
// //   final Map<String, dynamic> quote;
// //   final String organizationId;
// //   final Map<String, dynamic> processedConfig;

// //   const QuotePreviewScreen({
// //     super.key,
// //     required this.quote,
// //     required this.organizationId,
// //     required this.processedConfig,
// //   });

// //   @override
// //   State<QuotePreviewScreen> createState() => _QuotePreviewScreenState();
// // }

// // class _QuotePreviewScreenState extends State<QuotePreviewScreen> {
// //   bool _saving = false;

// //   // Editable PDF text fields
// //   late final TextEditingController _clientTextCtrl;
// //   late final TextEditingController _projectTextCtrl;
// //   late final TextEditingController _whatsIncludedCtrl;
// //   late final TextEditingController _whatsNotIncludedCtrl;
// //   late final TextEditingController _whatIsFreeCtrl;
// //   late final TextEditingController _termsCtrl;
// //   late final TextEditingController _disclaimerCtrl;

// //   @override
// //   void initState() {
// //     super.initState();
// //     final q = widget.quote;
// //     final client = q['clientData'] ?? {};
// //     final project = q['projectDetails'];

// //     _clientTextCtrl = TextEditingController(
// //       text:
// //           'Client Name: ${client['clientName'] ?? ''}\n'
// //           'WhatsApp: ${client['phoneNumber'] ?? 'Not Entered Yet'}\n'
// //           'Email: ${client['email'] ?? 'Not Entered Yet'}',
// //     );
// //     _projectTextCtrl = TextEditingController(
// //       text: (project is Map)
// //           ? 'Project: ${project['projectName'] ?? ''}\n'
// //                 'Site Contact: ${project['siteLocation'] ?? 'Not Entered Yet'}'
// //           : 'Project: ${q['mainQuoteName'] ?? ''}',
// //     );
// //     _whatsIncludedCtrl = TextEditingController(
// //       text: q['whatsIncluded'] ?? _defaultWhatsIncluded,
// //     );
// //     _whatsNotIncludedCtrl = TextEditingController(
// //       text: q['whatsNotIncluded'] ?? _defaultWhatsNotIncluded,
// //     );
// //     _whatIsFreeCtrl = TextEditingController(
// //       text: q['whatIsFree'] ?? _defaultWhatIsFree,
// //     );
// //     _termsCtrl = TextEditingController(
// //       text: q['TermsAndConditions'] ?? _defaultTerms,
// //     );
// //     _disclaimerCtrl = TextEditingController(
// //       text: q['disclaimer'] ?? _defaultDisclaimer,
// //     );
// //   }

// //   @override
// //   void dispose() {
// //     _clientTextCtrl.dispose();
// //     _projectTextCtrl.dispose();
// //     _whatsIncludedCtrl.dispose();
// //     _whatsNotIncludedCtrl.dispose();
// //     _whatIsFreeCtrl.dispose();
// //     _termsCtrl.dispose();
// //     _disclaimerCtrl.dispose();
// //     super.dispose();
// //   }

// //   Future<void> _saveTemplate() async {
// //     setState(() => _saving = true);
// //     try {
// //       await PreSalesQuoteAPIs.updateQuotePDFDetails(
// //         quoteId: widget.quote['_id'].toString(),
// //         clientDataTextArea: _clientTextCtrl.text,
// //         projectDetailsTextArea: _projectTextCtrl.text,
// //         whatsIncluded: _whatsIncludedCtrl.text,
// //         whatsNotIncluded: _whatsNotIncludedCtrl.text,
// //         whatIsFree: _whatIsFreeCtrl.text,
// //         termsAndConditions: _termsCtrl.text,
// //         disclaimer: _disclaimerCtrl.text,
// //         processedConfig: widget.processedConfig,
// //       );
// //       if (mounted) {
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           const SnackBar(
// //             content: Text('Template saved successfully'),
// //             backgroundColor: Color(0xFF5B89FF),
// //             behavior: SnackBarBehavior.floating,
// //           ),
// //         );
// //       }
// //     } catch (e) {
// //       if (mounted) {
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           SnackBar(
// //             content: Text('Failed to save: $e'),
// //             backgroundColor: Colors.red[700],
// //             behavior: SnackBarBehavior.floating,
// //           ),
// //         );
// //       }
// //     } finally {
// //       setState(() => _saving = false);
// //     }
// //   }

// //   void _printPDF() {
// //     // TODO: integrate printing / pdf share
// //     ScaffoldMessenger.of(context).showSnackBar(
// //       const SnackBar(
// //         content: Text('Preparing PDF…'),
// //         behavior: SnackBarBehavior.floating,
// //       ),
// //     );
// //   }

// //   String get _quoteNo => widget.quote['quoteNo'] ?? '—';
// //   String get _quoteName => widget.quote['mainQuoteName'] ?? 'Quote';
// //   Map get _client => widget.quote['clientData'] ?? {};
// //   String get _totalAmount {
// //     final v = widget.quote['totalAmount'] ?? 0;
// //     return '₹${v.toString()}';
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       backgroundColor: const Color(0xFFF8FAFC),
// //       body: Column(
// //         children: [
// //           QuoteStepperHeader(
// //             quote: widget.quote,
// //             currentStep: 5,
// //             onBack: () => Navigator.pop(context),
// //           ),
// //           Expanded(
// //             child: Row(
// //               children: [
// //                 // ── PDF preview panel (center) ───────────────
// //                 Expanded(
// //                   child: SingleChildScrollView(
// //                     padding: const EdgeInsets.all(24),
// //                     child: Center(
// //                       child: ConstrainedBox(
// //                         constraints: const BoxConstraints(maxWidth: 680),
// //                         child: _PDFPreviewCard(
// //                           quoteNo: _quoteNo,
// //                           quoteName: _quoteName,
// //                           client: _client,
// //                           quote: widget.quote,
// //                           totalAmount: _totalAmount,
// //                           whatsIncludedCtrl: _whatsIncludedCtrl,
// //                           whatsNotIncludedCtrl: _whatsNotIncludedCtrl,
// //                           whatIsFreeCtrl: _whatIsFreeCtrl,
// //                           termsCtrl: _termsCtrl,
// //                           disclaimerCtrl: _disclaimerCtrl,
// //                           onSaveTemplate: _saving ? null : _saveTemplate,
// //                           onPrintPDF: _printPDF,
// //                           saving: _saving,
// //                         ),
// //                       ),
// //                     ),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           // Back to Summary bottom button
// //           _BackToSummaryBar(
// //             onTap: () {
// //               // pop back to list
// //               Navigator.of(context).popUntil((r) => r.isFirst);
// //             },
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ─────────────────────────────────────────────────────────────
// // //  PDF Preview Card — mirrors Image 7 layout
// // // ─────────────────────────────────────────────────────────────
// // class _PDFPreviewCard extends StatelessWidget {
// //   final String quoteNo;
// //   final String quoteName;
// //   final Map client;
// //   final Map<String, dynamic> quote;
// //   final String totalAmount;
// //   final TextEditingController whatsIncludedCtrl;
// //   final TextEditingController whatsNotIncludedCtrl;
// //   final TextEditingController whatIsFreeCtrl;
// //   final TextEditingController termsCtrl;
// //   final TextEditingController disclaimerCtrl;
// //   final VoidCallback? onSaveTemplate;
// //   final VoidCallback onPrintPDF;
// //   final bool saving;

// //   const _PDFPreviewCard({
// //     required this.quoteNo,
// //     required this.quoteName,
// //     required this.client,
// //     required this.quote,
// //     required this.totalAmount,
// //     required this.whatsIncludedCtrl,
// //     required this.whatsNotIncludedCtrl,
// //     required this.whatIsFreeCtrl,
// //     required this.termsCtrl,
// //     required this.disclaimerCtrl,
// //     this.onSaveTemplate,
// //     required this.onPrintPDF,
// //     required this.saving,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(12),
// //         boxShadow: [
// //           BoxShadow(
// //             color: Colors.black.withOpacity(0.06),
// //             blurRadius: 20,
// //             offset: const Offset(0, 4),
// //           ),
// //         ],
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           // ── action buttons row ──────────────────────────
// //           Padding(
// //             padding: const EdgeInsets.all(16),
// //             child: Row(
// //               mainAxisAlignment: MainAxisAlignment.end,
// //               children: [
// //                 OutlinedButton(
// //                   onPressed: saving ? null : onSaveTemplate,
// //                   style: OutlinedButton.styleFrom(
// //                     side: const BorderSide(color: Color(0xFF5B89FF)),
// //                     shape: RoundedRectangleBorder(
// //                       borderRadius: BorderRadius.circular(8),
// //                     ),
// //                     padding: const EdgeInsets.symmetric(
// //                       horizontal: 16,
// //                       vertical: 10,
// //                     ),
// //                   ),
// //                   child: saving
// //                       ? const SizedBox(
// //                           width: 14,
// //                           height: 14,
// //                           child: CircularProgressIndicator(
// //                             strokeWidth: 2,
// //                             color: Color(0xFF5B89FF),
// //                           ),
// //                         )
// //                       : const Text(
// //                           'Save Template Changes',
// //                           style: TextStyle(
// //                             color: Color(0xFF5B89FF),
// //                             fontSize: 12,
// //                             fontWeight: FontWeight.w600,
// //                           ),
// //                         ),
// //                 ),
// //                 const SizedBox(width: 10),
// //                 ElevatedButton(
// //                   onPressed: onPrintPDF,
// //                   style: ElevatedButton.styleFrom(
// //                     backgroundColor: const Color(0xFF22C55E),
// //                     foregroundColor: Colors.white,
// //                     shape: RoundedRectangleBorder(
// //                       borderRadius: BorderRadius.circular(8),
// //                     ),
// //                     padding: const EdgeInsets.symmetric(
// //                       horizontal: 16,
// //                       vertical: 10,
// //                     ),
// //                   ),
// //                   child: const Text(
// //                     'Print PDF',
// //                     style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),

// //           const Divider(height: 1, color: Color(0xFFF1F5FF)),

// //           // ── Company header ──────────────────────────────
// //           _CompanyHeader(quoteNo: quoteNo),

// //           const Divider(height: 1, color: Color(0xFFF1F5FF)),

// //           // ── Client + Site info ──────────────────────────
// //           _ClientSiteRow(client: client, quote: quote, quoteNo: quoteNo),

// //           const Divider(height: 1, color: Color(0xFFF1F5FF)),

// //           // ── Editable sections ───────────────────────────
// //           _EditableSection(
// //             color: const Color(0xFF22C55E),
// //             icon: Icons.check_circle_outline,
// //             title: 'WHAT IS INCLUDED',
// //             controller: whatsIncludedCtrl,
// //           ),
// //           _EditableSection(
// //             color: Colors.red,
// //             icon: Icons.cancel_outlined,
// //             title: 'WHAT IS EXCLUDED',
// //             controller: whatsNotIncludedCtrl,
// //           ),
// //           _EditableSection(
// //             color: const Color(0xFF5B89FF),
// //             icon: Icons.card_giftcard_outlined,
// //             title: 'WHAT IS FREE',
// //             controller: whatIsFreeCtrl,
// //           ),
// //           _EditableSection(
// //             color: const Color(0xFFF97316),
// //             icon: Icons.gavel_outlined,
// //             title: 'TERMS & CONDITIONS',
// //             controller: termsCtrl,
// //             minLines: 8,
// //           ),
// //           _EditableSection(
// //             color: const Color(0xFF64748B),
// //             icon: Icons.info_outline,
// //             title: 'PROJECT DISCLAIMER',
// //             controller: disclaimerCtrl,
// //             minLines: 6,
// //           ),
// //           const SizedBox(height: 24),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ─────────────────────────────────────────────────────────────
// // //  Company header block
// // // ─────────────────────────────────────────────────────────────
// // class _CompanyHeader extends StatelessWidget {
// //   final String quoteNo;
// //   const _CompanyHeader({required this.quoteNo});

// //   @override
// //   Widget build(BuildContext context) {
// //     return Padding(
// //       padding: const EdgeInsets.all(20),
// //       child: Row(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           // Logo placeholder
// //           Container(
// //             width: 56,
// //             height: 56,
// //             decoration: BoxDecoration(
// //               color: const Color(0xFFEEF3FF),
// //               borderRadius: BorderRadius.circular(10),
// //             ),
// //             child: const Icon(
// //               Icons.business,
// //               color: Color(0xFF5B89FF),
// //               size: 28,
// //             ),
// //           ),
// //           const SizedBox(width: 14),
// //           const Expanded(
// //             child: Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Text(
// //                   'VERTICAL LIVING',
// //                   style: TextStyle(
// //                     fontSize: 18,
// //                     fontWeight: FontWeight.w800,
// //                     color: Color(0xFF5B89FF),
// //                     letterSpacing: 0.5,
// //                   ),
// //                 ),
// //                 Text(
// //                   'PRIDE OF INTERIOR DESIGN & MODULAR EXECUTION',
// //                   style: TextStyle(
// //                     fontSize: 9,
// //                     color: Color(0xFF64748B),
// //                     letterSpacing: 0.5,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           // Quote meta
// //           Column(
// //             crossAxisAlignment: CrossAxisAlignment.end,
// //             children: [
// //               _MetaRow('QUOTE REF NO', quoteNo),
// //               _MetaRow('REVISION NO', '01'),
// //               _MetaRow('ISSUE DATE', _today()),
// //             ],
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   String _today() {
// //     final d = DateTime.now();
// //     return '${d.day} ${_month(d.month)} ${d.year}';
// //   }

// //   String _month(int m) => const [
// //     '',
// //     'Jan',
// //     'Feb',
// //     'Mar',
// //     'Apr',
// //     'May',
// //     'Jun',
// //     'Jul',
// //     'Aug',
// //     'Sep',
// //     'Oct',
// //     'Nov',
// //     'Dec',
// //   ][m];
// // }

// // class _MetaRow extends StatelessWidget {
// //   final String label;
// //   final String value;
// //   const _MetaRow(this.label, this.value);

// //   @override
// //   Widget build(BuildContext context) => Padding(
// //     padding: const EdgeInsets.only(bottom: 2),
// //     child: Row(
// //       mainAxisSize: MainAxisSize.min,
// //       children: [
// //         Text(
// //           '$label  ',
// //           style: const TextStyle(
// //             fontSize: 9,
// //             color: Color(0xFF94A3B8),
// //             fontWeight: FontWeight.w500,
// //           ),
// //         ),
// //         Text(
// //           value,
// //           style: const TextStyle(
// //             fontSize: 9,
// //             color: Color(0xFF343D49),
// //             fontWeight: FontWeight.w700,
// //           ),
// //         ),
// //       ],
// //     ),
// //   );
// // }

// // // ─────────────────────────────────────────────────────────────
// // //  Client + Site info row
// // // ─────────────────────────────────────────────────────────────
// // class _ClientSiteRow extends StatelessWidget {
// //   final Map client;
// //   final Map<String, dynamic> quote;
// //   final String quoteNo;
// //   const _ClientSiteRow({
// //     required this.client,
// //     required this.quote,
// //     required this.quoteNo,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     final project = quote['projectDetails'];
// //     final projectName = (project is Map)
// //         ? (project['projectName'] ?? '')
// //         : (quote['mainQuoteName'] ?? '');
// //     final siteLocation = (project is Map)
// //         ? (project['siteLocation'] ?? 'Not Entered Yet')
// //         : 'Not Entered Yet';

// //     return Padding(
// //       padding: const EdgeInsets.all(20),
// //       child: Row(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Expanded(
// //             child: _InfoBox(
// //               title: 'CLIENT INFO',
// //               rows: [
// //                 'Client Name: ${client['clientName'] ?? '—'}',
// //                 'WhatsApp: ${client['phoneNumber'] ?? 'Not Entered Yet'}',
// //                 'Email: ${client['email'] ?? 'Not Entered Yet'}',
// //               ],
// //             ),
// //           ),
// //           const SizedBox(width: 16),
// //           Expanded(
// //             child: _InfoBox(
// //               title: 'SITE CONTACT',
// //               rows: [
// //                 'Project: $projectName',
// //                 'Site Location: $siteLocation',
// //                 'Quote Ref: $quoteNo',
// //               ],
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // class _InfoBox extends StatelessWidget {
// //   final String title;
// //   final List<String> rows;
// //   const _InfoBox({required this.title, required this.rows});

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       padding: const EdgeInsets.all(14),
// //       decoration: BoxDecoration(
// //         color: const Color(0xFFF8FAFF),
// //         borderRadius: BorderRadius.circular(8),
// //         border: Border.all(color: const Color(0xFFE2E8F0)),
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Text(
// //             title,
// //             style: const TextStyle(
// //               fontSize: 10,
// //               fontWeight: FontWeight.w700,
// //               color: Color(0xFF5B89FF),
// //               letterSpacing: 0.5,
// //             ),
// //           ),
// //           const SizedBox(height: 8),
// //           ...rows.map(
// //             (r) => Padding(
// //               padding: const EdgeInsets.only(bottom: 3),
// //               child: Text(
// //                 r,
// //                 style: const TextStyle(fontSize: 11, color: Color(0xFF343D49)),
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ─────────────────────────────────────────────────────────────
// // //  Editable section (what's included, T&C, etc.)
// // // ─────────────────────────────────────────────────────────────
// // class _EditableSection extends StatelessWidget {
// //   final Color color;
// //   final IconData icon;
// //   final String title;
// //   final TextEditingController controller;
// //   final int minLines;

// //   const _EditableSection({
// //     required this.color,
// //     required this.icon,
// //     required this.title,
// //     required this.controller,
// //     this.minLines = 4,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
// //       decoration: BoxDecoration(
// //         color: const Color(0xFFFAFBFF),
// //         borderRadius: BorderRadius.circular(8),
// //         border: Border.all(color: const Color(0xFFF1F5FF)),
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           // section header
// //           Container(
// //             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
// //             decoration: BoxDecoration(
// //               color: color.withOpacity(0.08),
// //               borderRadius: const BorderRadius.only(
// //                 topLeft: Radius.circular(8),
// //                 topRight: Radius.circular(8),
// //               ),
// //               border: Border(
// //                 left: BorderSide(color: color, width: 3),
// //                 bottom: BorderSide(color: color.withOpacity(0.15)),
// //               ),
// //             ),
// //             child: Row(
// //               children: [
// //                 Icon(icon, color: color, size: 14),
// //                 const SizedBox(width: 6),
// //                 Text(
// //                   title,
// //                   style: TextStyle(
// //                     fontSize: 11,
// //                     fontWeight: FontWeight.w700,
// //                     color: color,
// //                     letterSpacing: 0.5,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           // editable text
// //           Padding(
// //             padding: const EdgeInsets.all(14),
// //             child: TextField(
// //               controller: controller,
// //               minLines: minLines,
// //               maxLines: null,
// //               style: const TextStyle(
// //                 fontSize: 11,
// //                 color: Color(0xFF343D49),
// //                 height: 1.6,
// //               ),
// //               decoration: const InputDecoration(
// //                 border: InputBorder.none,
// //                 isDense: true,
// //                 contentPadding: EdgeInsets.zero,
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ─────────────────────────────────────────────────────────────
// // //  Back to Summary bar
// // // ─────────────────────────────────────────────────────────────
// // class _BackToSummaryBar extends StatelessWidget {
// //   final VoidCallback onTap;
// //   const _BackToSummaryBar({required this.onTap});

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       color: Colors.white,
// //       padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
// //       child: Align(
// //         alignment: Alignment.centerRight,
// //         child: ElevatedButton(
// //           onPressed: onTap,
// //           style: ElevatedButton.styleFrom(
// //             backgroundColor: const Color(0xFF5B89FF),
// //             foregroundColor: Colors.white,
// //             padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
// //             shape: RoundedRectangleBorder(
// //               borderRadius: BorderRadius.circular(10),
// //             ),
// //           ),
// //           child: const Text(
// //             'Back to Summary',
// //             style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }

// // // ─────────────────────────────────────────────────────────────
// // //  Default text constants
// // // ─────────────────────────────────────────────────────────────
// // const _defaultWhatsIncluded = '''• Modular Furniture (As per Approved Design)
// //   Supply and installation of modular furniture strictly as per the final approved designs, layouts, dimensions, and specifications.

// // • Materials & Hardware (As Specified in the Quote)
// //   Quality raw materials including luxury plywood, laminates/finishes, and premium hardware as mentioned in this quotation by brand, model, thickness, and finish.

// // • Factory Finish & Edge-banding (Zero Standard Finish)
// //   Professional factory finish with three-step banding as part of our standard manufacturing process for the selected materials and finishes.''';

// // const _defaultWhatsNotIncluded =
// //     '''• Electrical, Plumbing, Painting & Civil Works (Unless Specifically Quoted)
// //   Electrical work, plumbing work, painting, wall celing/flooring, patchwork, plastering, and any other civil modifications are not included unless they are specifically mentioned in this quotation.

// // • Appliances, Lights & Loose Accessories
// //   Appliances, lights, fixtures, decorative fittings, and loose accessories are not included unless explicitly specified in the quotation.

// // • Debris Removal, Permission & Third-Party Charges
// //   Debris removal, waste disposal, building permissions, society or association charges, parking or loading fees, lift usage charges, and any third-party coordination or approvals are not included unless clearly mentioned in this quotation.''';

// // const _defaultWhatIsFree =
// //     '''Complimentary (Applicable for projects above ₹5,00,000)
// //   • Technical follow-up for space-planning/zoning only
// //   • Includes soft ceiling (false ceiling, patchwork, painting)
// //   • Includes all electrical outlets and accessories
// //   • Subject to Complimentary Terms mentioned in Disclaimer''';

// // const _defaultTerms = '''VERTICAL LIVING – PAYMENT TERMS
// // ─────────────────────────────
// // MILESTONE (AMOUNT / WORK INCLUDED)
// // ● Booking Advance: INR 25,000 (Post site visit, discussion proposal)
// // ● Design Approval: INR 25,000 (15-20 design, site measurements, BOQ)
// // ● Procurement: 40% of total (material purchase, fabrication initiation)
// // ● Execution: 40% of total (installation, finishing, electrical/plumbing)
// // ● Handover: 10% of total (deep clean, cleaning, final handover)

// // PAYMENT TERMS AND CONDITIONS
// // ─────────────────────────────
// // • Delayed Payments: Interest of 2% per month applies after 5 working days.
// // • GST: As applicable by law.
// // • Optimum Clause: Material cost may vary significantly upon actual requirement.''';

// // const _defaultDisclaimer = '''DISCLAIMER: PRELIMINARY ESTIMATE & CHANGE CONTROL
// // ─────────────────────────────
// // 1. PURPOSE OF PRELIMINARY QUOTE: Any quote, estimate or soft-launch pricing is shared solely to help the Client assess feasibility. Final project cost may vary significantly upon actual requirement and design are defined.

// // 2. INDICATIVE NATURE OF QUOTES: Items shown without complete regular stamps, site measurements, material preferences are only indicative and not binding. Final pricing is issued only after design finalization and material selection.

// // 3. DESIGN/STRUCTURAL: All dimensions, finishes, and specifications are based on details approved at the time of quotation. Changes requested after approval will be treated as variations with additional costs.''';
// // import 'package:flutter/material.dart';
// // import 'package:vertical_living/services/quote/presalesquote.dart';
// // import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/quote_stepper_header.dart';

// // class QuotePreviewScreen extends StatefulWidget {
// //   final Map<String, dynamic> quote;
// //   final String organizationId;
// //   final Map<String, dynamic> processedConfig;

// //   const QuotePreviewScreen({
// //     super.key,
// //     required this.quote,
// //     required this.organizationId,
// //     required this.processedConfig,
// //   });

// //   @override
// //   State<QuotePreviewScreen> createState() => _QuotePreviewScreenState();
// // }

// // class _QuotePreviewScreenState extends State<QuotePreviewScreen> {
// //   bool _saving = false;

// //   // Editable PDF text fields
// //   late final TextEditingController _clientTextCtrl;
// //   late final TextEditingController _projectTextCtrl;
// //   late final TextEditingController _whatsIncludedCtrl;
// //   late final TextEditingController _whatsNotIncludedCtrl;
// //   late final TextEditingController _whatIsFreeCtrl;
// //   late final TextEditingController _termsCtrl;
// //   late final TextEditingController _disclaimerCtrl;

// //   @override
// //   void initState() {
// //     super.initState();
// //     final q = widget.quote;
// //     final client = q['clientData'] ?? {};
// //     final project = q['projectDetails'];

// //     _clientTextCtrl = TextEditingController(
// //       text:
// //           'Client Name: ${client['clientName'] ?? ''}\n'
// //           'WhatsApp: ${client['phoneNumber'] ?? 'Not Entered Yet'}\n'
// //           'Email: ${client['email'] ?? 'Not Entered Yet'}',
// //     );
// //     _projectTextCtrl = TextEditingController(
// //       text: (project is Map)
// //           ? 'Project: ${project['projectName'] ?? ''}\n'
// //                 'Site Contact: ${project['siteLocation'] ?? 'Not Entered Yet'}'
// //           : 'Project: ${q['mainQuoteName'] ?? ''}',
// //     );
// //     _whatsIncludedCtrl = TextEditingController(
// //       text: q['whatsIncluded'] ?? _defaultWhatsIncluded,
// //     );
// //     _whatsNotIncludedCtrl = TextEditingController(
// //       text: q['whatsNotIncluded'] ?? _defaultWhatsNotIncluded,
// //     );
// //     _whatIsFreeCtrl = TextEditingController(
// //       text: q['whatIsFree'] ?? _defaultWhatIsFree,
// //     );
// //     _termsCtrl = TextEditingController(
// //       text: q['TermsAndConditions'] ?? _defaultTerms,
// //     );
// //     _disclaimerCtrl = TextEditingController(
// //       text: q['disclaimer'] ?? _defaultDisclaimer,
// //     );
// //   }

// //   @override
// //   void dispose() {
// //     _clientTextCtrl.dispose();
// //     _projectTextCtrl.dispose();
// //     _whatsIncludedCtrl.dispose();
// //     _whatsNotIncludedCtrl.dispose();
// //     _whatIsFreeCtrl.dispose();
// //     _termsCtrl.dispose();
// //     _disclaimerCtrl.dispose();
// //     super.dispose();
// //   }

// //   Future<void> _saveTemplate() async {
// //     setState(() => _saving = true);
// //     try {
// //       await PreSalesQuoteAPIs.updateQuotePDFDetails(
// //         quoteId: widget.quote['_id'].toString(),
// //         clientDataTextArea: _clientTextCtrl.text,
// //         projectDetailsTextArea: _projectTextCtrl.text,
// //         whatsIncluded: _whatsIncludedCtrl.text,
// //         whatsNotIncluded: _whatsNotIncludedCtrl.text,
// //         whatIsFree: _whatIsFreeCtrl.text,
// //         termsAndConditions: _termsCtrl.text,
// //         disclaimer: _disclaimerCtrl.text,
// //         processedConfig: widget.processedConfig,
// //       );
// //       if (mounted) {
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           const SnackBar(
// //             content: Text('Template saved successfully'),
// //             backgroundColor: Color(0xFF5B89FF),
// //             behavior: SnackBarBehavior.floating,
// //           ),
// //         );
// //       }
// //     } catch (e) {
// //       if (mounted) {
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           SnackBar(
// //             content: Text('Failed to save: $e'),
// //             backgroundColor: Colors.red[700],
// //             behavior: SnackBarBehavior.floating,
// //           ),
// //         );
// //       }
// //     } finally {
// //       setState(() => _saving = false);
// //     }
// //   }

// //   void _printPDF() {
// //     // TODO: integrate printing / pdf share
// //     ScaffoldMessenger.of(context).showSnackBar(
// //       const SnackBar(
// //         content: Text('Preparing PDF…'),
// //         behavior: SnackBarBehavior.floating,
// //       ),
// //     );
// //   }

// //   String get _quoteNo => widget.quote['quoteNo'] ?? '—';
// //   String get _quoteName => widget.quote['mainQuoteName'] ?? 'Quote';
// //   Map get _client => widget.quote['clientData'] ?? {};
// //   String get _totalAmount {
// //     final v = widget.quote['totalAmount'] ?? 0;
// //     return '₹${v.toString()}';
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       backgroundColor: const Color(0xFFF8FAFC),
// //       body: Column(
// //         children: [
// //           QuoteStepperHeader(
// //             quote: widget.quote,
// //             currentStep: 5,
// //             onBack: () => Navigator.pop(context),
// //           ),
// //           Expanded(
// //             child: Row(
// //               children: [
// //                 // ── PDF preview panel (center) ───────────────
// //                 Expanded(
// //                   child: SingleChildScrollView(
// //                     padding: const EdgeInsets.all(24),
// //                     child: Center(
// //                       child: ConstrainedBox(
// //                         constraints: const BoxConstraints(maxWidth: 680),
// //                         child: _PDFPreviewCard(
// //                           quoteNo: _quoteNo,
// //                           quoteName: _quoteName,
// //                           client: _client,
// //                           quote: widget.quote,
// //                           totalAmount: _totalAmount,
// //                           whatsIncludedCtrl: _whatsIncludedCtrl,
// //                           whatsNotIncludedCtrl: _whatsNotIncludedCtrl,
// //                           whatIsFreeCtrl: _whatIsFreeCtrl,
// //                           termsCtrl: _termsCtrl,
// //                           disclaimerCtrl: _disclaimerCtrl,
// //                           onSaveTemplate: _saving ? null : _saveTemplate,
// //                           onPrintPDF: _printPDF,
// //                           saving: _saving,
// //                         ),
// //                       ),
// //                     ),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           // Back to Summary bottom button
// //           _BackToSummaryBar(
// //             onTap: () {
// //               // pop back to list
// //               Navigator.of(context).popUntil((r) => r.isFirst);
// //             },
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ─────────────────────────────────────────────────────────────
// // //  PDF Preview Card — mirrors Image 7 layout
// // // ─────────────────────────────────────────────────────────────
// // class _PDFPreviewCard extends StatelessWidget {
// //   final String quoteNo;
// //   final String quoteName;
// //   final Map client;
// //   final Map<String, dynamic> quote;
// //   final String totalAmount;
// //   final TextEditingController whatsIncludedCtrl;
// //   final TextEditingController whatsNotIncludedCtrl;
// //   final TextEditingController whatIsFreeCtrl;
// //   final TextEditingController termsCtrl;
// //   final TextEditingController disclaimerCtrl;
// //   final VoidCallback? onSaveTemplate;
// //   final VoidCallback onPrintPDF;
// //   final bool saving;

// //   const _PDFPreviewCard({
// //     required this.quoteNo,
// //     required this.quoteName,
// //     required this.client,
// //     required this.quote,
// //     required this.totalAmount,
// //     required this.whatsIncludedCtrl,
// //     required this.whatsNotIncludedCtrl,
// //     required this.whatIsFreeCtrl,
// //     required this.termsCtrl,
// //     required this.disclaimerCtrl,
// //     this.onSaveTemplate,
// //     required this.onPrintPDF,
// //     required this.saving,
// //   });

// //   /// Builds the per-unit Execution Scope / Product Estimate cards
// //   /// from quote['config']. Shape mirrors Step 4:
// //   /// { roomId: { rIdx: { prodId: { pIdx: details } } } }
// //   List<Widget> _buildProductCards() {
// //     final config = quote['config'];
// //     if (config is! Map) return [];

// //     final cards = <Widget>[];
// //     int counter = 1;

// //     config.forEach((roomId, roomInsts) {
// //       if (roomInsts is! Map) return;
// //       roomInsts.forEach((rIdx, products) {
// //         if (products is! Map) return;
// //         products.forEach((prodId, instances) {
// //           if (instances is! Map) return;
// //           instances.forEach((pIdx, details) {
// //             if (details is! Map) return;

// //             final h = (details['h'] ?? 0) as num;
// //             final w = (details['w'] ?? 0) as num;
// //             final d = (details['d'] ?? 0) as num;
// //             final plywoodCost = (details['plywoodCost'] ?? 0) as num;
// //             final plywoodName = details['plywoodName']?.toString() ?? '';
// //             final productName =
// //                 details['name']?.toString() ?? prodId.toString();

// //             final area = h * w;
// //             final coreMaterialCost = area * plywoodCost;

// //             cards.add(
// //               _ProductCard(
// //                 index: counter,
// //                 productLabel: productName,
// //                 productTotal: coreMaterialCost,
// //                 length: h,
// //                 height: w,
// //                 depth: d,
// //                 plywoodBrandName: plywoodName,
// //                 coreMaterialCost: coreMaterialCost,
// //                 grandTotal: coreMaterialCost,
// //               ),
// //             );
// //             counter++;
// //           });
// //         });
// //       });
// //     });

// //     return cards;
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(12),
// //         boxShadow: [
// //           BoxShadow(
// //             color: Colors.black.withOpacity(0.06),
// //             blurRadius: 20,
// //             offset: const Offset(0, 4),
// //           ),
// //         ],
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           // ── action buttons row ──────────────────────────
// //           Padding(
// //             padding: const EdgeInsets.all(16),
// //             child: Row(
// //               mainAxisAlignment: MainAxisAlignment.end,
// //               children: [
// //                 OutlinedButton(
// //                   onPressed: saving ? null : onSaveTemplate,
// //                   style: OutlinedButton.styleFrom(
// //                     side: const BorderSide(color: Color(0xFF5B89FF)),
// //                     shape: RoundedRectangleBorder(
// //                       borderRadius: BorderRadius.circular(8),
// //                     ),
// //                     padding: const EdgeInsets.symmetric(
// //                       horizontal: 16,
// //                       vertical: 10,
// //                     ),
// //                   ),
// //                   child: saving
// //                       ? const SizedBox(
// //                           width: 14,
// //                           height: 14,
// //                           child: CircularProgressIndicator(
// //                             strokeWidth: 2,
// //                             color: Color(0xFF5B89FF),
// //                           ),
// //                         )
// //                       : const Text(
// //                           'Save Template Changes',
// //                           style: TextStyle(
// //                             color: Color(0xFF5B89FF),
// //                             fontSize: 12,
// //                             fontWeight: FontWeight.w600,
// //                           ),
// //                         ),
// //                 ),
// //                 const SizedBox(width: 10),
// //                 ElevatedButton(
// //                   onPressed: onPrintPDF,
// //                   style: ElevatedButton.styleFrom(
// //                     backgroundColor: const Color(0xFF22C55E),
// //                     foregroundColor: Colors.white,
// //                     shape: RoundedRectangleBorder(
// //                       borderRadius: BorderRadius.circular(8),
// //                     ),
// //                     padding: const EdgeInsets.symmetric(
// //                       horizontal: 16,
// //                       vertical: 10,
// //                     ),
// //                   ),
// //                   child: const Text(
// //                     'Print PDF',
// //                     style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),

// //           const Divider(height: 1, color: Color(0xFFF1F5FF)),

// //           // ── Company header ──────────────────────────────
// //           _CompanyHeader(quoteNo: quoteNo),

// //           // ── NEW: Registered Entity / Contact / Tax boxes ─
// //           // NOTE: GSTIN, email, and website are intentionally left out —
// //           // getSingleOrganization() does not return these fields yet.
// //           // organizationName / address / organizationPhoneNo come from
// //           // OrganizationAPIs.getSingleOrganization(orgId) — wire that call
// //           // in the parent screen and pass the values down once available.
// //           _OrgInfoRow(
// //             organizationName: quote['organizationName']?.toString() ?? '',
// //             address: quote['organizationAddress']?.toString() ?? '',
// //             phoneNo: quote['organizationPhoneNo']?.toString() ?? '',
// //           ),

// //           const Divider(height: 1, color: Color(0xFFF1F5FF)),

// //           // ── Client + Site info ──────────────────────────
// //           _ClientSiteRow(client: client, quote: quote, quoteNo: quoteNo),

// //           const Divider(height: 1, color: Color(0xFFF1F5FF)),

// //           // ── Editable sections ───────────────────────────
// //           _EditableSection(
// //             color: const Color(0xFF22C55E),
// //             icon: Icons.check_circle_outline,
// //             title: 'WHAT IS INCLUDED',
// //             controller: whatsIncludedCtrl,
// //           ),
// //           _EditableSection(
// //             color: Colors.red,
// //             icon: Icons.cancel_outlined,
// //             title: 'WHAT IS EXCLUDED',
// //             controller: whatsNotIncludedCtrl,
// //           ),
// //           _EditableSection(
// //             color: const Color(0xFF5B89FF),
// //             icon: Icons.card_giftcard_outlined,
// //             title: 'WHAT IS FREE',
// //             controller: whatIsFreeCtrl,
// //           ),
// //           _EditableSection(
// //             color: const Color(0xFFF97316),
// //             icon: Icons.gavel_outlined,
// //             title: 'TERMS & CONDITIONS',
// //             controller: termsCtrl,
// //             minLines: 8,
// //           ),
// //           _EditableSection(
// //             color: const Color(0xFF64748B),
// //             icon: Icons.info_outline,
// //             title: 'PROJECT DISCLAIMER',
// //             controller: disclaimerCtrl,
// //             minLines: 6,
// //           ),

// //           // ── NEW: Execution Scope & Product Estimates ─────
// //           const _SectionDivider(),
// //           const Padding(
// //             padding: EdgeInsets.fromLTRB(20, 8, 20, 16),
// //             child: Text(
// //               'Execution Scope & Product Estimates',
// //               style: TextStyle(
// //                 fontSize: 15,
// //                 fontWeight: FontWeight.w700,
// //                 color: Color(0xFF0F172A),
// //               ),
// //             ),
// //           ),
// //           ..._buildProductCards(),

// //           const SizedBox(height: 24),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ─────────────────────────────────────────────────────────────
// // //  NEW: Registered Entity / Contact Details / Tax Registration
// // //  GSTIN, email, and website are omitted for now — not yet
// // //  returned by getSingleOrganization(). Add them in once the
// // //  backend response includes those fields.
// // // ─────────────────────────────────────────────────────────────
// // class _OrgInfoRow extends StatelessWidget {
// //   final String organizationName;
// //   final String address;
// //   final String phoneNo;

// //   const _OrgInfoRow({
// //     required this.organizationName,
// //     required this.address,
// //     required this.phoneNo,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return Padding(
// //       padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
// //       child: LayoutBuilder(
// //         builder: (context, constraints) {
// //           final isNarrow = constraints.maxWidth < 380;

// //           final registeredEntityBox = _OrgInfoBox(
// //             icon: Icons.badge_outlined,
// //             iconColor: const Color(0xFF5B89FF),
// //             title: 'REGISTERED ENTITY',
// //             child: Text(
// //               [
// //                 if (organizationName.isNotEmpty) organizationName,
// //                 if (address.isNotEmpty) address,
// //               ].join('\n'),
// //               softWrap: true,
// //               style: const TextStyle(
// //                 fontSize: 10.5,
// //                 color: Color(0xFF343D49),
// //                 height: 1.5,
// //               ),
// //             ),
// //           );

// //           final contactDetailsBox = _OrgInfoBox(
// //             icon: Icons.phone_outlined,
// //             iconColor: const Color(0xFFF97316),
// //             title: 'CONTACT DETAILS',
// //             child: Row(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 const Padding(
// //                   padding: EdgeInsets.only(top: 1),
// //                   child: Icon(Icons.call, size: 12, color: Color(0xFF64748B)),
// //                 ),
// //                 const SizedBox(width: 6),
// //                 Expanded(
// //                   child: Text(
// //                     phoneNo.isEmpty ? 'Not Entered Yet' : phoneNo,
// //                     softWrap: true,
// //                     style: const TextStyle(
// //                       fontSize: 10.5,
// //                       color: Color(0xFF343D49),
// //                     ),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           );

// //           if (isNarrow) {
// //             return Column(
// //               children: [
// //                 SizedBox(width: double.infinity, child: registeredEntityBox),
// //                 const SizedBox(height: 12),
// //                 SizedBox(width: double.infinity, child: contactDetailsBox),
// //               ],
// //             );
// //           }

// //           return Row(
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             children: [
// //               Expanded(child: registeredEntityBox),
// //               const SizedBox(width: 12),
// //               Expanded(child: contactDetailsBox),
// //             ],
// //           );
// //         },
// //       ),
// //     );
// //   }
// // }

// // class _OrgInfoBox extends StatelessWidget {
// //   final IconData icon;
// //   final Color iconColor;
// //   final String title;
// //   final Widget child;

// //   const _OrgInfoBox({
// //     required this.icon,
// //     required this.iconColor,
// //     required this.title,
// //     required this.child,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       padding: const EdgeInsets.all(14),
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(8),
// //         border: Border.all(color: const Color(0xFFE2E8F0)),
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Row(
// //             children: [
// //               Icon(icon, size: 13, color: iconColor),
// //               const SizedBox(width: 6),
// //               Text(
// //                 title,
// //                 style: TextStyle(
// //                   fontSize: 10,
// //                   fontWeight: FontWeight.w700,
// //                   color: iconColor,
// //                   letterSpacing: 0.5,
// //                 ),
// //               ),
// //             ],
// //           ),
// //           const SizedBox(height: 8),
// //           child,
// //         ],
// //       ),
// //     );
// //   }
// // }

// // class _SectionDivider extends StatelessWidget {
// //   const _SectionDivider();
// //   @override
// //   Widget build(BuildContext context) =>
// //       const Divider(height: 1, color: Color(0xFFF1F5FF));
// // }

// // // ─────────────────────────────────────────────────────────────
// // //  NEW: Single product/unit card under Execution Scope section
// // // ─────────────────────────────────────────────────────────────
// // class _ProductCard extends StatelessWidget {
// //   final int index;
// //   final String productLabel;
// //   final num productTotal;
// //   final num length;
// //   final num height;
// //   final num depth;
// //   final String plywoodBrandName;
// //   final num coreMaterialCost;
// //   final num grandTotal;

// //   const _ProductCard({
// //     required this.index,
// //     required this.productLabel,
// //     required this.productTotal,
// //     required this.length,
// //     required this.height,
// //     required this.depth,
// //     required this.plywoodBrandName,
// //     required this.coreMaterialCost,
// //     required this.grandTotal,
// //   });

// //   String _money(num v) {
// //     final s = v.round().toString();
// //     final buf = StringBuffer();
// //     final rev = s.split('').reversed.toList();
// //     for (int i = 0; i < rev.length; i++) {
// //       if (i == 3 || (i > 3 && (i - 3) % 2 == 0)) buf.write(',');
// //       buf.write(rev[i]);
// //     }
// //     return '₹${buf.toString().split('').reversed.join()}';
// //   }

// //   /// Auto-generated scope sentence, e.g.:
// //   /// "The fabrication of the wardrobe systems is precisely engineered
// //   ///  utilizing Sharon GOLD-BWP."
// //   String get _scopeText {
// //     final label = productLabel.trim().isEmpty
// //         ? 'modular unit'
// //         : productLabel.trim().toLowerCase();
// //     final brand = plywoodBrandName.trim().isEmpty
// //         ? 'the specified material'
// //         : plywoodBrandName.trim();
// //     return 'The fabrication of the $label systems is precisely engineered '
// //         'utilizing $brand.';
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
// //       clipBehavior: Clip.antiAlias,
// //       decoration: BoxDecoration(
// //         color: const Color(0xFFF8FAFC),
// //         borderRadius: BorderRadius.circular(12),
// //       ),
// //       child: Stack(
// //         children: [
// //           Positioned(
// //             top: 0,
// //             bottom: 0,
// //             left: 0,
// //             child: Container(width: 4, color: const Color(0xFF5B89FF)),
// //           ),
// //           Padding(
// //             padding: const EdgeInsets.all(18),
// //             child: Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Text(
// //                   '$index. $productLabel:',
// //                   style: const TextStyle(
// //                     fontSize: 14,
// //                     fontWeight: FontWeight.w700,
// //                     color: Color(0xFF0F172A),
// //                   ),
// //                 ),
// //                 const SizedBox(height: 4),
// //                 Text(
// //                   'Product Total: ${_money(productTotal)}',
// //                   style: const TextStyle(
// //                     fontSize: 13,
// //                     fontWeight: FontWeight.w700,
// //                     color: Color(0xFF22C55E),
// //                   ),
// //                 ),
// //                 const SizedBox(height: 14),

// //                 // Image placeholder + Technical Dimensions
// //                 LayoutBuilder(
// //                   builder: (context, constraints) {
// //                     final narrow = constraints.maxWidth < 480;
// //                     final imageBox = _ImagePlaceholder();
// //                     final dimsBox = _DimensionsBox(
// //                       length: length,
// //                       height: height,
// //                       depth: depth,
// //                     );
// //                     if (narrow) {
// //                       return Column(
// //                         children: [
// //                           imageBox,
// //                           const SizedBox(height: 12),
// //                           dimsBox,
// //                         ],
// //                       );
// //                     }
// //                     return Row(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         SizedBox(width: 170, child: imageBox),
// //                         const SizedBox(width: 16),
// //                         Expanded(child: dimsBox),
// //                       ],
// //                     );
// //                   },
// //                 ),

// //                 const SizedBox(height: 18),
// //                 const Text(
// //                   'Execution Scope of Work',
// //                   style: TextStyle(
// //                     fontSize: 12,
// //                     fontWeight: FontWeight.w700,
// //                     color: Color(0xFF0F172A),
// //                   ),
// //                 ),
// //                 const SizedBox(height: 8),
// //                 Container(
// //                   width: double.infinity,
// //                   padding: const EdgeInsets.all(12),
// //                   decoration: BoxDecoration(
// //                     color: Colors.white,
// //                     borderRadius: BorderRadius.circular(8),
// //                     border: Border.all(color: const Color(0xFFE2E8F0)),
// //                   ),
// //                   child: Text(
// //                     _scopeText,
// //                     style: const TextStyle(
// //                       fontSize: 11.5,
// //                       color: Color(0xFF5B89FF),
// //                       height: 1.5,
// //                     ),
// //                   ),
// //                 ),

// //                 const SizedBox(height: 18),
// //                 const Text(
// //                   'Material & Brand Specifications',
// //                   style: TextStyle(
// //                     fontSize: 12,
// //                     fontWeight: FontWeight.w700,
// //                     color: Color(0xFF0F172A),
// //                   ),
// //                 ),
// //                 const SizedBox(height: 8),
// //                 _MaterialTable(brandName: plywoodBrandName),

// //                 const SizedBox(height: 18),
// //                 const Text(
// //                   'Cost Break-Up',
// //                   style: TextStyle(
// //                     fontSize: 12,
// //                     fontWeight: FontWeight.w700,
// //                     color: Color(0xFF0F172A),
// //                   ),
// //                 ),
// //                 const SizedBox(height: 8),
// //                 _CostTable(
// //                   coreMaterialCost: coreMaterialCost,
// //                   moneyFmt: _money,
// //                 ),

// //                 const SizedBox(height: 16),
// //                 Align(
// //                   alignment: Alignment.centerRight,
// //                   child: Container(
// //                     padding: const EdgeInsets.symmetric(
// //                       horizontal: 18,
// //                       vertical: 12,
// //                     ),
// //                     decoration: BoxDecoration(
// //                       color: const Color(0xFFEFFDF4),
// //                       borderRadius: BorderRadius.circular(10),
// //                       border: Border.all(color: const Color(0xFFBBF2D0)),
// //                     ),
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.end,
// //                       children: [
// //                         const Text(
// //                           'Grand Total',
// //                           style: TextStyle(
// //                             fontSize: 10,
// //                             color: Color(0xFF64748B),
// //                             fontWeight: FontWeight.w600,
// //                           ),
// //                         ),
// //                         const SizedBox(height: 2),
// //                         Text(
// //                           _money(grandTotal),
// //                           style: const TextStyle(
// //                             fontSize: 16,
// //                             fontWeight: FontWeight.w800,
// //                             color: Color(0xFF22C55E),
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // class _ImagePlaceholder extends StatelessWidget {
// //   @override
// //   Widget build(BuildContext context) {
// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         const Text(
// //           'PRODUCT IMAGE',
// //           style: TextStyle(
// //             fontSize: 9,
// //             fontWeight: FontWeight.w700,
// //             color: Color(0xFF5B89FF),
// //             letterSpacing: 0.4,
// //           ),
// //         ),
// //         const SizedBox(height: 6),
// //         Container(
// //           height: 100,
// //           width: double.infinity,
// //           decoration: BoxDecoration(
// //             color: const Color(0xFFF1F4FA),
// //             borderRadius: BorderRadius.circular(8),
// //             border: Border.all(
// //               color: const Color(0xFF5B89FF).withOpacity(0.35),
// //             ),
// //           ),
// //           child: const Center(
// //             child: Column(
// //               mainAxisAlignment: MainAxisAlignment.center,
// //               children: [
// //                 Icon(
// //                   Icons.cloud_upload_outlined,
// //                   color: Color(0xFF94A3B8),
// //                   size: 20,
// //                 ),
// //                 SizedBox(height: 4),
// //                 Text(
// //                   'Upload 3D Image',
// //                   style: TextStyle(fontSize: 9, color: Color(0xFF94A3B8)),
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ),
// //       ],
// //     );
// //   }
// // }

// // class _DimensionsBox extends StatelessWidget {
// //   final num length;
// //   final num height;
// //   final num depth;
// //   const _DimensionsBox({
// //     required this.length,
// //     required this.height,
// //     required this.depth,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       width: double.infinity,
// //       padding: const EdgeInsets.all(12),
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(8),
// //         border: Border.all(color: const Color(0xFFE2E8F0)),
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Row(
// //             children: const [
// //               SizedBox(
// //                 width: 3,
// //                 height: 12,
// //                 child: ColoredBox(color: Color(0xFF5B89FF)),
// //               ),
// //               SizedBox(width: 6),
// //               Text(
// //                 'TECHNICAL DIMENSIONS',
// //                 style: TextStyle(
// //                   fontSize: 9,
// //                   fontWeight: FontWeight.w700,
// //                   color: Color(0xFF64748B),
// //                   letterSpacing: 0.4,
// //                 ),
// //               ),
// //             ],
// //           ),
// //           const SizedBox(height: 10),
// //           Row(
// //             children: [
// //               _DimChip(
// //                 label: 'LENGTH',
// //                 value: length,
// //                 color: const Color(0xFF5B89FF),
// //               ),
// //               const Padding(
// //                 padding: EdgeInsets.symmetric(horizontal: 6),
// //                 child: Text(
// //                   '×',
// //                   style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
// //                 ),
// //               ),
// //               _DimChip(
// //                 label: 'HEIGHT',
// //                 value: height,
// //                 color: const Color(0xFFF97316),
// //               ),
// //               const Padding(
// //                 padding: EdgeInsets.symmetric(horizontal: 6),
// //                 child: Text(
// //                   '×',
// //                   style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
// //                 ),
// //               ),
// //               _DimChip(
// //                 label: 'DEPTH',
// //                 value: depth,
// //                 color: const Color(0xFF22C55E),
// //               ),
// //             ],
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // class _DimChip extends StatelessWidget {
// //   final String label;
// //   final num value;
// //   final Color color;
// //   const _DimChip({
// //     required this.label,
// //     required this.value,
// //     required this.color,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return Expanded(
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Text(
// //             label,
// //             style: const TextStyle(
// //               fontSize: 8,
// //               color: Color(0xFF94A3B8),
// //               fontWeight: FontWeight.w600,
// //               letterSpacing: 0.3,
// //             ),
// //           ),
// //           const SizedBox(height: 3),
// //           Container(
// //             width: double.infinity,
// //             padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
// //             decoration: BoxDecoration(
// //               color: color.withOpacity(0.08),
// //               borderRadius: BorderRadius.circular(6),
// //             ),
// //             child: Row(
// //               mainAxisAlignment: MainAxisAlignment.center,
// //               children: [
// //                 Text(
// //                   '$value',
// //                   style: TextStyle(
// //                     fontSize: 13,
// //                     fontWeight: FontWeight.w800,
// //                     color: color,
// //                   ),
// //                 ),
// //                 const SizedBox(width: 3),
// //                 const Text(
// //                   'ft',
// //                   style: TextStyle(fontSize: 9, color: Color(0xFF94A3B8)),
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // class _MaterialTable extends StatelessWidget {
// //   final String brandName;
// //   const _MaterialTable({required this.brandName});

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(8),
// //         border: Border.all(color: const Color(0xFFE2E8F0)),
// //       ),
// //       clipBehavior: Clip.antiAlias,
// //       child: Column(
// //         children: [
// //           Container(
// //             color: const Color(0xFFF8FAFC),
// //             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
// //             child: const Row(
// //               children: [
// //                 Expanded(
// //                   flex: 3,
// //                   child: Text(
// //                     'Category',
// //                     style: TextStyle(
// //                       fontSize: 10,
// //                       fontWeight: FontWeight.w700,
// //                       color: Color(0xFF343D49),
// //                     ),
// //                   ),
// //                 ),
// //                 Expanded(
// //                   flex: 4,
// //                   child: Text(
// //                     'Brand',
// //                     style: TextStyle(
// //                       fontSize: 10,
// //                       fontWeight: FontWeight.w700,
// //                       color: Color(0xFF343D49),
// //                     ),
// //                   ),
// //                 ),
// //                 Expanded(
// //                   flex: 5,
// //                   child: Text(
// //                     'Description',
// //                     style: TextStyle(
// //                       fontSize: 10,
// //                       fontWeight: FontWeight.w700,
// //                       color: Color(0xFF343D49),
// //                     ),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           if (brandName.isNotEmpty)
// //             Container(
// //               padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
// //               decoration: const BoxDecoration(
// //                 border: Border(top: BorderSide(color: Color(0xFFF1F5FF))),
// //               ),
// //               child: Row(
// //                 children: [
// //                   const Expanded(
// //                     flex: 3,
// //                     child: Text(
// //                       'Plywood',
// //                       style: TextStyle(fontSize: 11, color: Color(0xFF343D49)),
// //                     ),
// //                   ),
// //                   Expanded(
// //                     flex: 4,
// //                     child: Container(
// //                       padding: const EdgeInsets.symmetric(
// //                         horizontal: 8,
// //                         vertical: 4,
// //                       ),
// //                       decoration: BoxDecoration(
// //                         color: const Color(0xFFEEF3FF),
// //                         borderRadius: BorderRadius.circular(6),
// //                       ),
// //                       child: Text(
// //                         brandName.toUpperCase(),
// //                         style: const TextStyle(
// //                           fontSize: 10,
// //                           fontWeight: FontWeight.w700,
// //                           color: Color(0xFF5B89FF),
// //                         ),
// //                       ),
// //                     ),
// //                   ),
// //                   const Expanded(flex: 5, child: SizedBox()),
// //                 ],
// //               ),
// //             ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // class _CostTable extends StatelessWidget {
// //   final num coreMaterialCost;
// //   final String Function(num) moneyFmt;
// //   const _CostTable({required this.coreMaterialCost, required this.moneyFmt});

// //   @override
// //   Widget build(BuildContext context) {
// //     final lines = <MapEntry<String, num>>[
// //       MapEntry('Core Materials (Plywood & Laminates)', coreMaterialCost),
// //       const MapEntry('Fittings & Accessories', 0),
// //       const MapEntry('Adhesives & Glues', 0),
// //       const MapEntry('Non-Branded Materials', 0),
// //     ];

// //     return Container(
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(8),
// //         border: Border.all(color: const Color(0xFFE2E8F0)),
// //       ),
// //       clipBehavior: Clip.antiAlias,
// //       child: Column(
// //         children: [
// //           Container(
// //             color: const Color(0xFFEEF3FF),
// //             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
// //             child: const Row(
// //               children: [
// //                 Expanded(
// //                   child: Text(
// //                     'Description',
// //                     style: TextStyle(
// //                       fontSize: 10,
// //                       fontWeight: FontWeight.w700,
// //                       color: Color(0xFF343D49),
// //                     ),
// //                   ),
// //                 ),
// //                 Text(
// //                   'Amount (₹)',
// //                   style: TextStyle(
// //                     fontSize: 10,
// //                     fontWeight: FontWeight.w700,
// //                     color: Color(0xFF343D49),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           for (final l in lines)
// //             Container(
// //               padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
// //               decoration: const BoxDecoration(
// //                 border: Border(top: BorderSide(color: Color(0xFFF1F5FF))),
// //               ),
// //               child: Row(
// //                 children: [
// //                   Expanded(
// //                     child: Text(
// //                       l.key,
// //                       style: const TextStyle(
// //                         fontSize: 11,
// //                         color: Color(0xFF343D49),
// //                       ),
// //                     ),
// //                   ),
// //                   Text(
// //                     moneyFmt(l.value),
// //                     style: const TextStyle(
// //                       fontSize: 11,
// //                       fontWeight: FontWeight.w600,
// //                       color: Color(0xFF0F172A),
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ─────────────────────────────────────────────────────────────
// // //  Company header block
// // // ─────────────────────────────────────────────────────────────
// // class _CompanyHeader extends StatelessWidget {
// //   final String quoteNo;
// //   const _CompanyHeader({required this.quoteNo});

// //   @override
// //   Widget build(BuildContext context) {
// //     return Padding(
// //       padding: const EdgeInsets.all(20),
// //       child: LayoutBuilder(
// //         builder: (context, constraints) {
// //           final isNarrow = constraints.maxWidth < 380;

// //           final logoAndName = Row(
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             children: [
// //               Container(
// //                 width: 48,
// //                 height: 48,
// //                 decoration: BoxDecoration(
// //                   color: const Color(0xFFEEF3FF),
// //                   borderRadius: BorderRadius.circular(10),
// //                 ),
// //                 child: const Icon(
// //                   Icons.business,
// //                   color: Color(0xFF5B89FF),
// //                   size: 24,
// //                 ),
// //               ),
// //               const SizedBox(width: 12),
// //               Expanded(
// //                 child: Column(
// //                   crossAxisAlignment: CrossAxisAlignment.start,
// //                   children: [
// //                     Text(
// //                       'VERTICAL LIVING',
// //                       softWrap: true,
// //                       overflow: TextOverflow.visible,
// //                       style: TextStyle(
// //                         fontSize: isNarrow ? 16 : 18,
// //                         fontWeight: FontWeight.w800,
// //                         color: const Color(0xFF5B89FF),
// //                         letterSpacing: 0.3,
// //                         height: 1.2,
// //                       ),
// //                     ),
// //                     const SizedBox(height: 2),
// //                     const Text(
// //                       'PRIDE OF INTERIOR DESIGN & MODULAR EXECUTION',
// //                       softWrap: true,
// //                       style: TextStyle(
// //                         fontSize: 8.5,
// //                         color: Color(0xFF64748B),
// //                         letterSpacing: 0.3,
// //                         height: 1.3,
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             ],
// //           );

// //           final meta = Column(
// //             crossAxisAlignment: isNarrow
// //                 ? CrossAxisAlignment.start
// //                 : CrossAxisAlignment.end,
// //             children: [
// //               _MetaRow('QUOTE REF NO', quoteNo),
// //               _MetaRow('REVISION NO', '01'),
// //               _MetaRow('ISSUE DATE', _today()),
// //             ],
// //           );

// //           if (isNarrow) {
// //             return Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [logoAndName, const SizedBox(height: 14), meta],
// //             );
// //           }

// //           return Row(
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             children: [
// //               Expanded(child: logoAndName),
// //               const SizedBox(width: 12),
// //               meta,
// //             ],
// //           );
// //         },
// //       ),
// //     );
// //   }

// //   String _today() {
// //     final d = DateTime.now();
// //     return '${d.day} ${_month(d.month)} ${d.year}';
// //   }

// //   String _month(int m) => const [
// //     '',
// //     'Jan',
// //     'Feb',
// //     'Mar',
// //     'Apr',
// //     'May',
// //     'Jun',
// //     'Jul',
// //     'Aug',
// //     'Sep',
// //     'Oct',
// //     'Nov',
// //     'Dec',
// //   ][m];
// // }

// // class _MetaRow extends StatelessWidget {
// //   final String label;
// //   final String value;
// //   const _MetaRow(this.label, this.value);

// //   @override
// //   Widget build(BuildContext context) => Padding(
// //     padding: const EdgeInsets.only(bottom: 2),
// //     child: Row(
// //       mainAxisSize: MainAxisSize.min,
// //       children: [
// //         Text(
// //           '$label  ',
// //           style: const TextStyle(
// //             fontSize: 9,
// //             color: Color(0xFF94A3B8),
// //             fontWeight: FontWeight.w500,
// //           ),
// //         ),
// //         Text(
// //           value,
// //           style: const TextStyle(
// //             fontSize: 9,
// //             color: Color(0xFF343D49),
// //             fontWeight: FontWeight.w700,
// //           ),
// //         ),
// //       ],
// //     ),
// //   );
// // }

// // // ─────────────────────────────────────────────────────────────
// // //  Client + Site info row
// // // ─────────────────────────────────────────────────────────────
// // class _ClientSiteRow extends StatelessWidget {
// //   final Map client;
// //   final Map<String, dynamic> quote;
// //   final String quoteNo;
// //   const _ClientSiteRow({
// //     required this.client,
// //     required this.quote,
// //     required this.quoteNo,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     final project = quote['projectDetails'];
// //     final projectName = (project is Map)
// //         ? (project['projectName'] ?? '')
// //         : (quote['mainQuoteName'] ?? '');
// //     final siteLocation = (project is Map)
// //         ? (project['siteLocation'] ?? 'Not Entered Yet')
// //         : 'Not Entered Yet';

// //     return Padding(
// //       padding: const EdgeInsets.all(20),
// //       child: LayoutBuilder(
// //         builder: (context, constraints) {
// //           final isNarrow = constraints.maxWidth < 380;

// //           final clientBox = _InfoBox(
// //             title: 'CLIENT INFO',
// //             rows: [
// //               'Client Name: ${client['clientName'] ?? '—'}',
// //               'WhatsApp: ${client['phoneNumber'] ?? 'Not Entered Yet'}',
// //               'Email: ${client['email'] ?? 'Not Entered Yet'}',
// //             ],
// //           );

// //           final siteBox = _InfoBox(
// //             title: 'SITE CONTACT',
// //             rows: [
// //               'Project: $projectName',
// //               'Site Location: $siteLocation',
// //               'Quote Ref: $quoteNo',
// //             ],
// //           );

// //           if (isNarrow) {
// //             return Column(
// //               children: [
// //                 SizedBox(width: double.infinity, child: clientBox),
// //                 const SizedBox(height: 16),
// //                 SizedBox(width: double.infinity, child: siteBox),
// //               ],
// //             );
// //           }

// //           return Row(
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             children: [
// //               Expanded(child: clientBox),
// //               const SizedBox(width: 16),
// //               Expanded(child: siteBox),
// //             ],
// //           );
// //         },
// //       ),
// //     );
// //   }
// // }

// // class _InfoBox extends StatelessWidget {
// //   final String title;
// //   final List<String> rows;
// //   const _InfoBox({required this.title, required this.rows});

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       padding: const EdgeInsets.all(14),
// //       decoration: BoxDecoration(
// //         color: const Color(0xFFF8FAFF),
// //         borderRadius: BorderRadius.circular(8),
// //         border: Border.all(color: const Color(0xFFE2E8F0)),
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Text(
// //             title,
// //             style: const TextStyle(
// //               fontSize: 10,
// //               fontWeight: FontWeight.w700,
// //               color: Color(0xFF5B89FF),
// //               letterSpacing: 0.5,
// //             ),
// //           ),
// //           const SizedBox(height: 8),
// //           ...rows.map(
// //             (r) => Padding(
// //               padding: const EdgeInsets.only(bottom: 3),
// //               child: Text(
// //                 r,
// //                 style: const TextStyle(fontSize: 11, color: Color(0xFF343D49)),
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ─────────────────────────────────────────────────────────────
// // //  Editable section (what's included, T&C, etc.)
// // // ─────────────────────────────────────────────────────────────
// // class _EditableSection extends StatelessWidget {
// //   final Color color;
// //   final IconData icon;
// //   final String title;
// //   final TextEditingController controller;
// //   final int minLines;

// //   const _EditableSection({
// //     required this.color,
// //     required this.icon,
// //     required this.title,
// //     required this.controller,
// //     this.minLines = 4,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
// //       decoration: BoxDecoration(
// //         color: const Color(0xFFFAFBFF),
// //         borderRadius: BorderRadius.circular(8),
// //         border: Border.all(color: const Color(0xFFF1F5FF)),
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           // section header
// //           ClipRRect(
// //             borderRadius: const BorderRadius.only(
// //               topLeft: Radius.circular(8),
// //               topRight: Radius.circular(8),
// //             ),
// //             child: Stack(
// //               children: [
// //                 Container(
// //                   padding: const EdgeInsets.symmetric(
// //                     horizontal: 14,
// //                     vertical: 10,
// //                   ),
// //                   decoration: BoxDecoration(
// //                     color: color.withOpacity(0.08),
// //                     border: Border(
// //                       bottom: BorderSide(color: color.withOpacity(0.15)),
// //                     ),
// //                   ),
// //                   child: Row(
// //                     children: [
// //                       const SizedBox(width: 3),
// //                       Icon(icon, color: color, size: 14),
// //                       const SizedBox(width: 6),
// //                       Text(
// //                         title,
// //                         style: TextStyle(
// //                           fontSize: 11,
// //                           fontWeight: FontWeight.w700,
// //                           color: color,
// //                           letterSpacing: 0.5,
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //                 Positioned(
// //                   top: 0,
// //                   bottom: 0,
// //                   left: 0,
// //                   child: Container(width: 3, color: color),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           // editable text
// //           Padding(
// //             padding: const EdgeInsets.all(14),
// //             child: TextField(
// //               controller: controller,
// //               minLines: minLines,
// //               maxLines: null,
// //               style: const TextStyle(
// //                 fontSize: 11,
// //                 color: Color(0xFF343D49),
// //                 height: 1.6,
// //               ),
// //               decoration: const InputDecoration(
// //                 border: InputBorder.none,
// //                 isDense: true,
// //                 contentPadding: EdgeInsets.zero,
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ─────────────────────────────────────────────────────────────
// // //  Back to Summary bar
// // // ─────────────────────────────────────────────────────────────
// // class _BackToSummaryBar extends StatelessWidget {
// //   final VoidCallback onTap;
// //   const _BackToSummaryBar({required this.onTap});

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       color: Colors.white,
// //       padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
// //       child: Align(
// //         alignment: Alignment.centerRight,
// //         child: ElevatedButton(
// //           onPressed: onTap,
// //           style: ElevatedButton.styleFrom(
// //             backgroundColor: const Color(0xFF5B89FF),
// //             foregroundColor: Colors.white,
// //             padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
// //             shape: RoundedRectangleBorder(
// //               borderRadius: BorderRadius.circular(10),
// //             ),
// //           ),
// //           child: const Text(
// //             'Back to Summary',
// //             style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }

// // // ─────────────────────────────────────────────────────────────
// // //  Default text constants
// // // ─────────────────────────────────────────────────────────────
// // const _defaultWhatsIncluded = '''• Modular Furniture (As per Approved Design)
// //   Supply and installation of modular furniture strictly as per the final approved designs, layouts, dimensions, and specifications.

// // • Materials & Hardware (As Specified in the Quote)
// //   Quality raw materials including luxury plywood, laminates/finishes, and premium hardware as mentioned in this quotation by brand, model, thickness, and finish.

// // • Factory Finish & Edge-banding (Zero Standard Finish)
// //   Professional factory finish with three-step banding as part of our standard manufacturing process for the selected materials and finishes.''';

// // const _defaultWhatsNotIncluded =
// //     '''• Electrical, Plumbing, Painting & Civil Works (Unless Specifically Quoted)
// //   Electrical work, plumbing work, painting, wall celing/flooring, patchwork, plastering, and any other civil modifications are not included unless they are specifically mentioned in this quotation.

// // • Appliances, Lights & Loose Accessories
// //   Appliances, lights, fixtures, decorative fittings, and loose accessories are not included unless explicitly specified in the quotation.

// // • Debris Removal, Permission & Third-Party Charges
// //   Debris removal, waste disposal, building permissions, society or association charges, parking or loading fees, lift usage charges, and any third-party coordination or approvals are not included unless clearly mentioned in this quotation.''';

// // const _defaultWhatIsFree =
// //     '''Complimentary (Applicable for projects above ₹5,00,000)
// //   • Technical follow-up for space-planning/zoning only
// //   • Includes soft ceiling (false ceiling, patchwork, painting)
// //   • Includes all electrical outlets and accessories
// //   • Subject to Complimentary Terms mentioned in Disclaimer''';

// // const _defaultTerms = '''VERTICAL LIVING – PAYMENT TERMS
// // ─────────────────────────────
// // MILESTONE (AMOUNT / WORK INCLUDED)
// // ● Booking Advance: INR 25,000 (Post site visit, discussion proposal)
// // ● Design Approval: INR 25,000 (15-20 design, site measurements, BOQ)
// // ● Procurement: 40% of total (material purchase, fabrication initiation)
// // ● Execution: 40% of total (installation, finishing, electrical/plumbing)
// // ● Handover: 10% of total (deep clean, cleaning, final handover)

// // PAYMENT TERMS AND CONDITIONS
// // ─────────────────────────────
// // • Delayed Payments: Interest of 2% per month applies after 5 working days.
// // • GST: As applicable by law.
// // • Optimum Clause: Material cost may vary significantly upon actual requirement.''';

// // const _defaultDisclaimer = '''DISCLAIMER: PRELIMINARY ESTIMATE & CHANGE CONTROL
// // ─────────────────────────────
// // 1. PURPOSE OF PRELIMINARY QUOTE: Any quote, estimate or soft-launch pricing is shared solely to help the Client assess feasibility. Final project cost may vary significantly upon actual requirement and design are defined.

// // 2. INDICATIVE NATURE OF QUOTES: Items shown without complete regular stamps, site measurements, material preferences are only indicative and not binding. Final pricing is issued only after design finalization and material selection.

// // 3. DESIGN/STRUCTURAL: All dimensions, finishes, and specifications are based on details approved at the time of quotation. Changes requested after approval will be treated as variations with additional costs.''';
// // import 'dart:convert';
// // import 'package:flutter/material.dart';
// // import 'package:vertical_living/services/quote/presalesquote.dart';
// // import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/quote_stepper_header.dart';

// // class QuotePreviewScreen extends StatefulWidget {
// //   final Map<String, dynamic> quote;
// //   final String organizationId;
// //   final Map<String, dynamic> processedConfig;

// //   const QuotePreviewScreen({
// //     super.key,
// //     required this.quote,
// //     required this.organizationId,
// //     required this.processedConfig,
// //   });

// //   @override
// //   State<QuotePreviewScreen> createState() => _QuotePreviewScreenState();
// // }

// // class _QuotePreviewScreenState extends State<QuotePreviewScreen> {
// //   bool _saving = false;

// //   // Editable PDF text fields
// //   late final TextEditingController _clientTextCtrl;
// //   late final TextEditingController _projectTextCtrl;
// //   late final TextEditingController _whatsIncludedCtrl;
// //   late final TextEditingController _whatsNotIncludedCtrl;
// //   late final TextEditingController _whatIsFreeCtrl;
// //   late final TextEditingController _termsCtrl;
// //   late final TextEditingController _disclaimerCtrl;

// //   @override
// //   void initState() {
// //     super.initState();
// //     final q = widget.quote;
// //     final client = q['clientData'] ?? {};
// //     final project = q['projectDetails'];

// //     _clientTextCtrl = TextEditingController(
// //       text:
// //           'Client Name: ${client['clientName'] ?? ''}\n'
// //           'WhatsApp: ${client['phoneNumber'] ?? 'Not Entered Yet'}\n'
// //           'Email: ${client['email'] ?? 'Not Entered Yet'}',
// //     );
// //     _projectTextCtrl = TextEditingController(
// //       text: (project is Map)
// //           ? 'Project: ${project['projectName'] ?? ''}\n'
// //                 'Site Contact: ${project['siteLocation'] ?? 'Not Entered Yet'}'
// //           : 'Project: ${q['mainQuoteName'] ?? ''}',
// //     );
// //     _whatsIncludedCtrl = TextEditingController(
// //       text: q['whatsIncluded'] ?? _defaultWhatsIncluded,
// //     );
// //     _whatsNotIncludedCtrl = TextEditingController(
// //       text: q['whatsNotIncluded'] ?? _defaultWhatsNotIncluded,
// //     );
// //     _whatIsFreeCtrl = TextEditingController(
// //       text: q['whatIsFree'] ?? _defaultWhatIsFree,
// //     );
// //     _termsCtrl = TextEditingController(
// //       text: q['TermsAndConditions'] ?? _defaultTerms,
// //     );
// //     _disclaimerCtrl = TextEditingController(
// //       text: q['disclaimer'] ?? _defaultDisclaimer,
// //     );
// //   }

// //   @override
// //   void dispose() {
// //     _clientTextCtrl.dispose();
// //     _projectTextCtrl.dispose();
// //     _whatsIncludedCtrl.dispose();
// //     _whatsNotIncludedCtrl.dispose();
// //     _whatIsFreeCtrl.dispose();
// //     _termsCtrl.dispose();
// //     _disclaimerCtrl.dispose();
// //     super.dispose();
// //   }

// //   Future<void> _saveTemplate() async {
// //     setState(() => _saving = true);
// //     try {
// //       await PreSalesQuoteAPIs.updateQuotePDFDetails(
// //         quoteId: widget.quote['_id'].toString(),
// //         clientDataTextArea: _clientTextCtrl.text,
// //         projectDetailsTextArea: _projectTextCtrl.text,
// //         whatsIncluded: _whatsIncludedCtrl.text,
// //         whatsNotIncluded: _whatsNotIncludedCtrl.text,
// //         whatIsFree: _whatIsFreeCtrl.text,
// //         termsAndConditions: _termsCtrl.text,
// //         disclaimer: _disclaimerCtrl.text,
// //         processedConfig: widget.processedConfig,
// //       );
// //       if (mounted) {
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           const SnackBar(
// //             content: Text('Template saved successfully'),
// //             backgroundColor: Color(0xFF5B89FF),
// //             behavior: SnackBarBehavior.floating,
// //           ),
// //         );
// //       }
// //     } catch (e) {
// //       if (mounted) {
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           SnackBar(
// //             content: Text('Failed to save: $e'),
// //             backgroundColor: Colors.red[700],
// //             behavior: SnackBarBehavior.floating,
// //           ),
// //         );
// //       }
// //     } finally {
// //       setState(() => _saving = false);
// //     }
// //   }

// //   void _printPDF() {
// //     // TODO: integrate printing / pdf share
// //     ScaffoldMessenger.of(context).showSnackBar(
// //       const SnackBar(
// //         content: Text('Preparing PDF…'),
// //         behavior: SnackBarBehavior.floating,
// //       ),
// //     );
// //   }

// //   String get _quoteNo => widget.quote['quoteNo'] ?? '—';
// //   String get _quoteName => widget.quote['mainQuoteName'] ?? 'Quote';
// //   Map get _client => widget.quote['clientData'] ?? {};
// //   String get _totalAmount {
// //     final v = widget.quote['totalAmount'] ?? 0;
// //     return '₹${v.toString()}';
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       backgroundColor: const Color(0xFFF8FAFC),
// //       body: Column(
// //         children: [
// //           QuoteStepperHeader(
// //             quote: widget.quote,
// //             currentStep: 5,
// //             onBack: () => Navigator.pop(context),
// //           ),
// //           Expanded(
// //             child: Row(
// //               children: [
// //                 // ── PDF preview panel (center) ───────────────
// //                 Expanded(
// //                   child: SingleChildScrollView(
// //                     padding: const EdgeInsets.all(24),
// //                     child: Center(
// //                       child: ConstrainedBox(
// //                         constraints: const BoxConstraints(maxWidth: 680),
// //                         child: _PDFPreviewCard(
// //                           quoteNo: _quoteNo,
// //                           quoteName: _quoteName,
// //                           client: _client,
// //                           quote: widget.quote,
// //                           totalAmount: _totalAmount,
// //                           whatsIncludedCtrl: _whatsIncludedCtrl,
// //                           whatsNotIncludedCtrl: _whatsNotIncludedCtrl,
// //                           whatIsFreeCtrl: _whatIsFreeCtrl,
// //                           termsCtrl: _termsCtrl,
// //                           disclaimerCtrl: _disclaimerCtrl,
// //                           onSaveTemplate: _saving ? null : _saveTemplate,
// //                           onPrintPDF: _printPDF,
// //                           saving: _saving,
// //                         ),
// //                       ),
// //                     ),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           // Back to Summary bottom button
// //           _BackToSummaryBar(
// //             onTap: () {
// //               // pop back to list
// //               Navigator.of(context).popUntil((r) => r.isFirst);
// //             },
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ─────────────────────────────────────────────────────────────
// // //  PDF Preview Card — mirrors Image 7 layout
// // // ─────────────────────────────────────────────────────────────
// // class _PDFPreviewCard extends StatelessWidget {
// //   final String quoteNo;
// //   final String quoteName;
// //   final Map client;
// //   final Map<String, dynamic> quote;
// //   final String totalAmount;
// //   final TextEditingController whatsIncludedCtrl;
// //   final TextEditingController whatsNotIncludedCtrl;
// //   final TextEditingController whatIsFreeCtrl;
// //   final TextEditingController termsCtrl;
// //   final TextEditingController disclaimerCtrl;
// //   final VoidCallback? onSaveTemplate;
// //   final VoidCallback onPrintPDF;
// //   final bool saving;

// //   const _PDFPreviewCard({
// //     required this.quoteNo,
// //     required this.quoteName,
// //     required this.client,
// //     required this.quote,
// //     required this.totalAmount,
// //     required this.whatsIncludedCtrl,
// //     required this.whatsNotIncludedCtrl,
// //     required this.whatIsFreeCtrl,
// //     required this.termsCtrl,
// //     required this.disclaimerCtrl,
// //     this.onSaveTemplate,
// //     required this.onPrintPDF,
// //     required this.saving,
// //   });

// //   /// Builds the per-unit Execution Scope / Product Estimate cards
// //   /// from quote['config']. Shape mirrors Step 4:
// //   /// { roomId: { rIdx: { prodId: { pIdx: details } } } }
// //   List<Widget> _buildProductCards() {
// //     final config = quote['config'];
// //     if (config is! Map) return [];

// //     final cards = <Widget>[];
// //     int counter = 1;

// //     config.forEach((roomId, roomInsts) {
// //       if (roomInsts is! Map) return;
// //       roomInsts.forEach((rIdx, products) {
// //         if (products is! Map) return;
// //         products.forEach((prodId, instances) {
// //           if (instances is! Map) return;
// //           instances.forEach((pIdx, details) {
// //             if (details is! Map) return;

// //             final h = (details['h'] ?? 0) as num;
// //             final w = (details['w'] ?? 0) as num;
// //             final d = (details['d'] ?? 0) as num;
// //             final plywoodCost = (details['plywoodCost'] ?? 0) as num;
// //             final plywoodName = details['plywoodName']?.toString() ?? '';
// //             final productName =
// //                 details['name']?.toString() ?? prodId.toString();

// //             final area = h * w;
// //             final coreMaterialCost = area * plywoodCost;

// //             cards.add(
// //               _ProductCard(
// //                 index: counter,
// //                 productLabel: productName,
// //                 productTotal: coreMaterialCost,
// //                 length: h,
// //                 height: w,
// //                 depth: d,
// //                 plywoodBrandName: plywoodName,
// //                 coreMaterialCost: coreMaterialCost,
// //                 grandTotal: coreMaterialCost,
// //               ),
// //             );
// //             counter++;
// //           });
// //         });
// //       });
// //     });

// //     return cards;
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(12),
// //         boxShadow: [
// //           BoxShadow(
// //             color: Colors.black.withOpacity(0.06),
// //             blurRadius: 20,
// //             offset: const Offset(0, 4),
// //           ),
// //         ],
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           // ── action buttons row ──────────────────────────
// //           Padding(
// //             padding: const EdgeInsets.all(16),
// //             child: LayoutBuilder(
// //               builder: (context, constraints) {
// //                 final isNarrow = constraints.maxWidth < 360;

// //                 final saveButton = OutlinedButton(
// //                   onPressed: saving ? null : onSaveTemplate,
// //                   style: OutlinedButton.styleFrom(
// //                     side: const BorderSide(color: Color(0xFF5B89FF)),
// //                     shape: RoundedRectangleBorder(
// //                       borderRadius: BorderRadius.circular(8),
// //                     ),
// //                     padding: const EdgeInsets.symmetric(
// //                       horizontal: 16,
// //                       vertical: 10,
// //                     ),
// //                   ),
// //                   child: saving
// //                       ? const SizedBox(
// //                           width: 14,
// //                           height: 14,
// //                           child: CircularProgressIndicator(
// //                             strokeWidth: 2,
// //                             color: Color(0xFF5B89FF),
// //                           ),
// //                         )
// //                       : const Text(
// //                           'Save Template Changes',
// //                           style: TextStyle(
// //                             color: Color(0xFF5B89FF),
// //                             fontSize: 12,
// //                             fontWeight: FontWeight.w600,
// //                           ),
// //                         ),
// //                 );

// //                 final printButton = ElevatedButton(
// //                   onPressed: onPrintPDF,
// //                   style: ElevatedButton.styleFrom(
// //                     backgroundColor: const Color(0xFF22C55E),
// //                     foregroundColor: Colors.white,
// //                     shape: RoundedRectangleBorder(
// //                       borderRadius: BorderRadius.circular(8),
// //                     ),
// //                     padding: const EdgeInsets.symmetric(
// //                       horizontal: 16,
// //                       vertical: 10,
// //                     ),
// //                   ),
// //                   child: const Text(
// //                     'Print PDF',
// //                     style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
// //                   ),
// //                 );

// //                 if (isNarrow) {
// //                   return Column(
// //                     crossAxisAlignment: CrossAxisAlignment.stretch,
// //                     children: [
// //                       saveButton,
// //                       const SizedBox(height: 10),
// //                       printButton,
// //                     ],
// //                   );
// //                 }

// //                 return Row(
// //                   mainAxisAlignment: MainAxisAlignment.end,
// //                   children: [
// //                     saveButton,
// //                     const SizedBox(width: 10),
// //                     printButton,
// //                   ],
// //                 );
// //               },
// //             ),
// //           ),

// //           const Divider(height: 1, color: Color(0xFFF1F5FF)),

// //           // ── Company header ──────────────────────────────
// //           _CompanyHeader(quoteNo: quoteNo),

// //           // ── NEW: Registered Entity / Contact / Tax boxes ─
// //           // NOTE: GSTIN, email, and website are intentionally left out —
// //           // getSingleOrganization() does not return these fields yet.
// //           // organizationName / address / organizationPhoneNo come from
// //           // OrganizationAPIs.getSingleOrganization(orgId) — wire that call
// //           // in the parent screen and pass the values down once available.
// //           _OrgInfoRow(
// //             organizationName: quote['organizationName']?.toString() ?? '',
// //             address: quote['organizationAddress']?.toString() ?? '',
// //             phoneNo: quote['organizationPhoneNo']?.toString() ?? '',
// //           ),

// //           const Divider(height: 1, color: Color(0xFFF1F5FF)),

// //           // ── Client + Site info ──────────────────────────
// //           _ClientSiteRow(client: client, quote: quote, quoteNo: quoteNo),

// //           const Divider(height: 1, color: Color(0xFFF1F5FF)),

// //           // ── Editable sections ───────────────────────────
// //           _EditableSection(
// //             color: const Color(0xFF22C55E),
// //             icon: Icons.check_circle_outline,
// //             title: 'WHAT IS INCLUDED',
// //             controller: whatsIncludedCtrl,
// //           ),
// //           _EditableSection(
// //             color: Colors.red,
// //             icon: Icons.cancel_outlined,
// //             title: 'WHAT IS EXCLUDED',
// //             controller: whatsNotIncludedCtrl,
// //           ),
// //           _EditableSection(
// //             color: const Color(0xFF5B89FF),
// //             icon: Icons.card_giftcard_outlined,
// //             title: 'WHAT IS FREE',
// //             controller: whatIsFreeCtrl,
// //           ),
// //           _EditableSection(
// //             color: const Color(0xFFF97316),
// //             icon: Icons.gavel_outlined,
// //             title: 'TERMS & CONDITIONS',
// //             controller: termsCtrl,
// //             minLines: 8,
// //           ),
// //           _EditableSection(
// //             color: const Color(0xFF64748B),
// //             icon: Icons.info_outline,
// //             title: 'PROJECT DISCLAIMER',
// //             controller: disclaimerCtrl,
// //             minLines: 6,
// //           ),

// //           // ── NEW: Execution Scope & Product Estimates ─────
// //           const _SectionDivider(),
// //           const Padding(
// //             padding: EdgeInsets.fromLTRB(20, 8, 20, 16),
// //             child: Text(
// //               'Execution Scope & Product Estimates',
// //               style: TextStyle(
// //                 fontSize: 15,
// //                 fontWeight: FontWeight.w700,
// //                 color: Color(0xFF0F172A),
// //               ),
// //             ),
// //           ),
// //           ..._buildProductCards(),

// //           const SizedBox(height: 24),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ─────────────────────────────────────────────────────────────
// // //  NEW: Registered Entity / Contact Details / Tax Registration
// // //  GSTIN, email, and website are omitted for now — not yet
// // //  returned by getSingleOrganization(). Add them in once the
// // //  backend response includes those fields.
// // // ─────────────────────────────────────────────────────────────
// // class _OrgInfoRow extends StatelessWidget {
// //   final String organizationName;
// //   final String address;
// //   final String phoneNo;

// //   const _OrgInfoRow({
// //     required this.organizationName,
// //     required this.address,
// //     required this.phoneNo,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return Padding(
// //       padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
// //       child: LayoutBuilder(
// //         builder: (context, constraints) {
// //           final isNarrow = constraints.maxWidth < 380;

// //           final registeredEntityBox = _OrgInfoBox(
// //             icon: Icons.badge_outlined,
// //             iconColor: const Color(0xFF5B89FF),
// //             title: 'REGISTERED ENTITY',
// //             child: Text(
// //               [
// //                 if (organizationName.isNotEmpty) organizationName,
// //                 if (address.isNotEmpty) address,
// //               ].join('\n'),
// //               softWrap: true,
// //               style: const TextStyle(
// //                 fontSize: 10.5,
// //                 color: Color(0xFF343D49),
// //                 height: 1.5,
// //               ),
// //             ),
// //           );

// //           final contactDetailsBox = _OrgInfoBox(
// //             icon: Icons.phone_outlined,
// //             iconColor: const Color(0xFFF97316),
// //             title: 'CONTACT DETAILS',
// //             child: Row(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 const Padding(
// //                   padding: EdgeInsets.only(top: 1),
// //                   child: Icon(Icons.call, size: 12, color: Color(0xFF64748B)),
// //                 ),
// //                 const SizedBox(width: 6),
// //                 Expanded(
// //                   child: Text(
// //                     phoneNo.isEmpty ? 'Not Entered Yet' : phoneNo,
// //                     softWrap: true,
// //                     style: const TextStyle(
// //                       fontSize: 10.5,
// //                       color: Color(0xFF343D49),
// //                     ),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           );

// //           if (isNarrow) {
// //             return Column(
// //               children: [
// //                 SizedBox(width: double.infinity, child: registeredEntityBox),
// //                 const SizedBox(height: 12),
// //                 SizedBox(width: double.infinity, child: contactDetailsBox),
// //               ],
// //             );
// //           }

// //           return Row(
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             children: [
// //               Expanded(child: registeredEntityBox),
// //               const SizedBox(width: 12),
// //               Expanded(child: contactDetailsBox),
// //             ],
// //           );
// //         },
// //       ),
// //     );
// //   }
// // }

// // class _OrgInfoBox extends StatelessWidget {
// //   final IconData icon;
// //   final Color iconColor;
// //   final String title;
// //   final Widget child;

// //   const _OrgInfoBox({
// //     required this.icon,
// //     required this.iconColor,
// //     required this.title,
// //     required this.child,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       padding: const EdgeInsets.all(14),
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(8),
// //         border: Border.all(color: const Color(0xFFE2E8F0)),
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Row(
// //             children: [
// //               Icon(icon, size: 13, color: iconColor),
// //               const SizedBox(width: 6),
// //               Text(
// //                 title,
// //                 style: TextStyle(
// //                   fontSize: 10,
// //                   fontWeight: FontWeight.w700,
// //                   color: iconColor,
// //                   letterSpacing: 0.5,
// //                 ),
// //               ),
// //             ],
// //           ),
// //           const SizedBox(height: 8),
// //           child,
// //         ],
// //       ),
// //     );
// //   }
// // }

// // class _SectionDivider extends StatelessWidget {
// //   const _SectionDivider();
// //   @override
// //   Widget build(BuildContext context) =>
// //       const Divider(height: 1, color: Color(0xFFF1F5FF));
// // }

// // // ─────────────────────────────────────────────────────────────
// // //  NEW: Single product/unit card under Execution Scope section
// // // ─────────────────────────────────────────────────────────────
// // class _ProductCard extends StatelessWidget {
// //   final int index;
// //   final String productLabel;
// //   final num productTotal;
// //   final num length;
// //   final num height;
// //   final num depth;
// //   final String plywoodBrandName;
// //   final num coreMaterialCost;
// //   final num grandTotal;

// //   const _ProductCard({
// //     required this.index,
// //     required this.productLabel,
// //     required this.productTotal,
// //     required this.length,
// //     required this.height,
// //     required this.depth,
// //     required this.plywoodBrandName,
// //     required this.coreMaterialCost,
// //     required this.grandTotal,
// //   });

// //   String _money(num v) {
// //     final s = v.round().toString();
// //     final buf = StringBuffer();
// //     final rev = s.split('').reversed.toList();
// //     for (int i = 0; i < rev.length; i++) {
// //       if (i == 3 || (i > 3 && (i - 3) % 2 == 0)) buf.write(',');
// //       buf.write(rev[i]);
// //     }
// //     return '₹${buf.toString().split('').reversed.join()}';
// //   }

// //   /// Auto-generated scope sentence, e.g.:
// //   /// "The fabrication of the wardrobe systems is precisely engineered
// //   ///  utilizing Sharon GOLD-BWP."
// //   String get _scopeText {
// //     final label = productLabel.trim().isEmpty
// //         ? 'modular unit'
// //         : productLabel.trim().toLowerCase();
// //     final brand = plywoodBrandName.trim().isEmpty
// //         ? 'the specified material'
// //         : plywoodBrandName.trim();
// //     return 'The fabrication of the $label systems is precisely engineered '
// //         'utilizing $brand.';
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
// //       clipBehavior: Clip.antiAlias,
// //       decoration: BoxDecoration(
// //         color: const Color(0xFFF8FAFC),
// //         borderRadius: BorderRadius.circular(12),
// //       ),
// //       child: Stack(
// //         children: [
// //           Positioned(
// //             top: 0,
// //             bottom: 0,
// //             left: 0,
// //             child: Container(width: 4, color: const Color(0xFF5B89FF)),
// //           ),
// //           Padding(
// //             padding: const EdgeInsets.all(18),
// //             child: Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Text(
// //                   '$index. $productLabel:',
// //                   style: const TextStyle(
// //                     fontSize: 14,
// //                     fontWeight: FontWeight.w700,
// //                     color: Color(0xFF0F172A),
// //                   ),
// //                 ),
// //                 const SizedBox(height: 4),
// //                 Text(
// //                   'Product Total: ${_money(productTotal)}',
// //                   style: const TextStyle(
// //                     fontSize: 13,
// //                     fontWeight: FontWeight.w700,
// //                     color: Color(0xFF22C55E),
// //                   ),
// //                 ),
// //                 const SizedBox(height: 14),

// //                 // Image placeholder + Technical Dimensions
// //                 LayoutBuilder(
// //                   builder: (context, constraints) {
// //                     final narrow = constraints.maxWidth < 480;
// //                     final imageBox = _ImagePlaceholder();
// //                     final dimsBox = _DimensionsBox(
// //                       length: length,
// //                       height: height,
// //                       depth: depth,
// //                     );
// //                     if (narrow) {
// //                       return Column(
// //                         children: [
// //                           imageBox,
// //                           const SizedBox(height: 12),
// //                           dimsBox,
// //                         ],
// //                       );
// //                     }
// //                     return Row(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         SizedBox(width: 170, child: imageBox),
// //                         const SizedBox(width: 16),
// //                         Expanded(child: dimsBox),
// //                       ],
// //                     );
// //                   },
// //                 ),

// //                 const SizedBox(height: 18),
// //                 const Text(
// //                   'Execution Scope of Work',
// //                   style: TextStyle(
// //                     fontSize: 12,
// //                     fontWeight: FontWeight.w700,
// //                     color: Color(0xFF0F172A),
// //                   ),
// //                 ),
// //                 const SizedBox(height: 8),
// //                 Container(
// //                   width: double.infinity,
// //                   padding: const EdgeInsets.all(12),
// //                   decoration: BoxDecoration(
// //                     color: Colors.white,
// //                     borderRadius: BorderRadius.circular(8),
// //                     border: Border.all(color: const Color(0xFFE2E8F0)),
// //                   ),
// //                   child: Text(
// //                     _scopeText,
// //                     style: const TextStyle(
// //                       fontSize: 11.5,
// //                       color: Color(0xFF5B89FF),
// //                       height: 1.5,
// //                     ),
// //                   ),
// //                 ),

// //                 const SizedBox(height: 18),
// //                 const Text(
// //                   'Material & Brand Specifications',
// //                   style: TextStyle(
// //                     fontSize: 12,
// //                     fontWeight: FontWeight.w700,
// //                     color: Color(0xFF0F172A),
// //                   ),
// //                 ),
// //                 const SizedBox(height: 8),
// //                 _MaterialTable(brandName: plywoodBrandName),

// //                 const SizedBox(height: 18),
// //                 const Text(
// //                   'Cost Break-Up',
// //                   style: TextStyle(
// //                     fontSize: 12,
// //                     fontWeight: FontWeight.w700,
// //                     color: Color(0xFF0F172A),
// //                   ),
// //                 ),
// //                 const SizedBox(height: 8),
// //                 _CostTable(
// //                   coreMaterialCost: coreMaterialCost,
// //                   moneyFmt: _money,
// //                 ),

// //                 const SizedBox(height: 16),
// //                 Align(
// //                   alignment: Alignment.centerRight,
// //                   child: Container(
// //                     padding: const EdgeInsets.symmetric(
// //                       horizontal: 18,
// //                       vertical: 12,
// //                     ),
// //                     decoration: BoxDecoration(
// //                       color: const Color(0xFFEFFDF4),
// //                       borderRadius: BorderRadius.circular(10),
// //                       border: Border.all(color: const Color(0xFFBBF2D0)),
// //                     ),
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.end,
// //                       children: [
// //                         const Text(
// //                           'Grand Total',
// //                           style: TextStyle(
// //                             fontSize: 10,
// //                             color: Color(0xFF64748B),
// //                             fontWeight: FontWeight.w600,
// //                           ),
// //                         ),
// //                         const SizedBox(height: 2),
// //                         Text(
// //                           _money(grandTotal),
// //                           style: const TextStyle(
// //                             fontSize: 16,
// //                             fontWeight: FontWeight.w800,
// //                             color: Color(0xFF22C55E),
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // class _ImagePlaceholder extends StatelessWidget {
// //   @override
// //   Widget build(BuildContext context) {
// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         const Text(
// //           'PRODUCT IMAGE',
// //           style: TextStyle(
// //             fontSize: 9,
// //             fontWeight: FontWeight.w700,
// //             color: Color(0xFF5B89FF),
// //             letterSpacing: 0.4,
// //           ),
// //         ),
// //         const SizedBox(height: 6),
// //         Container(
// //           height: 100,
// //           width: double.infinity,
// //           decoration: BoxDecoration(
// //             color: const Color(0xFFF1F4FA),
// //             borderRadius: BorderRadius.circular(8),
// //             border: Border.all(
// //               color: const Color(0xFF5B89FF).withOpacity(0.35),
// //             ),
// //           ),
// //           child: const Center(
// //             child: Column(
// //               mainAxisAlignment: MainAxisAlignment.center,
// //               children: [
// //                 Icon(
// //                   Icons.cloud_upload_outlined,
// //                   color: Color(0xFF94A3B8),
// //                   size: 20,
// //                 ),
// //                 SizedBox(height: 4),
// //                 Text(
// //                   'Upload 3D Image',
// //                   style: TextStyle(fontSize: 9, color: Color(0xFF94A3B8)),
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ),
// //       ],
// //     );
// //   }
// // }

// // class _DimensionsBox extends StatelessWidget {
// //   final num length;
// //   final num height;
// //   final num depth;
// //   const _DimensionsBox({
// //     required this.length,
// //     required this.height,
// //     required this.depth,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       width: double.infinity,
// //       padding: const EdgeInsets.all(12),
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(8),
// //         border: Border.all(color: const Color(0xFFE2E8F0)),
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Row(
// //             children: const [
// //               SizedBox(
// //                 width: 3,
// //                 height: 12,
// //                 child: ColoredBox(color: Color(0xFF5B89FF)),
// //               ),
// //               SizedBox(width: 6),
// //               Text(
// //                 'TECHNICAL DIMENSIONS',
// //                 style: TextStyle(
// //                   fontSize: 9,
// //                   fontWeight: FontWeight.w700,
// //                   color: Color(0xFF64748B),
// //                   letterSpacing: 0.4,
// //                 ),
// //               ),
// //             ],
// //           ),
// //           const SizedBox(height: 10),
// //           Row(
// //             children: [
// //               _DimChip(
// //                 label: 'LENGTH',
// //                 value: length,
// //                 color: const Color(0xFF5B89FF),
// //               ),
// //               const SizedBox(
// //                 width: 14,
// //                 child: Center(
// //                   child: Text(
// //                     '×',
// //                     style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
// //                   ),
// //                 ),
// //               ),
// //               _DimChip(
// //                 label: 'HEIGHT',
// //                 value: height,
// //                 color: const Color(0xFFF97316),
// //               ),
// //               const SizedBox(
// //                 width: 14,
// //                 child: Center(
// //                   child: Text(
// //                     '×',
// //                     style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
// //                   ),
// //                 ),
// //               ),
// //               _DimChip(
// //                 label: 'DEPTH',
// //                 value: depth,
// //                 color: const Color(0xFF22C55E),
// //               ),
// //             ],
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // class _DimChip extends StatelessWidget {
// //   final String label;
// //   final num value;
// //   final Color color;
// //   const _DimChip({
// //     required this.label,
// //     required this.value,
// //     required this.color,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return Expanded(
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Text(
// //             label,
// //             style: const TextStyle(
// //               fontSize: 8,
// //               color: Color(0xFF94A3B8),
// //               fontWeight: FontWeight.w600,
// //               letterSpacing: 0.3,
// //             ),
// //           ),
// //           const SizedBox(height: 3),
// //           Container(
// //             width: double.infinity,
// //             padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
// //             decoration: BoxDecoration(
// //               color: color.withOpacity(0.08),
// //               borderRadius: BorderRadius.circular(6),
// //             ),
// //             child: Row(
// //               mainAxisAlignment: MainAxisAlignment.center,
// //               children: [
// //                 Text(
// //                   '$value',
// //                   style: TextStyle(
// //                     fontSize: 13,
// //                     fontWeight: FontWeight.w800,
// //                     color: color,
// //                   ),
// //                 ),
// //                 const SizedBox(width: 3),
// //                 const Text(
// //                   'ft',
// //                   style: TextStyle(fontSize: 9, color: Color(0xFF94A3B8)),
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // class _MaterialTable extends StatelessWidget {
// //   final String brandName;
// //   const _MaterialTable({required this.brandName});

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(8),
// //         border: Border.all(color: const Color(0xFFE2E8F0)),
// //       ),
// //       clipBehavior: Clip.antiAlias,
// //       child: Column(
// //         children: [
// //           Container(
// //             color: const Color(0xFFF8FAFC),
// //             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
// //             child: const Row(
// //               children: [
// //                 Expanded(
// //                   flex: 3,
// //                   child: Text(
// //                     'Category',
// //                     style: TextStyle(
// //                       fontSize: 10,
// //                       fontWeight: FontWeight.w700,
// //                       color: Color(0xFF343D49),
// //                     ),
// //                   ),
// //                 ),
// //                 Expanded(
// //                   flex: 4,
// //                   child: Text(
// //                     'Brand',
// //                     style: TextStyle(
// //                       fontSize: 10,
// //                       fontWeight: FontWeight.w700,
// //                       color: Color(0xFF343D49),
// //                     ),
// //                   ),
// //                 ),
// //                 Expanded(
// //                   flex: 5,
// //                   child: Text(
// //                     'Description',
// //                     style: TextStyle(
// //                       fontSize: 10,
// //                       fontWeight: FontWeight.w700,
// //                       color: Color(0xFF343D49),
// //                     ),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           if (brandName.isNotEmpty)
// //             Container(
// //               padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
// //               decoration: const BoxDecoration(
// //                 border: Border(top: BorderSide(color: Color(0xFFF1F5FF))),
// //               ),
// //               child: Row(
// //                 children: [
// //                   const Expanded(
// //                     flex: 3,
// //                     child: Text(
// //                       'Plywood',
// //                       style: TextStyle(fontSize: 11, color: Color(0xFF343D49)),
// //                     ),
// //                   ),
// //                   Expanded(
// //                     flex: 4,
// //                     child: Container(
// //                       padding: const EdgeInsets.symmetric(
// //                         horizontal: 8,
// //                         vertical: 4,
// //                       ),
// //                       decoration: BoxDecoration(
// //                         color: const Color(0xFFEEF3FF),
// //                         borderRadius: BorderRadius.circular(6),
// //                       ),
// //                       child: Text(
// //                         brandName.toUpperCase(),
// //                         softWrap: true,
// //                         overflow: TextOverflow.visible,
// //                         style: const TextStyle(
// //                           fontSize: 9.5,
// //                           fontWeight: FontWeight.w700,
// //                           color: Color(0xFF5B89FF),
// //                           height: 1.3,
// //                         ),
// //                       ),
// //                     ),
// //                   ),
// //                   const Expanded(flex: 5, child: SizedBox()),
// //                 ],
// //               ),
// //             ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // class _CostTable extends StatelessWidget {
// //   final num coreMaterialCost;
// //   final String Function(num) moneyFmt;
// //   const _CostTable({required this.coreMaterialCost, required this.moneyFmt});

// //   @override
// //   Widget build(BuildContext context) {
// //     final lines = <MapEntry<String, num>>[
// //       MapEntry('Core Materials (Plywood & Laminates)', coreMaterialCost),
// //       const MapEntry('Fittings & Accessories', 0),
// //       const MapEntry('Adhesives & Glues', 0),
// //       const MapEntry('Non-Branded Materials', 0),
// //     ];

// //     return Container(
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(8),
// //         border: Border.all(color: const Color(0xFFE2E8F0)),
// //       ),
// //       clipBehavior: Clip.antiAlias,
// //       child: Column(
// //         children: [
// //           Container(
// //             color: const Color(0xFFEEF3FF),
// //             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
// //             child: const Row(
// //               children: [
// //                 Expanded(
// //                   child: Text(
// //                     'Description',
// //                     style: TextStyle(
// //                       fontSize: 10,
// //                       fontWeight: FontWeight.w700,
// //                       color: Color(0xFF343D49),
// //                     ),
// //                   ),
// //                 ),
// //                 Text(
// //                   'Amount (₹)',
// //                   style: TextStyle(
// //                     fontSize: 10,
// //                     fontWeight: FontWeight.w700,
// //                     color: Color(0xFF343D49),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           for (final l in lines)
// //             Container(
// //               padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
// //               decoration: const BoxDecoration(
// //                 border: Border(top: BorderSide(color: Color(0xFFF1F5FF))),
// //               ),
// //               child: Row(
// //                 children: [
// //                   Expanded(
// //                     child: Text(
// //                       l.key,
// //                       style: const TextStyle(
// //                         fontSize: 11,
// //                         color: Color(0xFF343D49),
// //                       ),
// //                     ),
// //                   ),
// //                   Text(
// //                     moneyFmt(l.value),
// //                     style: const TextStyle(
// //                       fontSize: 11,
// //                       fontWeight: FontWeight.w600,
// //                       color: Color(0xFF0F172A),
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ─────────────────────────────────────────────────────────────
// // //  Company header block
// // // ─────────────────────────────────────────────────────────────
// // class _CompanyHeader extends StatelessWidget {
// //   final String quoteNo;
// //   const _CompanyHeader({required this.quoteNo});

// //   @override
// //   Widget build(BuildContext context) {
// //     return Padding(
// //       padding: const EdgeInsets.all(20),
// //       child: LayoutBuilder(
// //         builder: (context, constraints) {
// //           final isNarrow = constraints.maxWidth < 380;

// //           final logoAndName = Row(
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             children: [
// //               Container(
// //                 width: 48,
// //                 height: 48,
// //                 decoration: BoxDecoration(
// //                   color: const Color(0xFFEEF3FF),
// //                   borderRadius: BorderRadius.circular(10),
// //                 ),
// //                 child: const Icon(
// //                   Icons.business,
// //                   color: Color(0xFF5B89FF),
// //                   size: 24,
// //                 ),
// //               ),
// //               const SizedBox(width: 12),
// //               Expanded(
// //                 child: Column(
// //                   crossAxisAlignment: CrossAxisAlignment.start,
// //                   children: [
// //                     Text(
// //                       'VERTICAL LIVING',
// //                       softWrap: true,
// //                       overflow: TextOverflow.visible,
// //                       style: TextStyle(
// //                         fontSize: isNarrow ? 16 : 18,
// //                         fontWeight: FontWeight.w800,
// //                         color: const Color(0xFF5B89FF),
// //                         letterSpacing: 0.3,
// //                         height: 1.2,
// //                       ),
// //                     ),
// //                     const SizedBox(height: 2),
// //                     const Text(
// //                       'PRIDE OF INTERIOR DESIGN & MODULAR EXECUTION',
// //                       softWrap: true,
// //                       style: TextStyle(
// //                         fontSize: 8.5,
// //                         color: Color(0xFF64748B),
// //                         letterSpacing: 0.3,
// //                         height: 1.3,
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             ],
// //           );

// //           final meta = Column(
// //             crossAxisAlignment: isNarrow
// //                 ? CrossAxisAlignment.start
// //                 : CrossAxisAlignment.end,
// //             children: [
// //               _MetaRow('QUOTE REF NO', quoteNo),
// //               _MetaRow('REVISION NO', '01'),
// //               _MetaRow('ISSUE DATE', _today()),
// //             ],
// //           );

// //           if (isNarrow) {
// //             return Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [logoAndName, const SizedBox(height: 14), meta],
// //             );
// //           }

// //           return Row(
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             children: [
// //               Expanded(child: logoAndName),
// //               const SizedBox(width: 12),
// //               meta,
// //             ],
// //           );
// //         },
// //       ),
// //     );
// //   }

// //   String _today() {
// //     final d = DateTime.now();
// //     return '${d.day} ${_month(d.month)} ${d.year}';
// //   }

// //   String _month(int m) => const [
// //     '',
// //     'Jan',
// //     'Feb',
// //     'Mar',
// //     'Apr',
// //     'May',
// //     'Jun',
// //     'Jul',
// //     'Aug',
// //     'Sep',
// //     'Oct',
// //     'Nov',
// //     'Dec',
// //   ][m];
// // }

// // class _MetaRow extends StatelessWidget {
// //   final String label;
// //   final String value;
// //   const _MetaRow(this.label, this.value);

// //   @override
// //   Widget build(BuildContext context) => Padding(
// //     padding: const EdgeInsets.only(bottom: 2),
// //     child: Row(
// //       mainAxisSize: MainAxisSize.min,
// //       children: [
// //         Text(
// //           '$label  ',
// //           style: const TextStyle(
// //             fontSize: 9,
// //             color: Color(0xFF94A3B8),
// //             fontWeight: FontWeight.w500,
// //           ),
// //         ),
// //         Text(
// //           value,
// //           style: const TextStyle(
// //             fontSize: 9,
// //             color: Color(0xFF343D49),
// //             fontWeight: FontWeight.w700,
// //           ),
// //         ),
// //       ],
// //     ),
// //   );
// // }

// // // ─────────────────────────────────────────────────────────────
// // //  Client + Site info row
// // // ─────────────────────────────────────────────────────────────
// // class _ClientSiteRow extends StatelessWidget {
// //   final Map client;
// //   final Map<String, dynamic> quote;
// //   final String quoteNo;
// //   const _ClientSiteRow({
// //     required this.client,
// //     required this.quote,
// //     required this.quoteNo,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     final project = quote['projectDetails'];
// //     final projectName = (project is Map)
// //         ? (project['projectName'] ?? '')
// //         : (quote['mainQuoteName'] ?? '');
// //     final siteLocation = (project is Map)
// //         ? (project['siteLocation'] ?? 'Not Entered Yet')
// //         : 'Not Entered Yet';

// //     return Padding(
// //       padding: const EdgeInsets.all(20),
// //       child: LayoutBuilder(
// //         builder: (context, constraints) {
// //           final isNarrow = constraints.maxWidth < 380;

// //           final clientBox = _InfoBox(
// //             title: 'CLIENT INFO',
// //             rows: [
// //               'Client Name: ${client['clientName'] ?? '—'}',
// //               'WhatsApp: ${client['phoneNumber'] ?? 'Not Entered Yet'}',
// //               'Email: ${client['email'] ?? 'Not Entered Yet'}',
// //             ],
// //           );

// //           final siteBox = _InfoBox(
// //             title: 'SITE CONTACT',
// //             rows: [
// //               'Project: $projectName',
// //               'Site Location: $siteLocation',
// //               'Quote Ref: $quoteNo',
// //             ],
// //           );

// //           if (isNarrow) {
// //             return Column(
// //               children: [
// //                 SizedBox(width: double.infinity, child: clientBox),
// //                 const SizedBox(height: 16),
// //                 SizedBox(width: double.infinity, child: siteBox),
// //               ],
// //             );
// //           }

// //           return Row(
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             children: [
// //               Expanded(child: clientBox),
// //               const SizedBox(width: 16),
// //               Expanded(child: siteBox),
// //             ],
// //           );
// //         },
// //       ),
// //     );
// //   }
// // }

// // class _InfoBox extends StatelessWidget {
// //   final String title;
// //   final List<String> rows;
// //   const _InfoBox({required this.title, required this.rows});

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       padding: const EdgeInsets.all(14),
// //       decoration: BoxDecoration(
// //         color: const Color(0xFFF8FAFF),
// //         borderRadius: BorderRadius.circular(8),
// //         border: Border.all(color: const Color(0xFFE2E8F0)),
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Text(
// //             title,
// //             style: const TextStyle(
// //               fontSize: 10,
// //               fontWeight: FontWeight.w700,
// //               color: Color(0xFF5B89FF),
// //               letterSpacing: 0.5,
// //             ),
// //           ),
// //           const SizedBox(height: 8),
// //           ...rows.map(
// //             (r) => Padding(
// //               padding: const EdgeInsets.only(bottom: 3),
// //               child: Text(
// //                 r,
// //                 style: const TextStyle(fontSize: 11, color: Color(0xFF343D49)),
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ─────────────────────────────────────────────────────────────
// // //  Editable section (what's included, T&C, etc.)
// // // ─────────────────────────────────────────────────────────────
// // class _EditableSection extends StatelessWidget {
// //   final Color color;
// //   final IconData icon;
// //   final String title;
// //   final TextEditingController controller;
// //   final int minLines;

// //   const _EditableSection({
// //     required this.color,
// //     required this.icon,
// //     required this.title,
// //     required this.controller,
// //     this.minLines = 4,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
// //       decoration: BoxDecoration(
// //         color: const Color(0xFFFAFBFF),
// //         borderRadius: BorderRadius.circular(8),
// //         border: Border.all(color: const Color(0xFFF1F5FF)),
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           // section header
// //           ClipRRect(
// //             borderRadius: const BorderRadius.only(
// //               topLeft: Radius.circular(8),
// //               topRight: Radius.circular(8),
// //             ),
// //             child: Stack(
// //               children: [
// //                 Container(
// //                   padding: const EdgeInsets.symmetric(
// //                     horizontal: 14,
// //                     vertical: 10,
// //                   ),
// //                   decoration: BoxDecoration(
// //                     color: color.withOpacity(0.08),
// //                     border: Border(
// //                       bottom: BorderSide(color: color.withOpacity(0.15)),
// //                     ),
// //                   ),
// //                   child: Row(
// //                     children: [
// //                       const SizedBox(width: 3),
// //                       Icon(icon, color: color, size: 14),
// //                       const SizedBox(width: 6),
// //                       Text(
// //                         title,
// //                         style: TextStyle(
// //                           fontSize: 11,
// //                           fontWeight: FontWeight.w700,
// //                           color: color,
// //                           letterSpacing: 0.5,
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //                 Positioned(
// //                   top: 0,
// //                   bottom: 0,
// //                   left: 0,
// //                   child: Container(width: 3, color: color),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           // editable text
// //           Padding(
// //             padding: const EdgeInsets.all(14),
// //             child: TextField(
// //               controller: controller,
// //               minLines: minLines,
// //               maxLines: null,
// //               style: const TextStyle(
// //                 fontSize: 11,
// //                 color: Color(0xFF343D49),
// //                 height: 1.6,
// //               ),
// //               decoration: const InputDecoration(
// //                 border: InputBorder.none,
// //                 isDense: true,
// //                 contentPadding: EdgeInsets.zero,
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ─────────────────────────────────────────────────────────────
// // //  Back to Summary bar
// // // ─────────────────────────────────────────────────────────────
// // class _BackToSummaryBar extends StatelessWidget {
// //   final VoidCallback onTap;
// //   const _BackToSummaryBar({required this.onTap});

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       color: Colors.white,
// //       padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
// //       child: Align(
// //         alignment: Alignment.centerRight,
// //         child: ElevatedButton(
// //           onPressed: onTap,
// //           style: ElevatedButton.styleFrom(
// //             backgroundColor: const Color(0xFF5B89FF),
// //             foregroundColor: Colors.white,
// //             padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
// //             shape: RoundedRectangleBorder(
// //               borderRadius: BorderRadius.circular(10),
// //             ),
// //           ),
// //           child: const Text(
// //             'Back to Summary',
// //             style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }

// // // ─────────────────────────────────────────────────────────────
// // //  Default text constants
// // // ─────────────────────────────────────────────────────────────
// // const _defaultWhatsIncluded = '''• Modular Furniture (As per Approved Design)
// //   Supply and installation of modular furniture strictly as per the final approved designs, layouts, dimensions, and specifications.

// // • Materials & Hardware (As Specified in the Quote)
// //   Quality raw materials including luxury plywood, laminates/finishes, and premium hardware as mentioned in this quotation by brand, model, thickness, and finish.

// // • Factory Finish & Edge-banding (Zero Standard Finish)
// //   Professional factory finish with three-step banding as part of our standard manufacturing process for the selected materials and finishes.''';

// // const _defaultWhatsNotIncluded =
// //     '''• Electrical, Plumbing, Painting & Civil Works (Unless Specifically Quoted)
// //   Electrical work, plumbing work, painting, wall celing/flooring, patchwork, plastering, and any other civil modifications are not included unless they are specifically mentioned in this quotation.

// // • Appliances, Lights & Loose Accessories
// //   Appliances, lights, fixtures, decorative fittings, and loose accessories are not included unless explicitly specified in the quotation.

// // • Debris Removal, Permission & Third-Party Charges
// //   Debris removal, waste disposal, building permissions, society or association charges, parking or loading fees, lift usage charges, and any third-party coordination or approvals are not included unless clearly mentioned in this quotation.''';

// // const _defaultWhatIsFree =
// //     '''Complimentary (Applicable for projects above ₹5,00,000)
// //   • Technical follow-up for space-planning/zoning only
// //   • Includes soft ceiling (false ceiling, patchwork, painting)
// //   • Includes all electrical outlets and accessories
// //   • Subject to Complimentary Terms mentioned in Disclaimer''';

// // const _defaultTerms = '''VERTICAL LIVING – PAYMENT TERMS
// // ─────────────────────────────
// // MILESTONE (AMOUNT / WORK INCLUDED)
// // ● Booking Advance: INR 25,000 (Post site visit, discussion proposal)
// // ● Design Approval: INR 25,000 (15-20 design, site measurements, BOQ)
// // ● Procurement: 40% of total (material purchase, fabrication initiation)
// // ● Execution: 40% of total (installation, finishing, electrical/plumbing)
// // ● Handover: 10% of total (deep clean, cleaning, final handover)

// // PAYMENT TERMS AND CONDITIONS
// // ─────────────────────────────
// // • Delayed Payments: Interest of 2% per month applies after 5 working days.
// // • GST: As applicable by law.
// // • Optimum Clause: Material cost may vary significantly upon actual requirement.''';

// // const _defaultDisclaimer = '''DISCLAIMER: PRELIMINARY ESTIMATE & CHANGE CONTROL
// // ─────────────────────────────
// // 1. PURPOSE OF PRELIMINARY QUOTE: Any quote, estimate or soft-launch pricing is shared solely to help the Client assess feasibility. Final project cost may vary significantly upon actual requirement and design are defined.

// // 2. INDICATIVE NATURE OF QUOTES: Items shown without complete regular stamps, site measurements, material preferences are only indicative and not binding. Final pricing is issued only after design finalization and material selection.

// // 3. DESIGN/STRUCTURAL: All dimensions, finishes, and specifications are based on details approved at the time of quotation. Changes requested after approval will be treated as variations with additional costs.''';
// // import 'dart:convert';
// // import 'package:flutter/material.dart';
// // import 'package:printing/printing.dart';
// // import 'package:vertical_living/services/quote/presalesquote.dart';
// // import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/quote_stepper_header.dart';
// // import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/quotepdfbuilder.dart';

// // class QuotePreviewScreen extends StatefulWidget {
// //   final Map<String, dynamic> quote;
// //   final String organizationId;
// //   final Map<String, dynamic> processedConfig;

// //   const QuotePreviewScreen({
// //     super.key,
// //     required this.quote,
// //     required this.organizationId,
// //     required this.processedConfig,
// //   });

// //   @override
// //   State<QuotePreviewScreen> createState() => _QuotePreviewScreenState();
// // }

// // class _QuotePreviewScreenState extends State<QuotePreviewScreen> {
// //   bool _saving = false;

// //   // Editable PDF text fields
// //   late final TextEditingController _clientTextCtrl;
// //   late final TextEditingController _projectTextCtrl;
// //   late final TextEditingController _whatsIncludedCtrl;
// //   late final TextEditingController _whatsNotIncludedCtrl;
// //   late final TextEditingController _whatIsFreeCtrl;
// //   late final TextEditingController _termsCtrl;
// //   late final TextEditingController _disclaimerCtrl;

// //   @override
// //   void initState() {
// //     super.initState();
// //     final q = widget.quote;
// //     final client = q['clientData'] ?? {};
// //     final project = q['projectDetails'];

// //     _clientTextCtrl = TextEditingController(
// //       text:
// //           'Client Name: ${client['clientName'] ?? ''}\n'
// //           'WhatsApp: ${client['phoneNumber'] ?? 'Not Entered Yet'}\n'
// //           'Email: ${client['email'] ?? 'Not Entered Yet'}',
// //     );
// //     _projectTextCtrl = TextEditingController(
// //       text: (project is Map)
// //           ? 'Project: ${project['projectName'] ?? ''}\n'
// //                 'Site Contact: ${project['siteLocation'] ?? 'Not Entered Yet'}'
// //           : 'Project: ${q['mainQuoteName'] ?? ''}',
// //     );
// //     _whatsIncludedCtrl = TextEditingController(
// //       text: q['whatsIncluded'] ?? _defaultWhatsIncluded,
// //     );
// //     _whatsNotIncludedCtrl = TextEditingController(
// //       text: q['whatsNotIncluded'] ?? _defaultWhatsNotIncluded,
// //     );
// //     _whatIsFreeCtrl = TextEditingController(
// //       text: q['whatIsFree'] ?? _defaultWhatIsFree,
// //     );
// //     _termsCtrl = TextEditingController(
// //       text: q['TermsAndConditions'] ?? _defaultTerms,
// //     );
// //     _disclaimerCtrl = TextEditingController(
// //       text: q['disclaimer'] ?? _defaultDisclaimer,
// //     );
// //   }

// //   @override
// //   void dispose() {
// //     _clientTextCtrl.dispose();
// //     _projectTextCtrl.dispose();
// //     _whatsIncludedCtrl.dispose();
// //     _whatsNotIncludedCtrl.dispose();
// //     _whatIsFreeCtrl.dispose();
// //     _termsCtrl.dispose();
// //     _disclaimerCtrl.dispose();
// //     super.dispose();
// //   }

// //   Future<void> _saveTemplate() async {
// //     setState(() => _saving = true);
// //     try {
// //       await PreSalesQuoteAPIs.updateQuotePDFDetails(
// //         quoteId: widget.quote['_id'].toString(),
// //         clientDataTextArea: _clientTextCtrl.text,
// //         projectDetailsTextArea: _projectTextCtrl.text,
// //         whatsIncluded: _whatsIncludedCtrl.text,
// //         whatsNotIncluded: _whatsNotIncludedCtrl.text,
// //         whatIsFree: _whatIsFreeCtrl.text,
// //         termsAndConditions: _termsCtrl.text,
// //         disclaimer: _disclaimerCtrl.text,
// //         processedConfig: widget.processedConfig,
// //       );
// //       if (mounted) {
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           const SnackBar(
// //             content: Text('Template saved successfully'),
// //             backgroundColor: Color(0xFF5B89FF),
// //             behavior: SnackBarBehavior.floating,
// //           ),
// //         );
// //       }
// //     } catch (e) {
// //       if (mounted) {
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           SnackBar(
// //             content: Text('Failed to save: $e'),
// //             backgroundColor: Colors.red[700],
// //             behavior: SnackBarBehavior.floating,
// //           ),
// //         );
// //       }
// //     } finally {
// //       setState(() => _saving = false);
// //     }
// //   }

// //   Future<void> _printPDF() async {
// //     try {
// //       final doc = await QuotePdfBuilder.build(
// //         quote: widget.quote,
// //         organizationName: widget.quote['organizationName']?.toString() ?? '',
// //         organizationAddress:
// //             widget.quote['organizationAddress']?.toString() ?? '',
// //         organizationPhone:
// //             widget.quote['organizationPhoneNo']?.toString() ?? '',
// //         whatsIncluded: _whatsIncludedCtrl.text,
// //         whatsNotIncluded: _whatsNotIncludedCtrl.text,
// //         whatIsFree: _whatIsFreeCtrl.text,
// //         terms: _termsCtrl.text,
// //         disclaimer: _disclaimerCtrl.text,
// //       );

// //       final quoteNo = widget.quote['quoteNo']?.toString() ?? 'quote';
// //       await Printing.layoutPdf(
// //         onLayout: (format) => doc.save(),
// //         name: 'VerticalLiving_$quoteNo.pdf',
// //       );
// //     } catch (e) {
// //       if (mounted) {
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           SnackBar(
// //             content: Text('Failed to generate PDF: $e'),
// //             backgroundColor: Colors.red[700],
// //             behavior: SnackBarBehavior.floating,
// //           ),
// //         );
// //       }
// //     }
// //   }

// //   String get _quoteNo => widget.quote['quoteNo'] ?? '—';
// //   String get _quoteName => widget.quote['mainQuoteName'] ?? 'Quote';
// //   Map get _client => widget.quote['clientData'] ?? {};
// //   String get _totalAmount {
// //     final v = widget.quote['totalAmount'] ?? 0;
// //     return '₹${v.toString()}';
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       backgroundColor: const Color(0xFFF8FAFC),
// //       body: Column(
// //         children: [
// //           QuoteStepperHeader(
// //             quote: widget.quote,
// //             currentStep: 5,
// //             onBack: () => Navigator.pop(context),
// //           ),
// //           Expanded(
// //             child: Row(
// //               children: [
// //                 // ── PDF preview panel (center) ───────────────
// //                 Expanded(
// //                   child: SingleChildScrollView(
// //                     padding: const EdgeInsets.all(24),
// //                     child: Center(
// //                       child: ConstrainedBox(
// //                         constraints: const BoxConstraints(maxWidth: 680),
// //                         child: _PDFPreviewCard(
// //                           quoteNo: _quoteNo,
// //                           quoteName: _quoteName,
// //                           client: _client,
// //                           quote: widget.quote,
// //                           totalAmount: _totalAmount,
// //                           whatsIncludedCtrl: _whatsIncludedCtrl,
// //                           whatsNotIncludedCtrl: _whatsNotIncludedCtrl,
// //                           whatIsFreeCtrl: _whatIsFreeCtrl,
// //                           termsCtrl: _termsCtrl,
// //                           disclaimerCtrl: _disclaimerCtrl,
// //                           onSaveTemplate: _saving ? null : _saveTemplate,
// //                           onPrintPDF: _printPDF,
// //                           saving: _saving,
// //                         ),
// //                       ),
// //                     ),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           // Back to Step 4 button
// //           _BackToSummaryBar(onTap: () => Navigator.of(context).pop()),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ─────────────────────────────────────────────────────────────
// // //  PDF Preview Card — mirrors Image 7 layout
// // // ─────────────────────────────────────────────────────────────
// // class _PDFPreviewCard extends StatelessWidget {
// //   final String quoteNo;
// //   final String quoteName;
// //   final Map client;
// //   final Map<String, dynamic> quote;
// //   final String totalAmount;
// //   final TextEditingController whatsIncludedCtrl;
// //   final TextEditingController whatsNotIncludedCtrl;
// //   final TextEditingController whatIsFreeCtrl;
// //   final TextEditingController termsCtrl;
// //   final TextEditingController disclaimerCtrl;
// //   final VoidCallback? onSaveTemplate;
// //   final VoidCallback onPrintPDF;
// //   final bool saving;

// //   const _PDFPreviewCard({
// //     required this.quoteNo,
// //     required this.quoteName,
// //     required this.client,
// //     required this.quote,
// //     required this.totalAmount,
// //     required this.whatsIncludedCtrl,
// //     required this.whatsNotIncludedCtrl,
// //     required this.whatIsFreeCtrl,
// //     required this.termsCtrl,
// //     required this.disclaimerCtrl,
// //     this.onSaveTemplate,
// //     required this.onPrintPDF,
// //     required this.saving,
// //   });

// //   /// Builds the per-unit Execution Scope / Product Estimate cards
// //   /// from quote['config']. Shape mirrors Step 4:
// //   /// { roomId: { rIdx: { prodId: { pIdx: details } } } }
// //   List<Widget> _buildProductCards() {
// //     final config = quote['config'];
// //     if (config is! Map) return [];

// //     final cards = <Widget>[];
// //     int counter = 1;

// //     config.forEach((roomId, roomInsts) {
// //       if (roomInsts is! Map) return;
// //       roomInsts.forEach((rIdx, products) {
// //         if (products is! Map) return;
// //         products.forEach((prodId, instances) {
// //           if (instances is! Map) return;
// //           instances.forEach((pIdx, details) {
// //             if (details is! Map) return;

// //             final h = (details['h'] ?? 0) as num;
// //             final w = (details['w'] ?? 0) as num;
// //             final d = (details['d'] ?? 0) as num;
// //             final plywoodCost = (details['plywoodCost'] ?? 0) as num;
// //             final plywoodName = details['plywoodName']?.toString() ?? '';
// //             final productName =
// //                 details['name']?.toString() ?? prodId.toString();

// //             final area = h * w;
// //             final coreMaterialCost = area * plywoodCost;

// //             cards.add(
// //               _ProductCard(
// //                 index: counter,
// //                 productLabel: productName,
// //                 productTotal: coreMaterialCost,
// //                 length: h,
// //                 height: w,
// //                 depth: d,
// //                 plywoodBrandName: plywoodName,
// //                 coreMaterialCost: coreMaterialCost,
// //                 grandTotal: coreMaterialCost,
// //               ),
// //             );
// //             counter++;
// //           });
// //         });
// //       });
// //     });

// //     return cards;
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(12),
// //         boxShadow: [
// //           BoxShadow(
// //             color: Colors.black.withOpacity(0.06),
// //             blurRadius: 20,
// //             offset: const Offset(0, 4),
// //           ),
// //         ],
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           // ── action buttons row ──────────────────────────
// //           Padding(
// //             padding: const EdgeInsets.all(16),
// //             child: LayoutBuilder(
// //               builder: (context, constraints) {
// //                 final isNarrow = constraints.maxWidth < 360;

// //                 final saveButton = OutlinedButton(
// //                   onPressed: saving ? null : onSaveTemplate,
// //                   style: OutlinedButton.styleFrom(
// //                     side: const BorderSide(color: Color(0xFF5B89FF)),
// //                     shape: RoundedRectangleBorder(
// //                       borderRadius: BorderRadius.circular(8),
// //                     ),
// //                     padding: const EdgeInsets.symmetric(
// //                       horizontal: 16,
// //                       vertical: 10,
// //                     ),
// //                   ),
// //                   child: saving
// //                       ? const SizedBox(
// //                           width: 14,
// //                           height: 14,
// //                           child: CircularProgressIndicator(
// //                             strokeWidth: 2,
// //                             color: Color(0xFF5B89FF),
// //                           ),
// //                         )
// //                       : const Text(
// //                           'Save Template Changes',
// //                           style: TextStyle(
// //                             color: Color(0xFF5B89FF),
// //                             fontSize: 12,
// //                             fontWeight: FontWeight.w600,
// //                           ),
// //                         ),
// //                 );

// //                 final printButton = ElevatedButton(
// //                   onPressed: onPrintPDF,
// //                   style: ElevatedButton.styleFrom(
// //                     backgroundColor: const Color(0xFF22C55E),
// //                     foregroundColor: Colors.white,
// //                     shape: RoundedRectangleBorder(
// //                       borderRadius: BorderRadius.circular(8),
// //                     ),
// //                     padding: const EdgeInsets.symmetric(
// //                       horizontal: 16,
// //                       vertical: 10,
// //                     ),
// //                   ),
// //                   child: const Text(
// //                     'Print PDF',
// //                     style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
// //                   ),
// //                 );

// //                 if (isNarrow) {
// //                   return Column(
// //                     crossAxisAlignment: CrossAxisAlignment.stretch,
// //                     children: [
// //                       saveButton,
// //                       const SizedBox(height: 10),
// //                       printButton,
// //                     ],
// //                   );
// //                 }

// //                 return Row(
// //                   mainAxisAlignment: MainAxisAlignment.end,
// //                   children: [
// //                     saveButton,
// //                     const SizedBox(width: 10),
// //                     printButton,
// //                   ],
// //                 );
// //               },
// //             ),
// //           ),

// //           const Divider(height: 1, color: Color(0xFFF1F5FF)),

// //           // ── Company header ──────────────────────────────
// //           _CompanyHeader(quoteNo: quoteNo),

// //           // ── NEW: Registered Entity / Contact / Tax boxes ─
// //           // NOTE: GSTIN, email, and website are intentionally left out —
// //           // getSingleOrganization() does not return these fields yet.
// //           // organizationName / address / organizationPhoneNo come from
// //           // OrganizationAPIs.getSingleOrganization(orgId) — wire that call
// //           // in the parent screen and pass the values down once available.
// //           _OrgInfoRow(
// //             organizationName: quote['organizationName']?.toString() ?? '',
// //             address: quote['organizationAddress']?.toString() ?? '',
// //             phoneNo: quote['organizationPhoneNo']?.toString() ?? '',
// //           ),

// //           const Divider(height: 1, color: Color(0xFFF1F5FF)),

// //           // ── Client + Site info ──────────────────────────
// //           _ClientSiteRow(client: client, quote: quote, quoteNo: quoteNo),

// //           const Divider(height: 1, color: Color(0xFFF1F5FF)),

// //           // ── Editable sections ───────────────────────────
// //           _EditableSection(
// //             color: const Color(0xFF22C55E),
// //             icon: Icons.check_circle_outline,
// //             title: 'WHAT IS INCLUDED',
// //             controller: whatsIncludedCtrl,
// //           ),
// //           _EditableSection(
// //             color: Colors.red,
// //             icon: Icons.cancel_outlined,
// //             title: 'WHAT IS EXCLUDED',
// //             controller: whatsNotIncludedCtrl,
// //           ),
// //           _EditableSection(
// //             color: const Color(0xFF5B89FF),
// //             icon: Icons.card_giftcard_outlined,
// //             title: 'WHAT IS FREE',
// //             controller: whatIsFreeCtrl,
// //           ),
// //           _EditableSection(
// //             color: const Color(0xFFF97316),
// //             icon: Icons.gavel_outlined,
// //             title: 'TERMS & CONDITIONS',
// //             controller: termsCtrl,
// //             minLines: 8,
// //           ),
// //           _EditableSection(
// //             color: const Color(0xFF64748B),
// //             icon: Icons.info_outline,
// //             title: 'PROJECT DISCLAIMER',
// //             controller: disclaimerCtrl,
// //             minLines: 6,
// //           ),

// //           // ── NEW: Execution Scope & Product Estimates ─────
// //           const _SectionDivider(),
// //           const Padding(
// //             padding: EdgeInsets.fromLTRB(20, 8, 20, 16),
// //             child: Text(
// //               'Execution Scope & Product Estimates',
// //               style: TextStyle(
// //                 fontSize: 15,
// //                 fontWeight: FontWeight.w700,
// //                 color: Color(0xFF0F172A),
// //               ),
// //             ),
// //           ),
// //           ..._buildProductCards(),

// //           const SizedBox(height: 24),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ─────────────────────────────────────────────────────────────
// // //  NEW: Registered Entity / Contact Details / Tax Registration
// // //  GSTIN, email, and website are omitted for now — not yet
// // //  returned by getSingleOrganization(). Add them in once the
// // //  backend response includes those fields.
// // // ─────────────────────────────────────────────────────────────
// // class _OrgInfoRow extends StatelessWidget {
// //   final String organizationName;
// //   final String address;
// //   final String phoneNo;

// //   const _OrgInfoRow({
// //     required this.organizationName,
// //     required this.address,
// //     required this.phoneNo,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return Padding(
// //       padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
// //       child: LayoutBuilder(
// //         builder: (context, constraints) {
// //           final isNarrow = constraints.maxWidth < 380;

// //           final registeredEntityBox = _OrgInfoBox(
// //             icon: Icons.badge_outlined,
// //             iconColor: const Color(0xFF5B89FF),
// //             title: 'REGISTERED ENTITY',
// //             child: Text(
// //               [
// //                 if (organizationName.isNotEmpty) organizationName,
// //                 if (address.isNotEmpty) address,
// //               ].join('\n'),
// //               softWrap: true,
// //               style: const TextStyle(
// //                 fontSize: 10.5,
// //                 color: Color(0xFF343D49),
// //                 height: 1.5,
// //               ),
// //             ),
// //           );

// //           final contactDetailsBox = _OrgInfoBox(
// //             icon: Icons.phone_outlined,
// //             iconColor: const Color(0xFFF97316),
// //             title: 'CONTACT DETAILS',
// //             child: Row(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 const Padding(
// //                   padding: EdgeInsets.only(top: 1),
// //                   child: Icon(Icons.call, size: 12, color: Color(0xFF64748B)),
// //                 ),
// //                 const SizedBox(width: 6),
// //                 Expanded(
// //                   child: Text(
// //                     phoneNo.isEmpty ? 'Not Entered Yet' : phoneNo,
// //                     softWrap: true,
// //                     style: const TextStyle(
// //                       fontSize: 10.5,
// //                       color: Color(0xFF343D49),
// //                     ),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           );

// //           if (isNarrow) {
// //             return Column(
// //               children: [
// //                 SizedBox(width: double.infinity, child: registeredEntityBox),
// //                 const SizedBox(height: 12),
// //                 SizedBox(width: double.infinity, child: contactDetailsBox),
// //               ],
// //             );
// //           }

// //           return Row(
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             children: [
// //               Expanded(child: registeredEntityBox),
// //               const SizedBox(width: 12),
// //               Expanded(child: contactDetailsBox),
// //             ],
// //           );
// //         },
// //       ),
// //     );
// //   }
// // }

// // class _OrgInfoBox extends StatelessWidget {
// //   final IconData icon;
// //   final Color iconColor;
// //   final String title;
// //   final Widget child;

// //   const _OrgInfoBox({
// //     required this.icon,
// //     required this.iconColor,
// //     required this.title,
// //     required this.child,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       padding: const EdgeInsets.all(14),
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(8),
// //         border: Border.all(color: const Color(0xFFE2E8F0)),
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Row(
// //             children: [
// //               Icon(icon, size: 13, color: iconColor),
// //               const SizedBox(width: 6),
// //               Text(
// //                 title,
// //                 style: TextStyle(
// //                   fontSize: 10,
// //                   fontWeight: FontWeight.w700,
// //                   color: iconColor,
// //                   letterSpacing: 0.5,
// //                 ),
// //               ),
// //             ],
// //           ),
// //           const SizedBox(height: 8),
// //           child,
// //         ],
// //       ),
// //     );
// //   }
// // }

// // class _SectionDivider extends StatelessWidget {
// //   const _SectionDivider();
// //   @override
// //   Widget build(BuildContext context) =>
// //       const Divider(height: 1, color: Color(0xFFF1F5FF));
// // }

// // // ─────────────────────────────────────────────────────────────
// // //  NEW: Single product/unit card under Execution Scope section
// // // ─────────────────────────────────────────────────────────────
// // class _ProductCard extends StatelessWidget {
// //   final int index;
// //   final String productLabel;
// //   final num productTotal;
// //   final num length;
// //   final num height;
// //   final num depth;
// //   final String plywoodBrandName;
// //   final num coreMaterialCost;
// //   final num grandTotal;

// //   const _ProductCard({
// //     required this.index,
// //     required this.productLabel,
// //     required this.productTotal,
// //     required this.length,
// //     required this.height,
// //     required this.depth,
// //     required this.plywoodBrandName,
// //     required this.coreMaterialCost,
// //     required this.grandTotal,
// //   });

// //   String _money(num v) {
// //     final s = v.round().toString();
// //     final buf = StringBuffer();
// //     final rev = s.split('').reversed.toList();
// //     for (int i = 0; i < rev.length; i++) {
// //       if (i == 3 || (i > 3 && (i - 3) % 2 == 0)) buf.write(',');
// //       buf.write(rev[i]);
// //     }
// //     return '₹${buf.toString().split('').reversed.join()}';
// //   }

// //   /// Auto-generated scope sentence, e.g.:
// //   /// "The fabrication of the wardrobe systems is precisely engineered
// //   ///  utilizing Sharon GOLD-BWP."
// //   String get _scopeText {
// //     final label = productLabel.trim().isEmpty
// //         ? 'modular unit'
// //         : productLabel.trim().toLowerCase();
// //     final brand = plywoodBrandName.trim().isEmpty
// //         ? 'the specified material'
// //         : plywoodBrandName.trim();
// //     return 'The fabrication of the $label systems is precisely engineered '
// //         'utilizing $brand.';
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
// //       clipBehavior: Clip.antiAlias,
// //       decoration: BoxDecoration(
// //         color: const Color(0xFFF8FAFC),
// //         borderRadius: BorderRadius.circular(12),
// //       ),
// //       child: Stack(
// //         children: [
// //           Positioned(
// //             top: 0,
// //             bottom: 0,
// //             left: 0,
// //             child: Container(width: 4, color: const Color(0xFF5B89FF)),
// //           ),
// //           Padding(
// //             padding: const EdgeInsets.all(18),
// //             child: Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Text(
// //                   '$index. $productLabel:',
// //                   style: const TextStyle(
// //                     fontSize: 14,
// //                     fontWeight: FontWeight.w700,
// //                     color: Color(0xFF0F172A),
// //                   ),
// //                 ),
// //                 const SizedBox(height: 4),
// //                 Text(
// //                   'Product Total: ${_money(productTotal)}',
// //                   style: const TextStyle(
// //                     fontSize: 13,
// //                     fontWeight: FontWeight.w700,
// //                     color: Color(0xFF22C55E),
// //                   ),
// //                 ),
// //                 const SizedBox(height: 14),

// //                 // Image placeholder + Technical Dimensions
// //                 LayoutBuilder(
// //                   builder: (context, constraints) {
// //                     final narrow = constraints.maxWidth < 480;
// //                     final imageBox = _ImagePlaceholder();
// //                     final dimsBox = _DimensionsBox(
// //                       length: length,
// //                       height: height,
// //                       depth: depth,
// //                     );
// //                     if (narrow) {
// //                       return Column(
// //                         children: [
// //                           imageBox,
// //                           const SizedBox(height: 12),
// //                           dimsBox,
// //                         ],
// //                       );
// //                     }
// //                     return Row(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         SizedBox(width: 170, child: imageBox),
// //                         const SizedBox(width: 16),
// //                         Expanded(child: dimsBox),
// //                       ],
// //                     );
// //                   },
// //                 ),

// //                 const SizedBox(height: 18),
// //                 const Text(
// //                   'Execution Scope of Work',
// //                   style: TextStyle(
// //                     fontSize: 12,
// //                     fontWeight: FontWeight.w700,
// //                     color: Color(0xFF0F172A),
// //                   ),
// //                 ),
// //                 const SizedBox(height: 8),
// //                 Container(
// //                   width: double.infinity,
// //                   padding: const EdgeInsets.all(12),
// //                   decoration: BoxDecoration(
// //                     color: Colors.white,
// //                     borderRadius: BorderRadius.circular(8),
// //                     border: Border.all(color: const Color(0xFFE2E8F0)),
// //                   ),
// //                   child: Text(
// //                     _scopeText,
// //                     style: const TextStyle(
// //                       fontSize: 11.5,
// //                       color: Color(0xFF5B89FF),
// //                       height: 1.5,
// //                     ),
// //                   ),
// //                 ),

// //                 const SizedBox(height: 18),
// //                 const Text(
// //                   'Material & Brand Specifications',
// //                   style: TextStyle(
// //                     fontSize: 12,
// //                     fontWeight: FontWeight.w700,
// //                     color: Color(0xFF0F172A),
// //                   ),
// //                 ),
// //                 const SizedBox(height: 8),
// //                 _MaterialTable(brandName: plywoodBrandName),

// //                 const SizedBox(height: 18),
// //                 const Text(
// //                   'Cost Break-Up',
// //                   style: TextStyle(
// //                     fontSize: 12,
// //                     fontWeight: FontWeight.w700,
// //                     color: Color(0xFF0F172A),
// //                   ),
// //                 ),
// //                 const SizedBox(height: 8),
// //                 _CostTable(
// //                   coreMaterialCost: coreMaterialCost,
// //                   moneyFmt: _money,
// //                 ),

// //                 const SizedBox(height: 16),
// //                 Align(
// //                   alignment: Alignment.centerRight,
// //                   child: Container(
// //                     padding: const EdgeInsets.symmetric(
// //                       horizontal: 18,
// //                       vertical: 12,
// //                     ),
// //                     decoration: BoxDecoration(
// //                       color: const Color(0xFFEFFDF4),
// //                       borderRadius: BorderRadius.circular(10),
// //                       border: Border.all(color: const Color(0xFFBBF2D0)),
// //                     ),
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.end,
// //                       children: [
// //                         const Text(
// //                           'Grand Total',
// //                           style: TextStyle(
// //                             fontSize: 10,
// //                             color: Color(0xFF64748B),
// //                             fontWeight: FontWeight.w600,
// //                           ),
// //                         ),
// //                         const SizedBox(height: 2),
// //                         Text(
// //                           _money(grandTotal),
// //                           style: const TextStyle(
// //                             fontSize: 16,
// //                             fontWeight: FontWeight.w800,
// //                             color: Color(0xFF22C55E),
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // class _ImagePlaceholder extends StatelessWidget {
// //   @override
// //   Widget build(BuildContext context) {
// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         const Text(
// //           'PRODUCT IMAGE',
// //           style: TextStyle(
// //             fontSize: 9,
// //             fontWeight: FontWeight.w700,
// //             color: Color(0xFF5B89FF),
// //             letterSpacing: 0.4,
// //           ),
// //         ),
// //         const SizedBox(height: 6),
// //         Container(
// //           height: 100,
// //           width: double.infinity,
// //           decoration: BoxDecoration(
// //             color: const Color(0xFFF1F4FA),
// //             borderRadius: BorderRadius.circular(8),
// //             border: Border.all(
// //               color: const Color(0xFF5B89FF).withOpacity(0.35),
// //             ),
// //           ),
// //           child: const Center(
// //             child: Column(
// //               mainAxisAlignment: MainAxisAlignment.center,
// //               children: [
// //                 Icon(
// //                   Icons.cloud_upload_outlined,
// //                   color: Color(0xFF94A3B8),
// //                   size: 20,
// //                 ),
// //                 SizedBox(height: 4),
// //                 Text(
// //                   'Upload 3D Image',
// //                   style: TextStyle(fontSize: 9, color: Color(0xFF94A3B8)),
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ),
// //       ],
// //     );
// //   }
// // }

// // class _DimensionsBox extends StatelessWidget {
// //   final num length;
// //   final num height;
// //   final num depth;
// //   const _DimensionsBox({
// //     required this.length,
// //     required this.height,
// //     required this.depth,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       width: double.infinity,
// //       padding: const EdgeInsets.all(12),
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(8),
// //         border: Border.all(color: const Color(0xFFE2E8F0)),
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Row(
// //             children: const [
// //               SizedBox(
// //                 width: 3,
// //                 height: 12,
// //                 child: ColoredBox(color: Color(0xFF5B89FF)),
// //               ),
// //               SizedBox(width: 6),
// //               Text(
// //                 'TECHNICAL DIMENSIONS',
// //                 style: TextStyle(
// //                   fontSize: 9,
// //                   fontWeight: FontWeight.w700,
// //                   color: Color(0xFF64748B),
// //                   letterSpacing: 0.4,
// //                 ),
// //               ),
// //             ],
// //           ),
// //           const SizedBox(height: 10),
// //           Row(
// //             children: [
// //               _DimChip(
// //                 label: 'LENGTH',
// //                 value: length,
// //                 color: const Color(0xFF5B89FF),
// //               ),
// //               const SizedBox(
// //                 width: 14,
// //                 child: Center(
// //                   child: Text(
// //                     '×',
// //                     style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
// //                   ),
// //                 ),
// //               ),
// //               _DimChip(
// //                 label: 'HEIGHT',
// //                 value: height,
// //                 color: const Color(0xFFF97316),
// //               ),
// //               const SizedBox(
// //                 width: 14,
// //                 child: Center(
// //                   child: Text(
// //                     '×',
// //                     style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
// //                   ),
// //                 ),
// //               ),
// //               _DimChip(
// //                 label: 'DEPTH',
// //                 value: depth,
// //                 color: const Color(0xFF22C55E),
// //               ),
// //             ],
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // class _DimChip extends StatelessWidget {
// //   final String label;
// //   final num value;
// //   final Color color;
// //   const _DimChip({
// //     required this.label,
// //     required this.value,
// //     required this.color,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return Expanded(
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Text(
// //             label,
// //             style: const TextStyle(
// //               fontSize: 8,
// //               color: Color(0xFF94A3B8),
// //               fontWeight: FontWeight.w600,
// //               letterSpacing: 0.3,
// //             ),
// //           ),
// //           const SizedBox(height: 3),
// //           Container(
// //             width: double.infinity,
// //             padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
// //             decoration: BoxDecoration(
// //               color: color.withOpacity(0.08),
// //               borderRadius: BorderRadius.circular(6),
// //             ),
// //             child: Row(
// //               mainAxisAlignment: MainAxisAlignment.center,
// //               children: [
// //                 Text(
// //                   '$value',
// //                   style: TextStyle(
// //                     fontSize: 13,
// //                     fontWeight: FontWeight.w800,
// //                     color: color,
// //                   ),
// //                 ),
// //                 const SizedBox(width: 3),
// //                 const Text(
// //                   'ft',
// //                   style: TextStyle(fontSize: 9, color: Color(0xFF94A3B8)),
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // class _MaterialTable extends StatelessWidget {
// //   final String brandName;
// //   const _MaterialTable({required this.brandName});

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(8),
// //         border: Border.all(color: const Color(0xFFE2E8F0)),
// //       ),
// //       clipBehavior: Clip.antiAlias,
// //       child: Column(
// //         children: [
// //           Container(
// //             color: const Color(0xFFF8FAFC),
// //             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
// //             child: const Row(
// //               children: [
// //                 Expanded(
// //                   flex: 3,
// //                   child: Text(
// //                     'Category',
// //                     style: TextStyle(
// //                       fontSize: 10,
// //                       fontWeight: FontWeight.w700,
// //                       color: Color(0xFF343D49),
// //                     ),
// //                   ),
// //                 ),
// //                 Expanded(
// //                   flex: 4,
// //                   child: Text(
// //                     'Brand',
// //                     style: TextStyle(
// //                       fontSize: 10,
// //                       fontWeight: FontWeight.w700,
// //                       color: Color(0xFF343D49),
// //                     ),
// //                   ),
// //                 ),
// //                 Expanded(
// //                   flex: 5,
// //                   child: Text(
// //                     'Description',
// //                     style: TextStyle(
// //                       fontSize: 10,
// //                       fontWeight: FontWeight.w700,
// //                       color: Color(0xFF343D49),
// //                     ),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           if (brandName.isNotEmpty)
// //             Container(
// //               padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
// //               decoration: const BoxDecoration(
// //                 border: Border(top: BorderSide(color: Color(0xFFF1F5FF))),
// //               ),
// //               child: Row(
// //                 children: [
// //                   const Expanded(
// //                     flex: 3,
// //                     child: Text(
// //                       'Plywood',
// //                       style: TextStyle(fontSize: 11, color: Color(0xFF343D49)),
// //                     ),
// //                   ),
// //                   Expanded(
// //                     flex: 4,
// //                     child: Container(
// //                       padding: const EdgeInsets.symmetric(
// //                         horizontal: 8,
// //                         vertical: 4,
// //                       ),
// //                       decoration: BoxDecoration(
// //                         color: const Color(0xFFEEF3FF),
// //                         borderRadius: BorderRadius.circular(6),
// //                       ),
// //                       child: Text(
// //                         brandName.toUpperCase(),
// //                         softWrap: true,
// //                         overflow: TextOverflow.visible,
// //                         style: const TextStyle(
// //                           fontSize: 9.5,
// //                           fontWeight: FontWeight.w700,
// //                           color: Color(0xFF5B89FF),
// //                           height: 1.3,
// //                         ),
// //                       ),
// //                     ),
// //                   ),
// //                   const Expanded(flex: 5, child: SizedBox()),
// //                 ],
// //               ),
// //             ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // class _CostTable extends StatelessWidget {
// //   final num coreMaterialCost;
// //   final String Function(num) moneyFmt;
// //   const _CostTable({required this.coreMaterialCost, required this.moneyFmt});

// //   @override
// //   Widget build(BuildContext context) {
// //     final lines = <MapEntry<String, num>>[
// //       MapEntry('Core Materials (Plywood & Laminates)', coreMaterialCost),
// //       const MapEntry('Fittings & Accessories', 0),
// //       const MapEntry('Adhesives & Glues', 0),
// //       const MapEntry('Non-Branded Materials', 0),
// //     ];

// //     return Container(
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(8),
// //         border: Border.all(color: const Color(0xFFE2E8F0)),
// //       ),
// //       clipBehavior: Clip.antiAlias,
// //       child: Column(
// //         children: [
// //           Container(
// //             color: const Color(0xFFEEF3FF),
// //             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
// //             child: const Row(
// //               children: [
// //                 Expanded(
// //                   child: Text(
// //                     'Description',
// //                     style: TextStyle(
// //                       fontSize: 10,
// //                       fontWeight: FontWeight.w700,
// //                       color: Color(0xFF343D49),
// //                     ),
// //                   ),
// //                 ),
// //                 Text(
// //                   'Amount (₹)',
// //                   style: TextStyle(
// //                     fontSize: 10,
// //                     fontWeight: FontWeight.w700,
// //                     color: Color(0xFF343D49),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           for (final l in lines)
// //             Container(
// //               padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
// //               decoration: const BoxDecoration(
// //                 border: Border(top: BorderSide(color: Color(0xFFF1F5FF))),
// //               ),
// //               child: Row(
// //                 children: [
// //                   Expanded(
// //                     child: Text(
// //                       l.key,
// //                       style: const TextStyle(
// //                         fontSize: 11,
// //                         color: Color(0xFF343D49),
// //                       ),
// //                     ),
// //                   ),
// //                   Text(
// //                     moneyFmt(l.value),
// //                     style: const TextStyle(
// //                       fontSize: 11,
// //                       fontWeight: FontWeight.w600,
// //                       color: Color(0xFF0F172A),
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ─────────────────────────────────────────────────────────────
// // //  Company header block
// // // ─────────────────────────────────────────────────────────────
// // class _CompanyHeader extends StatelessWidget {
// //   final String quoteNo;
// //   const _CompanyHeader({required this.quoteNo});

// //   @override
// //   Widget build(BuildContext context) {
// //     return Padding(
// //       padding: const EdgeInsets.all(20),
// //       child: LayoutBuilder(
// //         builder: (context, constraints) {
// //           final isNarrow = constraints.maxWidth < 380;

// //           final logoAndName = Row(
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             children: [
// //               Container(
// //                 width: 48,
// //                 height: 48,
// //                 decoration: BoxDecoration(
// //                   color: const Color(0xFFEEF3FF),
// //                   borderRadius: BorderRadius.circular(10),
// //                 ),
// //                 child: const Icon(
// //                   Icons.business,
// //                   color: Color(0xFF5B89FF),
// //                   size: 24,
// //                 ),
// //               ),
// //               const SizedBox(width: 12),
// //               Expanded(
// //                 child: Column(
// //                   crossAxisAlignment: CrossAxisAlignment.start,
// //                   children: [
// //                     Text(
// //                       'VERTICAL LIVING',
// //                       softWrap: true,
// //                       overflow: TextOverflow.visible,
// //                       style: TextStyle(
// //                         fontSize: isNarrow ? 16 : 18,
// //                         fontWeight: FontWeight.w800,
// //                         color: const Color(0xFF5B89FF),
// //                         letterSpacing: 0.3,
// //                         height: 1.2,
// //                       ),
// //                     ),
// //                     const SizedBox(height: 2),
// //                     const Text(
// //                       'PRIDE OF INTERIOR DESIGN & MODULAR EXECUTION',
// //                       softWrap: true,
// //                       style: TextStyle(
// //                         fontSize: 8.5,
// //                         color: Color(0xFF64748B),
// //                         letterSpacing: 0.3,
// //                         height: 1.3,
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             ],
// //           );

// //           final meta = Column(
// //             crossAxisAlignment: isNarrow
// //                 ? CrossAxisAlignment.start
// //                 : CrossAxisAlignment.end,
// //             children: [
// //               _MetaRow('QUOTE REF NO', quoteNo),
// //               _MetaRow('REVISION NO', '01'),
// //               _MetaRow('ISSUE DATE', _today()),
// //             ],
// //           );

// //           if (isNarrow) {
// //             return Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [logoAndName, const SizedBox(height: 14), meta],
// //             );
// //           }

// //           return Row(
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             children: [
// //               Expanded(child: logoAndName),
// //               const SizedBox(width: 12),
// //               meta,
// //             ],
// //           );
// //         },
// //       ),
// //     );
// //   }

// //   String _today() {
// //     final d = DateTime.now();
// //     return '${d.day} ${_month(d.month)} ${d.year}';
// //   }

// //   String _month(int m) => const [
// //     '',
// //     'Jan',
// //     'Feb',
// //     'Mar',
// //     'Apr',
// //     'May',
// //     'Jun',
// //     'Jul',
// //     'Aug',
// //     'Sep',
// //     'Oct',
// //     'Nov',
// //     'Dec',
// //   ][m];
// // }

// // class _MetaRow extends StatelessWidget {
// //   final String label;
// //   final String value;
// //   const _MetaRow(this.label, this.value);

// //   @override
// //   Widget build(BuildContext context) => Padding(
// //     padding: const EdgeInsets.only(bottom: 2),
// //     child: Row(
// //       mainAxisSize: MainAxisSize.min,
// //       children: [
// //         Text(
// //           '$label  ',
// //           style: const TextStyle(
// //             fontSize: 9,
// //             color: Color(0xFF94A3B8),
// //             fontWeight: FontWeight.w500,
// //           ),
// //         ),
// //         Text(
// //           value,
// //           style: const TextStyle(
// //             fontSize: 9,
// //             color: Color(0xFF343D49),
// //             fontWeight: FontWeight.w700,
// //           ),
// //         ),
// //       ],
// //     ),
// //   );
// // }

// // // ─────────────────────────────────────────────────────────────
// // //  Client + Site info row
// // // ─────────────────────────────────────────────────────────────
// // class _ClientSiteRow extends StatelessWidget {
// //   final Map client;
// //   final Map<String, dynamic> quote;
// //   final String quoteNo;
// //   const _ClientSiteRow({
// //     required this.client,
// //     required this.quote,
// //     required this.quoteNo,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     final project = quote['projectDetails'];
// //     final projectName = (project is Map)
// //         ? (project['projectName'] ?? '')
// //         : (quote['mainQuoteName'] ?? '');
// //     final siteLocation = (project is Map)
// //         ? (project['siteLocation'] ?? 'Not Entered Yet')
// //         : 'Not Entered Yet';

// //     return Padding(
// //       padding: const EdgeInsets.all(20),
// //       child: LayoutBuilder(
// //         builder: (context, constraints) {
// //           final isNarrow = constraints.maxWidth < 380;

// //           final clientBox = _InfoBox(
// //             title: 'CLIENT INFO',
// //             rows: [
// //               'Client Name: ${client['clientName'] ?? '—'}',
// //               'WhatsApp: ${client['phoneNumber'] ?? 'Not Entered Yet'}',
// //               'Email: ${client['email'] ?? 'Not Entered Yet'}',
// //             ],
// //           );

// //           final siteBox = _InfoBox(
// //             title: 'SITE CONTACT',
// //             rows: [
// //               'Project: $projectName',
// //               'Site Location: $siteLocation',
// //               'Quote Ref: $quoteNo',
// //             ],
// //           );

// //           if (isNarrow) {
// //             return Column(
// //               children: [
// //                 SizedBox(width: double.infinity, child: clientBox),
// //                 const SizedBox(height: 16),
// //                 SizedBox(width: double.infinity, child: siteBox),
// //               ],
// //             );
// //           }

// //           return Row(
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             children: [
// //               Expanded(child: clientBox),
// //               const SizedBox(width: 16),
// //               Expanded(child: siteBox),
// //             ],
// //           );
// //         },
// //       ),
// //     );
// //   }
// // }

// // class _InfoBox extends StatelessWidget {
// //   final String title;
// //   final List<String> rows;
// //   const _InfoBox({required this.title, required this.rows});

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       padding: const EdgeInsets.all(14),
// //       decoration: BoxDecoration(
// //         color: const Color(0xFFF8FAFF),
// //         borderRadius: BorderRadius.circular(8),
// //         border: Border.all(color: const Color(0xFFE2E8F0)),
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Text(
// //             title,
// //             style: const TextStyle(
// //               fontSize: 10,
// //               fontWeight: FontWeight.w700,
// //               color: Color(0xFF5B89FF),
// //               letterSpacing: 0.5,
// //             ),
// //           ),
// //           const SizedBox(height: 8),
// //           ...rows.map(
// //             (r) => Padding(
// //               padding: const EdgeInsets.only(bottom: 3),
// //               child: Text(
// //                 r,
// //                 style: const TextStyle(fontSize: 11, color: Color(0xFF343D49)),
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ─────────────────────────────────────────────────────────────
// // //  Editable section (what's included, T&C, etc.)
// // // ─────────────────────────────────────────────────────────────
// // class _EditableSection extends StatelessWidget {
// //   final Color color;
// //   final IconData icon;
// //   final String title;
// //   final TextEditingController controller;
// //   final int minLines;

// //   const _EditableSection({
// //     required this.color,
// //     required this.icon,
// //     required this.title,
// //     required this.controller,
// //     this.minLines = 4,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
// //       decoration: BoxDecoration(
// //         color: const Color(0xFFFAFBFF),
// //         borderRadius: BorderRadius.circular(8),
// //         border: Border.all(color: const Color(0xFFF1F5FF)),
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           // section header
// //           ClipRRect(
// //             borderRadius: const BorderRadius.only(
// //               topLeft: Radius.circular(8),
// //               topRight: Radius.circular(8),
// //             ),
// //             child: Stack(
// //               children: [
// //                 Container(
// //                   padding: const EdgeInsets.symmetric(
// //                     horizontal: 14,
// //                     vertical: 10,
// //                   ),
// //                   decoration: BoxDecoration(
// //                     color: color.withOpacity(0.08),
// //                     border: Border(
// //                       bottom: BorderSide(color: color.withOpacity(0.15)),
// //                     ),
// //                   ),
// //                   child: Row(
// //                     children: [
// //                       const SizedBox(width: 3),
// //                       Icon(icon, color: color, size: 14),
// //                       const SizedBox(width: 6),
// //                       Text(
// //                         title,
// //                         style: TextStyle(
// //                           fontSize: 11,
// //                           fontWeight: FontWeight.w700,
// //                           color: color,
// //                           letterSpacing: 0.5,
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //                 Positioned(
// //                   top: 0,
// //                   bottom: 0,
// //                   left: 0,
// //                   child: Container(width: 3, color: color),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           // editable text
// //           Padding(
// //             padding: const EdgeInsets.all(14),
// //             child: TextField(
// //               controller: controller,
// //               minLines: minLines,
// //               maxLines: null,
// //               style: const TextStyle(
// //                 fontSize: 11,
// //                 color: Color(0xFF343D49),
// //                 height: 1.6,
// //               ),
// //               decoration: const InputDecoration(
// //                 border: InputBorder.none,
// //                 isDense: true,
// //                 contentPadding: EdgeInsets.zero,
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ─────────────────────────────────────────────────────────────
// // //  Back to Summary bar
// // // ─────────────────────────────────────────────────────────────
// // class _BackToSummaryBar extends StatelessWidget {
// //   final VoidCallback onTap;
// //   const _BackToSummaryBar({required this.onTap});

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       color: Colors.white,
// //       padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
// //       child: Align(
// //         alignment: Alignment.centerRight,
// //         child: ElevatedButton(
// //           onPressed: onTap,
// //           style: ElevatedButton.styleFrom(
// //             backgroundColor: const Color(0xFF5B89FF),
// //             foregroundColor: Colors.white,
// //             padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
// //             shape: RoundedRectangleBorder(
// //               borderRadius: BorderRadius.circular(10),
// //             ),
// //           ),
// //           child: const Text(
// //             'Back to Summary',
// //             style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }

// // // ─────────────────────────────────────────────────────────────
// // //  Default text constants
// // // ─────────────────────────────────────────────────────────────
// // const _defaultWhatsIncluded = '''• Modular Furniture (As per Approved Design)
// //   Supply and installation of modular furniture strictly as per the final approved designs, layouts, dimensions, and specifications.

// // • Materials & Hardware (As Specified in the Quote)
// //   Quality raw materials including luxury plywood, laminates/finishes, and premium hardware as mentioned in this quotation by brand, model, thickness, and finish.

// // • Factory Finish & Edge-banding (Zero Standard Finish)
// //   Professional factory finish with three-step banding as part of our standard manufacturing process for the selected materials and finishes.''';

// // const _defaultWhatsNotIncluded =
// //     '''• Electrical, Plumbing, Painting & Civil Works (Unless Specifically Quoted)
// //   Electrical work, plumbing work, painting, wall celing/flooring, patchwork, plastering, and any other civil modifications are not included unless they are specifically mentioned in this quotation.

// // • Appliances, Lights & Loose Accessories
// //   Appliances, lights, fixtures, decorative fittings, and loose accessories are not included unless explicitly specified in the quotation.

// // • Debris Removal, Permission & Third-Party Charges
// //   Debris removal, waste disposal, building permissions, society or association charges, parking or loading fees, lift usage charges, and any third-party coordination or approvals are not included unless clearly mentioned in this quotation.''';

// // const _defaultWhatIsFree =
// //     '''Complimentary (Applicable for projects above ₹5,00,000)
// //   • Technical follow-up for space-planning/zoning only
// //   • Includes soft ceiling (false ceiling, patchwork, painting)
// //   • Includes all electrical outlets and accessories
// //   • Subject to Complimentary Terms mentioned in Disclaimer''';

// // const _defaultTerms = '''VERTICAL LIVING – PAYMENT TERMS
// // ─────────────────────────────
// // MILESTONE (AMOUNT / WORK INCLUDED)
// // ● Booking Advance: INR 25,000 (Post site visit, discussion proposal)
// // ● Design Approval: INR 25,000 (15-20 design, site measurements, BOQ)
// // ● Procurement: 40% of total (material purchase, fabrication initiation)
// // ● Execution: 40% of total (installation, finishing, electrical/plumbing)
// // ● Handover: 10% of total (deep clean, cleaning, final handover)

// // PAYMENT TERMS AND CONDITIONS
// // ─────────────────────────────
// // • Delayed Payments: Interest of 2% per month applies after 5 working days.
// // • GST: As applicable by law.
// // • Optimum Clause: Material cost may vary significantly upon actual requirement.''';

// // const _defaultDisclaimer = '''DISCLAIMER: PRELIMINARY ESTIMATE & CHANGE CONTROL
// // ─────────────────────────────
// // 1. PURPOSE OF PRELIMINARY QUOTE: Any quote, estimate or soft-launch pricing is shared solely to help the Client assess feasibility. Final project cost may vary significantly upon actual requirement and design are defined.

// // 2. INDICATIVE NATURE OF QUOTES: Items shown without complete regular stamps, site measurements, material preferences are only indicative and not binding. Final pricing is issued only after design finalization and material selection.

// // 3. DESIGN/STRUCTURAL: All dimensions, finishes, and specifications are based on details approved at the time of quotation. Changes requested after approval will be treated as variations with additional costs.''';
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:printing/printing.dart';
// import 'package:vertical_living/services/quote/presalesquote.dart';
// import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/quote_stepper_header.dart';
// import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/quotepdfbuilder.dart';

// class QuotePreviewScreen extends StatefulWidget {
//   final Map<String, dynamic> quote;
//   final String organizationId;
//   final Map<String, dynamic> processedConfig;

//   const QuotePreviewScreen({
//     super.key,
//     required this.quote,
//     required this.organizationId,
//     required this.processedConfig,
//   });

//   @override
//   State<QuotePreviewScreen> createState() => _QuotePreviewScreenState();
// }

// class _QuotePreviewScreenState extends State<QuotePreviewScreen> {
//   bool _saving = false;

//   // Editable PDF text fields
//   late final TextEditingController _clientTextCtrl;
//   late final TextEditingController _projectTextCtrl;
//   late final TextEditingController _whatsIncludedCtrl;
//   late final TextEditingController _whatsNotIncludedCtrl;
//   late final TextEditingController _whatIsFreeCtrl;
//   late final TextEditingController _termsCtrl;
//   late final TextEditingController _disclaimerCtrl;

//   @override
//   void initState() {
//     super.initState();
//     final q = widget.quote;
//     final client = q['clientData'] ?? {};
//     final project = q['projectDetails'];

//     _clientTextCtrl = TextEditingController(
//       text:
//           'Client Name: ${client['clientName'] ?? ''}\n'
//           'WhatsApp: ${client['phoneNumber'] ?? 'Not Entered Yet'}\n'
//           'Email: ${client['email'] ?? 'Not Entered Yet'}',
//     );
//     _projectTextCtrl = TextEditingController(
//       text: (project is Map)
//           ? 'Project: ${project['projectName'] ?? ''}\n'
//                 'Site Contact: ${project['siteLocation'] ?? 'Not Entered Yet'}'
//           : 'Project: ${q['mainQuoteName'] ?? ''}',
//     );
//     _whatsIncludedCtrl = TextEditingController(
//       text: q['whatsIncluded'] ?? _defaultWhatsIncluded,
//     );
//     _whatsNotIncludedCtrl = TextEditingController(
//       text: q['whatsNotIncluded'] ?? _defaultWhatsNotIncluded,
//     );
//     _whatIsFreeCtrl = TextEditingController(
//       text: q['whatIsFree'] ?? _defaultWhatIsFree,
//     );
//     _termsCtrl = TextEditingController(
//       text: q['TermsAndConditions'] ?? _defaultTerms,
//     );
//     _disclaimerCtrl = TextEditingController(
//       text: q['disclaimer'] ?? _defaultDisclaimer,
//     );
//   }

//   @override
//   void dispose() {
//     _clientTextCtrl.dispose();
//     _projectTextCtrl.dispose();
//     _whatsIncludedCtrl.dispose();
//     _whatsNotIncludedCtrl.dispose();
//     _whatIsFreeCtrl.dispose();
//     _termsCtrl.dispose();
//     _disclaimerCtrl.dispose();
//     super.dispose();
//   }

//   Future<void> _saveTemplate() async {
//     setState(() => _saving = true);
//     try {
//       await PreSalesQuoteAPIs.updateQuotePDFDetails(
//         quoteId: widget.quote['_id'].toString(),
//         clientDataTextArea: _clientTextCtrl.text,
//         projectDetailsTextArea: _projectTextCtrl.text,
//         whatsIncluded: _whatsIncludedCtrl.text,
//         whatsNotIncluded: _whatsNotIncludedCtrl.text,
//         whatIsFree: _whatIsFreeCtrl.text,
//         termsAndConditions: _termsCtrl.text,
//         disclaimer: _disclaimerCtrl.text,
//         processedConfig: widget.processedConfig,
//       );
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('Template saved successfully'),
//             backgroundColor: Color(0xFF5B89FF),
//             behavior: SnackBarBehavior.floating,
//           ),
//         );
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Failed to save: $e'),
//             backgroundColor: Colors.red[700],
//             behavior: SnackBarBehavior.floating,
//           ),
//         );
//       }
//     } finally {
//       setState(() => _saving = false);
//     }
//   }

//   Future<void> _printPDF() async {
//     try {
//       final doc = await QuotePdfBuilder.build(
//         quote: widget.quote,
//         organizationName: widget.quote['organizationName']?.toString() ?? '',
//         organizationAddress:
//             widget.quote['organizationAddress']?.toString() ?? '',
//         organizationPhone:
//             widget.quote['organizationPhoneNo']?.toString() ?? '',
//         whatsIncluded: _whatsIncludedCtrl.text,
//         whatsNotIncluded: _whatsNotIncludedCtrl.text,
//         whatIsFree: _whatIsFreeCtrl.text,
//         terms: _termsCtrl.text,
//         disclaimer: _disclaimerCtrl.text,
//       );

//       final bytes = await doc.save();
//       final quoteNo = widget.quote['quoteNo']?.toString() ?? 'quote';
//       final fileName = 'VerticalLiving_$quoteNo.pdf';

//       if (!mounted) return;
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => Scaffold(
//             appBar: AppBar(title: Text(fileName)),
//             body: PdfPreview(
//               build: (format) => bytes,
//               canChangePageFormat: false,
//               canChangeOrientation: false,
//               canDebug: false,
//               pdfFileName: fileName,
//             ),
//           ),
//         ),
//       );
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Failed to generate PDF: $e'),
//             backgroundColor: Colors.red[700],
//             behavior: SnackBarBehavior.floating,
//           ),
//         );
//       }
//     }
//   }

//   String get _quoteNo => widget.quote['quoteNo'] ?? '—';
//   String get _quoteName => widget.quote['mainQuoteName'] ?? 'Quote';
//   Map get _client => widget.quote['clientData'] ?? {};
//   String get _totalAmount {
//     final v = widget.quote['totalAmount'] ?? 0;
//     return '₹${v.toString()}';
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8FAFC),
//       body: Column(
//         children: [
//           QuoteStepperHeader(
//             quote: widget.quote,
//             currentStep: 5,
//             onBack: () => Navigator.pop(context),
//           ),
//           Expanded(
//             child: Row(
//               children: [
//                 // ── PDF preview panel (center) ───────────────
//                 Expanded(
//                   child: SingleChildScrollView(
//                     padding: const EdgeInsets.all(24),
//                     child: Center(
//                       child: ConstrainedBox(
//                         constraints: const BoxConstraints(maxWidth: 680),
//                         child: _PDFPreviewCard(
//                           quoteNo: _quoteNo,
//                           quoteName: _quoteName,
//                           client: _client,
//                           quote: widget.quote,
//                           totalAmount: _totalAmount,
//                           whatsIncludedCtrl: _whatsIncludedCtrl,
//                           whatsNotIncludedCtrl: _whatsNotIncludedCtrl,
//                           whatIsFreeCtrl: _whatIsFreeCtrl,
//                           termsCtrl: _termsCtrl,
//                           disclaimerCtrl: _disclaimerCtrl,
//                           onSaveTemplate: _saving ? null : _saveTemplate,
//                           onPrintPDF: _printPDF,
//                           saving: _saving,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           // Back to Step 4 button
//           _BackToSummaryBar(onTap: () => Navigator.of(context).pop()),
//         ],
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  PDF Preview Card — mirrors Image 7 layout
// // ─────────────────────────────────────────────────────────────
// class _PDFPreviewCard extends StatelessWidget {
//   final String quoteNo;
//   final String quoteName;
//   final Map client;
//   final Map<String, dynamic> quote;
//   final String totalAmount;
//   final TextEditingController whatsIncludedCtrl;
//   final TextEditingController whatsNotIncludedCtrl;
//   final TextEditingController whatIsFreeCtrl;
//   final TextEditingController termsCtrl;
//   final TextEditingController disclaimerCtrl;
//   final VoidCallback? onSaveTemplate;
//   final VoidCallback onPrintPDF;
//   final bool saving;

//   const _PDFPreviewCard({
//     required this.quoteNo,
//     required this.quoteName,
//     required this.client,
//     required this.quote,
//     required this.totalAmount,
//     required this.whatsIncludedCtrl,
//     required this.whatsNotIncludedCtrl,
//     required this.whatIsFreeCtrl,
//     required this.termsCtrl,
//     required this.disclaimerCtrl,
//     this.onSaveTemplate,
//     required this.onPrintPDF,
//     required this.saving,
//   });

//   /// Builds the per-unit Execution Scope / Product Estimate cards
//   /// from quote['config']. Shape mirrors Step 4:
//   /// { roomId: { rIdx: { prodId: { pIdx: details } } } }
//   List<Widget> _buildProductCards() {
//     final config = quote['config'];
//     if (config is! Map) return [];

//     final cards = <Widget>[];
//     int counter = 1;

//     config.forEach((roomId, roomInsts) {
//       if (roomInsts is! Map) return;
//       roomInsts.forEach((rIdx, products) {
//         if (products is! Map) return;
//         products.forEach((prodId, instances) {
//           if (instances is! Map) return;
//           instances.forEach((pIdx, details) {
//             if (details is! Map) return;

//             final h = (details['h'] ?? 0) as num;
//             final w = (details['w'] ?? 0) as num;
//             final d = (details['d'] ?? 0) as num;
//             final plywoodCost = (details['plywoodCost'] ?? 0) as num;
//             final plywoodName = details['plywoodName']?.toString() ?? '';
//             final productName =
//                 details['name']?.toString() ?? prodId.toString();

//             final area = h * w;
//             final coreMaterialCost = area * plywoodCost;

//             cards.add(
//               _ProductCard(
//                 index: counter,
//                 productLabel: productName,
//                 productTotal: coreMaterialCost,
//                 length: h,
//                 height: w,
//                 depth: d,
//                 plywoodBrandName: plywoodName,
//                 coreMaterialCost: coreMaterialCost,
//                 grandTotal: coreMaterialCost,
//               ),
//             );
//             counter++;
//           });
//         });
//       });
//     });

//     return cards;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.06),
//             blurRadius: 20,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // ── action buttons row ──────────────────────────
//           Padding(
//             padding: const EdgeInsets.all(16),
//             child: LayoutBuilder(
//               builder: (context, constraints) {
//                 final isNarrow = constraints.maxWidth < 360;

//                 final saveButton = OutlinedButton(
//                   onPressed: saving ? null : onSaveTemplate,
//                   style: OutlinedButton.styleFrom(
//                     side: const BorderSide(color: Color(0xFF5B89FF)),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 16,
//                       vertical: 10,
//                     ),
//                   ),
//                   child: saving
//                       ? const SizedBox(
//                           width: 14,
//                           height: 14,
//                           child: CircularProgressIndicator(
//                             strokeWidth: 2,
//                             color: Color(0xFF5B89FF),
//                           ),
//                         )
//                       : const Text(
//                           'Save Template Changes',
//                           style: TextStyle(
//                             color: Color(0xFF5B89FF),
//                             fontSize: 12,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                 );

//                 final printButton = ElevatedButton(
//                   onPressed: onPrintPDF,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xFF22C55E),
//                     foregroundColor: Colors.white,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 16,
//                       vertical: 10,
//                     ),
//                   ),
//                   child: const Text(
//                     'Print PDF',
//                     style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
//                   ),
//                 );

//                 if (isNarrow) {
//                   return Column(
//                     crossAxisAlignment: CrossAxisAlignment.stretch,
//                     children: [
//                       saveButton,
//                       const SizedBox(height: 10),
//                       printButton,
//                     ],
//                   );
//                 }

//                 return Row(
//                   mainAxisAlignment: MainAxisAlignment.end,
//                   children: [
//                     saveButton,
//                     const SizedBox(width: 10),
//                     printButton,
//                   ],
//                 );
//               },
//             ),
//           ),

//           const Divider(height: 1, color: Color(0xFFF1F5FF)),

//           // ── Company header ──────────────────────────────
//           _CompanyHeader(quoteNo: quoteNo),

//           // ── NEW: Registered Entity / Contact / Tax boxes ─
//           // NOTE: GSTIN, email, and website are intentionally left out —
//           // getSingleOrganization() does not return these fields yet.
//           // organizationName / address / organizationPhoneNo come from
//           // OrganizationAPIs.getSingleOrganization(orgId) — wire that call
//           // in the parent screen and pass the values down once available.
//           _OrgInfoRow(
//             organizationName: quote['organizationName']?.toString() ?? '',
//             address: quote['organizationAddress']?.toString() ?? '',
//             phoneNo: quote['organizationPhoneNo']?.toString() ?? '',
//           ),

//           const Divider(height: 1, color: Color(0xFFF1F5FF)),

//           // ── Client + Site info ──────────────────────────
//           _ClientSiteRow(client: client, quote: quote, quoteNo: quoteNo),

//           const Divider(height: 1, color: Color(0xFFF1F5FF)),

//           // ── Editable sections ───────────────────────────
//           _EditableSection(
//             color: const Color(0xFF22C55E),
//             icon: Icons.check_circle_outline,
//             title: 'WHAT IS INCLUDED',
//             controller: whatsIncludedCtrl,
//           ),
//           _EditableSection(
//             color: Colors.red,
//             icon: Icons.cancel_outlined,
//             title: 'WHAT IS EXCLUDED',
//             controller: whatsNotIncludedCtrl,
//           ),
//           _EditableSection(
//             color: const Color(0xFF5B89FF),
//             icon: Icons.card_giftcard_outlined,
//             title: 'WHAT IS FREE',
//             controller: whatIsFreeCtrl,
//           ),
//           _EditableSection(
//             color: const Color(0xFFF97316),
//             icon: Icons.gavel_outlined,
//             title: 'TERMS & CONDITIONS',
//             controller: termsCtrl,
//             minLines: 8,
//           ),
//           _EditableSection(
//             color: const Color(0xFF64748B),
//             icon: Icons.info_outline,
//             title: 'PROJECT DISCLAIMER',
//             controller: disclaimerCtrl,
//             minLines: 6,
//           ),

//           // ── NEW: Execution Scope & Product Estimates ─────
//           const _SectionDivider(),
//           const Padding(
//             padding: EdgeInsets.fromLTRB(20, 8, 20, 16),
//             child: Text(
//               'Execution Scope & Product Estimates',
//               style: TextStyle(
//                 fontSize: 15,
//                 fontWeight: FontWeight.w700,
//                 color: Color(0xFF0F172A),
//               ),
//             ),
//           ),
//           ..._buildProductCards(),

//           const SizedBox(height: 24),
//         ],
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  NEW: Registered Entity / Contact Details / Tax Registration
// //  GSTIN, email, and website are omitted for now — not yet
// //  returned by getSingleOrganization(). Add them in once the
// //  backend response includes those fields.
// // ─────────────────────────────────────────────────────────────
// class _OrgInfoRow extends StatelessWidget {
//   final String organizationName;
//   final String address;
//   final String phoneNo;

//   const _OrgInfoRow({
//     required this.organizationName,
//     required this.address,
//     required this.phoneNo,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
//       child: LayoutBuilder(
//         builder: (context, constraints) {
//           final isNarrow = constraints.maxWidth < 380;

//           final registeredEntityBox = _OrgInfoBox(
//             icon: Icons.badge_outlined,
//             iconColor: const Color(0xFF5B89FF),
//             title: 'REGISTERED ENTITY',
//             child: Text(
//               [
//                 if (organizationName.isNotEmpty) organizationName,
//                 if (address.isNotEmpty) address,
//               ].join('\n'),
//               softWrap: true,
//               style: const TextStyle(
//                 fontSize: 10.5,
//                 color: Color(0xFF343D49),
//                 height: 1.5,
//               ),
//             ),
//           );

//           final contactDetailsBox = _OrgInfoBox(
//             icon: Icons.phone_outlined,
//             iconColor: const Color(0xFFF97316),
//             title: 'CONTACT DETAILS',
//             child: Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Padding(
//                   padding: EdgeInsets.only(top: 1),
//                   child: Icon(Icons.call, size: 12, color: Color(0xFF64748B)),
//                 ),
//                 const SizedBox(width: 6),
//                 Expanded(
//                   child: Text(
//                     phoneNo.isEmpty ? 'Not Entered Yet' : phoneNo,
//                     softWrap: true,
//                     style: const TextStyle(
//                       fontSize: 10.5,
//                       color: Color(0xFF343D49),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           );

//           if (isNarrow) {
//             return Column(
//               children: [
//                 SizedBox(width: double.infinity, child: registeredEntityBox),
//                 const SizedBox(height: 12),
//                 SizedBox(width: double.infinity, child: contactDetailsBox),
//               ],
//             );
//           }

//           return Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Expanded(child: registeredEntityBox),
//               const SizedBox(width: 12),
//               Expanded(child: contactDetailsBox),
//             ],
//           );
//         },
//       ),
//     );
//   }
// }

// class _OrgInfoBox extends StatelessWidget {
//   final IconData icon;
//   final Color iconColor;
//   final String title;
//   final Widget child;

//   const _OrgInfoBox({
//     required this.icon,
//     required this.iconColor,
//     required this.title,
//     required this.child,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: const Color(0xFFE2E8F0)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Icon(icon, size: 13, color: iconColor),
//               const SizedBox(width: 6),
//               Text(
//                 title,
//                 style: TextStyle(
//                   fontSize: 10,
//                   fontWeight: FontWeight.w700,
//                   color: iconColor,
//                   letterSpacing: 0.5,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 8),
//           child,
//         ],
//       ),
//     );
//   }
// }

// class _SectionDivider extends StatelessWidget {
//   const _SectionDivider();
//   @override
//   Widget build(BuildContext context) =>
//       const Divider(height: 1, color: Color(0xFFF1F5FF));
// }

// // ─────────────────────────────────────────────────────────────
// //  NEW: Single product/unit card under Execution Scope section
// // ─────────────────────────────────────────────────────────────
// class _ProductCard extends StatelessWidget {
//   final int index;
//   final String productLabel;
//   final num productTotal;
//   final num length;
//   final num height;
//   final num depth;
//   final String plywoodBrandName;
//   final num coreMaterialCost;
//   final num grandTotal;

//   const _ProductCard({
//     required this.index,
//     required this.productLabel,
//     required this.productTotal,
//     required this.length,
//     required this.height,
//     required this.depth,
//     required this.plywoodBrandName,
//     required this.coreMaterialCost,
//     required this.grandTotal,
//   });

//   String _money(num v) {
//     final s = v.round().toString();
//     final buf = StringBuffer();
//     final rev = s.split('').reversed.toList();
//     for (int i = 0; i < rev.length; i++) {
//       if (i == 3 || (i > 3 && (i - 3) % 2 == 0)) buf.write(',');
//       buf.write(rev[i]);
//     }
//     return '₹${buf.toString().split('').reversed.join()}';
//   }

//   /// Auto-generated scope sentence, e.g.:
//   /// "The fabrication of the wardrobe systems is precisely engineered
//   ///  utilizing Sharon GOLD-BWP."
//   String get _scopeText {
//     final label = productLabel.trim().isEmpty
//         ? 'modular unit'
//         : productLabel.trim().toLowerCase();
//     final brand = plywoodBrandName.trim().isEmpty
//         ? 'the specified material'
//         : plywoodBrandName.trim();
//     return 'The fabrication of the $label systems is precisely engineered '
//         'utilizing $brand.';
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
//       clipBehavior: Clip.antiAlias,
//       decoration: BoxDecoration(
//         color: const Color(0xFFF8FAFC),
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Stack(
//         children: [
//           Positioned(
//             top: 0,
//             bottom: 0,
//             left: 0,
//             child: Container(width: 4, color: const Color(0xFF5B89FF)),
//           ),
//           Padding(
//             padding: const EdgeInsets.all(18),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   '$index. $productLabel:',
//                   style: const TextStyle(
//                     fontSize: 14,
//                     fontWeight: FontWeight.w700,
//                     color: Color(0xFF0F172A),
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   'Product Total: ${_money(productTotal)}',
//                   style: const TextStyle(
//                     fontSize: 13,
//                     fontWeight: FontWeight.w700,
//                     color: Color(0xFF22C55E),
//                   ),
//                 ),
//                 const SizedBox(height: 14),

//                 // Image placeholder + Technical Dimensions
//                 LayoutBuilder(
//                   builder: (context, constraints) {
//                     final narrow = constraints.maxWidth < 480;
//                     final imageBox = _ImagePlaceholder();
//                     final dimsBox = _DimensionsBox(
//                       length: length,
//                       height: height,
//                       depth: depth,
//                     );
//                     if (narrow) {
//                       return Column(
//                         children: [
//                           imageBox,
//                           const SizedBox(height: 12),
//                           dimsBox,
//                         ],
//                       );
//                     }
//                     return Row(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         SizedBox(width: 170, child: imageBox),
//                         const SizedBox(width: 16),
//                         Expanded(child: dimsBox),
//                       ],
//                     );
//                   },
//                 ),

//                 const SizedBox(height: 18),
//                 const Text(
//                   'Execution Scope of Work',
//                   style: TextStyle(
//                     fontSize: 12,
//                     fontWeight: FontWeight.w700,
//                     color: Color(0xFF0F172A),
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 Container(
//                   width: double.infinity,
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(8),
//                     border: Border.all(color: const Color(0xFFE2E8F0)),
//                   ),
//                   child: Text(
//                     _scopeText,
//                     style: const TextStyle(
//                       fontSize: 11.5,
//                       color: Color(0xFF5B89FF),
//                       height: 1.5,
//                     ),
//                   ),
//                 ),

//                 const SizedBox(height: 18),
//                 const Text(
//                   'Material & Brand Specifications',
//                   style: TextStyle(
//                     fontSize: 12,
//                     fontWeight: FontWeight.w700,
//                     color: Color(0xFF0F172A),
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 _MaterialTable(brandName: plywoodBrandName),

//                 const SizedBox(height: 18),
//                 const Text(
//                   'Cost Break-Up',
//                   style: TextStyle(
//                     fontSize: 12,
//                     fontWeight: FontWeight.w700,
//                     color: Color(0xFF0F172A),
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 _CostTable(
//                   coreMaterialCost: coreMaterialCost,
//                   moneyFmt: _money,
//                 ),

//                 const SizedBox(height: 16),
//                 Align(
//                   alignment: Alignment.centerRight,
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 18,
//                       vertical: 12,
//                     ),
//                     decoration: BoxDecoration(
//                       color: const Color(0xFFEFFDF4),
//                       borderRadius: BorderRadius.circular(10),
//                       border: Border.all(color: const Color(0xFFBBF2D0)),
//                     ),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.end,
//                       children: [
//                         const Text(
//                           'Grand Total',
//                           style: TextStyle(
//                             fontSize: 10,
//                             color: Color(0xFF64748B),
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                         const SizedBox(height: 2),
//                         Text(
//                           _money(grandTotal),
//                           style: const TextStyle(
//                             fontSize: 16,
//                             fontWeight: FontWeight.w800,
//                             color: Color(0xFF22C55E),
//                           ),
//                         ),
//                       ],
//                     ),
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

// class _ImagePlaceholder extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text(
//           'PRODUCT IMAGE',
//           style: TextStyle(
//             fontSize: 9,
//             fontWeight: FontWeight.w700,
//             color: Color(0xFF5B89FF),
//             letterSpacing: 0.4,
//           ),
//         ),
//         const SizedBox(height: 6),
//         Container(
//           height: 100,
//           width: double.infinity,
//           decoration: BoxDecoration(
//             color: const Color(0xFFF1F4FA),
//             borderRadius: BorderRadius.circular(8),
//             border: Border.all(
//               color: const Color(0xFF5B89FF).withOpacity(0.35),
//             ),
//           ),
//           child: const Center(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Icon(
//                   Icons.cloud_upload_outlined,
//                   color: Color(0xFF94A3B8),
//                   size: 20,
//                 ),
//                 SizedBox(height: 4),
//                 Text(
//                   'Upload 3D Image',
//                   style: TextStyle(fontSize: 9, color: Color(0xFF94A3B8)),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }

// class _DimensionsBox extends StatelessWidget {
//   final num length;
//   final num height;
//   final num depth;
//   const _DimensionsBox({
//     required this.length,
//     required this.height,
//     required this.depth,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: const Color(0xFFE2E8F0)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: const [
//               SizedBox(
//                 width: 3,
//                 height: 12,
//                 child: ColoredBox(color: Color(0xFF5B89FF)),
//               ),
//               SizedBox(width: 6),
//               Text(
//                 'TECHNICAL DIMENSIONS',
//                 style: TextStyle(
//                   fontSize: 9,
//                   fontWeight: FontWeight.w700,
//                   color: Color(0xFF64748B),
//                   letterSpacing: 0.4,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 10),
//           Row(
//             children: [
//               _DimChip(
//                 label: 'LENGTH',
//                 value: length,
//                 color: const Color(0xFF5B89FF),
//               ),
//               const SizedBox(
//                 width: 14,
//                 child: Center(
//                   child: Text(
//                     '×',
//                     style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
//                   ),
//                 ),
//               ),
//               _DimChip(
//                 label: 'HEIGHT',
//                 value: height,
//                 color: const Color(0xFFF97316),
//               ),
//               const SizedBox(
//                 width: 14,
//                 child: Center(
//                   child: Text(
//                     '×',
//                     style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
//                   ),
//                 ),
//               ),
//               _DimChip(
//                 label: 'DEPTH',
//                 value: depth,
//                 color: const Color(0xFF22C55E),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _DimChip extends StatelessWidget {
//   final String label;
//   final num value;
//   final Color color;
//   const _DimChip({
//     required this.label,
//     required this.value,
//     required this.color,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Expanded(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             label,
//             style: const TextStyle(
//               fontSize: 8,
//               color: Color(0xFF94A3B8),
//               fontWeight: FontWeight.w600,
//               letterSpacing: 0.3,
//             ),
//           ),
//           const SizedBox(height: 3),
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
//             decoration: BoxDecoration(
//               color: color.withOpacity(0.08),
//               borderRadius: BorderRadius.circular(6),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Text(
//                   '$value',
//                   style: TextStyle(
//                     fontSize: 13,
//                     fontWeight: FontWeight.w800,
//                     color: color,
//                   ),
//                 ),
//                 const SizedBox(width: 3),
//                 const Text(
//                   'ft',
//                   style: TextStyle(fontSize: 9, color: Color(0xFF94A3B8)),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _MaterialTable extends StatelessWidget {
//   final String brandName;
//   const _MaterialTable({required this.brandName});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: const Color(0xFFE2E8F0)),
//       ),
//       clipBehavior: Clip.antiAlias,
//       child: Column(
//         children: [
//           Container(
//             color: const Color(0xFFF8FAFC),
//             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
//             child: const Row(
//               children: [
//                 Expanded(
//                   flex: 3,
//                   child: Text(
//                     'Category',
//                     style: TextStyle(
//                       fontSize: 10,
//                       fontWeight: FontWeight.w700,
//                       color: Color(0xFF343D49),
//                     ),
//                   ),
//                 ),
//                 Expanded(
//                   flex: 4,
//                   child: Text(
//                     'Brand',
//                     style: TextStyle(
//                       fontSize: 10,
//                       fontWeight: FontWeight.w700,
//                       color: Color(0xFF343D49),
//                     ),
//                   ),
//                 ),
//                 Expanded(
//                   flex: 5,
//                   child: Text(
//                     'Description',
//                     style: TextStyle(
//                       fontSize: 10,
//                       fontWeight: FontWeight.w700,
//                       color: Color(0xFF343D49),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           if (brandName.isNotEmpty)
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
//               decoration: const BoxDecoration(
//                 border: Border(top: BorderSide(color: Color(0xFFF1F5FF))),
//               ),
//               child: Row(
//                 children: [
//                   const Expanded(
//                     flex: 3,
//                     child: Text(
//                       'Plywood',
//                       style: TextStyle(fontSize: 11, color: Color(0xFF343D49)),
//                     ),
//                   ),
//                   Expanded(
//                     flex: 4,
//                     child: Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 8,
//                         vertical: 4,
//                       ),
//                       decoration: BoxDecoration(
//                         color: const Color(0xFFEEF3FF),
//                         borderRadius: BorderRadius.circular(6),
//                       ),
//                       child: Text(
//                         brandName.toUpperCase(),
//                         softWrap: true,
//                         overflow: TextOverflow.visible,
//                         style: const TextStyle(
//                           fontSize: 9.5,
//                           fontWeight: FontWeight.w700,
//                           color: Color(0xFF5B89FF),
//                           height: 1.3,
//                         ),
//                       ),
//                     ),
//                   ),
//                   const Expanded(flex: 5, child: SizedBox()),
//                 ],
//               ),
//             ),
//         ],
//       ),
//     );
//   }
// }

// class _CostTable extends StatelessWidget {
//   final num coreMaterialCost;
//   final String Function(num) moneyFmt;
//   const _CostTable({required this.coreMaterialCost, required this.moneyFmt});

//   @override
//   Widget build(BuildContext context) {
//     final lines = <MapEntry<String, num>>[
//       MapEntry('Core Materials (Plywood & Laminates)', coreMaterialCost),
//       const MapEntry('Fittings & Accessories', 0),
//       const MapEntry('Adhesives & Glues', 0),
//       const MapEntry('Non-Branded Materials', 0),
//     ];

//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: const Color(0xFFE2E8F0)),
//       ),
//       clipBehavior: Clip.antiAlias,
//       child: Column(
//         children: [
//           Container(
//             color: const Color(0xFFEEF3FF),
//             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
//             child: const Row(
//               children: [
//                 Expanded(
//                   child: Text(
//                     'Description',
//                     style: TextStyle(
//                       fontSize: 10,
//                       fontWeight: FontWeight.w700,
//                       color: Color(0xFF343D49),
//                     ),
//                   ),
//                 ),
//                 Text(
//                   'Amount (₹)',
//                   style: TextStyle(
//                     fontSize: 10,
//                     fontWeight: FontWeight.w700,
//                     color: Color(0xFF343D49),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           for (final l in lines)
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
//               decoration: const BoxDecoration(
//                 border: Border(top: BorderSide(color: Color(0xFFF1F5FF))),
//               ),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: Text(
//                       l.key,
//                       style: const TextStyle(
//                         fontSize: 11,
//                         color: Color(0xFF343D49),
//                       ),
//                     ),
//                   ),
//                   Text(
//                     moneyFmt(l.value),
//                     style: const TextStyle(
//                       fontSize: 11,
//                       fontWeight: FontWeight.w600,
//                       color: Color(0xFF0F172A),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//         ],
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Company header block
// // ─────────────────────────────────────────────────────────────
// class _CompanyHeader extends StatelessWidget {
//   final String quoteNo;
//   const _CompanyHeader({required this.quoteNo});

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.all(20),
//       child: LayoutBuilder(
//         builder: (context, constraints) {
//           final isNarrow = constraints.maxWidth < 380;

//           final logoAndName = Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Container(
//                 width: 48,
//                 height: 48,
//                 decoration: BoxDecoration(
//                   color: const Color(0xFFEEF3FF),
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: const Icon(
//                   Icons.business,
//                   color: Color(0xFF5B89FF),
//                   size: 24,
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'VERTICAL LIVING',
//                       softWrap: true,
//                       overflow: TextOverflow.visible,
//                       style: TextStyle(
//                         fontSize: isNarrow ? 16 : 18,
//                         fontWeight: FontWeight.w800,
//                         color: const Color(0xFF5B89FF),
//                         letterSpacing: 0.3,
//                         height: 1.2,
//                       ),
//                     ),
//                     const SizedBox(height: 2),
//                     const Text(
//                       'PRIDE OF INTERIOR DESIGN & MODULAR EXECUTION',
//                       softWrap: true,
//                       style: TextStyle(
//                         fontSize: 8.5,
//                         color: Color(0xFF64748B),
//                         letterSpacing: 0.3,
//                         height: 1.3,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           );

//           final meta = Column(
//             crossAxisAlignment: isNarrow
//                 ? CrossAxisAlignment.start
//                 : CrossAxisAlignment.end,
//             children: [
//               _MetaRow('QUOTE REF NO', quoteNo),
//               _MetaRow('REVISION NO', '01'),
//               _MetaRow('ISSUE DATE', _today()),
//             ],
//           );

//           if (isNarrow) {
//             return Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [logoAndName, const SizedBox(height: 14), meta],
//             );
//           }

//           return Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Expanded(child: logoAndName),
//               const SizedBox(width: 12),
//               meta,
//             ],
//           );
//         },
//       ),
//     );
//   }

//   String _today() {
//     final d = DateTime.now();
//     return '${d.day} ${_month(d.month)} ${d.year}';
//   }

//   String _month(int m) => const [
//     '',
//     'Jan',
//     'Feb',
//     'Mar',
//     'Apr',
//     'May',
//     'Jun',
//     'Jul',
//     'Aug',
//     'Sep',
//     'Oct',
//     'Nov',
//     'Dec',
//   ][m];
// }

// class _MetaRow extends StatelessWidget {
//   final String label;
//   final String value;
//   const _MetaRow(this.label, this.value);

//   @override
//   Widget build(BuildContext context) => Padding(
//     padding: const EdgeInsets.only(bottom: 2),
//     child: Row(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Text(
//           '$label  ',
//           style: const TextStyle(
//             fontSize: 9,
//             color: Color(0xFF94A3B8),
//             fontWeight: FontWeight.w500,
//           ),
//         ),
//         Text(
//           value,
//           style: const TextStyle(
//             fontSize: 9,
//             color: Color(0xFF343D49),
//             fontWeight: FontWeight.w700,
//           ),
//         ),
//       ],
//     ),
//   );
// }

// // ─────────────────────────────────────────────────────────────
// //  Client + Site info row
// // ─────────────────────────────────────────────────────────────
// class _ClientSiteRow extends StatelessWidget {
//   final Map client;
//   final Map<String, dynamic> quote;
//   final String quoteNo;
//   const _ClientSiteRow({
//     required this.client,
//     required this.quote,
//     required this.quoteNo,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final project = quote['projectDetails'];
//     final projectName = (project is Map)
//         ? (project['projectName'] ?? '')
//         : (quote['mainQuoteName'] ?? '');
//     final siteLocation = (project is Map)
//         ? (project['siteLocation'] ?? 'Not Entered Yet')
//         : 'Not Entered Yet';

//     return Padding(
//       padding: const EdgeInsets.all(20),
//       child: LayoutBuilder(
//         builder: (context, constraints) {
//           final isNarrow = constraints.maxWidth < 380;

//           final clientBox = _InfoBox(
//             title: 'CLIENT INFO',
//             rows: [
//               'Client Name: ${client['clientName'] ?? '—'}',
//               'WhatsApp: ${client['phoneNumber'] ?? 'Not Entered Yet'}',
//               'Email: ${client['email'] ?? 'Not Entered Yet'}',
//             ],
//           );

//           final siteBox = _InfoBox(
//             title: 'SITE CONTACT',
//             rows: [
//               'Project: $projectName',
//               'Site Location: $siteLocation',
//               'Quote Ref: $quoteNo',
//             ],
//           );

//           if (isNarrow) {
//             return Column(
//               children: [
//                 SizedBox(width: double.infinity, child: clientBox),
//                 const SizedBox(height: 16),
//                 SizedBox(width: double.infinity, child: siteBox),
//               ],
//             );
//           }

//           return Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Expanded(child: clientBox),
//               const SizedBox(width: 16),
//               Expanded(child: siteBox),
//             ],
//           );
//         },
//       ),
//     );
//   }
// }

// class _InfoBox extends StatelessWidget {
//   final String title;
//   final List<String> rows;
//   const _InfoBox({required this.title, required this.rows});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         color: const Color(0xFFF8FAFF),
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: const Color(0xFFE2E8F0)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             title,
//             style: const TextStyle(
//               fontSize: 10,
//               fontWeight: FontWeight.w700,
//               color: Color(0xFF5B89FF),
//               letterSpacing: 0.5,
//             ),
//           ),
//           const SizedBox(height: 8),
//           ...rows.map(
//             (r) => Padding(
//               padding: const EdgeInsets.only(bottom: 3),
//               child: Text(
//                 r,
//                 style: const TextStyle(fontSize: 11, color: Color(0xFF343D49)),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Editable section (what's included, T&C, etc.)
// // ─────────────────────────────────────────────────────────────
// class _EditableSection extends StatelessWidget {
//   final Color color;
//   final IconData icon;
//   final String title;
//   final TextEditingController controller;
//   final int minLines;

//   const _EditableSection({
//     required this.color,
//     required this.icon,
//     required this.title,
//     required this.controller,
//     this.minLines = 4,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
//       decoration: BoxDecoration(
//         color: const Color(0xFFFAFBFF),
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: const Color(0xFFF1F5FF)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // section header
//           ClipRRect(
//             borderRadius: const BorderRadius.only(
//               topLeft: Radius.circular(8),
//               topRight: Radius.circular(8),
//             ),
//             child: Stack(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 14,
//                     vertical: 10,
//                   ),
//                   decoration: BoxDecoration(
//                     color: color.withOpacity(0.08),
//                     border: Border(
//                       bottom: BorderSide(color: color.withOpacity(0.15)),
//                     ),
//                   ),
//                   child: Row(
//                     children: [
//                       const SizedBox(width: 3),
//                       Icon(icon, color: color, size: 14),
//                       const SizedBox(width: 6),
//                       Text(
//                         title,
//                         style: TextStyle(
//                           fontSize: 11,
//                           fontWeight: FontWeight.w700,
//                           color: color,
//                           letterSpacing: 0.5,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 Positioned(
//                   top: 0,
//                   bottom: 0,
//                   left: 0,
//                   child: Container(width: 3, color: color),
//                 ),
//               ],
//             ),
//           ),
//           // editable text
//           Padding(
//             padding: const EdgeInsets.all(14),
//             child: TextField(
//               controller: controller,
//               minLines: minLines,
//               maxLines: null,
//               style: const TextStyle(
//                 fontSize: 11,
//                 color: Color(0xFF343D49),
//                 height: 1.6,
//               ),
//               decoration: const InputDecoration(
//                 border: InputBorder.none,
//                 isDense: true,
//                 contentPadding: EdgeInsets.zero,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Back to Summary bar
// // ─────────────────────────────────────────────────────────────
// class _BackToSummaryBar extends StatelessWidget {
//   final VoidCallback onTap;
//   const _BackToSummaryBar({required this.onTap});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: Colors.white,
//       padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//       child: Align(
//         alignment: Alignment.centerRight,
//         child: ElevatedButton(
//           onPressed: onTap,
//           style: ElevatedButton.styleFrom(
//             backgroundColor: const Color(0xFF5B89FF),
//             foregroundColor: Colors.white,
//             padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(10),
//             ),
//           ),
//           child: const Text(
//             'Back to Summary',
//             style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
//           ),
//         ),
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Default text constants
// // ─────────────────────────────────────────────────────────────
// const _defaultWhatsIncluded = '''• Modular Furniture (As per Approved Design)
//   Supply and installation of modular furniture strictly as per the final approved designs, layouts, dimensions, and specifications.

// • Materials & Hardware (As Specified in the Quote)
//   Quality raw materials including luxury plywood, laminates/finishes, and premium hardware as mentioned in this quotation by brand, model, thickness, and finish.

// • Factory Finish & Edge-banding (Zero Standard Finish)
//   Professional factory finish with three-step banding as part of our standard manufacturing process for the selected materials and finishes.''';

// const _defaultWhatsNotIncluded =
//     '''• Electrical, Plumbing, Painting & Civil Works (Unless Specifically Quoted)
//   Electrical work, plumbing work, painting, wall celing/flooring, patchwork, plastering, and any other civil modifications are not included unless they are specifically mentioned in this quotation.

// • Appliances, Lights & Loose Accessories
//   Appliances, lights, fixtures, decorative fittings, and loose accessories are not included unless explicitly specified in the quotation.

// • Debris Removal, Permission & Third-Party Charges
//   Debris removal, waste disposal, building permissions, society or association charges, parking or loading fees, lift usage charges, and any third-party coordination or approvals are not included unless clearly mentioned in this quotation.''';

// const _defaultWhatIsFree =
//     '''Complimentary (Applicable for projects above ₹5,00,000)
//   • Technical follow-up for space-planning/zoning only
//   • Includes soft ceiling (false ceiling, patchwork, painting)
//   • Includes all electrical outlets and accessories
//   • Subject to Complimentary Terms mentioned in Disclaimer''';

// const _defaultTerms = '''VERTICAL LIVING – PAYMENT TERMS
// ─────────────────────────────
// MILESTONE (AMOUNT / WORK INCLUDED)
// ● Booking Advance: INR 25,000 (Post site visit, discussion proposal)
// ● Design Approval: INR 25,000 (15-20 design, site measurements, BOQ)
// ● Procurement: 40% of total (material purchase, fabrication initiation)
// ● Execution: 40% of total (installation, finishing, electrical/plumbing)
// ● Handover: 10% of total (deep clean, cleaning, final handover)

// PAYMENT TERMS AND CONDITIONS
// ─────────────────────────────
// • Delayed Payments: Interest of 2% per month applies after 5 working days.
// • GST: As applicable by law.
// • Optimum Clause: Material cost may vary significantly upon actual requirement.''';

// const _defaultDisclaimer = '''DISCLAIMER: PRELIMINARY ESTIMATE & CHANGE CONTROL
// ─────────────────────────────
// 1. PURPOSE OF PRELIMINARY QUOTE: Any quote, estimate or soft-launch pricing is shared solely to help the Client assess feasibility. Final project cost may vary significantly upon actual requirement and design are defined.

// 2. INDICATIVE NATURE OF QUOTES: Items shown without complete regular stamps, site measurements, material preferences are only indicative and not binding. Final pricing is issued only after design finalization and material selection.

// 3. DESIGN/STRUCTURAL: All dimensions, finishes, and specifications are based on details approved at the time of quotation. Changes requested after approval will be treated as variations with additional costs.''';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:vertical_living/services/quote/presalesquote.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/quote_stepper_header.dart';
import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/quotepdfbuilder.dart';

class QuotePreviewScreen extends StatefulWidget {
  final Map<String, dynamic> quote;
  final String organizationId;
  final Map<String, dynamic> processedConfig;

  const QuotePreviewScreen({
    super.key,
    required this.quote,
    required this.organizationId,
    required this.processedConfig,
  });

  @override
  State<QuotePreviewScreen> createState() => _QuotePreviewScreenState();
}

class _QuotePreviewScreenState extends State<QuotePreviewScreen> {
  bool _generatingPdf = false;

  Future<void> _printPDF() async {
    setState(() => _generatingPdf = true);
    try {
      final q = widget.quote;
      final doc = await QuotePdfBuilder.build(
        quote: q,
        organizationName: q['organizationName']?.toString() ?? '',
        organizationAddress: q['organizationAddress']?.toString() ?? '',
        organizationPhone: q['organizationPhoneNo']?.toString() ?? '',
        whatsIncluded: q['whatsIncluded'] ?? _defaultWhatsIncluded,
        whatsNotIncluded: q['whatsNotIncluded'] ?? _defaultWhatsNotIncluded,
        whatIsFree: q['whatIsFree'] ?? _defaultWhatIsFree,
        terms: q['TermsAndConditions'] ?? _defaultTerms,
        disclaimer: q['disclaimer'] ?? _defaultDisclaimer,
      );

      final bytes = await doc.save();
      final quoteNo = q['quoteNo']?.toString() ?? 'quote';
      final fileName = 'VerticalLiving_$quoteNo.pdf';

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: Text(fileName)),
            body: PdfPreview(
              build: (format) => bytes,
              canChangePageFormat: false,
              canChangeOrientation: false,
              canDebug: false,
              useActions: false,
              pdfFileName: fileName,
            ),
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to generate PDF: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _generatingPdf = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.quote;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Column(
        children: [
          QuoteStepperHeader(
            quote: q,
            currentStep: 5,
            onBack: () => Navigator.pop(context),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 794), // A4 width
                  child: _A4Document(quote: q),
                ),
              ),
            ),
          ),
          _BottomBar(
            generatingPdf: _generatingPdf,
            onBack: () => Navigator.pop(context),
            onDownload: _printPDF,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  A4 Document shell — white shadow-lifted card that looks like a printed page
// ─────────────────────────────────────────────────────────────────────────────
class _A4Document extends StatelessWidget {
  final Map<String, dynamic> quote;

  const _A4Document({required this.quote});

  @override
  Widget build(BuildContext context) {
    final client = (quote['clientData'] is Map)
        ? Map<String, dynamic>.from(quote['clientData'])
        : <String, dynamic>{};
    final project = quote['projectDetails'];
    final quoteNo = quote['quoteNo']?.toString() ?? '—';
    final orgName = quote['organizationName']?.toString() ?? '';
    final orgAddress = quote['organizationAddress']?.toString() ?? '';
    final orgPhone = quote['organizationPhoneNo']?.toString() ?? '';
    final whatsIncluded = quote['whatsIncluded'] ?? _defaultWhatsIncluded;
    final whatsNotIncluded =
        quote['whatsNotIncluded'] ?? _defaultWhatsNotIncluded;
    final whatIsFree = quote['whatIsFree'] ?? _defaultWhatIsFree;
    final terms = quote['TermsAndConditions'] ?? _defaultTerms;
    final disclaimer = quote['disclaimer'] ?? _defaultDisclaimer;

    final projectName = (project is Map)
        ? (project['projectName']?.toString() ?? '—')
        : (quote['mainQuoteName']?.toString() ?? '—');
    final siteLocation = (project is Map)
        ? (project['siteLocation']?.toString() ?? 'Not entered')
        : 'Not entered';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 32,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Accent top bar ──────────────────────────────────────────────
          Container(
            height: 5,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.accentBlue, Color(0xFF8AADFF)],
              ),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(2),
                topRight: Radius.circular(2),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── 1. Company header ─────────────────────────────────────
                _DocCompanyHeader(quoteNo: quoteNo),
                const _DocDivider(),

                // ── 2. Org info (registered entity / contact) ─────────────
                _DocOrgInfoRow(
                  orgName: orgName,
                  address: orgAddress,
                  phone: orgPhone,
                ),
                const SizedBox(height: 28),

                // ── 3. Client & site info ─────────────────────────────────
                _DocClientSiteRow(
                  client: client,
                  projectName: projectName,
                  siteLocation: siteLocation,
                  quoteNo: quoteNo,
                ),
                const _DocDivider(),

                // ── 4. What is included ───────────────────────────────────
                _DocTextSection(
                  label: 'WHAT IS INCLUDED',
                  accentColor: const Color(0xFF22C55E),
                  bgColor: const Color(0xFFF0FDF4),
                  text: whatsIncluded,
                ),
                const SizedBox(height: 16),

                // ── 5. What is excluded ───────────────────────────────────
                _DocTextSection(
                  label: 'WHAT IS EXCLUDED',
                  accentColor: const Color(0xFFEF4444),
                  bgColor: const Color(0xFFFFF5F5),
                  text: whatsNotIncluded,
                ),
                const SizedBox(height: 16),

                // ── 6. What is free ───────────────────────────────────────
                _DocTextSection(
                  label: 'WHAT IS FREE',
                  accentColor: AppColors.accentBlue,
                  bgColor: const Color(0xFFEEF3FF),
                  text: whatIsFree,
                ),
                const _DocDivider(),

                // ── 7. Terms & conditions ─────────────────────────────────
                _DocTextSection(
                  label: 'TERMS & CONDITIONS',
                  accentColor: const Color(0xFFF97316),
                  bgColor: const Color(0xFFFFF8F0),
                  text: terms,
                ),
                const SizedBox(height: 16),

                // ── 8. Disclaimer ─────────────────────────────────────────
                _DocTextSection(
                  label: 'PROJECT DISCLAIMER',
                  accentColor: const Color(0xFF64748B),
                  bgColor: const Color(0xFFF8FAFC),
                  text: disclaimer,
                ),
                const _DocDivider(),

                // ── 9. Execution scope & product cards ────────────────────
                const Text(
                  'Execution Scope & Product Estimates',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 4),
                Container(height: 2, color: AppColors.accentBlue),
                const SizedBox(height: 20),
                _DocProductCards(quote: quote),
              ],
            ),
          ),

          // ── Footer ─────────────────────────────────────────────────────
          _DocFooter(quoteNo: quoteNo),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Divider
// ─────────────────────────────────────────────────────────────────────────────
class _DocDivider extends StatelessWidget {
  const _DocDivider();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 24),
    child: Divider(height: 1, color: Color(0xFFE8ECF4)),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
//  1. Company header
// ─────────────────────────────────────────────────────────────────────────────
class _DocCompanyHeader extends StatelessWidget {
  final String quoteNo;
  const _DocCompanyHeader({required this.quoteNo});

  String _today() {
    final d = DateTime.now();
    const months = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${d.day} ${months[d.month]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Logo mark
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: AppColors.accentBlue,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: const Text(
            'VL',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'VERTICAL LIVING',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: AppColors.accentBlue,
                  letterSpacing: 0.5,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 3),
              const Text(
                'PRIDE OF INTERIOR DESIGN & MODULAR EXECUTION',
                style: TextStyle(
                  fontSize: 8.5,
                  color: Color(0xFF94A3B8),
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        // Quote meta
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _MetaChip(label: 'QUOTE REF', value: quoteNo),
            const SizedBox(height: 4),
            _MetaChip(label: 'REVISION', value: '01'),
            const SizedBox(height: 4),
            _MetaChip(label: 'DATE', value: _today()),
          ],
        ),
      ],
    );
  }
}

class _MetaChip extends StatelessWidget {
  final String label;
  final String value;
  const _MetaChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label  ',
          style: const TextStyle(
            fontSize: 8.5,
            color: Color(0xFF94A3B8),
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 8.5,
            color: Color(0xFF1E293B),
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  2. Org info row
// ─────────────────────────────────────────────────────────────────────────────
class _DocOrgInfoRow extends StatelessWidget {
  final String orgName;
  final String address;
  final String phone;

  const _DocOrgInfoRow({
    required this.orgName,
    required this.address,
    required this.phone,
  });

  @override
  Widget build(BuildContext context) {
    final entityBox = _DocInfoBox(
      icon: Icons.badge_outlined,
      iconColor: AppColors.accentBlue,
      title: 'REGISTERED ENTITY',
      child: Text(
        [
          if (orgName.isNotEmpty) orgName,
          if (address.isNotEmpty) address,
        ].join('\n'),
        softWrap: true,
        style: const TextStyle(
          fontSize: 11,
          color: Color(0xFF334155),
          height: 1.6,
        ),
      ),
    );

    final contactBox = _DocInfoBox(
      icon: Icons.phone_outlined,
      iconColor: const Color(0xFFF97316),
      title: 'CONTACT DETAILS',
      child: Text(
        phone.isEmpty ? 'Not entered yet' : phone,
        softWrap: true,
        style: const TextStyle(
          fontSize: 11,
          color: Color(0xFF334155),
          height: 1.6,
        ),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 400) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [entityBox, const SizedBox(height: 12), contactBox],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: entityBox),
            const SizedBox(width: 14),
            Expanded(child: contactBox),
          ],
        );
      },
    );
  }
}

class _DocInfoBox extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final Widget child;

  const _DocInfoBox({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFBFF),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 12, color: iconColor),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  color: iconColor,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  3. Client & site info
// ─────────────────────────────────────────────────────────────────────────────
class _DocClientSiteRow extends StatelessWidget {
  final Map<String, dynamic> client;
  final String projectName;
  final String siteLocation;
  final String quoteNo;

  const _DocClientSiteRow({
    required this.client,
    required this.projectName,
    required this.siteLocation,
    required this.quoteNo,
  });

  @override
  Widget build(BuildContext context) {
    final clientCard = _DocLabeledCard(
      title: 'CLIENT INFO',
      accentColor: AppColors.accentBlue,
      rows: [
        _DocRow(
          label: 'Client Name',
          value: client['clientName']?.toString() ?? '—',
        ),
        _DocRow(
          label: 'WhatsApp',
          value: client['phoneNumber']?.toString() ?? 'Not entered',
        ),
        _DocRow(
          label: 'Email',
          value: client['email']?.toString() ?? 'Not entered',
        ),
      ],
    );

    final siteCard = _DocLabeledCard(
      title: 'SITE CONTACT',
      accentColor: const Color(0xFFF97316),
      rows: [
        _DocRow(label: 'Project', value: projectName),
        _DocRow(label: 'Site Location', value: siteLocation),
        _DocRow(label: 'Quote Ref', value: quoteNo),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 400) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [clientCard, const SizedBox(height: 14), siteCard],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: clientCard),
            const SizedBox(width: 14),
            Expanded(child: siteCard),
          ],
        );
      },
    );
  }
}

class _DocLabeledCard extends StatelessWidget {
  final String title;
  final Color accentColor;
  final List<_DocRow> rows;

  const _DocLabeledCard({
    required this.title,
    required this.accentColor,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            color: accentColor.withOpacity(0.07),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                color: accentColor,
                letterSpacing: 0.8,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: rows
                  .map(
                    (r) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${r.label}',
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: Color(0xFF94A3B8),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Text(
                            ':  ',
                            style: TextStyle(
                              fontSize: 10.5,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              r.value,
                              softWrap: true,
                              style: const TextStyle(
                                fontSize: 10.5,
                                color: Color(0xFF1E293B),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _DocRow {
  final String label;
  final String value;
  const _DocRow({required this.label, required this.value});
}

// ─────────────────────────────────────────────────────────────────────────────
//  4-8. Read-only text sections (included / excluded / free / T&C / disclaimer)
// ─────────────────────────────────────────────────────────────────────────────
class _DocTextSection extends StatelessWidget {
  final String label;
  final Color accentColor;
  final Color bgColor;
  final String text;

  const _DocTextSection({
    required this.label,
    required this.accentColor,
    required this.bgColor,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: accentColor.withOpacity(0.18)),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Left accent strip
            Container(width: 4, color: accentColor),
            Expanded(
              child: Container(
                color: bgColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: accentColor,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    Container(height: 1, color: accentColor.withOpacity(0.12)),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Text(
                        text.isEmpty ? '—' : text,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF334155),
                          height: 1.7,
                        ),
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
}

// ─────────────────────────────────────────────────────────────────────────────
//  9. Product cards
// ─────────────────────────────────────────────────────────────────────────────
class _DocProductCards extends StatelessWidget {
  final Map<String, dynamic> quote;
  const _DocProductCards({required this.quote});

  List<_ProductData> _extract() {
    final config = quote['config'];
    if (config is! Map) return [];

    final cards = <_ProductData>[];
    int counter = 1;

    config.forEach((roomId, roomInsts) {
      if (roomInsts is! Map) return;
      roomInsts.forEach((rIdx, products) {
        if (products is! Map) return;
        products.forEach((prodId, instances) {
          if (instances is! Map) return;
          instances.forEach((pIdx, details) {
            if (details is! Map) return;

            final h = (details['h'] ?? 0) as num;
            final w = (details['w'] ?? 0) as num;
            final d = (details['d'] ?? 0) as num;
            final plywoodCost = (details['plywoodCost'] ?? 0) as num;
            final plywoodName = details['plywoodName']?.toString() ?? '';
            final productName =
                details['name']?.toString() ?? prodId.toString();
            final coreCost = h * w * plywoodCost;

            cards.add(
              _ProductData(
                index: counter,
                name: productName,
                h: h,
                w: w,
                d: d,
                plywoodBrand: plywoodName,
                coreMaterialCost: coreCost,
              ),
            );
            counter++;
          });
        });
      });
    });

    return cards;
  }

  @override
  Widget build(BuildContext context) {
    final cards = _extract();
    if (cards.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: const Text(
          'No product data available.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
        ),
      );
    }

    return Column(
      children: cards
          .map(
            (c) => Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: _DocProductCard(data: c),
            ),
          )
          .toList(),
    );
  }
}

class _ProductData {
  final int index;
  final String name;
  final num h, w, d;
  final String plywoodBrand;
  final num coreMaterialCost;

  const _ProductData({
    required this.index,
    required this.name,
    required this.h,
    required this.w,
    required this.d,
    required this.plywoodBrand,
    required this.coreMaterialCost,
  });
}

class _DocProductCard extends StatelessWidget {
  final _ProductData data;
  const _DocProductCard({required this.data});

  String _money(num v) {
    final s = v.round().toString();
    final buf = StringBuffer();
    final rev = s.split('').reversed.toList();
    for (int i = 0; i < rev.length; i++) {
      if (i == 3 || (i > 3 && (i - 3) % 2 == 0)) buf.write(',');
      buf.write(rev[i]);
    }
    return '₹${buf.toString().split('').reversed.join()}';
  }

  String get _scopeText {
    final label = data.name.trim().isEmpty
        ? 'modular unit'
        : data.name.trim().toLowerCase();
    final brand = data.plywoodBrand.trim().isEmpty
        ? 'the specified material'
        : data.plywoodBrand.trim();
    return 'The fabrication of the $label systems is precisely engineered utilizing $brand.';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        color: Colors.white,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Card header ─────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: const BoxDecoration(
              color: Color(0xFFF5F8FF),
              border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
            ),
            child: Row(
              children: [
                // Index badge
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppColors.accentBlue,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${data.index}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    data.name.isEmpty ? 'Unnamed Unit' : data.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFFDF4),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFBBF7D0)),
                  ),
                  child: Text(
                    _money(data.coreMaterialCost),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF16A34A),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Card body ───────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Technical dimensions
                _SectionLabel(text: 'TECHNICAL DIMENSIONS'),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _DimCell(
                      label: 'LENGTH',
                      value: data.h,
                      color: AppColors.accentBlue,
                    ),
                    _DimDivider(),
                    _DimCell(
                      label: 'HEIGHT',
                      value: data.w,
                      color: const Color(0xFFF97316),
                    ),
                    _DimDivider(),
                    _DimCell(
                      label: 'DEPTH',
                      value: data.d,
                      color: const Color(0xFF22C55E),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Execution scope
                _SectionLabel(text: 'EXECUTION SCOPE OF WORK'),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F8FF),
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(color: const Color(0xFFDBE5FF)),
                  ),
                  child: Text(
                    _scopeText,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.accentBlue,
                      height: 1.6,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Material & brand specifications
                _SectionLabel(text: 'MATERIAL & BRAND SPECIFICATIONS'),
                const SizedBox(height: 8),
                _MaterialTable(brandName: data.plywoodBrand),
                const SizedBox(height: 20),

                // Cost break-up
                _SectionLabel(text: 'COST BREAK-UP'),
                const SizedBox(height: 8),
                _CostTable(coreMaterialCost: data.coreMaterialCost),
                const SizedBox(height: 16),

                // Grand total
                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFFDF4),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFBBF7D0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          'GRAND TOTAL',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF64748B),
                            letterSpacing: 0.6,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _money(data.coreMaterialCost),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF16A34A),
                          ),
                        ),
                      ],
                    ),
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

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel({required this.text});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 3,
        height: 12,
        decoration: BoxDecoration(
          color: AppColors.accentBlue,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
      const SizedBox(width: 7),
      Text(
        text,
        style: const TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w800,
          color: Color(0xFF64748B),
          letterSpacing: 0.8,
        ),
      ),
    ],
  );
}

class _DimCell extends StatelessWidget {
  final String label;
  final num value;
  final Color color;
  const _DimCell({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 8,
            color: Color(0xFF94A3B8),
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.07),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$value',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
              const SizedBox(width: 3),
              const Text(
                'ft',
                style: TextStyle(
                  fontSize: 9,
                  color: Color(0xFF94A3B8),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _DimDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: 8),
    child: Text(
      '×',
      style: TextStyle(
        fontSize: 14,
        color: Color(0xFFCBD5E1),
        fontWeight: FontWeight.w500,
      ),
    ),
  );
}

class _MaterialTable extends StatelessWidget {
  final String brandName;
  const _MaterialTable({required this.brandName});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Header
          Container(
            color: const Color(0xFFF8FAFC),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: const Row(
              children: [
                Expanded(flex: 3, child: _TableHeader(text: 'Category')),
                Expanded(flex: 4, child: _TableHeader(text: 'Brand')),
                Expanded(flex: 5, child: _TableHeader(text: 'Description')),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          if (brandName.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  const Expanded(
                    flex: 3,
                    child: Text(
                      'Plywood',
                      style: TextStyle(fontSize: 11, color: Color(0xFF334155)),
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEF3FF),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        brandName.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: AppColors.accentBlue,
                        ),
                      ),
                    ),
                  ),
                  const Expanded(flex: 5, child: SizedBox()),
                ],
              ),
            )
          else
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Text(
                'No material specified',
                style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
              ),
            ),
        ],
      ),
    );
  }
}

class _TableHeader extends StatelessWidget {
  final String text;
  const _TableHeader({required this.text});

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontSize: 10,
      fontWeight: FontWeight.w700,
      color: Color(0xFF475569),
    ),
  );
}

class _CostTable extends StatelessWidget {
  final num coreMaterialCost;
  const _CostTable({required this.coreMaterialCost});

  String _money(num v) {
    final s = v.round().toString();
    final buf = StringBuffer();
    final rev = s.split('').reversed.toList();
    for (int i = 0; i < rev.length; i++) {
      if (i == 3 || (i > 3 && (i - 3) % 2 == 0)) buf.write(',');
      buf.write(rev[i]);
    }
    return '₹${buf.toString().split('').reversed.join()}';
  }

  @override
  Widget build(BuildContext context) {
    final rows = [
      _CostRow('Core Materials (Plywood & Laminates)', coreMaterialCost, true),
      const _CostRow('Fittings & Accessories', 0, false),
      const _CostRow('Adhesives & Glues', 0, false),
      const _CostRow('Non-Branded Materials', 0, false),
    ];

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Header
          Container(
            color: const Color(0xFFEEF3FF),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: const Row(
              children: [
                Expanded(child: _TableHeader(text: 'Description')),
                _TableHeader(text: 'Amount (₹)'),
              ],
            ),
          ),
          ...rows.asMap().entries.map((e) {
            final i = e.key;
            final r = e.value;
            return Container(
              decoration: BoxDecoration(
                color: i.isOdd ? const Color(0xFFFAFBFF) : Colors.white,
                border: const Border(top: BorderSide(color: Color(0xFFF1F5FF))),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      r.label,
                      style: TextStyle(
                        fontSize: 11,
                        color: r.isHighlighted
                            ? const Color(0xFF0F172A)
                            : const Color(0xFF64748B),
                        fontWeight: r.isHighlighted
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                  Text(
                    _money(r.amount),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: r.isHighlighted
                          ? FontWeight.w800
                          : FontWeight.w500,
                      color: r.isHighlighted
                          ? const Color(0xFF0F172A)
                          : const Color(0xFF94A3B8),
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

class _CostRow {
  final String label;
  final num amount;
  final bool isHighlighted;
  const _CostRow(this.label, this.amount, this.isHighlighted);
}

// ─────────────────────────────────────────────────────────────────────────────
//  Document footer
// ─────────────────────────────────────────────────────────────────────────────
class _DocFooter extends StatelessWidget {
  final String quoteNo;
  const _DocFooter({required this.quoteNo});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
      decoration: const BoxDecoration(
        color: Color(0xFFF5F8FF),
        border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: Row(
        children: [
          const Text(
            '© Vertical Living · Official Quotation',
            style: TextStyle(
              fontSize: 9,
              color: Color(0xFF94A3B8),
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Text(
            'Ref: $quoteNo',
            style: const TextStyle(
              fontSize: 9,
              color: Color(0xFF94A3B8),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Bottom action bar
// ─────────────────────────────────────────────────────────────────────────────
class _BottomBar extends StatelessWidget {
  final bool generatingPdf;
  final VoidCallback onBack;
  final VoidCallback onDownload;

  const _BottomBar({
    required this.generatingPdf,
    required this.onBack,
    required this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      child: Row(
        children: [
          OutlinedButton.icon(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back, size: 16),
            label: const Text('Back to Summary'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.accentBlue,
              side: const BorderSide(color: AppColors.accentBlue),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              textStyle: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
          const Spacer(),
          ElevatedButton.icon(
            onPressed: generatingPdf ? null : onDownload,
            icon: generatingPdf
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.picture_as_pdf_outlined, size: 16),
            label: Text(generatingPdf ? 'Generating…' : 'Download PDF'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              textStyle: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Default text constants
// ─────────────────────────────────────────────────────────────────────────────
const _defaultWhatsIncluded = '''• Modular Furniture (As per Approved Design)
  Supply and installation of modular furniture strictly as per the final approved designs, layouts, dimensions, and specifications.

• Materials & Hardware (As Specified in the Quote)
  Quality raw materials including luxury plywood, laminates/finishes, and premium hardware as mentioned in this quotation by brand, model, thickness, and finish.

• Factory Finish & Edge-banding (Zero Standard Finish)
  Professional factory finish with three-step banding as part of our standard manufacturing process for the selected materials and finishes.''';

const _defaultWhatsNotIncluded =
    '''• Electrical, Plumbing, Painting & Civil Works (Unless Specifically Quoted)
  Electrical work, plumbing work, painting, wall celing/flooring, patchwork, plastering, and any other civil modifications are not included unless they are specifically mentioned in this quotation.

• Appliances, Lights & Loose Accessories
  Appliances, lights, fixtures, decorative fittings, and loose accessories are not included unless explicitly specified in the quotation.

• Debris Removal, Permission & Third-Party Charges
  Debris removal, waste disposal, building permissions, society or association charges, parking or loading fees, lift usage charges, and any third-party coordination or approvals are not included unless clearly mentioned in this quotation.''';

const _defaultWhatIsFree =
    '''Complimentary (Applicable for projects above ₹5,00,000)
  • Technical follow-up for space-planning/zoning only
  • Includes soft ceiling (false ceiling, patchwork, painting)
  • Includes all electrical outlets and accessories
  • Subject to Complimentary Terms mentioned in Disclaimer''';

const _defaultTerms = '''VERTICAL LIVING – PAYMENT TERMS
─────────────────────────────
MILESTONE (AMOUNT / WORK INCLUDED)
● Booking Advance: INR 25,000 (Post site visit, discussion proposal)
● Design Approval: INR 25,000 (15-20 design, site measurements, BOQ)
● Procurement: 40% of total (material purchase, fabrication initiation)
● Execution: 40% of total (installation, finishing, electrical/plumbing)
● Handover: 10% of total (deep clean, cleaning, final handover)

PAYMENT TERMS AND CONDITIONS
─────────────────────────────
• Delayed Payments: Interest of 2% per month applies after 5 working days.
• GST: As applicable by law.
• Optimum Clause: Material cost may vary significantly upon actual requirement.''';

const _defaultDisclaimer = '''DISCLAIMER: PRELIMINARY ESTIMATE & CHANGE CONTROL
─────────────────────────────
1. PURPOSE OF PRELIMINARY QUOTE: Any quote, estimate or soft-launch pricing is shared solely to help the Client assess feasibility. Final project cost may vary significantly upon actual requirement and design are defined.

2. INDICATIVE NATURE OF QUOTES: Items shown without complete regular stamps, site measurements, material preferences are only indicative and not binding. Final pricing is issued only after design finalization and material selection.

3. DESIGN/STRUCTURAL: All dimensions, finishes, and specifications are based on details approved at the time of quotation. Changes requested after approval will be treated as variations with additional costs.''';
