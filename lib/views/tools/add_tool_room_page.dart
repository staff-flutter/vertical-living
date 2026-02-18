import 'package:flutter/material.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/tools/tool_room_service.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';

class CreateToolRoomPage extends StatefulWidget {
  final Organization organization;
  final UserRole userRole;

  const CreateToolRoomPage({
    Key? key,
    required this.organization,
    required this.userRole,
  }) : super(key: key);

  @override
  State<CreateToolRoomPage> createState() => _CreateToolRoomPageState();
}

class _CreateToolRoomPageState extends State<CreateToolRoomPage> {
  final _formKey = GlobalKey<FormState>();
  final _roomNameController = TextEditingController();
  final _locationController = TextEditingController();
  final _issueFromController = TextEditingController(text: '09:00');
  final _issueToController = TextEditingController(text: '17:00');
  
  List<Map<String, dynamic>> _staffMembers = [];
  Map<String, dynamic>? _selectedStaff;
  bool _isActive = true;
  bool _isLoading = false;
  bool _isLoadingStaff = true;

  @override
  void initState() {
    super.initState();
    _loadStaffMembers();
  }

  @override
  void dispose() {
    _roomNameController.dispose();
    _locationController.dispose();
    _issueFromController.dispose();
    _issueToController.dispose();
    super.dispose();
  }

  Future<void> _loadStaffMembers() async {
    setState(() => _isLoadingStaff = true);
    try {
      final response = await ApiService.dio.get('/api/getusers/${widget.organization.id}/staff');
      if (response.data['ok'] == true) {
        setState(() {
          _staffMembers = List<Map<String, dynamic>>.from(response.data['data'] ?? []);
        });
      }
    } catch (e) {
      print('Error loading staff: $e');
    } finally {
      setState(() => _isLoadingStaff = false);
    }
  }

  Future<void> _createToolRoom() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedStaff == null) {
      ToastHelper.showError('Please select an in-charge person');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final response = await ToolRoomService.createToolRoom(
        toolRoomName: _roomNameController.text.trim(),
        location: _locationController.text.trim(),
        allowedIssueFrom: _issueFromController.text.trim(),
        allowedIssueTo: _issueToController.text.trim(),
        inchargeUser: _selectedStaff!['_id'],
        inchargeRole: 'staff',
        organizationId: widget.organization.id,
      );

      if (response['ok'] == true) {
        ToastHelper.showSuccess('Tool room created successfully');
        Navigator.pop(context, true);
      } else {
        ToastHelper.showError(response['message'] ?? 'Failed to create tool room');
      }
    } catch (e) {
      ToastHelper.showError('Failed to create tool room');
    } finally {
      setState(() => _isLoading = false);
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
            'Create Tool Room',
            style: TextStyle(
              fontSize: r.getFontSize(18),
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          backgroundColor: const Color(0xFF3B82F6),
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: _isLoadingStaff
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: r.getPagePadding(),
                child: Form(
                  key: _formKey,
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
                      _buildStaffDropdown(r),
                      
                      SizedBox(height: r.getSpacing(32)),
                      _buildSectionHeader(r, 'Operation Status', Icons.toggle_on),
                      SizedBox(height: r.getSpacing(16)),
                      _buildStatusToggle(r),
                      
                      SizedBox(height: r.getSpacing(40)),
                      _buildActionButtons(r),
                    ],
                  ),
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
        decoration: InputDecoration(
          labelText: 'Room Name *',
          hintText: 'Enter tool room name',
          prefixIcon: const Icon(Icons.store, color: Color(0xFF6B7280)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.all(r.getSpacing(16)),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Room name is required';
          }
          return null;
        },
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
        decoration: InputDecoration(
          labelText: 'Location *',
          hintText: 'Enter physical location',
          prefixIcon: const Icon(Icons.location_on, color: Color(0xFF6B7280)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.all(r.getSpacing(16)),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Location is required';
          }
          return null;
        },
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
        decoration: InputDecoration(
          labelText: 'Allowed Issue From *',
          hintText: 'e.g., 09:00',
          prefixIcon: const Icon(Icons.schedule, color: Color(0xFF6B7280)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.all(r.getSpacing(16)),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Issue from time is required';
          }
          return null;
        },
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
        decoration: InputDecoration(
          labelText: 'Allowed Issue To *',
          hintText: 'e.g., 17:00',
          prefixIcon: const Icon(Icons.schedule, color: Color(0xFF6B7280)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.all(r.getSpacing(16)),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Issue to time is required';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildStaffDropdown(ResponsiveHelper r) {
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
      child: DropdownButtonFormField<Map<String, dynamic>>(
        value: _selectedStaff,
        decoration: InputDecoration(
          labelText: 'Personnel in Charge *',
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
        items: _staffMembers.map((staff) {
          return DropdownMenuItem<Map<String, dynamic>>(
            value: staff,
            child: Text(staff['staffName'] ?? 'Unknown'),
          );
        }).toList(),
        onChanged: (value) {
          setState(() {
            _selectedStaff = value;
          });
        },
        validator: (value) {
          if (value == null) {
            return 'Please select a staff member';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildStatusToggle(ResponsiveHelper r) {
    return Container(
      padding: EdgeInsets.all(r.getSpacing(16)),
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
      child: Row(
        children: [
          Icon(
            _isActive ? Icons.toggle_on : Icons.toggle_off,
            color: _isActive ? const Color(0xFF10B981) : const Color(0xFF6B7280),
            size: r.getIconSize(24),
          ),
          SizedBox(width: r.getSpacing(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isActive ? 'Active' : 'Inactive',
                  style: TextStyle(
                    fontSize: r.getFontSize(16),
                    fontWeight: FontWeight.w600,
                    color: _isActive ? const Color(0xFF10B981) : const Color(0xFF6B7280),
                  ),
                ),
                Text(
                  _isActive ? 'Tool room is operational' : 'Tool room is not operational',
                  style: TextStyle(
                    fontSize: r.getFontSize(14),
                    color: const Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: _isActive,
            onChanged: (value) {
              setState(() {
                _isActive = value;
              });
            },
            activeColor: const Color(0xFF10B981),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(ResponsiveHelper r) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: r.getButtonHeight(),
          child: ElevatedButton(
            onPressed: _isLoading ? null : _createToolRoom,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF10B981),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
            ),
            child: _isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : Text(
                    'Create Room',
                    style: TextStyle(
                      fontSize: r.getFontSize(16),
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
          ),
        ),
        SizedBox(height: r.getSpacing(12)),
        SizedBox(
          width: double.infinity,
          height: r.getButtonHeight(),
          child: OutlinedButton(
            onPressed: _isLoading ? null : () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFF6B7280)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Cancel',
              style: TextStyle(
                fontSize: r.getFontSize(16),
                fontWeight: FontWeight.w600,
                color: const Color(0xFF6B7280),
              ),
            ),
          ),
        ),
      ],
    );
  }
}