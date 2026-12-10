import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/bloc/organization/organization_bloc.dart';
import 'package:vertical_living/bloc/organization/organization_event.dart';
import 'package:vertical_living/bloc/organization/organization_state.dart';
import 'package:vertical_living/services/staff/staff assignment service.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';

class StaffAssignmentWidget extends StatefulWidget {
  final Project project;
  final Organization organization;
  final UserRole userRole;
  final String stageName;
  final String? assignedStaffId;
  final String? assignedStaffName;
  final Function(String staffId, String staffName) onStaffAssigned;

  const StaffAssignmentWidget({
    Key? key,
    required this.project,
    required this.organization,
    required this.userRole,
    required this.stageName,
    this.assignedStaffId,
    this.assignedStaffName,
    required this.onStaffAssigned,
  }) : super(key: key);

  @override
  State<StaffAssignmentWidget> createState() => _StaffAssignmentWidgetState();
}

class _StaffAssignmentWidgetState extends State<StaffAssignmentWidget> {
  List<Map<String, dynamic>> _staffsList = [];

  @override
  void initState() {
    super.initState();
    context.read<OrganizationBloc>().add(
      GetStaffsOfOrganization(widget.organization.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return BlocListener<OrganizationBloc, OrganizationState>(
      listener: (context, state) {
        if (state is StaffLoaded) {
          setState(() {
            _staffsList = state.staffs;
          });
        }
      },
      child: Container(
        padding: EdgeInsets.all(responsive.getSpacing(14)),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFFFF), // ✅ white card
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            /// ICON (stage theme blue touch)
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5FF), // light blue bg
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.person_outline,
                color: Color(0xFF5B89FF), // 🔵 stage theme blue
                size: 18,
              ),
            ),

            SizedBox(width: responsive.getSpacing(12)),

            /// TEXT (client info style)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Staff Member',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: responsive.getFontSize(12),
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF64748B), // secondary
                    ),
                  ),

                  SizedBox(height: responsive.getSpacing(4)),

                  Text(
                    widget.assignedStaffName ?? 'Not Assigned',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: responsive.getFontSize(14),
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF343D49), // primary
                    ),
                  ),
                ],
              ),
            ),

            /// EDIT BUTTON (stage blue theme)
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: _showAssignStaffDialog,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.edit_outlined,
                  size: 18,
                  color: Color(0xFF5B89FF), // 🔵 same as stage
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // void _showAssignStaffDialog() {
  //   if (_staffsList.isEmpty) {
  //     context.read<OrganizationBloc>().add(
  //       GetStaffsOfOrganization(widget.organization.id),
  //     );
  //   }

  //   String? selectedStaffId;

  //   showDialog(
  //     context: context,
  //     builder: (ctx) => BlocBuilder<OrganizationBloc, OrganizationState>(
  //       builder: (context, state) {
  //         List<Map<String, dynamic>> currentStaffList = _staffsList;

  //         if (state is StaffLoaded) {
  //           currentStaffList = state.staffs;
  //         }

  //         return AlertDialog(
  //           title: Text(' Assign Staff to ${widget.stageName}'),
  //           content: Column(
  //             mainAxisSize: MainAxisSize.min,
  //             children: [
  //               if (currentStaffList.isEmpty)
  //                 Column(
  //                   children: [
  //                     const Text('No staff members available'),
  //                     const SizedBox(height: 8),
  //                     ElevatedButton(
  //                       onPressed: () {
  //                         context.read<OrganizationBloc>().add(
  //                           GetStaffsOfOrganization(widget.organization.id),
  //                         );
  //                       },
  //                       child: const Text('Reload Staff'),
  //                     ),
  //                   ],
  //                 )
  //               else
  //                 DropdownButtonFormField<String>(
  //                   value: selectedStaffId,
  //                   decoration: const InputDecoration(
  //                     labelText: 'Select Staff Member',
  //                     border: OutlineInputBorder(),
  //                   ),
  //                   items: [
  //                     // Add "Select Assignment" option
  //                     const DropdownMenuItem<String>(
  //                       value: 'SELECT_ASSIGNMENT',
  //                       child: Row(
  //                         children: [
  //                           Icon(
  //                             Icons.assignment,
  //                             color: Colors.grey,
  //                             size: 20,
  //                           ),
  //                           SizedBox(width: 8),
  //                           Text(
  //                             'Select Assignment',
  //                             style: TextStyle(
  //                               color: Colors.grey,
  //                               fontWeight: FontWeight.w600,
  //                             ),
  //                           ),
  //                         ],
  //                       ),
  //                     ),
  //                     // Add remove option if staff is currently assigned
  //                     // if (widget.assignedStaffId != null)
  //                     //   const DropdownMenuItem<String>(
  //                     //     value: 'REMOVE_ASSIGNMENT',
  //                     //     child: Row(
  //                     //       children: [
  //                     //         Icon(Icons.remove_circle, color: Colors.red, size: 20),
  //                     //         SizedBox(width: 8),
  //                     //         Text(
  //                     //           'Remove Assignment',
  //                     //           style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
  //                     //         ),
  //                     //       ],
  //                     //     ),
  //                     //   ),
  //                     // Add staff members
  //                     ...currentStaffList.map((staff) {
  //                       final name = staff['staffName'] as String? ?? 'Unknown';
  //                       final email = staff['email'] as String? ?? '';
  //                       return DropdownMenuItem<String>(
  //                         value: staff['_id'] as String,
  //                         child: Text(
  //                           name,
  //                           style: const TextStyle(
  //                             fontWeight: FontWeight.w600,
  //                             color: Colors.black,
  //                           ),
  //                         ),
  //                       );
  //                     }).toList(),
  //                   ],
  //                   onChanged: (value) {
  //                     selectedStaffId = value;
  //                   },
  //                 ),
  //             ],
  //           ),
  //           actions: [
  //             TextButton(
  //               onPressed: () => Navigator.pop(ctx),
  //               child: const Text('Cancel'),
  //             ),
  //             ElevatedButton(
  //               onPressed: () async {
  //                 if (selectedStaffId != null) {
  //                   Navigator.pop(ctx);
  //                   if (selectedStaffId == 'REMOVE_ASSIGNMENT' ||
  //                       selectedStaffId == 'SELECT_ASSIGNMENT') {
  //                     await _removeStaffAssignment();
  //                   } else {
  //                     await _assignStaff(selectedStaffId!);
  //                   }
  //                 }
  //               },
  //               child: Text(
  //                 (selectedStaffId == 'REMOVE_ASSIGNMENT' ||
  //                         selectedStaffId == 'SELECT_ASSIGNMENT')
  //                     ? 'Remove'
  //                     : 'Assign',
  //               ),
  //             ),
  //           ],
  //         );
  //       },
  //     ),
  //   );
  // }
  void _showAssignStaffDialog() {
    if (_staffsList.isEmpty) {
      context.read<OrganizationBloc>().add(
        GetStaffsOfOrganization(widget.organization.id),
      );
    }

    String? selectedStaffId;

    showDialog(
      context: context,
      builder: (ctx) => BlocBuilder<OrganizationBloc, OrganizationState>(
        builder: (context, state) {
          List<Map<String, dynamic>> currentStaffList = _staffsList;

          if (state is StaffLoaded) {
            currentStaffList = state.staffs;
          }

          return AlertDialog(
            backgroundColor: const Color(0xFFF8FAFF),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),

            /// TITLE
            title: Text(
              'Assign Staff to ${widget.stageName}',
              style: const TextStyle(
                color: Color(0xFF343D49),
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),

            /// CONTENT
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (currentStaffList.isEmpty)
                  Column(
                    children: [
                      const Text(
                        'No staff members available',
                        style: TextStyle(color: Color(0xFF64748B)),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E293B),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () {
                          context.read<OrganizationBloc>().add(
                            GetStaffsOfOrganization(widget.organization.id),
                          );
                        },
                        child: const Text(
                          'Reload Staff',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  )
                else
                  DropdownButtonFormField<String>(
                    value: selectedStaffId,
                    dropdownColor: const Color(0xFFFFFFFF),

                    decoration: InputDecoration(
                      labelText: 'Select Staff Member',
                      labelStyle: const TextStyle(color: Color(0xFF64748B)),
                      filled: true,
                      fillColor: const Color(0xFFF1F5FF), // 🔵 light blue bg
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ),

                      /// ❌ remove borders
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Color(0xFF4A6CF7), // 🔵 focus highlight
                          width: 1,
                        ),
                      ),
                    ),

                    items: [
                      const DropdownMenuItem<String>(
                        value: 'SELECT_ASSIGNMENT',
                        child: Text(
                          'Select Assignment',
                          style: TextStyle(
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      ...currentStaffList.map((staff) {
                        final name = staff['staffName'] as String? ?? 'Unknown';

                        return DropdownMenuItem<String>(
                          value: staff['_id'] as String,
                          child: Text(
                            name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF343D49),
                            ),
                          ),
                        );
                      }).toList(),
                    ],

                    onChanged: (value) {
                      selectedStaffId = value;
                    },
                  ),
              ],
            ),

            /// ACTIONS
            actions: [
              /// CANCEL
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text(
                  "Cancel",
                  style: TextStyle(
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              /// 🔥 GRADIENT ASSIGN BUTTON (same as Create Room)
              GestureDetector(
                onTap: () async {
                  if (selectedStaffId != null) {
                    Navigator.pop(ctx);

                    if (selectedStaffId == 'REMOVE_ASSIGNMENT' ||
                        selectedStaffId == 'SELECT_ASSIGNMENT') {
                      await _removeStaffAssignment();
                    } else {
                      await _assignStaff(selectedStaffId!);
                    }
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF5B89FF), Color(0xFFA4B9FF)],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    (selectedStaffId == 'REMOVE_ASSIGNMENT' ||
                            selectedStaffId == 'SELECT_ASSIGNMENT')
                        ? "Remove"
                        : "Assign",
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _assignStaff(String staffId) async {
    try {
      final service = StaffAssignmentService();
      final response = await service.assignStaff(
        projectId: widget.project.id,
        staffId: staffId,
        stageName: widget.stageName,
        callingUserRole: widget.userRole.name,
      );

      if (response.success) {
        String staffName = response.assignedStaffName ?? 'Unknown';

        if (staffName == 'Unknown') {
          final localStaff = _staffsList.firstWhere(
            (staff) => staff['_id'] == staffId,
            orElse: () => {},
          );
          if (localStaff.isNotEmpty) {
            staffName = localStaff['staffName'] as String? ?? 'Unknown';
          }
        }

        // Save to local storage
        await service.saveStageAssignment(
          projectId: widget.project.id,
          stageName: widget.stageName,
          staffId: staffId,
          staffName: staffName,
        );

        widget.onStaffAssigned(staffId, staffName);
        ToastHelper.showSuccess('Staff assigned successfully');
      } else {
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      ToastHelper.showError('Failed to assign staff: $e');
    }
  }

  Future<void> _removeStaffAssignment() async {
    try {
      final service = StaffAssignmentService();

      final response = await service.assignStaff(
        projectId: widget.project.id,
        staffId: 'null',
        stageName: widget.stageName,
        callingUserRole: widget.userRole.name,
      );

      if (response.success) {
        await service.removeStageAssignment(
          projectId: widget.project.id,
          stageName: widget.stageName,
        );

        widget.onStaffAssigned('', 'Not Assigned');
        ToastHelper.showSuccess('Staff assignment removed');
      } else {
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      ToastHelper.showError('Failed to remove assignment: $e');
    }
  }
}
