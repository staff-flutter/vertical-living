// import 'package:flutter/material.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/services/staff/employee_service.dart';
// import 'package:vertical_living/utils/toast_helper.dart';

// import 'create_employee_widget.dart';

// // Minimal responsive helper used for spacing/font sizing

// // Data model
// enum EmpType { organization, nonOrganization }

// class Employee {
//   final String name;
//   final String email;
//   final String phone;
//   final String department;
//   final EmpType type;

//   final String id;

//   Employee({
//     required this.id,
//     required this.name,
//     required this.email,
//     required this.phone,
//     required this.department,
//     required this.type,
//   });
// }

// class HumanResourcesPage extends StatefulWidget {
//   final String organizationId;
//   const HumanResourcesPage({Key? key, required this.organizationId})
//     : super(key: key);

//   @override
//   State<HumanResourcesPage> createState() => _HumanResourcesPageState();
// }

// class _HumanResourcesPageState extends State<HumanResourcesPage> {
//   // UI state
//   final TextEditingController _searchCtrl = TextEditingController();
//   EmpType? _orgFilter; // null = all
//   String _deptFilter = 'All Department';
//   bool _isLoading = false;

//   // Department list exactly as shown
//   final List<String> departments = const [
//     'All Department',
//     'Accounting',
//     'Logistics',
//     'Factory Production',
//     'HR & Administration',
//     'Legal',
//     'Procurement',
//   ];

//   // Employees from API
//   List<Employee> allEmployees = [];

//   @override
//   void initState() {
//     super.initState();
//     _loadEmployees();
//   }

//   Future<void> _loadEmployees() async {
//     if (!mounted) return;
//     setState(() => _isLoading = true);
//     try {
//       final response = await EmployeeService.getAllEmployees(
//         organizationId: widget.organizationId,
//         department: _deptFilter,
//       );

//       if (!mounted) return;

//       if (response.success && response.data != null) {
//         final employeesData = response.data['data'] as List;
//         setState(() {
//           allEmployees = employeesData
//               .map(
//                 (emp) => Employee(
//                   id: emp['_id'],
//                   name: emp['personalInfo']['empName'] ?? '',
//                   email: emp['personalInfo']['email'] ?? '',
//                   phone: emp['personalInfo']['phoneNo'] ?? '',
//                   department:
//                       emp['employment']['department'] ??
//                       (emp['employeeModel'] == 'WorkerModel'
//                           ? emp['employeeModel'].toString().split('M')[0]
//                           : 'N/A'),
//                   type: emp['empRole'] == 'organization_staff'
//                       ? EmpType.organization
//                       : EmpType.nonOrganization,
//                 ),
//               )
//               .toList();
//         });
//       } else {
//         ToastHelper.showError(response.message ?? 'Failed to load employees');
//       }
//     } catch (e) {
//       if (mounted) {
//         ToastHelper.showError('Failed to load employees: $e');
//       }
//     } finally {
//       if (mounted) {
//         setState(() => _isLoading = false);
//       }
//     }
//   }

//   List<Employee> get filteredEmployees {
//     final q = _searchCtrl.text.trim().toLowerCase();

//     final filtered = allEmployees.where((e) {
//       final matchQuery =
//           q.isEmpty ||
//           e.name.toLowerCase().contains(q) ||
//           e.email.toLowerCase().contains(q) ||
//           e.phone.toLowerCase().contains(q);
//       final matchType = _orgFilter == null || e.type == _orgFilter;
//       final matchDept =
//           _deptFilter == 'All Department' ||
//           e.department == _deptFilter ||
//           (e.department == 'HR & Administration' &&
//               _deptFilter == 'HR & Administration') ||
//           (e.department == 'HR & Administration' &&
//               _deptFilter == 'HR & Adminstration');

//       return matchQuery && matchType && matchDept;
//     }).toList();

//     return filtered;
//   }

//   @override
//   void dispose() {
//     _searchCtrl.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);
//     const primary = Color(0xFF2563EB);
//     const danger = Color(0xFFEF4444);

//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F7FA),
//       appBar: AppBar(
//         elevation: 0,
//         backgroundColor: Colors.white,
//         title: Row(
//           children: [
//             const Icon(Icons.groups, color: primary),
//             const SizedBox(width: 8),
//             Text(
//               'Human Resources',
//               style: TextStyle(
//                 color: const Color(0xFF111827),
//                 fontWeight: FontWeight.w800,
//                 fontSize: r.sp(18),
//               ),
//             ),
//           ],
//         ),
//       ),
//       body: SingleChildScrollView(
//         padding: EdgeInsets.all(r.gap(12)),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Subtitle
//             Text(
//               "Manage your organization's employees and their information",
//               style: TextStyle(
//                 color: const Color(0xFF6B7280),
//                 fontSize: r.sp(12),
//               ),
//             ),
//             SizedBox(height: r.gap(12)),

//             // Search + Create button
//             Row(
//               children: [
//                 Expanded(
//                   child: TextField(
//                     controller: _searchCtrl,
//                     onChanged: (_) => setState(() {}),
//                     decoration: InputDecoration(
//                       prefixIcon: const Icon(Icons.search),
//                       hintText: 'Search with Name or Email or Phno',
//                       isDense: true,
//                       contentPadding: EdgeInsets.all(r.gap(12)),
//                       filled: true,
//                       fillColor: Colors.white,
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: BorderSide(color: Colors.grey.shade200),
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: BorderSide(color: Colors.grey.shade200),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(
//                           color: primary,
//                           width: 1.5,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//                 SizedBox(width: r.gap(10)),
//                 ElevatedButton(
//                   onPressed: () async {
//                     final result = await Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (context) => CreateEmployeePage(
//                           organizationId: widget.organizationId,
//                         ),
//                       ),
//                     );

//                     if (!mounted) return;

//                     if (result == true) {
//                       _loadEmployees();
//                     }
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: primary,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     padding: EdgeInsets.symmetric(
//                       horizontal: r.gap(14),
//                       vertical: r.gap(12),
//                     ),
//                   ),
//                   child: const Text(
//                     'Create New Employee',
//                     style: TextStyle(color: Colors.white),
//                   ),
//                 ),
//               ],
//             ),

//             SizedBox(height: r.gap(16)),

//             // Filters Card
//             Container(
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(color: const Color(0xFFE5E7EB)),
//               ),
//               padding: EdgeInsets.all(r.gap(12)),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     children: [
//                       const Icon(Icons.filter_alt, color: primary),
//                       SizedBox(width: r.gap(6)),
//                       Text(
//                         'Filters',
//                         style: TextStyle(
//                           fontWeight: FontWeight.w700,
//                           fontSize: r.sp(14),
//                         ),
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: r.gap(12)),

//                   // Organization Type
//                   Text(
//                     'Organization Type',
//                     style: TextStyle(
//                       color: const Color(0xFF6B7280),
//                       fontSize: r.sp(12),
//                     ),
//                   ),
//                   SizedBox(height: r.gap(6)),
//                   DropdownButtonFormField<EmpType?>(
//                     value: _orgFilter,
//                     items: const [
//                       DropdownMenuItem(value: null, child: Text('All')),
//                       DropdownMenuItem(
//                         value: EmpType.organization,
//                         child: Text('Organization staff'),
//                       ),
//                       DropdownMenuItem(
//                         value: EmpType.nonOrganization,
//                         child: Text('Non-organization staff'),
//                       ),
//                     ],
//                     onChanged: (v) => setState(() => _orgFilter = v),
//                     decoration: InputDecoration(
//                       isDense: true,
//                       contentPadding: EdgeInsets.symmetric(
//                         horizontal: r.gap(12),
//                         vertical: r.gap(12),
//                       ),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                     ),
//                   ),

//                   SizedBox(height: r.gap(12)),

//                   // Department
//                   Text(
//                     'Department',
//                     style: TextStyle(
//                       color: const Color(0xFF6B7280),
//                       fontSize: r.sp(12),
//                     ),
//                   ),
//                   SizedBox(height: r.gap(6)),
//                   DropdownButtonFormField<String>(
//                     value: _deptFilter,
//                     items: departments
//                         .map((d) => DropdownMenuItem(value: d, child: Text(d)))
//                         .toList(),
//                     onChanged: (v) {
//                       setState(() => _deptFilter = v ?? 'All Department');
//                       _loadEmployees(); // Reload employees when department filter changes
//                     },
//                     decoration: InputDecoration(
//                       isDense: true,
//                       contentPadding: EdgeInsets.symmetric(
//                         horizontal: r.gap(12),
//                         vertical: r.gap(12),
//                       ),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),

//             SizedBox(height: r.gap(16)),

//             // Employee Table (scrollable both directions)
//             Container(
//               height: 500,
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(color: const Color(0xFFE5E7EB)),
//               ),
//               child: _isLoading
//                   ? const Center(child: CircularProgressIndicator())
//                   : filteredEmployees.isEmpty
//                   ? const Center(child: Text('No employees found'))
//                   : SingleChildScrollView(
//                       scrollDirection: Axis.horizontal,
//                       child: SingleChildScrollView(
//                         child: DataTable(
//                           columnSpacing: 20,
//                           headingRowColor: MaterialStateProperty.all(
//                             const Color(0xFFF9FAFB),
//                           ),
//                           columns: [
//                             DataColumn(
//                               label: Text(
//                                 'EMPLOYEE',
//                                 style: TextStyle(
//                                   fontSize: r.sp(12),
//                                   fontWeight: FontWeight.w700,
//                                   color: const Color(0xFF6B7280),
//                                 ),
//                               ),
//                             ),
//                             DataColumn(
//                               label: Text(
//                                 'EMAIL',
//                                 style: TextStyle(
//                                   fontSize: r.sp(12),
//                                   fontWeight: FontWeight.w700,
//                                   color: const Color(0xFF6B7280),
//                                 ),
//                               ),
//                             ),
//                             DataColumn(
//                               label: Text(
//                                 'PHONE',
//                                 style: TextStyle(
//                                   fontSize: r.sp(12),
//                                   fontWeight: FontWeight.w700,
//                                   color: const Color(0xFF6B7280),
//                                 ),
//                               ),
//                             ),
//                             DataColumn(
//                               label: Text(
//                                 'DEPARTMENT',
//                                 style: TextStyle(
//                                   fontSize: r.sp(12),
//                                   fontWeight: FontWeight.w700,
//                                   color: const Color(0xFF6B7280),
//                                 ),
//                               ),
//                             ),
//                             DataColumn(
//                               label: Text(
//                                 'TYPE',
//                                 style: TextStyle(
//                                   fontSize: r.sp(12),
//                                   fontWeight: FontWeight.w700,
//                                   color: const Color(0xFF6B7280),
//                                 ),
//                               ),
//                             ),
//                             DataColumn(
//                               label: Text(
//                                 'ACTIONS',
//                                 style: TextStyle(
//                                   fontSize: r.sp(12),
//                                   fontWeight: FontWeight.w700,
//                                   color: const Color(0xFF6B7280),
//                                 ),
//                               ),
//                             ),
//                           ],
//                           rows: filteredEmployees
//                               .map(
//                                 (e) => DataRow(
//                                   cells: [
//                                     DataCell(
//                                       Text(
//                                         e.name,
//                                         style: TextStyle(
//                                           fontWeight: FontWeight.w600,
//                                           fontSize: r.sp(14),
//                                         ),
//                                       ),
//                                     ),
//                                     DataCell(
//                                       Text(
//                                         e.email,
//                                         style: TextStyle(fontSize: r.sp(13)),
//                                       ),
//                                     ),
//                                     DataCell(
//                                       Text(
//                                         e.phone,
//                                         style: TextStyle(fontSize: r.sp(13)),
//                                       ),
//                                     ),
//                                     DataCell(
//                                       Text(
//                                         e.department,
//                                         style: TextStyle(fontSize: r.sp(13)),
//                                       ),
//                                     ),
//                                     DataCell(
//                                       Container(
//                                         padding: EdgeInsets.symmetric(
//                                           horizontal: r.gap(10),
//                                           vertical: r.gap(6),
//                                         ),
//                                         decoration: BoxDecoration(
//                                           color: const Color(0xFFEFF6FF),
//                                           borderRadius: BorderRadius.circular(
//                                             20,
//                                           ),
//                                         ),
//                                         child: Text(
//                                           e.type == EmpType.organization
//                                               ? 'Organization Staff'
//                                               : 'Non-Organization Staff',
//                                           style: TextStyle(
//                                             color: primary,
//                                             fontWeight: FontWeight.w600,
//                                             fontSize: r.sp(12),
//                                           ),
//                                         ),
//                                       ),
//                                     ),
//                                     DataCell(
//                                       Row(
//                                         mainAxisSize: MainAxisSize.min,
//                                         children: [
//                                           ElevatedButton.icon(
//                                             onPressed: () => {
//                                               Navigator.push(
//                                                 context,
//                                                 MaterialPageRoute(
//                                                   builder: (context) =>
//                                                       CreateEmployeePage(
//                                                         organizationId: widget
//                                                             .organizationId,
//                                                         empId: e.id,
//                                                       ),
//                                                 ),
//                                               ),
//                                             },
//                                             style: ElevatedButton.styleFrom(
//                                               backgroundColor: const Color(
//                                                 0xFFEFF6FF,
//                                               ),
//                                               foregroundColor: primary,
//                                               elevation: 0,
//                                               padding: EdgeInsets.symmetric(
//                                                 horizontal: r.gap(8),
//                                                 vertical: r.gap(4),
//                                               ),
//                                             ),
//                                             icon: const Icon(
//                                               Icons.visibility,
//                                               size: 16,
//                                             ),
//                                             label: const Text('View'),
//                                           ),
//                                           SizedBox(width: r.gap(8)),
//                                           ElevatedButton.icon(
//                                             onPressed: () => _confirmDelete(e),
//                                             style: ElevatedButton.styleFrom(
//                                               backgroundColor: danger,
//                                               foregroundColor: Colors.white,
//                                               elevation: 0,
//                                               padding: EdgeInsets.symmetric(
//                                                 horizontal: r.gap(8),
//                                                 vertical: r.gap(4),
//                                               ),
//                                             ),
//                                             icon: const Icon(
//                                               Icons.delete,
//                                               size: 16,
//                                             ),
//                                             label: const Text('Delete'),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               )
//                               .toList(),
//                         ),
//                       ),
//                     ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _headerCell(
//     String text, {
//     required int flex,
//     required ResponsiveHelper r,
//     bool alignEnd = false,
//   }) {
//     return Expanded(
//       flex: flex,
//       child: Align(
//         alignment: alignEnd ? Alignment.centerRight : Alignment.centerLeft,
//         child: Text(
//           text,
//           style: TextStyle(
//             fontSize: r.sp(12),
//             color: const Color(0xFF6B7280),
//             fontWeight: FontWeight.w700,
//           ),
//         ),
//       ),
//     );
//   }

//   void _showEmployee(Employee e) {
//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//         title: const Text('Employee Details'),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text('Name: ${e.name}'),
//             Text('Email: ${e.email}'),
//             Text('Phone: ${e.phone}'),
//             Text('Department: ${e.department}'),
//             Text(
//               'Type: ${e.type == EmpType.organization ? 'Organization staff' : 'Non-organization staff'}',
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Close'),
//           ),
//         ],
//       ),
//     );
//   }

//   void _confirmDelete(Employee e) async {
//     final confirmed = await showDialog<bool>(
//       context: context,
//       builder: (_) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//         title: const Text('Delete Employee'),
//         content: Text('Are you sure you want to delete ${e.name}?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context, false),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () => Navigator.pop(context, true),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: const Color(0xFFEF4444),
//             ),
//             child: const Text('Delete'),
//           ),
//         ],
//       ),
//     );

//     if (confirmed == true) {
//       try {
//         final response = await EmployeeService.deleteEmployee(e.id);
//         if (response.success) {
//           ToastHelper.showSuccess('Employee deleted successfully');
//           _loadEmployees();
//         } else {
//           ToastHelper.showError(response.message);
//         }
//       } catch (ex) {
//         ToastHelper.showError('Failed to delete employee: $ex');
//       }
//     }
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/services/staff/employee_service.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/theme/app_colors.dart';

// import 'create_employee_widget.dart';

// enum EmpType { organization, nonOrganization }

// class Employee {
//   final String id;
//   final String name;
//   final String email;
//   final String phone;
//   final String department;
//   final EmpType type;

//   Employee({
//     required this.id,
//     required this.name,
//     required this.email,
//     required this.phone,
//     required this.department,
//     required this.type,
//   });
// }

// class HumanResourcesPage extends StatefulWidget {
//   final String organizationId;
//   const HumanResourcesPage({Key? key, required this.organizationId})
//     : super(key: key);

//   @override
//   State<HumanResourcesPage> createState() => _HumanResourcesPageState();
// }

// class _HumanResourcesPageState extends State<HumanResourcesPage> {
//   final TextEditingController _searchCtrl = TextEditingController();
//   EmpType? _orgFilter;
//   String _deptFilter = 'All Department';
//   bool _isLoading = false;

//   final List<String> departments = const [
//     'All Department',
//     'Accounting',
//     'Logistics',
//     'Factory Production',
//     'HR & Administration',
//     'Legal',
//     'Procurement',
//   ];

//   List<Employee> allEmployees = [];

//   @override
//   void initState() {
//     super.initState();
//     _loadEmployees();
//     _searchCtrl.addListener(() => setState(() {}));
//   }

//   @override
//   void dispose() {
//     _searchCtrl.dispose();
//     super.dispose();
//   }

//   Future<void> _loadEmployees() async {
//     if (!mounted) return;
//     setState(() => _isLoading = true);
//     try {
//       final response = await EmployeeService.getAllEmployees(
//         organizationId: widget.organizationId,
//         department: _deptFilter,
//       );
//       if (!mounted) return;
//       if (response.success && response.data != null) {
//         final data = response.data['data'] as List;
//         setState(() {
//           allEmployees = data.map((emp) {
//             return Employee(
//               id: emp['_id'],
//               name: emp['personalInfo']['empName'] ?? '',
//               email: emp['personalInfo']['email'] ?? '',
//               phone: emp['personalInfo']['phoneNo'] ?? '',
//               department:
//                   emp['employment']['department'] ??
//                   (emp['employeeModel'] == 'WorkerModel'
//                       ? emp['employeeModel'].toString().split('M')[0]
//                       : 'N/A'),
//               type: emp['empRole'] == 'organization_staff'
//                   ? EmpType.organization
//                   : EmpType.nonOrganization,
//             );
//           }).toList();
//         });
//       } else {
//         ToastHelper.showError(response.message ?? 'Failed to load employees');
//       }
//     } catch (e) {
//       if (mounted) ToastHelper.showError('Failed to load employees: $e');
//     } finally {
//       if (mounted) setState(() => _isLoading = false);
//     }
//   }

//   List<Employee> get _filtered {
//     final q = _searchCtrl.text.trim().toLowerCase();
//     return allEmployees.where((e) {
//       final matchQ =
//           q.isEmpty ||
//           e.name.toLowerCase().contains(q) ||
//           e.email.toLowerCase().contains(q) ||
//           e.phone.toLowerCase().contains(q);
//       final matchType = _orgFilter == null || e.type == _orgFilter;
//       final matchDept =
//           _deptFilter == 'All Department' ||
//           e.department == _deptFilter ||
//           (e.department == 'HR & Administration' &&
//               _deptFilter == 'HR & Administration');
//       return matchQ && matchType && matchDept;
//     }).toList();
//   }

//   // ── Summary counts ─────────────────────────────────────────────────────────

//   int get _orgCount =>
//       allEmployees.where((e) => e.type == EmpType.organization).length;
//   int get _nonOrgCount =>
//       allEmployees.where((e) => e.type == EmpType.nonOrganization).length;

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.bgItem,
//       appBar: AppBar(
//         backgroundColor: AppColors.bgItem,
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: AppColors.textSecond),
//           onPressed: () => Navigator.pop(context),
//         ),
//         titleSpacing: 0,
//         title: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               'Human Resources',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 17,
//                 fontWeight: FontWeight.w600,
//                 color: AppColors.textPrimary,
//               ),
//             ),
//             ShaderMask(
//               shaderCallback: (b) => AppColors.gradient.createShader(b),
//               child: const Text(
//                 'Manage your team',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 11,
//                   color: Colors.white,
//                   fontWeight: FontWeight.w400,
//                 ),
//               ),
//             ),
//           ],
//         ),
//         actions: [
//           Padding(
//             padding: const EdgeInsets.only(right: 12),
//             child: GestureDetector(
//               onTap: () async {
//                 final result = await Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (_) => CreateEmployeePage(
//                       organizationId: widget.organizationId,
//                     ),
//                   ),
//                 );
//                 if (result == true) _loadEmployees();
//               },
//               child: Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 12,
//                   vertical: 6,
//                 ),
//                 decoration: const BoxDecoration(
//                   gradient: AppColors.gradient,
//                   borderRadius: BorderRadius.all(Radius.circular(20)),
//                 ),
//                 child: const Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Icon(
//                       Icons.person_add_outlined,
//                       color: Colors.white,
//                       size: 14,
//                     ),
//                     SizedBox(width: 5),
//                     Text(
//                       'Add',
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: 12,
//                         fontWeight: FontWeight.w600,
//                         color: Colors.white,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//       body: SafeArea(

//         child: RefreshIndicator(
//           color: AppColors.accentBlue,
//           onRefresh: _loadEmployees,
//           child: SingleChildScrollView(
//             physics: const AlwaysScrollableScrollPhysics(),
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // ── Summary cards ─────────────────────────────────────
//                 _buildSummaryRow(),
//                 const SizedBox(height: 16),

//                 // ── Search ────────────────────────────────────────────
//                 _buildSearchBar(),
//                 const SizedBox(height: 14),

//                 // ── Filters ───────────────────────────────────────────
//                 _buildFiltersCard(),
//                 const SizedBox(height: 16),

//                 // ── List ──────────────────────────────────────────────
//                 _buildList(),

//                 const SizedBox(height: 40),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   // ── Summary Row ────────────────────────────────────────────────────────────

//   Widget _buildSummaryRow() {
//     return Row(
//       children: [
//         _summaryCard(
//           icon: Icons.groups_outlined,
//           label: 'Total',
//           value: '${allEmployees.length}',
//           color: AppColors.accentBlue,
//         ),
//         const SizedBox(width: 10),
//         _summaryCard(
//           icon: Icons.business_center_outlined,
//           label: 'Org Staff',
//           value: '$_orgCount',
//           color: const Color(0xFF10B981),
//         ),
//         const SizedBox(width: 10),
//         _summaryCard(
//           icon: Icons.person_outline,
//           label: 'Non-Org',
//           value: '$_nonOrgCount',
//           color: const Color(0xFFF59E0B),
//         ),
//       ],
//     );
//   }

//   Widget _summaryCard({
//     required IconData icon,
//     required String label,
//     required String value,
//     required Color color,
//   }) {
//     return Expanded(
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(14),
//           boxShadow: [
//             BoxShadow(
//               color: color.withOpacity(0.08),
//               blurRadius: 8,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: Row(
//           children: [
//             Container(
//               width: 32,
//               height: 32,
//               decoration: BoxDecoration(
//                 color: color.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Icon(icon, color: color, size: 16),
//             ),
//             const SizedBox(width: 8),
//             Flexible(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     value,
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: 16,
//                       fontWeight: FontWeight.w800,
//                       color: color,
//                       height: 1,
//                     ),
//                   ),
//                   Text(
//                     label,
//                     style: const TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: 10,
//                       color: AppColors.textMuted,
//                       fontWeight: FontWeight.w500,
//                     ),
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ── Search Bar ─────────────────────────────────────────────────────────────

//   Widget _buildSearchBar() {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
//       child: Row(
//         children: [
//           ShaderMask(
//             shaderCallback: (b) => AppColors.gradient.createShader(b),
//             child: const Icon(Icons.search, color: Colors.white, size: 18),
//           ),
//           const SizedBox(width: 10),
//           Expanded(
//             child: TextField(
//               controller: _searchCtrl,
//               style: const TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 13,
//                 color: AppColors.textPrimary,
//               ),
//               decoration: InputDecoration(
//                 border: InputBorder.none,
//                 hintText: 'Search by name, email or phone...',
//                 hintStyle: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 13,
//                   color: AppColors.textMuted.withOpacity(0.7),
//                 ),
//                 isDense: true,
//                 contentPadding: const EdgeInsets.symmetric(vertical: 12),
//               ),
//             ),
//           ),
//           if (_searchCtrl.text.isNotEmpty)
//             GestureDetector(
//               onTap: () {
//                 _searchCtrl.clear();
//                 setState(() {});
//               },
//               child: const Icon(
//                 Icons.close,
//                 size: 16,
//                 color: AppColors.textMuted,
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   // ── Filters Card ───────────────────────────────────────────────────────────

//   Widget _buildFiltersCard() {
//     return Container(
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(14),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Header
//           Row(
//             children: [
//               Container(
//                 width: 30,
//                 height: 30,
//                 decoration: BoxDecoration(
//                   gradient: AppColors.gradient,
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: const Icon(
//                   Icons.filter_alt_outlined,
//                   color: Colors.white,
//                   size: 15,
//                 ),
//               ),
//               const SizedBox(width: 8),
//               const Text(
//                 'Filters',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 13,
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.textPrimary,
//                 ),
//               ),
//               const Spacer(),
//               // Active filter count badge
//               if (_orgFilter != null || _deptFilter != 'All Department')
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 8,
//                     vertical: 2,
//                   ),
//                   decoration: BoxDecoration(
//                     color: AppColors.accentBlue.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: Text(
//                     '${(_orgFilter != null ? 1 : 0) + (_deptFilter != 'All Department' ? 1 : 0)} active',
//                     style: const TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: 10,
//                       fontWeight: FontWeight.w600,
//                       color: AppColors.accentBlue,
//                     ),
//                   ),
//                 ),
//             ],
//           ),
//           const SizedBox(height: 12),

//           // Two dropdowns side by side
//           Row(
//             children: [
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'Staff Type',
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: 11,
//                         fontWeight: FontWeight.w600,
//                         color: AppColors.textSecond,
//                       ),
//                     ),
//                     const SizedBox(height: 5),
//                     _filterDropdown<EmpType?>(
//                       value: _orgFilter,
//                       hint: 'All Types',
//                       items: const [
//                         DropdownMenuItem(
//                           value: null,
//                           child: Text(
//                             'All',
//                             style: TextStyle(
//                               fontFamily: 'Poppins',
//                               fontSize: 12,
//                             ),
//                           ),
//                         ),
//                         DropdownMenuItem(
//                           value: EmpType.organization,
//                           child: Text(
//                             'Org Staff',
//                             style: TextStyle(
//                               fontFamily: 'Poppins',
//                               fontSize: 12,
//                             ),
//                           ),
//                         ),
//                         DropdownMenuItem(
//                           value: EmpType.nonOrganization,
//                           child: Text(
//                             'Non-Org',
//                             style: TextStyle(
//                               fontFamily: 'Poppins',
//                               fontSize: 12,
//                             ),
//                           ),
//                         ),
//                       ],
//                       onChanged: (v) => setState(() => _orgFilter = v),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'Department',
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: 11,
//                         fontWeight: FontWeight.w600,
//                         color: AppColors.textSecond,
//                       ),
//                     ),
//                     const SizedBox(height: 5),
//                     _filterDropdown<String>(
//                       value: _deptFilter,
//                       hint: 'All Departments',
//                       items: departments
//                           .map(
//                             (d) => DropdownMenuItem(
//                               value: d,
//                               child: Text(
//                                 d,
//                                 style: const TextStyle(
//                                   fontFamily: 'Poppins',
//                                   fontSize: 12,
//                                 ),
//                                 overflow: TextOverflow.ellipsis,
//                               ),
//                             ),
//                           )
//                           .toList(),
//                       onChanged: (v) {
//                         setState(() => _deptFilter = v ?? 'All Department');
//                         _loadEmployees();
//                       },
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _filterDropdown<T>({
//     required T value,
//     required String hint,
//     required List<DropdownMenuItem<T>> items,
//     required ValueChanged<T?> onChanged,
//   }) {
//     return DropdownButtonFormField<T>(
//       value: value,
//       isExpanded: true,
//       dropdownColor: Colors.white,
//       style: const TextStyle(
//         fontFamily: 'Poppins',
//         fontSize: 12,
//         color: AppColors.textPrimary,
//       ),
//       decoration: InputDecoration(
//         isDense: true,
//         filled: true,
//         fillColor: AppColors.bgItem,
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 10,
//           vertical: 10,
//         ),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(8),
//           borderSide: BorderSide.none,
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(8),
//           borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(8),
//           borderSide: BorderSide(color: AppColors.accentBlue.withOpacity(0.4)),
//         ),
//       ),
//       items: items,
//       onChanged: onChanged,
//     );
//   }

//   // ── Employee List ──────────────────────────────────────────────────────────

//   Widget _buildList() {
//     if (_isLoading) {
//       return const Center(
//         child: Padding(
//           padding: EdgeInsets.symmetric(vertical: 60),
//           child: CircularProgressIndicator(color: AppColors.accentBlue),
//         ),
//       );
//     }

//     final list = _filtered;

//     if (list.isEmpty) {
//       return Container(
//         width: double.infinity,
//         padding: const EdgeInsets.symmetric(vertical: 60),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(14),
//         ),
//         child: Column(
//           children: [
//             ShaderMask(
//               shaderCallback: (b) => AppColors.gradient.createShader(b),
//               child: const Icon(
//                 Icons.group_off_outlined,
//                 size: 44,
//                 color: Colors.white,
//               ),
//             ),
//             const SizedBox(height: 12),
//             const Text(
//               'No employees found',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 14,
//                 fontWeight: FontWeight.w600,
//                 color: AppColors.textPrimary,
//               ),
//             ),
//             const SizedBox(height: 4),
//             const Text(
//               'Try adjusting your search or filters.',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 12,
//                 color: AppColors.textMuted,
//               ),
//             ),
//           ],
//         ),
//       );
//     }

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // Result count
//         Padding(
//           padding: const EdgeInsets.only(bottom: 10),
//           child: Text(
//             '${list.length} employee${list.length == 1 ? '' : 's'}',
//             style: const TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: 11,
//               fontWeight: FontWeight.w600,
//               color: AppColors.textMuted,
//             ),
//           ),
//         ),
//         ...list.map((e) => _employeeCard(e)).toList(),
//       ],
//     );
//   }

//   // ── Employee Card ──────────────────────────────────────────────────────────

//   Widget _employeeCard(Employee e) {
//     final isOrg = e.type == EmpType.organization;
//     final initials = e.name.isNotEmpty
//         ? e.name
//               .trim()
//               .split(' ')
//               .take(2)
//               .map((w) => w.isNotEmpty ? w[0].toUpperCase() : '')
//               .join()
//         : '?';

//     return Container(
//       margin: const EdgeInsets.only(bottom: 10),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: AppColors.borderColor.withOpacity(0.12)),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.03),
//             blurRadius: 6,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: IntrinsicHeight(
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             // Left accent bar
//             Container(
//               width: 4,
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   begin: Alignment.topCenter,
//                   end: Alignment.bottomCenter,
//                   colors: isOrg
//                       ? [AppColors.accentBlue, const Color(0xFFA8C0FF)]
//                       : [const Color(0xFF10B981), const Color(0xFF6EE7B7)],
//                 ),
//                 borderRadius: const BorderRadius.only(
//                   topLeft: Radius.circular(14),
//                   bottomLeft: Radius.circular(14),
//                 ),
//               ),
//             ),

//             // Content
//             Expanded(
//               child: Padding(
//                 padding: const EdgeInsets.all(12),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // ── Top row: avatar + name + badge ────────────────
//                     Row(
//                       children: [
//                         // Avatar
//                         Container(
//                           width: 40,
//                           height: 40,
//                           decoration: BoxDecoration(
//                             gradient: isOrg
//                                 ? AppColors.gradient
//                                 : const LinearGradient(
//                                     colors: [
//                                       Color(0xFF10B981),
//                                       Color(0xFF6EE7B7),
//                                     ],
//                                     begin: Alignment.topLeft,
//                                     end: Alignment.bottomRight,
//                                   ),
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: Center(
//                             child: Text(
//                               initials,
//                               style: const TextStyle(
//                                 fontFamily: 'Poppins',
//                                 fontSize: 14,
//                                 fontWeight: FontWeight.w700,
//                                 color: Colors.white,
//                               ),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 10),
//                         // Name + dept
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 e.name.isNotEmpty ? e.name : 'Unknown',
//                                 style: const TextStyle(
//                                   fontFamily: 'Poppins',
//                                   fontSize: 13,
//                                   fontWeight: FontWeight.w700,
//                                   color: AppColors.textPrimary,
//                                 ),
//                                 maxLines: 1,
//                                 overflow: TextOverflow.ellipsis,
//                               ),
//                               const SizedBox(height: 2),
//                               Row(
//                                 children: [
//                                   const Icon(
//                                     Icons.business_outlined,
//                                     size: 10,
//                                     color: AppColors.textMuted,
//                                   ),
//                                   const SizedBox(width: 3),
//                                   Flexible(
//                                     child: Text(
//                                       e.department,
//                                       style: const TextStyle(
//                                         fontFamily: 'Poppins',
//                                         fontSize: 10,
//                                         color: AppColors.textMuted,
//                                       ),
//                                       maxLines: 1,
//                                       overflow: TextOverflow.ellipsis,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                         ),
//                         // Type badge
//                         Container(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 8,
//                             vertical: 3,
//                           ),
//                           decoration: BoxDecoration(
//                             color: isOrg
//                                 ? AppColors.accentBlue.withOpacity(0.1)
//                                 : const Color(0xFF10B981).withOpacity(0.1),
//                             borderRadius: BorderRadius.circular(20),
//                           ),
//                           child: Text(
//                             isOrg ? 'Org' : 'Non-Org',
//                             style: TextStyle(
//                               fontFamily: 'Poppins',
//                               fontSize: 9,
//                               fontWeight: FontWeight.w700,
//                               color: isOrg
//                                   ? AppColors.accentBlue
//                                   : const Color(0xFF10B981),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),

//                     const SizedBox(height: 10),
//                     Container(
//                       height: 1,
//                       color: AppColors.borderColor.withOpacity(0.1),
//                     ),
//                     const SizedBox(height: 10),

//                     // ── Contact info row ──────────────────────────────
//                     Row(
//                       children: [
//                         Expanded(
//                           child: _contactChip(
//                             icon: Icons.email_outlined,
//                             text: e.email.isNotEmpty ? e.email : '-',
//                           ),
//                         ),
//                         const SizedBox(width: 8),
//                         Expanded(
//                           child: _contactChip(
//                             icon: Icons.phone_outlined,
//                             text: e.phone.isNotEmpty ? e.phone : '-',
//                           ),
//                         ),
//                       ],
//                     ),

//                     const SizedBox(height: 10),

//                     // ── Actions ───────────────────────────────────────
//                     Row(
//                       children: [
//                         Expanded(
//                           child: _cardActionBtn(
//                             label: 'View',
//                             icon: Icons.visibility_outlined,
//                             color: AppColors.accentBlue,
//                             bgColor: AppColors.accentBlue.withOpacity(0.08),
//                             onTap: () async {
//                               final result = await Navigator.push(
//                                 context,
//                                 MaterialPageRoute(
//                                   builder: (_) => CreateEmployeePage(
//                                     organizationId: widget.organizationId,
//                                     empId: e.id,
//                                   ),
//                                 ),
//                               );
//                               if (result == true) _loadEmployees();
//                             },
//                           ),
//                         ),
//                         const SizedBox(width: 8),
//                         Expanded(
//                           child: _cardActionBtn(
//                             label: 'Delete',
//                             icon: Icons.delete_outline,
//                             color: const Color(0xFFEF4444),
//                             bgColor: const Color(0xFFEF4444).withOpacity(0.08),
//                             onTap: () => _confirmDelete(e),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _contactChip({required IconData icon, required String text}) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
//       decoration: BoxDecoration(
//         color: AppColors.bgItem,
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: AppColors.borderColor.withOpacity(0.12)),
//       ),
//       child: Row(
//         children: [
//           Icon(icon, size: 11, color: AppColors.accentBlue),
//           const SizedBox(width: 5),
//           Flexible(
//             child: Text(
//               text,
//               style: const TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 10,
//                 color: AppColors.textSecond,
//                 fontWeight: FontWeight.w500,
//               ),
//               maxLines: 1,
//               overflow: TextOverflow.ellipsis,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _cardActionBtn({
//     required String label,
//     required IconData icon,
//     required Color color,
//     required Color bgColor,
//     required VoidCallback onTap,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.symmetric(vertical: 8),
//         decoration: BoxDecoration(
//           color: bgColor,
//           borderRadius: BorderRadius.circular(8),
//           border: Border.all(color: color.withOpacity(0.2)),
//         ),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(icon, size: 13, color: color),
//             const SizedBox(width: 5),
//             Text(
//               label,
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 12,
//                 fontWeight: FontWeight.w600,
//                 color: color,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ── Dialogs ────────────────────────────────────────────────────────────────

//   void _confirmDelete(Employee e) async {
//     final confirmed = await showDialog<bool>(
//       context: context,
//       builder: (_) => AlertDialog(
//         backgroundColor: AppColors.bgCard,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         titlePadding: EdgeInsets.zero,
//         title: Container(
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//           decoration: const BoxDecoration(
//             gradient: AppColors.gradient,
//             borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//           ),
//           child: Row(
//             children: [
//               Expanded(
//                 child: Text(
//                   'Delete "${e.name}"?',
//                   style: const TextStyle(
//                     fontFamily: 'Poppins',
//                     fontWeight: FontWeight.w600,
//                     fontSize: 14,
//                     color: Colors.white,
//                   ),
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ),
//               GestureDetector(
//                 onTap: () => Navigator.pop(context, false),
//                 child: const Icon(Icons.close, color: Colors.white, size: 18),
//               ),
//             ],
//           ),
//         ),
//         content: Text(
//           'Are you sure you want to delete ${e.name}? This action cannot be undone.',
//           style: const TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: 13,
//             color: AppColors.textSecond,
//             height: 1.5,
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context, false),
//             child: const Text(
//               'Cancel',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 color: AppColors.textSecond,
//               ),
//             ),
//           ),
//           GestureDetector(
//             onTap: () => Navigator.pop(context, true),
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               decoration: BoxDecoration(
//                 color: const Color(0xFFEF4444),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: const Text(
//                 'Delete',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   color: Colors.white,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );

//     if (confirmed == true) {
//       try {
//         final response = await EmployeeService.deleteEmployee(e.id);
//         if (response.success) {
//           ToastHelper.showSuccess('Employee deleted successfully');
//           _loadEmployees();
//         } else {
//           ToastHelper.showError(response.message);
//         }
//       } catch (ex) {
//         ToastHelper.showError('Failed to delete employee: $ex');
//       }
//     }
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/services/staff/employee_service.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'create_employee_widget.dart';

// enum EmpType { organization, nonOrganization }

// class Employee {
//   final String id;
//   final String name;
//   final String email;
//   final String phone;
//   final String department;
//   final EmpType type;

//   Employee({
//     required this.id,
//     required this.name,
//     required this.email,
//     required this.phone,
//     required this.department,
//     required this.type,
//   });
// }

// class HumanResourcesPage extends StatefulWidget {
//   final String organizationId;
//   const HumanResourcesPage({Key? key, required this.organizationId})
//     : super(key: key);

//   @override
//   State<HumanResourcesPage> createState() => _HumanResourcesPageState();
// }

// class _HumanResourcesPageState extends State<HumanResourcesPage> {
//   final TextEditingController _searchCtrl = TextEditingController();
//   EmpType? _orgFilter;
//   String _deptFilter = 'All Department';
//   bool _isLoading = false;

//   final List<String> departments = const [
//     'All Department',
//     'Accounting',
//     'Logistics',
//     'Factory Production',
//     'HR & Administration',
//     'Legal',
//     'Procurement',
//   ];

//   List<Employee> allEmployees = [];

//   @override
//   void initState() {
//     super.initState();
//     _loadEmployees();
//     _searchCtrl.addListener(() => setState(() {}));
//   }

//   @override
//   void dispose() {
//     _searchCtrl.dispose();
//     super.dispose();
//   }

//   Future<void> _loadEmployees() async {
//     if (!mounted) return;
//     setState(() => _isLoading = true);
//     try {
//       final response = await EmployeeService.getAllEmployees(
//         organizationId: widget.organizationId,
//         department: _deptFilter,
//       );
//       if (!mounted) return;
//       if (response.success && response.data != null) {
//         final employeesData = response.data['data'] as List;
//         setState(() {
//           allEmployees = employeesData
//               .map(
//                 (emp) => Employee(
//                   id: emp['_id'],
//                   name: emp['personalInfo']['empName'] ?? '',
//                   email: emp['personalInfo']['email'] ?? '',
//                   phone: emp['personalInfo']['phoneNo'] ?? '',
//                   department:
//                       emp['employment']['department'] ??
//                       (emp['employeeModel'] == 'WorkerModel'
//                           ? emp['employeeModel'].toString().split('M')[0]
//                           : 'N/A'),
//                   type: emp['empRole'] == 'organization_staff'
//                       ? EmpType.organization
//                       : EmpType.nonOrganization,
//                 ),
//               )
//               .toList();
//         });
//       } else {
//         ToastHelper.showError(response.message ?? 'Failed to load employees');
//       }
//     } catch (e) {
//       if (mounted) ToastHelper.showError('Failed to load employees: $e');
//     } finally {
//       if (mounted) setState(() => _isLoading = false);
//     }
//   }

//   List<Employee> get filteredEmployees {
//     final q = _searchCtrl.text.trim().toLowerCase();
//     return allEmployees.where((e) {
//       final matchQuery =
//           q.isEmpty ||
//           e.name.toLowerCase().contains(q) ||
//           e.email.toLowerCase().contains(q) ||
//           e.phone.toLowerCase().contains(q);
//       final matchType = _orgFilter == null || e.type == _orgFilter;
//       final matchDept =
//           _deptFilter == 'All Department' ||
//           e.department == _deptFilter ||
//           (e.department == 'HR & Administration' &&
//               _deptFilter == 'HR & Administration') ||
//           (e.department == 'HR & Administration' &&
//               _deptFilter == 'HR & Adminstration');
//       return matchQuery && matchType && matchDept;
//     }).toList();
//   }

//   int get _orgCount =>
//       allEmployees.where((e) => e.type == EmpType.organization).length;
//   int get _nonOrgCount =>
//       allEmployees.where((e) => e.type == EmpType.nonOrganization).length;

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.bgItem,
//       appBar: AppBar(
//         backgroundColor: AppColors.bgItem,
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: AppColors.textSecond),
//           onPressed: () => Navigator.pop(context),
//         ),
//         titleSpacing: 0,
//         title: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               'Human Resources',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 17,
//                 fontWeight: FontWeight.w600,
//                 color: AppColors.textPrimary,
//               ),
//             ),
//             ShaderMask(
//               shaderCallback: (b) => AppColors.gradient.createShader(b),
//               child: const Text(
//                 'Manage your team',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 11,
//                   color: Colors.white,
//                   fontWeight: FontWeight.w400,
//                 ),
//               ),
//             ),
//           ],
//         ),
//         actions: [
//           Padding(
//             padding: const EdgeInsets.only(right: 12),
//             child: GestureDetector(
//               onTap: () async {
//                 final result = await Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (_) => CreateEmployeePage(
//                       organizationId: widget.organizationId,
//                     ),
//                   ),
//                 );
//                 if (!mounted) return;
//                 if (result == true) _loadEmployees();
//               },
//               child: Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 12,
//                   vertical: 6,
//                 ),
//                 decoration: const BoxDecoration(
//                   gradient: AppColors.gradient,
//                   borderRadius: BorderRadius.all(Radius.circular(20)),
//                 ),
//                 child: const Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Icon(
//                       Icons.person_add_outlined,
//                       color: Colors.white,
//                       size: 14,
//                     ),
//                     SizedBox(width: 5),
//                     Text(
//                       'Add Employee',
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: 12,
//                         fontWeight: FontWeight.w600,
//                         color: Colors.white,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//       body: SafeArea(
//         child: RefreshIndicator(
//           color: AppColors.accentBlue,
//           onRefresh: _loadEmployees,
//           child: SingleChildScrollView(
//             physics: const AlwaysScrollableScrollPhysics(),
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // ── Summary cards ──────────────────────────────────
//                 Row(
//                   children: [
//                     _summaryCard(
//                       icon: Icons.groups_outlined,
//                       label: 'Total',
//                       value: '${allEmployees.length}',
//                       color: AppColors.accentBlue,
//                     ),
//                     const SizedBox(width: 10),
//                     _summaryCard(
//                       icon: Icons.business_center_outlined,
//                       label: 'Org Staff',
//                       value: '$_orgCount',
//                       color: const Color(0xFF10B981),
//                     ),
//                     const SizedBox(width: 10),
//                     _summaryCard(
//                       icon: Icons.person_outline,
//                       label: 'Non-Org',
//                       value: '$_nonOrgCount',
//                       color: const Color(0xFFF59E0B),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 16),

//                 // ── Search ─────────────────────────────────────────
//                 Container(
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(12),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.04),
//                         blurRadius: 8,
//                         offset: const Offset(0, 2),
//                       ),
//                     ],
//                   ),
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 14,
//                     vertical: 2,
//                   ),
//                   child: Row(
//                     children: [
//                       ShaderMask(
//                         shaderCallback: (b) =>
//                             AppColors.gradient.createShader(b),
//                         child: const Icon(
//                           Icons.search,
//                           color: Colors.white,
//                           size: 18,
//                         ),
//                       ),
//                       const SizedBox(width: 10),
//                       Expanded(
//                         child: TextField(
//                           controller: _searchCtrl,
//                           style: const TextStyle(
//                             fontFamily: 'Poppins',
//                             fontSize: 13,
//                             color: AppColors.textPrimary,
//                           ),
//                           decoration: InputDecoration(
//                             border: InputBorder.none,
//                             hintText: 'Search by name, email or phone...',
//                             hintStyle: TextStyle(
//                               fontFamily: 'Poppins',
//                               fontSize: 13,
//                               color: AppColors.textMuted.withOpacity(0.7),
//                             ),
//                             isDense: true,
//                             contentPadding: const EdgeInsets.symmetric(
//                               vertical: 12,
//                             ),
//                           ),
//                         ),
//                       ),
//                       if (_searchCtrl.text.isNotEmpty)
//                         GestureDetector(
//                           onTap: () => _searchCtrl.clear(),
//                           child: const Icon(
//                             Icons.close,
//                             size: 16,
//                             color: AppColors.textMuted,
//                           ),
//                         ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 14),

//                 // ── Filters ────────────────────────────────────────
//                 Container(
//                   padding: const EdgeInsets.all(14),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(14),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.04),
//                         blurRadius: 8,
//                         offset: const Offset(0, 2),
//                       ),
//                     ],
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         children: [
//                           Container(
//                             width: 30,
//                             height: 30,
//                             decoration: BoxDecoration(
//                               gradient: AppColors.gradient,
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                             child: const Icon(
//                               Icons.filter_alt_outlined,
//                               color: Colors.white,
//                               size: 15,
//                             ),
//                           ),
//                           const SizedBox(width: 8),
//                           const Text(
//                             'Filters',
//                             style: TextStyle(
//                               fontFamily: 'Poppins',
//                               fontSize: 13,
//                               fontWeight: FontWeight.w600,
//                               color: AppColors.textPrimary,
//                             ),
//                           ),
//                           const Spacer(),
//                           if (_orgFilter != null ||
//                               _deptFilter != 'All Department')
//                             Container(
//                               padding: const EdgeInsets.symmetric(
//                                 horizontal: 8,
//                                 vertical: 2,
//                               ),
//                               decoration: BoxDecoration(
//                                 color: AppColors.accentBlue.withOpacity(0.1),
//                                 borderRadius: BorderRadius.circular(20),
//                               ),
//                               child: Text(
//                                 '${(_orgFilter != null ? 1 : 0) + (_deptFilter != 'All Department' ? 1 : 0)} active',
//                                 style: const TextStyle(
//                                   fontFamily: 'Poppins',
//                                   fontSize: 10,
//                                   fontWeight: FontWeight.w600,
//                                   color: AppColors.accentBlue,
//                                 ),
//                               ),
//                             ),
//                         ],
//                       ),
//                       const SizedBox(height: 12),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 const Text(
//                                   'Staff Type',
//                                   style: TextStyle(
//                                     fontFamily: 'Poppins',
//                                     fontSize: 11,
//                                     fontWeight: FontWeight.w600,
//                                     color: AppColors.textSecond,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 5),
//                                 _filterDropdown<EmpType?>(
//                                   value: _orgFilter,
//                                   items: const [
//                                     DropdownMenuItem(
//                                       value: null,
//                                       child: Text(
//                                         'All',
//                                         style: TextStyle(
//                                           fontFamily: 'Poppins',
//                                           fontSize: 12,
//                                         ),
//                                       ),
//                                     ),
//                                     DropdownMenuItem(
//                                       value: EmpType.organization,
//                                       child: Text(
//                                         'Org Staff',
//                                         style: TextStyle(
//                                           fontFamily: 'Poppins',
//                                           fontSize: 12,
//                                         ),
//                                       ),
//                                     ),
//                                     DropdownMenuItem(
//                                       value: EmpType.nonOrganization,
//                                       child: Text(
//                                         'Non-Org',
//                                         style: TextStyle(
//                                           fontFamily: 'Poppins',
//                                           fontSize: 12,
//                                         ),
//                                       ),
//                                     ),
//                                   ],
//                                   onChanged: (v) =>
//                                       setState(() => _orgFilter = v),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           const SizedBox(width: 10),
//                           Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 const Text(
//                                   'Department',
//                                   style: TextStyle(
//                                     fontFamily: 'Poppins',
//                                     fontSize: 11,
//                                     fontWeight: FontWeight.w600,
//                                     color: AppColors.textSecond,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 5),
//                                 _filterDropdown<String>(
//                                   value: _deptFilter,
//                                   items: departments
//                                       .map(
//                                         (d) => DropdownMenuItem(
//                                           value: d,
//                                           child: Text(
//                                             d,
//                                             style: const TextStyle(
//                                               fontFamily: 'Poppins',
//                                               fontSize: 12,
//                                             ),
//                                             overflow: TextOverflow.ellipsis,
//                                           ),
//                                         ),
//                                       )
//                                       .toList(),
//                                   onChanged: (v) {
//                                     setState(
//                                       () => _deptFilter = v ?? 'All Department',
//                                     );
//                                     _loadEmployees();
//                                   },
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 16),

//                 // ── List ───────────────────────────────────────────
//                 _buildList(),
//                 const SizedBox(height: 40),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _summaryCard({
//     required IconData icon,
//     required String label,
//     required String value,
//     required Color color,
//   }) => Expanded(
//     child: Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(14),
//         boxShadow: [
//           BoxShadow(
//             color: color.withOpacity(0.08),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Container(
//             width: 32,
//             height: 32,
//             decoration: BoxDecoration(
//               color: color.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Icon(icon, color: color, size: 16),
//           ),
//           const SizedBox(width: 8),
//           Flexible(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   value,
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: 16,
//                     fontWeight: FontWeight.w800,
//                     color: color,
//                     height: 1,
//                   ),
//                 ),
//                 Text(
//                   label,
//                   style: const TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: 10,
//                     color: AppColors.textMuted,
//                     fontWeight: FontWeight.w500,
//                   ),
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     ),
//   );

//   Widget _filterDropdown<T>({
//     required T value,
//     required List<DropdownMenuItem<T>> items,
//     required ValueChanged<T?> onChanged,
//   }) => DropdownButtonFormField<T>(
//     value: value,
//     isExpanded: true,
//     dropdownColor: Colors.white,
//     style: const TextStyle(
//       fontFamily: 'Poppins',
//       fontSize: 12,
//       color: AppColors.textPrimary,
//     ),
//     decoration: InputDecoration(
//       isDense: true,
//       filled: true,
//       fillColor: AppColors.bgItem,
//       contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(8),
//         borderSide: BorderSide.none,
//       ),
//       enabledBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(8),
//         borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(8),
//         borderSide: BorderSide(color: AppColors.accentBlue.withOpacity(0.4)),
//       ),
//     ),
//     items: items,
//     onChanged: onChanged,
//   );

//   Widget _buildList() {
//     if (_isLoading) {
//       return const Center(
//         child: Padding(
//           padding: EdgeInsets.symmetric(vertical: 60),
//           child: CircularProgressIndicator(color: AppColors.accentBlue),
//         ),
//       );
//     }

//     final list = filteredEmployees;

//     if (list.isEmpty) {
//       return Container(
//         width: double.infinity,
//         padding: const EdgeInsets.symmetric(vertical: 60),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(14),
//         ),
//         child: Column(
//           children: [
//             ShaderMask(
//               shaderCallback: (b) => AppColors.gradient.createShader(b),
//               child: const Icon(
//                 Icons.group_off_outlined,
//                 size: 44,
//                 color: Colors.white,
//               ),
//             ),
//             const SizedBox(height: 12),
//             const Text(
//               'No employees found',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 14,
//                 fontWeight: FontWeight.w600,
//                 color: AppColors.textPrimary,
//               ),
//             ),
//             const SizedBox(height: 4),
//             const Text(
//               'Try adjusting your search or filters.',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 12,
//                 color: AppColors.textMuted,
//               ),
//             ),
//           ],
//         ),
//       );
//     }

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Padding(
//           padding: const EdgeInsets.only(bottom: 10),
//           child: Text(
//             '${list.length} employee${list.length == 1 ? '' : 's'}',
//             style: const TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: 11,
//               fontWeight: FontWeight.w600,
//               color: AppColors.textMuted,
//             ),
//           ),
//         ),
//         ...list.map((e) => _employeeCard(e)).toList(),
//       ],
//     );
//   }

//   Widget _employeeCard(Employee e) {
//     final isOrg = e.type == EmpType.organization;
//     final initials = e.name.isNotEmpty
//         ? e.name
//               .trim()
//               .split(' ')
//               .take(2)
//               .map((w) => w.isNotEmpty ? w[0].toUpperCase() : '')
//               .join()
//         : '?';

//     return Container(
//       margin: const EdgeInsets.only(bottom: 10),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: AppColors.borderColor.withOpacity(0.12)),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.03),
//             blurRadius: 6,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: IntrinsicHeight(
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             // Left accent bar
//             Container(
//               width: 4,
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   begin: Alignment.topCenter,
//                   end: Alignment.bottomCenter,
//                   colors: isOrg
//                       ? [AppColors.accentBlue, const Color(0xFFA8C0FF)]
//                       : [const Color(0xFF10B981), const Color(0xFF6EE7B7)],
//                 ),
//                 borderRadius: const BorderRadius.only(
//                   topLeft: Radius.circular(14),
//                   bottomLeft: Radius.circular(14),
//                 ),
//               ),
//             ),
//             Expanded(
//               child: Padding(
//                 padding: const EdgeInsets.all(12),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // Top row
//                     Row(
//                       children: [
//                         Container(
//                           width: 40,
//                           height: 40,
//                           decoration: BoxDecoration(
//                             gradient: isOrg
//                                 ? AppColors.gradient
//                                 : const LinearGradient(
//                                     colors: [
//                                       Color(0xFF10B981),
//                                       Color(0xFF6EE7B7),
//                                     ],
//                                     begin: Alignment.topLeft,
//                                     end: Alignment.bottomRight,
//                                   ),
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: Center(
//                             child: Text(
//                               initials,
//                               style: const TextStyle(
//                                 fontFamily: 'Poppins',
//                                 fontSize: 14,
//                                 fontWeight: FontWeight.w700,
//                                 color: Colors.white,
//                               ),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 10),
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 e.name.isNotEmpty ? e.name : 'Unknown',
//                                 style: const TextStyle(
//                                   fontFamily: 'Poppins',
//                                   fontSize: 13,
//                                   fontWeight: FontWeight.w700,
//                                   color: AppColors.textPrimary,
//                                 ),
//                                 maxLines: 1,
//                                 overflow: TextOverflow.ellipsis,
//                               ),
//                               const SizedBox(height: 2),
//                               Row(
//                                 children: [
//                                   const Icon(
//                                     Icons.business_outlined,
//                                     size: 10,
//                                     color: AppColors.textMuted,
//                                   ),
//                                   const SizedBox(width: 3),
//                                   Flexible(
//                                     child: Text(
//                                       e.department,
//                                       style: const TextStyle(
//                                         fontFamily: 'Poppins',
//                                         fontSize: 10,
//                                         color: AppColors.textMuted,
//                                       ),
//                                       maxLines: 1,
//                                       overflow: TextOverflow.ellipsis,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                         ),
//                         Container(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 8,
//                             vertical: 3,
//                           ),
//                           decoration: BoxDecoration(
//                             color: isOrg
//                                 ? AppColors.accentBlue.withOpacity(0.1)
//                                 : const Color(0xFF10B981).withOpacity(0.1),
//                             borderRadius: BorderRadius.circular(20),
//                           ),
//                           child: Text(
//                             isOrg ? 'Org' : 'Non-Org',
//                             style: TextStyle(
//                               fontFamily: 'Poppins',
//                               fontSize: 9,
//                               fontWeight: FontWeight.w700,
//                               color: isOrg
//                                   ? AppColors.accentBlue
//                                   : const Color(0xFF10B981),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 10),
//                     Container(
//                       height: 1,
//                       color: AppColors.borderColor.withOpacity(0.1),
//                     ),
//                     const SizedBox(height: 10),
//                     // Contact info
//                     Row(
//                       children: [
//                         Expanded(
//                           child: _contactChip(
//                             Icons.email_outlined,
//                             e.email.isNotEmpty ? e.email : '-',
//                           ),
//                         ),
//                         const SizedBox(width: 8),
//                         Expanded(
//                           child: _contactChip(
//                             Icons.phone_outlined,
//                             e.phone.isNotEmpty ? e.phone : '-',
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 10),
//                     // Actions
//                     Row(
//                       children: [
//                         Expanded(
//                           child: _actionBtn(
//                             label: 'View',
//                             icon: Icons.visibility_outlined,
//                             color: AppColors.accentBlue,
//                             bgColor: AppColors.accentBlue.withOpacity(0.08),
//                             onTap: () async {
//                               final result = await Navigator.push(
//                                 context,
//                                 MaterialPageRoute(
//                                   builder: (_) => CreateEmployeePage(
//                                     organizationId: widget.organizationId,
//                                     empId: e.id,
//                                   ),
//                                 ),
//                               );
//                               if (!mounted) return;
//                               if (result == true) _loadEmployees();
//                             },
//                           ),
//                         ),
//                         const SizedBox(width: 8),
//                         Expanded(
//                           child: _actionBtn(
//                             label: 'Delete',
//                             icon: Icons.delete_outline,
//                             color: const Color(0xFFEF4444),
//                             bgColor: const Color(0xFFEF4444).withOpacity(0.08),
//                             onTap: () => _confirmDelete(e),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _contactChip(IconData icon, String text) => Container(
//     padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
//     decoration: BoxDecoration(
//       color: AppColors.bgItem,
//       borderRadius: BorderRadius.circular(8),
//       border: Border.all(color: AppColors.borderColor.withOpacity(0.12)),
//     ),
//     child: Row(
//       children: [
//         Icon(icon, size: 11, color: AppColors.accentBlue),
//         const SizedBox(width: 5),
//         Flexible(
//           child: Text(
//             text,
//             style: const TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: 10,
//               color: AppColors.textSecond,
//               fontWeight: FontWeight.w500,
//             ),
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//           ),
//         ),
//       ],
//     ),
//   );

//   Widget _actionBtn({
//     required String label,
//     required IconData icon,
//     required Color color,
//     required Color bgColor,
//     required VoidCallback onTap,
//   }) => GestureDetector(
//     onTap: onTap,
//     child: Container(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       decoration: BoxDecoration(
//         color: bgColor,
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: color.withOpacity(0.2)),
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(icon, size: 13, color: color),
//           const SizedBox(width: 5),
//           Text(
//             label,
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: 12,
//               fontWeight: FontWeight.w600,
//               color: color,
//             ),
//           ),
//         ],
//       ),
//     ),
//   );

//   void _confirmDelete(Employee e) async {
//     final confirmed = await showDialog<bool>(
//       context: context,
//       builder: (_) => AlertDialog(
//         backgroundColor: AppColors.bgCard,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         titlePadding: EdgeInsets.zero,
//         title: Container(
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//           decoration: const BoxDecoration(
//             gradient: AppColors.gradient,
//             borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//           ),
//           child: Row(
//             children: [
//               Expanded(
//                 child: Text(
//                   'Delete "${e.name}"?',
//                   style: const TextStyle(
//                     fontFamily: 'Poppins',
//                     fontWeight: FontWeight.w600,
//                     fontSize: 14,
//                     color: Colors.white,
//                   ),
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ),
//               GestureDetector(
//                 onTap: () => Navigator.pop(context, false),
//                 child: const Icon(Icons.close, color: Colors.white, size: 18),
//               ),
//             ],
//           ),
//         ),
//         content: Text(
//           'Are you sure you want to delete ${e.name}? This action cannot be undone.',
//           style: const TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: 13,
//             color: AppColors.textSecond,
//             height: 1.5,
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context, false),
//             child: const Text(
//               'Cancel',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 color: AppColors.textSecond,
//               ),
//             ),
//           ),
//           GestureDetector(
//             onTap: () => Navigator.pop(context, true),
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               decoration: BoxDecoration(
//                 color: const Color(0xFFEF4444),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: const Text(
//                 'Delete',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   color: Colors.white,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );

//     if (confirmed == true) {
//       try {
//         final response = await EmployeeService.deleteEmployee(e.id);
//         if (!mounted) return;
//         if (response.success) {
//           ToastHelper.showSuccess('Employee deleted successfully');
//           _loadEmployees();
//         } else {
//           ToastHelper.showError(response.message);
//         }
//       } catch (ex) {
//         if (mounted) ToastHelper.showError('Failed to delete employee: $ex');
//       }
//     }
//   }
// }
import 'package:flutter/material.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/services/staff/employee_service.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'create_employee_widget.dart';

enum EmpType { organization, nonOrganization }

class Employee {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String department;
  final EmpType type;

  Employee({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.department,
    required this.type,
  });
}

class HumanResourcesPage extends StatefulWidget {
  final String organizationId;
  const HumanResourcesPage({Key? key, required this.organizationId})
    : super(key: key);

  @override
  State<HumanResourcesPage> createState() => _HumanResourcesPageState();
}

class _HumanResourcesPageState extends State<HumanResourcesPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  EmpType? _orgFilter;
  String _deptFilter = 'All Department';
  bool _isLoading = false;

  final List<String> departments = const [
    'All Department',
    'Accounting',
    'Logistics',
    'Factory Production',
    'HR & Administration',
    'Legal',
    'Procurement',
  ];

  List<Employee> allEmployees = [];

  @override
  void initState() {
    super.initState();
    _loadEmployees();
    _searchCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadEmployees() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final response = await EmployeeService.getAllEmployees(
        organizationId: widget.organizationId,
        department: _deptFilter,
      );
      if (!mounted) return;
      if (response.success && response.data != null) {
        final employeesData = response.data['data'] as List;
        setState(() {
          allEmployees = employeesData
              .map(
                (emp) => Employee(
                  id: emp['_id'],
                  name: emp['personalInfo']['empName'] ?? '',
                  email: emp['personalInfo']['email'] ?? '',
                  phone: emp['personalInfo']['phoneNo'] ?? '',
                  department:
                      emp['employment']['department'] ??
                      (emp['employeeModel'] == 'WorkerModel'
                          ? emp['employeeModel'].toString().split('M')[0]
                          : 'N/A'),
                  type: emp['empRole'] == 'organization_staff'
                      ? EmpType.organization
                      : EmpType.nonOrganization,
                ),
              )
              .toList();
        });
      } else {
        ToastHelper.showError(response.message ?? 'Failed to load employees');
      }
    } catch (e) {
      if (mounted) ToastHelper.showError('Failed to load employees: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<Employee> get filteredEmployees {
    final q = _searchCtrl.text.trim().toLowerCase();
    return allEmployees.where((e) {
      final matchQuery =
          q.isEmpty ||
          e.name.toLowerCase().contains(q) ||
          e.email.toLowerCase().contains(q) ||
          e.phone.toLowerCase().contains(q);
      final matchType = _orgFilter == null || e.type == _orgFilter;
      final matchDept =
          _deptFilter == 'All Department' ||
          e.department == _deptFilter ||
          (e.department == 'HR & Administration' &&
              _deptFilter == 'HR & Administration') ||
          (e.department == 'HR & Administration' &&
              _deptFilter == 'HR & Adminstration');
      return matchQuery && matchType && matchDept;
    }).toList();
  }

  int get _orgCount =>
      allEmployees.where((e) => e.type == EmpType.organization).length;
  int get _nonOrgCount =>
      allEmployees.where((e) => e.type == EmpType.nonOrganization).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: AppBar(
        backgroundColor: AppColors.bgItem,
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
              'Human Resources',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            ShaderMask(
              shaderCallback: (b) => AppColors.gradient.createShader(b),
              child: const Text(
                'Manage your team',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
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
              onTap: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CreateEmployeePage(
                      organizationId: widget.organizationId,
                    ),
                  ),
                );
                if (!mounted) return;
                if (result == true) _loadEmployees();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: const BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.person_add_outlined,
                      color: Colors.white,
                      size: 14,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'Add Employee',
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
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.accentBlue,
          onRefresh: _loadEmployees,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Summary cards ──────────────────────────────────
                Row(
                  children: [
                    _summaryCard(
                      icon: Icons.groups_outlined,
                      label: 'Total',
                      value: '${allEmployees.length}',
                      color: AppColors.accentBlue,
                      useGradient: false,
                    ),
                    const SizedBox(width: 10),
                    _summaryCard(
                      icon: Icons.business_center_outlined,
                      label: 'Org Staff',
                      value: '$_orgCount',
                      color: AppColors.accentBlue,
                      useGradient: true,
                    ),
                    const SizedBox(width: 10),
                    _summaryCard(
                      icon: Icons.person_outline,
                      label: 'Non-Org',
                      value: '$_nonOrgCount',
                      color: AppColors.accentBlue,
                      useGradient: false,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // ── Search ─────────────────────────────────────────
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 2,
                  ),
                  child: Row(
                    children: [
                      ShaderMask(
                        shaderCallback: (b) =>
                            AppColors.gradient.createShader(b),
                        child: const Icon(
                          Icons.search,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _searchCtrl,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            color: AppColors.textPrimary,
                          ),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: 'Search by name, email or phone...',
                            hintStyle: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              color: AppColors.textMuted.withOpacity(0.7),
                            ),
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),
                      if (_searchCtrl.text.isNotEmpty)
                        GestureDetector(
                          onTap: () => _searchCtrl.clear(),
                          child: const Icon(
                            Icons.close,
                            size: 16,
                            color: AppColors.textMuted,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // ── Filters ────────────────────────────────────────
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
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
                              Icons.filter_alt_outlined,
                              color: Colors.white,
                              size: 15,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Filters',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const Spacer(),
                          if (_orgFilter != null ||
                              _deptFilter != 'All Department')
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.accentBlue.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${(_orgFilter != null ? 1 : 0) + (_deptFilter != 'All Department' ? 1 : 0)} active',
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.accentBlue,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Staff Type',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textSecond,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                _filterDropdown<EmpType?>(
                                  value: _orgFilter,
                                  items: const [
                                    DropdownMenuItem(
                                      value: null,
                                      child: Text(
                                        'All',
                                        style: TextStyle(
                                          fontFamily: 'Poppins',
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                    DropdownMenuItem(
                                      value: EmpType.organization,
                                      child: Text(
                                        'Org Staff',
                                        style: TextStyle(
                                          fontFamily: 'Poppins',
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                    DropdownMenuItem(
                                      value: EmpType.nonOrganization,
                                      child: Text(
                                        'Non-Org',
                                        style: TextStyle(
                                          fontFamily: 'Poppins',
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                  onChanged: (v) =>
                                      setState(() => _orgFilter = v),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Department',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textSecond,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                _filterDropdown<String>(
                                  value: _deptFilter,
                                  items: departments
                                      .map(
                                        (d) => DropdownMenuItem(
                                          value: d,
                                          child: Text(
                                            d,
                                            style: const TextStyle(
                                              fontFamily: 'Poppins',
                                              fontSize: 12,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) {
                                    setState(
                                      () => _deptFilter = v ?? 'All Department',
                                    );
                                    _loadEmployees();
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // ── List ───────────────────────────────────────────
                _buildList(),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _summaryCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    bool useGradient = false,
  }) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              gradient: useGradient ? AppColors.gradient : null,
              color: useGradient ? null : color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: useGradient ? Colors.white : color,
              size: 16,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: color,
                    height: 1,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 10,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _filterDropdown<T>({
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) => DropdownButtonFormField<T>(
    value: value,
    isExpanded: true,
    dropdownColor: Colors.white,
    style: const TextStyle(
      fontFamily: 'Poppins',
      fontSize: 12,
      color: AppColors.textPrimary,
    ),
    decoration: InputDecoration(
      isDense: true,
      filled: true,
      fillColor: AppColors.bgItem,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppColors.accentBlue.withOpacity(0.4)),
      ),
    ),
    items: items,
    onChanged: onChanged,
  );

  Widget _buildList() {
    if (_isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 60),
          child: CircularProgressIndicator(color: AppColors.accentBlue),
        ),
      );
    }

    final list = filteredEmployees;

    if (list.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 60),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            ShaderMask(
              shaderCallback: (b) => AppColors.gradient.createShader(b),
              child: const Icon(
                Icons.group_off_outlined,
                size: 44,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'No employees found',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Try adjusting your search or filters.',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            '${list.length} employee${list.length == 1 ? '' : 's'}',
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
            ),
          ),
        ),
        ...list.map((e) => _employeeCard(e)).toList(),
      ],
    );
  }

  Widget _employeeCard(Employee e) {
    final isOrg = e.type == EmpType.organization;
    final initials = e.name.isNotEmpty
        ? e.name
              .trim()
              .split(' ')
              .take(2)
              .map((w) => w.isNotEmpty ? w[0].toUpperCase() : '')
              .join()
        : '?';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Left accent bar — gradient for all cards
            Container(
              width: 4,
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(14),
                  bottomLeft: Radius.circular(14),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top row
                    Row(
                      children: [
                        // Avatar — gradient for all, Org slightly more opaque badge
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            gradient: AppColors.gradient,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              initials,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                e.name.isNotEmpty ? e.name : 'Unknown',
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.business_outlined,
                                    size: 10,
                                    color: AppColors.textMuted,
                                  ),
                                  const SizedBox(width: 3),
                                  Flexible(
                                    child: Text(
                                      e.department,
                                      style: const TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 10,
                                        color: AppColors.textMuted,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        // Type badge — same blue, Org slightly bolder tint
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accentBlue.withOpacity(
                              isOrg ? 0.12 : 0.06,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            isOrg ? 'Org' : 'Non-Org',
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: AppColors.accentBlue,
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
                    // Contact info
                    Row(
                      children: [
                        Expanded(
                          child: _contactChip(
                            Icons.email_outlined,
                            e.email.isNotEmpty ? e.email : '-',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _contactChip(
                            Icons.phone_outlined,
                            e.phone.isNotEmpty ? e.phone : '-',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Actions
                    Row(
                      children: [
                        Expanded(
                          child: _actionBtn(
                            label: 'View',
                            icon: Icons.visibility_outlined,
                            color: AppColors.accentBlue,
                            bgColor: AppColors.accentBlue.withOpacity(0.08),
                            onTap: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => CreateEmployeePage(
                                    organizationId: widget.organizationId,
                                    empId: e.id,
                                  ),
                                ),
                              );
                              if (!mounted) return;
                              if (result == true) _loadEmployees();
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _actionBtn(
                            label: 'Delete',
                            icon: Icons.delete_outline,
                            color: const Color(0xFFEF4444),
                            bgColor: const Color(0xFFEF4444).withOpacity(0.08),
                            onTap: () => _confirmDelete(e),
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
    );
  }

  Widget _contactChip(IconData icon, String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    decoration: BoxDecoration(
      color: AppColors.bgItem,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: AppColors.borderColor.withOpacity(0.12)),
    ),
    child: Row(
      children: [
        Icon(icon, size: 11, color: AppColors.accentBlue),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 10,
              color: AppColors.textSecond,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    ),
  );

  Widget _actionBtn({
    required String label,
    required IconData icon,
    required Color color,
    required Color bgColor,
    required VoidCallback onTap,
  }) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    ),
  );

  void _confirmDelete(Employee e) async {
    final confirmed = await showDialog<bool>(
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
                  'Delete "${e.name}"?',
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
        content: Text(
          'Are you sure you want to delete ${e.name}? This action cannot be undone.',
          style: const TextStyle(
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

    if (confirmed == true) {
      try {
        final response = await EmployeeService.deleteEmployee(e.id);
        if (!mounted) return;
        if (response.success) {
          ToastHelper.showSuccess('Employee deleted successfully');
          _loadEmployees();
        } else {
          ToastHelper.showError(response.message);
        }
      } catch (ex) {
        if (mounted) ToastHelper.showError('Failed to delete employee: $ex');
      }
    }
  }
}
