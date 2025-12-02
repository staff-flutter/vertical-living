
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vertical_living/bloc/organization/organization_bloc.dart';
import 'package:vertical_living/bloc/organization/organization_event.dart';
import 'package:vertical_living/bloc/organization/organization_state.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/utils/error_helper.dart';
import 'package:vertical_living/widgets/role_selection_drawer.dart';
import 'package:vertical_living/views/dialogs/create_organization_dialog.dart';
import 'package:vertical_living/views/auth/admin_login_page.dart';
import 'package:vertical_living/views/dashboard/organization_details_page.dart';

class OrganizationDashboardPage extends StatelessWidget {
  final UserRole userRole;

  const OrganizationDashboardPage({
    Key? key,
    required this.userRole,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => OrganizationBloc()..add(LoadOrganizations()),
      child: OrganizationDashboardView(userRole: userRole),
    );
  }
}

class OrganizationDashboardView extends StatefulWidget {
  final UserRole userRole;

  const OrganizationDashboardView({
    Key? key,
    required this.userRole,
  }) : super(key: key);

  @override
  State<OrganizationDashboardView> createState() =>
      _OrganizationDashboardViewState();
}

class _OrganizationDashboardViewState extends State<OrganizationDashboardView> {
  @override
  Widget build(BuildContext context) {
  final responsive = ResponsiveHelper(context);

  return WillPopScope(
    onWillPop: () async {
      // Allow app to exit when back button is pressed
      return true;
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
              // Show Create button only when there are no organizations
              final showCreateButton =
                  state is! OrganizationLoaded ||
                  (state is OrganizationLoaded && state.organizations.isEmpty);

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
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => AdminLoginPage(userRole: role),
              ),
            );
          },
        ),
        body: BlocConsumer<OrganizationBloc, OrganizationState>(
          listener: (context, state) {
            if (state is OrganizationError) {
              final userFriendlyError = ErrorHelper.getUserFriendlyError(state.message, null);
              ToastHelper.showError(userFriendlyError);
            } else if (state is OrganizationCreated) {
              ToastHelper.showSuccess('Organization created successfully!');
            }
          },
          builder: (context, state) {
            if (state is OrganizationLoading) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (state is OrganizationEmpty) {
              return _buildEmptyState(context, responsive);
            }

            if (state is OrganizationLoaded) {
              return _buildOrganizationList(
                context,
                responsive,
                state.organizations,
              );
            }

            return _buildEmptyState(context, responsive);
          },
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
                icon: Icon(
                  Icons.add,
                  size: responsive.getIconSize(20),
                ),
                label: Text(
                  'Create Your First Organization',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(15),
                    fontWeight: FontWeight.w600,
                    color:Colors.white,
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
  Widget _buildStep(
    ResponsiveHelper responsive,
    int stepNumber,
    String text,
  ) {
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
  // BUILD ORGANIZATION LIST - UPDATED UI
  // ============================================
  Widget _buildOrganizationList(
    BuildContext context,
    ResponsiveHelper responsive,
    List<Organization> organizations,
  ) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Padding(
            padding: EdgeInsets.only(
              left: responsive.getSpacing(8),
              bottom: responsive.getSpacing(16),
            ),
            child: Text(
              'Your Organization',
              style: TextStyle(
                fontSize: responsive.getFontSize(20),
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1F2937),
              ),
            ),
          ),
          // Organizations
          ...organizations.map(
            (org) => _buildOrganizationCard(context, responsive, org),
          ),
        ],
      ),
    );
  }



Widget _buildOrganizationCard(
  BuildContext context,
  ResponsiveHelper responsive,
  Organization org,
) {
  return Container(
    margin: EdgeInsets.only(bottom: responsive.getSpacing(16)),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(responsive.getSpacing(16)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.06),
          blurRadius: responsive.getSpacing(8),
          offset: Offset(0, responsive.getSpacing(2)),
        ),
      ],
    ),
    child: Padding(
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ============================================
          // TOP ROW: Icon, Name/Type, Menu
          // ============================================
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Blue Icon Container
              Container(
                width: responsive.getIconContainerSize(52),
                height: responsive.getIconContainerSize(52),
                decoration: BoxDecoration(
                  color: const Color(0xFF2563EB),
                  borderRadius: BorderRadius.circular(
                    responsive.getSpacing(12),
                  ),
                ),
                child: Icon(
                  Icons.people,
                  color: Colors.white,
                  size: responsive.getIconSize(26),
                ),
              ),
              SizedBox(width: responsive.getSpacing(12)),
              // Name and Type
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: responsive.getSpacing(2)),
                    Text(
                      org.name,
                      style: TextStyle(
                        fontSize: responsive.getFontSize(16),
                        fontWeight: FontWeight.bold,
                        color: const Color.fromARGB(255, 3, 43, 130),
                      ),
                    ),
                    SizedBox(height: responsive.getSpacing(2)),
                    Text(
                      org.type,
                      style: TextStyle(
                        fontSize: responsive.getFontSize(13),
                        color: const Color(0xFF2563EB),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              // Three Dot Menu
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'delete') {
                    _showDeleteConfirmation(context, org.id, org.name);
                  }
                },
                itemBuilder: (BuildContext buildContext) => [
                  PopupMenuItem<String>(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                          size: responsive.getIconSize(18),
                        ),
                        SizedBox(width: responsive.getSpacing(8)),
                        Text(
                          'Delete',
                          style: TextStyle(
                            fontSize: responsive.getFontSize(14),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                icon: Icon(
                  Icons.more_vert,
                  color: const Color(0xFFC5CAD1),
                  size: responsive.getIconSize(20),
                ),
                padding: EdgeInsets.zero,
                constraints: BoxConstraints(
                  minWidth: responsive.getSpacing(120),
                ),
              ),
            ],
          ),
          SizedBox(height: responsive.getSpacing(12)),
          Divider(
            color: const Color(0xFFF0F1F3),
            height: responsive.getSpacing(1),
            thickness: responsive.getSpacing(1),
          ),
          SizedBox(height: responsive.getSpacing(12)),

          // ============================================
          // LOCATION
          // ============================================
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.location_on,
                color: const Color.fromARGB(255, 8, 91, 235),
                size: responsive.getIconSize(20),
              ),
              SizedBox(width: responsive.getSpacing(8)),
              Expanded(
                child: Text(
                  org.address,
                  style: TextStyle(
                    fontSize: responsive.getFontSize(13),
                    color: const Color(0xFF6B7280),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          SizedBox(height: responsive.getSpacing(8)),

          // ============================================
          // PHONE
          // ============================================
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.phone,
                color: const Color.fromARGB(255, 6, 92, 242),
                size: responsive.getIconSize(20),
              ),
              SizedBox(width: responsive.getSpacing(8)),
              Expanded(
                child: Text(
                  org.phoneNumber,
                  style: TextStyle(
                    fontSize: responsive.getFontSize(13),
                    color: const Color(0xFF6B7280),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          SizedBox(height: responsive.getSpacing(12)),

          // ============================================
          // VIEW DETAILS BUTTON - Bottom Right
          // ============================================
          Align(
            alignment: Alignment.bottomRight,
            child: TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (newContext) => BlocProvider.value(
                      // ✅ Pass the BLoC to the new route
                      value: context.read<OrganizationBloc>(),
                      child: OrganizationDetailsPage(
                        organization: org,
                        userRole: widget.userRole,
                      ),
                    ),
                  ),
                );
              },
              style: TextButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: EdgeInsets.symmetric(
                  horizontal: responsive.getSpacing(16),
                  vertical: responsive.getSpacing(8),
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'View Details',
                style: TextStyle(
                  fontSize: responsive.getFontSize(13),
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF2563EB),
                ),
              ),
            )

          ),
        ],
      ),
    ));
}

  // ============================================
  // SHOW DELETE CONFIRMATION
  // ============================================
  void _showDeleteConfirmation(
    BuildContext context,
    String id,
    String name,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Organization'),
        content: Text('Are you sure you want to delete "$name"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<OrganizationBloc>().add(DeleteOrganization(id));
              Navigator.pop(dialogContext);
              ToastHelper.showSuccess('Organization deleted');
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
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
