// // // import 'package:flutter/material.dart';
// // // import 'package:vertical_living/services/tools/tool_room_service.dart';
// // // import 'package:vertical_living/services/staff/employee_service.dart';
// // // import 'package:vertical_living/services/project_service.dart';
// // // import 'package:vertical_living/services/core/api_service_auth.dart';
// // // import 'package:vertical_living/utils/responsive_helper.dart';
// // // import 'package:vertical_living/utils/toast_helper.dart';

// // // class ToolRoomDetailsPage extends StatefulWidget {
// // //   final String toolRoomId;

// // //   const ToolRoomDetailsPage({
// // //     Key? key,
// // //     required this.toolRoomId,
// // //   }) : super(key: key);

// // //   @override
// // //   State<ToolRoomDetailsPage> createState() => _ToolRoomDetailsPageState();
// // // }

// // // class _ToolRoomDetailsPageState extends State<ToolRoomDetailsPage> {
// // //   Map<String, dynamic>? _toolRoomData;
// // //   bool _isLoading = true;
// // //   bool _isEditing = false;
// // //   bool _isSaving = false;

// // //   final _roomNameController = TextEditingController();
// // //   final _locationController = TextEditingController();
// // //   final _issueFromController = TextEditingController();
// // //   final _issueToController = TextEditingController();
// // //   bool _isActive = true;

// // //   // Dropdown data
// // //   List<Map<String, dynamic>> _employees = [];
// // //   List<Map<String, dynamic>> _projects = [];
// // //   String? _selectedInchargeUser;
// // //   String? _selectedProject;
// // //   bool _isLoadingDropdowns = false;

// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     _loadToolRoomDetails();
// // //     _loadDropdownData();
// // //   }

// // //   @override
// // //   void dispose() {
// // //     _roomNameController.dispose();
// // //     _locationController.dispose();
// // //     _issueFromController.dispose();
// // //     _issueToController.dispose();
// // //     super.dispose();
// // //   }

// // //   Future<void> _loadToolRoomDetails() async {
// // //     setState(() => _isLoading = true);
// // //     try {
// // //       final response = await ToolRoomService.getToolRoom(widget.toolRoomId);
// // //       if (response['ok'] == true && response['data'] != null) {
// // //         setState(() {
// // //           _toolRoomData = response['data'];
// // //           _populateControllers();
// // //         });
// // //       } else {
// // //         ToastHelper.showError('Failed to load tool room details');
// // //       }
// // //     } catch (e) {
// // //       ToastHelper.showError('Failed to load tool room details');
// // //     } finally {
// // //       setState(() => _isLoading = false);
// // //     }
// // //   }

// // //   void _populateControllers() {
// // //     if (_toolRoomData != null) {
// // //       _roomNameController.text = _toolRoomData!['toolRoomName'] ?? '';
// // //       _locationController.text = _toolRoomData!['location'] ?? '';
// // //       _issueFromController.text = _toolRoomData!['allowedIssueFrom'] ?? '';
// // //       _issueToController.text = _toolRoomData!['allowedIssueTo'] ?? '';
// // //       _isActive = _toolRoomData!['isActive'] ?? true;
// // //       _selectedInchargeUser = _toolRoomData!['inchargeUser'];
// // //       _selectedProject = _toolRoomData!['projectId'];
// // //     }
// // //   }

// // //   Future<void> _loadDropdownData() async {
// // //     setState(() => _isLoadingDropdowns = true);
// // //     try {
// // //       final orgId = await _getOrganizationId();
// // //       if (orgId != null) {
// // //         await Future.wait([
// // //           _loadEmployees(orgId),
// // //           _loadProjects(orgId),
// // //         ]);
// // //       }
// // //     } catch (e) {
// // //       print('Error loading dropdown data: $e');
// // //     } finally {
// // //       setState(() => _isLoadingDropdowns = false);
// // //     }
// // //   }

// // //   Future<String?> _getOrganizationId() async {
// // //     final authResponse = await ApiService.isAuthenticated();
// // //     return authResponse.success ? authResponse.data!['organizationId'] : null;
// // //   }

// // //   Future<void> _loadEmployees(String orgId) async {
// // //     try {
// // //       print('Loading employees for orgId: $orgId');
// // //       final response = await EmployeeService.getAllEmployees(
// // //         organizationId: orgId,
// // //         limit: 100,
// // //       );
// // //       print('Employee API response: ${response.data}');
// // //       if (response.success && response.data != null) {
// // //         setState(() {
// // //           _employees = List<Map<String, dynamic>>.from(
// // //             response.data['data'] ?? []
// // //           );
// // //         });
// // //         print('Loaded ${_employees.length} employees');
// // //       }
// // //     } catch (e) {
// // //       print('Error loading employees: $e');
// // //     }
// // //   }

// // //   Future<void> _loadProjects(String orgId) async {
// // //     try {
// // //       print('Loading projects for orgId: $orgId');
// // //       final response = await ProjectService.getProjects(organizationId: orgId);
// // //       print('Project API response: $response');
// // //       if (response['ok'] == true && response['data'] != null) {
// // //         setState(() {
// // //           _projects = List<Map<String, dynamic>>.from(response['data']);
// // //         });
// // //         print('Loaded ${_projects.length} projects');
// // //       }
// // //     } catch (e) {
// // //       print('Error loading projects: $e');
// // //     }
// // //   }

// // //   Future<void> _saveChanges() async {
// // //     setState(() => _isSaving = true);
// // //     try {
// // //       final response = await ToolRoomService.updateToolRoom(
// // //         id: widget.toolRoomId,
// // //         toolRoomName: _roomNameController.text.trim(),
// // //         location: _locationController.text.trim(),
// // //         allowedIssueFrom: _issueFromController.text.trim(),
// // //         allowedIssueTo: _issueToController.text.trim(),
// // //         inchargeUser: _selectedInchargeUser,
// // //         isActive: _isActive,
// // //       );

// // //       if (response['ok'] == true) {
// // //         ToastHelper.showSuccess('Tool room updated successfully');
// // //         setState(() => _isEditing = false);
// // //         _loadToolRoomDetails();
// // //       } else {
// // //         ToastHelper.showError(response['message'] ?? 'Failed to update tool room');
// // //       }
// // //     } catch (e) {
// // //       ToastHelper.showError('Failed to update tool room');
// // //     } finally {
// // //       setState(() => _isSaving = false);
// // //     }
// // //   }

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     final r = ResponsiveHelper(context);

// // //     return SafeArea(
// // //       child: Scaffold(
// // //         backgroundColor: const Color(0xFFF8FAFC),
// // //         appBar: AppBar(
// // //           title: Text(
// // //             'Tool Room Details',
// // //             style: TextStyle(
// // //               fontSize: r.getFontSize(18),
// // //               fontWeight: FontWeight.w600,
// // //               color: Colors.white,
// // //             ),
// // //           ),
// // //           backgroundColor: const Color(0xFF3B82F6),
// // //           elevation: 0,
// // //           iconTheme: const IconThemeData(color: Colors.white),
// // //           actions: [
// // //             if (!_isEditing)
// // //               IconButton(
// // //                 onPressed: () => setState(() => _isEditing = true),
// // //                 icon: const Icon(Icons.edit),
// // //               ),
// // //           ],
// // //         ),
// // //         body: _isLoading
// // //             ? const Center(child: CircularProgressIndicator())
// // //             : _toolRoomData == null
// // //                 ? const Center(child: Text('No data available'))
// // //                 : SingleChildScrollView(
// // //                     padding: r.getPagePadding(),
// // //                     child: Column(
// // //                       crossAxisAlignment: CrossAxisAlignment.start,
// // //                       children: [
// // //                         _buildSectionHeader(r, 'Room Information', Icons.store),
// // //                         SizedBox(height: r.getSpacing(16)),
// // //                         _buildRoomNameField(r),
// // //                         SizedBox(height: r.getSpacing(20)),
// // //                         _buildLocationField(r),

// // //                         SizedBox(height: r.getSpacing(32)),
// // //                         _buildSectionHeader(r, 'Issue and Return Timings', Icons.access_time),
// // //                         SizedBox(height: r.getSpacing(16)),
// // //                         _buildIssueFromField(r),
// // //                         SizedBox(height: r.getSpacing(20)),
// // //                         _buildIssueToField(r),

// // //                         SizedBox(height: r.getSpacing(32)),
// // //                         _buildSectionHeader(r, 'Personnel in Charge', Icons.person),
// // //                         SizedBox(height: r.getSpacing(16)),
// // //                         _buildInChargeDropdown(r),

// // //                         SizedBox(height: r.getSpacing(32)),
// // //                         _buildSectionHeader(r, 'Associated Project', Icons.work),
// // //                         SizedBox(height: r.getSpacing(16)),
// // //                         _buildProjectDropdown(r),

// // //                         SizedBox(height: r.getSpacing(32)),
// // //                         _buildSectionHeader(r, 'Operation Status', Icons.toggle_on),
// // //                         SizedBox(height: r.getSpacing(16)),
// // //                         _buildStatusField(r),

// // //                         if (_isEditing) ...[
// // //                           SizedBox(height: r.getSpacing(40)),
// // //                           _buildActionButtons(r),
// // //                         ],
// // //                       ],
// // //                     ),
// // //                   ),
// // //       ),
// // //     );
// // //   }

// // //   Widget _buildSectionHeader(ResponsiveHelper r, String title, IconData icon) {
// // //     return Row(
// // //       children: [
// // //         Container(
// // //           padding: const EdgeInsets.all(8),
// // //           decoration: BoxDecoration(
// // //             color: const Color(0xFF3B82F6).withOpacity(0.1),
// // //             borderRadius: BorderRadius.circular(8),
// // //           ),
// // //           child: Icon(
// // //             icon,
// // //             color: const Color(0xFF3B82F6),
// // //             size: r.getIconSize(20),
// // //           ),
// // //         ),
// // //         SizedBox(width: r.getSpacing(12)),
// // //         Text(
// // //           title,
// // //           style: TextStyle(
// // //             fontSize: r.getFontSize(18),
// // //             fontWeight: FontWeight.w600,
// // //             color: const Color(0xFF1F2937),
// // //           ),
// // //         ),
// // //       ],
// // //     );
// // //   }

// // //   Widget _buildRoomNameField(ResponsiveHelper r) {
// // //     return Container(
// // //       decoration: BoxDecoration(
// // //         color: Colors.white,
// // //         borderRadius: BorderRadius.circular(12),
// // //         boxShadow: [
// // //           BoxShadow(
// // //             color: Colors.black.withOpacity(0.05),
// // //             blurRadius: 10,
// // //             offset: const Offset(0, 2),
// // //           ),
// // //         ],
// // //       ),
// // //       child: TextFormField(
// // //         controller: _roomNameController,
// // //         enabled: _isEditing,
// // //         decoration: InputDecoration(
// // //           labelText: 'Room Name',
// // //           prefixIcon: const Icon(Icons.store, color: Color(0xFF6B7280)),
// // //           border: OutlineInputBorder(
// // //             borderRadius: BorderRadius.circular(12),
// // //             borderSide: BorderSide.none,
// // //           ),
// // //           filled: true,
// // //           fillColor: Colors.white,
// // //           contentPadding: EdgeInsets.all(r.getSpacing(16)),
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   Widget _buildLocationField(ResponsiveHelper r) {
// // //     return Container(
// // //       decoration: BoxDecoration(
// // //         color: Colors.white,
// // //         borderRadius: BorderRadius.circular(12),
// // //         boxShadow: [
// // //           BoxShadow(
// // //             color: Colors.black.withOpacity(0.05),
// // //             blurRadius: 10,
// // //             offset: const Offset(0, 2),
// // //           ),
// // //         ],
// // //       ),
// // //       child: TextFormField(
// // //         controller: _locationController,
// // //         enabled: _isEditing,
// // //         decoration: InputDecoration(
// // //           labelText: 'Location',
// // //           prefixIcon: const Icon(Icons.location_on, color: Color(0xFF6B7280)),
// // //           border: OutlineInputBorder(
// // //             borderRadius: BorderRadius.circular(12),
// // //             borderSide: BorderSide.none,
// // //           ),
// // //           filled: true,
// // //           fillColor: Colors.white,
// // //           contentPadding: EdgeInsets.all(r.getSpacing(16)),
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   Widget _buildIssueFromField(ResponsiveHelper r) {
// // //     return Container(
// // //       decoration: BoxDecoration(
// // //         color: Colors.white,
// // //         borderRadius: BorderRadius.circular(12),
// // //         boxShadow: [
// // //           BoxShadow(
// // //             color: Colors.black.withOpacity(0.05),
// // //             blurRadius: 10,
// // //             offset: const Offset(0, 2),
// // //           ),
// // //         ],
// // //       ),
// // //       child: TextFormField(
// // //         controller: _issueFromController,
// // //         enabled: _isEditing,
// // //         decoration: InputDecoration(
// // //           labelText: 'Issue From Time',
// // //           prefixIcon: const Icon(Icons.access_time, color: Color(0xFF6B7280)),
// // //           border: OutlineInputBorder(
// // //             borderRadius: BorderRadius.circular(12),
// // //             borderSide: BorderSide.none,
// // //           ),
// // //           filled: true,
// // //           fillColor: Colors.white,
// // //           contentPadding: EdgeInsets.all(r.getSpacing(16)),
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   Widget _buildIssueToField(ResponsiveHelper r) {
// // //     return Container(
// // //       decoration: BoxDecoration(
// // //         color: Colors.white,
// // //         borderRadius: BorderRadius.circular(12),
// // //         boxShadow: [
// // //           BoxShadow(
// // //             color: Colors.black.withOpacity(0.05),
// // //             blurRadius: 10,
// // //             offset: const Offset(0, 2),
// // //           ),
// // //         ],
// // //       ),
// // //       child: TextFormField(
// // //         controller: _issueToController,
// // //         enabled: _isEditing,
// // //         decoration: InputDecoration(
// // //           labelText: 'Issue To Time',
// // //           prefixIcon: const Icon(Icons.access_time, color: Color(0xFF6B7280)),
// // //           border: OutlineInputBorder(
// // //             borderRadius: BorderRadius.circular(12),
// // //             borderSide: BorderSide.none,
// // //           ),
// // //           filled: true,
// // //           fillColor: Colors.white,
// // //           contentPadding: EdgeInsets.all(r.getSpacing(16)),
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   Widget _buildInChargeDropdown(ResponsiveHelper r) {
// // //     return Container(
// // //       decoration: BoxDecoration(
// // //         color: Colors.white,
// // //         borderRadius: BorderRadius.circular(12),
// // //         boxShadow: [
// // //           BoxShadow(
// // //             color: Colors.black.withOpacity(0.05),
// // //             blurRadius: 10,
// // //             offset: const Offset(0, 2),
// // //           ),
// // //         ],
// // //       ),
// // //       child: DropdownButtonFormField<String>(
// // //         value: _selectedInchargeUser,
// // //         onChanged: _isEditing ? (value) {
// // //           setState(() => _selectedInchargeUser = value);
// // //         } : null,
// // //         decoration: InputDecoration(
// // //           labelText: 'Personnel in Charge',
// // //           prefixIcon: const Icon(Icons.person, color: Color(0xFF6B7280)),
// // //           border: OutlineInputBorder(
// // //             borderRadius: BorderRadius.circular(12),
// // //             borderSide: BorderSide.none,
// // //           ),
// // //           filled: true,
// // //           fillColor: Colors.white,
// // //           contentPadding: EdgeInsets.all(r.getSpacing(16)),
// // //         ),
// // //         items: _employees.map((employee) {
// // //           final empName = employee['personalInfo']?['empName'] ?? 'Unknown';
// // //           final empId = employee['_id'] ?? '';
// // //           return DropdownMenuItem<String>(
// // //             value: empId,
// // //             child: Container(
// // //               constraints: const BoxConstraints(maxHeight: 20),
// // //               child: Text(
// // //                 empName,
// // //                 overflow: TextOverflow.ellipsis,
// // //                 maxLines: 1,
// // //                 style: const TextStyle(fontSize: 14),
// // //               ),
// // //             ),
// // //           );
// // //         }).toList(),
// // //         hint: const Text('Select Personnel'),
// // //       ),
// // //     );
// // //   }

// // //   Widget _buildProjectDropdown(ResponsiveHelper r) {
// // //     return Container(
// // //       decoration: BoxDecoration(
// // //         color: Colors.white,
// // //         borderRadius: BorderRadius.circular(12),
// // //         boxShadow: [
// // //           BoxShadow(
// // //             color: Colors.black.withOpacity(0.05),
// // //             blurRadius: 10,
// // //             offset: const Offset(0, 2),
// // //           ),
// // //         ],
// // //       ),
// // //       child: DropdownButtonFormField<String>(
// // //         value: _selectedProject,
// // //         onChanged: _isEditing ? (value) {
// // //           setState(() => _selectedProject = value);
// // //         } : null,
// // //         decoration: InputDecoration(
// // //           labelText: 'Associated Project',
// // //           prefixIcon: const Icon(Icons.work, color: Color(0xFF6B7280)),
// // //           border: OutlineInputBorder(
// // //             borderRadius: BorderRadius.circular(12),
// // //             borderSide: BorderSide.none,
// // //           ),
// // //           filled: true,
// // //           fillColor: Colors.white,
// // //           contentPadding: EdgeInsets.all(r.getSpacing(16)),
// // //         ),
// // //         items: _projects.map((project) {
// // //           final projectName = project['projectName'] ?? 'Unknown Project';
// // //           final projectId = project['_id'] ?? '';
// // //           return DropdownMenuItem<String>(
// // //             value: projectId,
// // //             child: Container(
// // //               constraints: const BoxConstraints(maxHeight: 20),
// // //               child: Text(
// // //                 projectName,
// // //                 overflow: TextOverflow.ellipsis,
// // //                 maxLines: 1,
// // //                 style: const TextStyle(fontSize: 14),
// // //               ),
// // //             ),
// // //           );
// // //         }).toList(),
// // //         hint: const Text('Select Project'),
// // //       ),
// // //     );
// // //   }

// // //   Widget _buildStatusField(ResponsiveHelper r) {
// // //     return Container(
// // //       decoration: BoxDecoration(
// // //         color: Colors.white,
// // //         borderRadius: BorderRadius.circular(12),
// // //         boxShadow: [
// // //           BoxShadow(
// // //             color: Colors.black.withOpacity(0.05),
// // //             blurRadius: 10,
// // //             offset: const Offset(0, 2),
// // //           ),
// // //         ],
// // //       ),
// // //       padding: EdgeInsets.all(r.getSpacing(16)),
// // //       child: Row(
// // //         children: [
// // //           Icon(
// // //             _isActive ? Icons.toggle_on : Icons.toggle_off,
// // //             color: _isActive ? Colors.green : Colors.grey,
// // //             size: r.getIconSize(24),
// // //           ),
// // //           SizedBox(width: r.getSpacing(12)),
// // //           Expanded(
// // //             child: Column(
// // //               crossAxisAlignment: CrossAxisAlignment.start,
// // //               children: [
// // //                 Text(
// // //                   'Status',
// // //                   style: TextStyle(
// // //                     fontSize: r.getFontSize(14),
// // //                     color: const Color(0xFF6B7280),
// // //                   ),
// // //                 ),
// // //                 Text(
// // //                   _isActive ? 'Active' : 'Inactive',
// // //                   style: TextStyle(
// // //                     fontSize: r.getFontSize(16),
// // //                     fontWeight: FontWeight.w500,
// // //                     color: _isActive ? Colors.green : Colors.red,
// // //                   ),
// // //                 ),
// // //               ],
// // //             ),
// // //           ),
// // //           if (_isEditing)
// // //             Switch(
// // //               value: _isActive,
// // //               onChanged: (value) => setState(() => _isActive = value),
// // //               activeColor: const Color(0xFF3B82F6),
// // //             ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   Widget _buildActionButtons(ResponsiveHelper r) {
// // //     return Row(
// // //       children: [
// // //         Expanded(
// // //           child: ElevatedButton(
// // //             onPressed: () => setState(() => _isEditing = false),
// // //             style: ElevatedButton.styleFrom(
// // //               backgroundColor: Colors.grey[300],
// // //               foregroundColor: Colors.black87,
// // //               padding: EdgeInsets.symmetric(vertical: r.getSpacing(16)),
// // //               shape: RoundedRectangleBorder(
// // //                 borderRadius: BorderRadius.circular(12),
// // //               ),
// // //             ),
// // //             child: Text(
// // //               'Cancel',
// // //               style: TextStyle(fontSize: r.getFontSize(16)),
// // //             ),
// // //           ),
// // //         ),
// // //         SizedBox(width: r.getSpacing(16)),
// // //         Expanded(
// // //           child: ElevatedButton(
// // //             onPressed: _isSaving ? null : _saveChanges,
// // //             style: ElevatedButton.styleFrom(
// // //               backgroundColor: const Color(0xFF3B82F6),
// // //               foregroundColor: Colors.white,
// // //               padding: EdgeInsets.symmetric(vertical: r.getSpacing(16)),
// // //               shape: RoundedRectangleBorder(
// // //                 borderRadius: BorderRadius.circular(12),
// // //               ),
// // //             ),
// // //             child: _isSaving
// // //                 ? const SizedBox(
// // //                     height: 20,
// // //                     width: 20,
// // //                     child: CircularProgressIndicator(
// // //                       strokeWidth: 2,
// // //                       valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
// // //                     ),
// // //                   )
// // //                 : Text(
// // //                     'Save Changes',
// // //                     style: TextStyle(fontSize: r.getFontSize(16)),
// // //                   ),
// // //           ),
// // //         ),
// // //       ],
// // //     );
// // //   }
// // // }
import 'package:flutter/material.dart';
import 'package:vertical_living/services/tools/tool_room_service.dart';
import 'package:vertical_living/services/staff/employee_service.dart';
import 'package:vertical_living/services/project_service.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/theme/app_colors.dart';

class ToolRoomDetailsPage extends StatefulWidget {
  final String toolRoomId;

  const ToolRoomDetailsPage({Key? key, required this.toolRoomId})
    : super(key: key);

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

  // ─── Data loading ─────────────────────────────────────────────────────────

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
      print("TOOL ROOM DATA:");
      print(response['data']);
    } catch (_) {
      ToastHelper.showError('Failed to load tool room details');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _populateControllers() {
    if (_toolRoomData == null) return;
    _roomNameController.text = _toolRoomData!['toolRoomName'] ?? '';
    _locationController.text = _toolRoomData!['location'] ?? '';
    _issueFromController.text = _toolRoomData!['allowedIssueFrom'] ?? '';
    _issueToController.text = _toolRoomData!['allowedIssueTo'] ?? '';
    _isActive = _toolRoomData!['isActive'] ?? true;

    final inchargeRaw = _toolRoomData!['inchargeUser'];
    if (inchargeRaw is Map) {
      _selectedInchargeUser = inchargeRaw['_id']?.toString();
    } else if (inchargeRaw is String) {
      _selectedInchargeUser = inchargeRaw;
    }

    final projectRaw = _toolRoomData!['projectId'];
    if (projectRaw is Map) {
      _selectedProject = projectRaw['_id']?.toString();
    } else if (projectRaw is String) {
      _selectedProject = projectRaw;
    }
  }

  Future<void> _loadDropdownData() async {
    setState(() => _isLoadingDropdowns = true);
    try {
      final orgId = await _getOrganizationId();
      if (orgId != null) {
        await Future.wait([_loadEmployees(orgId), _loadProjects(orgId)]);
      }
    } catch (_) {
    } finally {
      setState(() => _isLoadingDropdowns = false);
    }
  }

  Future<String?> _getOrganizationId() async {
    final auth = await ApiService.isAuthenticated();
    return auth.success ? auth.data!['organizationId'] : null;
  }

  Future<void> _loadEmployees(String orgId) async {
    setState(() => _isLoadingDropdowns = true);

    try {
      final response = await ApiService.dio.get(
        '/api/getusers/${_toolRoomData?['organizationId']}/staff',
      );

      print("STAFF API:");
      print(response.data);

      if (response.data['ok'] == true) {
        setState(() {
          _employees = List<Map<String, dynamic>>.from(
            response.data['data'] ?? [],
          );
        });
      }
    } catch (e) {
      print("EMPLOYEE ERROR:");
      print(e);
    } finally {
      setState(() => _isLoadingDropdowns = false);
    }
  }

  Future<void> _loadProjects(String orgId) async {
    try {
      final response = await ProjectService.getProjects(organizationId: orgId);
      if (response['ok'] == true && response['data'] != null) {
        setState(() {
          _projects = List<Map<String, dynamic>>.from(response['data']);
        });
      }
    } catch (_) {}
  }

  Future<void> _saveChanges() async {
    setState(() => _isSaving = true);

    try {
      print("SAVE START");

      print(_roomNameController.text);
      print(_locationController.text);
      print(_selectedInchargeUser);
      print(_selectedProject);

      final response = await ToolRoomService.updateToolRoom(
        id: widget.toolRoomId,

        toolRoomName: _roomNameController.text.trim(),

        location: _locationController.text.trim(),

        allowedIssueFrom: _issueFromController.text.trim(),

        allowedIssueTo: _issueToController.text.trim(),

        inchargeUser: _selectedInchargeUser,
        inchargeRole: 'staff',
        inchargeModel: 'StaffModel',

        //projectId:
        //_selectedProject,
        isActive: _isActive,
      );
      print("SAVE RESPONSE:");
      print(response);

      if (response['ok'] == true) {
        ToastHelper.showSuccess('Tool room updated successfully');

        setState(() => _isEditing = false);

        await _loadToolRoomDetails();
      } else {
        ToastHelper.showError(
          response['message'] ?? 'Failed to update tool room',
        );
      }
    } catch (e, stack) {
      print("SAVE ERROR:");
      print(e);
      print(stack);

      ToastHelper.showError('Failed to update tool room');
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  // ─── Name resolvers (read-only display) ──────────────────────────────────

  /// Priority: populated API object → employees list → 'N/A'
  String _resolveInchargeName() {
    final raw = _toolRoomData?['inchargeUser'];
    if (raw is Map) {
      final name =
          raw['staffName']?.toString() ??
          raw['name']?.toString() ??
          raw['empName']?.toString();
      if (name != null && name.isNotEmpty) return name;
    }
    if (_selectedInchargeUser != null && _employees.isNotEmpty) {
      final match = _employees.firstWhere(
        (e) => e['_id']?.toString() == _selectedInchargeUser,
        orElse: () => {},
      );
      if (match.isNotEmpty) {
        return match['personalInfo']?['empName']?.toString() ??
            match['staffName']?.toString() ??
            'Unknown';
      }
    }
    return 'N/A';
  }

  /// Priority: populated API object → projects list → 'N/A'
  String _resolveProjectName() {
    final raw = _toolRoomData?['projectId'];
    if (raw is Map) {
      final name = raw['projectName']?.toString() ?? raw['name']?.toString();
      if (name != null && name.isNotEmpty) return name;
    }
    if (_selectedProject != null && _projects.isNotEmpty) {
      final match = _projects.firstWhere(
        (p) => p['_id']?.toString() == _selectedProject,
        orElse: () => {},
      );
      if (match.isNotEmpty) {
        return match['projectName']?.toString() ??
            match['name']?.toString() ??
            'Unknown Project';
      }
    }
    return 'N/A';
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.bgItem,
        appBar: _buildAppBar(r),
        bottomNavigationBar: _isEditing ? _buildSaveBar(r) : null,
        body: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.accentBlue),
              )
            : _toolRoomData == null
            ? _buildEmpty()
            : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStatusBanner(r),
                    const SizedBox(height: 16),
                    _buildSection('Room Information', Icons.store_outlined, [
                      _buildField(
                        ctrl: _roomNameController,
                        label: 'Room Name',
                        icon: Icons.store_outlined,
                        r: r,
                      ),
                      const SizedBox(height: 10),
                      _buildField(
                        ctrl: _locationController,
                        label: 'Physical Location',
                        icon: Icons.location_on_outlined,
                        r: r,
                      ),
                    ]),
                    const SizedBox(height: 16),
                    _buildSection(
                      'Issue & Return Timings',
                      Icons.access_time_outlined,
                      [
                        _buildField(
                          ctrl: _issueFromController,
                          label: 'Issue From Time',
                          icon: Icons.login_outlined,
                          r: r,
                        ),
                        const SizedBox(height: 10),
                        _buildField(
                          ctrl: _issueToController,
                          label: 'Issue To Time',
                          icon: Icons.logout_outlined,
                          r: r,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildSection('Personnel & Project', Icons.people_outline, [
                      _buildInChargeField(r),
                      const SizedBox(height: 10),
                      _buildProjectField(r),
                    ]),
                    const SizedBox(height: 16),
                    _buildSection(
                      'Operational Status',
                      Icons.toggle_on_outlined,
                      [_buildStatusToggle(r)],
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
      ),
    );
  }

  // ─── AppBar ───────────────────────────────────────────────────────────────

  AppBar _buildAppBar(ResponsiveHelper r) => AppBar(
    backgroundColor: AppColors.bgItem,
    elevation: 0,
    iconTheme: const IconThemeData(color: AppColors.textSecond),
    titleSpacing: 0,
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Tool Room Details',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: r.getFontSize(17),
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                gradient: AppColors.gradient,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
            ShaderMask(
              shaderCallback: (b) => AppColors.gradient.createShader(b),
              child: Text(
                'View and manage room details',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(10),
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ],
    ),
    actions: [
      if (!_isEditing)
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: GestureDetector(
            onTap: () => setState(() => _isEditing = true),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accentBlue.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.edit_outlined, color: Colors.white, size: 14),
                  SizedBox(width: 5),
                  Text(
                    'Edit',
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
  );

  // ─── Empty state ──────────────────────────────────────────────────────────

  Widget _buildEmpty() => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ShaderMask(
          shaderCallback: (b) => AppColors.gradient.createShader(b),
          child: const Icon(
            Icons.store_outlined,
            size: 52,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'No data available',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    ),
  );

  // ─── Status banner ────────────────────────────────────────────────────────

  Widget _buildStatusBanner(ResponsiveHelper r) {
    final name = _toolRoomData!['toolRoomName'] ?? 'Tool Room';
    final location = _toolRoomData!['location'] ?? 'N/A';
    final isActive = _toolRoomData!['isActive'] ?? true;
    final inchargeName = _resolveInchargeName();
    final issueFrom = _toolRoomData!['allowedIssueFrom'] ?? '';
    final issueTo = _toolRoomData!['allowedIssueTo'] ?? '';
    final timing = (issueFrom.isNotEmpty && issueTo.isNotEmpty)
        ? '$issueFrom – $issueTo'
        : 'Not set';
    final activeColor = const Color(0xFF10B981);
    final inactiveColor = const Color(0xFFEF4444);
    final statusColor = isActive ? activeColor : inactiveColor;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Header row with left accent bar ──────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(0, 14, 14, 14),
            child: Row(
              children: [
                // Left gradient accent bar
                Container(
                  width: 4,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: const BorderRadius.horizontal(
                      right: Radius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.accentBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.store_outlined,
                    color: AppColors.accentBlue,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(15),
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Tool Room',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(10),
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                // Status pill
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: statusColor.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: statusColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        isActive ? 'Active' : 'Inactive',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(11),
                          fontWeight: FontWeight.w700,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: Color(0xFFEEEEEE)),

          // ── Info rows ─────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Column(
              children: [
                _bannerInfoRow(Icons.location_on_outlined, location, r),
                const SizedBox(height: 6),
                _bannerInfoRow(Icons.person_outline, inchargeName, r),
                const SizedBox(height: 6),
                _bannerInfoRow(Icons.access_time_outlined, timing, r),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bannerInfoRow(IconData icon, String value, ResponsiveHelper r) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.textMuted),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(12),
              color: AppColors.textSecond,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  // ─── Section card ─────────────────────────────────────────────────────────

  Widget _buildSection(String title, IconData icon, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(icon, color: Colors.white, size: 16),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  // ─── Text field (editable / read-only) ───────────────────────────────────

  Widget _buildField({
    required TextEditingController ctrl,
    required String label,
    required IconData icon,
    required ResponsiveHelper r,
  }) {
    // In read-only mode render a plain styled tile instead of disabled TextField
    if (!_isEditing) {
      return _readOnlyTile(
        label: label,
        value: ctrl.text.isNotEmpty ? ctrl.text : 'N/A',
        icon: icon,
        r: r,
      );
    }

    return TextField(
      controller: ctrl,
      enabled: true,
      style: TextStyle(
        fontFamily: 'Poppins',
        fontSize: r.getFontSize(13),
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          fontFamily: 'Poppins',
          fontSize: r.getFontSize(12),
          color: AppColors.textSecond,
        ),
        prefixIcon: Icon(icon, size: 17, color: AppColors.textSecond),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppColors.accentBlue.withOpacity(0.5),
            width: 1.5,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
        ),
      ),
    );
  }

  // ─── Incharge field (read-only tile / edit dropdown) ─────────────────────

  // Widget _buildInChargeField(ResponsiveHelper r) {
  //   if (!_isEditing) {
  //     return _readOnlyTile(
  //       label: 'Personnel in Charge',
  //       value: _resolveInchargeName(),
  //       icon: Icons.person_outline,
  //       r: r,
  //     );
  //   }

  //   final validId =
  //       _employees.any((e) => e['_id']?.toString() == _selectedInchargeUser)
  //       ? _selectedInchargeUser
  //       : null;

  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       _fieldLabel('PERSONNEL IN CHARGE', r),
  //       const SizedBox(height: 6),
  //       Container(
  //         padding: const EdgeInsets.symmetric(horizontal: 12),
  //         decoration: BoxDecoration(
  //           color: Colors.white,
  //           borderRadius: BorderRadius.circular(12),
  //           border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
  //         ),
  //         child: _isLoadingDropdowns
  //             ? const Padding(
  //                 padding: EdgeInsets.symmetric(vertical: 14),
  //                 child: LinearProgressIndicator(
  //                   color: AppColors.accentBlue,
  //                   minHeight: 2,
  //                 ),
  //               )
  //             : DropdownButtonHideUnderline(
  //                 child: DropdownButton<String>(
  //                   value: validId,
  //                   isExpanded: true,
  //                   hint: Text(
  //                     'Select Personnel',
  //                     style: TextStyle(
  //                       fontFamily: 'Poppins',
  //                       fontSize: r.getFontSize(13),
  //                       color: AppColors.textMuted,
  //                     ),
  //                   ),
  //                   dropdownColor: AppColors.bgCard,
  //                   icon: const Icon(
  //                     Icons.keyboard_arrow_down_rounded,
  //                     color: AppColors.textSecond,
  //                   ),
  //                   style: TextStyle(
  //                     fontFamily: 'Poppins',
  //                     fontSize: r.getFontSize(13),
  //                     color: AppColors.textPrimary,
  //                   ),
  //                   onChanged: (v) => setState(() => _selectedInchargeUser = v),
  //                   items: _employees.map((e) {
  //                     final id = e['_id']?.toString() ?? '';
  //                     final name =
  //                         e['personalInfo']?['empName']?.toString() ??
  //                         e['staffName']?.toString() ??
  //                         'Unknown';
  //                     return DropdownMenuItem<String>(
  //                       value: id,
  //                       child: Text(
  //                         name,
  //                         overflow: TextOverflow.ellipsis,
  //                         maxLines: 1,
  //                       ),
  //                     );
  //                   }).toList(),
  //                 ),
  //               ),
  //       ),
  //     ],
  //   );
  // }
  Widget _buildInChargeField(ResponsiveHelper r) {
    if (!_isEditing) {
      return _readOnlyTile(
        label: 'Personnel in Charge',
        value: _resolveInchargeName(),
        icon: Icons.person_outline,
        r: r,
      );
    }

    Map<String, dynamic>? selectedStaff;

    try {
      selectedStaff = _employees.firstWhere(
        (e) => e['_id']?.toString() == _selectedInchargeUser,
      );
    } catch (e) {
      selectedStaff = null;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        _fieldLabel('PERSONNEL IN CHARGE', r),

        const SizedBox(height: 6),

        Container(
          decoration: BoxDecoration(
            color: Colors.white,

            borderRadius: BorderRadius.circular(12),

            border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
          ),

          child: DropdownButtonFormField<Map<String, dynamic>>(
            value: selectedStaff,

            decoration: InputDecoration(
              hintText: 'Select staff member',

              prefixIcon: const Icon(Icons.person, color: Color(0xFF6B7280)),

              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),

              filled: true,
              fillColor: Colors.white,

              contentPadding: EdgeInsets.all(r.getSpacing(16)),
            ),

            items: _employees.map((staff) {
              return DropdownMenuItem<Map<String, dynamic>>(
                value: staff,

                child: Text(
                  staff['staffName'] ??
                      staff['personalInfo']?['empName'] ??
                      'Unknown',
                ),
              );
            }).toList(),

            onChanged: (value) {
              setState(() {
                _selectedInchargeUser = value?['_id']?.toString();
              });
            },
          ),
        ),
      ],
    );
  } // ─── Project field (read-only tile / edit dropdown) ──────────────────────

  Widget _buildProjectField(ResponsiveHelper r) {
    if (!_isEditing) {
      return _readOnlyTile(
        label: 'Associated Project',
        value: _resolveProjectName(),
        icon: Icons.folder_outlined,
        r: r,
      );
    }

    final validProjectId =
        _projects.any((p) => p['_id']?.toString() == _selectedProject)
        ? _selectedProject
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('ASSOCIATED PROJECT', r),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
          ),
          child: _isLoadingDropdowns
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: LinearProgressIndicator(
                    color: AppColors.accentBlue,
                    minHeight: 2,
                  ),
                )
              : DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: validProjectId,
                    isExpanded: true,
                    hint: Text(
                      'Select Project',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(13),
                        color: AppColors.textMuted,
                      ),
                    ),
                    dropdownColor: AppColors.bgCard,
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.textSecond,
                    ),
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(13),
                      color: AppColors.textPrimary,
                    ),
                    onChanged: (v) => setState(() => _selectedProject = v),
                    items: _projects.map((p) {
                      final id = p['_id']?.toString() ?? '';
                      final name =
                          p['projectName']?.toString() ??
                          p['name']?.toString() ??
                          'Unknown Project';
                      return DropdownMenuItem<String>(
                        value: id,
                        child: Text(
                          name,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      );
                    }).toList(),
                  ),
                ),
        ),
      ],
    );
  }

  // ─── Status toggle ────────────────────────────────────────────────────────

  Widget _buildStatusToggle(ResponsiveHelper r) {
    final activeColor = const Color(0xFF10B981);
    final inactiveColor = const Color(0xFFEF4444);
    final color = _isActive ? activeColor : inactiveColor;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              _isActive ? Icons.check_circle_outline : Icons.cancel_outlined,
              color: color,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Operational Status',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(11),
                    color: AppColors.textSecond,
                  ),
                ),
                Text(
                  _isActive ? 'Active' : 'Inactive',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(14),
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          if (_isEditing)
            Switch(
              value: _isActive,
              onChanged: (v) => setState(() => _isActive = v),
              activeColor: activeColor,
            ),
        ],
      ),
    );
  }

  // ─── Save bar ─────────────────────────────────────────────────────────────

  Widget _buildSaveBar(ResponsiveHelper r) => SafeArea(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => setState(() => _isEditing = false),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                side: BorderSide(color: AppColors.borderColor.withOpacity(0.3)),
              ),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.textSecond,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: GestureDetector(
              onTap: _isSaving ? null : _saveChanges,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 48,
                decoration: BoxDecoration(
                  gradient: _isSaving ? null : AppColors.gradient,
                  color: _isSaving ? AppColors.bgItem : null,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: _isSaving
                      ? []
                      : [
                          BoxShadow(
                            color: AppColors.accentBlue.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.accentBlue,
                            ),
                          )
                        : const Icon(
                            Icons.save_outlined,
                            color: Colors.white,
                            size: 18,
                          ),
                    const SizedBox(width: 8),
                    Text(
                      _isSaving ? 'Saving...' : 'Save Changes',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(14),
                        fontWeight: FontWeight.w600,
                        color: _isSaving ? AppColors.textSecond : Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  // ─── Shared helpers ───────────────────────────────────────────────────────

  /// Styled read-only display tile — used instead of disabled widgets
  Widget _readOnlyTile({
    required String label,
    required String value,
    required IconData icon,
    required ResponsiveHelper r,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 17, color: AppColors.textSecond),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(10),
                    color: AppColors.textSecond,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(13),
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _fieldLabel(String text, ResponsiveHelper r) => Text(
    text,
    style: TextStyle(
      fontFamily: 'Poppins',
      fontSize: r.getFontSize(10),
      fontWeight: FontWeight.w600,
      color: AppColors.textMuted,
      letterSpacing: 0.5,
    ),
  );
}
