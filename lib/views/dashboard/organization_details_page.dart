// // // import 'package:flutter/material.dart';
// // // import 'package:flutter_bloc/flutter_bloc.dart';
// // // import 'package:vertical_living/widgets/oragnization_drawer.dart';

// // // import 'package:vertical_living/bloc/organization/organization_bloc.dart';
// // // import 'package:vertical_living/bloc/organization/organization_state.dart';
// // // import 'package:vertical_living/bloc/organization/organization_event.dart';
// // // import 'package:vertical_living/models/organization.dart';
// // // import 'package:vertical_living/models/user_role.dart';
// // // import 'package:vertical_living/utils/responsive_helper.dart';
// // // import 'package:vertical_living/widgets/edit_organization.dart';

// // // class OrganizationDetailsPage extends StatefulWidget {
// // //   final Organization organization;
// // //   final UserRole userRole;

// // //   const OrganizationDetailsPage({
// // //     Key? key,
// // //     required this.organization,
// // //     required this.userRole,
// // //   }) : super(key: key);

// // //   @override
// // //   State<OrganizationDetailsPage> createState() => _OrganizationDetailsPageState();
// // // }

// // // class _OrganizationDetailsPageState extends State<OrganizationDetailsPage> {
// // //   List<Map<String, dynamic>> _staffs = [];
// // //   List<Map<String, dynamic>> _ctos = [];
// // //   List<Map<String, dynamic>> _workers = [];
// // //   List<Map<String, dynamic>> _clients = [];

// // //   DateTime? _lastBackPressed;

// // //   List<Map<String, dynamic>> _filteredStaffs = [];
// // //   List<Map<String, dynamic>> _filteredCtos = [];
// // //   List<Map<String, dynamic>> _filteredWorkers = [];
// // //   List<Map<String, dynamic>> _filteredClients = [];

// // //   final TextEditingController _staffSearchController = TextEditingController();
// // //   final TextEditingController _ctoSearchController = TextEditingController();
// // //   final TextEditingController _workerSearchController = TextEditingController();
// // //   final TextEditingController _clientSearchController = TextEditingController();

// // //   List<String> get _staffNames {

// // //     final names = _staffs.map((staff) =>
// // //       staff['name'] ?? staff['staffName'] ?? 'Unknown'
// // //     ).cast<String>().toList();

// // //     return names;
// // //   }

// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     print('📝 OrganizationDetailsPage - initState called');
// // //     print('🏢 Organization: ${widget.organization.name} (${widget.organization.id})');
// // //     _loadAllData();
// // //   }

// // //   void _loadAllData() {
// // //     final bloc = context.read<OrganizationBloc>();
// // //     bloc.add(RefreshStaffsOfOrganization(widget.organization.id));
// // //     bloc.add(RefreshCTOsOfOrganization(widget.organization.id));
// // //     bloc.add(RefreshWorkersOfOrganization(widget.organization.id));
// // //     bloc.add(RefreshClientsOfOrganization(widget.organization.id));
// // //   }

// // //   @override
// // //   void dispose() {
// // //     print('🗑️ OrganizationDetailsPage - dispose called');
// // //     _staffSearchController.dispose();
// // //     _ctoSearchController.dispose();
// // //     _workerSearchController.dispose();
// // //     _clientSearchController.dispose();
// // //     super.dispose();
// // //   }

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     final responsive = ResponsiveHelper(context);

// // //     return SafeArea(child:Scaffold(
// // //       backgroundColor: const Color(0xFFF5F7FA),

// // //       // ===================== APP BAR =====================
// // //       appBar: AppBar(
// // //         backgroundColor: Colors.white,
// // //         elevation: 1,
// // //         leading: IconButton(
// // //           icon: Icon(
// // //             Icons.arrow_back,
// // //             color: const Color(0xFF374151),
// // //             size: responsive.getIconSize(24),
// // //           ),
// // //           onPressed: () {
// // //             print('⬅️ OrganizationDetailsPage - Back button pressed');
// // //             Navigator.pop(context);
// // //           },
// // //         ),
// // //         title: Row(
// // //           children: [
// // //             Container(
// // //               width: responsive.getIconContainerSize(36),
// // //               height: responsive.getIconContainerSize(36),
// // //               decoration: BoxDecoration(
// // //                 color: const Color(0xFF2563EB),
// // //                 borderRadius: BorderRadius.circular(6),
// // //               ),
// // //               child: Icon(
// // //                 Icons.apartment,
// // //                 color: Colors.blue,
// // //                 size: responsive.getIconSize(20),
// // //               ),
// // //             ),
// // //             SizedBox(width: responsive.getSpacing(12)),
// // //             BlocBuilder<OrganizationBloc, OrganizationState>(
// // //               builder: (context, state) {
// // //                 Organization currentOrg = widget.organization;
// // //                 if (state is OrganizationLoaded) {
// // //                   final updatedOrg = state.organizations.firstWhere(
// // //                     (org) => org.id == widget.organization.id,
// // //                     orElse: () => widget.organization,
// // //                   );
// // //                   currentOrg = updatedOrg;
// // //                 }

// // //                 return Text(
// // //                   currentOrg.name,
// // //                   style: TextStyle(
// // //                     fontSize: responsive.getFontSize(18),
// // //                     fontWeight: FontWeight.w700,
// // //                     color: const Color(0xFF1F2937),
// // //                   ),
// // //                 );
// // //               },
// // //             ),
// // //           ],
// // //         ),

// // //         // ✅ FIXED: Single Edit Button
// // //         actions: [
// // //           Builder(
// // //             builder: (context) => IconButton(
// // //               icon: Icon(
// // //                 Icons.menu,
// // //                 color: const Color(0xFF374151),
// // //                 size: responsive.getIconSize(24),
// // //               ),
// // //               onPressed: () => Scaffold.of(context).openDrawer(),
// // //             ),
// // //           ),
// // //           Padding(
// // //             padding: EdgeInsets.only(right: responsive.getSpacing(12)),
// // //             child: GestureDetector(
// // //             // ✅ NEW (with proper context)
// // //             onTap: () async {
// // //             try {
// // //             final bloc = context.read<OrganizationBloc>();
// // //             final result = await showDialog<bool>(
// // //             context: context,
// // //             barrierDismissible: false,
// // //             builder: (dialogContext) => BlocProvider.value(
// // //             value: bloc,
// // //             child: EditOrganization(organization: widget.organization),
// // //             ),
// // //             );

// // //             // No need to do anything, BlocBuilder will automatically rebuild
// // //             } catch (e) {

// // //             ScaffoldMessenger.of(context).showSnackBar(
// // //             SnackBar(content: Text('Error: $e')),
// // //             );
// // //             }
// // //             },

// // //               child: Container(
// // //                 padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
// // //                 decoration: BoxDecoration(
// // //                   color: const Color(0xFFE0EDFF),
// // //                   borderRadius: BorderRadius.circular(50),
// // //                 ),
// // //                 child: Row(
// // //                   mainAxisSize: MainAxisSize.min,
// // //                   children: [
// // //                     Icon(
// // //                       Icons.edit,
// // //                       color: const Color(0xFF2563EB),
// // //                       size: responsive.getIconSize(16),
// // //                     ),
// // //                     SizedBox(width: responsive.getSpacing(4)),
// // //                     Text(
// // //                       'Edit',
// // //                       style: TextStyle(
// // //                         color: const Color(0xFF2563EB),
// // //                         fontWeight: FontWeight.w600,
// // //                         fontSize: responsive.getFontSize(13),
// // //                       ),
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ),
// // //             ),
// // //           ),
// // //         ],
// // //       ),

// // //       // ===================== DRAWER =====================
// // //       drawer: OrganizationrolesDrawer(
// // //         currentRole: widget.userRole,
// // //         onRoleSelected: (role) {},
// // //         organization: widget.organization.copyWith(staff: _staffNames),
// // //       ),

// // //       // ===================== BODY =====================
// // //       body: SafeArea(
// // //         child: BlocListener<OrganizationBloc, OrganizationState>(
// // //           listener: (context, state) {
// // //             if (state is StaffLoaded) {
// // //               setState(() {
// // //                 _staffs = state.staffs;
// // //                 _filteredStaffs = state.staffs;
// // //               });
// // //             } else if (state is CTOLoaded) {
// // //               setState(() {
// // //                 _ctos = state.ctos;
// // //                 _filteredCtos = state.ctos;
// // //               });
// // //             } else if (state is WorkersOfOrgLoaded) {
// // //               setState(() {
// // //                 _workers = state.workers;
// // //                 _filteredWorkers = state.workers;
// // //               });
// // //             } else if (state is ClientsOfOrgLoaded) {
// // //               setState(() {
// // //                 _clients = state.clients;
// // //                 _filteredClients = state.clients;
// // //               });
// // //             }
// // //           },
// // //           child: BlocBuilder<OrganizationBloc, OrganizationState>(
// // //             builder: (context, state) {
// // //               // Find current organization from state or use widget.organization as fallback
// // //               Organization currentOrg = widget.organization;
// // //               if (state is OrganizationLoaded) {
// // //                 final updatedOrg = state.organizations.firstWhere(
// // //                   (org) => org.id == widget.organization.id,
// // //                   orElse: () => widget.organization,
// // //                 );
// // //                 currentOrg = updatedOrg;
// // //               }

// // //             return LayoutBuilder(
// // //               builder: (context, constraints) => RefreshIndicator(
// // //                 onRefresh: () async {
// // //                   _loadAllData();
// // //                   await Future.delayed(const Duration(milliseconds: 500));
// // //                 },
// // //                 child: SingleChildScrollView(
// // //                   physics: const AlwaysScrollableScrollPhysics(),
// // //                   padding: EdgeInsets.all(responsive.getSpacing(16)),
// // //                   child: ConstrainedBox(
// // //                     constraints: BoxConstraints(minHeight: constraints.maxHeight),
// // //                     child: IntrinsicHeight(
// // //                       child: Column(
// // //                       crossAxisAlignment: CrossAxisAlignment.start,
// // //                       mainAxisSize: MainAxisSize.min,
// // //                       children: [
// // //                         // ===================== PHONE ROW =====================
// // //                         Container(
// // //                           decoration: BoxDecoration(
// // //                             color: Colors.white,
// // //                             borderRadius:
// // //                             BorderRadius.circular(responsive.getSpacing(12)),
// // //                             boxShadow: [
// // //                               BoxShadow(
// // //                                 color: Colors.black.withOpacity(0.05),
// // //                                 blurRadius: 6,
// // //                                 offset: const Offset(0, 2),
// // //                               ),
// // //                             ],
// // //                           ),
// // //                           padding: EdgeInsets.all(responsive.getSpacing(12)),
// // //                           margin: EdgeInsets.only(bottom: responsive.getSpacing(12)),
// // //                           child: Row(
// // //                             children: [
// // //                               Icon(Icons.phone, color: const Color(0xFF2563EB)),
// // //                               SizedBox(width: responsive.getSpacing(8)),
// // //                               Expanded(
// // //                                 child: Text(
// // //                                   currentOrg.phoneNumber,
// // //                                   style: TextStyle(
// // //                                     fontSize: responsive.getFontSize(14),
// // //                                     fontWeight: FontWeight.w600,
// // //                                     color: const Color(0xFF1F2937),
// // //                                   ),
// // //                                 ),
// // //                               ),
// // //                               Icon(Icons.edit,
// // //                                   color: const Color(0xFF6B7280), size: 18),
// // //                             ],
// // //                           ),
// // //                         ),

// // //                         // ===================== LOCATION ROW =====================
// // //                         Container(
// // //                           decoration: BoxDecoration(
// // //                             color: Colors.white,
// // //                             borderRadius:
// // //                             BorderRadius.circular(responsive.getSpacing(12)),
// // //                             boxShadow: [
// // //                               BoxShadow(
// // //                                 color: Colors.black.withOpacity(0.05),
// // //                                 blurRadius: 6,
// // //                                 offset: const Offset(0, 2),
// // //                               ),
// // //                             ],
// // //                           ),
// // //                           padding: EdgeInsets.all(responsive.getSpacing(12)),
// // //                           margin: EdgeInsets.only(bottom: responsive.getSpacing(24)),
// // //                           child: Row(
// // //                             children: [
// // //                               Icon(Icons.location_on, color: const Color(0xFF2563EB)),
// // //                               SizedBox(width: responsive.getSpacing(8)),
// // //                               Expanded(
// // //                                 child: Text(
// // //                                   currentOrg.address,
// // //                                   style: TextStyle(
// // //                                     fontSize: responsive.getFontSize(14),
// // //                                     fontWeight: FontWeight.w600,
// // //                                     color: const Color(0xFF1F2937),
// // //                                   ),
// // //                                 ),
// // //                               ),
// // //                               Icon(Icons.edit,
// // //                                   color: const Color(0xFF6B7280), size: 18),
// // //                             ],
// // //                           ),
// // //                         ),

// // //                     // ===================== STAFF SECTION =====================
// // //                     _buildEmployeeSection(
// // //                       responsive,
// // //                       title: 'Staffs',
// // //                       icon: Icons.people_alt_rounded,
// // //                       count: _staffs.length,
// // //                       employees: _filteredStaffs,
// // //                       searchController: _staffSearchController,
// // //                       onSearch: _filterStaffs,
// // //                     ),
// // //                     SizedBox(height: responsive.getSpacing(24)),

// // //                     // ===================== CTO SECTION =====================
// // //                     _buildEmployeeSection(
// // //                       responsive,
// // //                       title: 'CTOs',
// // //                       icon: Icons.people_alt_rounded,
// // //                       count: _ctos.length,
// // //                       employees: _filteredCtos,
// // //                       searchController: _ctoSearchController,
// // //                       onSearch: _filterCtos,
// // //                     ),
// // //                     SizedBox(height: responsive.getSpacing(24)),

// // //                     // ===================== WORKER SECTION =====================
// // //                     _buildEmployeeSection(
// // //                       responsive,
// // //                       title: 'Workers',
// // //                       icon: Icons.people_alt_rounded,
// // //                       count: _workers.length,
// // //                       employees: _filteredWorkers,
// // //                       searchController: _workerSearchController,
// // //                       onSearch: _filterWorkers,
// // //                     ),
// // //                     SizedBox(height: responsive.getSpacing(24)),

// // //                     // ===================== CLIENT SECTION =====================
// // //                     _buildEmployeeSection(
// // //                       responsive,
// // //                       title: 'Clients',
// // //                       icon: Icons.people_alt_rounded,
// // //                       count: _clients.length,
// // //                       employees: _filteredClients,
// // //                       searchController: _clientSearchController,
// // //                       onSearch: _filterClients,
// // //                     ),
// // //                     const SizedBox(height: 40),
// // //                   ],
// // //                       ),
// // //                     ),
// // //                   ),
// // //                 ),
// // //               ),
// // //             );
// // //             },
// // //           ),
// // //         ),
// // //       ),
// // //       ),
// // //     );
// // //   }

// // //   void _filterStaffs(String query) {
// // //     setState(() {
// // //       if (query.isEmpty) {
// // //         _filteredStaffs = _staffs;
// // //       } else {
// // //         _filteredStaffs = _staffs.where((staff) {
// // //           final name = (staff['name'] ?? staff['staffName'] ?? '').toLowerCase();
// // //           final email = (staff['email'] ?? '').toLowerCase();
// // //           return name.contains(query.toLowerCase()) || email.contains(query.toLowerCase());
// // //         }).toList();
// // //       }
// // //     });
// // //   }

// // //   void _filterCtos(String query) {
// // //     setState(() {
// // //       if (query.isEmpty) {
// // //         _filteredCtos = _ctos;
// // //       } else {
// // //         _filteredCtos = _ctos.where((cto) {
// // //           final name = (cto['name'] ?? cto['CTOName'] ?? '').toLowerCase();
// // //           final email = (cto['email'] ?? '').toLowerCase();
// // //           return name.contains(query.toLowerCase()) || email.contains(query.toLowerCase());
// // //         }).toList();
// // //       }
// // //     });
// // //   }

// // //   void _filterWorkers(String query) {
// // //     setState(() {
// // //       if (query.isEmpty) {
// // //         _filteredWorkers = _workers;
// // //       } else {
// // //         _filteredWorkers = _workers.where((worker) {
// // //           final name = (worker['name'] ?? worker['workerName'] ?? '').toLowerCase();
// // //           final email = (worker['email'] ?? '').toLowerCase();
// // //           return name.contains(query.toLowerCase()) || email.contains(query.toLowerCase());
// // //         }).toList();
// // //       }
// // //     });
// // //   }

// // //   void _filterClients(String query) {
// // //     setState(() {
// // //       if (query.isEmpty) {
// // //         _filteredClients = _clients;
// // //       } else {
// // //         _filteredClients = _clients.where((client) {
// // //           final name = (client['name'] ?? client['clientName'] ?? '').toLowerCase();
// // //           final email = (client['email'] ?? '').toLowerCase();
// // //           return name.contains(query.toLowerCase()) || email.contains(query.toLowerCase());
// // //         }).toList();
// // //       }
// // //     });
// // //   }

// // //   Widget _buildEmployeeSection(
// // //       ResponsiveHelper responsive, {
// // //         required String title,
// // //         required IconData icon,
// // //         required int count,
// // //         required List<Map<String, dynamic>> employees,
// // //         required TextEditingController searchController,
// // //         required Function(String) onSearch,
// // //       }) {
// // //     return Container(
// // //       decoration: BoxDecoration(
// // //         color: Colors.white,
// // //         borderRadius: BorderRadius.circular(responsive.getSpacing(12)),
// // //         boxShadow: [
// // //           BoxShadow(
// // //             color: Colors.black.withOpacity(0.05),
// // //             blurRadius: 6,
// // //             offset: const Offset(0, 2),
// // //           ),
// // //         ],
// // //       ),
// // //       padding: EdgeInsets.all(responsive.getSpacing(16)),
// // //       child: Column(
// // //         crossAxisAlignment: CrossAxisAlignment.start,
// // //         children: [
// // //           // Title
// // //           Row(
// // //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
// // //             children: [
// // //               Row(
// // //                 children: [
// // //                   Icon(icon, color: const Color(0xFF2563EB)),
// // //                   SizedBox(width: 8),
// // //                   Text(
// // //                     title,
// // //                     style: TextStyle(
// // //                       fontSize: responsive.getFontSize(16),
// // //                       fontWeight: FontWeight.w700,
// // //                       color: const Color(0xFF1F2937),
// // //                     ),
// // //                   ),
// // //                 ],
// // //               ),
// // //               Container(
// // //                 decoration: BoxDecoration(
// // //                   color: const Color(0xFFEEF2FF),
// // //                   borderRadius:
// // //                   BorderRadius.circular(responsive.getSpacing(20)),
// // //                 ),
// // //                 padding: EdgeInsets.symmetric(
// // //                   horizontal: responsive.getSpacing(10),
// // //                   vertical: responsive.getSpacing(4),
// // //                 ),
// // //                 child: Text(
// // //                   '$count total',
// // //                   style: TextStyle(
// // //                     fontSize: responsive.getFontSize(12),
// // //                     color: const Color(0xFF2563EB),
// // //                     fontWeight: FontWeight.w600,
// // //                   ),
// // //                 ),
// // //               ),
// // //             ],
// // //           ),
// // //           SizedBox(height: responsive.getSpacing(12)),

// // //           // Search box
// // //           TextField(
// // //             controller: searchController,
// // //             onChanged: onSearch,
// // //             decoration: InputDecoration(
// // //               hintText: 'Search name or email',
// // //               hintStyle: TextStyle(
// // //                 color: const Color(0xFF9CA3AF),
// // //                 fontSize: responsive.getFontSize(13),
// // //               ),
// // //               prefixIcon: Icon(
// // //                 Icons.search,
// // //                 size: responsive.getIconSize(20),
// // //                 color: const Color(0xFF9CA3AF),
// // //               ),
// // //               suffixIcon: searchController.text.isNotEmpty
// // //                   ? IconButton(
// // //                       icon: Icon(Icons.clear, size: responsive.getIconSize(20)),
// // //                       onPressed: () {
// // //                         searchController.clear();
// // //                         onSearch('');
// // //                       },
// // //                     )
// // //                   : null,
// // //               fillColor: const Color(0xFFF5F6F8),
// // //               filled: true,
// // //               contentPadding: EdgeInsets.symmetric(
// // //                 vertical: responsive.getSpacing(8),
// // //               ),
// // //               border: OutlineInputBorder(
// // //                 borderRadius:
// // //                 BorderRadius.circular(responsive.getSpacing(8)),
// // //                 borderSide: BorderSide.none,
// // //               ),
// // //             ),
// // //           ),
// // //           SizedBox(height: responsive.getSpacing(12)),

// // //           if (employees.isEmpty)
// // //             Center(
// // //               child: Padding(
// // //                 padding: EdgeInsets.all(responsive.getSpacing(12)),
// // //                 child: Column(
// // //                   children: [
// // //                     Icon(Icons.people_outline,
// // //                         size: responsive.getIconSize(40),
// // //                         color: const Color(0xFFD1D5DB)),
// // //                     SizedBox(height: responsive.getSpacing(8)),
// // //                     Text(
// // //                       'No ${title.toLowerCase()} found.',
// // //                       style: TextStyle(
// // //                         fontSize: responsive.getFontSize(14),
// // //                         color: const Color(0xFF6B7280),
// // //                       ),
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ),
// // //             )
// // //           else
// // //             ...employees.map((employee) => Container(
// // //               margin: EdgeInsets.only(bottom: responsive.getSpacing(8)),
// // //               padding: EdgeInsets.all(responsive.getSpacing(12)),
// // //               decoration: BoxDecoration(
// // //                 color: const Color(0xFFF9FAFB),
// // //                 borderRadius: BorderRadius.circular(8),
// // //                 border: Border.all(color: const Color(0xFFE5E7EB)),
// // //               ),
// // //               child: Row(
// // //                 children: [
// // //                   CircleAvatar(
// // //                     radius: 20,
// // //                     backgroundColor: const Color(0xFF2563EB),
// // //                     child: Text(
// // //                       (employee['name'] ?? employee['staffName'] ?? employee['CTOName'] ?? 'U')[0].toUpperCase(),
// // //                       style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
// // //                     ),
// // //                   ),
// // //                   SizedBox(width: responsive.getSpacing(12)),
// // //                   Expanded(
// // //                     child: Column(
// // //                       crossAxisAlignment: CrossAxisAlignment.start,
// // //                       children: [
// // //                         Text(
// // //                           employee['name'] ?? employee['staffName'] ?? employee['CTOName'] ?? employee['workerName'] ?? employee['clientName'] ?? 'Unknown',
// // //                           style: TextStyle(
// // //                             fontSize: responsive.getFontSize(14),
// // //                             fontWeight: FontWeight.w600,
// // //                             color: const Color(0xFF1F2937),
// // //                           ),
// // //                         ),
// // //                         Text(
// // //                           employee['email'] ?? 'No email',
// // //                           style: TextStyle(
// // //                             fontSize: responsive.getFontSize(12),
// // //                             color: const Color(0xFF6B7280),
// // //                           ),
// // //                         ),
// // //                       ],
// // //                     ),
// // //                   ),
// // //                 ],
// // //               ),
// // //             )).toList(),
// // //         ],
// // //       ),
// // //     );
// // //   }
// // // }
// // import 'package:flutter/material.dart';
// // import 'package:flutter_bloc/flutter_bloc.dart';
// // import 'package:vertical_living/theme/app_colors.dart';
// // import 'package:vertical_living/widgets/oragnization_drawer.dart';
// // import 'package:vertical_living/bloc/organization/organization_bloc.dart';
// // import 'package:vertical_living/bloc/organization/organization_state.dart';
// // import 'package:vertical_living/bloc/organization/organization_event.dart';
// // import 'package:vertical_living/models/organization.dart';
// // import 'package:vertical_living/models/user_role.dart';
// // import 'package:vertical_living/utils/responsive_helper.dart';
// // import 'package:vertical_living/widgets/edit_organization.dart';

// // class OrganizationDetailsPage extends StatefulWidget {
// //   final Organization organization;
// //   final UserRole userRole;

// //   const OrganizationDetailsPage({
// //     Key? key,
// //     required this.organization,
// //     required this.userRole,
// //   }) : super(key: key);

// //   @override
// //   State<OrganizationDetailsPage> createState() =>
// //       _OrganizationDetailsPageState();
// // }

// // class _OrganizationDetailsPageState extends State<OrganizationDetailsPage>
// //     with SingleTickerProviderStateMixin {
// //   List<Map<String, dynamic>> _staffs = [];
// //   List<Map<String, dynamic>> _ctos = [];
// //   List<Map<String, dynamic>> _workers = [];
// //   List<Map<String, dynamic>> _clients = [];

// //   List<Map<String, dynamic>> _filteredStaffs = [];
// //   List<Map<String, dynamic>> _filteredCtos = [];
// //   List<Map<String, dynamic>> _filteredWorkers = [];
// //   List<Map<String, dynamic>> _filteredClients = [];

// //   final TextEditingController _staffSearchController = TextEditingController();
// //   final TextEditingController _ctoSearchController = TextEditingController();
// //   final TextEditingController _workerSearchController = TextEditingController();
// //   final TextEditingController _clientSearchController = TextEditingController();

// //   // Project stats (wire to your API)
// //   int _totalProjects = 0;
// //   int _completedProjects = 0;
// //   int _inProgressProjects = 0;
// //   int _pendingVerify = 0;

// //   // Order stats
// //   int _ordersPlaced = 0;
// //   int _procurementSynced = 0;
// //   double _arrivalRate = 0.0;
// //   double _verifyRate = 0.0;

// //   late TabController _tabController;

// //   List<String> get _staffNames => _staffs
// //       .map((s) => s['name'] ?? s['staffName'] ?? 'Unknown')
// //       .cast<String>()
// //       .toList();

// //   @override
// //   void initState() {
// //     super.initState();
// //     _tabController = TabController(length: 4, vsync: this);
// //     _loadAllData();
// //   }

// //   void _loadAllData() {
// //     final bloc = context.read<OrganizationBloc>();
// //     bloc.add(RefreshStaffsOfOrganization(widget.organization.id));
// //     bloc.add(RefreshCTOsOfOrganization(widget.organization.id));
// //     bloc.add(RefreshWorkersOfOrganization(widget.organization.id));
// //     bloc.add(RefreshClientsOfOrganization(widget.organization.id));
// //   }

// //   @override
// //   void dispose() {
// //     _tabController.dispose();
// //     _staffSearchController.dispose();
// //     _ctoSearchController.dispose();
// //     _workerSearchController.dispose();
// //     _clientSearchController.dispose();
// //     super.dispose();
// //   }

// //   // ============================================================
// //   // BUILD
// //   // ============================================================
// //   @override
// //   Widget build(BuildContext context) {
// //     final responsive = ResponsiveHelper(context);

// //     return Scaffold(
// //       backgroundColor: AppColors.bgMain,
// //       appBar: _buildAppBar(responsive),
// //       drawer: OrganizationrolesDrawer(
// //         currentRole: widget.userRole,
// //         onRoleSelected: (role) {},
// //         organization: widget.organization.copyWith(staff: _staffNames),
// //       ),
// //       body: BlocListener<OrganizationBloc, OrganizationState>(
// //         listener: (context, state) {
// //           if (state is StaffLoaded) {
// //             setState(() {
// //               _staffs = state.staffs;
// //               _filteredStaffs = state.staffs;
// //             });
// //           } else if (state is CTOLoaded) {
// //             setState(() {
// //               _ctos = state.ctos;
// //               _filteredCtos = state.ctos;
// //             });
// //           } else if (state is WorkersOfOrgLoaded) {
// //             setState(() {
// //               _workers = state.workers;
// //               _filteredWorkers = state.workers;
// //             });
// //           } else if (state is ClientsOfOrgLoaded) {
// //             setState(() {
// //               _clients = state.clients;
// //               _filteredClients = state.clients;
// //             });
// //           }
// //         },
// //         child: BlocBuilder<OrganizationBloc, OrganizationState>(
// //           builder: (context, state) {
// //             Organization currentOrg = widget.organization;
// //             if (state is OrganizationLoaded) {
// //               currentOrg = state.organizations.firstWhere(
// //                 (org) => org.id == widget.organization.id,
// //                 orElse: () => widget.organization,
// //               );
// //             }
// //             return RefreshIndicator(
// //               color: AppColors.accentBlue,
// //               onRefresh: () async {
// //                 _loadAllData();
// //                 await Future.delayed(const Duration(milliseconds: 500));
// //               },
// //               child: SingleChildScrollView(
// //                 physics: const AlwaysScrollableScrollPhysics(),
// //                 child: Column(
// //                   crossAxisAlignment: CrossAxisAlignment.start,
// //                   children: [
// //                     // ── Gradient Header ──
// //                     _buildGradientHeader(currentOrg, responsive),

// //                     Padding(
// //                       padding: EdgeInsets.all(responsive.getSpacing(16)),
// //                       child: Column(
// //                         crossAxisAlignment: CrossAxisAlignment.start,
// //                         children: [
// //                           // ── Project Overview ──
// //                           _buildSectionLabel('Project Overview', responsive),
// //                           SizedBox(height: responsive.getSpacing(12)),
// //                           _buildStatsGrid(responsive),

// //                           SizedBox(height: responsive.getSpacing(24)),

// //                           // ── Ordering & Material Arrival ──
// //                           _buildSectionLabel(
// //                             'Ordering & Material Arrival',
// //                             responsive,
// //                           ),
// //                           SizedBox(height: responsive.getSpacing(12)),
// //                           _buildOrderGrid(responsive),

// //                           SizedBox(height: responsive.getSpacing(24)),

// //                           // ── Members ──
// //                           _buildSectionLabel('Team Members', responsive),
// //                           SizedBox(height: responsive.getSpacing(12)),
// //                           _buildMembersTabSection(responsive),

// //                           SizedBox(height: responsive.getSpacing(32)),
// //                         ],
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             );
// //           },
// //         ),
// //       ),
// //     );
// //   }

// //   // ============================================================
// //   // APP BAR
// //   // ============================================================
// //   PreferredSizeWidget _buildAppBar(ResponsiveHelper responsive) {
// //     return AppBar(
// //       backgroundColor: const Color(0xFF5B89FF),
// //       elevation: 0,
// //       leading: Builder(
// //         builder: (ctx) => IconButton(
// //           icon: Icon(
// //             Icons.menu,
// //             color: Colors.white,
// //             size: responsive.getIconSize(24),
// //           ),
// //           onPressed: () => Scaffold.of(ctx).openDrawer(),
// //         ),
// //       ),
// //       title: BlocBuilder<OrganizationBloc, OrganizationState>(
// //         builder: (context, state) {
// //           Organization currentOrg = widget.organization;
// //           if (state is OrganizationLoaded) {
// //             currentOrg = state.organizations.firstWhere(
// //               (org) => org.id == widget.organization.id,
// //               orElse: () => widget.organization,
// //             );
// //           }
// //           return Text(
// //             currentOrg.name,
// //             style: TextStyle(
// //               fontSize: responsive.getFontSize(18),
// //               fontWeight: FontWeight.w700,
// //               color: Colors.white,
// //               fontFamily: 'Poppins',
// //             ),
// //           );
// //         },
// //       ),
// //       actions: [
// //         Padding(
// //           padding: EdgeInsets.only(right: responsive.getSpacing(12)),
// //           child: GestureDetector(
// //             onTap: () async {
// //               try {
// //                 final bloc = context.read<OrganizationBloc>();
// //                 await showDialog<bool>(
// //                   context: context,
// //                   barrierDismissible: false,
// //                   builder: (dialogContext) => BlocProvider.value(
// //                     value: bloc,
// //                     child: EditOrganization(organization: widget.organization),
// //                   ),
// //                 );
// //               } catch (e) {
// //                 ScaffoldMessenger.of(
// //                   context,
// //                 ).showSnackBar(SnackBar(content: Text('Error: $e')));
// //               }
// //             },
// //             child: Container(
// //               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
// //               decoration: BoxDecoration(
// //                 color: Colors.white.withOpacity(0.2),
// //                 borderRadius: BorderRadius.circular(50),
// //                 border: Border.all(color: Colors.white.withOpacity(0.4)),
// //               ),
// //               child: Row(
// //                 mainAxisSize: MainAxisSize.min,
// //                 children: [
// //                   Icon(
// //                     Icons.edit,
// //                     color: Colors.white,
// //                     size: responsive.getIconSize(15),
// //                   ),
// //                   SizedBox(width: responsive.getSpacing(4)),
// //                   Text(
// //                     'Edit',
// //                     style: TextStyle(
// //                       color: Colors.white,
// //                       fontWeight: FontWeight.w600,
// //                       fontSize: responsive.getFontSize(13),
// //                       fontFamily: 'Poppins',
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ),
// //         ),
// //       ],
// //     );
// //   }

// //   // ============================================================
// //   // GRADIENT HEADER  (org info banner)
// //   // ============================================================
// //   Widget _buildGradientHeader(Organization org, ResponsiveHelper responsive) {
// //     return Container(
// //       decoration: const BoxDecoration(gradient: AppColors.gradient),
// //       padding: EdgeInsets.fromLTRB(
// //         responsive.getSpacing(16),
// //         responsive.getSpacing(4),
// //         responsive.getSpacing(16),
// //         responsive.getSpacing(24),
// //       ),
// //       child: Column(
// //         children: [
// //           // icon + type pill
// //           Row(
// //             children: [
// //               Container(
// //                 width: responsive.getIconContainerSize(52),
// //                 height: responsive.getIconContainerSize(52),
// //                 decoration: BoxDecoration(
// //                   color: Colors.white.withOpacity(0.25),
// //                   borderRadius: BorderRadius.circular(14),
// //                 ),
// //                 child: Icon(
// //                   Icons.apartment,
// //                   color: Colors.white,
// //                   size: responsive.getIconSize(28),
// //                 ),
// //               ),
// //               SizedBox(width: responsive.getSpacing(14)),
// //               Expanded(
// //                 child: Column(
// //                   crossAxisAlignment: CrossAxisAlignment.start,
// //                   children: [
// //                     Container(
// //                       padding: const EdgeInsets.symmetric(
// //                         horizontal: 10,
// //                         vertical: 3,
// //                       ),
// //                       decoration: BoxDecoration(
// //                         color: Colors.white.withOpacity(0.2),
// //                         borderRadius: BorderRadius.circular(20),
// //                       ),
// //                       child: Text(
// //                         org.type,
// //                         style: TextStyle(
// //                           color: Colors.white,
// //                           fontSize: responsive.getFontSize(11),
// //                           fontWeight: FontWeight.w600,
// //                           fontFamily: 'Poppins',
// //                         ),
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             ],
// //           ),
// //           SizedBox(height: responsive.getSpacing(16)),
// //           // phone + address
// //           _buildHeaderInfoRow(Icons.phone, org.phoneNumber, responsive),
// //           SizedBox(height: responsive.getSpacing(8)),
// //           _buildHeaderInfoRow(Icons.location_on, org.address, responsive),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildHeaderInfoRow(
// //     IconData icon,
// //     String text,
// //     ResponsiveHelper responsive,
// //   ) {
// //     return Row(
// //       children: [
// //         Icon(
// //           icon,
// //           color: Colors.white.withOpacity(0.85),
// //           size: responsive.getIconSize(16),
// //         ),
// //         SizedBox(width: responsive.getSpacing(8)),
// //         Expanded(
// //           child: Text(
// //             text,
// //             style: TextStyle(
// //               color: Colors.white.withOpacity(0.9),
// //               fontSize: responsive.getFontSize(13),
// //               fontFamily: 'Poppins',
// //             ),
// //             maxLines: 1,
// //             overflow: TextOverflow.ellipsis,
// //           ),
// //         ),
// //       ],
// //     );
// //   }

// //   // ============================================================
// //   // SECTION LABEL
// //   // ============================================================
// //   Widget _buildSectionLabel(String label, ResponsiveHelper responsive) {
// //     return Row(
// //       children: [
// //         Container(
// //           width: 3,
// //           height: 18,
// //           decoration: BoxDecoration(
// //             gradient: AppColors.gradient,
// //             borderRadius: BorderRadius.circular(2),
// //           ),
// //         ),
// //         SizedBox(width: responsive.getSpacing(8)),
// //         Text(
// //           label,
// //           style: TextStyle(
// //             fontSize: responsive.getFontSize(15),
// //             fontWeight: FontWeight.w700,
// //             color: AppColors.textPrimary,
// //             fontFamily: 'Poppins',
// //           ),
// //         ),
// //       ],
// //     );
// //   }

// //   // ============================================================
// //   // PROJECT STATS GRID  (2 × 2)
// //   // ============================================================
// //   Widget _buildStatsGrid(ResponsiveHelper responsive) {
// //     final items = [
// //       _StatItem(
// //         label: 'PROJECTS',
// //         sublabel: 'Total',
// //         value: '$_totalProjects',
// //         icon: Icons.grid_view_rounded,
// //         gradientColors: const [Color(0xFF5B89FF), Color(0xFF7BA3FF)],
// //       ),
// //       _StatItem(
// //         label: 'PROJECTS',
// //         sublabel: 'Completed',
// //         value: '$_completedProjects',
// //         icon: Icons.check_circle_outline,
// //         gradientColors: const [Color(0xFF34C78A), Color(0xFF5DD9A8)],
// //       ),
// //       _StatItem(
// //         label: 'PROJECTS',
// //         sublabel: 'In-Progress',
// //         value: '$_inProgressProjects',
// //         icon: Icons.autorenew_rounded,
// //         gradientColors: const [Color(0xFF5BA8FF), Color(0xFF82C4FF)],
// //       ),
// //       _StatItem(
// //         label: 'ARRIVAL',
// //         sublabel: 'Pending Verify',
// //         value: '$_pendingVerify',
// //         icon: Icons.warning_amber_rounded,
// //         gradientColors: const [Color(0xFFFFB347), Color(0xFFFFCC80)],
// //       ),
// //     ];

// //     return GridView.count(
// //       crossAxisCount: 2,
// //       shrinkWrap: true,
// //       physics: const NeverScrollableScrollPhysics(),
// //       mainAxisSpacing: responsive.getSpacing(12),
// //       crossAxisSpacing: responsive.getSpacing(12),
// //       childAspectRatio: 1.7,
// //       children: items.map((item) => _buildStatCard(item, responsive)).toList(),
// //     );
// //   }

// //   Widget _buildStatCard(_StatItem item, ResponsiveHelper responsive) {
// //     return Container(
// //       decoration: BoxDecoration(
// //         color: AppColors.bgSurface,
// //         borderRadius: BorderRadius.circular(14),
// //         boxShadow: [
// //           BoxShadow(
// //             color: AppColors.accentBlue.withOpacity(0.08),
// //             blurRadius: 10,
// //             offset: const Offset(0, 3),
// //           ),
// //         ],
// //         border: Border(
// //           left: BorderSide(color: item.gradientColors[0], width: 3),
// //         ),
// //       ),
// //       padding: EdgeInsets.symmetric(
// //         horizontal: responsive.getSpacing(12),
// //         vertical: responsive.getSpacing(10),
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         mainAxisAlignment: MainAxisAlignment.center,
// //         children: [
// //           Row(
// //             children: [
// //               Container(
// //                 width: 28,
// //                 height: 28,
// //                 decoration: BoxDecoration(
// //                   gradient: LinearGradient(colors: item.gradientColors),
// //                   borderRadius: BorderRadius.circular(8),
// //                 ),
// //                 child: Icon(item.icon, color: Colors.white, size: 14),
// //               ),
// //               SizedBox(width: responsive.getSpacing(6)),
// //               Expanded(
// //                 child: Text(
// //                   item.label,
// //                   style: TextStyle(
// //                     fontSize: responsive.getFontSize(9),
// //                     fontWeight: FontWeight.w600,
// //                     color: AppColors.textMuted,
// //                     letterSpacing: 0.5,
// //                     fontFamily: 'Poppins',
// //                   ),
// //                   overflow: TextOverflow.ellipsis,
// //                 ),
// //               ),
// //             ],
// //           ),
// //           SizedBox(height: responsive.getSpacing(6)),
// //           Text(
// //             item.sublabel,
// //             style: TextStyle(
// //               fontSize: responsive.getFontSize(11),
// //               color: AppColors.textSecond,
// //               fontFamily: 'Poppins',
// //             ),
// //           ),
// //           Text(
// //             item.value,
// //             style: TextStyle(
// //               fontSize: responsive.getFontSize(22),
// //               fontWeight: FontWeight.w800,
// //               color: AppColors.textPrimary,
// //               fontFamily: 'Poppins',
// //               height: 1.1,
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   // ============================================================
// //   // ORDER STATS GRID
// //   // ============================================================
// //   Widget _buildOrderGrid(ResponsiveHelper responsive) {
// //     final items = [
// //       _StatItem(
// //         label: 'ORDERS',
// //         sublabel: 'Placed',
// //         value: '$_ordersPlaced',
// //         icon: Icons.inventory_2_outlined,
// //         gradientColors: const [Color(0xFF7C5BFF), Color(0xFFA47BFF)],
// //       ),
// //       _StatItem(
// //         label: 'PROCUREMENT',
// //         sublabel: 'Synced',
// //         value: '$_procurementSynced',
// //         icon: Icons.send_outlined,
// //         gradientColors: const [Color(0xFF34C78A), Color(0xFF5DD9A8)],
// //       ),
// //       _StatItem(
// //         label: 'MATERIAL ARRIVAL',
// //         sublabel: 'Arrival Rate',
// //         value: '${_arrivalRate.toStringAsFixed(1)}%',
// //         icon: Icons.local_shipping_outlined,
// //         gradientColors: const [Color(0xFF5BA8FF), Color(0xFF82C4FF)],
// //       ),
// //       _StatItem(
// //         label: 'MATERIAL ARRIVAL',
// //         sublabel: 'Verify Rate',
// //         value: '${_verifyRate.toStringAsFixed(1)}%',
// //         icon: Icons.verified_outlined,
// //         gradientColors: const [Color(0xFF9C5BFF), Color(0xFFB87BFF)],
// //       ),
// //     ];

// //     return GridView.count(
// //       crossAxisCount: 2,
// //       shrinkWrap: true,
// //       physics: const NeverScrollableScrollPhysics(),
// //       mainAxisSpacing: responsive.getSpacing(12),
// //       crossAxisSpacing: responsive.getSpacing(12),
// //       childAspectRatio: 1.7,
// //       children: items.map((item) => _buildStatCard(item, responsive)).toList(),
// //     );
// //   }

// //   // ============================================================
// //   // MEMBERS TAB SECTION
// //   // ============================================================
// //   Widget _buildMembersTabSection(ResponsiveHelper responsive) {
// //     return Container(
// //       decoration: BoxDecoration(
// //         color: AppColors.bgSurface,
// //         borderRadius: BorderRadius.circular(16),
// //         boxShadow: [
// //           BoxShadow(
// //             color: AppColors.accentBlue.withOpacity(0.07),
// //             blurRadius: 12,
// //             offset: const Offset(0, 4),
// //           ),
// //         ],
// //       ),
// //       child: Column(
// //         children: [
// //           // Tab bar
// //           Container(
// //             decoration: const BoxDecoration(
// //               gradient: AppColors.gradient,
// //               borderRadius: BorderRadius.only(
// //                 topLeft: Radius.circular(16),
// //                 topRight: Radius.circular(16),
// //               ),
// //             ),
// //             child: TabBar(
// //               controller: _tabController,
// //               indicatorColor: Colors.white,
// //               indicatorWeight: 3,
// //               labelColor: Colors.white,
// //               unselectedLabelColor: Colors.white.withOpacity(0.6),
// //               labelStyle: TextStyle(
// //                 fontSize: responsive.getFontSize(12),
// //                 fontWeight: FontWeight.w600,
// //                 fontFamily: 'Poppins',
// //               ),
// //               unselectedLabelStyle: TextStyle(
// //                 fontSize: responsive.getFontSize(12),
// //                 fontFamily: 'Poppins',
// //               ),
// //               tabs: [
// //                 _buildTab('Staffs', _staffs.length),
// //                 _buildTab('CTOs', _ctos.length),
// //                 _buildTab('Workers', _workers.length),
// //                 _buildTab('Clients', _clients.length),
// //               ],
// //             ),
// //           ),
// //           // Tab content
// //           SizedBox(
// //             height: 340,
// //             child: TabBarView(
// //               controller: _tabController,
// //               children: [
// //                 _buildMemberList(
// //                   employees: _filteredStaffs,
// //                   searchController: _staffSearchController,
// //                   onSearch: _filterStaffs,
// //                   responsive: responsive,
// //                   nameKeys: const ['name', 'staffName'],
// //                 ),
// //                 _buildMemberList(
// //                   employees: _filteredCtos,
// //                   searchController: _ctoSearchController,
// //                   onSearch: _filterCtos,
// //                   responsive: responsive,
// //                   nameKeys: const ['name', 'CTOName'],
// //                 ),
// //                 _buildMemberList(
// //                   employees: _filteredWorkers,
// //                   searchController: _workerSearchController,
// //                   onSearch: _filterWorkers,
// //                   responsive: responsive,
// //                   nameKeys: const ['name', 'workerName'],
// //                 ),
// //                 _buildMemberList(
// //                   employees: _filteredClients,
// //                   searchController: _clientSearchController,
// //                   onSearch: _filterClients,
// //                   responsive: responsive,
// //                   nameKeys: const ['name', 'clientName'],
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Tab _buildTab(String title, int count) {
// //     return Tab(
// //       child: Row(
// //         mainAxisSize: MainAxisSize.min,
// //         children: [
// //           Text(title),
// //           const SizedBox(width: 4),
// //           Container(
// //             padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
// //             decoration: BoxDecoration(
// //               color: Colors.white.withOpacity(0.25),
// //               borderRadius: BorderRadius.circular(10),
// //             ),
// //             child: Text(
// //               '$count',
// //               style: const TextStyle(fontSize: 10, color: Colors.white),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildMemberList({
// //     required List<Map<String, dynamic>> employees,
// //     required TextEditingController searchController,
// //     required Function(String) onSearch,
// //     required ResponsiveHelper responsive,
// //     required List<String> nameKeys,
// //   }) {
// //     return Padding(
// //       padding: EdgeInsets.all(responsive.getSpacing(12)),
// //       child: Column(
// //         children: [
// //           // Search
// //           TextField(
// //             controller: searchController,
// //             onChanged: onSearch,
// //             style: TextStyle(
// //               fontSize: responsive.getFontSize(13),
// //               fontFamily: 'Poppins',
// //             ),
// //             decoration: InputDecoration(
// //               hintText: 'Search name or email…',
// //               hintStyle: TextStyle(
// //                 color: AppColors.textMuted,
// //                 fontSize: responsive.getFontSize(13),
// //                 fontFamily: 'Poppins',
// //               ),
// //               prefixIcon: Icon(
// //                 Icons.search,
// //                 size: 18,
// //                 color: AppColors.textMuted,
// //               ),
// //               suffixIcon: searchController.text.isNotEmpty
// //                   ? IconButton(
// //                       icon: const Icon(Icons.clear, size: 16),
// //                       onPressed: () {
// //                         searchController.clear();
// //                         onSearch('');
// //                       },
// //                     )
// //                   : null,
// //               fillColor: AppColors.bgItem,
// //               filled: true,
// //               contentPadding: const EdgeInsets.symmetric(vertical: 8),
// //               border: OutlineInputBorder(
// //                 borderRadius: BorderRadius.circular(10),
// //                 borderSide: BorderSide.none,
// //               ),
// //             ),
// //           ),
// //           SizedBox(height: responsive.getSpacing(10)),
// //           // List
// //           Expanded(
// //             child: employees.isEmpty
// //                 ? Center(
// //                     child: Column(
// //                       mainAxisAlignment: MainAxisAlignment.center,
// //                       children: [
// //                         Icon(
// //                           Icons.people_outline,
// //                           size: 40,
// //                           color: AppColors.textMuted,
// //                         ),
// //                         const SizedBox(height: 8),
// //                         Text(
// //                           'No members found',
// //                           style: TextStyle(
// //                             color: AppColors.textMuted,
// //                             fontSize: responsive.getFontSize(13),
// //                             fontFamily: 'Poppins',
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                   )
// //                 : ListView.separated(
// //                     itemCount: employees.length,
// //                     separatorBuilder: (_, __) =>
// //                         SizedBox(height: responsive.getSpacing(8)),
// //                     itemBuilder: (_, i) {
// //                       final emp = employees[i];
// //                       String name = 'Unknown';
// //                       for (final k in nameKeys) {
// //                         if (emp[k] != null) {
// //                           name = emp[k];
// //                           break;
// //                         }
// //                       }
// //                       final email = emp['email'] ?? 'No email';
// //                       final initial = name.isNotEmpty
// //                           ? name[0].toUpperCase()
// //                           : 'U';

// //                       return Container(
// //                         padding: EdgeInsets.symmetric(
// //                           horizontal: responsive.getSpacing(12),
// //                           vertical: responsive.getSpacing(10),
// //                         ),
// //                         decoration: BoxDecoration(
// //                           color: AppColors.bgCard,
// //                           borderRadius: BorderRadius.circular(10),
// //                           border: Border.all(
// //                             color: AppColors.accentBlue.withOpacity(0.1),
// //                           ),
// //                         ),
// //                         child: Row(
// //                           children: [
// //                             Container(
// //                               width: 36,
// //                               height: 36,
// //                               decoration: const BoxDecoration(
// //                                 gradient: AppColors.gradient,
// //                                 shape: BoxShape.circle,
// //                               ),
// //                               child: Center(
// //                                 child: Text(
// //                                   initial,
// //                                   style: const TextStyle(
// //                                     color: Colors.white,
// //                                     fontWeight: FontWeight.bold,
// //                                     fontFamily: 'Poppins',
// //                                   ),
// //                                 ),
// //                               ),
// //                             ),
// //                             SizedBox(width: responsive.getSpacing(10)),
// //                             Expanded(
// //                               child: Column(
// //                                 crossAxisAlignment: CrossAxisAlignment.start,
// //                                 children: [
// //                                   Text(
// //                                     name,
// //                                     style: TextStyle(
// //                                       fontSize: responsive.getFontSize(13),
// //                                       fontWeight: FontWeight.w600,
// //                                       color: AppColors.textPrimary,
// //                                       fontFamily: 'Poppins',
// //                                     ),
// //                                   ),
// //                                   Text(
// //                                     email,
// //                                     style: TextStyle(
// //                                       fontSize: responsive.getFontSize(11),
// //                                       color: AppColors.textSecond,
// //                                       fontFamily: 'Poppins',
// //                                     ),
// //                                   ),
// //                                 ],
// //                               ),
// //                             ),
// //                           ],
// //                         ),
// //                       );
// //                     },
// //                   ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   // ============================================================
// //   // FILTER HELPERS
// //   // ============================================================
// //   void _filterStaffs(String q) => setState(() {
// //     _filteredStaffs = q.isEmpty
// //         ? _staffs
// //         : _staffs
// //               .where((e) => _matchQuery(e, q, ['name', 'staffName']))
// //               .toList();
// //   });

// //   void _filterCtos(String q) => setState(() {
// //     _filteredCtos = q.isEmpty
// //         ? _ctos
// //         : _ctos.where((e) => _matchQuery(e, q, ['name', 'CTOName'])).toList();
// //   });

// //   void _filterWorkers(String q) => setState(() {
// //     _filteredWorkers = q.isEmpty
// //         ? _workers
// //         : _workers
// //               .where((e) => _matchQuery(e, q, ['name', 'workerName']))
// //               .toList();
// //   });

// //   void _filterClients(String q) => setState(() {
// //     _filteredClients = q.isEmpty
// //         ? _clients
// //         : _clients
// //               .where((e) => _matchQuery(e, q, ['name', 'clientName']))
// //               .toList();
// //   });

// //   bool _matchQuery(Map<String, dynamic> e, String q, List<String> nameKeys) {
// //     final low = q.toLowerCase();
// //     String name = '';
// //     for (final k in nameKeys) {
// //       if (e[k] != null) {
// //         name = e[k];
// //         break;
// //       }
// //     }
// //     final email = (e['email'] ?? '').toString().toLowerCase();
// //     return name.toLowerCase().contains(low) || email.contains(low);
// //   }
// // }

// // // ============================================================
// // // DATA CLASS
// // // ============================================================
// // class _StatItem {
// //   final String label;
// //   final String sublabel;
// //   final String value;
// //   final IconData icon;
// //   final List<Color> gradientColors;

// //   const _StatItem({
// //     required this.label,
// //     required this.sublabel,
// //     required this.value,
// //     required this.icon,
// //     required this.gradientColors,
// //   });
// // }
// // ══════════════════════════════════════════════════════════════
// // FIX — apply these two changes to organization_details_page.dart
// // ══════════════════════════════════════════════════════════════

// // 1. ADD this import at the top (after the other service imports):
// import 'package:vertical_living/services/core/api_service_auth.dart';

// // 2. The _svc field declaration stays as-is:
// //    late final DashboardReportService _svc;   ← keep this

// // 3. REPLACE initState with this (adds _svc initialisation BEFORE _loadAll):
// //
// //  @override
// //  void initState() {
// //    super.initState();
// //    _svc = DashboardReportService(ApiService.dio);  // ← ADD THIS LINE
// //    _loadAll();
// //  }
// //
// // That's the entire fix. The error was:
// //   LateInitializationError: Field '_svc' has not been initialized
// // because initState called _loadAll() which used _svc before it was set.
// // ══════════════════════════════════════════════════════════════

// // ── FULL CORRECTED FILE BELOW ──────────────────────────────────

// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:fl_chart/fl_chart.dart';

// import 'package:vertical_living/bloc/organization/organization_bloc.dart';
// import 'package:vertical_living/bloc/organization/organization_state.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/widgets/edit_organization.dart';
// import 'package:vertical_living/widgets/oragnization_drawer.dart';
// import 'package:vertical_living/services/dashboard_report_service.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart'; // ← NEW

// enum _DateFilter { all, thirtyDays, month, year }

// class OrganizationDetailsPage extends StatefulWidget {
//   final Organization organization;
//   final UserRole userRole;

//   const OrganizationDetailsPage({
//     Key? key,
//     required this.organization,
//     required this.userRole,
//   }) : super(key: key);

//   @override
//   State<OrganizationDetailsPage> createState() =>
//       _OrganizationDetailsPageState();
// }

// class _OrganizationDetailsPageState extends State<OrganizationDetailsPage> {
//   // ── loading state ─────────────────────────────────────────────────────────
//   bool _loading = true;
//   String? _error;

//   // ── service ───────────────────────────────────────────────────────────────
//   late final DashboardReportService _svc;

//   // ── project summary ───────────────────────────────────────────────────────
//   int _totalProjects = 0;
//   int _completedProjects = 0;
//   int _inProgressProjects = 0;
//   int _pendingVerify = 0;
//   List<Map<String, dynamic>> _projects = [];

//   // ── order material summary ────────────────────────────────────────────────
//   int _ordersSent = 0;
//   int _ordersCreated = 0;
//   int _ordersDrafts = 0;
//   int _procurementSynced = 0;

//   // ── arrival summary ───────────────────────────────────────────────────────
//   double _arrivalEfficiency = 0;
//   double _verificationRate = 0;

//   // ── chart data ────────────────────────────────────────────────────────────
//   List<Map<String, dynamic>> _orderLineData = [];
//   List<Map<String, dynamic>> _arrivalLineData = [];

//   // ── filter state ──────────────────────────────────────────────────────────
//   _DateFilter _orderFilter = _DateFilter.all;
//   _DateFilter _arrivalFilter = _DateFilter.all;

//   // ── project list filter ───────────────────────────────────────────────────
//   String _projectFilter = 'ALL';

//   @override
//   void initState() {
//     super.initState();
//     // ✅ FIX: initialise _svc BEFORE calling _loadAll, which uses it
//     _svc = DashboardReportService(ApiService.dio);
//     _loadAll();
//   }

//   // ──────────────────────────────────────────────────────────────────────────
//   // DATA LOADING
//   // ──────────────────────────────────────────────────────────────────────────
//   Future<void> _loadAll({String? startDate, String? endDate}) async {
//     setState(() {
//       _loading = true;
//       _error = null;
//     });
//     try {
//       final orgId = widget.organization.id;

//       // Run all API calls in parallel
//       final results = await Future.wait([
//         _svc.getProjectsReport(organizationId: orgId),
//         _svc.getOrderMaterialSummary(
//           organizationId: orgId,
//           startDate: startDate,
//           endDate: endDate,
//         ),
//         _svc.getMaterialArrivalSummary(
//           organizationId: orgId,
//           startDate: startDate,
//           endDate: endDate,
//         ),
//         _svc.getOrderMaterialLineChart(
//           organizationId: orgId,
//           startDate: startDate,
//           endDate: endDate,
//         ),
//         _svc.getMaterialArrivalLineChart(
//           organizationId: orgId,
//           startDate: startDate,
//           endDate: endDate,
//         ),
//       ]);

//       // ── DEBUG: print raw API responses ──────────────────────────────
//       debugPrint('═══ [0] getProjectsReport ═══');
//       debugPrint(results[0].toString());
//       debugPrint('═══ [1] getOrderMaterialSummary ═══');
//       debugPrint(results[1].toString());
//       debugPrint('═══ [2] getMaterialArrivalSummary ═══');
//       debugPrint(results[2].toString());
//       debugPrint('═══ [3] getOrderMaterialLineChart ═══');
//       debugPrint(results[3].toString());
//       debugPrint('═══ [4] getMaterialArrivalLineChart ═══');
//       debugPrint(results[4].toString());
//       // ── END DEBUG ────────────────────────────────────────────────────

//       _parseProjects(results[0]);
//       _parseOrderSummary(results[1]);
//       _parseArrivalSummary(results[2]);
//       _parseOrderLine(results[3]);
//       _parseArrivalLine(results[4]);

//       setState(() => _loading = false);
//     } catch (e, st) {
//       debugPrint('_loadAll ERROR: $e\n$st');
//       setState(() {
//         _loading = false;
//         _error = e.toString();
//       });
//     }
//   }

//   // ── More defensive parsers that print what they find ─────────────────────

//   void _parseProjects(Map<String, dynamic> d) {
//     debugPrint('[parseProjects] keys: ${d.keys.toList()}');
//     // Try every known nesting pattern
//     final s = d['summary'] ?? d['data']?['summary'] ?? d['data'] ?? d;
//     debugPrint('[parseProjects] summary keys: ${(s as Map?)?.keys.toList()}');

//     _totalProjects = _i(s?['total'] ?? s?['totalProjects'] ?? s?['count']);
//     _completedProjects = _i(s?['completed'] ?? s?['completedProjects']);
//     _inProgressProjects = _i(
//       s?['inProgress'] ?? s?['activeProjects'] ?? s?['active'],
//     );
//     _pendingVerify = _i(s?['pendingVerify'] ?? s?['pending'] ?? 0);

//     final rawProjects =
//         d['projects'] ?? d['data']?['projects'] ?? d['data'] ?? [];
//     _projects = rawProjects is List
//         ? List<Map<String, dynamic>>.from(rawProjects)
//         : [];

//     debugPrint(
//       '[parseProjects] total=$_totalProjects completed=$_completedProjects '
//       'inProgress=$_inProgressProjects projects=${_projects.length}',
//     );
//   }

//   void _parseOrderSummary(Map<String, dynamic> d) {
//     debugPrint('[parseOrderSummary] top-level keys: ${d.keys.toList()}');

//     // Try every known nesting
//     final s = d['summary'] ?? d['data']?['summary'] ?? d['data'] ?? d;
//     debugPrint(
//       '[parseOrderSummary] summary keys: ${(s as Map?)?.keys.toList()}',
//     );

//     final ps = d['procurementStatus'] ?? d['data']?['procurementStatus'] ?? {};
//     debugPrint(
//       '[parseOrderSummary] procurementStatus keys: ${(ps as Map?)?.keys.toList()}',
//     );

//     _ordersSent = _i(
//       s?['sent'] ?? s?['totalSent'] ?? s?['ordersPlaced'] ?? s?['placed'],
//     );
//     _ordersCreated = _i(
//       s?['created'] ?? s?['totalCreated'] ?? s?['ordersCreated'],
//     );
//     _ordersDrafts = _i(s?['drafts'] ?? s?['totalDrafts'] ?? s?['ordersDrafts']);
//     _procurementSynced = _i(
//       ps?['synced'] ??
//           ps?['total'] ??
//           s?['procurementSynced'] ??
//           s?['synced'] ??
//           0,
//     );

//     debugPrint(
//       '[parseOrderSummary] sent=$_ordersSent created=$_ordersCreated '
//       'drafts=$_ordersDrafts synced=$_procurementSynced',
//     );
//   }

//   void _parseArrivalSummary(Map<String, dynamic> d) {
//     debugPrint('[parseArrivalSummary] top-level keys: ${d.keys.toList()}');

//     final r = d['data'] ?? d;
//     debugPrint(
//       '[parseArrivalSummary] data keys: ${(r as Map?)?.keys.toList()}',
//     );

//     _arrivalEfficiency = _f(
//       r?['arrivalEfficiency'] ??
//           r?['arrivalRate'] ??
//           r?['efficiency'] ??
//           r?['arrival'] ??
//           r?['arrivalPercentage'] ??
//           0,
//     );
//     _verificationRate = _f(
//       r?['verificationRate'] ??
//           r?['verifyRate'] ??
//           r?['verified'] ??
//           r?['verification'] ??
//           r?['verificationPercentage'] ??
//           0,
//     );

//     debugPrint(
//       '[parseArrivalSummary] efficiency=$_arrivalEfficiency verification=$_verificationRate',
//     );
//   }

//   void _parseOrderLine(Map<String, dynamic> d) {
//     debugPrint('[parseOrderLine] top-level keys: ${d.keys.toList()}');
//     final raw =
//         d['data'] ??
//         d['monthlyData'] ??
//         d['trend'] ??
//         d['items'] ??
//         d['orders'] ??
//         [];
//     _orderLineData = raw is List ? List<Map<String, dynamic>>.from(raw) : [];
//     debugPrint(
//       '[parseOrderLine] items=${_orderLineData.length} '
//       'first=${_orderLineData.isNotEmpty ? _orderLineData.first : "none"}',
//     );
//   }

//   void _parseArrivalLine(Map<String, dynamic> d) {
//     debugPrint('[parseArrivalLine] top-level keys: ${d.keys.toList()}');
//     final raw =
//         d['data'] ??
//         d['monthlyData'] ??
//         d['trend'] ??
//         d['items'] ??
//         d['arrivals'] ??
//         [];
//     _arrivalLineData = raw is List ? List<Map<String, dynamic>>.from(raw) : [];
//     debugPrint(
//       '[parseArrivalLine] items=${_arrivalLineData.length} '
//       'first=${_arrivalLineData.isNotEmpty ? _arrivalLineData.first : "none"}',
//     );
//   }

//   int _i(dynamic v) =>
//       v == null ? 0 : (v is int ? v : int.tryParse(v.toString()) ?? 0);
//   double _f(dynamic v) => v == null
//       ? 0.0
//       : (v is double ? v : double.tryParse(v.toString()) ?? 0.0);

//   // ──────────────────────────────────────────────────────────────────────────
//   // FILTER HELPERS
//   // ──────────────────────────────────────────────────────────────────────────
//   ({String? start, String? end}) _dates(_DateFilter f) {
//     final now = DateTime.now();
//     switch (f) {
//       case _DateFilter.thirtyDays:
//         return (
//           start: now.subtract(const Duration(days: 30)).toIso8601String(),
//           end: now.toIso8601String(),
//         );
//       case _DateFilter.month:
//         return (
//           start: DateTime(now.year, now.month, 1).toIso8601String(),
//           end: now.toIso8601String(),
//         );
//       case _DateFilter.year:
//         return (
//           start: DateTime(now.year, 1, 1).toIso8601String(),
//           end: now.toIso8601String(),
//         );
//       default:
//         return (start: null, end: null);
//     }
//   }

//   void _setOrderFilter(_DateFilter f) {
//     setState(() => _orderFilter = f);
//     final d = _dates(f);
//     _loadAll(startDate: d.start, endDate: d.end);
//   }

//   void _setArrivalFilter(_DateFilter f) {
//     setState(() => _arrivalFilter = f);
//     final d = _dates(f);
//     _loadAll(startDate: d.start, endDate: d.end);
//   }

//   // ──────────────────────────────────────────────────────────────────────────
//   // BUILD
//   // ──────────────────────────────────────────────────────────────────────────
//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);
//     return Scaffold(
//       backgroundColor: AppColors.bgMain,
//       appBar: _appBar(r),
//       drawer: OrganizationrolesDrawer(
//         currentRole: widget.userRole,
//         onRoleSelected: (_) {},
//         organization: widget.organization.copyWith(staff: []),
//       ),
//       body: _loading
//           ? const Center(
//               child: CircularProgressIndicator(color: AppColors.accentBlue),
//             )
//           : _error != null
//           ? _errView()
//           : RefreshIndicator(
//               color: AppColors.accentBlue,
//               onRefresh: () => _loadAll(),
//               child: SingleChildScrollView(
//                 physics: const AlwaysScrollableScrollPhysics(),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _gradientHeader(r),
//                     Padding(
//                       padding: EdgeInsets.all(r.getSpacing(16)),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           _label('Project Overview', r),
//                           SizedBox(height: r.getSpacing(12)),
//                           _projectStatsGrid(r),
//                           SizedBox(height: r.getSpacing(24)),
//                           _label('Ordering & Material Arrival', r),
//                           SizedBox(height: r.getSpacing(12)),
//                           _orderStatsGrid(r),
//                           SizedBox(height: r.getSpacing(24)),
//                           _label('Analytics', r),
//                           SizedBox(height: r.getSpacing(4)),
//                           Text(
//                             'Independent analysis of material order flows across multiple view types.',
//                             style: TextStyle(
//                               fontSize: r.getFontSize(12),
//                               color: AppColors.textSecond,
//                               fontFamily: 'Poppins',
//                             ),
//                           ),
//                           SizedBox(height: r.getSpacing(16)),
//                           _donutCard(r),
//                           SizedBox(height: r.getSpacing(16)),
//                           _barCard(r),
//                           SizedBox(height: r.getSpacing(16)),
//                           _timelineCard(r),
//                           SizedBox(height: r.getSpacing(24)),
//                           _label('Material Arrival', r),
//                           SizedBox(height: r.getSpacing(12)),
//                           _arrivalDonut(r),
//                           SizedBox(height: r.getSpacing(16)),
//                           _intakeEfficiency(r),
//                           SizedBox(height: r.getSpacing(24)),
//                           _label('Project Details', r),
//                           SizedBox(height: r.getSpacing(12)),
//                           _projectDetails(r),
//                           SizedBox(height: r.getSpacing(32)),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//     );
//   }

//   // ──────────────────────────────────────────────────────────────────────────
//   // APP BAR
//   // ──────────────────────────────────────────────────────────────────────────
//   PreferredSizeWidget _appBar(ResponsiveHelper r) => AppBar(
//     backgroundColor: const Color(0xFF5B89FF),
//     elevation: 0,
//     leading: Builder(
//       builder: (ctx) => IconButton(
//         icon: Icon(Icons.menu, color: Colors.white, size: r.getIconSize(24)),
//         onPressed: () => Scaffold.of(ctx).openDrawer(),
//       ),
//     ),
//     title: BlocBuilder<OrganizationBloc, OrganizationState>(
//       builder: (context, state) {
//         Organization org = widget.organization;
//         if (state is OrganizationLoaded) {
//           org = state.organizations.firstWhere(
//             (o) => o.id == widget.organization.id,
//             orElse: () => widget.organization,
//           );
//         }
//         return Text(
//           org.name,
//           style: TextStyle(
//             fontSize: r.getFontSize(18),
//             fontWeight: FontWeight.w700,
//             color: Colors.white,
//             fontFamily: 'Poppins',
//           ),
//         );
//       },
//     ),
//     actions: [
//       Padding(
//         padding: EdgeInsets.only(right: r.getSpacing(12)),
//         child: GestureDetector(
//           onTap: () async {
//             final bloc = context.read<OrganizationBloc>();
//             await showDialog<bool>(
//               context: context,
//               barrierDismissible: false,
//               builder: (dc) => BlocProvider.value(
//                 value: bloc,
//                 child: EditOrganization(organization: widget.organization),
//               ),
//             );
//           },
//           child: Container(
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//             decoration: BoxDecoration(
//               color: Colors.white.withOpacity(0.2),
//               borderRadius: BorderRadius.circular(50),
//               border: Border.all(color: Colors.white.withOpacity(0.4)),
//             ),
//             child: Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Icon(Icons.edit, color: Colors.white, size: r.getIconSize(15)),
//                 SizedBox(width: r.getSpacing(4)),
//                 Text(
//                   'Edit',
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontWeight: FontWeight.w600,
//                     fontSize: r.getFontSize(12),
//                     fontFamily: 'Poppins',
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     ],
//   );

//   // ──────────────────────────────────────────────────────────────────────────
//   // GRADIENT HEADER
//   // ──────────────────────────────────────────────────────────────────────────
//   Widget _gradientHeader(ResponsiveHelper r) => Container(
//     decoration: const BoxDecoration(gradient: AppColors.gradient),
//     padding: EdgeInsets.fromLTRB(
//       r.getSpacing(16),
//       r.getSpacing(4),
//       r.getSpacing(16),
//       r.getSpacing(24),
//     ),
//     child: Column(
//       children: [
//         Row(
//           children: [
//             Container(
//               width: r.getIconContainerSize(52),
//               height: r.getIconContainerSize(52),
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.25),
//                 borderRadius: BorderRadius.circular(14),
//               ),
//               child: Icon(
//                 Icons.apartment,
//                 color: Colors.white,
//                 size: r.getIconSize(28),
//               ),
//             ),
//             SizedBox(width: r.getSpacing(14)),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     widget.organization.name,
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontSize: r.getFontSize(16),
//                       fontWeight: FontWeight.w700,
//                       fontFamily: 'Poppins',
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 10,
//                       vertical: 3,
//                     ),
//                     decoration: BoxDecoration(
//                       color: Colors.white.withOpacity(0.2),
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                     child: Text(
//                       widget.organization.type,
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontSize: r.getFontSize(11),
//                         fontWeight: FontWeight.w600,
//                         fontFamily: 'Poppins',
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//         SizedBox(height: r.getSpacing(14)),
//         _hRow(Icons.phone, widget.organization.phoneNumber, r),
//         SizedBox(height: r.getSpacing(6)),
//         _hRow(Icons.location_on, widget.organization.address, r),
//       ],
//     ),
//   );

//   Widget _hRow(IconData icon, String text, ResponsiveHelper r) => Row(
//     children: [
//       Icon(
//         icon,
//         color: Colors.white.withOpacity(0.85),
//         size: r.getIconSize(15),
//       ),
//       SizedBox(width: r.getSpacing(8)),
//       Expanded(
//         child: Text(
//           text,
//           style: TextStyle(
//             color: Colors.white.withOpacity(0.9),
//             fontSize: r.getFontSize(12),
//             fontFamily: 'Poppins',
//           ),
//           maxLines: 1,
//           overflow: TextOverflow.ellipsis,
//         ),
//       ),
//     ],
//   );

//   // ──────────────────────────────────────────────────────────────────────────
//   // SECTION LABEL
//   // ──────────────────────────────────────────────────────────────────────────
//   Widget _label(String text, ResponsiveHelper r) => Row(
//     children: [
//       Container(
//         width: 3,
//         height: 18,
//         decoration: BoxDecoration(
//           gradient: AppColors.gradient,
//           borderRadius: BorderRadius.circular(2),
//         ),
//       ),
//       SizedBox(width: r.getSpacing(8)),
//       Text(
//         text,
//         style: TextStyle(
//           fontSize: r.getFontSize(15),
//           fontWeight: FontWeight.w700,
//           color: AppColors.textPrimary,
//           fontFamily: 'Poppins',
//         ),
//       ),
//     ],
//   );

//   // ──────────────────────────────────────────────────────────────────────────
//   // STAT GRIDS
//   // ──────────────────────────────────────────────────────────────────────────
//   Widget _projectStatsGrid(ResponsiveHelper r) => _statsGrid([
//     _SI('PROJECTS', 'Total', '$_totalProjects', Icons.grid_view_rounded, [
//       const Color(0xFF5B89FF),
//       const Color(0xFF7BA3FF),
//     ]),
//     _SI(
//       'PROJECTS',
//       'Completed',
//       '$_completedProjects',
//       Icons.check_circle_outline,
//       [const Color(0xFF34C78A), const Color(0xFF5DD9A8)],
//     ),
//     _SI(
//       'PROJECTS',
//       'In-Progress',
//       '$_inProgressProjects',
//       Icons.autorenew_rounded,
//       [const Color(0xFF5BA8FF), const Color(0xFF82C4FF)],
//     ),
//     _SI(
//       'ARRIVAL',
//       'Pending Verify',
//       '$_pendingVerify',
//       Icons.warning_amber_rounded,
//       [const Color(0xFFFFB347), const Color(0xFFFFCC80)],
//     ),
//   ], r);

//   Widget _orderStatsGrid(ResponsiveHelper r) => _statsGrid([
//     _SI('ORDERS', 'Placed', '$_ordersSent', Icons.inventory_2_outlined, [
//       const Color(0xFF7C5BFF),
//       const Color(0xFFA47BFF),
//     ]),
//     _SI('PROCUREMENT', 'Synced', '$_procurementSynced', Icons.send_outlined, [
//       const Color(0xFF34C78A),
//       const Color(0xFF5DD9A8),
//     ]),
//     _SI(
//       'MATERIAL ARRIVAL',
//       'Arrival Rate',
//       '${_arrivalEfficiency.toStringAsFixed(1)}%',
//       Icons.local_shipping_outlined,
//       [const Color(0xFF5BA8FF), const Color(0xFF82C4FF)],
//     ),
//     _SI(
//       'MATERIAL ARRIVAL',
//       'Verify Rate',
//       '${_verificationRate.toStringAsFixed(1)}%',
//       Icons.verified_outlined,
//       [const Color(0xFF9C5BFF), const Color(0xFFB87BFF)],
//     ),
//   ], r);

//   Widget _statsGrid(List<_SI> items, ResponsiveHelper r) => GridView.count(
//     crossAxisCount: 2,
//     shrinkWrap: true,
//     physics: const NeverScrollableScrollPhysics(),
//     mainAxisSpacing: r.getSpacing(12),
//     crossAxisSpacing: r.getSpacing(12),
//     childAspectRatio: 1.65,
//     children: items.map((s) => _statCard(s, r)).toList(),
//   );

//   Widget _statCard(_SI s, ResponsiveHelper r) => Container(
//     decoration: BoxDecoration(
//       color: AppColors.bgSurface,
//       borderRadius: BorderRadius.circular(14),
//       border: Border(left: BorderSide(color: s.colors[0], width: 3)),
//       boxShadow: [
//         BoxShadow(
//           color: AppColors.accentBlue.withOpacity(0.07),
//           blurRadius: 10,
//           offset: const Offset(0, 3),
//         ),
//       ],
//     ),
//     padding: EdgeInsets.symmetric(
//       horizontal: r.getSpacing(12),
//       vertical: r.getSpacing(10),
//     ),
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Row(
//           children: [
//             Container(
//               width: 28,
//               height: 28,
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(colors: s.colors),
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Icon(s.icon, color: Colors.white, size: 14),
//             ),
//             SizedBox(width: r.getSpacing(6)),
//             Expanded(
//               child: Text(
//                 s.label,
//                 style: TextStyle(
//                   fontSize: r.getFontSize(9),
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.textMuted,
//                   letterSpacing: 0.5,
//                   fontFamily: 'Poppins',
//                 ),
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ),
//           ],
//         ),
//         SizedBox(height: r.getSpacing(5)),
//         Text(
//           s.sub,
//           style: TextStyle(
//             fontSize: r.getFontSize(11),
//             color: AppColors.textSecond,
//             fontFamily: 'Poppins',
//           ),
//         ),
//         Text(
//           s.value,
//           style: TextStyle(
//             fontSize: r.getFontSize(22),
//             fontWeight: FontWeight.w800,
//             color: AppColors.textPrimary,
//             fontFamily: 'Poppins',
//             height: 1.1,
//           ),
//         ),
//       ],
//     ),
//   );

//   // ──────────────────────────────────────────────────────────────────────────
//   // CHART CARD WRAPPER
//   // ──────────────────────────────────────────────────────────────────────────
//   Widget _chartCard({
//     required String title,
//     required Widget child,
//     required _DateFilter selected,
//     required void Function(_DateFilter) onFilter,
//     double height = 220,
//   }) {
//     final labels = {
//       _DateFilter.all: 'All',
//       _DateFilter.thirtyDays: '30D',
//       _DateFilter.month: 'Month',
//       _DateFilter.year: 'Year',
//     };
//     return Container(
//       decoration: BoxDecoration(
//         color: AppColors.bgSurface,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.accentBlue.withOpacity(0.07),
//             blurRadius: 12,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Padding(
//             padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
//             child: Row(
//               children: [
//                 Container(
//                   width: 3,
//                   height: 14,
//                   decoration: BoxDecoration(
//                     gradient: AppColors.gradient,
//                     borderRadius: BorderRadius.circular(2),
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 Expanded(
//                   child: Text(
//                     title,
//                     style: const TextStyle(
//                       fontSize: 12,
//                       fontWeight: FontWeight.w700,
//                       color: AppColors.textPrimary,
//                       fontFamily: 'Poppins',
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 10),
//           SingleChildScrollView(
//             scrollDirection: Axis.horizontal,
//             padding: const EdgeInsets.symmetric(horizontal: 16),
//             child: Row(
//               children: _DateFilter.values.map((f) {
//                 final active = f == selected;
//                 return GestureDetector(
//                   onTap: () => onFilter(f),
//                   child: Container(
//                     margin: const EdgeInsets.only(right: 6),
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 10,
//                       vertical: 4,
//                     ),
//                     decoration: BoxDecoration(
//                       gradient: active ? AppColors.gradient : null,
//                       color: active ? null : AppColors.bgItem,
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                     child: Text(
//                       labels[f]!,
//                       style: TextStyle(
//                         fontSize: 11,
//                         fontWeight: FontWeight.w600,
//                         color: active ? Colors.white : AppColors.textSecond,
//                         fontFamily: 'Poppins',
//                       ),
//                     ),
//                   ),
//                 );
//               }).toList(),
//             ),
//           ),
//           const SizedBox(height: 12),
//           SizedBox(height: height, child: child),
//           const SizedBox(height: 16),
//         ],
//       ),
//     );
//   }

//   // ──────────────────────────────────────────────────────────────────────────
//   // DONUT (order material)
//   // ──────────────────────────────────────────────────────────────────────────
//   Widget _donutCard(ResponsiveHelper r) {
//     final total = _ordersSent + _ordersCreated + _ordersDrafts;
//     return _chartCard(
//       title: 'ORDER MATERIAL',
//       selected: _orderFilter,
//       onFilter: _setOrderFilter,
//       height: 200,
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 16),
//         child: Row(
//           children: [
//             Expanded(
//               child: total == 0
//                   ? _noData(r)
//                   : PieChart(
//                       PieChartData(
//                         sectionsSpace: 3,
//                         centerSpaceRadius: 50,
//                         sections: [
//                           PieChartSectionData(
//                             value: _ordersSent.toDouble(),
//                             color: const Color(0xFF34C78A),
//                             title: '',
//                             radius: 26,
//                           ),
//                           PieChartSectionData(
//                             value: _ordersCreated.toDouble(),
//                             color: AppColors.accentBlue,
//                             title: '',
//                             radius: 26,
//                           ),
//                           PieChartSectionData(
//                             value: _ordersDrafts.toDouble(),
//                             color: const Color(0xFFFFB347),
//                             title: '',
//                             radius: 26,
//                           ),
//                         ],
//                       ),
//                     ),
//             ),
//             Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 _legend(const Color(0xFF34C78A), '$_ordersSent', 'SENT'),
//                 const SizedBox(height: 18),
//                 _legend(AppColors.accentBlue, '$_ordersCreated', 'CREATED'),
//                 const SizedBox(height: 18),
//                 _legend(const Color(0xFFFFB347), '$_ordersDrafts', 'DRAFTS'),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _legend(Color c, String val, String lbl) => Row(
//     children: [
//       Container(
//         width: 10,
//         height: 10,
//         decoration: BoxDecoration(color: c, shape: BoxShape.circle),
//       ),
//       const SizedBox(width: 8),
//       Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             val,
//             style: const TextStyle(
//               fontSize: 15,
//               fontWeight: FontWeight.w800,
//               color: AppColors.textPrimary,
//               fontFamily: 'Poppins',
//             ),
//           ),
//           Text(
//             lbl,
//             style: const TextStyle(
//               fontSize: 9,
//               fontWeight: FontWeight.w600,
//               color: AppColors.textMuted,
//               letterSpacing: 0.5,
//               fontFamily: 'Poppins',
//             ),
//           ),
//         ],
//       ),
//     ],
//   );

//   // ──────────────────────────────────────────────────────────────────────────
//   // BAR CHART
//   // ──────────────────────────────────────────────────────────────────────────
//   Widget _barCard(ResponsiveHelper r) => _chartCard(
//     title: 'ORDER MATERIAL (BAR)',
//     selected: _orderFilter,
//     onFilter: _setOrderFilter,
//     height: 200,
//     child: _orderLineData.isEmpty
//         ? _noData(r)
//         : Padding(
//             padding: const EdgeInsets.only(right: 16, left: 8, bottom: 8),
//             child: BarChart(
//               BarChartData(
//                 alignment: BarChartAlignment.spaceAround,
//                 maxY:
//                     _orderLineData.fold<double>(0, (p, d) {
//                       final m = [
//                         _f(d['sent']),
//                         _f(d['created']),
//                       ].reduce((a, b) => a > b ? a : b);
//                       return m > p ? m : p;
//                     }) *
//                     1.25,
//                 barTouchData: BarTouchData(enabled: false),
//                 gridData: FlGridData(
//                   show: true,
//                   drawVerticalLine: false,
//                   getDrawingHorizontalLine: (_) => FlLine(
//                     color: AppColors.accentBlue.withOpacity(0.08),
//                     strokeWidth: 1,
//                   ),
//                 ),
//                 borderData: FlBorderData(show: false),
//                 titlesData: FlTitlesData(
//                   leftTitles: AxisTitles(
//                     sideTitles: SideTitles(
//                       showTitles: true,
//                       reservedSize: 28,
//                       getTitlesWidget: (v, _) => Text(
//                         '${v.toInt()}',
//                         style: const TextStyle(
//                           fontSize: 9,
//                           color: AppColors.textMuted,
//                           fontFamily: 'Poppins',
//                         ),
//                       ),
//                     ),
//                   ),
//                   bottomTitles: AxisTitles(
//                     sideTitles: SideTitles(
//                       showTitles: true,
//                       getTitlesWidget: (v, _) {
//                         final i = v.toInt();
//                         if (i < 0 || i >= _orderLineData.length)
//                           return const SizedBox();
//                         final lbl =
//                             (_orderLineData[i]['label'] ??
//                                     _orderLineData[i]['month'] ??
//                                     '')
//                                 .toString();
//                         return Text(
//                           lbl.length > 3 ? lbl.substring(0, 3) : lbl,
//                           style: const TextStyle(
//                             fontSize: 9,
//                             color: AppColors.textMuted,
//                             fontFamily: 'Poppins',
//                           ),
//                         );
//                       },
//                     ),
//                   ),
//                   rightTitles: AxisTitles(
//                     sideTitles: SideTitles(showTitles: false),
//                   ),
//                   topTitles: AxisTitles(
//                     sideTitles: SideTitles(showTitles: false),
//                   ),
//                 ),
//                 barGroups: List.generate(_orderLineData.length, (i) {
//                   final d = _orderLineData[i];
//                   return BarChartGroupData(
//                     x: i,
//                     barRods: [
//                       BarChartRodData(
//                         toY: _f(d['sent']),
//                         color: const Color(0xFF34C78A),
//                         width: 8,
//                         borderRadius: const BorderRadius.vertical(
//                           top: Radius.circular(4),
//                         ),
//                       ),
//                       BarChartRodData(
//                         toY: _f(d['created']),
//                         color: AppColors.accentBlue,
//                         width: 8,
//                         borderRadius: const BorderRadius.vertical(
//                           top: Radius.circular(4),
//                         ),
//                       ),
//                     ],
//                   );
//                 }),
//               ),
//             ),
//           ),
//   );

//   // ──────────────────────────────────────────────────────────────────────────
//   // TIMELINE LINE CHART
//   // ──────────────────────────────────────────────────────────────────────────
//   Widget _timelineCard(ResponsiveHelper r) {
//     List<FlSpot> sentS = [], createdS = [], draftS = [];
//     for (int i = 0; i < _orderLineData.length; i++) {
//       final d = _orderLineData[i];
//       sentS.add(FlSpot(i.toDouble(), _f(d['sent'])));
//       createdS.add(FlSpot(i.toDouble(), _f(d['created'])));
//       draftS.add(FlSpot(i.toDouble(), _f(d['drafts'])));
//     }
//     return _chartCard(
//       title: 'ORDER MATERIAL (TIMELINE)',
//       selected: _orderFilter,
//       onFilter: _setOrderFilter,
//       height: 220,
//       child: _orderLineData.isEmpty
//           ? _noData(r)
//           : Padding(
//               padding: const EdgeInsets.only(right: 16, left: 8, bottom: 8),
//               child: LineChart(
//                 LineChartData(
//                   gridData: FlGridData(
//                     show: true,
//                     drawVerticalLine: false,
//                     getDrawingHorizontalLine: (_) => FlLine(
//                       color: AppColors.accentBlue.withOpacity(0.08),
//                       strokeWidth: 1,
//                     ),
//                   ),
//                   borderData: FlBorderData(show: false),
//                   titlesData: FlTitlesData(
//                     leftTitles: AxisTitles(
//                       sideTitles: SideTitles(
//                         showTitles: true,
//                         reservedSize: 28,
//                         getTitlesWidget: (v, _) => Text(
//                           '${v.toInt()}',
//                           style: const TextStyle(
//                             fontSize: 9,
//                             color: AppColors.textMuted,
//                             fontFamily: 'Poppins',
//                           ),
//                         ),
//                       ),
//                     ),
//                     bottomTitles: AxisTitles(
//                       sideTitles: SideTitles(
//                         showTitles: true,
//                         getTitlesWidget: (v, _) {
//                           final i = v.toInt();
//                           if (i < 0 || i >= _orderLineData.length)
//                             return const SizedBox();
//                           final lbl =
//                               (_orderLineData[i]['label'] ??
//                                       _orderLineData[i]['month'] ??
//                                       '')
//                                   .toString();
//                           return Text(
//                             lbl.length > 3 ? lbl.substring(0, 3) : lbl,
//                             style: const TextStyle(
//                               fontSize: 9,
//                               color: AppColors.textMuted,
//                               fontFamily: 'Poppins',
//                             ),
//                           );
//                         },
//                       ),
//                     ),
//                     rightTitles: AxisTitles(
//                       sideTitles: SideTitles(showTitles: false),
//                     ),
//                     topTitles: AxisTitles(
//                       sideTitles: SideTitles(showTitles: false),
//                     ),
//                   ),
//                   lineBarsData: [
//                     _line(sentS, const Color(0xFF34C78A)),
//                     _line(createdS, AppColors.accentBlue),
//                     _line(draftS, const Color(0xFFFFB347)),
//                   ],
//                 ),
//               ),
//             ),
//     );
//   }

//   LineChartBarData _line(List<FlSpot> spots, Color color) => LineChartBarData(
//     spots: spots,
//     isCurved: true,
//     color: color,
//     barWidth: 2.5,
//     dotData: FlDotData(
//       show: true,
//       getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
//         radius: 3,
//         color: color,
//         strokeWidth: 1.5,
//         strokeColor: Colors.white,
//       ),
//     ),
//     belowBarData: BarAreaData(show: true, color: color.withOpacity(0.07)),
//   );

//   // ──────────────────────────────────────────────────────────────────────────
//   // ARRIVAL DONUT
//   // ──────────────────────────────────────────────────────────────────────────
//   Widget _arrivalDonut(ResponsiveHelper r) => _chartCard(
//     title: 'ARRIVAL VS VERIFICATION (%)',
//     selected: _arrivalFilter,
//     onFilter: _setArrivalFilter,
//     height: 220,
//     child: Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16),
//       child: Row(
//         children: [
//           Expanded(
//             child: PieChart(
//               PieChartData(
//                 sectionsSpace: 3,
//                 centerSpaceRadius: 50,
//                 sections: [
//                   PieChartSectionData(
//                     value: _arrivalEfficiency,
//                     color: AppColors.accentBlue,
//                     title: '',
//                     radius: 26,
//                   ),
//                   PieChartSectionData(
//                     value: _verificationRate,
//                     color: const Color(0xFF34C78A),
//                     title: '',
//                     radius: 26,
//                   ),
//                   if ((100 - _arrivalEfficiency - _verificationRate) > 0)
//                     PieChartSectionData(
//                       value: 100 - _arrivalEfficiency - _verificationRate,
//                       color: AppColors.bgItem,
//                       title: '',
//                       radius: 26,
//                     ),
//                 ],
//               ),
//             ),
//           ),
//           Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _rateCol(
//                 AppColors.accentBlue,
//                 '${_arrivalEfficiency.toStringAsFixed(1)}%',
//                 'ARRIVAL RATE',
//               ),
//               const SizedBox(height: 20),
//               _rateCol(
//                 const Color(0xFF34C78A),
//                 '${_verificationRate.toStringAsFixed(1)}%',
//                 'VERIFIED RATE',
//               ),
//             ],
//           ),
//         ],
//       ),
//     ),
//   );

//   Widget _rateCol(Color c, String pct, String lbl) => Column(
//     crossAxisAlignment: CrossAxisAlignment.start,
//     children: [
//       Row(
//         children: [
//           Container(
//             width: 10,
//             height: 10,
//             decoration: BoxDecoration(color: c, shape: BoxShape.circle),
//           ),
//           const SizedBox(width: 6),
//           Text(
//             lbl,
//             style: const TextStyle(
//               fontSize: 9,
//               fontWeight: FontWeight.w700,
//               color: AppColors.textMuted,
//               letterSpacing: 0.5,
//               fontFamily: 'Poppins',
//             ),
//           ),
//         ],
//       ),
//       const SizedBox(height: 4),
//       Text(
//         pct,
//         style: TextStyle(
//           fontSize: 20,
//           fontWeight: FontWeight.w800,
//           color: c,
//           fontFamily: 'Poppins',
//         ),
//       ),
//     ],
//   );

//   // ──────────────────────────────────────────────────────────────────────────
//   // INTAKE EFFICIENCY
//   // ──────────────────────────────────────────────────────────────────────────
//   Widget _intakeEfficiency(ResponsiveHelper r) => Container(
//     padding: const EdgeInsets.all(16),
//     decoration: BoxDecoration(
//       color: AppColors.bgSurface,
//       borderRadius: BorderRadius.circular(16),
//       boxShadow: [
//         BoxShadow(
//           color: AppColors.accentBlue.withOpacity(0.07),
//           blurRadius: 12,
//           offset: const Offset(0, 4),
//         ),
//       ],
//     ),
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             Container(
//               width: 3,
//               height: 14,
//               decoration: BoxDecoration(
//                 gradient: AppColors.gradient,
//                 borderRadius: BorderRadius.circular(2),
//               ),
//             ),
//             const SizedBox(width: 8),
//             const Text(
//               'INTAKE EFFICIENCY (%)',
//               style: TextStyle(
//                 fontSize: 12,
//                 fontWeight: FontWeight.w700,
//                 color: AppColors.textPrimary,
//                 fontFamily: 'Poppins',
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 20),
//         _effBar(
//           'ARRIVAL EFFICIENCY',
//           _arrivalEfficiency / 100,
//           AppColors.accentBlue,
//           r,
//         ),
//         const SizedBox(height: 16),
//         _effBar(
//           'VERIFICATION RATE',
//           _verificationRate / 100,
//           const Color(0xFF34C78A),
//           r,
//         ),
//       ],
//     ),
//   );

//   Widget _effBar(String lbl, double frac, Color color, ResponsiveHelper r) =>
//       Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 lbl,
//                 style: TextStyle(
//                   fontSize: r.getFontSize(11),
//                   fontWeight: FontWeight.w600,
//                   color: color,
//                   fontFamily: 'Poppins',
//                 ),
//               ),
//               Text(
//                 '${(frac * 100).toStringAsFixed(1)}%',
//                 style: TextStyle(
//                   fontSize: r.getFontSize(11),
//                   fontWeight: FontWeight.w700,
//                   color: AppColors.textPrimary,
//                   fontFamily: 'Poppins',
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 6),
//           ClipRRect(
//             borderRadius: BorderRadius.circular(4),
//             child: LinearProgressIndicator(
//               value: frac.clamp(0.0, 1.0),
//               minHeight: 8,
//               backgroundColor: AppColors.bgItem,
//               valueColor: AlwaysStoppedAnimation<Color>(color),
//             ),
//           ),
//         ],
//       );

//   // ──────────────────────────────────────────────────────────────────────────
//   // PROJECT DETAILS LIST
//   // ──────────────────────────────────────────────────────────────────────────
//   Widget _projectDetails(ResponsiveHelper r) {
//     const tabs = ['ALL', 'IN PROGRESS', 'COMPLETED', 'NOT STARTED'];
//     return StatefulBuilder(
//       builder: (_, setLocal) {
//         final filtered = _projects.where((p) {
//           if (_projectFilter == 'ALL') return true;
//           final st = (p['status'] ?? '').toString().toUpperCase();
//           if (_projectFilter == 'IN PROGRESS')
//             return st.contains('PROGRESS') || st == 'ACTIVE';
//           if (_projectFilter == 'COMPLETED')
//             return st == 'COMPLETED' || st == 'DONE';
//           if (_projectFilter == 'NOT STARTED')
//             return st == 'NOT STARTED' || st == 'PENDING';
//           return true;
//         }).toList();

//         return Container(
//           decoration: BoxDecoration(
//             color: AppColors.bgSurface,
//             borderRadius: BorderRadius.circular(16),
//             boxShadow: [
//               BoxShadow(
//                 color: AppColors.accentBlue.withOpacity(0.07),
//                 blurRadius: 12,
//                 offset: const Offset(0, 4),
//               ),
//             ],
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Padding(
//                 padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Row(
//                       children: [
//                         Container(
//                           width: 3,
//                           height: 14,
//                           decoration: BoxDecoration(
//                             gradient: AppColors.gradient,
//                             borderRadius: BorderRadius.circular(2),
//                           ),
//                         ),
//                         const SizedBox(width: 8),
//                         const Text(
//                           'Project Progress',
//                           style: TextStyle(
//                             fontSize: 14,
//                             fontWeight: FontWeight.w700,
//                             color: AppColors.textPrimary,
//                             fontFamily: 'Poppins',
//                           ),
//                         ),
//                       ],
//                     ),
//                     Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 10,
//                         vertical: 4,
//                       ),
//                       decoration: BoxDecoration(
//                         gradient: AppColors.gradient,
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                       child: Text(
//                         '$_totalProjects',
//                         style: const TextStyle(
//                           fontSize: 12,
//                           fontWeight: FontWeight.w700,
//                           color: Colors.white,
//                           fontFamily: 'Poppins',
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 12),
//               SingleChildScrollView(
//                 scrollDirection: Axis.horizontal,
//                 padding: const EdgeInsets.symmetric(horizontal: 16),
//                 child: Row(
//                   children: tabs.map((t) {
//                     final active = t == _projectFilter;
//                     return GestureDetector(
//                       onTap: () => setState(() => _projectFilter = t),
//                       child: Container(
//                         margin: const EdgeInsets.only(right: 8),
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 12,
//                           vertical: 6,
//                         ),
//                         decoration: BoxDecoration(
//                           gradient: active ? AppColors.gradient : null,
//                           color: active ? null : AppColors.bgItem,
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: Text(
//                           t,
//                           style: TextStyle(
//                             fontSize: 11,
//                             fontWeight: FontWeight.w600,
//                             color: active ? Colors.white : AppColors.textSecond,
//                             fontFamily: 'Poppins',
//                           ),
//                         ),
//                       ),
//                     );
//                   }).toList(),
//                 ),
//               ),
//               const SizedBox(height: 12),
//               ...filtered.map((p) => _projRow(p, r)),
//               if (_projects.isNotEmpty) ...[
//                 const Divider(height: 1, color: AppColors.bgItem),
//                 _overallCompletion(r),
//               ],
//               const SizedBox(height: 8),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   Widget _projRow(Map<String, dynamic> p, ResponsiveHelper r) {
//     final name = p['name'] ?? p['projectName'] ?? 'Unnamed';
//     final status = (p['status'] ?? 'NOT STARTED').toString().toUpperCase();
//     final pct = _f(
//       p['completion'] ?? p['completionPercentage'] ?? p['progress'] ?? 0,
//     );

//     Color sc;
//     String sl;
//     if (status == 'DONE' || status == 'COMPLETED') {
//       sc = const Color(0xFF34C78A);
//       sl = 'DONE';
//     } else if (status == 'ACTIVE' || status.contains('PROG')) {
//       sc = AppColors.accentBlue;
//       sl = 'ACTIVE';
//     } else {
//       sc = AppColors.textMuted;
//       sl = 'NOT STARTED';
//     }

//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Expanded(
//                 child: Text(
//                   name,
//                   style: TextStyle(
//                     fontSize: r.getFontSize(13),
//                     fontWeight: FontWeight.w600,
//                     color: AppColors.textPrimary,
//                     fontFamily: 'Poppins',
//                   ),
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ),
//               Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
//                 decoration: BoxDecoration(
//                   color: sc.withOpacity(0.12),
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Text(
//                   sl,
//                   style: TextStyle(
//                     fontSize: 10,
//                     fontWeight: FontWeight.w700,
//                     color: sc,
//                     fontFamily: 'Poppins',
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 6),
//           Row(
//             children: [
//               Expanded(
//                 child: ClipRRect(
//                   borderRadius: BorderRadius.circular(4),
//                   child: LinearProgressIndicator(
//                     value: (pct / 100).clamp(0.0, 1.0),
//                     minHeight: 6,
//                     backgroundColor: AppColors.bgItem,
//                     valueColor: AlwaysStoppedAnimation<Color>(sc),
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Text(
//                 '${pct.toStringAsFixed(0)}%',
//                 style: TextStyle(
//                   fontSize: r.getFontSize(11),
//                   color: AppColors.textSecond,
//                   fontFamily: 'Poppins',
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _overallCompletion(ResponsiveHelper r) {
//     final avg = _projects.isEmpty
//         ? 0.0
//         : _projects.fold<double>(
//                 0,
//                 (a, p) =>
//                     a +
//                     _f(
//                       p['completion'] ??
//                           p['completionPercentage'] ??
//                           p['progress'] ??
//                           0,
//                     ),
//               ) /
//               _projects.length;
//     final notStarted =
//         (_totalProjects - _completedProjects - _inProgressProjects).clamp(
//           0,
//           9999,
//         );

//     return Padding(
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               const Text(
//                 "Project's Overall Completion",
//                 style: TextStyle(
//                   fontSize: 13,
//                   fontWeight: FontWeight.w700,
//                   color: AppColors.textPrimary,
//                   fontFamily: 'Poppins',
//                 ),
//               ),
//               ShaderMask(
//                 shaderCallback: (b) => AppColors.gradient.createShader(b),
//                 child: Text(
//                   'Avg ${avg.toStringAsFixed(1)}%',
//                   style: const TextStyle(
//                     fontSize: 13,
//                     fontWeight: FontWeight.w800,
//                     color: Colors.white,
//                     fontFamily: 'Poppins',
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 10),
//           ClipRRect(
//             borderRadius: BorderRadius.circular(6),
//             child: SizedBox(
//               height: 12,
//               child: Row(
//                 children: [
//                   if (_completedProjects > 0)
//                     Flexible(
//                       flex: _completedProjects,
//                       child: Container(color: const Color(0xFF34C78A)),
//                     ),
//                   if (_inProgressProjects > 0)
//                     Flexible(
//                       flex: _inProgressProjects,
//                       child: Container(color: AppColors.accentBlue),
//                     ),
//                   if (notStarted > 0)
//                     Flexible(
//                       flex: notStarted,
//                       child: Container(color: AppColors.bgItem),
//                     ),
//                 ],
//               ),
//             ),
//           ),
//           const SizedBox(height: 10),
//           Wrap(
//             spacing: 12,
//             runSpacing: 4,
//             children: [
//               _dotLabel(
//                 const Color(0xFF34C78A),
//                 'Completed $_completedProjects',
//               ),
//               _dotLabel(
//                 AppColors.accentBlue,
//                 'In Progress $_inProgressProjects',
//               ),
//               _dotLabel(AppColors.bgItem, 'Not Started $notStarted'),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _dotLabel(Color c, String t) => Row(
//     mainAxisSize: MainAxisSize.min,
//     children: [
//       Container(
//         width: 8,
//         height: 8,
//         decoration: BoxDecoration(
//           color: c,
//           shape: BoxShape.circle,
//           border: Border.all(color: AppColors.textMuted.withOpacity(0.3)),
//         ),
//       ),
//       const SizedBox(width: 4),
//       Text(
//         t,
//         style: const TextStyle(
//           fontSize: 11,
//           color: AppColors.textSecond,
//           fontFamily: 'Poppins',
//         ),
//       ),
//     ],
//   );

//   // ──────────────────────────────────────────────────────────────────────────
//   // ERROR / NO DATA
//   // ──────────────────────────────────────────────────────────────────────────
//   Widget _noData(ResponsiveHelper r) => Center(
//     child: Text(
//       'No data',
//       style: TextStyle(
//         color: AppColors.textMuted,
//         fontFamily: 'Poppins',
//         fontSize: r.getFontSize(13),
//       ),
//     ),
//   );

//   Widget _errView() => Center(
//     child: Padding(
//       padding: const EdgeInsets.all(24),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(Icons.error_outline, size: 48, color: Colors.red.shade300),
//           const SizedBox(height: 16),
//           Text(
//             _error ?? 'Something went wrong',
//             textAlign: TextAlign.center,
//             style: const TextStyle(
//               color: AppColors.textSecond,
//               fontFamily: 'Poppins',
//             ),
//           ),
//           const SizedBox(height: 20),
//           GestureDetector(
//             onTap: () => _loadAll(),
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//               decoration: BoxDecoration(
//                 gradient: AppColors.gradient,
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: const Text(
//                 'Retry',
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontWeight: FontWeight.w700,
//                   fontFamily: 'Poppins',
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     ),
//   );
// }

// // ── stat item data class ──────────────────────────────────────────────────
// class _SI {
//   final String label, sub, value;
//   final IconData icon;
//   final List<Color> colors;
//   const _SI(this.label, this.sub, this.value, this.icon, this.colors);
// }
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:fl_chart/fl_chart.dart';

// import 'package:vertical_living/bloc/organization/organization_bloc.dart';
// import 'package:vertical_living/bloc/organization/organization_state.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/widgets/oragnization_drawer.dart';
// import 'package:vertical_living/services/dashboard_report_service.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';

// enum _DateFilter { all, thirtyDays, month, year }

// // gradient end stop — the only extra constant, taken directly from AppColors.gradient
// const _blueLight = Color(0xFFA4B9FF);

// class OrganizationDetailsPage extends StatefulWidget {
//   final Organization organization;
//   final UserRole userRole;

//   const OrganizationDetailsPage({
//     Key? key,
//     required this.organization,
//     required this.userRole,
//   }) : super(key: key);

//   @override
//   State<OrganizationDetailsPage> createState() =>
//       _OrganizationDetailsPageState();
// }

// class _OrganizationDetailsPageState extends State<OrganizationDetailsPage> {
//   bool _loading = true;
//   String? _error;

//   late final DashboardReportService _svc;

//   int _totalProjects = 0;
//   int _completedProjects = 0;
//   int _inProgressProjects = 0;
//   int _notStartedProjects = 0;
//   double _avgCompletionRate = 0;
//   int _pendingVerify = 0;
//   List<Map<String, dynamic>> _projects = [];

//   int _ordersPlaced = 0;
//   int _procurementSent = 0;
//   int _procurementPending = 0;

//   double _arrivalEfficiency = 0;
//   double _verificationRate = 0;

//   List<Map<String, dynamic>> _orderLineData = [];
//   List<Map<String, dynamic>> _arrivalLineData = [];

//   _DateFilter _orderFilter = _DateFilter.all;
//   _DateFilter _arrivalFilter = _DateFilter.all;
//   String _projectFilter = 'ALL';

//   @override
//   void initState() {
//     super.initState();
//     _svc = DashboardReportService(ApiService.dio);
//     _loadAll();
//   }

//   Future<void> _loadAll({String? startDate, String? endDate}) async {
//     setState(() {
//       _loading = true;
//       _error = null;
//     });
//     try {
//       final orgId = widget.organization.id;
//       final results = await Future.wait([
//         _svc.getProjectsReport(organizationId: orgId),
//         _svc.getOrderMaterialSummary(
//           organizationId: orgId,
//           startDate: startDate,
//           endDate: endDate,
//         ),
//         _svc.getMaterialArrivalSummary(
//           organizationId: orgId,
//           startDate: startDate,
//           endDate: endDate,
//         ),
//         _svc.getOrderMaterialLineChart(
//           organizationId: orgId,
//           startDate: startDate,
//           endDate: endDate,
//         ),
//         _svc.getMaterialArrivalLineChart(
//           organizationId: orgId,
//           startDate: startDate,
//           endDate: endDate,
//         ),
//       ]);
//       _parseProjects(results[0]);
//       _parseOrderSummary(results[1]);
//       _parseArrivalSummary(results[2]);
//       _parseOrderLine(results[3]);
//       _parseArrivalLine(results[4]);
//       setState(() => _loading = false);
//     } catch (e, st) {
//       debugPrint('_loadAll ERROR: $e\n$st');
//       setState(() {
//         _loading = false;
//         _error = e.toString();
//       });
//     }
//   }

//   void _parseProjects(Map<String, dynamic> d) {
//     final data = d['data'] as Map<String, dynamic>? ?? {};
//     final s = data['summary'] as Map<String, dynamic>? ?? {};
//     _totalProjects = _i(s['totalProjects']);
//     _completedProjects = _i(s['completedProjects']);
//     _inProgressProjects = _i(s['inProgressProjects']);
//     _notStartedProjects = _i(s['notStartedProjects']);
//     _avgCompletionRate = _f(s['avgCompletionRate']);
//     final raw = data['projects'];
//     _projects = raw is List ? List<Map<String, dynamic>>.from(raw) : [];
//   }

//   void _parseOrderSummary(Map<String, dynamic> d) {
//     final data = d['data'] as Map<String, dynamic>? ?? {};
//     final s = data['summary'] as Map<String, dynamic>? ?? {};
//     final ps = data['procurementStatus'] as Map<String, dynamic>? ?? {};
//     _ordersPlaced = _i(s['totalPlacedCount']);
//     _procurementSent = _i(ps['sent']);
//     _procurementPending = _i(ps['pending']);
//   }

//   void _parseArrivalSummary(Map<String, dynamic> d) {
//     final data = d['data'] as Map<String, dynamic>? ?? {};
//     _arrivalEfficiency = _f(data['arrivalEfficiency']);
//     _verificationRate = _f(data['verificationRate']);
//     _pendingVerify = _i(data['pendingVerification']);
//   }

//   void _parseOrderLine(Map<String, dynamic> d) {
//     final raw = d['data'];
//     _orderLineData = raw is List ? List<Map<String, dynamic>>.from(raw) : [];
//   }

//   void _parseArrivalLine(Map<String, dynamic> d) {
//     final raw = d['data'];
//     _arrivalLineData = raw is List ? List<Map<String, dynamic>>.from(raw) : [];
//   }

//   int _i(dynamic v) =>
//       v == null ? 0 : (v is int ? v : int.tryParse(v.toString()) ?? 0);
//   double _f(dynamic v) => v == null
//       ? 0.0
//       : (v is double ? v : double.tryParse(v.toString()) ?? 0.0);

//   ({String? start, String? end}) _dates(_DateFilter f) {
//     final now = DateTime.now();
//     switch (f) {
//       case _DateFilter.thirtyDays:
//         return (
//           start: now.subtract(const Duration(days: 30)).toIso8601String(),
//           end: now.toIso8601String(),
//         );
//       case _DateFilter.month:
//         return (
//           start: DateTime(now.year, now.month, 1).toIso8601String(),
//           end: now.toIso8601String(),
//         );
//       case _DateFilter.year:
//         return (
//           start: DateTime(now.year, 1, 1).toIso8601String(),
//           end: now.toIso8601String(),
//         );
//       default:
//         return (start: null, end: null);
//     }
//   }

//   void _setOrderFilter(_DateFilter f) {
//     setState(() => _orderFilter = f);
//     final d = _dates(f);
//     _loadAll(startDate: d.start, endDate: d.end);
//   }

//   void _setArrivalFilter(_DateFilter f) {
//     setState(() => _arrivalFilter = f);
//     final d = _dates(f);
//     _loadAll(startDate: d.start, endDate: d.end);
//   }

//   // ──────────────────────────────────────────────────────────────────────────
//   // BUILD
//   // ──────────────────────────────────────────────────────────────────────────
//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);
//     return Scaffold(
//       backgroundColor: AppColors.bgMain,
//       appBar: _appBar(r),
//       drawer: OrganizationrolesDrawer(
//         currentRole: widget.userRole,
//         onRoleSelected: (_) {},
//         organization: widget.organization.copyWith(staff: []),
//       ),
//       body: _loading
//           ? const Center(
//               child: CircularProgressIndicator(color: AppColors.accentBlue),
//             )
//           : _error != null
//           ? _errView()
//           : RefreshIndicator(
//               color: AppColors.accentBlue,
//               onRefresh: () => _loadAll(),
//               child: SingleChildScrollView(
//                 physics: const AlwaysScrollableScrollPhysics(),
//                 child: Padding(
//                   padding: EdgeInsets.all(r.getSpacing(16)),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       _label('Project Overview', r),
//                       SizedBox(height: r.getSpacing(12)),
//                       _projectStatsGrid(r),
//                       SizedBox(height: r.getSpacing(24)),
//                       _label('Ordering & Material Arrival', r),
//                       SizedBox(height: r.getSpacing(12)),
//                       _orderStatsGrid(r),
//                       SizedBox(height: r.getSpacing(24)),
//                       _label('Analytics', r),
//                       SizedBox(height: r.getSpacing(4)),
//                       Text(
//                         'Independent analysis of material order flows across multiple view types.',
//                         style: TextStyle(
//                           fontSize: r.getFontSize(12),
//                           color: AppColors.textSecond,
//                           fontFamily: 'Poppins',
//                         ),
//                       ),
//                       SizedBox(height: r.getSpacing(16)),
//                       _donutCard(r),
//                       SizedBox(height: r.getSpacing(16)),
//                       _barCard(r),
//                       SizedBox(height: r.getSpacing(16)),
//                       _timelineCard(r),
//                       SizedBox(height: r.getSpacing(24)),
//                       _label('Material Arrival', r),
//                       SizedBox(height: r.getSpacing(12)),
//                       _arrivalDonut(r),
//                       SizedBox(height: r.getSpacing(16)),
//                       _intakeEfficiency(r),
//                       SizedBox(height: r.getSpacing(24)),
//                       _label('Project Details', r),
//                       SizedBox(height: r.getSpacing(12)),
//                       _projectDetails(r),
//                       SizedBox(height: r.getSpacing(32)),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//     );
//   }

//   // ──────────────────────────────────────────────────────────────────────────
//   // APP BAR — menu only, no edit button, no title
//   // ──────────────────────────────────────────────────────────────────────────
//   PreferredSizeWidget _appBar(ResponsiveHelper r) => PreferredSize(
//     preferredSize: const Size.fromHeight(kToolbarHeight),
//     child: Container(
//       decoration: const BoxDecoration(gradient: AppColors.gradient),
//       child: AppBar(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         leading: Builder(
//           builder: (ctx) => IconButton(
//             icon: Icon(
//               Icons.menu,
//               color: Colors.white,
//               size: r.getIconSize(24),
//             ),
//             onPressed: () => Scaffold.of(ctx).openDrawer(),
//           ),
//         ),
//         title: BlocBuilder<OrganizationBloc, OrganizationState>(
//           builder: (context, state) {
//             Organization org = widget.organization;
//             if (state is OrganizationLoaded) {
//               org = state.organizations.firstWhere(
//                 (o) => o.id == widget.organization.id,
//                 orElse: () => widget.organization,
//               );
//             }
//             return Text(
//               org.name,
//               style: TextStyle(
//                 fontSize: r.getFontSize(18),
//                 fontWeight: FontWeight.w700,
//                 color: Colors.white,
//                 fontFamily: 'Poppins',
//               ),
//             );
//           },
//         ),
//       ),
//     ),
//   ); // ──────────────────────────────────────────────────────────────────────────
//   // SECTION LABEL
//   // ──────────────────────────────────────────────────────────────────────────
//   Widget _label(String text, ResponsiveHelper r) => Row(
//     children: [
//       Container(
//         width: 3,
//         height: 18,
//         decoration: BoxDecoration(
//           gradient: AppColors.gradient,
//           borderRadius: BorderRadius.circular(2),
//         ),
//       ),
//       SizedBox(width: r.getSpacing(8)),
//       Text(
//         text,
//         style: TextStyle(
//           fontSize: r.getFontSize(15),
//           fontWeight: FontWeight.w700,
//           color: AppColors.textPrimary,
//           fontFamily: 'Poppins',
//         ),
//       ),
//     ],
//   );

//   // ──────────────────────────────────────────────────────────────────────────
//   // STAT GRIDS
//   // ──────────────────────────────────────────────────────────────────────────
//   Widget _projectStatsGrid(ResponsiveHelper r) => _statsGrid([
//     _SI('PROJECTS', 'Total', '$_totalProjects', Icons.grid_view_rounded),
//     _SI(
//       'PROJECTS',
//       'Completed',
//       '$_completedProjects',
//       Icons.check_circle_outline,
//     ),
//     _SI(
//       'PROJECTS',
//       'In-Progress',
//       '$_inProgressProjects',
//       Icons.autorenew_rounded,
//     ),
//     _SI(
//       'ARRIVAL',
//       'Pending Verify',
//       '$_pendingVerify',
//       Icons.warning_amber_rounded,
//     ),
//   ], r);

//   Widget _orderStatsGrid(ResponsiveHelper r) => _statsGrid([
//     _SI('ORDERS', 'Placed', '$_ordersPlaced', Icons.inventory_2_outlined),
//     _SI('PROCURE', 'Sent', '$_procurementSent', Icons.send_outlined),
//     _SI(
//       'MATERIAL',
//       'Arrival Rate',
//       '${_arrivalEfficiency.toStringAsFixed(1)}%',
//       Icons.local_shipping_outlined,
//     ),
//     _SI(
//       'MATERIAL',
//       'Verify Rate',
//       '${_verificationRate.toStringAsFixed(1)}%',
//       Icons.verified_outlined,
//     ),
//   ], r);

//   Widget _statsGrid(List<_SI> items, ResponsiveHelper r) => GridView.count(
//     crossAxisCount: 2,
//     shrinkWrap: true,
//     physics: const NeverScrollableScrollPhysics(),
//     mainAxisSpacing: r.getSpacing(12),
//     crossAxisSpacing: r.getSpacing(12),
//     childAspectRatio: 1.65,
//     children: items.map((s) => _statCard(s, r)).toList(),
//   );

//   Widget _statCard(_SI s, ResponsiveHelper r) => Container(
//     decoration: BoxDecoration(
//       color: AppColors.bgSurface,
//       borderRadius: BorderRadius.circular(14),
//       border: Border(
//         left: const BorderSide(color: AppColors.accentBlue, width: 3),
//       ),
//       boxShadow: [
//         BoxShadow(
//           color: AppColors.accentBlue.withOpacity(0.06),
//           blurRadius: 10,
//           offset: const Offset(0, 3),
//         ),
//       ],
//     ),
//     padding: EdgeInsets.symmetric(
//       horizontal: r.getSpacing(12),
//       vertical: r.getSpacing(10),
//     ),
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Row(
//           children: [
//             Container(
//               width: 28,
//               height: 28,
//               decoration: BoxDecoration(
//                 gradient: AppColors.gradient,
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Icon(s.icon, color: Colors.white, size: 14),
//             ),
//             SizedBox(width: r.getSpacing(6)),
//             Expanded(
//               child: Text(
//                 s.label,
//                 style: TextStyle(
//                   fontSize: r.getFontSize(9),
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.textMuted,
//                   letterSpacing: 0.5,
//                   fontFamily: 'Poppins',
//                 ),
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ),
//           ],
//         ),
//         SizedBox(height: r.getSpacing(5)),
//         Text(
//           s.sub,
//           style: TextStyle(
//             fontSize: r.getFontSize(11),
//             color: AppColors.textSecond,
//             fontFamily: 'Poppins',
//           ),
//         ),
//         Text(
//           s.value,
//           style: TextStyle(
//             fontSize: r.getFontSize(22),
//             fontWeight: FontWeight.w800,
//             color: AppColors.textPrimary,
//             fontFamily: 'Poppins',
//             height: 1.1,
//           ),
//         ),
//       ],
//     ),
//   );

//   // ──────────────────────────────────────────────────────────────────────────
//   // CHART CARD WRAPPER
//   // ──────────────────────────────────────────────────────────────────────────
//   Widget _chartCard({
//     required String title,
//     required Widget child,
//     required _DateFilter selected,
//     required void Function(_DateFilter) onFilter,
//     double height = 220,
//   }) {
//     const labels = {
//       _DateFilter.all: 'All',
//       _DateFilter.thirtyDays: '30D',
//       _DateFilter.month: 'Month',
//       _DateFilter.year: 'Year',
//     };
//     return Container(
//       decoration: BoxDecoration(
//         color: AppColors.bgSurface,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.accentBlue.withOpacity(0.06),
//             blurRadius: 12,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Padding(
//             padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
//             child: Row(
//               children: [
//                 Container(
//                   width: 3,
//                   height: 14,
//                   decoration: BoxDecoration(
//                     gradient: AppColors.gradient,
//                     borderRadius: BorderRadius.circular(2),
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 Expanded(
//                   child: Text(
//                     title,
//                     style: const TextStyle(
//                       fontSize: 12,
//                       fontWeight: FontWeight.w700,
//                       color: AppColors.textPrimary,
//                       fontFamily: 'Poppins',
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 10),
//           SingleChildScrollView(
//             scrollDirection: Axis.horizontal,
//             padding: const EdgeInsets.symmetric(horizontal: 16),
//             child: Row(
//               children: _DateFilter.values.map((f) {
//                 final active = f == selected;
//                 return GestureDetector(
//                   onTap: () => onFilter(f),
//                   child: Container(
//                     margin: const EdgeInsets.only(right: 6),
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 10,
//                       vertical: 4,
//                     ),
//                     decoration: BoxDecoration(
//                       gradient: active ? AppColors.gradient : null,
//                       color: active ? null : AppColors.bgItem,
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                     child: Text(
//                       labels[f]!,
//                       style: TextStyle(
//                         fontSize: 11,
//                         fontWeight: FontWeight.w600,
//                         color: active ? Colors.white : AppColors.textSecond,
//                         fontFamily: 'Poppins',
//                       ),
//                     ),
//                   ),
//                 );
//               }).toList(),
//             ),
//           ),
//           const SizedBox(height: 12),
//           SizedBox(height: height, child: child),
//           const SizedBox(height: 16),
//         ],
//       ),
//     );
//   }

//   // ──────────────────────────────────────────────────────────────────────────
//   // ORDER DONUT
//   // ──────────────────────────────────────────────────────────────────────────
//   Widget _donutCard(ResponsiveHelper r) {
//     final total = _procurementSent + _procurementPending;
//     return _chartCard(
//       title: 'ORDER MATERIAL',
//       selected: _orderFilter,
//       onFilter: _setOrderFilter,
//       height: 200,
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 16),
//         child: Row(
//           children: [
//             Expanded(
//               child: total == 0
//                   ? _noData(r)
//                   : PieChart(
//                       PieChartData(
//                         sectionsSpace: 3,
//                         centerSpaceRadius: 50,
//                         sections: [
//                           PieChartSectionData(
//                             value: _procurementSent.toDouble(),
//                             color: AppColors.accentBlue,
//                             title: '',
//                             radius: 26,
//                           ),
//                           PieChartSectionData(
//                             value: _procurementPending.toDouble(),
//                             color: _blueLight,
//                             title: '',
//                             radius: 26,
//                           ),
//                         ],
//                       ),
//                     ),
//             ),
//             Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 _legend(AppColors.accentBlue, '$_procurementSent', 'SENT'),
//                 const SizedBox(height: 18),
//                 _legend(_blueLight, '$_procurementPending', 'PENDING'),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _legend(Color c, String val, String lbl) => Row(
//     children: [
//       Container(
//         width: 10,
//         height: 10,
//         decoration: BoxDecoration(color: c, shape: BoxShape.circle),
//       ),
//       const SizedBox(width: 8),
//       Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             val,
//             style: const TextStyle(
//               fontSize: 15,
//               fontWeight: FontWeight.w800,
//               color: AppColors.textPrimary,
//               fontFamily: 'Poppins',
//             ),
//           ),
//           Text(
//             lbl,
//             style: const TextStyle(
//               fontSize: 9,
//               fontWeight: FontWeight.w600,
//               color: AppColors.textMuted,
//               letterSpacing: 0.5,
//               fontFamily: 'Poppins',
//             ),
//           ),
//         ],
//       ),
//     ],
//   );

//   // ──────────────────────────────────────────────────────────────────────────
//   // BAR CHART — single bar per category (Sent / Pending / Drafts) with
//   // x-axis labels, matching the screenshot style
//   // ──────────────────────────────────────────────────────────────────────────

//   // Aggregate totals across all months for the summary bar view
//   int get _totalSent => _orderLineData.fold(0, (s, d) => s + _i(d['sent']));
//   int get _totalPending =>
//       _orderLineData.fold(0, (s, d) => s + _i(d['pending']));
//   int get _totalDrafts => _orderLineData.fold(0, (s, d) => s + _i(d['drafts']));

//   Widget _barCard(ResponsiveHelper r) {
//     final categories = [
//       _BarItem('Sent', _totalSent.toDouble(), AppColors.accentBlue),
//       _BarItem('Pending', _totalPending.toDouble(), _blueLight),
//       _BarItem('Drafts', _totalDrafts.toDouble(), AppColors.textMuted),
//     ];
//     final maxY = categories.map((c) => c.value).reduce((a, b) => a > b ? a : b);

//     return _chartCard(
//       title: 'ORDER MATERIAL (BAR)',
//       selected: _orderFilter,
//       onFilter: _setOrderFilter,
//       height: 240,
//       child: categories.every((c) => c.value == 0)
//           ? _noData(r)
//           : Padding(
//               padding: const EdgeInsets.only(right: 24, left: 8, bottom: 8),
//               child: BarChart(
//                 BarChartData(
//                   alignment: BarChartAlignment.spaceAround,
//                   maxY: maxY * 1.3,
//                   barTouchData: BarTouchData(
//                     enabled: true,
//                     touchTooltipData: BarTouchTooltipData(
//                       getTooltipColor: (_) => AppColors.bgCard,
//                       getTooltipItem: (group, _, rod, __) {
//                         final label = categories[group.x].label;
//                         final val = rod.toY.toInt();
//                         return BarTooltipItem(
//                           '$label\n$val',
//                           const TextStyle(
//                             fontSize: 11,
//                             fontWeight: FontWeight.w600,
//                             color: AppColors.textPrimary,
//                             fontFamily: 'Poppins',
//                           ),
//                         );
//                       },
//                     ),
//                   ),
//                   gridData: FlGridData(
//                     show: true,
//                     drawVerticalLine: false,
//                     getDrawingHorizontalLine: (_) => FlLine(
//                       color: AppColors.accentBlue.withOpacity(0.07),
//                       strokeWidth: 1,
//                       dashArray: [4, 4],
//                     ),
//                   ),
//                   borderData: FlBorderData(show: false),
//                   titlesData: FlTitlesData(
//                     leftTitles: AxisTitles(
//                       sideTitles: SideTitles(
//                         showTitles: true,
//                         reservedSize: 32,
//                         getTitlesWidget: (v, _) => Text(
//                           '${v.toInt()}',
//                           style: const TextStyle(
//                             fontSize: 10,
//                             color: AppColors.textMuted,
//                             fontFamily: 'Poppins',
//                           ),
//                         ),
//                       ),
//                     ),
//                     bottomTitles: AxisTitles(
//                       sideTitles: SideTitles(
//                         showTitles: true,
//                         reservedSize: 28,
//                         getTitlesWidget: (v, _) {
//                           final i = v.toInt();
//                           if (i < 0 || i >= categories.length)
//                             return const SizedBox();
//                           return Padding(
//                             padding: const EdgeInsets.only(top: 6),
//                             child: Text(
//                               categories[i].label,
//                               style: const TextStyle(
//                                 fontSize: 11,
//                                 color: AppColors.textSecond,
//                                 fontFamily: 'Poppins',
//                                 fontWeight: FontWeight.w500,
//                               ),
//                             ),
//                           );
//                         },
//                       ),
//                     ),
//                     rightTitles: AxisTitles(
//                       sideTitles: SideTitles(showTitles: false),
//                     ),
//                     topTitles: AxisTitles(
//                       sideTitles: SideTitles(showTitles: false),
//                     ),
//                   ),
//                   barGroups: List.generate(categories.length, (i) {
//                     final item = categories[i];
//                     return BarChartGroupData(
//                       x: i,
//                       barRods: [
//                         BarChartRodData(
//                           toY: item.value,
//                           color: item.color,
//                           width: 44,
//                           borderRadius: const BorderRadius.vertical(
//                             top: Radius.circular(6),
//                           ),
//                         ),
//                       ],
//                     );
//                   }),
//                 ),
//               ),
//             ),
//     );
//   }

//   // ──────────────────────────────────────────────────────────────────────────
//   // TIMELINE LINE CHART
//   // ──────────────────────────────────────────────────────────────────────────
//   Widget _timelineCard(ResponsiveHelper r) {
//     List<FlSpot> sentS = [], pendingS = [], draftS = [];
//     for (int i = 0; i < _orderLineData.length; i++) {
//       final d = _orderLineData[i];
//       sentS.add(FlSpot(i.toDouble(), _f(d['sent'])));
//       pendingS.add(FlSpot(i.toDouble(), _f(d['pending'])));
//       draftS.add(FlSpot(i.toDouble(), _f(d['drafts'])));
//     }
//     return _chartCard(
//       title: 'ORDER MATERIAL (TIMELINE)',
//       selected: _orderFilter,
//       onFilter: _setOrderFilter,
//       height: 220,
//       child: _orderLineData.isEmpty
//           ? _noData(r)
//           : Padding(
//               padding: const EdgeInsets.only(right: 16, left: 8, bottom: 8),
//               child: LineChart(
//                 LineChartData(
//                   gridData: FlGridData(
//                     show: true,
//                     drawVerticalLine: false,
//                     getDrawingHorizontalLine: (_) => FlLine(
//                       color: AppColors.accentBlue.withOpacity(0.07),
//                       strokeWidth: 1,
//                       dashArray: [4, 4],
//                     ),
//                   ),
//                   borderData: FlBorderData(show: false),
//                   titlesData: FlTitlesData(
//                     leftTitles: AxisTitles(
//                       sideTitles: SideTitles(
//                         showTitles: true,
//                         reservedSize: 28,
//                         getTitlesWidget: (v, _) => Text(
//                           '${v.toInt()}',
//                           style: const TextStyle(
//                             fontSize: 9,
//                             color: AppColors.textMuted,
//                             fontFamily: 'Poppins',
//                           ),
//                         ),
//                       ),
//                     ),
//                     bottomTitles: AxisTitles(
//                       sideTitles: SideTitles(
//                         showTitles: true,
//                         getTitlesWidget: (v, _) {
//                           final i = v.toInt();
//                           if (i < 0 || i >= _orderLineData.length)
//                             return const SizedBox();
//                           final lbl = (_orderLineData[i]['date'] ?? '')
//                               .toString();
//                           final short = lbl.length >= 2
//                               ? lbl.substring(lbl.length - 2)
//                               : lbl;
//                           return Text(
//                             short,
//                             style: const TextStyle(
//                               fontSize: 9,
//                               color: AppColors.textMuted,
//                               fontFamily: 'Poppins',
//                             ),
//                           );
//                         },
//                       ),
//                     ),
//                     rightTitles: AxisTitles(
//                       sideTitles: SideTitles(showTitles: false),
//                     ),
//                     topTitles: AxisTitles(
//                       sideTitles: SideTitles(showTitles: false),
//                     ),
//                   ),
//                   lineBarsData: [
//                     _line(sentS, AppColors.accentBlue),
//                     _line(pendingS, _blueLight),
//                     _line(draftS, AppColors.textMuted),
//                   ],
//                 ),
//               ),
//             ),
//     );
//   }

//   LineChartBarData _line(List<FlSpot> spots, Color color) => LineChartBarData(
//     spots: spots,
//     isCurved: true,
//     color: color,
//     barWidth: 2.5,
//     dotData: FlDotData(
//       show: true,
//       getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
//         radius: 3,
//         color: color,
//         strokeWidth: 1.5,
//         strokeColor: Colors.white,
//       ),
//     ),
//     belowBarData: BarAreaData(show: true, color: color.withOpacity(0.08)),
//   );

//   // ──────────────────────────────────────────────────────────────────────────
//   // ARRIVAL DONUT
//   // ──────────────────────────────────────────────────────────────────────────
//   Widget _arrivalDonut(ResponsiveHelper r) => _chartCard(
//     title: 'ARRIVAL VS VERIFICATION (%)',
//     selected: _arrivalFilter,
//     onFilter: _setArrivalFilter,
//     height: 220,
//     child: Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16),
//       child: Row(
//         children: [
//           Expanded(
//             child: PieChart(
//               PieChartData(
//                 sectionsSpace: 3,
//                 centerSpaceRadius: 50,
//                 sections: [
//                   PieChartSectionData(
//                     value: _arrivalEfficiency,
//                     color: AppColors.accentBlue,
//                     title: '',
//                     radius: 26,
//                   ),
//                   PieChartSectionData(
//                     value: _verificationRate,
//                     color: _blueLight,
//                     title: '',
//                     radius: 26,
//                   ),
//                   if ((100 - _arrivalEfficiency - _verificationRate) > 0)
//                     PieChartSectionData(
//                       value: 100 - _arrivalEfficiency - _verificationRate,
//                       color: AppColors.bgItem,
//                       title: '',
//                       radius: 26,
//                     ),
//                 ],
//               ),
//             ),
//           ),
//           Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _rateCol(
//                 AppColors.accentBlue,
//                 '${_arrivalEfficiency.toStringAsFixed(1)}%',
//                 'ARRIVAL RATE',
//               ),
//               const SizedBox(height: 20),
//               _rateCol(
//                 _blueLight,
//                 '${_verificationRate.toStringAsFixed(1)}%',
//                 'VERIFIED RATE',
//               ),
//             ],
//           ),
//         ],
//       ),
//     ),
//   );

//   Widget _rateCol(Color c, String pct, String lbl) => Column(
//     crossAxisAlignment: CrossAxisAlignment.start,
//     children: [
//       Row(
//         children: [
//           Container(
//             width: 10,
//             height: 10,
//             decoration: BoxDecoration(color: c, shape: BoxShape.circle),
//           ),
//           const SizedBox(width: 6),
//           Text(
//             lbl,
//             style: const TextStyle(
//               fontSize: 9,
//               fontWeight: FontWeight.w700,
//               color: AppColors.textMuted,
//               letterSpacing: 0.5,
//               fontFamily: 'Poppins',
//             ),
//           ),
//         ],
//       ),
//       const SizedBox(height: 4),
//       Text(
//         pct,
//         style: TextStyle(
//           fontSize: 20,
//           fontWeight: FontWeight.w800,
//           color: c,
//           fontFamily: 'Poppins',
//         ),
//       ),
//     ],
//   );

//   // ──────────────────────────────────────────────────────────────────────────
//   // INTAKE EFFICIENCY
//   // ──────────────────────────────────────────────────────────────────────────
//   Widget _intakeEfficiency(ResponsiveHelper r) => Container(
//     padding: const EdgeInsets.all(16),
//     decoration: BoxDecoration(
//       color: AppColors.bgSurface,
//       borderRadius: BorderRadius.circular(16),
//       boxShadow: [
//         BoxShadow(
//           color: AppColors.accentBlue.withOpacity(0.06),
//           blurRadius: 12,
//           offset: const Offset(0, 4),
//         ),
//       ],
//     ),
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             Container(
//               width: 3,
//               height: 14,
//               decoration: BoxDecoration(
//                 gradient: AppColors.gradient,
//                 borderRadius: BorderRadius.circular(2),
//               ),
//             ),
//             const SizedBox(width: 8),
//             const Text(
//               'INTAKE EFFICIENCY (%)',
//               style: TextStyle(
//                 fontSize: 12,
//                 fontWeight: FontWeight.w700,
//                 color: AppColors.textPrimary,
//                 fontFamily: 'Poppins',
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 20),
//         _effBar(
//           'ARRIVAL EFFICIENCY',
//           _arrivalEfficiency / 100,
//           AppColors.accentBlue,
//           r,
//         ),
//         const SizedBox(height: 16),
//         _effBar('VERIFICATION RATE', _verificationRate / 100, _blueLight, r),
//       ],
//     ),
//   );

//   Widget _effBar(String lbl, double frac, Color color, ResponsiveHelper r) =>
//       Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 lbl,
//                 style: TextStyle(
//                   fontSize: r.getFontSize(11),
//                   fontWeight: FontWeight.w600,
//                   color: color,
//                   fontFamily: 'Poppins',
//                 ),
//               ),
//               Text(
//                 '${(frac * 100).toStringAsFixed(1)}%',
//                 style: TextStyle(
//                   fontSize: r.getFontSize(11),
//                   fontWeight: FontWeight.w700,
//                   color: AppColors.textPrimary,
//                   fontFamily: 'Poppins',
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 6),
//           ClipRRect(
//             borderRadius: BorderRadius.circular(4),
//             child: LinearProgressIndicator(
//               value: frac.clamp(0.0, 1.0),
//               minHeight: 8,
//               backgroundColor: AppColors.bgItem,
//               valueColor: AlwaysStoppedAnimation<Color>(color),
//             ),
//           ),
//         ],
//       );

//   // ──────────────────────────────────────────────────────────────────────────
//   // PROJECT DETAILS
//   // ──────────────────────────────────────────────────────────────────────────
//   Widget _projectDetails(ResponsiveHelper r) {
//     const tabs = ['ALL', 'IN PROGRESS', 'COMPLETED', 'NOT STARTED'];
//     return StatefulBuilder(
//       builder: (_, __) {
//         final filtered = _projects.where((p) {
//           if (_projectFilter == 'ALL') return true;
//           final label = (p['completionLabel'] ?? p['status'] ?? '')
//               .toString()
//               .toLowerCase();
//           if (_projectFilter == 'IN PROGRESS')
//             return label.contains('progress') || label == 'active';
//           if (_projectFilter == 'COMPLETED')
//             return label == 'completed' || label == 'done';
//           if (_projectFilter == 'NOT STARTED')
//             return label == 'not-started' ||
//                 label == 'not started' ||
//                 label == 'pending';
//           return true;
//         }).toList();

//         return Container(
//           decoration: BoxDecoration(
//             color: AppColors.bgSurface,
//             borderRadius: BorderRadius.circular(16),
//             boxShadow: [
//               BoxShadow(
//                 color: AppColors.accentBlue.withOpacity(0.06),
//                 blurRadius: 12,
//                 offset: const Offset(0, 4),
//               ),
//             ],
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Padding(
//                 padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Row(
//                       children: [
//                         Container(
//                           width: 3,
//                           height: 14,
//                           decoration: BoxDecoration(
//                             gradient: AppColors.gradient,
//                             borderRadius: BorderRadius.circular(2),
//                           ),
//                         ),
//                         const SizedBox(width: 8),
//                         const Text(
//                           'Project Progress',
//                           style: TextStyle(
//                             fontSize: 14,
//                             fontWeight: FontWeight.w700,
//                             color: AppColors.textPrimary,
//                             fontFamily: 'Poppins',
//                           ),
//                         ),
//                       ],
//                     ),
//                     Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 10,
//                         vertical: 4,
//                       ),
//                       decoration: BoxDecoration(
//                         gradient: AppColors.gradient,
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                       child: Text(
//                         '$_totalProjects',
//                         style: const TextStyle(
//                           fontSize: 12,
//                           fontWeight: FontWeight.w700,
//                           color: Colors.white,
//                           fontFamily: 'Poppins',
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 12),
//               SingleChildScrollView(
//                 scrollDirection: Axis.horizontal,
//                 padding: const EdgeInsets.symmetric(horizontal: 16),
//                 child: Row(
//                   children: tabs.map((t) {
//                     final active = t == _projectFilter;
//                     return GestureDetector(
//                       onTap: () => setState(() => _projectFilter = t),
//                       child: Container(
//                         margin: const EdgeInsets.only(right: 8),
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 12,
//                           vertical: 6,
//                         ),
//                         decoration: BoxDecoration(
//                           gradient: active ? AppColors.gradient : null,
//                           color: active ? null : AppColors.bgItem,
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: Text(
//                           t,
//                           style: TextStyle(
//                             fontSize: 11,
//                             fontWeight: FontWeight.w600,
//                             color: active ? Colors.white : AppColors.textSecond,
//                             fontFamily: 'Poppins',
//                           ),
//                         ),
//                       ),
//                     );
//                   }).toList(),
//                 ),
//               ),
//               const SizedBox(height: 12),
//               ...filtered.map((p) => _projRow(p, r)),
//               if (_projects.isNotEmpty) ...[
//                 const Divider(height: 1, color: AppColors.bgItem),
//                 _overallCompletion(r),
//               ],
//               const SizedBox(height: 8),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   Widget _projRow(Map<String, dynamic> p, ResponsiveHelper r) {
//     final name = (p['projectName'] ?? p['name'] ?? 'Unnamed').toString();
//     final label = (p['completionLabel'] ?? '').toString().toLowerCase();
//     final pct = _f(
//       p['completionPercentage'] ?? p['completion'] ?? p['progress'] ?? 0,
//     );

//     Color sc;
//     String sl;
//     if (label == 'completed' || label == 'done') {
//       sc = AppColors.accentBlue;
//       sl = 'DONE';
//     } else if (label == 'in-progress' || label == 'active') {
//       sc = _blueLight;
//       sl = 'ACTIVE';
//     } else {
//       sc = AppColors.textMuted;
//       sl = 'NOT STARTED';
//     }

//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Expanded(
//                 child: Text(
//                   name,
//                   style: TextStyle(
//                     fontSize: r.getFontSize(13),
//                     fontWeight: FontWeight.w600,
//                     color: AppColors.textPrimary,
//                     fontFamily: 'Poppins',
//                   ),
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ),
//               Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
//                 decoration: BoxDecoration(
//                   color: sc.withOpacity(0.12),
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Text(
//                   sl,
//                   style: TextStyle(
//                     fontSize: 10,
//                     fontWeight: FontWeight.w700,
//                     color: sc,
//                     fontFamily: 'Poppins',
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 6),
//           Row(
//             children: [
//               Expanded(
//                 child: ClipRRect(
//                   borderRadius: BorderRadius.circular(4),
//                   child: LinearProgressIndicator(
//                     value: (pct / 100).clamp(0.0, 1.0),
//                     minHeight: 6,
//                     backgroundColor: AppColors.bgItem,
//                     valueColor: AlwaysStoppedAnimation<Color>(sc),
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Text(
//                 '${pct.toStringAsFixed(0)}%',
//                 style: TextStyle(
//                   fontSize: r.getFontSize(11),
//                   color: AppColors.textSecond,
//                   fontFamily: 'Poppins',
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _overallCompletion(ResponsiveHelper r) {
//     final avg = _avgCompletionRate > 0
//         ? _avgCompletionRate
//         : (_projects.isEmpty
//               ? 0.0
//               : _projects.fold<double>(
//                       0,
//                       (a, p) =>
//                           a +
//                           _f(p['completionPercentage'] ?? p['completion'] ?? 0),
//                     ) /
//                     _projects.length);

//     return Padding(
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               const Text(
//                 "Project's Overall Completion",
//                 style: TextStyle(
//                   fontSize: 13,
//                   fontWeight: FontWeight.w700,
//                   color: AppColors.textPrimary,
//                   fontFamily: 'Poppins',
//                 ),
//               ),
//               ShaderMask(
//                 shaderCallback: (b) => AppColors.gradient.createShader(b),
//                 child: Text(
//                   'Avg ${avg.toStringAsFixed(1)}%',
//                   style: const TextStyle(
//                     fontSize: 13,
//                     fontWeight: FontWeight.w800,
//                     color: Colors.white,
//                     fontFamily: 'Poppins',
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 10),
//           ClipRRect(
//             borderRadius: BorderRadius.circular(6),
//             child: SizedBox(
//               height: 12,
//               child: Row(
//                 children: [
//                   if (_completedProjects > 0)
//                     Flexible(
//                       flex: _completedProjects,
//                       child: Container(color: AppColors.accentBlue),
//                     ),
//                   if (_inProgressProjects > 0)
//                     Flexible(
//                       flex: _inProgressProjects,
//                       child: Container(color: _blueLight),
//                     ),
//                   if (_notStartedProjects > 0)
//                     Flexible(
//                       flex: _notStartedProjects,
//                       child: Container(color: AppColors.bgItem),
//                     ),
//                 ],
//               ),
//             ),
//           ),
//           const SizedBox(height: 10),
//           Wrap(
//             spacing: 12,
//             runSpacing: 4,
//             children: [
//               _dotLabel(AppColors.accentBlue, 'Completed $_completedProjects'),
//               _dotLabel(_blueLight, 'In Progress $_inProgressProjects'),
//               _dotLabel(
//                 AppColors.textMuted,
//                 'Not Started $_notStartedProjects',
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _dotLabel(Color c, String t) => Row(
//     mainAxisSize: MainAxisSize.min,
//     children: [
//       Container(
//         width: 8,
//         height: 8,
//         decoration: BoxDecoration(
//           color: c,
//           shape: BoxShape.circle,
//           border: Border.all(color: AppColors.textMuted.withOpacity(0.25)),
//         ),
//       ),
//       const SizedBox(width: 4),
//       Text(
//         t,
//         style: const TextStyle(
//           fontSize: 11,
//           color: AppColors.textSecond,
//           fontFamily: 'Poppins',
//         ),
//       ),
//     ],
//   );

//   // ──────────────────────────────────────────────────────────────────────────
//   // ERROR / NO DATA
//   // ──────────────────────────────────────────────────────────────────────────
//   Widget _noData(ResponsiveHelper r) => Center(
//     child: Text(
//       'No data',
//       style: TextStyle(
//         color: AppColors.textMuted,
//         fontFamily: 'Poppins',
//         fontSize: r.getFontSize(13),
//       ),
//     ),
//   );

//   Widget _errView() => Center(
//     child: Padding(
//       padding: const EdgeInsets.all(24),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           const Icon(Icons.error_outline, size: 48, color: AppColors.textMuted),
//           const SizedBox(height: 16),
//           Text(
//             _error ?? 'Something went wrong',
//             textAlign: TextAlign.center,
//             style: const TextStyle(
//               color: AppColors.textSecond,
//               fontFamily: 'Poppins',
//             ),
//           ),
//           const SizedBox(height: 20),
//           GestureDetector(
//             onTap: () => _loadAll(),
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//               decoration: BoxDecoration(
//                 gradient: AppColors.gradient,
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: const Text(
//                 'Retry',
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontWeight: FontWeight.w700,
//                   fontFamily: 'Poppins',
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     ),
//   );
// }

// // ── data classes ──────────────────────────────────────────────────────────────
// class _SI {
//   final String label, sub, value;
//   final IconData icon;
//   const _SI(this.label, this.sub, this.value, this.icon);
// }

// class _BarItem {
//   final String label;
//   final double value;
//   final Color color;
//   const _BarItem(this.label, this.value, this.color);
// }
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';

import 'package:vertical_living/bloc/organization/organization_bloc.dart';
import 'package:vertical_living/bloc/organization/organization_state.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/widgets/oragnization_drawer.dart';
import 'package:vertical_living/services/dashboard_report_service.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

enum _DateFilter { all, thirtyDays, month, year }

const _blueLight = Color(0xFFA4B9FF);

class OrganizationDetailsPage extends StatefulWidget {
  final Organization organization;
  final UserRole userRole;

  const OrganizationDetailsPage({
    Key? key,
    required this.organization,
    required this.userRole,
  }) : super(key: key);

  @override
  State<OrganizationDetailsPage> createState() =>
      _OrganizationDetailsPageState();
}

class _OrganizationDetailsPageState extends State<OrganizationDetailsPage> {
  bool _loading = true;
  String? _error;

  late final DashboardReportService _svc;

  int _totalProjects = 0;
  int _completedProjects = 0;
  int _inProgressProjects = 0;
  int _notStartedProjects = 0;
  double _avgCompletionRate = 0;
  int _pendingVerify = 0;
  List<Map<String, dynamic>> _projects = [];

  int _ordersPlaced = 0;
  int _procurementSent = 0;
  int _procurementPending = 0;

  double _arrivalEfficiency = 0;
  double _verificationRate = 0;

  List<Map<String, dynamic>> _orderLineData = [];
  List<Map<String, dynamic>> _arrivalLineData = [];

  _DateFilter _orderFilter = _DateFilter.all;
  _DateFilter _arrivalFilter = _DateFilter.all;
  String _projectFilter = 'ALL';

  @override
  void initState() {
    super.initState();
    _svc = DashboardReportService(ApiService.dio);
    _loadAll();
  }

  Future<void> _loadAll({String? startDate, String? endDate}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final orgId = widget.organization.id;
      final results = await Future.wait([
        _svc.getProjectsReport(organizationId: orgId),
        _svc.getOrderMaterialSummary(
          organizationId: orgId,
          startDate: startDate,
          endDate: endDate,
        ),
        _svc.getMaterialArrivalSummary(
          organizationId: orgId,
          startDate: startDate,
          endDate: endDate,
        ),
        _svc.getOrderMaterialLineChart(
          organizationId: orgId,
          startDate: startDate,
          endDate: endDate,
        ),
        _svc.getMaterialArrivalLineChart(
          organizationId: orgId,
          startDate: startDate,
          endDate: endDate,
        ),
      ]);
      _parseProjects(results[0]);
      _parseOrderSummary(results[1]);
      _parseArrivalSummary(results[2]);
      _parseOrderLine(results[3]);
      _parseArrivalLine(results[4]);
      setState(() => _loading = false);
    } catch (e, st) {
      debugPrint('_loadAll ERROR: $e\n$st');
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  void _parseProjects(Map<String, dynamic> d) {
    final data = d['data'] as Map<String, dynamic>? ?? {};
    final s = data['summary'] as Map<String, dynamic>? ?? {};
    _totalProjects = _i(s['totalProjects']);
    _completedProjects = _i(s['completedProjects']);
    _inProgressProjects = _i(s['inProgressProjects']);
    _notStartedProjects = _i(s['notStartedProjects']);
    _avgCompletionRate = _f(s['avgCompletionRate']);
    final raw = data['projects'];
    _projects = raw is List ? List<Map<String, dynamic>>.from(raw) : [];
  }

  void _parseOrderSummary(Map<String, dynamic> d) {
    final data = d['data'] as Map<String, dynamic>? ?? {};
    final s = data['summary'] as Map<String, dynamic>? ?? {};
    final ps = data['procurementStatus'] as Map<String, dynamic>? ?? {};
    _ordersPlaced = _i(s['totalPlacedCount']);
    _procurementSent = _i(ps['sent']);
    _procurementPending = _i(ps['pending']);
  }

  void _parseArrivalSummary(Map<String, dynamic> d) {
    final data = d['data'] as Map<String, dynamic>? ?? {};
    _arrivalEfficiency = _f(data['arrivalEfficiency']);
    _verificationRate = _f(data['verificationRate']);
    _pendingVerify = _i(data['pendingVerification']);
  }

  void _parseOrderLine(Map<String, dynamic> d) {
    final raw = d['data'];
    _orderLineData = raw is List ? List<Map<String, dynamic>>.from(raw) : [];
  }

  void _parseArrivalLine(Map<String, dynamic> d) {
    final raw = d['data'];
    _arrivalLineData = raw is List ? List<Map<String, dynamic>>.from(raw) : [];
  }

  int _i(dynamic v) =>
      v == null ? 0 : (v is int ? v : int.tryParse(v.toString()) ?? 0);
  double _f(dynamic v) => v == null
      ? 0.0
      : (v is double ? v : double.tryParse(v.toString()) ?? 0.0);

  ({String? start, String? end}) _dates(_DateFilter f) {
    final now = DateTime.now();
    switch (f) {
      case _DateFilter.thirtyDays:
        return (
          start: now.subtract(const Duration(days: 30)).toIso8601String(),
          end: now.toIso8601String(),
        );
      case _DateFilter.month:
        return (
          start: DateTime(now.year, now.month, 1).toIso8601String(),
          end: now.toIso8601String(),
        );
      case _DateFilter.year:
        return (
          start: DateTime(now.year, 1, 1).toIso8601String(),
          end: now.toIso8601String(),
        );
      default:
        return (start: null, end: null);
    }
  }

  void _setOrderFilter(_DateFilter f) {
    setState(() => _orderFilter = f);
    final d = _dates(f);
    _loadAll(startDate: d.start, endDate: d.end);
  }

  void _setArrivalFilter(_DateFilter f) {
    setState(() => _arrivalFilter = f);
    final d = _dates(f);
    _loadAll(startDate: d.start, endDate: d.end);
  }

  // ──────────────────────────────────────────────────────────────────────────
  // BUILD
  // ──────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: _appBar(r),
      drawer: OrganizationrolesDrawer(
        currentRole: widget.userRole,
        onRoleSelected: (_) {},
        organization: widget.organization.copyWith(staff: []),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.accentBlue),
            )
          : _error != null
          ? _errView()
          : RefreshIndicator(
              color: AppColors.accentBlue,
              onRefresh: () => _loadAll(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Padding(
                  padding: EdgeInsets.all(r.getSpacing(16)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Project Overview', r),
                      SizedBox(height: r.getSpacing(12)),
                      _projectStatsGrid(r),
                      SizedBox(height: r.getSpacing(24)),
                      _label('Ordering & Material Arrival', r),
                      SizedBox(height: r.getSpacing(12)),
                      _orderStatsGrid(r),
                      SizedBox(height: r.getSpacing(24)),
                      _label('Analytics', r),
                      SizedBox(height: r.getSpacing(4)),
                      Text(
                        'Independent analysis of material order flows across multiple view types.',
                        style: TextStyle(
                          fontSize: r.getFontSize(12),
                          color: AppColors.textSecond,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      SizedBox(height: r.getSpacing(16)),
                      _donutCard(r),
                      SizedBox(height: r.getSpacing(16)),
                      _barCard(r),
                      SizedBox(height: r.getSpacing(16)),
                      _timelineCard(r),
                      SizedBox(height: r.getSpacing(24)),
                      _label('Material Arrival', r),
                      SizedBox(height: r.getSpacing(12)),
                      _arrivalDonut(r),
                      SizedBox(height: r.getSpacing(16)),
                      _intakeEfficiency(r),
                      SizedBox(height: r.getSpacing(24)),
                      _label('Project Details', r),
                      SizedBox(height: r.getSpacing(12)),
                      _projectDetails(r),
                      SizedBox(height: r.getSpacing(32)),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  // ──────────────────────────────────────────────────────────────────────────
  // APP BAR
  // ──────────────────────────────────────────────────────────────────────────
  PreferredSizeWidget _appBar(ResponsiveHelper r) => PreferredSize(
    preferredSize: const Size.fromHeight(kToolbarHeight),
    child: Container(
      decoration: const BoxDecoration(gradient: AppColors.gradient),
      child: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: Icon(
              Icons.menu,
              color: Colors.white,
              size: r.getIconSize(24),
            ),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
        title: BlocBuilder<OrganizationBloc, OrganizationState>(
          builder: (context, state) {
            Organization org = widget.organization;
            if (state is OrganizationLoaded) {
              org = state.organizations.firstWhere(
                (o) => o.id == widget.organization.id,
                orElse: () => widget.organization,
              );
            }
            return Text(
              org.name,
              style: TextStyle(
                fontSize: r.getFontSize(18),
                fontWeight: FontWeight.w700,
                color: Colors.white,
                fontFamily: 'Poppins',
              ),
            );
          },
        ),
      ),
    ),
  );

  // ──────────────────────────────────────────────────────────────────────────
  // SECTION LABEL
  // ──────────────────────────────────────────────────────────────────────────
  Widget _label(String text, ResponsiveHelper r) => Row(
    children: [
      Container(
        width: 3,
        height: 18,
        decoration: BoxDecoration(
          gradient: AppColors.gradient,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
      SizedBox(width: r.getSpacing(8)),
      Text(
        text,
        style: TextStyle(
          fontSize: r.getFontSize(15),
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
          fontFamily: 'Poppins',
        ),
      ),
    ],
  );

  // ──────────────────────────────────────────────────────────────────────────
  // STAT GRIDS
  // ──────────────────────────────────────────────────────────────────────────
  Widget _projectStatsGrid(ResponsiveHelper r) => _statsGrid([
    _SI('PROJECTS', 'Total', '$_totalProjects', Icons.grid_view_rounded),
    _SI(
      'PROJECTS',
      'Completed',
      '$_completedProjects',
      Icons.check_circle_outline,
    ),
    _SI(
      'PROJECTS',
      'In-Progress',
      '$_inProgressProjects',
      Icons.autorenew_rounded,
    ),
    _SI(
      'ARRIVAL',
      'Pending Verify',
      '$_pendingVerify',
      Icons.warning_amber_rounded,
    ),
  ], r);

  Widget _orderStatsGrid(ResponsiveHelper r) => _statsGrid([
    _SI('ORDERS', 'Placed', '$_ordersPlaced', Icons.inventory_2_outlined),
    _SI('PROCURE', 'Sent', '$_procurementSent', Icons.send_outlined),
    _SI(
      'MATERIAL',
      'Arrival Rate',
      '${_arrivalEfficiency.toStringAsFixed(1)}%',
      Icons.local_shipping_outlined,
    ),
    _SI(
      'MATERIAL',
      'Verify Rate',
      '${_verificationRate.toStringAsFixed(1)}%',
      Icons.verified_outlined,
    ),
  ], r);

  Widget _statsGrid(List<_SI> items, ResponsiveHelper r) => GridView.count(
    crossAxisCount: 2,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    mainAxisSpacing: r.getSpacing(12),
    crossAxisSpacing: r.getSpacing(12),
    // FIX: lowered from 1.52 → 1.38 to fully eliminate 1px bottom overflow
    // across all screen sizes. Extra height costs no visible space.
    childAspectRatio: 1.38,
    children: items.map((s) => _statCard(s, r)).toList(),
  );

  Widget _statCard(_SI s, ResponsiveHelper r) => Container(
    decoration: BoxDecoration(
      color: AppColors.bgSurface,
      borderRadius: BorderRadius.circular(14),
      border: const Border(
        left: BorderSide(color: AppColors.accentBlue, width: 3),
      ),
      boxShadow: [
        BoxShadow(
          color: AppColors.accentBlue.withOpacity(0.06),
          blurRadius: 10,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    // FIX: vertical padding reduced 8 → 6 for extra breathing room
    padding: EdgeInsets.symmetric(
      horizontal: r.getSpacing(12),
      vertical: r.getSpacing(6),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min, // FIX: don't expand beyond content
      children: [
        Row(
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Icon(s.icon, color: Colors.white, size: 13),
            ),
            SizedBox(width: r.getSpacing(6)),
            Expanded(
              child: Text(
                s.label,
                style: TextStyle(
                  // FIX: uniform label font 9 across all cards
                  fontSize: r.getFontSize(9),
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                  letterSpacing: 0.5,
                  fontFamily: 'Poppins',
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        SizedBox(height: r.getSpacing(3)), // FIX: gap 4 → 3
        Text(
          s.sub,
          style: TextStyle(
            // FIX: uniform sub font 11 across all cards
            fontSize: r.getFontSize(11),
            color: AppColors.textSecond,
            fontFamily: 'Poppins',
            height: 1.2,
          ),
        ),
        Text(
          s.value,
          style: TextStyle(
            // FIX: value font 20 → 18 — primary overflow culprit
            fontSize: r.getFontSize(18),
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            fontFamily: 'Poppins',
            height: 1.1,
          ),
        ),
      ],
    ),
  );

  // ──────────────────────────────────────────────────────────────────────────
  // CHART CARD WRAPPER
  // ──────────────────────────────────────────────────────────────────────────
  Widget _chartCard({
    required String title,
    required Widget child,
    required _DateFilter selected,
    required void Function(_DateFilter) onFilter,
    double height = 220,
  }) {
    const labels = {
      _DateFilter.all: 'All',
      _DateFilter.thirtyDays: '30D',
      _DateFilter.month: 'Month',
      _DateFilter.year: 'Year',
    };
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentBlue.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                Container(
                  width: 3,
                  height: 14,
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: _DateFilter.values.map((f) {
                final active = f == selected;
                return GestureDetector(
                  onTap: () => onFilter(f),
                  child: Container(
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      gradient: active ? AppColors.gradient : null,
                      color: active ? null : AppColors.bgItem,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      labels[f]!,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: active ? Colors.white : AppColors.textSecond,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(height: height, child: child),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────────────────────────────────
  // ORDER DONUT
  // ──────────────────────────────────────────────────────────────────────────
  Widget _donutCard(ResponsiveHelper r) {
    final total = _procurementSent + _procurementPending;
    return _chartCard(
      title: 'ORDER MATERIAL',
      selected: _orderFilter,
      onFilter: _setOrderFilter,
      height: 200,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(
              child: total == 0
                  ? _noData(r)
                  : PieChart(
                      PieChartData(
                        sectionsSpace: 3,
                        centerSpaceRadius: 50,
                        sections: [
                          PieChartSectionData(
                            value: _procurementSent.toDouble(),
                            color: AppColors.accentBlue,
                            title: '',
                            radius: 26,
                          ),
                          PieChartSectionData(
                            value: _procurementPending.toDouble(),
                            color: _blueLight,
                            title: '',
                            radius: 26,
                          ),
                        ],
                      ),
                    ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _legend(AppColors.accentBlue, '$_procurementSent', 'SENT'),
                const SizedBox(height: 18),
                _legend(_blueLight, '$_procurementPending', 'PENDING'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _legend(Color c, String val, String lbl) => Row(
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: c, shape: BoxShape.circle),
      ),
      const SizedBox(width: 8),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            val,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              fontFamily: 'Poppins',
            ),
          ),
          Text(
            lbl,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
              letterSpacing: 0.5,
              fontFamily: 'Poppins',
            ),
          ),
        ],
      ),
    ],
  );

  // ──────────────────────────────────────────────────────────────────────────
  // BAR CHART
  // ──────────────────────────────────────────────────────────────────────────
  int get _totalSent => _orderLineData.fold(0, (s, d) => s + _i(d['sent']));
  int get _totalPending =>
      _orderLineData.fold(0, (s, d) => s + _i(d['pending']));
  int get _totalDrafts => _orderLineData.fold(0, (s, d) => s + _i(d['drafts']));

  Widget _barCard(ResponsiveHelper r) {
    final categories = [
      _BarItem('Sent', _totalSent.toDouble(), AppColors.accentBlue),
      _BarItem('Pending', _totalPending.toDouble(), _blueLight),
      _BarItem('Drafts', _totalDrafts.toDouble(), AppColors.textMuted),
    ];
    final maxY = categories.map((c) => c.value).reduce((a, b) => a > b ? a : b);

    return _chartCard(
      title: 'ORDER MATERIAL (BAR)',
      selected: _orderFilter,
      onFilter: _setOrderFilter,
      height: 240,
      child: categories.every((c) => c.value == 0)
          ? _noData(r)
          : Padding(
              padding: const EdgeInsets.only(right: 24, left: 8, bottom: 8),
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: maxY * 1.3,
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) => AppColors.bgCard,
                      getTooltipItem: (group, _, rod, __) {
                        final label = categories[group.x].label;
                        final val = rod.toY.toInt();
                        return BarTooltipItem(
                          '$label\n$val',
                          const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                            fontFamily: 'Poppins',
                          ),
                        );
                      },
                    ),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: AppColors.accentBlue.withOpacity(0.07),
                      strokeWidth: 1,
                      dashArray: [4, 4],
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 32,
                        getTitlesWidget: (v, _) => Text(
                          '${v.toInt()}',
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.textMuted,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (v, _) {
                          final i = v.toInt();
                          if (i < 0 || i >= categories.length)
                            return const SizedBox();
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              categories[i].label,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecond,
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  barGroups: List.generate(categories.length, (i) {
                    final item = categories[i];
                    return BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: item.value,
                          color: item.color,
                          width: 44,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(6),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
    );
  }

  // ──────────────────────────────────────────────────────────────────────────
  // TIMELINE LINE CHART
  // ──────────────────────────────────────────────────────────────────────────
  Widget _timelineCard(ResponsiveHelper r) {
    List<FlSpot> sentS = [], pendingS = [], draftS = [];
    for (int i = 0; i < _orderLineData.length; i++) {
      final d = _orderLineData[i];
      sentS.add(FlSpot(i.toDouble(), _f(d['sent'])));
      pendingS.add(FlSpot(i.toDouble(), _f(d['pending'])));
      draftS.add(FlSpot(i.toDouble(), _f(d['drafts'])));
    }
    return _chartCard(
      title: 'ORDER MATERIAL (TIMELINE)',
      selected: _orderFilter,
      onFilter: _setOrderFilter,
      height: 220,
      child: _orderLineData.isEmpty
          ? _noData(r)
          : Padding(
              padding: const EdgeInsets.only(right: 16, left: 8, bottom: 8),
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: AppColors.accentBlue.withOpacity(0.07),
                      strokeWidth: 1,
                      dashArray: [4, 4],
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (v, _) => Text(
                          '${v.toInt()}',
                          style: const TextStyle(
                            fontSize: 9,
                            color: AppColors.textMuted,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (v, _) {
                          final i = v.toInt();
                          if (i < 0 || i >= _orderLineData.length)
                            return const SizedBox();
                          final lbl = (_orderLineData[i]['date'] ?? '')
                              .toString();
                          final short = lbl.length >= 2
                              ? lbl.substring(lbl.length - 2)
                              : lbl;
                          return Text(
                            short,
                            style: const TextStyle(
                              fontSize: 9,
                              color: AppColors.textMuted,
                              fontFamily: 'Poppins',
                            ),
                          );
                        },
                      ),
                    ),
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  lineBarsData: [
                    _line(sentS, AppColors.accentBlue),
                    _line(pendingS, _blueLight),
                    _line(draftS, AppColors.textMuted),
                  ],
                ),
              ),
            ),
    );
  }

  LineChartBarData _line(List<FlSpot> spots, Color color) => LineChartBarData(
    spots: spots,
    isCurved: true,
    color: color,
    barWidth: 2.5,
    dotData: FlDotData(
      show: true,
      getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
        radius: 3,
        color: color,
        strokeWidth: 1.5,
        strokeColor: Colors.white,
      ),
    ),
    belowBarData: BarAreaData(show: true, color: color.withOpacity(0.08)),
  );

  // ──────────────────────────────────────────────────────────────────────────
  // ARRIVAL DONUT
  // ──────────────────────────────────────────────────────────────────────────
  Widget _arrivalDonut(ResponsiveHelper r) => _chartCard(
    title: 'ARRIVAL VS VERIFICATION (%)',
    selected: _arrivalFilter,
    onFilter: _setArrivalFilter,
    height: 220,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: PieChart(
              PieChartData(
                sectionsSpace: 3,
                centerSpaceRadius: 50,
                sections: [
                  PieChartSectionData(
                    value: _arrivalEfficiency,
                    color: AppColors.accentBlue,
                    title: '',
                    radius: 26,
                  ),
                  PieChartSectionData(
                    value: _verificationRate,
                    color: _blueLight,
                    title: '',
                    radius: 26,
                  ),
                  if ((100 - _arrivalEfficiency - _verificationRate) > 0)
                    PieChartSectionData(
                      value: 100 - _arrivalEfficiency - _verificationRate,
                      color: AppColors.bgItem,
                      title: '',
                      radius: 26,
                    ),
                ],
              ),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _rateCol(
                AppColors.accentBlue,
                '${_arrivalEfficiency.toStringAsFixed(1)}%',
                'ARRIVAL RATE',
              ),
              const SizedBox(height: 20),
              _rateCol(
                _blueLight,
                '${_verificationRate.toStringAsFixed(1)}%',
                'VERIFIED RATE',
              ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _rateCol(Color c, String pct, String lbl) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: c, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            lbl,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: AppColors.textMuted,
              letterSpacing: 0.5,
              fontFamily: 'Poppins',
            ),
          ),
        ],
      ),
      const SizedBox(height: 4),
      Text(
        pct,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: c,
          fontFamily: 'Poppins',
        ),
      ),
    ],
  );

  // ──────────────────────────────────────────────────────────────────────────
  // INTAKE EFFICIENCY
  // ──────────────────────────────────────────────────────────────────────────
  Widget _intakeEfficiency(ResponsiveHelper r) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.bgSurface,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: AppColors.accentBlue.withOpacity(0.06),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 3,
              height: 14,
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'INTAKE EFFICIENCY (%)',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                fontFamily: 'Poppins',
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _effBar(
          'ARRIVAL EFFICIENCY',
          _arrivalEfficiency / 100,
          AppColors.accentBlue,
          r,
        ),
        const SizedBox(height: 16),
        _effBar('VERIFICATION RATE', _verificationRate / 100, _blueLight, r),
      ],
    ),
  );

  Widget _effBar(String lbl, double frac, Color color, ResponsiveHelper r) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                lbl,
                style: TextStyle(
                  fontSize: r.getFontSize(11),
                  fontWeight: FontWeight.w600,
                  color: color,
                  fontFamily: 'Poppins',
                ),
              ),
              Text(
                '${(frac * 100).toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: r.getFontSize(11),
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: frac.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: AppColors.bgItem,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      );

  // ──────────────────────────────────────────────────────────────────────────
  // PROJECT DETAILS
  // ──────────────────────────────────────────────────────────────────────────
  Widget _projectDetails(ResponsiveHelper r) {
    const tabs = ['ALL', 'IN PROGRESS', 'COMPLETED', 'NOT STARTED'];
    return StatefulBuilder(
      builder: (_, __) {
        final filtered = _projects.where((p) {
          if (_projectFilter == 'ALL') return true;
          final label = (p['completionLabel'] ?? p['status'] ?? '')
              .toString()
              .toLowerCase();
          if (_projectFilter == 'IN PROGRESS')
            return label.contains('progress') || label == 'active';
          if (_projectFilter == 'COMPLETED')
            return label == 'completed' || label == 'done';
          if (_projectFilter == 'NOT STARTED')
            return label == 'not-started' ||
                label == 'not started' ||
                label == 'pending';
          return true;
        }).toList();

        return Container(
          decoration: BoxDecoration(
            color: AppColors.bgSurface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.accentBlue.withOpacity(0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Row(
                  children: [
                    // FIX: wrap accent bar + title in Expanded to prevent
                    // right overflow when title is long
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            width: 3,
                            height: 14,
                            decoration: BoxDecoration(
                              gradient: AppColors.gradient,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Project Progress',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                                fontFamily: 'Poppins',
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppColors.gradient,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$_totalProjects',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: tabs.map((t) {
                    final active = t == _projectFilter;
                    return GestureDetector(
                      onTap: () => setState(() => _projectFilter = t),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          gradient: active ? AppColors.gradient : null,
                          color: active ? null : AppColors.bgItem,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          t,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: active ? Colors.white : AppColors.textSecond,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 12),
              ...filtered.map((p) => _projRow(p, r)),
              if (_projects.isNotEmpty) ...[
                const Divider(height: 1, color: AppColors.bgItem),
                _overallCompletion(r),
              ],
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Widget _projRow(Map<String, dynamic> p, ResponsiveHelper r) {
    final name = (p['projectName'] ?? p['name'] ?? 'Unnamed').toString();
    final label = (p['completionLabel'] ?? '').toString().toLowerCase();
    final pct = _f(
      p['completionPercentage'] ?? p['completion'] ?? p['progress'] ?? 0,
    );

    Color sc;
    String sl;
    if (label == 'completed' || label == 'done') {
      sc = AppColors.accentBlue;
      sl = 'DONE';
    } else if (label == 'in-progress' || label == 'active') {
      sc = _blueLight;
      sl = 'ACTIVE';
    } else {
      sc = AppColors.textMuted;
      sl = 'NOT STARTED';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  name,
                  style: TextStyle(
                    fontSize: r.getFontSize(13),
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    fontFamily: 'Poppins',
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: sc.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  sl,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: sc,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (pct / 100).clamp(0.0, 1.0),
                    minHeight: 6,
                    backgroundColor: AppColors.bgItem,
                    valueColor: AlwaysStoppedAnimation<Color>(sc),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${pct.toStringAsFixed(0)}%',
                style: TextStyle(
                  fontSize: r.getFontSize(11),
                  color: AppColors.textSecond,
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _overallCompletion(ResponsiveHelper r) {
    final avg = _avgCompletionRate > 0
        ? _avgCompletionRate
        : (_projects.isEmpty
              ? 0.0
              : _projects.fold<double>(
                      0,
                      (a, p) =>
                          a +
                          _f(p['completionPercentage'] ?? p['completion'] ?? 0),
                    ) /
                    _projects.length);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // FIX: wrap in Row with Expanded to prevent right overflow
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  "Project's Overall Completion",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    fontFamily: 'Poppins',
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
              const SizedBox(width: 8), // FIX: gap between title and badge
              ShaderMask(
                shaderCallback: (b) => AppColors.gradient.createShader(b),
                child: Text(
                  'Avg ${avg.toStringAsFixed(1)}%',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 12,
              child: Row(
                children: [
                  if (_completedProjects > 0)
                    Flexible(
                      flex: _completedProjects,
                      child: Container(color: AppColors.accentBlue),
                    ),
                  if (_inProgressProjects > 0)
                    Flexible(
                      flex: _inProgressProjects,
                      child: Container(color: _blueLight),
                    ),
                  if (_notStartedProjects > 0)
                    Flexible(
                      flex: _notStartedProjects,
                      child: Container(color: AppColors.bgItem),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              _dotLabel(AppColors.accentBlue, 'Completed $_completedProjects'),
              _dotLabel(_blueLight, 'In Progress $_inProgressProjects'),
              _dotLabel(
                AppColors.textMuted,
                'Not Started $_notStartedProjects',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dotLabel(Color c, String t) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: c,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.textMuted.withOpacity(0.25)),
        ),
      ),
      const SizedBox(width: 4),
      Text(
        t,
        style: const TextStyle(
          fontSize: 11,
          color: AppColors.textSecond,
          fontFamily: 'Poppins',
        ),
      ),
    ],
  );

  // ──────────────────────────────────────────────────────────────────────────
  // ERROR / NO DATA
  // ──────────────────────────────────────────────────────────────────────────
  Widget _noData(ResponsiveHelper r) => Center(
    child: Text(
      'No data',
      style: TextStyle(
        color: AppColors.textMuted,
        fontFamily: 'Poppins',
        fontSize: r.getFontSize(13),
      ),
    ),
  );

  Widget _errView() => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: AppColors.textMuted),
          const SizedBox(height: 16),
          Text(
            _error ?? 'Something went wrong',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecond,
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () => _loadAll(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Retry',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Poppins',
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

// ── data classes ──────────────────────────────────────────────────────────────
class _SI {
  final String label, sub, value;
  final IconData icon;
  const _SI(this.label, this.sub, this.value, this.icon);
}

class _BarItem {
  final String label;
  final double value;
  final Color color;
  const _BarItem(this.label, this.value, this.color);
}
