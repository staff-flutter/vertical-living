// import 'package:flutter/material.dart';
// import 'package:vertical_living/services/quote/presalesquote.dart';
// import 'quote_step1_screen.dart';

// class PreSalesQuotesScreen extends StatefulWidget {
//   final String organizationId;
//   const PreSalesQuotesScreen({super.key, required this.organizationId});

//   @override
//   State<PreSalesQuotesScreen> createState() => _PreSalesQuotesScreenState();
// }

// class _PreSalesQuotesScreenState extends State<PreSalesQuotesScreen> {
//   // ── state ──────────────────────────────────────────────────
//   List<dynamic> _quotes = [];
//   bool _loading = true;
//   String _search = '';
//   DateTime? _startDate;
//   DateTime? _endDate;
//   int _page = 1;
//   int _total = 0;
//   final int _limit = 15;
//   final _searchCtrl = TextEditingController();

//   @override
//   void initState() {
//     super.initState();
//     _load();
//   }

//   @override
//   void dispose() {
//     _searchCtrl.dispose();
//     super.dispose();
//   }

//   // ── data ───────────────────────────────────────────────────
//   Future<void> _load({bool reset = false}) async {
//     if (reset) {
//       setState(() {
//         _page = 1;
//         _quotes = [];
//       });
//     }
//     setState(() => _loading = true);
//     try {
//       final res = await PreSalesQuoteAPIs.getAllQuotes(
//         organizationId: widget.organizationId,
//         search: _search.isEmpty ? null : _search,
//         page: _page,
//         limit: _limit,
//         startDate: _startDate?.toIso8601String().split('T').first,
//         endDate: _endDate?.toIso8601String().split('T').first,
//       );
//       setState(() {
//         _quotes = res['quotes'] ?? [];
//         _total = res['total'] ?? 0;
//       });
//     } catch (e) {
//       _showSnack('Failed to load quotes: $e', isError: true);
//     } finally {
//       setState(() => _loading = false);
//     }
//   }

//   Future<void> _delete(String quoteId, String quoteName) async {
//     final confirm = await _showConfirmDialog(
//       'Delete "$quoteName"?',
//       'This action cannot be undone.',
//     );
//     if (!confirm) return;
//     final ok = await PreSalesQuoteAPIs.deleteQuote(quoteId);
//     if (ok) {
//       _showSnack('Quote deleted');
//       _load(reset: true);
//     } else {
//       _showSnack('Failed to delete quote', isError: true);
//     }
//   }

//   Future<void> _clone(String quoteId) async {
//     try {
//       await PreSalesQuoteAPIs.cloneQuote(quoteId: quoteId);
//       _showSnack('Quote cloned successfully');
//       _load(reset: true);
//     } catch (e) {
//       _showSnack('Failed to clone: $e', isError: true);
//     }
//   }

//   // ── create flow ────────────────────────────────────────────
//   void _showCreateDialog() {
//     final ctrl = TextEditingController();
//     showDialog(
//       context: context,
//       builder: (_) => _CreateQuoteDialog(
//         onConfirm: (name) async {
//           try {
//             final res = await PreSalesQuoteAPIs.createMainQuote(
//               organizationId: widget.organizationId,
//               mainQuoteName: name,
//             );
//             if (!mounted) return;
//             Navigator.pop(context);
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (_) => QuoteStep1Screen(
//                   quote: res,
//                   organizationId: widget.organizationId,
//                 ),
//               ),
//             ).then((_) => _load(reset: true));
//           } catch (e) {
//             Navigator.pop(context);
//             _showSnack('Failed to create: $e', isError: true);
//           }
//         },
//       ),
//     );
//   }

//   // ── date picker ────────────────────────────────────────────
//   Future<void> _pickDate(bool isStart) async {
//     final picked = await showDatePicker(
//       context: context,
//       initialDate: DateTime.now(),
//       firstDate: DateTime(2020),
//       lastDate: DateTime(2030),
//       builder: (ctx, child) => Theme(
//         data: Theme.of(ctx).copyWith(
//           colorScheme: const ColorScheme.light(primary: Color(0xFF5B89FF)),
//         ),
//         child: child!,
//       ),
//     );
//     if (picked != null) {
//       setState(() => isStart ? _startDate = picked : _endDate = picked);
//       _load(reset: true);
//     }
//   }

//   // ── helpers ────────────────────────────────────────────────
//   void _showSnack(String msg, {bool isError = false}) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(msg),
//         backgroundColor: isError ? Colors.red[700] : const Color(0xFF5B89FF),
//         behavior: SnackBarBehavior.floating,
//       ),
//     );
//   }

//   Future<bool> _showConfirmDialog(String title, String body) async {
//     return await showDialog<bool>(
//           context: context,
//           builder: (_) => AlertDialog(
//             title: Text(
//               title,
//               style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
//             ),
//             content: Text(body),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(context, false),
//                 child: const Text('Cancel'),
//               ),
//               TextButton(
//                 onPressed: () => Navigator.pop(context, true),
//                 child: const Text(
//                   'Delete',
//                   style: TextStyle(color: Colors.red),
//                 ),
//               ),
//             ],
//           ),
//         ) ??
//         false;
//   }

//   String _formatDate(dynamic raw) {
//     if (raw == null) return '';
//     try {
//       final dt = DateTime.parse(raw.toString());
//       return '${dt.day}-${dt.month}-${dt.year}';
//     } catch (_) {
//       return raw.toString();
//     }
//   }

//   String _formatAmount(dynamic v) {
//     if (v == null) return '₹0';
//     final n = num.tryParse(v.toString()) ?? 0;
//     if (n >= 100000) {
//       return '₹${(n / 100000).toStringAsFixed(2)}L';
//     }
//     // Indian comma formatting (simple)
//     final s = n.toInt().toString();
//     if (s.length <= 3) return '₹$s';
//     final last3 = s.substring(s.length - 3);
//     final rest = s.substring(0, s.length - 3);
//     final formatted = rest.replaceAllMapped(
//       RegExp(r'(\d{1,2})(?=(\d{2})+$)'),
//       (m) => '${m[1]},',
//     );
//     return '₹$formatted,$last3';
//   }

//   // ── build ──────────────────────────────────────────────────
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8FAFC),
//       body: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _Header(onCreateTap: _showCreateDialog),
//           Expanded(
//             child: Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // ── left filter panel ───────────────────────
//                 _FilterPanel(
//                   searchCtrl: _searchCtrl,
//                   startDate: _startDate,
//                   endDate: _endDate,
//                   onSearchChanged: (v) {
//                     _search = v;
//                     _load(reset: true);
//                   },
//                   onStartDateTap: () => _pickDate(true),
//                   onEndDateTap: () => _pickDate(false),
//                   onClearDates: () {
//                     setState(() {
//                       _startDate = null;
//                       _endDate = null;
//                     });
//                     _load(reset: true);
//                   },
//                 ),
//                 // ── main table ──────────────────────────────
//                 Expanded(
//                   child: Container(
//                     margin: const EdgeInsets.all(16),
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(12),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black.withOpacity(0.04),
//                           blurRadius: 12,
//                           offset: const Offset(0, 2),
//                         ),
//                       ],
//                     ),
//                     child: Column(
//                       children: [
//                         _TableHeader(),
//                         Expanded(
//                           child: _loading
//                               ? const Center(
//                                   child: CircularProgressIndicator(
//                                     color: Color(0xFF5B89FF),
//                                   ),
//                                 )
//                               : _quotes.isEmpty
//                               ? _EmptyState(onCreateTap: _showCreateDialog)
//                               : ListView.separated(
//                                   itemCount: _quotes.length,
//                                   separatorBuilder: (_, __) => const Divider(
//                                     height: 1,
//                                     thickness: 1,
//                                     color: Color(0xFFF1F5FF),
//                                   ),
//                                   itemBuilder: (_, i) {
//                                     final q = _quotes[i];
//                                     return _QuoteRow(
//                                       index: i + 1,
//                                       quoteNo: q['quoteNo'] ?? '—',
//                                       quoteName: q['mainQuoteName'] ?? '—',
//                                       createdAt: _formatDate(q['createdAt']),
//                                       area: '${q['carpetArea'] ?? 0} sqft',
//                                       amount: _formatAmount(q['totalAmount']),
//                                       onTap: () => Navigator.push(
//                                         context,
//                                         MaterialPageRoute(
//                                           builder: (_) => QuoteStep1Screen(
//                                             quote: q,
//                                             organizationId:
//                                                 widget.organizationId,
//                                           ),
//                                         ),
//                                       ).then((_) => _load(reset: true)),
//                                       onClone: () =>
//                                           _clone(q['_id'].toString()),
//                                       onDelete: () => _delete(
//                                         q['_id'].toString(),
//                                         q['mainQuoteName'] ?? '',
//                                       ),
//                                     );
//                                   },
//                                 ),
//                         ),
//                         // pagination
//                         if (!_loading && _quotes.isNotEmpty)
//                           _Pagination(
//                             page: _page,
//                             limit: _limit,
//                             total: _total,
//                             onPrev: _page > 1
//                                 ? () {
//                                     setState(() => _page--);
//                                     _load();
//                                   }
//                                 : null,
//                             onNext: _page * _limit < _total
//                                 ? () {
//                                     setState(() => _page++);
//                                     _load();
//                                   }
//                                 : null,
//                           ),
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

// // ─────────────────────────────────────────────────────────────
// //  Sub-widgets
// // ─────────────────────────────────────────────────────────────

// class _Header extends StatelessWidget {
//   final VoidCallback onCreateTap;
//   const _Header({required this.onCreateTap});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: Colors.white,
//       padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
//       child: Row(
//         children: [
//           const Icon(
//             Icons.description_outlined,
//             color: Color(0xFF5B89FF),
//             size: 28,
//           ),
//           const SizedBox(width: 12),
//           const Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'Pre-Sales Quotations',
//                   style: TextStyle(
//                     fontSize: 22,
//                     fontWeight: FontWeight.w700,
//                     color: Color(0xFF343D49),
//                   ),
//                 ),
//                 SizedBox(height: 2),
//                 Text(
//                   'Generate and manage initial technical audits and client estimations',
//                   style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
//                 ),
//               ],
//             ),
//           ),
//           IconButton(
//             onPressed: () {},
//             icon: const Icon(Icons.lightbulb_outline, color: Color(0xFF5B89FF)),
//           ),
//           const SizedBox(width: 8),
//           ElevatedButton.icon(
//             onPressed: onCreateTap,
//             icon: const Icon(Icons.add, size: 18),
//             label: const Text('Create Quote'),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: const Color(0xFF5B89FF),
//               foregroundColor: Colors.white,
//               padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               textStyle: const TextStyle(
//                 fontWeight: FontWeight.w600,
//                 fontSize: 14,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _FilterPanel extends StatelessWidget {
//   final TextEditingController searchCtrl;
//   final DateTime? startDate;
//   final DateTime? endDate;
//   final ValueChanged<String> onSearchChanged;
//   final VoidCallback onStartDateTap;
//   final VoidCallback onEndDateTap;
//   final VoidCallback onClearDates;

//   const _FilterPanel({
//     required this.searchCtrl,
//     required this.startDate,
//     required this.endDate,
//     required this.onSearchChanged,
//     required this.onStartDateTap,
//     required this.onEndDateTap,
//     required this.onClearDates,
//   });

//   String _label(DateTime? d) {
//     if (d == null) return 'dd-mm-yyyy';
//     return '${d.day.toString().padLeft(2, '0')}-'
//         '${d.month.toString().padLeft(2, '0')}-${d.year}';
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: 220,
//       margin: const EdgeInsets.only(left: 16, top: 16, bottom: 16),
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 12,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               const Icon(Icons.filter_list, color: Color(0xFF5B89FF), size: 18),
//               const SizedBox(width: 6),
//               const Text(
//                 'Filters',
//                 style: TextStyle(
//                   fontWeight: FontWeight.w600,
//                   fontSize: 15,
//                   color: Color(0xFF343D49),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 20),
//           const Text(
//             'Search',
//             style: TextStyle(
//               fontSize: 12,
//               fontWeight: FontWeight.w500,
//               color: Color(0xFF343D49),
//             ),
//           ),
//           const SizedBox(height: 8),
//           TextField(
//             controller: searchCtrl,
//             onChanged: onSearchChanged,
//             style: const TextStyle(fontSize: 13),
//             decoration: InputDecoration(
//               hintText: 'Search Client Name, No',
//               hintStyle: const TextStyle(
//                 color: Color(0xFF94A3B8),
//                 fontSize: 13,
//               ),
//               contentPadding: const EdgeInsets.symmetric(
//                 horizontal: 12,
//                 vertical: 10,
//               ),
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(8),
//                 borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
//               ),
//               enabledBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(8),
//                 borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
//               ),
//               focusedBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(8),
//                 borderSide: const BorderSide(color: Color(0xFF5B89FF)),
//               ),
//               filled: true,
//               fillColor: const Color(0xFFF8FAFF),
//             ),
//           ),
//           const SizedBox(height: 20),
//           Row(
//             children: [
//               const Text(
//                 'Date Range',
//                 style: TextStyle(
//                   fontSize: 12,
//                   fontWeight: FontWeight.w500,
//                   color: Color(0xFF343D49),
//                 ),
//               ),
//               const Spacer(),
//               if (startDate != null || endDate != null)
//                 GestureDetector(
//                   onTap: onClearDates,
//                   child: const Text(
//                     'Clear',
//                     style: TextStyle(
//                       fontSize: 11,
//                       color: Color(0xFF5B89FF),
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//                 ),
//             ],
//           ),
//           const SizedBox(height: 8),
//           _DateButton(label: _label(startDate), onTap: onStartDateTap),
//           const SizedBox(height: 8),
//           _DateButton(label: _label(endDate), onTap: onEndDateTap),
//         ],
//       ),
//     );
//   }
// }

// class _DateButton extends StatelessWidget {
//   final String label;
//   final VoidCallback onTap;
//   const _DateButton({required this.label, required this.onTap});

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//         decoration: BoxDecoration(
//           color: const Color(0xFFF8FAFF),
//           borderRadius: BorderRadius.circular(8),
//           border: Border.all(color: const Color(0xFFE2E8F0)),
//         ),
//         child: Row(
//           children: [
//             Expanded(
//               child: Text(
//                 label,
//                 style: TextStyle(
//                   fontSize: 13,
//                   color: label == 'dd-mm-yyyy'
//                       ? const Color(0xFF94A3B8)
//                       : const Color(0xFF343D49),
//                 ),
//               ),
//             ),
//             const Icon(
//               Icons.calendar_today_outlined,
//               size: 14,
//               color: Color(0xFF64748B),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _TableHeader extends StatelessWidget {
//   const _TableHeader();

//   @override
//   Widget build(BuildContext context) {
//     const style = TextStyle(
//       fontSize: 11,
//       fontWeight: FontWeight.w600,
//       color: Color(0xFF64748B),
//       letterSpacing: 0.5,
//     );
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//       decoration: const BoxDecoration(
//         color: Color(0xFFF1F5FF),
//         borderRadius: BorderRadius.only(
//           topLeft: Radius.circular(12),
//           topRight: Radius.circular(12),
//         ),
//       ),
//       child: Row(
//         children: const [
//           SizedBox(width: 36, child: Text('#', style: style)),
//           SizedBox(width: 110, child: Text('QUOTE NO', style: style)),
//           Expanded(child: Text('QUOTE NAME', style: style)),
//           SizedBox(
//             width: 100,
//             child: Text(
//               'AREA (SQFT)',
//               style: style,
//               textAlign: TextAlign.center,
//             ),
//           ),
//           SizedBox(
//             width: 110,
//             child: Text('AMOUNT', style: style, textAlign: TextAlign.right),
//           ),
//           SizedBox(
//             width: 80,
//             child: Text('ACTION', style: style, textAlign: TextAlign.center),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _QuoteRow extends StatelessWidget {
//   final int index;
//   final String quoteNo;
//   final String quoteName;
//   final String createdAt;
//   final String area;
//   final String amount;
//   final VoidCallback onTap;
//   final VoidCallback onClone;
//   final VoidCallback onDelete;

//   const _QuoteRow({
//     required this.index,
//     required this.quoteNo,
//     required this.quoteName,
//     required this.createdAt,
//     required this.area,
//     required this.amount,
//     required this.onTap,
//     required this.onClone,
//     required this.onDelete,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return InkWell(
//       onTap: onTap,
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//         child: Row(
//           children: [
//             SizedBox(
//               width: 36,
//               child: Text(
//                 '$index',
//                 style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
//               ),
//             ),
//             SizedBox(
//               width: 110,
//               child: Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFFF1F5FF),
//                   borderRadius: BorderRadius.circular(6),
//                   border: Border.all(
//                     color: const Color(0xFF5B89FF).withOpacity(0.3),
//                   ),
//                 ),
//                 child: Text(
//                   quoteNo,
//                   style: const TextStyle(
//                     fontSize: 11,
//                     fontWeight: FontWeight.w600,
//                     color: Color(0xFF5B89FF),
//                   ),
//                 ),
//               ),
//             ),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     quoteName,
//                     style: const TextStyle(
//                       fontSize: 14,
//                       fontWeight: FontWeight.w500,
//                       color: Color(0xFF343D49),
//                     ),
//                   ),
//                   if (createdAt.isNotEmpty)
//                     Text(
//                       'Created: $createdAt',
//                       style: const TextStyle(
//                         fontSize: 11,
//                         color: Color(0xFF94A3B8),
//                       ),
//                     ),
//                 ],
//               ),
//             ),
//             SizedBox(
//               width: 100,
//               child: Text(
//                 area,
//                 textAlign: TextAlign.center,
//                 style: const TextStyle(fontSize: 13, color: Color(0xFF343D49)),
//               ),
//             ),
//             SizedBox(
//               width: 110,
//               child: Text(
//                 amount,
//                 textAlign: TextAlign.right,
//                 style: const TextStyle(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w600,
//                   color: Color(0xFF343D49),
//                 ),
//               ),
//             ),
//             SizedBox(
//               width: 80,
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   _ActionBtn(
//                     icon: Icons.copy_outlined,
//                     color: const Color(0xFF5B89FF),
//                     bgColor: const Color(0xFFEEF3FF),
//                     onTap: onClone,
//                   ),
//                   const SizedBox(width: 6),
//                   _ActionBtn(
//                     icon: Icons.delete_outline,
//                     color: Colors.white,
//                     bgColor: Colors.red,
//                     onTap: onDelete,
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _ActionBtn extends StatelessWidget {
//   final IconData icon;
//   final Color color;
//   final Color bgColor;
//   final VoidCallback onTap;
//   const _ActionBtn({
//     required this.icon,
//     required this.color,
//     required this.bgColor,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         width: 32,
//         height: 32,
//         decoration: BoxDecoration(
//           color: bgColor,
//           borderRadius: BorderRadius.circular(8),
//         ),
//         child: Icon(icon, size: 16, color: color),
//       ),
//     );
//   }
// }

// class _EmptyState extends StatelessWidget {
//   final VoidCallback onCreateTap;
//   const _EmptyState({required this.onCreateTap});

//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(
//             Icons.description_outlined,
//             size: 56,
//             color: const Color(0xFF5B89FF).withOpacity(0.3),
//           ),
//           const SizedBox(height: 16),
//           const Text(
//             'No quotes yet',
//             style: TextStyle(
//               fontSize: 16,
//               fontWeight: FontWeight.w600,
//               color: Color(0xFF343D49),
//             ),
//           ),
//           const SizedBox(height: 6),
//           const Text(
//             'Create your first pre-sales quote to get started',
//             style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
//           ),
//           const SizedBox(height: 20),
//           ElevatedButton.icon(
//             onPressed: onCreateTap,
//             icon: const Icon(Icons.add, size: 16),
//             label: const Text('Create Quote'),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: const Color(0xFF5B89FF),
//               foregroundColor: Colors.white,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(8),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _Pagination extends StatelessWidget {
//   final int page;
//   final int limit;
//   final int total;
//   final VoidCallback? onPrev;
//   final VoidCallback? onNext;
//   const _Pagination({
//     required this.page,
//     required this.limit,
//     required this.total,
//     this.onPrev,
//     this.onNext,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final start = (page - 1) * limit + 1;
//     final end = (page * limit).clamp(0, total);
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
//       decoration: const BoxDecoration(
//         border: Border(top: BorderSide(color: Color(0xFFF1F5FF))),
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.end,
//         children: [
//           Text(
//             '$start–$end of $total',
//             style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
//           ),
//           const SizedBox(width: 12),
//           IconButton(
//             onPressed: onPrev,
//             icon: const Icon(Icons.chevron_left),
//             iconSize: 20,
//             color: onPrev != null
//                 ? const Color(0xFF5B89FF)
//                 : const Color(0xFFCBD5E1),
//           ),
//           IconButton(
//             onPressed: onNext,
//             icon: const Icon(Icons.chevron_right),
//             iconSize: 20,
//             color: onNext != null
//                 ? const Color(0xFF5B89FF)
//                 : const Color(0xFFCBD5E1),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Create Quote Dialog  (Image 8)
// // ─────────────────────────────────────────────────────────────
// class _CreateQuoteDialog extends StatefulWidget {
//   final Future<void> Function(String name) onConfirm;
//   const _CreateQuoteDialog({required this.onConfirm});

//   @override
//   State<_CreateQuoteDialog> createState() => _CreateQuoteDialogState();
// }

// class _CreateQuoteDialogState extends State<_CreateQuoteDialog> {
//   final _ctrl = TextEditingController();
//   bool _busy = false;

//   @override
//   void dispose() {
//     _ctrl.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Dialog(
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//       child: Padding(
//         padding: const EdgeInsets.all(24),
//         child: SizedBox(
//           width: 380,
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 children: [
//                   Container(
//                     width: 36,
//                     height: 36,
//                     decoration: BoxDecoration(
//                       color: const Color(0xFFEEF3FF),
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     child: const Icon(
//                       Icons.description_outlined,
//                       color: Color(0xFF5B89FF),
//                       size: 20,
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   const Text(
//                     'Pre Sales Quote',
//                     style: TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.w700,
//                       color: Color(0xFF343D49),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 24),
//               const Text(
//                 'QUOTE NAME',
//                 style: TextStyle(
//                   fontSize: 11,
//                   fontWeight: FontWeight.w600,
//                   letterSpacing: 0.8,
//                   color: Color(0xFF64748B),
//                 ),
//               ),
//               const SizedBox(height: 8),
//               TextField(
//                 controller: _ctrl,
//                 autofocus: true,
//                 style: const TextStyle(fontSize: 14),
//                 decoration: InputDecoration(
//                   hintText: 'e.g. Apartment 402 Pre Sales Quote',
//                   hintStyle: const TextStyle(
//                     color: Color(0xFF94A3B8),
//                     fontSize: 13,
//                   ),
//                   contentPadding: const EdgeInsets.symmetric(
//                     horizontal: 14,
//                     vertical: 14,
//                   ),
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(10),
//                     borderSide: const BorderSide(color: Color(0xFF5B89FF)),
//                   ),
//                   enabledBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(10),
//                     borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
//                   ),
//                   focusedBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(10),
//                     borderSide: const BorderSide(
//                       color: Color(0xFF5B89FF),
//                       width: 2,
//                     ),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 24),
//               Row(
//                 children: [
//                   Expanded(
//                     child: OutlinedButton(
//                       onPressed: _busy ? null : () => Navigator.pop(context),
//                       style: OutlinedButton.styleFrom(
//                         padding: const EdgeInsets.symmetric(vertical: 14),
//                         side: const BorderSide(color: Color(0xFFE2E8F0)),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                       ),
//                       child: const Text(
//                         'Cancel',
//                         style: TextStyle(
//                           color: Color(0xFF5B89FF),
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: ElevatedButton(
//                       onPressed: _busy || _ctrl.text.trim().isEmpty
//                           ? null
//                           : () async {
//                               setState(() => _busy = true);
//                               await widget.onConfirm(_ctrl.text.trim());
//                               setState(() => _busy = false);
//                             },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: const Color(0xFF5B89FF),
//                         foregroundColor: Colors.white,
//                         padding: const EdgeInsets.symmetric(vertical: 14),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                         disabledBackgroundColor: const Color(
//                           0xFF5B89FF,
//                         ).withOpacity(0.4),
//                       ),
//                       child: _busy
//                           ? const SizedBox(
//                               width: 18,
//                               height: 18,
//                               child: CircularProgressIndicator(
//                                 strokeWidth: 2,
//                                 color: Colors.white,
//                               ),
//                             )
//                           : const Text(
//                               'Create & Configure',
//                               style: TextStyle(fontWeight: FontWeight.w600),
//                             ),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:vertical_living/services/quote/presalesquote.dart';
import 'quote_step1_screen.dart';

class PreSalesQuotesScreen extends StatefulWidget {
  final String organizationId;
  const PreSalesQuotesScreen({super.key, required this.organizationId});

  @override
  State<PreSalesQuotesScreen> createState() => _PreSalesQuotesScreenState();
}

class _PreSalesQuotesScreenState extends State<PreSalesQuotesScreen> {
  // ── state ──────────────────────────────────────────────────
  List<dynamic> _quotes = [];
  bool _loading = true;
  bool _filtersOpen = false;
  String _search = '';
  DateTime? _startDate;
  DateTime? _endDate;
  int _page = 1;
  int _total = 0;
  final int _limit = 15;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // ── data ───────────────────────────────────────────────────
  Future<void> _load({bool reset = false}) async {
    if (reset) {
      setState(() {
        _page = 1;
        _quotes = [];
      });
    }
    setState(() => _loading = true);
    try {
      final res = await PreSalesQuoteAPIs.getAllQuotes(
        organizationId: widget.organizationId,
        search: _search.isEmpty ? null : _search,
        page: _page,
        limit: _limit,
        startDate: _startDate?.toIso8601String().split('T').first,
        endDate: _endDate?.toIso8601String().split('T').first,
      );
      setState(() {
        _quotes = res['quotes'] ?? [];
        _total = res['total'] ?? 0;
      });
    } catch (e) {
      _showSnack('Failed to load quotes: $e', isError: true);
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _delete(String quoteId, String quoteName) async {
    final confirm = await _showConfirmDialog(
      'Delete "$quoteName"?',
      'This action cannot be undone.',
    );
    if (!confirm) return;
    final ok = await PreSalesQuoteAPIs.deleteQuote(quoteId);
    if (ok) {
      _showSnack('Quote deleted');
      _load(reset: true);
    } else {
      _showSnack('Failed to delete quote', isError: true);
    }
  }

  Future<void> _clone(String quoteId) async {
    try {
      await PreSalesQuoteAPIs.cloneQuote(quoteId: quoteId);
      _showSnack('Quote cloned successfully');
      _load(reset: true);
    } catch (e) {
      _showSnack('Failed to clone: $e', isError: true);
    }
  }

  // ── create flow ────────────────────────────────────────────
  void _showCreateDialog() {
    showDialog(
      context: context,
      builder: (_) => _CreateQuoteDialog(
        onConfirm: (name) async {
          try {
            final res = await PreSalesQuoteAPIs.createMainQuote(
              organizationId: widget.organizationId,
              mainQuoteName: name,
            );
            if (!mounted) return;
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => QuoteStep1Screen(
                  quote: res,
                  organizationId: widget.organizationId,
                ),
              ),
            ).then((_) => _load(reset: true));
          } catch (e) {
            Navigator.pop(context);
            _showSnack('Failed to create: $e', isError: true);
          }
        },
      ),
    );
  }

  // ── date picker ────────────────────────────────────────────
  Future<void> _pickDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: Color(0xFF5B89FF)),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => isStart ? _startDate = picked : _endDate = picked);
      _load(reset: true);
    }
  }

  // ── helpers ────────────────────────────────────────────────
  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red[700] : const Color(0xFF5B89FF),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<bool> _showConfirmDialog(String title, String body) async {
    return await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            content: Text(body),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text(
                  'Delete',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        ) ??
        false;
  }

  String _formatDate(dynamic raw) {
    if (raw == null) return '';
    try {
      final dt = DateTime.parse(raw.toString());
      return '${dt.day}-${dt.month}-${dt.year}';
    } catch (_) {
      return raw.toString();
    }
  }

  String _formatAmount(dynamic v) {
    if (v == null) return '₹0';
    final n = num.tryParse(v.toString()) ?? 0;
    final s = n.toInt().toString();
    if (s.length <= 3) return '₹$s';
    final last3 = s.substring(s.length - 3);
    final rest = s.substring(0, s.length - 3);
    final formatted = rest.replaceAllMapped(
      RegExp(r'(\d{1,2})(?=(\d{2})+$)'),
      (m) => '${m[1]},',
    );
    return '₹$formatted,$last3';
  }

  bool get _hasActiveFilters =>
      _search.isNotEmpty || _startDate != null || _endDate != null;

  // ── build ──────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: RefreshIndicator(
          color: const Color(0xFF5B89FF),
          onRefresh: () => _load(reset: true),
          child: CustomScrollView(
            slivers: [
              // ── header ───────────────────────────────────
              SliverToBoxAdapter(
                child: _Header(onCreateTap: _showCreateDialog),
              ),

              // ── collapsible filter bar ──────────────────
              SliverToBoxAdapter(
                child: _FilterBar(
                  isOpen: _filtersOpen,
                  hasActiveFilters: _hasActiveFilters,
                  onToggle: () => setState(() => _filtersOpen = !_filtersOpen),
                  searchCtrl: _searchCtrl,
                  startDate: _startDate,
                  endDate: _endDate,
                  onSearchChanged: (v) {
                    _search = v;
                    _load(reset: true);
                  },
                  onStartDateTap: () => _pickDate(true),
                  onEndDateTap: () => _pickDate(false),
                  onClearDates: () {
                    setState(() {
                      _startDate = null;
                      _endDate = null;
                      _search = '';
                      _searchCtrl.clear();
                    });
                    _load(reset: true);
                  },
                ),
              ),

              // ── content ──────────────────────────────────
              if (_loading)
                const SliverFillRemaining(
                  child: Center(
                    child: CircularProgressIndicator(color: Color(0xFF5B89FF)),
                  ),
                )
              else if (_quotes.isEmpty)
                SliverFillRemaining(
                  child: _EmptyState(onCreateTap: _showCreateDialog),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, i) {
                      final q = _quotes[i];
                      return _QuoteCard(
                        index: i + 1,
                        quoteNo: q['quoteNo'] ?? '—',
                        quoteName: q['mainQuoteName'] ?? '—',
                        createdAt: _formatDate(q['createdAt']),
                        area: '${q['carpetArea'] ?? 0} sqft',
                        amount: _formatAmount(q['totalAmount']),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => QuoteStep1Screen(
                              quote: q,
                              organizationId: widget.organizationId,
                            ),
                          ),
                        ).then((_) => _load(reset: true)),
                        onClone: () => _clone(q['_id'].toString()),
                        onDelete: () => _delete(
                          q['_id'].toString(),
                          q['mainQuoteName'] ?? '',
                        ),
                      );
                    }, childCount: _quotes.length),
                  ),
                ),

              // ── pagination ───────────────────────────────
              if (!_loading && _quotes.isNotEmpty)
                SliverToBoxAdapter(
                  child: _Pagination(
                    page: _page,
                    limit: _limit,
                    total: _total,
                    onPrev: _page > 1
                        ? () {
                            setState(() => _page--);
                            _load();
                          }
                        : null,
                    onNext: _page * _limit < _total
                        ? () {
                            setState(() => _page++);
                            _load();
                          }
                        : null,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Header
// ─────────────────────────────────────────────────────────────
class _Header extends StatelessWidget {
  final VoidCallback onCreateTap;
  const _Header({required this.onCreateTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF3FF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.description_outlined,
                  color: Color(0xFF5B89FF),
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Pre-Sales Quotations',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF343D49),
                  ),
                ),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(
                  Icons.lightbulb_outline,
                  color: Color(0xFF5B89FF),
                  size: 22,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Generate and manage initial technical audits and client estimations',
            style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onCreateTap,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Create Quote'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5B89FF),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Collapsible Filter Bar (replaces side panel on mobile)
// ─────────────────────────────────────────────────────────────
class _FilterBar extends StatelessWidget {
  final bool isOpen;
  final bool hasActiveFilters;
  final VoidCallback onToggle;
  final TextEditingController searchCtrl;
  final DateTime? startDate;
  final DateTime? endDate;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onStartDateTap;
  final VoidCallback onEndDateTap;
  final VoidCallback onClearDates;

  const _FilterBar({
    required this.isOpen,
    required this.hasActiveFilters,
    required this.onToggle,
    required this.searchCtrl,
    required this.startDate,
    required this.endDate,
    required this.onSearchChanged,
    required this.onStartDateTap,
    required this.onEndDateTap,
    required this.onClearDates,
  });

  String _label(DateTime? d) {
    if (d == null) return 'dd-mm-yyyy';
    return '${d.day.toString().padLeft(2, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // toggle row
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const Icon(
                    Icons.filter_list,
                    color: Color(0xFF5B89FF),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Filters',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: Color(0xFF343D49),
                    ),
                  ),
                  if (hasActiveFilters) ...[
                    const SizedBox(width: 8),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFF5B89FF),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                  const Spacer(),
                  AnimatedRotation(
                    turns: isOpen ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(
                      Icons.keyboard_arrow_down,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // expandable content
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 200),
            crossFadeState: isOpen
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            firstChild: Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(height: 1, color: Color(0xFFF1F5FF)),
                  const SizedBox(height: 14),
                  const Text(
                    'Search',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF343D49),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: searchCtrl,
                    onChanged: onSearchChanged,
                    style: const TextStyle(fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Search Client Name, No',
                      hintStyle: const TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 13,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFF5B89FF)),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF8FAFF),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Text(
                        'Date Range',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF343D49),
                        ),
                      ),
                      const Spacer(),
                      if (startDate != null || endDate != null)
                        GestureDetector(
                          onTap: onClearDates,
                          child: const Text(
                            'Clear',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF5B89FF),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _DateButton(
                          label: _label(startDate),
                          onTap: onStartDateTap,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _DateButton(
                          label: _label(endDate),
                          onTap: onEndDateTap,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            secondChild: const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _DateButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _DateButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFF),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: label == 'dd-mm-yyyy'
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF343D49),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(
              Icons.calendar_today_outlined,
              size: 13,
              color: Color(0xFF64748B),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Quote Card  (replaces table row on mobile)
// ─────────────────────────────────────────────────────────────
class _QuoteCard extends StatelessWidget {
  final int index;
  final String quoteNo;
  final String quoteName;
  final String createdAt;
  final String area;
  final String amount;
  final VoidCallback onTap;
  final VoidCallback onClone;
  final VoidCallback onDelete;

  const _QuoteCard({
    required this.index,
    required this.quoteNo,
    required this.quoteName,
    required this.createdAt,
    required this.area,
    required this.amount,
    required this.onTap,
    required this.onClone,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // top row: quote no badge + actions
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5FF),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: const Color(0xFF5B89FF).withOpacity(0.3),
                      ),
                    ),
                    child: Text(
                      quoteNo,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF5B89FF),
                      ),
                    ),
                  ),
                  const Spacer(),
                  _ActionBtn(
                    icon: Icons.copy_outlined,
                    color: const Color(0xFF5B89FF),
                    bgColor: const Color(0xFFEEF3FF),
                    onTap: onClone,
                  ),
                  const SizedBox(width: 8),
                  _ActionBtn(
                    icon: Icons.delete_outline,
                    color: Colors.white,
                    bgColor: Colors.red,
                    onTap: onDelete,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // quote name + created date
              Text(
                quoteName,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF343D49),
                ),
              ),
              if (createdAt.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  'Created: $createdAt',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              const Divider(height: 1, color: Color(0xFFF1F5FF)),
              const SizedBox(height: 10),
              // area + amount row
              Row(
                children: [
                  Expanded(
                    child: _StatChip(
                      label: 'AREA',
                      value: area,
                      icon: Icons.straighten,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatChip(
                      label: 'AMOUNT',
                      value: amount,
                      icon: Icons.currency_rupee,
                      valueColor: const Color(0xFF343D49),
                      bold: true,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? valueColor;
  final bool bold;

  const _StatChip({
    required this.label,
    required this.value,
    required this.icon,
    this.valueColor,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              color: Color(0xFF94A3B8),
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              color: valueColor ?? const Color(0xFF343D49),
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color bgColor;
  final VoidCallback onTap;
  const _ActionBtn({
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Empty state
// ─────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final VoidCallback onCreateTap;
  const _EmptyState({required this.onCreateTap});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.description_outlined,
              size: 56,
              color: const Color(0xFF5B89FF).withOpacity(0.3),
            ),
            const SizedBox(height: 16),
            const Text(
              'No quotes yet',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF343D49),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Create your first pre-sales quote to get started',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onCreateTap,
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Create Quote'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5B89FF),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Pagination
// ─────────────────────────────────────────────────────────────
class _Pagination extends StatelessWidget {
  final int page;
  final int limit;
  final int total;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;
  const _Pagination({
    required this.page,
    required this.limit,
    required this.total,
    this.onPrev,
    this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final start = total == 0 ? 0 : (page - 1) * limit + 1;
    final end = (page * limit).clamp(0, total);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$start–$end of $total',
            style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
          ),
          Row(
            children: [
              IconButton(
                onPressed: onPrev,
                icon: const Icon(Icons.chevron_left),
                iconSize: 20,
                color: onPrev != null
                    ? const Color(0xFF5B89FF)
                    : const Color(0xFFCBD5E1),
              ),
              IconButton(
                onPressed: onNext,
                icon: const Icon(Icons.chevron_right),
                iconSize: 20,
                color: onNext != null
                    ? const Color(0xFF5B89FF)
                    : const Color(0xFFCBD5E1),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Create Quote Dialog
// ─────────────────────────────────────────────────────────────
class _CreateQuoteDialog extends StatefulWidget {
  final Future<void> Function(String name) onConfirm;
  const _CreateQuoteDialog({required this.onConfirm});

  @override
  State<_CreateQuoteDialog> createState() => _CreateQuoteDialogState();
}

class _CreateQuoteDialogState extends State<_CreateQuoteDialog> {
  final _ctrl = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF3FF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.description_outlined,
                    color: Color(0xFF5B89FF),
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Pre Sales Quote',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF343D49),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              'QUOTE NAME',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _ctrl,
              autofocus: true,
              style: const TextStyle(fontSize: 14),
              decoration: InputDecoration(
                hintText: 'e.g. Apartment 402 Pre Sales Quote',
                hintStyle: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 12.5,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: Color(0xFF5B89FF),
                    width: 2,
                  ),
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _busy ? null : () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      side: const BorderSide(color: Color(0xFFE2E8F0)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        color: Color(0xFF5B89FF),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _busy || _ctrl.text.trim().isEmpty
                        ? null
                        : () async {
                            setState(() => _busy = true);
                            await widget.onConfirm(_ctrl.text.trim());
                            if (mounted) setState(() => _busy = false);
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5B89FF),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      disabledBackgroundColor: const Color(
                        0xFF5B89FF,
                      ).withOpacity(0.4),
                    ),
                    child: _busy
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Create',
                            style: TextStyle(fontWeight: FontWeight.w600),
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
