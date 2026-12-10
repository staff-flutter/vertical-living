// import 'package:flutter/material.dart';
// import 'package:vertical_living/services/work_library_service.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/views/work_library/widgets/add_work_library_dialog.dart';
// import 'package:vertical_living/views/work_library/work_library_details_page.dart';

// class WorkLibraryPage extends StatefulWidget {
//   final String organisationId;
//   final String userRole;

//   const WorkLibraryPage({
//     Key? key,
//     required this.organisationId,
//     required this.userRole,
//   }) : super(key: key);

//   @override
//   _WorkLibraryPageState createState() => _WorkLibraryPageState();
// }

// class _WorkLibraryPageState extends State<WorkLibraryPage> {
//   late Future<Map<String, dynamic>> _workLibrariesFuture;

//   @override
//   void initState() {
//     super.initState();
//     _workLibrariesFuture = WorkLibraryService.getAllWork(widget.organisationId);
//   }

//   void _refreshList() {
//     setState(() {
//       _workLibrariesFuture = WorkLibraryService.getAllWork(widget.organisationId);
//     });
//   }

//   void _showAddWorkDialog() async {
//     final result = await showDialog(
//       context: context,
//       builder: (_) => AddWorkLibraryDialog(organizationId: widget.organisationId),
//     );

//     if (result == true) {
//       _refreshList();
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);
//     return Scaffold(
//       backgroundColor: Colors.grey[50],
//       appBar: AppBar(
//         elevation: 0,
//         backgroundColor: Colors.white,
//         foregroundColor: Colors.black87,
//         title: const Text(
//           'Work Library SOP',
//           style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
//         ),
//         actions: [
//           Padding(
//             padding: const EdgeInsets.only(right: 16.0),
//             child: ElevatedButton.icon(
//               icon: const Icon(Icons.add_rounded, size: 18),
//               label: const Text('Add Work', style: TextStyle(fontWeight: FontWeight.w500)),
//               onPressed: _showAddWorkDialog,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFF2196F3),
//                 foregroundColor: Colors.white,
//                 elevation: 2,
//                 shadowColor: const Color(0xFF2196F3).withOpacity(0.3),
//                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                 padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               ),
//             ),
//           ),
//         ],
//       ),
//       body: SafeArea(
//         child: FutureBuilder<Map<String, dynamic>>(
//           future: _workLibrariesFuture,
//           builder: (context, snapshot) {
//             if (snapshot.connectionState == ConnectionState.waiting) {
//               return const Center(child: CircularProgressIndicator());
//             } else if (snapshot.hasError) {
//               return Center(child: Text('Error: ${snapshot.error}'));
//             } else if (!snapshot.hasData || snapshot.data!['ok'] == false) {
//               return const Center(child: Text('No work libraries found.'));
//             }

//             final works =
//                 List<Map<String, dynamic>>.from(snapshot.data!['data']);

//             if (works.isEmpty) {
//               return Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(Icons.work_outline, size: 64, color: Colors.grey[400]),
//                     const SizedBox(height: 16),
//                     Text(
//                       'No work libraries found',
//                       style: TextStyle(fontSize: 18, color: Colors.grey[600], fontWeight: FontWeight.w500),
//                     ),
//                     const SizedBox(height: 8),
//                     Text(
//                       'Create your first work library to get started',
//                       style: TextStyle(fontSize: 14, color: Colors.grey[500]),
//                     ),
//                   ],
//                 ),
//               );
//             }

//             return GridView.builder(
//               padding: EdgeInsets.all(responsive.getSpacing(20)),
//               gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                 crossAxisCount: responsive.isMobile ? 1 : (responsive.isTablet ? 2 : 3),
//                 crossAxisSpacing: responsive.getSpacing(20),
//                 mainAxisSpacing: responsive.getSpacing(20),
//                 childAspectRatio: responsive.isMobile ? 2.2 : 2.0,
//               ),
//               itemCount: works.length,
//               itemBuilder: (context, index) {
//                 final work = works[index];
//                 return _WorkLibraryCard(
//                   work: work,
//                   organisationId: widget.organisationId,
//                   onTap: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (context) => WorkLibraryDetailsPage(
//                           workId: work['_id'],
//                           userRole: widget.userRole,
//                           organisationId: widget.organisationId,
//                         ),
//                       ),
//                     ).then((_) => _refreshList());
//                   },
//                   onDelete: () async {
//                     final confirm = await showDialog<bool>(
//                       context: context,
//                       builder: (context) => AlertDialog(
//                         title: const Text('Delete Work Library'),
//                         content: Text('Are you sure you want to delete "${work['workName']}"?'),
//                         actions: [
//                           TextButton(
//                             onPressed: () => Navigator.pop(context, false),
//                             child: const Text('Cancel'),
//                           ),
//                           ElevatedButton(
//                             onPressed: () => Navigator.pop(context, true),
//                             style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//                             child: const Text('Delete'),
//                           ),
//                         ],
//                       ),
//                     );
//                     if (confirm == true) {
//                       final result = await WorkLibraryService.deleteWork(widget.organisationId, work['_id']);
//                       if (result['ok'] == true) {
//                         _refreshList();
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           const SnackBar(content: Text('Work library deleted successfully')),
//                         );
//                       } else {
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           SnackBar(content: Text('Failed to delete: ${result['message']}')),
//                         );
//                       }
//                     }
//                   },
//                 );
//               },
//             );
//           },
//         ),
//       ),
//     );
//   }
// }

// class _WorkLibraryCard extends StatelessWidget {
//   final Map<String, dynamic> work;
//   final String organisationId;
//   final VoidCallback onTap;
//   final VoidCallback onDelete;

//   const _WorkLibraryCard({
//     Key? key,
//     required this.work,
//     required this.organisationId,
//     required this.onTap,
//     required this.onDelete,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     final taskCount = work['tasks']?.length ?? 0;
//     return Container(
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [
//             Colors.white,
//             Colors.grey[50]!,
//           ],
//         ),
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.08),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           onTap: onTap,
//           borderRadius: BorderRadius.circular(16),
//           child: Padding(
//             padding: const EdgeInsets.all(20.0),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(8),
//                       decoration: BoxDecoration(
//                         color: const Color(0xFF2196F3).withOpacity(0.1),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: const Icon(
//                         Icons.work_outline_rounded,
//                         color: Color(0xFF2196F3),
//                         size: 20,
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: Text(
//                         work['workName'] ?? 'Unnamed Work',
//                         style: const TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.w600,
//                           color: Colors.black87,
//                         ),
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                     ),
//                     Container(
//                       decoration: BoxDecoration(
//                         color: Colors.red.withOpacity(0.1),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: IconButton(
//                         onPressed: onDelete,
//                         icon: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 18),
//                         padding: const EdgeInsets.all(8),
//                         constraints: const BoxConstraints(),
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 16),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         work['description'] ?? 'No description available',
//                         style: TextStyle(
//                           color: Colors.grey[600],
//                           fontSize: 13,
//                           height: 1.4,
//                         ),
//                         maxLines: 3,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                       const Spacer(),
//                       Container(
//                         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                         decoration: BoxDecoration(
//                           color: taskCount > 0 ? const Color(0xFF4CAF50).withOpacity(0.1) : Colors.grey.withOpacity(0.1),
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             Icon(
//                               Icons.task_alt_rounded,
//                               size: 14,
//                               color: taskCount > 0 ? const Color(0xFF4CAF50) : Colors.grey[600],
//                             ),
//                             const SizedBox(width: 4),
//                             Text(
//                               '$taskCount Tasks',
//                               style: TextStyle(
//                                 fontWeight: FontWeight.w500,
//                                 fontSize: 12,
//                                 color: taskCount > 0 ? const Color(0xFF4CAF50) : Colors.grey[600],
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:vertical_living/services/work_library_service.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/views/work_library/widgets/add_work_library_dialog.dart';
import 'package:vertical_living/views/work_library/work_library_details_page.dart';
import 'package:vertical_living/theme/app_colors.dart';

class WorkLibraryPage extends StatefulWidget {
  final String organisationId;
  final String userRole;

  const WorkLibraryPage({
    Key? key,
    required this.organisationId,
    required this.userRole,
  }) : super(key: key);

  @override
  _WorkLibraryPageState createState() => _WorkLibraryPageState();
}

class _WorkLibraryPageState extends State<WorkLibraryPage> {
  late Future<Map<String, dynamic>> _workLibrariesFuture;

  // ── All original logic unchanged ──────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _workLibrariesFuture = WorkLibraryService.getAllWork(widget.organisationId);
  }

  void _refreshList() {
    setState(() {
      _workLibrariesFuture = WorkLibraryService.getAllWork(
        widget.organisationId,
      );
    });
  }

  void _showAddWorkDialog() async {
    final result = await showDialog(
      context: context,
      builder: (_) =>
          AddWorkLibraryDialog(organizationId: widget.organisationId),
    );
    if (result == true) _refreshList();
  }

  // ── BUILD ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: FutureBuilder<Map<String, dynamic>>(
          future: _workLibrariesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.accentBlue),
              );
            }
            if (snapshot.hasError) {
              return _buildErrorState(snapshot.error.toString());
            }
            if (!snapshot.hasData || snapshot.data!['ok'] == false) {
              return _buildEmptyState();
            }

            final works = List<Map<String, dynamic>>.from(
              snapshot.data!['data'],
            );

            if (works.isEmpty) return _buildEmptyState();

            return RefreshIndicator(
              color: AppColors.accentBlue,
              onRefresh: () async => _refreshList(),
              child: GridView.builder(
                padding: EdgeInsets.all(responsive.getSpacing(16)),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: responsive.isMobile
                      ? 1
                      : (responsive.isTablet ? 2 : 3),
                  crossAxisSpacing: responsive.getSpacing(14),
                  mainAxisSpacing: responsive.getSpacing(14),
                  // FIX: tall enough so content never overflows
                  childAspectRatio: responsive.isMobile ? 2.0 : 1.8,
                ),
                itemCount: works.length,
                itemBuilder: (context, index) {
                  final work = works[index];
                  return _WorkLibraryCard(
                    work: work,
                    organisationId: widget.organisationId,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => WorkLibraryDetailsPage(
                            workId: work['_id'],
                            userRole: widget.userRole,
                            organisationId: widget.organisationId,
                          ),
                        ),
                      ).then((_) => _refreshList());
                    },
                    onDelete: () => _confirmDelete(work),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar() => AppBar(
    backgroundColor: Colors.white,
    elevation: 0,
    leading: IconButton(
      icon: const Icon(Icons.arrow_back, color: AppColors.textSecond),
      onPressed: () => Navigator.pop(context),
    ),
    titleSpacing: 0,
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Work Library SOP',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        ShaderMask(
          shaderCallback: (b) => AppColors.gradient.createShader(b),
          child: const Text(
            'Standard operating procedures',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 10,
              color: Colors.white,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ],
    ),
    actions: [
      Padding(
        padding: const EdgeInsets.only(right: 12),
        child: GestureDetector(
          onTap: _showAddWorkDialog,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: const BoxDecoration(
              gradient: AppColors.gradient,
              borderRadius: BorderRadius.all(Radius.circular(20)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add_rounded, color: Colors.white, size: 15),
                SizedBox(width: 5),
                Text(
                  'Add Work',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ],
    bottom: PreferredSize(
      preferredSize: const Size.fromHeight(1),
      child: Container(
        height: 1,
        color: AppColors.borderColor.withOpacity(0.12),
      ),
    ),
  );

  // ── Empty state ────────────────────────────────────────────────────────────

  Widget _buildEmptyState() => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              gradient: AppColors.gradient,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.accentBlue.withOpacity(0.25),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(
              Icons.work_outline_rounded,
              color: Colors.white,
              size: 34,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'No Work Libraries Yet',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Tap "Add Work" to create your first SOP.',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              color: AppColors.textMuted,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: _showAddWorkDialog,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accentBlue.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add_rounded, color: Colors.white, size: 16),
                  SizedBox(width: 6),
                  Text(
                    'Create First SOP',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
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

  Widget _buildErrorState(String error) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFFEF4444).withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.error_outline_rounded,
              color: Color(0xFFEF4444),
              size: 30,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Something went wrong',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            error,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              color: AppColors.textMuted,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: _refreshList,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Retry',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  // ── Delete dialog ──────────────────────────────────────────────────────────

  void _confirmDelete(Map<String, dynamic> work) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        titlePadding: EdgeInsets.zero,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            gradient: AppColors.gradient,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Delete "${work['workName']}"?',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(context, false),
                child: const Icon(Icons.close, color: Colors.white, size: 18),
              ),
            ],
          ),
        ),
        content: const Text(
          'Are you sure you want to delete this work library? This action cannot be undone.',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            color: AppColors.textSecond,
            height: 1.5,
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
          GestureDetector(
            onTap: () => Navigator.pop(context, true),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Delete',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final result = await WorkLibraryService.deleteWork(
        widget.organisationId,
        work['_id'],
      );
      if (!mounted) return;
      if (result['ok'] == true) {
        _refreshList();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Work library deleted successfully')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete: ${result['message']}')),
        );
      }
    }
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  WORK LIBRARY CARD
// ═══════════════════════════════════════════════════════════════════════════════

class _WorkLibraryCard extends StatelessWidget {
  final Map<String, dynamic> work;
  final String organisationId;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _WorkLibraryCard({
    Key? key,
    required this.work,
    required this.organisationId,
    required this.onTap,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final taskCount = work['tasks']?.length ?? 0;
    final hasDesc = (work['description'] ?? '').toString().trim().isNotEmpty;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderColor.withOpacity(0.12)),
          boxShadow: [
            BoxShadow(
              color: AppColors.accentBlue.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left accent bar
              Container(
                width: 4,
                decoration: const BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16),
                    bottomLeft: Radius.circular(16),
                  ),
                ),
              ),
              // Content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Top row: icon + name + delete
                      Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              gradient: AppColors.gradient,
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: const Icon(
                              Icons.work_outline_rounded,
                              color: Colors.white,
                              size: 17,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              work['workName'] ?? 'Unnamed Work',
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: onDelete,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(
                                  0xFFEF4444,
                                ).withOpacity(0.08),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.delete_outline_rounded,
                                color: Color(0xFFEF4444),
                                size: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        height: 1,
                        color: AppColors.borderColor.withOpacity(0.1),
                      ),
                      const SizedBox(height: 10),
                      // Description
                      Text(
                        hasDesc
                            ? work['description']
                            : 'No description available.',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11,
                          color: hasDesc
                              ? AppColors.textSecond
                              : AppColors.textMuted,
                          height: 1.5,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 10),
                      // Task count badge + arrow
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: taskCount > 0
                                  ? const Color(0xFF10B981).withOpacity(0.1)
                                  : AppColors.bgItem,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: taskCount > 0
                                    ? const Color(0xFF10B981).withOpacity(0.3)
                                    : AppColors.borderColor.withOpacity(0.2),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.task_alt_rounded,
                                  size: 12,
                                  color: taskCount > 0
                                      ? const Color(0xFF10B981)
                                      : AppColors.textMuted,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '$taskCount Task${taskCount == 1 ? '' : 's'}',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w600,
                                    fontSize: 10,
                                    color: taskCount > 0
                                        ? const Color(0xFF10B981)
                                        : AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          ShaderMask(
                            shaderCallback: (b) =>
                                AppColors.gradient.createShader(b),
                            child: const Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 12,
                              color: Colors.white,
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
    );
  }
}
