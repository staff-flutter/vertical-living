// // // import 'package:flutter/material.dart';
// // // import 'package:flutter/services.dart';
// // // import 'package:vertical_living/services/quote/presalesquote.dart';
// // // import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/quote_stepper_header.dart';
// // // import 'quote_step2_screen.dart';

// // // class QuoteStep1Screen extends StatefulWidget {
// // //   final Map<String, dynamic> quote;
// // //   final String organizationId;

// // //   const QuoteStep1Screen({
// // //     super.key,
// // //     required this.quote,
// // //     required this.organizationId,
// // //   });

// // //   @override
// // //   State<QuoteStep1Screen> createState() => _QuoteStep1ScreenState();
// // // }

// // // class _QuoteStep1ScreenState extends State<QuoteStep1Screen> {
// // //   // ── controllers ────────────────────────────────────────────
// // //   final _areaCtrl = TextEditingController();
// // //   final _clientNameCtrl = TextEditingController();
// // //   final _phoneCtrl = TextEditingController();
// // //   final _emailCtrl = TextEditingController();
// // //   final _projectNameCtrl = TextEditingController();
// // //   final _siteLocationCtrl = TextEditingController();

// // //   String _selectedBhk = '';
// // //   String _selectedPurpose = '';
// // //   bool _saving = false;

// // //   static const _bhkOptions = ['1 BHK', '2 BHK', '3 BHK', '4 BHK', 'Villa'];
// // //   static const _purposeOptions = ['Move In', 'Rent Out', 'Renovate'];

// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     _prefill();
// // //   }

// // //   void _prefill() {
// // //     final q = widget.quote;
// // //     _areaCtrl.text = (q['carpetArea'] ?? '').toString();
// // //     _selectedBhk = q['bhk'] ?? '';
// // //     _selectedPurpose = q['purpose'] ?? '';

// // //     final client = q['clientData'] ?? {};
// // //     _clientNameCtrl.text = client['clientName'] ?? q['mainQuoteName'] ?? '';
// // //     _phoneCtrl.text = client['phoneNumber'] ?? '';
// // //     _emailCtrl.text = client['email'] ?? '';

// // //     final project = q['projectDetails'];
// // //     _projectNameCtrl.text = (project is Map)
// // //         ? (project['projectName'] ?? '')
// // //         : (q['mainQuoteName'] ?? '');
// // //     _siteLocationCtrl.text = (project is Map)
// // //         ? (project['siteLocation'] ?? '')
// // //         : '';
// // //   }

// // //   @override
// // //   void dispose() {
// // //     _areaCtrl.dispose();
// // //     _clientNameCtrl.dispose();
// // //     _phoneCtrl.dispose();
// // //     _emailCtrl.dispose();
// // //     _projectNameCtrl.dispose();
// // //     _siteLocationCtrl.dispose();
// // //     super.dispose();
// // //   }

// // //   // ── save & proceed ─────────────────────────────────────────
// // //   Future<void> _next() async {
// // //     if (_selectedBhk.isEmpty) {
// // //       _snack('Please select a BHK type');
// // //       return;
// // //     }
// // //     setState(() => _saving = true);
// // //     try {
// // //       final updated = await PreSalesQuoteAPIs.updateQuote(
// // //         quoteId: widget.quote['_id'].toString(),
// // //         organizationId: widget.organizationId,
// // //         carpetArea: num.tryParse(_areaCtrl.text) ?? 0,
// // //         bhk: _selectedBhk,
// // //         purpose: _selectedPurpose,
// // //         clientData: {
// // //           'clientName': _clientNameCtrl.text.trim(),
// // //           'phoneNumber': _phoneCtrl.text.trim(),
// // //           'email': _emailCtrl.text.trim(),
// // //         },
// // //         projectDetails: {
// // //           'projectName': _projectNameCtrl.text.trim(),
// // //           'siteLocation': _siteLocationCtrl.text.trim(),
// // //         }.toString(),
// // //       );

// // //       if (!mounted) return;
// // //       Navigator.push(
// // //         context,
// // //         MaterialPageRoute(
// // //           builder: (_) => QuoteStep2Screen(
// // //             quote: {...widget.quote, ...updated},
// // //             organizationId: widget.organizationId,
// // //           ),
// // //         ),
// // //       );
// // //     } catch (e) {
// // //       _snack('Failed to save: $e', isError: true);
// // //     } finally {
// // //       setState(() => _saving = false);
// // //     }
// // //   }

// // //   void _snack(String msg, {bool isError = false}) {
// // //     ScaffoldMessenger.of(context).showSnackBar(
// // //       SnackBar(
// // //         content: Text(msg),
// // //         backgroundColor: isError ? Colors.red[700] : const Color(0xFF5B89FF),
// // //         behavior: SnackBarBehavior.floating,
// // //       ),
// // //     );
// // //   }

// // //   // ── build ──────────────────────────────────────────────────
// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return Scaffold(
// // //       backgroundColor: const Color(0xFFF8FAFC),
// // //       body: Column(
// // //         children: [
// // //           QuoteStepperHeader(
// // //             quote: widget.quote,
// // //             currentStep: 1,
// // //             onBack: () => Navigator.pop(context),
// // //             onRename: _showRenameDialog,
// // //           ),
// // //           Expanded(
// // //             child: SingleChildScrollView(
// // //               padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
// // //               child: Center(
// // //                 child: ConstrainedBox(
// // //                   constraints: const BoxConstraints(maxWidth: 560),
// // //                   child: Container(
// // //                     padding: const EdgeInsets.all(28),
// // //                     decoration: BoxDecoration(
// // //                       color: Colors.white,
// // //                       borderRadius: BorderRadius.circular(16),
// // //                       boxShadow: [
// // //                         BoxShadow(
// // //                           color: Colors.black.withOpacity(0.05),
// // //                           blurRadius: 16,
// // //                           offset: const Offset(0, 4),
// // //                         ),
// // //                       ],
// // //                     ),
// // //                     child: Column(
// // //                       crossAxisAlignment: CrossAxisAlignment.start,
// // //                       children: [
// // //                         // ── area ──────────────────────────────
// // //                         _FieldLabel('TOTAL AREA (SQFT)'),
// // //                         const SizedBox(height: 8),
// // //                         TextField(
// // //                           controller: _areaCtrl,
// // //                           keyboardType: TextInputType.number,
// // //                           inputFormatters: [
// // //                             FilteringTextInputFormatter.digitsOnly,
// // //                           ],
// // //                           style: const TextStyle(
// // //                             fontSize: 22,
// // //                             fontWeight: FontWeight.w600,
// // //                           ),
// // //                           decoration: _inputDeco(hint: ''),
// // //                         ),
// // //                         const SizedBox(height: 24),

// // //                         // ── BHK ───────────────────────────────
// // //                         _FieldLabel('BHK'),
// // //                         const SizedBox(height: 10),
// // //                         Wrap(
// // //                           spacing: 10,
// // //                           runSpacing: 10,
// // //                           children: _bhkOptions
// // //                               .map(
// // //                                 (b) => _SelectChip(
// // //                                   label: b,
// // //                                   selected: _selectedBhk == b,
// // //                                   onTap: () => setState(() => _selectedBhk = b),
// // //                                 ),
// // //                               )
// // //                               .toList(),
// // //                         ),
// // //                         const SizedBox(height: 24),

// // //                         // ── purpose ───────────────────────────
// // //                         _FieldLabel('PROJECT INTENT'),
// // //                         const SizedBox(height: 10),
// // //                         Wrap(
// // //                           spacing: 10,
// // //                           children: _purposeOptions
// // //                               .map(
// // //                                 (p) => _SelectChip(
// // //                                   label: p,
// // //                                   selected: _selectedPurpose == p,
// // //                                   onTap: () =>
// // //                                       setState(() => _selectedPurpose = p),
// // //                                 ),
// // //                               )
// // //                               .toList(),
// // //                         ),
// // //                         const SizedBox(height: 32),

// // //                         // ── client + project info ─────────────
// // //                         Row(
// // //                           crossAxisAlignment: CrossAxisAlignment.start,
// // //                           children: [
// // //                             // client info
// // //                             Expanded(
// // //                               child: Column(
// // //                                 crossAxisAlignment: CrossAxisAlignment.start,
// // //                                 children: [
// // //                                   Text(
// // //                                     'CLIENT INFORMATION',
// // //                                     style: TextStyle(
// // //                                       fontSize: 12,
// // //                                       fontWeight: FontWeight.w700,
// // //                                       color: const Color(0xFF5B89FF),
// // //                                       letterSpacing: 0.5,
// // //                                     ),
// // //                                   ),
// // //                                   const SizedBox(height: 12),
// // //                                   _FieldLabel('CLIENT NAME'),
// // //                                   const SizedBox(height: 6),
// // //                                   TextField(
// // //                                     controller: _clientNameCtrl,
// // //                                     decoration: _inputDeco(hint: 'Client Name'),
// // //                                   ),
// // //                                   const SizedBox(height: 12),
// // //                                   _FieldLabel('PHONE NUMBER'),
// // //                                   const SizedBox(height: 6),
// // //                                   TextField(
// // //                                     controller: _phoneCtrl,
// // //                                     keyboardType: TextInputType.phone,
// // //                                     decoration: _inputDeco(
// // //                                       hint: 'Phone Number',
// // //                                     ),
// // //                                   ),
// // //                                   const SizedBox(height: 12),
// // //                                   _FieldLabel('EMAIL ADDRESS'),
// // //                                   const SizedBox(height: 6),
// // //                                   TextField(
// // //                                     controller: _emailCtrl,
// // //                                     keyboardType: TextInputType.emailAddress,
// // //                                     decoration: _inputDeco(
// // //                                       hint: 'Client Email',
// // //                                     ),
// // //                                   ),
// // //                                 ],
// // //                               ),
// // //                             ),
// // //                             const SizedBox(width: 24),
// // //                             // project context
// // //                             Expanded(
// // //                               child: Column(
// // //                                 crossAxisAlignment: CrossAxisAlignment.start,
// // //                                 children: [
// // //                                   Text(
// // //                                     'PROJECT CONTEXT',
// // //                                     style: TextStyle(
// // //                                       fontSize: 12,
// // //                                       fontWeight: FontWeight.w700,
// // //                                       color: const Color(0xFF7C3AED),
// // //                                       letterSpacing: 0.5,
// // //                                     ),
// // //                                   ),
// // //                                   const SizedBox(height: 12),
// // //                                   _FieldLabel('PROJECT/SITE NAME'),
// // //                                   const SizedBox(height: 6),
// // //                                   TextField(
// // //                                     controller: _projectNameCtrl,
// // //                                     decoration: _inputDeco(
// // //                                       hint: 'Project Name',
// // //                                     ),
// // //                                   ),
// // //                                   const SizedBox(height: 12),
// // //                                   _FieldLabel('SITE LOCATION'),
// // //                                   const SizedBox(height: 6),
// // //                                   TextField(
// // //                                     controller: _siteLocationCtrl,
// // //                                     decoration: _inputDeco(hint: ''),
// // //                                   ),
// // //                                   const SizedBox(height: 12),
// // //                                   _FieldLabel('QUOTE REFERENCE'),
// // //                                   const SizedBox(height: 6),
// // //                                   Container(
// // //                                     padding: const EdgeInsets.symmetric(
// // //                                       horizontal: 14,
// // //                                       vertical: 14,
// // //                                     ),
// // //                                     decoration: BoxDecoration(
// // //                                       color: const Color(0xFFF8FAFF),
// // //                                       borderRadius: BorderRadius.circular(8),
// // //                                       border: Border.all(
// // //                                         color: const Color(0xFFE2E8F0),
// // //                                       ),
// // //                                     ),
// // //                                     child: Text(
// // //                                       widget.quote['quoteNo'] ?? '—',
// // //                                       style: const TextStyle(
// // //                                         fontSize: 14,
// // //                                         color: Color(0xFF343D49),
// // //                                       ),
// // //                                     ),
// // //                                   ),
// // //                                 ],
// // //                               ),
// // //                             ),
// // //                           ],
// // //                         ),
// // //                         const SizedBox(height: 32),

// // //                         // ── next button ───────────────────────
// // //                         Align(
// // //                           alignment: Alignment.centerRight,
// // //                           child: ElevatedButton(
// // //                             onPressed: _saving ? null : _next,
// // //                             style: ElevatedButton.styleFrom(
// // //                               backgroundColor: const Color(0xFF1A1A2E),
// // //                               foregroundColor: Colors.white,
// // //                               padding: const EdgeInsets.symmetric(
// // //                                 horizontal: 28,
// // //                                 vertical: 14,
// // //                               ),
// // //                               shape: RoundedRectangleBorder(
// // //                                 borderRadius: BorderRadius.circular(10),
// // //                               ),
// // //                             ),
// // //                             child: _saving
// // //                                 ? const SizedBox(
// // //                                     width: 18,
// // //                                     height: 18,
// // //                                     child: CircularProgressIndicator(
// // //                                       strokeWidth: 2,
// // //                                       color: Colors.white,
// // //                                     ),
// // //                                   )
// // //                                 : const Row(
// // //                                     mainAxisSize: MainAxisSize.min,
// // //                                     children: [
// // //                                       Text(
// // //                                         'STEP 2',
// // //                                         style: TextStyle(
// // //                                           fontWeight: FontWeight.w700,
// // //                                           fontSize: 13,
// // //                                           letterSpacing: 0.5,
// // //                                         ),
// // //                                       ),
// // //                                       SizedBox(width: 6),
// // //                                       Icon(Icons.chevron_right, size: 18),
// // //                                     ],
// // //                                   ),
// // //                           ),
// // //                         ),
// // //                       ],
// // //                     ),
// // //                   ),
// // //                 ),
// // //               ),
// // //             ),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   // ── rename dialog ──────────────────────────────────────────
// // //   void _showRenameDialog() {
// // //     final ctrl = TextEditingController(
// // //       text: widget.quote['mainQuoteName'] ?? '',
// // //     );
// // //     showDialog(
// // //       context: context,
// // //       builder: (_) => AlertDialog(
// // //         title: const Text(
// // //           'Rename Quote',
// // //           style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
// // //         ),
// // //         content: TextField(
// // //           controller: ctrl,
// // //           autofocus: true,
// // //           decoration: _inputDeco(hint: 'Quote name'),
// // //         ),
// // //         actions: [
// // //           TextButton(
// // //             onPressed: () => Navigator.pop(context),
// // //             child: const Text('Cancel'),
// // //           ),
// // //           ElevatedButton(
// // //             onPressed: () async {
// // //               await PreSalesQuoteAPIs.updateMainQuoteName(
// // //                 quoteId: widget.quote['_id'].toString(),
// // //                 mainQuoteName: ctrl.text.trim(),
// // //               );
// // //               if (mounted) Navigator.pop(context);
// // //             },
// // //             style: ElevatedButton.styleFrom(
// // //               backgroundColor: const Color(0xFF5B89FF),
// // //             ),
// // //             child: const Text('Save', style: TextStyle(color: Colors.white)),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   InputDecoration _inputDeco({required String hint}) => InputDecoration(
// // //     hintText: hint,
// // //     hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
// // //     contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
// // //     border: OutlineInputBorder(
// // //       borderRadius: BorderRadius.circular(8),
// // //       borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
// // //     ),
// // //     enabledBorder: OutlineInputBorder(
// // //       borderRadius: BorderRadius.circular(8),
// // //       borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
// // //     ),
// // //     focusedBorder: OutlineInputBorder(
// // //       borderRadius: BorderRadius.circular(8),
// // //       borderSide: const BorderSide(color: Color(0xFF5B89FF), width: 1.5),
// // //     ),
// // //     filled: true,
// // //     fillColor: Colors.white,
// // //   );
// // // }

// // // // ── helpers ────────────────────────────────────────────────────
// // // class _FieldLabel extends StatelessWidget {
// // //   final String text;
// // //   const _FieldLabel(this.text);

// // //   @override
// // //   Widget build(BuildContext context) => Text(
// // //     text,
// // //     style: const TextStyle(
// // //       fontSize: 11,
// // //       fontWeight: FontWeight.w600,
// // //       letterSpacing: 0.6,
// // //       color: Color(0xFF64748B),
// // //     ),
// // //   );
// // // }

// // // class _SelectChip extends StatelessWidget {
// // //   final String label;
// // //   final bool selected;
// // //   final VoidCallback onTap;

// // //   const _SelectChip({
// // //     required this.label,
// // //     required this.selected,
// // //     required this.onTap,
// // //   });

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return GestureDetector(
// // //       onTap: onTap,
// // //       child: AnimatedContainer(
// // //         duration: const Duration(milliseconds: 150),
// // //         padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
// // //         decoration: BoxDecoration(
// // //           color: selected ? const Color(0xFF5B89FF) : Colors.white,
// // //           borderRadius: BorderRadius.circular(10),
// // //           border: Border.all(
// // //             color: selected ? const Color(0xFF5B89FF) : const Color(0xFFE2E8F0),
// // //             width: 1.5,
// // //           ),
// // //         ),
// // //         child: Text(
// // //           label,
// // //           style: TextStyle(
// // //             fontSize: 13,
// // //             fontWeight: FontWeight.w600,
// // //             color: selected ? Colors.white : const Color(0xFF343D49),
// // //           ),
// // //         ),
// // //       ),
// // //     );
// // //   }
// // // }
// // // import 'package:flutter/material.dart';
// // // import 'package:flutter/services.dart';
// // // import 'package:vertical_living/services/quote/presalesquote.dart';
// // // import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/quote_stepper_header.dart';
// // // import 'quote_step2_screen.dart';

// // // class QuoteStep1Screen extends StatefulWidget {
// // //   final Map<String, dynamic> quote;
// // //   final String organizationId;

// // //   const QuoteStep1Screen({
// // //     super.key,
// // //     required this.quote,
// // //     required this.organizationId,
// // //   });

// // //   @override
// // //   State<QuoteStep1Screen> createState() => _QuoteStep1ScreenState();
// // // }

// // // class _QuoteStep1ScreenState extends State<QuoteStep1Screen> {
// // //   // ── controllers ────────────────────────────────────────────
// // //   final _areaCtrl = TextEditingController();
// // //   final _clientNameCtrl = TextEditingController();
// // //   final _phoneCtrl = TextEditingController();
// // //   final _emailCtrl = TextEditingController();
// // //   final _projectNameCtrl = TextEditingController();
// // //   final _siteLocationCtrl = TextEditingController();

// // //   String _selectedBhk = '';
// // //   String _selectedPurpose = '';
// // //   bool _saving = false;

// // //   static const _bhkOptions = ['1 BHK', '2 BHK', '3 BHK', '4 BHK', 'Villa'];
// // //   static const _purposeOptions = ['Move In', 'Rent Out', 'Renovate'];

// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     _prefill();
// // //   }

// // //   void _prefill() {
// // //     final q = widget.quote;
// // //     _areaCtrl.text = (q['carpetArea'] ?? '').toString();
// // //     _selectedBhk = q['bhk'] ?? '';
// // //     _selectedPurpose = q['purpose'] ?? '';

// // //     final client = q['clientData'] ?? {};
// // //     _clientNameCtrl.text = client['clientName'] ?? q['mainQuoteName'] ?? '';
// // //     _phoneCtrl.text = client['phoneNumber'] ?? '';
// // //     _emailCtrl.text = client['email'] ?? '';

// // //     final project = q['projectDetails'];
// // //     _projectNameCtrl.text = (project is Map)
// // //         ? (project['projectName'] ?? '')
// // //         : (q['mainQuoteName'] ?? '');
// // //     _siteLocationCtrl.text = (project is Map)
// // //         ? (project['siteLocation'] ?? '')
// // //         : '';
// // //   }

// // //   @override
// // //   void dispose() {
// // //     _areaCtrl.dispose();
// // //     _clientNameCtrl.dispose();
// // //     _phoneCtrl.dispose();
// // //     _emailCtrl.dispose();
// // //     _projectNameCtrl.dispose();
// // //     _siteLocationCtrl.dispose();
// // //     super.dispose();
// // //   }

// // //   // ── save & proceed ─────────────────────────────────────────
// // //   Future<void> _next() async {
// // //     if (_selectedBhk.isEmpty) {
// // //       _snack('Please select a BHK type');
// // //       return;
// // //     }
// // //     setState(() => _saving = true);
// // //     try {
// // //       final updated = await PreSalesQuoteAPIs.updateQuote(
// // //         quoteId: widget.quote['_id'].toString(),
// // //         organizationId: widget.organizationId,
// // //         carpetArea: num.tryParse(_areaCtrl.text) ?? 0,
// // //         bhk: _selectedBhk,
// // //         purpose: _selectedPurpose,
// // //         clientData: {
// // //           'clientName': _clientNameCtrl.text.trim(),
// // //           'phoneNumber': _phoneCtrl.text.trim(),
// // //           'email': _emailCtrl.text.trim(),
// // //         },
// // //         projectDetails: {
// // //           'projectName': _projectNameCtrl.text.trim(),
// // //           'siteLocation': _siteLocationCtrl.text.trim(),
// // //         }.toString(),
// // //       );

// // //       if (!mounted) return;
// // //       Navigator.push(
// // //         context,
// // //         MaterialPageRoute(
// // //           builder: (_) => QuoteStep2Screen(
// // //             quote: {...widget.quote, ...updated},
// // //             organizationId: widget.organizationId,
// // //           ),
// // //         ),
// // //       );
// // //     } catch (e) {
// // //       _snack('Failed to save: $e', isError: true);
// // //     } finally {
// // //       setState(() => _saving = false);
// // //     }
// // //   }

// // //   void _snack(String msg, {bool isError = false}) {
// // //     ScaffoldMessenger.of(context).showSnackBar(
// // //       SnackBar(
// // //         content: Text(msg),
// // //         backgroundColor: isError ? Colors.red[700] : const Color(0xFF5B89FF),
// // //         behavior: SnackBarBehavior.floating,
// // //       ),
// // //     );
// // //   }

// // //   // ── build ──────────────────────────────────────────────────
// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return Scaffold(
// // //       backgroundColor: const Color(0xFFF8FAFC),
// // //       body: Column(
// // //         children: [
// // //           QuoteStepperHeader(
// // //             quote: widget.quote,
// // //             currentStep: 1,
// // //             onBack: () => Navigator.pop(context),
// // //             onRename: _showRenameDialog,
// // //           ),
// // //           Expanded(
// // //             child: SingleChildScrollView(
// // //               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
// // //               child: Center(
// // //                 child: ConstrainedBox(
// // //                   constraints: const BoxConstraints(maxWidth: 560),
// // //                   child: Container(
// // //                     padding: const EdgeInsets.all(20),
// // //                     decoration: BoxDecoration(
// // //                       color: Colors.white,
// // //                       borderRadius: BorderRadius.circular(16),
// // //                       boxShadow: [
// // //                         BoxShadow(
// // //                           color: Colors.black.withOpacity(0.05),
// // //                           blurRadius: 16,
// // //                           offset: const Offset(0, 4),
// // //                         ),
// // //                       ],
// // //                     ),
// // //                     child: Column(
// // //                       crossAxisAlignment: CrossAxisAlignment.start,
// // //                       children: [
// // //                         // ── area ──────────────────────────────
// // //                         _FieldLabel('TOTAL AREA (SQFT)'),
// // //                         const SizedBox(height: 8),
// // //                         TextField(
// // //                           controller: _areaCtrl,
// // //                           keyboardType: TextInputType.number,
// // //                           inputFormatters: [
// // //                             FilteringTextInputFormatter.digitsOnly,
// // //                           ],
// // //                           style: const TextStyle(
// // //                             fontSize: 22,
// // //                             fontWeight: FontWeight.w600,
// // //                           ),
// // //                           decoration: _inputDeco(hint: ''),
// // //                         ),
// // //                         const SizedBox(height: 24),

// // //                         // ── BHK ───────────────────────────────
// // //                         _FieldLabel('BHK'),
// // //                         const SizedBox(height: 10),
// // //                         Wrap(
// // //                           spacing: 10,
// // //                           runSpacing: 10,
// // //                           children: _bhkOptions
// // //                               .map(
// // //                                 (b) => _SelectChip(
// // //                                   label: b,
// // //                                   selected: _selectedBhk == b,
// // //                                   onTap: () => setState(() => _selectedBhk = b),
// // //                                 ),
// // //                               )
// // //                               .toList(),
// // //                         ),
// // //                         const SizedBox(height: 24),

// // //                         // ── purpose ───────────────────────────
// // //                         _FieldLabel('PROJECT INTENT'),
// // //                         const SizedBox(height: 10),
// // //                         Wrap(
// // //                           spacing: 10,
// // //                           children: _purposeOptions
// // //                               .map(
// // //                                 (p) => _SelectChip(
// // //                                   label: p,
// // //                                   selected: _selectedPurpose == p,
// // //                                   onTap: () =>
// // //                                       setState(() => _selectedPurpose = p),
// // //                                 ),
// // //                               )
// // //                               .toList(),
// // //                         ),
// // //                         const SizedBox(height: 32),

// // //                         // ── client info (stacked, mobile-safe) ──
// // //                         Text(
// // //                           'CLIENT INFORMATION',
// // //                           style: TextStyle(
// // //                             fontSize: 12,
// // //                             fontWeight: FontWeight.w700,
// // //                             color: const Color(0xFF5B89FF),
// // //                             letterSpacing: 0.5,
// // //                           ),
// // //                         ),
// // //                         const SizedBox(height: 12),
// // //                         _FieldLabel('CLIENT NAME'),
// // //                         const SizedBox(height: 6),
// // //                         TextField(
// // //                           controller: _clientNameCtrl,
// // //                           decoration: _inputDeco(hint: 'Client Name'),
// // //                         ),
// // //                         const SizedBox(height: 12),
// // //                         _FieldLabel('PHONE NUMBER'),
// // //                         const SizedBox(height: 6),
// // //                         TextField(
// // //                           controller: _phoneCtrl,
// // //                           keyboardType: TextInputType.phone,
// // //                           decoration: _inputDeco(hint: 'Phone Number'),
// // //                         ),
// // //                         const SizedBox(height: 12),
// // //                         _FieldLabel('EMAIL ADDRESS'),
// // //                         const SizedBox(height: 6),
// // //                         TextField(
// // //                           controller: _emailCtrl,
// // //                           keyboardType: TextInputType.emailAddress,
// // //                           decoration: _inputDeco(hint: 'Client Email'),
// // //                         ),
// // //                         const SizedBox(height: 24),

// // //                         // ── project context (stacked) ───────────
// // //                         Text(
// // //                           'PROJECT CONTEXT',
// // //                           style: TextStyle(
// // //                             fontSize: 12,
// // //                             fontWeight: FontWeight.w700,
// // //                             color: const Color(0xFF7C3AED),
// // //                             letterSpacing: 0.5,
// // //                           ),
// // //                         ),
// // //                         const SizedBox(height: 12),
// // //                         _FieldLabel('PROJECT/SITE NAME'),
// // //                         const SizedBox(height: 6),
// // //                         TextField(
// // //                           controller: _projectNameCtrl,
// // //                           decoration: _inputDeco(hint: 'Project Name'),
// // //                         ),
// // //                         const SizedBox(height: 12),
// // //                         _FieldLabel('SITE LOCATION'),
// // //                         const SizedBox(height: 6),
// // //                         TextField(
// // //                           controller: _siteLocationCtrl,
// // //                           decoration: _inputDeco(hint: ''),
// // //                         ),
// // //                         const SizedBox(height: 12),
// // //                         _FieldLabel('QUOTE REFERENCE'),
// // //                         const SizedBox(height: 6),
// // //                         Container(
// // //                           width: double.infinity,
// // //                           padding: const EdgeInsets.symmetric(
// // //                             horizontal: 14,
// // //                             vertical: 14,
// // //                           ),
// // //                           decoration: BoxDecoration(
// // //                             color: const Color(0xFFF8FAFF),
// // //                             borderRadius: BorderRadius.circular(8),
// // //                             border: Border.all(color: const Color(0xFFE2E8F0)),
// // //                           ),
// // //                           child: Text(
// // //                             widget.quote['quoteNo'] ?? '—',
// // //                             style: const TextStyle(
// // //                               fontSize: 14,
// // //                               color: Color(0xFF343D49),
// // //                             ),
// // //                           ),
// // //                         ),
// // //                         const SizedBox(height: 32),

// // //                         // ── next button ───────────────────────
// // //                         Align(
// // //                           alignment: Alignment.centerRight,
// // //                           child: ElevatedButton(
// // //                             onPressed: _saving ? null : _next,
// // //                             style: ElevatedButton.styleFrom(
// // //                               backgroundColor: const Color(0xFF1A1A2E),
// // //                               foregroundColor: Colors.white,
// // //                               padding: const EdgeInsets.symmetric(
// // //                                 horizontal: 28,
// // //                                 vertical: 14,
// // //                               ),
// // //                               shape: RoundedRectangleBorder(
// // //                                 borderRadius: BorderRadius.circular(10),
// // //                               ),
// // //                             ),
// // //                             child: _saving
// // //                                 ? const SizedBox(
// // //                                     width: 18,
// // //                                     height: 18,
// // //                                     child: CircularProgressIndicator(
// // //                                       strokeWidth: 2,
// // //                                       color: Colors.white,
// // //                                     ),
// // //                                   )
// // //                                 : const Row(
// // //                                     mainAxisSize: MainAxisSize.min,
// // //                                     children: [
// // //                                       Text(
// // //                                         'STEP 2',
// // //                                         style: TextStyle(
// // //                                           fontWeight: FontWeight.w700,
// // //                                           fontSize: 13,
// // //                                           letterSpacing: 0.5,
// // //                                         ),
// // //                                       ),
// // //                                       SizedBox(width: 6),
// // //                                       Icon(Icons.chevron_right, size: 18),
// // //                                     ],
// // //                                   ),
// // //                           ),
// // //                         ),
// // //                       ],
// // //                     ),
// // //                   ),
// // //                 ),
// // //               ),
// // //             ),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   // ── rename dialog ──────────────────────────────────────────
// // //   void _showRenameDialog() {
// // //     final ctrl = TextEditingController(
// // //       text: widget.quote['mainQuoteName'] ?? '',
// // //     );
// // //     showDialog(
// // //       context: context,
// // //       builder: (_) => AlertDialog(
// // //         title: const Text(
// // //           'Rename Quote',
// // //           style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
// // //         ),
// // //         content: TextField(
// // //           controller: ctrl,
// // //           autofocus: true,
// // //           decoration: _inputDeco(hint: 'Quote name'),
// // //         ),
// // //         actions: [
// // //           TextButton(
// // //             onPressed: () => Navigator.pop(context),
// // //             child: const Text('Cancel'),
// // //           ),
// // //           ElevatedButton(
// // //             onPressed: () async {
// // //               await PreSalesQuoteAPIs.updateMainQuoteName(
// // //                 quoteId: widget.quote['_id'].toString(),
// // //                 mainQuoteName: ctrl.text.trim(),
// // //               );
// // //               if (mounted) Navigator.pop(context);
// // //             },
// // //             style: ElevatedButton.styleFrom(
// // //               backgroundColor: const Color(0xFF5B89FF),
// // //             ),
// // //             child: const Text('Save', style: TextStyle(color: Colors.white)),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   InputDecoration _inputDeco({required String hint}) => InputDecoration(
// // //     hintText: hint,
// // //     hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
// // //     contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
// // //     border: OutlineInputBorder(
// // //       borderRadius: BorderRadius.circular(8),
// // //       borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
// // //     ),
// // //     enabledBorder: OutlineInputBorder(
// // //       borderRadius: BorderRadius.circular(8),
// // //       borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
// // //     ),
// // //     focusedBorder: OutlineInputBorder(
// // //       borderRadius: BorderRadius.circular(8),
// // //       borderSide: const BorderSide(color: Color(0xFF5B89FF), width: 1.5),
// // //     ),
// // //     filled: true,
// // //     fillColor: Colors.white,
// // //   );
// // // }

// // // // ── helpers ────────────────────────────────────────────────────
// // // class _FieldLabel extends StatelessWidget {
// // //   final String text;
// // //   const _FieldLabel(this.text);

// // //   @override
// // //   Widget build(BuildContext context) => Text(
// // //     text,
// // //     style: const TextStyle(
// // //       fontSize: 11,
// // //       fontWeight: FontWeight.w600,
// // //       letterSpacing: 0.6,
// // //       color: Color(0xFF64748B),
// // //     ),
// // //   );
// // // }

// // // class _SelectChip extends StatelessWidget {
// // //   final String label;
// // //   final bool selected;
// // //   final VoidCallback onTap;

// // //   const _SelectChip({
// // //     required this.label,
// // //     required this.selected,
// // //     required this.onTap,
// // //   });

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return GestureDetector(
// // //       onTap: onTap,
// // //       child: AnimatedContainer(
// // //         duration: const Duration(milliseconds: 150),
// // //         padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
// // //         decoration: BoxDecoration(
// // //           color: selected ? const Color(0xFF5B89FF) : Colors.white,
// // //           borderRadius: BorderRadius.circular(10),
// // //           border: Border.all(
// // //             color: selected ? const Color(0xFF5B89FF) : const Color(0xFFE2E8F0),
// // //             width: 1.5,
// // //           ),
// // //         ),
// // //         child: Text(
// // //           label,
// // //           style: TextStyle(
// // //             fontSize: 13,
// // //             fontWeight: FontWeight.w600,
// // //             color: selected ? Colors.white : const Color(0xFF343D49),
// // //           ),
// // //         ),
// // //       ),
// // //     );
// // //   }
// // // }
// // import 'package:flutter/material.dart';
// // import 'package:flutter/services.dart';
// // import 'package:vertical_living/services/quote/presalesquote.dart';
// // import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/quote_stepper_header.dart';
// // import 'quote_step2_screen.dart';

// // class QuoteStep1Screen extends StatefulWidget {
// //   final Map<String, dynamic> quote;
// //   final String organizationId;

// //   const QuoteStep1Screen({
// //     super.key,
// //     required this.quote,
// //     required this.organizationId,
// //   });

// //   @override
// //   State<QuoteStep1Screen> createState() => _QuoteStep1ScreenState();
// // }

// // class _QuoteStep1ScreenState extends State<QuoteStep1Screen> {
// //   // ── controllers ────────────────────────────────────────────
// //   final _areaCtrl = TextEditingController();
// //   final _clientNameCtrl = TextEditingController();
// //   final _phoneCtrl = TextEditingController();
// //   final _emailCtrl = TextEditingController();
// //   final _projectNameCtrl = TextEditingController();
// //   final _siteLocationCtrl = TextEditingController();

// //   String _selectedBhk = '';
// //   String _selectedPurpose = '';
// //   bool _saving = false;

// //   static const _bhkOptions = ['1 BHK', '2 BHK', '3 BHK', '4 BHK', 'Villa'];
// //   static const _purposeOptions = ['Move In', 'Rent Out', 'Renovate'];

// //   @override
// //   void initState() {
// //     super.initState();
// //     _prefill();
// //   }

// //   void _prefill() {
// //     final q = widget.quote;
// //     _areaCtrl.text = (q['carpetArea'] ?? '').toString();
// //     _selectedBhk = q['bhk'] ?? '';
// //     _selectedPurpose = q['purpose'] ?? '';

// //     final client = q['clientData'] ?? {};
// //     _clientNameCtrl.text = client['clientName'] ?? q['mainQuoteName'] ?? '';
// //     _phoneCtrl.text = client['phoneNumber'] ?? '';
// //     _emailCtrl.text = client['email'] ?? '';

// //     final project = q['projectDetails'];
// //     _projectNameCtrl.text = (project is Map)
// //         ? (project['projectName'] ?? '')
// //         : (q['mainQuoteName'] ?? '');
// //     _siteLocationCtrl.text = (project is Map)
// //         ? (project['siteLocation'] ?? '')
// //         : '';
// //   }

// //   @override
// //   void dispose() {
// //     _areaCtrl.dispose();
// //     _clientNameCtrl.dispose();
// //     _phoneCtrl.dispose();
// //     _emailCtrl.dispose();
// //     _projectNameCtrl.dispose();
// //     _siteLocationCtrl.dispose();
// //     super.dispose();
// //   }

// //   // ── save & proceed ─────────────────────────────────────────
// //   Future<void> _next() async {
// //     if (_selectedBhk.isEmpty) {
// //       _snack('Please select a BHK type');
// //       return;
// //     }
// //     setState(() => _saving = true);
// //     try {
// //       final updated = await PreSalesQuoteAPIs.updateQuote(
// //         quoteId: widget.quote['_id'].toString(),
// //         organizationId: widget.organizationId,
// //         carpetArea: num.tryParse(_areaCtrl.text) ?? 0,
// //         bhk: _selectedBhk,
// //         purpose: _selectedPurpose,
// //         clientData: {
// //           'clientName': _clientNameCtrl.text.trim(),
// //           'phoneNumber': _phoneCtrl.text.trim(),
// //           'email': _emailCtrl.text.trim(),
// //         },
// //         projectDetails: {
// //           'projectName': _projectNameCtrl.text.trim(),
// //           'siteLocation': _siteLocationCtrl.text.trim(),
// //         },
// //       );

// //       if (!mounted) return;
// //       Navigator.push(
// //         context,
// //         MaterialPageRoute(
// //           builder: (_) => QuoteStep2Screen(
// //             quote: {...widget.quote, ...updated},
// //             organizationId: widget.organizationId,
// //           ),
// //         ),
// //       );
// //     } catch (e) {
// //       _snack('Failed to save: $e', isError: true);
// //     } finally {
// //       setState(() => _saving = false);
// //     }
// //   }

// //   void _snack(String msg, {bool isError = false}) {
// //     ScaffoldMessenger.of(context).showSnackBar(
// //       SnackBar(
// //         content: Text(msg),
// //         backgroundColor: isError ? Colors.red[700] : const Color(0xFF5B89FF),
// //         behavior: SnackBarBehavior.floating,
// //       ),
// //     );
// //   }

// //   // ── build ──────────────────────────────────────────────────
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       backgroundColor: const Color(0xFFF8FAFC),
// //       body: Column(
// //         children: [
// //           QuoteStepperHeader(
// //             quote: widget.quote,
// //             currentStep: 1,
// //             onBack: () => Navigator.pop(context),
// //             onRename: _showRenameDialog,
// //           ),
// //           Expanded(
// //             child: SingleChildScrollView(
// //               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
// //               child: Center(
// //                 child: ConstrainedBox(
// //                   constraints: const BoxConstraints(maxWidth: 560),
// //                   child: Container(
// //                     padding: const EdgeInsets.all(20),
// //                     decoration: BoxDecoration(
// //                       color: Colors.white,
// //                       borderRadius: BorderRadius.circular(16),
// //                       boxShadow: [
// //                         BoxShadow(
// //                           color: Colors.black.withOpacity(0.05),
// //                           blurRadius: 16,
// //                           offset: const Offset(0, 4),
// //                         ),
// //                       ],
// //                     ),
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         // ── area ──────────────────────────────
// //                         _FieldLabel('TOTAL AREA (SQFT)'),
// //                         const SizedBox(height: 8),
// //                         TextField(
// //                           controller: _areaCtrl,
// //                           keyboardType: TextInputType.number,
// //                           inputFormatters: [
// //                             FilteringTextInputFormatter.digitsOnly,
// //                           ],
// //                           style: const TextStyle(
// //                             fontSize: 22,
// //                             fontWeight: FontWeight.w600,
// //                           ),
// //                           decoration: _inputDeco(hint: ''),
// //                         ),
// //                         const SizedBox(height: 24),

// //                         // ── BHK ───────────────────────────────
// //                         _FieldLabel('BHK'),
// //                         const SizedBox(height: 10),
// //                         Wrap(
// //                           spacing: 10,
// //                           runSpacing: 10,
// //                           children: _bhkOptions
// //                               .map(
// //                                 (b) => _SelectChip(
// //                                   label: b,
// //                                   selected: _selectedBhk == b,
// //                                   onTap: () => setState(() => _selectedBhk = b),
// //                                 ),
// //                               )
// //                               .toList(),
// //                         ),
// //                         const SizedBox(height: 24),

// //                         // ── purpose ───────────────────────────
// //                         _FieldLabel('PROJECT INTENT'),
// //                         const SizedBox(height: 10),
// //                         Wrap(
// //                           spacing: 10,
// //                           children: _purposeOptions
// //                               .map(
// //                                 (p) => _SelectChip(
// //                                   label: p,
// //                                   selected: _selectedPurpose == p,
// //                                   onTap: () =>
// //                                       setState(() => _selectedPurpose = p),
// //                                 ),
// //                               )
// //                               .toList(),
// //                         ),
// //                         const SizedBox(height: 32),

// //                         // ── client info (stacked, mobile-safe) ──
// //                         Text(
// //                           'CLIENT INFORMATION',
// //                           style: TextStyle(
// //                             fontSize: 12,
// //                             fontWeight: FontWeight.w700,
// //                             color: const Color(0xFF5B89FF),
// //                             letterSpacing: 0.5,
// //                           ),
// //                         ),
// //                         const SizedBox(height: 12),
// //                         _FieldLabel('CLIENT NAME'),
// //                         const SizedBox(height: 6),
// //                         TextField(
// //                           controller: _clientNameCtrl,
// //                           decoration: _inputDeco(hint: 'Client Name'),
// //                         ),
// //                         const SizedBox(height: 12),
// //                         _FieldLabel('PHONE NUMBER'),
// //                         const SizedBox(height: 6),
// //                         TextField(
// //                           controller: _phoneCtrl,
// //                           keyboardType: TextInputType.phone,
// //                           decoration: _inputDeco(hint: 'Phone Number'),
// //                         ),
// //                         const SizedBox(height: 12),
// //                         _FieldLabel('EMAIL ADDRESS'),
// //                         const SizedBox(height: 6),
// //                         TextField(
// //                           controller: _emailCtrl,
// //                           keyboardType: TextInputType.emailAddress,
// //                           decoration: _inputDeco(hint: 'Client Email'),
// //                         ),
// //                         const SizedBox(height: 24),

// //                         // ── project context (stacked) ───────────
// //                         Text(
// //                           'PROJECT CONTEXT',
// //                           style: TextStyle(
// //                             fontSize: 12,
// //                             fontWeight: FontWeight.w700,
// //                             color: const Color(0xFF7C3AED),
// //                             letterSpacing: 0.5,
// //                           ),
// //                         ),
// //                         const SizedBox(height: 12),
// //                         _FieldLabel('PROJECT/SITE NAME'),
// //                         const SizedBox(height: 6),
// //                         TextField(
// //                           controller: _projectNameCtrl,
// //                           decoration: _inputDeco(hint: 'Project Name'),
// //                         ),
// //                         const SizedBox(height: 12),
// //                         _FieldLabel('SITE LOCATION'),
// //                         const SizedBox(height: 6),
// //                         TextField(
// //                           controller: _siteLocationCtrl,
// //                           decoration: _inputDeco(hint: ''),
// //                         ),
// //                         const SizedBox(height: 12),
// //                         _FieldLabel('QUOTE REFERENCE'),
// //                         const SizedBox(height: 6),
// //                         Container(
// //                           width: double.infinity,
// //                           padding: const EdgeInsets.symmetric(
// //                             horizontal: 14,
// //                             vertical: 14,
// //                           ),
// //                           decoration: BoxDecoration(
// //                             color: const Color(0xFFF8FAFF),
// //                             borderRadius: BorderRadius.circular(8),
// //                             border: Border.all(color: const Color(0xFFE2E8F0)),
// //                           ),
// //                           child: Text(
// //                             widget.quote['quoteNo'] ?? '—',
// //                             style: const TextStyle(
// //                               fontSize: 14,
// //                               color: Color(0xFF343D49),
// //                             ),
// //                           ),
// //                         ),
// //                         const SizedBox(height: 32),

// //                         // ── next button ───────────────────────
// //                         Align(
// //                           alignment: Alignment.centerRight,
// //                           child: ElevatedButton(
// //                             onPressed: _saving ? null : _next,
// //                             style: ElevatedButton.styleFrom(
// //                               backgroundColor: const Color(0xFF1A1A2E),
// //                               foregroundColor: Colors.white,
// //                               padding: const EdgeInsets.symmetric(
// //                                 horizontal: 28,
// //                                 vertical: 14,
// //                               ),
// //                               shape: RoundedRectangleBorder(
// //                                 borderRadius: BorderRadius.circular(10),
// //                               ),
// //                             ),
// //                             child: _saving
// //                                 ? const SizedBox(
// //                                     width: 18,
// //                                     height: 18,
// //                                     child: CircularProgressIndicator(
// //                                       strokeWidth: 2,
// //                                       color: Colors.white,
// //                                     ),
// //                                   )
// //                                 : const Row(
// //                                     mainAxisSize: MainAxisSize.min,
// //                                     children: [
// //                                       Text(
// //                                         'STEP 2',
// //                                         style: TextStyle(
// //                                           fontWeight: FontWeight.w700,
// //                                           fontSize: 13,
// //                                           letterSpacing: 0.5,
// //                                         ),
// //                                       ),
// //                                       SizedBox(width: 6),
// //                                       Icon(Icons.chevron_right, size: 18),
// //                                     ],
// //                                   ),
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                   ),
// //                 ),
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   // ── rename dialog ──────────────────────────────────────────
// //   void _showRenameDialog() {
// //     final ctrl = TextEditingController(
// //       text: widget.quote['mainQuoteName'] ?? '',
// //     );
// //     showDialog(
// //       context: context,
// //       builder: (_) => AlertDialog(
// //         title: const Text(
// //           'Rename Quote',
// //           style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
// //         ),
// //         content: TextField(
// //           controller: ctrl,
// //           autofocus: true,
// //           decoration: _inputDeco(hint: 'Quote name'),
// //         ),
// //         actions: [
// //           TextButton(
// //             onPressed: () => Navigator.pop(context),
// //             child: const Text('Cancel'),
// //           ),
// //           ElevatedButton(
// //             onPressed: () async {
// //               await PreSalesQuoteAPIs.updateMainQuoteName(
// //                 quoteId: widget.quote['_id'].toString(),
// //                 mainQuoteName: ctrl.text.trim(),
// //               );
// //               if (mounted) Navigator.pop(context);
// //             },
// //             style: ElevatedButton.styleFrom(
// //               backgroundColor: const Color(0xFF5B89FF),
// //             ),
// //             child: const Text('Save', style: TextStyle(color: Colors.white)),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   InputDecoration _inputDeco({required String hint}) => InputDecoration(
// //     hintText: hint,
// //     hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
// //     contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
// //     border: OutlineInputBorder(
// //       borderRadius: BorderRadius.circular(8),
// //       borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
// //     ),
// //     enabledBorder: OutlineInputBorder(
// //       borderRadius: BorderRadius.circular(8),
// //       borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
// //     ),
// //     focusedBorder: OutlineInputBorder(
// //       borderRadius: BorderRadius.circular(8),
// //       borderSide: const BorderSide(color: Color(0xFF5B89FF), width: 1.5),
// //     ),
// //     filled: true,
// //     fillColor: Colors.white,
// //   );
// // }

// // // ── helpers ────────────────────────────────────────────────────
// // class _FieldLabel extends StatelessWidget {
// //   final String text;
// //   const _FieldLabel(this.text);

// //   @override
// //   Widget build(BuildContext context) => Text(
// //     text,
// //     style: const TextStyle(
// //       fontSize: 11,
// //       fontWeight: FontWeight.w600,
// //       letterSpacing: 0.6,
// //       color: Color(0xFF64748B),
// //     ),
// //   );
// // }

// // class _SelectChip extends StatelessWidget {
// //   final String label;
// //   final bool selected;
// //   final VoidCallback onTap;

// //   const _SelectChip({
// //     required this.label,
// //     required this.selected,
// //     required this.onTap,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return GestureDetector(
// //       onTap: onTap,
// //       child: AnimatedContainer(
// //         duration: const Duration(milliseconds: 150),
// //         padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
// //         decoration: BoxDecoration(
// //           color: selected ? const Color(0xFF5B89FF) : Colors.white,
// //           borderRadius: BorderRadius.circular(10),
// //           border: Border.all(
// //             color: selected ? const Color(0xFF5B89FF) : const Color(0xFFE2E8F0),
// //             width: 1.5,
// //           ),
// //         ),
// //         child: Text(
// //           label,
// //           style: TextStyle(
// //             fontSize: 13,
// //             fontWeight: FontWeight.w600,
// //             color: selected ? Colors.white : const Color(0xFF343D49),
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:vertical_living/services/quote/presalesquote.dart';
// import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/quote_stepper_header.dart';
// import 'quote_step2_screen.dart';

// class QuoteStep1Screen extends StatefulWidget {
//   final Map<String, dynamic> quote;
//   final String organizationId;

//   const QuoteStep1Screen({
//     super.key,
//     required this.quote,
//     required this.organizationId,
//   });

//   @override
//   State<QuoteStep1Screen> createState() => _QuoteStep1ScreenState();
// }

// class _QuoteStep1ScreenState extends State<QuoteStep1Screen> {
//   // ── controllers ────────────────────────────────────────────
//   final _areaCtrl = TextEditingController();
//   final _clientNameCtrl = TextEditingController();
//   final _phoneCtrl = TextEditingController();
//   final _emailCtrl = TextEditingController();
//   final _projectNameCtrl = TextEditingController();
//   final _siteLocationCtrl = TextEditingController();

//   String _selectedBhk = '';
//   String _selectedPurpose = '';
//   bool _saving = false;

//   static const _bhkOptions = ['1 BHK', '2 BHK', '3 BHK', '4 BHK', 'Villa'];
//   static const _purposeOptions = ['Move In', 'Rent Out', 'Renovate'];

//   @override
//   void initState() {
//     super.initState();
//     _prefill();
//   }

//   void _prefill() {
//     final q = widget.quote;
//     _areaCtrl.text = (q['carpetArea'] ?? '').toString();
//     _selectedBhk = q['bhk'] ?? '';
//     _selectedPurpose = q['purpose'] ?? '';

//     final client = q['clientData'] ?? {};
//     _clientNameCtrl.text = client['clientName'] ?? q['mainQuoteName'] ?? '';
//     _phoneCtrl.text = client['phoneNumber'] ?? '';
//     _emailCtrl.text = client['email'] ?? '';

//     final project = q['projectDetails'];
//     _projectNameCtrl.text = (project is Map)
//         ? (project['projectName'] ?? '')
//         : (q['mainQuoteName'] ?? '');
//     _siteLocationCtrl.text = (project is Map)
//         ? (project['siteLocation'] ?? '')
//         : '';
//   }

//   @override
//   void dispose() {
//     _areaCtrl.dispose();
//     _clientNameCtrl.dispose();
//     _phoneCtrl.dispose();
//     _emailCtrl.dispose();
//     _projectNameCtrl.dispose();
//     _siteLocationCtrl.dispose();
//     super.dispose();
//   }

//   // ── save & proceed ─────────────────────────────────────────
//   Future<void> _next() async {
//     if (_selectedBhk.isEmpty) {
//       _snack('Please select a BHK type');
//       return;
//     }
//     setState(() => _saving = true);
//     try {
//       final updated = await PreSalesQuoteAPIs.updateQuote(
//         quoteId: widget.quote['_id'].toString(),
//         organizationId: widget.organizationId,
//         carpetArea: num.tryParse(_areaCtrl.text) ?? 0,
//         bhk: _selectedBhk,
//         purpose: _selectedPurpose,
//         clientData: {
//           'clientName': _clientNameCtrl.text.trim(),
//           'phoneNumber': _phoneCtrl.text.trim(),
//           'email': _emailCtrl.text.trim(),
//         },
//         projectDetails: {
//           'projectName': _projectNameCtrl.text.trim(),
//           'siteLocation': _siteLocationCtrl.text.trim(),
//         },
//       );

//       if (!mounted) return;
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => QuoteStep2Screen(
//             quote: {...widget.quote, ...updated},
//             organizationId: widget.organizationId,
//           ),
//         ),
//       );
//     } catch (e) {
//       _snack('Failed to save: $e', isError: true);
//     } finally {
//       setState(() => _saving = false);
//     }
//   }

//   void _snack(String msg, {bool isError = false}) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(msg),
//         backgroundColor: isError ? Colors.red[700] : const Color(0xFF5B89FF),
//         behavior: SnackBarBehavior.floating,
//       ),
//     );
//   }

//   // ── build ──────────────────────────────────────────────────
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8FAFC),
//       body: Column(
//         children: [
//           QuoteStepperHeader(
//             quote: widget.quote,
//             currentStep: 1,
//             onBack: () => Navigator.pop(context),
//             onRename: _showRenameDialog,
//           ),
//           Expanded(
//             child: SingleChildScrollView(
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
//               child: Center(
//                 child: ConstrainedBox(
//                   constraints: const BoxConstraints(maxWidth: 560),
//                   child: Container(
//                     padding: const EdgeInsets.all(20),
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(16),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black.withOpacity(0.05),
//                           blurRadius: 16,
//                           offset: const Offset(0, 4),
//                         ),
//                       ],
//                     ),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // ── area ──────────────────────────────
//                         _FieldLabel('TOTAL AREA (SQFT)'),
//                         const SizedBox(height: 8),
//                         TextField(
//                           controller: _areaCtrl,
//                           keyboardType: TextInputType.number,
//                           inputFormatters: [
//                             FilteringTextInputFormatter.digitsOnly,
//                           ],
//                           style: const TextStyle(
//                             fontSize: 22,
//                             fontWeight: FontWeight.w600,
//                           ),
//                           decoration: _inputDeco(hint: ''),
//                         ),
//                         const SizedBox(height: 24),

//                         // ── BHK ───────────────────────────────
//                         _FieldLabel('BHK'),
//                         const SizedBox(height: 10),
//                         Wrap(
//                           spacing: 10,
//                           runSpacing: 10,
//                           children: _bhkOptions
//                               .map(
//                                 (b) => _SelectChip(
//                                   label: b,
//                                   selected: _selectedBhk == b,
//                                   onTap: () => setState(() => _selectedBhk = b),
//                                 ),
//                               )
//                               .toList(),
//                         ),
//                         const SizedBox(height: 24),

//                         // ── purpose ───────────────────────────
//                         _FieldLabel('PROJECT INTENT'),
//                         const SizedBox(height: 10),
//                         Wrap(
//                           spacing: 10,
//                           children: _purposeOptions
//                               .map(
//                                 (p) => _SelectChip(
//                                   label: p,
//                                   selected: _selectedPurpose == p,
//                                   onTap: () =>
//                                       setState(() => _selectedPurpose = p),
//                                 ),
//                               )
//                               .toList(),
//                         ),
//                         const SizedBox(height: 32),

//                         // ── client info (stacked, mobile-safe) ──
//                         Text(
//                           'CLIENT INFORMATION',
//                           style: TextStyle(
//                             fontSize: 12,
//                             fontWeight: FontWeight.w700,
//                             color: const Color(0xFF5B89FF),
//                             letterSpacing: 0.5,
//                           ),
//                         ),
//                         const SizedBox(height: 12),
//                         _FieldLabel('CLIENT NAME'),
//                         const SizedBox(height: 6),
//                         TextField(
//                           controller: _clientNameCtrl,
//                           decoration: _inputDeco(hint: 'Client Name'),
//                         ),
//                         const SizedBox(height: 12),
//                         _FieldLabel('PHONE NUMBER'),
//                         const SizedBox(height: 6),
//                         TextField(
//                           controller: _phoneCtrl,
//                           keyboardType: TextInputType.phone,
//                           decoration: _inputDeco(hint: 'Phone Number'),
//                         ),
//                         const SizedBox(height: 12),
//                         _FieldLabel('EMAIL ADDRESS'),
//                         const SizedBox(height: 6),
//                         TextField(
//                           controller: _emailCtrl,
//                           keyboardType: TextInputType.emailAddress,
//                           decoration: _inputDeco(hint: 'Client Email'),
//                         ),
//                         const SizedBox(height: 24),

//                         // ── project context (stacked) ───────────
//                         Text(
//                           'PROJECT CONTEXT',
//                           style: TextStyle(
//                             fontSize: 12,
//                             fontWeight: FontWeight.w700,
//                             color: const Color(0xFF7C3AED),
//                             letterSpacing: 0.5,
//                           ),
//                         ),
//                         const SizedBox(height: 12),
//                         _FieldLabel('PROJECT/SITE NAME'),
//                         const SizedBox(height: 6),
//                         TextField(
//                           controller: _projectNameCtrl,
//                           decoration: _inputDeco(hint: 'Project Name'),
//                         ),
//                         const SizedBox(height: 12),
//                         _FieldLabel('SITE LOCATION'),
//                         const SizedBox(height: 6),
//                         TextField(
//                           controller: _siteLocationCtrl,
//                           decoration: _inputDeco(hint: ''),
//                         ),
//                         const SizedBox(height: 12),
//                         _FieldLabel('QUOTE REFERENCE'),
//                         const SizedBox(height: 6),
//                         Container(
//                           width: double.infinity,
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 14,
//                             vertical: 14,
//                           ),
//                           decoration: BoxDecoration(
//                             color: const Color(0xFFF8FAFF),
//                             borderRadius: BorderRadius.circular(8),
//                             border: Border.all(color: const Color(0xFFE2E8F0)),
//                           ),
//                           child: Text(
//                             widget.quote['quoteNo'] ?? '—',
//                             style: const TextStyle(
//                               fontSize: 14,
//                               color: Color(0xFF343D49),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(height: 32),

//                         // ── next button ───────────────────────
//                         Align(
//                           alignment: Alignment.centerRight,
//                           child: ElevatedButton(
//                             onPressed: _saving ? null : _next,
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: const Color(0xFF1A1A2E),
//                               foregroundColor: Colors.white,
//                               padding: const EdgeInsets.symmetric(
//                                 horizontal: 28,
//                                 vertical: 14,
//                               ),
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(10),
//                               ),
//                             ),
//                             child: _saving
//                                 ? const SizedBox(
//                                     width: 18,
//                                     height: 18,
//                                     child: CircularProgressIndicator(
//                                       strokeWidth: 2,
//                                       color: Colors.white,
//                                     ),
//                                   )
//                                 : const Row(
//                                     mainAxisSize: MainAxisSize.min,
//                                     children: [
//                                       Text(
//                                         'STEP 2',
//                                         style: TextStyle(
//                                           fontWeight: FontWeight.w700,
//                                           fontSize: 13,
//                                           letterSpacing: 0.5,
//                                         ),
//                                       ),
//                                       SizedBox(width: 6),
//                                       Icon(Icons.chevron_right, size: 18),
//                                     ],
//                                   ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── rename dialog ──────────────────────────────────────────
//   void _showRenameDialog() {
//     final ctrl = TextEditingController(
//       text: widget.quote['mainQuoteName'] ?? '',
//     );
//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         title: const Text(
//           'Rename Quote',
//           style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
//         ),
//         content: TextField(
//           controller: ctrl,
//           autofocus: true,
//           decoration: _inputDeco(hint: 'Quote name'),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               await PreSalesQuoteAPIs.updateMainQuoteName(
//                 quoteId: widget.quote['_id'].toString(),
//                 mainQuoteName: ctrl.text.trim(),
//               );
//               if (mounted) Navigator.pop(context);
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: const Color(0xFF5B89FF),
//             ),
//             child: const Text('Save', style: TextStyle(color: Colors.white)),
//           ),
//         ],
//       ),
//     );
//   }

//   InputDecoration _inputDeco({required String hint}) => InputDecoration(
//     hintText: hint,
//     hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
//     contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
//     border: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(8),
//       borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
//     ),
//     enabledBorder: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(8),
//       borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
//     ),
//     focusedBorder: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(8),
//       borderSide: const BorderSide(color: Color(0xFF5B89FF), width: 1.5),
//     ),
//     filled: true,
//     fillColor: Colors.white,
//   );
// }

// // ── helpers ────────────────────────────────────────────────────
// class _FieldLabel extends StatelessWidget {
//   final String text;
//   const _FieldLabel(this.text);

//   @override
//   Widget build(BuildContext context) => Text(
//     text,
//     style: const TextStyle(
//       fontSize: 11,
//       fontWeight: FontWeight.w600,
//       letterSpacing: 0.6,
//       color: Color(0xFF64748B),
//     ),
//   );
// }

// class _SelectChip extends StatelessWidget {
//   final String label;
//   final bool selected;
//   final VoidCallback onTap;

//   const _SelectChip({
//     required this.label,
//     required this.selected,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 150),
//         padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//         decoration: BoxDecoration(
//           color: selected ? const Color(0xFF5B89FF) : Colors.white,
//           borderRadius: BorderRadius.circular(10),
//           border: Border.all(
//             color: selected ? const Color(0xFF5B89FF) : const Color(0xFFE2E8F0),
//             width: 1.5,
//           ),
//         ),
//         child: Text(
//           label,
//           style: TextStyle(
//             fontSize: 13,
//             fontWeight: FontWeight.w600,
//             color: selected ? Colors.white : const Color(0xFF343D49),
//           ),
//         ),
//       ),
//     );
//   }
// }
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:vertical_living/services/quote/presalesquote.dart';
// import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/quote_stepper_header.dart';
// import 'quote_step2_screen.dart';

// class QuoteStep1Screen extends StatefulWidget {
//   final Map<String, dynamic> quote;
//   final String organizationId;

//   const QuoteStep1Screen({
//     super.key,
//     required this.quote,
//     required this.organizationId,
//   });

//   @override
//   State<QuoteStep1Screen> createState() => _QuoteStep1ScreenState();
// }

// class _QuoteStep1ScreenState extends State<QuoteStep1Screen> {
//   // ── controllers ────────────────────────────────────────────
//   final _areaCtrl = TextEditingController();
//   final _clientNameCtrl = TextEditingController();
//   final _phoneCtrl = TextEditingController();
//   final _emailCtrl = TextEditingController();
//   final _projectNameCtrl = TextEditingController();
//   final _siteLocationCtrl = TextEditingController();

//   String _selectedBhk = '';
//   String _selectedPurpose = '';
//   bool _saving = false;

//   static const _bhkOptions = ['1 BHK', '2 BHK', '3 BHK', '4 BHK', 'Villa'];
//   static const _purposeOptions = ['Move In', 'Rent Out', 'Renovate'];

//   @override
//   void initState() {
//     super.initState();
//     _prefill();
//   }

//   void _prefill() {
//     final q = widget.quote;
//     _areaCtrl.text = (q['carpetArea'] ?? '').toString();
//     _selectedBhk = q['bhk'] ?? '';
//     _selectedPurpose = q['purpose'] ?? '';

//     final client = q['clientData'] ?? {};
//     _clientNameCtrl.text = client['clientName'] ?? q['mainQuoteName'] ?? '';
//     _phoneCtrl.text = client['phoneNumber'] ?? '';
//     _emailCtrl.text = client['email'] ?? '';

//     final project = _asMap(q['projectDetails']);
//     _projectNameCtrl.text = project['projectName'] ?? q['mainQuoteName'] ?? '';
//     _siteLocationCtrl.text = project['siteLocation'] ?? '';
//   }

//   /// projectDetails may come back as a real Map, a JSON-encoded String,
//   /// or null/garbage from older buggy saves — handle all three safely.
//   Map<String, dynamic> _asMap(dynamic value) {
//     if (value is Map<String, dynamic>) return value;
//     if (value is Map) return Map<String, dynamic>.from(value);
//     if (value is String && value.isNotEmpty) {
//       try {
//         final decoded = jsonDecode(value);
//         if (decoded is Map<String, dynamic>) return decoded;
//         if (decoded is Map) return Map<String, dynamic>.from(decoded);
//       } catch (_) {
//         // Not valid JSON (e.g. an old Dart .toString() dump) — ignore.
//       }
//     }
//     return {};
//   }

//   @override
//   void dispose() {
//     _areaCtrl.dispose();
//     _clientNameCtrl.dispose();
//     _phoneCtrl.dispose();
//     _emailCtrl.dispose();
//     _projectNameCtrl.dispose();
//     _siteLocationCtrl.dispose();
//     super.dispose();
//   }

//   // ── save & proceed ─────────────────────────────────────────
//   Future<void> _next() async {
//     if (_selectedBhk.isEmpty) {
//       _snack('Please select a BHK type');
//       return;
//     }
//     setState(() => _saving = true);
//     try {
//       final updated = await PreSalesQuoteAPIs.updateQuote(
//         quoteId: widget.quote['_id'].toString(),
//         organizationId: widget.organizationId,
//         carpetArea: num.tryParse(_areaCtrl.text) ?? 0,
//         bhk: _selectedBhk,
//         purpose: _selectedPurpose,
//         clientData: {
//           'clientName': _clientNameCtrl.text.trim(),
//           'phoneNumber': _phoneCtrl.text.trim(),
//           'email': _emailCtrl.text.trim(),
//         },
//         projectDetails: jsonEncode({
//           'projectName': _projectNameCtrl.text.trim(),
//           'siteLocation': _siteLocationCtrl.text.trim(),
//         }),
//         config: const {}, // TEMP DEBUG: testing if backend needs this field
//       );

//       if (!mounted) return;
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => QuoteStep2Screen(
//             quote: {...widget.quote, ...updated},
//             organizationId: widget.organizationId,
//           ),
//         ),
//       );
//     } catch (e) {
//       _snack('Failed to save: $e', isError: true);
//     } finally {
//       setState(() => _saving = false);
//     }
//   }

//   void _snack(String msg, {bool isError = false}) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(msg),
//         backgroundColor: isError ? Colors.red[700] : const Color(0xFF5B89FF),
//         behavior: SnackBarBehavior.floating,
//       ),
//     );
//   }

//   // ── build ──────────────────────────────────────────────────
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8FAFC),
//       body: Column(
//         children: [
//           QuoteStepperHeader(
//             quote: widget.quote,
//             currentStep: 1,
//             onBack: () => Navigator.pop(context),
//             onRename: _showRenameDialog,
//           ),
//           Expanded(
//             child: SingleChildScrollView(
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
//               child: Center(
//                 child: ConstrainedBox(
//                   constraints: const BoxConstraints(maxWidth: 560),
//                   child: Container(
//                     padding: const EdgeInsets.all(20),
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(16),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black.withOpacity(0.05),
//                           blurRadius: 16,
//                           offset: const Offset(0, 4),
//                         ),
//                       ],
//                     ),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // ── area ──────────────────────────────
//                         _FieldLabel('TOTAL AREA (SQFT)'),
//                         const SizedBox(height: 8),
//                         TextField(
//                           controller: _areaCtrl,
//                           keyboardType: TextInputType.number,
//                           inputFormatters: [
//                             FilteringTextInputFormatter.digitsOnly,
//                           ],
//                           style: const TextStyle(
//                             fontSize: 22,
//                             fontWeight: FontWeight.w600,
//                           ),
//                           decoration: _inputDeco(hint: ''),
//                         ),
//                         const SizedBox(height: 24),

//                         // ── BHK ───────────────────────────────
//                         _FieldLabel('BHK'),
//                         const SizedBox(height: 10),
//                         Wrap(
//                           spacing: 10,
//                           runSpacing: 10,
//                           children: _bhkOptions
//                               .map(
//                                 (b) => _SelectChip(
//                                   label: b,
//                                   selected: _selectedBhk == b,
//                                   onTap: () => setState(() => _selectedBhk = b),
//                                 ),
//                               )
//                               .toList(),
//                         ),
//                         const SizedBox(height: 24),

//                         // ── purpose ───────────────────────────
//                         _FieldLabel('PROJECT INTENT'),
//                         const SizedBox(height: 10),
//                         Wrap(
//                           spacing: 10,
//                           children: _purposeOptions
//                               .map(
//                                 (p) => _SelectChip(
//                                   label: p,
//                                   selected: _selectedPurpose == p,
//                                   onTap: () =>
//                                       setState(() => _selectedPurpose = p),
//                                 ),
//                               )
//                               .toList(),
//                         ),
//                         const SizedBox(height: 32),

//                         // ── client info (stacked, mobile-safe) ──
//                         Text(
//                           'CLIENT INFORMATION',
//                           style: TextStyle(
//                             fontSize: 12,
//                             fontWeight: FontWeight.w700,
//                             color: const Color(0xFF5B89FF),
//                             letterSpacing: 0.5,
//                           ),
//                         ),
//                         const SizedBox(height: 12),
//                         _FieldLabel('CLIENT NAME'),
//                         const SizedBox(height: 6),
//                         TextField(
//                           controller: _clientNameCtrl,
//                           decoration: _inputDeco(hint: 'Client Name'),
//                         ),
//                         const SizedBox(height: 12),
//                         _FieldLabel('PHONE NUMBER'),
//                         const SizedBox(height: 6),
//                         TextField(
//                           controller: _phoneCtrl,
//                           keyboardType: TextInputType.phone,
//                           decoration: _inputDeco(hint: 'Phone Number'),
//                         ),
//                         const SizedBox(height: 12),
//                         _FieldLabel('EMAIL ADDRESS'),
//                         const SizedBox(height: 6),
//                         TextField(
//                           controller: _emailCtrl,
//                           keyboardType: TextInputType.emailAddress,
//                           decoration: _inputDeco(hint: 'Client Email'),
//                         ),
//                         const SizedBox(height: 24),

//                         // ── project context (stacked) ───────────
//                         Text(
//                           'PROJECT CONTEXT',
//                           style: TextStyle(
//                             fontSize: 12,
//                             fontWeight: FontWeight.w700,
//                             color: const Color(0xFF7C3AED),
//                             letterSpacing: 0.5,
//                           ),
//                         ),
//                         const SizedBox(height: 12),
//                         _FieldLabel('PROJECT/SITE NAME'),
//                         const SizedBox(height: 6),
//                         TextField(
//                           controller: _projectNameCtrl,
//                           decoration: _inputDeco(hint: 'Project Name'),
//                         ),
//                         const SizedBox(height: 12),
//                         _FieldLabel('SITE LOCATION'),
//                         const SizedBox(height: 6),
//                         TextField(
//                           controller: _siteLocationCtrl,
//                           decoration: _inputDeco(hint: ''),
//                         ),
//                         const SizedBox(height: 12),
//                         _FieldLabel('QUOTE REFERENCE'),
//                         const SizedBox(height: 6),
//                         Container(
//                           width: double.infinity,
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 14,
//                             vertical: 14,
//                           ),
//                           decoration: BoxDecoration(
//                             color: const Color(0xFFF8FAFF),
//                             borderRadius: BorderRadius.circular(8),
//                             border: Border.all(color: const Color(0xFFE2E8F0)),
//                           ),
//                           child: Text(
//                             widget.quote['quoteNo'] ?? '—',
//                             style: const TextStyle(
//                               fontSize: 14,
//                               color: Color(0xFF343D49),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(height: 32),

//                         // ── next button ───────────────────────
//                         Align(
//                           alignment: Alignment.centerRight,
//                           child: ElevatedButton(
//                             onPressed: _saving ? null : _next,
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: const Color(0xFF1A1A2E),
//                               foregroundColor: Colors.white,
//                               padding: const EdgeInsets.symmetric(
//                                 horizontal: 28,
//                                 vertical: 14,
//                               ),
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(10),
//                               ),
//                             ),
//                             child: _saving
//                                 ? const SizedBox(
//                                     width: 18,
//                                     height: 18,
//                                     child: CircularProgressIndicator(
//                                       strokeWidth: 2,
//                                       color: Colors.white,
//                                     ),
//                                   )
//                                 : const Row(
//                                     mainAxisSize: MainAxisSize.min,
//                                     children: [
//                                       Text(
//                                         'STEP 2',
//                                         style: TextStyle(
//                                           fontWeight: FontWeight.w700,
//                                           fontSize: 13,
//                                           letterSpacing: 0.5,
//                                         ),
//                                       ),
//                                       SizedBox(width: 6),
//                                       Icon(Icons.chevron_right, size: 18),
//                                     ],
//                                   ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── rename dialog ──────────────────────────────────────────
//   void _showRenameDialog() {
//     final ctrl = TextEditingController(
//       text: widget.quote['mainQuoteName'] ?? '',
//     );
//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         title: const Text(
//           'Rename Quote',
//           style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
//         ),
//         content: TextField(
//           controller: ctrl,
//           autofocus: true,
//           decoration: _inputDeco(hint: 'Quote name'),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               await PreSalesQuoteAPIs.updateMainQuoteName(
//                 quoteId: widget.quote['_id'].toString(),
//                 mainQuoteName: ctrl.text.trim(),
//               );
//               if (mounted) Navigator.pop(context);
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: const Color(0xFF5B89FF),
//             ),
//             child: const Text('Save', style: TextStyle(color: Colors.white)),
//           ),
//         ],
//       ),
//     );
//   }

//   InputDecoration _inputDeco({required String hint}) => InputDecoration(
//     hintText: hint,
//     hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
//     contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
//     border: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(8),
//       borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
//     ),
//     enabledBorder: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(8),
//       borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
//     ),
//     focusedBorder: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(8),
//       borderSide: const BorderSide(color: Color(0xFF5B89FF), width: 1.5),
//     ),
//     filled: true,
//     fillColor: Colors.white,
//   );
// }

// // ── helpers ────────────────────────────────────────────────────
// class _FieldLabel extends StatelessWidget {
//   final String text;
//   const _FieldLabel(this.text);

//   @override
//   Widget build(BuildContext context) => Text(
//     text,
//     style: const TextStyle(
//       fontSize: 11,
//       fontWeight: FontWeight.w600,
//       letterSpacing: 0.6,
//       color: Color(0xFF64748B),
//     ),
//   );
// }

// class _SelectChip extends StatelessWidget {
//   final String label;
//   final bool selected;
//   final VoidCallback onTap;

//   const _SelectChip({
//     required this.label,
//     required this.selected,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 150),
//         padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//         decoration: BoxDecoration(
//           color: selected ? const Color(0xFF5B89FF) : Colors.white,
//           borderRadius: BorderRadius.circular(10),
//           border: Border.all(
//             color: selected ? const Color(0xFF5B89FF) : const Color(0xFFE2E8F0),
//             width: 1.5,
//           ),
//         ),
//         child: Text(
//           label,
//           style: TextStyle(
//             fontSize: 13,
//             fontWeight: FontWeight.w600,
//             color: selected ? Colors.white : const Color(0xFF343D49),
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vertical_living/services/quote/presalesquote.dart';
import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/quote_stepper_header.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'quote_step2_screen.dart';

class QuoteStep1Screen extends StatefulWidget {
  final Map<String, dynamic> quote;
  final String organizationId;

  const QuoteStep1Screen({
    super.key,
    required this.quote,
    required this.organizationId,
  });

  @override
  State<QuoteStep1Screen> createState() => _QuoteStep1ScreenState();
}

class _QuoteStep1ScreenState extends State<QuoteStep1Screen> {
  // ── controllers ────────────────────────────────────────────
  final _areaCtrl = TextEditingController();
  final _clientNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _projectNameCtrl = TextEditingController();
  final _siteLocationCtrl = TextEditingController();

  String _selectedBhk = '';
  String _selectedPurpose = '';
  bool _saving = false;

  static const _bhkOptions = ['1 BHK', '2 BHK', '3 BHK', '4 BHK', 'Villa'];
  static const _purposeOptions = ['Move In', 'Rent Out', 'Renovate'];

  @override
  void initState() {
    super.initState();
    _prefill();
  }

  void _prefill() {
    final q = widget.quote;
    _areaCtrl.text = (q['carpetArea'] ?? '').toString();
    _selectedBhk = q['bhk'] ?? '';
    _selectedPurpose = q['purpose'] ?? '';

    final client = _asMap(q['clientData']);
    _clientNameCtrl.text = client['clientName'] ?? q['mainQuoteName'] ?? '';
    // Backend stores the phone number under "whatsapp", not "phoneNumber".
    _phoneCtrl.text = client['whatsapp'] ?? '';
    _emailCtrl.text = client['email'] ?? '';

    final project = _asMap(q['projectDetails']);
    _projectNameCtrl.text = project['projectName'] ?? q['mainQuoteName'] ?? '';
    // Backend stores the site location under clientData.location, not
    // projectDetails.siteLocation.
    _siteLocationCtrl.text =
        (client['location'] as String?) ??
        (project['siteLocation'] as String?) ??
        '';
  }

  /// projectDetails may come back as a real Map, a JSON-encoded String,
  /// or null/garbage from older buggy saves — handle all three safely.
  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    if (value is String && value.isNotEmpty) {
      try {
        final decoded = jsonDecode(value);
        if (decoded is Map<String, dynamic>) return decoded;
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
      } catch (_) {
        // Not valid JSON (e.g. an old Dart .toString() dump) — ignore.
      }
    }
    return {};
  }

  @override
  void dispose() {
    _areaCtrl.dispose();
    _clientNameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _projectNameCtrl.dispose();
    _siteLocationCtrl.dispose();
    super.dispose();
  }

  // ── save & proceed ─────────────────────────────────────────
  Future<void> _next() async {
    if (_selectedBhk.isEmpty) {
      _snack('Please select a BHK type');
      return;
    }
    setState(() => _saving = true);
    try {
      final updated = await PreSalesQuoteAPIs.updateQuote(
        quoteId: widget.quote['_id'].toString(),
        organizationId: widget.organizationId,
        carpetArea: num.tryParse(_areaCtrl.text) ?? 0,
        bhk: _selectedBhk,
        purpose: _selectedPurpose,
        clientData: {
          'clientName': _clientNameCtrl.text.trim(),
          'whatsapp': _phoneCtrl.text.trim(),
          'email': _emailCtrl.text.trim(),
          'location': _siteLocationCtrl.text.trim(),
        },
        projectDetails: jsonEncode({
          'projectName': _projectNameCtrl.text.trim(),
          'siteLocation': _siteLocationCtrl.text.trim(),
        }),
        config: const {}, // TEMP DEBUG: testing if backend needs this field
      );

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => QuoteStep2Screen(
            quote: {...widget.quote, ...updated},
            organizationId: widget.organizationId,
          ),
        ),
      );
    } catch (e) {
      _snack('Failed to save: $e', isError: true);
    } finally {
      setState(() => _saving = false);
    }
  }

  void _snack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red[700] : AppColors.accentBlue,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ── build ──────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      body: Column(
        children: [
          QuoteStepperHeader(
            quote: widget.quote,
            currentStep: 1,
            onBack: () => Navigator.pop(context),
            onRename: _showRenameDialog,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.bgSurface,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── area ──────────────────────────────
                        _FieldLabel('TOTAL AREA (SQFT)'),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _areaCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: _inputDeco(hint: ''),
                        ),
                        const SizedBox(height: 24),

                        // ── BHK ───────────────────────────────
                        _FieldLabel('BHK'),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: _bhkOptions
                              .map(
                                (b) => _SelectChip(
                                  label: b,
                                  selected: _selectedBhk == b,
                                  onTap: () => setState(() => _selectedBhk = b),
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 24),

                        // ── purpose ───────────────────────────
                        _FieldLabel('PROJECT INTENT'),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          children: _purposeOptions
                              .map(
                                (p) => _SelectChip(
                                  label: p,
                                  selected: _selectedPurpose == p,
                                  onTap: () =>
                                      setState(() => _selectedPurpose = p),
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 28),
                        Divider(
                          color: AppColors.textMuted.withOpacity(0.2),
                          height: 1,
                        ),
                        const SizedBox(height: 24),

                        // ── client info (stacked, mobile-safe) ──
                        Text(
                          'CLIENT INFORMATION',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.accentBlue,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _FieldLabel('CLIENT NAME'),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _clientNameCtrl,
                          decoration: _inputDeco(hint: 'Client Name'),
                        ),
                        const SizedBox(height: 12),
                        _FieldLabel('PHONE NUMBER'),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _phoneCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: _inputDeco(hint: 'Phone Number'),
                        ),
                        const SizedBox(height: 12),
                        _FieldLabel('EMAIL ADDRESS'),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: _inputDeco(hint: 'Client Email'),
                        ),
                        const SizedBox(height: 24),

                        // ── project context (stacked) ───────────
                        Text(
                          'PROJECT CONTEXT',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.accentBlue,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _FieldLabel('PROJECT/SITE NAME'),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _projectNameCtrl,
                          decoration: _inputDeco(hint: 'Project Name'),
                        ),
                        const SizedBox(height: 12),
                        _FieldLabel('SITE LOCATION'),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _siteLocationCtrl,
                          decoration: _inputDeco(hint: ''),
                        ),
                        const SizedBox(height: 12),
                        _FieldLabel('QUOTE REFERENCE'),
                        const SizedBox(height: 6),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.bgCard,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.textMuted.withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            widget.quote['quoteNo'] ?? '—',
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),

                        // ── next button ───────────────────────
                        Align(
                          alignment: Alignment.centerRight,
                          child: ElevatedButton(
                            onPressed: _saving ? null : _next,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.accentBlue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 28,
                                vertical: 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: _saving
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
                                        'STEP 2',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                      SizedBox(width: 6),
                                      Icon(Icons.chevron_right, size: 18),
                                    ],
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── rename dialog ──────────────────────────────────────────
  void _showRenameDialog() {
    final ctrl = TextEditingController(
      text: widget.quote['mainQuoteName'] ?? '',
    );
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text(
          'Rename Quote',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: _inputDeco(hint: 'Quote name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await PreSalesQuoteAPIs.updateMainQuoteName(
                quoteId: widget.quote['_id'].toString(),
                mainQuoteName: ctrl.text.trim(),
              );
              if (mounted) Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentBlue,
            ),
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDeco({required String hint}) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: AppColors.textMuted.withOpacity(0.3)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: AppColors.textMuted.withOpacity(0.3)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.accentBlue, width: 1.5),
    ),
    filled: true,
    fillColor: AppColors.bgSurface,
  );
}

// ── helpers ────────────────────────────────────────────────────
class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.6,
      color: AppColors.textSecond,
    ),
  );
}

class _SelectChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SelectChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.accentBlue : AppColors.bgSurface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? AppColors.accentBlue
                : AppColors.textMuted.withOpacity(0.3),
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
