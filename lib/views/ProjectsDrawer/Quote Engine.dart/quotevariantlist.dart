// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:vertical_living/services/quote/quote_varient_apis.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/quotevariaantdetails.dart';

// class QuoteVariantListScreen extends StatefulWidget {
//   final String organizationId;

//   const QuoteVariantListScreen({super.key, required this.organizationId});

//   @override
//   State<QuoteVariantListScreen> createState() => _QuoteVariantListScreenState();
// }

// class _QuoteVariantListScreenState extends State<QuoteVariantListScreen> {
//   List<Map<String, dynamic>> _all = [];
//   List<Map<String, dynamic>> _filtered = [];
//   bool _loading = true;
//   String? _error;

//   final _searchCtrl = TextEditingController();
//   String _selectedType = 'All Type';
//   String _selectedProject = 'All Projects';

//   final _rupee = NumberFormat.currency(
//     locale: 'en_IN',
//     symbol: '₹',
//     decimalDigits: 0,
//   );

//   @override
//   void initState() {
//     super.initState();
//     _load();
//     _searchCtrl.addListener(_applyFilters);
//   }

//   @override
//   void dispose() {
//     _searchCtrl.dispose();
//     super.dispose();
//   }

//   Future<void> _load() async {
//     setState(() {
//       _loading = true;
//       _error = null;
//     });
//     try {
//       final list = await QuoteVariantService.getQuotes(
//         organizationId: widget.organizationId,
//       );
//       if (!mounted) return;
//       setState(() {
//         _all = list.cast<Map<String, dynamic>>();
//         _loading = false;
//       });
//       _applyFilters();
//     } catch (e) {
//       if (!mounted) return;
//       setState(() {
//         _error = e.toString();
//         _loading = false;
//       });
//     }
//   }

//   void _applyFilters() {
//     final q = _searchCtrl.text.toLowerCase();
//     setState(() {
//       _filtered = _all.where((item) {
//         final name = (item['mainQuoteName'] ?? '').toString().toLowerCase();
//         final no = (item['quoteNo'] ?? '').toString().toLowerCase();
//         final type = (item['quoteType'] ?? '').toString();
//         final project = _projectName(item).toLowerCase();

//         final matchSearch = q.isEmpty || name.contains(q) || no.contains(q);
//         final matchType =
//             _selectedType == 'All Type' ||
//             (_selectedType == 'Basic' && type == 'basic') ||
//             (_selectedType == 'Sqft Rate' && type == 'sqft_rate');
//         final matchProject =
//             _selectedProject == 'All Projects' ||
//             project == _selectedProject.toLowerCase();

//         return matchSearch && matchType && matchProject;
//       }).toList();
//     });
//   }

//   String _projectName(Map<String, dynamic> item) {
//     final p = item['projectId'];
//     if (p is Map) return (p['projectName'] ?? '').toString();
//     return '';
//   }

//   List<String> get _projectOptions {
//     final projects = _all
//         .map((q) => _projectName(q))
//         .where((p) => p.isNotEmpty)
//         .toSet()
//         .toList();
//     projects.sort();
//     return ['All Projects', ...projects];
//   }

//   Future<void> _delete(String id) async {
//     final confirmed = await showDialog<bool>(
//       context: context,
//       builder: (_) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         title: const Text(
//           'Delete Quote',
//           style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
//         ),
//         content: const Text('This action cannot be undone. Continue?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context, false),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//             onPressed: () => Navigator.pop(context, true),
//             child: const Text('Delete', style: TextStyle(color: Colors.white)),
//           ),
//         ],
//       ),
//     );
//     if (confirmed != true) return;

//     try {
//       await QuoteVariantService.deleteQuote(id: id);
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Deleted successfully'),
//           backgroundColor: Colors.red,
//         ),
//       );
//       _load();
//     } catch (e) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text(e.toString())));
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.bgMain,
//       body: NestedScrollView(
//         headerSliverBuilder: (_, __) => [_buildAppBar()],
//         body: Column(
//           children: [
//             _buildFilters(),
//             Expanded(child: _buildBody()),
//           ],
//         ),
//       ),
//     );
//   }

//   SliverAppBar _buildAppBar() {
//     return SliverAppBar(
//       floating: true,
//       snap: true,
//       backgroundColor: Colors.white,
//       elevation: 0,
//       title: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(8),
//             decoration: BoxDecoration(
//               gradient: AppColors.gradient,
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: const Icon(
//               Icons.auto_awesome_mosaic_outlined,
//               color: Colors.white,
//               size: 20,
//             ),
//           ),
//           const SizedBox(width: 10),
//           const Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'Quote Variant Generator',
//                   style: TextStyle(
//                     color: AppColors.textPrimary,
//                     fontWeight: FontWeight.w800,
//                     fontSize: 16,
//                   ),
//                 ),
//                 Text(
//                   'Existing quotes from the internal quote section',
//                   style: TextStyle(color: AppColors.textMuted, fontSize: 10),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//       bottom: PreferredSize(
//         preferredSize: const Size.fromHeight(1),
//         child: Container(height: 1, color: const Color(0xFFE2E8F0)),
//       ),
//     );
//   }

//   Widget _buildFilters() {
//     return Container(
//       color: Colors.white,
//       padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
//       child: Column(
//         children: [
//           TextField(
//             controller: _searchCtrl,
//             decoration: InputDecoration(
//               hintText: 'Search Quote No, Quote Name...',
//               hintStyle: const TextStyle(
//                 color: AppColors.textMuted,
//                 fontSize: 13,
//               ),
//               prefixIcon: const Icon(
//                 Icons.search,
//                 color: AppColors.textMuted,
//                 size: 20,
//               ),
//               filled: true,
//               fillColor: AppColors.bgItem,
//               contentPadding: const EdgeInsets.symmetric(
//                 horizontal: 14,
//                 vertical: 10,
//               ),
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: BorderSide.none,
//               ),
//             ),
//           ),
//           const SizedBox(height: 10),
//           Row(
//             children: [
//               Expanded(
//                 child: _DropFilter(
//                   value: _selectedType,
//                   options: const ['All Type', 'Basic', 'Sqft Rate'],
//                   onChanged: (v) {
//                     setState(() => _selectedType = v);
//                     _applyFilters();
//                   },
//                 ),
//               ),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: _DropFilter(
//                   value: _selectedProject,
//                   options: _projectOptions,
//                   onChanged: (v) {
//                     setState(() => _selectedProject = v);
//                     _applyFilters();
//                   },
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildBody() {
//     if (_loading) {
//       return const Center(
//         child: CircularProgressIndicator(color: AppColors.accentBlue),
//       );
//     }

//     if (_error != null) {
//       return Center(
//         child: Padding(
//           padding: const EdgeInsets.all(24),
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
//                 onPressed: _load,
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

//     if (_filtered.isEmpty) {
//       return Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Container(
//               padding: const EdgeInsets.all(24),
//               decoration: BoxDecoration(
//                 color: AppColors.bgItem,
//                 borderRadius: BorderRadius.circular(50),
//               ),
//               child: const Icon(
//                 Icons.inbox_outlined,
//                 color: AppColors.accentBlue,
//                 size: 48,
//               ),
//             ),
//             const SizedBox(height: 16),
//             const Text(
//               'No quotes found',
//               style: TextStyle(
//                 fontWeight: FontWeight.w700,
//                 fontSize: 16,
//                 color: AppColors.textPrimary,
//               ),
//             ),
//             const SizedBox(height: 6),
//             const Text(
//               'Try adjusting your filters',
//               style: TextStyle(color: AppColors.textSecond, fontSize: 13),
//             ),
//           ],
//         ),
//       );
//     }

//     return RefreshIndicator(
//       onRefresh: _load,
//       color: AppColors.accentBlue,
//       child: ListView.builder(
//         padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
//         itemCount: _filtered.length,
//         itemBuilder: (_, i) {
//           final item = _filtered[i];
//           final id = (item['_id'] ?? '').toString();
//           final name = (item['mainQuoteName'] ?? '').toString();
//           final project = _projectName(item);
//           final quoteNo = (item['quoteNo'] ?? 'N/A').toString();
//           final quoteType = (item['quoteType'] ?? 'basic').toString();
//           final createdAt = (item['createdAt'] ?? '').toString();
//           final grandTotal = (item['grandTotal'] ?? 0).toDouble();

//           return _QuoteCard(
//             id: id,
//             name: name,
//             project: project,
//             quoteNo: quoteNo,
//             quoteType: quoteType,
//             createdAt: createdAt,
//             grandTotal: grandTotal,
//             rupee: _rupee,
//             onView: () => Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (_) => QuoteVariantDetailScreen(
//                   organizationId: widget.organizationId,
//                   quoteId: id,
//                   quoteName: name,
//                   quoteNo: quoteNo,
//                 ),
//               ),
//             ).then((_) => _load()),
//             onDelete: () => _delete(id),
//           );
//         },
//       ),
//     );
//   }
// }

// // ── Quote Card ──────────────────────────────────────
// class _QuoteCard extends StatelessWidget {
//   final String id;
//   final String name;
//   final String project;
//   final String quoteNo;
//   final String quoteType;
//   final String createdAt;
//   final double grandTotal;
//   final NumberFormat rupee;
//   final VoidCallback onView;
//   final VoidCallback onDelete;

//   const _QuoteCard({
//     required this.id,
//     required this.name,
//     required this.project,
//     required this.quoteNo,
//     required this.quoteType,
//     required this.createdAt,
//     required this.grandTotal,
//     required this.rupee,
//     required this.onView,
//     required this.onDelete,
//   });

//   String _fmtDate(String raw) {
//     try {
//       return DateFormat(
//         'd-M-yyyy • hh:mm a',
//       ).format(DateTime.parse(raw).toLocal());
//     } catch (_) {
//       return raw;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isBasic = quoteType == 'basic';
//     return Container(
//       margin: const EdgeInsets.only(bottom: 12),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         border: const Border(
//           left: BorderSide(color: AppColors.accentBlue, width: 3),
//         ),
//         boxShadow: const [
//           BoxShadow(
//             color: Color(0x08000000),
//             blurRadius: 8,
//             offset: Offset(0, 2),
//           ),
//         ],
//       ),
//       child: InkWell(
//         onTap: onView,
//         borderRadius: BorderRadius.circular(16),
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 children: [
//                   Expanded(
//                     child: Text(
//                       name,
//                       style: const TextStyle(
//                         fontWeight: FontWeight.w700,
//                         fontSize: 14,
//                         color: AppColors.accentBlue,
//                       ),
//                     ),
//                   ),
//                   const Icon(
//                     Icons.description_outlined,
//                     color: AppColors.textMuted,
//                     size: 18,
//                   ),
//                   const SizedBox(width: 8),
//                   Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 8,
//                       vertical: 3,
//                     ),
//                     decoration: BoxDecoration(
//                       color: isBasic
//                           ? AppColors.bgItem
//                           : const Color(0xFFF0FDF4),
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                     child: Text(
//                       isBasic ? 'Basic' : 'Sqft Rate',
//                       style: TextStyle(
//                         fontSize: 9,
//                         fontWeight: FontWeight.w800,
//                         color: isBasic
//                             ? AppColors.accentBlue
//                             : const Color(0xFF16A34A),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 6),
//               Row(
//                 children: [
//                   const Icon(
//                     Icons.folder_outlined,
//                     size: 13,
//                     color: AppColors.textMuted,
//                   ),
//                   const SizedBox(width: 4),
//                   Text(
//                     project.isNotEmpty ? project : '—',
//                     style: const TextStyle(
//                       fontSize: 12,
//                       color: AppColors.textSecond,
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 3),
//               Row(
//                 children: [
//                   const Icon(Icons.tag, size: 13, color: AppColors.textMuted),
//                   const SizedBox(width: 4),
//                   Text(
//                     'Quote No: $quoteNo',
//                     style: const TextStyle(
//                       fontSize: 11,
//                       color: AppColors.textMuted,
//                     ),
//                   ),
//                   const Spacer(),
//                   Text(
//                     _fmtDate(createdAt),
//                     style: const TextStyle(
//                       fontSize: 10,
//                       color: AppColors.textMuted,
//                     ),
//                   ),
//                 ],
//               ),
//               if (grandTotal > 0) ...[
//                 const SizedBox(height: 8),
//                 Text(
//                   rupee.format(grandTotal),
//                   style: const TextStyle(
//                     fontWeight: FontWeight.w800,
//                     fontSize: 15,
//                     color: Color(0xFF16A34A),
//                   ),
//                 ),
//               ],
//               const SizedBox(height: 12),
//               Row(
//                 children: [
//                   _ActionBtn(
//                     icon: Icons.visibility_outlined,
//                     label: 'View',
//                     color: AppColors.accentBlue,
//                     bg: AppColors.bgItem,
//                     onTap: onView,
//                   ),
//                   const SizedBox(width: 8),
//                   _ActionBtn(
//                     icon: Icons.delete_outline,
//                     label: 'Delete',
//                     color: Colors.white,
//                     bg: Colors.red,
//                     onTap: onDelete,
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

// class _ActionBtn extends StatelessWidget {
//   final IconData icon;
//   final String label;
//   final Color color;
//   final Color bg;
//   final VoidCallback onTap;

//   const _ActionBtn({
//     required this.icon,
//     required this.label,
//     required this.color,
//     required this.bg,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) => GestureDetector(
//     onTap: onTap,
//     child: Container(
//       padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
//       decoration: BoxDecoration(
//         color: bg,
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(icon, size: 14, color: color),
//           const SizedBox(width: 4),
//           Text(
//             label,
//             style: TextStyle(
//               color: color,
//               fontSize: 12,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ],
//       ),
//     ),
//   );
// }

// class _DropFilter extends StatelessWidget {
//   final String value;
//   final List<String> options;
//   final ValueChanged<String> onChanged;

//   const _DropFilter({
//     required this.value,
//     required this.options,
//     required this.onChanged,
//   });

//   @override
//   Widget build(BuildContext context) => Container(
//     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
//     decoration: BoxDecoration(
//       color: AppColors.bgItem,
//       borderRadius: BorderRadius.circular(10),
//     ),
//     child: DropdownButtonHideUnderline(
//       child: DropdownButton<String>(
//         value: options.contains(value) ? value : options.first,
//         isExpanded: true,
//         icon: const Icon(
//           Icons.keyboard_arrow_down,
//           color: AppColors.textMuted,
//           size: 18,
//         ),
//         style: const TextStyle(
//           color: AppColors.textPrimary,
//           fontSize: 13,
//           fontWeight: FontWeight.w500,
//         ),
//         items: options
//             .map((o) => DropdownMenuItem(value: o, child: Text(o)))
//             .toList(),
//         onChanged: (v) {
//           if (v != null) onChanged(v);
//         },
//       ),
//     ),
//   );
// }
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/services/quote/quote_varient_apis.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/quotevariaantdetails.dart';

class QuoteVariantListScreen extends StatefulWidget {
  final String organizationId;

  const QuoteVariantListScreen({super.key, required this.organizationId});

  @override
  State<QuoteVariantListScreen> createState() => _QuoteVariantListScreenState();
}

class _QuoteVariantListScreenState extends State<QuoteVariantListScreen> {
  List<Map<String, dynamic>> _all = [];
  List<Map<String, dynamic>> _filtered = [];
  bool _loading = true;
  String? _error;

  final _searchCtrl = TextEditingController();
  String _selectedType = 'All Type';
  String _selectedProject = 'All Projects';

  final _rupee = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _load();
    _searchCtrl.addListener(_applyFilters);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await QuoteVariantService.getQuotes(
        organizationId: widget.organizationId,
      );
      if (!mounted) return;
      setState(() {
        _all = list.cast<Map<String, dynamic>>();
        _loading = false;
      });
      _applyFilters();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _applyFilters() {
    final q = _searchCtrl.text.toLowerCase();
    setState(() {
      _filtered = _all.where((item) {
        final name = (item['mainQuoteName'] ?? '').toString().toLowerCase();
        final no = (item['quoteNo'] ?? '').toString().toLowerCase();
        final type = (item['quoteType'] ?? '').toString();
        final project = _projectName(item).toLowerCase();

        final matchSearch = q.isEmpty || name.contains(q) || no.contains(q);
        final matchType =
            _selectedType == 'All Type' ||
            (_selectedType == 'Basic' && type == 'basic') ||
            (_selectedType == 'Sqft Rate' && type == 'sqft_rate');
        final matchProject =
            _selectedProject == 'All Projects' ||
            project == _selectedProject.toLowerCase();

        return matchSearch && matchType && matchProject;
      }).toList();
    });
  }

  String _projectName(Map<String, dynamic> item) {
    final p = item['projectId'];
    if (p is Map) return (p['projectName'] ?? '').toString();
    return '';
  }

  List<String> get _projectOptions {
    final projects = _all
        .map((q) => _projectName(q))
        .where((p) => p.isNotEmpty)
        .toSet()
        .toList();
    projects.sort();
    return ['All Projects', ...projects];
  }

  Future<void> _delete(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Quote',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: AppColors.textPrimary,
          ),
        ),
        content: const Text(
          'This action cannot be undone. Continue?',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            color: AppColors.textSecond,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textSecond,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(fontFamily: 'Poppins', color: Colors.white),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await QuoteVariantService.deleteQuote(id: id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Deleted successfully',
            style: TextStyle(fontFamily: 'Poppins', color: Colors.white),
          ),
          backgroundColor: Colors.red,
        ),
      );
      _load();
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
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [_buildAppBar()],
        body: Column(
          children: [
            _buildFilters(),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  SliverAppBar _buildAppBar() {
    return SliverAppBar(
      floating: true,
      snap: true,
      backgroundColor: AppColors.bgSurface,
      elevation: 0,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: AppColors.gradient,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.auto_awesome_mosaic_outlined,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Quote Variant Generator',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const Text(
                  'Existing quotes from the internal quote section',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    color: AppColors.textMuted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: AppColors.bgItem),
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      color: AppColors.bgSurface,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        children: [
          TextField(
            controller: _searchCtrl,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'Search Quote No, Quote Name...',
              hintStyle: const TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textMuted,
                fontSize: 13,
              ),
              prefixIcon: const Icon(
                Icons.search,
                color: AppColors.textMuted,
                size: 20,
              ),
              filled: true,
              fillColor: AppColors.bgItem,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _DropFilter(
                  value: _selectedType,
                  options: const ['All Type', 'Basic', 'Sqft Rate'],
                  onChanged: (v) {
                    setState(() => _selectedType = v);
                    _applyFilters();
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _DropFilter(
                  value: _selectedProject,
                  options: _projectOptions,
                  onChanged: (v) {
                    setState(() => _selectedProject = v);
                    _applyFilters();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.accentBlue),
      );
    }

    if (_error != null) {
      return Center(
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
                  style: TextStyle(fontFamily: 'Poppins', color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_filtered.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.bgItem,
                  borderRadius: BorderRadius.circular(50),
                ),
                child: const Icon(
                  Icons.inbox_outlined,
                  color: AppColors.accentBlue,
                  size: 48,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'No quotes found',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Try adjusting your filters',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.textSecond,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      color: AppColors.accentBlue,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        itemCount: _filtered.length,
        itemBuilder: (_, i) {
          final item = _filtered[i];
          final id = (item['_id'] ?? '').toString();
          final name = (item['mainQuoteName'] ?? '').toString();
          final project = _projectName(item);
          final quoteNo = (item['quoteNo'] ?? 'N/A').toString();
          final quoteType = (item['quoteType'] ?? 'basic').toString();
          final createdAt = (item['createdAt'] ?? '').toString();
          final grandTotal = (item['grandTotal'] ?? 0).toDouble();

          return _QuoteCard(
            id: id,
            name: name,
            project: project,
            quoteNo: quoteNo,
            quoteType: quoteType,
            createdAt: createdAt,
            grandTotal: grandTotal,
            rupee: _rupee,
            onView: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => QuoteVariantDetailScreen(
                  organizationId: widget.organizationId,
                  quoteId: id,
                  quoteName: name,
                  quoteNo: quoteNo,
                ),
              ),
            ).then((_) => _load()),
            onDelete: () => _delete(id),
          );
        },
      ),
    );
  }
}

// ── Quote Card ──────────────────────────────────────
class _QuoteCard extends StatelessWidget {
  final String id;
  final String name;
  final String project;
  final String quoteNo;
  final String quoteType;
  final String createdAt;
  final double grandTotal;
  final NumberFormat rupee;
  final VoidCallback onView;
  final VoidCallback onDelete;

  const _QuoteCard({
    required this.id,
    required this.name,
    required this.project,
    required this.quoteNo,
    required this.quoteType,
    required this.createdAt,
    required this.grandTotal,
    required this.rupee,
    required this.onView,
    required this.onDelete,
  });

  String _fmtDate(String raw) {
    try {
      return DateFormat(
        'd-M-yyyy • hh:mm a',
      ).format(DateTime.parse(raw).toLocal());
    } catch (_) {
      return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: const Border(
          left: BorderSide(color: AppColors.accentBlue, width: 3),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: onView,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.5,
                    ),
                    child: Text(
                      name,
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
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.bgItem,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      quoteType == 'basic' ? 'Basic' : 'Sqft Rate',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(
                    Icons.folder_outlined,
                    size: 13,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      project.isNotEmpty ? project : '—',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: AppColors.textSecond,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  const Icon(Icons.tag, size: 13, color: AppColors.textMuted),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      'Quote No: $quoteNo',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _fmtDate(createdAt),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 10,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              if (grandTotal > 0) ...[
                const SizedBox(height: 8),
                Text(
                  rupee.format(grandTotal),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  _ActionBtn(
                    icon: Icons.visibility_outlined,
                    label: 'View',
                    iconColor: AppColors.accentBlue,
                    textColor: AppColors.textPrimary,
                    bg: AppColors.bgItem,
                    onTap: onView,
                  ),
                  const SizedBox(width: 8),
                  _ActionBtn(
                    icon: Icons.delete_outline,
                    label: 'Delete',
                    iconColor: Colors.white,
                    textColor: Colors.white,
                    bg: Colors.red,
                    onTap: onDelete,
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

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;
  final Color textColor;
  final Color bg;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.icon,
    required this.label,
    required this.iconColor,
    required this.textColor,
    required this.bg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Poppins',
              color: textColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}

class _DropFilter extends StatelessWidget {
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  const _DropFilter({
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
    decoration: BoxDecoration(
      color: AppColors.bgItem,
      borderRadius: BorderRadius.circular(10),
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: options.contains(value) ? value : options.first,
        isExpanded: true,
        icon: const Icon(
          Icons.keyboard_arrow_down,
          color: AppColors.textMuted,
          size: 18,
        ),
        style: const TextStyle(
          fontFamily: 'Poppins',
          color: AppColors.textPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        items: options
            .map(
              (o) => DropdownMenuItem(
                value: o,
                child: Text(o, style: const TextStyle(fontFamily: 'Poppins')),
              ),
            )
            .toList(),
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    ),
  );
}
