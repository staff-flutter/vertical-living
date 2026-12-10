// import 'package:flutter/material.dart';
// import 'package:vertical_living/services/tools/tool_master_service.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:intl/intl.dart';

// class ToolHistoryPage extends StatefulWidget {
//   const ToolHistoryPage({super.key});

//   @override
//   State<ToolHistoryPage> createState() => _ToolHistoryPageState();
// }

// class _ToolHistoryPageState extends State<ToolHistoryPage> {
//   List<Map<String, dynamic>> _tools = [];
//   List<Map<String, dynamic>> _toolHistory = [];
//   String? _selectedToolId;
//   bool _isLoadingTools = true;
//   bool _isLoadingHistory = false;

//   @override
//   void initState() {
//     super.initState();
//     _loadTools();
//   }

//   Future<void> _loadTools() async {
//     try {
//       final response = await ToolMasterService.getAllTools(
//         organizationId: '6881a8c24a56bad430507bb8',
//       );
//       if (response['ok'] == true) {
//         setState(() {
//           _tools = List<Map<String, dynamic>>.from(response['data'] ?? []);
//           _isLoadingTools = false;
//         });
//       } else {
//         setState(() => _isLoadingTools = false);
//         ToastHelper.showError('Failed to load tools');
//       }
//     } catch (e) {
//       setState(() => _isLoadingTools = false);
//       ToastHelper.showError('Failed to load tools');
//     }
//   }

//   Future<void> _loadToolHistory(String toolId) async {
//     setState(() => _isLoadingHistory = true);
//     try {
//       final response = await ToolMasterService.getToolHistory(
//         toolId: toolId,
//         organizationId: '6881a8c24a56bad430507bb8',
//       );
//       if (response['ok'] == true) {
//         setState(() {
//           _toolHistory = List<Map<String, dynamic>>.from(response['data'] ?? []);
//           _isLoadingHistory = false;
//         });
//       } else {
//         setState(() => _isLoadingHistory = false);
//         ToastHelper.showError('Failed to load history');
//       }
//     } catch (e) {
//       setState(() => _isLoadingHistory = false);
//       ToastHelper.showError('Failed to load history');
//     }
//   }

//   Color _getStatusColor(String? status) {
//     switch (status?.toLowerCase()) {
//       case 'good':
//         return const Color(0xFF10B981);
//       case 'damaged':
//         return const Color(0xFFEF4444);
//       case 'maintenance':
//       case 'pending':
//         return const Color(0xFFF59E0B);
//       case 'returned':
//         return const Color(0xFF3B82F6);
//       default:
//         return const Color(0xFF10B981);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);

//     return Scaffold(
//       backgroundColor: const Color(0xFFF8FAFC),
//       appBar: AppBar(
//         title: const Text(
//           'Tool History',
//           style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
//         ),
//         backgroundColor: const Color(0xFF3B82F6),
//         elevation: 0,
//         iconTheme: const IconThemeData(color: Colors.white),
//       ),
//       body: Padding(
//         padding: r.getPagePadding(),
//         child: Column(
//           children: [
//             Container(
//               padding: r.getCardPadding(),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(16),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.08),
//                     blurRadius: 20,
//                     offset: const Offset(0, 4),
//                   ),
//                 ],
//               ),
//               child: DropdownButtonFormField<String>(
//                 value: _selectedToolId,
//                 isExpanded: true,
//                 decoration: InputDecoration(
//                   labelText: 'Select Tool',
//                   prefixIcon: const Icon(Icons.build, color: Color(0xFF3B82F6)),
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                     borderSide: BorderSide(color: Colors.grey.shade300),
//                   ),
//                   focusedBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                     borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
//                   ),
//                   contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//                 ),
//                 items: _tools.map<DropdownMenuItem<String>>((tool) {
//                   return DropdownMenuItem<String>(
//                     value: tool['_id'],
//                     child: Text(
//                       '${tool['toolName']} - ${tool['toolCode']}',
//                       style: const TextStyle(fontSize: 14),
//                     ),
//                   );
//                 }).toList(),
//                 onChanged: _isLoadingTools ? null : (value) {
//                   setState(() => _selectedToolId = value);
//                   if (value != null) {
//                     _loadToolHistory(value);
//                   }
//                 },
//               ),
//             ),
//             SizedBox(height: r.getSpacing(24)),
//             if (_isLoadingHistory)
//               const Expanded(child: Center(child: CircularProgressIndicator()))
//             else if (_selectedToolId == null)
//               Expanded(
//                 child: Center(
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Icon(Icons.history, size: 64, color: Colors.grey.shade400),
//                       SizedBox(height: r.getSpacing(16)),
//                       Text(
//                         'Select a tool to view history',
//                         style: TextStyle(
//                           fontSize: r.getFontSize(16),
//                           color: Colors.grey.shade600,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               )
//             else if (_toolHistory.isEmpty)
//               Expanded(
//                 child: Center(
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Icon(Icons.history, size: 64, color: Colors.grey.shade400),
//                       SizedBox(height: r.getSpacing(16)),
//                       Text(
//                         'No history found for this tool',
//                         style: TextStyle(
//                           fontSize: r.getFontSize(16),
//                           color: Colors.grey.shade600,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               )
//             else
//               Expanded(
//                 child: ListView.builder(
//                   itemCount: _toolHistory.length,
//                   itemBuilder: (context, index) {
//                     final log = _toolHistory[index];
//                     final bool isIssue = log['eventType'] == 'ISSUE';
//                     final Color eventColor = isIssue ? const Color(0xFF10B981) : const Color(0xFFF59E0B);
//                     final DateTime date = DateTime.parse(log['date']);
//                     final String formattedDate = DateFormat('dd-MM-yyyy').format(date);
//                     final String formattedTime = DateFormat('hh:mm:ss a').format(date);

//                     return Padding(
//                       padding: const EdgeInsets.symmetric(vertical: 8.0),
//                       child: Row(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Column(
//                             children: [
//                               Container(
//                                 padding: const EdgeInsets.all(8),
//                                 decoration: BoxDecoration(
//                                   color: eventColor,
//                                   shape: BoxShape.circle,
//                                 ),
//                                 child: Icon(
//                                   isIssue ? Icons.arrow_upward : Icons.arrow_downward,
//                                   color: Colors.white,
//                                   size: 16,
//                                 ),
//                               ),
//                               if (index < _toolHistory.length - 1)
//                                 Container(
//                                   width: 2,
//                                   height: 80,
//                                   color: Colors.grey.shade300,
//                                 ),
//                             ],
//                           ),
//                           SizedBox(width: r.getSpacing(16)),
//                           Expanded(
//                             child: Container(
//                               padding: r.getCardPadding(),
//                               decoration: BoxDecoration(
//                                 color: Colors.white,
//                                 borderRadius: BorderRadius.circular(12),
//                                 boxShadow: [
//                                   BoxShadow(
//                                     color: Colors.black.withOpacity(0.05),
//                                     blurRadius: 10,
//                                     offset: const Offset(0, 2),
//                                   ),
//                                 ],
//                               ),
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Row(
//                                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                     children: [
//                                       Container(
//                                         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                                         decoration: BoxDecoration(
//                                           color: eventColor.withOpacity(0.15),
//                                           borderRadius: BorderRadius.circular(20),
//                                         ),
//                                         child: Text(
//                                           log['eventType'],
//                                           style: TextStyle(
//                                             color: eventColor,
//                                             fontWeight: FontWeight.w600,
//                                             fontSize: 12,
//                                           ),
//                                         ),
//                                       ),
//                                       Text(
//                                         '$formattedDate  $formattedTime',
//                                         style: TextStyle(
//                                           fontSize: r.getFontSize(12),
//                                           color: Colors.grey.shade600,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                   SizedBox(height: r.getSpacing(12)),
//                                   _buildLogDetailRow(r, Icons.person_outline, 'Worker', log['workerName']),
//                                   _buildLogDetailRow(r, Icons.assignment_outlined, 'Project', log['projectId']),
//                                   _buildLogDetailRow(r, Icons.storage_outlined, 'Storage', log['roomData']),
//                                   _buildLogDetailRow(r, Icons.person, 'Staff', log['staffName']),
//                                   if (log['status'] != null)
//                                     _buildLogDetailRow(
//                                       r,
//                                       Icons.check_circle_outline,
//                                       'Status',
//                                       log['status'],
//                                       textColor: _getStatusColor(log['status']),
//                                     ),
//                                   if (log['photos'] != null && (log['photos'] as List).isNotEmpty)
//                                     _buildPhotosSection(r, log['photos']),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     );
//                   },
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildLogDetailRow(ResponsiveHelper r, IconData icon, String label, String? value, {Color? textColor}) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4.0),
//       child: Row(
//         children: [
//           Icon(icon, size: r.getIconSize(16), color: Colors.grey.shade600),
//           SizedBox(width: r.getSpacing(8)),
//           Text(
//             '$label:',
//             style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w500, color: Colors.grey.shade700),
//           ),
//           SizedBox(width: r.getSpacing(8)),
//           Text(
//             value ?? 'N/A',
//             style: TextStyle(fontSize: r.getFontSize(14), color: textColor ?? Colors.black87),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildPhotosSection(ResponsiveHelper r, List<dynamic> photos) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         SizedBox(height: r.getSpacing(8)),
//         Row(
//           children: [
//             Icon(Icons.image_outlined, size: r.getIconSize(16), color: Colors.grey.shade600),
//             SizedBox(width: r.getSpacing(8)),
//             Text(
//               'Photos (${photos.length}):',
//               style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w500, color: Colors.grey.shade700),
//             ),
//           ],
//         ),
//         SizedBox(height: r.getSpacing(8)),
//         Container(
//           height: 80,
//           child: ListView.builder(
//             scrollDirection: Axis.horizontal,
//             itemCount: photos.length,
//             itemBuilder: (context, index) {
//               final photo = photos[index];
//               return GestureDetector(
//                 onTap: () => _showFullScreenGallery(context, photos, index),
//                 child: Container(
//                   margin: const EdgeInsets.only(right: 8),
//                   width: 80,
//                   height: 80,
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(8),
//                     border: Border.all(color: Colors.grey.shade300),
//                   ),
//                   child: ClipRRect(
//                     borderRadius: BorderRadius.circular(8),
//                     child: Image.network(
//                       photo['photo']['url'] ?? '',
//                       fit: BoxFit.cover,
//                       errorBuilder: (context, error, stackTrace) => Container(
//                         color: Colors.grey.shade200,
//                         child: Icon(Icons.broken_image, color: Colors.grey.shade400),
//                       ),
//                     ),
//                   ),
//                 ),
//               );
//             },
//           ),
//         ),
//       ],
//     );
//   }

//   void _showFullScreenGallery(BuildContext context, List<dynamic> photos, int initialIndex) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => _FullScreenGallery(
//           photos: photos,
//           initialIndex: initialIndex,
//         ),
//       ),
//     );
//   }
// }

// class _FullScreenGallery extends StatefulWidget {
//   final List<dynamic> photos;
//   final int initialIndex;

//   const _FullScreenGallery({
//     required this.photos,
//     required this.initialIndex,
//   });

//   @override
//   State<_FullScreenGallery> createState() => _FullScreenGalleryState();
// }

// class _FullScreenGalleryState extends State<_FullScreenGallery> {
//   late PageController _pageController;
//   late int _currentIndex;

//   @override
//   void initState() {
//     super.initState();
//     _currentIndex = widget.initialIndex;
//     _pageController = PageController(initialPage: widget.initialIndex);
//   }

//   @override
//   void dispose() {
//     _pageController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.black,
//       appBar: AppBar(
//         backgroundColor: Colors.black,
//         iconTheme: const IconThemeData(color: Colors.white),
//         title: Text(
//           '${_currentIndex + 1} of ${widget.photos.length}',
//           style: const TextStyle(color: Colors.white),
//         ),
//         elevation: 0,
//       ),
//       body: PageView.builder(
//         controller: _pageController,
//         onPageChanged: (index) => setState(() => _currentIndex = index),
//         itemCount: widget.photos.length,
//         itemBuilder: (context, index) {
//           final photo = widget.photos[index];
//           return InteractiveViewer(
//             child: Center(
//               child: Image.network(
//                 photo['photo']['url'] ?? '',
//                 fit: BoxFit.contain,
//                 errorBuilder: (context, error, stackTrace) => const Center(
//                   child: Icon(
//                     Icons.broken_image,
//                     color: Colors.white,
//                     size: 64,
//                   ),
//                 ),
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }}
import 'package:flutter/material.dart';
import 'package:vertical_living/services/tools/tool_master_service.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:intl/intl.dart';

class ToolHistoryPage extends StatefulWidget {
  const ToolHistoryPage({super.key});

  @override
  State<ToolHistoryPage> createState() => _ToolHistoryPageState();
}

class _ToolHistoryPageState extends State<ToolHistoryPage> {
  List<Map<String, dynamic>> _tools = [];
  List<Map<String, dynamic>> _toolHistory = [];
  String? _selectedToolId;
  bool _isLoadingTools = true;
  bool _isLoadingHistory = false;

  // ── All original logic unchanged ──────────────────────────────

  @override
  void initState() {
    super.initState();
    _loadTools();
  }

  Future<void> _loadTools() async {
    try {
      final response = await ToolMasterService.getAllTools(
        organizationId: '6881a8c24a56bad430507bb8',
      );
      if (response['ok'] == true) {
        setState(() {
          _tools = List<Map<String, dynamic>>.from(response['data'] ?? []);
          _isLoadingTools = false;
        });
      } else {
        setState(() => _isLoadingTools = false);
        ToastHelper.showError('Failed to load tools');
      }
    } catch (_) {
      setState(() => _isLoadingTools = false);
      ToastHelper.showError('Failed to load tools');
    }
  }

  Future<void> _loadToolHistory(String toolId) async {
    setState(() => _isLoadingHistory = true);
    try {
      final response = await ToolMasterService.getToolHistory(
        toolId: toolId,
        organizationId: '6881a8c24a56bad430507bb8',
      );
      if (response['ok'] == true) {
        setState(() {
          _toolHistory = List<Map<String, dynamic>>.from(
            response['data'] ?? [],
          );
          _isLoadingHistory = false;
        });
      } else {
        setState(() => _isLoadingHistory = false);
        ToastHelper.showError('Failed to load history');
      }
    } catch (_) {
      setState(() => _isLoadingHistory = false);
      ToastHelper.showError('Failed to load history');
    }
  }

  // ── BUILD ──────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: AppBar(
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
              'Tool History',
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
                'Track tool usage & movement',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 10,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: AppColors.borderColor.withOpacity(0.12),
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildToolSelector(),
              const SizedBox(height: 16),
              Expanded(child: _buildHistoryContent()),
            ],
          ),
        ),
      ),
    );
  }

  // ── Tool selector ──────────────────────────────────────────────

  Widget _buildToolSelector() => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.borderColor.withOpacity(0.12)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.build_outlined,
                color: Colors.white,
                size: 15,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'Select Tool',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(height: 1, color: AppColors.borderColor.withOpacity(0.1)),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: _selectedToolId,
          isExpanded: true,
          dropdownColor: Colors.white,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            color: AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: 'Choose a tool to view history...',
            hintStyle: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              color: AppColors.textMuted,
            ),
            prefixIcon: const Icon(
              Icons.build_outlined,
              color: AppColors.accentBlue,
              size: 16,
            ),
            filled: true,
            fillColor: AppColors.bgItem,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: AppColors.borderColor.withOpacity(0.2),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: AppColors.accentBlue.withOpacity(0.4),
              ),
            ),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              vertical: 12,
              horizontal: 12,
            ),
          ),
          items: _tools
              .map<DropdownMenuItem<String>>(
                (tool) => DropdownMenuItem<String>(
                  value: tool['_id'],
                  child: Text(
                    '${tool['toolName']} — ${tool['toolCode']}',
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: _isLoadingTools
              ? null
              : (value) {
                  setState(() => _selectedToolId = value);
                  if (value != null) _loadToolHistory(value);
                },
        ),
      ],
    ),
  );

  // ── History content ────────────────────────────────────────────

  Widget _buildHistoryContent() {
    if (_isLoadingHistory) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.accentBlue),
      );
    }
    if (_selectedToolId == null) {
      return _emptyState(
        icon: Icons.history_rounded,
        title: 'No Tool Selected',
        subtitle: 'Choose a tool above to view its history',
      );
    }
    if (_toolHistory.isEmpty) {
      return _emptyState(
        icon: Icons.history_rounded,
        title: 'No History Found',
        subtitle: 'This tool has no recorded events yet',
      );
    }
    return ListView.builder(
      itemCount: _toolHistory.length,
      itemBuilder: (_, index) => _buildTimelineItem(index),
    );
  }

  Widget _emptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 68,
          height: 68,
          decoration: BoxDecoration(
            gradient: AppColors.gradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.accentBlue.withOpacity(0.22),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 32),
        ),
        const SizedBox(height: 16),
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            color: AppColors.textMuted,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );

  // ── Timeline item ──────────────────────────────────────────────

  Widget _buildTimelineItem(int index) {
    final log = _toolHistory[index];
    final isIssue = log['eventType'] == 'ISSUE';
    final isLast = index == _toolHistory.length - 1;
    final date = DateTime.parse(log['date']);
    final fmtDate = DateFormat('dd-MM-yyyy').format(date);
    final fmtTime = DateFormat('hh:mm:ss a').format(date);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Timeline spine ──────────────────────────────────
          SizedBox(
            width: 36,
            child: Column(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accentBlue.withOpacity(0.25),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    isIssue
                        ? Icons.arrow_upward_rounded
                        : Icons.arrow_downward_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 100,
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.accentBlue.withOpacity(0.4),
                          AppColors.accentBlue.withOpacity(0.05),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // ── Log card ────────────────────────────────────────
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 4),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.borderColor.withOpacity(0.12),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Event badge + date
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          gradient: AppColors.gradient,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          log['eventType'] ?? 'EVENT',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 10,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Flexible(
                        child: Text(
                          '$fmtDate  $fmtTime',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 10,
                            color: AppColors.textMuted,
                          ),
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.right,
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

                  _detailRow(Icons.person_outline, 'Worker', log['workerName']),
                  _detailRow(
                    Icons.assignment_outlined,
                    'Project',
                    log['projectId'],
                  ),
                  _detailRow(
                    Icons.storage_outlined,
                    'Storage',
                    log['roomData'],
                  ),
                  _detailRow(
                    Icons.person_pin_outlined,
                    'Staff',
                    log['staffName'],
                  ),
                  if (log['status'] != null)
                    _detailRow(
                      Icons.check_circle_outline,
                      'Status',
                      log['status'],
                      valueColor: AppColors.accentBlue,
                    ),
                  if (log['photos'] != null &&
                      (log['photos'] as List).isNotEmpty)
                    _buildPhotosSection(log['photos'] as List),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(
    IconData icon,
    String label,
    String? value, {
    Color? valueColor,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: AppColors.accentBlue),
        const SizedBox(width: 6),
        Text(
          '$label: ',
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecond,
          ),
        ),
        Expanded(
          child: Text(
            value ?? 'N/A',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              color: valueColor ?? AppColors.textPrimary,
              fontWeight: valueColor != null
                  ? FontWeight.w600
                  : FontWeight.w400,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    ),
  );

  Widget _buildPhotosSection(List<dynamic> photos) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: 8),
      Container(height: 1, color: AppColors.borderColor.withOpacity(0.1)),
      const SizedBox(height: 8),
      Row(
        children: [
          const Icon(
            Icons.image_outlined,
            size: 14,
            color: AppColors.accentBlue,
          ),
          const SizedBox(width: 6),
          Text(
            'Photos (${photos.length})',
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecond,
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      SizedBox(
        height: 80,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: photos.length,
          itemBuilder: (_, i) {
            final photo = photos[i];
            return GestureDetector(
              onTap: () => _showFullScreenGallery(context, photos, i),
              child: Container(
                margin: const EdgeInsets.only(right: 8),
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.borderColor.withOpacity(0.2),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    photo['photo']['url'] ?? '',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: AppColors.bgItem,
                      child: const Icon(
                        Icons.broken_image,
                        color: AppColors.textMuted,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ],
  );

  void _showFullScreenGallery(
    BuildContext context,
    List<dynamic> photos,
    int initialIndex,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            _FullScreenGallery(photos: photos, initialIndex: initialIndex),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  FULL SCREEN GALLERY
// ═══════════════════════════════════════════════════════════════

class _FullScreenGallery extends StatefulWidget {
  final List<dynamic> photos;
  final int initialIndex;

  const _FullScreenGallery({required this.photos, required this.initialIndex});

  @override
  State<_FullScreenGallery> createState() => _FullScreenGalleryState();
}

class _FullScreenGalleryState extends State<_FullScreenGallery> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            onPageChanged: (i) => setState(() => _currentIndex = i),
            itemCount: widget.photos.length,
            itemBuilder: (_, i) {
              final photo = widget.photos[i];
              return InteractiveViewer(
                child: Center(
                  child: Image.network(
                    photo['photo']['url'] ?? '',
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Center(
                      child: Icon(
                        Icons.broken_image,
                        color: Colors.white,
                        size: 64,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          // Top overlay
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      gradient: AppColors.gradient,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${_currentIndex + 1} / ${widget.photos.length}',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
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
}
