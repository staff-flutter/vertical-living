import 'package:flutter/material.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/tools/tool_master_service.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/views/tools/register_tool_page.dart';
import 'package:vertical_living/views/tools/tool_placeholder_screens.dart' hide ToolDetailsPage;
import 'package:vertical_living/views/tools/tool_detail_page.dart';

class ToolMasterPage extends StatefulWidget {
  final Organization organization;
  final UserRole userRole;

  const ToolMasterPage({
    Key? key,
    required this.organization,
    required this.userRole,
  }) : super(key: key);

  @override
  State<ToolMasterPage> createState() => _ToolMasterPageState();
}

class _ToolMasterPageState extends State<ToolMasterPage> {
  List<Map<String, dynamic>> _tools = [];
  List<Map<String, dynamic>> _filteredTools = [];
  bool _isLoading = true;
  
  // Filter controllers
  final _searchController = TextEditingController();
  String _selectedCategory = 'All';
  String _selectedAvailability = 'All';

  final List<String> _categories = ['All', 'Hand Tools', 'Power Tools', 'Measuring Tools', 'Safety Equipment', 'Laser Level'];
  final List<String> _availabilityOptions = ['All', 'Available', 'In Use', 'Damaged', 'Maintenance'];

  @override
  void initState() {
    super.initState();
    // Ensure selected values are valid or default to 'All'
    if (!_categories.contains(_selectedCategory)) {
      _selectedCategory = 'All';
    }
    if (!_availabilityOptions.contains(_selectedAvailability)) {
      _selectedAvailability = 'All';
    }
    _loadTools();
    _searchController.addListener(_applyFilters);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadTools() async {
    setState(() => _isLoading = true);
    try {
      final response = await ToolMasterService.getAllTools(
        organizationId: widget.organization.id,
      );
      if (response['ok'] == true) {
        setState(() {
          _tools = List<Map<String, dynamic>>.from(response['data'] ?? []);
          _filteredTools = _tools;
        });
      } else {
        ToastHelper.showError(response['message'] ?? 'Failed to load tools');
      }
    } catch (e) {
      ToastHelper.showError('Failed to load tools');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _applyFilters() {
    final searchQuery = _searchController.text.toLowerCase();
    
    setState(() {
      _filteredTools = _tools.where((tool) {
        final name = (tool['toolName'] ?? '').toLowerCase();
        final brand = (tool['brand'] ?? '').toLowerCase();
        final modelNumber = (tool['modelNumber'] ?? '').toLowerCase();
        final category = tool['toolCategory'] ?? '';
        final availability = tool['availabilityStatus'] ?? '';
        
        bool matchesSearch = name.contains(searchQuery) || 
                           brand.contains(searchQuery) || 
                           modelNumber.contains(searchQuery);
        bool matchesCategory = _selectedCategory == 'All' || category == _selectedCategory;
        bool matchesAvailability = _selectedAvailability == 'All' || availability == _selectedAvailability;
        
        return matchesSearch && matchesCategory && matchesAvailability;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    
    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          title: Text(
            'Tool Master',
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
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const RegisterToolPage(),
                  ),
                );
                _loadTools(); // Refresh the list after returning
              },
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  _buildFiltersSection(r),
                  Expanded(child: _buildToolsList(r)),
                ],
              ),
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const RegisterToolPages(),
              ),
            );
            _loadTools(); // Refresh the list after returning
          },
          backgroundColor: const Color(0xFF3B82F6),
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildFiltersSection(ResponsiveHelper r) {
    return Container(
      margin: r.getPagePadding(),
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
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              labelText: 'Search Tools',
              hintText: 'Enter tool name, brand, or model...',
              prefixIcon: const Icon(Icons.search, color: Color(0xFF3B82F6)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
              ),
            ),
          ),
          SizedBox(height: r.getSpacing(16)),
          // Changed to Column layout to prevent overflow
          Column(
            children: [
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'Category',
                  prefixIcon: const Icon(Icons.category, color: Color(0xFF3B82F6)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                items: _categories
                    .map((category) => DropdownMenuItem(
                          value: category,
                          child: Text(
                            category,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCategory = value!;
                  });
                  _applyFilters();
                },
              ),
              SizedBox(height: r.getSpacing(12)),
              DropdownButtonFormField<String>(
                value: _selectedAvailability,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'Status',
                  prefixIcon: const Icon(Icons.info_outline, color: Color(0xFF3B82F6)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                items: _availabilityOptions
                    .map((availability) => DropdownMenuItem(
                          value: availability,
                          child: Text(
                            availability,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedAvailability = value!;
                  });
                  _applyFilters();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildToolsList(ResponsiveHelper r) {
    if (_filteredTools.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.build_outlined,
                size: 64,
                color: Colors.grey[400],
              ),
            ),
            SizedBox(height: r.getSpacing(24)),
            Text(
              'No tools found',
              style: TextStyle(
                fontSize: r.getFontSize(18),
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: r.getSpacing(8)),
            Text(
              'Try adjusting your search or filters',
              style: TextStyle(
                fontSize: r.getFontSize(14),
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      );
    }

    // Changed to ListView for one tool per row
    return ListView.builder(
      padding: r.getPagePadding(),
      itemCount: _filteredTools.length,
      itemBuilder: (context, index) {
        final tool = _filteredTools[index];
        return Padding(
          padding: EdgeInsets.only(bottom: r.getSpacing(16)),
          child: _buildToolCard(r, tool),
        );
      },
    );
  }

  Widget _buildToolCard(ResponsiveHelper r, Map<String, dynamic> tool) {
    return Container(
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
      child: InkWell(
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ToolDetailsPage(
                toolId: tool['_id'],
              ),
            ),
          );
          _loadTools();
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: r.getCardPadding(),
          child: Row(
            children: [
              // Tool Image
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: tool['toolImages'] != null && (tool['toolImages'] as List).isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          tool['toolImages'][0]['url'],
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Icon(
                            Icons.build,
                            size: 32,
                            color: Colors.grey.shade400,
                          ),
                        ),
                      )
                    : Icon(
                        Icons.build,
                        size: 32,
                        color: Colors.grey.shade400,
                      ),
              ),
              SizedBox(width: r.getSpacing(16)),
              
              // Tool Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tool['toolName'] ?? 'Unknown Tool',
                      style: TextStyle(
                        fontSize: r.getFontSize(18),
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1F2937),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: r.getSpacing(4)),
                    Row(
                      children: [
                        Icon(
                          Icons.business,
                          size: 16,
                          color: Colors.grey.shade500,
                        ),
                        SizedBox(width: r.getSpacing(4)),
                        Expanded(
                          child: Text(
                            '${tool['brand'] ?? 'Unknown'} • ${tool['modelNumber'] ?? 'N/A'}',
                            style: TextStyle(
                              fontSize: r.getFontSize(14),
                              color: Colors.grey.shade600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: r.getSpacing(8)),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: _getStatusColor(tool['conditionStatus']).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: _getStatusColor(tool['conditionStatus']).withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: _getStatusColor(tool['conditionStatus']),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(width: r.getSpacing(6)),
                              Text(
                                tool['conditionStatus'] ?? 'Good',
                                style: TextStyle(
                                  color: _getStatusColor(tool['conditionStatus']),
                                  fontSize: r.getFontSize(12),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF3B82F6).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            tool['toolCategory'] ?? 'General',
                            style: TextStyle(
                              color: const Color(0xFF3B82F6),
                              fontSize: r.getFontSize(12),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // Arrow Icon
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Color(0xFF3B82F6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'good':
        return const Color(0xFF10B981);
      case 'damaged':
        return const Color(0xFFEF4444);
      case 'maintenance':
        return const Color(0xFFF59E0B);
      default:
        return const Color(0xFF10B981);
    }
  }
}