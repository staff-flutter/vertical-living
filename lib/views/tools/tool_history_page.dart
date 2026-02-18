import 'package:flutter/material.dart';
import 'package:vertical_living/services/tools/tool_master_service.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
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
    } catch (e) {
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
          _toolHistory = List<Map<String, dynamic>>.from(response['data'] ?? []);
          _isLoadingHistory = false;
        });
      } else {
        setState(() => _isLoadingHistory = false);
        ToastHelper.showError('Failed to load history');
      }
    } catch (e) {
      setState(() => _isLoadingHistory = false);
      ToastHelper.showError('Failed to load history');
    }
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'good':
        return const Color(0xFF10B981);
      case 'damaged':
        return const Color(0xFFEF4444);
      case 'maintenance':
      case 'pending':
        return const Color(0xFFF59E0B);
      case 'returned':
        return const Color(0xFF3B82F6);
      default:
        return const Color(0xFF10B981);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Tool History',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFF3B82F6),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: r.getPagePadding(),
        child: Column(
          children: [
            Container(
              padding: r.getCardPadding(),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: DropdownButtonFormField<String>(
                value: _selectedToolId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'Select Tool',
                  prefixIcon: const Icon(Icons.build, color: Color(0xFF3B82F6)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                ),
                items: _tools.map<DropdownMenuItem<String>>((tool) {
                  return DropdownMenuItem<String>(
                    value: tool['_id'],
                    child: Text(
                      '${tool['toolName']} - ${tool['toolCode']}',
                      style: const TextStyle(fontSize: 14),
                    ),
                  );
                }).toList(),
                onChanged: _isLoadingTools ? null : (value) {
                  setState(() => _selectedToolId = value);
                  if (value != null) {
                    _loadToolHistory(value);
                  }
                },
              ),
            ),
            SizedBox(height: r.getSpacing(24)),
            if (_isLoadingHistory)
              const Expanded(child: Center(child: CircularProgressIndicator()))
            else if (_selectedToolId == null)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history, size: 64, color: Colors.grey.shade400),
                      SizedBox(height: r.getSpacing(16)),
                      Text(
                        'Select a tool to view history',
                        style: TextStyle(
                          fontSize: r.getFontSize(16),
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else if (_toolHistory.isEmpty)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history, size: 64, color: Colors.grey.shade400),
                      SizedBox(height: r.getSpacing(16)),
                      Text(
                        'No history found for this tool',
                        style: TextStyle(
                          fontSize: r.getFontSize(16),
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Expanded(
                child: ListView.builder(
                  itemCount: _toolHistory.length,
                  itemBuilder: (context, index) {
                    final log = _toolHistory[index];
                    final bool isIssue = log['eventType'] == 'ISSUE';
                    final Color eventColor = isIssue ? const Color(0xFF10B981) : const Color(0xFFF59E0B);
                    final DateTime date = DateTime.parse(log['date']);
                    final String formattedDate = DateFormat('dd-MM-yyyy').format(date);
                    final String formattedTime = DateFormat('hh:mm:ss a').format(date);

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: eventColor,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  isIssue ? Icons.arrow_upward : Icons.arrow_downward,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                              if (index < _toolHistory.length - 1)
                                Container(
                                  width: 2,
                                  height: 80,
                                  color: Colors.grey.shade300,
                                ),
                            ],
                          ),
                          SizedBox(width: r.getSpacing(16)),
                          Expanded(
                            child: Container(
                              padding: r.getCardPadding(),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: eventColor.withOpacity(0.15),
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          log['eventType'],
                                          style: TextStyle(
                                            color: eventColor,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '$formattedDate  $formattedTime',
                                        style: TextStyle(
                                          fontSize: r.getFontSize(12),
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: r.getSpacing(12)),
                                  _buildLogDetailRow(r, Icons.person_outline, 'Worker', log['workerName']),
                                  _buildLogDetailRow(r, Icons.assignment_outlined, 'Project', log['projectId']),
                                  _buildLogDetailRow(r, Icons.storage_outlined, 'Storage', log['roomData']),
                                  _buildLogDetailRow(r, Icons.person, 'Staff', log['staffName']),
                                  if (log['status'] != null)
                                    _buildLogDetailRow(
                                      r,
                                      Icons.check_circle_outline,
                                      'Status',
                                      log['status'],
                                      textColor: _getStatusColor(log['status']),
                                    ),
                                  if (log['photos'] != null && (log['photos'] as List).isNotEmpty)
                                    _buildPhotosSection(r, log['photos']),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogDetailRow(ResponsiveHelper r, IconData icon, String label, String? value, {Color? textColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, size: r.getIconSize(16), color: Colors.grey.shade600),
          SizedBox(width: r.getSpacing(8)),
          Text(
            '$label:',
            style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w500, color: Colors.grey.shade700),
          ),
          SizedBox(width: r.getSpacing(8)),
          Text(
            value ?? 'N/A',
            style: TextStyle(fontSize: r.getFontSize(14), color: textColor ?? Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotosSection(ResponsiveHelper r, List<dynamic> photos) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: r.getSpacing(8)),
        Row(
          children: [
            Icon(Icons.image_outlined, size: r.getIconSize(16), color: Colors.grey.shade600),
            SizedBox(width: r.getSpacing(8)),
            Text(
              'Photos (${photos.length}):',
              style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w500, color: Colors.grey.shade700),
            ),
          ],
        ),
        SizedBox(height: r.getSpacing(8)),
        Container(
          height: 80,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: photos.length,
            itemBuilder: (context, index) {
              final photo = photos[index];
              return GestureDetector(
                onTap: () => _showFullScreenGallery(context, photos, index),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      photo['photo']['url'] ?? '',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: Colors.grey.shade200,
                        child: Icon(Icons.broken_image, color: Colors.grey.shade400),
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
  }

  void _showFullScreenGallery(BuildContext context, List<dynamic> photos, int initialIndex) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _FullScreenGallery(
          photos: photos,
          initialIndex: initialIndex,
        ),
      ),
    );
  }
}

class _FullScreenGallery extends StatefulWidget {
  final List<dynamic> photos;
  final int initialIndex;

  const _FullScreenGallery({
    required this.photos,
    required this.initialIndex,
  });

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
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          '${_currentIndex + 1} of ${widget.photos.length}',
          style: const TextStyle(color: Colors.white),
        ),
        elevation: 0,
      ),
      body: PageView.builder(
        controller: _pageController,
        onPageChanged: (index) => setState(() => _currentIndex = index),
        itemCount: widget.photos.length,
        itemBuilder: (context, index) {
          final photo = widget.photos[index];
          return InteractiveViewer(
            child: Center(
              child: Image.network(
                photo['photo']['url'] ?? '',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Center(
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
    );
  }}