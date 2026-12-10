// import 'package:flutter/material.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/services/tools/tool_room_service.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';

// class CreateToolRoomPage extends StatefulWidget {
//   final Organization organization;
//   final UserRole userRole;

//   const CreateToolRoomPage({
//     Key? key,
//     required this.organization,
//     required this.userRole,
//   }) : super(key: key);

//   @override
//   State<CreateToolRoomPage> createState() => _CreateToolRoomPageState();
// }

// class _CreateToolRoomPageState extends State<CreateToolRoomPage> {
//   final _formKey = GlobalKey<FormState>();
//   final _roomNameController = TextEditingController();
//   final _locationController = TextEditingController();
//   final _issueFromController = TextEditingController(text: '09:00');
//   final _issueToController = TextEditingController(text: '17:00');

//   List<Map<String, dynamic>> _staffMembers = [];
//   Map<String, dynamic>? _selectedStaff;
//   bool _isActive = true;
//   bool _isLoading = false;
//   bool _isLoadingStaff = true;

//   @override
//   void initState() {
//     super.initState();
//     _loadStaffMembers();
//   }

//   @override
//   void dispose() {
//     _roomNameController.dispose();
//     _locationController.dispose();
//     _issueFromController.dispose();
//     _issueToController.dispose();
//     super.dispose();
//   }

//   Future<void> _loadStaffMembers() async {
//     setState(() => _isLoadingStaff = true);
//     try {
//       final response = await ApiService.dio.get(
//         '/api/getusers/${widget.organization.id}/staff',
//       );
//       if (response.data['ok'] == true) {
//         setState(() {
//           _staffMembers = List<Map<String, dynamic>>.from(
//             response.data['data'] ?? [],
//           );
//         });
//       }
//     } catch (e) {
//       print('Error loading staff: $e');
//     } finally {
//       setState(() => _isLoadingStaff = false);
//     }
//   }

//   Future<void> _createToolRoom() async {
//     if (!_formKey.currentState!.validate()) return;
//     if (_selectedStaff == null) {
//       ToastHelper.showError('Please select an in-charge person');
//       return;
//     }

//     setState(() => _isLoading = true);
//     try {
//       final response = await ToolRoomService.createToolRoom(
//         toolRoomName: _roomNameController.text.trim(),
//         location: _locationController.text.trim(),
//         allowedIssueFrom: _issueFromController.text.trim(),
//         allowedIssueTo: _issueToController.text.trim(),
//         inchargeUser: _selectedStaff!['_id'],
//         inchargeRole: 'staff',
//         organizationId: widget.organization.id,
//         inchargeModel: 'StaffModel',
//       );

//       if (response['ok'] == true) {
//         ToastHelper.showSuccess('Tool room created successfully');
//         Navigator.pop(context, true);
//       } else {
//         ToastHelper.showError(
//           response['message'] ?? 'Failed to create tool room',
//         );
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to create tool room');
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);

//     return SafeArea(
//       child: Scaffold(
//         backgroundColor: const Color(0xFFF8FAFC),
//         appBar: AppBar(
//           title: Text(
//             'Create Tool Room',
//             style: TextStyle(
//               fontSize: r.getFontSize(18),
//               fontWeight: FontWeight.w600,
//               color: Colors.white,
//             ),
//           ),
//           backgroundColor: const Color(0xFF3B82F6),
//           elevation: 0,
//           iconTheme: const IconThemeData(color: Colors.white),
//         ),
//         body: _isLoadingStaff
//             ? const Center(child: CircularProgressIndicator())
//             : SingleChildScrollView(
//                 padding: r.getPagePadding(),
//                 child: Form(
//                   key: _formKey,
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       _buildSectionHeader(r, 'Room Information', Icons.store),
//                       SizedBox(height: r.getSpacing(16)),
//                       _buildRoomNameField(r),
//                       SizedBox(height: r.getSpacing(20)),
//                       _buildLocationField(r),

//                       SizedBox(height: r.getSpacing(32)),
//                       _buildSectionHeader(
//                         r,
//                         'Issue and Return Timings',
//                         Icons.access_time,
//                       ),
//                       SizedBox(height: r.getSpacing(16)),
//                       _buildIssueFromField(r),
//                       SizedBox(height: r.getSpacing(20)),
//                       _buildIssueToField(r),

//                       SizedBox(height: r.getSpacing(32)),
//                       _buildSectionHeader(
//                         r,
//                         'Personnel in Charge',
//                         Icons.person,
//                       ),
//                       SizedBox(height: r.getSpacing(16)),
//                       _buildStaffDropdown(r),

//                       SizedBox(height: r.getSpacing(32)),
//                       _buildSectionHeader(
//                         r,
//                         'Operation Status',
//                         Icons.toggle_on,
//                       ),
//                       SizedBox(height: r.getSpacing(16)),
//                       _buildStatusToggle(r),

//                       SizedBox(height: r.getSpacing(40)),
//                       _buildActionButtons(r),
//                     ],
//                   ),
//                 ),
//               ),
//       ),
//     );
//   }

//   Widget _buildSectionHeader(ResponsiveHelper r, String title, IconData icon) {
//     return Row(
//       children: [
//         Container(
//           padding: const EdgeInsets.all(8),
//           decoration: BoxDecoration(
//             color: const Color(0xFF3B82F6).withOpacity(0.1),
//             borderRadius: BorderRadius.circular(8),
//           ),
//           child: Icon(
//             icon,
//             color: const Color(0xFF3B82F6),
//             size: r.getIconSize(20),
//           ),
//         ),
//         SizedBox(width: r.getSpacing(12)),
//         Text(
//           title,
//           style: TextStyle(
//             fontSize: r.getFontSize(18),
//             fontWeight: FontWeight.w600,
//             color: const Color(0xFF1F2937),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildRoomNameField(ResponsiveHelper r) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: TextFormField(
//         controller: _roomNameController,
//         decoration: InputDecoration(
//           labelText: 'Room Name *',
//           hintText: 'Enter tool room name',
//           prefixIcon: const Icon(Icons.store, color: Color(0xFF6B7280)),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide.none,
//           ),
//           filled: true,
//           fillColor: Colors.white,
//           contentPadding: EdgeInsets.all(r.getSpacing(16)),
//         ),
//         validator: (value) {
//           if (value == null || value.trim().isEmpty) {
//             return 'Room name is required';
//           }
//           return null;
//         },
//       ),
//     );
//   }

//   Widget _buildLocationField(ResponsiveHelper r) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: TextFormField(
//         controller: _locationController,
//         decoration: InputDecoration(
//           labelText: 'Location *',
//           hintText: 'Enter physical location',
//           prefixIcon: const Icon(Icons.location_on, color: Color(0xFF6B7280)),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide.none,
//           ),
//           filled: true,
//           fillColor: Colors.white,
//           contentPadding: EdgeInsets.all(r.getSpacing(16)),
//         ),
//         validator: (value) {
//           if (value == null || value.trim().isEmpty) {
//             return 'Location is required';
//           }
//           return null;
//         },
//       ),
//     );
//   }

//   Widget _buildIssueFromField(ResponsiveHelper r) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: TextFormField(
//         controller: _issueFromController,
//         decoration: InputDecoration(
//           labelText: 'Allowed Issue From *',
//           hintText: 'e.g., 09:00',
//           prefixIcon: const Icon(Icons.schedule, color: Color(0xFF6B7280)),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide.none,
//           ),
//           filled: true,
//           fillColor: Colors.white,
//           contentPadding: EdgeInsets.all(r.getSpacing(16)),
//         ),
//         validator: (value) {
//           if (value == null || value.trim().isEmpty) {
//             return 'Issue from time is required';
//           }
//           return null;
//         },
//       ),
//     );
//   }

//   Widget _buildIssueToField(ResponsiveHelper r) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: TextFormField(
//         controller: _issueToController,
//         decoration: InputDecoration(
//           labelText: 'Allowed Issue To *',
//           hintText: 'e.g., 17:00',
//           prefixIcon: const Icon(Icons.schedule, color: Color(0xFF6B7280)),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide.none,
//           ),
//           filled: true,
//           fillColor: Colors.white,
//           contentPadding: EdgeInsets.all(r.getSpacing(16)),
//         ),
//         validator: (value) {
//           if (value == null || value.trim().isEmpty) {
//             return 'Issue to time is required';
//           }
//           return null;
//         },
//       ),
//     );
//   }

//   Widget _buildStaffDropdown(ResponsiveHelper r) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: DropdownButtonFormField<Map<String, dynamic>>(
//         value: _selectedStaff,
//         decoration: InputDecoration(
//           labelText: 'Personnel in Charge *',
//           hintText: 'Select staff member',
//           prefixIcon: const Icon(Icons.person, color: Color(0xFF6B7280)),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide.none,
//           ),
//           filled: true,
//           fillColor: Colors.white,
//           contentPadding: EdgeInsets.all(r.getSpacing(16)),
//         ),
//         items: _staffMembers.map((staff) {
//           return DropdownMenuItem<Map<String, dynamic>>(
//             value: staff,
//             child: Text(staff['staffName'] ?? 'Unknown'),
//           );
//         }).toList(),
//         onChanged: (value) {
//           setState(() {
//             _selectedStaff = value;
//           });
//         },
//         validator: (value) {
//           if (value == null) {
//             return 'Please select a staff member';
//           }
//           return null;
//         },
//       ),
//     );
//   }

//   Widget _buildStatusToggle(ResponsiveHelper r) {
//     return Container(
//       padding: EdgeInsets.all(r.getSpacing(16)),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Icon(
//             _isActive ? Icons.toggle_on : Icons.toggle_off,
//             color: _isActive
//                 ? const Color(0xFF10B981)
//                 : const Color(0xFF6B7280),
//             size: r.getIconSize(24),
//           ),
//           SizedBox(width: r.getSpacing(12)),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   _isActive ? 'Active' : 'Inactive',
//                   style: TextStyle(
//                     fontSize: r.getFontSize(16),
//                     fontWeight: FontWeight.w600,
//                     color: _isActive
//                         ? const Color(0xFF10B981)
//                         : const Color(0xFF6B7280),
//                   ),
//                 ),
//                 Text(
//                   _isActive
//                       ? 'Tool room is operational'
//                       : 'Tool room is not operational',
//                   style: TextStyle(
//                     fontSize: r.getFontSize(14),
//                     color: const Color(0xFF6B7280),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Switch(
//             value: _isActive,
//             onChanged: (value) {
//               setState(() {
//                 _isActive = value;
//               });
//             },
//             activeColor: const Color(0xFF10B981),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildActionButtons(ResponsiveHelper r) {
//     return Column(
//       children: [
//         SizedBox(
//           width: double.infinity,
//           height: r.getButtonHeight(),
//           child: ElevatedButton(
//             onPressed: _isLoading ? null : _createToolRoom,
//             style: ElevatedButton.styleFrom(
//               backgroundColor: const Color(0xFF10B981),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               elevation: 2,
//             ),
//             child: _isLoading
//                 ? const CircularProgressIndicator(color: Colors.white)
//                 : Text(
//                     'Create Room',
//                     style: TextStyle(
//                       fontSize: r.getFontSize(16),
//                       fontWeight: FontWeight.w600,
//                       color: Colors.white,
//                     ),
//                   ),
//           ),
//         ),
//         SizedBox(height: r.getSpacing(12)),
//         SizedBox(
//           width: double.infinity,
//           height: r.getButtonHeight(),
//           child: OutlinedButton(
//             onPressed: _isLoading ? null : () => Navigator.pop(context),
//             style: OutlinedButton.styleFrom(
//               side: const BorderSide(color: Color(0xFF6B7280)),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12),
//               ),
//             ),
//             child: Text(
//               'Cancel',
//               style: TextStyle(
//                 fontSize: r.getFontSize(16),
//                 fontWeight: FontWeight.w600,
//                 color: const Color(0xFF6B7280),
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/tools/tool_room_service.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/theme/app_colors.dart';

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
  String? _selectedStaffId; // store ID string, not Map object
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
      final response = await ApiService.dio.get(
        '/api/getusers/${widget.organization.id}/staff',
      );
      if (response.data['ok'] == true) {
        setState(() {
          _staffMembers = List<Map<String, dynamic>>.from(
            response.data['data'] ?? [],
          );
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
    if (_selectedStaffId == null) {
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
        inchargeUser: _selectedStaffId!,
        inchargeRole: 'staff',
        organizationId: widget.organization.id,
        inchargeModel: 'StaffModel',
      );

      if (response['ok'] == true) {
        ToastHelper.showSuccess('Tool room created successfully');
        Navigator.pop(context, true);
      } else {
        ToastHelper.showError(
          response['message'] ?? 'Failed to create tool room',
        );
      }
    } catch (e) {
      ToastHelper.showError('Failed to create tool room');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ─── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.bgItem,
        appBar: _buildAppBar(r),
        bottomNavigationBar: _buildSaveBar(r),
        body: _isLoadingStaff
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.accentBlue),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Room Information ──────────────────────────────
                      _buildSection('Room Information', Icons.store_outlined, [
                        _buildTextField(
                          ctrl: _roomNameController,
                          label: 'Room Name',
                          hint: 'Enter tool room name',
                          icon: Icons.store_outlined,
                          r: r,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Room name is required'
                              : null,
                        ),
                        const SizedBox(height: 10),
                        _buildTextField(
                          ctrl: _locationController,
                          label: 'Physical Location',
                          hint: 'Enter physical location',
                          icon: Icons.location_on_outlined,
                          r: r,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Location is required'
                              : null,
                        ),
                      ]),
                      const SizedBox(height: 16),

                      // ── Timings ───────────────────────────────────────
                      _buildSection(
                        'Issue & Return Timings',
                        Icons.access_time_outlined,
                        [
                          _buildTextField(
                            ctrl: _issueFromController,
                            label: 'Issue From Time',
                            hint: 'e.g., 09:00',
                            icon: Icons.login_outlined,
                            r: r,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Issue from time is required'
                                : null,
                          ),
                          const SizedBox(height: 10),
                          _buildTextField(
                            ctrl: _issueToController,
                            label: 'Issue To Time',
                            hint: 'e.g., 17:00',
                            icon: Icons.logout_outlined,
                            r: r,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Issue to time is required'
                                : null,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // ── Personnel ─────────────────────────────────────
                      _buildSection(
                        'Personnel & Project',
                        Icons.people_outline,
                        [_buildStaffDropdown(r)],
                      ),
                      const SizedBox(height: 16),

                      // ── Status ────────────────────────────────────────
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
      ),
    );
  }

  // ─── AppBar ────────────────────────────────────────────────────────────────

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
          'Create Tool Room',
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
                'Add a new tool room',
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
  );

  // ─── Section card ──────────────────────────────────────────────────────────

  Widget _buildSection(String title, IconData icon, List<Widget> children) =>
      Container(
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
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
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

  // ─── Text field ────────────────────────────────────────────────────────────

  Widget _buildTextField({
    required TextEditingController ctrl,
    required String label,
    required String hint,
    required IconData icon,
    required ResponsiveHelper r,
    String? Function(String?)? validator,
  }) => TextFormField(
    controller: ctrl,
    validator: validator,
    style: TextStyle(
      fontFamily: 'Poppins',
      fontSize: r.getFontSize(13),
      color: AppColors.textPrimary,
    ),
    decoration: InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: TextStyle(
        fontFamily: 'Poppins',
        fontSize: r.getFontSize(12),
        color: AppColors.textSecond,
      ),
      hintStyle: TextStyle(
        fontFamily: 'Poppins',
        fontSize: r.getFontSize(12),
        color: AppColors.textMuted,
      ),
      prefixIcon: Icon(icon, size: 17, color: AppColors.textSecond),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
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
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
      ),
      errorStyle: const TextStyle(fontFamily: 'Poppins', fontSize: 11),
    ),
  );

  // ─── Staff dropdown ────────────────────────────────────────────────────────

  Widget _buildStaffDropdown(ResponsiveHelper r) {
    final validId =
        _staffMembers.any((e) => e['_id']?.toString() == _selectedStaffId)
        ? _selectedStaffId
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('PERSONNEL IN CHARGE', r),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: validId,
              isExpanded: true,
              hint: Text(
                'Select staff member',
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
              onChanged: (v) => setState(() => _selectedStaffId = v),
              items: _staffMembers.map((e) {
                final id = e['_id']?.toString() ?? '';
                final name =
                    e['personalInfo']?['empName']?.toString() ??
                    e['staffName']?.toString() ??
                    'Unknown';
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

  // ─── Status toggle ─────────────────────────────────────────────────────────

  Widget _buildStatusToggle(ResponsiveHelper r) {
    const activeColor = Color(0xFF10B981);
    const inactiveColor = Color(0xFFEF4444);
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
          Switch(
            value: _isActive,
            onChanged: (v) => setState(() => _isActive = v),
            activeColor: activeColor,
          ),
        ],
      ),
    );
  }

  // ─── Bottom save bar ───────────────────────────────────────────────────────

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
          // Cancel
          Expanded(
            child: OutlinedButton(
              onPressed: _isLoading ? null : () => Navigator.pop(context),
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
          // Create
          Expanded(
            flex: 2,
            child: GestureDetector(
              onTap: _isLoading ? null : _createToolRoom,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 48,
                decoration: BoxDecoration(
                  gradient: _isLoading ? null : AppColors.gradient,
                  color: _isLoading ? AppColors.bgItem : null,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: _isLoading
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
                    _isLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.accentBlue,
                            ),
                          )
                        : const Icon(
                            Icons.add_circle_outline,
                            color: Colors.white,
                            size: 18,
                          ),
                    const SizedBox(width: 8),
                    Text(
                      _isLoading ? 'Creating...' : 'Create Room',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(14),
                        fontWeight: FontWeight.w600,
                        color: _isLoading ? AppColors.textSecond : Colors.white,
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

  // ─── Helper ────────────────────────────────────────────────────────────────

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
