import 'package:flutter/material.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/tools/tool_room_service.dart';
import 'package:vertical_living/services/tools/tool_otp_service.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/views/tools/tool_placeholder_screens.dart' hide CreateToolRoomPage;
import 'package:vertical_living/views/tools/add_tool_room_page.dart';
import 'package:vertical_living/views/tools/tool_room_details_page.dart';

class ToolRoomsPage extends StatefulWidget {
  final Organization organization;
  final UserRole userRole;

  const ToolRoomsPage({
    Key? key,
    required this.organization,
    required this.userRole,
  }) : super(key: key);

  @override
  State<ToolRoomsPage> createState() => _ToolRoomsPageState();
}

class _ToolRoomsPageState extends State<ToolRoomsPage> {
  List<Map<String, dynamic>> _toolRooms = [];
  List<Map<String, dynamic>> _filteredToolRooms = [];
  bool _isLoading = true;
  bool _isFiltersExpanded = false;
  
  // Filter controllers
  final _searchController = TextEditingController();
  final _locationController = TextEditingController();
  String _selectedStatus = 'All';

  @override
  void initState() {
    super.initState();
    _loadToolRooms();
    _searchController.addListener(_applyFilters);
    _locationController.addListener(_applyFilters);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _loadToolRooms() async {
    setState(() => _isLoading = true);
    try {
      final response = await ToolOtpService.getAllToolRooms(widget.organization.id);
      if (response['ok'] == true) {
        setState(() {
          _toolRooms = List<Map<String, dynamic>>.from(response['data'] ?? []);
          _filteredToolRooms = _toolRooms;
        });
      } else {
        ToastHelper.showError(response['message'] ?? 'Failed to load tool rooms');
      }
    } catch (e) {
      ToastHelper.showError('Failed to load tool rooms');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _applyFilters() {
    final searchQuery = _searchController.text.toLowerCase();
    final locationQuery = _locationController.text.toLowerCase();
    
    setState(() {
      _filteredToolRooms = _toolRooms.where((room) {
        final name = (room['toolRoomName'] ?? '').toLowerCase();
        final location = (room['location'] ?? '').toLowerCase();
        final isActive = room['isActive'] ?? true;
        
        bool matchesSearch = name.contains(searchQuery);
        bool matchesLocation = location.contains(locationQuery);
        bool matchesStatus = _selectedStatus == 'All' ||
            (_selectedStatus == 'Active' && isActive) ||
            (_selectedStatus == 'Inactive' && !isActive);
        
        return matchesSearch && matchesLocation && matchesStatus;
      }).toList();
    });
  }

  Future<void> _deleteToolRoom(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Tool Room'),
        content: const Text('Are you sure you want to delete this tool room?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final response = await ToolRoomService.deleteToolRoom(id);
        if (response['ok'] == true) {
          ToastHelper.showSuccess('Tool room deleted successfully');
          _loadToolRooms();
        } else {
          ToastHelper.showError(response['message'] ?? 'Failed to delete tool room');
        }
      } catch (e) {
        ToastHelper.showError('Failed to delete tool room');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    
    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          title: Text(
            'Tool Rooms',
            style: TextStyle(
              fontSize: r.getFontSize(18),
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          backgroundColor: const Color(0xFF3B82F6),
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
          actions: [
            IconButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CreateToolRoomPage(
                    organization: widget.organization,
                    userRole: widget.userRole,
                  ),
                ),
              ).then((_) => _loadToolRooms()),
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  _buildFiltersSection(r),
                  Expanded(child: _buildToolRoomsTable(r)),
                ],
              ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CreateToolRoomPage(
                organization: widget.organization,
                userRole: widget.userRole,
              ),
            ),
          ).then((_) => _loadToolRooms()),
          backgroundColor: const Color(0xFF3B82F6),
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildFiltersSection(ResponsiveHelper r) {
    return Container(
      margin: r.getPagePadding(),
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
        children: [
          InkWell(
            onTap: () {
              setState(() {
                _isFiltersExpanded = !_isFiltersExpanded;
              });
            },
            child: Container(
              padding: r.getCardPadding(),
              child: Row(
                children: [
                  const Icon(Icons.filter_list, color: Color(0xFF3B82F6)),
                  SizedBox(width: r.getSpacing(8)),
                  Text(
                    'Filters',
                    style: TextStyle(
                      fontSize: r.getFontSize(16),
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1F2937),
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    _isFiltersExpanded ? Icons.expand_less : Icons.expand_more,
                    color: const Color(0xFF6B7280),
                  ),
                ],
              ),
            ),
          ),
          if (_isFiltersExpanded) ...[
            const Divider(height: 1),
            Padding(
              padding: r.getCardPadding(),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            labelText: 'Search Room',
                            hintText: 'Enter room name...',
                            prefixIcon: const Icon(Icons.search),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: r.getSpacing(16)),
                      Expanded(
                        child: TextField(
                          controller: _locationController,
                          decoration: InputDecoration(
                            labelText: 'Physical Location',
                            hintText: 'Enter location...',
                            prefixIcon: const Icon(Icons.location_on),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: r.getSpacing(16)),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedStatus,
                          decoration: InputDecoration(
                            labelText: 'Operational Status',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          items: ['All', 'Active', 'Inactive']
                              .map((status) => DropdownMenuItem(
                                    value: status,
                                    child: Text(status),
                                  ))
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedStatus = value!;
                            });
                            _applyFilters();
                          },
                        ),
                      ),
                      SizedBox(width: r.getSpacing(16)),
                      ElevatedButton(
                        onPressed: () {
                          _searchController.clear();
                          _locationController.clear();
                          setState(() {
                            _selectedStatus = 'All';
                          });
                          _applyFilters();
                        },
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildToolRoomsTable(ResponsiveHelper r) {
    if (_filteredToolRooms.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.store_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            SizedBox(height: r.getSpacing(16)),
            Text(
              'No tool rooms found',
              style: TextStyle(
                fontSize: r.getFontSize(16),
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: r.getPagePadding(),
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
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text('S.NO')),
            DataColumn(label: Text('Room Name/ID')),
            DataColumn(label: Text('Location')),
            DataColumn(label: Text('In-Charge')),
            DataColumn(label: Text('Timings')),
            DataColumn(label: Text('Status')),
            DataColumn(label: Text('Action')),
          ],
          rows: _filteredToolRooms.asMap().entries.map((entry) {
            final index = entry.key;
            final room = entry.value;
            
            return DataRow(
              cells: [
                DataCell(Text('${index + 1}')),
                DataCell(
                  InkWell(
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ToolRoomDetailsPage(
                            toolRoomId: room['_id'],
                          ),
                        ),
                      );
                      _loadToolRooms();
                    },
                    child: Text(
                      room['toolRoomName'] ?? '',
                      style: const TextStyle(
                        color: Color(0xFF3B82F6),
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),
                DataCell(Text(room['location'] ?? 'N/A')),
                DataCell(Text(room['inchargeUser']?['staffName'] ?? 'N/A')),
                DataCell(Text('${room['allowedIssueFrom'] ?? ''} - ${room['allowedIssueTo'] ?? ''}')),
                DataCell(
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: (room['isActive'] ?? true)
                          ? const Color(0xFF10B981).withOpacity(0.1)
                          : const Color(0xFFEF4444).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      (room['isActive'] ?? true) ? 'Active' : 'Inactive',
                      style: TextStyle(
                        color: (room['isActive'] ?? true)
                            ? const Color(0xFF10B981)
                            : const Color(0xFFEF4444),
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
                DataCell(
                  IconButton(
                    onPressed: () => _deleteToolRoom(room['_id']),
                    icon: const Icon(Icons.delete, color: Colors.red),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}