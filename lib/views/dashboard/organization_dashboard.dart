// // // import 'package:flutter/material.dart';
// // // import 'package:flutter/services.dart';
// // // import 'package:flutter_bloc/flutter_bloc.dart';
// // // import 'package:shared_preferences/shared_preferences.dart';
// // // import 'package:vertical_living/bloc/organization/organization_bloc.dart';
// // // import 'package:vertical_living/bloc/organization/organization_event.dart';
// // // import 'package:vertical_living/bloc/organization/organization_state.dart';
// // // import 'package:vertical_living/models/organization.dart';
// // // import 'package:vertical_living/models/user_role.dart';
// // // import 'package:vertical_living/services/core/api_service_auth.dart';
// // // import 'package:vertical_living/utils/responsive_helper.dart';
// // // import 'package:vertical_living/utils/toast_helper.dart';
// // // import 'package:vertical_living/utils/error_helper.dart';
// // // import 'package:vertical_living/widgets/role_selection_drawer.dart';
// // // import 'package:vertical_living/views/dialogs/create_organization_dialog.dart';
// // // import 'package:vertical_living/views/auth/admin_login_page.dart';
// // // import 'package:vertical_living/views/auth/common_login_page.dart';
// // // import 'package:vertical_living/views/dashboard/organization_details_page.dart';

// // // class OrganizationDashboardPage extends StatelessWidget {
// // //   final UserRole userRole;

// // //   const OrganizationDashboardPage({
// // //     Key? key,
// // //     required this.userRole,
// // //   }) : super(key: key);

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     print('🚀 OrganizationDashboardPage: build called for role: ${userRole}');
// // //     context.read<OrganizationBloc>().add(LoadOrganizations());
// // //     return OrganizationDashboardView(userRole: userRole);
// // //   }
// // // }

// // // class OrganizationDashboardView extends StatefulWidget {
// // //   final UserRole userRole;

// // //   const OrganizationDashboardView({
// // //     Key? key,
// // //     required this.userRole,
// // //   }) : super(key: key);

// // //   @override
// // //   State<OrganizationDashboardView> createState() =>
// // //       _OrganizationDashboardViewState();
// // // }

// // // class _OrganizationDashboardViewState extends State<OrganizationDashboardView> {
// // //   DateTime? _lastPressedAt;
// // //   bool _hasTriggeredReload = false;

// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     print('🚀 OrganizationDashboard: initState called for role: ${widget.userRole}');
// // //     if (widget.userRole == UserRole.staff) {
// // //       print('📄 OrganizationDashboard: Staff user - scheduling organization load');
// // //       WidgetsBinding.instance.addPostFrameCallback((_) {
// // //         if (mounted) {
// // //           context.read<OrganizationBloc>().add(LoadOrganizations());
// // //         }
// // //       });
// // //     }
// // //   }

// // //   Future<void> _clearSessionAndRedirect() async {
// // //     print('🔐 OrganizationDashboard: Clearing session and redirecting to login');

// // //     // Clear all app data including cookies
// // //     await ApiService.clearAllAppData();

// // //     if (mounted) {
// // //       // Use pushAndRemoveUntil to completely reset the navigation stack
// // //       Navigator.pushAndRemoveUntil(
// // //         context,
// // //         MaterialPageRoute(builder: (context) => const CommonLoginPage()),
// // //         (route) => false,
// // //       );
// // //     }
// // //   }

// // //   @override
// // //   Widget build(BuildContext context) {
// // //   final responsive = ResponsiveHelper(context);

// // //   return PopScope(
// // //     canPop: false,
// // //     onPopInvoked: (didPop) {
// // //       if (didPop) return;

// // //       final now = DateTime.now();
// // //       if (_lastPressedAt == null || now.difference(_lastPressedAt!) > Duration(seconds: 2)) {
// // //         _lastPressedAt = now;
// // //         ToastHelper.showInfo('Tap again to exit');
// // //       } else {
// // //         SystemNavigator.pop();
// // //       }
// // //     },
// // //     child: Scaffold(
// // //       backgroundColor: const Color(0xFFF5F7FA),
// // //       appBar: AppBar(
// // //         backgroundColor: Colors.white,
// // //         elevation: 1,
// // //         leading: Builder(
// // //           builder: (context) => Padding(
// // //             padding: EdgeInsets.only(left: responsive.getSpacing(12)),
// // //             child: IconButton(
// // //               icon: Icon(
// // //                 Icons.menu,
// // //                 color: const Color(0xFF374151),
// // //                 size: responsive.getIconSize(24),
// // //               ),
// // //               onPressed: () {
// // //                 Scaffold.of(context).openDrawer();
// // //               },
// // //             ),
// // //           ),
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
// // //                 color: Colors.white,
// // //                 size: responsive.getIconSize(20),
// // //               ),
// // //             ),
// // //             SizedBox(width: responsive.getSpacing(12)),
// // //             Text(
// // //               'Organization',
// // //               style: TextStyle(
// // //                 fontSize: responsive.getFontSize(18),
// // //                 fontWeight: FontWeight.w600,
// // //                 color: const Color(0xFF1F2937),
// // //               ),
// // //             ),
// // //           ],
// // //         ),
// // //         actions: [
// // //           BlocBuilder<OrganizationBloc, OrganizationState>(
// // //             builder: (context, state) {
// // //               // Show Create button only when organizations are loaded and empty
// // //               final showCreateButton = state is OrganizationLoaded && state.organizations.isEmpty;

// // //               if (!showCreateButton) {
// // //                 return SizedBox.shrink();
// // //               }

// // //               return Padding(
// // //                 padding: EdgeInsets.only(right: responsive.getSpacing(12)),
// // //                 child: Center(
// // //                   child: ElevatedButton.icon(
// // //                     onPressed: () => _showCreateOrganizationDialog(context),
// // //                     style: ElevatedButton.styleFrom(
// // //                       backgroundColor: const Color(0xFF2563EB),
// // //                       shape: RoundedRectangleBorder(
// // //                         borderRadius: BorderRadius.circular(8),
// // //                       ),
// // //                       elevation: 0,
// // //                       padding: EdgeInsets.symmetric(
// // //                         horizontal: responsive.getSpacing(16),
// // //                         vertical: responsive.getSpacing(8),
// // //                       ),
// // //                     ),
// // //                     icon: Icon(
// // //                       Icons.add,
// // //                       color: Colors.white,
// // //                       size: responsive.getIconSize(18),
// // //                     ),
// // //                     label: Text(
// // //                       'Create',
// // //                       style: TextStyle(
// // //                         fontSize: responsive.getFontSize(14),
// // //                         fontWeight: FontWeight.w600,
// // //                         color: Colors.white,
// // //                       ),
// // //                     ),
// // //                   ),
// // //                 ),
// // //               );
// // //             },
// // //           ),
// // //         ],
// // //       ),
// // //         drawer: RoleSelectionDrawer(
// // //           currentRole: widget.userRole,
// // //           onRoleSelected: (role) {
// // //             Navigator.push(
// // //               context,
// // //               MaterialPageRoute(
// // //                 builder: (context) => AdminLoginPage(userRole: role),
// // //               ),
// // //             );
// // //           },
// // //         ),
// // //         body: BlocConsumer<OrganizationBloc, OrganizationState>(
// // //           listener: (context, state) {
// // //             print('🏢 OrganizationDashboard: BlocConsumer listener - state: ${state.runtimeType}');
// // //            if (state is OrganizationLoaded) {
// // //               print('✅ OrganizationDashboard: Organizations loaded successfully - ${state.organizations.length} organizations');
// // //               for (var org in state.organizations) {
// // //                  }
// // //               // Reset the reload flag when organizations are successfully loaded
// // //               _hasTriggeredReload = false;
// // //             }

// // //             if (state is OrganizationError) {
// // //               print('❌ OrganizationDashboard: Organization error - ${state.message}');
// // //               // Check if error is due to authentication issues for ALL users
// // //               if (state.message.toLowerCase().contains('unauthorized') ||
// // //                   state.message.toLowerCase().contains('401') ||
// // //                   state.message.toLowerCase().contains('session expired') ||
// // //                   state.message.toLowerCase().contains('authentication failed')) {
// // //                 print('🔐 OrganizationDashboard: Auth error detected - clearing session');
// // //                 _clearSessionAndRedirect();
// // //                 return;
// // //               }
// // //               final userFriendlyError = ErrorHelper.getUserFriendlyError(state.message, null);
// // //               ToastHelper.showError(userFriendlyError);
// // //             } else if (state is OrganizationCreated) {
// // //               print('✅ OrganizationDashboard: Organization created successfully');
// // //               ToastHelper.showSuccess('Organization created successfully!');
// // //             }
// // //           },
// // //           builder: (context, state) {
// // //             print('🎨 OrganizationDashboard: BlocConsumer builder - state: ${state.runtimeType}');

// // //             // For staff users, handle different states
// // //             if (widget.userRole == UserRole.staff) {
// // //               print('👥 OrganizationDashboard: Handling staff user states');

// // //               if (state is OrganizationLoading) {
// // //                 print('⏳ OrganizationDashboard: Staff - showing loading indicator');
// // //                 return const Center(child: CircularProgressIndicator());
// // //               }
// // //               if (state is OrganizationLoaded) {
// // //                 print('✅ OrganizationDashboard: Staff - showing organization list');
// // //                  return _buildOrganizationList(context, responsive, state.organizations);
// // //               }
// // //               if (state is OrganizationError) {
// // //                 print('❌ OrganizationDashboard: Staff - showing error state');
// // //                 return _buildStaffErrorState(context, responsive, state.message);
// // //               }
// // //               // Trigger load for initial state
// // //               print('🔄 OrganizationDashboard: Staff - initial state, showing loading');
// // //               return const Center(child: CircularProgressIndicator());
// // //             }

// // //             // For non-staff users (owners, etc.)
// // //             print('👤 OrganizationDashboard: Handling non-staff user states');

// // //             if (state is OrganizationLoading) {
// // //               print('⏳ OrganizationDashboard: Non-staff - showing loading indicator');

// // //               return const Center(child: CircularProgressIndicator());
// // //             }

// // //             if (state is OrganizationEmpty) {
// // //               print('📭 OrganizationDashboard: Non-staff - showing empty state');
// // //               return _buildEmptyState(context, responsive);
// // //             }

// // //             if (state is OrganizationLoaded) {
// // //               print('✅ OrganizationDashboard: Non-staff - showing organization list');
// // //                return _buildOrganizationList(context, responsive, state.organizations);
// // //             }

// // //             // Check if we have organizations in other states
// // //             if (state is StaffLoaded && !_hasTriggeredReload) {
// // //               // Try to get organizations from the bloc's previous state or current context
// // //               final bloc = context.read<OrganizationBloc>();
// // //               // For now, trigger a reload to get organizations back
// // //               _hasTriggeredReload = true;
// // //               WidgetsBinding.instance.addPostFrameCallback((_) {
// // //                 bloc.add(LoadOrganizations());
// // //               });
// // //               return const Center(child: CircularProgressIndicator());
// // //             }

// // //             if (state is CTOLoaded && !_hasTriggeredReload) {
// // //               final bloc = context.read<OrganizationBloc>();_hasTriggeredReload = true;
// // //               WidgetsBinding.instance.addPostFrameCallback((_) {
// // //                 bloc.add(LoadOrganizations());
// // //               });
// // //               return const Center(child: CircularProgressIndicator());
// // //             }

// // //             if (state is WorkersOfOrgLoaded && !_hasTriggeredReload) {
// // //               final bloc = context.read<OrganizationBloc>();
// // //               _hasTriggeredReload = true;
// // //               WidgetsBinding.instance.addPostFrameCallback((_) {
// // //                 bloc.add(LoadOrganizations());
// // //               });
// // //               return const Center(child: CircularProgressIndicator());
// // //             }

// // //             if (state is ClientsOfOrgLoaded && !_hasTriggeredReload) {
// // //               final bloc = context.read<OrganizationBloc>();
// // //               _hasTriggeredReload = true;
// // //               WidgetsBinding.instance.addPostFrameCallback((_) {
// // //                 bloc.add(LoadOrganizations());
// // //               });
// // //               return const Center(child: CircularProgressIndicator());
// // //             }
// // // return _buildEmptyState(context, responsive);
// // //           },
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   // ============================================
// // //   // BUILD STAFF ERROR STATE
// // //   // ============================================
// // //   Widget _buildStaffErrorState(BuildContext context, ResponsiveHelper responsive, String errorMessage) {
// // //     return Center(
// // //       child: SingleChildScrollView(
// // //         padding: EdgeInsets.all(responsive.getSpacing(24)),
// // //         child: Column(
// // //           mainAxisAlignment: MainAxisAlignment.center,
// // //           children: [
// // //             Container(
// // //               width: responsive.getIconContainerSize(120),
// // //               height: responsive.getIconContainerSize(120),
// // //               decoration: BoxDecoration(
// // //                 color: Colors.red.shade50,
// // //                 shape: BoxShape.circle,
// // //               ),
// // //               child: Icon(
// // //                 Icons.error_outline,
// // //                 size: responsive.getIconSize(60),
// // //                 color: Colors.red.shade400,
// // //               ),
// // //             ),
// // //             SizedBox(height: responsive.getSpacing(32)),
// // //             Text(
// // //               'Unable to Load Organizations Please LogOut And Login Again',
// // //               style: TextStyle(
// // //                 fontSize: responsive.getFontSize(24),
// // //                 fontWeight: FontWeight.bold,
// // //                 color: const Color(0xFF1E293B),
// // //               ),
// // //             ),
// // //             SizedBox(height: responsive.getSpacing(12)),
// // //             Text(
// // //               errorMessage,
// // //               textAlign: TextAlign.center,
// // //               style: TextStyle(
// // //                 fontSize: responsive.getFontSize(14),
// // //                 color: const Color(0xFF64748B),
// // //                 height: 1.5,
// // //               ),
// // //             ),
// // //             SizedBox(height: responsive.getSpacing(40)),
// // //             SizedBox(
// // //               width: responsive.getMaxCardWidth() * 0.8,
// // //               height: responsive.getButtonHeight(),
// // //               child: ElevatedButton.icon(
// // //                 onPressed: () {
// // //                   print('🔄 OrganizationDashboard: Staff error retry button pressed');
// // //                   context.read<OrganizationBloc>().add(LoadOrganizations());
// // //                 },
// // //                 style: ElevatedButton.styleFrom(
// // //                   backgroundColor: const Color(0xFF2563EB),
// // //                   shape: RoundedRectangleBorder(
// // //                     borderRadius: BorderRadius.circular(12),
// // //                   ),
// // //                   elevation: 0,
// // //                 ),
// // //                 icon: Icon(
// // //                   Icons.refresh,
// // //                   size: responsive.getIconSize(20),
// // //                 ),
// // //                 label: Text(
// // //                   'Try Again',
// // //                   style: TextStyle(
// // //                     fontSize: responsive.getFontSize(15),
// // //                     fontWeight: FontWeight.w600,
// // //                     color: Colors.white,
// // //                   ),
// // //                 ),
// // //               ),
// // //             ),
// // //           ],
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   // ============================================
// // //   // BUILD STAFF DASHBOARD
// // //   // ============================================
// // //   Widget _buildStaffDashboard(BuildContext context, ResponsiveHelper responsive) {
// // //     return Center(
// // //       child: SingleChildScrollView(
// // //         padding: EdgeInsets.all(responsive.getSpacing(24)),
// // //         child: Column(
// // //           mainAxisAlignment: MainAxisAlignment.center,
// // //           children: [
// // //             Container(
// // //               width: responsive.getIconContainerSize(120),
// // //               height: responsive.getIconContainerSize(120),
// // //               decoration: BoxDecoration(
// // //                 color: const Color(0xFFE0E7FF),
// // //                 shape: BoxShape.circle,
// // //               ),
// // //               child: Icon(
// // //                 Icons.people,
// // //                 size: responsive.getIconSize(60),
// // //                 color: const Color(0xFF2563EB),
// // //               ),
// // //             ),
// // //             SizedBox(height: responsive.getSpacing(32)),
// // //             Text(
// // //               'Welcome, Staff Member!',
// // //               style: TextStyle(
// // //                 fontSize: responsive.getFontSize(24),
// // //                 fontWeight: FontWeight.bold,
// // //                 color: const Color(0xFF1E293B),
// // //               ),
// // //             ),
// // //             SizedBox(height: responsive.getSpacing(12)),
// // //             Text(
// // //               'Click below to load your organization data',
// // //               textAlign: TextAlign.center,
// // //               style: TextStyle(
// // //                 fontSize: responsive.getFontSize(14),
// // //                 color: const Color(0xFF64748B),
// // //                 height: 1.5,
// // //               ),
// // //             ),
// // //             SizedBox(height: responsive.getSpacing(40)),
// // //             SizedBox(
// // //               width: responsive.getMaxCardWidth() * 0.8,
// // //               height: responsive.getButtonHeight(),
// // //               child: ElevatedButton.icon(
// // //                 onPressed: () {

// // //                   context.read<OrganizationBloc>().add(LoadOrganizations());
// // //                 },
// // //                 style: ElevatedButton.styleFrom(
// // //                   backgroundColor: const Color(0xFF2563EB),
// // //                   shape: RoundedRectangleBorder(
// // //                     borderRadius: BorderRadius.circular(12),
// // //                   ),
// // //                   elevation: 0,
// // //                 ),
// // //                 icon: Icon(
// // //                   Icons.refresh,
// // //                   size: responsive.getIconSize(20),
// // //                 ),
// // //                 label: Text(
// // //                   'Load Organizations',
// // //                   style: TextStyle(
// // //                     fontSize: responsive.getFontSize(15),
// // //                     fontWeight: FontWeight.w600,
// // //                     color: Colors.white,
// // //                   ),
// // //                 ),
// // //               ),
// // //             ),
// // //           ],
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   // ============================================
// // //   // BUILD EMPTY STATE
// // //   // ============================================
// // //   Widget _buildEmptyState(BuildContext context, ResponsiveHelper responsive) {
// // //     return Center(
// // //       child: SingleChildScrollView(
// // //         padding: EdgeInsets.all(responsive.getSpacing(24)),
// // //         child: Column(
// // //           mainAxisAlignment: MainAxisAlignment.center,
// // //           children: [
// // //             Container(
// // //               width: responsive.getIconContainerSize(120),
// // //               height: responsive.getIconContainerSize(120),
// // //               decoration: BoxDecoration(
// // //                 color: const Color(0xFFE0E7FF),
// // //                 shape: BoxShape.circle,
// // //               ),
// // //               child: Icon(
// // //                 Icons.apartment,
// // //                 size: responsive.getIconSize(60),
// // //                 color: const Color(0xFF2563EB),
// // //               ),
// // //             ),
// // //             SizedBox(height: responsive.getSpacing(32)),
// // //             Text(
// // //               'No Organizations Yet',
// // //               style: TextStyle(
// // //                 fontSize: responsive.getFontSize(24),
// // //                 fontWeight: FontWeight.bold,
// // //                 color: const Color(0xFF1E293B),
// // //               ),
// // //             ),
// // //             SizedBox(height: responsive.getSpacing(12)),
// // //             Text(
// // //               'Create your first organization to start managing your teams\nand projects effectively',
// // //               textAlign: TextAlign.center,
// // //               style: TextStyle(
// // //                 fontSize: responsive.getFontSize(14),
// // //                 color: const Color(0xFF64748B),
// // //                 height: 1.5,
// // //               ),
// // //             ),
// // //             SizedBox(height: responsive.getSpacing(40)),
// // //             _buildGettingStartedSection(responsive),
// // //             SizedBox(height: responsive.getSpacing(40)),
// // //             SizedBox(
// // //               width: responsive.getMaxCardWidth() * 0.8,
// // //               height: responsive.getButtonHeight(),
// // //               child: ElevatedButton.icon(
// // //                 onPressed: () => _showCreateOrganizationDialog(context),
// // //                 style: ElevatedButton.styleFrom(
// // //                   backgroundColor: const Color(0xFF2563EB),
// // //                   shape: RoundedRectangleBorder(
// // //                     borderRadius: BorderRadius.circular(12),
// // //                   ),
// // //                   elevation: 0,
// // //                 ),
// // //                 icon: Icon(
// // //                   Icons.add,
// // //                   size: responsive.getIconSize(20),
// // //                 ),
// // //                 label: Text(
// // //                   'Create Your First Organization',
// // //                   style: TextStyle(
// // //                     fontSize: responsive.getFontSize(15),
// // //                     fontWeight: FontWeight.w600,
// // //                     color:Colors.white,
// // //                   ),
// // //                 ),
// // //               ),
// // //             ),
// // //           ],
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   // ============================================
// // //   // BUILD GETTING STARTED SECTION
// // //   // ============================================
// // //   Widget _buildGettingStartedSection(ResponsiveHelper responsive) {
// // //     return Container(
// // //       constraints: BoxConstraints(maxWidth: responsive.getMaxCardWidth()),
// // //       padding: EdgeInsets.all(responsive.getSpacing(24)),
// // //       decoration: BoxDecoration(
// // //         color: Colors.white,
// // //         borderRadius: BorderRadius.circular(16),
// // //         boxShadow: [
// // //           BoxShadow(
// // //             color: Colors.black.withOpacity(0.05),
// // //             blurRadius: 10,
// // //             offset: const Offset(0, 4),
// // //           ),
// // //         ],
// // //       ),
// // //       child: Column(
// // //         children: [
// // //           Row(
// // //             children: [
// // //               Icon(
// // //                 Icons.rocket_launch,
// // //                 color: const Color(0xFF2563EB),
// // //                 size: responsive.getIconSize(24),
// // //               ),
// // //               SizedBox(width: responsive.getSpacing(12)),
// // //               Text(
// // //                 'Getting Started',
// // //                 style: TextStyle(
// // //                   fontSize: responsive.getFontSize(18),
// // //                   fontWeight: FontWeight.bold,
// // //                   color: const Color(0xFF1E293B),
// // //                 ),
// // //               ),
// // //             ],
// // //           ),
// // //           SizedBox(height: responsive.getSpacing(24)),
// // //           _buildStep(
// // //             responsive,
// // //             1,
// // //             'Create your organization with basic details',
// // //           ),
// // //           SizedBox(height: responsive.getSpacing(16)),
// // //           _buildStep(
// // //             responsive,
// // //             2,
// // //             'Invite team members to join your organization',
// // //           ),
// // //           SizedBox(height: responsive.getSpacing(16)),
// // //           _buildStep(
// // //             responsive,
// // //             3,
// // //             'Start managing tasks and projects together',
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   // ============================================
// // //   // BUILD STEP
// // //   // ============================================
// // //   Widget _buildStep(
// // //     ResponsiveHelper responsive,
// // //     int stepNumber,
// // //     String text,
// // //   ) {
// // //     return Row(
// // //       crossAxisAlignment: CrossAxisAlignment.start,
// // //       children: [
// // //         Container(
// // //           width: responsive.getIconContainerSize(32),
// // //           height: responsive.getIconContainerSize(32),
// // //           decoration: BoxDecoration(
// // //             color: const Color(0xFF2563EB),
// // //             shape: BoxShape.circle,
// // //           ),
// // //           child: Center(
// // //             child: Text(
// // //               stepNumber.toString(),
// // //               style: TextStyle(
// // //                 fontSize: responsive.getFontSize(14),
// // //                 fontWeight: FontWeight.bold,
// // //                 color: Colors.white,
// // //               ),
// // //             ),
// // //           ),
// // //         ),
// // //         SizedBox(width: responsive.getSpacing(16)),
// // //         Expanded(
// // //           child: Padding(
// // //             padding: EdgeInsets.only(top: responsive.getSpacing(6)),
// // //             child: Text(
// // //               text,
// // //               style: TextStyle(
// // //                 fontSize: responsive.getFontSize(14),
// // //                 color: const Color(0xFF475569),
// // //                 height: 1.5,
// // //               ),
// // //             ),
// // //           ),
// // //         ),
// // //       ],
// // //     );
// // //   }

// // //   // ============================================
// // //   // BUILD ORGANIZATION LIST - UPDATED UI
// // //   // ============================================
// // //   Widget _buildOrganizationList(
// // //     BuildContext context,
// // //     ResponsiveHelper responsive,
// // //     List<Organization> organizations,
// // //   ) {
// // //     return SingleChildScrollView(
// // //       padding: EdgeInsets.all(responsive.getSpacing(16)),
// // //       child: Column(
// // //         crossAxisAlignment: CrossAxisAlignment.start,
// // //         children: [
// // //           // Title
// // //           Padding(
// // //             padding: EdgeInsets.only(
// // //               left: responsive.getSpacing(8),
// // //               bottom: responsive.getSpacing(16),
// // //             ),
// // //             child: Text(
// // //               'Your Organization',
// // //               style: TextStyle(
// // //                 fontSize: responsive.getFontSize(20),
// // //                 fontWeight: FontWeight.bold,
// // //                 color: const Color(0xFF1F2937),
// // //               ),
// // //             ),
// // //           ),
// // //           // Organizations
// // //           ...organizations.map(
// // //             (org) => _buildOrganizationCard(context, responsive, org),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // // Widget _buildOrganizationCard(
// // //   BuildContext context,
// // //   ResponsiveHelper responsive,
// // //   Organization org,
// // // ) {
// // //   return Container(
// // //     margin: EdgeInsets.only(bottom: responsive.getSpacing(16)),
// // //     decoration: BoxDecoration(
// // //       color: Colors.white,
// // //       borderRadius: BorderRadius.circular(responsive.getSpacing(16)),
// // //       boxShadow: [
// // //         BoxShadow(
// // //           color: Colors.black.withOpacity(0.06),
// // //           blurRadius: responsive.getSpacing(8),
// // //           offset: Offset(0, responsive.getSpacing(2)),
// // //         ),
// // //       ],
// // //     ),
// // //     child: Padding(
// // //       padding: EdgeInsets.all(responsive.getSpacing(16)),
// // //       child: Column(
// // //         crossAxisAlignment: CrossAxisAlignment.start,
// // //         children: [
// // //           // ============================================
// // //           // TOP ROW: Icon, Name/Type, Menu
// // //           // ============================================
// // //           Row(
// // //             crossAxisAlignment: CrossAxisAlignment.start,
// // //             children: [
// // //               // Blue Icon Container
// // //               Container(
// // //                 width: responsive.getIconContainerSize(52),
// // //                 height: responsive.getIconContainerSize(52),
// // //                 decoration: BoxDecoration(
// // //                   color: const Color(0xFF2563EB),
// // //                   borderRadius: BorderRadius.circular(
// // //                     responsive.getSpacing(12),
// // //                   ),
// // //                 ),
// // //                 child: Icon(
// // //                   Icons.people,
// // //                   color: Colors.white,
// // //                   size: responsive.getIconSize(26),
// // //                 ),
// // //               ),
// // //               SizedBox(width: responsive.getSpacing(12)),
// // //               // Name and Type
// // //               Expanded(
// // //                 child: Column(
// // //                   crossAxisAlignment: CrossAxisAlignment.start,
// // //                   children: [
// // //                     SizedBox(height: responsive.getSpacing(2)),
// // //                     Text(
// // //                       org.name,
// // //                       style: TextStyle(
// // //                         fontSize: responsive.getFontSize(16),
// // //                         fontWeight: FontWeight.bold,
// // //                         color: const Color.fromARGB(255, 3, 43, 130),
// // //                       ),
// // //                     ),
// // //                     SizedBox(height: responsive.getSpacing(2)),
// // //                     Text(
// // //                       org.type,
// // //                       style: TextStyle(
// // //                         fontSize: responsive.getFontSize(13),
// // //                         color: const Color(0xFF2563EB),
// // //                         fontWeight: FontWeight.w500,
// // //                       ),
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ),
// // //               // Three Dot Menu
// // //               PopupMenuButton<String>(
// // //                 onSelected: (value) {
// // //                   if (value == 'delete') {
// // //                     _showDeleteConfirmation(context, org.id, org.name);
// // //                   }
// // //                 },
// // //                 itemBuilder: (BuildContext buildContext) => [
// // //                   PopupMenuItem<String>(
// // //                     value: 'delete',
// // //                     child: Row(
// // //                       children: [
// // //                         Icon(
// // //                           Icons.delete_outline,
// // //                           color: Colors.red,
// // //                           size: responsive.getIconSize(18),
// // //                         ),
// // //                         SizedBox(width: responsive.getSpacing(8)),
// // //                         Text(
// // //                           'Delete',
// // //                           style: TextStyle(
// // //                             fontSize: responsive.getFontSize(14),
// // //                           ),
// // //                         ),
// // //                       ],
// // //                     ),
// // //                   ),
// // //                 ],
// // //                 icon: Icon(
// // //                   Icons.more_vert,
// // //                   color: const Color(0xFFC5CAD1),
// // //                   size: responsive.getIconSize(20),
// // //                 ),
// // //                 padding: EdgeInsets.zero,
// // //                 constraints: BoxConstraints(
// // //                   minWidth: responsive.getSpacing(120),
// // //                 ),
// // //               ),
// // //             ],
// // //           ),
// // //           SizedBox(height: responsive.getSpacing(12)),
// // //           Divider(
// // //             color: const Color(0xFFF0F1F3),
// // //             height: responsive.getSpacing(1),
// // //             thickness: responsive.getSpacing(1),
// // //           ),
// // //           SizedBox(height: responsive.getSpacing(12)),

// // //           // ============================================
// // //           // LOCATION
// // //           // ============================================
// // //           Row(
// // //             crossAxisAlignment: CrossAxisAlignment.start,
// // //             children: [
// // //               Icon(
// // //                 Icons.location_on,
// // //                 color: const Color.fromARGB(255, 8, 91, 235),
// // //                 size: responsive.getIconSize(20),
// // //               ),
// // //               SizedBox(width: responsive.getSpacing(8)),
// // //               Expanded(
// // //                 child: Text(
// // //                   org.address,
// // //                   style: TextStyle(
// // //                     fontSize: responsive.getFontSize(13),
// // //                     color: const Color(0xFF6B7280),
// // //                   ),
// // //                   maxLines: 1,
// // //                   overflow: TextOverflow.ellipsis,
// // //                 ),
// // //               ),
// // //             ],
// // //           ),
// // //           SizedBox(height: responsive.getSpacing(8)),

// // //           // ============================================
// // //           // PHONE
// // //           // ============================================
// // //           Row(
// // //             crossAxisAlignment: CrossAxisAlignment.start,
// // //             children: [
// // //               Icon(
// // //                 Icons.phone,
// // //                 color: const Color.fromARGB(255, 6, 92, 242),
// // //                 size: responsive.getIconSize(20),
// // //               ),
// // //               SizedBox(width: responsive.getSpacing(8)),
// // //               Expanded(
// // //                 child: Text(
// // //                   org.phoneNumber,
// // //                   style: TextStyle(
// // //                     fontSize: responsive.getFontSize(13),
// // //                     color: const Color(0xFF6B7280),
// // //                   ),
// // //                   overflow: TextOverflow.ellipsis,
// // //                 ),
// // //               ),
// // //             ],
// // //           ),
// // //           SizedBox(height: responsive.getSpacing(12)),

// // //           // ============================================
// // //           // VIEW DETAILS BUTTON - Bottom Right
// // //           // ============================================
// // //           Align(
// // //             alignment: Alignment.bottomRight,
// // //             child: TextButton(
// // //               onPressed: () {
// // //                 Navigator.push(
// // //                   context,
// // //                   MaterialPageRoute(
// // //                     builder: (newContext) => BlocProvider.value(
// // //                       // ✅ Pass the BLoC to the new route
// // //                       value: context.read<OrganizationBloc>(),
// // //                       child: OrganizationDetailsPage(
// // //                         organization: org,
// // //                         userRole: widget.userRole,
// // //                       ),
// // //                     ),
// // //                   ),
// // //                 );
// // //               },
// // //               style: TextButton.styleFrom(
// // //                 backgroundColor: Colors.blue,
// // //                 padding: EdgeInsets.symmetric(
// // //                   horizontal: responsive.getSpacing(16),
// // //                   vertical: responsive.getSpacing(8),
// // //                 ),
// // //                 minimumSize: Size.zero,
// // //                 tapTargetSize: MaterialTapTargetSize.shrinkWrap,
// // //               ),
// // //               child: Text(
// // //                 'View Details',
// // //                 style: TextStyle(
// // //                   fontSize: responsive.getFontSize(13),
// // //                   fontWeight: FontWeight.w600,
// // //                   color: const Color(0xFF2563EB),
// // //                 ),
// // //               ),
// // //             )

// // //           ),
// // //         ],
// // //       ),
// // //     ));
// // // }

// // //   // ============================================
// // //   // SHOW DELETE CONFIRMATION
// // //   // ============================================
// // //   void _showDeleteConfirmation(
// // //     BuildContext context,
// // //     String id,
// // //     String name,
// // //   ) {
// // //     showDialog(
// // //       context: context,
// // //       builder: (dialogContext) => AlertDialog(
// // //         title: const Text('Delete Organization'),
// // //         content: Text('Are you sure you want to delete "$name"?'),
// // //         actions: [
// // //           TextButton(
// // //             onPressed: () => Navigator.pop(dialogContext),
// // //             child: const Text('Cancel'),
// // //           ),
// // //           TextButton(
// // //             onPressed: () {
// // //               context.read<OrganizationBloc>().add(DeleteOrganization(id));
// // //               Navigator.pop(dialogContext);
// // //               ToastHelper.showSuccess('Organization deleted');
// // //             },
// // //             child: const Text(
// // //               'Delete',
// // //               style: TextStyle(color: Colors.red),
// // //             ),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   // ============================================
// // //   // SHOW CREATE ORGANIZATION DIALOG
// // //   // ============================================
// // //   void _showCreateOrganizationDialog(BuildContext context) {
// // //     showDialog(
// // //       context: context,
// // //       builder: (dialogContext) => BlocProvider.value(
// // //         value: context.read<OrganizationBloc>(),
// // //         child: const CreateOrganizationDialog(),
// // //       ),
// // //     );
// // //   }
// // // }
// // import 'package:flutter/material.dart';
// // import 'package:flutter/services.dart';
// // import 'package:flutter_bloc/flutter_bloc.dart';
// // import 'package:shared_preferences/shared_preferences.dart';
// // import 'package:vertical_living/bloc/organization/organization_bloc.dart';
// // import 'package:vertical_living/bloc/organization/organization_event.dart';
// // import 'package:vertical_living/bloc/organization/organization_state.dart';
// // import 'package:vertical_living/models/organization.dart';
// // import 'package:vertical_living/models/user_role.dart';
// // import 'package:vertical_living/services/core/api_service_auth.dart';
// // import 'package:vertical_living/utils/responsive_helper.dart';
// // import 'package:vertical_living/utils/toast_helper.dart';
// // import 'package:vertical_living/utils/error_helper.dart';
// // import 'package:vertical_living/widgets/role_selection_drawer.dart';
// // import 'package:vertical_living/views/dialogs/create_organization_dialog.dart';
// // import 'package:vertical_living/views/auth/admin_login_page.dart';
// // import 'package:vertical_living/views/dashboard/organization_details_page.dart';

// // // ── FIX ──────────────────────────────────────────────────────────────────
// // // This page used to call Navigator.pushAndRemoveUntil(..., CommonLoginPage())
// // // directly from _clearSessionAndRedirect() whenever it hit a 401/expired
// // // session. That was a THIRD independent place (alongside CommonLoginPage's
// // // old _goToDetails and MyApp's own home: swap) deciding to show the login
// // // screen — and it bypassed MyApp's _currentIsLoggedIn entirely, so MyApp
// // // would still think the user was logged in. The next time anything caused
// // // MyApp to rebuild, it would swap `home:` right back to this dashboard,
// // // stomping the login screen that had just been pushed.
// // //
// // // Now this page takes an onSessionExpired callback from MyApp and calls
// // // that instead. MyApp is the only thing that ever decides "show login."
// // class OrganizationDashboardPage extends StatelessWidget {
// //   final UserRole userRole;
// //   const OrganizationDashboardPage({
// //     Key? key,
// //     required this.userRole,
// //   }) : super(key: key);

// //   @override
// //   Widget build(BuildContext context) {
// //     print('🚀 OrganizationDashboardPage: build called for role: ${userRole}');
// //     context.read<OrganizationBloc>().add(LoadOrganizations());
// //     return OrganizationDashboardView(
// //       userRole: userRole,
// // \    );
// //   }
// // }

// // class OrganizationDashboardView extends StatefulWidget {
// //   final UserRole userRole;
// //   //final VoidCallback onSessionExpired;

// //   const OrganizationDashboardView({
// //     Key? key,
// //     required this.userRole,
// //     //required this.onSessionExpired,
// //   }) : super(key: key);

// //   @override
// //   State<OrganizationDashboardView> createState() =>
// //       _OrganizationDashboardViewState();
// // }

// // class _OrganizationDashboardViewState extends State<OrganizationDashboardView> {
// //   DateTime? _lastPressedAt;
// //   bool _hasTriggeredReload = false;

// //   @override
// //   void initState() {
// //     super.initState();
// //     print(
// //       '🚀 OrganizationDashboard: initState called for role: ${widget.userRole}',
// //     );
// //     if (widget.userRole == UserRole.staff) {
// //       print(
// //         '📄 OrganizationDashboard: Staff user - scheduling organization load',
// //       );
// //       WidgetsBinding.instance.addPostFrameCallback((_) {
// //         if (mounted) {
// //           context.read<OrganizationBloc>().add(LoadOrganizations());
// //         }
// //       });
// //     }
// //   }

// //   Future<void> _clearSessionAndRedirect() async {
// //     print(
// //       '🔐 OrganizationDashboard: Clearing session and redirecting to login',
// //     );

// //     // Clear all app data including cookies
// //     await ApiService.clearAllAppData();

// //     // Tell MyApp the session is gone. MyApp owns the home: swap to
// //     // CommonLoginPage — this widget no longer navigates on its own.
// //     widget.onSessionExpired();
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     final responsive = ResponsiveHelper(context);

// //     return PopScope(
// //       canPop: false,
// //       onPopInvoked: (didPop) {
// //         if (didPop) return;

// //         final now = DateTime.now();
// //         if (_lastPressedAt == null ||
// //             now.difference(_lastPressedAt!) > Duration(seconds: 2)) {
// //           _lastPressedAt = now;
// //           ToastHelper.showInfo('Tap again to exit');
// //         } else {
// //           SystemNavigator.pop();
// //         }
// //       },
// //       child: Scaffold(
// //         backgroundColor: const Color(0xFFF5F7FA),
// //         appBar: AppBar(
// //           backgroundColor: Colors.white,
// //           elevation: 1,
// //           leading: Builder(
// //             builder: (context) => Padding(
// //               padding: EdgeInsets.only(left: responsive.getSpacing(12)),
// //               child: IconButton(
// //                 icon: Icon(
// //                   Icons.menu,
// //                   color: const Color(0xFF374151),
// //                   size: responsive.getIconSize(24),
// //                 ),
// //                 onPressed: () {
// //                   Scaffold.of(context).openDrawer();
// //                 },
// //               ),
// //             ),
// //           ),
// //           title: Row(
// //             children: [
// //               Container(
// //                 width: responsive.getIconContainerSize(36),
// //                 height: responsive.getIconContainerSize(36),
// //                 decoration: BoxDecoration(
// //                   color: const Color(0xFF2563EB),
// //                   borderRadius: BorderRadius.circular(6),
// //                 ),
// //                 child: Icon(
// //                   Icons.apartment,
// //                   color: Colors.white,
// //                   size: responsive.getIconSize(20),
// //                 ),
// //               ),
// //               SizedBox(width: responsive.getSpacing(12)),
// //               Text(
// //                 'Organization',
// //                 style: TextStyle(
// //                   fontSize: responsive.getFontSize(18),
// //                   fontWeight: FontWeight.w600,
// //                   color: const Color(0xFF1F2937),
// //                 ),
// //               ),
// //             ],
// //           ),
// //           actions: [
// //             BlocBuilder<OrganizationBloc, OrganizationState>(
// //               builder: (context, state) {
// //                 // Show Create button only when organizations are loaded and empty
// //                 final showCreateButton =
// //                     state is OrganizationLoaded && state.organizations.isEmpty;

// //                 if (!showCreateButton) {
// //                   return SizedBox.shrink();
// //                 }

// //                 return Padding(
// //                   padding: EdgeInsets.only(right: responsive.getSpacing(12)),
// //                   child: Center(
// //                     child: ElevatedButton.icon(
// //                       onPressed: () => _showCreateOrganizationDialog(context),
// //                       style: ElevatedButton.styleFrom(
// //                         backgroundColor: const Color(0xFF2563EB),
// //                         shape: RoundedRectangleBorder(
// //                           borderRadius: BorderRadius.circular(8),
// //                         ),
// //                         elevation: 0,
// //                         padding: EdgeInsets.symmetric(
// //                           horizontal: responsive.getSpacing(16),
// //                           vertical: responsive.getSpacing(8),
// //                         ),
// //                       ),
// //                       icon: Icon(
// //                         Icons.add,
// //                         color: Colors.white,
// //                         size: responsive.getIconSize(18),
// //                       ),
// //                       label: Text(
// //                         'Create',
// //                         style: TextStyle(
// //                           fontSize: responsive.getFontSize(14),
// //                           fontWeight: FontWeight.w600,
// //                           color: Colors.white,
// //                         ),
// //                       ),
// //                     ),
// //                   ),
// //                 );
// //               },
// //             ),
// //           ],
// //         ),
// //         drawer: RoleSelectionDrawer(
// //           currentRole: widget.userRole,
// //           onRoleSelected: (role) {
// //             Navigator.push(
// //               context,
// //               MaterialPageRoute(
// //                 builder: (context) => AdminLoginPage(userRole: role),
// //               ),
// //             );
// //           },
// //         ),
// //         body: BlocConsumer<OrganizationBloc, OrganizationState>(
// //           listener: (context, state) {
// //             print(
// //               '🏢 OrganizationDashboard: BlocConsumer listener - state: ${state.runtimeType}',
// //             );
// //             if (state is OrganizationLoaded) {
// //               print(
// //                 '✅ OrganizationDashboard: Organizations loaded successfully - ${state.organizations.length} organizations',
// //               );
// //               for (var org in state.organizations) {}
// //               // Reset the reload flag when organizations are successfully loaded
// //               _hasTriggeredReload = false;
// //             }

// //             if (state is OrganizationError) {
// //               print(
// //                 '❌ OrganizationDashboard: Organization error - ${state.message}',
// //               );
// //               // Check if error is due to authentication issues for ALL users
// //               if (state.message.toLowerCase().contains('unauthorized') ||
// //                   state.message.toLowerCase().contains('401') ||
// //                   state.message.toLowerCase().contains('session expired') ||
// //                   state.message.toLowerCase().contains(
// //                     'authentication failed',
// //                   )) {
// //                 print(
// //                   '🔐 OrganizationDashboard: Auth error detected - clearing session',
// //                 );
// //                 _clearSessionAndRedirect();
// //                 return;
// //               }
// //               final userFriendlyError = ErrorHelper.getUserFriendlyError(
// //                 state.message,
// //                 null,
// //               );
// //               ToastHelper.showError(userFriendlyError);
// //             } else if (state is OrganizationCreated) {
// //               print(
// //                 '✅ OrganizationDashboard: Organization created successfully',
// //               );
// //               ToastHelper.showSuccess('Organization created successfully!');
// //             }
// //           },
// //           builder: (context, state) {
// //             print(
// //               '🎨 OrganizationDashboard: BlocConsumer builder - state: ${state.runtimeType}',
// //             );

// //             // For staff users, handle different states
// //             if (widget.userRole == UserRole.staff) {
// //               print('👥 OrganizationDashboard: Handling staff user states');

// //               if (state is OrganizationLoading) {
// //                 print(
// //                   '⏳ OrganizationDashboard: Staff - showing loading indicator',
// //                 );
// //                 return const Center(child: CircularProgressIndicator());
// //               }
// //               if (state is OrganizationLoaded) {
// //                 print(
// //                   '✅ OrganizationDashboard: Staff - showing organization list',
// //                 );
// //                 return _buildOrganizationList(
// //                   context,
// //                   responsive,
// //                   state.organizations,
// //                 );
// //               }
// //               if (state is OrganizationError) {
// //                 print('❌ OrganizationDashboard: Staff - showing error state');
// //                 return _buildStaffErrorState(
// //                   context,
// //                   responsive,
// //                   state.message,
// //                 );
// //               }
// //               // Trigger load for initial state
// //               print(
// //                 '🔄 OrganizationDashboard: Staff - initial state, showing loading',
// //               );
// //               return const Center(child: CircularProgressIndicator());
// //             }

// //             // For non-staff users (owners, etc.)
// //             print('👤 OrganizationDashboard: Handling non-staff user states');

// //             if (state is OrganizationLoading) {
// //               print(
// //                 '⏳ OrganizationDashboard: Non-staff - showing loading indicator',
// //               );

// //               return const Center(child: CircularProgressIndicator());
// //             }

// //             if (state is OrganizationEmpty) {
// //               print(
// //                 '📭 OrganizationDashboard: Non-staff - showing empty state',
// //               );
// //               return _buildEmptyState(context, responsive);
// //             }

// //             if (state is OrganizationLoaded) {
// //               print(
// //                 '✅ OrganizationDashboard: Non-staff - showing organization list',
// //               );
// //               return _buildOrganizationList(
// //                 context,
// //                 responsive,
// //                 state.organizations,
// //               );
// //             }

// //             // Check if we have organizations in other states
// //             if (state is StaffLoaded && !_hasTriggeredReload) {
// //               // Try to get organizations from the bloc's previous state or current context
// //               final bloc = context.read<OrganizationBloc>();
// //               // For now, trigger a reload to get organizations back
// //               _hasTriggeredReload = true;
// //               WidgetsBinding.instance.addPostFrameCallback((_) {
// //                 bloc.add(LoadOrganizations());
// //               });
// //               return const Center(child: CircularProgressIndicator());
// //             }

// //             if (state is CTOLoaded && !_hasTriggeredReload) {
// //               final bloc = context.read<OrganizationBloc>();
// //               _hasTriggeredReload = true;
// //               WidgetsBinding.instance.addPostFrameCallback((_) {
// //                 bloc.add(LoadOrganizations());
// //               });
// //               return const Center(child: CircularProgressIndicator());
// //             }

// //             if (state is WorkersOfOrgLoaded && !_hasTriggeredReload) {
// //               final bloc = context.read<OrganizationBloc>();
// //               _hasTriggeredReload = true;
// //               WidgetsBinding.instance.addPostFrameCallback((_) {
// //                 bloc.add(LoadOrganizations());
// //               });
// //               return const Center(child: CircularProgressIndicator());
// //             }

// //             if (state is ClientsOfOrgLoaded && !_hasTriggeredReload) {
// //               final bloc = context.read<OrganizationBloc>();
// //               _hasTriggeredReload = true;
// //               WidgetsBinding.instance.addPostFrameCallback((_) {
// //                 bloc.add(LoadOrganizations());
// //               });
// //               return const Center(child: CircularProgressIndicator());
// //             }
// //             return _buildEmptyState(context, responsive);
// //           },
// //         ),
// //       ),
// //     );
// //   }

// //   // ============================================
// //   // BUILD STAFF ERROR STATE
// //   // ============================================
// //   Widget _buildStaffErrorState(
// //     BuildContext context,
// //     ResponsiveHelper responsive,
// //     String errorMessage,
// //   ) {
// //     return Center(
// //       child: SingleChildScrollView(
// //         padding: EdgeInsets.all(responsive.getSpacing(24)),
// //         child: Column(
// //           mainAxisAlignment: MainAxisAlignment.center,
// //           children: [
// //             Container(
// //               width: responsive.getIconContainerSize(120),
// //               height: responsive.getIconContainerSize(120),
// //               decoration: BoxDecoration(
// //                 color: Colors.red.shade50,
// //                 shape: BoxShape.circle,
// //               ),
// //               child: Icon(
// //                 Icons.error_outline,
// //                 size: responsive.getIconSize(60),
// //                 color: Colors.red.shade400,
// //               ),
// //             ),
// //             SizedBox(height: responsive.getSpacing(32)),
// //             Text(
// //               'Unable to Load Organizations Please LogOut And Login Again',
// //               style: TextStyle(
// //                 fontSize: responsive.getFontSize(24),
// //                 fontWeight: FontWeight.bold,
// //                 color: const Color(0xFF1E293B),
// //               ),
// //             ),
// //             SizedBox(height: responsive.getSpacing(12)),
// //             Text(
// //               errorMessage,
// //               textAlign: TextAlign.center,
// //               style: TextStyle(
// //                 fontSize: responsive.getFontSize(14),
// //                 color: const Color(0xFF64748B),
// //                 height: 1.5,
// //               ),
// //             ),
// //             SizedBox(height: responsive.getSpacing(40)),
// //             SizedBox(
// //               width: responsive.getMaxCardWidth() * 0.8,
// //               height: responsive.getButtonHeight(),
// //               child: ElevatedButton.icon(
// //                 onPressed: () {
// //                   print(
// //                     '🔄 OrganizationDashboard: Staff error retry button pressed',
// //                   );
// //                   context.read<OrganizationBloc>().add(LoadOrganizations());
// //                 },
// //                 style: ElevatedButton.styleFrom(
// //                   backgroundColor: const Color(0xFF2563EB),
// //                   shape: RoundedRectangleBorder(
// //                     borderRadius: BorderRadius.circular(12),
// //                   ),
// //                   elevation: 0,
// //                 ),
// //                 icon: Icon(Icons.refresh, size: responsive.getIconSize(20)),
// //                 label: Text(
// //                   'Try Again',
// //                   style: TextStyle(
// //                     fontSize: responsive.getFontSize(15),
// //                     fontWeight: FontWeight.w600,
// //                     color: Colors.white,
// //                   ),
// //                 ),
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   // ============================================
// //   // BUILD STAFF DASHBOARD
// //   // ============================================
// //   Widget _buildStaffDashboard(
// //     BuildContext context,
// //     ResponsiveHelper responsive,
// //   ) {
// //     return Center(
// //       child: SingleChildScrollView(
// //         padding: EdgeInsets.all(responsive.getSpacing(24)),
// //         child: Column(
// //           mainAxisAlignment: MainAxisAlignment.center,
// //           children: [
// //             Container(
// //               width: responsive.getIconContainerSize(120),
// //               height: responsive.getIconContainerSize(120),
// //               decoration: BoxDecoration(
// //                 color: const Color(0xFFE0E7FF),
// //                 shape: BoxShape.circle,
// //               ),
// //               child: Icon(
// //                 Icons.people,
// //                 size: responsive.getIconSize(60),
// //                 color: const Color(0xFF2563EB),
// //               ),
// //             ),
// //             SizedBox(height: responsive.getSpacing(32)),
// //             Text(
// //               'Welcome, Staff Member!',
// //               style: TextStyle(
// //                 fontSize: responsive.getFontSize(24),
// //                 fontWeight: FontWeight.bold,
// //                 color: const Color(0xFF1E293B),
// //               ),
// //             ),
// //             SizedBox(height: responsive.getSpacing(12)),
// //             Text(
// //               'Click below to load your organization data',
// //               textAlign: TextAlign.center,
// //               style: TextStyle(
// //                 fontSize: responsive.getFontSize(14),
// //                 color: const Color(0xFF64748B),
// //                 height: 1.5,
// //               ),
// //             ),
// //             SizedBox(height: responsive.getSpacing(40)),
// //             SizedBox(
// //               width: responsive.getMaxCardWidth() * 0.8,
// //               height: responsive.getButtonHeight(),
// //               child: ElevatedButton.icon(
// //                 onPressed: () {
// //                   context.read<OrganizationBloc>().add(LoadOrganizations());
// //                 },
// //                 style: ElevatedButton.styleFrom(
// //                   backgroundColor: const Color(0xFF2563EB),
// //                   shape: RoundedRectangleBorder(
// //                     borderRadius: BorderRadius.circular(12),
// //                   ),
// //                   elevation: 0,
// //                 ),
// //                 icon: Icon(Icons.refresh, size: responsive.getIconSize(20)),
// //                 label: Text(
// //                   'Load Organizations',
// //                   style: TextStyle(
// //                     fontSize: responsive.getFontSize(15),
// //                     fontWeight: FontWeight.w600,
// //                     color: Colors.white,
// //                   ),
// //                 ),
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   // ============================================
// //   // BUILD EMPTY STATE
// //   // ============================================
// //   Widget _buildEmptyState(BuildContext context, ResponsiveHelper responsive) {
// //     return Center(
// //       child: SingleChildScrollView(
// //         padding: EdgeInsets.all(responsive.getSpacing(24)),
// //         child: Column(
// //           mainAxisAlignment: MainAxisAlignment.center,
// //           children: [
// //             Container(
// //               width: responsive.getIconContainerSize(120),
// //               height: responsive.getIconContainerSize(120),
// //               decoration: BoxDecoration(
// //                 color: const Color(0xFFE0E7FF),
// //                 shape: BoxShape.circle,
// //               ),
// //               child: Icon(
// //                 Icons.apartment,
// //                 size: responsive.getIconSize(60),
// //                 color: const Color(0xFF2563EB),
// //               ),
// //             ),
// //             SizedBox(height: responsive.getSpacing(32)),
// //             Text(
// //               'No Organizations Yet',
// //               style: TextStyle(
// //                 fontSize: responsive.getFontSize(24),
// //                 fontWeight: FontWeight.bold,
// //                 color: const Color(0xFF1E293B),
// //               ),
// //             ),
// //             SizedBox(height: responsive.getSpacing(12)),
// //             Text(
// //               'Create your first organization to start managing your teams\nand projects effectively',
// //               textAlign: TextAlign.center,
// //               style: TextStyle(
// //                 fontSize: responsive.getFontSize(14),
// //                 color: const Color(0xFF64748B),
// //                 height: 1.5,
// //               ),
// //             ),
// //             SizedBox(height: responsive.getSpacing(40)),
// //             _buildGettingStartedSection(responsive),
// //             SizedBox(height: responsive.getSpacing(40)),
// //             SizedBox(
// //               width: responsive.getMaxCardWidth() * 0.8,
// //               height: responsive.getButtonHeight(),
// //               child: ElevatedButton.icon(
// //                 onPressed: () => _showCreateOrganizationDialog(context),
// //                 style: ElevatedButton.styleFrom(
// //                   backgroundColor: const Color(0xFF2563EB),
// //                   shape: RoundedRectangleBorder(
// //                     borderRadius: BorderRadius.circular(12),
// //                   ),
// //                   elevation: 0,
// //                 ),
// //                 icon: Icon(Icons.add, size: responsive.getIconSize(20)),
// //                 label: Text(
// //                   'Create Your First Organization',
// //                   style: TextStyle(
// //                     fontSize: responsive.getFontSize(15),
// //                     fontWeight: FontWeight.w600,
// //                     color: Colors.white,
// //                   ),
// //                 ),
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   // ============================================
// //   // BUILD GETTING STARTED SECTION
// //   // ============================================
// //   Widget _buildGettingStartedSection(ResponsiveHelper responsive) {
// //     return Container(
// //       constraints: BoxConstraints(maxWidth: responsive.getMaxCardWidth()),
// //       padding: EdgeInsets.all(responsive.getSpacing(24)),
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(16),
// //         boxShadow: [
// //           BoxShadow(
// //             color: Colors.black.withOpacity(0.05),
// //             blurRadius: 10,
// //             offset: const Offset(0, 4),
// //           ),
// //         ],
// //       ),
// //       child: Column(
// //         children: [
// //           Row(
// //             children: [
// //               Icon(
// //                 Icons.rocket_launch,
// //                 color: const Color(0xFF2563EB),
// //                 size: responsive.getIconSize(24),
// //               ),
// //               SizedBox(width: responsive.getSpacing(12)),
// //               Text(
// //                 'Getting Started',
// //                 style: TextStyle(
// //                   fontSize: responsive.getFontSize(18),
// //                   fontWeight: FontWeight.bold,
// //                   color: const Color(0xFF1E293B),
// //                 ),
// //               ),
// //             ],
// //           ),
// //           SizedBox(height: responsive.getSpacing(24)),
// //           _buildStep(
// //             responsive,
// //             1,
// //             'Create your organization with basic details',
// //           ),
// //           SizedBox(height: responsive.getSpacing(16)),
// //           _buildStep(
// //             responsive,
// //             2,
// //             'Invite team members to join your organization',
// //           ),
// //           SizedBox(height: responsive.getSpacing(16)),
// //           _buildStep(
// //             responsive,
// //             3,
// //             'Start managing tasks and projects together',
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   // ============================================
// //   // BUILD STEP
// //   // ============================================
// //   Widget _buildStep(ResponsiveHelper responsive, int stepNumber, String text) {
// //     return Row(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         Container(
// //           width: responsive.getIconContainerSize(32),
// //           height: responsive.getIconContainerSize(32),
// //           decoration: BoxDecoration(
// //             color: const Color(0xFF2563EB),
// //             shape: BoxShape.circle,
// //           ),
// //           child: Center(
// //             child: Text(
// //               stepNumber.toString(),
// //               style: TextStyle(
// //                 fontSize: responsive.getFontSize(14),
// //                 fontWeight: FontWeight.bold,
// //                 color: Colors.white,
// //               ),
// //             ),
// //           ),
// //         ),
// //         SizedBox(width: responsive.getSpacing(16)),
// //         Expanded(
// //           child: Padding(
// //             padding: EdgeInsets.only(top: responsive.getSpacing(6)),
// //             child: Text(
// //               text,
// //               style: TextStyle(
// //                 fontSize: responsive.getFontSize(14),
// //                 color: const Color(0xFF475569),
// //                 height: 1.5,
// //               ),
// //             ),
// //           ),
// //         ),
// //       ],
// //     );
// //   }

// //   // ============================================
// //   // BUILD ORGANIZATION LIST - UPDATED UI
// //   // ============================================
// //   Widget _buildOrganizationList(
// //     BuildContext context,
// //     ResponsiveHelper responsive,
// //     List<Organization> organizations,
// //   ) {
// //     return SingleChildScrollView(
// //       padding: EdgeInsets.all(responsive.getSpacing(16)),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           // Title
// //           Padding(
// //             padding: EdgeInsets.only(
// //               left: responsive.getSpacing(8),
// //               bottom: responsive.getSpacing(16),
// //             ),
// //             child: Text(
// //               'Your Organization',
// //               style: TextStyle(
// //                 fontSize: responsive.getFontSize(20),
// //                 fontWeight: FontWeight.bold,
// //                 color: const Color(0xFF1F2937),
// //               ),
// //             ),
// //           ),
// //           // Organizations
// //           ...organizations.map(
// //             (org) => _buildOrganizationCard(context, responsive, org),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildOrganizationCard(
// //     BuildContext context,
// //     ResponsiveHelper responsive,
// //     Organization org,
// //   ) {
// //     return Container(
// //       margin: EdgeInsets.only(bottom: responsive.getSpacing(16)),
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(responsive.getSpacing(16)),
// //         boxShadow: [
// //           BoxShadow(
// //             color: Colors.black.withOpacity(0.06),
// //             blurRadius: responsive.getSpacing(8),
// //             offset: Offset(0, responsive.getSpacing(2)),
// //           ),
// //         ],
// //       ),
// //       child: Padding(
// //         padding: EdgeInsets.all(responsive.getSpacing(16)),
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             // ============================================
// //             // TOP ROW: Icon, Name/Type, Menu
// //             // ============================================
// //             Row(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 // Blue Icon Container
// //                 Container(
// //                   width: responsive.getIconContainerSize(52),
// //                   height: responsive.getIconContainerSize(52),
// //                   decoration: BoxDecoration(
// //                     color: const Color(0xFF2563EB),
// //                     borderRadius: BorderRadius.circular(
// //                       responsive.getSpacing(12),
// //                     ),
// //                   ),
// //                   child: Icon(
// //                     Icons.people,
// //                     color: Colors.white,
// //                     size: responsive.getIconSize(26),
// //                   ),
// //                 ),
// //                 SizedBox(width: responsive.getSpacing(12)),
// //                 // Name and Type
// //                 Expanded(
// //                   child: Column(
// //                     crossAxisAlignment: CrossAxisAlignment.start,
// //                     children: [
// //                       SizedBox(height: responsive.getSpacing(2)),
// //                       Text(
// //                         org.name,
// //                         style: TextStyle(
// //                           fontSize: responsive.getFontSize(16),
// //                           fontWeight: FontWeight.bold,
// //                           color: const Color.fromARGB(255, 3, 43, 130),
// //                         ),
// //                       ),
// //                       SizedBox(height: responsive.getSpacing(2)),
// //                       Text(
// //                         org.type,
// //                         style: TextStyle(
// //                           fontSize: responsive.getFontSize(13),
// //                           color: const Color(0xFF2563EB),
// //                           fontWeight: FontWeight.w500,
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //                 // Three Dot Menu
// //                 PopupMenuButton<String>(
// //                   onSelected: (value) {
// //                     if (value == 'delete') {
// //                       _showDeleteConfirmation(context, org.id, org.name);
// //                     }
// //                   },
// //                   itemBuilder: (BuildContext buildContext) => [
// //                     PopupMenuItem<String>(
// //                       value: 'delete',
// //                       child: Row(
// //                         children: [
// //                           Icon(
// //                             Icons.delete_outline,
// //                             color: Colors.red,
// //                             size: responsive.getIconSize(18),
// //                           ),
// //                           SizedBox(width: responsive.getSpacing(8)),
// //                           Text(
// //                             'Delete',
// //                             style: TextStyle(
// //                               fontSize: responsive.getFontSize(14),
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //                   ],
// //                   icon: Icon(
// //                     Icons.more_vert,
// //                     color: const Color(0xFFC5CAD1),
// //                     size: responsive.getIconSize(20),
// //                   ),
// //                   padding: EdgeInsets.zero,
// //                   constraints: BoxConstraints(
// //                     minWidth: responsive.getSpacing(120),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //             SizedBox(height: responsive.getSpacing(12)),
// //             Divider(
// //               color: const Color(0xFFF0F1F3),
// //               height: responsive.getSpacing(1),
// //               thickness: responsive.getSpacing(1),
// //             ),
// //             SizedBox(height: responsive.getSpacing(12)),

// //             // ============================================
// //             // LOCATION
// //             // ============================================
// //             Row(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Icon(
// //                   Icons.location_on,
// //                   color: const Color.fromARGB(255, 8, 91, 235),
// //                   size: responsive.getIconSize(20),
// //                 ),
// //                 SizedBox(width: responsive.getSpacing(8)),
// //                 Expanded(
// //                   child: Text(
// //                     org.address,
// //                     style: TextStyle(
// //                       fontSize: responsive.getFontSize(13),
// //                       color: const Color(0xFF6B7280),
// //                     ),
// //                     maxLines: 1,
// //                     overflow: TextOverflow.ellipsis,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //             SizedBox(height: responsive.getSpacing(8)),

// //             // ============================================
// //             // PHONE
// //             // ============================================
// //             Row(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Icon(
// //                   Icons.phone,
// //                   color: const Color.fromARGB(255, 6, 92, 242),
// //                   size: responsive.getIconSize(20),
// //                 ),
// //                 SizedBox(width: responsive.getSpacing(8)),
// //                 Expanded(
// //                   child: Text(
// //                     org.phoneNumber,
// //                     style: TextStyle(
// //                       fontSize: responsive.getFontSize(13),
// //                       color: const Color(0xFF6B7280),
// //                     ),
// //                     overflow: TextOverflow.ellipsis,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //             SizedBox(height: responsive.getSpacing(12)),

// //             // ============================================
// //             // VIEW DETAILS BUTTON - Bottom Right
// //             // ============================================
// //             Align(
// //               alignment: Alignment.bottomRight,
// //               child: TextButton(
// //                 onPressed: () {
// //                   Navigator.push(
// //                     context,
// //                     MaterialPageRoute(
// //                       builder: (newContext) => BlocProvider.value(
// //                         // ✅ Pass the BLoC to the new route
// //                         value: context.read<OrganizationBloc>(),
// //                         child: OrganizationDetailsPage(
// //                           organization: org,
// //                           userRole: widget.userRole,
// //                         ),
// //                       ),
// //                     ),
// //                   );
// //                 },
// //                 style: TextButton.styleFrom(
// //                   backgroundColor: Colors.blue,
// //                   padding: EdgeInsets.symmetric(
// //                     horizontal: responsive.getSpacing(16),
// //                     vertical: responsive.getSpacing(8),
// //                   ),
// //                   minimumSize: Size.zero,
// //                   tapTargetSize: MaterialTapTargetSize.shrinkWrap,
// //                 ),
// //                 child: Text(
// //                   'View Details',
// //                   style: TextStyle(
// //                     fontSize: responsive.getFontSize(13),
// //                     fontWeight: FontWeight.w600,
// //                     color: const Color(0xFF2563EB),
// //                   ),
// //                 ),
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   // ============================================
// //   // SHOW DELETE CONFIRMATION
// //   // ============================================
// //   void _showDeleteConfirmation(BuildContext context, String id, String name) {
// //     showDialog(
// //       context: context,
// //       builder: (dialogContext) => AlertDialog(
// //         title: const Text('Delete Organization'),
// //         content: Text('Are you sure you want to delete "$name"?'),
// //         actions: [
// //           TextButton(
// //             onPressed: () => Navigator.pop(dialogContext),
// //             child: const Text('Cancel'),
// //           ),
// //           TextButton(
// //             onPressed: () {
// //               context.read<OrganizationBloc>().add(DeleteOrganization(id));
// //               Navigator.pop(dialogContext);
// //               ToastHelper.showSuccess('Organization deleted');
// //             },
// //             child: const Text('Delete', style: TextStyle(color: Colors.red)),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   // ============================================
// //   // SHOW CREATE ORGANIZATION DIALOG
// //   // ============================================
// //   void _showCreateOrganizationDialog(BuildContext context) {
// //     showDialog(
// //       context: context,
// //       builder: (dialogContext) => BlocProvider.value(
// //         value: context.read<OrganizationBloc>(),
// //         child: const CreateOrganizationDialog(),
// //       ),
// //     );
// //   }
// // }
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:vertical_living/bloc/organization/organization_bloc.dart';
// import 'package:vertical_living/bloc/organization/organization_event.dart';
// import 'package:vertical_living/bloc/organization/organization_state.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/utils/error_helper.dart';
// import 'package:vertical_living/widgets/role_selection_drawer.dart';
// import 'package:vertical_living/views/dialogs/create_organization_dialog.dart';
// import 'package:vertical_living/views/auth/admin_login_page.dart';
// import 'package:vertical_living/views/dashboard/organization_details_page.dart';

// // ── FIX ──────────────────────────────────────────────────────────────────
// // This page used to call Navigator.pushAndRemoveUntil(..., CommonLoginPage())
// // directly from _clearSessionAndRedirect() whenever it hit a 401/expired
// // session. That was a THIRD independent place (alongside CommonLoginPage's
// // old _goToDetails and MyApp's own home: swap) deciding to show the login
// // screen — and it bypassed MyApp's _currentIsLoggedIn entirely, so MyApp
// // would still think the user was logged in. The next time anything caused
// // MyApp to rebuild, it would swap `home:` right back to this dashboard,
// // stomping the login screen that had just been pushed.
// //
// // Now this page takes an onSessionExpired callback from MyApp and calls
// // that instead. MyApp is the only thing that ever decides "show login."
// class OrganizationDashboardPage extends StatelessWidget {
//   final UserRole userRole;

//   const OrganizationDashboardPage({Key? key, required this.userRole})
//     : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     print('🚀 OrganizationDashboardPage: build called for role: ${userRole}');
//     context.read<OrganizationBloc>().add(LoadOrganizations());
//     return OrganizationDashboardView(userRole: userRole);
//   }
// }

// class OrganizationDashboardView extends StatefulWidget {
//   final UserRole userRole;

//   const OrganizationDashboardView({Key? key, required this.userRole})
//     : super(key: key);

//   @override
//   State<OrganizationDashboardView> createState() =>
//       _OrganizationDashboardViewState();
// }

// class _OrganizationDashboardViewState extends State<OrganizationDashboardView> {
//   DateTime? _lastPressedAt;
//   bool _hasTriggeredReload = false;

//   @override
//   void initState() {
//     super.initState();
//     print(
//       '🚀 OrganizationDashboard: initState called for role: ${widget.userRole}',
//     );
//     if (widget.userRole == UserRole.staff) {
//       print(
//         '📄 OrganizationDashboard: Staff user - scheduling organization load',
//       );
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         if (mounted) {
//           context.read<OrganizationBloc>().add(LoadOrganizations());
//         }
//       });
//     }
//   }

//   Future<void> _clearSessionAndRedirect() async {
//     print(
//       '🔐 OrganizationDashboard: Clearing session and redirecting to login',
//     );

//     // Clear all app data including cookies
//     await ApiService.clearAllAppData();

//     // Tell MyApp the session is gone. MyApp owns the home: swap to
//     // CommonLoginPage — this widget no longer navigates on its own.
//     // widget.onSessionExpired();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);

//     return PopScope(
//       canPop: false,
//       onPopInvoked: (didPop) {
//         if (didPop) return;

//         final now = DateTime.now();
//         if (_lastPressedAt == null ||
//             now.difference(_lastPressedAt!) > Duration(seconds: 2)) {
//           _lastPressedAt = now;
//           ToastHelper.showInfo('Tap again to exit');
//         } else {
//           SystemNavigator.pop();
//         }
//       },
//       child: Scaffold(
//         backgroundColor: const Color(0xFFF5F7FA),
//         appBar: AppBar(
//           backgroundColor: Colors.white,
//           elevation: 1,
//           leading: Builder(
//             builder: (context) => Padding(
//               padding: EdgeInsets.only(left: responsive.getSpacing(12)),
//               child: IconButton(
//                 icon: Icon(
//                   Icons.menu,
//                   color: const Color(0xFF374151),
//                   size: responsive.getIconSize(24),
//                 ),
//                 onPressed: () {
//                   Scaffold.of(context).openDrawer();
//                 },
//               ),
//             ),
//           ),
//           title: Row(
//             children: [
//               Container(
//                 width: responsive.getIconContainerSize(36),
//                 height: responsive.getIconContainerSize(36),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF2563EB),
//                   borderRadius: BorderRadius.circular(6),
//                 ),
//                 child: Icon(
//                   Icons.apartment,
//                   color: Colors.white,
//                   size: responsive.getIconSize(20),
//                 ),
//               ),
//               SizedBox(width: responsive.getSpacing(12)),
//               Text(
//                 'Organization',
//                 style: TextStyle(
//                   fontSize: responsive.getFontSize(18),
//                   fontWeight: FontWeight.w600,
//                   color: const Color(0xFF1F2937),
//                 ),
//               ),
//             ],
//           ),
//           actions: [
//             BlocBuilder<OrganizationBloc, OrganizationState>(
//               builder: (context, state) {
//                 // Show Create button only when organizations are loaded and empty
//                 final showCreateButton =
//                     state is OrganizationLoaded && state.organizations.isEmpty;

//                 if (!showCreateButton) {
//                   return SizedBox.shrink();
//                 }

//                 return Padding(
//                   padding: EdgeInsets.only(right: responsive.getSpacing(12)),
//                   child: Center(
//                     child: ElevatedButton.icon(
//                       onPressed: () => _showCreateOrganizationDialog(context),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: const Color(0xFF2563EB),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         elevation: 0,
//                         padding: EdgeInsets.symmetric(
//                           horizontal: responsive.getSpacing(16),
//                           vertical: responsive.getSpacing(8),
//                         ),
//                       ),
//                       icon: Icon(
//                         Icons.add,
//                         color: Colors.white,
//                         size: responsive.getIconSize(18),
//                       ),
//                       label: Text(
//                         'Create',
//                         style: TextStyle(
//                           fontSize: responsive.getFontSize(14),
//                           fontWeight: FontWeight.w600,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ],
//         ),
//         drawer: RoleSelectionDrawer(
//           currentRole: widget.userRole,
//           onRoleSelected: (role) {
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => AdminLoginPage(userRole: role),
//               ),
//             );
//           },
//         ),
//         body: BlocConsumer<OrganizationBloc, OrganizationState>(
//           listener: (context, state) {
//             print(
//               '🏢 OrganizationDashboard: BlocConsumer listener - state: ${state.runtimeType}',
//             );
//             if (state is OrganizationLoaded) {
//               print(
//                 '✅ OrganizationDashboard: Organizations loaded successfully - ${state.organizations.length} organizations',
//               );
//               for (var org in state.organizations) {}
//               // Reset the reload flag when organizations are successfully loaded
//               _hasTriggeredReload = false;
//             }

//             if (state is OrganizationError) {
//               print(
//                 '❌ OrganizationDashboard: Organization error - ${state.message}',
//               );
//               // Check if error is due to authentication issues for ALL users
//               if (state.message.toLowerCase().contains('unauthorized') ||
//                   state.message.toLowerCase().contains('401') ||
//                   state.message.toLowerCase().contains('session expired') ||
//                   state.message.toLowerCase().contains(
//                     'authentication failed',
//                   )) {
//                 print(
//                   '🔐 OrganizationDashboard: Auth error detected - clearing session',
//                 );
//                 _clearSessionAndRedirect();
//                 return;
//               }
//               final userFriendlyError = ErrorHelper.getUserFriendlyError(
//                 state.message,
//                 null,
//               );
//               ToastHelper.showError(userFriendlyError);
//             } else if (state is OrganizationCreated) {
//               print(
//                 '✅ OrganizationDashboard: Organization created successfully',
//               );
//               ToastHelper.showSuccess('Organization created successfully!');
//             }
//           },
//           builder: (context, state) {
//             print(
//               '🎨 OrganizationDashboard: BlocConsumer builder - state: ${state.runtimeType}',
//             );

//             // For staff users, handle different states
//             if (widget.userRole == UserRole.staff) {
//               print('👥 OrganizationDashboard: Handling staff user states');

//               if (state is OrganizationLoading) {
//                 print(
//                   '⏳ OrganizationDashboard: Staff - showing loading indicator',
//                 );
//                 return const Center(child: CircularProgressIndicator());
//               }
//               if (state is OrganizationLoaded) {
//                 print(
//                   '✅ OrganizationDashboard: Staff - showing organization list',
//                 );
//                 return _buildOrganizationList(
//                   context,
//                   responsive,
//                   state.organizations,
//                 );
//               }
//               if (state is OrganizationError) {
//                 print('❌ OrganizationDashboard: Staff - showing error state');
//                 return _buildStaffErrorState(
//                   context,
//                   responsive,
//                   state.message,
//                 );
//               }
//               // Trigger load for initial state
//               print(
//                 '🔄 OrganizationDashboard: Staff - initial state, showing loading',
//               );
//               return const Center(child: CircularProgressIndicator());
//             }

//             // For non-staff users (owners, etc.)
//             print('👤 OrganizationDashboard: Handling non-staff user states');

//             if (state is OrganizationLoading) {
//               print(
//                 '⏳ OrganizationDashboard: Non-staff - showing loading indicator',
//               );

//               return const Center(child: CircularProgressIndicator());
//             }

//             if (state is OrganizationEmpty) {
//               print(
//                 '📭 OrganizationDashboard: Non-staff - showing empty state',
//               );
//               return _buildEmptyState(context, responsive);
//             }

//             if (state is OrganizationLoaded) {
//               print(
//                 '✅ OrganizationDashboard: Non-staff - showing organization list',
//               );
//               return _buildOrganizationList(
//                 context,
//                 responsive,
//                 state.organizations,
//               );
//             }

//             // Check if we have organizations in other states
//             if (state is StaffLoaded && !_hasTriggeredReload) {
//               // Try to get organizations from the bloc's previous state or current context
//               final bloc = context.read<OrganizationBloc>();
//               // For now, trigger a reload to get organizations back
//               _hasTriggeredReload = true;
//               WidgetsBinding.instance.addPostFrameCallback((_) {
//                 bloc.add(LoadOrganizations());
//               });
//               return const Center(child: CircularProgressIndicator());
//             }

//             if (state is CTOLoaded && !_hasTriggeredReload) {
//               final bloc = context.read<OrganizationBloc>();
//               _hasTriggeredReload = true;
//               WidgetsBinding.instance.addPostFrameCallback((_) {
//                 bloc.add(LoadOrganizations());
//               });
//               return const Center(child: CircularProgressIndicator());
//             }

//             if (state is WorkersOfOrgLoaded && !_hasTriggeredReload) {
//               final bloc = context.read<OrganizationBloc>();
//               _hasTriggeredReload = true;
//               WidgetsBinding.instance.addPostFrameCallback((_) {
//                 bloc.add(LoadOrganizations());
//               });
//               return const Center(child: CircularProgressIndicator());
//             }

//             if (state is ClientsOfOrgLoaded && !_hasTriggeredReload) {
//               final bloc = context.read<OrganizationBloc>();
//               _hasTriggeredReload = true;
//               WidgetsBinding.instance.addPostFrameCallback((_) {
//                 bloc.add(LoadOrganizations());
//               });
//               return const Center(child: CircularProgressIndicator());
//             }
//             return _buildEmptyState(context, responsive);
//           },
//         ),
//       ),
//     );
//   }

//   // ============================================
//   // BUILD STAFF ERROR STATE
//   // ============================================
//   Widget _buildStaffErrorState(
//     BuildContext context,
//     ResponsiveHelper responsive,
//     String errorMessage,
//   ) {
//     return Center(
//       child: SingleChildScrollView(
//         padding: EdgeInsets.all(responsive.getSpacing(24)),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Container(
//               width: responsive.getIconContainerSize(120),
//               height: responsive.getIconContainerSize(120),
//               decoration: BoxDecoration(
//                 color: Colors.red.shade50,
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(
//                 Icons.error_outline,
//                 size: responsive.getIconSize(60),
//                 color: Colors.red.shade400,
//               ),
//             ),
//             SizedBox(height: responsive.getSpacing(32)),
//             Text(
//               'Unable to Load Organizations Please LogOut And Login Again',
//               style: TextStyle(
//                 fontSize: responsive.getFontSize(24),
//                 fontWeight: FontWeight.bold,
//                 color: const Color(0xFF1E293B),
//               ),
//             ),
//             SizedBox(height: responsive.getSpacing(12)),
//             Text(
//               errorMessage,
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontSize: responsive.getFontSize(14),
//                 color: const Color(0xFF64748B),
//                 height: 1.5,
//               ),
//             ),
//             SizedBox(height: responsive.getSpacing(40)),
//             SizedBox(
//               width: responsive.getMaxCardWidth() * 0.8,
//               height: responsive.getButtonHeight(),
//               child: ElevatedButton.icon(
//                 onPressed: () {
//                   print(
//                     '🔄 OrganizationDashboard: Staff error retry button pressed',
//                   );
//                   context.read<OrganizationBloc>().add(LoadOrganizations());
//                 },
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color(0xFF2563EB),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   elevation: 0,
//                 ),
//                 icon: Icon(Icons.refresh, size: responsive.getIconSize(20)),
//                 label: Text(
//                   'Try Again',
//                   style: TextStyle(
//                     fontSize: responsive.getFontSize(15),
//                     fontWeight: FontWeight.w600,
//                     color: Colors.white,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ============================================
//   // BUILD STAFF DASHBOARD
//   // ============================================
//   Widget _buildStaffDashboard(
//     BuildContext context,
//     ResponsiveHelper responsive,
//   ) {
//     return Center(
//       child: SingleChildScrollView(
//         padding: EdgeInsets.all(responsive.getSpacing(24)),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Container(
//               width: responsive.getIconContainerSize(120),
//               height: responsive.getIconContainerSize(120),
//               decoration: BoxDecoration(
//                 color: const Color(0xFFE0E7FF),
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(
//                 Icons.people,
//                 size: responsive.getIconSize(60),
//                 color: const Color(0xFF2563EB),
//               ),
//             ),
//             SizedBox(height: responsive.getSpacing(32)),
//             Text(
//               'Welcome, Staff Member!',
//               style: TextStyle(
//                 fontSize: responsive.getFontSize(24),
//                 fontWeight: FontWeight.bold,
//                 color: const Color(0xFF1E293B),
//               ),
//             ),
//             SizedBox(height: responsive.getSpacing(12)),
//             Text(
//               'Click below to load your organization data',
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontSize: responsive.getFontSize(14),
//                 color: const Color(0xFF64748B),
//                 height: 1.5,
//               ),
//             ),
//             SizedBox(height: responsive.getSpacing(40)),
//             SizedBox(
//               width: responsive.getMaxCardWidth() * 0.8,
//               height: responsive.getButtonHeight(),
//               child: ElevatedButton.icon(
//                 onPressed: () {
//                   context.read<OrganizationBloc>().add(LoadOrganizations());
//                 },
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color(0xFF2563EB),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   elevation: 0,
//                 ),
//                 icon: Icon(Icons.refresh, size: responsive.getIconSize(20)),
//                 label: Text(
//                   'Load Organizations',
//                   style: TextStyle(
//                     fontSize: responsive.getFontSize(15),
//                     fontWeight: FontWeight.w600,
//                     color: Colors.white,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ============================================
//   // BUILD EMPTY STATE
//   // ============================================
//   Widget _buildEmptyState(BuildContext context, ResponsiveHelper responsive) {
//     return Center(
//       child: SingleChildScrollView(
//         padding: EdgeInsets.all(responsive.getSpacing(24)),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Container(
//               width: responsive.getIconContainerSize(120),
//               height: responsive.getIconContainerSize(120),
//               decoration: BoxDecoration(
//                 color: const Color(0xFFE0E7FF),
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(
//                 Icons.apartment,
//                 size: responsive.getIconSize(60),
//                 color: const Color(0xFF2563EB),
//               ),
//             ),
//             SizedBox(height: responsive.getSpacing(32)),
//             Text(
//               'No Organizations Yet',
//               style: TextStyle(
//                 fontSize: responsive.getFontSize(24),
//                 fontWeight: FontWeight.bold,
//                 color: const Color(0xFF1E293B),
//               ),
//             ),
//             SizedBox(height: responsive.getSpacing(12)),
//             Text(
//               'Create your first organization to start managing your teams\nand projects effectively',
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontSize: responsive.getFontSize(14),
//                 color: const Color(0xFF64748B),
//                 height: 1.5,
//               ),
//             ),
//             SizedBox(height: responsive.getSpacing(40)),
//             _buildGettingStartedSection(responsive),
//             SizedBox(height: responsive.getSpacing(40)),
//             SizedBox(
//               width: responsive.getMaxCardWidth() * 0.8,
//               height: responsive.getButtonHeight(),
//               child: ElevatedButton.icon(
//                 onPressed: () => _showCreateOrganizationDialog(context),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color(0xFF2563EB),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   elevation: 0,
//                 ),
//                 icon: Icon(Icons.add, size: responsive.getIconSize(20)),
//                 label: Text(
//                   'Create Your First Organization',
//                   style: TextStyle(
//                     fontSize: responsive.getFontSize(15),
//                     fontWeight: FontWeight.w600,
//                     color: Colors.white,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ============================================
//   // BUILD GETTING STARTED SECTION
//   // ============================================
//   Widget _buildGettingStartedSection(ResponsiveHelper responsive) {
//     return Container(
//       constraints: BoxConstraints(maxWidth: responsive.getMaxCardWidth()),
//       padding: EdgeInsets.all(responsive.getSpacing(24)),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           Row(
//             children: [
//               Icon(
//                 Icons.rocket_launch,
//                 color: const Color(0xFF2563EB),
//                 size: responsive.getIconSize(24),
//               ),
//               SizedBox(width: responsive.getSpacing(12)),
//               Text(
//                 'Getting Started',
//                 style: TextStyle(
//                   fontSize: responsive.getFontSize(18),
//                   fontWeight: FontWeight.bold,
//                   color: const Color(0xFF1E293B),
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: responsive.getSpacing(24)),
//           _buildStep(
//             responsive,
//             1,
//             'Create your organization with basic details',
//           ),
//           SizedBox(height: responsive.getSpacing(16)),
//           _buildStep(
//             responsive,
//             2,
//             'Invite team members to join your organization',
//           ),
//           SizedBox(height: responsive.getSpacing(16)),
//           _buildStep(
//             responsive,
//             3,
//             'Start managing tasks and projects together',
//           ),
//         ],
//       ),
//     );
//   }

//   // ============================================
//   // BUILD STEP
//   // ============================================
//   Widget _buildStep(ResponsiveHelper responsive, int stepNumber, String text) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Container(
//           width: responsive.getIconContainerSize(32),
//           height: responsive.getIconContainerSize(32),
//           decoration: BoxDecoration(
//             color: const Color(0xFF2563EB),
//             shape: BoxShape.circle,
//           ),
//           child: Center(
//             child: Text(
//               stepNumber.toString(),
//               style: TextStyle(
//                 fontSize: responsive.getFontSize(14),
//                 fontWeight: FontWeight.bold,
//                 color: Colors.white,
//               ),
//             ),
//           ),
//         ),
//         SizedBox(width: responsive.getSpacing(16)),
//         Expanded(
//           child: Padding(
//             padding: EdgeInsets.only(top: responsive.getSpacing(6)),
//             child: Text(
//               text,
//               style: TextStyle(
//                 fontSize: responsive.getFontSize(14),
//                 color: const Color(0xFF475569),
//                 height: 1.5,
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   // ============================================
//   // BUILD ORGANIZATION LIST - UPDATED UI
//   // ============================================
//   Widget _buildOrganizationList(
//     BuildContext context,
//     ResponsiveHelper responsive,
//     List<Organization> organizations,
//   ) {
//     return SingleChildScrollView(
//       padding: EdgeInsets.all(responsive.getSpacing(16)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Title
//           Padding(
//             padding: EdgeInsets.only(
//               left: responsive.getSpacing(8),
//               bottom: responsive.getSpacing(16),
//             ),
//             child: Text(
//               'Your Organization',
//               style: TextStyle(
//                 fontSize: responsive.getFontSize(20),
//                 fontWeight: FontWeight.bold,
//                 color: const Color(0xFF1F2937),
//               ),
//             ),
//           ),
//           // Organizations
//           ...organizations.map(
//             (org) => _buildOrganizationCard(context, responsive, org),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildOrganizationCard(
//     BuildContext context,
//     ResponsiveHelper responsive,
//     Organization org,
//   ) {
//     return Container(
//       margin: EdgeInsets.only(bottom: responsive.getSpacing(16)),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(responsive.getSpacing(16)),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.06),
//             blurRadius: responsive.getSpacing(8),
//             offset: Offset(0, responsive.getSpacing(2)),
//           ),
//         ],
//       ),
//       child: Padding(
//         padding: EdgeInsets.all(responsive.getSpacing(16)),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // ============================================
//             // TOP ROW: Icon, Name/Type, Menu
//             // ============================================
//             Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Blue Icon Container
//                 Container(
//                   width: responsive.getIconContainerSize(52),
//                   height: responsive.getIconContainerSize(52),
//                   decoration: BoxDecoration(
//                     color: const Color(0xFF2563EB),
//                     borderRadius: BorderRadius.circular(
//                       responsive.getSpacing(12),
//                     ),
//                   ),
//                   child: Icon(
//                     Icons.people,
//                     color: Colors.white,
//                     size: responsive.getIconSize(26),
//                   ),
//                 ),
//                 SizedBox(width: responsive.getSpacing(12)),
//                 // Name and Type
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       SizedBox(height: responsive.getSpacing(2)),
//                       Text(
//                         org.name,
//                         style: TextStyle(
//                           fontSize: responsive.getFontSize(16),
//                           fontWeight: FontWeight.bold,
//                           color: const Color.fromARGB(255, 3, 43, 130),
//                         ),
//                       ),
//                       SizedBox(height: responsive.getSpacing(2)),
//                       Text(
//                         org.type,
//                         style: TextStyle(
//                           fontSize: responsive.getFontSize(13),
//                           color: const Color(0xFF2563EB),
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 // Three Dot Menu
//                 PopupMenuButton<String>(
//                   onSelected: (value) {
//                     if (value == 'delete') {
//                       _showDeleteConfirmation(context, org.id, org.name);
//                     }
//                   },
//                   itemBuilder: (BuildContext buildContext) => [
//                     PopupMenuItem<String>(
//                       value: 'delete',
//                       child: Row(
//                         children: [
//                           Icon(
//                             Icons.delete_outline,
//                             color: Colors.red,
//                             size: responsive.getIconSize(18),
//                           ),
//                           SizedBox(width: responsive.getSpacing(8)),
//                           Text(
//                             'Delete',
//                             style: TextStyle(
//                               fontSize: responsive.getFontSize(14),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                   icon: Icon(
//                     Icons.more_vert,
//                     color: const Color(0xFFC5CAD1),
//                     size: responsive.getIconSize(20),
//                   ),
//                   padding: EdgeInsets.zero,
//                   constraints: BoxConstraints(
//                     minWidth: responsive.getSpacing(120),
//                   ),
//                 ),
//               ],
//             ),
//             SizedBox(height: responsive.getSpacing(12)),
//             Divider(
//               color: const Color(0xFFF0F1F3),
//               height: responsive.getSpacing(1),
//               thickness: responsive.getSpacing(1),
//             ),
//             SizedBox(height: responsive.getSpacing(12)),

//             // ============================================
//             // LOCATION
//             // ============================================
//             Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Icon(
//                   Icons.location_on,
//                   color: const Color.fromARGB(255, 8, 91, 235),
//                   size: responsive.getIconSize(20),
//                 ),
//                 SizedBox(width: responsive.getSpacing(8)),
//                 Expanded(
//                   child: Text(
//                     org.address,
//                     style: TextStyle(
//                       fontSize: responsive.getFontSize(13),
//                       color: const Color(0xFF6B7280),
//                     ),
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ),
//               ],
//             ),
//             SizedBox(height: responsive.getSpacing(8)),

//             // ============================================
//             // PHONE
//             // ============================================
//             Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Icon(
//                   Icons.phone,
//                   color: const Color.fromARGB(255, 6, 92, 242),
//                   size: responsive.getIconSize(20),
//                 ),
//                 SizedBox(width: responsive.getSpacing(8)),
//                 Expanded(
//                   child: Text(
//                     org.phoneNumber,
//                     style: TextStyle(
//                       fontSize: responsive.getFontSize(13),
//                       color: const Color(0xFF6B7280),
//                     ),
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ),
//               ],
//             ),
//             SizedBox(height: responsive.getSpacing(12)),

//             // ============================================
//             // VIEW DETAILS BUTTON - Bottom Right
//             // ============================================
//             Align(
//               alignment: Alignment.bottomRight,
//               child: TextButton(
//                 onPressed: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (newContext) => BlocProvider.value(
//                         // ✅ Pass the BLoC to the new route
//                         value: context.read<OrganizationBloc>(),
//                         child: OrganizationDetailsPage(
//                           organization: org,
//                           userRole: widget.userRole,
//                         ),
//                       ),
//                     ),
//                   );
//                 },
//                 style: TextButton.styleFrom(
//                   backgroundColor: Colors.blue,
//                   padding: EdgeInsets.symmetric(
//                     horizontal: responsive.getSpacing(16),
//                     vertical: responsive.getSpacing(8),
//                   ),
//                   minimumSize: Size.zero,
//                   tapTargetSize: MaterialTapTargetSize.shrinkWrap,
//                 ),
//                 child: Text(
//                   'View Details',
//                   style: TextStyle(
//                     fontSize: responsive.getFontSize(13),
//                     fontWeight: FontWeight.w600,
//                     color: const Color(0xFF2563EB),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ============================================
//   // SHOW DELETE CONFIRMATION
//   // ============================================
//   void _showDeleteConfirmation(BuildContext context, String id, String name) {
//     showDialog(
//       context: context,
//       builder: (dialogContext) => AlertDialog(
//         title: const Text('Delete Organization'),
//         content: Text('Are you sure you want to delete "$name"?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(dialogContext),
//             child: const Text('Cancel'),
//           ),
//           TextButton(
//             onPressed: () {
//               context.read<OrganizationBloc>().add(DeleteOrganization(id));
//               Navigator.pop(dialogContext);
//               ToastHelper.showSuccess('Organization deleted');
//             },
//             child: const Text('Delete', style: TextStyle(color: Colors.red)),
//           ),
//         ],
//       ),
//     );
//   }

//   // ============================================
//   // SHOW CREATE ORGANIZATION DIALOG
//   // ============================================
//   void _showCreateOrganizationDialog(BuildContext context) {
//     showDialog(
//       context: context,
//       builder: (dialogContext) => BlocProvider.value(
//         value: context.read<OrganizationBloc>(),
//         child: const CreateOrganizationDialog(),
//       ),
//     );
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:vertical_living/authscope.dart';
// import 'package:vertical_living/bloc/organization/organization_bloc.dart';
// import 'package:vertical_living/bloc/organization/organization_event.dart';
// import 'package:vertical_living/bloc/organization/organization_state.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/utils/error_helper.dart';
// import 'package:vertical_living/widgets/role_selection_drawer.dart';
// import 'package:vertical_living/views/dialogs/create_organization_dialog.dart';
// import 'package:vertical_living/views/auth/admin_login_page.dart';
// import 'package:vertical_living/views/dashboard/organization_details_page.dart';

// // ── FIX ──────────────────────────────────────────────────────────────────
// // No longer needs onSessionExpired passed through its constructor — it
// // reaches MyApp via AuthScope.of(context).logout() instead, so
// // `OrganizationDashboardPage(userRole: ...)` still works with just the one
// // argument everywhere else in the codebase that constructs it.
// class OrganizationDashboardPage extends StatelessWidget {
//   final UserRole userRole;

//   const OrganizationDashboardPage({Key? key, required this.userRole})
//     : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     print('🚀 OrganizationDashboardPage: build called for role: ${userRole}');
//     context.read<OrganizationBloc>().add(LoadOrganizations());
//     return OrganizationDashboardView(userRole: userRole);
//   }
// }

// class OrganizationDashboardView extends StatefulWidget {
//   final UserRole userRole;

//   const OrganizationDashboardView({Key? key, required this.userRole})
//     : super(key: key);

//   @override
//   State<OrganizationDashboardView> createState() =>
//       _OrganizationDashboardViewState();
// }

// class _OrganizationDashboardViewState extends State<OrganizationDashboardView> {
//   DateTime? _lastPressedAt;
//   bool _hasTriggeredReload = false;

//   @override
//   void initState() {
//     super.initState();
//     print(
//       '🚀 OrganizationDashboard: initState called for role: ${widget.userRole}',
//     );
//     if (widget.userRole == UserRole.staff) {
//       print(
//         '📄 OrganizationDashboard: Staff user - scheduling organization load',
//       );
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         if (mounted) {
//           context.read<OrganizationBloc>().add(LoadOrganizations());
//         }
//       });
//     }
//   }

//   Future<void> _clearSessionAndRedirect() async {
//     print(
//       '🔐 OrganizationDashboard: Clearing session and redirecting to login',
//     );

//     // Clear all app data including cookies
//     await ApiService.clearAllAppData();

//     // Tell MyApp the session is gone. MyApp owns the home: swap to
//     // CommonLoginPage — this widget no longer navigates on its own.
//     if (context.mounted) {
//       AuthScope.of(context).logout();
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);

//     return PopScope(
//       canPop: false,
//       onPopInvoked: (didPop) {
//         if (didPop) return;

//         final now = DateTime.now();
//         if (_lastPressedAt == null ||
//             now.difference(_lastPressedAt!) > Duration(seconds: 2)) {
//           _lastPressedAt = now;
//           ToastHelper.showInfo('Tap again to exit');
//         } else {
//           SystemNavigator.pop();
//         }
//       },
//       child: Scaffold(
//         backgroundColor: const Color(0xFFF5F7FA),
//         appBar: AppBar(
//           backgroundColor: Colors.white,
//           elevation: 1,
//           leading: Builder(
//             builder: (context) => Padding(
//               padding: EdgeInsets.only(left: responsive.getSpacing(12)),
//               child: IconButton(
//                 icon: Icon(
//                   Icons.menu,
//                   color: const Color(0xFF374151),
//                   size: responsive.getIconSize(24),
//                 ),
//                 onPressed: () {
//                   Scaffold.of(context).openDrawer();
//                 },
//               ),
//             ),
//           ),
//           title: Row(
//             children: [
//               Container(
//                 width: responsive.getIconContainerSize(36),
//                 height: responsive.getIconContainerSize(36),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF2563EB),
//                   borderRadius: BorderRadius.circular(6),
//                 ),
//                 child: Icon(
//                   Icons.apartment,
//                   color: Colors.white,
//                   size: responsive.getIconSize(20),
//                 ),
//               ),
//               SizedBox(width: responsive.getSpacing(12)),
//               Text(
//                 'Organization',
//                 style: TextStyle(
//                   fontSize: responsive.getFontSize(18),
//                   fontWeight: FontWeight.w600,
//                   color: const Color(0xFF1F2937),
//                 ),
//               ),
//             ],
//           ),
//           actions: [
//             BlocBuilder<OrganizationBloc, OrganizationState>(
//               builder: (context, state) {
//                 // Show Create button only when organizations are loaded and empty
//                 final showCreateButton =
//                     state is OrganizationLoaded && state.organizations.isEmpty;

//                 if (!showCreateButton) {
//                   return SizedBox.shrink();
//                 }

//                 return Padding(
//                   padding: EdgeInsets.only(right: responsive.getSpacing(12)),
//                   child: Center(
//                     child: ElevatedButton.icon(
//                       onPressed: () => _showCreateOrganizationDialog(context),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: const Color(0xFF2563EB),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         elevation: 0,
//                         padding: EdgeInsets.symmetric(
//                           horizontal: responsive.getSpacing(16),
//                           vertical: responsive.getSpacing(8),
//                         ),
//                       ),
//                       icon: Icon(
//                         Icons.add,
//                         color: Colors.white,
//                         size: responsive.getIconSize(18),
//                       ),
//                       label: Text(
//                         'Create',
//                         style: TextStyle(
//                           fontSize: responsive.getFontSize(14),
//                           fontWeight: FontWeight.w600,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ],
//         ),
//         drawer: RoleSelectionDrawer(
//           currentRole: widget.userRole,
//           onRoleSelected: (role) {
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => AdminLoginPage(userRole: role),
//               ),
//             );
//           },
//         ),
//         body: BlocConsumer<OrganizationBloc, OrganizationState>(
//           listener: (context, state) {
//             print(
//               '🏢 OrganizationDashboard: BlocConsumer listener - state: ${state.runtimeType}',
//             );
//             if (state is OrganizationLoaded) {
//               print(
//                 '✅ OrganizationDashboard: Organizations loaded successfully - ${state.organizations.length} organizations',
//               );
//               for (var org in state.organizations) {}
//               // Reset the reload flag when organizations are successfully loaded
//               _hasTriggeredReload = false;
//             }

//             if (state is OrganizationError) {
//               print(
//                 '❌ OrganizationDashboard: Organization error - ${state.message}',
//               );
//               // Check if error is due to authentication issues for ALL users
//               if (state.message.toLowerCase().contains('unauthorized') ||
//                   state.message.toLowerCase().contains('401') ||
//                   state.message.toLowerCase().contains('session expired') ||
//                   state.message.toLowerCase().contains(
//                     'authentication failed',
//                   )) {
//                 print(
//                   '🔐 OrganizationDashboard: Auth error detected - clearing session',
//                 );
//                 _clearSessionAndRedirect();
//                 return;
//               }
//               final userFriendlyError = ErrorHelper.getUserFriendlyError(
//                 state.message,
//                 null,
//               );
//               ToastHelper.showError(userFriendlyError);
//             } else if (state is OrganizationCreated) {
//               print(
//                 '✅ OrganizationDashboard: Organization created successfully',
//               );
//               ToastHelper.showSuccess('Organization created successfully!');
//             }
//           },
//           builder: (context, state) {
//             print(
//               '🎨 OrganizationDashboard: BlocConsumer builder - state: ${state.runtimeType}',
//             );

//             // For staff users, handle different states
//             if (widget.userRole == UserRole.staff) {
//               print('👥 OrganizationDashboard: Handling staff user states');

//               if (state is OrganizationLoading) {
//                 print(
//                   '⏳ OrganizationDashboard: Staff - showing loading indicator',
//                 );
//                 return const Center(child: CircularProgressIndicator());
//               }
//               if (state is OrganizationLoaded) {
//                 print(
//                   '✅ OrganizationDashboard: Staff - showing organization list',
//                 );
//                 return _buildOrganizationList(
//                   context,
//                   responsive,
//                   state.organizations,
//                 );
//               }
//               if (state is OrganizationError) {
//                 print('❌ OrganizationDashboard: Staff - showing error state');
//                 return _buildStaffErrorState(
//                   context,
//                   responsive,
//                   state.message,
//                 );
//               }
//               // Trigger load for initial state
//               print(
//                 '🔄 OrganizationDashboard: Staff - initial state, showing loading',
//               );
//               return const Center(child: CircularProgressIndicator());
//             }

//             // For non-staff users (owners, etc.)
//             print('👤 OrganizationDashboard: Handling non-staff user states');

//             if (state is OrganizationLoading) {
//               print(
//                 '⏳ OrganizationDashboard: Non-staff - showing loading indicator',
//               );

//               return const Center(child: CircularProgressIndicator());
//             }

//             if (state is OrganizationEmpty) {
//               print(
//                 '📭 OrganizationDashboard: Non-staff - showing empty state',
//               );
//               return _buildEmptyState(context, responsive);
//             }

//             if (state is OrganizationLoaded) {
//               print(
//                 '✅ OrganizationDashboard: Non-staff - showing organization list',
//               );
//               return _buildOrganizationList(
//                 context,
//                 responsive,
//                 state.organizations,
//               );
//             }

//             // Check if we have organizations in other states
//             if (state is StaffLoaded && !_hasTriggeredReload) {
//               // Try to get organizations from the bloc's previous state or current context
//               final bloc = context.read<OrganizationBloc>();
//               // For now, trigger a reload to get organizations back
//               _hasTriggeredReload = true;
//               WidgetsBinding.instance.addPostFrameCallback((_) {
//                 bloc.add(LoadOrganizations());
//               });
//               return const Center(child: CircularProgressIndicator());
//             }

//             if (state is CTOLoaded && !_hasTriggeredReload) {
//               final bloc = context.read<OrganizationBloc>();
//               _hasTriggeredReload = true;
//               WidgetsBinding.instance.addPostFrameCallback((_) {
//                 bloc.add(LoadOrganizations());
//               });
//               return const Center(child: CircularProgressIndicator());
//             }

//             if (state is WorkersOfOrgLoaded && !_hasTriggeredReload) {
//               final bloc = context.read<OrganizationBloc>();
//               _hasTriggeredReload = true;
//               WidgetsBinding.instance.addPostFrameCallback((_) {
//                 bloc.add(LoadOrganizations());
//               });
//               return const Center(child: CircularProgressIndicator());
//             }

//             if (state is ClientsOfOrgLoaded && !_hasTriggeredReload) {
//               final bloc = context.read<OrganizationBloc>();
//               _hasTriggeredReload = true;
//               WidgetsBinding.instance.addPostFrameCallback((_) {
//                 bloc.add(LoadOrganizations());
//               });
//               return const Center(child: CircularProgressIndicator());
//             }
//             return _buildEmptyState(context, responsive);
//           },
//         ),
//       ),
//     );
//   }

//   // ============================================
//   // BUILD STAFF ERROR STATE
//   // ============================================
//   Widget _buildStaffErrorState(
//     BuildContext context,
//     ResponsiveHelper responsive,
//     String errorMessage,
//   ) {
//     return Center(
//       child: SingleChildScrollView(
//         padding: EdgeInsets.all(responsive.getSpacing(24)),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Container(
//               width: responsive.getIconContainerSize(120),
//               height: responsive.getIconContainerSize(120),
//               decoration: BoxDecoration(
//                 color: Colors.red.shade50,
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(
//                 Icons.error_outline,
//                 size: responsive.getIconSize(60),
//                 color: Colors.red.shade400,
//               ),
//             ),
//             SizedBox(height: responsive.getSpacing(32)),
//             Text(
//               'Unable to Load Organizations Please LogOut And Login Again',
//               style: TextStyle(
//                 fontSize: responsive.getFontSize(24),
//                 fontWeight: FontWeight.bold,
//                 color: const Color(0xFF1E293B),
//               ),
//             ),
//             SizedBox(height: responsive.getSpacing(12)),
//             Text(
//               errorMessage,
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontSize: responsive.getFontSize(14),
//                 color: const Color(0xFF64748B),
//                 height: 1.5,
//               ),
//             ),
//             SizedBox(height: responsive.getSpacing(40)),
//             SizedBox(
//               width: responsive.getMaxCardWidth() * 0.8,
//               height: responsive.getButtonHeight(),
//               child: ElevatedButton.icon(
//                 onPressed: () {
//                   print(
//                     '🔄 OrganizationDashboard: Staff error retry button pressed',
//                   );
//                   context.read<OrganizationBloc>().add(LoadOrganizations());
//                 },
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color(0xFF2563EB),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   elevation: 0,
//                 ),
//                 icon: Icon(Icons.refresh, size: responsive.getIconSize(20)),
//                 label: Text(
//                   'Try Again',
//                   style: TextStyle(
//                     fontSize: responsive.getFontSize(15),
//                     fontWeight: FontWeight.w600,
//                     color: Colors.white,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ============================================
//   // BUILD STAFF DASHBOARD
//   // ============================================
//   Widget _buildStaffDashboard(
//     BuildContext context,
//     ResponsiveHelper responsive,
//   ) {
//     return Center(
//       child: SingleChildScrollView(
//         padding: EdgeInsets.all(responsive.getSpacing(24)),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Container(
//               width: responsive.getIconContainerSize(120),
//               height: responsive.getIconContainerSize(120),
//               decoration: BoxDecoration(
//                 color: const Color(0xFFE0E7FF),
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(
//                 Icons.people,
//                 size: responsive.getIconSize(60),
//                 color: const Color(0xFF2563EB),
//               ),
//             ),
//             SizedBox(height: responsive.getSpacing(32)),
//             Text(
//               'Welcome, Staff Member!',
//               style: TextStyle(
//                 fontSize: responsive.getFontSize(24),
//                 fontWeight: FontWeight.bold,
//                 color: const Color(0xFF1E293B),
//               ),
//             ),
//             SizedBox(height: responsive.getSpacing(12)),
//             Text(
//               'Click below to load your organization data',
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontSize: responsive.getFontSize(14),
//                 color: const Color(0xFF64748B),
//                 height: 1.5,
//               ),
//             ),
//             SizedBox(height: responsive.getSpacing(40)),
//             SizedBox(
//               width: responsive.getMaxCardWidth() * 0.8,
//               height: responsive.getButtonHeight(),
//               child: ElevatedButton.icon(
//                 onPressed: () {
//                   context.read<OrganizationBloc>().add(LoadOrganizations());
//                 },
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color(0xFF2563EB),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   elevation: 0,
//                 ),
//                 icon: Icon(Icons.refresh, size: responsive.getIconSize(20)),
//                 label: Text(
//                   'Load Organizations',
//                   style: TextStyle(
//                     fontSize: responsive.getFontSize(15),
//                     fontWeight: FontWeight.w600,
//                     color: Colors.white,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ============================================
//   // BUILD EMPTY STATE
//   // ============================================
//   Widget _buildEmptyState(BuildContext context, ResponsiveHelper responsive) {
//     return Center(
//       child: SingleChildScrollView(
//         padding: EdgeInsets.all(responsive.getSpacing(24)),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Container(
//               width: responsive.getIconContainerSize(120),
//               height: responsive.getIconContainerSize(120),
//               decoration: BoxDecoration(
//                 color: const Color(0xFFE0E7FF),
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(
//                 Icons.apartment,
//                 size: responsive.getIconSize(60),
//                 color: const Color(0xFF2563EB),
//               ),
//             ),
//             SizedBox(height: responsive.getSpacing(32)),
//             Text(
//               'No Organizations Yet',
//               style: TextStyle(
//                 fontSize: responsive.getFontSize(24),
//                 fontWeight: FontWeight.bold,
//                 color: const Color(0xFF1E293B),
//               ),
//             ),
//             SizedBox(height: responsive.getSpacing(12)),
//             Text(
//               'Create your first organization to start managing your teams\nand projects effectively',
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontSize: responsive.getFontSize(14),
//                 color: const Color(0xFF64748B),
//                 height: 1.5,
//               ),
//             ),
//             SizedBox(height: responsive.getSpacing(40)),
//             _buildGettingStartedSection(responsive),
//             SizedBox(height: responsive.getSpacing(40)),
//             SizedBox(
//               width: responsive.getMaxCardWidth() * 0.8,
//               height: responsive.getButtonHeight(),
//               child: ElevatedButton.icon(
//                 onPressed: () => _showCreateOrganizationDialog(context),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color(0xFF2563EB),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   elevation: 0,
//                 ),
//                 icon: Icon(Icons.add, size: responsive.getIconSize(20)),
//                 label: Text(
//                   'Create Your First Organization',
//                   style: TextStyle(
//                     fontSize: responsive.getFontSize(15),
//                     fontWeight: FontWeight.w600,
//                     color: Colors.white,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ============================================
//   // BUILD GETTING STARTED SECTION
//   // ============================================
//   Widget _buildGettingStartedSection(ResponsiveHelper responsive) {
//     return Container(
//       constraints: BoxConstraints(maxWidth: responsive.getMaxCardWidth()),
//       padding: EdgeInsets.all(responsive.getSpacing(24)),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           Row(
//             children: [
//               Icon(
//                 Icons.rocket_launch,
//                 color: const Color(0xFF2563EB),
//                 size: responsive.getIconSize(24),
//               ),
//               SizedBox(width: responsive.getSpacing(12)),
//               Text(
//                 'Getting Started',
//                 style: TextStyle(
//                   fontSize: responsive.getFontSize(18),
//                   fontWeight: FontWeight.bold,
//                   color: const Color(0xFF1E293B),
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: responsive.getSpacing(24)),
//           _buildStep(
//             responsive,
//             1,
//             'Create your organization with basic details',
//           ),
//           SizedBox(height: responsive.getSpacing(16)),
//           _buildStep(
//             responsive,
//             2,
//             'Invite team members to join your organization',
//           ),
//           SizedBox(height: responsive.getSpacing(16)),
//           _buildStep(
//             responsive,
//             3,
//             'Start managing tasks and projects together',
//           ),
//         ],
//       ),
//     );
//   }

//   // ============================================
//   // BUILD STEP
//   // ============================================
//   Widget _buildStep(ResponsiveHelper responsive, int stepNumber, String text) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Container(
//           width: responsive.getIconContainerSize(32),
//           height: responsive.getIconContainerSize(32),
//           decoration: BoxDecoration(
//             color: const Color(0xFF2563EB),
//             shape: BoxShape.circle,
//           ),
//           child: Center(
//             child: Text(
//               stepNumber.toString(),
//               style: TextStyle(
//                 fontSize: responsive.getFontSize(14),
//                 fontWeight: FontWeight.bold,
//                 color: Colors.white,
//               ),
//             ),
//           ),
//         ),
//         SizedBox(width: responsive.getSpacing(16)),
//         Expanded(
//           child: Padding(
//             padding: EdgeInsets.only(top: responsive.getSpacing(6)),
//             child: Text(
//               text,
//               style: TextStyle(
//                 fontSize: responsive.getFontSize(14),
//                 color: const Color(0xFF475569),
//                 height: 1.5,
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   // ============================================
//   // BUILD ORGANIZATION LIST - UPDATED UI
//   // ============================================
//   Widget _buildOrganizationList(
//     BuildContext context,
//     ResponsiveHelper responsive,
//     List<Organization> organizations,
//   ) {
//     return SingleChildScrollView(
//       padding: EdgeInsets.all(responsive.getSpacing(16)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Title
//           Padding(
//             padding: EdgeInsets.only(
//               left: responsive.getSpacing(8),
//               bottom: responsive.getSpacing(16),
//             ),
//             child: Text(
//               'Your Organization',
//               style: TextStyle(
//                 fontSize: responsive.getFontSize(20),
//                 fontWeight: FontWeight.bold,
//                 color: const Color(0xFF1F2937),
//               ),
//             ),
//           ),
//           // Organizations
//           ...organizations.map(
//             (org) => _buildOrganizationCard(context, responsive, org),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildOrganizationCard(
//     BuildContext context,
//     ResponsiveHelper responsive,
//     Organization org,
//   ) {
//     return Container(
//       margin: EdgeInsets.only(bottom: responsive.getSpacing(16)),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(responsive.getSpacing(16)),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.06),
//             blurRadius: responsive.getSpacing(8),
//             offset: Offset(0, responsive.getSpacing(2)),
//           ),
//         ],
//       ),
//       child: Padding(
//         padding: EdgeInsets.all(responsive.getSpacing(16)),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // ============================================
//             // TOP ROW: Icon, Name/Type, Menu
//             // ============================================
//             Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Blue Icon Container
//                 Container(
//                   width: responsive.getIconContainerSize(52),
//                   height: responsive.getIconContainerSize(52),
//                   decoration: BoxDecoration(
//                     color: const Color(0xFF2563EB),
//                     borderRadius: BorderRadius.circular(
//                       responsive.getSpacing(12),
//                     ),
//                   ),
//                   child: Icon(
//                     Icons.people,
//                     color: Colors.white,
//                     size: responsive.getIconSize(26),
//                   ),
//                 ),
//                 SizedBox(width: responsive.getSpacing(12)),
//                 // Name and Type
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       SizedBox(height: responsive.getSpacing(2)),
//                       Text(
//                         org.name,
//                         style: TextStyle(
//                           fontSize: responsive.getFontSize(16),
//                           fontWeight: FontWeight.bold,
//                           color: const Color.fromARGB(255, 3, 43, 130),
//                         ),
//                       ),
//                       SizedBox(height: responsive.getSpacing(2)),
//                       Text(
//                         org.type,
//                         style: TextStyle(
//                           fontSize: responsive.getFontSize(13),
//                           color: const Color(0xFF2563EB),
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 // Three Dot Menu
//                 PopupMenuButton<String>(
//                   onSelected: (value) {
//                     if (value == 'delete') {
//                       _showDeleteConfirmation(context, org.id, org.name);
//                     }
//                   },
//                   itemBuilder: (BuildContext buildContext) => [
//                     PopupMenuItem<String>(
//                       value: 'delete',
//                       child: Row(
//                         children: [
//                           Icon(
//                             Icons.delete_outline,
//                             color: Colors.red,
//                             size: responsive.getIconSize(18),
//                           ),
//                           SizedBox(width: responsive.getSpacing(8)),
//                           Text(
//                             'Delete',
//                             style: TextStyle(
//                               fontSize: responsive.getFontSize(14),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                   icon: Icon(
//                     Icons.more_vert,
//                     color: const Color(0xFFC5CAD1),
//                     size: responsive.getIconSize(20),
//                   ),
//                   padding: EdgeInsets.zero,
//                   constraints: BoxConstraints(
//                     minWidth: responsive.getSpacing(120),
//                   ),
//                 ),
//               ],
//             ),
//             SizedBox(height: responsive.getSpacing(12)),
//             Divider(
//               color: const Color(0xFFF0F1F3),
//               height: responsive.getSpacing(1),
//               thickness: responsive.getSpacing(1),
//             ),
//             SizedBox(height: responsive.getSpacing(12)),

//             // ============================================
//             // LOCATION
//             // ============================================
//             Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Icon(
//                   Icons.location_on,
//                   color: const Color.fromARGB(255, 8, 91, 235),
//                   size: responsive.getIconSize(20),
//                 ),
//                 SizedBox(width: responsive.getSpacing(8)),
//                 Expanded(
//                   child: Text(
//                     org.address,
//                     style: TextStyle(
//                       fontSize: responsive.getFontSize(13),
//                       color: const Color(0xFF6B7280),
//                     ),
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ),
//               ],
//             ),
//             SizedBox(height: responsive.getSpacing(8)),

//             // ============================================
//             // PHONE
//             // ============================================
//             Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Icon(
//                   Icons.phone,
//                   color: const Color.fromARGB(255, 6, 92, 242),
//                   size: responsive.getIconSize(20),
//                 ),
//                 SizedBox(width: responsive.getSpacing(8)),
//                 Expanded(
//                   child: Text(
//                     org.phoneNumber,
//                     style: TextStyle(
//                       fontSize: responsive.getFontSize(13),
//                       color: const Color(0xFF6B7280),
//                     ),
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ),
//               ],
//             ),
//             SizedBox(height: responsive.getSpacing(12)),

//             // ============================================
//             // VIEW DETAILS BUTTON - Bottom Right
//             // ============================================
//             Align(
//               alignment: Alignment.bottomRight,
//               child: TextButton(
//                 onPressed: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (newContext) => BlocProvider.value(
//                         // ✅ Pass the BLoC to the new route
//                         value: context.read<OrganizationBloc>(),
//                         child: OrganizationDetailsPage(
//                           organization: org,
//                           userRole: widget.userRole,
//                         ),
//                       ),
//                     ),
//                   );
//                 },
//                 style: TextButton.styleFrom(
//                   backgroundColor: Colors.blue,
//                   padding: EdgeInsets.symmetric(
//                     horizontal: responsive.getSpacing(16),
//                     vertical: responsive.getSpacing(8),
//                   ),
//                   minimumSize: Size.zero,
//                   tapTargetSize: MaterialTapTargetSize.shrinkWrap,
//                 ),
//                 child: Text(
//                   'View Details',
//                   style: TextStyle(
//                     fontSize: responsive.getFontSize(13),
//                     fontWeight: FontWeight.w600,
//                     color: const Color(0xFF2563EB),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ============================================
//   // SHOW DELETE CONFIRMATION
//   // ============================================
//   void _showDeleteConfirmation(BuildContext context, String id, String name) {
//     showDialog(
//       context: context,
//       builder: (dialogContext) => AlertDialog(
//         title: const Text('Delete Organization'),
//         content: Text('Are you sure you want to delete "$name"?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(dialogContext),
//             child: const Text('Cancel'),
//           ),
//           TextButton(
//             onPressed: () {
//               context.read<OrganizationBloc>().add(DeleteOrganization(id));
//               Navigator.pop(dialogContext);
//               ToastHelper.showSuccess('Organization deleted');
//             },
//             child: const Text('Delete', style: TextStyle(color: Colors.red)),
//           ),
//         ],
//       ),
//     );
//   }

//   // ============================================
//   // SHOW CREATE ORGANIZATION DIALOG
//   // ============================================
//   void _showCreateOrganizationDialog(BuildContext context) {
//     showDialog(
//       context: context,
//       builder: (dialogContext) => BlocProvider.value(
//         value: context.read<OrganizationBloc>(),
//         child: const CreateOrganizationDialog(),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vertical_living/authscope.dart';
import 'package:vertical_living/bloc/organization/organization_bloc.dart';
import 'package:vertical_living/bloc/organization/organization_event.dart';
import 'package:vertical_living/bloc/organization/organization_state.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/utils/error_helper.dart';
import 'package:vertical_living/widgets/role_selection_drawer.dart';
import 'package:vertical_living/views/dialogs/create_organization_dialog.dart';
import 'package:vertical_living/views/auth/admin_login_page.dart';
import 'package:vertical_living/views/dashboard/organization_details_page.dart';

// ── FIX ──────────────────────────────────────────────────────────────────
// No longer needs onSessionExpired passed through its constructor — it
// reaches MyApp via AuthScope.of(context).logout() instead, so
// `OrganizationDashboardPage(userRole: ...)` still works with just the one
// argument everywhere else in the codebase that constructs it.
//
// ── FIX #2 ───────────────────────────────────────────────────────────────
// This page is what MyApp shows immediately after login/registration for
// EVERY role. Previously it always rendered the org list UI (image 1) and
// the role-selection drawer (image 2) first, requiring a manual tap into
// "View Details" to reach the real dashboard (image 3/4). Since every
// admin/owner/staff/CTO/worker/client only ever has one organization, we
// now auto-redirect straight to OrganizationDetailsPage the moment
// OrganizationLoaded comes back with at least one org — for all roles.
// The org list only ever shows if there are zero organizations (handled
// by _buildEmptyState / staff error state), which stays as a fallback.
class OrganizationDashboardPage extends StatelessWidget {
  final UserRole userRole;

  const OrganizationDashboardPage({Key? key, required this.userRole})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    print('🚀 OrganizationDashboardPage: build called for role: ${userRole}');
    context.read<OrganizationBloc>().add(LoadOrganizations());
    return OrganizationDashboardView(userRole: userRole);
  }
}

class OrganizationDashboardView extends StatefulWidget {
  final UserRole userRole;

  const OrganizationDashboardView({Key? key, required this.userRole})
    : super(key: key);

  @override
  State<OrganizationDashboardView> createState() =>
      _OrganizationDashboardViewState();
}

class _OrganizationDashboardViewState extends State<OrganizationDashboardView> {
  DateTime? _lastPressedAt;
  bool _hasTriggeredReload = false;
  bool _hasNavigatedToDetails = false;

  @override
  void initState() {
    super.initState();
    print(
      '🚀 OrganizationDashboard: initState called for role: ${widget.userRole}',
    );
    if (widget.userRole == UserRole.staff) {
      print(
        '📄 OrganizationDashboard: Staff user - scheduling organization load',
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<OrganizationBloc>().add(LoadOrganizations());
        }
      });
    }
  }

  Future<void> _clearSessionAndRedirect() async {
    print(
      '🔐 OrganizationDashboard: Clearing session and redirecting to login',
    );

    // Clear all app data including cookies
    await ApiService.clearAllAppData();

    // Tell MyApp the session is gone. MyApp owns the home: swap to
    // CommonLoginPage — this widget no longer navigates on its own.
    if (context.mounted) {
      AuthScope.of(context).logout();
    }
  }

  // ── FIX #2 ─────────────────────────────────────────────────────────────
  // Jumps straight to OrganizationDetailsPage for the first (only) org,
  // for any role. Runs once per successful load.
  void _navigateToDetails(BuildContext context, Organization org) {
    if (_hasNavigatedToDetails) return;
    _hasNavigatedToDetails = true;
    final bloc = context.read<OrganizationBloc>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (newContext) => BlocProvider.value(
            value: bloc,
            child: OrganizationDetailsPage(
              organization: org,
              userRole: widget.userRole,
            ),
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;

        final now = DateTime.now();
        if (_lastPressedAt == null ||
            now.difference(_lastPressedAt!) > Duration(seconds: 2)) {
          _lastPressedAt = now;
          ToastHelper.showInfo('Tap again to exit');
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FA),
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
                onPressed: () {
                  Scaffold.of(context).openDrawer();
                },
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
                  color: Colors.white,
                  size: responsive.getIconSize(20),
                ),
              ),
              SizedBox(width: responsive.getSpacing(12)),
              Text(
                'Organization',
                style: TextStyle(
                  fontSize: responsive.getFontSize(18),
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          actions: [
            BlocBuilder<OrganizationBloc, OrganizationState>(
              builder: (context, state) {
                // Show Create button only when organizations are loaded and empty
                final showCreateButton =
                    state is OrganizationLoaded && state.organizations.isEmpty;

                if (!showCreateButton) {
                  return SizedBox.shrink();
                }

                return Padding(
                  padding: EdgeInsets.only(right: responsive.getSpacing(12)),
                  child: Center(
                    child: ElevatedButton.icon(
                      onPressed: () => _showCreateOrganizationDialog(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                        padding: EdgeInsets.symmetric(
                          horizontal: responsive.getSpacing(16),
                          vertical: responsive.getSpacing(8),
                        ),
                      ),
                      icon: Icon(
                        Icons.add,
                        color: Colors.white,
                        size: responsive.getIconSize(18),
                      ),
                      label: Text(
                        'Create',
                        style: TextStyle(
                          fontSize: responsive.getFontSize(14),
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        drawer: RoleSelectionDrawer(
          currentRole: widget.userRole,
          onRoleSelected: (role) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AdminLoginPage(userRole: role),
              ),
            );
          },
        ),
        body: BlocConsumer<OrganizationBloc, OrganizationState>(
          listener: (context, state) {
            print(
              '🏢 OrganizationDashboard: BlocConsumer listener - state: ${state.runtimeType}',
            );
            if (state is OrganizationLoaded) {
              print(
                '✅ OrganizationDashboard: Organizations loaded successfully - ${state.organizations.length} organizations',
              );
              for (var org in state.organizations) {}
              // Reset the reload flag when organizations are successfully loaded
              _hasTriggeredReload = false;

              // ── FIX #2 ── Skip the org list — go straight to details.
              if (state.organizations.isNotEmpty) {
                _navigateToDetails(context, state.organizations.first);
                return;
              }
            }

            if (state is OrganizationError) {
              print(
                '❌ OrganizationDashboard: Organization error - ${state.message}',
              );
              // Check if error is due to authentication issues for ALL users
              if (state.message.toLowerCase().contains('unauthorized') ||
                  state.message.toLowerCase().contains('401') ||
                  state.message.toLowerCase().contains('session expired') ||
                  state.message.toLowerCase().contains(
                    'authentication failed',
                  )) {
                print(
                  '🔐 OrganizationDashboard: Auth error detected - clearing session',
                );
                _clearSessionAndRedirect();
                return;
              }
              final userFriendlyError = ErrorHelper.getUserFriendlyError(
                state.message,
                null,
              );
              ToastHelper.showError(userFriendlyError);
            } else if (state is OrganizationCreated) {
              print(
                '✅ OrganizationDashboard: Organization created successfully',
              );
              ToastHelper.showSuccess('Organization created successfully!');
            }
          },
          builder: (context, state) {
            print(
              '🎨 OrganizationDashboard: BlocConsumer builder - state: ${state.runtimeType}',
            );

            // ── FIX #2 ── If we're about to navigate away to details,
            // just show a spinner instead of flashing the org list.
            if (state is OrganizationLoaded && state.organizations.isNotEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            // For staff users, handle different states
            if (widget.userRole == UserRole.staff) {
              print('👥 OrganizationDashboard: Handling staff user states');

              if (state is OrganizationLoading) {
                print(
                  '⏳ OrganizationDashboard: Staff - showing loading indicator',
                );
                return const Center(child: CircularProgressIndicator());
              }
              if (state is OrganizationLoaded) {
                // Empty org list for a staff user — fall through to the
                // same empty state used everywhere else.
                print(
                  '📭 OrganizationDashboard: Staff - no organizations, showing empty state',
                );
                return _buildEmptyState(context, responsive);
              }
              if (state is OrganizationError) {
                print('❌ OrganizationDashboard: Staff - showing error state');
                return _buildStaffErrorState(
                  context,
                  responsive,
                  state.message,
                );
              }
              // Trigger load for initial state
              print(
                '🔄 OrganizationDashboard: Staff - initial state, showing loading',
              );
              return const Center(child: CircularProgressIndicator());
            }

            // For non-staff users (owners, etc.)
            print('👤 OrganizationDashboard: Handling non-staff user states');

            if (state is OrganizationLoading) {
              print(
                '⏳ OrganizationDashboard: Non-staff - showing loading indicator',
              );

              return const Center(child: CircularProgressIndicator());
            }

            if (state is OrganizationEmpty) {
              print(
                '📭 OrganizationDashboard: Non-staff - showing empty state',
              );
              return _buildEmptyState(context, responsive);
            }

            // Check if we have organizations in other states
            if (state is StaffLoaded && !_hasTriggeredReload) {
              _hasTriggeredReload = true;
              final bloc = context.read<OrganizationBloc>();
              WidgetsBinding.instance.addPostFrameCallback((_) {
                bloc.add(LoadOrganizations());
              });
              return const Center(child: CircularProgressIndicator());
            }

            if (state is CTOLoaded && !_hasTriggeredReload) {
              final bloc = context.read<OrganizationBloc>();
              _hasTriggeredReload = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                bloc.add(LoadOrganizations());
              });
              return const Center(child: CircularProgressIndicator());
            }

            if (state is WorkersOfOrgLoaded && !_hasTriggeredReload) {
              final bloc = context.read<OrganizationBloc>();
              _hasTriggeredReload = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                bloc.add(LoadOrganizations());
              });
              return const Center(child: CircularProgressIndicator());
            }

            if (state is ClientsOfOrgLoaded && !_hasTriggeredReload) {
              final bloc = context.read<OrganizationBloc>();
              _hasTriggeredReload = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                bloc.add(LoadOrganizations());
              });
              return const Center(child: CircularProgressIndicator());
            }
            return _buildEmptyState(context, responsive);
          },
        ),
      ),
    );
  }

  // ============================================
  // BUILD STAFF ERROR STATE
  // ============================================
  Widget _buildStaffErrorState(
    BuildContext context,
    ResponsiveHelper responsive,
    String errorMessage,
  ) {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(responsive.getSpacing(24)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: responsive.getIconContainerSize(120),
              height: responsive.getIconContainerSize(120),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline,
                size: responsive.getIconSize(60),
                color: Colors.red.shade400,
              ),
            ),
            SizedBox(height: responsive.getSpacing(32)),
            Text(
              'Unable to Load Organizations Please LogOut And Login Again',
              style: TextStyle(
                fontSize: responsive.getFontSize(24),
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1E293B),
              ),
            ),
            SizedBox(height: responsive.getSpacing(12)),
            Text(
              errorMessage,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: responsive.getFontSize(14),
                color: const Color(0xFF64748B),
                height: 1.5,
              ),
            ),
            SizedBox(height: responsive.getSpacing(40)),
            SizedBox(
              width: responsive.getMaxCardWidth() * 0.8,
              height: responsive.getButtonHeight(),
              child: ElevatedButton.icon(
                onPressed: () {
                  print(
                    '🔄 OrganizationDashboard: Staff error retry button pressed',
                  );
                  context.read<OrganizationBloc>().add(LoadOrganizations());
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                icon: Icon(Icons.refresh, size: responsive.getIconSize(20)),
                label: Text(
                  'Try Again',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(15),
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================
  // BUILD EMPTY STATE
  // ============================================
  Widget _buildEmptyState(BuildContext context, ResponsiveHelper responsive) {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(responsive.getSpacing(24)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: responsive.getIconContainerSize(120),
              height: responsive.getIconContainerSize(120),
              decoration: BoxDecoration(
                color: const Color(0xFFE0E7FF),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.apartment,
                size: responsive.getIconSize(60),
                color: const Color(0xFF2563EB),
              ),
            ),
            SizedBox(height: responsive.getSpacing(32)),
            Text(
              'No Organizations Yet',
              style: TextStyle(
                fontSize: responsive.getFontSize(24),
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1E293B),
              ),
            ),
            SizedBox(height: responsive.getSpacing(12)),
            Text(
              'Create your first organization to start managing your teams\nand projects effectively',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: responsive.getFontSize(14),
                color: const Color(0xFF64748B),
                height: 1.5,
              ),
            ),
            SizedBox(height: responsive.getSpacing(40)),
            _buildGettingStartedSection(responsive),
            SizedBox(height: responsive.getSpacing(40)),
            SizedBox(
              width: responsive.getMaxCardWidth() * 0.8,
              height: responsive.getButtonHeight(),
              child: ElevatedButton.icon(
                onPressed: () => _showCreateOrganizationDialog(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                icon: Icon(Icons.add, size: responsive.getIconSize(20)),
                label: Text(
                  'Create Your First Organization',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(15),
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================
  // BUILD GETTING STARTED SECTION
  // ============================================
  Widget _buildGettingStartedSection(ResponsiveHelper responsive) {
    return Container(
      constraints: BoxConstraints(maxWidth: responsive.getMaxCardWidth()),
      padding: EdgeInsets.all(responsive.getSpacing(24)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.rocket_launch,
                color: const Color(0xFF2563EB),
                size: responsive.getIconSize(24),
              ),
              SizedBox(width: responsive.getSpacing(12)),
              Text(
                'Getting Started',
                style: TextStyle(
                  fontSize: responsive.getFontSize(18),
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          SizedBox(height: responsive.getSpacing(24)),
          _buildStep(
            responsive,
            1,
            'Create your organization with basic details',
          ),
          SizedBox(height: responsive.getSpacing(16)),
          _buildStep(
            responsive,
            2,
            'Invite team members to join your organization',
          ),
          SizedBox(height: responsive.getSpacing(16)),
          _buildStep(
            responsive,
            3,
            'Start managing tasks and projects together',
          ),
        ],
      ),
    );
  }

  // ============================================
  // BUILD STEP
  // ============================================
  Widget _buildStep(ResponsiveHelper responsive, int stepNumber, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: responsive.getIconContainerSize(32),
          height: responsive.getIconContainerSize(32),
          decoration: BoxDecoration(
            color: const Color(0xFF2563EB),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              stepNumber.toString(),
              style: TextStyle(
                fontSize: responsive.getFontSize(14),
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
        SizedBox(width: responsive.getSpacing(16)),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: responsive.getSpacing(6)),
            child: Text(
              text,
              style: TextStyle(
                fontSize: responsive.getFontSize(14),
                color: const Color(0xFF475569),
                height: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ============================================
  // SHOW CREATE ORGANIZATION DIALOG
  // ============================================
  void _showCreateOrganizationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => BlocProvider.value(
        value: context.read<OrganizationBloc>(),
        child: const CreateOrganizationDialog(),
      ),
    );
  }
}
