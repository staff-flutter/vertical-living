// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';

// import 'package:vertical_living/services/quote/client_quote_apis.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/clientquotedetails.dart';

// class ClientQuotesPage extends StatefulWidget {
//   final String organizationId;
//   const ClientQuotesPage({super.key, required this.organizationId});

//   @override
//   State<ClientQuotesPage> createState() => _ClientQuotesPageState();
// }

// class _ClientQuotesPageState extends State<ClientQuotesPage> {
//   final TextEditingController _searchCtrl = TextEditingController();

//   List<dynamic> _all = [];
//   List<dynamic> _filtered = [];
//   bool _isLoading = true;
//   String? _error;

//   String _selectedType = 'All Type';
//   String? _selectedProjectId;
//   String? _selectedProjectLabel;
//   DateTime? _fromDate;
//   DateTime? _toDate;
//   List<Map<String, String>> _projects = [];

//   static const _kError = Color(0xFFEF4444);
//   static const _kSuccess = Color(0xFF22C55E);
//   static const _kDivider = Color(0xFFE2E8F0);

//   static const List<String> _quoteTypes = [
//     'All Type',
//     'BASIC',
//     'DETAILED',
//     'TYPE2',
//     'TYPE3',
//     'TYPE4',
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _fetchQuotes();
//     _searchCtrl.addListener(_applyFilters);
//   }

//   @override
//   void dispose() {
//     _searchCtrl.dispose();
//     super.dispose();
//   }

//   Future<void> _fetchQuotes() async {
//     setState(() {
//       _isLoading = true;
//       _error = null;
//     });
//     try {
//       final res = await ClientQuoteApis.getAllClientQuotes(
//         widget.organizationId,
//         projectId: _selectedProjectId,
//       );
//       final data = res['data'] as List<dynamic>? ?? [];

//       final projectMap = <String, String>{};
//       for (final q in data) {
//         final pid = q['projectId']?['_id']?.toString() ?? '';
//         final pname = q['projectId']?['projectName']?.toString() ?? 'Unknown';
//         if (pid.isNotEmpty) projectMap[pid] = pname;
//       }
//       setState(() {
//         _all = data;
//         _projects = projectMap.entries
//             .map((e) => {'id': e.key, 'name': e.value})
//             .toList();
//         _isLoading = false;
//       });
//       _applyFilters();
//     } catch (e) {
//       setState(() {
//         _error = e.toString();
//         _isLoading = false;
//       });
//     }
//   }

//   void _applyFilters() {
//     final q = _searchCtrl.text.toLowerCase().trim();
//     setState(() {
//       _filtered = _all.where((item) {
//         // ── correct field names ──
//         final qNo = (item['quoteNo'] ?? '').toString().toLowerCase();
//         final qName = (item['mainQuoteName'] ?? '').toString().toLowerCase();
//         final matchSearch = q.isEmpty || qNo.contains(q) || qName.contains(q);

//         final type = (item['quoteType'] ?? '').toString().toUpperCase();
//         final matchType = _selectedType == 'All Type' || type == _selectedType;

//         final pid = item['projectId']?['_id']?.toString() ?? '';
//         final matchProj =
//             _selectedProjectId == null || pid == _selectedProjectId;

//         bool matchDate = true;
//         final createdRaw = item['createdAt']?.toString() ?? '';
//         if ((_fromDate != null || _toDate != null) && createdRaw.isNotEmpty) {
//           try {
//             final dt = DateTime.parse(createdRaw);
//             if (_fromDate != null && dt.isBefore(_fromDate!)) matchDate = false;
//             if (_toDate != null &&
//                 dt.isAfter(_toDate!.add(const Duration(days: 1))))
//               matchDate = false;
//           } catch (_) {}
//         }
//         return matchSearch && matchType && matchProj && matchDate;
//       }).toList();
//     });
//   }

//   void _clearFilters() {
//     _searchCtrl.clear();
//     setState(() {
//       _selectedType = 'All Type';
//       _selectedProjectId = null;
//       _selectedProjectLabel = null;
//       _fromDate = null;
//       _toDate = null;
//     });
//     _applyFilters();
//   }

//   bool get _hasFilters =>
//       _selectedType != 'All Type' ||
//       _selectedProjectId != null ||
//       _fromDate != null ||
//       _toDate != null;

//   Future<void> _deleteQuote(String quoteId) async {
//     final ok = await showDialog<bool>(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         backgroundColor: AppColors.bgSurface,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
//         title: const Text(
//           'Delete Quote',
//           style: TextStyle(
//             color: AppColors.textPrimary,
//             fontSize: 16,
//             fontWeight: FontWeight.w700,
//           ),
//         ),
//         content: const Text(
//           'Are you sure you want to delete this quote? This cannot be undone.',
//           style: TextStyle(
//             color: AppColors.textSecond,
//             fontSize: 13,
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
//               backgroundColor: _kError,
//               elevation: 0,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(8),
//               ),
//             ),
//             child: const Text(
//               'Delete',
//               style: TextStyle(
//                 color: Colors.white,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//     if (ok != true) return;
//     try {
//       await ClientQuoteApis.deleteQuote(quoteId);
//       _fetchQuotes();
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: const Text('Quote deleted'),
//             backgroundColor: _kSuccess,
//             behavior: SnackBarBehavior.floating,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(8),
//             ),
//           ),
//         );
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Error: $e'),
//             backgroundColor: _kError,
//             behavior: SnackBarBehavior.floating,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(8),
//             ),
//           ),
//         );
//       }
//     }
//   }

//   void _showFiltersSheet() {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (_) => _FiltersSheet(
//         quoteTypes: _quoteTypes,
//         selectedQuoteType: _selectedType,
//         projects: _projects,
//         selectedProjectId: _selectedProjectId,
//         fromDate: _fromDate,
//         toDate: _toDate,
//         onApply: (type, projId, projLabel, from, to) {
//           setState(() {
//             _selectedType = type;
//             _selectedProjectId = projId;
//             _selectedProjectLabel = projLabel;
//             _fromDate = from;
//             _toDate = to;
//           });
//           _applyFilters();
//           Navigator.pop(context);
//         },
//         onClear: () {
//           _clearFilters();
//           Navigator.pop(context);
//         },
//       ),
//     );
//   }

//   String _formatDate(String? raw) {
//     if (raw == null || raw.isEmpty) return '—';
//     try {
//       return DateFormat(
//         'd-M-yyyy | hh:mm a',
//       ).format(DateTime.parse(raw).toLocal());
//     } catch (_) {
//       return raw;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.bgMain,
//       appBar: AppBar(
//         backgroundColor: AppColors.bgSurface,
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
//           color: AppColors.textPrimary,
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: const Row(
//           children: [
//             Icon(
//               Icons.description_outlined,
//               color: AppColors.accentBlue,
//               size: 20,
//             ),
//             SizedBox(width: 8),
//             Text(
//               'Quotes for Clients',
//               style: TextStyle(
//                 color: AppColors.textPrimary,
//                 fontSize: 16,
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//           ],
//         ),
//         bottom: const PreferredSize(
//           preferredSize: Size.fromHeight(1),
//           child: Divider(height: 1, color: _kDivider),
//         ),
//       ),
//       body: Column(
//         children: [
//           _buildSearchBar(),
//           if (_hasFilters) _buildActiveChips(),
//           Expanded(child: _buildBody()),
//         ],
//       ),
//     );
//   }

//   Widget _buildSearchBar() {
//     return Container(
//       color: AppColors.bgSurface,
//       padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
//       child: Row(
//         children: [
//           Expanded(
//             child: Container(
//               height: 44,
//               decoration: BoxDecoration(
//                 color: AppColors.bgMain,
//                 borderRadius: BorderRadius.circular(10),
//                 border: Border.all(color: _kDivider),
//               ),
//               child: TextField(
//                 controller: _searchCtrl,
//                 style: const TextStyle(
//                   color: AppColors.textPrimary,
//                   fontSize: 14,
//                 ),
//                 decoration: InputDecoration(
//                   hintText: 'Search quote no, name…',
//                   hintStyle: const TextStyle(
//                     color: AppColors.textMuted,
//                     fontSize: 13,
//                   ),
//                   prefixIcon: const Icon(
//                     Icons.search_rounded,
//                     color: AppColors.textMuted,
//                     size: 18,
//                   ),
//                   suffixIcon: _searchCtrl.text.isNotEmpty
//                       ? IconButton(
//                           icon: const Icon(
//                             Icons.close_rounded,
//                             size: 16,
//                             color: AppColors.textMuted,
//                           ),
//                           onPressed: () {
//                             _searchCtrl.clear();
//                             _applyFilters();
//                           },
//                         )
//                       : null,
//                   border: InputBorder.none,
//                   contentPadding: const EdgeInsets.symmetric(vertical: 13),
//                 ),
//               ),
//             ),
//           ),
//           const SizedBox(width: 10),
//           GestureDetector(
//             onTap: _showFiltersSheet,
//             child: Container(
//               width: 44,
//               height: 44,
//               decoration: BoxDecoration(
//                 color: _hasFilters ? AppColors.accentBlue : AppColors.bgMain,
//                 borderRadius: BorderRadius.circular(10),
//                 border: Border.all(
//                   color: _hasFilters ? AppColors.accentBlue : _kDivider,
//                 ),
//               ),
//               child: Stack(
//                 alignment: Alignment.center,
//                 children: [
//                   Icon(
//                     Icons.tune_rounded,
//                     color: _hasFilters ? Colors.white : AppColors.textSecond,
//                     size: 20,
//                   ),
//                   if (_hasFilters)
//                     Positioned(
//                       top: 8,
//                       right: 8,
//                       child: Container(
//                         width: 7,
//                         height: 7,
//                         decoration: const BoxDecoration(
//                           color: Color(0xFFFBBF24),
//                           shape: BoxShape.circle,
//                         ),
//                       ),
//                     ),
//                 ],
//               ),
//             ),
//           ),
//           const SizedBox(width: 8),
//           GestureDetector(
//             onTap: _fetchQuotes,
//             child: Container(
//               width: 44,
//               height: 44,
//               decoration: BoxDecoration(
//                 color: AppColors.bgMain,
//                 borderRadius: BorderRadius.circular(10),
//                 border: Border.all(color: _kDivider),
//               ),
//               child: const Icon(
//                 Icons.refresh_rounded,
//                 color: AppColors.textSecond,
//                 size: 20,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildActiveChips() {
//     return Container(
//       color: AppColors.bgSurface,
//       padding: const EdgeInsets.only(left: 16, right: 8, bottom: 10),
//       child: Row(
//         children: [
//           Expanded(
//             child: Wrap(
//               spacing: 6,
//               runSpacing: 4,
//               children: [
//                 if (_selectedType != 'All Type')
//                   _chip(_selectedType, () {
//                     setState(() => _selectedType = 'All Type');
//                     _applyFilters();
//                   }),
//                 if (_selectedProjectLabel != null)
//                   _chip(_selectedProjectLabel!, () {
//                     setState(() {
//                       _selectedProjectId = null;
//                       _selectedProjectLabel = null;
//                     });
//                     _applyFilters();
//                   }),
//                 if (_fromDate != null)
//                   _chip('From: ${DateFormat('d MMM').format(_fromDate!)}', () {
//                     setState(() => _fromDate = null);
//                     _applyFilters();
//                   }),
//                 if (_toDate != null)
//                   _chip('To: ${DateFormat('d MMM').format(_toDate!)}', () {
//                     setState(() => _toDate = null);
//                     _applyFilters();
//                   }),
//               ],
//             ),
//           ),
//           TextButton(
//             onPressed: _clearFilters,
//             style: TextButton.styleFrom(
//               padding: const EdgeInsets.symmetric(horizontal: 8),
//             ),
//             child: const Text(
//               'Clear all',
//               style: TextStyle(
//                 color: AppColors.accentBlue,
//                 fontSize: 12,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _chip(String label, VoidCallback onRemove) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
//       decoration: BoxDecoration(
//         color: AppColors.bgItem,
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(color: AppColors.borderColor.withOpacity(0.3)),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Text(
//             label,
//             style: const TextStyle(
//               color: AppColors.accentBlue,
//               fontSize: 11,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//           const SizedBox(width: 4),
//           GestureDetector(
//             onTap: onRemove,
//             child: const Icon(
//               Icons.close_rounded,
//               size: 13,
//               color: AppColors.accentBlue,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildBody() {
//     if (_isLoading) {
//       return const Center(
//         child: CircularProgressIndicator(color: AppColors.accentBlue),
//       );
//     }
//     if (_error != null) {
//       return Center(
//         child: Padding(
//           padding: const EdgeInsets.all(32),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               const Icon(Icons.error_outline_rounded, color: _kError, size: 48),
//               const SizedBox(height: 12),
//               const Text(
//                 'Something went wrong',
//                 style: TextStyle(
//                   color: AppColors.textPrimary,
//                   fontSize: 15,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//               const SizedBox(height: 6),
//               Text(
//                 _error!,
//                 style: const TextStyle(
//                   color: AppColors.textSecond,
//                   fontSize: 12,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 18),
//               ElevatedButton(
//                 onPressed: _fetchQuotes,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: AppColors.accentBlue,
//                   elevation: 0,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(8),
//                   ),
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
//     if (_filtered.isEmpty) {
//       return const Center(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(
//               Icons.description_outlined,
//               color: AppColors.textMuted,
//               size: 52,
//             ),
//             SizedBox(height: 12),
//             Text(
//               'No quotes found',
//               style: TextStyle(
//                 color: AppColors.textPrimary,
//                 fontSize: 15,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//             SizedBox(height: 4),
//             Text(
//               'Try adjusting your search or filters',
//               style: TextStyle(color: AppColors.textSecond, fontSize: 13),
//             ),
//           ],
//         ),
//       );
//     }
//     return RefreshIndicator(
//       onRefresh: _fetchQuotes,
//       color: AppColors.accentBlue,
//       child: ListView.separated(
//         padding: const EdgeInsets.all(16),
//         itemCount: _filtered.length,
//         separatorBuilder: (_, __) => const SizedBox(height: 12),
//         itemBuilder: (_, i) {
//           final item = _filtered[i];
//           return _QuoteCard(
//             quote: item,
//             formatDate: _formatDate,
//             onView: () => Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (_) => ClientQuoteDetailPage(
//                   organizationId: widget.organizationId,
//                   // ── use _id of the variant doc, not the nested quoteId ──
//                   quoteId: item['_id']?.toString() ?? '',
//                   quoteName:
//                       item['mainQuoteName']?.toString() ?? 'Quote Detail',
//                   quoteNo: item['quoteNo']?.toString() ?? '',
//                 ),
//               ),
//             ).then((_) => _fetchQuotes()),
//             onDelete: () => _deleteQuote(item['_id']?.toString() ?? ''),
//           );
//         },
//       ),
//     );
//   }
// }

// // ─── Quote Card ────────────────────────────────────────────────────────────────

// class _QuoteCard extends StatelessWidget {
//   final dynamic quote;
//   final String Function(String?) formatDate;
//   final VoidCallback onView;
//   final VoidCallback onDelete;

//   static const _kError = Color(0xFFEF4444);
//   static const _kSuccess = Color(0xFF22C55E);
//   static const _kDivider = Color(0xFFE2E8F0);

//   const _QuoteCard({
//     required this.quote,
//     required this.formatDate,
//     required this.onView,
//     required this.onDelete,
//   });

//   String _formatCurrency(dynamic val) {
//     if (val == null) return '₹0';
//     final n = double.tryParse(val.toString()) ?? 0;
//     return NumberFormat.currency(
//       locale: 'en_IN',
//       symbol: '₹',
//       decimalDigits: 0,
//     ).format(n);
//   }

//   @override
//   Widget build(BuildContext context) {
//     // ── correct field mapping ──────────────────────────────────────────────
//     final quoteName = quote['mainQuoteName']?.toString() ?? 'Unnamed Quote';
//     final quoteNo = quote['quoteNo']?.toString() ?? '—';
//     final projectName = quote['projectId']?['projectName']?.toString() ?? '—';
//     final quoteType = (quote['quoteType'] ?? 'BASIC').toString().toUpperCase();
//     final quoteCategory = (quote['quoteCategory'] ?? '').toString();
//     final internalRef = quote['quoteId']?['quoteNo']?.toString() ?? '—';
//     final brandName = quote['brandName']?.toString() ?? '—';
//     final innerBrand = quote['innerLaminateBrand']?.toString() ?? '—';
//     final outerBrand = quote['outerLaminateBrand']?.toString() ?? '—';
//     final grandTotal = quote['grandTotal'];
//     final createdAt = formatDate(quote['createdAt']?.toString());

//     return Container(
//       decoration: BoxDecoration(
//         color: AppColors.bgSurface,
//         borderRadius: BorderRadius.circular(14),
//         border: const Border(
//           left: BorderSide(color: AppColors.accentBlue, width: 3),
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.accentBlue.withOpacity(0.06),
//             blurRadius: 10,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(14),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // ── Row 1: badges + name + quote no ──────────────────────────
//             Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // type badge
//                 _badge(quoteType, AppColors.accentBlue, AppColors.bgItem),
//                 if (quoteCategory.isNotEmpty) ...[
//                   const SizedBox(width: 5),
//                   _badge(
//                     quoteCategory.toUpperCase(),
//                     AppColors.textMuted,
//                     AppColors.bgMain,
//                   ),
//                 ],
//                 const SizedBox(width: 8),
//                 Expanded(
//                   child: Text(
//                     quoteName,
//                     style: const TextStyle(
//                       color: AppColors.textPrimary,
//                       fontSize: 14,
//                       fontWeight: FontWeight.w700,
//                     ),
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.end,
//                   children: [
//                     const Text(
//                       'QUOTE NO',
//                       style: TextStyle(
//                         color: AppColors.textMuted,
//                         fontSize: 9,
//                         fontWeight: FontWeight.w500,
//                         letterSpacing: 0.3,
//                       ),
//                     ),
//                     Text(
//                       quoteNo,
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

//             const SizedBox(height: 6),

//             // ── Row 2: project name ───────────────────────────────────────
//             Row(
//               children: [
//                 const Icon(
//                   Icons.business_outlined,
//                   size: 12,
//                   color: AppColors.accentBlue,
//                 ),
//                 const SizedBox(width: 4),
//                 Text(
//                   projectName,
//                   style: const TextStyle(
//                     color: AppColors.accentBlue,
//                     fontSize: 12,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ],
//             ),

//             const SizedBox(height: 10),

//             // ── Brand info strip ──────────────────────────────────────────
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
//               decoration: BoxDecoration(
//                 color: AppColors.bgMain,
//                 borderRadius: BorderRadius.circular(8),
//                 border: Border.all(color: _kDivider),
//               ),
//               child: Row(
//                 children: [
//                   Expanded(child: _brandCell('CORE BRAND', brandName)),
//                   _vDivider(),
//                   Expanded(child: _brandCell('INNER LAM', innerBrand)),
//                   _vDivider(),
//                   Expanded(child: _brandCell('OUTER LAM', outerBrand)),
//                 ],
//               ),
//             ),

//             const SizedBox(height: 10),
//             const Divider(height: 1, color: _kDivider),
//             const SizedBox(height: 10),

//             // ── Row 3: internal ref + grand total + created ───────────────
//             Row(
//               crossAxisAlignment: CrossAxisAlignment.end,
//               children: [
//                 // internal ref
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Text(
//                         'INTERNAL REF',
//                         style: TextStyle(
//                           color: AppColors.textMuted,
//                           fontSize: 9,
//                           fontWeight: FontWeight.w500,
//                           letterSpacing: 0.3,
//                         ),
//                       ),
//                       const SizedBox(height: 2),
//                       Text(
//                         internalRef,
//                         style: const TextStyle(
//                           color: AppColors.textPrimary,
//                           fontSize: 13,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 // grand total
//                 if (grandTotal != null) ...[
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.center,
//                     children: [
//                       const Text(
//                         'GRAND TOTAL',
//                         style: TextStyle(
//                           color: AppColors.textMuted,
//                           fontSize: 9,
//                           fontWeight: FontWeight.w500,
//                           letterSpacing: 0.3,
//                         ),
//                       ),
//                       const SizedBox(height: 2),
//                       Text(
//                         _formatCurrency(grandTotal),
//                         style: const TextStyle(
//                           color: _kSuccess,
//                           fontSize: 14,
//                           fontWeight: FontWeight.w800,
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(width: 12),
//                 ],
//                 // created
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.end,
//                   children: [
//                     const Text(
//                       'CREATED',
//                       style: TextStyle(
//                         color: AppColors.textMuted,
//                         fontSize: 9,
//                         fontWeight: FontWeight.w500,
//                         letterSpacing: 0.3,
//                       ),
//                     ),
//                     const SizedBox(height: 2),
//                     Text(
//                       createdAt,
//                       style: const TextStyle(
//                         color: AppColors.textSecond,
//                         fontSize: 11,
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),

//             const SizedBox(height: 12),

//             // ── Action buttons ────────────────────────────────────────────
//             Row(
//               children: [
//                 Expanded(
//                   child: GestureDetector(
//                     onTap: onView,
//                     child: Container(
//                       height: 38,
//                       decoration: BoxDecoration(
//                         color: AppColors.bgItem,
//                         borderRadius: BorderRadius.circular(9),
//                         border: Border.all(
//                           color: AppColors.borderColor.withOpacity(0.3),
//                         ),
//                       ),
//                       child: const Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Icon(
//                             Icons.visibility_outlined,
//                             size: 15,
//                             color: AppColors.accentBlue,
//                           ),
//                           SizedBox(width: 6),
//                           Text(
//                             'View',
//                             style: TextStyle(
//                               color: AppColors.accentBlue,
//                               fontSize: 13,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: GestureDetector(
//                     onTap: onDelete,
//                     child: Container(
//                       height: 38,
//                       decoration: BoxDecoration(
//                         color: _kError.withOpacity(0.06),
//                         borderRadius: BorderRadius.circular(9),
//                         border: Border.all(color: _kError.withOpacity(0.25)),
//                       ),
//                       child: const Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Icon(
//                             Icons.delete_outline_rounded,
//                             size: 15,
//                             color: _kError,
//                           ),
//                           SizedBox(width: 6),
//                           Text(
//                             'Delete',
//                             style: TextStyle(
//                               color: _kError,
//                               fontSize: 13,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                         ],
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

//   // ── helpers ───────────────────────────────────────────────────────────────

//   Widget _badge(String label, Color textColor, Color bgColor) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
//       decoration: BoxDecoration(
//         color: bgColor,
//         borderRadius: BorderRadius.circular(5),
//         border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
//       ),
//       child: Text(
//         label,
//         style: TextStyle(
//           color: textColor,
//           fontSize: 9,
//           fontWeight: FontWeight.w700,
//           letterSpacing: 0.4,
//         ),
//       ),
//     );
//   }

//   Widget _brandCell(String label, String value) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: const TextStyle(
//             color: AppColors.textMuted,
//             fontSize: 8,
//             fontWeight: FontWeight.w600,
//             letterSpacing: 0.3,
//           ),
//         ),
//         const SizedBox(height: 2),
//         Text(
//           value,
//           style: const TextStyle(
//             color: AppColors.textPrimary,
//             fontSize: 11,
//             fontWeight: FontWeight.w500,
//           ),
//           maxLines: 1,
//           overflow: TextOverflow.ellipsis,
//         ),
//       ],
//     );
//   }

//   Widget _vDivider() => Container(
//     width: 1,
//     height: 28,
//     margin: const EdgeInsets.symmetric(horizontal: 8),
//     color: _kDivider,
//   );
// }

// // ─── Filters Bottom Sheet ──────────────────────────────────────────────────────

// class _FiltersSheet extends StatefulWidget {
//   final List<String> quoteTypes;
//   final String selectedQuoteType;
//   final List<Map<String, String>> projects;
//   final String? selectedProjectId;
//   final DateTime? fromDate;
//   final DateTime? toDate;
//   final void Function(String, String?, String?, DateTime?, DateTime?) onApply;
//   final VoidCallback onClear;

//   const _FiltersSheet({
//     required this.quoteTypes,
//     required this.selectedQuoteType,
//     required this.projects,
//     required this.selectedProjectId,
//     required this.fromDate,
//     required this.toDate,
//     required this.onApply,
//     required this.onClear,
//   });

//   @override
//   State<_FiltersSheet> createState() => _FiltersSheetState();
// }

// class _FiltersSheetState extends State<_FiltersSheet> {
//   late String _type;
//   String? _projId;
//   String? _projLabel;
//   DateTime? _from;
//   DateTime? _to;

//   static const _kDivider = Color(0xFFE2E8F0);

//   @override
//   void initState() {
//     super.initState();
//     _type = widget.selectedQuoteType;
//     _projId = widget.selectedProjectId;
//     _from = widget.fromDate;
//     _to = widget.toDate;
//     if (_projId != null) {
//       _projLabel = widget.projects.firstWhere(
//         (p) => p['id'] == _projId,
//         orElse: () => {'name': ''},
//       )['name'];
//     }
//   }

//   Future<void> _pickDate({required bool isFrom}) async {
//     final picked = await showDatePicker(
//       context: context,
//       initialDate: DateTime.now(),
//       firstDate: DateTime(2020),
//       lastDate: DateTime(2030),
//       builder: (ctx, child) => Theme(
//         data: Theme.of(ctx).copyWith(
//           colorScheme: const ColorScheme.light(
//             primary: AppColors.accentBlue,
//             onPrimary: Colors.white,
//           ),
//         ),
//         child: child!,
//       ),
//     );
//     if (picked != null) setState(() => isFrom ? _from = picked : _to = picked);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: const BoxDecoration(
//         color: AppColors.bgSurface,
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       padding: EdgeInsets.only(
//         bottom: MediaQuery.of(context).viewInsets.bottom + 24,
//         top: 16,
//         left: 20,
//         right: 20,
//       ),
//       child: SingleChildScrollView(
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Center(
//               child: Container(
//                 width: 36,
//                 height: 4,
//                 decoration: BoxDecoration(
//                   color: _kDivider,
//                   borderRadius: BorderRadius.circular(2),
//                 ),
//               ),
//             ),
//             const SizedBox(height: 16),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text(
//                   'Filters',
//                   style: TextStyle(
//                     color: AppColors.textPrimary,
//                     fontSize: 18,
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//                 Container(
//                   padding: const EdgeInsets.all(6),
//                   decoration: BoxDecoration(
//                     color: AppColors.bgItem,
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: const Icon(
//                     Icons.tune_rounded,
//                     color: AppColors.accentBlue,
//                     size: 18,
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 22),
//             _label('Quote Type'),
//             const SizedBox(height: 8),
//             _buildDropdown<String>(
//               value: _type,
//               items: widget.quoteTypes,
//               labelOf: (v) => v,
//               onChanged: (v) => setState(() => _type = v!),
//             ),
//             const SizedBox(height: 16),
//             _label('Select Project'),
//             const SizedBox(height: 8),
//             _buildDropdown<String?>(
//               value: _projId,
//               items: [null, ...widget.projects.map((p) => p['id'] as String?)],
//               labelOf: (v) => v == null
//                   ? 'All Projects'
//                   : widget.projects.firstWhere(
//                       (p) => p['id'] == v,
//                       orElse: () => {'name': 'Unknown'},
//                     )['name']!,
//               onChanged: (v) {
//                 setState(() {
//                   _projId = v;
//                   _projLabel = v == null
//                       ? null
//                       : widget.projects.firstWhere(
//                           (p) => p['id'] == v,
//                           orElse: () => {'name': ''},
//                         )['name'];
//                 });
//               },
//             ),
//             const SizedBox(height: 16),
//             _label('Date Range'),
//             const SizedBox(height: 8),
//             Row(
//               children: [
//                 Expanded(
//                   child: _dateTile(
//                     label: 'From',
//                     date: _from,
//                     onTap: () => _pickDate(isFrom: true),
//                     onClear: _from != null
//                         ? () => setState(() => _from = null)
//                         : null,
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: _dateTile(
//                     label: 'To',
//                     date: _to,
//                     onTap: () => _pickDate(isFrom: false),
//                     onClear: _to != null
//                         ? () => setState(() => _to = null)
//                         : null,
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 28),
//             Row(
//               children: [
//                 Expanded(
//                   child: OutlinedButton(
//                     onPressed: widget.onClear,
//                     style: OutlinedButton.styleFrom(
//                       side: const BorderSide(color: _kDivider),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                       padding: const EdgeInsets.symmetric(vertical: 14),
//                     ),
//                     child: const Text(
//                       'Clear All',
//                       style: TextStyle(
//                         color: AppColors.textSecond,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   flex: 2,
//                   child: DecoratedBox(
//                     decoration: BoxDecoration(
//                       gradient: AppColors.gradient,
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     child: ElevatedButton(
//                       onPressed: () => widget.onApply(
//                         _type,
//                         _projId,
//                         _projLabel,
//                         _from,
//                         _to,
//                       ),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.transparent,
//                         shadowColor: Colors.transparent,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                         padding: const EdgeInsets.symmetric(vertical: 14),
//                       ),
//                       child: const Text(
//                         'Apply Filters',
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontWeight: FontWeight.w700,
//                         ),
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

//   Widget _label(String t) => Text(
//     t,
//     style: const TextStyle(
//       color: AppColors.textSecond,
//       fontSize: 12,
//       fontWeight: FontWeight.w600,
//     ),
//   );

//   Widget _buildDropdown<T>({
//     required T value,
//     required List<T> items,
//     required String Function(T) labelOf,
//     required void Function(T?) onChanged,
//   }) {
//     return Container(
//       height: 48,
//       padding: const EdgeInsets.symmetric(horizontal: 12),
//       decoration: BoxDecoration(
//         color: AppColors.bgMain,
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(color: _kDivider),
//       ),
//       child: DropdownButtonHideUnderline(
//         child: DropdownButton<T>(
//           value: value,
//           isExpanded: true,
//           icon: const Icon(
//             Icons.keyboard_arrow_down_rounded,
//             color: AppColors.textSecond,
//             size: 20,
//           ),
//           style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
//           dropdownColor: AppColors.bgSurface,
//           items: items
//               .map(
//                 (e) => DropdownMenuItem<T>(value: e, child: Text(labelOf(e))),
//               )
//               .toList(),
//           onChanged: onChanged,
//         ),
//       ),
//     );
//   }

//   Widget _dateTile({
//     required String label,
//     required DateTime? date,
//     required VoidCallback onTap,
//     VoidCallback? onClear,
//   }) {
//     final fmt = date != null ? DateFormat('d MMM yyyy').format(date) : null;
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         height: 48,
//         padding: const EdgeInsets.symmetric(horizontal: 12),
//         decoration: BoxDecoration(
//           color: AppColors.bgMain,
//           borderRadius: BorderRadius.circular(10),
//           border: Border.all(
//             color: date != null
//                 ? AppColors.borderColor.withOpacity(0.5)
//                 : _kDivider,
//           ),
//         ),
//         child: Row(
//           children: [
//             Icon(
//               Icons.calendar_today_outlined,
//               size: 14,
//               color: date != null ? AppColors.accentBlue : AppColors.textMuted,
//             ),
//             const SizedBox(width: 7),
//             Expanded(
//               child: Text(
//                 fmt ?? label,
//                 style: TextStyle(
//                   color: date != null
//                       ? AppColors.textPrimary
//                       : AppColors.textMuted,
//                   fontSize: 13,
//                 ),
//               ),
//             ),
//             if (onClear != null)
//               GestureDetector(
//                 onTap: onClear,
//                 child: const Icon(
//                   Icons.close_rounded,
//                   size: 14,
//                   color: AppColors.textMuted,
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:vertical_living/services/quote/client_quote_apis.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/clientquotedetails.dart';

class ClientQuotesPage extends StatefulWidget {
  final String organizationId;
  const ClientQuotesPage({super.key, required this.organizationId});

  @override
  State<ClientQuotesPage> createState() => _ClientQuotesPageState();
}

class _ClientQuotesPageState extends State<ClientQuotesPage> {
  final TextEditingController _searchCtrl = TextEditingController();

  List<dynamic> _all = [];
  List<dynamic> _filtered = [];
  bool _isLoading = true;
  String? _error;

  String _selectedType = 'All Type';
  String? _selectedProjectId;
  String? _selectedProjectLabel;
  DateTime? _fromDate;
  DateTime? _toDate;
  List<Map<String, String>> _projects = [];

  static const _kError = Color(0xFFEF4444);
  static const _kSuccess = Color(0xFF22C55E);
  static const _kDivider = Color(0xFFE2E8F0);

  static const List<String> _quoteTypes = [
    'All Type',
    'BASIC',
    'DETAILED',
    'TYPE2',
    'TYPE3',
    'TYPE4',
  ];

  @override
  void initState() {
    super.initState();
    _fetchQuotes();
    _searchCtrl.addListener(_applyFilters);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchQuotes() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final res = await ClientQuoteApis.getAllClientQuotes(
        widget.organizationId,
        projectId: _selectedProjectId,
      );
      final data = res['data'] as List<dynamic>? ?? [];

      final projectMap = <String, String>{};
      for (final q in data) {
        final pid = q['projectId']?['_id']?.toString() ?? '';
        final pname = q['projectId']?['projectName']?.toString() ?? 'Unknown';
        if (pid.isNotEmpty) projectMap[pid] = pname;
      }
      setState(() {
        _all = data;
        _projects = projectMap.entries
            .map((e) => {'id': e.key, 'name': e.value})
            .toList();
        _isLoading = false;
      });
      _applyFilters();
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _applyFilters() {
    final q = _searchCtrl.text.toLowerCase().trim();
    setState(() {
      _filtered = _all.where((item) {
        // ── correct field names ──
        final qNo = (item['quoteNo'] ?? '').toString().toLowerCase();
        final qName = (item['mainQuoteName'] ?? '').toString().toLowerCase();
        final matchSearch = q.isEmpty || qNo.contains(q) || qName.contains(q);

        final type = (item['quoteType'] ?? '').toString().toUpperCase();
        final matchType = _selectedType == 'All Type' || type == _selectedType;

        final pid = item['projectId']?['_id']?.toString() ?? '';
        final matchProj =
            _selectedProjectId == null || pid == _selectedProjectId;

        bool matchDate = true;
        final createdRaw = item['createdAt']?.toString() ?? '';
        if ((_fromDate != null || _toDate != null) && createdRaw.isNotEmpty) {
          try {
            final dt = DateTime.parse(createdRaw);
            if (_fromDate != null && dt.isBefore(_fromDate!)) matchDate = false;
            if (_toDate != null &&
                dt.isAfter(_toDate!.add(const Duration(days: 1))))
              matchDate = false;
          } catch (_) {}
        }
        return matchSearch && matchType && matchProj && matchDate;
      }).toList();
    });
  }

  void _clearFilters() {
    _searchCtrl.clear();
    setState(() {
      _selectedType = 'All Type';
      _selectedProjectId = null;
      _selectedProjectLabel = null;
      _fromDate = null;
      _toDate = null;
    });
    _applyFilters();
  }

  bool get _hasFilters =>
      _selectedType != 'All Type' ||
      _selectedProjectId != null ||
      _fromDate != null ||
      _toDate != null;

  Future<void> _deleteQuote(String quoteId) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text(
          'Delete Quote',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: const Text(
          'Are you sure you want to delete this quote? This cannot be undone.',
          style: TextStyle(
            color: AppColors.textSecond,
            fontSize: 13,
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
              backgroundColor: _kError,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Delete',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ClientQuoteApis.deleteQuote(quoteId);
      _fetchQuotes();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Quote deleted'),
            backgroundColor: _kSuccess,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: _kError,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    }
  }

  void _showFiltersSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _FiltersSheet(
        quoteTypes: _quoteTypes,
        selectedQuoteType: _selectedType,
        projects: _projects,
        selectedProjectId: _selectedProjectId,
        fromDate: _fromDate,
        toDate: _toDate,
        onApply: (type, projId, projLabel, from, to) {
          setState(() {
            _selectedType = type;
            _selectedProjectId = projId;
            _selectedProjectLabel = projLabel;
            _fromDate = from;
            _toDate = to;
          });
          _applyFilters();
          Navigator.pop(context);
        },
        onClear: () {
          _clearFilters();
          Navigator.pop(context);
        },
      ),
    );
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '—';
    try {
      return DateFormat(
        'd-M-yyyy | hh:mm a',
      ).format(DateTime.parse(raw).toLocal());
    } catch (_) {
      return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: AppBar(
        backgroundColor: AppColors.bgSurface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          color: AppColors.textPrimary,
          onPressed: () => Navigator.pop(context),
        ),
        title: const Row(
          children: [
            Icon(
              Icons.description_outlined,
              color: AppColors.accentBlue,
              size: 20,
            ),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Quotes for Clients',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: _kDivider),
        ),
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          if (_hasFilters) _buildActiveChips(),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      color: AppColors.bgSurface,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.bgMain,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _kDivider),
              ),
              child: TextField(
                controller: _searchCtrl,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                ),
                decoration: InputDecoration(
                  hintText: 'Search quote no, name…',
                  hintStyle: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 13,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.textMuted,
                    size: 18,
                  ),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 16,
                            color: AppColors.textMuted,
                          ),
                          onPressed: () {
                            _searchCtrl.clear();
                            _applyFilters();
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 13),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          // refresh button removed; filter button remains
          GestureDetector(
            onTap: _showFiltersSheet,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _hasFilters ? AppColors.accentBlue : AppColors.bgMain,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: _hasFilters ? AppColors.accentBlue : _kDivider,
                ),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    Icons.tune_rounded,
                    color: _hasFilters ? Colors.white : AppColors.textSecond,
                    size: 20,
                  ),
                  if (_hasFilters)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFBBF24),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveChips() {
    return Container(
      color: AppColors.bgSurface,
      padding: const EdgeInsets.only(left: 16, right: 8, bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                if (_selectedType != 'All Type')
                  _chip(_selectedType, () {
                    setState(() => _selectedType = 'All Type');
                    _applyFilters();
                  }),
                if (_selectedProjectLabel != null)
                  _chip(_selectedProjectLabel!, () {
                    setState(() {
                      _selectedProjectId = null;
                      _selectedProjectLabel = null;
                    });
                    _applyFilters();
                  }),
                if (_fromDate != null)
                  _chip('From: ${DateFormat('d MMM').format(_fromDate!)}', () {
                    setState(() => _fromDate = null);
                    _applyFilters();
                  }),
                if (_toDate != null)
                  _chip('To: ${DateFormat('d MMM').format(_toDate!)}', () {
                    setState(() => _toDate = null);
                    _applyFilters();
                  }),
              ],
            ),
          ),
          TextButton(
            onPressed: _clearFilters,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: const Text(
              'Clear all',
              style: TextStyle(
                color: AppColors.accentBlue,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, VoidCallback onRemove) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 140),
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.accentBlue,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(
              Icons.close_rounded,
              size: 13,
              color: AppColors.accentBlue,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.accentBlue),
      );
    }
    if (_error != null) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded, color: _kError, size: 48),
              const SizedBox(height: 12),
              const Text(
                'Something went wrong',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _error!,
                style: const TextStyle(
                  color: AppColors.textSecond,
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: _fetchQuotes,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentBlue,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Retry',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      );
    }
    if (_filtered.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.description_outlined,
                color: AppColors.textMuted,
                size: 52,
              ),
              SizedBox(height: 12),
              Text(
                'No quotes found',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Try adjusting your search or filters',
                style: TextStyle(color: AppColors.textSecond, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _fetchQuotes,
      color: AppColors.accentBlue,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _filtered.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) {
          final item = _filtered[i];
          return _QuoteCard(
            quote: item,
            formatDate: _formatDate,
            onView: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ClientQuoteDetailPage(
                  organizationId: widget.organizationId,
                  // ── use _id of the variant doc, not the nested quoteId ──
                  quoteId: item['_id']?.toString() ?? '',
                  quoteName:
                      item['mainQuoteName']?.toString() ?? 'Quote Detail',
                  quoteNo: item['quoteNo']?.toString() ?? '',
                ),
              ),
            ).then((_) => _fetchQuotes()),
            onDelete: () => _deleteQuote(item['_id']?.toString() ?? ''),
          );
        },
      ),
    );
  }
}

// ─── Quote Card ────────────────────────────────────────────────────────────────

class _QuoteCard extends StatelessWidget {
  final dynamic quote;
  final String Function(String?) formatDate;
  final VoidCallback onView;
  final VoidCallback onDelete;

  static const _kError = Color(0xFFEF4444);
  static const _kDivider = Color(0xFFE2E8F0);

  const _QuoteCard({
    required this.quote,
    required this.formatDate,
    required this.onView,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    // ── correct field mapping ──────────────────────────────────────────────
    final quoteName = quote['mainQuoteName']?.toString() ?? 'Unnamed Quote';
    final quoteNo = quote['quoteNo']?.toString() ?? '—';
    final projectName = quote['projectId']?['projectName']?.toString() ?? '—';
    final quoteType = (quote['quoteType'] ?? 'BASIC').toString().toUpperCase();
    final quoteCategory = (quote['quoteCategory'] ?? '').toString();
    final internalRef = quote['quoteId']?['quoteNo']?.toString() ?? '—';
    final brandName = quote['brandName']?.toString() ?? '—';
    final innerBrand = quote['innerLaminateBrand']?.toString() ?? '—';
    final outerBrand = quote['outerLaminateBrand']?.toString() ?? '—';
    final createdAt = formatDate(quote['createdAt']?.toString());

    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(14),
        border: const Border(
          left: BorderSide(color: AppColors.accentBlue, width: 3),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentBlue.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Row 1: badges + name ───────────────────────────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Flexible(
                  child: Wrap(
                    spacing: 5,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _badge(quoteType, AppColors.accentBlue, AppColors.bgItem),
                      if (quoteCategory.isNotEmpty)
                        _badge(
                          quoteCategory.toUpperCase(),
                          AppColors.textMuted,
                          AppColors.bgMain,
                        ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // ── Quote name ─────────────────────────────────────────────────
            Text(
              quoteName,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: 6),

            // ── Quote No + project name ───────────────────────────────────
            LayoutBuilder(
              builder: (context, constraints) {
                final isNarrow = constraints.maxWidth < 300;
                final projectWidget = Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.business_outlined,
                      size: 12,
                      color: AppColors.accentBlue,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        projectName,
                        style: const TextStyle(
                          color: AppColors.accentBlue,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                );
                final quoteNoWidget = Text(
                  'Quote No: $quoteNo',
                  style: const TextStyle(
                    color: AppColors.textSecond,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                );

                if (isNarrow) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      projectWidget,
                      const SizedBox(height: 4),
                      quoteNoWidget,
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: projectWidget),
                    const SizedBox(width: 8),
                    quoteNoWidget,
                  ],
                );
              },
            ),

            const SizedBox(height: 10),

            // ── Brand info strip ──────────────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.bgMain,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _kDivider),
              ),
              child: Row(
                children: [
                  Expanded(child: _brandCell('CORE BRAND', brandName)),
                  _vDivider(),
                  Expanded(child: _brandCell('INNER LAM', innerBrand)),
                  _vDivider(),
                  Expanded(child: _brandCell('OUTER LAM', outerBrand)),
                ],
              ),
            ),

            const SizedBox(height: 10),
            const Divider(height: 1, color: _kDivider),
            const SizedBox(height: 10),

            // ── Row: internal ref + created ────────────────────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'INTERNAL REF',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 9,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        internalRef,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'CREATED',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 9,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      createdAt,
                      style: const TextStyle(
                        color: AppColors.textSecond,
                        fontSize: 11,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ── Action buttons ────────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: onView,
                    child: Container(
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.bgItem,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(
                          color: AppColors.borderColor.withOpacity(0.3),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.visibility_outlined,
                            size: 15,
                            color: AppColors.accentBlue,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'View',
                            style: TextStyle(
                              color: AppColors.accentBlue,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: onDelete,
                    child: Container(
                      height: 38,
                      decoration: BoxDecoration(
                        color: _kError.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: _kError.withOpacity(0.25)),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.delete_outline_rounded,
                            size: 15,
                            color: _kError,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Delete',
                            style: TextStyle(
                              color: _kError,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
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

  // ── helpers ───────────────────────────────────────────────────────────────

  Widget _badge(String label, Color textColor, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 9,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
    );
  }

  Widget _brandCell(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 8,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _vDivider() => Container(
    width: 1,
    height: 28,
    margin: const EdgeInsets.symmetric(horizontal: 8),
    color: _kDivider,
  );
}

// ─── Filters Bottom Sheet ──────────────────────────────────────────────────────

class _FiltersSheet extends StatefulWidget {
  final List<String> quoteTypes;
  final String selectedQuoteType;
  final List<Map<String, String>> projects;
  final String? selectedProjectId;
  final DateTime? fromDate;
  final DateTime? toDate;
  final void Function(String, String?, String?, DateTime?, DateTime?) onApply;
  final VoidCallback onClear;

  const _FiltersSheet({
    required this.quoteTypes,
    required this.selectedQuoteType,
    required this.projects,
    required this.selectedProjectId,
    required this.fromDate,
    required this.toDate,
    required this.onApply,
    required this.onClear,
  });

  @override
  State<_FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends State<_FiltersSheet> {
  late String _type;
  String? _projId;
  String? _projLabel;
  DateTime? _from;
  DateTime? _to;

  static const _kDivider = Color(0xFFE2E8F0);

  @override
  void initState() {
    super.initState();
    _type = widget.selectedQuoteType;
    _projId = widget.selectedProjectId;
    _from = widget.fromDate;
    _to = widget.toDate;
    if (_projId != null) {
      _projLabel = widget.projects.firstWhere(
        (p) => p['id'] == _projId,
        orElse: () => {'name': ''},
      )['name'];
    }
  }

  Future<void> _pickDate({required bool isFrom}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.accentBlue,
            onPrimary: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => isFrom ? _from = picked : _to = picked);
  }

  int _activeCount() {
    var c = 0;
    if (_type != 'All Type') c++;
    if (_projId != null) c++;
    if (_from != null) c++;
    if (_to != null) c++;
    return c;
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final activeCount = _activeCount();

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: screenHeight * 0.9),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.bgSurface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          top: 16,
          left: 20,
          right: 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _kDivider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.bgItem,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.tune_rounded,
                            color: AppColors.accentBlue,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Flexible(
                          child: Text(
                            'Filters',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (activeCount > 0)
                    TextButton(
                      onPressed: widget.onClear,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                      ),
                      child: Text(
                        'Clear All ($activeCount)',
                        style: const TextStyle(
                          color: AppColors.accentBlue,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 22),
              _label('Search'),
              const SizedBox(height: 8),
              Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: AppColors.bgMain,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _kDivider),
                ),
                child: Row(
                  children: const [
                    Icon(
                      Icons.search_rounded,
                      size: 18,
                      color: AppColors.textMuted,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Search Quote No, Quote Name',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _label('Quote Type'),
              const SizedBox(height: 8),
              _buildDropdown<String>(
                value: _type,
                items: widget.quoteTypes,
                labelOf: (v) => v,
                onChanged: (v) => setState(() => _type = v!),
              ),
              const SizedBox(height: 16),
              _label('Select Project'),
              const SizedBox(height: 8),
              _buildDropdown<String?>(
                value: _projId,
                items: [
                  null,
                  ...widget.projects.map((p) => p['id'] as String?),
                ],
                labelOf: (v) => v == null
                    ? 'All Projects'
                    : widget.projects.firstWhere(
                        (p) => p['id'] == v,
                        orElse: () => {'name': 'Unknown'},
                      )['name']!,
                onChanged: (v) {
                  setState(() {
                    _projId = v;
                    _projLabel = v == null
                        ? null
                        : widget.projects.firstWhere(
                            (p) => p['id'] == v,
                            orElse: () => {'name': ''},
                          )['name'];
                  });
                },
              ),
              const SizedBox(height: 16),
              _label('Date Range'),
              const SizedBox(height: 8),
              LayoutBuilder(
                builder: (context, constraints) {
                  final isNarrow = constraints.maxWidth < 280;
                  final fromTile = _dateTile(
                    label: 'From',
                    date: _from,
                    onTap: () => _pickDate(isFrom: true),
                    onClear: _from != null
                        ? () => setState(() => _from = null)
                        : null,
                  );
                  final toTile = _dateTile(
                    label: 'To',
                    date: _to,
                    onTap: () => _pickDate(isFrom: false),
                    onClear: _to != null
                        ? () => setState(() => _to = null)
                        : null,
                  );
                  if (isNarrow) {
                    return Column(
                      children: [fromTile, const SizedBox(height: 10), toTile],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: fromTile),
                      const SizedBox(width: 10),
                      Expanded(child: toTile),
                    ],
                  );
                },
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ElevatedButton(
                    onPressed: () =>
                        widget.onApply(_type, _projId, _projLabel, _from, _to),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text(
                      'Apply Filters',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String t) => Text(
    t,
    style: const TextStyle(
      color: AppColors.textSecond,
      fontSize: 12,
      fontWeight: FontWeight.w600,
    ),
  );

  Widget _buildDropdown<T>({
    required T value,
    required List<T> items,
    required String Function(T) labelOf,
    required void Function(T?) onChanged,
  }) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.bgMain,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _kDivider),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.textSecond,
            size: 20,
          ),
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
          dropdownColor: AppColors.bgSurface,
          items: items
              .map(
                (e) => DropdownMenuItem<T>(
                  value: e,
                  child: Text(labelOf(e), overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _dateTile({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
    VoidCallback? onClear,
  }) {
    final fmt = date != null ? DateFormat('d MMM yyyy').format(date) : null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.bgMain,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: date != null
                ? AppColors.borderColor.withOpacity(0.5)
                : _kDivider,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 14,
              color: date != null ? AppColors.accentBlue : AppColors.textMuted,
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                fmt ?? label,
                style: TextStyle(
                  color: date != null
                      ? AppColors.textPrimary
                      : AppColors.textMuted,
                  fontSize: 13,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (onClear != null)
              GestureDetector(
                onTap: onClear,
                child: const Icon(
                  Icons.close_rounded,
                  size: 14,
                  color: AppColors.textMuted,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
