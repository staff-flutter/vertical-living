import 'package:flutter/material.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/views/tools/handover_hub_page.dart';
import 'package:vertical_living/views/tools/tool_history_page.dart';
import 'package:vertical_living/views/tools/tool_master_page.dart';
import 'package:vertical_living/views/tools/tool_rooms_page.dart';

class ToolsHardwareDashboard extends StatelessWidget {
  final Organization organization;
  final UserRole userRole;
  
  const ToolsHardwareDashboard({
    Key? key,
    required this.organization,
    required this.userRole,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    
    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          title: Text(
            'Tools & Hardware Management',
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
        body: Padding(
          padding: r.getPagePadding(),
          child: GridView.count(
            crossAxisCount: r.getAdaptiveColumns(
              mobileColumns: 1,
              tabletColumns: 2,
              desktopColumns: 4,
            ),
            crossAxisSpacing: r.getSpacing(16),
            mainAxisSpacing: r.getSpacing(16),
            childAspectRatio: 1.2,
            children: [
              _buildDashboardCard(
                context: context,
                r: r,
                icon: Icons.swap_horiz,
                title: 'Handover Hub',
                description: 'Generate and verify OTPs for secure asset movement',
                color: const Color(0xFF10B981),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => HandoverHubPage(
                      organization: organization,
                      userRole: userRole,
                    ),
                  ),
                ),
              ),
              _buildDashboardCard(
                context: context,
                r: r,
                icon: Icons.build,
                title: 'Tool Master',
                description: 'Centralized registry to manage tools',
                color: const Color(0xFF3B82F6),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ToolMasterPage(
                      organization: organization,
                      userRole: userRole,
                    ),
                  ),
                ),
              ),
              _buildDashboardCard(
                context: context,
                r: r,
                icon: Icons.history,
                title: 'History Log',
                description: 'Track tool usage and maintenance history',
                color: const Color(0xFF8B5CF6),
                onTap: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) =>  ToolHistoryPage()));
                },
              ),
              _buildDashboardCard(
                context: context,
                r: r,
                icon: Icons.store,
                title: 'Tool Rooms',
                description: 'Manage storage locations and access control',
                color: const Color(0xFFF59E0B),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ToolRoomsPage(
                      organization: organization,
                      userRole: userRole,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardCard({
    required BuildContext context,
    required ResponsiveHelper r,
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: r.getCardPadding(),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: r.getIconSize(32),
                  color: color,
                ),
              ),
              SizedBox(height: r.getSpacing(16)),
              Text(
                title,
                style: TextStyle(
                  fontSize: r.getFontSize(18),
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1F2937),
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: r.getSpacing(8)),
              Text(
                description,
                style: TextStyle(
                  fontSize: r.getFontSize(14),
                  color: const Color(0xFF6B7280),
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}