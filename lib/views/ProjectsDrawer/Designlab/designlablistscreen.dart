// // design_lab_list_screen.dart
// // Mirrors the "Design Lab" web view: search + filters + design cards.
// // Uses AppColors, Poppins (via app theme), and ResponsiveHelper for scaling.

// import 'package:flutter/material.dart';
// import 'package:vertical_living/services/designlabservice.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/viewmodels/designmodel.dart';
// import 'package:vertical_living/views/ProjectsDrawer/Designlab/designlabformscreen.dart';

// class DesignLabListScreen extends StatefulWidget {
//   final String organizationId;

//   const DesignLabListScreen({super.key, required this.organizationId});

//   @override
//   State<DesignLabListScreen> createState() => _DesignLabListScreenState();
// }

// class _DesignLabListScreenState extends State<DesignLabListScreen> {
//   final DesignLabApiService _service = DesignLabApiService();
//   final ScrollController _scrollController = ScrollController();
//   final TextEditingController _searchController = TextEditingController();

//   List<DesignLab> _designLabs = [];
//   bool _isLoading = true;
//   bool _isLoadingMore = false;
//   String? _error;

//   int _page = 1;
//   bool _hasNextPage = false;

//   String? _spaceType;
//   String? _difficultyLevel;
//   String? _status;
//   String _sortBy = 'createdAt';
//   String _sortOrder = 'desc';

//   @override
//   void initState() {
//     super.initState();
//     _fetchDesignLabs(reset: true);
//     _scrollController.addListener(_onScroll);
//   }

//   @override
//   void dispose() {
//     _scrollController.dispose();
//     _searchController.dispose();
//     super.dispose();
//   }

//   void _onScroll() {
//     if (_scrollController.position.pixels >=
//             _scrollController.position.maxScrollExtent - 200 &&
//         !_isLoadingMore &&
//         _hasNextPage) {
//       _fetchDesignLabs();
//     }
//   }

//   Future<void> _fetchDesignLabs({bool reset = false}) async {
//     if (reset) {
//       setState(() {
//         _isLoading = true;
//         _error = null;
//         _page = 1;
//       });
//     } else {
//       setState(() => _isLoadingMore = true);
//     }

//     final requestedPage = reset ? 1 : _page;

//     try {
//       final result = await _service.getAllDesignLabs(
//         organizationId: widget.organizationId,
//         page: requestedPage,
//         search: _searchController.text.trim(),
//         spaceType: _spaceType,
//         difficultyLevel: _difficultyLevel,
//         status: _status,
//         sortBy: _sortBy,
//         sortOrder: _sortOrder,
//       );

//       if (!mounted) return;

//       setState(() {
//         if (reset) {
//           _designLabs = result.items;
//         } else {
//           _designLabs.addAll(result.items);
//         }
//         _hasNextPage = (result.page * result.limit) < result.total;
//         _page = result.page + 1;
//         _isLoading = false;
//         _isLoadingMore = false;
//       });
//     } catch (e) {
//       if (!mounted) return;
//       setState(() {
//         _error = 'Failed to load designs. Please try again.';
//         _isLoading = false;
//         _isLoadingMore = false;
//       });
//     }
//   }

//   void _openFilters() {
//     final r = ResponsiveHelper(context);
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: AppColors.bgSurface,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(
//           top: Radius.circular(r.getWidth(20)),
//         ),
//       ),
//       builder: (ctx) {
//         String? tempSpace = _spaceType;
//         String? tempDifficulty = _difficultyLevel;
//         String? tempStatus = _status;
//         String tempSortBy = _sortBy;
//         String tempSortOrder = _sortOrder;

//         return StatefulBuilder(
//           builder: (ctx, setModalState) {
//             return Padding(
//               padding: EdgeInsets.fromLTRB(
//                 r.getWidth(20),
//                 r.getHeight(16),
//                 r.getWidth(20),
//                 r.getHeight(24),
//               ),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'Filters',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontWeight: FontWeight.w600,
//                       fontSize: r.sp(16),
//                       color: AppColors.textPrimary,
//                     ),
//                   ),
//                   SizedBox(height: r.getHeight(16)),
//                   _buildFilterDropdown(
//                     label: 'Space Type',
//                     value: tempSpace,
//                     items: DesignLabOptions.spaceTypes,
//                     onChanged: (v) => setModalState(() => tempSpace = v),
//                     r: r,
//                   ),
//                   SizedBox(height: r.getHeight(12)),
//                   _buildFilterDropdown(
//                     label: 'Difficulty',
//                     value: tempDifficulty,
//                     items: DesignLabOptions.difficultyLevels,
//                     onChanged: (v) => setModalState(() => tempDifficulty = v),
//                     r: r,
//                   ),
//                   SizedBox(height: r.getHeight(12)),
//                   _buildFilterDropdown(
//                     label: 'Status',
//                     value: tempStatus,
//                     items: DesignLabOptions.statuses,
//                     onChanged: (v) => setModalState(() => tempStatus = v),
//                     r: r,
//                   ),
//                   SizedBox(height: r.getHeight(12)),
//                   _buildFilterDropdown(
//                     label: 'Sort By',
//                     value: tempSortBy,
//                     items: const ['createdAt', 'designDate', 'productName'],
//                     onChanged: (v) =>
//                         setModalState(() => tempSortBy = v ?? 'createdAt'),
//                     r: r,
//                   ),
//                   SizedBox(height: r.getHeight(12)),
//                   _buildFilterDropdown(
//                     label: 'Sort Order',
//                     value: tempSortOrder,
//                     items: const ['desc', 'asc'],
//                     onChanged: (v) =>
//                         setModalState(() => tempSortOrder = v ?? 'desc'),
//                     r: r,
//                   ),
//                   SizedBox(height: r.getHeight(20)),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: OutlinedButton(
//                           style: OutlinedButton.styleFrom(
//                             side: BorderSide(color: AppColors.borderColor),
//                             padding: EdgeInsets.symmetric(
//                               vertical: r.getHeight(12),
//                             ),
//                           ),
//                           onPressed: () {
//                             setModalState(() {
//                               tempSpace = null;
//                               tempDifficulty = null;
//                               tempStatus = null;
//                               tempSortBy = 'createdAt';
//                               tempSortOrder = 'desc';
//                             });
//                           },
//                           child: Text(
//                             'Reset',
//                             style: TextStyle(
//                               fontFamily: 'Poppins',
//                               color: AppColors.textSecond,
//                             ),
//                           ),
//                         ),
//                       ),
//                       SizedBox(width: r.getWidth(12)),
//                       Expanded(
//                         child: ElevatedButton(
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: AppColors.accentBlue,
//                             padding: EdgeInsets.symmetric(
//                               vertical: r.getHeight(12),
//                             ),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(
//                                 r.getWidth(10),
//                               ),
//                             ),
//                           ),
//                           onPressed: () {
//                             setState(() {
//                               _spaceType = tempSpace;
//                               _difficultyLevel = tempDifficulty;
//                               _status = tempStatus;
//                               _sortBy = tempSortBy;
//                               _sortOrder = tempSortOrder;
//                             });
//                             Navigator.pop(ctx);
//                             _fetchDesignLabs(reset: true);
//                           },
//                           child: Text(
//                             'Apply',
//                             style: TextStyle(
//                               fontFamily: 'Poppins',
//                               color: Colors.white,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   Widget _buildFilterDropdown({
//     required String label,
//     required String? value,
//     required List<String> items,
//     required ValueChanged<String?> onChanged,
//     required ResponsiveHelper r,
//   }) {
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: r.getWidth(12)),
//       decoration: BoxDecoration(
//         color: AppColors.bgItem,
//         borderRadius: BorderRadius.circular(r.getWidth(10)),
//         border: Border.all(color: AppColors.borderColor),
//       ),
//       child: DropdownButtonHideUnderline(
//         child: DropdownButton<String>(
//           isExpanded: true,
//           value: value,
//           hint: Text(
//             label,
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: r.sp(13),
//               color: AppColors.textMuted,
//             ),
//           ),
//           icon: Icon(Icons.keyboard_arrow_down, color: AppColors.textMuted),
//           items: items
//               .map(
//                 (e) => DropdownMenuItem(
//                   value: e,
//                   child: Text(
//                     e,
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: r.sp(13),
//                       color: AppColors.textPrimary,
//                     ),
//                   ),
//                 ),
//               )
//               .toList(),
//           onChanged: onChanged,
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);

//     return Scaffold(
//       backgroundColor: AppColors.bgMain,
//       appBar: PreferredSize(
//         preferredSize: Size.fromHeight(r.getHeight(64)),
//         child: AppBar(
//           backgroundColor: Colors.transparent,
//           elevation: 0,
//           flexibleSpace: Container(
//             decoration: const BoxDecoration(
//               gradient: LinearGradient(
//                 colors: [AppColors.accentBlue, AppColors.accentBlue],
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//               ),
//             ),
//           ),
//           title: Text(
//             'Design Lab',
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontWeight: FontWeight.w600,
//               fontSize: r.sp(18),
//               color: Colors.white,
//             ),
//           ),
//           actions: [
//             IconButton(
//               icon: const Icon(Icons.tune, color: Colors.white),
//               onPressed: _openFilters,
//             ),
//             IconButton(
//               icon: const Icon(Icons.add, color: Colors.white),
//               onPressed: () async {
//                 final created = await Navigator.push<bool>(
//                   context,
//                   MaterialPageRoute(
//                     builder: (_) => DesignLabFormScreen(
//                       organizationId: widget.organizationId,
//                     ),
//                   ),
//                 );
//                 if (created == true) _fetchDesignLabs(reset: true);
//               },
//             ),
//             SizedBox(width: r.getWidth(4)),
//           ],
//         ),
//       ),
//       body: Column(
//         children: [
//           Padding(
//             padding: EdgeInsets.all(r.getWidth(16)),
//             child: Container(
//               decoration: BoxDecoration(
//                 color: AppColors.bgItem,
//                 borderRadius: BorderRadius.circular(r.getWidth(12)),
//                 border: Border.all(color: AppColors.borderColor),
//               ),
//               child: TextField(
//                 controller: _searchController,
//                 style: TextStyle(fontFamily: 'Poppins', fontSize: r.sp(14)),
//                 onSubmitted: (_) => _fetchDesignLabs(reset: true),
//                 decoration: InputDecoration(
//                   hintText: 'Design name, code...',
//                   hintStyle: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: r.sp(14),
//                     color: AppColors.textMuted,
//                   ),
//                   prefixIcon: Icon(Icons.search, color: AppColors.textMuted),
//                   border: InputBorder.none,
//                   contentPadding: EdgeInsets.symmetric(
//                     vertical: r.getHeight(12),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//           Expanded(child: _buildBody(r)),
//         ],
//       ),
//     );
//   }

//   Widget _buildBody(ResponsiveHelper r) {
//     if (_isLoading) {
//       return Center(
//         child: CircularProgressIndicator(color: AppColors.accentBlue),
//       );
//     }

//     if (_error != null) {
//       return Center(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(
//               Icons.error_outline,
//               color: AppColors.textMuted,
//               size: r.getWidth(40),
//             ),
//             SizedBox(height: r.getHeight(8)),
//             Text(
//               _error!,
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 color: AppColors.textSecond,
//               ),
//             ),
//             SizedBox(height: r.getHeight(12)),
//             TextButton(
//               onPressed: () => _fetchDesignLabs(reset: true),
//               child: const Text('Retry'),
//             ),
//           ],
//         ),
//       );
//     }

//     if (_designLabs.isEmpty) {
//       return Center(
//         child: Text(
//           'No designs found',
//           style: TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: r.sp(14),
//             color: AppColors.textMuted,
//           ),
//         ),
//       );
//     }

//     return RefreshIndicator(
//       color: AppColors.accentBlue,
//       onRefresh: () => _fetchDesignLabs(reset: true),
//       child: ListView.builder(
//         controller: _scrollController,
//         padding: EdgeInsets.fromLTRB(
//           r.getWidth(16),
//           0,
//           r.getWidth(16),
//           r.getHeight(24),
//         ),
//         itemCount: _designLabs.length + (_isLoadingMore ? 1 : 0),
//         itemBuilder: (ctx, i) {
//           if (i >= _designLabs.length) {
//             return Padding(
//               padding: EdgeInsets.symmetric(vertical: r.getHeight(16)),
//               child: Center(
//                 child: CircularProgressIndicator(
//                   color: AppColors.accentBlue,
//                   strokeWidth: 2,
//                 ),
//               ),
//             );
//           }
//           return _DesignLabCard(
//             designLab: _designLabs[i],
//             r: r,
//             onTap: () async {
//               final updated = await Navigator.push<bool>(
//                 context,
//                 MaterialPageRoute(
//                   builder: (_) => DesignLabFormScreen(
//                     organizationId: widget.organizationId,
//                     existingDesignLab: _designLabs[i],
//                   ),
//                 ),
//               );
//               if (updated == true) _fetchDesignLabs(reset: true);
//             },
//           );
//         },
//       ),
//     );
//   }
// }

// class _DesignLabCard extends StatelessWidget {
//   final DesignLab designLab;
//   final ResponsiveHelper r;
//   final VoidCallback onTap;

//   const _DesignLabCard({
//     required this.designLab,
//     required this.r,
//     required this.onTap,
//   });

//   Color _difficultyColor() {
//     switch (designLab.difficultyLevel) {
//       case 'Beginner':
//         return const Color(0xFF34C759);
//       case 'Intermediate':
//         return const Color(0xFF34C759);
//       case 'Advanced':
//         return const Color(0xFFFF9500);
//       case 'Factory Pro':
//         return const Color(0xFFFF3B30);
//       default:
//         return AppColors.accentBlue;
//     }
//   }

//   String _formatDate(DateTime d) {
//     const months = [
//       'Jan',
//       'Feb',
//       'Mar',
//       'Apr',
//       'May',
//       'Jun',
//       'Jul',
//       'Aug',
//       'Sep',
//       'Oct',
//       'Nov',
//       'Dec',
//     ];
//     return '${d.day.toString().padLeft(2, '0')} ${months[d.month - 1]} ${(d.year % 100).toString().padLeft(2, '0')}';
//   }

//   @override
//   Widget build(BuildContext context) {
//     final images = designLab.referenceImages;

//     return Container(
//       margin: EdgeInsets.only(bottom: r.getHeight(14)),
//       decoration: BoxDecoration(
//         color: AppColors.bgCard,
//         borderRadius: BorderRadius.circular(r.getWidth(14)),
//         border: Border.all(color: AppColors.borderColor),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           borderRadius: BorderRadius.circular(r.getWidth(14)),
//           onTap: onTap,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               ClipRRect(
//                 borderRadius: BorderRadius.vertical(
//                   top: Radius.circular(r.getWidth(14)),
//                 ),
//                 child: SizedBox(
//                   height: r.getHeight(150),
//                   width: double.infinity,
//                   child: Stack(
//                     children: [
//                       images.isEmpty
//                           ? Container(color: AppColors.bgItem)
//                           : Image.network(
//                               images.first.url,
//                               fit: BoxFit.cover,
//                               width: double.infinity,
//                               height: double.infinity,
//                               errorBuilder: (_, __, ___) =>
//                                   Container(color: AppColors.bgItem),
//                             ),
//                       Positioned(
//                         top: r.getHeight(8),
//                         left: r.getWidth(8),
//                         child: Container(
//                           padding: EdgeInsets.symmetric(
//                             horizontal: r.getWidth(8),
//                             vertical: r.getHeight(4),
//                           ),
//                           decoration: BoxDecoration(
//                             color: Colors.black.withOpacity(0.6),
//                             borderRadius: BorderRadius.circular(r.getWidth(6)),
//                           ),
//                           child: Text(
//                             '#${designLab.designCode ?? ''}',
//                             style: TextStyle(
//                               fontFamily: 'Poppins',
//                               fontSize: r.sp(10),
//                               color: Colors.white,
//                             ),
//                           ),
//                         ),
//                       ),
//                       if (images.length > 1)
//                         Positioned(
//                           bottom: r.getHeight(8),
//                           right: r.getWidth(8),
//                           child: Container(
//                             padding: EdgeInsets.symmetric(
//                               horizontal: r.getWidth(8),
//                               vertical: r.getHeight(3),
//                             ),
//                             decoration: BoxDecoration(
//                               color: Colors.black.withOpacity(0.6),
//                               borderRadius: BorderRadius.circular(
//                                 r.getWidth(6),
//                               ),
//                             ),
//                             child: Text(
//                               '+${images.length - 1}',
//                               style: TextStyle(
//                                 fontFamily: 'Poppins',
//                                 fontSize: r.sp(10),
//                                 color: Colors.white,
//                               ),
//                             ),
//                           ),
//                         ),
//                     ],
//                   ),
//                 ),
//               ),
//               Padding(
//                 padding: EdgeInsets.all(r.getWidth(12)),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       designLab.productName.isEmpty
//                           ? 'Untitled Design'
//                           : designLab.productName,
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         fontWeight: FontWeight.w600,
//                         fontSize: r.sp(15),
//                         color: AppColors.textPrimary,
//                       ),
//                     ),
//                     SizedBox(height: r.getHeight(2)),
//                     Text(
//                       designLab.designerName.toUpperCase(),
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: r.sp(11),
//                         color: AppColors.textMuted,
//                       ),
//                     ),
//                     SizedBox(height: r.getHeight(10)),
//                     Row(
//                       children: [
//                         Expanded(
//                           child: _InfoBlock(
//                             label: 'SPACE',
//                             value: designLab.spaceType.isEmpty
//                                 ? '—'
//                                 : designLab.spaceType,
//                             r: r,
//                           ),
//                         ),
//                         Expanded(
//                           child: _InfoBlock(
//                             label: 'RELEASE',
//                             value: _formatDate(designLab.designDate),
//                             r: r,
//                           ),
//                         ),
//                       ],
//                     ),
//                     SizedBox(height: r.getHeight(8)),
//                     Row(
//                       children: [
//                         Container(
//                           width: r.getWidth(7),
//                           height: r.getWidth(7),
//                           decoration: BoxDecoration(
//                             color: _difficultyColor(),
//                             shape: BoxShape.circle,
//                           ),
//                         ),
//                         SizedBox(width: r.getWidth(6)),
//                         Text(
//                           designLab.difficultyLevel,
//                           style: TextStyle(
//                             fontFamily: 'Poppins',
//                             fontSize: r.sp(12),
//                             fontWeight: FontWeight.w500,
//                             color: AppColors.textSecond,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _InfoBlock extends StatelessWidget {
//   final String label;
//   final String value;
//   final ResponsiveHelper r;

//   const _InfoBlock({required this.label, required this.value, required this.r});

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: r.sp(9),
//             color: AppColors.textMuted,
//             letterSpacing: 0.4,
//           ),
//         ),
//         SizedBox(height: r.getHeight(2)),
//         Text(
//           value,
//           style: TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: r.sp(12),
//             fontWeight: FontWeight.w500,
//             color: AppColors.textPrimary,
//           ),
//         ),
//       ],
//     );
//   }
// }
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:vertical_living/services/designlabservice.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';

import 'package:vertical_living/viewmodels/designmodel.dart';
import 'package:vertical_living/views/ProjectsDrawer/Designlab/designlabdetail.dart';
import 'package:vertical_living/views/ProjectsDrawer/Designlab/designlabformscreen.dart';

/// Design Lab — mobile version of the web "Design Lab" grid.
/// organizationId is passed in via constructor per navigation convention.
class DesignLabListScreen extends StatefulWidget {
  final String organizationId;

  const DesignLabListScreen({super.key, required this.organizationId});

  @override
  State<DesignLabListScreen> createState() => _DesignLabListScreenState();
}

class _DesignLabListScreenState extends State<DesignLabListScreen> {
  final DesignLabApiService _service = DesignLabApiService();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  final List<DesignLab> _designLabs = [];

  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  String? _error;

  int _page = 1;
  final int _limit = 10;

  String? _selectedSpaceType; // null = All Spaces
  String? _selectedDifficulty; // null = All Levels
  String? _selectedStatus; // null = All Statuses

  @override
  void initState() {
    super.initState();
    _fetchDesignLabs(reset: true);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoadingMore && _hasMore && !_isLoading) {
        _fetchDesignLabs();
      }
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _fetchDesignLabs(reset: true);
    });
  }

  Future<void> _fetchDesignLabs({bool reset = false}) async {
    if (reset) {
      _page = 1;
      _hasMore = true;
      setState(() {
        _isLoading = true;
        _error = null;
      });
    } else {
      setState(() => _isLoadingMore = true);
    }

    try {
      final result = await _service.getAllDesignLabs(
        organizationId: widget.organizationId,
        page: _page,
        limit: _limit,
        search: _searchController.text.trim().isEmpty
            ? null
            : _searchController.text.trim(),
        spaceType: _selectedSpaceType,
        difficultyLevel: _selectedDifficulty,
        status: _selectedStatus,
      );

      if (!mounted) return;

      setState(() {
        if (reset) _designLabs.clear();
        _designLabs.addAll(result.items);
        _isLoading = false;
        _isLoadingMore = false;
        _hasMore = result.items.length == _limit;
        if (_hasMore) _page++;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
        _error = 'Failed to load designs. Please try again.';
      });
    }
  }

  Future<void> _confirmDelete(DesignLab designLab) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Design',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Remove ${designLab.productName.isEmpty ? 'this design' : designLab.productName} from Design Lab? This cannot be undone.',
          style: const TextStyle(
            fontFamily: 'Poppins',
            color: AppColors.textSecond,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textSecond,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Delete',
              style: TextStyle(fontFamily: 'Poppins', color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || designLab.id == null) return;

    try {
      await _service.deleteDesignLab(designLab.id!);
      if (!mounted) return;
      setState(() => _designLabs.removeWhere((d) => d.id == designLab.id));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Design deleted',
            style: TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Delete failed',
            style: TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
    }
  }

  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        String? tempSpace = _selectedSpaceType;
        String? tempDifficulty = _selectedDifficulty;
        String? tempStatus = _selectedStatus;
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final r = ResponsiveHelper(ctx);
            return Padding(
              padding: EdgeInsets.fromLTRB(
                r.space(20),
                r.space(20),
                r.space(20),
                r.space(20) + MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Filters',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.fs(18),
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: r.space(16)),
                  Text(
                    'Space Type',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.fs(13),
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecond,
                    ),
                  ),
                  SizedBox(height: r.space(8)),
                  _buildDropdown<String?>(
                    value: tempSpace,
                    items: [null, ...DesignLabOptions.spaceTypes],
                    labelBuilder: (v) => v ?? 'All Spaces',
                    onChanged: (v) => setSheetState(() => tempSpace = v),
                  ),
                  SizedBox(height: r.space(16)),
                  Text(
                    'Difficulty',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.fs(13),
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecond,
                    ),
                  ),
                  SizedBox(height: r.space(8)),
                  _buildDropdown<String?>(
                    value: tempDifficulty,
                    items: [null, ...DesignLabOptions.difficultyLevels],
                    labelBuilder: (v) => v ?? 'All Levels',
                    onChanged: (v) => setSheetState(() => tempDifficulty = v),
                  ),
                  SizedBox(height: r.space(16)),
                  Text(
                    'Status',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.fs(13),
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecond,
                    ),
                  ),
                  SizedBox(height: r.space(8)),
                  _buildDropdown<String?>(
                    value: tempStatus,
                    items: [null, ...DesignLabOptions.statuses],
                    labelBuilder: (v) => v ?? 'All Statuses',
                    onChanged: (v) => setSheetState(() => tempStatus = v),
                  ),
                  SizedBox(height: r.space(24)),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: AppColors.borderColor,
                            ),
                            padding: EdgeInsets.symmetric(
                              vertical: r.space(14),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            setSheetState(() {
                              tempSpace = null;
                              tempDifficulty = null;
                              tempStatus = null;
                            });
                          },
                          child: const Text(
                            'Reset',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              color: AppColors.accentBlue,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: r.space(12)),
                      Expanded(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: AppColors.gradient,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              padding: EdgeInsets.symmetric(
                                vertical: r.space(14),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () {
                              setState(() {
                                _selectedSpaceType = tempSpace;
                                _selectedDifficulty = tempDifficulty;
                                _selectedStatus = tempStatus;
                              });
                              Navigator.pop(ctx);
                              _fetchDesignLabs(reset: true);
                            },
                            child: const Text(
                              'Apply',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDropdown<T>({
    required T value,
    required List<T> items,
    required String Function(T) labelBuilder,
    required void Function(T?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.25)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.textSecond,
          ),
          style: const TextStyle(
            fontFamily: 'Poppins',
            color: AppColors.textPrimary,
            fontSize: 14,
          ),
          items: items
              .map(
                (e) =>
                    DropdownMenuItem<T>(value: e, child: Text(labelBuilder(e))),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  // ── Blue-only palette: difficulty/status pills use accentBlue.
  // Red is reserved strictly for destructive actions (delete), matching
  // the app-wide rule that red = destructive only. ─────────────────────
  Color _difficultyColor(String level) => AppColors.accentBlue;

  String _formatDate(DateTime d) {
    const months = [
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
    return '${d.day.toString().padLeft(2, '0')} ${months[d.month - 1]} ${(d.year % 100).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);

    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Container(
          decoration: const BoxDecoration(gradient: AppColors.gradient),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: false,
            iconTheme: const IconThemeData(color: Colors.white),
            title: Text(
              'Design Lab',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.fs(18),
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.tune_rounded, color: Colors.white),
                tooltip: 'Filters',
                onPressed: _openFilterSheet,
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: DecoratedBox(
        decoration: BoxDecoration(
          gradient: AppColors.gradient,
          borderRadius: BorderRadius.circular(28),
        ),
        child: FloatingActionButton.extended(
          backgroundColor: Colors.transparent,
          elevation: 0,
          onPressed: () async {
            final created = await Navigator.push<bool>(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    DesignLabFormScreen(organizationId: widget.organizationId),
              ),
            );
            if (created == true) _fetchDesignLabs(reset: true);
          },
          icon: const Icon(Icons.add, color: Colors.white),
          label: const Text(
            'Create Design',
            style: TextStyle(
              fontFamily: 'Poppins',
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                r.space(16),
                r.space(16),
                r.space(16),
                r.space(8),
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Design name, code...',
                    hintStyle: const TextStyle(
                      fontFamily: 'Poppins',
                      color: AppColors.textMuted,
                      fontSize: 14,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppColors.textMuted,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(
                              Icons.close,
                              color: AppColors.textMuted,
                              size: 18,
                            ),
                            onPressed: () {
                              _searchController.clear();
                              _fetchDesignLabs(reset: true);
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),
            if (_selectedSpaceType != null ||
                _selectedDifficulty != null ||
                _selectedStatus != null)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: r.space(16)),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Wrap(
                    spacing: 8,
                    children: [
                      if (_selectedSpaceType != null)
                        Chip(
                          label: Text(
                            _selectedSpaceType!,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                            ),
                          ),
                          backgroundColor: AppColors.bgItem,
                          onDeleted: () {
                            setState(() => _selectedSpaceType = null);
                            _fetchDesignLabs(reset: true);
                          },
                        ),
                      if (_selectedDifficulty != null)
                        Chip(
                          label: Text(
                            _selectedDifficulty!,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                            ),
                          ),
                          backgroundColor: AppColors.bgItem,
                          onDeleted: () {
                            setState(() => _selectedDifficulty = null);
                            _fetchDesignLabs(reset: true);
                          },
                        ),
                      if (_selectedStatus != null)
                        Chip(
                          label: Text(
                            _selectedStatus!,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                            ),
                          ),
                          backgroundColor: AppColors.bgItem,
                          onDeleted: () {
                            setState(() => _selectedStatus = null);
                            _fetchDesignLabs(reset: true);
                          },
                        ),
                    ],
                  ),
                ),
              ),
            Expanded(child: _buildBody(r)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(ResponsiveHelper r) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.accentBlue),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              color: AppColors.textMuted,
              size: 40,
            ),
            SizedBox(height: r.space(12)),
            Text(
              _error!,
              style: const TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textSecond,
              ),
            ),
            SizedBox(height: r.space(12)),
            TextButton(
              onPressed: () => _fetchDesignLabs(reset: true),
              child: const Text(
                'Retry',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.accentBlue,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (_designLabs.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.design_services_outlined,
              color: AppColors.textMuted,
              size: 40,
            ),
            SizedBox(height: r.space(12)),
            const Text(
              'No designs found',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textSecond,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.accentBlue,
      onRefresh: () => _fetchDesignLabs(reset: true),
      child: ListView.builder(
        controller: _scrollController,
        padding: EdgeInsets.fromLTRB(
          r.space(16),
          r.space(8),
          r.space(16),
          r.space(88), // clear the FAB
        ),
        itemCount: _designLabs.length + (_isLoadingMore ? 1 : 0),
        itemBuilder: (ctx, index) {
          if (index >= _designLabs.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.accentBlue),
              ),
            );
          }
          return _buildDesignLabCard(_designLabs[index], r);
        },
      ),
    );
  }

  // ── Card — matches the Pincode Master card language: colored left
  // accent strip, badges top-right, icon+text meta row, bottom action
  // row with a View button + delete icon. ─────────────────────────────
  Widget _buildDesignLabCard(DesignLab designLab, ResponsiveHelper r) {
    final accentColor = _difficultyColor(designLab.difficultyLevel);
    final images = designLab.referenceImages;

    void openDetail() async {
      final updated = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => DesignLabDetailScreen(
            organizationId: widget.organizationId,
            designLab: designLab,
          ),
        ),
      );
      if (updated == true) _fetchDesignLabs(reset: true);
    }

    return Container(
      margin: EdgeInsets.only(bottom: r.space(12)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Material(
          color: Colors.white,
          child: InkWell(
            onTap: openDetail,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(width: 4, color: accentColor),
                  if (images.isNotEmpty)
                    ClipRRect(
                      child: SizedBox(
                        width: r.space(84),
                        child: Image.network(
                          images.first.url,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              Container(color: AppColors.bgItem),
                        ),
                      ),
                    ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.all(r.space(14)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '#${designLab.designCode ?? ''}',
                                      style: TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: r.fs(9.5),
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textMuted,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      designLab.productName.isEmpty
                                          ? 'Untitled Design'
                                          : designLab.productName,
                                      style: TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: r.fs(15.5),
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.accentBlue,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              _pillBadge(
                                r,
                                label: designLab.difficultyLevel,
                                color: accentColor,
                              ),
                            ],
                          ),
                          SizedBox(height: r.space(12)),
                          Wrap(
                            spacing: 16,
                            runSpacing: 8,
                            children: [
                              _metaItem(
                                r,
                                Icons.person_outline,
                                designLab.designerName.isEmpty
                                    ? '-'
                                    : designLab.designerName,
                              ),
                              _metaItem(
                                r,
                                Icons.chair_alt_outlined,
                                designLab.spaceType.isEmpty
                                    ? '-'
                                    : designLab.spaceType,
                              ),
                              _metaItem(
                                r,
                                Icons.event_outlined,
                                _formatDate(designLab.designDate),
                              ),
                            ],
                          ),
                          SizedBox(height: r.space(12)),
                          Divider(
                            color: AppColors.borderColor.withOpacity(0.1),
                            height: 1,
                          ),
                          SizedBox(height: r.space(10)),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: openDetail,
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(
                                      color: AppColors.accentBlue.withOpacity(
                                        0.4,
                                      ),
                                    ),
                                    foregroundColor: AppColors.accentBlue,
                                    padding: EdgeInsets.symmetric(
                                      vertical: r.space(9),
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.visibility_outlined,
                                    size: 16,
                                  ),
                                  label: Text(
                                    'View',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: r.fs(12.5),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: r.space(8)),
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.redAccent,
                                    size: 19,
                                  ),
                                  onPressed: () => _confirmDelete(designLab),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: r.space(10),
                                    vertical: r.space(9),
                                  ),
                                  constraints: const BoxConstraints(),
                                  visualDensity: VisualDensity.compact,
                                ),
                              ),
                            ],
                          ),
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
    );
  }

  Widget _pillBadge(
    ResponsiveHelper r, {
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: r.fs(10.5),
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  Widget _metaItem(ResponsiveHelper r, IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppColors.textMuted),
        const SizedBox(width: 4),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 140),
          child: Text(
            text,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.fs(11.5),
              color: AppColors.textSecond,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
