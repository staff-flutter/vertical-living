import 'package:flutter/material.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/services/staff/employee_service.dart';
import 'package:vertical_living/utils/toast_helper.dart';

import 'create_employee_widget.dart';

// Minimal responsive helper used for spacing/font sizing

// Data model
enum EmpType { organization, nonOrganization }

class Employee {
  final String name;
  final String email;
  final String phone;
  final String department;
  final EmpType type;

  final String id;
  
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
  const HumanResourcesPage({Key? key, required this.organizationId}) : super(key: key);

  @override
  State<HumanResourcesPage> createState() => _HumanResourcesPageState();
}

class _HumanResourcesPageState extends State<HumanResourcesPage> {
  // UI state
  final TextEditingController _searchCtrl = TextEditingController();
  EmpType? _orgFilter; // null = all
  String _deptFilter = 'All Department';
  bool _isLoading = false;

  // Department list exactly as shown
  final List<String> departments = const [
    'All Department',
    'Accounting',
    'Logistics',
    'Factory Production',
    'HR & Administration',
    'Legal',
    'Procurement',
  ];

  // Employees from API
  List<Employee> allEmployees = [];

  @override
  void initState() {
    super.initState();
    _loadEmployees();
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
              .map((emp) => Employee(
            id: emp['_id'],
            name: emp['personalInfo']['empName'] ?? '',
            email: emp['personalInfo']['email'] ?? '',
            phone: emp['personalInfo']['phoneNo'] ?? '',
            department: emp['employment']['department'] ?? 
                       (emp['employeeModel'] == 'WorkerModel' 
                        ? emp['employeeModel'].toString().split('M')[0] 
                        : 'N/A'),
            type: emp['empRole'] == 'organization_staff'
                ? EmpType.organization
                : EmpType.nonOrganization,
          ))
              .toList();
        });
        
      } else {
        
        ToastHelper.showError(response.message ?? 'Failed to load employees');
      }
    } catch (e) {
      
      if (mounted) {
        ToastHelper.showError('Failed to load employees: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  List<Employee> get filteredEmployees {
    final q = _searchCtrl.text.trim().toLowerCase();

    final filtered = allEmployees.where((e) {
      final matchQuery = q.isEmpty ||
          e.name.toLowerCase().contains(q) ||
          e.email.toLowerCase().contains(q) ||
          e.phone.toLowerCase().contains(q);
      final matchType = _orgFilter == null || e.type == _orgFilter;
      final matchDept = _deptFilter == 'All Department' || 
                        e.department == _deptFilter ||
                        (e.department == 'HR & Administration' && _deptFilter == 'HR & Administration') ||
                        (e.department == 'HR & Administration' && _deptFilter == 'HR & Adminstration');

      return matchQuery && matchType && matchDept;
    }).toList();

    return filtered;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    const primary = Color(0xFF2563EB);
    const danger = Color(0xFFEF4444);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Row(
          children: [
            const Icon(Icons.groups, color: primary),
            const SizedBox(width: 8),
            Text('Human Resources', style: TextStyle(color: const Color(0xFF111827), fontWeight: FontWeight.w800, fontSize: r.sp(18))),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(r.gap(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Subtitle
            Text(
              "Manage your organization's employees and their information",
              style: TextStyle(color: const Color(0xFF6B7280), fontSize: r.sp(12)),
            ),
            SizedBox(height: r.gap(12)),

            // Search + Create button
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: 'Search with Name or Email or Phno',
                      isDense: true,
                      contentPadding: EdgeInsets.all(r.gap(12)),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: primary, width: 1.5)),
                    ),
                  ),
                ),
                SizedBox(width: r.gap(10)),
                ElevatedButton(
                  onPressed: () async {

                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CreateEmployeePage(
                          organizationId: widget.organizationId,
                        ),
                      ),
                    );

                    if (!mounted) return;
                    
                    if (result == true) {
                      
                      _loadEmployees();
                    }

                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: EdgeInsets.symmetric(horizontal: r.gap(14), vertical: r.gap(12)),
                  ),
                  child: const Text('Create New Employee',style: TextStyle(color:Colors.white),),
                ),
              ],
            ),

            SizedBox(height: r.gap(16)),

            // Filters Card
            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE5E7EB))),
              padding: EdgeInsets.all(r.gap(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [const Icon(Icons.filter_alt, color: primary), SizedBox(width: r.gap(6)), Text('Filters', style: TextStyle(fontWeight: FontWeight.w700, fontSize: r.sp(14)))]),
                  SizedBox(height: r.gap(12)),

                  // Organization Type
                  Text('Organization Type', style: TextStyle(color: const Color(0xFF6B7280), fontSize: r.sp(12))),
                  SizedBox(height: r.gap(6)),
                  DropdownButtonFormField<EmpType?>(
                    value: _orgFilter,
                    items: const [
                      DropdownMenuItem(value: null, child: Text('All')),
                      DropdownMenuItem(value: EmpType.organization, child: Text('Organization staff')),
                      DropdownMenuItem(value: EmpType.nonOrganization, child: Text('Non-organization staff')),
                    ],
                    onChanged: (v) => setState(() => _orgFilter = v),
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(horizontal: r.gap(12), vertical: r.gap(12)),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),

                  SizedBox(height: r.gap(12)),

                  // Department
                  Text('Department', style: TextStyle(color: const Color(0xFF6B7280), fontSize: r.sp(12))),
                  SizedBox(height: r.gap(6)),
                  DropdownButtonFormField<String>(
                    value: _deptFilter,
                    items: departments.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                    onChanged: (v) {
                      setState(() => _deptFilter = v ?? 'All Department');
                      _loadEmployees(); // Reload employees when department filter changes
                    },
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(horizontal: r.gap(12), vertical: r.gap(12)),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: r.gap(16)),

            // Employee Table (scrollable both directions)
            Container(
              height: 500,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE5E7EB))),
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filteredEmployees.isEmpty
                      ? const Center(child: Text('No employees found'))
                      : SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: SingleChildScrollView(
                            child: DataTable(
                              columnSpacing: 20,
                              headingRowColor: MaterialStateProperty.all(const Color(0xFFF9FAFB)),
                              columns: [
                                DataColumn(label: Text('EMPLOYEE', style: TextStyle(fontSize: r.sp(12), fontWeight: FontWeight.w700, color: const Color(0xFF6B7280)))),
                                DataColumn(label: Text('EMAIL', style: TextStyle(fontSize: r.sp(12), fontWeight: FontWeight.w700, color: const Color(0xFF6B7280)))),
                                DataColumn(label: Text('PHONE', style: TextStyle(fontSize: r.sp(12), fontWeight: FontWeight.w700, color: const Color(0xFF6B7280)))),
                                DataColumn(label: Text('DEPARTMENT', style: TextStyle(fontSize: r.sp(12), fontWeight: FontWeight.w700, color: const Color(0xFF6B7280)))),
                                DataColumn(label: Text('TYPE', style: TextStyle(fontSize: r.sp(12), fontWeight: FontWeight.w700, color: const Color(0xFF6B7280)))),
                                DataColumn(label: Text('ACTIONS', style: TextStyle(fontSize: r.sp(12), fontWeight: FontWeight.w700, color: const Color(0xFF6B7280)))),
                              ],
                              rows: filteredEmployees.map((e) => DataRow(
                                cells: [
                                  DataCell(Text(e.name, style: TextStyle(fontWeight: FontWeight.w600, fontSize: r.sp(14)))),
                                  DataCell(Text(e.email, style: TextStyle(fontSize: r.sp(13)))),
                                  DataCell(Text(e.phone, style: TextStyle(fontSize: r.sp(13)))),
                                  DataCell(Text(e.department, style: TextStyle(fontSize: r.sp(13)))),
                                  DataCell(
                                    Container(
                                      padding: EdgeInsets.symmetric(horizontal: r.gap(10), vertical: r.gap(6)),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEFF6FF),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        e.type == EmpType.organization ? 'Organization Staff' : 'Non-Organization Staff',
                                        style: TextStyle(color: primary, fontWeight: FontWeight.w600, fontSize: r.sp(12)),
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        ElevatedButton.icon(
                                          onPressed: () => {Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                  builder: (context) => CreateEmployeePage(
                                    organizationId: widget.organizationId,
                                    empId: e.id,
                                  ),
                                  ),
                                  )},
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: const Color(0xFFEFF6FF),
                                            foregroundColor: primary,
                                            elevation: 0,
                                            padding: EdgeInsets.symmetric(horizontal: r.gap(8), vertical: r.gap(4)),
                                          ),
                                          icon: const Icon(Icons.visibility, size: 16),
                                          label: const Text('View'),
                                        ),
                                        SizedBox(width: r.gap(8)),
                                        ElevatedButton.icon(
                                          onPressed: () => _confirmDelete(e),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: danger,
                                            foregroundColor: Colors.white,
                                            elevation: 0,
                                            padding: EdgeInsets.symmetric(horizontal: r.gap(8), vertical: r.gap(4)),
                                          ),
                                          icon: const Icon(Icons.delete, size: 16),
                                          label: const Text('Delete'),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              )).toList(),
            ),
                          ),
              ), ),],
        ),
      ),
    );
  }

  Widget _headerCell(String text, {required int flex, required ResponsiveHelper r, bool alignEnd = false}) {
    return Expanded(
      flex: flex,
      child: Align(
        alignment: alignEnd ? Alignment.centerRight : Alignment.centerLeft,
        child: Text(text, style: TextStyle(fontSize: r.sp(12), color: const Color(0xFF6B7280), fontWeight: FontWeight.w700)),
      ),
    );
  }

  void _showEmployee(Employee e) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('Employee Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Name: ${e.name}'),
            Text('Email: ${e.email}'),
            Text('Phone: ${e.phone}'),
            Text('Department: ${e.department}'),
            Text('Type: ${e.type == EmpType.organization ? 'Organization staff' : 'Non-organization staff'}'),
          ],
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
      ),
    );
  }

  void _confirmDelete(Employee e) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('Delete Employee'),
        content: Text('Are you sure you want to delete ${e.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444)),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final response = await EmployeeService.deleteEmployee(e.id);
        if (response.success) {
          ToastHelper.showSuccess('Employee deleted successfully');
          _loadEmployees();
        } else {
          ToastHelper.showError(response.message);
        }
      } catch (ex) {
        ToastHelper.showError('Failed to delete employee: $ex');
      }
    }
  }
}
