import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vertical_living/widgets/oragnization_drawer.dart';

import 'package:vertical_living/bloc/organization/organization_bloc.dart';
import 'package:vertical_living/bloc/organization/organization_state.dart';
import 'package:vertical_living/bloc/organization/organization_event.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/widgets/edit_organization.dart';

class OrganizationDetailsPage extends StatefulWidget {
  final Organization organization;
  final UserRole userRole;

  const OrganizationDetailsPage({
    Key? key,
    required this.organization,
    required this.userRole,
  }) : super(key: key);

  @override
  State<OrganizationDetailsPage> createState() => _OrganizationDetailsPageState();
}

class _OrganizationDetailsPageState extends State<OrganizationDetailsPage> {
  List<Map<String, dynamic>> _staffs = [];
  List<Map<String, dynamic>> _ctos = [];
  List<Map<String, dynamic>> _workers = [];
  List<Map<String, dynamic>> _clients = [];

  List<String> get _staffNames {
    print('=== Getting Staff Names ===');
    final names = _staffs.map((staff) => 
      staff['name'] ?? staff['staffName'] ?? 'Unknown'
    ).cast<String>().toList();
    print('Staff names: $names');
    print('==========================');
    return names;
  }

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  void _loadAllData() {
    final bloc = context.read<OrganizationBloc>();
    bloc.add(RefreshStaffsOfOrganization(widget.organization.id));
    bloc.add(RefreshCTOsOfOrganization(widget.organization.id));
    bloc.add(RefreshWorkersOfOrganization(widget.organization.id));
    bloc.add(RefreshClientsOfOrganization(widget.organization.id));
  }



  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          Navigator.of(context).pushNamedAndRemoveUntil(
            '/dashboard',
            (route) => false,
          );
        }
      },
      child: Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),

      // ===================== APP BAR =====================
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: Builder(
          builder: (context) => Padding(
            padding: EdgeInsets.only(left: responsive.getSpacing(12)),
            child: IconButton(
              icon: Icon(
                Icons.menu,
                color: const Color(0xFF374151),
                size: responsive.getIconSize(24),
              ),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
        ),
        title: Row(
          children: [
            Container(
              width: responsive.getIconContainerSize(36),
              height: responsive.getIconContainerSize(36),
              decoration: BoxDecoration(
                color: const Color(0xFF2563EB),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(
                Icons.apartment,
                color: Colors.blue,
                size: responsive.getIconSize(20),
              ),
            ),
            SizedBox(width: responsive.getSpacing(12)),
            BlocBuilder<OrganizationBloc, OrganizationState>(
              builder: (context, state) {
                Organization currentOrg = widget.organization;
                if (state is OrganizationLoaded) {
                  final updatedOrg = state.organizations.firstWhere(
                    (org) => org.id == widget.organization.id,
                    orElse: () => widget.organization,
                  );
                  currentOrg = updatedOrg;
                }
                
                return Text(
                  currentOrg.name,
                  style: TextStyle(
                    fontSize: responsive.getFontSize(18),
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1F2937),
                  ),
                );
              },
            ),
          ],
        ),

        // ✅ FIXED: Single Edit Button
        actions: [
          Padding(
            padding: EdgeInsets.only(right: responsive.getSpacing(12)),
            child: GestureDetector(
            // ✅ NEW (with proper context)
            onTap: () async {
            try {
            final bloc = context.read<OrganizationBloc>();
            final result = await showDialog<bool>(
            context: context,
            barrierDismissible: false,
            builder: (dialogContext) => BlocProvider.value(
            value: bloc,
            child: EditOrganization(organization: widget.organization),
            ),
            );
            
            // No need to do anything, BlocBuilder will automatically rebuild
            } catch (e) {
            print('Error opening edit dialog: $e');
            ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
            );
            }
            },


              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0EDFF),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.edit,
                      color: const Color(0xFF2563EB),
                      size: responsive.getIconSize(16),
                    ),
                    SizedBox(width: responsive.getSpacing(4)),
                    Text(
                      'Edit',
                      style: TextStyle(
                        color: const Color(0xFF2563EB),
                        fontWeight: FontWeight.w600,
                        fontSize: responsive.getFontSize(13),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),

      // ===================== DRAWER =====================
      drawer: OrganizationrolesDrawer(
        currentRole: widget.userRole,
        onRoleSelected: (role) {},
        organization: widget.organization.copyWith(staff: _staffNames),
      ),

      // ===================== BODY =====================
      body: BlocListener<OrganizationBloc, OrganizationState>(
        listener: (context, state) {
          if (state is StaffLoaded) {
            setState(() {
              _staffs = state.staffs;
            });
          } else if (state is CTOLoaded) {
            setState(() {
              _ctos = state.ctos;
            });
          } else if (state is WorkersOfOrgLoaded) {
            setState(() {
              _workers = state.workers;
            });
          } else if (state is ClientsOfOrgLoaded) {
            setState(() {
              _clients = state.clients;
            });
          }
        },
        child: BlocBuilder<OrganizationBloc, OrganizationState>(
          builder: (context, state) {
            // Find current organization from state or use widget.organization as fallback
            Organization currentOrg = widget.organization;
            if (state is OrganizationLoaded) {
              final updatedOrg = state.organizations.firstWhere(
                (org) => org.id == widget.organization.id,
                orElse: () => widget.organization,
              );
              currentOrg = updatedOrg;
            }
          
          return SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => RefreshIndicator(
                onRefresh: () async {
                  _loadAllData();
                  await Future.delayed(const Duration(milliseconds: 500));
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.all(responsive.getSpacing(16)),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: IntrinsicHeight(
                      child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // ===================== PHONE ROW =====================
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                            BorderRadius.circular(responsive.getSpacing(12)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          padding: EdgeInsets.all(responsive.getSpacing(12)),
                          margin: EdgeInsets.only(bottom: responsive.getSpacing(12)),
                          child: Row(
                            children: [
                              Icon(Icons.phone, color: const Color(0xFF2563EB)),
                              SizedBox(width: responsive.getSpacing(8)),
                              Expanded(
                                child: Text(
                                  currentOrg.phoneNumber,
                                  style: TextStyle(
                                    fontSize: responsive.getFontSize(14),
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF1F2937),
                                  ),
                                ),
                              ),
                              Icon(Icons.edit,
                                  color: const Color(0xFF6B7280), size: 18),
                            ],
                          ),
                        ),

                        // ===================== LOCATION ROW =====================
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                            BorderRadius.circular(responsive.getSpacing(12)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          padding: EdgeInsets.all(responsive.getSpacing(12)),
                          margin: EdgeInsets.only(bottom: responsive.getSpacing(24)),
                          child: Row(
                            children: [
                              Icon(Icons.location_on, color: const Color(0xFF2563EB)),
                              SizedBox(width: responsive.getSpacing(8)),
                              Expanded(
                                child: Text(
                                  currentOrg.address,
                                  style: TextStyle(
                                    fontSize: responsive.getFontSize(14),
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF1F2937),
                                  ),
                                ),
                              ),
                              Icon(Icons.edit,
                                  color: const Color(0xFF6B7280), size: 18),
                            ],
                          ),
                        ),

                    // ===================== STAFF SECTION =====================
                    _buildEmployeeSection(
                      responsive,
                      title: 'Staffs',
                      icon: Icons.people_alt_rounded,
                      count: _staffs.length,
                      employees: _staffs,
                    ),
                    SizedBox(height: responsive.getSpacing(24)),

                    // ===================== CTO SECTION =====================
                    _buildEmployeeSection(
                      responsive,
                      title: 'CTOs',
                      icon: Icons.people_alt_rounded,
                      count: _ctos.length,
                      employees: _ctos,
                    ),
                    SizedBox(height: responsive.getSpacing(24)),

                    // ===================== WORKER SECTION =====================
                    _buildEmployeeSection(
                      responsive,
                      title: 'Workers',
                      icon: Icons.people_alt_rounded,
                      count: _workers.length,
                      employees: _workers,
                    ),
                    SizedBox(height: responsive.getSpacing(24)),

                    // ===================== CLIENT SECTION =====================
                    _buildEmployeeSection(
                      responsive,
                      title: 'Clients',
                      icon: Icons.people_alt_rounded,
                      count: _clients.length,
                      employees: _clients,
                    ),
                    const SizedBox(height: 40),
                  ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          },
        ),
      ),
      ),
    );
  }

  Widget _buildEmployeeSection(
      ResponsiveHelper responsive, {
        required String title,
        required IconData icon,
        required int count,
        required List<Map<String, dynamic>> employees,
      }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(responsive.getSpacing(12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, color: const Color(0xFF2563EB)),
                  SizedBox(width: 8),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: responsive.getFontSize(16),
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1F2937),
                    ),
                  ),
                ],
              ),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2FF),
                  borderRadius:
                  BorderRadius.circular(responsive.getSpacing(20)),
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: responsive.getSpacing(10),
                  vertical: responsive.getSpacing(4),
                ),
                child: Text(
                  '$count total',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(12),
                    color: const Color(0xFF2563EB),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: responsive.getSpacing(12)),

          // Search box
          TextField(
            decoration: InputDecoration(
              hintText: 'Search name or email',
              hintStyle: TextStyle(
                color: const Color(0xFF9CA3AF),
                fontSize: responsive.getFontSize(13),
              ),
              prefixIcon: Icon(
                Icons.search,
                size: responsive.getIconSize(20),
                color: const Color(0xFF9CA3AF),
              ),
              fillColor: const Color(0xFFF5F6F8),
              filled: true,
              contentPadding: EdgeInsets.symmetric(
                vertical: responsive.getSpacing(8),
              ),
              border: OutlineInputBorder(
                borderRadius:
                BorderRadius.circular(responsive.getSpacing(8)),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          SizedBox(height: responsive.getSpacing(12)),

          if (employees.isEmpty)
            Center(
              child: Padding(
                padding: EdgeInsets.all(responsive.getSpacing(12)),
                child: Column(
                  children: [
                    Icon(Icons.people_outline,
                        size: responsive.getIconSize(40),
                        color: const Color(0xFFD1D5DB)),
                    SizedBox(height: responsive.getSpacing(8)),
                    Text(
                      'No ${title.toLowerCase()} found.',
                      style: TextStyle(
                        fontSize: responsive.getFontSize(14),
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...employees.map((employee) => Container(
              margin: EdgeInsets.only(bottom: responsive.getSpacing(8)),
              padding: EdgeInsets.all(responsive.getSpacing(12)),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: const Color(0xFF2563EB),
                    child: Text(
                      (employee['name'] ?? employee['staffName'] ?? employee['CTOName'] ?? 'U')[0].toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                  SizedBox(width: responsive.getSpacing(12)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          employee['name'] ?? employee['staffName'] ?? employee['CTOName'] ?? 'Unknown',
                          style: TextStyle(
                            fontSize: responsive.getFontSize(14),
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF1F2937),
                          ),
                        ),
                        Text(
                          employee['email'] ?? 'No email',
                          style: TextStyle(
                            fontSize: responsive.getFontSize(12),
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )).toList(),
        ],
      ),
    );
  }
}
