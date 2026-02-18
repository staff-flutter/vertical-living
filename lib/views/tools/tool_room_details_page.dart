import 'package:flutter/material.dart';
import 'package:vertical_living/services/tools/tool_room_service.dart';
import 'package:vertical_living/services/staff/employee_service.dart';
import 'package:vertical_living/services/project_service.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';

class ToolRoomDetailsPage extends StatefulWidget {
  final String toolRoomId;

  const ToolRoomDetailsPage({
    Key? key,
    required this.toolRoomId,
  }) : super(key: key);

  @override
  State<ToolRoomDetailsPage> createState() => _ToolRoomDetailsPageState();
}

class _ToolRoomDetailsPageState extends State<ToolRoomDetailsPage> {
  Map<String, dynamic>? _toolRoomData;
  bool _isLoading = true;
  bool _isEditing = false;
  bool _isSaving = false;

  final _roomNameController = TextEditingController();
  final _locationController = TextEditingController();
  final _issueFromController = TextEditingController();
  final _issueToController = TextEditingController();
  bool _isActive = true;

  // Dropdown data
  List<Map<String, dynamic>> _employees = [];
  List<Map<String, dynamic>> _projects = [];
  String? _selectedInchargeUser;
  String? _selectedProject;
  bool _isLoadingDropdowns = false;

  @override
  void initState() {
    super.initState();
    _loadToolRoomDetails();
    _loadDropdownData();
  }

  @override
  void dispose() {
    _roomNameController.dispose();
    _locationController.dispose();
    _issueFromController.dispose();
    _issueToController.dispose();
    super.dispose();
  }

  Future<void> _loadToolRoomDetails() async {
    setState(() => _isLoading = true);
    try {
      final response = await ToolRoomService.getToolRoom(widget.toolRoomId);
      if (response['ok'] == true && response['data'] != null) {
        setState(() {
          _toolRoomData = response['data'];
          _populateControllers();
        });
      } else {
        ToastHelper.showError('Failed to load tool room details');
      }
    } catch (e) {
      ToastHelper.showError('Failed to load tool room details');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _populateControllers() {
    if (_toolRoomData != null) {
      _roomNameController.text = _toolRoomData!['toolRoomName'] ?? '';
      _locationController.text = _toolRoomData!['location'] ?? '';
      _issueFromController.text = _toolRoomData!['allowedIssueFrom'] ?? '';
      _issueToController.text = _toolRoomData!['allowedIssueTo'] ?? '';
      _isActive = _toolRoomData!['isActive'] ?? true;
      _selectedInchargeUser = _toolRoomData!['inchargeUser'];
      _selectedProject = _toolRoomData!['projectId'];
    }
  }

  Future<void> _loadDropdownData() async {
    setState(() => _isLoadingDropdowns = true);
    try {
      final orgId = await _getOrganizationId();
      if (orgId != null) {
        await Future.wait([
          _loadEmployees(orgId),
          _loadProjects(orgId),
        ]);
      }
    } catch (e) {
      print('Error loading dropdown data: $e');
    } finally {
      setState(() => _isLoadingDropdowns = false);
    }
  }

  Future<String?> _getOrganizationId() async {
    final authResponse = await ApiService.isAuthenticated();
    return authResponse.success ? authResponse.data!['organizationId'] : null;
  }

  Future<void> _loadEmployees(String orgId) async {
    try {
      print('Loading employees for orgId: $orgId');
      final response = await EmployeeService.getAllEmployees(
        organizationId: orgId,
        limit: 100,
      );
      print('Employee API response: ${response.data}');
      if (response.success && response.data != null) {
        setState(() {
          _employees = List<Map<String, dynamic>>.from(
            response.data['data'] ?? []
          );
        });
        print('Loaded ${_employees.length} employees');
      }
    } catch (e) {
      print('Error loading employees: $e');
    }
  }

  Future<void> _loadProjects(String orgId) async {
    try {
      print('Loading projects for orgId: $orgId');
      final response = await ProjectService.getProjects(organizationId: orgId);
      print('Project API response: $response');
      if (response['ok'] == true && response['data'] != null) {
        setState(() {
          _projects = List<Map<String, dynamic>>.from(response['data']);
        });
        print('Loaded ${_projects.length} projects');
      }
    } catch (e) {
      print('Error loading projects: $e');
    }
  }

  Future<void> _saveChanges() async {
    setState(() => _isSaving = true);
    try {
      final response = await ToolRoomService.updateToolRoom(
        id: widget.toolRoomId,
        toolRoomName: _roomNameController.text.trim(),
        location: _locationController.text.trim(),
        allowedIssueFrom: _issueFromController.text.trim(),
        allowedIssueTo: _issueToController.text.trim(),
        inchargeUser: _selectedInchargeUser,
        isActive: _isActive,
      );

      if (response['ok'] == true) {
        ToastHelper.showSuccess('Tool room updated successfully');
        setState(() => _isEditing = false);
        _loadToolRoomDetails();
      } else {
        ToastHelper.showError(response['message'] ?? 'Failed to update tool room');
      }
    } catch (e) {
      ToastHelper.showError('Failed to update tool room');
    } finally {
      setState(() => _isSaving = false);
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
            'Tool Room Details',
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
            if (!_isEditing)
              IconButton(
                onPressed: () => setState(() => _isEditing = true),
                icon: const Icon(Icons.edit),
              ),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _toolRoomData == null
                ? const Center(child: Text('No data available'))
                : SingleChildScrollView(
                    padding: r.getPagePadding(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionHeader(r, 'Room Information', Icons.store),
                        SizedBox(height: r.getSpacing(16)),
                        _buildRoomNameField(r),
                        SizedBox(height: r.getSpacing(20)),
                        _buildLocationField(r),
                        
                        SizedBox(height: r.getSpacing(32)),
                        _buildSectionHeader(r, 'Issue and Return Timings', Icons.access_time),
                        SizedBox(height: r.getSpacing(16)),
                        _buildIssueFromField(r),
                        SizedBox(height: r.getSpacing(20)),
                        _buildIssueToField(r),
                        
                        SizedBox(height: r.getSpacing(32)),
                        _buildSectionHeader(r, 'Personnel in Charge', Icons.person),
                        SizedBox(height: r.getSpacing(16)),
                        _buildInChargeDropdown(r),
                        
                        SizedBox(height: r.getSpacing(32)),
                        _buildSectionHeader(r, 'Associated Project', Icons.work),
                        SizedBox(height: r.getSpacing(16)),
                        _buildProjectDropdown(r),
                        
                        SizedBox(height: r.getSpacing(32)),
                        _buildSectionHeader(r, 'Operation Status', Icons.toggle_on),
                        SizedBox(height: r.getSpacing(16)),
                        _buildStatusField(r),
                        
                        if (_isEditing) ...[
                          SizedBox(height: r.getSpacing(40)),
                          _buildActionButtons(r),
                        ],
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget _buildSectionHeader(ResponsiveHelper r, String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF3B82F6).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: const Color(0xFF3B82F6),
            size: r.getIconSize(20),
          ),
        ),
        SizedBox(width: r.getSpacing(12)),
        Text(
          title,
          style: TextStyle(
            fontSize: r.getFontSize(18),
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1F2937),
          ),
        ),
      ],
    );
  }

  Widget _buildRoomNameField(ResponsiveHelper r) {
    return Container(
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
      child: TextFormField(
        controller: _roomNameController,
        enabled: _isEditing,
        decoration: InputDecoration(
          labelText: 'Room Name',
          prefixIcon: const Icon(Icons.store, color: Color(0xFF6B7280)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.all(r.getSpacing(16)),
        ),
      ),
    );
  }

  Widget _buildLocationField(ResponsiveHelper r) {
    return Container(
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
      child: TextFormField(
        controller: _locationController,
        enabled: _isEditing,
        decoration: InputDecoration(
          labelText: 'Location',
          prefixIcon: const Icon(Icons.location_on, color: Color(0xFF6B7280)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.all(r.getSpacing(16)),
        ),
      ),
    );
  }

  Widget _buildIssueFromField(ResponsiveHelper r) {
    return Container(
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
      child: TextFormField(
        controller: _issueFromController,
        enabled: _isEditing,
        decoration: InputDecoration(
          labelText: 'Issue From Time',
          prefixIcon: const Icon(Icons.access_time, color: Color(0xFF6B7280)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.all(r.getSpacing(16)),
        ),
      ),
    );
  }

  Widget _buildIssueToField(ResponsiveHelper r) {
    return Container(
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
      child: TextFormField(
        controller: _issueToController,
        enabled: _isEditing,
        decoration: InputDecoration(
          labelText: 'Issue To Time',
          prefixIcon: const Icon(Icons.access_time, color: Color(0xFF6B7280)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.all(r.getSpacing(16)),
        ),
      ),
    );
  }

  Widget _buildInChargeDropdown(ResponsiveHelper r) {
    return Container(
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
      child: DropdownButtonFormField<String>(
        value: _selectedInchargeUser,
        onChanged: _isEditing ? (value) {
          setState(() => _selectedInchargeUser = value);
        } : null,
        decoration: InputDecoration(
          labelText: 'Personnel in Charge',
          prefixIcon: const Icon(Icons.person, color: Color(0xFF6B7280)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.all(r.getSpacing(16)),
        ),
        items: _employees.map((employee) {
          final empName = employee['personalInfo']?['empName'] ?? 'Unknown';
          final empId = employee['_id'] ?? '';
          return DropdownMenuItem<String>(
            value: empId,
            child: Container(
              constraints: const BoxConstraints(maxHeight: 20),
              child: Text(
                empName,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: const TextStyle(fontSize: 14),
              ),
            ),
          );
        }).toList(),
        hint: const Text('Select Personnel'),
      ),
    );
  }

  Widget _buildProjectDropdown(ResponsiveHelper r) {
    return Container(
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
      child: DropdownButtonFormField<String>(
        value: _selectedProject,
        onChanged: _isEditing ? (value) {
          setState(() => _selectedProject = value);
        } : null,
        decoration: InputDecoration(
          labelText: 'Associated Project',
          prefixIcon: const Icon(Icons.work, color: Color(0xFF6B7280)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.all(r.getSpacing(16)),
        ),
        items: _projects.map((project) {
          final projectName = project['projectName'] ?? 'Unknown Project';
          final projectId = project['_id'] ?? '';
          return DropdownMenuItem<String>(
            value: projectId,
            child: Container(
              constraints: const BoxConstraints(maxHeight: 20),
              child: Text(
                projectName,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: const TextStyle(fontSize: 14),
              ),
            ),
          );
        }).toList(),
        hint: const Text('Select Project'),
      ),
    );
  }

  Widget _buildStatusField(ResponsiveHelper r) {
    return Container(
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
      padding: EdgeInsets.all(r.getSpacing(16)),
      child: Row(
        children: [
          Icon(
            _isActive ? Icons.toggle_on : Icons.toggle_off,
            color: _isActive ? Colors.green : Colors.grey,
            size: r.getIconSize(24),
          ),
          SizedBox(width: r.getSpacing(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Status',
                  style: TextStyle(
                    fontSize: r.getFontSize(14),
                    color: const Color(0xFF6B7280),
                  ),
                ),
                Text(
                  _isActive ? 'Active' : 'Inactive',
                  style: TextStyle(
                    fontSize: r.getFontSize(16),
                    fontWeight: FontWeight.w500,
                    color: _isActive ? Colors.green : Colors.red,
                  ),
                ),
              ],
            ),
          ),
          if (_isEditing)
            Switch(
              value: _isActive,
              onChanged: (value) => setState(() => _isActive = value),
              activeColor: const Color(0xFF3B82F6),
            ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(ResponsiveHelper r) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: () => setState(() => _isEditing = false),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey[300],
              foregroundColor: Colors.black87,
              padding: EdgeInsets.symmetric(vertical: r.getSpacing(16)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Cancel',
              style: TextStyle(fontSize: r.getFontSize(16)),
            ),
          ),
        ),
        SizedBox(width: r.getSpacing(16)),
        Expanded(
          child: ElevatedButton(
            onPressed: _isSaving ? null : _saveChanges,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B82F6),
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: r.getSpacing(16)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isSaving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(
                    'Save Changes',
                    style: TextStyle(fontSize: r.getFontSize(16)),
                  ),
          ),
        ),
      ],
    );
  }
}